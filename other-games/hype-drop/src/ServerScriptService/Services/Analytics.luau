--!strict
-- Analytics: the only module that calls AnalyticsService (architecture.md revision 2 A:313-324;
-- ported from Giant Pumpkin). Server only. Every call runs in its own thread inside pcall, so it
-- never yields or throws into a remote handler, a beat or ProcessReceipt. Events reach
-- AnalyticsService only on a live server: in Studio each event becomes one line in a ring buffer of
-- Balance.Analytics.StudioLogSize lines, which DevHooks reads (dev "Log"). Amounts of 0 or less are
-- skipped (the API takes positive amounts only); ending is the balance after the transaction.
--
-- Onboarding funnel, step numbers fixed forever, each logged by its caller at the server-side
-- transition after the update commits (never from a client): 1 Spawn (Main, a profile created this
-- session), 2 FirstHit (TutorialStep 0 -> 1), 3 FirstDrop (1 -> 2), 4 FirstGear (2 -> 3),
-- 5 SecondGear, 6 FirstHeadline, 7 FirstVenue.
-- Economy, two currencies: Cheers (sources Hit, Passive, Drop, Headline, Boss, FanMail, Streak;
-- sink Gear, with the gear id as the SKU) and Fans (sources Drop, Headline, Boss; never a sink).
-- Passive is the per-beat pay of passive gear (LED Wall, Jumbotrons). Hit and Passive come every
-- beat, so they are summed per player and logged once per Balance.Analytics.EconomyFlushSeconds and
-- when the player leaves: AnalyticsService allows 120 + 20 x CCU requests per minute per server.
-- Custom events (8 of the 100 names an experience may use; any other name is ignored): BossClear and
-- BossLost (a counter), VenueReady, VenueBooked and CapReached (value = the player's play seconds;
-- VenueReady vs CapReached vs VenueBooked is the no-reset economy's alignment metric),
-- CalibrationApplied (value = the applied audioOffset index), and the story's StoryEntered (a
-- counter: a player became a story server's owner; against Spawn it measures the title's bounce) and
-- ChapterClear (value = the player's play seconds, venue = the chapter's venue; reports/c4). A venue
-- index, when given, becomes
-- custom field 01 (the venue id), so the dashboards break every event down by venue.
-- init() starts the flush and flushes each player on PlayerRemoving; Main calls it once.

local AnalyticsService = game:GetService("AnalyticsService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)

local IS_STUDIO = RunService:IsStudio()
local CURRENCY_CHEERS = "Cheers"
local CURRENCY_FANS = "Fans"
local SOURCE = Enum.AnalyticsEconomyFlowType.Source
local SINK = Enum.AnalyticsEconomyFlowType.Sink
local GAMEPLAY = Enum.AnalyticsEconomyTransactionType.Gameplay
local TIMED_REWARD = Enum.AnalyticsEconomyTransactionType.TimedReward
local SHOP = Enum.AnalyticsEconomyTransactionType.Shop
local CUSTOM_FIELD_VENUE = "CustomField01" -- Enum.AnalyticsCustomFieldKeys.CustomField01.Name
local COUNTER_VALUE = 1 -- a counter event's value (LogCustomEvent's default)
local LOG_OP = "Log"
local EMPTY_LOG = "empty"

-- The funnel step keys callers pass, and their fixed step numbers.
local Steps = table.freeze({
	Spawn = "Spawn",
	FirstHit = "FirstHit",
	FirstDrop = "FirstDrop",
	FirstGear = "FirstGear",
	SecondGear = "SecondGear",
	FirstHeadline = "FirstHeadline",
	FirstVenue = "FirstVenue",
})
local STEP_NUMBERS: { [string]: number } = table.freeze({
	[Steps.Spawn] = 1,
	[Steps.FirstHit] = 2,
	[Steps.FirstDrop] = 3,
	[Steps.FirstGear] = 4,
	[Steps.SecondGear] = 5,
	[Steps.FirstHeadline] = 6,
	[Steps.FirstVenue] = 7,
})

-- Economy sources and sinks (the SKU of a source is its own name).
local Sources = table.freeze({
	Hit = "Hit",
	Passive = "Passive",
	Drop = "Drop",
	Headline = "Headline",
	Boss = "Boss",
	FanMail = "FanMail",
	Streak = "Streak",
})
local Sinks = table.freeze({
	Gear = "Gear",
})
local TRANSACTION_TYPES: { [string]: Enum.AnalyticsEconomyTransactionType } = table.freeze({
	[Sources.Hit] = GAMEPLAY,
	[Sources.Passive] = GAMEPLAY,
	[Sources.Drop] = GAMEPLAY,
	[Sources.Headline] = GAMEPLAY,
	[Sources.Boss] = GAMEPLAY,
	[Sources.FanMail] = TIMED_REWARD,
	[Sources.Streak] = TIMED_REWARD,
	[Sinks.Gear] = SHOP,
})
local CHEERS_SOURCES: { [string]: boolean } = {}
for _, sourceKey in Sources do
	CHEERS_SOURCES[sourceKey] = true
end
table.freeze(CHEERS_SOURCES)
local SINK_KEYS: { [string]: boolean } = table.freeze({
	[Sinks.Gear] = true,
})
-- Cheers sources that come every beat: summed per player, logged by the flush.
local BATCHED_SOURCES: { [string]: boolean } = table.freeze({
	[Sources.Hit] = true,
	[Sources.Passive] = true,
})
local FANS_SOURCES: { [string]: boolean } = table.freeze({
	[Sources.Drop] = true,
	[Sources.Headline] = true,
	[Sources.Boss] = true,
})

-- The custom event names this game logs.
local Custom = table.freeze({
	BossClear = "BossClear",
	BossLost = "BossLost",
	VenueReady = "VenueReady",
	VenueBooked = "VenueBooked",
	CapReached = "CapReached",
	CalibrationApplied = "CalibrationApplied",
	ChapterClear = "ChapterClear",
	StoryEntered = "StoryEntered",
})

type Pending = { amount: number, ending: number }

local Analytics = {}
Analytics.Steps = Steps
Analytics.Sources = Sources
Analytics.Sinks = Sinks
Analytics.Custom = Custom

local _log: { string } = {}
local _warnedFailure = false
local _initialized = false
local _flushAccumulator = 0
local _pending: { [Player]: { [string]: Pending } } = {} -- player -> batched source -> summed Cheers
local _calibrationAt: { [Player]: number } = {} -- os.clock() of each player's last CalibrationApplied

local function isPositive(value: number): boolean
	return value == value and value > 0 and value ~= math.huge
end

-- Studio only: one line into the ring buffer, the oldest dropped past StudioLogSize.
local function record(line: string)
	table.insert(_log, line)
	while #_log > Balance.Analytics.StudioLogSize do
		table.remove(_log, 1)
	end
end

-- The body in its own thread, inside pcall. A failure warns once per server, then stays silent.
local function run(body: () -> ())
	task.spawn(function()
		local ok, err = pcall(body)
		if not ok and not _warnedFailure then
			_warnedFailure = true
			warn("Analytics: an event failed (later failures stay silent): " .. tostring(err))
		end
	end)
end

local function economy(
	player: Player,
	flow: Enum.AnalyticsEconomyFlowType,
	currency: string,
	amount: number,
	ending: number,
	transactionType: Enum.AnalyticsEconomyTransactionType,
	sku: string
)
	if not isPositive(amount) then
		return
	end
	local endingBalance = if ending == ending then math.max(0, ending) else 0
	run(function()
		if IS_STUDIO then
			record(
				string.format(
					"economy %s %s %s ending=%s %s %s %s",
					flow.Name,
					currency,
					tostring(amount),
					tostring(endingBalance),
					transactionType.Name,
					sku,
					player.Name
				)
			)
		else
			AnalyticsService:LogEconomyEvent(
				player,
				flow,
				currency,
				amount,
				endingBalance,
				transactionType.Name,
				sku
			)
		end
	end)
end

-- One onboarding funnel step, by its key in Analytics.Steps. An unknown key is ignored.
function Analytics.onboarding(player: Player, stepKey: string)
	local step = STEP_NUMBERS[stepKey]
	if step == nil then
		return
	end
	run(function()
		if IS_STUDIO then
			record(string.format("onboarding %d %s %s", step, stepKey, player.Name))
		else
			AnalyticsService:LogOnboardingFunnelStepEvent(player, step, stepKey)
		end
	end)
end

-- Cheers earned from one source in Analytics.Sources (an unknown key is ignored); ending is the
-- Cheers balance after it. Hit and Passive are summed and logged by the flush.
function Analytics.cheersSource(player: Player, sourceKey: string, amount: number, ending: number)
	if not CHEERS_SOURCES[sourceKey] or not isPositive(amount) then
		return
	end
	if BATCHED_SOURCES[sourceKey] then
		if player.Parent ~= Players then
			return -- a late credit for a player who already left must not recreate their entry
		end
		local entries = _pending[player]
		if entries == nil then
			entries = {}
			_pending[player] = entries
		end
		local entry = entries[sourceKey]
		if entry == nil then
			entries[sourceKey] = { amount = amount, ending = ending }
		else
			entry.amount += amount
			entry.ending = ending
		end
		return
	end
	economy(
		player,
		SOURCE,
		CURRENCY_CHEERS,
		amount,
		ending,
		TRANSACTION_TYPES[sourceKey],
		sourceKey
	)
end

-- Cheers spent on one sink in Analytics.Sinks (Gear, with the gear id as sku); ending is the
-- Cheers balance after it. An unknown key is ignored.
function Analytics.cheersSink(
	player: Player,
	sinkKey: string,
	amount: number,
	ending: number,
	sku: string
)
	if not SINK_KEYS[sinkKey] then
		return
	end
	economy(player, SINK, CURRENCY_CHEERS, amount, ending, TRANSACTION_TYPES[sinkKey], sku)
end

-- Fans earned from Drop, Headline or Boss (any other key is ignored); ending is the Fans total
-- after it. Fans are never spent, so there is no Fans sink.
function Analytics.fansSource(player: Player, sourceKey: string, amount: number, ending: number)
	if not FANS_SOURCES[sourceKey] then
		return
	end
	economy(player, SOURCE, CURRENCY_FANS, amount, ending, TRANSACTION_TYPES[sourceKey], sourceKey)
end

local function isCustomName(eventName: string): boolean
	for _, name in Custom do
		if name == eventName then
			return true
		end
	end
	return false
end

-- One custom event by its name in Analytics.Custom, with value (a counter omits it and counts 1)
-- and, optionally, the venue index it happened in. An unknown name is ignored. CalibrationApplied
-- comes from a client's Settings_Set, so it is logged at most once per player per
-- Balance.Analytics.CalibrationLogGapSeconds: the server's request budget stays for every other event.
function Analytics.custom(player: Player, eventName: string, value: number?, venue: number?)
	if not isCustomName(eventName) then
		return
	end
	if eventName == Custom.CalibrationApplied then
		if player.Parent ~= Players then
			return -- a late call for a player who already left must not recreate their entry
		end
		local now = os.clock()
		local last = _calibrationAt[player]
		if last ~= nil and now - last < Balance.Analytics.CalibrationLogGapSeconds then
			return
		end
		_calibrationAt[player] = now
	end
	local amount = if value ~= nil then value else COUNTER_VALUE
	local venueRow = if venue ~= nil then Content.Venues[venue] else nil
	local venueId = if venueRow ~= nil then venueRow.id else ""
	run(function()
		if IS_STUDIO then
			record(
				string.format(
					"custom %s %s %s %s",
					eventName,
					tostring(amount),
					venueId,
					player.Name
				)
			)
		elseif venueId ~= "" then
			AnalyticsService:LogCustomEvent(player, eventName, amount, {
				[CUSTOM_FIELD_VENUE] = venueId,
			})
		else
			AnalyticsService:LogCustomEvent(player, eventName, amount)
		end
	end)
end

-- Log this player's summed Hit and Passive Cheers now and start the sums again.
function Analytics.flush(player: Player)
	local entries = _pending[player]
	if entries == nil then
		return
	end
	for sourceKey, entry in entries do
		economy(
			player,
			SOURCE,
			CURRENCY_CHEERS,
			entry.amount,
			entry.ending,
			TRANSACTION_TYPES[sourceKey],
			sourceKey
		)
	end
	table.clear(entries)
end

-- Flush and forget the player (PlayerRemoving; init connects it).
function Analytics.clear(player: Player)
	Analytics.flush(player)
	_pending[player] = nil
	_calibrationAt[player] = nil
end

local function onHeartbeat(dt: number)
	_flushAccumulator += dt
	if _flushAccumulator < Balance.Analytics.EconomyFlushSeconds then
		return
	end
	_flushAccumulator = 0
	for player in _pending do
		if player.Parent == Players then
			Analytics.flush(player)
		else
			Analytics.clear(player)
		end
	end
end

-- Starts the periodic flush and the flush on leave. Idempotent; Main calls it once at boot.
function Analytics.init()
	if _initialized then
		return
	end
	_initialized = true
	RunService.Heartbeat:Connect(onHeartbeat)
	Players.PlayerRemoving:Connect(Analytics.clear)
end

-- Studio only; only Main's DevHooks reaches it. Log(n): the newest n lines (all when n is
-- omitted), oldest first, one per line, or "empty".
function Analytics.dev(op: string, first: unknown): string
	if not RunService:IsStudio() then
		error("Analytics.dev is Studio only")
	end
	if op ~= LOG_OP then
		return "unknown op"
	end
	local count = #_log
	if first ~= nil then
		if typeof(first) ~= "number" then
			return "bad arguments"
		end
		local wanted = first :: number
		if wanted ~= wanted or wanted % 1 ~= 0 or wanted < 1 then
			return "bad arguments"
		end
		count = math.min(count, wanted)
	end
	if count == 0 then
		return EMPTY_LOG
	end
	return table.concat(_log, "\n", #_log - count + 1, #_log)
end

return table.freeze(Analytics)
