--!strict
--[[
	BotNav
	======
	Movement and world helpers for bot brains. Nothing here bypasses a rule:
	placing and breaking go through VoxelService.Request, exactly as a client's
	Block_Action does. Functions never yield; anything slow (pathfinding, timed
	breaks) runs in task.spawn / task.delay and reports back through the bot.
]]

local PathfindingService = game:GetService("PathfindingService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Grid = require(Shared:WaitForChild("Grid"))
local Items = require(Shared:WaitForChild("Items"))
local CharacterRig = require(Shared:WaitForChild("CharacterRig"))

local Server = script.Parent.Parent
local Participant = require(Server:WaitForChild("Participant"))
local Services = Server:WaitForChild("Services")
local VoxelService = require(Services:WaitForChild("VoxelService"))
local InventoryService = require(Services:WaitForChild("InventoryService"))

type Bot = Participant.Bot

local BOTS = Config.Bots
local B = Config.BLOCK
local STAND_HEIGHT = B / 2 + 2.6 -- same as Match.StandOn
local FEET_PROBE = 1 -- studs below the feet: the cell under them, not the one they stand in
local HORIZONTAL = { Vector3.xAxis, -Vector3.xAxis, Vector3.zAxis, -Vector3.zAxis }
local CLEAR_CELLS = math.ceil(BOTS.PathAgentHeight / B) -- free cells a bot needs above the block it stands on

local BotNav = {}

-- Server-wide path compute budget (token bucket).
local pathTokens = BOTS.PathComputesPerSecond
local pathRefilledAt = os.clock()

local function flatDistance(a: Vector3, b: Vector3): number
	return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
end
BotNav.FlatDistance = flatDistance

function BotNav.StandPos(cell: Vector3): Vector3
	return Grid.Center(cell) + Vector3.new(0, STAND_HEIGHT, 0)
end

-- The global cell under the bot's feet (may be air).
function BotNav.FeetCell(p: any): Vector3?
	local root = Participant.Root(p)
	local feet = CharacterRig.FeetY(Participant.Character(p))
	if not root or not feet or not Participant.Humanoid(p) then
		return nil
	end
	return Grid.ToCell(Vector3.new(root.Position.X, feet - FEET_PROBE, root.Position.Z))
end

function BotNav.SetSpeed(bot: Bot, speed: number)
	local humanoid = Participant.Humanoid(bot)
	if humanoid and humanoid.WalkSpeed ~= speed then
		humanoid.WalkSpeed = speed
	end
end

-- A block a bot can stand on: a voxel record in `cell` with CLEAR_CELLS free cells above it.
local function standable(cell: Vector3): boolean
	if VoxelService.Get(cell) == nil then
		return false
	end
	for up = 1, CLEAR_CELLS do
		if VoxelService.Get(cell + Vector3.yAxis * up) ~= nil then
			return false
		end
	end
	return true
end

--[[
	Where a stuck bot steps aside: StuckSidestepCells whole blocks along the grid axis most square to its way to `pos`,
	to the centre of the last one, when it stands on a block and every block the step crosses is standable. The side
	it stepped to last is tried first, then the other. Nil when neither side is (a one-block bridge, an island edge, a
	hole on the way, the hub, which has no blocks, or the bot is in the air), so a bot never steps over air.
]]
local function sidestepTarget(bot: Bot, position: Vector3, pos: Vector3): Vector3?
	local feet = CharacterRig.FeetY(Participant.Character(bot))
	if not feet then
		return nil
	end
	local floor = Grid.ToCell(Vector3.new(position.X, feet - FEET_PROBE, position.Z))
	if VoxelService.Get(floor) == nil then
		return nil
	end
	local across = if math.abs(pos.X - position.X) >= math.abs(pos.Z - position.Z)
		then Vector3.zAxis
		else Vector3.xAxis
	local side: number = bot.Brain.SidestepSide or 1
	for _ = 1, 2 do
		local clear = true
		for step = 1, BOTS.StuckSidestepCells do
			if not standable(floor + across * (side * step)) then
				clear = false
				break
			end
		end
		if clear then
			bot.Brain.SidestepSide = side
			return BotNav.StandPos(floor + across * (side * BOTS.StuckSidestepCells))
		end
		side = -side
	end
	return nil
end

--[[
	Judges a walk by how far the root really went: under StuckMoveStuds across the ground in StuckSeconds while still
	short of the goal, it is stuck (AssemblyLinearVelocity can read 3 studs/s on a root pressed still against a
	block, Q1-3). Stuck, it jumps; after StuckJumps jumps that did not free it, it sidesteps instead. The window
	starts again when it gets somewhere, after a gap in MoveTo calls longer than StuckSeconds (the brain paused or did
	something else) and after Stop.
]]
local function unstick(bot: Bot, humanoid: Humanoid, position: Vector3, pos: Vector3, now: number)
	local brain = bot.Brain
	local here = Vector3.new(position.X, 0, position.Z)
	local from: Vector3? = brain.StuckFrom
	local lastCall: number = brain.MoveCalledAt or -math.huge
	brain.MoveCalledAt = now
	if flatDistance(position, pos) <= BOTS.ArriveDistance then
		brain.StuckFrom = nil
		return
	end
	if not from or now - lastCall > BOTS.StuckSeconds then
		brain.StuckFrom, brain.StuckSince = here, now
		return
	end
	if (here - from).Magnitude > BOTS.StuckMoveStuds then
		-- It got somewhere: a new window, and the next stuck starts with a jump again.
		brain.StuckFrom, brain.StuckSince, brain.StuckJumps = here, now, 0
		return
	end
	if now - brain.StuckSince < BOTS.StuckSeconds then
		return
	end
	brain.StuckFrom, brain.StuckSince = here, now
	local jumps: number = brain.StuckJumps or 0
	local to = if jumps >= BOTS.StuckJumps then sidestepTarget(bot, position, pos) else nil
	if to then
		brain.StuckJumps = 0
		brain.SidestepTo = to
		brain.SidestepUntil = now + BOTS.StuckSidestepSeconds
		humanoid:MoveTo(to)
	else
		brain.StuckJumps = jumps + 1
		humanoid.Jump = true
	end
end

-- Walks toward `pos`; frees itself when stuck (unstick); flags Brain.Stuck after a timeout.
function BotNav.MoveTo(bot: Bot, pos: Vector3)
	local humanoid = Participant.Humanoid(bot)
	local root = Participant.Root(bot)
	if not humanoid or not root then
		return
	end
	local brain = bot.Brain
	local now = os.clock()
	local goal: Vector3? = brain.MoveGoal
	if not goal or (goal - pos).Magnitude > 1 then
		brain.MoveGoal = pos
		brain.MoveStarted = now
		brain.SidestepTo = nil
		brain.Stuck = false
	end
	brain.Stopped = false
	local sidestep: Vector3? = brain.SidestepTo
	if sidestep and now < brain.SidestepUntil then
		humanoid:MoveTo(sidestep)
		brain.MoveCalledAt = now
		brain.StuckFrom = nil -- the window starts again once the step is done
	else
		brain.SidestepTo = nil
		humanoid:MoveTo(pos)
		unstick(bot, humanoid, root.Position, pos, now)
	end
	local distance = flatDistance(root.Position, pos)
	if
		distance > BOTS.ArriveDistance
		and now - (brain.MoveStarted or now) > BOTS.MoveTimeoutSeconds
	then
		brain.Stuck = true
	end
end

-- Stops walking once (repeated calls do nothing, so knockback is never undone).
function BotNav.Stop(bot: Bot)
	local brain = bot.Brain
	if brain.Stopped then
		return
	end
	brain.Stopped = true
	brain.MoveGoal = nil
	brain.StuckFrom = nil
	brain.SidestepTo = nil
	local humanoid = Participant.Humanoid(bot)
	local root = Participant.Root(bot)
	if humanoid and root then
		humanoid:MoveTo(root.Position)
	end
end

function BotNav.Face(bot: Bot, pos: Vector3)
	local root = Participant.Root(bot)
	if not root then
		return
	end
	local look = Vector3.new(pos.X, root.Position.Y, pos.Z)
	if (look - root.Position).Magnitude > 0.1 then
		root.CFrame = CFrame.lookAt(root.Position, look)
	end
end

--[[
	Axis-stepped line on X/Z at from.Y: every step changes exactly one of X or
	Z by 1, so consecutive cells share a face. Excludes `from`, includes `to`.
]]
function BotNav.LineCells(from: Vector3, to: Vector3): { Vector3 }
	local cells: { Vector3 } = {}
	local x, z = from.X, from.Z
	local dx, dz = to.X - from.X, to.Z - from.Z
	local sx, sz = math.sign(dx), math.sign(dz)
	local ax, az = math.abs(dx), math.abs(dz)
	local stepsX, stepsZ = 0, 0
	while stepsX < ax or stepsZ < az do
		local progressX = if ax > 0 then (stepsX + 0.5) / ax else math.huge
		local progressZ = if az > 0 then (stepsZ + 0.5) / az else math.huge
		if stepsX < ax and (stepsZ >= az or progressX <= progressZ) then
			x += sx
			stepsX += 1
		else
			z += sz
			stepsZ += 1
		end
		table.insert(cells, Vector3.new(x, from.Y, z))
	end
	return cells
end

-- Index of the first cell with no block, or nil when the whole line is solid.
function BotNav.GroundGap(line: { Vector3 }): number?
	for i, cell in line do
		if not VoxelService.Get(cell) then
			return i
		end
	end
	return nil
end

--[[
	One bridging step toward `nextCell` (same layer as the floor). Walks onto
	it when it has a block; otherwise stands centred on the adjacent floor cell
	and asks VoxelService to place against that floor block's face, exactly as
	a client right-click does.
]]
function BotNav.BridgeStep(bot: Bot, _match: any, nextCell: Vector3): string
	if VoxelService.Get(nextCell) then
		BotNav.SetSpeed(bot, BOTS.BridgeWalkSpeed)
		BotNav.MoveTo(bot, BotNav.StandPos(nextCell))
		return "walked"
	end
	if not InventoryService.SelectKind(bot, "Block") then
		return "noblocks"
	end
	local root = Participant.Root(bot)
	local floor = BotNav.FeetCell(bot)
	if not root or not floor or not VoxelService.Get(floor) then
		return "wait" -- airborne
	end
	BotNav.SetSpeed(bot, BOTS.BridgeWalkSpeed)
	local normal = nextCell - floor
	if normal.Y ~= 0 or math.abs(normal.X) + math.abs(normal.Z) ~= 1 then
		-- Not beside the gap: walk to the nearest solid neighbour of it.
		local best: Vector3? = nil
		for _, dir in HORIZONTAL do
			local n = nextCell + dir
			if
				VoxelService.Get(n)
				and (
					not best
					or (Grid.Center(n) - root.Position).Magnitude
						< (Grid.Center(best) - root.Position).Magnitude
				)
			then
				best = n
			end
		end
		if not best then
			return "blocked"
		end
		BotNav.MoveTo(bot, BotNav.StandPos(best))
		return "wait"
	end
	local center = BotNav.StandPos(floor)
	if flatDistance(root.Position, center) > BOTS.BridgeCenterTolerance then
		BotNav.MoveTo(bot, center)
		return "wait"
	end
	BotNav.Stop(bot)
	local now = os.clock()
	if now - (bot.Brain.LastPlace or 0) < BOTS.PlaceInterval then
		return "wait"
	end
	bot.Brain.LastPlace = now
	BotNav.Face(bot, Grid.Center(nextCell))
	local ok = VoxelService.Request(bot, "Place", Grid.Key(floor), normal)
	return if ok then "placed" else "blocked"
end

-- Walks toward `goal` (a cell on a block layer), bridging over air on the way.
function BotNav.Travel(bot: Bot, match: any, goal: Vector3): string
	local floor = BotNav.FeetCell(bot)
	if not floor then
		return "wait"
	end
	local line = BotNav.LineCells(Vector3.new(floor.X, goal.Y, floor.Z), goal)
	local gap = BotNav.GroundGap(line)
	if not gap then
		BotNav.SetSpeed(bot, BOTS.WalkSpeed)
		BotNav.MoveTo(bot, BotNav.StandPos(goal))
		return "walked"
	end
	return BotNav.BridgeStep(bot, match, line[gap])
end

--[[
	Starts BreakStart now and Break after the real break time (Busy meanwhile).
	The final result lands in bot.LastBreak. Returns the immediate result.
]]
function BotNav.BreakTimed(bot: Bot, cell: Vector3): (boolean, string)
	local key = Grid.Key(cell)
	local record = VoxelService.Get(key)
	if not record then
		return false, "noblock"
	end
	local needed = Items.BreakTime(record.Type, (InventoryService.GetSelected(bot)))
	if needed == math.huge then
		return false, "unbreakable"
	end
	if needed == 0 then
		local ok, reason = VoxelService.Request(bot, "Break", key)
		bot.LastBreak = { Key = key, Result = reason }
		return ok, reason
	end
	local started, reason = VoxelService.Request(bot, "BreakStart", key)
	if not started then
		bot.LastBreak = { Key = key, Result = reason }
		return false, reason
	end
	bot.Busy = true
	bot.LastBreak = { Key = key, Result = "pending" }
	task.delay(needed + BOTS.BreakSlackSeconds, function()
		bot.Busy = false
		if not Participant.IsPresent(bot) then
			return
		end
		local _, result = VoxelService.Request(bot, "Break", key)
		bot.LastBreak = { Key = key, Result = result }
	end)
	return true, "pending"
end

-- Follows a computed path to `pos` (server-wide compute budget), else walks.
function BotNav.PathTo(bot: Bot, pos: Vector3)
	local root = Participant.Root(bot)
	local humanoid = Participant.Humanoid(bot)
	if not root or not humanoid then
		return
	end
	local brain = bot.Brain
	local now = os.clock()
	pathTokens = math.min(
		BOTS.PathComputesPerSecond,
		pathTokens + (now - pathRefilledAt) * BOTS.PathComputesPerSecond
	)
	pathRefilledAt = now
	local path = brain.Path
	local stale = not path
		or (path.Goal - pos).Magnitude > BOTS.PathRepathDistance
		or now - path.ComputedAt > BOTS.PathRecomputeSeconds
	if stale and not brain.PathPending and pathTokens >= 1 then
		pathTokens -= 1
		brain.PathPending = true
		local start = root.Position
		task.spawn(function()
			local created = PathfindingService:CreatePath({
				AgentRadius = BOTS.PathAgentRadius,
				AgentHeight = BOTS.PathAgentHeight,
				AgentCanJump = true,
			})
			local ok = pcall(function()
				created:ComputeAsync(start, pos)
			end)
			brain.PathPending = false
			local waypoints = if ok and created.Status == Enum.PathStatus.Success
				then created:GetWaypoints()
				else {}
			brain.Path = { Waypoints = waypoints, Index = 2, Goal = pos, ComputedAt = os.clock() }
		end)
	end
	local current = brain.Path
	local waypoint = current and current.Waypoints[current.Index]
	if waypoint then
		if flatDistance(root.Position, waypoint.Position) < BOTS.PathWaypointReach then
			current.Index += 1
			waypoint = current.Waypoints[current.Index]
		end
	end
	if waypoint then
		if waypoint.Action == Enum.PathWaypointAction.Jump then
			humanoid.Jump = true
		end
		BotNav.MoveTo(bot, waypoint.Position)
	else
		BotNav.MoveTo(bot, pos)
	end
end

-- Head-to-head sight through arena blocks (CombatService's filter), in range.
function BotNav.CanSee(bot: Bot, target: any, match: any): boolean
	local a, b = Participant.Head(bot), Participant.Head(target)
	if not a or not b or (a.Position - b.Position).Magnitude > BOTS.SightRange then
		return false
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { match.Arena.BlockFolder }
	return workspace:Raycast(a.Position, b.Position - a.Position, params) == nil
end

-- The item shown in a participant's hand (a world part every client sees).
function BotNav.HeldItemOf(p: any): string?
	local character = Participant.Character(p)
	local held = character and character:FindFirstChild("HeldItem")
	local item = held and held:GetAttribute("Item")
	return if type(item) == "string" then item else nil
end

return BotNav
