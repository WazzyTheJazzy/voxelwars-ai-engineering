--!strict
--[[
	BowService
	==========
	The bow as Minecraft has it: hold to draw, let go to shoot, and an arrow that flies (Config.Combat.Bow). Required
	only with Theme.Polish.Enabled, by CombatService, which hands it what it needs so the two need not require each
	other. Players come through the remotes and bots through CombatService, under the same rules.

	  Combat_BowDraw (drawing)   true starts the draw on this server's clock if the match is Playing, the sender is
	                             alive, a Kind Gun item is selected and the cooldown is ready. false ends a draw.
	  Combat_Shoot (direction)   means release (CombatService). Power comes from this server's clock alone.
	  character attribute BowDrawing   true while drawing; its one writer is here; every client reads it.

	An arrow is stepped on Heartbeat with a raycast from where it was to where it is now. It ignores the shooter,
	stops on anything solid, and passes through what a player can walk through. A character counts by whose it is,
	not by CanCollide, because limbs may have CanCollide off. A character who is dead or out of this match is passed.

	The shooter dying or leaving mid-flight: the arrow flies on and lands, and if it lands on someone it does nothing.
	Mode.OnShot and the default path both credit the shooter, and Murder Mystery's kills the shooter for an innocent,
	so a dead or absent shooter must not reach them. No free kill, and nothing for the rule to fall over.

	Clients: Combat_ArrowShot (id, shooter's character, origin, velocity), Combat_ArrowHit (id, position, stuck, how) when
	an arrow ends (stuck only in a block; how says what it ended on), Combat_ArrowsClear () at match end. MatchEvents
	"Arrow" is for the harnesses.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local BowFlight = require(Shared:WaitForChild("BowFlight"))
local Config = require(Shared:WaitForChild("Config"))
local Items = require(Shared:WaitForChild("Items"))
local Net = require(Shared:WaitForChild("Net"))
local Participant = require(script.Parent.Parent:WaitForChild("Participant"))
local MatchEvents = require(script.Parent:WaitForChild("MatchEvents"))
local StanceService = require(script.Parent:WaitForChild("StanceService"))

type Participant = Participant.Participant

export type Deps = {
	GetMatch: (Participant) -> any,
	GetSelected: (Participant) -> string?,
	LastShot: { [any]: number }, -- CombatService's own table: one cooldown, whichever path reads it
	Fire: (Participant, string, string, any?) -> (),
	Land: (any, Participant, Participant, string?) -> (),
}

type Draw = { Started: number, ItemId: string, Match: any, Character: Model }

type Arrow = {
	Id: number,
	Shooter: Participant,
	Match: any,
	ItemId: string,
	Origin: Vector3,
	Velocity: Vector3,
	Born: number,
	Last: Vector3,
	KillY: number,
	Passed: { Instance },
	Params: RaycastParams,
}

local BOW = Config.Combat.Bow
local DRAW_ATTRIBUTE = BOW.DrawAttribute
local HIT_BLOCK = "block"
local HIT_CHARACTER = "character"

local BowService = {}

local deps: Deps? = nil
local draws: { [any]: Draw } = {}
local arrows: { Arrow } = {}
local nextId = 0
local drawsStarted = 0
local shotRemote: RemoteEvent
local hitRemote: RemoteEvent
local clearRemote: RemoteEvent
local broken: { [string]: boolean } = {} -- a check's controls, each breaking one rule. Studio only.

local function endDraw(p: Participant, draw: Draw)
	draws[p] = nil
	draw.Character:SetAttribute(DRAW_ATTRIBUTE, nil)
	StanceService.SetDrawing(p, false)
end

-- Starts or ends a draw. Returns (ok, reason); reasons are fixed strings and are never sent to a client.
function BowService.Draw(p: Participant, drawing: boolean): (boolean, string)
	local current = draws[p]
	if not drawing then
		if current then
			endDraw(p, current)
		end
		return true, "cancel"
	end
	if current then
		return true, "drawing"
	end
	local h = deps
	if not h then
		return false, "state"
	end
	local match = h.GetMatch(p)
	if not match or match.State ~= "Playing" or not match:IsAlive(p) then
		return false, "state"
	end
	local itemId = h.GetSelected(p)
	local item = if itemId then Items[itemId] else nil
	if not itemId or not item or item.Kind ~= "Gun" then
		return false, "noitem"
	end
	local now = os.clock()
	if
		now - (h.LastShot[p] or -math.huge)
		< (item.Cooldown or 1) - Config.Remote.ShotCooldownSlack
	then
		return false, "cooldown"
	end
	local character = Participant.Character(p)
	if not character or not Participant.Humanoid(p) then
		return false, "state"
	end
	draws[p] = { Started = now, ItemId = itemId, Match = match, Character = character }
	drawsStarted += 1
	character:SetAttribute(DRAW_ATTRIBUTE, true)
	StanceService.SetDrawing(p, true)
	return true, "draw"
end

-- How long this draw has been held on this server's clock, or nil with no draw.
function BowService.Held(p: Participant): number?
	local draw = draws[p]
	return if draw then os.clock() - draw.Started else nil
end

local function toMatch(match: any, remote: RemoteEvent, ...: any)
	local h = deps
	if not h then
		return
	end
	for _, p in match.Players do
		if Participant.IsPlayer(p) and h.GetMatch(p) == match then
			Participant.FireClient(remote, p, ...)
		end
	end
end

local function launch(
	match: any,
	shooter: Participant,
	character: Model,
	origin: Vector3,
	direction: Vector3,
	itemId: string,
	held: number
)
	local power = BowFlight.Power(held)
	local velocity = direction * (power * BowFlight.Speed)
	local passed: { Instance } = if broken.HitShooter then {} else { character }
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.RespectCanCollide = broken.RespectCollide == true
	params.FilterDescendantsInstances = passed
	nextId += 1
	table.insert(arrows, {
		Id = nextId,
		Shooter = shooter,
		Match = match,
		ItemId = itemId,
		Origin = origin,
		Velocity = velocity,
		Born = os.clock(),
		Last = origin,
		KillY = match.Arena.Origin.Y - Config.VoidDepth,
		Passed = passed,
		Params = params,
	})
	toMatch(match, shotRemote, nextId, character, origin, velocity)
	MatchEvents.Fire("Arrow", {
		phase = "shot",
		id = nextId,
		actor = shooter,
		held = held,
		power = power,
		origin = origin,
		velocity = velocity,
	})
end

-- On this path Combat_Shoot means let go. The button is up, so the draw ends whatever comes of the shot.
function BowService.Release(shooter: Participant, direction: Vector3): (boolean, string)
	local h = deps
	local draw = draws[shooter]
	if not h or not draw then
		return false, "nodraw"
	end
	endDraw(shooter, draw)
	local match = h.GetMatch(shooter)
	if match ~= draw.Match or match.State ~= "Playing" or not match:IsAlive(shooter) then
		return false, "state"
	end
	if h.GetSelected(shooter) ~= draw.ItemId then
		return false, "noitem"
	end
	local now = os.clock()
	local held = now - draw.Started
	if held < BOW.MinDrawSeconds then
		return false, "early"
	end
	local character = Participant.Character(shooter)
	local head = Participant.Head(shooter)
	if character ~= draw.Character or not character or not head then
		return false, "state"
	end
	h.LastShot[shooter] = now
	launch(match, shooter, character, head.Position, direction, draw.ItemId, held)
	return true, "release"
end

-- Whose character this part belongs to, however deep in it the part sits.
local function ownerOf(part: Instance): (Participant?, Model?)
	local model = part:FindFirstAncestorOfClass("Model")
	while model do
		local who = Participant.FromCharacter(model)
		if who then
			return who, model
		end
		model = model:FindFirstAncestorOfClass("Model")
	end
	return nil, nil
end

-- What the arrow meets first on its way from `from` to `to`.
local function cast(
	arrow: Arrow,
	h: Deps,
	from: Vector3,
	to: Vector3
): (string?, Vector3?, any, string?)
	local start = from
	for _ = 0, BOW.MaxPassThrough do
		local result = workspace:Raycast(start, to - start, arrow.Params)
		if not result then
			return nil, nil, nil, nil
		end
		local part = result.Instance
		local who, model = ownerOf(part)
		if who then
			if
				(who ~= arrow.Shooter or broken.HitShooter)
				and h.GetMatch(who) == arrow.Match
				and arrow.Match:IsAlive(who)
			then
				return HIT_CHARACTER, result.Position, who, part.Name
			end
		elseif part.CanCollide then
			return HIT_BLOCK, result.Position, nil, part.Name
		end
		-- Through it, for the rest of this flight: the raycast would only find it again.
		table.insert(arrow.Passed, model or part)
		arrow.Params.FilterDescendantsInstances = arrow.Passed
		start = result.Position
	end
	return nil, nil, nil, nil
end

local function finish(arrow: Arrow, position: Vector3, how: string, victim: any?, part: string?)
	toMatch(arrow.Match, hitRemote, arrow.Id, position, how == HIT_BLOCK, how)
	MatchEvents.Fire("Arrow", {
		phase = "end",
		id = arrow.Id,
		actor = arrow.Shooter,
		how = how,
		victim = victim,
		part = part,
		position = position,
		seconds = os.clock() - arrow.Born,
	})
end

local function fireResult(arrow: Arrow, h: Deps, result: string, victim: any?)
	if Participant.IsPresent(arrow.Shooter) then
		h.Fire(arrow.Shooter, "Shoot", result, victim)
	end
end

-- One step. True while the arrow is still in the air.
local function stepArrow(arrow: Arrow, h: Deps, now: number): boolean
	local match = arrow.Match
	if match.State ~= "Playing" and not broken.KeepAtEnd then
		finish(arrow, arrow.Last, "matchend")
		fireResult(arrow, h, "miss")
		return false
	end
	local t = now - arrow.Born
	if t >= BOW.ArrowLifeSeconds then
		finish(arrow, arrow.Last, "life")
		fireResult(arrow, h, "miss")
		return false
	end
	local position = BowFlight.Position(arrow.Origin, arrow.Velocity, t)
	local how, where, victim, part = cast(arrow, h, arrow.Last, position)
	if how == HIT_CHARACTER and where then
		local shooter = arrow.Shooter
		if
			not broken.NoShooterCheck
			and (h.GetMatch(shooter) ~= match or not match:IsAlive(shooter))
		then
			finish(arrow, where, "noshooter", victim)
			fireResult(arrow, h, "miss")
			return false
		end
		finish(arrow, where, how, victim, part)
		-- On its own thread: a mode's rule that throws must not take every other arrow with it.
		task.spawn(h.Land, match, shooter, victim, arrow.ItemId)
		fireResult(arrow, h, "ok", victim)
		return false
	elseif how == HIT_BLOCK and where then
		finish(arrow, where, how, nil, part)
		fireResult(arrow, h, "miss")
		return false
	end
	if position.Y < arrow.KillY then
		finish(arrow, position, "void")
		fireResult(arrow, h, "miss")
		return false
	end
	arrow.Last = position
	return true
end

local function stepDraws(h: Deps, now: number)
	for p, draw in draws do
		local match = draw.Match
		if
			h.GetMatch(p) ~= match
			or match.State ~= "Playing"
			or not match:IsAlive(p)
			or h.GetSelected(p) ~= draw.ItemId
			or Participant.Character(p) ~= draw.Character
			or not Participant.Humanoid(p)
			or (Participant.IsBot(p) and now - draw.Started > BOW.BotHoldMaxSeconds)
		then
			endDraw(p, draw)
		end
	end
end

local function step()
	local h = deps
	if not h then
		return
	end
	local now = os.clock()
	stepDraws(h, now)
	for index = #arrows, 1, -1 do
		local arrow = arrows[index]
		-- Out of the list first: nothing a step does can leave it to run again next frame.
		table.remove(arrows, index)
		if stepArrow(arrow, h, now) then
			table.insert(arrows, index, arrow)
		end
	end
end

-- A check's control, on the real path. Studio only.
function BowService._Break(name: string, on: boolean)
	if RunService:IsStudio() then
		broken[name] = if on then true else nil
	end
end

-- What a check can read.
function BowService.Debug(): { [string]: any }
	local drawing = 0
	for _ in draws do
		drawing += 1
	end
	local flying = {}
	for _, arrow in arrows do
		table.insert(flying, { id = arrow.Id, position = arrow.Last, velocity = arrow.Velocity })
	end
	return { drawing = drawing, arrows = #arrows, started = drawsStarted, flying = flying }
end

function BowService.Init(given: Deps)
	if deps then
		return
	end
	deps = given
	shotRemote = Net.Get("Combat_ArrowShot")
	hitRemote = Net.Get("Combat_ArrowHit")
	clearRemote = Net.Get("Combat_ArrowsClear")
	RunService.Heartbeat:Connect(step)
	MatchEvents.Connect("MatchEnded", function(event)
		if not broken.KeepAtEnd then
			toMatch(event.match, clearRemote)
		end
	end)
	Participant.OnRemoving(function(p)
		local draw = draws[p]
		if draw then
			endDraw(p, draw)
		end
	end)
end

return BowService
