--!strict
--[[
	Brains.Hub
	==========
	Idle stroll for hub bots: walk to a random HubWaypoint (not the current
	one), pause PauseMin..PauseMax seconds when arrived or stuck, repeat. It
	never calls a combat, voxel, shop or meta service.
	With Theme.Polish.Enabled (Config.Meta.Hub.World.HubWalks) a bot starts only a walk Bots.HubWalks found open: from
	the waypoint it stands at to another, tested again from where it really stopped, or, standing at none (just spawned,
	or pushed more than ResyncStuds off its walk), to the nearest waypoint it reaches straight. Stuck, it goes back the
	way it came when that is clear from where it stands, else to the nearest other waypoint it reaches straight. With
	nowhere open it waits and looks again. A walk counts as stuck only past its own time (World.HubWalks.WalkTime*),
	not a match's Bots.MoveTimeoutSeconds. With the switch off it is exactly the stroll above. With Config.MapFit on, a
	walk counts as stuck only once it has also not closed HubProgressStuds on its goal for WalkTimeSlack
	(HUB-WALLCLOCK-STUCK; scratchpad r4wb/contract.md section 10). In Studio it counts what it did, for C121's live run
	(_Stats).
]]

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local BotNav = require(script.Parent.Parent:WaitForChild("BotNav"))
local Participant = require(script.Parent.Parent.Parent:WaitForChild("Participant"))

local HUB_BOTS = Config.Meta.HubBots
local WAYPOINT_TAG = "HubWaypoint"
local WORLD = (Config.Meta.Hub :: { [string]: any }).World
local WALKS: { [string]: any }? = if WORLD then WORLD.HubWalks else nil
local HubWalks = if WALKS
	then require(script.Parent.Parent:WaitForChild("HubWalks")) :: any
	else nil
local IS_STUDIO = RunService:IsStudio()
local STUDIO_LOG_MAX = 200 -- Studio only: how many walks and turns _Stats keeps

type Note = { Kind: string, From: Vector3, To: BasePart? }

local Hub = {}

local function pickWaypoint(bot: any, current: Instance?): BasePart?
	local options: { BasePart } = {}
	for _, inst in CollectionService:GetTagged(WAYPOINT_TAG) do
		if inst ~= current and inst:IsA("BasePart") then
			table.insert(options, inst)
		end
	end
	if #options == 0 then
		return nil
	end
	return options[bot.Rng:NextInteger(1, #options)]
end

-- ─── Theme.Polish: open walks only ─────────────────────────────────────────

-- One of the waypoints a bot at `from` can walk to straight, at random; nil when there is none. With `position`,
-- only walks that are clear from where the bot really stands (HubWalks.Options).
local function pickOpen(rng: Random, from: BasePart, position: Vector3?): BasePart?
	local options: { BasePart } = HubWalks.Options(from, position)
	if #options == 0 then
		return nil
	end
	return options[rng:NextInteger(1, #options)]
end

-- The next walk for a bot that counts as at waypoint `at` (or at none) and stands at `position`: an open walk from
-- `at` that is clear from `position` too, else the nearest other waypoint it reaches straight from `position`.
-- Returns the goal and the waypoint the walk starts from (nil for a walk from no waypoint).
local function chooseWalk(rng: Random, at: BasePart?, position: Vector3): (BasePart?, BasePart?)
	if at and at.Parent then
		local goal = pickOpen(rng, at, position)
		if goal then
			return goal, at
		end
	end
	return HubWalks.NearestClear(position, at), nil
end

-- How far `point` is off the walk from `from` to `to`, across the ground.
local function offWalk(point: Vector3, from: Vector3, to: Vector3): number
	local start = Vector3.new(from.X, 0, from.Z)
	local line = Vector3.new(to.X, 0, to.Z) - start
	local out = Vector3.new(point.X, 0, point.Z) - start
	local length = line:Dot(line)
	local share = if length > 0 then math.clamp(out:Dot(line) / length, 0, 1) else 0
	return (out - line * share).Magnitude
end

local function pause(brain: any, ctx: { [string]: any })
	brain.HubPauseUntil = ctx.now + ctx.rng:NextNumber(HUB_BOTS.PauseMin, HUB_BOTS.PauseMax)
end

-- Studio only: what the open-walks path did (walks started, turns when stuck, resyncs, nowhere to go).
local studioCounts: { [string]: number } = { walk = 0, stuck = 0, resync = 0, nowhere = 0 }
local studioLog: { Note } = {}

local function note(kind: string, from: Vector3, to: BasePart?)
	if not IS_STUDIO then
		return
	end
	studioCounts[kind] += 1
	if #studioLog < STUDIO_LOG_MAX then
		table.insert(studioLog, { Kind = kind, From = from, To = to })
	end
end

-- brain.HubAt: the waypoint this walk started from (nil when it started from none); brain.HubFrom: where it started.
local function tickOpenWalks(bot: any, ctx: { [string]: any })
	local brain = bot.Brain
	local root = Participant.Root(bot)
	if not root then
		return
	end
	local now: number = ctx.now
	if brain.HubPauseUntil and now < brain.HubPauseUntil then
		return
	end
	local walks = WALKS :: { [string]: any }
	local goal: BasePart? = brain.HubGoal
	if
		goal
		and (
			not goal.Parent
			or typeof(brain.HubFrom) ~= "Vector3"
			or offWalk(root.Position, brain.HubFrom, goal.Position) > walks.ResyncStuds
		)
	then
		-- Its walk is gone, or it was pushed off it: it chooses again from where it stands.
		note("resync", root.Position, goal)
		BotNav.Stop(bot)
		goal = nil
		brain.HubAt = nil
	end
	if not goal then
		goal, brain.HubAt = chooseWalk(bot.Rng, brain.HubAt, root.Position)
		brain.HubGoal = goal
		brain.HubFrom = root.Position
		brain.HubDeadline = nil
		brain.Stuck = false -- a new walk: BotNav's flag, if any, was the old walk's
		if not goal then
			note("nowhere", root.Position, nil)
			pause(brain, ctx) -- nowhere open from here: it waits, then looks again
			return
		end
		note("walk", root.Position, goal)
	end
	local target = (goal :: BasePart).Position
	local flat = Vector3.new(target.X - root.Position.X, 0, target.Z - root.Position.Z)
	if flat.Magnitude <= Config.Bots.ArriveDistance then
		BotNav.Stop(bot)
		brain.Stuck = false
		pause(brain, ctx)
		-- It stopped up to ArriveDistance short of the waypoint: the next walk is tested from here.
		brain.HubGoal, brain.HubAt = chooseWalk(bot.Rng, goal, root.Position)
		brain.HubFrom = root.Position
		brain.HubDeadline = nil
		if brain.HubGoal then
			note("walk", root.Position, brain.HubGoal)
		end
		return
	end
	-- HUB-WALLCLOCK-STUCK (Release 4 Wave B, Config.MapFit; scratchpad r4wb/contract.md section 10): with the switch on,
	-- a walk that closed HubProgressStuds on its goal within WalkTimeSlack is still going, however far the server's
	-- physics runs behind the clock. Off, the rule is the one before it.
	local fit = Config.MapFit
	local progressing = false
	if fit.Enabled then
		local left = flat.Magnitude
		if
			brain.HubProgressGoal ~= goal
			or brain.HubProgressFrom ~= brain.HubFrom
			or type(brain.HubBest) ~= "number"
		then
			-- a new walk: its goal or its start changed
			brain.HubProgressGoal, brain.HubProgressFrom = goal, brain.HubFrom
			brain.HubBest, brain.HubProgressAt = left, now
		elseif left <= brain.HubBest - fit.HubProgressStuds then
			brain.HubBest, brain.HubProgressAt = left, now
		end
		progressing = now - brain.HubProgressAt < walks.WalkTimeSlack
	end
	if brain.Stuck and (now < (brain.HubDeadline or 0) or progressing) then
		-- BotNav flags a walk stuck after a match's MoveTimeoutSeconds; a hub walk has its own time (HubDeadline).
		brain.Stuck = false
	end
	if brain.Stuck then
		note("stuck", brain.HubFrom, goal)
		BotNav.Stop(bot)
		brain.Stuck = false
		pause(brain, ctx)
		local came: BasePart? = brain.HubAt
		if came and came.Parent and HubWalks.ClearFrom(root.Position, came) then
			-- Back the way it came, when that is clear from where it stands.
			brain.HubAt, brain.HubGoal = goal, came
		else
			-- Else, and on a first walk: the nearest other waypoint it reaches straight from here, never the one
			-- it stuck on, so a blocker the box test cannot see is not walked into again and again.
			brain.HubAt, brain.HubGoal = nil, HubWalks.NearestClear(root.Position, goal)
		end
		brain.HubFrom = root.Position
		brain.HubDeadline = nil
		if brain.HubGoal then
			note("walk", root.Position, brain.HubGoal)
		end
		return
	end
	if not brain.HubDeadline then
		-- Its own time, counted from its first step (a pause may come first): its length at the hub bots' speed.
		local start = brain.HubFrom :: Vector3
		local length = Vector3.new(target.X - start.X, 0, target.Z - start.Z).Magnitude
		brain.HubDeadline = now
			+ length / HUB_BOTS.WalkSpeed * walks.WalkTimeFactor
			+ walks.WalkTimeSlack
	end
	BotNav.MoveTo(bot, target)
end

function Hub.Tick(bot: any, ctx: { [string]: any })
	if HubWalks then
		tickOpenWalks(bot, ctx)
		return
	end
	local brain = bot.Brain
	local root = Participant.Root(bot)
	if not root then
		return
	end
	local now: number = ctx.now
	if brain.HubPauseUntil and now < brain.HubPauseUntil then
		return
	end
	local goal: BasePart? = brain.HubGoal
	if not goal or not goal.Parent then
		goal = pickWaypoint(bot, nil)
		brain.HubGoal = goal
		if not goal then
			return
		end
	end
	local target = (goal :: BasePart).Position
	local flat = Vector3.new(target.X - root.Position.X, 0, target.Z - root.Position.Z)
	if flat.Magnitude <= Config.Bots.ArriveDistance or brain.Stuck then
		BotNav.Stop(bot)
		brain.Stuck = false
		brain.HubPauseUntil = now + ctx.rng:NextNumber(HUB_BOTS.PauseMin, HUB_BOTS.PauseMax)
		brain.HubGoal = pickWaypoint(bot, goal)
		return
	end
	BotNav.MoveTo(bot, target)
end

-- A check's question: the waypoint a bot standing at `from` chooses next with this Random. It changes nothing.
function Hub._PickFrom(from: BasePart, rng: Random): BasePart?
	assert(IS_STUDIO, "Brains.Hub._PickFrom is Studio only")
	if HubWalks then
		return pickOpen(rng, from)
	end
	return pickWaypoint({ Rng = rng }, from)
end

-- Studio only: the counts and the walks the open-walks path noted since the last clear; `clear` starts them afresh.
function Hub._Stats(clear: boolean?): ({ [string]: number }, { Note })
	assert(IS_STUDIO, "Brains.Hub._Stats is Studio only")
	local counts, log = table.clone(studioCounts), table.clone(studioLog)
	if clear then
		for kind in studioCounts do
			studioCounts[kind] = 0
		end
		table.clear(studioLog)
	end
	return counts, log
end

return Hub
