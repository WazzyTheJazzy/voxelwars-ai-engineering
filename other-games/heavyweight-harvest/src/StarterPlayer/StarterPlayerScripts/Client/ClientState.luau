--!strict
-- ClientState: the client's read model and shared helpers (architecture-v2 B9). Typed getters over
-- the attributes the server publishes (player, own slots, ReplicatedStorage), change sections
-- flushed once per frame (v1's deferred markDirty), the server's rules mirrored so a button shows
-- exactly when the server would accept it, the moment lock, the open panel, the clocks and the
-- words helpers. The weigh-off (architecture-v2-drop2 B4, B10): section Contest carries the round,
-- the podium and this player's entry, read as one batch (contest()) on the next Heartbeat after any
-- of them changes, because about twenty of them change in one server step; section Ribbons carries
-- the kept counts. It never writes a server-owned value and never decides an outcome.
-- The Prize Pumpkin Season (architecture-v2-drop4 Data Flow, Script Modifications): section Season
-- carries SeasonService's ReplicatedStorage attributes (the season, its week, the evenings and the
-- dressing), section Prize the player's Prize Pumpkin, and section Standings both races' shown rows
-- and the player's week best and ranks. The season clock is seasonNow() (server time plus the
-- Studio-only SeasonClockOffset, 0 live); a crop is released (its held seeds plant) and on sale
-- (the stall lists it) by SeasonCalendar on that clock. The own bed is prizeBed() (tag PrizeBed,
-- BedIndex = PatchIndex), and the words helpers format countdowns, waits and local dates.
-- Drop 4.1.1 (buglist #89, experience handoff 179): guiRect, a GuiObject's rect in the space
-- WorldToScreenPoint returns, and FootprintSink, the type the HUD row's yield (Hud) and its sources
-- (FairLife, FolkTalk) share.
-- Drop 5 (architecture-v2-drop5 Data Flow, Script Modifications; rebase 185 ClientState; report
-- 231a): sections Fair (the player's card, pennants, bests, round, guess and ducklings) and
-- FairShared (ReplicatedStorage's fair day, featured game, prize, pause, FairOpen, the ducklings'
-- day and spots, the guess's crop and state), with their getters: fairOpen() (the live switch's
-- gate: ReplicatedStorage FairOpen true), fairShared(), card(), round(), pennant(), best(),
-- guess(), ducks(), fairNow() (the season clock) and fairLines() for FolkTalk (FolkRules'
-- "fair" and "game:<id>"). Every fair attribute is absent while the fair is closed, and absent
-- reads as closed: false, 0, "" and no round. The guess's lbs, true weight and band are never
-- read here: the guesser knows what it sent, and the rest comes in Ui_Notify row 35 alone (the
-- Game Master's rulings on 229b #2 and after review 230b). The
-- Fair_* remotes are not in Remotes: they are found without waiting by the module that fires them
-- (FairPlay), since Main makes them only in Drop 5's last server step.
-- Drop 5.1 (report 239 section 4.3): section Fair also carries the Tractor Pull's PullLane,
-- PullLoad, PullStartsAt and PullStallUntil, Kite Hill's KiteSpot, KiteLook and KiteStartsAt, and
-- DuckKeepsake. The 5-Hz values (PullFt, PullNeedle, PullNeedleAt and KiteFt) map to no section:
-- their one reader samples them every frame, and a section change five times a second would run
-- every section-Fair handler (the card, the chip's goals, the ribbons page) as often. Getters:
-- pull(player?) and kite(player?), a player's round as published (zeros with none), and
-- ownedLooks(), the KiteLooks indexes this player may fly (the plain look, and each other look
-- with a card found in its Index column: FairRules.kiteLookOwned's rule on the Idx_ attributes).

local CollectionService = game:GetService("CollectionService")
local LocalizationService = game:GetService("LocalizationService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local Portraits = require(ReplicatedStorage.Shared.Config.Portraits)
local Products = require(ReplicatedStorage.Shared.Config.Products)
local SeasonCalendar = require(ReplicatedStorage.Shared.SeasonCalendar)

type Crop = Content.Crop

export type SlotRef = {
	index: number,
	model: Model,
	soil: BasePart?,
	anchor: BasePart?,
	action: ProximityPrompt?,
	water: ProximityPrompt?,
	boost: ProximityPrompt?,
	sign: BasePart?,
	signGui: SurfaceGui?,
	glow: GuiObject?,
}

export type SlotState = {
	unlocked: boolean,
	crop: string,
	lbs: number,
	ripe: boolean,
	waterReadyAt: number,
	instantGrows: number,
	waterGain: number, -- WaterGainLbs: the lbs one watering adds now (0 on an empty slot)
}

-- One place of the shown podium (Podium<place><suffix> on ReplicatedStorage). lbs 0 is an empty
-- place; userId is 0 for a grower; grower is the Content.FairGrowers index, 0 for a player.
export type PodiumPlace = {
	place: number,
	lbs: number,
	cropIndex: number,
	mutationIndex: number,
	userId: number,
	grower: number,
}

-- The weigh-off as one consistent read (server time, whole seconds except ceremonyUntil). frozen:
-- the podium shows a closed round (PodiumRoundEndsAt ~= ContestEndsAt), so a ceremony runs.
export type Contest = {
	startsAt: number,
	endsAt: number,
	entrants: number,
	ceremonyUntil: number, -- 0 = none
	podiumRoundEndsAt: number,
	frozen: boolean,
	podium: { PodiumPlace }, -- places 1..3
	entryLbs: number, -- this player's entry this round, 0 = none
	place: number, -- its rank, 0 = none
}

-- The kept weigh-off counts (ContestFirsts, ContestSeconds, ContestThirds, ContestEntered).
export type Ribbons = { firsts: number, seconds: number, thirds: number, entered: number }

export type PatchRefs = {
	index: number,
	model: Model?,
	arrival: BasePart?,
	spawnCamera: BasePart?,
	hostMark: BasePart?,
}

-- The season as SeasonService publishes it on ReplicatedStorage (Drop 4): its row and state
-- ("Before", "Open", "Closed" or ""), the race week (0 = none), the evening running and the next
-- one (FairEvents indexes, 0 = none; times on the season clock) and the dressing ("" = none).
export type SeasonInfo = {
	id: number,
	row: Content.Season?,
	state: string,
	openAt: number,
	finaleAt: number,
	endsAt: number,
	week: number,
	event: number,
	eventEndsAt: number,
	nextEvent: number,
	nextEventAt: number,
	dressing: string,
}

-- The player's Prize Pumpkin as SeasonService publishes it (nextTendAt on the season clock, 0 = now
-- or none; medal and resultMedal are PrizeMedals tiers, 0 = none; face a LanternFaces index).
export type PrizeInfo = {
	lbs: number,
	tendDays: number,
	tendsToday: number,
	nextTendAt: number,
	ready: boolean,
	medal: number,
	face: number,
	resultLbs: number,
	resultMedal: number,
}

-- One shown race row (StandingsService's <prefix><rank>UserId / Lbs / Name); lbs 0 = an empty row.
export type RaceRow = { rank: number, userId: number, lbs: number, name: string }

-- The own Prize Pumpkin bed: the PrizeBed model whose BedIndex is the PatchIndex, its TendAnchor
-- and TendPrompt (the client enables only its own) and its soil.
export type PrizeBedRefs = {
	index: number,
	model: Model,
	anchor: BasePart,
	prompt: ProximityPrompt?,
	soil: BasePart?,
}

export type RemoteSet = {
	Garden_Plant: RemoteEvent,
	Garden_Water: RemoteEvent,
	Garden_Harvest: RemoteEvent,
	Garden_Boost: RemoteEvent,
	Shop_BuySeed: RemoteEvent,
	Shop_BuySlot: RemoteEvent,
	Gift_Claim: RemoteEvent,
	Ui_Notify: RemoteEvent,
	Season_Tend: RemoteEvent, -- Drop 4: no payload (intent: tend my Prize Pumpkin)
	Season_Face: RemoteEvent, -- Drop 4 (S1): a Content.LanternFaces index, 1..6
}

export type Guis = {
	HudGui: ScreenGui,
	ActionGui: ScreenGui,
	MomentGui: ScreenGui,
	SatchelGui: ScreenGui,
	StallGui: ScreenGui,
	SeasonGui: ScreenGui, -- Drop 4: the lantern-face picker (S1)
	GameGui: ScreenGui?, -- Drop 5: the round's pieces (FairPlay); FairClient waits a bounded time
	CardGui: ScreenGui?, -- Drop 5: the Fair Card (FairCard), the same
}

export type Values = { [string]: string | number }

-- Drop 4.1.1 (handoff 179 3, 4.6): where a fair line's footprint goes, one call each, in GUI space
-- (guiRect's; x0, y0 the top-left corner, x1, y1 the bottom-right): its kind ("Bubble", "Card" or
-- "Badge") and its speaker ("Host", "Keeper" or a FolkId). Hud's sink reuses its records, so a
-- frame builds no table.
export type FootprintSink = (
	kind: string,
	speaker: string,
	x0: number,
	y0: number,
	x1: number,
	y1: number
) -> ()

-- Drop 5: the fair as FairCardService publishes it on ReplicatedStorage (absent while closed).
export type FairShared = {
	open: boolean, -- FairOpen: the games are open (Studio; a live server once Fair.LiveEnabled)
	day: number, -- FairDay: the card's UTC day on the season clock (0 while closed)
	featured: number, -- FairFeatured: the featured game's FairGames index (0 = none)
	prize: number, -- FairPrize: today's FairPrizes index (0 = none)
	paused: boolean, -- FairPaused: the finale's pause (no round or guess starts)
}

-- Drop 5: the player's card as FairCardService publishes it. holes and punched are today's (an
-- older day's card reads 0); published is false until CardDay arrives.
export type Card = {
	day: number,
	holes: number,
	punched: number, -- a mask: bit g - 1 is FairGames[g]
	prizeDay: number, -- the day the prize was paid (0 = never)
	introDay: number, -- the day of the card's first punch (0 = never)
	published: boolean,
}

-- Drop 5: the player's round (FairRoundService's FairRound, "" for none, and FairRoundId).
export type FairRound = { gameId: string, roundId: number }

-- Drop 5: the player's guess (GuessService's GuessDay and GuessRevealAt, server time).
export type GuessState = { day: number, revealAt: number }

-- Drop 5: the ducklings (DucklingService's DuckDay and DuckSpot1..n on ReplicatedStorage, the
-- player's DucksFound and DucksHome masks of that day's ducklings, and DuckFullDays).
export type DuckState = {
	day: number,
	spots: { number },
	found: number,
	home: number,
	fullDays: number,
}

-- Drop 5: FolkRules.lineContext's third argument (FolkRules.FairLines).
export type FairLines = { fair: boolean, games: { [string]: boolean } }

-- Drop 5.1: a player's Tractor Pull round as TractorPullService publishes it; lane 0 with none.
export type PullState = {
	lane: number, -- PullLane, 1..Pull.Lanes
	load: number, -- PullLoad, the pumpkins of the pull now or next, 1..Pull.Pulls
	ft: number, -- PullFt, feet in tenths
	startsAt: number, -- PullStartsAt, the pull's GO (server time)
	stallUntil: number, -- PullStallUntil, the wheel spin's end (server time; 0: none)
	needle: number, -- PullNeedle (report 239b), 0..1 in hundredths
	needleAt: number, -- PullNeedleAt, the needle's server time (0: none yet)
}

-- Drop 5.1: a player's flight as KiteService publishes it; spot 0 with none.
export type KiteState = {
	spot: number, -- KiteSpot, 1..Kite.Flyers
	look: number, -- KiteLook, a Content.KiteLooks index (1, the plain look, when unreadable)
	ft: number, -- KiteFt, whole feet
	startsAt: number, -- KiteStartsAt, the flight's GO (server time)
}

type PrefixRule = { prefix: string, section: string }

local Attr = Content.Attributes
local Garden = Balance.Garden

local DATA_READY = "Ready" -- PlayerData's DataState once the profile can be written
local FIRST_BOUGHT_SLOT = 2 -- slot 1 is free; Shop_BuySlot buys slot 2 + slotsBought
local EXTRA_SLOT_PASS = "ExtraSlot" -- the pass that opens Balance.Slots.PassSlot
local PLAIN_LOOK = "plain"
local PLACEHOLDER_PATTERN = "{(%w+)}"
local PODIUM_PLACES = 3 -- the podium's places (the server's Podium1..3 attributes)
local PRIZE_MODEL_FORMAT = "Prize_%d" -- SeasonService's Workspace.Runtime.Prize.Prize_<UserId>
local TEND_ANCHOR, TEND_PROMPT, BED_SOIL = "TendAnchor", "TendPrompt", "Soil" -- a PrizeBed's pieces
local BED_MISS_RETRY_SECONDS = 1 -- a bed not found yet (the world still loading) is looked up again
local SECONDS_PER_MINUTE, MINUTES_PER_HOUR, SECONDS_PER_HOUR = 60, 60, 3600
local CLOCK_FORMAT, LONG_CLOCK_FORMAT = "%d:%02d", "%d:%02d:%02d" -- m:ss, h:mm:ss
local WAIT_HOURS_FORMAT, WAIT_HOUR_FORMAT, WAIT_MINUTES_FORMAT = "%dh %dm", "%dh", "%dm"
local DEFAULT_LOCALE = "en-us" -- when the player's Roblox locale cannot be read
-- The experience handoff's picture keys (the PortraitKey attribute): Items.<key> and
-- Crops.<id>.<look>.
local PORTRAIT_KEY_ATTRIBUTE = "PortraitKey"
local ITEMS_KEY_PREFIX, CROPS_KEY_PREFIX, KEY_SEPARATOR = "Items.", "Crops.", "."
local CROP_KEY_PATTERN = "^Crops%.([^%.]+)%.([^%.]+)$"

-- The sections presenters subscribe to (ClientState.on), flushed in this order.
local SECTION_ORDER =
	{ "Data", "Patch", "Coins", "Heaviest", "Sold", "Tokens", "Tutorial", "Unlocked" }
for _, name in { "Seeds", "Shop", "Gift", "Index", "Pass", "Price", "Moment", "Panel" } do
	table.insert(SECTION_ORDER, name)
end
for _, name in { "Contest", "Ribbons", "Season", "Prize", "Standings", "Fair", "FairShared" } do
	table.insert(SECTION_ORDER, name)
end
local SECTION: { [string]: string } = {}
for _, name in SECTION_ORDER do
	SECTION[name] = name
end
table.freeze(SECTION)

local PLAYER_EXACT: { [string]: string } = {
	[Attr.DataState] = SECTION.Data,
	[Attr.PatchIndex] = SECTION.Patch,
	[Attr.Coins] = SECTION.Coins,
	[Attr.Heaviest] = SECTION.Heaviest,
	[Attr.HeaviestCrop] = SECTION.Heaviest,
	[Attr.HeaviestMutation] = SECTION.Heaviest,
	[Attr.PumpkinsSold] = SECTION.Sold,
	[Attr.GrowTokens] = SECTION.Tokens,
	[Attr.TutorialStep] = SECTION.Tutorial,
	[Attr.SlotsUnlocked] = SECTION.Unlocked,
	[Attr.GiftReady] = SECTION.Gift,
	[Attr.GiftTile] = SECTION.Gift,
	[Attr.ShopWindowSeen] = SECTION.Shop,
	[Attr.ContestEntryLbs] = SECTION.Contest,
	[Attr.ContestPlace] = SECTION.Contest,
	[Attr.ContestFirsts] = SECTION.Ribbons,
	[Attr.ContestSeconds] = SECTION.Ribbons,
	[Attr.ContestThirds] = SECTION.Ribbons,
	[Attr.ContestEntered] = SECTION.Ribbons,
	[Attr.PrizeLbs] = SECTION.Prize,
	[Attr.PrizeTendDays] = SECTION.Prize,
	[Attr.PrizeTendsToday] = SECTION.Prize,
	[Attr.PrizeNextTendAt] = SECTION.Prize,
	[Attr.PrizeReady] = SECTION.Prize,
	[Attr.PrizeMedal] = SECTION.Prize,
	[Attr.PrizeFace] = SECTION.Prize,
	[Attr.PrizeResultLbs] = SECTION.Prize,
	[Attr.PrizeResultMedal] = SECTION.Prize,
	[Attr.WeekBestLbs] = SECTION.Standings,
	[Attr.PrizeRank] = SECTION.Standings,
	[Attr.WeekRank] = SECTION.Standings,
	-- Drop 5: the card, the round, the guess (its day and reveal only) and the ducklings
	[Attr.CardDay] = SECTION.Fair,
	[Attr.CardHoles] = SECTION.Fair,
	[Attr.CardPunched] = SECTION.Fair,
	[Attr.CardPrizeDay] = SECTION.Fair,
	[Attr.CardIntroDay] = SECTION.Fair,
	[Attr.FairRound] = SECTION.Fair,
	[Attr.FairRoundId] = SECTION.Fair,
	[Attr.GuessDay] = SECTION.Fair,
	[Attr.GuessRevealAt] = SECTION.Fair,
	[Attr.DucksFound] = SECTION.Fair,
	[Attr.DucksHome] = SECTION.Fair,
	[Attr.DuckFullDays] = SECTION.Fair,
	-- Drop 5.1: the pull's and the kite's rounds (their 5-Hz values map to no section) and the
	-- keepsake
	[Attr.PullLane] = SECTION.Fair,
	[Attr.PullLoad] = SECTION.Fair,
	[Attr.PullStartsAt] = SECTION.Fair,
	[Attr.PullStallUntil] = SECTION.Fair,
	[Attr.KiteSpot] = SECTION.Fair,
	[Attr.KiteLook] = SECTION.Fair,
	[Attr.KiteStartsAt] = SECTION.Fair,
	[Attr.DuckKeepsake] = SECTION.Fair,
}
local PLAYER_PREFIXES: { PrefixRule } = {
	{ prefix = Attr.SeedsPrefix, section = SECTION.Seeds },
	{ prefix = Attr.ShopBoughtPrefix, section = SECTION.Shop },
	{ prefix = Attr.IndexPrefix, section = SECTION.Index },
	{ prefix = Attr.PassPrefix, section = SECTION.Pass },
	{ prefix = Attr.PennantPrefix, section = SECTION.Fair }, -- Drop 5: Pennant_<gameId>
	{ prefix = Attr.BestPrefix, section = SECTION.Fair }, -- Drop 5: Best_<gameId>
}
local SHARED_EXACT: { [string]: string } = {
	[Attr.ShopWindow] = SECTION.Shop,
	[Attr.NextRestockAt] = SECTION.Shop,
	[Attr.ContestStartsAt] = SECTION.Contest,
	[Attr.ContestEndsAt] = SECTION.Contest,
	[Attr.ContestEntrants] = SECTION.Contest,
	[Attr.ContestCeremonyUntil] = SECTION.Contest,
	[Attr.PodiumRoundEndsAt] = SECTION.Contest,
	[Attr.SeasonId] = SECTION.Season,
	[Attr.SeasonState] = SECTION.Season,
	[Attr.SeasonOpenAt] = SECTION.Season,
	[Attr.SeasonFinaleAt] = SECTION.Season,
	[Attr.SeasonEndsAt] = SECTION.Season,
	[Attr.SeasonWeek] = SECTION.Season,
	[Attr.FairEvent] = SECTION.Season,
	[Attr.FairEventEndsAt] = SECTION.Season,
	[Attr.FairEventNext] = SECTION.Season,
	[Attr.FairEventNextAt] = SECTION.Season,
	[Attr.Dressing] = SECTION.Season,
	[Attr.SeasonClockOffset] = SECTION.Season,
	[Attr.WeekRaceCrop] = SECTION.Standings,
	[Attr.StandingsAt] = SECTION.Standings,
	-- Drop 5: the fair's day, featured game, prize, pause and switch, the ducklings and the guess
	[Attr.FairDay] = SECTION.FairShared,
	[Attr.FairFeatured] = SECTION.FairShared,
	[Attr.FairPrize] = SECTION.FairShared,
	[Attr.FairPaused] = SECTION.FairShared,
	[Attr.FairOpen] = SECTION.FairShared,
	[Attr.DuckDay] = SECTION.FairShared,
	[Attr.GuessCrop] = SECTION.FairShared,
	[Attr.GuessOpen] = SECTION.FairShared,
	[Attr.GuessDayShown] = SECTION.FairShared,
}
local SHARED_PREFIXES: { PrefixRule } = {
	{ prefix = Attr.StockPrefix, section = SECTION.Shop },
	{ prefix = Attr.PricePrefix, section = SECTION.Price },
	{ prefix = Attr.PodiumPrefix, section = SECTION.Contest }, -- Podium<place><suffix>
	{ prefix = Attr.PrizeRacePrefix, section = SECTION.Standings }, -- PrizeRace<rank><suffix>
	{ prefix = Attr.WeekRacePrefix, section = SECTION.Standings }, -- WeekRace<rank><suffix>
	{ prefix = Attr.DuckSpotPrefix, section = SECTION.FairShared }, -- Drop 5: DuckSpot<duckling>
}

local remoteFolder = ReplicatedStorage:WaitForChild("Remotes")
local function remoteEvent(name: string): RemoteEvent
	local found = remoteFolder:WaitForChild(name)
	if found:IsA("RemoteEvent") then
		return found
	end
	error("ClientState: ReplicatedStorage.Remotes." .. name .. " is not a RemoteEvent")
end

local ClientState = {}

ClientState.Section = SECTION
ClientState.Remotes = {
	Garden_Plant = remoteEvent("Garden_Plant"),
	Garden_Water = remoteEvent("Garden_Water"),
	Garden_Harvest = remoteEvent("Garden_Harvest"),
	Garden_Boost = remoteEvent("Garden_Boost"),
	Shop_BuySeed = remoteEvent("Shop_BuySeed"),
	Shop_BuySlot = remoteEvent("Shop_BuySlot"),
	Gift_Claim = remoteEvent("Gift_Claim"),
	Ui_Notify = remoteEvent("Ui_Notify"),
	Season_Tend = remoteEvent("Season_Tend"),
	Season_Face = remoteEvent("Season_Face"),
} :: RemoteSet

local localPlayer = Players.LocalPlayer

local _handlers: { [string]: { () -> () } } = {}
local _slotHandlers: { ({ [number]: boolean }) -> () } = {}
local _dirty: { [string]: boolean } = {}
local _dirtySlots: { [number]: boolean } = {}
local _flushQueued = false
local _slotRefs: { [number]: SlotRef } = {}
local _slotConnections: { RBXScriptConnection } = {}
local _patch: PatchRefs = { index = 0 }
local _guis: Guis? = nil
local _moments: { [string]: boolean } = {}
local _lockUntil = 0
local _panel: string? = nil
local _sessionStart = os.clock()
local _lastActivity = os.clock()
local _warned: { [string]: boolean } = {}
local _contest: Contest = nil :: any -- the batched read; ClientState.init reads the first one
local _contestQueued = false
local _prizeBed: PrizeBedRefs? = nil -- the own bed, kept while its PatchIndex holds and it stands
local _bedMissIndex = 0 -- the PatchIndex whose bed was not found last, and when
local _bedMissAt = -math.huge

-- Numbers, attributes, clocks ----------------------------------------------------------------

-- A number that is not NaN or infinite, or nil.
function ClientState.finite(value: unknown): number?
	if typeof(value) ~= "number" then
		return nil
	end
	local number = value :: number
	if number ~= number or math.abs(number) == math.huge then
		return nil
	end
	return number
end
function ClientState.whole(value: unknown, low: number, high: number): number?
	local number = ClientState.finite(value)
	if number == nil or number % 1 ~= 0 or number < low or number > high then
		return nil
	end
	return number
end
function ClientState.num(instance: Instance, name: string): number
	return ClientState.finite(instance:GetAttribute(name)) or 0
end
function ClientState.pnum(name: string): number
	return ClientState.num(localPlayer, name)
end
-- A client test hook (a local attribute, never read by gameplay), written only when it changes.
function ClientState.setHook(instance: Instance, name: string, value: any)
	if instance:GetAttribute(name) ~= value then
		instance:SetAttribute(name, value)
	end
end
function ClientState.serverNow(): number
	return workspace:GetServerTimeNow()
end
-- The season clock (Drop 4): server time plus the Studio-only dev clock's SeasonClockOffset
-- (absent, so 0, on a live server). Every season time (FairEventEndsAt, PrizeNextTendAt) is on
-- this clock.
function ClientState.seasonNow(): number
	return ClientState.serverNow() + ClientState.num(ReplicatedStorage, Attr.SeasonClockOffset)
end
function ClientState.sessionSeconds(): number
	return os.clock() - _sessionStart
end
-- Seconds since the last tap, click, key or walking step.
function ClientState.idleSeconds(): number
	local humanoid = ClientState.humanoid()
	if humanoid and humanoid.MoveDirection.Magnitude > 0 then
		_lastActivity = os.clock()
	end
	return os.clock() - _lastActivity
end

-- Sections ------------------------------------------------------------------------------------

local function safeCall(label: string, callback: (...any) -> (), ...: any)
	local ok, err = pcall(callback, ...)
	if not ok then
		warn("ClientState: " .. label .. " handler failed: " .. tostring(err))
	end
end

local function flush()
	_flushQueued = false
	local sections, slots = _dirty, _dirtySlots
	_dirty, _dirtySlots = {}, {}
	if next(slots) ~= nil then
		for _, handler in _slotHandlers do
			safeCall("slot", handler, slots)
		end
	end
	for _, section in SECTION_ORDER do
		if sections[section] then
			for _, handler in _handlers[section] or {} do
				safeCall(section, handler)
			end
		end
	end
end

local function queueFlush()
	if not _flushQueued then
		_flushQueued = true
		task.defer(flush)
	end
end

function ClientState.markDirty(...: string)
	for _, section in { ... } do
		_dirty[section] = true
	end
	queueFlush()
end
-- Every section and every bound slot (the first render after boot).
function ClientState.markAll()
	for _, section in SECTION_ORDER do
		_dirty[section] = true
	end
	for slotIndex in _slotRefs do
		_dirtySlots[slotIndex] = true
	end
	queueFlush()
end
function ClientState.on(section: string, handler: () -> ())
	local list = _handlers[section] or {}
	_handlers[section] = list
	table.insert(list, handler)
end
-- handler(changed): the own slot indexes whose attributes changed since the last flush.
function ClientState.onSlots(handler: ({ [number]: boolean }) -> ())
	table.insert(_slotHandlers, handler)
end

local function sectionOf(name: string, exact: { [string]: string }, rules: { PrefixRule }): string?
	if exact[name] then
		return exact[name]
	end
	for _, rule in rules do
		if string.sub(name, 1, #rule.prefix) == rule.prefix then
			return rule.section
		end
	end
	return nil
end

-- Moments, panels, guis, the world -----------------------------------------------------------

-- A full moment holds the lock: nothing else starts until it ends + WeighIn.ShowWaitSeconds (A2).
function ClientState.beginMoment(name: string)
	_moments[name] = true
	ClientState.markDirty(SECTION.Moment)
end
function ClientState.endMoment(name: string)
	if _moments[name] then
		_moments[name] = nil
		_lockUntil = os.clock() + Balance.WeighIn.ShowWaitSeconds
		ClientState.markDirty(SECTION.Moment)
		task.delay(Balance.WeighIn.ShowWaitSeconds, ClientState.markDirty, SECTION.Moment)
	end
end
-- With except, whether a moment other than that one runs: a camera turn that belongs to a moment
-- carries on through it (Trail.faceToward, decision 29).
function ClientState.momentRunning(except: string?): boolean
	for name in _moments do
		if name ~= except then
			return true
		end
	end
	return false
end
function ClientState.busy(): boolean
	return next(_moments) ~= nil or os.clock() < _lockUntil
end

-- One panel (the stall or the satchel) at a time: the others close when one opens.
function ClientState.openPanel(name: string)
	if _panel ~= name then
		_panel = name
		ClientState.markDirty(SECTION.Panel)
	end
end
function ClientState.closePanel(name: string)
	if _panel == name then
		_panel = nil
		ClientState.markDirty(SECTION.Panel)
	end
end
function ClientState.openPanelName(): string?
	return _panel
end

function ClientState.setGuis(guis: Guis)
	_guis = guis
end
function ClientState.guis(): Guis
	local guis = _guis
	assert(guis, "ClientState: FairClient sets the ScreenGuis before any init")
	return guis
end
-- A child by name and class; the GUI tree is the contract, so a missing piece stops with its path.
function ClientState.need(parent: Instance, name: string, className: string): any
	local found = parent:FindFirstChild(name)
	if found and found:IsA(className) then
		return found
	end
	error(string.format("%s.%s (%s) is missing", parent:GetFullName(), name, className))
end
-- An optional child by name and class (a world piece another agent may not have built yet).
function ClientState.find(parent: Instance?, name: string, className: string): any
	local found = if parent then parent:FindFirstChild(name) else nil
	return if found and found:IsA(className) then found else nil
end
-- Drop 4.1.1 (handoff 179 3.0): a GuiObject's rect in GUI space, from its AbsolutePosition to
-- AbsolutePosition + AbsoluteSize. AbsolutePosition is already in the space that
-- Camera:WorldToScreenPoint returns (screen pixels, y from the bottom of the top bar) for every
-- ScreenGui, one that ignores the GUI inset too, so no inset is added or taken off (fix round 1,
-- playtest 182 #1).
function ClientState.guiRect(element: GuiObject): (Vector2, Vector2)
	local corner = element.AbsolutePosition
	return corner, corner + element.AbsoluteSize
end
-- Workspace.Map.<path...>, or nil.
function ClientState.mapChild(path: { string }): Instance?
	local current: Instance? = workspace:FindFirstChild("Map")
	for _, name in path do
		current = if current then current:FindFirstChild(name) else nil
	end
	return current
end
function ClientState.mapPart(path: { string }): BasePart?
	local found = ClientState.mapChild(path)
	return if found and found:IsA("BasePart") then found else nil
end
function ClientState.customerMark(): BasePart?
	return ClientState.mapPart({ "Hub", "SeedStall", "CustomerMark" })
end

-- Words and pictures -------------------------------------------------------------------------

-- Whole numbers with thousands commas: 1234 -> "1,234".
function ClientState.formatWhole(value: number): string
	local digits = string.format("%d", math.floor(value))
	local sign = ""
	if string.sub(digits, 1, 1) == "-" then
		sign, digits = "-", string.sub(digits, 2)
	end
	local grouped = string.reverse((string.gsub(string.reverse(digits), "(%d%d%d)", "%1,")))
	if string.sub(grouped, 1, 1) == "," then
		grouped = string.sub(grouped, 2)
	end
	return sign .. grouped
end
-- template with each {key} filled from values (numbers with commas); nil when a placeholder has
-- no value, so a half-filled line never shows.
function ClientState.fill(template: string, values: Values?): string?
	local complete = true
	local filled = string.gsub(template, PLACEHOLDER_PATTERN, function(key: string): string
		local value = if values then values[key] else nil
		if value == nil then
			complete = false
			return ""
		end
		return if type(value) == "number" then ClientState.formatWhole(value) else value
	end)
	return if complete then filled else nil
end
-- A Content.Copy line by key, filled; "" (warned once) when the key or a value is missing.
function ClientState.copy(key: string, values: Values?): string
	local template = Content.Copy[key]
	local filled = if template then ClientState.fill(template, values) else nil
	if filled == nil and not _warned[key] then
		_warned[key] = true
		warn("ClientState: Content.Copy." .. key .. " could not be filled")
	end
	return filled or ""
end
-- A Content.Lines NPC line by key, filled, or nil.
function ClientState.line(key: string, values: Values?): string?
	local template = Content.Lines[key]
	return if template then ClientState.fill(template, values) else nil
end
-- The row at a 1-based index of a config list (Crops, Mutations, ...), or nil.
function ClientState.rowAt<T>(list: { T }, index: number?): T?
	local whole = ClientState.whole(index, 1, #list)
	return if whole then list[whole] else nil
end
function ClientState.cropName(cropId: string): string
	local crop = Content.CropById[cropId]
	return if crop then crop.displayName else cropId
end
-- An Index column's name: Copy.IndexPlain for the plain column, else the mutation's displayName.
function ClientState.lookName(column: string): string
	local mutation = Content.MutationById[column]
	return if mutation then mutation.displayName else ClientState.copy("IndexPlain")
end
function ClientState.itemImage(key: string): string
	return Portraits.image(Portraits.Items[key])
end
function ClientState.cropImage(cropId: string, look: string?): string
	local looks = Portraits.Crops[cropId]
	return Portraits.image(if looks then looks[look or PLAIN_LOOK] else nil)
end
function ClientState.ribbonImage(ribbonId: string): string
	local ribbon = Content.RibbonById[ribbonId]
	return if ribbon then ClientState.itemImage(ribbon.portrait) else ""
end
-- Drop 4: a picture's Config.Portraits key, as the handoff's PortraitKey attribute names it:
-- "Items.<key>" or "Crops.<cropId>.<look>".
function ClientState.itemKey(key: string): string
	return ITEMS_KEY_PREFIX .. key
end
function ClientState.cropKey(cropId: string, look: string?): string
	return CROPS_KEY_PREFIX .. cropId .. KEY_SEPARATOR .. (look or PLAIN_LOOK)
end
-- The image of such a key from Config.Portraits ("" for a key it does not hold).
function ClientState.portraitImage(key: string): string
	if string.sub(key, 1, #ITEMS_KEY_PREFIX) == ITEMS_KEY_PREFIX then
		return ClientState.itemImage(string.sub(key, #ITEMS_KEY_PREFIX + 1))
	end
	local cropId, look = string.match(key, CROP_KEY_PATTERN)
	return if cropId and look then ClientState.cropImage(cropId, look) else ""
end
-- A picture shows a Config.Portraits key: its Image from Config.Portraits (so an id the Game Master
-- swaps reaches every picture), and the key on its PortraitKey attribute, which records what it
-- shows for the verify chunks (gameplay never reads it).
function ClientState.setPicture(picture: ImageLabel?, key: string)
	if picture == nil then
		return
	end
	local image = ClientState.portraitImage(key)
	if picture.Image ~= image then
		picture.Image = image
	end
	ClientState.setHook(picture, PORTRAIT_KEY_ATTRIBUTE, key)
end
-- A countdown in whole seconds, rounded up: "m:ss" ("h:mm:ss" from an hour).
function ClientState.formatClock(seconds: number): string
	local whole = math.max(0, math.ceil(seconds))
	if whole >= SECONDS_PER_HOUR then
		local minutes = whole // SECONDS_PER_MINUTE
		return string.format(
			LONG_CLOCK_FORMAT,
			whole // SECONDS_PER_HOUR,
			minutes % MINUTES_PER_HOUR,
			whole % SECONDS_PER_MINUTE
		)
	end
	return string.format(CLOCK_FORMAT, whole // SECONDS_PER_MINUTE, whole % SECONDS_PER_MINUTE)
end
-- A wait in hours and minutes, never seconds, rounded up to the minute: "2h 40m", "3h", "40m".
function ClientState.formatWait(seconds: number): string
	local minutes = math.max(1, math.ceil(seconds / SECONDS_PER_MINUTE))
	local hours = minutes // MINUTES_PER_HOUR
	local rest = minutes % MINUTES_PER_HOUR
	if hours > 0 and rest > 0 then
		return string.format(WAIT_HOURS_FORMAT, hours, rest)
	elseif hours > 0 then
		return string.format(WAIT_HOUR_FORMAT, hours)
	end
	return string.format(WAIT_MINUTES_FORMAT, rest)
end
-- A Unix time in the player's own time zone and locale, by a DateTime format ("ddd D MMM, h:mm A");
-- "" if it cannot be formatted.
function ClientState.localTime(t: number, format: string): string
	local ok, text = pcall(function(): string
		local locale = LocalizationService.RobloxLocaleId
		if locale == "" then
			locale = DEFAULT_LOCALE
		end
		return DateTime.fromUnixTimestamp(t):FormatLocalTime(format, locale)
	end)
	return if ok and typeof(text) == "string" then text else ""
end

-- The player ---------------------------------------------------------------------------------

function ClientState.root(): BasePart?
	local character = localPlayer.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	return if root and root:IsA("BasePart") then root else nil
end
function ClientState.humanoid(): Humanoid?
	local character = localPlayer.Character
	return if character then character:FindFirstChildOfClass("Humanoid") else nil
end
-- Horizontal studs from the character to a point (math.huge without a character).
function ClientState.flatDistance(position: Vector3): number
	local root = ClientState.root()
	if root == nil then
		return math.huge
	end
	local offset = root.Position - position
	return Vector3.new(offset.X, 0, offset.Z).Magnitude
end
function ClientState.isReady(): boolean
	return localPlayer:GetAttribute(Attr.DataState) == DATA_READY
end
function ClientState.patchIndex(): number
	return ClientState.whole(localPlayer:GetAttribute(Attr.PatchIndex), 1, Garden.PatchCount) or 0
end
function ClientState.coins(): number
	return ClientState.pnum(Attr.Coins)
end
function ClientState.sold(): number
	return ClientState.pnum(Attr.PumpkinsSold)
end
function ClientState.step(): number
	return ClientState.pnum(Attr.TutorialStep)
end
function ClientState.giftReady(): boolean
	return localPlayer:GetAttribute(Attr.GiftReady) == true
end
-- The last gift tile claimed (0 = none yet); the next is giftTile % #GiftTiles + 1.
function ClientState.giftTile(): number
	return ClientState.whole(localPlayer:GetAttribute(Attr.GiftTile), 0, #Content.GiftTiles) or 0
end
function ClientState.held(crop: Crop): number
	return ClientState.pnum(Attr.SeedsPrefix .. crop.id)
end
function ClientState.totalSeeds(): number
	local total = 0
	for _, crop in Content.Crops do
		total += ClientState.held(crop)
	end
	return total
end
-- Drop 4, on the season clock (SeasonCalendar): released, so its held seeds plant (forever, buglist
-- #1; Garden_Plant's rule), and on sale, so the stall lists it (a seasonal variety in its sale
-- windows only; v1's availableFrom / availableUntil for a row without sales).
function ClientState.isCropReleased(crop: Crop): boolean
	return SeasonCalendar.isReleased(crop, ClientState.seasonNow())
end
function ClientState.isCropOnSale(crop: Crop): boolean
	return SeasonCalendar.isOnSale(crop, ClientState.seasonNow())
end
-- When the sale holding now ends (season clock), 0 when the crop is not on sale or its sale has no
-- end.
function ClientState.saleEndsAt(crop: Crop): number
	return SeasonCalendar.saleEndsAt(crop, ClientState.seasonNow())
end
-- A seasonal variety in its first sale: the sale window holding now opened at its release. The
-- encore's window is not new (Game Master decision 16 Q3).
function ClientState.isCropNew(crop: Crop): boolean
	local sales = crop.sales
	if crop.season == nil or sales == nil then
		return false
	end
	local now = ClientState.seasonNow()
	for _, window in sales do
		if now >= window.from and now < window.to and window.from == crop.availableFrom then
			return true
		end
	end
	return false
end
-- The Crops indexes of the seeds in the bag, in Crops order (only released crops when
-- releasedOnly: those Garden_Plant takes).
function ClientState.seedKinds(releasedOnly: boolean): { number }
	local kinds: { number } = {}
	for index, crop in Content.Crops do
		if
			ClientState.held(crop) > 0 and (not releasedOnly or ClientState.isCropReleased(crop))
		then
			table.insert(kinds, index)
		end
	end
	return kinds
end
-- true or false once the server's pass check answered, nil before.
function ClientState.passOwned(key: string): boolean?
	local value = localPlayer:GetAttribute(Attr.PassPrefix .. key)
	return if type(value) == "boolean" then value else nil
end
-- Idx_<cropId>_<column>: the heaviest lbs found for that Index card, 0 = not found.
function ClientState.idx(cropId: string, column: string): number
	return ClientState.pnum(Attr.IndexPrefix .. cropId .. "_" .. column)
end

-- The own patch ------------------------------------------------------------------------------

function ClientState.unbindSlots()
	for _, connection in _slotConnections do
		connection:Disconnect()
	end
	table.clear(_slotConnections)
	table.clear(_slotRefs)
	_patch = { index = 0 }
	ClientState.markDirty(SECTION.Patch)
end
-- PatchView binds the own patch's slots (by tag); their attribute changes flush as slot changes.
function ClientState.bindSlots(refs: { [number]: SlotRef }, patch: PatchRefs)
	ClientState.unbindSlots()
	_patch = patch
	for slotIndex, ref in refs do
		_slotRefs[slotIndex] = ref
		_dirtySlots[slotIndex] = true
		table.insert(
			_slotConnections,
			ref.model.AttributeChanged:Connect(function()
				_dirtySlots[slotIndex] = true
				queueFlush()
			end)
		)
	end
	ClientState.markDirty(SECTION.Patch)
end
function ClientState.patch(): PatchRefs
	return _patch
end
function ClientState.slotRef(slotIndex: number): SlotRef?
	return _slotRefs[slotIndex]
end
function ClientState.slotRefs(): { [number]: SlotRef }
	return _slotRefs
end
function ClientState.slot(slotIndex: number): SlotState?
	local ref = _slotRefs[slotIndex]
	if ref == nil then
		return nil
	end
	local model = ref.model
	local crop = model:GetAttribute(Attr.Crop)
	return {
		unlocked = model:GetAttribute(Attr.Unlocked) == true,
		crop = if typeof(crop) == "string" then crop else "",
		lbs = ClientState.num(model, Attr.WeightLbs),
		ripe = model:GetAttribute(Attr.Ripe) == true,
		waterReadyAt = ClientState.num(model, Attr.WaterReadyAt),
		instantGrows = ClientState.num(model, Attr.InstantGrows),
		waterGain = ClientState.num(model, Attr.WaterGainLbs),
	}
end
-- Ready and live: the server publishes the owner's slots once the profile loaded and slot 1 is
-- always open for its owner, so until it reads Unlocked (or while Unsaved) nothing is offered.
function ClientState.canAct(): boolean
	local first = _slotRefs[1]
	return ClientState.isReady()
		and first ~= nil
		and first.model:GetAttribute(Attr.Unlocked) == true
end
-- The slot Shop_BuySlot would open now (unlocks run in order), 0 when every bought slot is open.
function ClientState.nextBoughtSlot(): number
	for index = FIRST_BOUGHT_SLOT, FIRST_BOUGHT_SLOT + Balance.Slots.MaxBoughtSlots - 1 do
		local ref = _slotRefs[index]
		if ref and ref.model:GetAttribute(Attr.Unlocked) ~= true then
			return index
		end
	end
	return 0
end
function ClientState.slotPrice(slotIndex: number): number
	return Balance.Slots.SlotPrices[slotIndex] or math.huge
end
-- The server's reach rule: the character within Garden.ReachStuds of the slot's PromptAnchor.
function ClientState.withinReach(slotIndex: number): boolean
	local ref = _slotRefs[slotIndex]
	local anchor = if ref then ref.anchor else nil
	local root = ClientState.root()
	return anchor ~= nil
		and root ~= nil
		and (root.Position - anchor.Position).Magnitude <= Garden.ReachStuds
end
-- The planted state the Water, Boost and Harvest rules start from (unlocked, a crop), or nil.
local function planted(slotIndex: number): SlotState?
	local state = ClientState.slot(slotIndex)
	if ClientState.canAct() and state and state.unlocked and state.crop ~= "" then
		return state
	end
	return nil
end
function ClientState.canPlant(slotIndex: number, cropIndex: number): boolean
	local state = ClientState.slot(slotIndex)
	local crop = ClientState.rowAt(Content.Crops, cropIndex)
	return ClientState.canAct()
		and state ~= nil
		and crop ~= nil
		and state.unlocked
		and state.crop == ""
		and ClientState.held(crop) >= 1
		and ClientState.isCropReleased(crop)
end
function ClientState.canWater(slotIndex: number): boolean
	local state = planted(slotIndex)
	return state ~= nil and ClientState.serverNow() >= state.waterReadyAt
end
function ClientState.canBoost(slotIndex: number): boolean
	local state = planted(slotIndex)
	return state ~= nil
		and ClientState.pnum(Attr.GrowTokens) >= 1
		and state.instantGrows < Garden.MaxInstantGrowsPerPlanting
end
function ClientState.canWeigh(slotIndex: number): boolean
	local state = planted(slotIndex)
	return state ~= nil and state.ripe
end
-- Shop_BuySlot's rule: the slot is the next one to buy and the coins cover it.
function ClientState.canBuySlot(slotIndex: number): boolean
	return ClientState.canAct()
		and slotIndex == ClientState.nextBoughtSlot()
		and ClientState.coins() >= ClientState.slotPrice(slotIndex)
end
-- The pass plot is offered (its sign, the bubble's TreatButton) once the owner has weighed
-- Slots.PassSignAfterHarvests pumpkins, while the pass is for sale and not owned.
function ClientState.passPlotOffered(): boolean
	local passSlot = ClientState.slot(Balance.Slots.PassSlot)
	return passSlot ~= nil
		and not passSlot.unlocked
		and ClientState.sold() >= Balance.Slots.PassSignAfterHarvests
		and Products.PassByKey[EXTRA_SLOT_PASS] ~= nil
		and ClientState.passOwned(EXTRA_SLOT_PASS) ~= true
end

-- The weigh-off ------------------------------------------------------------------------------

local function wholeOrZero(instance: Instance, name: string): number
	return ClientState.whole(instance:GetAttribute(name), 0, math.huge) or 0
end

-- The weigh-off as it stands now, read in one go. Podium reads it at a ContestCeremony row (the
-- frozen podium and the round arrived with the row); everything else reads contest().
function ClientState.readContest(): Contest
	local podium: { PodiumPlace } = {}
	for place = 1, PODIUM_PLACES do
		local prefix = Attr.PodiumPrefix .. place
		table.insert(
			podium,
			table.freeze({
				place = place,
				lbs = ClientState.num(ReplicatedStorage, prefix .. Attr.Lbs),
				cropIndex = wholeOrZero(ReplicatedStorage, prefix .. Attr.CropIndex),
				mutationIndex = wholeOrZero(ReplicatedStorage, prefix .. Attr.MutationIndex),
				userId = wholeOrZero(ReplicatedStorage, prefix .. Attr.UserId),
				grower = wholeOrZero(ReplicatedStorage, prefix .. Attr.Grower),
			})
		)
	end
	local endsAt = ClientState.num(ReplicatedStorage, Attr.ContestEndsAt)
	local podiumRoundEndsAt = ClientState.num(ReplicatedStorage, Attr.PodiumRoundEndsAt)
	return table.freeze({
		startsAt = ClientState.num(ReplicatedStorage, Attr.ContestStartsAt),
		endsAt = endsAt,
		entrants = ClientState.num(ReplicatedStorage, Attr.ContestEntrants),
		ceremonyUntil = ClientState.num(ReplicatedStorage, Attr.ContestCeremonyUntil),
		podiumRoundEndsAt = podiumRoundEndsAt,
		frozen = podiumRoundEndsAt ~= endsAt,
		podium = table.freeze(podium),
		entryLbs = ClientState.pnum(Attr.ContestEntryLbs),
		place = ClientState.pnum(Attr.ContestPlace),
	})
end

-- The weigh-off snapshot of the last batch (section Contest flushes with it).
function ClientState.contest(): Contest
	return _contest
end

-- The kept counts, or nil until the server has published them for this session (the join publishes
-- them a moment after DataState turns Ready, so a 0 before then means nothing).
function ClientState.ribbons(): Ribbons?
	if localPlayer:GetAttribute(Attr.ContestEntered) == nil then
		return nil
	end
	return {
		firsts = ClientState.pnum(Attr.ContestFirsts),
		seconds = ClientState.pnum(Attr.ContestSeconds),
		thirds = ClientState.pnum(Attr.ContestThirds),
		entered = ClientState.pnum(Attr.ContestEntered),
	}
end

-- The season ---------------------------------------------------------------------------------

local function stringOrEmpty(instance: Instance, name: string): string
	local value = instance:GetAttribute(name)
	return if typeof(value) == "string" then value else ""
end

-- The season as SeasonService published it (section Season), read in one go.
function ClientState.season(): SeasonInfo
	local id = wholeOrZero(ReplicatedStorage, Attr.SeasonId)
	local events = #Content.FairEvents
	return {
		id = id,
		row = Content.SeasonById[id],
		state = stringOrEmpty(ReplicatedStorage, Attr.SeasonState),
		openAt = ClientState.num(ReplicatedStorage, Attr.SeasonOpenAt),
		finaleAt = ClientState.num(ReplicatedStorage, Attr.SeasonFinaleAt),
		endsAt = ClientState.num(ReplicatedStorage, Attr.SeasonEndsAt),
		week = wholeOrZero(ReplicatedStorage, Attr.SeasonWeek),
		event = ClientState.whole(ReplicatedStorage:GetAttribute(Attr.FairEvent), 0, events) or 0,
		eventEndsAt = ClientState.num(ReplicatedStorage, Attr.FairEventEndsAt),
		nextEvent = ClientState.whole(
			ReplicatedStorage:GetAttribute(Attr.FairEventNext),
			0,
			events
		) or 0,
		nextEventAt = ClientState.num(ReplicatedStorage, Attr.FairEventNextAt),
		dressing = stringOrEmpty(ReplicatedStorage, Attr.Dressing),
	}
end

-- The player's Prize Pumpkin (section Prize); zeros and false until SeasonService publishes them at
-- the join (prizePublished).
function ClientState.prize(): PrizeInfo
	local faces = #Content.LanternFaces
	return {
		lbs = ClientState.pnum(Attr.PrizeLbs),
		tendDays = ClientState.pnum(Attr.PrizeTendDays),
		tendsToday = ClientState.pnum(Attr.PrizeTendsToday),
		nextTendAt = ClientState.pnum(Attr.PrizeNextTendAt),
		ready = localPlayer:GetAttribute(Attr.PrizeReady) == true,
		medal = wholeOrZero(localPlayer, Attr.PrizeMedal),
		face = ClientState.whole(localPlayer:GetAttribute(Attr.PrizeFace), 0, faces) or 0,
		resultLbs = ClientState.pnum(Attr.PrizeResultLbs),
		resultMedal = wholeOrZero(localPlayer, Attr.PrizeResultMedal),
	}
end
function ClientState.prizePublished(): boolean
	return localPlayer:GetAttribute(Attr.PrizeReady) ~= nil
end

-- Row rank of a shown race (prefix Attributes.PrizeRacePrefix or WeekRacePrefix; section
-- Standings).
function ClientState.raceRow(prefix: string, rank: number): RaceRow
	local key = prefix .. tostring(rank)
	return {
		rank = rank,
		userId = wholeOrZero(ReplicatedStorage, key .. Attr.UserId),
		lbs = ClientState.num(ReplicatedStorage, key .. Attr.Lbs),
		name = stringOrEmpty(ReplicatedStorage, key .. Attr.NameSuffix),
	}
end

-- The own Prize Pumpkin bed (tag PrizeBed, BedIndex = PatchIndex: Bed k is Patch k's), kept while
-- it stands; nil without a patch or while the world does not hold it (looked up again after
-- BED_MISS_RETRY_SECONDS, never every frame).
function ClientState.prizeBed(): PrizeBedRefs?
	local index = ClientState.patchIndex()
	local cached = _prizeBed
	if cached and cached.index == index and cached.model.Parent ~= nil then
		return cached
	end
	_prizeBed = nil
	if
		index == 0 or (index == _bedMissIndex and os.clock() - _bedMissAt < BED_MISS_RETRY_SECONDS)
	then
		return nil
	end
	for _, tagged in CollectionService:GetTagged(Content.Tags.PrizeBed) do
		if tagged:IsA("Model") and tagged:GetAttribute(Attr.BedIndex) == index then
			local anchor: BasePart? = ClientState.find(tagged, TEND_ANCHOR, "BasePart")
			if anchor then
				local refs: PrizeBedRefs = {
					index = index,
					model = tagged,
					anchor = anchor,
					prompt = ClientState.find(anchor, TEND_PROMPT, "ProximityPrompt"),
					soil = ClientState.find(tagged, BED_SOIL, "BasePart"),
				}
				_prizeBed = refs
				return refs
			end
		end
	end
	_bedMissIndex, _bedMissAt = index, os.clock()
	return nil
end

-- The own Prize model the server shows (Workspace.Runtime.Prize.Prize_<UserId>), or nil.
function ClientState.prizeModel(): Model?
	local runtime = workspace:FindFirstChild("Runtime")
	local folder = if runtime then runtime:FindFirstChild("Prize") else nil
	return ClientState.find(folder, string.format(PRIZE_MODEL_FORMAT, localPlayer.UserId), "Model")
end

-- The fair's games (Drop 5) ---------------------------------------------------------------------

-- The live switch's gate: ReplicatedStorage FairOpen is true (absent reads closed).
function ClientState.fairOpen(): boolean
	return ReplicatedStorage:GetAttribute(Attr.FairOpen) == true
end

-- The fair as published (section FairShared).
function ClientState.fairShared(): FairShared
	local games, prizes = #Content.FairGames, #Content.FairPrizes
	return {
		open = ClientState.fairOpen(),
		day = wholeOrZero(ReplicatedStorage, Attr.FairDay),
		featured = ClientState.whole(ReplicatedStorage:GetAttribute(Attr.FairFeatured), 0, games)
			or 0,
		prize = ClientState.whole(ReplicatedStorage:GetAttribute(Attr.FairPrize), 0, prizes) or 0,
		paused = ReplicatedStorage:GetAttribute(Attr.FairPaused) == true,
	}
end

-- The player's card for today (section Fair).
function ClientState.card(): Card
	local day = wholeOrZero(localPlayer, Attr.CardDay)
	local today = day ~= 0 and day == wholeOrZero(ReplicatedStorage, Attr.FairDay)
	return {
		day = day,
		holes = if today then wholeOrZero(localPlayer, Attr.CardHoles) else 0,
		punched = if today then wholeOrZero(localPlayer, Attr.CardPunched) else 0,
		prizeDay = wholeOrZero(localPlayer, Attr.CardPrizeDay),
		introDay = wholeOrZero(localPlayer, Attr.CardIntroDay),
		published = localPlayer:GetAttribute(Attr.CardDay) ~= nil,
	}
end

-- The player's fair round now (section Fair): its game id ("" for none) and FairRoundId.
function ClientState.round(): FairRound
	return {
		gameId = stringOrEmpty(localPlayer, Attr.FairRound),
		roundId = wholeOrZero(localPlayer, Attr.FairRoundId),
	}
end

-- A game's pennant tier (Pennant_<gameId>, 0-3) and its kept best (Best_<gameId>; nil for none, and
-- a 0 best is a best).
function ClientState.pennant(gameId: string): number
	return wholeOrZero(localPlayer, Attr.PennantPrefix .. gameId)
end
function ClientState.best(gameId: string): number?
	return ClientState.whole(localPlayer:GetAttribute(Attr.BestPrefix .. gameId), 0, math.huge)
end

-- The player's guess (section Fair): its day and when it is revealed (server time).
function ClientState.guess(): GuessState
	return {
		day = wholeOrZero(localPlayer, Attr.GuessDay),
		revealAt = ClientState.pnum(Attr.GuessRevealAt),
	}
end

-- The ducklings (sections FairShared and Fair): the day, each duckling's spot (0 = none), and the
-- player's found and home masks and full days.
function ClientState.ducks(): DuckState
	local spots: { number } = {}
	for duckling = 1, Balance.Ducks.Count do
		table.insert(spots, wholeOrZero(ReplicatedStorage, Attr.DuckSpotPrefix .. duckling))
	end
	return {
		day = wholeOrZero(ReplicatedStorage, Attr.DuckDay),
		spots = spots,
		found = wholeOrZero(localPlayer, Attr.DucksFound),
		home = wholeOrZero(localPlayer, Attr.DucksHome),
		fullDays = wholeOrZero(localPlayer, Attr.DuckFullDays),
	}
end

-- The fair's clock: the season clock (FairDay is its UTC day).
function ClientState.fairNow(): number
	return ClientState.seasonNow()
end

-- Drop 5.1: a player's (default: this one's) Tractor Pull round as published; lane 0 with none.
function ClientState.pull(player: Player?): PullState
	local who = player or localPlayer
	local lane = ClientState.whole(who:GetAttribute(Attr.PullLane), 1, Balance.Pull.Lanes)
	local load = ClientState.whole(who:GetAttribute(Attr.PullLoad), 1, Balance.Pull.Pulls)
	return {
		lane = lane or 0,
		load = load or 0,
		ft = math.max(0, ClientState.num(who, Attr.PullFt)),
		startsAt = ClientState.num(who, Attr.PullStartsAt),
		stallUntil = ClientState.num(who, Attr.PullStallUntil),
		needle = math.clamp(ClientState.num(who, Attr.PullNeedle), 0, 1),
		needleAt = ClientState.num(who, Attr.PullNeedleAt),
	}
end

-- Drop 5.1: a player's (default: this one's) flight as published; spot 0 with none.
function ClientState.kite(player: Player?): KiteState
	local who = player or localPlayer
	local spot = ClientState.whole(who:GetAttribute(Attr.KiteSpot), 1, Balance.Kite.Flyers)
	local look = ClientState.whole(who:GetAttribute(Attr.KiteLook), 1, #Content.KiteLooks)
	return {
		spot = spot or 0,
		look = look or 1,
		ft = math.max(0, ClientState.num(who, Attr.KiteFt)),
		startsAt = ClientState.num(who, Attr.KiteStartsAt),
	}
end

-- Drop 5.1: the Content.KiteLooks indexes this player may fly, in order: the plain look (Index
-- column 1) always, and each other look once any crop's card in its column is found (Idx_ above 0),
-- FairRules.kiteLookOwned's rule, which the server applies to Fair_Start's option.
function ClientState.ownedLooks(): { number }
	local owned: { number } = {}
	local plain = Balance.Index.Columns[1]
	for index, look in Content.KiteLooks do
		local has = look.column == plain
		if not has then
			for _, crop in Content.Crops do
				if ClientState.idx(crop.id, look.column) > 0 then
					has = true
					break
				end
			end
		end
		if has then
			table.insert(owned, index)
		end
	end
	return owned
end

-- FolkRules.lineContext's third argument (rebase 185 B5): "fair" holds while the fair is open and
-- not paused, "game:<id>" for each enabled game then; closed, nothing holds.
function ClientState.fairLines(): FairLines
	local shared = ClientState.fairShared()
	local fair = shared.open and not shared.paused
	local games: { [string]: boolean } = {}
	if fair then
		for _, fairGame in Content.FairGames do
			if fairGame.enabled then
				games[fairGame.id] = true
			end
		end
	end
	return { fair = fair, games = games }
end

-- A weigh-off attribute changed: the whole batch is read on the next Heartbeat, once, and section
-- Contest flushes with it.
local function queueContest()
	if _contestQueued then
		return
	end
	_contestQueued = true
	RunService.Heartbeat:Once(function()
		_contestQueued = false
		_contest = ClientState.readContest()
		ClientState.markDirty(SECTION.Contest)
	end)
end

local function onAttribute(section: string?)
	if section == SECTION.Contest then
		queueContest()
	elseif section then
		ClientState.markDirty(section)
	end
end

-- Init ---------------------------------------------------------------------------------------

function ClientState.init()
	_sessionStart = os.clock()
	_lastActivity = _sessionStart
	_contest = ClientState.readContest()
	localPlayer.AttributeChanged:Connect(function(name: string)
		onAttribute(sectionOf(name, PLAYER_EXACT, PLAYER_PREFIXES))
	end)
	ReplicatedStorage.AttributeChanged:Connect(function(name: string)
		onAttribute(sectionOf(name, SHARED_EXACT, SHARED_PREFIXES))
	end)
	UserInputService.InputBegan:Connect(function()
		_lastActivity = os.clock()
	end)
end

return ClientState
