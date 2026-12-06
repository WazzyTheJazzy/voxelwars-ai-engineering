--!strict
-- PlayerSchema: the saved player-profile shape only (version, defaults, migrations). Requires nothing.
-- Whole numbers only: times are os.time(), weights are whole lbs, coins and counts are whole.
-- A slot whose crop is "" is empty. A shape change bumps SCHEMA_VERSION and adds a migration keyed by
-- the old version (Foreman schema-guard S2/S3); this file is foreman.json's dataSchemaFile.
-- v2 (architecture-v2-drop2 B7) adds the contest block: the weigh-off places kept, the weigh-offs
-- entered and the end time of the last weigh-off granted. MIGRATIONS[1] adds it to a v1 profile and
-- changes nothing else; PlayerData reconciles the result before it writes it.
-- v3 (architecture-v2-drop4, Player Data) adds the season block (one season's Prize Pumpkin: its
-- planting day, weight, tends, lantern face and Grand Weigh-Off result), the keepsakes set (kept
-- across seasons) and the title (build 2). MIGRATIONS[2] adds them to a v2 profile and changes
-- nothing else. SeasonService writes the season block and the keepsakes through PlayerData.update.
-- v4 (architecture-v2-drop5, Player Data; shipped first and alone as Drop 4.2, "the save update")
-- adds the fair block (the day's Fair Card, the player's last guess at Guess the Weight and the
-- day's ducklings), the pennants set and the bests map. MIGRATIONS[3] adds them to a v3 profile and
-- changes nothing else. Drop 5's FairCardService, GuessService and DucklingService write them
-- through PlayerData.update.

local SCHEMA_VERSION = 4

export type Slot = {
	crop: string, -- a Content.Crops id, or "" for an empty slot
	plantedAt: number, -- os.time() at planting (the mutation age counts from here)
	growthSec: number, -- growth credited so far
	accruedAt: number, -- os.time() up to which growthSec is credited
	waterReadyAt: number, -- os.time() when watering is allowed again (kept across replanting)
	instantGrows: number, -- Instant Grow tokens used on this planting
}

export type Records = {
	heaviestLbs: number,
	heaviestCrop: string,
	heaviestMutation: string, -- a Content.Mutations id, or ""
	harvests: number,
	coinsEarned: number, -- coins from sales
}

export type Daily = {
	lastDay: number, -- the UTC day (DayMath) of the last gift claim
	tile: number, -- the last gift tile claimed (0 = none yet)
}

export type Contest = {
	firsts: number, -- weigh-off places kept: 1st
	seconds: number, -- 2nd
	thirds: number, -- 3rd
	entered: number, -- granted weigh-offs entered (placers too)
	lastRound: number, -- os.time() end of the last weigh-off granted; 0 = never
}

export type Season = {
	id: number, -- the Content.Seasons id this block holds; 0 = none yet
	startDay: number, -- UTC day (DayMath) of the planting, the first tend; 0 = not planted
	lbs: number, -- the Prize Pumpkin's weight, whole lbs
	accruedDay: number, -- the last UTC day whose growth (a tend or the missed-day share) is counted
	tendDays: number, -- days with at least one tend
	lastTendDay: number, -- UTC day of the last tend; 0 = never
	tendsToday: number, -- tends on lastTendDay (1..Balance.Season.TendsPerDay)
	lastTendAt: number, -- os.time() of the last tend
	face: number, -- a Content.LanternFaces index; 0 = none
	finaleAt: number, -- the season row's finaleAt once its result is recorded; 0 = not yet
	finaleLbs: number, -- the weight recorded at that finale
}

export type FairCard = {
	day: number, -- the UTC day (season clock) this card is for; 0 = none yet
	holes: number, -- holes punched that day (0..Balance.FairCard.Holes)
	punched: number, -- bitmask of the games punched that day (bit g-1 = Content.FairGames[g])
	prizeDay: number, -- the UTC day whose full-card prize was paid; 0 = never
	introDay: number, -- the UTC day of the first punch (the card's introduction); 0 = not yet
}

export type FairGuess = {
	day: number, -- the UTC day of the last guess; 0 = never
	lbs: number, -- that guess, whole lbs
	trueLbs: number, -- the mystery pumpkin's weight it is judged against
	revealAt: number, -- os.time() of the weigh-off end it waits for; 0 = revealed
}

export type FairDucks = {
	day: number, -- the UTC day the masks are for; 0 = never
	found: number, -- bitmask of that day's ducklings found (bit i-1 = duckling i)
	home: number, -- bitmask of that day's ducklings home
	fullDays: number, -- days with all of that day's ducklings home; 0 = none yet
}

export type Fair = { card: FairCard, guess: FairGuess, ducks: FairDucks }

export type Profile = {
	SCHEMA_VERSION: number,
	coins: number,
	slotsBought: number,
	growTokens: number,
	tutorialStep: number,
	lastSeen: number,
	slots: { [string]: Slot }, -- fixed keys s1..s5
	seeds: { [string]: number }, -- cropId -> seeds held
	shopWindow: number, -- the restock window shopBought counts in
	shopBought: { [string]: number }, -- cropId -> seeds bought in shopWindow
	index: { [string]: number }, -- "cropId:column" -> heaviest lbs
	records: Records,
	daily: Daily,
	goldenDone: boolean, -- the guaranteed Golden harvest has happened
	rowsPaid: { [string]: boolean }, -- cropId -> true once its Index row reward is paid
	receipts: { [string]: number }, -- PurchaseId -> os.time(), the newest ReceiptLedgerSize kept
	contest: Contest, -- v2: the weigh-off (ContestService writes it, once per weigh-off)
	season: Season, -- v3: the Prize Pumpkin of one season (SeasonService writes it)
	keepsakes: { [string]: boolean }, -- v3: keepsake id ("fall2026_gold") -> true, never reset
	title: string, -- v3: the shown title, "" = none (build 2)
	fair: Fair, -- v4: the day's Fair Card, the last guess and the day's ducklings
	pennants: { [string]: boolean }, -- v4: set, pennant id ("<gameId>_<tier>") -> true
	bests: { [string]: number }, -- v4: whole map, gameId -> best mark in the game's unit
}

local function deepFreeze<T>(value: T): T
	if type(value) == "table" and not table.isfrozen(value :: any) then
		for _, child in value :: any do
			deepFreeze(child)
		end
		table.freeze(value :: any)
	end
	return value
end

local function emptySlot(): Slot
	return {
		crop = "",
		plantedAt = 0,
		growthSec = 0,
		accruedAt = 0,
		waterReadyAt = 0,
		instantGrows = 0,
	}
end

-- A fresh season block, all zeros: no season held, nothing planted.
local function emptySeason(): Season
	return {
		id = 0,
		startDay = 0,
		lbs = 0,
		accruedDay = 0,
		tendDays = 0,
		lastTendDay = 0,
		tendsToday = 0,
		lastTendAt = 0,
		face = 0,
		finaleAt = 0,
		finaleLbs = 0,
	}
end

-- A fresh fair block, all zeros: no card, no guess and no ducklings yet.
local function emptyFair(): Fair
	return {
		card = {
			day = 0,
			holes = 0,
			punched = 0,
			prizeDay = 0,
			introDay = 0,
		},
		guess = {
			day = 0,
			lbs = 0,
			trueLbs = 0,
			revealAt = 0,
		},
		ducks = {
			day = 0,
			found = 0,
			home = 0,
			fullDays = 0,
		},
	}
end

local DEFAULTS: Profile = {
	SCHEMA_VERSION = SCHEMA_VERSION,
	coins = 0,
	slotsBought = 0,
	growTokens = 0,
	tutorialStep = 0,
	lastSeen = 0,
	slots = {
		s1 = emptySlot(),
		s2 = emptySlot(),
		s3 = emptySlot(),
		s4 = emptySlot(),
		s5 = emptySlot(),
	},
	seeds = {},
	shopWindow = 0,
	shopBought = {},
	index = {},
	records = {
		heaviestLbs = 0,
		heaviestCrop = "",
		heaviestMutation = "",
		harvests = 0,
		coinsEarned = 0,
	},
	daily = {
		lastDay = 0,
		tile = 0,
	},
	goldenDone = false,
	rowsPaid = {},
	receipts = {},
	contest = {
		firsts = 0,
		seconds = 0,
		thirds = 0,
		entered = 0,
		lastRound = 0,
	},
	season = emptySeason(),
	keepsakes = {},
	title = "",
	fair = emptyFair(),
	pennants = {},
	bests = {},
}

-- MIGRATIONS[v] turns a v profile into a v + 1 profile. v1 is the first shipped shape.
local MIGRATIONS: { [number]: (any) -> any } = {
	-- v1 -> v2: adds the contest block and changes nothing else. A v1 profile never carries contest;
	-- a stray non-table contest is replaced. The block is a fresh table, never the frozen DEFAULTS.
	[1] = function(old: any): any
		if type(old.contest) ~= "table" then
			old.contest = { firsts = 0, seconds = 0, thirds = 0, entered = 0, lastRound = 0 }
		end
		old.SCHEMA_VERSION = 2
		return old
	end,
	-- v2 -> v3: adds the season block, the keepsakes set and the title, and changes nothing
	-- else. A v2 profile never carries them; a stray non-table season or keepsakes, or a
	-- non-string title, is replaced. Each new table is fresh, never the frozen DEFAULTS.
	[2] = function(old: any): any
		if type(old.season) ~= "table" then
			old.season = emptySeason()
		end
		if type(old.keepsakes) ~= "table" then
			old.keepsakes = {}
		end
		if type(old.title) ~= "string" then
			old.title = ""
		end
		old.SCHEMA_VERSION = 3
		return old
	end,
	-- v3 -> v4: adds the fair block, the pennants set and the bests map, and changes nothing else.
	-- A v3 profile never carries them; a stray non-table fair, pennants or bests is replaced. Each
	-- new table is fresh, never the frozen DEFAULTS.
	[3] = function(old: any): any
		if type(old.fair) ~= "table" then
			old.fair = emptyFair()
		end
		if type(old.pennants) ~= "table" then
			old.pennants = {}
		end
		if type(old.bests) ~= "table" then
			old.bests = {}
		end
		old.SCHEMA_VERSION = 4
		return old
	end,
}

return deepFreeze({
	SCHEMA_VERSION = SCHEMA_VERSION,
	DEFAULTS = DEFAULTS,
	MIGRATIONS = MIGRATIONS,
})
