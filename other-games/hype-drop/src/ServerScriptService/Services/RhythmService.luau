--!strict
-- RhythmService: scoring and every per-player rhythm state (architecture.md revision 2 A:346-391, the
-- Data Flow A:584-631 and Signature Moments A:1143-1172). It handles Rhythm_TapBatch, judges every
-- tap against SetService's beat clock, pays per-hit, passive, drop, headline and boss Cheers and
-- Fans, schedules each player's drop and publishes the rhythm attributes.
--
-- The timestamp payload (A:597-604): a tap time is a measurement, never an outcome. Each time must
-- be between Rhythm.FutureToleranceSeconds ahead of and Rhythm.MaxTapAgeSeconds behind the receive
-- time, later than the player's last tap, and within Rhythm.MaxTapsPerSecond over the trailing
-- second (the rest are dropped). Shifted by the player's audioOffset setting, it scores only as the
-- first tap of an open beat slot of the current track, judged here with RhythmMath: Easy windows
-- until the first gear, the row's difficulty after; the Studio-only DevWindow "slot" makes any tap
-- in its slot at least Good. A tap on a rest is a miss, ignored until the first gear. A fabricated
-- perfect stream earns what a perfect human earns.
--
-- Pay: per-hit pay is fractional, so the fraction carries in memory (cheersCarry) and one
-- PlayerData.update per batch or beat adds the whole part to cheers and lifetimeEarned (both capped
-- at Economy.CheersCap) together with that batch's Fans, stats and tutorial steps (0 -> 1 on the
-- first hit, 1 -> 2 on the first drop). Drop, headline and boss pay are whole Cheers.
-- Slots close Rhythm.ScoreLagBeats beats late: a tap beat nobody scored adds to missedRun, and
-- Rhythm.ComboGraceBeats of those in a row break the combo. Passive gear pays every beat to a player
-- who tapped within Rhythm.ActiveWindowSeconds.
-- Drops: a full meter arms on the next beat (not within Meter.MinGapBeats of the last drop's end,
-- and in a boss row only before TutorialStep 2). It lands on nextBar(k + Meter.RiserBeats) and lasts
-- RhythmMath.dropBeats(sums) beats, or carries to beat Meter.CarryStartBeat of the next track when it
-- would pass the track end. The booth's DropStartBeat/DropEndBeat publish at once (a carried drop's
-- when its track starts). From arming to the payout the meter is frozen; on the first drop beat it
-- empties and stats.drops +1. The payout comes when the drop's last slot closes: perHitBase x
-- Meter.DropBurstHits (x Meter.PerfectDropBurstMult after a Perfect on the downbeat) and
-- fansForDrop(hits inside the drop), one DropPayout notify. The booth keeps that drop's beats (in
-- the past) until the next drop arms; a new track resets them to -1 (or a carried drop's beats).
-- Sole writer of the player attributes Cheers (and leaderstats.Cheers), TutorialStep, Difficulty,
-- Combo, HypeMeter, DropArmed, Hits, PerfectHits, TapsScored, Drops, Headlines, BossClears, BossHits,
-- BestCombo and DevWindow (Studio), and of the booth attributes DropStartBeat, DropEndBeat and Combo.
-- ProgressionService is required lazily (it requires this module).
-- The story (reports/c4/roblox-architect-story.md): StoryService installs one judge hook
-- (setJudgeHook) told of every judged hit (onHit, with whether it fell inside the player's drop),
-- every miss (a judged Miss, and a tap beat that closed unscored) and every drop's first beat
-- (onDropStart); each call is pcall'd, so a hook error never breaks scoring. A boss row's end
-- records { serial, won } per player for beatRival; bossHitsOf reads the running count.

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local Products = require(ReplicatedStorage.Shared.Config.Products)
local RhythmMath = require(ReplicatedStorage.Shared.RhythmMath)
local Analytics = require(script.Parent.Analytics)
local MonetizationService = require(script.Parent.MonetizationService)
local PlayerData = require(script.Parent.PlayerData)
local RateLimiter = require(script.Parent.RateLimiter)
local SetService = require(script.Parent.SetService)
local StageService = require(script.Parent.StageService)

type Profile = PlayerData.Profile
type Track = SetService.Track
type Sums = RhythmMath.Sums
type TrackRow = Content.Track
type VenueRow = Content.Venue

type Drop = {
	serial: number, -- the track its beats belong to (the next one when carried)
	start: number,
	endBeat: number, -- exclusive
	started: boolean,
	hits: number, -- hits scored on the drop's slots
	perfectDownbeat: boolean, -- a Perfect on the drop's first slot
}

-- A boss row's result for one player (beatRival): the track serial and whether clearHits was met.
type BossResult = { serial: number, won: boolean }

-- What StoryService hears from the judge (RhythmService.setJudgeHook).
export type JudgeHook = {
	onHit: (player: Player, inDrop: boolean) -> (),
	onMiss: (player: Player) -> (),
	onDropStart: (player: Player) -> (),
}

type State = {
	player: Player,
	serial: number, -- the track the slot fields belong to
	lastScoredSlot: number,
	scoredSlots: { [number]: boolean }, -- slots scored and not yet closed
	lastTapTime: number,
	recentTaps: { number }, -- accepted tap times of the trailing second
	combo: number,
	missedRun: number,
	meter: number,
	drop: Drop?, -- armed or running
	lastDropEndTime: number, -- the server time of the last drop's end beat
	cheersCarry: number, -- the fraction of a Cheer not credited yet
	headlineHits: number,
	bossHits: number,
	tapsScored: number,
	lastActiveAt: number, -- os.clock() of the last scored tap
	devWindow: string, -- Studio only: Values.DevWindowSlot | Values.DevWindowNormal
	autoGroove: boolean, -- Studio only
	lastBoss: BossResult?, -- the last boss row this player was settled on
}

-- Everything one batch or beat needs from the profile, read once.
type Context = {
	profile: Profile,
	track: Track,
	sums: Sums,
	venueRow: VenueRow,
	doubleCheers: boolean,
	base: number, -- RhythmMath.perHitBase
	perfectWindow: number,
	goodWindow: number,
	offset: number, -- the audioOffset setting in seconds
	inTutorial: boolean, -- TutorialStep < Tutorial.DoneStep: rests are ignored, windows are Easy
}

-- What one batch or beat adds to the profile, applied by one PlayerData.update.
type Delta = {
	cheers: { [string]: number }, -- Analytics source -> Cheers (fractional for Hit and Passive)
	fans: { [string]: number }, -- Analytics source -> Fans
	hits: number,
	perfects: number,
	drops: number,
	headlines: number,
	bossClears: number,
	bestCombo: number,
	firstHit: boolean,
	firstDrop: boolean,
}

type Committed = {
	cheers: number, -- the balances after the update
	fans: number,
	tutorialFrom: number,
	tutorialTo: number,
	headlinesFrom: number,
}

type Payout = { cheers: number, fans: number, perfect: boolean }

-- What this module calls in ProgressionService (required lazily: it requires this module).
type ProgressionApi = {
	publish: (player: Player) -> (),
	onHeadline: (player: Player) -> (),
	onBossClear: (player: Player) -> (),
}

local Attr = Content.Attributes
local Values = Content.Values
local Steps = Content.TutorialSteps
local Sources = Analytics.Sources
local RhythmCfg = Balance.Rhythm
local MeterCfg = Balance.Meter

local REMOTE_TAP_BATCH = "Rhythm_TapBatch"
local PASS_DOUBLE_CHEERS = "DoubleCheers" -- the Products.Passes key RhythmMath's pass mult follows
local AUDIO_OFFSET_KEY = "audioOffset" -- the Content.Settings key scoring reads
local PROGRESSION_SERVICE = "ProgressionService"
local PERFECT = RhythmMath.Judgements.Perfect
local MISS = RhythmMath.Judgements.Miss
local NO_SLOT = -1
local NO_BEAT = -1
local NO_COMBO = 0
local CROWD_PER_HIT = 1 -- the Crowd meter counts hits (Headline targets are hit counts)
local TRAILING_SECONDS = 1 -- Rhythm.MaxTapsPerSecond counts the taps of the trailing second
local MIN_BOSS_RESULT_HITS = 1 -- a boss row with at least this many hits gets a result
local PERFECT_DROP = 1 -- DropPayout c: 1 = a Perfect Drop
local PLAIN_DROP = 0
local MESSAGE_DROP_PAYOUT = "DropPayout"
local MESSAGE_HEADLINE_BONUS = "HeadlineBonus"
local MESSAGE_BOSS_CLEARED = "BossCleared"
local MESSAGE_BOSS_LOST = "BossLost"
local MESSAGE_SHOUT_BOSS = "ShoutBoss"
local DEV_WINDOW = "Window"
local DEV_AUTO_GROOVE = "AutoGroove"
local DEV_SNAPSHOT = "Snapshot"

local function remoteEvent(name: string): RemoteEvent
	local folder = ReplicatedStorage:FindFirstChild("Remotes")
	local remote = folder and folder:FindFirstChild(name)
	if remote and remote:IsA("RemoteEvent") then
		return remote
	end
	error("RhythmService: ReplicatedStorage.Remotes." .. name .. " is missing")
end

local Remotes = {
	Rhythm_TapBatch = remoteEvent(REMOTE_TAP_BATCH),
	Ui_Notify = remoteEvent("Ui_Notify"),
}

local RhythmService = {}

local _initialized = false
local _states: { [Player]: State } = {}
local _progression: ProgressionApi? = nil
local _warnedSerial = 0
local _judgeHook: JudgeHook? = nil

local function progression(): ProgressionApi
	local api = _progression
	if api == nil then
		local module = (script.Parent :: Instance):FindFirstChild(PROGRESSION_SERVICE)
		assert(
			module and module:IsA("ModuleScript"),
			"RhythmService: ProgressionService is missing"
		)
		local loaded: ProgressionApi = require(module) :: any
		api = loaded
		_progression = loaded
	end
	return api :: ProgressionApi
end

-- Helpers ----------------------------------------------------------------------------------------------

local function isFinite(value: number): boolean
	return value == value and value ~= math.huge and value ~= -math.huge
end

local function setIfChanged(instance: Instance, name: string, value: any)
	if instance:GetAttribute(name) ~= value then
		instance:SetAttribute(name, value)
	end
end

local function notify(player: Player, messageId: string, a: number?, b: number?, c: number?)
	local messageIndex = Content.MessageIndex[messageId]
	if messageIndex and player.Parent == Players then
		Remotes.Ui_Notify:FireClient(player, messageIndex, a, b, c)
	end
end

local function warnOnce(serial: number, message: string)
	if _warnedSerial ~= serial then
		_warnedSerial = serial -- one warning per track
		warn(message)
	end
end

local function newState(player: Player): State
	return {
		player = player,
		serial = 0,
		lastScoredSlot = NO_SLOT,
		scoredSlots = {},
		lastTapTime = -math.huge,
		recentTaps = {},
		combo = NO_COMBO,
		missedRun = 0,
		meter = 0,
		drop = nil,
		lastDropEndTime = -math.huge,
		cheersCarry = 0,
		headlineHits = 0,
		bossHits = 0,
		tapsScored = 0,
		lastActiveAt = -math.huge,
		devWindow = Values.DevWindowNormal,
		autoGroove = false,
		lastBoss = nil,
	}
end

local function newDelta(): Delta
	return {
		cheers = {},
		fans = {},
		hits = 0,
		perfects = 0,
		drops = 0,
		headlines = 0,
		bossClears = 0,
		bestCombo = 0,
		firstHit = false,
		firstDrop = false,
	}
end

local function isEmpty(delta: Delta): boolean
	return next(delta.cheers) == nil
		and next(delta.fans) == nil
		and delta.hits == 0
		and delta.drops == 0
		and delta.headlines == 0
		and delta.bossClears == 0
end

local function addCheers(delta: Delta, source: string, amount: number)
	if amount > 0 and isFinite(amount) then
		delta.cheers[source] = (delta.cheers[source] or 0) + amount
	end
end

local function addFans(delta: Delta, source: string, amount: number)
	if amount > 0 and isFinite(amount) then
		delta.fans[source] = (delta.fans[source] or 0) + amount
	end
end

-- The judge hook's calls, each in pcall (one warning per track).
local function hookHit(state: State, inDrop: boolean)
	local hook = _judgeHook
	if hook then
		local ok, err = pcall(hook.onHit, state.player, inDrop)
		if not ok then
			warnOnce(state.serial, "RhythmService: the judge hook (hit) failed: " .. tostring(err))
		end
	end
end

local function hookMiss(state: State)
	local hook = _judgeHook
	if hook then
		local ok, err = pcall(hook.onMiss, state.player)
		if not ok then
			warnOnce(state.serial, "RhythmService: the judge hook (miss) failed: " .. tostring(err))
		end
	end
end

local function hookDropStart(state: State)
	local hook = _judgeHook
	if hook then
		local ok, err = pcall(hook.onDropStart, state.player)
		if not ok then
			warnOnce(state.serial, "RhythmService: the judge hook (drop) failed: " .. tostring(err))
		end
	end
end

-- A new track serial clears the slot bookkeeping.
local function syncSerial(state: State, serial: number)
	if state.serial ~= serial then
		state.serial = serial
		state.lastScoredSlot = NO_SLOT
		table.clear(state.scoredSlots)
	end
end

local function makeContext(state: State, track: Track): Context?
	local profile = PlayerData.get(state.player)
	local venueRow = if profile then Content.Venues[profile.venue] else nil
	if profile == nil or venueRow == nil then
		return nil
	end
	syncSerial(state, track.serial)
	local sums = RhythmMath.sums(profile.gear)
	local doubleCheers = MonetizationService.ownsPass(state.player, PASS_DOUBLE_CHEERS)
	local difficulty = RhythmMath.difficultyFor(profile.tutorialStep, track.row)
	local perfectWindow, goodWindow =
		RhythmMath.windowsFor(difficulty, track.row.bpm, state.devWindow == Values.DevWindowSlot)
	local offsetIndex = profile.settings[AUDIO_OFFSET_KEY]
		or Content.SettingByKey[AUDIO_OFFSET_KEY].default
	return {
		profile = profile,
		track = track,
		sums = sums,
		venueRow = venueRow,
		doubleCheers = doubleCheers,
		base = RhythmMath.perHitBase(sums, venueRow, doubleCheers, track.isRequest),
		perfectWindow = perfectWindow,
		goodWindow = goodWindow,
		offset = RhythmMath.offsetSeconds(offsetIndex),
		inTutorial = profile.tutorialStep < Balance.Tutorial.DoneStep,
	}
end

-- The booth's DropStartBeat/DropEndBeat: the drop's beats while it belongs to the track now playing,
-- else -1.
local function publishDropBeats(state: State, serial: number)
	local booth = StageService.boothModel(state.player)
	if booth == nil then
		return
	end
	local drop = state.drop
	if drop and drop.serial == serial then
		setIfChanged(booth, Attr.DropEndBeat, drop.endBeat)
		setIfChanged(booth, Attr.DropStartBeat, drop.start)
	else
		setIfChanged(booth, Attr.DropStartBeat, NO_BEAT)
		setIfChanged(booth, Attr.DropEndBeat, NO_BEAT)
	end
end

local function setLeaderCheers(player: Player, cheers: number)
	local folder = player:FindFirstChild(Attr.LeaderstatsFolder)
	local stat = if folder then folder:FindFirstChild(Attr.LeaderCheers) else nil
	if stat and stat:IsA("IntValue") and stat.Value ~= cheers then
		stat.Value = cheers
	end
end

-- Publish ------------------------------------------------------------------------------------------------

-- Every attribute this module writes, from the profile and the rhythm state (unchanged values are
-- skipped). Other services call it after they change cheers, tutorialStep or stats.
function RhythmService.publish(player: Player)
	if player.Parent ~= Players then
		return
	end
	local state = _states[player]
	local profile = PlayerData.get(player)
	local track = SetService.current()
	if profile then
		local stats = profile.stats
		setIfChanged(player, Attr.Cheers, profile.cheers)
		setLeaderCheers(player, profile.cheers)
		setIfChanged(player, Attr.TutorialStep, profile.tutorialStep)
		setIfChanged(player, Attr.Hits, stats.hits)
		setIfChanged(player, Attr.PerfectHits, stats.perfects)
		setIfChanged(player, Attr.Drops, stats.drops)
		setIfChanged(player, Attr.Headlines, stats.headlines)
		setIfChanged(player, Attr.BossClears, stats.bossClears)
		setIfChanged(player, Attr.BestCombo, stats.bestCombo)
		if track then
			setIfChanged(
				player,
				Attr.Difficulty,
				RhythmMath.difficultyFor(profile.tutorialStep, track.row)
			)
		end
	end
	local drop = if state then state.drop else nil
	local combo = if state then state.combo else NO_COMBO
	setIfChanged(player, Attr.Combo, combo)
	setIfChanged(player, Attr.HypeMeter, if state then state.meter else 0)
	setIfChanged(player, Attr.DropArmed, drop ~= nil and not drop.started)
	setIfChanged(player, Attr.TapsScored, if state then state.tapsScored else 0)
	setIfChanged(player, Attr.BossHits, if state then state.bossHits else 0)
	local booth = StageService.boothModel(player)
	if booth then
		setIfChanged(booth, Attr.Combo, combo)
	end
end

-- Commit ---------------------------------------------------------------------------------------------

-- One PlayerData.update for everything in delta; nil when the update was refused.
local function commit(state: State, delta: Delta): Committed?
	local cheersTotal = 0
	for _, amount in delta.cheers do
		cheersTotal += amount
	end
	local fansTotal = 0
	for _, amount in delta.fans do
		fansTotal += amount
	end
	local carry = state.cheersCarry + cheersTotal
	local whole = math.floor(carry)
	local cap = Balance.Economy.CheersCap
	local result: Committed =
		{ cheers = 0, fans = 0, tutorialFrom = 0, tutorialTo = 0, headlinesFrom = 0 }
	local ok = PlayerData.update(state.player, function(draft: Profile)
		local stats = draft.stats
		draft.cheers = math.min(cap, draft.cheers + whole)
		draft.lifetimeEarned = math.min(cap, draft.lifetimeEarned + whole)
		draft.fans += fansTotal
		result.headlinesFrom = stats.headlines
		stats.hits += delta.hits
		stats.perfects += delta.perfects
		stats.drops += delta.drops
		stats.headlines += delta.headlines
		stats.bossClears += delta.bossClears
		stats.bestCombo = math.max(stats.bestCombo, delta.bestCombo)
		result.tutorialFrom = draft.tutorialStep
		if delta.firstHit and draft.tutorialStep == Steps.New then
			draft.tutorialStep = Steps.FirstHit
		end
		if delta.firstDrop and draft.tutorialStep == Steps.FirstHit then
			draft.tutorialStep = Steps.FirstDrop
		end
		result.tutorialTo = draft.tutorialStep
		result.cheers = draft.cheers
		result.fans = draft.fans
	end)
	if not ok then
		return nil
	end
	state.cheersCarry = carry - whole
	return result
end

-- Analytics for a committed delta: the economy events and the funnel steps it crossed.
local function report(player: Player, delta: Delta, result: Committed)
	for source, amount in delta.cheers do
		Analytics.cheersSource(player, source, amount, result.cheers)
	end
	for source, amount in delta.fans do
		Analytics.fansSource(player, source, amount, result.fans)
	end
	if result.tutorialFrom < Steps.FirstHit and result.tutorialTo >= Steps.FirstHit then
		Analytics.onboarding(player, Analytics.Steps.FirstHit)
	end
	if result.tutorialFrom < Steps.FirstDrop and result.tutorialTo >= Steps.FirstDrop then
		Analytics.onboarding(player, Analytics.Steps.FirstDrop)
	end
	if delta.headlines > 0 and result.headlinesFrom == 0 then
		Analytics.onboarding(player, Analytics.Steps.FirstHeadline)
	end
end

-- Commits a non-empty delta (with its analytics; new Fans refresh ProgressionService's attributes),
-- then publishes. Returns the committed balances, or nil when nothing was committed.
local function finish(state: State, delta: Delta): Committed?
	local result: Committed? = nil
	if not isEmpty(delta) then
		result = commit(state, delta)
		if result then
			report(state.player, delta, result)
			if next(delta.fans) ~= nil then
				progression().publish(state.player)
			end
		end
	end
	RhythmService.publish(state.player)
	return result
end

-- Scoring ----------------------------------------------------------------------------------------------

-- Rhythm.MaxTapsPerSecond over the trailing second: true (and recorded) while under the cap.
local function allowRate(state: State, t: number): boolean
	local recent = state.recentTaps
	local cutoff = t - TRAILING_SECONDS
	while #recent > 0 and recent[1] <= cutoff do
		table.remove(recent, 1)
	end
	if #recent >= RhythmCfg.MaxTapsPerSecond then
		return false
	end
	table.insert(recent, t)
	return true
end

local function applyMiss(state: State)
	state.combo = NO_COMBO
	if state.drop == nil then
		state.meter = math.max(0, state.meter - MeterCfg.LossPerMiss)
	end
	hookMiss(state)
end

local function applyHit(state: State, ctx: Context, delta: Delta, slot: number, judgement: string)
	local track = ctx.track
	state.combo += 1
	state.missedRun = 0
	delta.bestCombo = math.max(delta.bestCombo, state.combo)
	local drop = state.drop
	local inDrop = drop ~= nil
		and drop.serial == track.serial
		and slot >= drop.start
		and slot < drop.endBeat
	local bossLocked = track.isBoss and ctx.profile.tutorialStep >= Steps.FirstDrop
	if drop == nil and not bossLocked then
		local firstDropPending = ctx.profile.stats.drops == 0
		local gain = RhythmMath.meterGain(judgement, ctx.sums, firstDropPending)
		state.meter = math.min(MeterCfg.Max, state.meter + gain)
	end
	local inHeadline = SetService.isHeadlineSlot(track.serial, slot)
	local pay = RhythmMath.perHit(ctx.base, judgement, state.combo, inDrop, ctx.sums, inHeadline)
	addCheers(delta, Sources.Hit, pay)
	SetService.addCrowd(CROWD_PER_HIT)
	delta.hits += 1
	if judgement == PERFECT then
		delta.perfects += 1
	end
	if inDrop and drop then
		drop.hits += 1
		if slot == drop.start and judgement == PERFECT then
			drop.perfectDownbeat = true
		end
	end
	if track.isBoss then
		state.bossHits += 1
	end
	state.headlineHits += 1
	delta.firstHit = true
	hookHit(state, inDrop)
end

-- Scores one tap at client time t (true when it was judged): the first tap of an open slot of the
-- current track, shifted by the audio offset.
local function scoreTap(state: State, ctx: Context, delta: Delta, t: number): boolean
	local track = ctx.track
	local row = track.row
	local adjusted = t - ctx.offset
	local slot = RhythmMath.slotOf(adjusted, track.startTime, row.bpm)
	if slot < 0 or slot >= track.length or slot <= state.lastScoredSlot then
		return false
	end
	if slot <= track.lastBeat - RhythmCfg.ScoreLagBeats then
		return false -- that slot has closed
	end
	local tapBeat = RhythmMath.isTapBeat(row.pattern, slot)
	if not tapBeat and ctx.inTutorial then
		return false -- rests are ignored until the first gear
	end
	state.lastScoredSlot = slot
	state.scoredSlots[slot] = true
	state.tapsScored += 1
	state.lastActiveAt = os.clock()
	local judgement = MISS
	if tapBeat then
		local beat = RhythmMath.beatTime(track.startTime, row.bpm, slot)
		judgement = RhythmMath.judge(math.abs(adjusted - beat), ctx.perfectWindow, ctx.goodWindow)
	end
	if judgement == MISS then
		applyMiss(state)
	else
		applyHit(state, ctx, delta, slot, judgement)
	end
	return true
end

-- Drops ------------------------------------------------------------------------------------------------

local function canArm(state: State, ctx: Context): boolean
	if ctx.track.isBoss and ctx.profile.tutorialStep >= Steps.FirstDrop then
		return false
	end
	local gap = MeterCfg.MinGapBeats * RhythmMath.period(ctx.track.row.bpm)
	return workspace:GetServerTimeNow() >= state.lastDropEndTime + gap
end

local function armDrop(state: State, ctx: Context, k: number)
	local track = ctx.track
	local length = RhythmMath.dropBeats(ctx.sums)
	local start = RhythmMath.nextBar(k + MeterCfg.RiserBeats)
	local serial = track.serial
	if start + length > track.length then
		serial = track.serial + 1 -- carried to the next track
		start = MeterCfg.CarryStartBeat
	end
	state.drop = {
		serial = serial,
		start = start,
		endBeat = start + length,
		started = false,
		hits = 0,
		perfectDownbeat = false,
	}
	publishDropBeats(state, track.serial)
end

-- The drop's payout into delta; the drop is over.
local function payDrop(state: State, ctx: Context, delta: Delta, drop: Drop): Payout
	local mult = if drop.perfectDownbeat then MeterCfg.PerfectDropBurstMult else 1
	local cheers = math.floor(ctx.base * MeterCfg.DropBurstHits * mult)
	local fans = RhythmMath.fansForDrop(ctx.venueRow, drop.hits)
	addCheers(delta, Sources.Drop, cheers)
	addFans(delta, Sources.Drop, fans)
	state.lastDropEndTime =
		RhythmMath.beatTime(ctx.track.startTime, ctx.track.row.bpm, drop.endBeat)
	state.drop = nil -- the booth keeps its beats until the next drop arms or the track ends
	return { cheers = cheers, fans = fans, perfect = drop.perfectDownbeat }
end

local function notifyPayout(player: Player, payout: Payout)
	notify(
		player,
		MESSAGE_DROP_PAYOUT,
		payout.cheers,
		payout.fans,
		if payout.perfect then PERFECT_DROP else PLAIN_DROP
	)
end

-- Beats ------------------------------------------------------------------------------------------------

local function beatFor(state: State, track: Track, k: number)
	local player = state.player
	if StageService.boothIndexOf(player) <= 0 or not PlayerData.canWrite(player) then
		return
	end
	local ctx = makeContext(state, track)
	if ctx == nil then
		return
	end
	local delta = newDelta()
	local touched = false
	local payout: Payout? = nil
	-- 1. The slot Rhythm.ScoreLagBeats behind closes.
	local closing = k - RhythmCfg.ScoreLagBeats
	if closing >= 0 and closing < track.length then
		if RhythmMath.isTapBeat(track.row.pattern, closing) and not state.scoredSlots[closing] then
			state.missedRun += 1
			if state.missedRun >= RhythmCfg.ComboGraceBeats and state.combo > NO_COMBO then
				state.combo = NO_COMBO
				touched = true
			end
			hookMiss(state) -- an unscored tap beat
		end
		state.scoredSlots[closing] = nil
	end
	-- 2. The drop's first beat, then its payout once its last slot has closed.
	local drop = state.drop
	if drop and drop.serial == track.serial then
		if not drop.started and k >= drop.start then
			drop.started = true
			state.meter = 0
			delta.drops += 1
			delta.firstDrop = true
			touched = true
			hookDropStart(state)
		end
		if drop.started and k >= drop.endBeat - 1 + RhythmCfg.ScoreLagBeats then
			payout = payDrop(state, ctx, delta, drop)
			touched = true
		end
	end
	-- 3. A full meter arms the next drop.
	if
		k < track.length
		and state.drop == nil
		and state.meter >= MeterCfg.Max
		and canArm(state, ctx)
	then
		armDrop(state, ctx, k)
		touched = true
	end
	-- 4. Studio AutoGroove: a Perfect on every tap beat, through the same scoring.
	if state.autoGroove and k < track.length and RhythmMath.isTapBeat(track.row.pattern, k) then
		local t = RhythmMath.beatTime(track.startTime, track.row.bpm, k) + ctx.offset
		if scoreTap(state, ctx, delta, t) then
			touched = true
		end
	end
	-- 5. Passive gear pays an active player every beat.
	if k < track.length and os.clock() - state.lastActiveAt <= RhythmCfg.ActiveWindowSeconds then
		local passive = RhythmMath.passivePerBeat(ctx.sums, ctx.venueRow, ctx.doubleCheers)
		if passive > 0 then
			addCheers(delta, Sources.Passive, passive)
			touched = true
		end
	end
	if not touched then
		return
	end
	local result = finish(state, delta)
	if payout and result then
		notifyPayout(player, payout)
	end
end

-- The handler ------------------------------------------------------------------------------------------

local function onTapBatch(player: Player, taps: unknown)
	if not RateLimiter.allow(player, REMOTE_TAP_BATCH) then
		return
	end
	if typeof(taps) ~= "table" then
		return
	end
	local times: { number } = {}
	for index, value in ipairs(taps :: { unknown }) do
		if index > RhythmCfg.MaxTapsPerBatch then
			break
		end
		if typeof(value) ~= "number" or not isFinite(value :: number) then
			return -- a malformed batch is dropped whole
		end
		table.insert(times, value :: number)
	end
	if #times == 0 then
		return
	end
	if StageService.boothIndexOf(player) <= 0 or not PlayerData.canWrite(player) then
		return
	end
	local state = _states[player]
	local track = SetService.current()
	if state == nil or track == nil then
		return
	end
	-- No Playing check: in a Gap, SetService.current() is the next track, so scoreTap refuses every
	-- tap whose slot is negative and scores only an early tap on beat 0 (the shared slotOf rule
	-- BeatInput predicts with), whatever the batch's arrival time.
	local ctx = makeContext(state, track)
	if ctx == nil then
		return
	end
	local received = workspace:GetServerTimeNow()
	local delta = newDelta()
	local scored = false
	for _, t in times do
		local age = received - t
		if
			age >= -RhythmCfg.FutureToleranceSeconds
			and age <= RhythmCfg.MaxTapAgeSeconds
			and t > state.lastTapTime
			and allowRate(state, t)
		then
			state.lastTapTime = t
			if scoreTap(state, ctx, delta, t) then
				scored = true
			end
		end
	end
	if scored then
		finish(state, delta)
	end
end

-- Track ends -------------------------------------------------------------------------------------------

-- One player's end of a track: a running drop pays now and an armed one carries; a boss row pays a
-- win or sends the loss. True when the player beat the rival.
local function trackEndFor(state: State, track: Track, row: TrackRow): boolean
	local player = state.player
	local bossHits = state.bossHits
	state.bossHits = 0
	if row.kind == Values.KindBoss then
		state.lastBoss = {
			serial = track.serial,
			won = row.clearHits > 0 and bossHits >= row.clearHits,
		}
	end
	if player.Parent ~= Players or not PlayerData.canWrite(player) then
		return false
	end
	local ctx = makeContext(state, track)
	if ctx == nil then
		return false
	end
	local delta = newDelta()
	local payout: Payout? = nil
	local drop = state.drop
	if drop and drop.serial == track.serial then
		if drop.started then
			payout = payDrop(state, ctx, delta, drop)
		else
			local length = drop.endBeat - drop.start
			drop.serial = track.serial + 1
			drop.start = MeterCfg.CarryStartBeat
			drop.endBeat = MeterCfg.CarryStartBeat + length
			publishDropBeats(state, track.serial)
		end
	end
	local reward: Payout? = nil
	if row.kind == Values.KindBoss and row.clearHits > 0 then
		if bossHits >= row.clearHits then
			local cheers = math.floor(ctx.base * row.rewardHits)
			local fans = RhythmMath.bossFans(ctx.venueRow, row)
			addCheers(delta, Sources.Boss, cheers)
			addFans(delta, Sources.Boss, fans)
			delta.bossClears += 1
			reward = { cheers = cheers, fans = fans, perfect = false }
		elseif bossHits >= MIN_BOSS_RESULT_HITS then
			notify(player, MESSAGE_BOSS_LOST, row.rival)
			Analytics.custom(player, Analytics.Custom.BossLost, nil, ctx.profile.venue)
		end
	end
	local result = finish(state, delta)
	if result == nil then
		return false
	end
	if payout then
		notifyPayout(player, payout)
	end
	if reward then
		notify(player, MESSAGE_BOSS_CLEARED, reward.cheers, reward.fans, row.rival)
		Analytics.custom(player, Analytics.Custom.BossClear, nil, ctx.profile.venue)
		progression().onBossClear(player)
		return true
	end
	return false
end

local function payHeadline(state: State, track: Track, coop: number)
	local player = state.player
	if not PlayerData.canWrite(player) then
		return
	end
	local ctx = makeContext(state, track)
	if ctx == nil then
		return
	end
	local delta = newDelta()
	local cheers = math.floor(ctx.base * Balance.Headline.BonusHits * coop)
	local fans = RhythmMath.fansForHeadline(ctx.venueRow, coop)
	addCheers(delta, Sources.Headline, cheers)
	addFans(delta, Sources.Headline, fans)
	delta.headlines += 1
	if finish(state, delta) == nil then
		return
	end
	notify(player, MESSAGE_HEADLINE_BONUS, cheers, fans)
	progression().onHeadline(player)
end

-- Public: SetService's clock ---------------------------------------------------------------------------

-- Beat k of the current track was crossed (SetService calls it once per beat, in order).
function RhythmService.onBeat(k: number)
	local track = SetService.current()
	if track == nil then
		return
	end
	for player, state in _states do
		if player.Parent == Players then
			local ok, err = pcall(beatFor, state, track, k)
			if not ok then
				warnOnce(
					track.serial,
					"RhythmService: beat failed for " .. player.Name .. ": " .. tostring(err)
				)
			end
		end
	end
end

-- A new track: slots restart, boss hits clear, carried drops publish their beats.
function RhythmService.onTrackStart()
	local track = SetService.current()
	if track == nil then
		return
	end
	for player, state in _states do
		syncSerial(state, track.serial)
		state.bossHits = 0
		local drop = state.drop
		if drop and drop.serial < track.serial then
			state.drop = nil -- its track ended while this player could not be paid
		elseif drop and drop.serial == track.serial then
			drop.endBeat = math.min(drop.endBeat, track.length)
		end
		publishDropBeats(state, track.serial)
		RhythmService.publish(player)
	end
end

-- The current track ends (SetService, before the next track starts).
function RhythmService.onTrackEnd(row: TrackRow)
	local track = SetService.current()
	if track == nil then
		return
	end
	local winners = 0
	for player, state in _states do
		local ok, result = pcall(trackEndFor, state, track, row)
		if not ok then
			warnOnce(
				track.serial,
				"RhythmService: track end failed for " .. player.Name .. ": " .. tostring(result)
			)
		elseif result then
			winners += 1
		end
	end
	if winners > 0 then
		SetService.shout(MESSAGE_SHOUT_BOSS, winners, row.rival)
	end
end

-- The headline drop's first beat: every player with Headline.MinHits hits since the last one gets
-- perHitBase x Headline.BonusHits x coop Cheers and fansForHeadline Fans (coop from the number of
-- contributors), then every player's count starts again.
function RhythmService.onHeadlineStart()
	local track = SetService.current()
	if track == nil then
		return
	end
	local contributors: { State } = {}
	for player, state in _states do
		if player.Parent == Players and state.headlineHits >= Balance.Headline.MinHits then
			table.insert(contributors, state)
		end
		state.headlineHits = 0
	end
	if #contributors == 0 then
		return
	end
	local coop = RhythmMath.coopMult(#contributors)
	for _, state in contributors do
		local ok, err = pcall(payHeadline, state, track, coop)
		if not ok then
			warnOnce(track.serial, "RhythmService: headline pay failed: " .. tostring(err))
		end
	end
end

-- Players who scored a tap within Rhythm.ActiveWindowSeconds (ActivePlayers, CrowdTarget).
function RhythmService.activeCount(): number
	local now = os.clock()
	local count = 0
	for player, state in _states do
		if
			player.Parent == Players
			and now - state.lastActiveAt <= RhythmCfg.ActiveWindowSeconds
		then
			count += 1
		end
	end
	return count
end

-- Public: other services -------------------------------------------------------------------------------

-- Boost_Use's HypeShot check: playing a set row, no drop armed or running, the meter not full and
-- Meter.MinGapBeats past the last drop.
function RhythmService.canUseHypeShot(player: Player): boolean
	local state = _states[player]
	local track = SetService.current()
	if state == nil or track == nil or not track.playing or track.isBoss then
		return false
	end
	if state.drop ~= nil or state.meter >= MeterCfg.Max then
		return false
	end
	local gap = MeterCfg.MinGapBeats * RhythmMath.period(track.row.bpm)
	return workspace:GetServerTimeNow() >= state.lastDropEndTime + gap
end

-- A Hype Shot: the meter is full; the drop arms on the next beat under the normal rules.
function RhythmService.useHypeShot(player: Player): boolean
	local state = _states[player]
	if state == nil then
		return false
	end
	state.meter = MeterCfg.Max
	RhythmService.publish(player)
	return true
end

-- StoryService's judge hook (one for the server; a later call replaces it).
function RhythmService.setJudgeHook(hook: JudgeHook)
	_judgeHook = hook
end

-- True when the player beat the rival on the boss row of track serial (its end has been settled).
function RhythmService.beatRival(player: Player, serial: number): boolean
	local state = _states[player]
	local result = if state then state.lastBoss else nil
	return result ~= nil and result.serial == serial and result.won
end

-- The player's boss hits on the boss row playing now (0 outside one).
function RhythmService.bossHitsOf(player: Player): number
	local state = _states[player]
	return if state then state.bossHits else 0
end

-- Join (Main, after StageService.applyProfile): the rhythm state and every attribute.
function RhythmService.onJoin(player: Player)
	if player.Parent ~= Players then
		return
	end
	if _states[player] == nil then
		_states[player] = newState(player)
	end
	RhythmService.publish(player)
end

-- Leave (Main, before StageService.clear): the state goes and the booth's beats and combo reset.
function RhythmService.clear(player: Player)
	_states[player] = nil
	local booth = StageService.boothModel(player)
	if booth then
		setIfChanged(booth, Attr.DropStartBeat, NO_BEAT)
		setIfChanged(booth, Attr.DropEndBeat, NO_BEAT)
		setIfChanged(booth, Attr.Combo, NO_COMBO)
	end
end

-- Studio only; only Main's DevHooks reaches it. Window(player, "slot" | "normal"): the judgement
-- window (and the DevWindow attribute). AutoGroove(player, bool): a Perfect on every tap beat.
-- Snapshot(player): the rhythm state as JSON.
function RhythmService.dev(op: string, player: Player, first: unknown): string
	if not RunService:IsStudio() then
		error("RhythmService.dev is Studio only")
	end
	local state = _states[player]
	if state == nil then
		return "not ready"
	end
	if op == DEV_WINDOW then
		if first ~= Values.DevWindowSlot and first ~= Values.DevWindowNormal then
			return "bad arguments"
		end
		state.devWindow = first :: string
		player:SetAttribute(Attr.DevWindow, state.devWindow)
		return "ok " .. state.devWindow
	elseif op == DEV_AUTO_GROOVE then
		if type(first) ~= "boolean" then
			return "bad arguments"
		end
		state.autoGroove = first
		return "ok " .. tostring(first)
	elseif op == DEV_SNAPSHOT then
		local drop = state.drop
		return HttpService:JSONEncode({
			serial = state.serial,
			lastScoredSlot = state.lastScoredSlot,
			combo = state.combo,
			missedRun = state.missedRun,
			meter = state.meter,
			drop = if drop
				then {
					serial = drop.serial,
					start = drop.start,
					endBeat = drop.endBeat,
					started = drop.started,
					hits = drop.hits,
					perfectDownbeat = drop.perfectDownbeat,
				}
				else nil,
			cheersCarry = state.cheersCarry,
			headlineHits = state.headlineHits,
			bossHits = state.bossHits,
			tapsScored = state.tapsScored,
			devWindow = state.devWindow,
			autoGroove = state.autoGroove,
		})
	end
	return "unknown op"
end

-- Resets every booth's DropStartBeat, DropEndBeat and Combo and binds Rhythm_TapBatch. Main runs it
-- after SetService.init.
function RhythmService.init()
	if _initialized then
		return
	end
	_initialized = true
	assert(
		Products.PassIndexByKey[PASS_DOUBLE_CHEERS] ~= nil,
		"RhythmService: Products has no pass " .. PASS_DOUBLE_CHEERS
	)
	assert(
		Content.SettingByKey[AUDIO_OFFSET_KEY] ~= nil,
		"RhythmService: Content.Settings has no " .. AUDIO_OFFSET_KEY
	)
	for _, booth in StageService.boothModels() do
		setIfChanged(booth, Attr.DropStartBeat, NO_BEAT)
		setIfChanged(booth, Attr.DropEndBeat, NO_BEAT)
		setIfChanged(booth, Attr.Combo, NO_COMBO)
	end
	Remotes.Rhythm_TapBatch.OnServerEvent:Connect(onTapBatch)
end

return table.freeze(RhythmService)
