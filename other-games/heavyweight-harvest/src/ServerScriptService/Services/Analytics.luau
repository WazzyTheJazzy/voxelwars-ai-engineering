--!strict
-- Analytics: the only module that calls AnalyticsService (architecture-v2 B6). Server only. Every call
-- runs in its own thread inside pcall, so it never yields or throws into a remote handler or
-- ProcessReceipt. Events reach AnalyticsService only on a published server: in Studio nothing is sent
-- and each event becomes one line in a ring buffer of Balance.Analytics.StudioLogSize lines, which
-- Main's DevHooks op Analytics reads (drill D8). Amounts of 0 or less are skipped (the API takes
-- positive amounts only); the ending balance is the balance after the transaction.
--
-- Onboarding funnel, step numbers fixed forever, each logged by its caller at the server-side
-- transition after the update commits (never from a client): 1 Spawn (Main, a profile created this
-- session), 2 FirstPlant (TutorialStep 0 -> 1), 3 FirstWater (1 -> 2; skippable), 4 FirstHarvest
-- (1 or 2 -> 3), 5 FirstSeedBought (3 -> 4), 6 Replant (4 -> 5).
-- Economy: coins() and tokens() log one Source or Sink of Coins or GrowTokens; purchase() logs a
-- developer product's grant (IAP), called by MonetizationService only after the grant was saved.
-- Custom events (architecture-v2-drop2 B6): custom() logs one of the fixed Analytics.Custom names (3 of
-- the 100 an experience may use; any other name is ignored) with a value, 1 for a counter. Studio
-- writes "custom <name> <value> <player>". The funnel keeps steps 1-6: the weigh-off is not a step.
-- Drop 4 (architecture-v2-drop4, Script Modifications): seven season names (10 of the 100), logged
-- by SeasonService and its hooks: PrizePlanted (a counter), PrizeTended (the tends that day, 1-4),
-- PrizeMedal (the medal tier reached, 1-4), SeasonResult (the Grand Weigh-Off's medal tier, 0 =
-- entry), FairEventWeigh (the evening's FairEvents index), WeekRaceEntered (the race week, on a
-- player's first entry of that week) and LanternFace (the face picked, 1-6). The Grand Weigh-Off's
-- coins are a Gameplay Source with the SKU GrandWeighOff_<medal id>; the fall crops' Sale_, Seed_
-- and IndexRow_ SKUs come from the callers' prefixes (61 of the 100 economy SKUs).
-- Drop 5 (architecture-v2-drop5; reports 229a and 229b): seven fair names (17 of the 100), logged
-- by the fair's services: FairRoundStarted (a round's start: its game's FairGames index),
-- FairCleared (a game's first clear on today's card: its FairGames index), FairCardFull (a
-- counter: a full card's prize paid), FairPennant (a pennant won: its tier, 1-3), GuessMade (a
-- counter: a guess at the stand), DuckFound (a duckling found: the count found today, 1-5) and
-- DucksAllHome (every duckling home: the full days). The fair's coins are Gameplay sources with
-- the SKUs FairCard_<prizeId> and Pennant_<gameId>.
-- Drop 5.1 (report 239 section 4.3): KiteLook (a kite flight's look: its Content.KiteLooks index,
-- 1-5; KiteService), DuckKeepsake (a counter: the duckling keepsake granted; DucklingService) and
-- FairCheer (a counter: a spectator's cheer of a race; RegattaService, S4), 20 of the 100.

local AnalyticsService = game:GetService("AnalyticsService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)

local IS_STUDIO = RunService:IsStudio()
local CURRENCY_COINS = "Coins"
local CURRENCY_TOKENS = "GrowTokens"
local SOURCE = Enum.AnalyticsEconomyFlowType.Source
local IAP = Enum.AnalyticsEconomyTransactionType.IAP
local LOG_OP = "Log"
local EMPTY_LOG = "empty"

-- The funnel step keys callers pass, and their fixed step numbers.
local Steps = table.freeze({
	Spawn = "Spawn",
	FirstPlant = "FirstPlant",
	FirstWater = "FirstWater",
	FirstHarvest = "FirstHarvest",
	FirstSeedBought = "FirstSeedBought",
	Replant = "Replant",
})
local STEP_NUMBERS: { [string]: number } = table.freeze({
	[Steps.Spawn] = 1,
	[Steps.FirstPlant] = 2,
	[Steps.FirstWater] = 3,
	[Steps.FirstHarvest] = 4,
	[Steps.FirstSeedBought] = 5,
	[Steps.Replant] = 6,
})

-- The custom event names this game logs (a fixed set; LogCustomEvent allows 100 per experience).
local Custom = table.freeze({
	WeighOffEntered = "WeighOffEntered", -- a counter: one per granted weigh-off
	WeighOffPlace = "WeighOffPlace", -- the place, 1-3, placers only
	FirstWeighOff = "FirstWeighOff", -- a counter: once per profile
	PrizePlanted = "PrizePlanted", -- Drop 4, a counter: the Prize Pumpkin's first tend
	PrizeTended = "PrizeTended", -- the tends that UTC day, 1-4
	PrizeMedal = "PrizeMedal", -- the medal tier reached, 1-4
	SeasonResult = "SeasonResult", -- the Grand Weigh-Off's medal tier, 0 = entry
	FairEventWeigh = "FairEventWeigh", -- a weigh during an evening: its FairEvents index
	WeekRaceEntered = "WeekRaceEntered", -- a first entry in a week's race: the week
	LanternFace = "LanternFace", -- the lantern face picked, 1-6
	FairRoundStarted = "FairRoundStarted", -- Drop 5: a round's start, its FairGames index
	FairCleared = "FairCleared", -- a game's first clear on today's card, its FairGames index
	FairCardFull = "FairCardFull", -- a counter: a full card's prize paid
	FairPennant = "FairPennant", -- a pennant won, its tier 1-3
	GuessMade = "GuessMade", -- a counter: a guess at the stand
	DuckFound = "DuckFound", -- a duckling found, the count found today 1-5
	DucksAllHome = "DucksAllHome", -- every duckling home, the full days
	KiteLook = "KiteLook", -- Drop 5.1: a kite flight's look, its KiteLooks index 1-5
	DuckKeepsake = "DuckKeepsake", -- Drop 5.1, a counter: the duckling keepsake granted
	FairCheer = "FairCheer", -- Drop 5.1 (S4), a counter: a spectator's cheer of a race
})
local COUNTER_VALUE = 1 -- a counter event's value (LogCustomEvent's default)

local Analytics = {}
Analytics.Steps = Steps
Analytics.Custom = Custom

local _log: { string } = {}
local _warnedFailure = false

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

-- One onboarding funnel step, by its key in Analytics.Steps. An unknown key is ignored.
function Analytics.onboarding(player: Player, stepKey: string)
	run(function()
		local step = STEP_NUMBERS[stepKey]
		if step == nil then
			return
		end
		if IS_STUDIO then
			record(string.format("onboarding %d %s %s", step, stepKey, player.Name))
		else
			AnalyticsService:LogOnboardingFunnelStepEvent(player, step, stepKey)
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
	run(function()
		if not (amount > 0) then
			return
		end
		if IS_STUDIO then
			record(
				string.format(
					"economy %s %s %s ending=%s %s %s %s",
					flow.Name,
					currency,
					tostring(amount),
					tostring(ending),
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
				ending,
				transactionType.Name,
				sku
			)
		end
	end)
end

-- One Source or Sink of coins; ending is the coin balance after it.
function Analytics.coins(
	player: Player,
	flow: Enum.AnalyticsEconomyFlowType,
	amount: number,
	ending: number,
	transactionType: Enum.AnalyticsEconomyTransactionType,
	sku: string
)
	economy(player, flow, CURRENCY_COINS, amount, ending, transactionType, sku)
end

-- One Source or Sink of Instant Grow tokens; ending is the token balance after it.
function Analytics.tokens(
	player: Player,
	flow: Enum.AnalyticsEconomyFlowType,
	amount: number,
	ending: number,
	transactionType: Enum.AnalyticsEconomyTransactionType,
	sku: string
)
	economy(player, flow, CURRENCY_TOKENS, amount, ending, transactionType, sku)
end

-- A developer product's grant (IAP, the product key as the sku): its coins and its tokens, each with
-- the balance after the grant.
function Analytics.purchase(
	player: Player,
	productKey: string,
	coins: number,
	growTokens: number,
	endingCoins: number,
	endingTokens: number
)
	economy(player, SOURCE, CURRENCY_COINS, coins, endingCoins, IAP, productKey)
	economy(player, SOURCE, CURRENCY_TOKENS, growTokens, endingTokens, IAP, productKey)
end

local function isCustomName(eventName: string): boolean
	for _, name in Custom do
		if name == eventName then
			return true
		end
	end
	return false
end

-- One custom event by its name in Analytics.Custom, with value (a counter omits it and counts 1). An
-- unknown name is ignored.
function Analytics.custom(player: Player, eventName: string, value: number?)
	run(function()
		if not isCustomName(eventName) then
			return
		end
		local amount = if value ~= nil then value else COUNTER_VALUE
		if IS_STUDIO then
			record(string.format("custom %s %s %s", eventName, tostring(amount), player.Name))
		else
			AnalyticsService:LogCustomEvent(player, eventName, amount)
		end
	end)
end

-- Studio only; only Main's DevHooks reaches it. Log(n): the newest n lines (all when n is omitted),
-- oldest first, one per line, or "empty".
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
