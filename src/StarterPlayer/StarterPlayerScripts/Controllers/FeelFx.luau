--!strict
--[[
	FeelFx (client)
	===============
	Release 3 Wave 1 (Config.Gameplay.Debris; scratchpad r3w1/contract.md 2.8). Display only and local to this client:
	nothing here reaches the server, and no rule, number or saved value depends on it.

	  Chips   while this player mines a block (Interact.OnMining), ChipPieces every ChipSeconds from where the crosshair
	          meets the block, thrown out of that face
	  Break   a block a player or bot broke (Block_Changed "Break"), BreakPieces from inside the block
	  Sparks  a critical hit (Combat_Hit's fifth argument, true, with Config.Gameplay.Crit on too), CritPieces of
	          CritColor at the victim's root

	Every piece is an anchored cube of Size with CanCollide, CanQuery and CanTouch off, so no ray, overlap or touch ever
	meets one: Interact's hover ray, the bridge assist and the edge guard look straight through. Its own Heartbeat step
	moves it: it leaves at up to Speed, falls at Gravity, comes to rest on the floor found under its burst (none over the
	void), shrinks as it goes, and is gone after Life. Pieces live in the client folder workspace[FolderName], never
	under the camera (C69 counts the camera's children). At most MaxParts exist; a burst past that takes the oldest
	pieces in flight. With reduced motion (UIKit.Reduced()) each count is max(1, floor(n x ReducedScale)). Every effect,
	and every frame, first checks Config.Gameplay.Enabled and Config.Gameplay.Debris.Enabled: a one-row write turns it
	all off, pieces in flight included. Block chips take Shared.Blocks' Color, Material and Transparency for the block.

	Block_Changed and Combat_Hit exist only with Theme.Polish.Enabled; without it only the chips run. Nothing here
	creates or connects at require time. API: Init(interact), idempotent.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Blocks = require(Shared:WaitForChild("Blocks"))
local Config = require(Shared:WaitForChild("Config"))
local Net = require(Shared:WaitForChild("Net"))
local Theme = require(Shared:WaitForChild("Theme"))
local UIKit = require(script.Parent:WaitForChild("UIKit"))

type Rows = Config.DebrisRows

-- How a piece looks: its block's, or a spark's.
type Look = { Color: Color3, Material: Enum.Material, Transparency: number }

-- One cube in flight or at rest.
type Piece = {
	Part: Part,
	Position: Vector3,
	Velocity: Vector3,
	Turn: CFrame, -- its orientation, fixed at the burst
	Born: number,
	FloorY: number?, -- the top of the floor under its burst; nil over the void
	Resting: boolean,
}

local player = Players.LocalPlayer
local GAMEPLAY = Config.Gameplay -- the same table, so each use reads the rows as they are now
local B = Config.BLOCK
local BREAK = "Break"
local PIECE_NAME = "DebrisPiece"
local SPARK_MATERIAL = Enum.Material.Neon -- a crit's sparks glow; block chips take their block's material
local TAU = 2 * math.pi

local FeelFx = {}

local initialized = false
local rng = Random.new()
local folder: Folder? = nil
local active: { Piece } = {} -- oldest first
local free: { Part } = {} -- parked pieces, out of the world
local made = 0 -- pieces in active and free together: every one this module made and has not destroyed
local stepConnection: RBXScriptConnection? = nil
local lastChipAt = -math.huge
local floorParams = RaycastParams.new()
floorParams.FilterType = Enum.RaycastFilterType.Exclude
floorParams.RespectCanCollide = true

-- The Debris predicate (contract section 1), read at each use.
local function debrisOn(): boolean
	return GAMEPLAY.Enabled and GAMEPLAY.Debris.Enabled
end

-- `n` pieces, fewer with reduced motion.
local function count(n: number, rows: Rows): number
	if n <= 0 then
		return 0
	end
	if UIKit.Reduced() then
		return math.max(1, math.floor(n * rows.ReducedScale))
	end
	return n
end

-- The client folder the pieces live in, made again if something took it away.
local function holder(rows: Rows): Folder
	local current = folder
	if current and current.Parent == workspace then
		return current
	end
	local found = workspace:FindFirstChild(rows.FolderName)
	if found and found:IsA("Folder") then
		folder = found
		return found
	end
	local created = Instance.new("Folder")
	created.Name = rows.FolderName
	created.Parent = workspace
	folder = created
	return created
end

local function stop()
	local connection = stepConnection
	if connection then
		connection:Disconnect()
		stepConnection = nil
	end
end

-- A piece's life is over: parked out of the world for the next burst, or destroyed while the pool is over MaxParts.
local function park(part: Part, rows: Rows)
	if made > rows.MaxParts then
		made -= 1
		part:Destroy()
	else
		part.Parent = nil
		table.insert(free, part)
	end
end

-- The switch is off: every piece goes, parked ones too, and the step stops.
local function clearAll()
	for _, piece in active do
		piece.Part:Destroy()
	end
	for _, part in free do
		part:Destroy()
	end
	table.clear(active)
	table.clear(free)
	made = 0
	stop()
end

local function step(dt: number)
	if not debrisOn() then
		clearAll()
		return
	end
	local rows = GAMEPLAY.Debris
	local now = os.clock()
	local fall = Vector3.new(0, rows.Gravity * dt, 0)
	for index = #active, 1, -1 do
		local piece = active[index]
		local part = piece.Part
		local age = now - piece.Born
		if part.Parent == nil then
			-- Destroyed with its folder: nothing to park.
			table.remove(active, index)
			made -= 1
		elseif age >= rows.Life then
			table.remove(active, index)
			park(part, rows)
		else
			local size = rows.Size * (1 - age / rows.Life)
			local floorY = piece.FloorY
			local position = piece.Position
			if not piece.Resting then
				piece.Velocity -= fall
				position += piece.Velocity * dt
				if floorY and position.Y - size / 2 <= floorY then
					piece.Resting = true
				end
			end
			if piece.Resting and floorY then
				position = Vector3.new(position.X, floorY + size / 2, position.Z)
			end
			piece.Position = position
			part.Size = Vector3.one * size
			part.CFrame = CFrame.new(position) * piece.Turn
		end
	end
	if #active == 0 then
		stop()
	end
end

-- A part for a new piece: a parked one, a new one under MaxParts, or else the oldest piece in flight.
local function take(rows: Rows): Part?
	local parked = table.remove(free)
	if parked then
		return parked
	end
	if made < rows.MaxParts then
		made += 1
		local part = Instance.new("Part")
		part.Name = PIECE_NAME
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.CastShadow = false
		part.TopSurface = Enum.SurfaceType.Smooth
		part.BottomSurface = Enum.SurfaceType.Smooth
		return part
	end
	local oldest = table.remove(active, 1)
	return if oldest then oldest.Part else nil
end

local function spawnPiece(rows: Rows, at: Vector3, velocity: Vector3, look: Look, floorY: number?)
	local part = take(rows)
	if not part then
		return
	end
	local turn = CFrame.fromOrientation(
		rng:NextNumber() * TAU,
		rng:NextNumber() * TAU,
		rng:NextNumber() * TAU
	)
	part.Size = Vector3.one * rows.Size
	part.Color = look.Color
	part.Material = look.Material
	part.Transparency = look.Transparency
	part.CFrame = CFrame.new(at) * turn
	part.Parent = holder(rows)
	table.insert(active, {
		Part = part,
		Position = at,
		Velocity = velocity,
		Turn = turn,
		Born = os.clock(),
		FloorY = floorY,
		Resting = false,
	})
	if not stepConnection then
		stepConnection = RunService.Heartbeat:Connect(step)
	end
end

-- The top of the floor under `from`, as far down as a piece can fall in its Life, or nil over the void. This player's
-- character is never a floor, and nor is `also` (a crit's victim).
local function floorBelow(from: Vector3, rows: Rows, also: Instance?): number?
	local reach = rows.Speed * rows.Life + rows.Gravity * rows.Life * rows.Life / 2
	if reach <= 0 then
		return nil
	end
	local ignore: { Instance } = {}
	local character = player.Character
	if character then
		table.insert(ignore, character)
	end
	if also then
		table.insert(ignore, also)
	end
	floorParams.FilterDescendantsInstances = ignore
	local hit = workspace:Raycast(from, Vector3.new(0, -reach, 0), floorParams)
	return if hit then hit.Position.Y else nil
end

-- A block's chips look like the block (Shared.Blocks), or nil for an id it has no row for.
local function blockLook(blockId: string): Look?
	local def = Blocks[blockId]
	if not def then
		return nil
	end
	return { Color = def.Color, Material = def.Material, Transparency = def.Transparency or 0 }
end

-- Interact.OnMining: this frame of a timed break. The pacing is here, so ChipSeconds is the one clock.
local function onMining(position: Vector3, normal: Vector3, blockId: string)
	if not debrisOn() then
		return
	end
	local rows = GAMEPLAY.Debris
	local now = os.clock()
	if now - lastChipAt < rows.ChipSeconds then
		return
	end
	local look = blockLook(blockId)
	if not look then
		return
	end
	lastChipAt = now
	local at = position + normal * (rows.Size / 2) -- just out of the face
	local floorY = floorBelow(at, rows, nil)
	for _ = 1, count(rows.ChipPieces, rows) do
		local out = normal + rng:NextUnitVector() -- within a right angle of the face's normal
		local direction = if out.Magnitude > 0 then out.Unit else normal
		spawnPiece(rows, at, direction * (rows.Speed * rng:NextNumber()), look, floorY)
	end
end

-- Block_Changed: a broken block crumbles from inside where it stood (`position` is its centre).
local function onBlockChanged(kind: unknown, position: unknown, blockId: unknown)
	if
		not debrisOn()
		or kind ~= BREAK
		or typeof(position) ~= "Vector3"
		or type(blockId) ~= "string"
	then
		return
	end
	local look = blockLook(blockId)
	if not look then
		return
	end
	local rows = GAMEPLAY.Debris
	local within = math.max(0, (B - rows.Size) / 2) -- a piece starts wholly inside the block
	local floorY = floorBelow(position, rows, nil)
	for _ = 1, count(rows.BreakPieces, rows) do
		local offset = Vector3.new(
			rng:NextNumber(-within, within),
			rng:NextNumber(-within, within),
			rng:NextNumber(-within, within)
		)
		local direction = rng:NextUnitVector()
		local up = Vector3.new(direction.X, math.abs(direction.Y), direction.Z) -- anywhere but down
		spawnPiece(rows, position + offset, up * (rows.Speed * rng:NextNumber()), look, floorY)
	end
end

-- Combat_Hit: sparks at the victim's root when the server says the hit was critical.
local function onHit(
	victim: unknown,
	_kind: unknown,
	_armoured: unknown,
	_attacker: unknown,
	crit: unknown
)
	if not debrisOn() or crit ~= true or not (GAMEPLAY.Enabled and GAMEPLAY.Crit.Enabled) then
		return
	end
	if typeof(victim) ~= "Instance" or not victim:IsA("Model") then
		return
	end
	local root = victim:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") then
		return
	end
	local rows = GAMEPLAY.Debris
	local at = root.Position
	local floorY = floorBelow(at, rows, victim)
	local look: Look = { Color = rows.CritColor, Material = SPARK_MATERIAL, Transparency = 0 }
	for _ = 1, count(rows.CritPieces, rows) do
		spawnPiece(rows, at, rng:NextUnitVector() * rows.Speed, look, floorY)
	end
end

-- `interact` is Controllers.Interact. Idempotent.
function FeelFx.Init(interact: any)
	if initialized then
		return
	end
	initialized = true
	if debrisOn() then
		holder(GAMEPLAY.Debris)
	end
	if type(interact) == "table" and type(interact.OnMining) == "function" then
		interact.OnMining(onMining)
	else
		warn("[FeelFx] Interact has no OnMining: no mining chips")
	end
	if Theme.Polish.Enabled then
		Net.Get("Block_Changed").OnClientEvent:Connect(onBlockChanged)
		Net.Get("Combat_Hit").OnClientEvent:Connect(onHit)
	end
end

return FeelFx
