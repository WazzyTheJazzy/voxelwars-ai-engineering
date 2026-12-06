--!strict
-- TractorPullService: the Tractor Pull on the server (architecture-v2-drop5 A3, A5; Drop 5.1,
-- report 239 sections 4.2, 4.4 and 4.6; report 240). It owns the three pull lanes, each round's
-- pedal-state simulation and its one result. It registers with FairRoundService (kinds { "Pedal" }),
-- which runs Fair_Start, Fair_Input and Fair_Leave in the Data Flow's order and calls canStart,
-- begin, input and abandon; nothing else reaches them. A result goes through
-- FairCardService.recordResult, then FairRoundService.endRound.
--
-- Drop 5.1's switch: while the pull's Content.FairGames row is not enabled (Balance.Fair.Drop51Open
-- false, a dark server), init returns at once: no registration, no Heartbeat, no attribute and no
-- warning. Open, init resolves Workspace.Map.Countryside.Near.PullLanes and, by exact path, its
-- ChalkLines' Lane1Start..Lane3Start (tag GameStart, GameId "pull", Lane k) and Lane1Exit..Lane3Exit;
-- a missing piece keeps the pull shut with one warning, and init never throws.
--
-- A round (A5). canStart asks only that a lane is free (FairRoundService already found a GameStart
-- mark within the row's reachStuds); begin takes the mark's lane when it is free, else the free lane
-- whose Lane<k>Start is nearest the player on the ground (x and z only: the marks stand 4 studs up,
-- report 241). A round is Pull.Pulls pulls, the k-th with k pumpkins on the sled. Pull 1's GO comes
-- Pull.CountdownSeconds after begin, each later pull's Pull.ResetSeconds after the last one ends; a
-- pull ends at Pull.FullPullFt (a full pull) or Pull.PullSeconds after its GO. The pedal is a state:
-- each Fair_Input Pedal (1 held, 0 let go) that changes it is kept at its server stamp
-- (FairRoundService's workspace:GetServerTimeNow()), and the same state again changes nothing. A pull
-- starts with the pedal as it stood at its GO and runs FairRules.pullAdvance on its own grid from
-- GO, the band Pull.GraceShare wider on each side than the drawn one, so its mark depends only on
-- when the pedal changed: the tick (Fair.TickSeconds, never two at once) never moves it. After pull
-- 3 the result is recordResult(player, "pull", { tier = the heaviest load pulled the whole way, 0-3,
-- best = the round's whole feet, 0-150, shown = the same feet }), then endRound, then the lane frees
-- and the Pull* attributes go. abandon (Fair_Leave, a respawn, a leave, the fair closing) frees the
-- lane and records nothing; a player gone from Players frees it with no result. The finale pause
-- refuses starts only: a round under way finishes.
--
-- The backup release (A3; FairRoundService leaves it to the game, which knows the lane): the client
-- releases its rider onto Lane<k>Exit when the result card closes. Once that card's longest stay is
-- over (Fair.ResultAfterSeconds + Fair.ResultTimeoutSeconds after the round's end), a rider still
-- within Pull.ReleaseStillStuds of where the round left it, inside its lane's swept box (on the
-- ground, Pull.SweptStuds down the lane from Lane<k>Start and Pull.SweptHalfStuds either side of its
-- line) and more than Fair.ExitPivotBeyondStuds from Lane<k>Exit, in no round, is pivoted onto the
-- exit, lifted by its HipHeight and half its root, facing +X. A player who walked off is never moved.
--
-- Attributes (this module is their one writer, each written on change; times are
-- workspace:GetServerTimeNow()): on each player in a round PullLane (1-3), PullLoad (the pull's
-- pumpkins, 1-3), PullStartsAt (that pull's GO; from the end of a pull it is the next pull's),
-- PullFt (that pull's feet floored to a tenth, every Fair.PublishSeconds; during a reset it holds the
-- last pull's final feet until the next GO) and PullStallUntil (when the wheel spin ends; 0 for
-- none); report 239b ruling 1: PullNeedle (the run's needle at its last grid step, in hundredths)
-- and PullNeedleAt (that step's server time), with PullFt every Fair.PublishSeconds and at once when
-- a wheel spin starts (0 and the GO at each GO), so the client's dial carries the server's needle
-- forward instead of drifting from it under jitter; on PullLanes, LanePrefix .. k .. UserId for
-- each lane (0 when free) while the fair is open, none while it is closed. Every path refuses
-- unless FairCardService.isOpen(). Studio only:
-- dev("Pull") answers the lanes as JSON, dev("Pull", "Hold", k) marks lane k taken by a ghost
-- (GHOST_USER_ID) and dev("Pull", "Free") frees every ghost.

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local FairRules = require(ReplicatedStorage.Shared.FairRules)
local FairCardService = require(script.Parent.FairCardService)
local FairRoundService = require(script.Parent.FairRoundService)

type PedalEvent = FairRules.PedalEvent
type PullRun = FairRules.PullRun

-- A lane as the world-builder marked it.
type LaneMark = {
	start: Instance, -- Lane<k>Start, its GameStart mark (GameId "pull", Lane k)
	exit: Instance, -- Lane<k>Exit, where its rider is released
}

-- A pedal change at its server stamp.
type PedalChange = { at: number, held: boolean }

-- A player's round on a lane.
type Round = {
	player: Player,
	lane: number,
	held: boolean, -- the pedal as last received
	changes: { PedalChange }, -- every pedal change this round, in order
	load: number, -- the pull now, or the next one while the sled waits (1..Pull.Pulls)
	startsAt: number, -- that pull's GO
	run: PullRun?, -- the pull on its grid; nil until its GO
	events: { PedalEvent }, -- the run's pedal changes on its clock, in order
	feet: { [number]: number }, -- each finished pull's feet, by load
	full: { [number]: boolean }, -- whether each finished pull was a full pull, by load
	finishedAt: number?, -- review 248 #1: pull 3's end; the round finishes on the next tick
}

-- A rider waiting for the backup release: its lane, when it is due and where the round left it.
type Release = { lane: number, at: number, from: Vector3 }

local Attr = Content.Attributes
local Fair = Balance.Fair
local Pull = Balance.Pull

local GAME_ID = "pull"
local PEDAL_KIND = "Pedal"
local PEDAL_HELD = 1 -- Fair_Input's Pedal value while held (0: let go)
local NO_OPTION = 0 -- Fair_Start's option for every game but the kite
local NO_USER = 0
local NO_TIME = 0 -- PullStallUntil with no wheel spin
local GHOST_USER_ID = -999 -- Studio's dev Hold: a lane taken by no player (test players are -1..-8)
local TENTHS = 10 -- PullFt is floored to a tenth of a foot
local TENTH_EPSILON = 1e-6 -- feet that are a whole tenth in decimals floor to it
local HUNDREDTHS = 100 -- PullNeedle is rounded to a hundredth (report 239b ruling 1)
local HALF = 0.5
local PULL_LANES_PATH = { "Map", "Countryside", "Near", "PullLanes" }
local CHALK_LINES_NAME = "ChalkLines"
local LANE_START_NAME = "Lane%dStart" -- the world-builder's lane marks under ChalkLines
local LANE_EXIT_NAME = "Lane%dExit"
local ROOT_NAME = "HumanoidRootPart"
local DEV = table.freeze({ Pull = "Pull", Hold = "Hold", Free = "Free" })
-- The player attributes a round writes (this module is their one writer).
local ROUND_ATTRIBUTES = table.freeze({
	Attr.PullLane,
	Attr.PullLoad,
	Attr.PullFt,
	Attr.PullStartsAt,
	Attr.PullStallUntil,
	Attr.PullNeedle,
	Attr.PullNeedleAt,
})
-- canStart's reasons: FairRoundService refuses silently, so these serve its logs and the drills.
local REASON = table.freeze({
	Unavailable = "unavailable",
	Closed = "closed",
	Paused = "paused",
	Option = "option",
	Running = "running",
	Full = "full",
})

local TractorPullService = {}

local _initialized = false
local _enabled = false -- the pull's FairGames row is enabled (Drop 5.1 open)
local _ready = false
local _lanesFolder: Instance? = nil -- Workspace.Map.Countryside.Near.PullLanes
local _marks: { [number]: LaneMark } = {} -- by lane
local _rounds: { [number]: Round } = {} -- by lane
local _ghosts: { [number]: boolean } = {} -- Studio only: lanes held by dev Hold
local _byPlayer: { [Player]: Round } = {}
local _releases: { [Player]: Release } = {}
local _published = false -- whether PullLanes carries the open fair's lane attributes
local _steps = 0 -- the grid steps of a whole pull (FairRules.pullSteps), set at init
local _tickAccumulator = 0
local _stepping = false
local _lastPublishAt = -math.huge
local _warned: { [string]: boolean } = {}

-- Helpers -----------------------------------------------------------------------------------------

local function warnOnce(key: string, message: string)
	if _warned[key] then
		return
	end
	_warned[key] = true
	warn("TractorPullService: " .. message)
end

local function setAttr(instance: Instance, name: string, value: any)
	if instance:GetAttribute(name) ~= value then
		instance:SetAttribute(name, value)
	end
end

local function serverNow(): number
	return workspace:GetServerTimeNow()
end

-- Feet floored to a tenth, as PullFt carries them.
local function tenths(ft: number): number
	return math.floor(ft * TENTHS + TENTH_EPSILON) / TENTHS
end

local function laneAttribute(lane: number): string
	return Attr.LanePrefix .. lane .. Attr.UserId
end

-- An Attachment's or a part's world position; nil for anything else.
local function markPosition(mark: Instance): Vector3?
	if mark:IsA("Attachment") then
		return mark.WorldPosition
	elseif mark:IsA("BasePart") then
		return mark.Position
	end
	return nil
end

-- The distance on the ground (x and z only).
local function flatDistance(a: Vector3, b: Vector3): number
	return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
end

local function rootOf(player: Player): BasePart?
	local character = player.Character
	local root = if character then character:FindFirstChild(ROOT_NAME) else nil
	if root and root:IsA("BasePart") then
		return root
	end
	return nil
end

-- The other services, inside pcall: a failure there warns once and never stops the lanes.
local function endRound(player: Player)
	local ok, err = pcall(FairRoundService.endRound, player, GAME_ID)
	if not ok then
		warnOnce("endRound", "FairRoundService.endRound failed: " .. tostring(err))
	end
end

local function record(player: Player, tier: number, feet: number)
	local ok, err = pcall(FairCardService.recordResult, player, GAME_ID, {
		tier = tier,
		best = feet,
		shown = feet,
	})
	if not ok then
		warnOnce("recordResult", "FairCardService.recordResult failed: " .. tostring(err))
	end
end

-- The lanes ---------------------------------------------------------------------------------------

local function laneFree(lane: number): boolean
	return _marks[lane] ~= nil and _rounds[lane] == nil and not _ghosts[lane]
end

local function anyLaneFree(): boolean
	for lane = 1, Pull.Lanes do
		if laneFree(lane) then
			return true
		end
	end
	return false
end

-- The mark's lane (its Lane attribute) when that lane is free, else the free lane whose start is
-- nearest the player on the ground; nil when every lane is taken.
local function laneFor(player: Player, mark: Instance): number?
	local marked = mark:GetAttribute(Attr.LanePrefix)
	if typeof(marked) == "number" then
		local lane = _marks[marked]
		if lane and lane.start == mark and laneFree(marked) then
			return marked
		end
	end
	local root = rootOf(player)
	local from = if root then root.Position else markPosition(mark)
	local nearest: number? = nil
	local nearestDistance = math.huge
	for lane = 1, Pull.Lanes do
		local laneMark = _marks[lane]
		local at = if laneMark then markPosition(laneMark.start) else nil
		if at and from and laneFree(lane) then
			local distance = flatDistance(at, from)
			if distance < nearestDistance then
				nearest = lane
				nearestDistance = distance
			end
		end
	end
	return nearest
end

-- The open fair's lane attributes on PullLanes: a round's UserId, a ghost's, or 0.
local function publishLanes()
	local folder = _lanesFolder
	if folder == nil then
		return
	end
	_published = true
	for lane = 1, Pull.Lanes do
		local round = _rounds[lane]
		local userId = NO_USER
		if round then
			userId = round.player.UserId
		elseif _ghosts[lane] then
			userId = GHOST_USER_ID
		end
		setAttr(folder, laneAttribute(lane), userId)
	end
end

-- The closed fair: PullLanes carries none of the lane attributes.
local function unpublishLanes()
	local folder = _lanesFolder
	if folder == nil or not _published then
		return
	end
	_published = false
	for lane = 1, Pull.Lanes do
		setAttr(folder, laneAttribute(lane), nil)
	end
end

-- Rounds ------------------------------------------------------------------------------------------

-- When the run's last wheel spin ends on server time (0 for none).
local function stallUntil(round: Round): number
	local run = round.run
	if run == nil or run.stallUntil <= 0 then
		return NO_TIME
	end
	return round.startsAt + run.stallUntil
end

-- Report 239b ruling 1: the run's needle at its last grid step, rounded to a hundredth
-- (PullNeedle), and that step's server time (PullNeedleAt).
local function publishNeedle(round: Round)
	local run = round.run
	if run == nil then
		return
	end
	local needle = math.floor(run.state.needle * HUNDREDTHS + HALF) / HUNDREDTHS
	setAttr(round.player, Attr.PullNeedle, needle)
	setAttr(round.player, Attr.PullNeedleAt, round.startsAt + run.step * Pull.StepSeconds)
end

-- The player's round attributes: the lane, the pull, its GO and the wheel spin's end, and the
-- feet when withFeet (PullFt: the run's feet; before a run it keeps the last pull's) with the
-- needle (PullNeedle and PullNeedleAt, report 239b ruling 1).
local function publishRound(round: Round, withFeet: boolean)
	local player = round.player
	if player.Parent ~= Players then
		return
	end
	setAttr(player, Attr.PullLane, round.lane)
	setAttr(player, Attr.PullLoad, round.load)
	setAttr(player, Attr.PullStartsAt, round.startsAt)
	setAttr(player, Attr.PullStallUntil, stallUntil(round))
	local run = round.run
	if withFeet and run then
		setAttr(player, Attr.PullFt, tenths(run.state.ft))
		publishNeedle(round)
	end
end

local function clearRoundAttributes(player: Player)
	for _, name in ROUND_ATTRIBUTES do
		setAttr(player, name, nil)
	end
end

-- The round leaves its lane and its player's attributes go.
local function closeRound(round: Round)
	if _rounds[round.lane] == round then
		_rounds[round.lane] = nil
	end
	local player = round.player
	if _byPlayer[player] == round then
		_byPlayer[player] = nil
	end
	if player.Parent == Players then
		clearRoundAttributes(player)
	end
end

-- The pull's GO has passed: its run starts with the pedal as it stood at GO, and the changes
-- since then go on its clock.
local function startRun(round: Round)
	local held = false
	local events: { PedalEvent } = {}
	for _, change in round.changes do
		if change.at < round.startsAt then
			held = change.held
		else
			table.insert(events, { at = change.at - round.startsAt, held = change.held })
		end
	end
	round.events = events
	round.run = FairRules.pullRunStart(round.load, held)
	setAttr(round.player, Attr.PullFt, 0)
	setAttr(round.player, Attr.PullNeedle, 0) -- report 239b ruling 1: the needle at rest at GO
	setAttr(round.player, Attr.PullNeedleAt, round.startsAt)
end

-- Pull 3 is over: the result, the round's end, then the lane frees and the rider waits for the
-- backup release.
local function finishRound(round: Round, endedAt: number)
	local player = round.player
	local tier, feet = FairRules.pullMarks(round.full, round.feet)
	if player.Parent == Players then
		record(player, tier, feet)
		endRound(player)
	end
	closeRound(round)
	local root = if player.Parent == Players then rootOf(player) else nil
	if root then
		_releases[player] = {
			lane = round.lane,
			at = endedAt + Fair.ResultAfterSeconds + Fair.ResultTimeoutSeconds,
			from = root.Position,
		}
	end
end

-- The run's pull is over: its feet and full pull are kept and PullFt shows its final feet; then
-- the next pull waits its reset, or after pull 3 the round finishes on the next tick (review 248
-- #1: closeRound clears every Pull* attribute, so pull 3's final feet and needle go out a tick
-- before it and the client sees that pull end, its full pull's moment and its feet included).
local function finishRun(round: Round)
	local run = round.run
	if run == nil then
		return
	end
	local endedAt = round.startsAt + run.step * Pull.StepSeconds
	round.feet[round.load] = run.state.ft
	round.full[round.load] = run.state.full
	setAttr(round.player, Attr.PullFt, tenths(run.state.ft))
	if round.load >= Pull.Pulls then
		publishNeedle(round)
		round.finishedAt = endedAt
		return
	end
	round.load += 1
	round.startsAt = endedAt + Pull.ResetSeconds
	round.run = nil
	round.events = {}
	publishRound(round, false)
end

-- The round to server time now: a waiting pull starts once its GO passes, a running one steps to
-- now on its grid, and each pull that is over is finished (a late tick finishes several); a round
-- whose pull 3 is over finishes on the tick after that pull's final feet went out (review 248 #1).
local function advance(round: Round, now: number)
	for _ = 1, Pull.Pulls + 1 do
		if _byPlayer[round.player] ~= round then
			return -- the round has ended
		end
		local finishedAt = round.finishedAt
		if finishedAt then
			finishRound(round, finishedAt)
			return
		end
		if round.run == nil then
			if now < round.startsAt then
				return
			end
			startRun(round)
		end
		local run = round.run :: PullRun
		if not FairRules.pullOver(run) then
			local due = math.min(_steps, math.floor((now - round.startsAt) / Pull.StepSeconds))
			if due > run.step then
				local before = run.stallUntil
				run = FairRules.pullAdvance(run, round.events, due, Pull.GraceShare)
				round.run = run
				if run.stallUntil ~= before then
					setAttr(round.player, Attr.PullStallUntil, stallUntil(round))
					publishNeedle(round) -- report 239b: the drop to SpinDropTo shows at once
				end
			end
		end
		if not FairRules.pullOver(run) then
			return
		end
		finishRun(round)
		if round.finishedAt then
			return -- pull 3 is over: the round finishes on the next tick
		end
	end
end

-- The fair closed under the rounds: each is called off with no result (FairRoundService's
-- abandonAll has usually ended them already).
local function callOff()
	local rounds: { Round } = {}
	for _, round in _byPlayer do
		table.insert(rounds, round)
	end
	for _, round in rounds do
		local player = round.player
		closeRound(round)
		if player.Parent == Players then
			endRound(player)
		end
	end
	table.clear(_releases)
end

-- Whether position is inside lane's swept box on the ground: down the lane (-X) from its start
-- for Pull.SweptStuds, and Pull.SweptHalfStuds either side of its line.
local function inSweptBox(lane: number, position: Vector3): boolean
	local mark = _marks[lane]
	local startAt = if mark then markPosition(mark.start) else nil
	if startAt == nil then
		return false
	end
	local along = startAt.X - position.X
	return along >= 0
		and along <= Pull.SweptStuds
		and math.abs(position.Z - startAt.Z) <= Pull.SweptHalfStuds
end

-- The backup release: the rider onto its lane's exit, facing +X.
local function releaseRider(player: Player, release: Release)
	local mark = _marks[release.lane]
	local character = player.Character
	local root = rootOf(player)
	local exitAt = if mark then markPosition(mark.exit) else nil
	if
		character == nil
		or root == nil
		or exitAt == nil
		or FairRoundService.inRound(player) ~= nil
		or (root.Position - release.from).Magnitude > Pull.ReleaseStillStuds
		or (root.Position - exitAt).Magnitude <= Fair.ExitPivotBeyondStuds
		or not inSweptBox(release.lane, root.Position)
	then
		return
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local lift = (if humanoid then humanoid.HipHeight else 0) + root.Size.Y * HALF
	local target = exitAt + Vector3.new(0, lift, 0)
	character:PivotTo(CFrame.lookAt(target, target + Vector3.xAxis))
end

local function releaseDue(now: number)
	for player, release in _releases do
		if player.Parent ~= Players then
			_releases[player] = nil
		elseif now >= release.at then
			_releases[player] = nil
			releaseRider(player, release)
		end
	end
end

local function step(now: number)
	if not FairCardService.isOpen() then
		if next(_byPlayer) ~= nil or next(_releases) ~= nil then
			callOff()
		end
		unpublishLanes()
		return
	end
	releaseDue(now)
	local rounds: { Round } = {}
	for _, round in _byPlayer do
		table.insert(rounds, round)
	end
	for _, round in rounds do
		if round.player.Parent ~= Players then
			closeRound(round) -- a leaver with no abandon: no result
		else
			advance(round, now)
		end
	end
	publishLanes()
	if now - _lastPublishAt >= Fair.PublishSeconds then
		_lastPublishAt = now
		for _, round in _byPlayer do
			publishRound(round, true)
		end
	end
end

local function onTick(dt: number)
	_tickAccumulator += dt
	if _tickAccumulator < Fair.TickSeconds then
		return
	end
	_tickAccumulator %= Fair.TickSeconds -- a long frame never queues ticks
	if _stepping then
		return -- a step that yielded in another service is still running: never two at once
	end
	_stepping = true
	local ok, err = pcall(step, serverNow())
	_stepping = false
	if not ok then
		warnOnce("step", "the lanes' step failed: " .. tostring(err))
	end
end

-- FairRoundService's handlers -----------------------------------------------------------------

local function canStart(player: Player, option: number): (boolean, string?)
	if not _ready then
		return false, REASON.Unavailable
	elseif not FairCardService.isOpen() then
		return false, REASON.Closed
	elseif FairCardService.isPaused() then
		return false, REASON.Paused
	elseif option ~= NO_OPTION then
		return false, REASON.Option
	elseif _byPlayer[player] ~= nil then
		return false, REASON.Running
	elseif not anyLaneFree() then
		return false, REASON.Full
	end
	return true, nil
end

local function begin(player: Player, option: number, mark: Attachment | BasePart)
	local allowed = canStart(player, option)
	local lane = if allowed then laneFor(player, mark) else nil
	if lane == nil then
		task.defer(endRound, player) -- a started round never stands without a lane
		return
	end
	local round: Round = {
		player = player,
		lane = lane,
		held = false,
		changes = {},
		load = 1,
		startsAt = serverNow() + Pull.CountdownSeconds,
		run = nil,
		events = {},
		feet = {},
		full = {},
		finishedAt = nil,
	}
	_rounds[lane] = round
	_byPlayer[player] = round
	_releases[player] = nil
	setAttr(player, Attr.PullFt, 0)
	publishRound(round, false)
	publishLanes()
end

-- A Pedal intent (1 held, 0 let go; FairRoundService checked the range) stamped t on server time:
-- kept when it changes the pedal; a running pull takes it on its clock, a waiting one at its GO.
local function input(player: Player, kind: string, value: number, t: number)
	if kind ~= PEDAL_KIND or not FairCardService.isOpen() then
		return
	end
	local round = _byPlayer[player]
	if round == nil or not (t == t and math.abs(t) ~= math.huge) then
		return
	end
	local held = value == PEDAL_HELD
	if held == round.held then
		return -- the same state again changes nothing
	end
	round.held = held
	table.insert(round.changes, { at = t, held = held })
	local run = round.run
	if run and t >= round.startsAt then
		-- never before the grid's own time, so the run's events stay in order
		local at = math.max(t - round.startsAt, run.step * Pull.StepSeconds)
		table.insert(round.events, { at = at, held = held })
	end
end

-- Fair_Leave, a respawn, a leave or the fair closing (FairRoundService clears the round after):
-- the lane frees, the attributes go and nothing is recorded.
local function abandon(player: Player)
	local round = _byPlayer[player]
	if round == nil then
		return
	end
	closeRound(round)
end

-- Leave (Main, after FairRoundService.clear): a round still standing frees its lane, and the
-- player's backup release goes.
function TractorPullService.clear(player: Player)
	local round = _byPlayer[player]
	if round then
		closeRound(round)
	end
	_releases[player] = nil
end

-- Studio ------------------------------------------------------------------------------------------

local function devState(): string
	local now = serverNow()
	local lanes = {}
	for lane = 1, Pull.Lanes do
		local round = _rounds[lane]
		local run = if round then round.run else nil
		table.insert(lanes, {
			lane = lane,
			marked = _marks[lane] ~= nil,
			ghost = _ghosts[lane] == true,
			player = if round then round.player.Name else "",
			load = if round then round.load else 0,
			goIn = if round then round.startsAt - now else 0,
			held = if round then round.held else false,
			changes = if round then #round.changes else 0,
			step = if run then run.step else 0,
			needle = if run then run.state.needle else 0,
			ft = if run then run.state.ft else 0,
			full = if run then run.state.full else false,
			spins = if run then run.spins else 0,
			feet = if round then round.feet else {},
		})
	end
	local releases = 0
	for _ in _releases do
		releases += 1
	end
	return HttpService:JSONEncode({
		enabled = _enabled,
		ready = _ready,
		open = FairCardService.isOpen(),
		now = now,
		steps = _steps,
		lanes = lanes,
		releases = releases,
	})
end

-- Studio only; only Main's DevHooks reaches it. Pull: the lanes as JSON; Pull Hold <k>: lane k is
-- taken by a ghost (refused while a player's round runs on it); Pull Free: every ghost leaves.
function TractorPullService.dev(op: string, first: unknown, second: unknown): string
	if not RunService:IsStudio() then
		error("TractorPullService.dev is Studio only")
	end
	if op ~= DEV.Pull then
		return "unknown op"
	end
	if first == nil then
		return devState()
	elseif not _ready then
		return "unavailable"
	elseif first == DEV.Hold then
		local lane = if typeof(second) == "number" then second :: number else 0
		if _marks[lane] == nil then
			return "bad arguments"
		elseif _rounds[lane] ~= nil then
			return "busy"
		end
		_ghosts[lane] = true
		if FairCardService.isOpen() then
			publishLanes()
		end
		return "pull hold " .. lane
	elseif first == DEV.Free then
		table.clear(_ghosts)
		if FairCardService.isOpen() then
			publishLanes()
		end
		return "pull free"
	end
	return "unknown op"
end

-- Init --------------------------------------------------------------------------------------------

-- The keys this module reads beyond FairRules.configProblems' (FairCardService asserts those).
local function configProblems(): { string }
	local problems: { string } = {}
	local function check(ok: boolean, message: string)
		if not ok then
			table.insert(problems, message)
		end
	end
	check(Fair.TickSeconds > 0 and Fair.PublishSeconds > 0, "Fair.TickSeconds and PublishSeconds")
	check(
		Fair.ExitPivotBeyondStuds >= 0
			and Fair.ResultAfterSeconds >= 0
			and Fair.ResultTimeoutSeconds >= 0,
		"Fair.ExitPivotBeyondStuds, ResultAfterSeconds and ResultTimeoutSeconds must be 0 or more"
	)
	check(
		Pull.SweptStuds > 0 and Pull.SweptHalfStuds > 0 and Pull.ReleaseStillStuds >= 0,
		"Pull.SweptStuds and SweptHalfStuds above 0, ReleaseStillStuds 0 or more"
	)
	return problems
end

-- The lanes' marks under PullLanes.ChalkLines, by exact path: each lane's Lane<k>Start (a
-- GameStart mark with GameId "pull" and Lane k) and Lane<k>Exit; the lanes it could not mark go in
-- missing.
local function resolveLanes(chalkLines: Instance, missing: { string })
	for lane = 1, Pull.Lanes do
		local start = chalkLines:FindFirstChild(string.format(LANE_START_NAME, lane))
		local exit = chalkLines:FindFirstChild(string.format(LANE_EXIT_NAME, lane))
		if
			start
			and exit
			and markPosition(start) ~= nil
			and markPosition(exit) ~= nil
			and start:HasTag(Content.Tags.GameStart)
			and start:GetAttribute(Attr.GameId) == GAME_ID
			and start:GetAttribute(Attr.LanePrefix) == lane
		then
			_marks[lane] = { start = start, exit = exit }
		else
			table.insert(missing, tostring(lane))
		end
	end
end

-- While the pull's row is not enabled (a dark server), nothing at all. Otherwise the config, the
-- lanes, the registration with FairRoundService, then the tick. A missing piece or a bad key keeps
-- the pull shut (one warning); init never throws.
function TractorPullService.init()
	if _initialized then
		return
	end
	_initialized = true
	_enabled = FairRules.isEnabled(FairRules.gameIndex(GAME_ID))
	if not _enabled then
		return
	end
	local problems = configProblems()
	local node: Instance? = workspace
	for _, name in PULL_LANES_PATH do
		node = if node then node:FindFirstChild(name) else nil
	end
	local folder = node
	local chalkLines = if folder then folder:FindFirstChild(CHALK_LINES_NAME) else nil
	if folder == nil or chalkLines == nil then
		table.insert(problems, "Workspace.Map.Countryside.Near.PullLanes.ChalkLines is missing")
	else
		local missing: { string } = {}
		resolveLanes(chalkLines, missing)
		if #missing > 0 then
			table.insert(
				problems,
				"ChalkLines lacks Lane<k>Start (GameStart, pull, Lane k) or Lane<k>Exit for lane(s) "
					.. table.concat(missing, ", ")
			)
		end
	end
	if #problems > 0 then
		warnOnce("init", "the pull stays shut: " .. table.concat(problems, "; "))
		return
	end
	_lanesFolder = folder
	_steps = FairRules.pullSteps()
	local registered, err = pcall(FairRoundService.register, GAME_ID, {
		kinds = { PEDAL_KIND },
		canStart = canStart,
		begin = begin,
		input = input,
		abandon = abandon,
	})
	if not registered then
		warnOnce("init", "the pull stays shut: FairRoundService.register failed: " .. tostring(err))
		return
	end
	_ready = true
	RunService.Heartbeat:Connect(onTick)
end

return table.freeze(TractorPullService)
