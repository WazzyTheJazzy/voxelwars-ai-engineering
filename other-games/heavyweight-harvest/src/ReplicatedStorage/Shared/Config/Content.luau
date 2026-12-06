--!strict
-- Content: the rows of Giant Pumpkin (crops, mutations, ribbons, gift tiles, rarities, messages, the
-- server-written world text, NPC lines, client copy, particle looks) plus the attribute, tag and
-- tutorial-step names the server and the client share. Frozen. Array order is a contract: Crops order
-- is the seedIndex and stockIndex every remote carries and the crop index in Ui_Notify; Mutations order
-- is the weighted-pick order and the mutation index; Ribbons order is the ladder; Messages order is the
-- messageIndex. Append rows; never reorder or remove a shipped row.
--
-- Ui_Notify(messageIndex, a?, b?, c?, d?, displayName?) carries numbers only, plus a DisplayName in
-- shouts. The client fills the placeholders: {crop} = Crops[a].displayName, {a} = a, {b} = b and {c} = c
-- (whole numbers with thousands commas), {mutation} = Mutations[d].displayName, {product} =
-- Products.DevProducts[a].displayName (PurchaseThanks) or Products.Passes[a].displayName (PassActive),
-- {name} = displayName. Harvest and every shout share one layout: a crop index, b lbs, c coins (0 in a
-- shout), d mutation index (0 = none). RowComplete: a crop index, b coins. SlotUnlocked: a slot index.
-- GiftClaimed: a gift tile. RareRestock: a crop index.
-- Drop 1 rows (architecture-v2 B3). One harvest group goes out with no yield, in this order: WeighSlot
-- (a slot index), RibbonEarned per new rung, ascending (a rung ordinal, b rung lbs, c bonus coins),
-- PersonalBest (b lbs), FairRecord (a 1, b lbs), IndexNew (a crop index, d mutation index, 0 = plain),
-- FirstWeighIn (b lbs), RowComplete, then Harvest last. WelcomeBack at join: a slot index, b lbs gained.
-- Drop 2 rows (architecture-v2-drop2 B4), numbers only: ContestEntry (a rank, b entry lbs) goes in the
-- harvest group between RowComplete and Harvest when the harvest set or raised the player's entry;
-- ContestCeremony (a the closed round's end time, b player entrants) goes to every client at a
-- boundary with an entrant; then to each entrant ContestFirstEntry (none) on the profile's first
-- weigh-off and ContestResult (a place 1-3, 0 = thanks; b coins; c entry lbs; d entry crop index).
-- Drop 3 rows (architecture-v2-drop3 C3) are data only: the arch, Records Board and signpost words
-- (Text), PlateGrowerMark (Copy), CountryMover (Tags) and the countryside's attribute names.
-- Drop 4 rows (architecture-v2-drop4 Config): the four fall varieties are Crops rows with a season
-- key and sale windows; one Seasons row holds the Prize Pumpkin Season's dates, weekly races, fair
-- evenings and dressing windows; FairEvents, PrizeMedals and LanternFaces are new tables (their
-- order is the index the attributes and the profile carry). Every time is a Unix second (UTC) and
-- every window holds from <= t < to; SeasonCalendar reads them. Two Ui_Notify rows, numbers only:
-- PrizeTended (a tend-days, b lbs added, c total lbs, d tends today) to the tender after the update
-- commits, and SeasonResult (a medal tier, 0 = entry; b final lbs; c coins) at the Grand Weigh-Off
-- or the first join after it, once per season.
-- Drop 4.1 rows (architecture-v2-drop4-1 Config) are read by the client only: LoadingCards (the
-- loading programme's 13 rows, whose rules FairShowcase evaluates), FairFolk (the fair's people and
-- the growers' giants, B1 and B3, each grower's S4 lantern face its LanternFaces id), FolkRoutes
-- (their routes over the FolkMark Attachments, B2) and
-- FolkLineWhen (the context a folk line needs, B5); the folk lines in Lines; the programme's words,
-- the role badges, TrolleyAway and ButtonTalk in Copy; the client test hooks and the rig, template
-- and FolkMark attribute names in Attributes; and the FolkMark tag. A folk line is fixed and
-- carries no name or placeholder. The words (the 48 folk lines, their pools' order and the
-- programme's Copy) are the experience handoff's final ones (report 143, sections 6 and 7); the
-- route steps are the world-builder's proved chains (reports 141 and 145). Words and steps may
-- change; keys never do.
-- Drop 4.1.1 (buglist #89, experience handoff 179): four client test hook names in Attributes, the
-- top row's yield (RowYield, RowYieldSpeaker, RowYieldUnits, RowYieldRects).
-- Drop 4.1.3 (experience handoff 200 H10, H11): the arch's title is the game's name, Heavyweight
-- Harvest (Text.ArchTitle), and four client test hook names in Attributes (HelloDock, HelloFor,
-- TagAside, CatWatching).
-- Drop 4.1.4 "Marmalade's rounds" (experience report 206, art/board-cat/marks.json): his rounds
-- (CatRoutes, steps over the CatMark Attachments' MarkIds), his poses (CatPoses), his walk
-- (CatGait) and his look (CatLook), read by CatRules and StallCat; the CatMark tag; and nine client
-- test hook names in Attributes (CatState, CatAct, CatRoute, CatCycle, CatPet, CatTier, KeeperPet,
-- and Studio's DevCatOffset and DevCatForce). CatWatching moved to StallCat's clone.
-- Drop 5 "The fair's games" (architecture-v2-drop5 Config; rebase 185 B5, B6 and Config; report
-- 217 F1, F2 and P2; the Game Master's scope of 2026-10-24, the core games): FairGames, the five
-- games (order is the game index every attribute, Ui_Notify row and card carries: bit g - 1 of a
-- card's punched mask is FairGames[g], so append rows and never reorder one; the Tractor Pull
-- (S1) and Kite Hill (S2) are rows with enabled false until their follow-up); FairPrizes (the
-- full card's rotation), FairFeatured (the featured game's weekly turn), FairRacers (the
-- regatta's racers, whose names and shirts are their FairFolk rows'), GuessBands, DuckAreas and
-- CollisionGroups (buglist #64); Ui_Notify rows 31-37, numbers only (the cheer's row 38 comes
-- with S4); the games' sign and signpost words in Text, and the Prize board's title says it is
-- the players'; the host's two lines and the people's nine game lines, which FolkLineWhen gates
-- on "fair" and "game:<id>"; the card, bubble, panel, result and programme words and each
-- grower's routine (FairFolk's story) in Copy; eleven LoadingCards rows, shown only while the
-- fair's games are open; Data Flow's attribute names and six tags; and R2 and R7 in trip_fern and
-- trip_theo, which reach the trips' crossing where the world's piece A05 moved it (rebase 185
-- World Layout 1).
-- Drop 5's server step (report 229a): Text.SignMarkUnder and SignMarkWithin (the signs' pennant
-- marks, which FairCardService writes) and SignFeatured's words, the sign's badge (handoff 228b,
-- section 10); FairInputs, the round inputs Fair_Input carries by index (FairRoundService); and the
-- fairgames loading row from Sat 24 Oct (the release moved forward, Game Master decisions 80-81;
-- whileFairOpen still hides it until the fair's games open).
-- Drop 5's client step (report 231a; experience handoff 228b sections 2-4 and 10): the Copy rows the
-- build's UI shows that had no key yet: the round's goal lines, the big button's words, the result
-- card's place and punch lines, the punch card's titles, the card tiles' lines and the prize's
-- "+{prize}", the Ribbons tab's Open card, and step 3b's (the guess's how-to, the dock board, the
-- stake and a found duckling's count).
-- Drop 5's step 3b-2 (report 231c): Copy.GuessSent (the Guess button once sent), and the
-- regatta's reachStuds 60 (the Game Master's ruling on 231a #2: Again from every lane's exit).
-- Drop 5.1 (report 239 sections 2.1 and 4.7; report 240): Content requires Balance (Balance
-- requires nothing, and both loaders wait for both), so the Tractor Pull's and Kite Hill's rows
-- are enabled by Balance.Fair.Drop51Open, the release switch; the Pedal and Slider round inputs
-- (FairInputs 2 and 3); KiteLooks (the kite's five looks, picked from a list); KeepsakeIds (the
-- duckling keepsake's set entry, S6); the pull's and the kite's sign and signpost words in Text
-- and their buttons', panels' and the keepsake's words in Copy, with GoalPrizePlantLate (#91); the
-- attribute names TractorPullService, KiteService and DucklingService write, DevD51Dark and two
-- client hooks; GuessLbs, GuessTrueLbs and GuessBand dropped (no writer, 229c #6); the RideSpot
-- tag (S3). The cheer's (S4) rows came with its own hunk: Ui_Notify row 38 FairCheer and
-- Copy.ButtonCheer.
-- Drop 5.2 "the player's feel" (report 260 section 6.2; Game Master decision 94): the attribute
-- names its pieces share, in Attributes: FaceFit (the lantern faces built on the body's surface,
-- F1), DevD52Dark (Balance's Studio-only dark switch), GuessRoundEndsAt and GuessShownLbs (the
-- guess at every weigh-off, G1 and G2) and four client hooks (SitPhase, Gesture, RaceCam and
-- RaceCallout).

local Balance = require(script.Parent.Balance)

local function deepFreeze<T>(value: T): T
	if type(value) == "table" and not table.isfrozen(value :: any) then
		for _, child in value :: any do
			deepFreeze(child)
		end
		table.freeze(value :: any)
	end
	return value
end

export type Palette = { body: string, ribs: string }

-- A span of server time in Unix seconds: it holds t when from <= t < to (Drop 4). The end is "to"
-- because "until" is a reserved word in Luau.
export type TimeWindow = { from: number, to: number }

export type Crop = {
	id: string,
	displayName: string,
	family: string,
	rarity: number, -- 1 Common .. 5 Legendary (Rarities)
	seedPrice: number,
	shopChance: number,
	stockMin: number,
	stockMax: number,
	shopSeed: number,
	growthK: number, -- W = floor(K * sqrt(growth minutes))
	valuePerLb: number,
	modelKey: string,
	palette: Palette,
	availableFrom: number, -- os.time(); 0 = open
	availableUntil: number, -- os.time(); 0 = open
	always: boolean, -- stocked in every window
	moon: boolean, -- a rare overnight seed (the client shows 🌙)
	shoutOnMutation: boolean,
	season: string?, -- Drop 4: the Seasons key of a seasonal variety; nil all year round
	sales: { TimeWindow }?, -- Drop 4: on sale only in these windows; nil keeps availableFrom/Until
}

export type Mutation = {
	id: string, -- also its Index column (Balance.Index.Columns or FestivalColumn)
	displayName: string,
	multiplier: number,
	shareFestival: number, -- weight until Balance.Mutation.FestivalEndsAt
	shareAfter: number, -- weight from then on
	body: string?, -- nil keeps the crop colours
	ribs: string?,
	ribsNeon: boolean,
	faceNeon: boolean,
	faceHex: string?,
	particles: string, -- the ParticleStyles fallback key, used only when the fxKey template is missing
	lightHex: string?,
	festival: boolean,
	blend: number, -- PumpkinLook: the weight toward body and ribs (0 keeps the crop colours)
	fxKey: string, -- ReplicatedStorage.Assets.Fx.<fxKey>
	soundKey: string, -- Balance.Audio.<soundKey>
}

export type Ribbon = {
	id: string,
	displayName: string,
	lbs: number, -- the rung's weight; White (every weigh-in, not a rung) is 0
	rung: boolean,
	colorHex: string,
	portrait: string, -- a Portraits.Items key
}

-- One of the fair's growers (architecture-v2-drop2 A7): enters every weigh-off round with the same
-- weight and is never granted anything. Order is the GrowerIndex on its FairNpc and trolley.
export type FairGrower = {
	id: string,
	name: string, -- shown on the grower's tag and plates (never a player name)
	cropId: string, -- a Crops id
	lbs: number, -- whole, distinct per grower
}

-- A weigh-off rosette: places 1-3, and the entry ribbon (place 0).
export type ContestRibbon = {
	id: string,
	place: number,
	colorHex: string,
	portrait: string, -- a Portraits.Items key
}

export type GiftTile = { coins: number?, cropId: string?, seeds: number? }

export type Message = { id: string, text: string }

export type ParticleStyle = {
	colorHex: string,
	rate: number,
	lifetime: number,
	speed: number,
	sizeStuds: number,
	lightEmission: number,
	spreadDegrees: number,
}

-- A fair evening (architecture-v2-drop4 A3). While it runs, the weigh-in's share of its look is
-- multiplied by shareMultiplier (SeasonCalendar.lookMultiplier); the chance of any look stays the
-- same.
export type FairEvent = {
	id: string,
	displayName: string,
	lookId: string, -- the Mutations id it favours
	shareMultiplier: number,
	portrait: string, -- a Portraits.Items key
	tintHex: string, -- the client-local sky tint
	tintStrength: number, -- 0..1
	soundKey: string, -- Balance.Audio.<soundKey>
	lineKey: string, -- the host's line at the stage (Lines)
}

-- A Prize Pumpkin medal (architecture-v2-drop4 A2, A6), reached at lbs. PrizeMedals order is the
-- tier, 1 Bronze .. 4 Champion; PrizeMedalEntry is tier 0, below the first medal.
export type PrizeMedal = {
	id: string, -- also the keepsake's suffix: "<season key>_<id>"
	displayName: string,
	lbs: number,
	colorHex: string,
	portrait: string, -- a Portraits.Items key
}

-- A lantern face for a Prize Pumpkin in Halloween week (architecture-v2-drop4 A5, S1), picked from
-- the list; never free text. LanternFaces order is the face index the profile keeps.
export type LanternFace = {
	id: string,
	portrait: string, -- a Portraits.Items key
	templateName: string, -- ServerStorage.Templates.LanternFaces.<templateName>
}

-- A span of the fair evenings whose rotation replaces the default one for the hour slots that
-- start inside it.
export type EveningWindow = { from: number, to: number, rotation: { string } }

-- A season's fair evenings: hour slot s starts at openAt + s x everySeconds and its evening runs
-- from offsetSeconds to offsetSeconds + lengthSeconds into the slot, until the season's endsAt.
-- Slot s shows rotation[s mod #rotation + 1] (SeasonCalendar.fairEvent).
export type Evenings = {
	offsetSeconds: number,
	lengthSeconds: number,
	everySeconds: number,
	rotation: { string }, -- FairEvents ids
	windows: { EveningWindow },
}

-- A season (architecture-v2-drop4, The season calendar). A new season is a new row with a later
-- openAt; the code reads the current one by time (SeasonCalendar.seasonAt).
export type Season = {
	id: number, -- the profile's season.id
	key: string, -- the Crops season key, and the race stores' and keepsakes' prefix
	displayName: string,
	openAt: number, -- the Prize Pumpkin Field opens: planting and tends from here ...
	finaleAt: number, -- ... until the Grand Weigh-Off
	endsAt: number, -- the fair evenings stop
	weekSeconds: number,
	prizePalette: Palette,
	raceCrops: { string }, -- per week: a Crops id, or "*" and a word for every crop of the season
	evenings: Evenings,
	dressing: { [string]: TimeWindow }, -- a dressing id ("halloween") -> its window
}

-- Drop 4.1 (architecture-v2-drop4-1 A1): one row of the loading programme. FairShowcase.Rules[rule]
-- decides whether it shows at a time. name, when and lead are Copy keys (nameSoon and whenSoon
-- while it shows "soon", whenOne for a count of one). icon is a Config.Portraits key
-- ("Items.<key>", "Crops.<id>.<look>") or a token its rule fills ("@event", "@nextEvent",
-- "@raceCrop"); picture is a Portraits.Loading key. window and leadSeconds serve the rule "window"
-- (a Seasons dressing id), from and to the rule "dates" (from <= t < to). Drop 5: game is the
-- FairGames id of a featuredGame or dayGame row, and whileFairOpen shows a row only while the
-- fair's games are open (FairShowcase; ReplicatedStorage FairOpen).
export type LoadingCard = {
	id: string,
	rule: string,
	priority: number,
	prioritySoon: number?,
	icon: string,
	picture: string,
	name: string,
	when: string,
	lead: string,
	nameSoon: string?,
	whenSoon: string?,
	whenOne: string?,
	window: string?,
	leadSeconds: number?,
	from: number?,
	to: number?,
	game: string?,
	whileFairOpen: boolean?,
}

-- Drop 4.1 (B2): one step of a person's route, on a FolkMark (its MarkId). kind is "anchor" (the
-- first and the last step), "walk" (passed through), "pause" (seconds, at most
-- Balance.Folk.CorridorPauseSeconds), "linger" or "tend" (a share of the round's slack). act is
-- what the person does while it stands ("Watch", "Look", "Point", "Chat", "Tend"); pairMark is
-- where a follower stands meanwhile.
export type FolkStep = {
	mark: string,
	kind: string,
	seconds: number?,
	share: number?,
	act: string?,
	pairMark: string?,
}

-- Drop 4.1 (B2): a person's route, a loop from its anchor and back (FolkRules.compileRoute).
-- anchorArrive and anchorLeave are round seconds; nil keeps Balance.Contest.RoundSeconds -
-- Balance.Folk.GatherLeadSeconds and Balance.Folk.GatherHoldSeconds.
export type FolkRoute = {
	id: string,
	anchorArrive: number?,
	anchorLeave: number?,
	steps: { FolkStep },
}

-- Drop 4.1 (B1, B3): one of the fair's people, or a grower's giant only. Its rig is at most one of
-- growerIndex (1-3 adopts the Hub rig with that GrowerIndex, 0 = none), hubHome (adopts the
-- Fairgoer whose Home attribute it names) and template (an Assets.People model); with none of them
-- the row is a giant only. name is nil for an unnamed visitor, and a Hub grower's comes from
-- FairGrowers; role is its badge's Copy key (nil: no badge). route is a FolkRoutes id ("" = stays
-- home), away the route before the opening, rota (S1) the trip it walks on its rota rounds, follows
-- the person it trails (Balance.Folk.GroupGapStuds behind). bed is its Prize bed (0 = none),
-- planted plantDelaySeconds after the season opens and tended at tendHours (UTC hours), never on
-- restWeekdays (UTC, 0 = Sunday). lines are Lines keys, the greeting first.
export type FolkPerson = {
	id: string,
	name: string?,
	role: string?,
	growerIndex: number,
	hubHome: string?,
	template: string?,
	route: string,
	away: string?,
	rota: string?,
	follows: string?,
	bed: number,
	plantDelaySeconds: number,
	tendHours: { number },
	restWeekdays: { number },
	face: string?, -- S4: a LanternFaces id for its giant in Halloween week
	-- Drop 5 (report 217 F1): a Copy key, its giant's routine on its bed sign (GrowerBeds);
	-- required when bed > 0
	story: string?,
	shirtHex: string?, -- read by Drop 5's racers
	lines: { string },
	bestLine: string?, -- said at the player's personal best
	beatenLine: string?, -- said when the player beats it at the weigh-off
}

-- Drop 4.1.4 (report 206): a step of one of Marmalade's rounds: kind "walk" or "rub" (slower,
-- leaning on a post) to its mark, or "stop" (he stands) or "sit" there for seconds doing act
-- (CatAct: "Sniff", "Look", "Wash"). mark is a CatMark's MarkId.
export type CatStep = { kind: string, mark: string, act: string?, seconds: number? }

-- Drop 4.1.4: a round, from the hop down's CAT_LAND to the hop up's CAT_TAKEOFF; weight is its
-- share of the draw.
export type CatRoute = { id: string, weight: number, steps: { CatStep } }

-- Drop 4.1.4: a joint's turns, in degrees about each of axes ("x", "y" or "z"), in order.
export type CatTurn = { axes: string, degrees: { number } }

-- Drop 4.1.4: one of his poses: each joint's turns (a joint not listed stays at rest), how far his
-- pivot drops in studs, and a held pose's licks (licks nods of lickDegrees: the wash).
export type CatPose = {
	drop: number,
	joints: { [string]: CatTurn },
	licks: number?,
	lickDegrees: number?,
}

-- Drop 4.1.4: his walk's look: each leg's phase offset, the head's nod and the tail's lift and sway.
export type CatGait = {
	offsets: { [string]: number },
	neckNodDegrees: number,
	tailLiftDegrees: number,
	tailSwayDegrees: number,
}

-- Drop 5 (architecture-v2-drop5 Config): one of the fair's games. kind is "Guess", "Ducks" or
-- "Round" (a round starts with Fair_Start at the game's GameStart). A result's mark is in unit
-- ("band", "days", "ds" deciseconds, "loads" or "ft"): it clears the game (the day's punch) when it
-- is at least clearMark (better "higher"), or above 0 and at most clearMark ("lower"), and each of
-- the three marks is a pennant tier the same way. The kept best is in bestUnit ("lbsOff", "days",
-- "ds" or "ft"), the better one by bestBetter. reachStuds is the server's reach for the game's own
-- start (Fair_Start's GameStart, Fair_Guess's GuessAnchor), 0 for the ducks. A game that is not
-- enabled never starts, punches, features or speaks.
export type FairGame = {
	id: string,
	displayName: string,
	colorHex: string,
	portrait: string, -- a Portraits.Items key
	kind: string,
	better: string,
	clearMark: number,
	marks: { number },
	bestBetter: string,
	unit: string,
	bestUnit: string,
	reachStuds: number,
	enabled: boolean,
}

-- Drop 5 (A1, Economy): a full card's prize, kind "seed" (seeds of cropId), "coins" (coins) or
-- "race" (seeds of the week's race variety; outside the race weeks fallbackSeeds of
-- fallbackCropId).
export type FairPrize = {
	id: string,
	kind: string,
	cropId: string?,
	seeds: number?,
	coins: number?,
	fallbackCropId: string?,
	fallbackSeeds: number?,
}

-- Drop 5 (A9): the featured game's turn: before anchor the first enabled game of order, then
-- every everySeconds the next (FairGames ids; the disabled ones left out).
export type FeaturedRotation = { anchor: number, everySeconds: number, order: { string } }

-- Drop 5 (A4; rebase 185 A4): a regatta racer: a FairFolk id (the name and the shirt are its
-- row's), its published pace over the course in seconds, and its boat's Crops id.
export type FairRacer = { id: string, paceSeconds: number, cropId: string }

-- Drop 5 (A7): a Guess the Weight band: a guess within share of the true weight, in words.
export type GuessBand = { id: string, share: number, displayName: string }

-- Drop 5 (A8): where the ducklings hide (a DuckSpot's Area), with its picture (a Portraits.Items
-- key).
export type DuckArea = { id: string, portrait: string }

-- Drop 5 (Data Flow, Fair_Input): a round input a client sends, by its FairInputs index (append
-- only: the wire carries the index). maxValue is the largest whole value it takes (a stroke
-- carries 0).
export type FairInput = { id: string, maxValue: number }

-- Drop 5.1 (A6; report 239 section 4.7): one of the kite's looks, picked from a list (no
-- drawing). column is the Index column that unlocks it ("plain" is everyone's), portrait a
-- Portraits.Items key and sailHex the sail's colour. Fair_Start's option carries its index.
export type KiteLook = {
	id: string,
	displayName: string,
	column: string,
	portrait: string,
	sailHex: string,
}

local Crops: { Crop } = {
	{
		id = "patch",
		displayName = "Patch Pumpkin",
		family = "pumpkin",
		rarity = 1,
		seedPrice = 20,
		shopChance = 1,
		stockMin = 6,
		stockMax = 6,
		shopSeed = 101,
		growthK = 40,
		valuePerLb = 1,
		modelKey = "Pumpkin",
		palette = { body = "#f0841c", ribs = "#db7100" },
		availableFrom = 0,
		availableUntil = 0,
		always = true,
		moon = false,
		shoutOnMutation = false,
	},
	{
		id = "sugarpie",
		displayName = "Sugar Pie",
		family = "pumpkin",
		rarity = 1,
		seedPrice = 150,
		shopChance = 0.85,
		stockMin = 3,
		stockMax = 5,
		shopSeed = 211,
		growthK = 25,
		valuePerLb = 6,
		modelKey = "Pumpkin",
		palette = { body = "#e0661a", ribs = "#cb5300" },
		availableFrom = 0,
		availableUntil = 0,
		always = false,
		moon = false,
		shoutOnMutation = false,
	},
	{
		id = "lumina",
		displayName = "Lumina",
		family = "pumpkin",
		rarity = 2,
		seedPrice = 750,
		shopChance = 0.55,
		stockMin = 2,
		stockMax = 3,
		shopSeed = 307,
		growthK = 45,
		valuePerLb = 10,
		modelKey = "Pumpkin",
		palette = { body = "#efe6d2", ribs = "#dbd2bf" },
		availableFrom = 0,
		availableUntil = 0,
		always = false,
		moon = false,
		shoutOnMutation = false,
	},
	{
		id = "jarrahdale",
		displayName = "Jarrahdale",
		family = "pumpkin",
		rarity = 3,
		seedPrice = 3000,
		shopChance = 0.30,
		stockMin = 1,
		stockMax = 2,
		shopSeed = 401,
		growthK = 55,
		valuePerLb = 20,
		modelKey = "Pumpkin",
		palette = { body = "#7f98a8", ribs = "#6d8695" },
		availableFrom = 0,
		availableUntil = 0,
		always = false,
		moon = true,
		shoutOnMutation = false,
	},
	{
		id = "cinderella",
		displayName = "Cinderella",
		family = "pumpkin",
		rarity = 3,
		seedPrice = 10000,
		shopChance = 0.15,
		stockMin = 1,
		stockMax = 2,
		shopSeed = 503,
		growthK = 60,
		valuePerLb = 35,
		modelKey = "Pumpkin",
		palette = { body = "#d8452b", ribs = "#c32f14" },
		availableFrom = 0,
		availableUntil = 0,
		always = false,
		moon = true,
		shoutOnMutation = true,
	},
	{
		id = "peanut",
		displayName = "Peanut Pumpkin",
		family = "pumpkin",
		rarity = 4,
		seedPrice = 30000,
		shopChance = 0.07,
		stockMin = 1,
		stockMax = 1,
		shopSeed = 601,
		growthK = 75,
		valuePerLb = 50,
		modelKey = "Pumpkin",
		palette = { body = "#f2b58f", ribs = "#dea27d" },
		availableFrom = 0,
		availableUntil = 0,
		always = false,
		moon = true,
		shoutOnMutation = true,
	},
	{
		id = "atlantic",
		displayName = "Atlantic Giant",
		family = "pumpkin",
		rarity = 5,
		seedPrice = 80000,
		shopChance = 0.03,
		stockMin = 1,
		stockMax = 1,
		shopSeed = 709,
		growthK = 120,
		valuePerLb = 60,
		modelKey = "Pumpkin",
		palette = { body = "#f3b562", ribs = "#dfa24e" },
		availableFrom = 0,
		availableUntil = 0,
		always = false,
		moon = true,
		shoutOnMutation = true,
	},
	-- Drop 4: the Prize Pumpkin Season's fall varieties, one on sale each week and all four in the
	-- encore week. Each is a sidegrade below Jarrahdale (K x v 456, 750, 1,040, 1,276), released at
	-- its first window (availableFrom); held seeds plant forever after that.
	{
		id = "porcelain",
		displayName = "Porcelain Doll",
		family = "pumpkin",
		rarity = 2,
		seedPrice = 500,
		shopChance = 1,
		stockMin = 2,
		stockMax = 3,
		shopSeed = 811,
		growthK = 38,
		valuePerLb = 12,
		modelKey = "Pumpkin",
		palette = { body = "#e8a3b4", ribs = "#d48b9e" },
		availableFrom = 1792771200, -- Fri 23 Oct 2026 16:00 UTC
		availableUntil = 0,
		always = true,
		moon = false,
		shoutOnMutation = false,
		season = "fall2026",
		sales = {
			{ from = 1792771200, to = 1793376000 }, -- week 1, Fri 23 Oct 16:00 to Fri 30 Oct 16:00
			{ from = 1795190400, to = 1795888800 }, -- encore, Fri 20 Nov 16:00 to Sat 28 Nov 18:00
		},
	},
	{
		id = "blackfutsu",
		displayName = "Black Futsu",
		family = "pumpkin",
		rarity = 2,
		seedPrice = 1500,
		shopChance = 1,
		stockMin = 2,
		stockMax = 3,
		shopSeed = 821,
		growthK = 50,
		valuePerLb = 15,
		modelKey = "Pumpkin",
		palette = { body = "#4b4b46", ribs = "#3a3a36" },
		availableFrom = 1793376000, -- Fri 30 Oct 2026 16:00 UTC
		availableUntil = 0,
		always = true,
		moon = true,
		shoutOnMutation = false,
		season = "fall2026",
		sales = {
			{ from = 1793376000, to = 1793980800 }, -- week 2, Fri 30 Oct 16:00 to Fri 6 Nov 16:00
			{ from = 1795190400, to = 1795888800 }, -- the encore
		},
	},
	{
		id = "fairytale",
		displayName = "Fairytale",
		family = "pumpkin",
		rarity = 3,
		seedPrice = 2500,
		shopChance = 1,
		stockMin = 2,
		stockMax = 3,
		shopSeed = 831,
		growthK = 52,
		valuePerLb = 20,
		modelKey = "Pumpkin",
		palette = { body = "#b9773c", ribs = "#a1652d" },
		availableFrom = 1793980800, -- Fri 6 Nov 2026 16:00 UTC
		availableUntil = 0,
		always = true,
		moon = false,
		shoutOnMutation = false,
		season = "fall2026",
		sales = {
			{ from = 1793980800, to = 1794585600 }, -- week 3, Fri 6 Nov 16:00 to Fri 13 Nov 16:00
			{ from = 1795190400, to = 1795888800 }, -- the encore
		},
	},
	{
		id = "kabocha",
		displayName = "Kabocha",
		family = "pumpkin",
		rarity = 3,
		seedPrice = 4000,
		shopChance = 1,
		stockMin = 2,
		stockMax = 3,
		shopSeed = 841,
		growthK = 58,
		valuePerLb = 22,
		modelKey = "Pumpkin",
		palette = { body = "#3f7a3a", ribs = "#326a2e" },
		availableFrom = 1794585600, -- Fri 13 Nov 2026 16:00 UTC
		availableUntil = 0,
		always = true,
		moon = true,
		shoutOnMutation = false,
		season = "fall2026",
		sales = {
			{ from = 1794585600, to = 1795190400 }, -- week 4, Fri 13 Nov 16:00 to Fri 20 Nov 16:00
			{ from = 1795190400, to = 1795888800 }, -- the encore
		},
	},
}

-- Shares and multipliers are v1's. blend, fxKey and soundKey are Drop 1 (architecture-v2 B5): a blend
-- mutation mixes the crop colours toward body and ribs by blend (the crop shows through); Jack-o'-Lantern
-- (blend 0, no body or ribs) keeps the crop colours with the Neon face.
local Mutations: { Mutation } = {
	{
		id = "frosted",
		displayName = "Frosted",
		multiplier = 2,
		shareFestival = 40,
		shareAfter = 50,
		body = "#bfe6f5",
		ribs = "#acd2e1",
		ribsNeon = false,
		faceNeon = false,
		particles = "Frost",
		festival = false,
		blend = 0.55,
		fxKey = "FrostFlecks",
		soundKey = "Frost",
	},
	{
		id = "golden",
		displayName = "Golden",
		multiplier = 3,
		shareFestival = 25,
		shareAfter = 30,
		body = "#f2c230",
		ribs = "#deaf00",
		ribsNeon = false,
		faceNeon = false,
		particles = "Sparkle",
		festival = false,
		blend = 0.6,
		fxKey = "GoldSparkle",
		soundKey = "Sparkle",
	},
	{
		id = "moonlit",
		displayName = "Moonlit",
		multiplier = 5,
		shareFestival = 15,
		shareAfter = 20,
		body = "#b9a3e3",
		ribs = "#a690cf",
		ribsNeon = true,
		faceNeon = false,
		particles = "Moon",
		lightHex = "#c9b6f2",
		festival = false,
		blend = 0.5,
		fxKey = "MoonMotes",
		soundKey = "Moon",
	},
	{
		id = "jack",
		displayName = "Jack-o'-Lantern",
		multiplier = 4,
		shareFestival = 20,
		shareAfter = 0,
		ribsNeon = false,
		faceNeon = true,
		faceHex = "#ffd35c",
		particles = "Glow",
		lightHex = "#ffb347",
		festival = true,
		blend = 0,
		fxKey = "JackGlow",
		soundKey = "Jack",
	},
}

-- The personal-best ribbon ladder (architecture-v2 A5), in ladder order. White is every weigh-in below
-- the first rung and is not a rung; each rung pays its lbs x Balance.Ribbons.CoinsPerRungLb once, and
-- the last rung (Gold) repeats every Balance.Ribbons.GoldRepeatLbs (RibbonLadder holds the maths).
local Ribbons: { Ribbon } = {
	{
		id = "white",
		displayName = "White",
		lbs = 0,
		rung = false,
		colorHex = "#e6dfd2",
		portrait = "Rosette_White",
	},
	{
		id = "green",
		displayName = "Green",
		lbs = 100,
		rung = true,
		colorHex = "#4fa84a",
		portrait = "Rosette_Green",
	},
	{
		id = "red",
		displayName = "Red",
		lbs = 250,
		rung = true,
		colorHex = "#d0453a",
		portrait = "Rosette_Red",
	},
	{
		id = "blue",
		displayName = "Blue",
		lbs = 500,
		rung = true,
		colorHex = "#3d7bd9",
		portrait = "Rosette_Blue",
	},
	{
		id = "purple",
		displayName = "Purple",
		lbs = 1000,
		rung = true,
		colorHex = "#8a5cc8",
		portrait = "Rosette_Purple",
	},
	{
		id = "gold",
		displayName = "Gold",
		lbs = 2000,
		rung = true,
		colorHex = "#f2c230",
		portrait = "Rosette_Gold",
	},
}

-- The fair's growers (architecture-v2-drop2 A7, B12) in GrowerIndex order; a visitor is a new row.
-- Names of 9 characters or fewer fit beside the sun hat on a podium plate.
local FairGrowers: { FairGrower } = {
	{ id = "fern", name = "Fern", cropId = "sugarpie", lbs = 120 },
	{ id = "theo", name = "Theo", cropId = "cinderella", lbs = 350 },
	{ id = "mabel", name = "Mabel", cropId = "jarrahdale", lbs = 900 },
}

-- The weigh-off rosettes in place colours and the entry ribbon (architecture-v2-drop2 B12).
local ContestRibbons: { ContestRibbon } = {
	{ id = "first", place = 1, colorHex = "#ef7d22", portrait = "Contest_1st" },
	{ id = "second", place = 2, colorHex = "#2aa89c", portrait = "Contest_2nd" },
	{ id = "third", place = 3, colorHex = "#e3699b", portrait = "Contest_3rd" },
	{ id = "entry", place = 0, colorHex = "#e8cf8a", portrait = "Contest_Entry" },
}

-- The seasons (architecture-v2-drop4, The season calendar), in time order and never overlapping.
-- Every week, evening, sale and the finale of a shipped season needs no publish.
local Seasons: { Season } = {
	{
		id = 1,
		key = "fall2026",
		displayName = "Prize Pumpkin Season",
		openAt = 1792771200, -- Fri 23 Oct 2026 16:00 UTC
		finaleAt = 1795888800, -- Sat 28 Nov 18:00 UTC, the Grand Weigh-Off
		endsAt = 1795996800, -- Mon 30 Nov 00:00 UTC
		weekSeconds = 604800,
		prizePalette = { body = "#f5a43a", ribs = "#e08b25" },
		raceCrops = { "porcelain", "blackfutsu", "fairytale", "kabocha", "*fall" },
		evenings = {
			offsetSeconds = 450, -- :07:30, clear of the cart's arrival and the weigh-off call
			lengthSeconds = 1200, -- to :27:30
			everySeconds = 3600,
			rotation = { "goldenhour", "firstfrost", "harvestmoon" },
			windows = {
				{
					from = 1792972800, -- Halloween week, Mon 26 Oct 00:00 UTC ...
					to = 1793577600, -- ... to Mon 2 Nov 00:00 UTC (Mutation.FestivalEndsAt)
					rotation = {
						"lanternnight",
						"goldenhour",
						"lanternnight",
						"firstfrost",
						"lanternnight",
						"harvestmoon",
					},
				},
			},
		},
		dressing = {
			halloween = { from = 1792972800, to = 1793577600 },
		},
	},
}

-- The fair evenings (architecture-v2-drop4 A3). Order is the FairEvent index (0 = none).
local FairEvents: { FairEvent } = {
	{
		id = "goldenhour",
		displayName = "Golden Hour",
		lookId = "golden",
		shareMultiplier = 3,
		portrait = "Event_GoldenHour",
		tintHex = "#ffd27a",
		tintStrength = 0.18,
		soundKey = "Sparkle",
		lineKey = "HostGoldenHour",
	},
	{
		id = "firstfrost",
		displayName = "First Frost",
		lookId = "frosted",
		shareMultiplier = 3,
		portrait = "Event_FirstFrost",
		tintHex = "#bfe6f5",
		tintStrength = 0.15,
		soundKey = "Frost",
		lineKey = "HostFirstFrost",
	},
	{
		id = "harvestmoon",
		displayName = "Harvest Moon",
		lookId = "moonlit",
		shareMultiplier = 3,
		portrait = "Event_HarvestMoon",
		tintHex = "#c9b6f2",
		tintStrength = 0.15,
		soundKey = "Moon",
		lineKey = "HostHarvestMoon",
	},
	{
		id = "lanternnight",
		displayName = "Lantern Night",
		lookId = "jack",
		shareMultiplier = 3,
		portrait = "Event_LanternNight",
		tintHex = "#ffb347",
		tintStrength = 0.2,
		soundKey = "Jack",
		lineKey = "HostLanternNight",
	},
}

-- The Prize Pumpkin medals in tier order (architecture-v2-drop4 A2): round discs with a pumpkin
-- stamp, never ribbons or rosettes.
local PrizeMedals: { PrizeMedal } = {
	{
		id = "bronze",
		displayName = "Bronze",
		lbs = 2500,
		colorHex = "#c8873a",
		portrait = "Medal_Bronze",
	},
	{
		id = "silver",
		displayName = "Silver",
		lbs = 7500,
		colorHex = "#c9d1d9",
		portrait = "Medal_Silver",
	},
	{
		id = "gold",
		displayName = "Gold",
		lbs = 15000,
		colorHex = "#f2c230",
		portrait = "Medal_Gold",
	},
	{
		id = "champion",
		displayName = "Champion",
		lbs = 30000,
		colorHex = "#b23a48",
		portrait = "Medal_Champion",
	},
}

-- Tier 0: a planted Prize Pumpkin below Bronze at the Grand Weigh-Off (keepsake "<key>_entry").
local PrizeMedalEntry: PrizeMedal = {
	id = "entry",
	displayName = "Entry",
	lbs = 0,
	colorHex = "#e8cf8a",
	portrait = "Medal_Entry",
}

-- The lantern faces (architecture-v2-drop4 A5, S1): friendly only, no teeth, nothing scary. Order
-- is the face index (0 = none).
local LanternFaces: { LanternFace } = {
	{ id = "smile", portrait = "Face_smile", templateName = "Face_smile" },
	{ id = "wink", portrait = "Face_wink", templateName = "Face_wink" },
	{ id = "stars", portrait = "Face_stars", templateName = "Face_stars" },
	{ id = "kitty", portrait = "Face_kitty", templateName = "Face_kitty" },
	{ id = "wow", portrait = "Face_wow", templateName = "Face_wow" },
	{ id = "sleepy", portrait = "Face_sleepy", templateName = "Face_sleepy" },
}

-- One tile per UTC day played; the calendar loops after the last tile and never resets on a missed day.
local GiftTiles: { GiftTile } = {
	{ coins = 150 },
	{ cropId = "lumina", seeds = 2 },
	{ coins = 2500 },
	{ cropId = "jarrahdale", seeds = 2 },
	{ coins = 10000 },
	{ cropId = "peanut", seeds = 1 },
	{ cropId = "atlantic", seeds = 1 },
}

local Rarities: { string } = { "Common", "Uncommon", "Rare", "Epic", "Legendary" }

-- The rarity band colour of a crop card, by rarity (1 Common .. 5 Legendary).
local RarityColors: { string } = { "#c9a46a", "#4fa84a", "#3d7bd9", "#8a5cc8", "#f2c230" }

-- The Treats tab order (Products keys).
local TreatsOrder: { string } =
	{ "Growth2x", "ExtraSlot", "BrassCan", "InstantGrow", "CoinsS", "CoinsM", "CoinsL" }

-- The fair's people and the cart pony, shown on their own name tags.
local Names = {
	Host = "Hattie Marrow",
	Keeper = "Pip Furrow",
	Pony = "Turnip",
}

-- Positive copy only; every glyph is Emoji 12 or older and the coin is 🟡.
local Messages: { Message } = {
	{ id = "NotSaved", text = "Saving is paused this visit; your patch is still here 🌱" },
	{ id = "Restock", text = "Fresh seeds at the stall 🌱" },
	{ id = "RareRestock", text = "{crop} seeds just came in on the cart!" },
	{ id = "Harvest", text = "{b} lbs!" },
	{ id = "FreeSeed", text = "A free Patch seed for you 🌱" },
	{ id = "GiftClaimed", text = "Day {a} gift collected 🎁" },
	{ id = "RowComplete", text = "{crop} row complete! +{b} coins" },
	{ id = "SlotUnlocked", text = "New plot open!" },
	{ id = "PurchaseThanks", text = "Thank you! {product} added ✨" },
	{ id = "PassActive", text = "{product} is active ✨" },
	{ id = "TutorialDone", text = "Pumpkins keep growing while you're away 🌙" },
	{ id = "ComeBack", text = "Plant a 🌙 seed before you go" },
	{ id = "ShoutRecord", text = "{name} set a fair record: {b} lbs!" },
	{ id = "ShoutMoonlit", text = "{name} grew a Moonlit {crop}!" },
	{ id = "ShoutMutation", text = "{name} grew a {mutation} {crop}!" },
	{ id = "ShoutHeavy", text = "{name} weighed a {b} lb {crop}!" },
	{ id = "PatchWaiting", text = "The fair is full right now 🎪 Your patch opens soon" },
	{ id = "WeighSlot", text = "" },
	{ id = "RibbonEarned", text = "{b} lbs · +{c} coins" },
	{ id = "PersonalBest", text = "Personal best!" },
	{ id = "FairRecord", text = "A fair record!" },
	{ id = "IndexNew", text = "New in your Index" },
	{ id = "FirstWeighIn", text = "You're in the weigh-off! Top 3 win rosettes every 10 minutes!" },
	{ id = "WelcomeBack", text = "+{b} lbs while you were away" },
	{ id = "ContestEntry", text = "" },
	{ id = "ContestCeremony", text = "" },
	{ id = "ContestFirstEntry", text = "" },
	{ id = "ContestResult", text = "" },
	{ id = "PrizeTended", text = "" },
	{ id = "SeasonResult", text = "" },
	-- Drop 5 (architecture-v2-drop5 Data Flow), numbers only: FairPunch (a game index, b holes
	-- after, c holes added, d 1 when the card is full), FairPrize (a FairPrizes index, b coins, c
	-- crop index, d seeds), FairPennant (a game index, b tier, c coins), FairResult (a game index,
	-- b the round's mark, c 1 for a personal best, d the regatta place), GuessReveal (a guess lbs,
	-- b true lbs, c band, d 1 when it punched today's card), DuckFound (a duckling, b found today)
	-- and DucksHome (a home today, b 1 for a duck parade).
	{ id = "FairPunch", text = "" },
	{ id = "FairPrize", text = "" },
	{ id = "FairPennant", text = "" },
	{ id = "FairResult", text = "" },
	{ id = "GuessReveal", text = "" },
	{ id = "DuckFound", text = "" },
	{ id = "DucksHome", text = "" },
	-- Drop 5.1 (S4, report 239 section 4.5), numbers only, to every client: FairCheer (a the
	-- cheerer's UserId, b the regatta's game index). No words and no name.
	{ id = "FairCheer", text = "" },
}

-- World text the server writes (string.format patterns; a DisplayName is only ever an argument).
-- DisplayIdleHolder is the idle scale display's middle line: the record holder and the kind.
-- PodiumTitle is the podium's static board, DisplayWeighOff the scale display during a weigh-off, and
-- RailCount a rosette's count on the gate rail.
local Text = {
	OwnerSign = "%s's Patch",
	OwnerSignEmpty = "Waiting for a grower",
	OwnerSignEmptySub = "the next player to join gets it",
	BoardTitle = "Fair Records",
	BoardRow = "%d. %s: %s lbs %s",
	BoardEmptyRow = "Your giant could be here 🎃",
	WeightLbs = "%s lbs",
	PlotSignTitle = "New plot",
	PlotSignPrice = "%s coins",
	PassSlotSign = "%s",
	TagRipe = "Ripe",
	StallSign = "Seed Stall",
	DisplayIdleTitle = "Players' record", -- #32: the players' records, apart from the weigh-off
	DisplayIdleHolder = "%s · %s",
	DisplayIdleEmpty = "Your giant could be here 🎃",
	PodiumTitle = "The Weigh-Off",
	DisplayWeighOff = "The Weigh-Off!",
	RailCount = "×%s",
	-- Drop 3 (architecture-v2-drop3 C3): the fair arch's title, the Records Board's sub-line and
	-- the signpost's four words; StageService writes each by its exact path.
	ArchTitle = "Heavyweight Harvest", -- Drop 4.1.3 (H10): the game's name since 2026-10-21
	BoardSubtitle = "Players' best",
	SignpostStall = "Seeds",
	SignpostStage = "Weigh-Off",
	SignpostPatches = "Patches",
	SignpostRecords = "Records",
	-- Drop 4 (architecture-v2-drop4 Config): the Prize Pumpkin Field's arch, bed signs and race
	-- boards (SeasonService and StandingsService). A field board row is RaceBoardRow (rank, lbs,
	-- DisplayName: a long name is cut, never the weight; Game Master decision 16), and a bed sign's
	-- days line names the medal once one is reached (PrizeBedDaysMedal, PrizeBedDayMedal).
	FieldTitle = "Prize Pumpkin Field",
	PrizeBedOwner = "%s's Prize Pumpkin",
	PrizeBedFree = "Prize bed",
	PrizeBedPlant = "Plant it here",
	PrizeBedDays = "Tended %s days",
	PrizeBedDay = "Tended 1 day", -- PrizeBedDays when the count is 1 (like GiftSeed)
	PrizeBedFinal = "Final weight: %s lbs",
	PrizeRaceTitle = "Players' top Prize Pumpkins", -- Drop 5 (report 217 F2): no grower is on it
	WeekRaceTitle = "This week's heaviest %s",
	WeekRaceAny = "This week's heaviest fall pumpkin",
	RaceEmpty = "Your pumpkin could be here",
	RaceBoardRow = "%d. %s lbs · %s",
	PrizeRaceNote = "Boosts and passes never count here", -- the PrizeRaceBoard's Sub (decision 19)
	PrizeBedDaysMedal = "Tended %s days · %s", -- the tend-days, then the medal's displayName
	PrizeBedDayMedal = "Tended 1 day · %s", -- PrizeBedDaysMedal when the count is 1
	-- Drop 5 (architecture-v2-drop5 Text; report 217 P2; handoff 228b section 10): the games' signs
	-- and two new signpost boards (FairCardService). TodayBest takes a DisplayName and a mark
	-- (FairRules.markText), MarkSeconds a time in seconds, MarkLbsOff whole lbs, NestCount the
	-- ducklings home and Balance.Ducks.Count, SignMarkUnder a MarkSeconds time (a regatta pennant's
	-- mark) and SignMarkWithin a whole percent (a guess pennant's band, so its percent sign is
	-- doubled); every other row is written as it stands, never through string.format
	-- (SignClear_guess's "20%" is literal). SignClear_<id> is each game's clear, by FairGames id,
	-- and SignFeatured the featured game's badge on its sign. SignRacers prints Content.FairRacers'
	-- paces (FairRules.configProblems checks they agree).
	TodayBest = "Today's best here: %s · %s",
	TodayBestNone = "Be the first today!",
	SignClear_guess = "Within 20% for a punch",
	SignClear_ducks = "Bring all five home for a punch",
	SignClear_regatta = "Finish for a punch",
	SignFeatured = "×2",
	SignPaused = "After the Grand Weigh-Off",
	SignMarkUnder = "under %s",
	SignMarkWithin = "within %s%%",
	MarkSeconds = "%s s",
	MarkLbsOff = "%s lbs off",
	SignRacers = "Mabel 39 s · Theo 43.5 s · Rosie 46 s · Fern 49 s · Bert 53 s",
	NestCount = "%s of %s home today",
	SignpostRegatta = "Mill Pond",
	SignpostKite = "Kite Hill", -- the windmill's lookout, which stays a place without its game
	-- Drop 5.1 (report 239 section 4.7): the pull's and the kite's signs and the pull's signpost
	-- board (written only while the pull is enabled). MarkFeet takes whole feet (FairRules.markText
	-- for both games' bests, and the kite's pennant marks); SignMarkLoads takes a count of pumpkins
	-- (the pull's pennant marks), and SignMarkLoad is the words for one, written as it stands.
	SignClear_pull = "A full pull for a punch",
	SignClear_kite = "100 ft for a punch",
	SignpostPull = "Tractor Pull",
	MarkFeet = "%s ft",
	SignMarkLoad = "1 pumpkin",
	SignMarkLoads = "%s pumpkins",
}

-- NPC bubble lines (the client shows them with TextChatService:DisplayBubble). {ribbon} is a Ribbons
-- displayName; {name1} {name2} {name3} are the weigh-off's top three (players' DisplayNames, resolved
-- by the client from the Player, or growers' names).
local Lines: { [string]: string } = {
	HostWelcome = "Welcome to the fair! This patch is yours.",
	HostWelcomeBack = "Welcome back! Look how they've grown.",
	HostRibbon = "A {ribbon} ribbon! Well grown!",
	HostBest = "Your best one yet!",
	HostComeBack = "They keep growing while you're away. See you tomorrow!",
	KeeperHello = "Fresh seeds, straight off the cart!",
	KeeperCart = "Cart's here! Fresh seeds!",
	KeeperThanks = "Happy growing!",
	HostCall = "Weigh-off soon! Weigh your best, or grow it for the next one.",
	HostWinners = "1st {name1}! 2nd {name2}! 3rd {name3}! Well grown, everyone!",
	-- Drop 4: the season's lines ({crop} is a Crops displayName).
	HostSeasonOpen = "The Prize Pumpkin Field is open! Grow one for the Grand Weigh-Off.",
	HostSeasonIntro = "It's Prize Pumpkin season! Plant a free one at the Prize Pumpkin Field.",
	HostGoldenHour = "Golden Hour! More Golden pumpkins for a while.",
	HostFirstFrost = "First Frost! More Frosted pumpkins for a while.",
	HostHarvestMoon = "The Harvest Moon is up! More Moonlit pumpkins for a while.",
	HostLanternNight = "Lantern Night! More Jack-o'-Lanterns for a while.",
	KeeperNewVariety = "New this week: {crop}!",
	-- Drop 4.1 (architecture-v2-drop4-1 B5): the fair's people's fixed lines, shown on the FolkSay
	-- card and never in chat. Each is Balance.FolkTalk.LineMaxChars or fewer characters with no
	-- name and no placeholder; FolkLineWhen gates some by context.
	RosieHello = "Morning! My giant's drinking well today.",
	RosieTip1 = "Tend it once a day. It grows more every day!",
	RosieTip2 = "Missed a day? It still grows a little.",
	RosieTip3 = "Up to four tends a day, three hours apart!",
	RosieTip4 = "We growers aren't on the boards. They're yours!",
	RosieTip5 = "Pick a lantern face for your giant this week!",
	RosieWait = "The field opens soon. I can't wait!",
	RosieBest = "Ooh, that's your best one yet!",
	BertHello = "Ah, hello. Lovely weather for pumpkins.",
	BertTip1 = "I tend mine once a day. Slow and steady.",
	BertTip2 = "I rest on Sundays. It still grows a little!",
	BertTip3 = "The weigh-off's every ten minutes. Good fun!",
	BertTip4 = "Every grower gets a medal at the Grand Weigh-Off.",
	BertTip5 = "Have a look at the race boards on the field path.",
	BertWait = "Field's not open yet. Soon, though.",
	BertBest = "Now that's a fine pumpkin.",
	MabelHello = "Forty autumns growing giants. Still a thrill!",
	MabelTip1 = "My Jarrahdale's 900 lbs. Think you can beat it?",
	MabelTip2 = "Four tends a day. That's my secret.",
	MabelTip3 = "Big pumpkins need patience. And water.",
	MabelTip4 = "Each new ribbon brings bonus coins, dear.",
	MabelBest = "Now that's a pumpkin!",
	MabelBeaten = "Well grown! You beat my Jarrahdale.",
	TheoHello = "Did you see the scale? I measure everything!",
	TheoTip1 = "Every watering adds pounds. I keep a chart!",
	TheoTip2 = "Golden Hour means more Golden pumpkins!",
	TheoTip3 = "My Cinderella's 350 lbs. Beat me fair and square!",
	TheoTip4 = "Heavier pumpkins sell for more coins!",
	TheoBest = "A personal best! I saw it on the scale!",
	TheoBeaten = "Whoa, you beat my Cinderella! Well grown!",
	FernHello = "Shh, my pumpkins are napping. Hello!",
	FernTip1 = "I sing to my Sugar Pies every morning.",
	FernTip2 = "Moon seeds grow while you're away!",
	FernTip3 = "Small pumpkins are sweet. Big ones win, though!",
	FernTip4 = "My Sugar Pie is 120 lbs. Isn't she lovely?",
	FernBest = "Lovely! What a beauty.",
	FernBeaten = "Oh, well done! You beat my Sugar Pie.",
	FamilyHello1 = "Lovely day for the fair!",
	FamilyHello2 = "Have you seen the giants on the stage?",
	FamilyHello3 = "Those Prize Pumpkins are huge this year!",
	FamilyHello4 = "We come for the weigh-off every time.",
	FamilyGolden = "What a golden evening!",
	FamilyLantern = "Look at all the lantern faces!",
	FamilyGather = "Here comes the weigh-off!",
	KidHello = "Pumpkins! Pumpkins everywhere!",
	BoardHello = "I check the Records Board every day.",
	BoardTip1 = "Your name could go up here one day!",
	BoardTip2 = "The heaviest pumpkins end up on this board!",
	-- Drop 5 (architecture-v2-drop5 Lines; GM decision 22 #2): the host's lines at the gate and at
	-- the stage ({game} is a FairGames displayName).
	HostFairGames = "The fair's games are open! Fill your Fair Card for a prize.",
	HostFeatured = "{game} counts double on your Fair Card this week!",
	-- Drop 5 (rebase 185 B5, with GM decision 22 #5's words): the people's game lines, each second
	-- in its pool (TheoPull third). FolkLineWhen gates them on "fair" or "game:<id>", so a closed
	-- fair, the finale's pause or a game that is not enabled keeps them unsaid.
	RosieGames = "Paddle when the ring turns green. Steady wins!",
	MabelGames = "Race me on the Mill Pond. I'm hard to beat!",
	TheoGames = "Guess the Weight at the field gate. I was close!",
	TheoPull = "Tractor Pull? Keep the needle in the green!",
	FernGames = "Oh, the ducklings are lost again. Help them home!",
	BertGames = "Kite Hill's a long walk. Worth it for the view.",
	FamilyCard = "Every fair game punches your Fair Card!",
	KidDucks = "I found a duckling! It waddled after me!",
	BoardGuess = "I guessed a pumpkin's weight at the field gate.",
}

-- Client UI words by key (architecture-v2 B12; the weigh-off's from architecture-v2-drop2 B12), in
-- players' words. Placeholders: {crop} {look} {ribbon} {lbs} {coins} {n} {mult} {found} {total}
-- {robux} {place}. Glyphs are Emoji 12 or older; close buttons are drawn shapes.
local Copy: { [string]: string } = {
	GoalFirstRibbon = "Weigh your first pumpkin",
	GoalRibbon = "Next ribbon: {lbs} lbs",
	GoalPlot = "New plot: {coins} coins",
	GoalIndexPlain = "{crop} for your Index",
	GoalIndexLook = "{look} {crop} for your Index",
	GoalBackCoins = "Back tomorrow: {coins} coins",
	GoalBackSeeds = "Back tomorrow: {n} {crop} seeds",
	GoalBackSeed = "Back tomorrow: 1 {crop} seed",
	GoalBackCrop = "Your {crop} will be huge by tomorrow",
	GoalGiftWaiting = "A gift is waiting for you",
	DoneRibbon = "{ribbon} ribbon earned!",
	DonePlot = "New plot open!",
	DoneCard = "{look} {crop} found!",
	DoneCardPlain = "{crop} found!",
	DoneRow = "{crop} row complete! +{coins} coins",
	PurseGain = "+{coins}",
	ButtonPlant = "Plant",
	ButtonWater = "Water",
	ButtonBoost = "Boost",
	ButtonWeigh = "Weigh",
	ButtonNewPlot = "New plot",
	ButtonStall = "Seeds",
	ButtonFindSeeds = "Seed stall",
	ButtonTreat = "+1 Plot",
	FloatLbs = "+{lbs} lbs",
	FloatAway = "+{lbs} lbs while you were away",
	WeighSkip = "Tap to skip",
	RibbonNew = "New ribbon!",
	RibbonDetail = "{lbs} lbs · +{coins} coins",
	RibbonFirst = "First ribbon!",
	RibbonFirstDetail = "White · first weigh-in",
	RibbonMore = "+{n} more ribbons",
	PlaqueBest = "Personal best!",
	PlaqueRecord = "A fair record!",
	CardMutation = "{look} {crop}!",
	CardMutationDetail = "{mult}× coins",
	CardNew = "{crop}!",
	CardNewDetail = "New in your Index",
	CardMutationNewDetail = "{mult}× coins · new in your Index",
	CardRow = "{crop} row complete!",
	CardRowDetail = "+{coins} coins",
	StampLbs = "{lbs} lbs",
	StallTitle = "Seed Stall",
	StallNextCart = "Fresh seeds coming",
	StallSoldOut = "Sold out",
	StallMoonHint = "Grows overnight",
	PriceCoins = "{coins}",
	TabSeeds = "Seeds",
	TabIndex = "Index",
	TabTreats = "Treats",
	TabGift = "Gift",
	SeedsEmpty = "Your bag is empty. Fresh seeds wait at the stall.",
	SeedCount = "×{n}",
	IndexFound = "{found} of {total} found",
	IndexNotYet = "Not yet",
	IndexBonus = "Fill row: +{coins} coins",
	IndexComplete = "Complete",
	IndexPlain = "Plain",
	IndexFestival = "Festival",
	IndexFestivalOver = "Next year",
	TreatPrice = "R$ {robux}",
	TreatOwned = "Owned",
	GiftDay = "Day {n}",
	GiftCoins = "{coins} coins",
	GiftSeeds = "{n} {crop} seeds",
	GiftSeed = "1 {crop} seed",
	GiftCollect = "Collect",
	GiftTomorrow = "Next gift tomorrow",
	GiftWaits = "Miss a day and it waits for you.",
	WaterGain = "+{lbs} lbs",
	StallLeft = "{n} left",
	IndexLooksNote = "Any pumpkin can come out Frosted, Golden or Moonlit at the weigh-in.",
	Place1 = "1st",
	Place2 = "2nd",
	Place3 = "3rd",
	PlaceSoFar = "{place} so far",
	PlaceEntered = "In the weigh-off",
	MarkerCaptionNext = "Next weigh-off", -- the round marker's caption for contest newcomers
	MarkerCaptionCall = "Weigh-off soon!",
	CardPlaced = "{place} place!",
	CardPlacedDetail = "+{coins} coins · {lbs} lbs {crop}",
	CardThanks = "Thanks for entering!",
	CardThanksDetail = "+{coins} coins · {lbs} lbs {crop}",
	CardFirst = "Your first weigh-off!",
	CardFirstRule = "Top 3 win rosettes every 10 minutes", -- a first weigh-off card's first beat
	CardFirstGrowers = "+{coins} coins · the fair's growers took top 3",
	CardFirstDetail = "+{coins} coins · not top 3 this time",
	PlateLbs = "{lbs} lbs",
	PlateEmpty = "Your giant could be here",
	PlateNameAway = "A grower", -- a podium place whose player has left the fair
	TabRibbons = "Ribbons",
	RibbonsBest = "Personal best",
	RibbonsContest = "Weigh-off rosettes",
	RibbonsCount = "×{n}",
	RibbonsEntered = "Entered ×{n}",
	RibbonsNext = "{lbs} lbs",
	RibbonsHeaviest = "Your heaviest: {lbs} lbs {crop}",
	PlateGrowerMark = "Fair grower", -- under a grower's name on its podium plate (Drop 3, #44)
	-- Drop 4 (architecture-v2-drop4 Config), the Prize Pumpkin Season. New placeholders: {time} (a
	-- countdown), {date} (a local date and time) and {medal} (a PrizeMedals displayName); the
	-- event lines leave the evening's name to the label beside them (Game Master decision 16).
	-- TendCount's {total} is Balance.Season.TendsPerDay and RaceOut's {total} is
	-- Balance.Standings.Size, so the words follow the tunables.
	GoalPrizePlant = "Plant your free Prize Pumpkin",
	GoalPrizeTend = "Tend your Prize Pumpkin",
	DonePrizePlant = "Prize Pumpkin planted!",
	DonePrizeTend = "+{lbs} lbs for your Prize Pumpkin!",
	GoalBackPrize = "Your Prize Pumpkin grows again tomorrow",
	ButtonPrizePlant = "Plant",
	ButtonTend = "Tend",
	ButtonTended = "Tended today",
	TendNext = "Next tend in {time}",
	TendCount = "{n} of {total} today",
	ButtonFace = "Lantern face",
	FaceTitle = "Pick a lantern face",
	PrizeBannerPlanted = "Your Prize Pumpkin!",
	PrizeBannerPlantedDetail = "Tend it once a day · Grand Weigh-Off {date}",
	PrizeBannerTend = "Day {n} · {lbs} lbs",
	PrizeBannerMedal = "{medal} medal reached!",
	MarkerCountdown = "Weigh-off in {time}",
	MarkerNow = "Weigh-off now!",
	EventLeft = "{time} left",
	EventSoon = "Starts in {time}",
	EventLook = "More {look} pumpkins",
	StallNew = "New this week",
	StallUntil = "Until {date}",
	TabSeason = "Season",
	SeasonTitle = "Prize Pumpkin Season",
	SeasonFinale = "Grand Weigh-Off · {date}",
	SeasonDaysLeft = "{n} days to go",
	SeasonDayLeft = "1 day to go", -- SeasonDaysLeft when n is 1
	SeasonClosed = "The Grand Weigh-Off is done",
	PrizeWeight = "{lbs} lbs",
	PrizeDays = "Tended {n} days",
	PrizeDay = "Tended 1 day", -- PrizeDays when n is 1
	PrizeReady = "Ready to tend",
	PrizeShowMe = "Show me",
	PrizeNone = "Plant it free at the Prize Pumpkin Field",
	PrizeWaiting = "It waits for you when a patch is free",
	MedalNext = "{medal} at {lbs} lbs",
	WeekThis = "This week",
	WeekNext = "Next: {crop} · {date}",
	WeekEncore = "Every fall variety is back",
	RaceEnds = "Race ends {date}",
	RaceYou = "Your best: {lbs} lbs · #{n}",
	RaceOut = "Not in the top {total} yet",
	PrizeRaceYou = "You: {lbs} lbs · #{n}",
	WeekRaceNote = "Boosts and passes count in the weekly race", -- Game Master decision 2
	EveningsTitle = "Fair evenings",
	ResultDetail = "{lbs} lbs · {medal} medal · +{coins} coins",
	ResultEntry = "{lbs} lbs · thanks for growing · +{coins} coins",
	-- Drop 4.1 (architecture-v2-drop4-1 A1, B1, UI Brief): the loading programme's rows (each
	-- LoadingCards row's name, when and lead, with the Soon and One variants), the page's words,
	-- the role badges, the trolley card (S1) and the Talk button (S2). No price, no Robux, no
	-- hurry, no seconds. Placeholders: {event} a FairEvents displayName, {look} its look,
	-- {datetime} a local date and time, {date} a local date, {time} a local time of day, {n} a
	-- count, {crop} a Crops displayName. The splash's own words are authored in LoadingGui, before
	-- Content can arrive.
	LoadEveningNowName = "{event} now",
	LoadEveningNowWhen = "More {look} pumpkins",
	LoadEveningNowLead = "The sky changes, and so do the pumpkins. Weigh one!",
	LoadFinaleDayName = "Grand Weigh-Off today",
	LoadFinaleDayWhen = "At {time}",
	LoadFinaleDayLead = "Every Prize Pumpkin is weighed. Medals for every grower.",
	LoadWeekendName = "Halloween weekend",
	LoadWeekendWhen = "Lantern Night every other hour",
	LoadWeekendLead = "Lantern-faced giants glow at the Prize Pumpkin Field.",
	LoadOpeningName = "Prize Pumpkin Season",
	LoadOpeningWhen = "Opens {datetime}",
	LoadOpeningLead = "Grow one free giant all autumn.",
	LoadResultsName = "Grand Weigh-Off results",
	LoadResultsWhen = "Medals for every grower",
	LoadResultsLead = "See every final weight at the Prize Pumpkin Field.",
	LoadLanternName = "Lantern Nights",
	LoadLanternWhen = "Halloween week",
	LoadLanternWhenSoon = "From {date}",
	LoadLanternLead = "Pick a lantern face for your Prize Pumpkin.",
	LoadSeasonName = "Prize Pumpkin Season",
	LoadSeasonWhen = "Grand Weigh-Off in {n} days",
	LoadSeasonWhenOne = "Grand Weigh-Off tomorrow",
	LoadSeasonLead = "Tend your free giant once a day at the Prize Pumpkin Field.",
	LoadOverName = "Thanks for the season!",
	LoadOverWhen = "Your giant stays on show",
	LoadOverLead = "The weigh-off goes on every 10 minutes.",
	LoadWeekName = "{crop} week",
	LoadWeekWhen = "Until {date}",
	LoadWeekLead = "New at the stall, with a race for the heaviest.",
	LoadEncoreName = "Fall varieties are back",
	LoadEncoreWhen = "Until {date}",
	LoadEncoreLead = "This week's race: the heaviest fall pumpkin.",
	LoadEveningsName = "Fair evenings",
	LoadEveningsWhen = "Next: {event}, {time}",
	LoadEveningsLead = "A fair evening every hour, each with its own look.",
	LoadWeighOffName = "The Weigh-Off",
	LoadWeighOffWhen = "Every {n} minutes",
	LoadWeighOffLead = "Weigh your heaviest pumpkin. The top 3 win rosettes.",
	LoadGrowName = "Grow a giant",
	LoadGrowWhen = "In your own patch",
	LoadGrowLead = "Plant, water and weigh it on the fair's stage.",
	LoadHeading = "Today at the fair · {date}",
	LoadStatusLoading = "Loading the fair",
	LoadStatusAlmost = "Almost there",
	LoadStatusReady = "Ready",
	LoadSkip = "Skip",
	LoadPlain = "Almost there…",
	RoleHost = "Fair host",
	RoleKeeper = "Seed stall",
	TrolleyAway = "Back for the bell",
	ButtonTalk = "Say hello",
	-- Drop 5 (architecture-v2-drop5 Copy; rebase 185 Config; report 217 F1). Placeholders: {n}
	-- {total} a count and its whole, {prize} a prize in words, {time} a countdown, {mark} a mark
	-- (FairRules.markText), {place} a place, {game} a FairGames displayName, {crop} a Crops
	-- displayName, {lbs} lbs, and the reveal's {actual} (the true weight), {guess}, {off} and
	-- {band} (a GuessBands displayName). The Fair Card's own keys start with FairCard, because the
	-- weigh-in's CardNew and CardFirst are taken. The GameButton's word falls back to ButtonPlay.
	GoalFairCard = "Fair Card · {n} of {total}",
	DoneFairCard = "Full card! +{prize}",
	FairCardTitle = "Fair Card",
	FairCardPrize = "Full card: {prize}",
	FairCardTomorrow = "Tomorrow: {prize}",
	FairCardNew = "New card in {time}",
	FairCardFull = "Full! New card in {time}",
	FairCardShowMe = "Show me",
	FairCardFirst = "Your Fair Card! {n} of {total}",
	FairCardFeatured = "×2 this week",
	FairCardDucks = "{n} of {total} found",
	ButtonPlay = "Play",
	ButtonRace = "Race",
	ButtonGuess = "Guess",
	ButtonPat = "Pat",
	ButtonSplash = "Splash",
	ButtonSit = "Sit",
	LineToday = "Today: a punch",
	LinePunched = "Punched today · best {mark}",
	LineNextRace = "Next race in {time}",
	LineBoats = "{n} boats ready",
	LineGuessed = "Revealed at the weigh-off in {time}",
	LineGuessTomorrow = "New pumpkin in {time}",
	LinePaused = "After the Grand Weigh-Off",
	RaceGo = "Paddle!",
	RaceSteady = "Steady!",
	RacePlace = "{place} · {time}",
	Place4 = "4th", -- the regatta's places 4-6 (Place1 to Place3 serve the weigh-off too)
	Place5 = "5th",
	Place6 = "6th",
	GuessQuestion = "How heavy is this {crop}?", -- rebase 185 A7: the crop, never a grower
	GuessLbs = "{lbs} lbs",
	ResultBestToday = "Best today: {mark}",
	ResultBest = "Personal best!",
	ResultPunch = "Punched!",
	ResultPunched = "Already punched today",
	ResultOut = "Out of time",
	ResultAgain = "Again",
	ResultDone = "Done",
	GuessReveal = "It weighed {actual} lbs. You guessed {guess}: {off} lbs off. {band}",
	GuessRevealExact = "It weighed {actual} lbs. You guessed it exactly. Spot on!",
	DuckParade = "Duck parade!",
	-- the loading programme's eleven rows (rebase 185 B6, with GM decision 22 #5's words)
	LoadGamesName = "New: the fair's games",
	LoadGamesWhen = "A fresh Fair Card every day",
	LoadGamesLead = "Race a pumpkin boat, guess a weight, find ducklings!",
	LoadGameName = "{game}",
	LoadFeaturedWhen = "Counts double this week",
	LoadDayGameWhen = "Punches your Fair Card",
	LoadRegattaLead = "Paddle on the beat and race the fair's growers.",
	LoadGuessLead = "Guess how heavy today's mystery pumpkin is.",
	LoadDucksLead = "Ducklings hide every day. Lead them home.",
	LoadPullLead = "Pull a sled of your pumpkins down the lane.",
	LoadKiteLead = "Fly a kite by the windmill. Ride the gusts!",
	-- each grower's routine on its bed sign (report 217 F1): one line of
	-- Balance.Folk.SignStoryMaxChars or fewer, no placeholder, naming its FairFolk row's tend
	-- count and rest day
	GrowerStoryPip = "Once a day, on his break",
	GrowerStoryFern = "Once a day, with a song",
	GrowerStoryTheo = "Twice a day, by the chart",
	GrowerStoryRosie = "Three tends a day",
	GrowerStoryBert = "Once a day, never Sundays",
	GrowerStoryMabel = "Four tends a day",
	-- Drop 5's client step (handoff 228b sections 2-4 and 10; each fits its label at 14 px on
	-- both phones): {place} a Place<n> word, {boats} the boats in the race, {time} a mark in
	-- words, {lbs} lbs, {n} {total} a count and its whole, {mark} a best in words, {prize} a
	-- prize in words.
	RaceGoalPunch = "Finish for a punch", -- GameGui.Panel.Line while today's punch is open
	RaceGoalPennant = "Pennant: under {time}", -- Panel.Line once punched: the next pennant's mark
	BigReady = "Ready", -- the big button while a race gathers
	BigPaddle = "Paddle", -- the big button after RaceGo's second
	ResultPlace = "{place} of {boats}",
	ResultPunchCount = "Punched! {n} of {total}",
	PunchTitle = "Punch! {n} of {total}",
	PunchFull = "Full card!",
	FairCardTilePunched = "Punched · {mark}",
	FairCardTileWaiting = "Revealed at the weigh-off",
	FairCardPrizePlus = "+{prize}", -- the full card's prize line on the punch card
	LinePunchedPlain = "Punched today", -- a punched game whose best has no words (LinePunched)
	RibbonsCardOpen = "Open card",
	GuessHowTo = "One guess a day · weighed at the next weigh-off", -- step 3b: GuessStand
	DuckCount = "{n} of {total}", -- step 3b: a found duckling's float (Ducklings)
	DockIdle = "Race any time", -- step 3b: the dock board (Regatta)
	DockRacing = "Race on!",
	StakeLbs = "{lbs} lbs", -- step 3b: the stake's reveal (GuessStand)
	GuessSent = "Guessed", -- step 3b: the Guess button once the guess is sent (GuessStand)
	-- Drop 5.1 (report 239 section 4.7): the pull's and the kite's buttons and panels, the ride's
	-- button (S3), the keepsake's notice (S6) and the late-season Prize goal (#91). {n} {total} a
	-- count and its whole, {pumpkins} the sled's pumpkins in words, {mark} a mark in words, {time}
	-- a countdown, {date} the finale's date.
	ButtonPull = "Pull",
	ButtonFly = "Fly",
	ButtonLook = "Look",
	ButtonRide = "Ride",
	ButtonCheer = "Cheer", -- S4: the bubble's CheerButton (Client.Regatta's offer)
	PullGo = "Pull!",
	KiteGo = "Fly!", -- the kite's GO word on GameGui.Slider.Cue (handoff 243b 2.4)
	BigHold = "Hold",
	-- 243 #8: {pumpkins} is Text.SignMarkLoad or SignMarkLoads, so the first pull reads "1 pumpkin"
	PullCount = "Pull {n} of {total} · {pumpkins}",
	PullGoalPunch = "A full pull for a punch",
	PullGoalPennant = "Pennant: pull {n} pumpkins",
	KiteGoalPunch = "100 ft for a punch",
	KiteGoalPennant = "Pennant: {mark}",
	GustComing = "Gust coming!",
	KiteLeft = "{time} left",
	LineKites = "{n} kites up",
	KeepsakeDuckling = "A duckling moved in at your patch!",
	GoalPrizePlantLate = "Plant a Prize Pumpkin · weigh-off {date}",
}

-- Mutation particles use the engine's default ParticleEmitter texture: no asset id. Since Drop 1 they
-- are only the fallback when a mutation's Assets.Fx template is missing.
local ParticleStyles: { [string]: ParticleStyle } = {
	Frost = {
		colorHex = "#eef9ff",
		rate = 8,
		lifetime = 2,
		speed = 0.6,
		sizeStuds = 0.35,
		lightEmission = 0.4,
		spreadDegrees = 180,
	},
	Sparkle = {
		colorHex = "#fff1a6",
		rate = 10,
		lifetime = 1,
		speed = 1.5,
		sizeStuds = 0.3,
		lightEmission = 1,
		spreadDegrees = 180,
	},
	Moon = {
		colorHex = "#ece4ff",
		rate = 6,
		lifetime = 2.5,
		speed = 0.4,
		sizeStuds = 0.3,
		lightEmission = 0.6,
		spreadDegrees = 180,
	},
	Glow = {
		colorHex = "#ffc46b",
		rate = 5,
		lifetime = 1.5,
		speed = 0.5,
		sizeStuds = 0.25,
		lightEmission = 0.8,
		spreadDegrees = 60,
	},
}

-- Attribute and leaderstat names: one writer each (DataState: PlayerData; PatchIndex, the profile
-- attributes, leaderstats, slot and patch attributes: GardenService; the scale-show attributes:
-- StageService; Pass_<Key> and Price_<Key>: MonetizationService; ShopWindow, NextRestockAt and
-- Stock_<id>: ShopService; the weigh-off's round, podium and entry attributes: ContestService; Role,
-- Home and GrowerIndex on FairNpc and GrowerPumpkin models: world-builder; the client test hooks: the
-- client, locally).
local Attributes = {
	DataState = "DataState",
	PatchIndex = "PatchIndex",
	Coins = "Coins",
	Heaviest = "Heaviest",
	PumpkinsSold = "PumpkinsSold",
	GrowTokens = "GrowTokens",
	TutorialStep = "TutorialStep",
	SlotsUnlocked = "SlotsUnlocked",
	ShopWindowSeen = "ShopWindowSeen",
	GiftReady = "GiftReady",
	GiftTile = "GiftTile", -- the last tile claimed (0 = none yet); the next is GiftTile % 7 + 1
	SeedsPrefix = "Seeds_", -- Seeds_<cropId>
	ShopBoughtPrefix = "ShopBought_", -- ShopBought_<cropId>, counted in window ShopWindowSeen
	IndexPrefix = "Idx_", -- Idx_<cropId>_<column>: heaviest lbs, 0 = none
	PassPrefix = "Pass_", -- Pass_<Key>
	Unlocked = "Unlocked",
	Crop = "Crop",
	WeightLbs = "WeightLbs",
	Ripe = "Ripe",
	RipePct = "RipePct",
	WaterReadyAt = "WaterReadyAt",
	InstantGrows = "InstantGrows",
	SlotIndex = "SlotIndex",
	OwnerUserId = "OwnerUserId",
	ShopWindow = "ShopWindow",
	NextRestockAt = "NextRestockAt",
	StockPrefix = "Stock_", -- Stock_<cropId>
	PricePrefix = "Price_", -- Price_<Key>, Robux, only for rows with a real id
	LeaderstatsFolder = "leaderstats",
	LeaderCoins = "Coins",
	LeaderHeaviest = "Heaviest",
	-- The scale show Workspace.Runtime.ScaleShow.Show_<UserId> (with OwnerUserId above): the crop and
	-- mutation index (0 = none), the weight, and LandAt = workspace:GetServerTimeNow() at the landing.
	CropIndex = "CropIndex",
	MutationIndex = "MutationIndex",
	Lbs = "Lbs",
	LandAt = "LandAt",
	-- FairNpc models (architecture-v2 C5).
	Role = "Role",
	Home = "Home",
	-- Client test hooks (local attributes the client writes; gameplay never reads them).
	GoalKind = "GoalKind",
	GoalProgress = "GoalProgress",
	GoalTarget = "GoalTarget",
	Mode = "Mode",
	MomentKind = "MomentKind",
	MomentCount = "MomentCount",
	LastRibbons = "LastRibbons",
	Restocking = "Restocking",
	OpenTab = "OpenTab",
	PlantSlot = "PlantSlot",
	Target = "Target",
	LastLineKey = "LastLineKey",
	Phase = "Phase",
	AwayGainLbs = "AwayGainLbs",
	-- The weigh-off (architecture-v2-drop2 B4). ReplicatedStorage (ContestService): the open round in
	-- server time (whole seconds), its player entries, the running ceremony's end (0 = none), the round
	-- the podium shows, and the shown top three as PodiumPrefix .. place .. suffix with the suffixes
	-- Lbs (0 = an empty place), CropIndex, MutationIndex, UserId (0 for a grower) and Grower (the
	-- FairGrowers index; 0 for a player).
	ContestStartsAt = "ContestStartsAt",
	ContestEndsAt = "ContestEndsAt",
	ContestEntrants = "ContestEntrants",
	ContestCeremonyUntil = "ContestCeremonyUntil",
	PodiumRoundEndsAt = "PodiumRoundEndsAt",
	PodiumPrefix = "Podium",
	UserId = "UserId",
	Grower = "Grower",
	-- Player (ContestService): this round's entry and its rank, 0 = none (session only).
	ContestEntryLbs = "ContestEntryLbs",
	ContestPlace = "ContestPlace",
	-- Player (GardenService.publish): the kept weigh-off counts and the heaviest's kind.
	ContestFirsts = "ContestFirsts",
	ContestSeconds = "ContestSeconds",
	ContestThirds = "ContestThirds",
	ContestEntered = "ContestEntered",
	HeaviestCrop = "HeaviestCrop",
	HeaviestMutation = "HeaviestMutation",
	-- Slot models (GardenService.refreshSlots): the lbs one watering would add now (never saved).
	WaterGainLbs = "WaterGainLbs",
	-- FairNpc and GrowerPumpkin models (world-builder): 1..3 into FairGrowers.
	GrowerIndex = "GrowerIndex",
	-- Client test hooks (Drop 2).
	LanternsLit = "LanternsLit",
	MarkerPlace = "MarkerPlace",
	CardKind = "CardKind",
	CardCount = "CardCount",
	LastPlaceTag = "LastPlaceTag",
	LastHop = "LastHop",
	ShownRound = "ShownRound",
	CeremonyPhase = "CeremonyPhase",
	-- Client test hooks (the clarity pass, Game Master decision 31): the shown card's beat on
	-- MomentGui.ContestCard (1, 2 after a first weigh-off card's turn, 0 = none) and the shown
	-- caption on HudGui.RoundMarker.Caption ("Next", "Call", "Place", "Entered", "" = none).
	CardBeat = "CardBeat",
	CaptionKind = "CaptionKind",
	-- Drop 3 (architecture-v2-drop3 C2, C3; the world-builder's): a CountryMover model's MoverKind
	-- and, on a route, Route (its holder Part's name); a route holder's Loop and its Attachments'
	-- RouteIndex. The client test hooks on Workspace.ClientFx.Country (CountrysideLife).
	MoverKind = "MoverKind",
	Route = "Route",
	RouteIndex = "RouteIndex",
	Loop = "Loop",
	ActiveMovers = "ActiveMovers",
	LastCountrySound = "LastCountrySound",
	-- Drop 4 (architecture-v2-drop4 Data Flow). ReplicatedStorage (SeasonService): the season row
	-- and its state, week, evening (a FairEvents index, 0 = none), next evening and dressing ("" =
	-- none); SeasonClockOffset exists in Studio only.
	SeasonId = "SeasonId",
	SeasonState = "SeasonState",
	SeasonOpenAt = "SeasonOpenAt",
	SeasonFinaleAt = "SeasonFinaleAt",
	SeasonEndsAt = "SeasonEndsAt",
	SeasonWeek = "SeasonWeek",
	FairEvent = "FairEvent",
	FairEventEndsAt = "FairEventEndsAt",
	FairEventNext = "FairEventNext",
	FairEventNextAt = "FairEventNextAt",
	Dressing = "Dressing",
	SeasonClockOffset = "SeasonClockOffset",
	-- ReplicatedStorage (StandingsService): rows 1..Standings.Size of each race as the prefix, the
	-- row and a suffix UserId, Lbs or NameSuffix (PrizeRace3Lbs, WeekRace1Name); the race crop (a
	-- Crops index, 0 = every fall crop) and the time of the last read.
	PrizeRacePrefix = "PrizeRace",
	WeekRacePrefix = "WeekRace",
	NameSuffix = "Name",
	WeekRaceCrop = "WeekRaceCrop",
	StandingsAt = "StandingsAt",
	-- Player (SeasonService): the Prize Pumpkin and its result; (StandingsService) the week's best
	-- and both ranks (0 = not in the top rows).
	PrizeLbs = "PrizeLbs",
	PrizeTendDays = "PrizeTendDays",
	PrizeTendsToday = "PrizeTendsToday",
	PrizeNextTendAt = "PrizeNextTendAt",
	PrizeReady = "PrizeReady",
	PrizeMedal = "PrizeMedal",
	PrizeFace = "PrizeFace",
	PrizeResultLbs = "PrizeResultLbs",
	PrizeResultMedal = "PrizeResultMedal",
	WeekBestLbs = "WeekBestLbs",
	PrizeRank = "PrizeRank",
	WeekRank = "WeekRank",
	-- PrizeBed models (BedIndex: world-builder; OwnerUserId: SeasonService) and the Prize model
	-- Workspace.Runtime.Prize.Prize_<UserId> (OwnerUserId, BedIndex, Lbs, Medal, Face).
	BedIndex = "BedIndex",
	Medal = "Medal",
	Face = "Face",
	-- The dressing swap's bookkeeping on the swapped pieces (SeasonService) and the client test
	-- hooks: HudGui.EventChip (EventKind, LeftSeconds), MomentGui.PrizeBanner (BannerKind) and
	-- Workspace.ClientFx (SkyKind).
	ShowWhen = "ShowWhen",
	ParkedFrom = "ParkedFrom",
	EventKind = "EventKind",
	LeftSeconds = "LeftSeconds",
	BannerKind = "BannerKind",
	SkyKind = "SkyKind",
	-- Drop 4.1 (architecture-v2-drop4-1 Config, A2, B7). Client test hooks (local attributes the
	-- client writes; gameplay never reads them): on ReplicatedFirst.LoadingScreen its phase
	-- ("Splash", "Programme", "Plain", "Leaving", "Done"), who closed it ("Ready", "Skip", "Cap",
	-- "Dev"), the seconds it showed, its rows, the first row's id and the first-minute preload
	-- (done of total); on the FairClient script ModulesStarted; on Workspace.ClientFx.People
	-- (FairFolk) Shown, Animated, Walking, Gathered, LastNotice, LastCheer and LastLine (FolkTalk),
	-- and on each person FolkId, FolkState and FolkTier; on Workspace.ClientFx.Growers (GrowerBeds)
	-- Giants, and on each giant FolkId, BedIndex, Lbs, TendDays, Medal and Face. DevRoundOffset
	-- (Studio only, on ClientFx.People) warps the folk clock. The world-builder's: PivotAboveFeet,
	-- WalkStudsPerSecond and FolkTemplate on the Assets.People templates (a template's own pivot
	-- and walk speed win over Balance.Folk's), MarkId and Kind on the FolkMark Attachments.
	-- Fix round 7: on LoadingScreen at its leave ProgrammeSeconds (the programme's own seconds up),
	-- LeaveQueue (the request queue's size then) and LeaveQuietSeconds (how long it had read 0);
	-- fix 7b: LeaveQueueWaited, how that wait ended ("quiet" or "timeout"; "" if it had not).
	LoadingPhase = "LoadingPhase",
	ClosedBy = "ClosedBy",
	ShownSeconds = "ShownSeconds",
	Rows = "Rows",
	FirstRow = "FirstRow",
	PreloadDone = "PreloadDone",
	PreloadTotal = "PreloadTotal",
	ProgrammeSeconds = "ProgrammeSeconds",
	LeaveQueue = "LeaveQueue",
	LeaveQuietSeconds = "LeaveQuietSeconds",
	LeaveQueueWaited = "LeaveQueueWaited",
	ModulesStarted = "ModulesStarted",
	FolkId = "FolkId",
	FolkState = "FolkState",
	FolkTier = "FolkTier",
	Shown = "Shown",
	Animated = "Animated",
	Walking = "Walking",
	Gathered = "Gathered",
	LastNotice = "LastNotice",
	LastCheer = "LastCheer",
	LastLine = "LastLine",
	Giants = "Giants",
	TendDays = "TendDays",
	DevRoundOffset = "DevRoundOffset",
	PivotAboveFeet = "PivotAboveFeet",
	WalkStudsPerSecond = "WalkStudsPerSecond",
	FolkTemplate = "FolkTemplate",
	MarkId = "MarkId",
	Kind = "Kind",
	-- Drop 4.1.1 (handoff 179 8): client test hooks (Hud writes them locally, on change; gameplay
	-- never reads them). On HudGui.Purse, GoalChip, RoundMarker and EventChip: RowYield, what holds
	-- it faint ("Bubble", "Card" or "Badge"; "" = full), and RowYieldSpeaker ("Host", "Keeper", a
	-- FolkId or ""). On HudGui: RowYieldUnits, the faint units in row order, comma-separated, and
	-- RowYieldRects, every footprint now in GUI px ("Bubble Host x0,y0,x1,y1; ..."), once a second.
	RowYield = "RowYield",
	RowYieldSpeaker = "RowYieldSpeaker",
	RowYieldUnits = "RowYieldUnits",
	RowYieldRects = "RowYieldRects",
	-- Drop 4.1.3 (handoff 200 H1, H8, H9): client test hooks, written locally on change; gameplay
	-- never reads them. On ActionGui.Bubble (ActionBubble): HelloDock, where Say hello's button
	-- stands ("Right", "Left" or "Top" at its name tag, "Float" at the tag's anchor, "Edge" moved
	-- off it, "" for none), and HelloFor, the FolkId it greets ("" for none). On a FolkBadge
	-- BillboardGui (FolkTalk): TagAside, true while it steps aside for the speaker or the Say hello
	-- target (#94), absent otherwise. CatWatching: Drop 4.1.4's below.
	HelloDock = "HelloDock",
	HelloFor = "HelloFor",
	TagAside = "TagAside",
	-- Drop 4.1.4 (report 206): client test hooks, written locally on change; gameplay never reads
	-- them. On StallCat's clone of Marmalade (Workspace.ClientFx.Cat.Marmalade): CatState ("Seat",
	-- "Rise", "HopDown", "Walk", "Stop", "HopUp", "Loaf", "Stretch", "Settle"), CatAct ("Sniff",
	-- "Rub", "Look", "Wash" or ""), CatRoute (the cycle's CatRoutes id), CatCycle (its number),
	-- CatPet (whether he goes to Pip), CatWatching (true while he watches the player) and CatTier
	-- ("Near", "Mid", "Far"). On Workspace.Map.Hub.People.Keeper (FairLife): KeeperPet ("Going",
	-- "Stroking", "Back", "" at home). Studio only, on Workspace.ClientFx.Cat (read by StallCat):
	-- DevCatOffset, seconds added to the cat's clock, and DevCatForce, a round's id and/or "pet".
	CatWatching = "CatWatching",
	CatState = "CatState",
	CatAct = "CatAct",
	CatRoute = "CatRoute",
	CatCycle = "CatCycle",
	CatPet = "CatPet",
	CatTier = "CatTier",
	KeeperPet = "KeeperPet",
	DevCatOffset = "DevCatOffset",
	DevCatForce = "DevCatForce",
	-- Drop 5 (architecture-v2-drop5 Data Flow; rebase 185). ReplicatedStorage: FairCardService's
	-- FairDay (the card's UTC day), FairFeatured (a FairGames index), FairPrize (a FairPrizes
	-- index), FairPaused and FairOpen (the games are open: in Studio, and on a live server once
	-- Balance.Fair.LiveEnabled); DucklingService's DuckDay and DuckSpotPrefix .. duckling (its
	-- spot index); GuessService's GuessCrop (a Crops id), GuessOpen and GuessDayShown (never the
	-- weight).
	FairDay = "FairDay",
	FairFeatured = "FairFeatured",
	FairPrize = "FairPrize",
	FairPaused = "FairPaused",
	FairOpen = "FairOpen",
	DuckDay = "DuckDay",
	DuckSpotPrefix = "DuckSpot",
	GuessCrop = "GuessCrop",
	GuessOpen = "GuessOpen",
	GuessDayShown = "GuessDayShown",
	-- Player: FairCardService's card (CardDay, CardHoles, CardPunched a mask of game bits,
	-- CardPrizeDay, CardIntroDay), pennants (PennantPrefix .. a game id: the tier 0-3) and bests
	-- (BestPrefix .. a game id); FairRoundService's FairRound (a game id, "" for none) and
	-- FairRoundId; GuessService's GuessDay and GuessRevealAt (the guess's lbs, the true weight and
	-- the band reach the guesser alone, in Ui_Notify GuessReveal); DucklingService's DucksFound and
	-- DucksHome (masks of DuckDay's ducklings), DuckFullDays and, from Drop 5.1, DuckKeepsake (true
	-- once the keepsake is the player's, else absent; S6).
	CardDay = "CardDay",
	CardHoles = "CardHoles",
	CardPunched = "CardPunched",
	CardPrizeDay = "CardPrizeDay",
	CardIntroDay = "CardIntroDay",
	PennantPrefix = "Pennant_",
	BestPrefix = "Best_",
	FairRound = "FairRound",
	FairRoundId = "FairRoundId",
	GuessDay = "GuessDay",
	GuessRevealAt = "GuessRevealAt",
	DucksFound = "DucksFound",
	DucksHome = "DucksHome",
	DuckFullDays = "DuckFullDays",
	DuckKeepsake = "DuckKeepsake",
	-- Workspace.Map.GlasshouseGarden.MillPond (RegattaService): RaceState, RaceId, GatherEndsAt,
	-- RaceStartsAt, and per lane LanePrefix .. k .. a suffix: UserId (above), Racer (a FairRacers
	-- index, 0 for a player), Progress (studs) and FinishDs.
	RaceState = "RaceState",
	RaceId = "RaceId",
	GatherEndsAt = "GatherEndsAt",
	RaceStartsAt = "RaceStartsAt",
	LanePrefix = "Lane",
	Racer = "Racer",
	Progress = "Progress",
	FinishDs = "FinishDs",
	-- Drop 5.1 (report 239 section 4.6), one writer each. On each player in a Tractor Pull round
	-- (TractorPullService): PullLane (the lane, 1-3), PullLoad (the pumpkins of the pull now, 1-3),
	-- PullFt (its feet, one decimal), PullStartsAt (that pull's GO, server time) and PullStallUntil
	-- (when the wheel spin ends, server time; 0 for none); on Workspace.Map.Countryside.Near
	-- .PullLanes, per lane k, LanePrefix .. k .. UserId (0 when free). On each player flying a kite
	-- (KiteService): KiteSpot (the FlyerSpot, 1-6), KiteLook (a KiteLooks index), KiteFt (the
	-- height, whole feet) and KiteStartsAt (the flight's GO, server time).
	PullLane = "PullLane",
	PullLoad = "PullLoad",
	PullFt = "PullFt",
	PullStartsAt = "PullStartsAt",
	PullStallUntil = "PullStallUntil",
	-- report 239b ruling 1 (TractorPullService, every Fair.PublishSeconds and at once at a wheel
	-- spin): the run's needle at its last grid step in hundredths, and that step's server time
	PullNeedle = "PullNeedle",
	PullNeedleAt = "PullNeedleAt",
	KiteSpot = "KiteSpot",
	KiteLook = "KiteLook",
	KiteFt = "KiteFt",
	KiteStartsAt = "KiteStartsAt",
	-- The world-builder's, on the Drop 5 tags: GameId (a FairGames id) on GameStart and GameSign,
	-- SpotIndex and Area (a DuckAreas id) on DuckSpot, ReactKind ("Cow" or "Pond") on PropReaction
	-- and SitGroup on SitSpot. Studio only, on ServerStorage: DevSimulateLive (the server counts as
	-- live, so the games stay shut while Balance.Fair.LiveEnabled is false; drill D25). Studio
	-- only, on the Balance ModuleScript itself (Drop 5.1): DevD51Dark, which keeps 5.1 dark in
	-- Studio (Balance reads it at load; drill D25b); the preflight removes it.
	GameId = "GameId",
	SpotIndex = "SpotIndex",
	Area = "Area",
	ReactKind = "ReactKind",
	SitGroup = "SitGroup",
	DevSimulateLive = "DevSimulateLive",
	DevD51Dark = "DevD51Dark",
	-- Client test hooks (local, never read by gameplay): GameId (above) and RoundPhase on GameGui,
	-- ResultKind on GameGui.Result, CardOpen on CardGui.Panel, PunchKind on CardGui.Punch, and the
	-- counts drawn, Ducklings and Boats (and from Drop 5.1 Pulls and Kites), on
	-- Workspace.ClientFx.Games.
	RoundPhase = "RoundPhase",
	ResultKind = "ResultKind",
	CardOpen = "CardOpen",
	PunchKind = "PunchKind",
	Ducklings = "Ducklings",
	Boats = "Boats",
	Pulls = "Pulls",
	Kites = "Kites",
	-- Drop 5.2 (report 260 section 6.2), one writer each. FaceFit: the world-builder's, on a
	-- Templates and Assets LanternFaces union built on the body's surface ("Surface"; F1), read by
	-- SeasonService and GrowerBeds. DevD52Dark: Studio only, on the Balance ModuleScript itself; it
	-- keeps 5.2 dark in Studio (Balance reads it at load; drill D45), and the preflight removes it.
	-- ReplicatedStorage (GuessService): GuessRoundEndsAt, the os.time of the weigh-off that weighs
	-- the pumpkin on show (G1), and GuessShownLbs, the weighed pumpkin's lbs during its hold,
	-- absent otherwise (G2). Client test hooks on Workspace.ClientFx.Games (local, never read by
	-- gameplay): SitPhase (PropLife: "", "Walk", "Hop", "Seated", and "Climb" with A1), Gesture
	-- (Gestures: "" or the playing id), RaceCam ("Dock", "Swoop", "Chase", "Finish" or "") and
	-- RaceCallout (Regatta).
	FaceFit = "FaceFit",
	DevD52Dark = "DevD52Dark",
	GuessRoundEndsAt = "GuessRoundEndsAt",
	GuessShownLbs = "GuessShownLbs",
	SitPhase = "SitPhase",
	Gesture = "Gesture",
	RaceCam = "RaceCam",
	RaceCallout = "RaceCallout",
}

local Tags = {
	Patch = "Patch",
	PatchSlot = "PatchSlot",
	SeasonalDecor = "SeasonalDecor",
	FairNpc = "FairNpc",
	FreePatchDecor = "FreePatchDecor",
	GrowerPumpkin = "GrowerPumpkin",
	CountryMover = "CountryMover", -- Drop 3: the countryside's movers (CountrysideLife)
	PrizeBed = "PrizeBed", -- Drop 4: the Prize Pumpkin Field's six beds (SeasonService, Season)
	FolkMark = "FolkMark", -- Drop 4.1: the people's route marks, Attachments (FairFolk)
	CatMark = "CatMark", -- Drop 4.1.4: Marmalade's marks, Attachments with a MarkId (StallCat)
	-- Drop 5 (architecture-v2-drop5 Tags; the world-builder's): the games' start marks and signs,
	-- the ducklings' spots and home, and the props that answer back
	GameStart = "GameStart",
	GameSign = "GameSign",
	DuckSpot = "DuckSpot",
	DuckHome = "DuckHome",
	PropReaction = "PropReaction",
	SitSpot = "SitSpot",
	RideSpot = "RideSpot", -- Drop 5.1 (S3): the trailer's ride mark, an Attachment (PropLife)
}

-- TutorialStep values; Balance.Tutorial.DoneStep (6) follows Replanted.
local TutorialSteps = {
	Start = 0,
	Planted = 1,
	Watered = 2,
	Harvested = 3,
	Bought = 4,
	Replanted = 5,
}

-- Drop 4.1 (architecture-v2-drop4-1 A1): the loading programme's rows; ties of priority keep this
-- order. Every row is a free thing to do: no price, no pass, no hurry, dates and days only.
local LoadingCards: { LoadingCard } = {
	{
		id = "eveningnow",
		rule = "eveningNow",
		priority = 100,
		icon = "@event",
		picture = "Evening",
		name = "LoadEveningNowName",
		when = "LoadEveningNowWhen",
		lead = "LoadEveningNowLead",
	},
	{
		id = "finaleday",
		rule = "finaleDay",
		priority = 99,
		icon = "Items.Medal_Gold",
		picture = "Finale",
		name = "LoadFinaleDayName",
		when = "LoadFinaleDayWhen",
		lead = "LoadFinaleDayLead",
	},
	{
		id = "halloweenweekend",
		rule = "dates",
		priority = 98,
		icon = "Items.Event_LanternNight",
		picture = "Lantern",
		name = "LoadWeekendName",
		when = "LoadWeekendWhen",
		lead = "LoadWeekendLead",
		from = 1793318400, -- Fri 30 Oct 2026 00:00 UTC ...
		to = 1793577600, -- ... to Mon 2 Nov 00:00 UTC
	},
	{
		id = "opening",
		rule = "beforeOpen",
		priority = 95,
		icon = "Items.Prize",
		picture = "Opening",
		name = "LoadOpeningName",
		when = "LoadOpeningWhen",
		lead = "LoadOpeningLead",
	},
	{
		id = "results",
		rule = "finaleDone",
		priority = 95,
		icon = "Items.Medal_Gold",
		picture = "Finale",
		name = "LoadResultsName",
		when = "LoadResultsWhen",
		lead = "LoadResultsLead",
	},
	{
		id = "lantern",
		rule = "window",
		priority = 92,
		prioritySoon = 80,
		icon = "Items.Event_LanternNight",
		picture = "Lantern",
		name = "LoadLanternName",
		when = "LoadLanternWhen",
		whenSoon = "LoadLanternWhenSoon",
		lead = "LoadLanternLead",
		window = "halloween",
		leadSeconds = 345600, -- four days: "soon" from Thu 22 Oct 00:00 UTC
	},
	{
		id = "season",
		rule = "seasonOpen",
		priority = 90,
		icon = "Items.Prize",
		picture = "Field",
		name = "LoadSeasonName",
		when = "LoadSeasonWhen",
		whenOne = "LoadSeasonWhenOne",
		lead = "LoadSeasonLead",
	},
	{
		id = "over",
		rule = "afterEnd",
		priority = 90,
		icon = "Items.Prize",
		picture = "Field",
		name = "LoadOverName",
		when = "LoadOverWhen",
		lead = "LoadOverLead",
	},
	{
		id = "week",
		rule = "weekRace",
		priority = 85,
		icon = "@raceCrop",
		picture = "Week",
		name = "LoadWeekName",
		when = "LoadWeekWhen",
		lead = "LoadWeekLead",
	},
	{
		id = "encore",
		rule = "weekEncore",
		priority = 85,
		icon = "Items.SeedBag",
		picture = "Week",
		name = "LoadEncoreName",
		when = "LoadEncoreWhen",
		lead = "LoadEncoreLead",
	},
	{
		id = "evenings",
		rule = "eveningNext",
		priority = 70,
		icon = "@nextEvent",
		picture = "Evening",
		name = "LoadEveningsName",
		when = "LoadEveningsWhen",
		lead = "LoadEveningsLead",
	},
	{
		id = "weighoff",
		rule = "always",
		priority = 40,
		icon = "Items.Contest_1st",
		picture = "Weighoff",
		name = "LoadWeighOffName",
		when = "LoadWeighOffWhen",
		lead = "LoadWeighOffLead",
	},
	{
		id = "grow",
		rule = "always",
		priority = 30,
		icon = "Crops.atlantic.plain",
		picture = "Grow",
		name = "LoadGrowName",
		when = "LoadGrowWhen",
		lead = "LoadGrowLead",
	},
	-- Drop 5 (rebase 185 B6): the fair's games, each shown only while the games are open
	-- (featuredGame and dayGame need it; the fairgames row says so). A game that is not enabled
	-- keeps its rows, which never show.
	{
		id = "fairgames",
		rule = "dates",
		priority = 96, -- after the Halloween weekend (98), through the Regatta's featured week
		icon = "Items.FairCard",
		picture = "Regatta",
		name = "LoadGamesName",
		when = "LoadGamesWhen",
		lead = "LoadGamesLead",
		from = 1792800000, -- Sat 24 Oct 2026 00:00 UTC (decisions 80-81) ...
		to = 1794585600, -- ... to Fri 13 Nov 16:00 UTC
		whileFairOpen = true,
	},
	{
		id = "featured_guess",
		rule = "featuredGame",
		priority = 88,
		icon = "Items.Game_guess",
		picture = "Guess",
		name = "LoadGameName",
		when = "LoadFeaturedWhen",
		lead = "LoadGuessLead",
		game = "guess",
	},
	{
		id = "featured_ducks",
		rule = "featuredGame",
		priority = 88,
		icon = "Items.Game_ducks",
		picture = "Ducks",
		name = "LoadGameName",
		when = "LoadFeaturedWhen",
		lead = "LoadDucksLead",
		game = "ducks",
	},
	{
		id = "featured_regatta",
		rule = "featuredGame",
		priority = 88,
		icon = "Items.Game_regatta",
		picture = "Regatta",
		name = "LoadGameName",
		when = "LoadFeaturedWhen",
		lead = "LoadRegattaLead",
		game = "regatta",
	},
	{
		id = "featured_pull",
		rule = "featuredGame",
		priority = 88,
		icon = "Items.Game_pull",
		picture = "Pull",
		name = "LoadGameName",
		when = "LoadFeaturedWhen",
		lead = "LoadPullLead",
		game = "pull",
	},
	{
		id = "featured_kite",
		rule = "featuredGame",
		priority = 88,
		icon = "Items.Game_kite",
		picture = "Kite",
		name = "LoadGameName",
		when = "LoadFeaturedWhen",
		lead = "LoadKiteLead",
		game = "kite",
	},
	{
		id = "day_guess",
		rule = "dayGame",
		priority = 60,
		icon = "Items.Game_guess",
		picture = "Guess",
		name = "LoadGameName",
		when = "LoadDayGameWhen",
		lead = "LoadGuessLead",
		game = "guess",
	},
	{
		id = "day_ducks",
		rule = "dayGame",
		priority = 60,
		icon = "Items.Game_ducks",
		picture = "Ducks",
		name = "LoadGameName",
		when = "LoadDayGameWhen",
		lead = "LoadDucksLead",
		game = "ducks",
	},
	{
		id = "day_regatta",
		rule = "dayGame",
		priority = 60,
		icon = "Items.Game_regatta",
		picture = "Regatta",
		name = "LoadGameName",
		when = "LoadDayGameWhen",
		lead = "LoadRegattaLead",
		game = "regatta",
	},
	{
		id = "day_pull",
		rule = "dayGame",
		priority = 60,
		icon = "Items.Game_pull",
		picture = "Pull",
		name = "LoadGameName",
		when = "LoadDayGameWhen",
		lead = "LoadPullLead",
		game = "pull",
	},
	{
		id = "day_kite",
		rule = "dayGame",
		priority = 60,
		icon = "Items.Game_kite",
		picture = "Kite",
		name = "LoadGameName",
		when = "LoadDayGameWhen",
		lead = "LoadKiteLead",
		game = "kite",
	},
}

-- Drop 4.1 (B1, B3): the fair's people and the growers' giants. The Hub growers' names come from
-- FairGrowers (by growerIndex); a visitor carries no name and no badge.
local FairFolk: { FolkPerson } = {
	{
		id = "pip", -- the keeper's giant only (FairLife keeps the keeper)
		name = "Pip",
		growerIndex = 0,
		route = "",
		bed = 1,
		plantDelaySeconds = 240,
		tendHours = { 6 },
		restWeekdays = {},
		face = "kitty", -- S4: its giant's lantern face in Halloween week (handoff 143)
		story = "GrowerStoryPip",
		lines = {},
	},
	{
		id = "fern",
		role = "PlateGrowerMark",
		growerIndex = 1,
		route = "",
		rota = "trip_fern",
		bed = 2,
		plantDelaySeconds = 120,
		tendHours = { 12 },
		restWeekdays = {},
		face = "smile",
		story = "GrowerStoryFern",
		shirtHex = "#c8653a", -- Fairgoer1's torso (report 141 section 9)
		lines = { "FernHello", "FernGames", "FernTip1", "FernTip2", "FernTip3", "FernTip4" },
		bestLine = "FernBest",
		beatenLine = "FernBeaten",
	},
	{
		id = "theo",
		role = "PlateGrowerMark",
		growerIndex = 2,
		route = "",
		rota = "trip_theo",
		bed = 3,
		plantDelaySeconds = 300,
		tendHours = { 9, 18 },
		restWeekdays = {},
		face = "wow",
		story = "GrowerStoryTheo",
		shirtHex = "#6f8f3a", -- Fairgoer2's torso (report 141 section 9)
		lines = {
			"TheoHello",
			"TheoGames",
			"TheoPull",
			"TheoTip1",
			"TheoTip2",
			"TheoTip3",
			"TheoTip4",
		},
		bestLine = "TheoBest",
		beatenLine = "TheoBeaten",
	},
	{
		id = "mabel",
		role = "PlateGrowerMark",
		growerIndex = 3,
		route = "",
		rota = "trip_mabel",
		bed = 6,
		plantDelaySeconds = 30,
		tendHours = { 1, 7, 13, 19 },
		restWeekdays = {},
		face = "stars",
		story = "GrowerStoryMabel",
		shirtHex = "#d9b84a", -- Fairgoer3's torso (report 141 section 9)
		lines = {
			"MabelHello",
			"MabelGames",
			"MabelTip1",
			"MabelTip2",
			"MabelTip3",
			"MabelTip4",
		},
		bestLine = "MabelBest",
		beatenLine = "MabelBeaten",
	},
	{
		id = "board", -- the Records Board regular (Fairgoer4)
		growerIndex = 0,
		hubHome = "Board",
		route = "board",
		bed = 0,
		plantDelaySeconds = 0,
		tendHours = {},
		restWeekdays = {},
		lines = { "BoardHello", "BoardGuess", "BoardTip1", "BoardTip2" },
	},
	{
		id = "rosie",
		name = "Rosie",
		role = "PlateGrowerMark",
		growerIndex = 0,
		template = "Rosie",
		route = "rosie",
		away = "rosie_away",
		bed = 4,
		plantDelaySeconds = 60,
		tendHours = { 7, 13, 20 },
		restWeekdays = {},
		face = "wink",
		story = "GrowerStoryRosie",
		shirtHex = "#e3699b",
		lines = {
			"RosieHello",
			"RosieGames",
			"RosieWait",
			"RosieTip1",
			"RosieTip2",
			"RosieTip3",
			"RosieTip4",
			"RosieTip5",
		},
		bestLine = "RosieBest",
	},
	{
		id = "bert",
		name = "Bert",
		role = "PlateGrowerMark",
		growerIndex = 0,
		template = "Bert",
		route = "bert",
		away = "bert_away",
		bed = 5,
		plantDelaySeconds = 600,
		tendHours = { 15 },
		restWeekdays = { 0 }, -- Sundays off
		face = "sleepy",
		story = "GrowerStoryBert",
		shirtHex = "#c9a46a",
		lines = {
			"BertHello",
			"BertGames",
			"BertWait",
			"BertTip1",
			"BertTip2",
			"BertTip3",
			"BertTip4",
			"BertTip5",
		},
		bestLine = "BertBest",
	},
	{
		id = "parent", -- a fairgoer, unnamed
		growerIndex = 0,
		template = "FolkParent",
		route = "family",
		bed = 0,
		plantDelaySeconds = 0,
		tendHours = {},
		restWeekdays = {},
		lines = {
			"FamilyHello1",
			"FamilyCard",
			"FamilyGather",
			"FamilyHello2",
			"FamilyGolden",
			"FamilyLantern",
			"FamilyHello3",
			"FamilyHello4",
		},
	},
	{
		id = "child", -- a fairgoer's child, unnamed, on the parent's line
		growerIndex = 0,
		template = "FolkChild",
		route = "family",
		follows = "parent",
		bed = 0,
		plantDelaySeconds = 0,
		tendHours = {},
		restWeekdays = {},
		lines = { "KidHello", "KidDucks" },
	},
}

-- Drop 4.1 (B2): the routes over the FolkMarks (MarkIds), each step chain one of report 141's
-- proved chains (section 4: only its directed legs, Bert by X_Y2; the board's is report 145's
-- board_direct, section 3.5) with the experience handoff's acts, pauses and shares (report 143
-- section 5). FolkRules.compileRoute derives every time. Fix round 3 (playtest 154 #2, report
-- 159 section 6): X_B1 to X_V4 and X_V2a to X_V2b cross the field slab's step through an edge
-- pair (e on the slab's edge, t on the Terrain beyond it), so the feet follow the floor but for
-- that curb step.
local FolkRoutes: { FolkRoute } = {
	{
		id = "family", -- the parent; the child trails it, taking the pairMarks
		steps = {
			{ mark = "C5", kind = "anchor", act = "Watch", pairMark = "C6" },
			{ mark = "F2", kind = "pause", seconds = 6, act = "Point" }, -- the growers' row
			{ mark = "F3", kind = "walk" },
			{ mark = "F4", kind = "walk" },
			{ mark = "X_F4S4", kind = "walk" },
			{ mark = "S4", kind = "pause", seconds = 6, act = "Look" }, -- Patch 6 front
			{ mark = "S3", kind = "walk" },
			{ mark = "S2", kind = "pause", seconds = 6, act = "Look" }, -- Patch 5 front
			{ mark = "S1", kind = "walk" },
			{ mark = "X_S1W", kind = "pause", seconds = 6, act = "Look" }, -- Patch 4 front
			{ mark = "S1", kind = "walk" },
			{ mark = "S8", kind = "walk" },
			{ mark = "X_S8P3", kind = "walk" },
			{ mark = "P3", kind = "walk" },
			{ mark = "P2", kind = "pause", seconds = 8, act = "Look" }, -- the stall front
			{ mark = "P1", kind = "walk" },
			{ mark = "X_P1N9", kind = "walk" },
			{ mark = "N9", kind = "walk" },
			{ mark = "N1", kind = "walk" },
			{ mark = "X_N1W", kind = "pause", seconds = 6, act = "Look" }, -- Patch 1 front
			{ mark = "N1", kind = "walk" },
			{ mark = "N2", kind = "pause", seconds = 8, act = "Point" }, -- the Records Board
			{ mark = "N3", kind = "walk" },
			{ mark = "N4", kind = "walk" },
			{ mark = "N5", kind = "pause", seconds = 6, act = "Look" }, -- Patch 3 front
			{ mark = "N6", kind = "walk" },
			{ mark = "N7", kind = "walk" },
			{ mark = "N8", kind = "walk" },
			{ mark = "X_N6C7", kind = "walk" },
			{ mark = "X_N6C7b", kind = "walk" },
			{ mark = "X_N6C7c", kind = "walk" },
			{ mark = "S7", kind = "walk" },
			{ mark = "S6", kind = "walk" },
			{ mark = "S5", kind = "walk" },
			{ mark = "C7", kind = "linger", share = 1, act = "Chat", pairMark = "C8" }, -- the yard
			{ mark = "C5", kind = "anchor" },
		},
	},
	{
		id = "rosie", -- after the opening; about 7 minutes a round at Bed 4
		steps = {
			{ mark = "C9", kind = "anchor", act = "Watch" },
			{ mark = "N6", kind = "walk" },
			{ mark = "N5", kind = "walk" },
			{ mark = "X_E1", kind = "walk" },
			{ mark = "X_E2", kind = "walk" },
			{ mark = "X_E3", kind = "walk" },
			{ mark = "X_G1", kind = "walk" },
			{ mark = "R1", kind = "pause", seconds = 4, act = "Look" }, -- into the field
			{ mark = "R2", kind = "walk" },
			{ mark = "R3", kind = "walk" },
			{ mark = "R4", kind = "walk" },
			{ mark = "X_B1", kind = "walk" },
			{ mark = "X_B1e", kind = "walk" },
			{ mark = "X_B1t", kind = "walk" },
			{ mark = "X_V4", kind = "walk" },
			{ mark = "T4W", kind = "tend", share = 1, act = "Tend" }, -- Bed 4
			{ mark = "X_V4", kind = "walk" },
			{ mark = "X_B1t", kind = "walk" },
			{ mark = "X_B1e", kind = "walk" },
			{ mark = "X_B1", kind = "walk" },
			{ mark = "R5", kind = "walk" },
			{ mark = "R6", kind = "walk" },
			{ mark = "R7", kind = "walk" },
			{ mark = "R8", kind = "walk" },
			{ mark = "X_G1", kind = "walk" },
			{ mark = "X_E3", kind = "walk" },
			{ mark = "X_E2", kind = "walk" },
			{ mark = "X_E1", kind = "walk" },
			{ mark = "N5", kind = "walk" },
			{ mark = "N6", kind = "walk" },
			{ mark = "C9", kind = "anchor" },
		},
	},
	{
		id = "rosie_away", -- before the opening, or while Bed 4 is taken
		steps = {
			{ mark = "C9", kind = "anchor", act = "Watch" },
			{ mark = "N6", kind = "walk" },
			{ mark = "N5", kind = "walk" },
			{ mark = "N4", kind = "walk" },
			{ mark = "N3", kind = "walk" },
			{ mark = "N2", kind = "pause", seconds = 8, act = "Look" }, -- the Records Board
			{ mark = "N1", kind = "walk" },
			{ mark = "N9", kind = "walk" },
			{ mark = "N8", kind = "walk" },
			{ mark = "N7", kind = "walk" },
			{ mark = "N6", kind = "walk" },
			{ mark = "C9", kind = "linger", share = 1, act = "Watch" },
			{ mark = "C9", kind = "anchor" },
		},
	},
	{
		id = "bert", -- the stage, then Bed 5 by its back mouth (141 #5)
		steps = {
			{ mark = "C10", kind = "anchor", act = "Watch" },
			{ mark = "C10", kind = "linger", share = 0.35, act = "Watch" },
			{ mark = "X_Y2", kind = "walk" },
			{ mark = "N6", kind = "walk" },
			{ mark = "N5", kind = "walk" },
			{ mark = "X_E1", kind = "walk" },
			{ mark = "X_E2", kind = "walk" },
			{ mark = "X_E3", kind = "walk" },
			{ mark = "X_G1", kind = "walk" },
			{ mark = "R1", kind = "pause", seconds = 4, act = "Look" }, -- into the field
			{ mark = "R2", kind = "walk" },
			{ mark = "R3", kind = "walk" },
			{ mark = "R4", kind = "walk" },
			{ mark = "X_B1", kind = "walk" },
			{ mark = "X_B1e", kind = "walk" },
			{ mark = "X_B1t", kind = "walk" },
			{ mark = "X_V4", kind = "walk" },
			{ mark = "X_V5a", kind = "walk" },
			{ mark = "X_V5b", kind = "walk" },
			{ mark = "X_B2", kind = "walk" },
			{ mark = "T5W", kind = "tend", share = 0.65, act = "Tend" }, -- Bed 5
			{ mark = "X_B2", kind = "walk" },
			{ mark = "X_V5b", kind = "walk" },
			{ mark = "X_V5a", kind = "walk" },
			{ mark = "X_V4", kind = "walk" },
			{ mark = "X_B1t", kind = "walk" },
			{ mark = "X_B1e", kind = "walk" },
			{ mark = "X_B1", kind = "walk" },
			{ mark = "R5", kind = "walk" },
			{ mark = "R6", kind = "walk" },
			{ mark = "R7", kind = "walk" },
			{ mark = "R8", kind = "walk" },
			{ mark = "X_G1", kind = "walk" },
			{ mark = "X_E3", kind = "walk" },
			{ mark = "X_E2", kind = "walk" },
			{ mark = "X_E1", kind = "walk" },
			{ mark = "N5", kind = "walk" },
			{ mark = "N6", kind = "walk" },
			{ mark = "X_Y2", kind = "walk" },
			{ mark = "C10", kind = "anchor" },
		},
	},
	{
		id = "bert_away", -- before the opening, or while Bed 5 is taken
		steps = {
			{ mark = "C10", kind = "anchor", act = "Watch" },
			{ mark = "X_Y2", kind = "walk" },
			{ mark = "N6", kind = "walk" },
			{ mark = "N5", kind = "walk" },
			{ mark = "N4", kind = "walk" },
			{ mark = "N3", kind = "pause", seconds = 6, act = "Look" }, -- Patch 2 front
			{ mark = "N4", kind = "walk" },
			{ mark = "N5", kind = "walk" },
			{ mark = "N6", kind = "walk" },
			{ mark = "X_Y2", kind = "walk" },
			{ mark = "C10", kind = "linger", share = 1, act = "Watch" },
			{ mark = "C10", kind = "anchor" },
		},
	},
	{
		id = "board", -- the Records Board regular (Fairgoer4); report 145's board_direct
		steps = {
			{ mark = "C2", kind = "anchor", act = "Watch" },
			{ mark = "N3", kind = "walk" },
			{ mark = "X_N3HB", kind = "walk" },
			{ mark = "H_BOARD", kind = "linger", share = 1, act = "Look" }, -- the board
			{ mark = "X_N3HB", kind = "walk" },
			{ mark = "N3", kind = "walk" },
			{ mark = "C2", kind = "anchor" },
		},
	},
	{
		id = "trip_fern", -- S1: a grower's tend trip on its rota round
		steps = {
			{ mark = "H_FERN", kind = "anchor", act = "Watch" },
			{ mark = "X_Y1", kind = "walk" },
			{ mark = "S5", kind = "walk" },
			{ mark = "S6", kind = "walk" },
			{ mark = "S7", kind = "walk" },
			{ mark = "X_N6C7c", kind = "walk" },
			{ mark = "X_N6C7b", kind = "walk" },
			{ mark = "X_N6C7", kind = "walk" },
			{ mark = "N8", kind = "walk" },
			{ mark = "N7", kind = "walk" },
			{ mark = "N6", kind = "walk" },
			{ mark = "X_Y2", kind = "walk" },
			{ mark = "X_E1", kind = "walk" },
			{ mark = "X_E2", kind = "walk" },
			{ mark = "X_E3", kind = "walk" },
			{ mark = "X_G1", kind = "walk" },
			{ mark = "R1", kind = "walk" },
			{ mark = "R2", kind = "walk" }, -- Drop 5: the crossing moved (rebase 185)
			{ mark = "X_V2a", kind = "walk" },
			{ mark = "X_V2ae", kind = "walk" },
			{ mark = "X_V2at", kind = "walk" },
			{ mark = "X_V2b", kind = "walk" },
			{ mark = "X_V2c", kind = "walk" },
			{ mark = "X_V2", kind = "walk" },
			{ mark = "T2R", kind = "tend", share = 1, act = "Tend" }, -- Bed 2
			{ mark = "X_V2", kind = "walk" },
			{ mark = "X_V2c", kind = "walk" },
			{ mark = "X_V2b", kind = "walk" },
			{ mark = "X_V2at", kind = "walk" },
			{ mark = "X_V2ae", kind = "walk" },
			{ mark = "X_V2a", kind = "walk" },
			{ mark = "R7", kind = "walk" }, -- Drop 5: the crossing moved (rebase 185)
			{ mark = "R8", kind = "walk" },
			{ mark = "X_G1", kind = "walk" },
			{ mark = "X_E3", kind = "walk" },
			{ mark = "X_E2", kind = "walk" },
			{ mark = "X_E1", kind = "walk" },
			{ mark = "X_Y2", kind = "walk" },
			{ mark = "N6", kind = "walk" },
			{ mark = "N7", kind = "walk" },
			{ mark = "N8", kind = "walk" },
			{ mark = "X_N6C7", kind = "walk" },
			{ mark = "X_N6C7b", kind = "walk" },
			{ mark = "X_N6C7c", kind = "walk" },
			{ mark = "S7", kind = "walk" },
			{ mark = "S6", kind = "walk" },
			{ mark = "S5", kind = "walk" },
			{ mark = "X_Y1", kind = "walk" },
			{ mark = "H_FERN", kind = "anchor" },
		},
	},
	{
		id = "trip_theo", -- S1
		steps = {
			{ mark = "H_THEO", kind = "anchor", act = "Watch" },
			{ mark = "X_Y1", kind = "walk" },
			{ mark = "S5", kind = "walk" },
			{ mark = "S6", kind = "walk" },
			{ mark = "S7", kind = "walk" },
			{ mark = "X_N6C7c", kind = "walk" },
			{ mark = "X_N6C7b", kind = "walk" },
			{ mark = "X_N6C7", kind = "walk" },
			{ mark = "N8", kind = "walk" },
			{ mark = "N7", kind = "walk" },
			{ mark = "N6", kind = "walk" },
			{ mark = "X_Y2", kind = "walk" },
			{ mark = "X_E1", kind = "walk" },
			{ mark = "X_E2", kind = "walk" },
			{ mark = "X_E3", kind = "walk" },
			{ mark = "X_G1", kind = "walk" },
			{ mark = "R1", kind = "walk" },
			{ mark = "R2", kind = "walk" }, -- Drop 5: the crossing moved (rebase 185)
			{ mark = "X_V2a", kind = "walk" },
			{ mark = "X_V2ae", kind = "walk" },
			{ mark = "X_V2at", kind = "walk" },
			{ mark = "X_V2b", kind = "walk" },
			{ mark = "X_V2c", kind = "walk" },
			{ mark = "X_V2", kind = "walk" },
			{ mark = "X_V3", kind = "walk" },
			{ mark = "T3R", kind = "tend", share = 1, act = "Tend" }, -- Bed 3
			{ mark = "X_V3", kind = "walk" },
			{ mark = "X_V2", kind = "walk" },
			{ mark = "X_V2c", kind = "walk" },
			{ mark = "X_V2b", kind = "walk" },
			{ mark = "X_V2at", kind = "walk" },
			{ mark = "X_V2ae", kind = "walk" },
			{ mark = "X_V2a", kind = "walk" },
			{ mark = "R7", kind = "walk" }, -- Drop 5: the crossing moved (rebase 185)
			{ mark = "R8", kind = "walk" },
			{ mark = "X_G1", kind = "walk" },
			{ mark = "X_E3", kind = "walk" },
			{ mark = "X_E2", kind = "walk" },
			{ mark = "X_E1", kind = "walk" },
			{ mark = "X_Y2", kind = "walk" },
			{ mark = "N6", kind = "walk" },
			{ mark = "N7", kind = "walk" },
			{ mark = "N8", kind = "walk" },
			{ mark = "X_N6C7", kind = "walk" },
			{ mark = "X_N6C7b", kind = "walk" },
			{ mark = "X_N6C7c", kind = "walk" },
			{ mark = "S7", kind = "walk" },
			{ mark = "S6", kind = "walk" },
			{ mark = "S5", kind = "walk" },
			{ mark = "X_Y1", kind = "walk" },
			{ mark = "H_THEO", kind = "anchor" },
		},
	},
	{
		id = "trip_mabel", -- S1
		steps = {
			{ mark = "H_MABEL", kind = "anchor", act = "Watch" },
			{ mark = "X_Y1", kind = "walk" },
			{ mark = "S5", kind = "walk" },
			{ mark = "S6", kind = "walk" },
			{ mark = "S7", kind = "walk" },
			{ mark = "X_N6C7c", kind = "walk" },
			{ mark = "X_N6C7b", kind = "walk" },
			{ mark = "X_N6C7", kind = "walk" },
			{ mark = "N8", kind = "walk" },
			{ mark = "N7", kind = "walk" },
			{ mark = "N6", kind = "walk" },
			{ mark = "X_Y2", kind = "walk" },
			{ mark = "X_E1", kind = "walk" },
			{ mark = "X_E2", kind = "walk" },
			{ mark = "X_E3", kind = "walk" },
			{ mark = "X_G1", kind = "walk" },
			{ mark = "R1", kind = "walk" },
			{ mark = "R2", kind = "walk" },
			{ mark = "R3", kind = "walk" },
			{ mark = "R4", kind = "walk" },
			{ mark = "X_B1", kind = "walk" },
			{ mark = "X_B1e", kind = "walk" },
			{ mark = "X_B1t", kind = "walk" },
			{ mark = "X_V4", kind = "walk" },
			{ mark = "X_V5a", kind = "walk" },
			{ mark = "X_V5b", kind = "walk" },
			{ mark = "X_B2", kind = "walk" },
			{ mark = "X_V6", kind = "walk" },
			{ mark = "T6R", kind = "tend", share = 1, act = "Tend" }, -- Bed 6
			{ mark = "X_V6", kind = "walk" },
			{ mark = "X_B2", kind = "walk" },
			{ mark = "X_V5b", kind = "walk" },
			{ mark = "X_V5a", kind = "walk" },
			{ mark = "X_V4", kind = "walk" },
			{ mark = "X_B1t", kind = "walk" },
			{ mark = "X_B1e", kind = "walk" },
			{ mark = "X_B1", kind = "walk" },
			{ mark = "R5", kind = "walk" },
			{ mark = "R6", kind = "walk" },
			{ mark = "R7", kind = "walk" },
			{ mark = "R8", kind = "walk" },
			{ mark = "X_G1", kind = "walk" },
			{ mark = "X_E3", kind = "walk" },
			{ mark = "X_E2", kind = "walk" },
			{ mark = "X_E1", kind = "walk" },
			{ mark = "X_Y2", kind = "walk" },
			{ mark = "N6", kind = "walk" },
			{ mark = "N7", kind = "walk" },
			{ mark = "N8", kind = "walk" },
			{ mark = "X_N6C7", kind = "walk" },
			{ mark = "X_N6C7b", kind = "walk" },
			{ mark = "X_N6C7c", kind = "walk" },
			{ mark = "S7", kind = "walk" },
			{ mark = "S6", kind = "walk" },
			{ mark = "S5", kind = "walk" },
			{ mark = "X_Y1", kind = "walk" },
			{ mark = "H_MABEL", kind = "anchor" },
		},
	},
}

-- Drop 4.1 (B5): the context a folk line needs, by Lines key ("seasonOpen", "beforeOpen", "gather",
-- "evening:<FairEvents id>" or a Seasons dressing id; Drop 5: "fair" or "game:<FairGames id>"); a
-- key with no entry is always allowed.
local FolkLineWhen: { [string]: string } = {
	RosieTip1 = "seasonOpen",
	RosieTip2 = "seasonOpen",
	RosieTip3 = "seasonOpen",
	RosieTip5 = "halloween",
	RosieWait = "beforeOpen",
	BertTip1 = "seasonOpen",
	BertTip2 = "seasonOpen",
	BertTip4 = "seasonOpen",
	BertTip5 = "seasonOpen",
	BertWait = "beforeOpen",
	MabelTip2 = "seasonOpen",
	TheoTip2 = "seasonOpen",
	FamilyHello3 = "seasonOpen",
	FamilyGolden = "evening:goldenhour",
	FamilyLantern = "evening:lanternnight",
	FamilyGather = "gather",
	-- Drop 5 (rebase 185 B5): said only while the fair's games are open and not paused ("fair"),
	-- and for "game:<id>" only while that game is enabled
	RosieGames = "game:regatta",
	MabelGames = "game:regatta",
	TheoGames = "game:guess",
	TheoPull = "game:pull",
	FernGames = "game:ducks",
	BertGames = "game:kite",
	FamilyCard = "fair",
	KidDucks = "game:ducks",
	BoardGuess = "game:guess",
}

-- Drop 4.1.4 "Marmalade's rounds" (report 206; art/board-cat/marks.json "routes"): his three
-- rounds, each from CAT_LAND (the hop down) to CAT_TAKEOFF (the hop up). Their order is the draw's
-- (CatRules: Random.new(Cat.Seed + n), by weight), so append rows; never reorder one.
local CatRoutes: { CatRoute } = {
	{
		id = "lantern", -- round the lantern post and onto the green
		weight = 5,
		steps = {
			{ kind = "walk", mark = "CAT_A1" },
			{ kind = "walk", mark = "CAT_A2" },
			{ kind = "stop", mark = "CAT_A2", act = "Sniff", seconds = 1.5 },
			{ kind = "rub", mark = "CAT_A3" },
			{ kind = "walk", mark = "CAT_A4" },
			{ kind = "walk", mark = "CAT_A5" },
			{ kind = "walk", mark = "CAT_A6" },
			{ kind = "sit", mark = "CAT_A6", act = "Look", seconds = 4 },
			{ kind = "walk", mark = "CAT_A7" },
			{ kind = "walk", mark = "CAT_TAKEOFF" },
		},
	},
	{
		id = "cornyard", -- along the stall's side to the corn and the road
		weight = 2,
		steps = {
			{ kind = "walk", mark = "CAT_B1" },
			{ kind = "walk", mark = "CAT_B2" },
			{ kind = "walk", mark = "CAT_B3" },
			{ kind = "stop", mark = "CAT_B3", act = "Sniff", seconds = 2 },
			{ kind = "walk", mark = "CAT_B4" },
			{ kind = "sit", mark = "CAT_B4", act = "Look", seconds = 4 },
			{ kind = "walk", mark = "CAT_B5" },
			{ kind = "walk", mark = "CAT_B6" },
			{ kind = "walk", mark = "CAT_TAKEOFF" },
		},
	},
	{
		id = "wash", -- a wash by the counter
		weight = 3,
		steps = {
			{ kind = "walk", mark = "CAT_C1" },
			{ kind = "sit", mark = "CAT_C1", act = "Wash", seconds = 5 },
			{ kind = "walk", mark = "CAT_TAKEOFF" },
		},
	},
}

-- Drop 4.1.4 (marks.json "poses"): his poses on Marmalade_Walk's rig, each joint's turns in degrees,
-- CFrame.Angles about the listed axes in order, about the joint's pivot in the part's own axes (-Z
-- his front, +X his right; x positive is a paw forward, the nose up or the tail's tip back), and the
-- drop of his pivot (the paws' centre) in studs. Sit's and Wash's Root and drop are
-- Balance.Cat.SitTiltDegrees and SitDropStuds, Loaf's drop LoafDropStuds (CatRules checks). A rub's
-- legs walk (CatGait), so Rub holds only the lean.
local CatPoses: { [string]: CatPose } = {
	Stand = { drop = 0, joints = {} }, -- the rig's rest
	Sit = {
		drop = 0.57,
		joints = {
			Root = { axes = "x", degrees = { 35 } },
			FrontLeft = { axes = "x", degrees = { -35 } },
			FrontRight = { axes = "x", degrees = { -35 } },
			HindLeft = { axes = "x", degrees = { 55 } },
			HindRight = { axes = "x", degrees = { 55 } },
			Neck = { axes = "xy", degrees = { -35, 0 } },
			Tail = { axes = "yxz", degrees = { 60, 85, 0 } },
		},
	},
	Crouch = {
		drop = 0.12,
		joints = {
			Root = { axes = "x", degrees = { -8 } },
			FrontLeft = { axes = "x", degrees = { -22 } },
			FrontRight = { axes = "x", degrees = { -22 } },
			HindLeft = { axes = "x", degrees = { 26 } },
			HindRight = { axes = "x", degrees = { 26 } },
			Neck = { axes = "x", degrees = { -12 } },
			Tail = { axes = "x", degrees = { 20 } },
		},
	},
	LeapDown = {
		drop = 0,
		joints = {
			Root = { axes = "x", degrees = { -16 } },
			FrontLeft = { axes = "x", degrees = { 48 } },
			FrontRight = { axes = "x", degrees = { 44 } },
			HindLeft = { axes = "x", degrees = { -42 } },
			HindRight = { axes = "x", degrees = { -38 } },
			Neck = { axes = "x", degrees = { 8 } },
			Tail = { axes = "x", degrees = { 40 } },
		},
	},
	Land = {
		drop = 0.08,
		joints = {
			Root = { axes = "x", degrees = { -5 } },
			FrontLeft = { axes = "x", degrees = { -14 } },
			FrontRight = { axes = "x", degrees = { -12 } },
			HindLeft = { axes = "x", degrees = { 16 } },
			HindRight = { axes = "x", degrees = { 18 } },
			Neck = { axes = "x", degrees = { -6 } },
			Tail = { axes = "x", degrees = { 10 } },
		},
	},
	LeapUp = {
		drop = 0,
		joints = {
			Root = { axes = "x", degrees = { 22 } },
			FrontLeft = { axes = "x", degrees = { 52 } },
			FrontRight = { axes = "x", degrees = { 48 } },
			HindLeft = { axes = "x", degrees = { -34 } },
			HindRight = { axes = "x", degrees = { -30 } },
			Neck = { axes = "x", degrees = { -14 } },
			Tail = { axes = "x", degrees = { 32 } },
		},
	},
	Loaf = { -- lying along the counter for Pip, his head turned to the customers
		drop = 0.6,
		joints = {
			FrontLeft = { axes = "x", degrees = { 90 } },
			FrontRight = { axes = "x", degrees = { 90 } },
			HindLeft = { axes = "x", degrees = { 90 } },
			HindRight = { axes = "x", degrees = { 90 } },
			Neck = { axes = "xy", degrees = { 10, -50 } },
			Tail = { axes = "yx", degrees = { 75, 92 } },
		},
	},
	Wash = { -- a sit with a paw to his mouth, three licks
		drop = 0.57,
		licks = 3,
		lickDegrees = 6,
		joints = {
			Root = { axes = "x", degrees = { 35 } },
			FrontLeft = { axes = "x", degrees = { -35 } },
			FrontRight = { axes = "xz", degrees = { 42, 10 } },
			HindLeft = { axes = "x", degrees = { 55 } },
			HindRight = { axes = "x", degrees = { 55 } },
			Neck = { axes = "xy", degrees = { -57, -14 } },
			Tail = { axes = "yxz", degrees = { 60, 85, 0 } },
		},
	},
	Stretch = { -- after Pip: front legs forward, rump up
		drop = 0.224,
		joints = {
			Root = { axes = "x", degrees = { -14 } },
			FrontLeft = { axes = "x", degrees = { 64 } },
			FrontRight = { axes = "x", degrees = { 64 } },
			HindLeft = { axes = "x", degrees = { -6 } },
			HindRight = { axes = "x", degrees = { -6 } },
			Neck = { axes = "x", degrees = { 10 } },
			Tail = { axes = "x", degrees = { -18 } },
		},
	},
	Sniff = {
		drop = 0.04,
		joints = {
			Root = { axes = "x", degrees = { -6 } },
			FrontLeft = { axes = "x", degrees = { 8 } },
			Neck = { axes = "xy", degrees = { -28, 0 } },
			Tail = { axes = "xz", degrees = { -6, 0 } },
		},
	},
	Rub = { -- leaning into the post, his tail curling over it
		drop = 0,
		joints = {
			Root = { axes = "z", degrees = { 8 } },
			Neck = { axes = "yz", degrees = { 14, 8 } },
			Tail = { axes = "xz", degrees = { -14, 18 } },
		},
	},
}

-- Drop 4.1.4 (marks.json "Walk(phase)"): each leg swings Balance.Cat.StrideDegrees *
-- sin(2 pi (phase + its offset)), the head nods neckNodDegrees * sin(4 pi phase) and the tail
-- stands at tailLiftDegrees and sways tailSwayDegrees * sin(pi phase).
local CatGait: CatGait = {
	offsets = { HindLeft = 0, FrontLeft = 0.25, HindRight = 0.5, FrontRight = 0.75 },
	neckNodDegrees = 2,
	tailLiftDegrees = -8,
	tailSwayDegrees = 6,
}

-- Drop 4.1.4: his look: the fur's colour, which shuts his eyes (StallCat tints Eyes with it).
local CatLook = { furHex = "#e8862c" }

-- Drop 5 (architecture-v2-drop5 Config): the fair's games in game-index order, append only (a
-- card's punched bit g - 1 is FairGames[g]). The Tractor Pull (S1) and Kite Hill (S2) are open
-- with Drop 5.1 (Balance.Fair.Drop51Open, the release switch; report 239 section 2.1): while it is
-- dark their rows are not enabled and Balance.FairCard.Holes is 3, while it is open they are
-- enabled and the card has 4 holes.
local FairGames: { FairGame } = {
	{
		id = "guess",
		displayName = "Guess the Weight",
		colorHex = "#e0b23a",
		portrait = "Game_guess",
		kind = "Guess",
		better = "higher", -- the band, 1 Near enough .. 4 Spot on!
		clearMark = 1,
		marks = { 2, 3, 4 },
		bestBetter = "lower", -- the fewest lbs off
		unit = "band",
		bestUnit = "lbsOff",
		reachStuds = 16, -- Fair_Guess, from the cart's GuessAnchor
		enabled = true,
	},
	{
		id = "ducks",
		displayName = "Lost Ducklings",
		colorHex = "#f5d547",
		portrait = "Game_ducks",
		kind = "Ducks",
		better = "higher", -- the days with all five home
		clearMark = 1,
		marks = { 1, 3, 7 },
		bestBetter = "higher",
		unit = "days",
		bestUnit = "days",
		reachStuds = 0, -- no start: the server finds them by distance
		enabled = true,
	},
	{
		id = "regatta",
		displayName = "Pumpkin Regatta",
		colorHex = "#2aa89c",
		portrait = "Game_regatta",
		kind = "Round",
		better = "lower", -- the finish in deciseconds: any finish inside Regatta.RaceMaxSeconds
		clearMark = 1500,
		marks = { 499, 439, 399 }, -- under 50, 44 and 40 s
		bestBetter = "lower",
		unit = "ds",
		bestUnit = "ds",
		reachStuds = 60, -- Fair_Start: the whole dock, every lane's exit 5-55 studs off (231a #2)
		enabled = true,
	},
	{
		id = "pull", -- S1 (Drop 5.1): open with Balance.Fair.Drop51Open
		displayName = "Tractor Pull",
		colorHex = "#d0453a",
		portrait = "Game_pull",
		kind = "Round",
		better = "higher", -- the heaviest load pulled the whole way
		clearMark = 1,
		marks = { 1, 2, 3 },
		bestBetter = "higher", -- the most feet in a round
		unit = "loads",
		bestUnit = "ft",
		reachStuds = 16,
		enabled = Balance.Fair.Drop51Open,
	},
	{
		id = "kite", -- S2 (Drop 5.1): open with Balance.Fair.Drop51Open
		displayName = "Kite Hill",
		colorHex = "#6fb7e6",
		portrait = "Game_kite",
		kind = "Round",
		better = "higher", -- the height at the round's end
		clearMark = 100,
		marks = { 200, 300, 400 },
		bestBetter = "higher",
		unit = "ft",
		bestUnit = "ft",
		reachStuds = 34, -- Fair_Start: the stand, and Again from every FlyerSpot (10-30 studs off)
		enabled = Balance.Fair.Drop51Open,
	},
}

-- Drop 5 (A1, Economy): the full card's prize, the same for everyone on a UTC day: day d pays
-- FairPrizes[d % #FairPrizes + 1] (FairRules.prizeFor), and the card shows tomorrow's.
local FairPrizes: { FairPrize } = {
	{ id = "lumina2", kind = "seed", cropId = "lumina", seeds = 2 },
	{ id = "coins2000", kind = "coins", coins = 2000 },
	{ id = "jarrahdale1", kind = "seed", cropId = "jarrahdale", seeds = 1 },
	{ id = "race1", kind = "race", seeds = 1, fallbackCropId = "lumina", fallbackSeeds = 2 },
	{ id = "lumina3", kind = "seed", cropId = "lumina", seeds = 3 },
	{ id = "coins2500", kind = "coins", coins = 2500 },
}

-- Drop 5 (A9): the featured game counts double on the card. It turns on Fridays at 16:00 UTC with
-- the weekly race, from Fri 6 Nov 2026; before that the Regatta leads (it leads the ad).
local FairFeatured: FeaturedRotation = {
	anchor = 1793980800, -- Fri 6 Nov 2026 16:00 UTC
	everySeconds = 604800,
	order = { "regatta", "pull", "kite", "ducks", "guess" },
}

-- Drop 5 (A4; rebase 185 A4): the racers fill the empty lanes in this order. Each id is a FairFolk
-- row (its name, or its grower's, and its shirt) with a fixed, published pace: Text.SignRacers
-- prints the paces, so a pace changes there in the same hunk.
local FairRacers: { FairRacer } = {
	{ id = "mabel", paceSeconds = 39.0, cropId = "jarrahdale" },
	{ id = "theo", paceSeconds = 43.5, cropId = "cinderella" },
	{ id = "rosie", paceSeconds = 46.0, cropId = "lumina" },
	{ id = "fern", paceSeconds = 49.0, cropId = "sugarpie" },
	{ id = "bert", paceSeconds = 53.0, cropId = "patch" },
}

-- Drop 5 (A7): Guess the Weight's bands, the widest first: band b (1..4) is a guess within
-- GuessBands[b].share of the true weight. On screen in words and lbs, never percentages.
local GuessBands: { GuessBand } = {
	{ id = "near", share = 0.20, displayName = "Near enough" },
	{ id = "close", share = 0.10, displayName = "Close" },
	{ id = "veryclose", share = 0.05, displayName = "Very close" },
	{ id = "spoton", share = 0.02, displayName = "Spot on!" },
}

-- Drop 5 (A8): where the ducklings hide, each with its picture on the card's duck tile.
local DuckAreas: { DuckArea } = {
	{ id = "fair", portrait = "Area_fair" },
	{ id = "farm", portrait = "Area_farm" },
	{ id = "fields", portrait = "Area_fields" },
	{ id = "hill", portrait = "Area_hill" },
}

-- Drop 5 (rebase 185, buglist #64): the collision groups Main registers at boot, so the fair's Hub
-- rigs never collide with a player's character.
local CollisionGroups = {
	FolkRigs = "FolkRigs",
	Characters = "Characters",
}

-- Drop 5 (Data Flow, Fair_Input; FairRoundService): the round inputs, append only (Fair_Input's kind
-- is the index). Drop 5.1: the Tractor Pull's Pedal (0 let go, 1 held) and Kite Hill's Slider (a
-- notch, 0..Balance.Kite.Notches).
local FairInputs: { FairInput } = {
	{ id = "Stroke", maxValue = 0 }, -- the regatta's paddle stroke
	{ id = "Pedal", maxValue = 1 }, -- the pull's pedal state
	{ id = "Slider", maxValue = Balance.Kite.Notches }, -- the kite's slider notch
}

-- Drop 5.1 (A6; report 239 section 4.7): the kite's looks, picked from a list. Everyone flies the
-- plain one; Frosted, Golden and Moonlit come with that look in the Index (any crop), the
-- Jack-o'-Lantern with a Jack card. Order is the look's index (KiteLook, Fair_Start's option);
-- append rows, never reorder one. The sails are the KiteRack's colours (the jack's is its lantern
-- glow, since its orange is the plain kite's).
local KiteLooks: { KiteLook } = {
	{
		id = "plain",
		displayName = "Plain",
		column = "plain",
		portrait = "Kite_plain",
		sailHex = "#f0841c",
	},
	{
		id = "frosted",
		displayName = "Frosted",
		column = "frosted",
		portrait = "Kite_frosted",
		sailHex = "#bfe6f5",
	},
	{
		id = "golden",
		displayName = "Golden",
		column = "golden",
		portrait = "Kite_golden",
		sailHex = "#f2c230",
	},
	{
		id = "moonlit",
		displayName = "Moonlit",
		column = "moonlit",
		portrait = "Kite_moonlit",
		sailHex = "#b9a3e3",
	},
	{
		id = "jack",
		displayName = "Jack-o'-Lantern",
		column = "jack",
		portrait = "Kite_jack",
		sailHex = "#ffd64b",
	},
}

-- Drop 5.1 (S6; report 239 section 4.7): keepsake ids, set entries in the v3 keepsakes field (the
-- saved shape does not change).
local KeepsakeIds = {
	Duckling = "fair_duckling",
}

local CropIndex: { [string]: number } = {}
local CropById: { [string]: Crop } = {}
for index, crop in Crops do
	assert(CropById[crop.id] == nil, "Content: duplicate crop id " .. crop.id)
	CropIndex[crop.id] = index
	CropById[crop.id] = crop
end

local MutationIndex: { [string]: number } = {}
local MutationById: { [string]: Mutation } = {}
for index, mutation in Mutations do
	assert(MutationById[mutation.id] == nil, "Content: duplicate mutation id " .. mutation.id)
	MutationIndex[mutation.id] = index
	MutationById[mutation.id] = mutation
end

local RibbonIndex: { [string]: number } = {}
local RibbonById: { [string]: Ribbon } = {}
for index, ribbon in Ribbons do
	assert(RibbonById[ribbon.id] == nil, "Content: duplicate ribbon id " .. ribbon.id)
	RibbonIndex[ribbon.id] = index
	RibbonById[ribbon.id] = ribbon
end

local MessageIndex: { [string]: number } = {}
for index, message in Messages do
	assert(MessageIndex[message.id] == nil, "Content: duplicate message id " .. message.id)
	MessageIndex[message.id] = index
end

local FairGrowerById: { [string]: FairGrower } = {}
for _, grower in FairGrowers do
	assert(FairGrowerById[grower.id] == nil, "Content: duplicate fair grower id " .. grower.id)
	FairGrowerById[grower.id] = grower
end

local SeasonById: { [number]: Season } = {}
for _, season in Seasons do
	assert(SeasonById[season.id] == nil, "Content: duplicate season id " .. tostring(season.id))
	SeasonById[season.id] = season
end

local FairEventIndex: { [string]: number } = {}
local FairEventById: { [string]: FairEvent } = {}
for index, event in FairEvents do
	assert(FairEventById[event.id] == nil, "Content: duplicate fair event id " .. event.id)
	FairEventIndex[event.id] = index
	FairEventById[event.id] = event
end

-- Drop 4.1: the new rows' ids are unique, and one attribute name means one thing (two keys share a
-- name only as the leaderstats' aliases of the profile attributes Coins and Heaviest).
local LoadingCardById: { [string]: LoadingCard } = {}
for _, card in LoadingCards do
	assert(LoadingCardById[card.id] == nil, "Content: duplicate loading card id " .. card.id)
	LoadingCardById[card.id] = card
end

local FairFolkById: { [string]: FolkPerson } = {}
for _, person in FairFolk do
	assert(FairFolkById[person.id] == nil, "Content: duplicate fair folk id " .. person.id)
	FairFolkById[person.id] = person
end

local FolkRouteById: { [string]: FolkRoute } = {}
for _, route in FolkRoutes do
	assert(FolkRouteById[route.id] == nil, "Content: duplicate folk route id " .. route.id)
	FolkRouteById[route.id] = route
end

-- Drop 4.1.4: the cat's rounds' ids are unique.
local CatRouteById: { [string]: CatRoute } = {}
for _, route in CatRoutes do
	assert(CatRouteById[route.id] == nil, "Content: duplicate cat route id " .. route.id)
	CatRouteById[route.id] = route
end

-- Drop 5: the fair's games, prizes, racers, bands and areas have unique ids (a game's index is its
-- card bit, so its id never names two rows).
local FairGameIndex: { [string]: number } = {}
local FairGameById: { [string]: FairGame } = {}
for index, fairGame in FairGames do
	assert(FairGameById[fairGame.id] == nil, "Content: duplicate fair game id " .. fairGame.id)
	FairGameIndex[fairGame.id] = index
	FairGameById[fairGame.id] = fairGame
end

local FairPrizeById: { [string]: FairPrize } = {}
for _, prize in FairPrizes do
	assert(FairPrizeById[prize.id] == nil, "Content: duplicate fair prize id " .. prize.id)
	FairPrizeById[prize.id] = prize
end

local FairRacerById: { [string]: FairRacer } = {}
for _, racer in FairRacers do
	assert(FairRacerById[racer.id] == nil, "Content: duplicate fair racer id " .. racer.id)
	FairRacerById[racer.id] = racer
end

local GuessBandById: { [string]: GuessBand } = {}
for _, band in GuessBands do
	assert(GuessBandById[band.id] == nil, "Content: duplicate guess band id " .. band.id)
	GuessBandById[band.id] = band
end

local DuckAreaById: { [string]: DuckArea } = {}
for _, area in DuckAreas do
	assert(DuckAreaById[area.id] == nil, "Content: duplicate duck area id " .. area.id)
	DuckAreaById[area.id] = area
end

local FairInputIndex: { [string]: number } = {}
for index, input in FairInputs do
	assert(FairInputIndex[input.id] == nil, "Content: duplicate fair input id " .. input.id)
	FairInputIndex[input.id] = index
end

-- Drop 5.1: the kite's looks have unique ids.
local KiteLookIndex: { [string]: number } = {}
local KiteLookById: { [string]: KiteLook } = {}
for index, look in KiteLooks do
	assert(KiteLookById[look.id] == nil, "Content: duplicate kite look id " .. look.id)
	KiteLookIndex[look.id] = index
	KiteLookById[look.id] = look
end

local LEADERSTAT_ALIASES: { [string]: boolean } = { LeaderCoins = true, LeaderHeaviest = true }
local attributeKeyOf: { [string]: string } = {}
for key, name in Attributes do
	if not LEADERSTAT_ALIASES[key] then
		local taken = attributeKeyOf[name]
		assert(
			taken == nil,
			"Content: attribute name " .. name .. " is both " .. tostring(taken) .. " and " .. key
		)
		attributeKeyOf[name] = key
	end
end

return deepFreeze({
	Crops = Crops,
	CropIndex = CropIndex,
	CropById = CropById,
	Mutations = Mutations,
	MutationIndex = MutationIndex,
	MutationById = MutationById,
	Ribbons = Ribbons,
	RibbonIndex = RibbonIndex,
	RibbonById = RibbonById,
	FairGrowers = FairGrowers,
	FairGrowerById = FairGrowerById,
	ContestRibbons = ContestRibbons,
	Seasons = Seasons,
	SeasonById = SeasonById,
	FairEvents = FairEvents,
	FairEventIndex = FairEventIndex,
	FairEventById = FairEventById,
	PrizeMedals = PrizeMedals,
	PrizeMedalEntry = PrizeMedalEntry,
	LanternFaces = LanternFaces,
	GiftTiles = GiftTiles,
	Rarities = Rarities,
	RarityColors = RarityColors,
	TreatsOrder = TreatsOrder,
	Names = Names,
	Messages = Messages,
	MessageIndex = MessageIndex,
	Text = Text,
	Lines = Lines,
	Copy = Copy,
	ParticleStyles = ParticleStyles,
	Attributes = Attributes,
	Tags = Tags,
	TutorialSteps = TutorialSteps,
	LoadingCards = LoadingCards,
	LoadingCardById = LoadingCardById,
	FairFolk = FairFolk,
	FairFolkById = FairFolkById,
	FolkRoutes = FolkRoutes,
	FolkRouteById = FolkRouteById,
	FolkLineWhen = FolkLineWhen,
	CatRoutes = CatRoutes,
	CatRouteById = CatRouteById,
	CatPoses = CatPoses,
	CatGait = CatGait,
	CatLook = CatLook,
	FairGames = FairGames,
	FairGameIndex = FairGameIndex,
	FairGameById = FairGameById,
	FairPrizes = FairPrizes,
	FairPrizeById = FairPrizeById,
	FairFeatured = FairFeatured,
	FairRacers = FairRacers,
	FairRacerById = FairRacerById,
	GuessBands = GuessBands,
	GuessBandById = GuessBandById,
	DuckAreas = DuckAreas,
	DuckAreaById = DuckAreaById,
	CollisionGroups = CollisionGroups,
	FairInputs = FairInputs,
	FairInputIndex = FairInputIndex,
	KiteLooks = KiteLooks,
	KiteLookIndex = KiteLookIndex,
	KiteLookById = KiteLookById,
	KeepsakeIds = KeepsakeIds,
})
