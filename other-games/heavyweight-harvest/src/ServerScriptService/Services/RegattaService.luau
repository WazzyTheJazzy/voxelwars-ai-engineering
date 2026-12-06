--!strict
-- RegattaService: the Pumpkin Regatta on the server (architecture-v2-drop5 A3, A4, Scripts Detail
-- "RegattaService", Data Flow; rebase 185 A4: the racers are the fair's named growers and
-- people; report 226's INTERFACE CONTRACT; the Game Master's core games, decisions 80-81). It owns
-- the race: Idle > Gathering > Racing > Done on Balance.Regatta, the lanes and the fair's racers,
-- the stroke judge, the progress, the finishes and places, and the Mill Pond's race attributes.
-- It registers with FairRoundService (kinds { "Stroke" }), which runs Fair_Start, Fair_Input and
-- Fair_Leave in the Data Flow's order and calls canStart, begin, input and abandon; nothing else
-- reaches them. A result goes through FairCardService.recordResult, then FairRoundService.endRound.
--
-- Gathering (A4). A start while Idle opens the next race's gathering (RaceId + 1); each start
-- takes the first free lane of Regatta.LaneOrder, Regatta.Lanes players at most (the next
-- starter waits for the next race). The countdown (Regatta.CountdownSeconds) begins once every
-- player within Regatta.GatherNearStuds of the dock's start mark has a lane, the lanes are full,
-- or GatherSeconds - CountdownSeconds have passed: a lone player waits CountdownSeconds and nobody
-- more than GatherSeconds. A player may still join until GO. The lanes no player takes hold the
-- fair's racers (Content.FairRacers) in Content order, in LaneOrder.
--
-- Racing. A stroke is judged on the race clock (seconds from GO) by its server arrival stamp
-- (FairRoundService's workspace:GetServerTimeNow()): FairRules.strokeQuality of the gap from the
-- last stroke the server took (the first after GO is good). A splash is a taken stroke too, so
-- mashing never makes headway, and only a stroke with headway is kept for progressAt. Every
-- Fair.TickSeconds each boat's FairRules.progressAt is taken, a finish is found with finishTime
-- (exact, so the tick never moves a mark) and toDeciseconds, and placed among every lane that
-- finished before it (a racer finishes at its paceSeconds), which is final then: a lane still
-- paddling finishes later. A finisher's result is recordResult(player, "regatta", { tier =
-- finishDs, best = finishDs, place }); a player still paddling at Regatta.RaceMaxSeconds is out
-- of time, { tier = 0 }, with no best and no place. Each player's round then ends (endRound). A
-- leaver (FairRoundService's abandon: Fair_Leave, a leave, the fair closing) gets the same DNF
-- result and FairRoundService clears the round; a gathering leaver's lane goes back to the racers.
-- A player gone from Players with no abandon is a DNF with no result. FairCardService sends every
-- FairResult row; this module sends only the cheer's Ui_Notify (Drop 5.1, below). The race is Done
-- once every player is done, for Regatta.DoneSeconds, then Idle.
--
-- The backup release (A3; FairRoundService leaves it to the game, which knows the lane): the
-- client releases its rider onto the lane's exit mark (the dock's Lane<k>Exit); once the race is
-- over (Done ends, or the race is called off), a rider still on the water of its lane (within half
-- the lanes' spacing of the line from its Lane<k>Start along the course) and more than
-- Fair.ExitPivotBeyondStuds from that exit is pivoted onto it. A player who walked off is never
-- moved.
--
-- Attributes on Workspace.Map.GlasshouseGarden.MillPond (this module is their one writer, each
-- written on change; times are workspace:GetServerTimeNow()): RaceState, RaceId, GatherEndsAt
-- (the gathering's end: GO once the countdown runs; 0 when not gathering), RaceStartsAt (GO; 0
-- until the countdown), and per lane k LanePrefix .. k .. UserId (0 for a racer's or an empty
-- lane), .. Racer (a FairRacers index; 0 for a player's or an empty lane), .. Progress (a
-- player's studs, one decimal, every Fair.PublishSeconds; every client draws the racers with
-- FairRules.racerProgress from RaceStartsAt) and .. FinishDs (0 until that lane finishes).
--
-- The live switch (rebase 185, Protection): every path refuses unless FairCardService.isOpen().
-- While the fair is closed (a live server until Balance.Fair.LiveEnabled) nothing starts, a race
-- under way is called off with no result, and the Mill Pond carries none of these attributes. The
-- finale pause stops starts only: a race already gathering or running finishes. Studio only:
-- dev("Race") answers DevHooks with the race as JSON.
--
-- Drop 5.1 (S4, report 239 sections 4.3 and 4.4): the cheer. Fair_Cheer (no payload: the intent to
-- cheer the race) is bound here, since this module owns the race and PondCentre; its one literal
-- FireServer site is Client.Regatta's. RateLimiter "Fair_Cheer" first (RemoteCooldowns), then
-- Balance.Fair.Drop51Open, the module ready, FairCardService.isOpen(), a PatchIndex of 1 or more,
-- a race Racing after GO, no lane in it and no round (FairRoundService.inRound), and a live
-- HumanoidRootPart within Regatta.CheerStuds of the Mill Pond's PondCentre; then Ui_Notify
-- FairCheer (row 38: a the cheerer's UserId, b this game's index) to every client and Analytics
-- FairCheer. It grants and saves nothing, and a refusal is silent. Studio only: dev("Race",
-- "Ghost") opens a gathering of the fair's racers alone that counts down at once and races until
-- every racer is in (a gathering with no player is dropped, and a race whose players are all done
-- ends at once), so a spectator can cheer it (drill D37).

local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local FairRules = require(ReplicatedStorage.Shared.FairRules)
local Analytics = require(script.Parent.Analytics)
local FairCardService = require(script.Parent.FairCardService)
local FairRoundService = require(script.Parent.FairRoundService)
local RateLimiter = require(script.Parent.RateLimiter)

type Stroke = FairRules.Stroke

-- One lane of a race: a player's, a racer's or an empty one.
type Lane = {
	index: number, -- 1..Regatta.Lanes
	player: Player?, -- a player's lane (kept after the player is done)
	userId: number, -- the player's UserId; NO_USER for a racer's or an empty lane
	racer: number, -- a Content.FairRacers index; NO_RACER for a player's or an empty lane
	strokes: { Stroke }, -- the strokes with headway, on the race clock
	lastStrokeAt: number?, -- the race-clock arrival of the last stroke taken; nil before the first
	progress: number, -- studs
	finishAt: number?, -- the exact finish on the race clock (a racer's: its paceSeconds)
	finishDs: number, -- the mark, whole deciseconds; NO_MARK until the lane finishes
	done: boolean, -- a player's lane: finished, out of time or left
	kinds: { [string]: number }, -- the strokes taken, by FairRules.StrokeKinds (dev)
}

-- A race from its gathering to its end.
type Race = {
	id: number,
	state: string, -- STATE.Gathering, STATE.Racing or STATE.Done
	gatherStartedAt: number,
	gatherEndsAt: number, -- the latest GO; GO itself once the countdown runs
	startsAt: number, -- GO; NO_TIME until the countdown starts
	endedAt: number, -- when Done began
	lanes: { Lane }, -- by lane index
	byPlayer: { [Player]: Lane },
	ghost: boolean, -- Drop 5.1 (S4): Studio's dev Race Ghost, the fair's racers alone
}

local Attr = Content.Attributes
local Fair = Balance.Fair
local Regatta = Balance.Regatta

local GAME_ID = "regatta"
local STROKE_KIND = "Stroke"
local STROKE_VALUE = 0 -- Fair_Input's value for a stroke (Data Flow)
local NO_OPTION = 0 -- Fair_Start's option for every game but the kite
local NO_USER = 0
local NO_RACER = 0
local NO_MARK = 0
local NO_TIME = 0
local PROGRESS_STEPS = 10 -- Lane<k>Progress carries one decimal (Data Flow)
local HALF = 0.5
local MILL_POND_PATH = { "Map", "GlasshouseGarden", "MillPond" }
local LANE_START_NAME = "Lane%dStart" -- the world-builder's lane marks on the dock
local LANE_EXIT_NAME = "Lane%dExit"
local ROOT_NAME = "HumanoidRootPart"
local DEV_RACE = "Race"
-- Drop 5.1 (S4): the cheer's remote, its row, its event, its reach's mark and its dev race
local REMOTE_CHEER, REMOTE_NOTIFY, REMOTES_FOLDER = "Fair_Cheer", "Ui_Notify", "Remotes"
local MESSAGE_CHEER = "FairCheer" -- Content.Messages row 38
local EVENT_CHEER = "FairCheer" -- Analytics.Custom, a counter
local CENTRE_NAME = "PondCentre" -- the Mill Pond's mark a cheer's reach is measured from
local DEV_GHOST = "Ghost" -- dev("Race", "Ghost"): a racers-only race (drill D37)
local DEV_UNAVAILABLE, DEV_BUSY = "unavailable", "busy: a race is under way"
local STATE = table.freeze({
	Idle = "Idle",
	Gathering = "Gathering",
	Racing = "Racing",
	Done = "Done",
})
-- canStart's reasons: FairRoundService refuses silently, so these serve its logs and the drills.
local REASON = table.freeze({
	Unavailable = "unavailable",
	Closed = "closed",
	Paused = "paused",
	Option = "option",
	Running = "running",
	Joined = "joined",
	Full = "full",
})

local RegattaService = {}

local _initialized = false
local _ready = false
local _pond: Instance? = nil -- Workspace.Map.GlasshouseGarden.MillPond
local _dock: Instance? = nil -- its GameStart mark (GameId "regatta")
local _starts: { [number]: Instance } = {} -- Lane<k>Start by lane
local _exits: { [number]: Instance } = {} -- Lane<k>Exit by lane
local _laneHalfWidth = 0 -- half the nearest spacing of two lane starts; 0: no backup release
local _race: Race? = nil
local _raceId = 0
local _published = false -- whether the Mill Pond carries the open fair's race attributes
local _tickAccumulator = 0
local _stepping = false
local _lastPublishAt = -math.huge
local _warned: { [string]: boolean } = {}
local _centre: Instance? = nil -- Drop 5.1 (S4): the Mill Pond's PondCentre (the cheer's reach)
local _notifyRemote: RemoteEvent? = nil -- Ui_Notify, for row 38
local _gameIndex = 0 -- the regatta's Content.FairGames index (row 38's b)

-- Helpers -----------------------------------------------------------------------------------------

local function warnOnce(key: string, message: string)
	if _warned[key] then
		return
	end
	_warned[key] = true
	warn("RegattaService: " .. message)
end

local function setAttr(instance: Instance, name: string, value: any)
	if instance:GetAttribute(name) ~= value then
		instance:SetAttribute(name, value)
	end
end

local function laneAttribute(index: number, suffix: string): string
	return Attr.LanePrefix .. index .. suffix
end

local function serverNow(): number
	return workspace:GetServerTimeNow()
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

local function rootOf(player: Player): BasePart?
	local character = player.Character
	local root = if character then character:FindFirstChild(ROOT_NAME) else nil
	if root and root:IsA("BasePart") then
		return root
	end
	return nil
end

-- Drop 5.1 (S4): the HumanoidRootPart of a character whose Humanoid lives, or nil.
local function liveRoot(player: Player): BasePart?
	local character = player.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if humanoid == nil or humanoid.Health <= 0 then
		return nil
	end
	return rootOf(player)
end

-- The other services, inside pcall: a failure there warns once and never stops the race.
local function endRound(player: Player)
	local ok, err = pcall(FairRoundService.endRound, player, GAME_ID)
	if not ok then
		warnOnce("endRound", "FairRoundService.endRound failed: " .. tostring(err))
	end
end

local function record(player: Player, tier: number, best: number?, place: number?)
	local ok, err = pcall(FairCardService.recordResult, player, GAME_ID, {
		tier = tier,
		best = best,
		place = place,
	})
	if not ok then
		warnOnce("recordResult", "FairCardService.recordResult failed: " .. tostring(err))
	end
end

-- Lanes -------------------------------------------------------------------------------------------

local function newLane(index: number): Lane
	return {
		index = index,
		player = nil,
		userId = NO_USER,
		racer = NO_RACER,
		strokes = {},
		lastStrokeAt = nil,
		progress = 0,
		finishAt = nil,
		finishDs = NO_MARK,
		done = false,
		kinds = {},
	}
end

local function newRace(now: number): Race
	_raceId += 1
	local lanes: { Lane } = {}
	for index = 1, Regatta.Lanes do
		lanes[index] = newLane(index)
	end
	return {
		id = _raceId,
		state = STATE.Gathering,
		gatherStartedAt = now,
		gatherEndsAt = now + Regatta.GatherSeconds,
		startsAt = NO_TIME,
		endedAt = NO_TIME,
		lanes = lanes,
		byPlayer = {},
		ghost = false,
	}
end

local function playerCount(race: Race): number
	local count = 0
	for _ in race.byPlayer do
		count += 1
	end
	return count
end

-- The lanes no player takes hold the racers in Content order, in LaneOrder.
local function seatRacers(race: Race)
	local nextRacer = 1
	for _, index in Regatta.LaneOrder do
		local lane = race.lanes[index]
		if lane and lane.player == nil and nextRacer <= #Content.FairRacers then
			lane.racer = nextRacer
			nextRacer += 1
		elseif lane then
			lane.racer = NO_RACER
		end
	end
end

local function freeLane(race: Race): Lane?
	for _, index in Regatta.LaneOrder do
		local lane = race.lanes[index]
		if lane and lane.player == nil then
			return lane
		end
	end
	return nil
end

-- A gathering player's lane goes back to the racers.
local function releaseLane(race: Race, player: Player, lane: Lane)
	race.byPlayer[player] = nil
	lane.player = nil
	lane.userId = NO_USER
	seatRacers(race)
end

-- The racer's finish on the race clock: its published pace.
local function racerFinish(lane: Lane): number?
	local racer = Content.FairRacers[lane.racer]
	return if racer then racer.paceSeconds else nil
end

-- A finished lane's place: 1 + every lane that finished before it. A lane still paddling can only
-- finish later, so the place is final when the lane finishes.
local function placeOf(race: Race, lane: Lane): number
	local mine = lane.finishAt or math.huge
	local place = 1
	for _, other in race.lanes do
		if other ~= lane then
			local at: number? = nil
			if other.player then
				at = other.finishAt
			elseif other.racer ~= NO_RACER then
				at = racerFinish(other)
			end
			if at ~= nil and at < mine then
				place += 1
			end
		end
	end
	return place
end

-- The Mill Pond -----------------------------------------------------------------------------------

local function progressValue(lane: Lane): number
	if lane.player == nil then
		return 0
	end
	return math.floor(lane.progress * PROGRESS_STEPS + HALF) / PROGRESS_STEPS
end

-- The open fair's race attributes; each lane's Progress only when withProgress.
local function publish(now: number, withProgress: boolean)
	local pond = _pond
	if pond == nil then
		return
	end
	_published = true
	local race = _race
	local gathering = race ~= nil and race.state == STATE.Gathering
	setAttr(pond, Attr.RaceState, if race then race.state else STATE.Idle)
	setAttr(pond, Attr.RaceId, _raceId)
	setAttr(pond, Attr.GatherEndsAt, if race and gathering then race.gatherEndsAt else NO_TIME)
	setAttr(pond, Attr.RaceStartsAt, if race then race.startsAt else NO_TIME)
	for index = 1, Regatta.Lanes do
		local lane = if race then race.lanes[index] else nil
		setAttr(pond, laneAttribute(index, Attr.UserId), if lane then lane.userId else NO_USER)
		setAttr(pond, laneAttribute(index, Attr.Racer), if lane then lane.racer else NO_RACER)
		setAttr(pond, laneAttribute(index, Attr.FinishDs), if lane then lane.finishDs else NO_MARK)
		if withProgress or lane == nil then
			setAttr(
				pond,
				laneAttribute(index, Attr.Progress),
				if lane then progressValue(lane) else 0
			)
		end
	end
	if withProgress then
		_lastPublishAt = now
	end
end

-- The closed fair: the Mill Pond carries none of the race attributes.
local function unpublish()
	local pond = _pond
	if pond == nil or not _published then
		return
	end
	_published = false
	for _, name in { Attr.RaceState, Attr.RaceId, Attr.GatherEndsAt, Attr.RaceStartsAt } do
		setAttr(pond, name, nil)
	end
	for index = 1, Regatta.Lanes do
		for _, suffix in { Attr.UserId, Attr.Racer, Attr.Progress, Attr.FinishDs } do
			setAttr(pond, laneAttribute(index, suffix), nil)
		end
	end
end

-- The race ----------------------------------------------------------------------------------------

local function everyoneNearHasLane(race: Race): boolean
	local dock = _dock
	local centre = if dock then markPosition(dock) else nil
	if centre == nil then
		return true
	end
	for _, player in Players:GetPlayers() do
		if race.byPlayer[player] == nil then
			local root = rootOf(player)
			if root and (root.Position - centre).Magnitude <= Regatta.GatherNearStuds then
				return false
			end
		end
	end
	return true
end

local function startRacing(race: Race)
	race.state = STATE.Racing
	race.gatherEndsAt = NO_TIME
	seatRacers(race)
	for _, lane in race.lanes do
		lane.strokes = {}
		lane.lastStrokeAt = nil
		lane.progress = 0
	end
end

local function stepGathering(race: Race, now: number)
	for player, lane in race.byPlayer do
		if player.Parent ~= Players then
			releaseLane(race, player, lane)
		end
	end
	if next(race.byPlayer) == nil and not race.ghost then
		_race = nil -- nobody is left in the gathering: Idle again (a ghost race is its racers')
		return
	end
	if race.startsAt == NO_TIME then
		local full = playerCount(race) >= Regatta.Lanes
		local late = now >= race.gatherStartedAt + Regatta.GatherSeconds - Regatta.CountdownSeconds
		if full or late or everyoneNearHasLane(race) then
			race.startsAt = now + Regatta.CountdownSeconds
			race.gatherEndsAt = race.startsAt
		end
	end
	if race.startsAt ~= NO_TIME and now >= race.startsAt then
		startRacing(race)
	end
end

local function everyPlayerDone(race: Race): boolean
	for _, lane in race.lanes do
		if lane.player and not lane.done then
			return false
		end
	end
	return true
end

-- Whether the race is over: every player is done. Drop 5.1 (S4): a ghost race (dev Race Ghost)
-- also waits until every one of its racers is in, or RaceMaxSeconds.
local function raceOver(race: Race, elapsed: number): boolean
	if not everyPlayerDone(race) then
		return false
	end
	if race.ghost and elapsed < Regatta.RaceMaxSeconds then
		for _, lane in race.lanes do
			if lane.player == nil and lane.racer ~= NO_RACER and lane.finishDs == NO_MARK then
				return false
			end
		end
	end
	return true
end

-- Done: the racers still on the course are given their known finishes.
local function endRace(race: Race, now: number)
	race.state = STATE.Done
	race.endedAt = now
	for _, lane in race.lanes do
		if lane.player == nil and lane.racer ~= NO_RACER and lane.finishDs == NO_MARK then
			local pace = racerFinish(lane)
			if pace then
				lane.finishAt = pace
				lane.finishDs = FairRules.toDeciseconds(pace)
			end
		end
	end
end

local function stepRacing(race: Race, now: number)
	local elapsed = now - race.startsAt
	local judged = math.min(elapsed, Regatta.RaceMaxSeconds)
	local finished: { Lane } = {}
	for _, lane in race.lanes do
		local player = lane.player
		if player and not lane.done then
			if player.Parent ~= Players then
				lane.done = true -- a leaver: a DNF with no result
			else
				local studs = FairRules.progressAt(lane.strokes, judged)
				if studs >= Regatta.CourseStuds then
					local finishAt = FairRules.finishTime(lane.strokes, Regatta.CourseStuds)
						or judged
					lane.finishAt = finishAt
					lane.finishDs = FairRules.toDeciseconds(finishAt)
					lane.progress = Regatta.CourseStuds
					lane.done = true
					table.insert(finished, lane)
				else
					lane.progress = studs
				end
			end
		elseif player == nil and lane.racer ~= NO_RACER and lane.finishDs == NO_MARK then
			local pace = racerFinish(lane)
			if pace and elapsed >= pace then
				lane.finishAt = pace
				lane.finishDs = FairRules.toDeciseconds(pace)
			end
		end
	end
	-- Places only once every finish of this tick is known.
	for _, lane in finished do
		local player = lane.player
		if player then
			record(player, lane.finishDs, lane.finishDs, placeOf(race, lane))
			endRound(player)
		end
	end
	if elapsed >= Regatta.RaceMaxSeconds then
		for _, lane in race.lanes do
			local player = lane.player
			if player and not lane.done then
				lane.done = true
				record(player, NO_MARK, nil, nil) -- out of time: a DNF result, mark 0
				endRound(player)
			end
		end
	end
	if raceOver(race, elapsed) then
		endRace(race, now)
	end
end

-- The lane's course on the ground: from its exit toward its start (the water's way), or nil.
local function courseOf(index: number): (Vector3?, Vector3?, Vector3?)
	local start, exit = _starts[index], _exits[index]
	local startAt = if start then markPosition(start) else nil
	local exitAt = if exit then markPosition(exit) else nil
	if startAt == nil or exitAt == nil then
		return nil, nil, nil
	end
	local flat = Vector3.new(startAt.X - exitAt.X, 0, startAt.Z - exitAt.Z)
	if flat.Magnitude <= 0 then
		return nil, nil, nil
	end
	return startAt, exitAt, flat.Unit
end

-- Whether position is on the water of lane index: within half the lanes' spacing of the course
-- line from its start, from half a spacing before the start to half a spacing past the course.
local function onLane(position: Vector3, index: number): boolean
	local startAt, _, course = courseOf(index)
	if startAt == nil or course == nil or _laneHalfWidth <= 0 then
		return false
	end
	local offset = Vector3.new(position.X - startAt.X, 0, position.Z - startAt.Z)
	local along = offset:Dot(course)
	local across = (offset - course * along).Magnitude
	return along >= -_laneHalfWidth
		and along <= Regatta.CourseStuds + _laneHalfWidth
		and across <= _laneHalfWidth
end

-- The race is over: a rider still on its lane's water, far from the lane's exit, is pivoted onto
-- the exit, facing the land.
local function releaseRiders(race: Race)
	for player, lane in race.byPlayer do
		local character = player.Character
		local root = if player.Parent == Players then rootOf(player) else nil
		local _, exitAt, course = courseOf(lane.index)
		if
			character
			and root
			and exitAt
			and course
			and (root.Position - exitAt).Magnitude > Fair.ExitPivotBeyondStuds
			and onLane(root.Position, lane.index)
		then
			local humanoid = character:FindFirstChildOfClass("Humanoid")
			local lift = (if humanoid then humanoid.HipHeight else 0) + root.Size.Y * HALF
			local target = exitAt + Vector3.new(0, lift, 0)
			character:PivotTo(CFrame.lookAt(target, target - course))
		end
	end
end

-- The fair closed under a race: it is called off with no result.
local function callOff(race: Race)
	_race = nil
	for player, lane in race.byPlayer do
		if not lane.done then
			lane.done = true
			if player.Parent == Players then
				endRound(player)
			end
		end
	end
	releaseRiders(race)
end

local function step(now: number)
	if not _ready then
		return
	end
	if not FairCardService.isOpen() then
		local race = _race
		if race then
			callOff(race)
		end
		unpublish()
		return
	end
	local race = _race
	if race then
		if race.state == STATE.Gathering then
			stepGathering(race, now)
		elseif race.state == STATE.Racing then
			stepRacing(race, now)
		elseif now >= race.endedAt + Regatta.DoneSeconds then
			_race = nil
			releaseRiders(race)
		end
	end
	publish(now, now - _lastPublishAt >= Fair.PublishSeconds)
end

local function onTick(dt: number)
	if not _ready then
		return
	end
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
		warnOnce("step", "the race step failed: " .. tostring(err))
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
	end
	local race = _race
	if race == nil then
		return true, nil
	elseif
		race.state ~= STATE.Gathering or (race.startsAt ~= NO_TIME and serverNow() >= race.startsAt)
	then
		return false, REASON.Running
	elseif race.byPlayer[player] ~= nil then
		return false, REASON.Joined
	elseif playerCount(race) >= Regatta.Lanes then
		return false, REASON.Full
	end
	return true, nil
end

local function begin(player: Player, option: number, _mark: Attachment | BasePart)
	local allowed = canStart(player, option)
	local now = serverNow()
	local race: Race? = if allowed then _race or newRace(now) else nil
	local lane = if race then freeLane(race) else nil
	if race == nil or lane == nil then
		task.defer(endRound, player) -- a started round never stands without a lane
		return
	end
	_race = race
	lane.player = player
	lane.userId = player.UserId
	lane.racer = NO_RACER
	race.byPlayer[player] = lane
	seatRacers(race)
	publish(now, true)
end

local function input(player: Player, kind: string, value: number, t: number)
	if kind ~= STROKE_KIND or value ~= STROKE_VALUE or not FairCardService.isOpen() then
		return
	end
	local race = _race
	local lane = if race then race.byPlayer[player] else nil
	if race == nil or lane == nil or lane.done then
		return
	end
	if race.state == STATE.Gathering and race.startsAt ~= NO_TIME and t >= race.startsAt then
		-- GO has passed and the next tick has not turned the race yet: a stroke at GO counts.
		startRacing(race)
	end
	if race.state ~= STATE.Racing then
		return
	end
	local at = t - race.startsAt
	if not (at >= 0 and at <= Regatta.RaceMaxSeconds) then
		return -- before GO, after the race's end, or not a time
	end
	local last = lane.lastStrokeAt
	local quality, strokeKind = FairRules.strokeQuality(if last then at - last else nil)
	lane.lastStrokeAt = at
	lane.kinds[strokeKind] = (lane.kinds[strokeKind] or 0) + 1
	if quality > 0 then
		table.insert(lane.strokes, { at = at, quality = quality })
	end
end

-- Fair_Leave, a leave or the fair closing (FairRoundService clears the round after): the DNF
-- result, tier 0 with no best and no place (refused while the fair is closed). A gathering
-- player's lane goes back to the racers; a racing player's boat stops where it is.
local function abandon(player: Player)
	local race = _race
	local lane = if race then race.byPlayer[player] else nil
	if race == nil or lane == nil or lane.done then
		return
	end
	if race.state == STATE.Gathering then
		releaseLane(race, player, lane)
		if next(race.byPlayer) == nil and not race.ghost then
			_race = nil
		end
	else
		lane.done = true
	end
	record(player, NO_MARK, nil, nil)
end

-- The cheer (Drop 5.1, S4) --------------------------------------------------------------------------

-- Fair_Cheer (no payload; report 239 section 4.4): the rate limit first, then the switch, the fair
-- and the patch, the race (Racing after GO), the cheerer (no lane, no round) and the reach; then row
-- 38 to every client and the event. Every refusal is silent, and nothing is granted or saved.
local function onCheer(player: Player)
	if not RateLimiter.allow(player, REMOTE_CHEER) then
		return
	end
	if not Balance.Fair.Drop51Open or not _ready or not FairCardService.isOpen() then
		return
	end
	local patchIndex = player:GetAttribute(Attr.PatchIndex)
	if typeof(patchIndex) ~= "number" or patchIndex % 1 ~= 0 or patchIndex < 1 then
		return
	end
	local race = _race
	if
		race == nil
		or race.state ~= STATE.Racing
		or race.startsAt == NO_TIME
		or serverNow() < race.startsAt
	then
		return
	end
	if race.byPlayer[player] ~= nil or FairRoundService.inRound(player) ~= nil then
		return
	end
	local centre = if _centre then markPosition(_centre) else nil
	local root = liveRoot(player)
	if centre == nil or root == nil or (root.Position - centre).Magnitude > Regatta.CheerStuds then
		return
	end
	local remote = _notifyRemote
	local messageIndex = Content.MessageIndex[MESSAGE_CHEER]
	if remote == nil or messageIndex == nil then
		return
	end
	remote:FireAllClients(messageIndex, player.UserId, _gameIndex)
	Analytics.custom(player, EVENT_CHEER)
end

-- Studio ------------------------------------------------------------------------------------------

-- Studio only; only Main's DevHooks reaches it. Race: the race as JSON. Race Ghost (Drop 5.1, S4;
-- drill D37): with no race under way, a gathering of the fair's racers alone opens, its countdown
-- starts at once, and it races until every racer is in; then the race as JSON.
function RegattaService.dev(op: string, first: unknown?): string
	if not RunService:IsStudio() then
		error("RegattaService.dev is Studio only")
	end
	if op ~= DEV_RACE then
		return "unknown op"
	end
	if first == DEV_GHOST then
		if not _ready or not FairCardService.isOpen() then
			return DEV_UNAVAILABLE
		elseif _race ~= nil then
			return DEV_BUSY
		end
		local startAt = serverNow()
		local ghost = newRace(startAt)
		ghost.ghost = true
		ghost.startsAt = startAt + Regatta.CountdownSeconds
		ghost.gatherEndsAt = ghost.startsAt
		seatRacers(ghost)
		_race = ghost
		publish(startAt, true)
	elseif first ~= nil then
		return "unknown op"
	end
	local race = _race
	local now = serverNow()
	local lanes = {}
	if race then
		for _, lane in race.lanes do
			table.insert(lanes, {
				lane = lane.index,
				userId = lane.userId,
				racer = lane.racer,
				progress = lane.progress,
				finishAt = lane.finishAt,
				finishDs = lane.finishDs,
				done = lane.done,
				strokes = #lane.strokes,
				kinds = lane.kinds,
			})
		end
	end
	return HttpService:JSONEncode({
		ready = _ready,
		open = FairCardService.isOpen(),
		state = if race then race.state else STATE.Idle,
		ghost = if race then race.ghost else false,
		raceId = _raceId,
		now = now,
		gatherEndsAt = if race then race.gatherEndsAt else NO_TIME,
		startsAt = if race then race.startsAt else NO_TIME,
		elapsed = if race and race.startsAt ~= NO_TIME then now - race.startsAt else NO_TIME,
		lanes = lanes,
	})
end

-- Init --------------------------------------------------------------------------------------------

-- The keys this module reads, against their rules; empty when they hold.
local function configProblems(): { string }
	local problems: { string } = {}
	local function check(ok: boolean, message: string)
		if not ok then
			table.insert(problems, message)
		end
	end
	check(Fair.TickSeconds > 0 and Fair.PublishSeconds > 0, "Fair.TickSeconds and PublishSeconds")
	check(
		Regatta.Lanes >= 1 and Regatta.Lanes % 1 == 0 and #Regatta.LaneOrder == Regatta.Lanes,
		"Regatta.Lanes and LaneOrder"
	)
	check(
		Regatta.GatherSeconds >= Regatta.CountdownSeconds and Regatta.CountdownSeconds >= 0,
		"Regatta.GatherSeconds and CountdownSeconds"
	)
	check(
		Regatta.RaceMaxSeconds > 0 and Regatta.DoneSeconds >= 0,
		"Regatta.RaceMaxSeconds and DoneSeconds"
	)
	check(
		FairRules.isEnabled(FairRules.gameIndex(GAME_ID)),
		"the regatta's FairGames row is not enabled"
	)
	return problems
end

-- Resolves the Mill Pond and its dock mark, registers with FairRoundService and starts the tick.
-- A missing piece or a bad key keeps the regatta shut (one warning); init never throws.
function RegattaService.init()
	if _initialized then
		return
	end
	_initialized = true
	local node: Instance? = workspace
	for _, name in MILL_POND_PATH do
		node = if node then node:FindFirstChild(name) else nil
	end
	local pond = node
	local dock: Instance? = nil
	if pond then
		for _, mark in CollectionService:GetTagged(Content.Tags.GameStart) do
			if
				mark:GetAttribute(Attr.GameId) == GAME_ID
				and mark:IsDescendantOf(pond)
				and markPosition(mark) ~= nil
			then
				dock = mark
				break
			end
		end
	end
	local problems = configProblems()
	if pond == nil then
		table.insert(problems, "Workspace.Map.GlasshouseGarden.MillPond is missing")
	elseif dock == nil then
		table.insert(problems, "the Mill Pond has no GameStart mark with GameId regatta")
	end
	_pond = pond
	_dock = dock
	local missing: { string } = {}
	for index = 1, Regatta.Lanes do
		local start = if pond
			then pond:FindFirstChild(string.format(LANE_START_NAME, index), true)
			else nil
		local exit = if pond
			then pond:FindFirstChild(string.format(LANE_EXIT_NAME, index), true)
			else nil
		if start and exit and markPosition(start) and markPosition(exit) then
			_starts[index] = start
			_exits[index] = exit
		else
			table.insert(missing, tostring(index))
		end
	end
	local spacing = math.huge
	for index, start in _starts do
		for other, otherStart in _starts do
			local a, b = markPosition(start), markPosition(otherStart)
			if other ~= index and a and b then
				spacing = math.min(spacing, (a - b).Magnitude)
			end
		end
	end
	_laneHalfWidth = if spacing < math.huge then spacing * HALF else 0
	if #missing > 0 then
		warnOnce("lanes", "no backup release on lane(s) " .. table.concat(missing, ", "))
	end
	-- Drop 5.1 (S4): the cheer's reach, its row and its remote (Main makes Fair_Cheer and checks it
	-- first); a missing piece leaves the cheer out with one warning and never shuts the regatta.
	_gameIndex = FairRules.gameIndex(GAME_ID)
	local centre = if pond then pond:FindFirstChild(CENTRE_NAME, true) else nil
	_centre = if centre and markPosition(centre) ~= nil then centre else nil
	local remotes = ReplicatedStorage:FindFirstChild(REMOTES_FOLDER)
	local notifyRemote = if remotes then remotes:FindFirstChild(REMOTE_NOTIFY) else nil
	_notifyRemote = if notifyRemote and notifyRemote:IsA("RemoteEvent") then notifyRemote else nil
	local cheerRemote = if remotes then remotes:FindFirstChild(REMOTE_CHEER) else nil
	if cheerRemote and cheerRemote:IsA("RemoteEvent") and _centre and _notifyRemote then
		local cheerRemotes = { Fair_Cheer = cheerRemote }
		cheerRemotes.Fair_Cheer.OnServerEvent:Connect(onCheer)
	else
		warnOnce(
			"cheer",
			"no cheers: Fair_Cheer, Ui_Notify or the Mill Pond's PondCentre is missing"
		)
	end
	local registered, err = pcall(FairRoundService.register, GAME_ID, {
		kinds = { STROKE_KIND },
		canStart = canStart,
		begin = begin,
		input = input,
		abandon = abandon,
	})
	if not registered then
		table.insert(problems, "FairRoundService.register failed: " .. tostring(err))
	end
	_ready = #problems == 0
	if not _ready then
		warnOnce("init", "the regatta stays shut: " .. table.concat(problems, "; "))
	end
	RunService.Heartbeat:Connect(onTick)
end

return table.freeze(RegattaService)
