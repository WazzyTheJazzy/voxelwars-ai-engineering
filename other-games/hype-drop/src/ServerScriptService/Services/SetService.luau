--!strict
-- SetService: the server's DJ set, the shared Crowd meter and the headline drop (architecture.md
-- revision 2 A:326-344, the ReplicatedStorage pushes A:626-631 and Signature Moments A:1162-1172),
-- and the story's clock (reports/c4/roblox-architect-story.md, Script Modifications: SetService).
--
-- Arena (a live arena server, or Studio without DevServerMode "Story"): only rows with arena ~= false
-- play. A fresh arena opens on a random available set row of at most Set.OpenerMaxBpm; after it,
-- Set.BossEveryTracks set rows, then the next available boss row (the boss cursor starts at a random
-- row; two available boss rows take turns); each set row is a random available one outside the
-- recent list (the last min(Set.NoRepeatTracks - 1, set rows - 1) set rows), so no set row repeats
-- within Set.NoRepeatTracks set tracks. A row outside its availableFrom/availableUntil is skipped.
-- The upcoming row is picked when a track starts: NextTrackIndex names it and NextBossIn counts the
-- tracks until the boss (1 = the upcoming track is the boss; 0 = no boss rows).
--
-- Story (ModeService's "Story" server): the clock idles at the menu (SetState "Scene", SceneIndex 0,
-- SceneUntil 0) until StoryService drives it. hold(scene, seconds) holds a scene (SetState "Scene",
-- SceneIndex, SceneSerial = the hold's serial, SceneUntil = now + min(seconds +
-- Story.SceneGraceSeconds, Story.SceneHoldMaxSeconds)); queue(row) names the track a release plays;
-- release(serial) ends the live hold (the queued row's Gap, or the menu); play(row) starts a track
-- (its Gap, then Playing); idle() returns to the menu; cutAt(beat) shortens the playing track
-- (never below the beat after the next, never past its length; TrackLengthBeats follows). A track or
-- hold started while a track runs ends that track first, as at its last beat. At every story track
-- end StoryService's onTrackEnd(row, serial, swapped) decides what comes next (nothing, or an error,
-- idles); the clock calls onBeat(k, serial) on every beat and onSceneTimeout(serial) once a hold
-- reaches SceneUntil (a hold still live after that is released). Story Gaps are Set.GapSeconds or
-- Set.BossGapSeconds (no AfterBoss rule); lastClosingBeat() is -1 outside a track, so a venue booked
-- at the menu swaps at once. A story server never shuffles and publishes NextBossIn 0.
--
-- Beat clock: beat k of the current track is at TrackStartTime + k x 60 / bpm on the
-- workspace:GetServerTimeNow() time base. Every Heartbeat computes the beat from the time, never from
-- a counter, and calls RhythmService.onBeat(k) once per crossed beat, so a hitch catches up beat by
-- beat. A track's beats are 0..TrackLengthBeats - 1 (lengthBeats, at most Set.MaxLengthBeats). The
-- clock runs Rhythm.ScoreLagBeats closing beats past the last one so the last slots close (late
-- batches still score, A:644); then the track ends (StageService.flushSwaps lands the venue swaps
-- booked for this end, then RhythmService.onTrackEnd), and the next track's Gap begins:
-- TrackStartTime = now + the Gap, SetState "Gap" until then and "Playing" from then. The Gap
-- (reports/c2/roblox-architect-showtime.md FD2) is Set.GapSeconds, or Set.BossGapSeconds before a
-- boss row; at least Set.AfterBossGapSeconds after a boss row (arena); at least
-- Set.ShowtimeGapSeconds when a venue swap landed at this end or a Studio requestShowtimeGap is
-- pending (a story hold carries that time instead). TrackStartTime changes on every track start,
-- even when TrackIndex repeats.
--
-- Crowd meter: every hit adds 1 (RhythmService) and a Crowd Push its share (ProgressionService)
-- until CrowdMeter reaches CrowdTarget = Headline.BaseTarget + Headline.PerPlayerTarget x
-- ActivePlayers, fixed when a build starts. Then the headline arms (HeadlineArmed true). It lands on
-- the earliest musicDrops beat at least Headline.CountdownBeats ahead and within
-- Headline.MusicDropWindowBeats of that, else on the next Headline.PhraseBeats line at least
-- CountdownBeats ahead; with fewer than Headline.MinBeats beats left in the track it carries to beat
-- Headline.CarryStartBeat of the next track (HeadlineStartBeat and HeadlineEndBeat stay -1 until that
-- track starts). It lasts Headline.Beats beats, cut at the track end. On its first beat
-- HeadlineDrops +1 and RhythmService.onHeadlineStart pays the contributors; at its end the meter
-- empties and the next target is fixed. Shouts (FireAllClients) keep Ui.ShoutMinGapSeconds apart.
-- DailyRequestTrack: set row number (UTC day % set rows) + 1, as a Content.Tracks index.
-- Sole writer of the ReplicatedStorage attributes SetState, TrackIndex, TrackStartTime, TrackBpm,
-- TrackLengthBeats, TrackKind, TrackRival, TrackClearHits, BossActive, DailyRequestTrack,
-- ActivePlayers, CrowdMeter, CrowdTarget, HeadlineArmed, HeadlineStartBeat, HeadlineEndBeat,
-- HeadlineDrops, SceneIndex, SceneSerial, SceneUntil, NextTrackIndex and NextBossIn. RhythmService
-- is required lazily (it requires this module); StageService requires no service, so it is required
-- directly.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local DayMath = require(ReplicatedStorage.Shared.DayMath)
local RhythmMath = require(ReplicatedStorage.Shared.RhythmMath)
local StageService = require(script.Parent.StageService)

type TrackRow = Content.Track

-- A snapshot of the track now playing (or in its Gap).
export type Track = {
	serial: number, -- bumped by every track start; beats and slots belong to one serial
	rowIndex: number, -- the Content.Tracks index (TrackIndex)
	row: TrackRow,
	startTime: number, -- TrackStartTime: the server time of beat 0
	length: number, -- TrackLengthBeats
	playing: boolean, -- SetState "Playing" (false in the Gap)
	isBoss: boolean,
	isRequest: boolean, -- today's request track (DailyRequestTrack)
	lastBeat: number, -- the last beat the clock has processed (-1 before beat 0)
}

-- StoryService's hooks into the story clock (setStoryHooks).
export type StoryHooks = {
	onTrackEnd: (row: TrackRow, serial: number, swapped: boolean) -> (),
	onBeat: (k: number, serial: number) -> (),
	onSceneTimeout: (serial: number) -> (),
}

type Headline = {
	serial: number, -- the track its beats belong to (the next one when carried)
	start: number,
	endBeat: number, -- exclusive
	started: boolean,
}

-- What the clock calls in RhythmService (required lazily: RhythmService requires this module).
type RhythmApi = {
	onBeat: (k: number) -> (),
	onTrackStart: () -> (),
	onTrackEnd: (row: TrackRow) -> (),
	onHeadlineStart: () -> (),
	activeCount: () -> number,
}

local Attr = Content.Attributes
local Values = Content.Values
local HeadlineCfg = Balance.Headline
local SetCfg = Balance.Set
local StoryCfg = Balance.Story

local NO_BEAT = -1
local NO_ROW = 0 -- NextTrackIndex: no upcoming row known
local NO_SCENE = 0 -- SceneIndex at the menu and outside a scene
local NO_SERIAL = 0 -- hold(): refused (hold serials start at 1)
local NO_UNTIL = 0 -- SceneUntil outside a hold
local NO_BOSS = 0 -- NextBossIn: there are no boss rows
local BOSS_IS_NEXT = 1 -- NextBossIn: the upcoming track is the boss
-- NextBossIn after an upcoming set row: that row (1), the set rows still owed before the boss
-- (BossEveryTracks - setsSinceBoss, the upcoming one already counted) and the boss itself (1).
local BOSS_COUNT_OFFSET = 2
local CUT_MIN_AHEAD_BEATS = 2 -- a cut keeps the beat after the processed one, so clients see it first
local FIRST_ROW = 1 -- the fallback row when no set row is available (Content.Tracks[1] is a set row)
local DEV_TRACK = "Track"
local DEV_FILL_CROWD = "FillCrowd"
local RHYTHM_SERVICE = "RhythmService"
local PHASE_TRACK = "track" -- a track in its Gap or Playing
local PHASE_SCENE = "scene" -- story only: a hold, or the menu

local function remoteEvent(name: string): RemoteEvent
	local folder = ReplicatedStorage:FindFirstChild("Remotes")
	local remote = folder and folder:FindFirstChild(name)
	if remote and remote:IsA("RemoteEvent") then
		return remote
	end
	error("SetService: ReplicatedStorage.Remotes." .. name .. " is missing")
end

local Remotes = {
	Ui_Notify = remoteEvent("Ui_Notify"),
}

local SetService = {}

local _initialized = false
local _mode = Values.ModeArena
local _random = Random.new()
local _rhythm: RhythmApi? = nil
local _hooks: StoryHooks? = nil
local _setRows: { number } = {} -- Content.Tracks indices of the arena's set rows, in order
local _bossRows: { number } = {} -- ...and of its boss rows
local _recent: { number } = {} -- arena: the set rows played last, oldest first
local _bossCursor = 1
local _setsSinceBoss = 0
local _upcoming = NO_ROW -- arena: the row the next track will be (NextTrackIndex)
local _phase = PHASE_TRACK
local _serial = 0
local _rowIndex = 0
local _row: TrackRow? = nil
local _length = 0
local _startTime = 0
local _playing = false
local _lastBeat = NO_BEAT
local _dailyRow = 0
local _crowdMeter = 0
local _crowdTarget = 0
local _headline: Headline? = nil -- armed or running
local _lastHeadline: Headline? = nil -- the last finished one: its late slots still pay x2
local _headlineDrops = 0
local _activePlayers = 0
local _lastShoutAt = -math.huge
local _warnedSerial = 0
local _showtimeGapPending = false -- the next Gap lasts at least Set.ShowtimeGapSeconds
-- The story clock.
local _queued: number? = nil -- the row the live hold's release plays
local _scene = NO_SCENE -- the held Content.Scenes index (SceneIndex)
local _sceneSerial = 0 -- the live (or last) hold's serial (SceneSerial)
local _sceneUntil = NO_UNTIL
local _sceneTimedOut = false -- onSceneTimeout has run for the live hold
local _holds = 0 -- holds started since the server started
local _transitions = 0 -- bumped by every track start, hold and idle

local function rhythm(): RhythmApi
	local api = _rhythm
	if api == nil then
		local module = (script.Parent :: Instance):FindFirstChild(RHYTHM_SERVICE)
		assert(module and module:IsA("ModuleScript"), "SetService: RhythmService is missing")
		local loaded: RhythmApi = require(module) :: any
		api = loaded
		_rhythm = loaded
	end
	return api :: RhythmApi
end

local function setAttr(name: string, value: any)
	if ReplicatedStorage:GetAttribute(name) ~= value then
		ReplicatedStorage:SetAttribute(name, value)
	end
end

local function beatFloor(now: number): number
	local row = _row
	if row == nil then
		return NO_BEAT
	end
	return math.floor(RhythmMath.beatAt(now, _startTime, row.bpm))
end

-- The current track's last closing beat: its last beat plus Rhythm.ScoreLagBeats. The track ends
-- once the clock has processed it.
local function closingBeat(): number
	return _length - 1 + Balance.Rhythm.ScoreLagBeats
end

local function isAvailable(row: TrackRow, now: number): boolean
	return (row.availableFrom == 0 or now >= row.availableFrom)
		and (row.availableUntil == 0 or now < row.availableUntil)
end

-- The first available row of rows from cursor on (wrapping), and the cursor after it.
local function pickNext(rows: { number }, cursor: number, now: number): (number?, number)
	local count = #rows
	for step = 0, count - 1 do
		local position = (cursor - 1 + step) % count + 1
		local rowIndex = rows[position]
		if isAvailable(Content.Tracks[rowIndex], now) then
			return rowIndex, position % count + 1
		end
	end
	return nil, cursor
end

-- How many set rows the recent list holds.
local function recentSize(): number
	return math.max(0, math.min(SetCfg.NoRepeatTracks - 1, #_setRows - 1))
end

local function remember(rowIndex: number)
	table.insert(_recent, rowIndex)
	while #_recent > recentSize() do
		table.remove(_recent, 1)
	end
end

-- A random available set row outside the recent list (at most maxBpm when given); the recent list
-- is ignored when it leaves nothing. nil when no set row is available.
local function pickSet(now: number, maxBpm: number?): number?
	local fresh: { number } = {}
	local available: { number } = {}
	for _, rowIndex in _setRows do
		local row = Content.Tracks[rowIndex]
		if isAvailable(row, now) and (maxBpm == nil or row.bpm <= maxBpm) then
			table.insert(available, rowIndex)
			if table.find(_recent, rowIndex) == nil then
				table.insert(fresh, rowIndex)
			end
		end
	end
	local pool = if #fresh > 0 then fresh else available
	if #pool == 0 then
		return nil
	end
	return pool[_random:NextInteger(1, #pool)]
end

-- The arena's next row: the boss when Set.BossEveryTracks set rows have played, else a shuffled
-- set row.
local function nextRow(): number
	local now = os.time()
	if _setsSinceBoss >= SetCfg.BossEveryTracks and #_bossRows > 0 then
		local bossIndex, cursor = pickNext(_bossRows, _bossCursor, now)
		if bossIndex then
			_bossCursor = cursor
			_setsSinceBoss = 0
			return bossIndex
		end
	end
	local setIndex = pickSet(now, nil)
	if setIndex == nil then
		return FIRST_ROW
	end
	remember(setIndex)
	_setsSinceBoss += 1
	return setIndex
end

-- A fresh arena's first row: a set row of at most Set.OpenerMaxBpm (any row when none is).
local function openerRow(): number
	local setIndex = pickSet(os.time(), SetCfg.OpenerMaxBpm)
	if setIndex == nil then
		return nextRow()
	end
	remember(setIndex)
	_setsSinceBoss += 1
	return setIndex
end

local function requestRow(): number
	return _setRows[DayMath.utcDay(os.time()) % #_setRows + 1]
end

-- NextTrackIndex and NextBossIn: the arena's upcoming row and the tracks until its boss; a story
-- server names the queued row (0 when none) and never a boss count.
local function publishUpcoming()
	if _mode ~= Values.ModeArena then
		setAttr(Attr.NextTrackIndex, _queued or NO_ROW)
		setAttr(Attr.NextBossIn, NO_BOSS)
		return
	end
	setAttr(Attr.NextTrackIndex, _upcoming)
	local bossIn = NO_BOSS
	if #_bossRows > 0 then
		local upcoming = Content.Tracks[_upcoming]
		if upcoming and upcoming.kind == Values.KindBoss then
			bossIn = BOSS_IS_NEXT
		else
			bossIn = math.max(
				BOSS_COUNT_OFFSET,
				SetCfg.BossEveryTracks - _setsSinceBoss + BOSS_COUNT_OFFSET
			)
		end
	end
	setAttr(Attr.NextBossIn, bossIn)
end

-- The story's scene attributes: SceneIndex, SceneSerial, SceneUntil (0 at the menu), SetState
-- "Scene".
local function publishScene()
	setAttr(Attr.SceneIndex, _scene)
	setAttr(Attr.SceneSerial, _sceneSerial)
	setAttr(Attr.SceneUntil, if _scene ~= NO_SCENE then _sceneUntil else NO_UNTIL)
	setAttr(Attr.SetState, Values.SetScene)
end

local function publishHeadline()
	local headline = _headline
	if headline and headline.serial == _serial then
		setAttr(Attr.HeadlineStartBeat, headline.start)
		setAttr(Attr.HeadlineEndBeat, headline.endBeat)
	else
		setAttr(Attr.HeadlineStartBeat, NO_BEAT)
		setAttr(Attr.HeadlineEndBeat, NO_BEAT)
	end
	setAttr(Attr.HeadlineArmed, headline ~= nil)
end

local function refreshActive()
	local count = rhythm().activeCount()
	if count ~= _activePlayers then
		_activePlayers = count
		setAttr(Attr.ActivePlayers, count)
	end
end

local function startHeadline(headline: Headline)
	headline.started = true
	_headlineDrops += 1
	setAttr(Attr.HeadlineDrops, _headlineDrops)
	rhythm().onHeadlineStart()
end

-- The headline is over: the meter empties and the next build's target is fixed now.
local function endHeadline()
	_lastHeadline = _headline
	_headline = nil
	_crowdMeter = 0
	_crowdTarget = RhythmMath.crowdTarget(_activePlayers)
	setAttr(Attr.CrowdTarget, _crowdTarget)
	setAttr(Attr.CrowdMeter, _crowdMeter)
	publishHeadline()
end

-- An armed headline that no longer fits the track carries to the next one.
local function carryHeadline(headline: Headline)
	headline.serial = _serial + 1
	headline.start = HeadlineCfg.CarryStartBeat
	headline.endBeat = HeadlineCfg.CarryStartBeat + HeadlineCfg.Beats
end

local function armHeadline()
	local row = _row
	if row == nil or _headline ~= nil then
		return
	end
	local beatNow = math.max(0, beatFloor(workspace:GetServerTimeNow()))
	local earliest = beatNow + HeadlineCfg.CountdownBeats
	local musicDrop: number? = nil
	for _, beat in row.musicDrops do
		if
			beat >= earliest
			and beat - earliest <= HeadlineCfg.MusicDropWindowBeats
			and (musicDrop == nil or beat < musicDrop)
		then
			musicDrop = beat
		end
	end
	local landing = musicDrop or RhythmMath.nextPhrase(beatNow, HeadlineCfg.CountdownBeats)
	if _length - landing < HeadlineCfg.MinBeats then
		_headline = {
			serial = _serial + 1,
			start = HeadlineCfg.CarryStartBeat,
			endBeat = HeadlineCfg.CarryStartBeat + HeadlineCfg.Beats,
			started = false,
		}
	else
		_headline = {
			serial = _serial,
			start = landing,
			endBeat = math.min(landing + HeadlineCfg.Beats, _length),
			started = false,
		}
	end
	publishHeadline()
end

local function startTrack(rowIndex: number)
	local row = Content.Tracks[rowIndex]
	local previous = _row -- the row that just ended (nil at the first start)
	_phase = PHASE_TRACK
	_transitions += 1
	_serial += 1
	_rowIndex = rowIndex
	_row = row
	_length = math.min(row.lengthBeats, SetCfg.MaxLengthBeats)
	local gap = if row.kind == Values.KindBoss then SetCfg.BossGapSeconds else SetCfg.GapSeconds
	if _mode == Values.ModeArena and previous and previous.kind == Values.KindBoss then
		gap = math.max(gap, SetCfg.AfterBossGapSeconds) -- room for the boss result
	end
	if _showtimeGapPending then
		_showtimeGapPending = false
		gap = math.max(gap, SetCfg.ShowtimeGapSeconds) -- room for Venue Unlock
	end
	_startTime = workspace:GetServerTimeNow() + gap
	_playing = false
	_lastBeat = NO_BEAT
	_dailyRow = requestRow()
	local headline = _headline
	if headline and headline.serial == _serial then
		-- a carried headline: keep it inside this track
		headline.endBeat = math.min(headline.endBeat, _length)
		if headline.start >= headline.endBeat then
			headline.start = 0
			headline.endBeat = math.min(HeadlineCfg.Beats, _length)
		end
	end
	if _mode == Values.ModeArena then
		_upcoming = nextRow()
	else
		_queued = nil
		_scene = NO_SCENE
		_sceneUntil = NO_UNTIL
		setAttr(Attr.SceneIndex, NO_SCENE)
		setAttr(Attr.SceneUntil, NO_UNTIL)
	end
	setAttr(Attr.SetState, Values.SetGap)
	setAttr(Attr.TrackIndex, rowIndex)
	setAttr(Attr.TrackBpm, row.bpm)
	setAttr(Attr.TrackLengthBeats, _length)
	setAttr(Attr.TrackKind, row.kind)
	setAttr(Attr.TrackRival, row.rival)
	setAttr(Attr.TrackClearHits, row.clearHits)
	setAttr(Attr.BossActive, row.kind == Values.KindBoss)
	setAttr(Attr.DailyRequestTrack, _dailyRow)
	setAttr(Attr.TrackStartTime, _startTime)
	publishUpcoming()
	publishHeadline()
	local ok, err = pcall(function()
		rhythm().onTrackStart()
	end)
	if not ok then
		warn("SetService: track start failed: " .. tostring(err))
	end
end

-- The track is over: the venue swaps booked for its end land (one or more lengthen the next Gap; a
-- swap that fails never blocks the rest), a running headline ends with it, an armed one carries to
-- the next track, and RhythmService settles the track (boss results, drops). Returns how many venue
-- swaps landed.
local function endTrack(): number
	local row = _row
	if row == nil then
		return 0
	end
	local landed = 0
	local flushed, swapped = pcall(StageService.flushSwaps)
	if not flushed then
		warn("SetService: venue swaps failed: " .. tostring(swapped))
	elseif swapped > 0 then
		_showtimeGapPending = true
		landed = swapped
	end
	local headline = _headline
	if headline and headline.serial == _serial then
		if headline.started then
			endHeadline()
		else
			carryHeadline(headline)
		end
	end
	rhythm().onTrackEnd(row)
	return landed
end

-- Story: a track that is running ends now, as at its last beat (its slots close, so no late tap
-- scores on it), and the clock leaves it.
local function stopTrack()
	if _phase ~= PHASE_TRACK or _row == nil then
		return
	end
	local ok, err = pcall(endTrack)
	if not ok then
		warn("SetService: track end failed: " .. tostring(err))
	end
	_lastBeat = closingBeat()
	_phase = PHASE_SCENE
	_playing = false
end

-- Story: the menu (no hold, nothing queued).
local function goIdle()
	stopTrack()
	_phase = PHASE_SCENE
	_playing = false
	_queued = nil
	_scene = NO_SCENE
	_sceneUntil = NO_UNTIL
	_sceneTimedOut = false
	_transitions += 1
	publishScene()
	publishUpcoming()
end

-- Story: hold scene sceneIndex for min(seconds + grace, max). Returns the hold's serial, or 0.
local function beginHold(sceneIndex: number, seconds: number): number
	if Content.Scenes[sceneIndex] == nil or not (seconds >= 0) then
		return NO_SERIAL
	end
	stopTrack()
	_phase = PHASE_SCENE
	_playing = false
	_queued = nil
	_holds += 1
	_scene = sceneIndex
	_sceneSerial = _holds
	_sceneUntil = workspace:GetServerTimeNow()
		+ math.min(seconds + StoryCfg.SceneGraceSeconds, StoryCfg.SceneHoldMaxSeconds)
	_sceneTimedOut = false
	_showtimeGapPending = false -- a hold carries the Venue Unlock time (StoryService adds it)
	_transitions += 1
	publishScene()
	publishUpcoming()
	return _sceneSerial
end

-- Story: the live hold ends: the queued row's Gap starts, or the clock idles.
local function releaseHold(serial: number)
	if _phase ~= PHASE_SCENE or _scene == NO_SCENE or serial ~= _sceneSerial then
		return
	end
	local queued = _queued
	_queued = nil
	if queued then
		startTrack(queued)
	else
		goIdle()
	end
end

-- Story: a track ended; StoryService decides what comes next, and the menu when it starts nothing
-- or fails.
local function storyTrackEnded(row: TrackRow, serial: number, swapped: boolean)
	_phase = PHASE_SCENE
	_playing = false
	_scene = NO_SCENE
	local before = _transitions
	local hooks = _hooks
	local ok = true
	if hooks then
		local called, err = pcall(hooks.onTrackEnd, row, serial, swapped)
		if not called then
			ok = false
			warn("SetService: the story's track end failed: " .. tostring(err))
		end
	end
	if not ok or _transitions == before then
		goIdle()
	end
end

-- Story: a hold reached SceneUntil. onSceneTimeout runs once; a hold still live afterwards is
-- released (nobody ever holds the clock past SceneUntil).
local function sceneHeartbeat()
	if _scene == NO_SCENE or _sceneTimedOut then
		return
	end
	if workspace:GetServerTimeNow() < _sceneUntil then
		return
	end
	_sceneTimedOut = true
	local serial = _sceneSerial
	local hooks = _hooks
	if hooks then
		local ok, err = pcall(hooks.onSceneTimeout, serial)
		if not ok then
			warn("SetService: the story's scene timeout failed: " .. tostring(err))
		end
	end
	if _phase == PHASE_SCENE and _scene ~= NO_SCENE and _sceneSerial == serial then
		releaseHold(serial)
	end
end

-- An armed headline past a shortened track carries; a running one ends at the new length.
local function fitHeadline()
	local headline = _headline
	if headline == nil or headline.serial ~= _serial then
		return
	end
	headline.endBeat = math.min(headline.endBeat, _length)
	if not headline.started and headline.start >= headline.endBeat then
		carryHeadline(headline)
	end
	publishHeadline()
end

local function beatBody(k: number)
	local headline = _headline
	if headline and headline.serial == _serial then
		if not headline.started and k >= headline.start then
			startHeadline(headline)
		end
		if headline.started and k >= headline.endBeat then
			endHeadline()
		end
	end
	rhythm().onBeat(k)
	refreshActive()
	local hooks = _hooks
	if _mode == Values.ModeStory and hooks then
		local serial = _serial
		local ok, err = pcall(hooks.onBeat, k, serial)
		if not ok and _warnedSerial ~= serial then
			_warnedSerial = serial -- one warning per track
			warn("SetService: the story's beat " .. k .. " failed: " .. tostring(err))
		end
	end
end

local function onHeartbeat()
	if _phase == PHASE_SCENE then
		sceneHeartbeat()
		return
	end
	local row = _row
	if row == nil then
		return
	end
	local now = workspace:GetServerTimeNow()
	if not _playing then
		if now < _startTime then
			return
		end
		_playing = true
		setAttr(Attr.SetState, Values.SetPlaying)
	end
	local serial = _serial
	local target = beatFloor(now)
	-- closingBeat() is read every beat: a story cut can shorten the track mid-loop.
	while
		_serial == serial
		and _phase == PHASE_TRACK
		and _lastBeat < math.min(target, closingBeat())
	do
		_lastBeat += 1
		local ok, err = pcall(beatBody, _lastBeat)
		if not ok and _warnedSerial ~= serial then
			_warnedSerial = serial -- one warning per track
			warn("SetService: beat " .. _lastBeat .. " failed: " .. tostring(err))
		end
	end
	if _serial == serial and _phase == PHASE_TRACK and _lastBeat >= closingBeat() then
		local ok, result = pcall(endTrack)
		if not ok then
			warn("SetService: track end failed: " .. tostring(result))
		end
		local swapped = if ok and type(result) == "number" then result else 0
		if _mode == Values.ModeStory then
			storyTrackEnded(row, serial, swapped > 0)
		else
			startTrack(_upcoming)
		end
	end
end

-- Public ------------------------------------------------------------------------------------------------

-- The track now playing or in its Gap (nil before init, and in a story server's scene or menu).
function SetService.current(): Track?
	local row = _row
	if row == nil or _phase ~= PHASE_TRACK then
		return nil
	end
	return {
		serial = _serial,
		rowIndex = _rowIndex,
		row = row,
		startTime = _startTime,
		length = _length,
		playing = _playing,
		isBoss = row.kind == Values.KindBoss,
		isRequest = _rowIndex == _dailyRow,
		lastBeat = _lastBeat,
	}
end

-- SetState "Playing".
function SetService.isPlaying(): boolean
	return _row ~= nil and _phase == PHASE_TRACK and _playing
end

local function covers(headline: Headline?, serial: number, slot: number): boolean
	return headline ~= nil
		and headline.serial == serial
		and slot >= headline.start
		and slot < headline.endBeat
end

-- True when slot of track serial is inside the armed, running or last finished headline (x2 pay).
function SetService.isHeadlineSlot(serial: number, slot: number): boolean
	return covers(_headline, serial, slot) or covers(_lastHeadline, serial, slot)
end

-- HeadlineArmed: a headline is armed or running.
function SetService.isHeadlineArmed(): boolean
	return _headline ~= nil
end

function SetService.crowdTarget(): number
	return _crowdTarget
end

-- DailyRequestTrack: the Content.Tracks index that pays Economy.RequestTrackMult today.
function SetService.dailyRequestRow(): number
	return _dailyRow
end

-- Adds n to the Crowd meter (until it is full); a full meter arms the headline.
function SetService.addCrowd(n: number)
	if _row == nil or _headline ~= nil or not (n > 0) then
		return
	end
	_crowdMeter = math.min(_crowdTarget, _crowdMeter + n)
	setAttr(Attr.CrowdMeter, _crowdMeter)
	if _crowdMeter >= _crowdTarget then
		armHeadline()
	end
end

-- The next downbeat (bar line) of the current track and its server time, or (-1, now) in a Gap,
-- outside a track, or when the next bar line is past the track's last beat.
function SetService.nextDownbeat(): (number, number)
	local now = workspace:GetServerTimeNow()
	local row = _row
	if row == nil or _phase ~= PHASE_TRACK or not _playing then
		return NO_BEAT, now
	end
	local bar = RhythmMath.nextBar(beatFloor(now) + 1)
	if bar >= _length then
		return NO_BEAT, now
	end
	return bar, RhythmMath.beatTime(_startTime, row.bpm, bar)
end

-- The current track's last closing beat, in its Gap the coming track's (-1 before init and outside a
-- track, a story scene or menu): a venue booked now swaps when the clock has processed it
-- (ProgressionService writes it as SwapBeat); -1 swaps at once.
function SetService.lastClosingBeat(): number
	if _row == nil or _phase ~= PHASE_TRACK then
		return NO_BEAT
	end
	return closingBeat()
end

-- A shout to every client (Ui_Notify through FireAllClients), at most one per
-- Ui.ShoutMinGapSeconds; one inside the gap is dropped.
function SetService.shout(
	messageId: string,
	a: number?,
	b: number?,
	c: number?,
	displayName: string?
)
	local messageIndex = Content.MessageIndex[messageId]
	local now = os.clock()
	if messageIndex == nil or now - _lastShoutAt < Balance.Ui.ShoutMinGapSeconds then
		return
	end
	_lastShoutAt = now
	Remotes.Ui_Notify:FireAllClients(messageIndex, a, b, c, displayName)
end

-- Public: the story --------------------------------------------------------------------------------------

-- Values.ModeArena or Values.ModeStory (init's mode; enterStory switches a Studio arena).
function SetService.mode(): string
	return _mode
end

function SetService.isStory(): boolean
	return _mode == Values.ModeStory
end

-- StoryService's hooks (one set for the server; a later call replaces them).
function SetService.setStoryHooks(hooks: StoryHooks)
	_hooks = hooks
end

-- Story: the row the live hold's release plays (NextTrackIndex names it).
function SetService.queue(rowIndex: number)
	if _mode ~= Values.ModeStory or Content.Tracks[rowIndex] == nil then
		return
	end
	_queued = rowIndex
	publishUpcoming()
end

-- Story: holds scene sceneIndex (Content.Scenes) for min(seconds + Story.SceneGraceSeconds,
-- Story.SceneHoldMaxSeconds); a running track ends first. Returns the hold's serial (SceneSerial),
-- or 0 when refused.
function SetService.hold(sceneIndex: number, seconds: number): number
	if _mode ~= Values.ModeStory then
		return NO_SERIAL
	end
	return beginHold(sceneIndex, seconds)
end

-- Story: ends the hold whose serial this is (any other serial is ignored): the queued row's Gap,
-- else the menu.
function SetService.release(serial: number)
	if _mode ~= Values.ModeStory then
		return
	end
	releaseHold(serial)
end

-- Story: starts that Content.Tracks row (its Gap, then Playing); a running track ends first.
function SetService.play(rowIndex: number)
	if _mode ~= Values.ModeStory or Content.Tracks[rowIndex] == nil then
		return
	end
	stopTrack()
	startTrack(rowIndex)
end

-- Story: the menu (SetState "Scene", SceneIndex 0, SceneUntil 0); a running track ends first.
function SetService.idle()
	if _mode ~= Values.ModeStory then
		return
	end
	goIdle()
end

-- Story: the menu, with no hold and no track.
function SetService.isIdle(): boolean
	return _mode == Values.ModeStory and _phase == PHASE_SCENE and _scene == NO_SCENE
end

-- Story: the live hold's SceneIndex and SceneSerial ((0, last serial) when none is live).
function SetService.scene(): (number, number)
	if _phase ~= PHASE_SCENE then
		return NO_SCENE, _sceneSerial
	end
	return _scene, _sceneSerial
end

-- Story: the lowest beat cutAt accepts now (the beat after the next one the clock processes).
function SetService.cutFloor(): number
	return _lastBeat + CUT_MIN_AHEAD_BEATS
end

-- Story: the playing track ends after beat - 1 (TrackLengthBeats = beat), clamped to cutFloor()..
-- its length. Returns the new length, or -1 outside a story track.
function SetService.cutAt(beat: number): number
	if _mode ~= Values.ModeStory or _phase ~= PHASE_TRACK or _row == nil or beat ~= beat then
		return NO_BEAT
	end
	local low = SetService.cutFloor()
	if low >= _length then
		return _length
	end
	local cut = math.clamp(math.floor(beat), low, _length)
	if cut ~= _length then
		_length = cut
		setAttr(Attr.TrackLengthBeats, _length)
		fitHeadline()
	end
	return cut
end

-- Studio only (ModeService.convertToStory): this running arena becomes a story server's clock. A
-- running track ends now and the clock idles at the menu.
function SetService.enterStory()
	if not RunService:IsStudio() then
		error("SetService.enterStory is Studio only")
	end
	if not _initialized then
		return
	end
	_mode = Values.ModeStory
	table.clear(_recent)
	_upcoming = NO_ROW
	goIdle()
end

-- Studio only; only Main's DevHooks Showtime reaches it (for a cutscene): the next Gap lasts at
-- least Set.ShowtimeGapSeconds.
function SetService.requestShowtimeGap()
	if not RunService:IsStudio() then
		error("SetService.requestShowtimeGap is Studio only")
	end
	_showtimeGapPending = true
end

-- Studio only; only Main's DevHooks reaches it. Track(trackId): end the current track now (its
-- venue swaps land) and start that row (its Gap first); refused on a story server (StoryService
-- owns its clock). FillCrowd(): the Crowd meter to CrowdTarget - 1, so the next hit arms the
-- headline. Each returns a short string.
function SetService.dev(op: string, first: unknown): string
	if not RunService:IsStudio() then
		error("SetService.dev is Studio only")
	end
	if op == DEV_TRACK then
		if _mode == Values.ModeStory then
			return "story mode"
		end
		if type(first) ~= "string" then
			return "bad arguments"
		end
		local rowIndex = Content.TrackIndex[first]
		if rowIndex == nil then
			return "no track " .. first
		end
		local ok, err = pcall(endTrack)
		if not ok then
			warn("SetService: track end failed: " .. tostring(err))
		end
		local row = Content.Tracks[rowIndex]
		if row.kind == Values.KindBoss then
			_setsSinceBoss = 0
		else
			remember(rowIndex)
			_setsSinceBoss += 1
		end
		startTrack(rowIndex)
		return "ok " .. row.id
	elseif op == DEV_FILL_CROWD then
		if _headline ~= nil then
			return "armed"
		end
		_crowdMeter = math.max(0, _crowdTarget - 1)
		setAttr(Attr.CrowdMeter, _crowdMeter)
		return "ok " .. _crowdMeter .. "/" .. _crowdTarget
	end
	return "unknown op"
end

-- Publishes the crowd attributes, then an arena starts its opener and a story server idles at the
-- menu; starts the clock. Main runs it after StageService.init with ModeService.mode().
function SetService.init(mode: string)
	if _initialized then
		return
	end
	_initialized = true
	_mode = if mode == Values.ModeStory then Values.ModeStory else Values.ModeArena
	for rowIndex, row in Content.Tracks do
		if row.arena ~= false then
			if row.kind == Values.KindBoss then
				table.insert(_bossRows, rowIndex)
			else
				table.insert(_setRows, rowIndex)
			end
		end
	end
	assert(#_setRows > 0, "SetService: Content.Tracks needs at least one arena set row")
	if #_bossRows > 0 then
		_bossCursor = _random:NextInteger(1, #_bossRows)
	end
	_crowdTarget = RhythmMath.crowdTarget(_activePlayers)
	_dailyRow = requestRow()
	setAttr(Attr.HeadlineDrops, _headlineDrops)
	setAttr(Attr.ActivePlayers, _activePlayers)
	setAttr(Attr.CrowdTarget, _crowdTarget)
	setAttr(Attr.CrowdMeter, _crowdMeter)
	setAttr(Attr.DailyRequestTrack, _dailyRow)
	if _mode == Values.ModeStory then
		goIdle()
	else
		startTrack(openerRow())
	end
	RunService.Heartbeat:Connect(onHeartbeat)
end

return table.freeze(SetService)
