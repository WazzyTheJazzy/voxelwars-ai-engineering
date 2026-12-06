--!strict
--[[
	LootHarness (Studio only)
	=========================
	C135, Slice 12's loot (roblox-architect-slice12-loot.md, Checks), added to BotHarness the way FxHarness adds C134.
	Loaded by MetaHarness. With Theme.KitArt on it adds C135: twelve marks, each running its control first, and
	ServerStorage.VoxelTest's LootMarks counts those passed (a mark passes only when its control failed and its real path
	passed). With it off nothing is added. The client halves come from Controllers.LootProbe through clientEvidence:
	C135Sheet, C135Index and C135Reveal, each JSON { id, ok, control = { failed }, real }.
	Commands:
	  t135Begin   metaGrant { snapshot = true }, then HubGold +10,000, Gems +3,000 and IndexClaimed.Head 2; returns { ok, pools = { Wood, Gem } }
	              (the rows of each chest's LootRules.Table)
	  t135Policy  { allowed = true | false | "pending" }: the test player's PolicyGate answer (_TestOverride, or
	              _TestClear for "pending"); no allowed loads the real answer again (PolicyGate.Load)
	  t135Owned   { ids }: owns those cosmetics
	  t135End     metaGrant { restore = true } and the real policy answer, then the wallet, Owned, Equipped, Pity and
	              IndexClaimed compared with t135Begin's copy; returns { ok, restored }
	  check C135  the 12 marks: Pools, Odds, Rolls, Pity, Season, Policy, Workshop, Index, Reveal, Sheet, Sources and
	              LiveParity. Fixture chests, rows and pages go through the real CrateService, StoreService and
	              IndexService paths (_TestOpen, _TestBuy, _TestClaim), whose answers never reach the client. Every
	              override is reset after each mark, and the player's real policy answer is loaded again at the end.
	              The marks that spend or own run only inside a t135Begin session (t135End puts the profile back),
	              once per session: a second check in the same session finds its own claims and buys already made.
	Frozen data: APPROVED_POOLS, APPROVED_ODDS and APPROVED_WORKSHOP are the spec's P table as Aiden approved it on
	2026-11-16 ("66-71 Yes"; the Workshop rows by its price rule), and LIVE_V620 is today's pooled rows, chest rows
	and Index pages, with the pre-Slice-12 Pool, PerItem and Entries pasted (6f2a8a8a). A change to the picks is made
	in MetaConfig's SLICE12_LOOT block, here and in MetaHarness's INDEX_ALL_TOTAL together.
]]

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local LootRules = require(Shared:WaitForChild("LootRules"))
local Progression = require(Shared:WaitForChild("Progression"))
local Theme = require(Shared:WaitForChild("Theme"))
local WardrobeRules = require(Shared:WaitForChild("WardrobeRules"))

type Mark = { pass: boolean, controlFailed: boolean, evidence: string }
type Check = { pass: boolean, evidence: string }
type Handler = (args: { [string]: any }) -> { [string]: any }
type Answer = { kind: string?, data: { [string]: any } }
type Kept = {
	cosmetics: { [string]: boolean },
	equipped: { [string]: string },
	numbers: { [string]: number },
}
type Session = { kept: Kept, results: { { kind: string, data: { [string]: any } } } }

local META = Config.Meta
local COS = META.Cosmetics
local CRATES = META.Crates
local CHECK_ID = "C135"
local MARK_ATTRIBUTE = "LootMarks" -- on ServerStorage.VoxelTest: the C135 marks passed
local MARK_NAMES = {
	"Pools",
	"Odds",
	"Rolls",
	"Pity",
	"Season",
	"Policy",
	"Workshop",
	"Index",
	"Reveal",
	"Sheet",
	"Sources",
	"LiveParity",
}
local PROBES = { "C135Sheet", "C135Index", "C135Reveal" }
local CHESTS = { "Wood", "Gem" }
local GRANT_GOLD = 10000
local GRANT_GEMS = 3000
local ROLLS_PER_CRATE = 20000
local CONTROL_ROLLS = 1000
local ROLL_SEED = 7
local PARITY_OPENS = 5000
local PARITY_SEED = 11
local RARITY_TOLERANCE_PP = 1.0
local ITEM_TOLERANCE_PP = 0.6
local ODDS_TOLERANCE = 1e-4
local SUM_TOLERANCE = 1e-9
local EXACT_TOLERANCE = 1e-12
local YIELD_EVERY = 2000
local RESULT_LOG_MAX = 1000
local FAIL_LIST_MAX = 8
local BRIEF_MAX = 400
local FUNDS_LEFT = 10 -- Gems left in the wallet for the "funds" case
local MIN_KILLFX_FOUND = 3 -- the Kill Effect page's tier 1 (half of 6, rounded up)
local KILLFX_PAGE = "KillFx"
local KILLFX_IDS = { "KillFx_Poof", "KillFx_Confetti", "KillFx_Leaves" }
local INDEX_GEMS_TIER1 = 10
local SEASON_PITY_KEY = "Season" -- MetaConfig's Crates.SeasonPityKey
local SEASON_PAGE_PREFIX = "Season" -- MetaConfig's Index.SeasonPagePrefix
local OUTFIT_PAGE = "Outfit"
-- The tiers and totals the P table gives (Wood 43, Gem 53).
local WANT_TIERS: { [string]: { [string]: number } } = {
	Wood = { Common = 12, Uncommon = 13, Rare = 13, Epic = 5 },
	Gem = { Uncommon = 5, Rare = 13, Epic = 13, Legendary = 13, Mythic = 9 },
}
local WANT_TOTALS: { [string]: number } = { Wood = 43, Gem = 53 }
-- The Index after Slice 12 (O1, S0) and the order of its 12 pages.
local WANT_ENTRIES: { [string]: number } = {
	Classes = 8,
	Head = 15,
	NameColor = 5,
	Title = 6,
	Frame = 4,
	KillMessage = 5,
	DropTrail = 10,
	Cape = 12,
	KillFx = 6,
	Aura = 5,
	WinFx = 5,
	All = 81,
}
local WANT_ORDER = {
	"Classes",
	"Head",
	"NameColor",
	"Title",
	"Frame",
	"KillMessage",
	"DropTrail",
	"Cape",
	"KillFx",
	"Aura",
	"WinFx",
	"All",
}
-- Today's Index over the v620 rows.
local LIVE_ENTRIES: { [string]: number } = {
	Classes = 8,
	Head = 5,
	NameColor = 5,
	Title = 6,
	Frame = 4,
	KillMessage = 5,
	DropTrail = 5,
	Cape = 6,
	All = 44,
}
-- Rows no chest holds: the class outfits, the Champion Hat and Cape, the Starter Cape and Title, the Kit titles and
-- Title_Completionist.
local NO_CHEST = {
	"Outfit_Brawler_ScrappersGi",
	"Outfit_Builder_SiteOveralls",
	"Outfit_Miner_LamplightCoveralls",
	"Outfit_Scout_TrailRanger",
	"Outfit_Knight_SquiresGambeson",
	"Outfit_Forager_HedgerowSmock",
	"Outfit_Medic_FieldMedic",
	"Outfit_Tank_BulwarkBrigandine",
	"Head_ChampionHat",
	"Cape_Champion",
	"Cape_Starter",
	"Title_Starter",
	"Title_Scrapper",
	"Title_SiteBoss",
	"Title_Lamplighter",
	"Title_Trailblazer",
	"Title_Squire",
	"Title_Hedgewalker",
	"Title_Lifeline",
	"Title_Bulwark",
	"Title_Completionist",
}
-- The Workshop's cases (mark 7): the spec's ids first; an owned one gives way to the next unowned row of its kind.
local ROTATION_IDS =
	{ "Outfit_Knight_SquiresGambeson", "Head_ChampionHat", "Title_Completionist", "Skin_Tan" }
local GEMS_FIRST = "Head_PrismHalo"
local GOLD_FIRST = { "KillFx_Poof", "Title_Untouchable" }
local FUNDS_FIRST = "Cape_Void"
-- Control fixtures.
local CONTROL_OUTFIT = "Outfit_Knight_SquiresGambeson" -- planted in the Wood Chest (mark 1)
local CONTROL_LEGENDARY = "Head_Crown" -- a Legendary planted in the Wood Chest (mark 1)
local CONTROL_MYTHIC = "Mythic" -- the Gem Chest's Mythic tier, emptied (mark 1)
local CONTROL_CRATE = "T135_Ninety" -- weights that sum to 90 (mark 2)
local CONTROL_NINETY_ODDS: { [string]: number } = { Common = 52, Uncommon = 26, Rare = 9, Epic = 3 }
local CONTROL_PAGE = "T135_EmptyControl" -- an empty page, claimed under AllowEmpty (mark 8)
local EMPTY_PAGE = "T135_Empty" -- the same empty page, claimed for real (mark 8)
local CONTROL_ORPHAN = "T135_Orphan" -- a row with no source (mark 11)
local DRIFT_ID = "Trail_Sparks" -- made Wood-only in a copy of the v620 rows (mark 12)
-- The seasonal fixture (marks 4 and 5): two chests a season apart, sharing Pity.Season.
local FIXTURE_A = "S_A"
local FIXTURE_B = "S_B"
local FIXTURE_PRICE = 1
local FIXTURE_PITY_AT = 5
local FIXTURE_PITY_MIN = "Epic"
local FIXTURE_ODDS: { [string]: number } = { Common = 60, Uncommon = 25, Rare = 10, Epic = 5 }
local FIXTURE_SLOTS: { [string]: string } =
	{ Common = "Head", Uncommon = "Cape", Rare = "DropTrail", Epic = "KillFx" }
local FIXTURE_ROWS_PER_TIER = 2
local FIXTURE_OPENS_IN_A = 3
local FIXTURE_OPENS = 5

-- ─── Frozen data (the approved P table, and v620) ──────────────────────────

-- Id|Rarity|Chests (W Wood, G Gem, WG both): the 73 pooled rows.
local APPROVED_POOLS = {
	"Head_PumpkinHat|Common|W",
	"Head_Beanie|Common|W",
	"Name_Leaf|Common|W",
	"Title_Rookie|Common|W",
	"Frame_Oak|Common|W",
	"Kill_Bonk|Common|W",
	"Cape_Red|Common|W",
	"Head_AcornCap|Common|W",
	"Head_StrawSunHat|Common|W",
	"Cape_Patchwork|Common|W",
	"Trail_Bubbles|Common|W",
	"KillFx_Poof|Common|W",
	"Name_Sky|Uncommon|W",
	"Title_Bridger|Uncommon|W",
	"Frame_Iron|Uncommon|W",
	"Kill_Yeet|Uncommon|WG",
	"Trail_Leaves|Uncommon|W",
	"Cape_Autumn|Uncommon|WG",
	"Head_Nightcap|Uncommon|WG",
	"Head_BoleteCap|Uncommon|WG",
	"Cape_PlaidCloak|Uncommon|WG",
	"Trail_Snow|Uncommon|W",
	"KillFx_Confetti|Uncommon|W",
	"Aura_Fireflies|Uncommon|W",
	"WinFx_Confetti|Uncommon|W",
	"Head_KnightHelm|Rare|WG",
	"Name_Ruby|Rare|WG",
	"Title_BedBreaker|Rare|WG",
	"Kill_Leaves|Rare|WG",
	"Trail_Sparks|Rare|WG",
	"Cape_Knight|Rare|WG",
	"Head_TrapperHat|Rare|WG",
	"Head_CaptainsTricorn|Rare|WG",
	"Cape_Banner|Rare|WG",
	"Trail_Petals|Rare|WG",
	"KillFx_Leaves|Rare|WG",
	"Aura_Leaves|Rare|WG",
	"WinFx_Fireworks|Rare|WG",
	"Title_Untouchable|Epic|WG",
	"Frame_Diamond|Epic|WG",
	"Head_StargazerHat|Epic|WG",
	"Head_AntlerCrown|Epic|WG",
	"Cape_Frost|Epic|WG",
	"Name_Emerald|Epic|G",
	"Kill_Pie|Epic|G",
	"Trail_Emerald|Epic|G",
	"Cape_Emerald|Epic|G",
	"Trail_Starlight|Epic|G",
	"KillFx_Pumpkin|Epic|G",
	"Aura_Frost|Epic|G",
	"WinFx_Gold|Epic|G",
	"Head_Crown|Legendary|G",
	"Name_Gold|Legendary|G",
	"Title_Legend|Legendary|G",
	"Frame_Ember|Legendary|G",
	"Kill_Thunder|Legendary|G",
	"Trail_Ember|Legendary|G",
	"Cape_Phoenix|Legendary|G",
	"Head_EmberLanternCrown|Legendary|G",
	"Cape_Thunder|Legendary|G",
	"Trail_Storm|Legendary|G",
	"KillFx_Thunder|Legendary|G",
	"Aura_Ember|Legendary|G",
	"WinFx_Beam|Legendary|G",
	"Head_FlameHalo|Mythic|G",
	"Title_Mythic|Mythic|G",
	"Trail_Void|Mythic|G",
	"Cape_Starfall|Mythic|G",
	"Head_PrismHalo|Mythic|G",
	"Cape_Void|Mythic|G",
	"KillFx_Star|Mythic|G",
	"Aura_Void|Mythic|G",
	"WinFx_Starfall|Mythic|G",
}

-- Chest|Id|Percent per open, as the spec's tables print it (4 decimals): 43 Wood rows, then 53 Gem rows.
local APPROVED_ODDS = {
	"Wood|Head_PumpkinHat|5.1667",
	"Wood|Head_Beanie|5.1667",
	"Wood|Name_Leaf|5.1667",
	"Wood|Title_Rookie|5.1667",
	"Wood|Frame_Oak|5.1667",
	"Wood|Kill_Bonk|5.1667",
	"Wood|Cape_Red|5.1667",
	"Wood|Head_AcornCap|5.1667",
	"Wood|Head_StrawSunHat|5.1667",
	"Wood|Cape_Patchwork|5.1667",
	"Wood|Trail_Bubbles|5.1667",
	"Wood|KillFx_Poof|5.1667",
	"Wood|Name_Sky|2.0000",
	"Wood|Title_Bridger|2.0000",
	"Wood|Frame_Iron|2.0000",
	"Wood|Kill_Yeet|2.0000",
	"Wood|Trail_Leaves|2.0000",
	"Wood|Cape_Autumn|2.0000",
	"Wood|Head_Nightcap|2.0000",
	"Wood|Head_BoleteCap|2.0000",
	"Wood|Cape_PlaidCloak|2.0000",
	"Wood|Trail_Snow|2.0000",
	"Wood|KillFx_Confetti|2.0000",
	"Wood|Aura_Fireflies|2.0000",
	"Wood|WinFx_Confetti|2.0000",
	"Wood|Head_KnightHelm|0.6923",
	"Wood|Name_Ruby|0.6923",
	"Wood|Title_BedBreaker|0.6923",
	"Wood|Kill_Leaves|0.6923",
	"Wood|Trail_Sparks|0.6923",
	"Wood|Cape_Knight|0.6923",
	"Wood|Head_TrapperHat|0.6923",
	"Wood|Head_CaptainsTricorn|0.6923",
	"Wood|Cape_Banner|0.6923",
	"Wood|Trail_Petals|0.6923",
	"Wood|KillFx_Leaves|0.6923",
	"Wood|Aura_Leaves|0.6923",
	"Wood|WinFx_Fireworks|0.6923",
	"Wood|Title_Untouchable|0.6000",
	"Wood|Frame_Diamond|0.6000",
	"Wood|Head_StargazerHat|0.6000",
	"Wood|Head_AntlerCrown|0.6000",
	"Wood|Cape_Frost|0.6000",
	"Gem|Kill_Yeet|7.0000",
	"Gem|Cape_Autumn|7.0000",
	"Gem|Head_Nightcap|7.0000",
	"Gem|Head_BoleteCap|7.0000",
	"Gem|Cape_PlaidCloak|7.0000",
	"Gem|Head_KnightHelm|2.9231",
	"Gem|Name_Ruby|2.9231",
	"Gem|Title_BedBreaker|2.9231",
	"Gem|Kill_Leaves|2.9231",
	"Gem|Trail_Sparks|2.9231",
	"Gem|Cape_Knight|2.9231",
	"Gem|Head_TrapperHat|2.9231",
	"Gem|Head_CaptainsTricorn|2.9231",
	"Gem|Cape_Banner|2.9231",
	"Gem|Trail_Petals|2.9231",
	"Gem|KillFx_Leaves|2.9231",
	"Gem|Aura_Leaves|2.9231",
	"Gem|WinFx_Fireworks|2.9231",
	"Gem|Name_Emerald|1.4615",
	"Gem|Title_Untouchable|1.4615",
	"Gem|Frame_Diamond|1.4615",
	"Gem|Kill_Pie|1.4615",
	"Gem|Trail_Emerald|1.4615",
	"Gem|Cape_Emerald|1.4615",
	"Gem|Head_StargazerHat|1.4615",
	"Gem|Head_AntlerCrown|1.4615",
	"Gem|Cape_Frost|1.4615",
	"Gem|Trail_Starlight|1.4615",
	"Gem|KillFx_Pumpkin|1.4615",
	"Gem|Aura_Frost|1.4615",
	"Gem|WinFx_Gold|1.4615",
	"Gem|Head_Crown|0.5000",
	"Gem|Name_Gold|0.5000",
	"Gem|Title_Legend|0.5000",
	"Gem|Frame_Ember|0.5000",
	"Gem|Kill_Thunder|0.5000",
	"Gem|Trail_Ember|0.5000",
	"Gem|Cape_Phoenix|0.5000",
	"Gem|Head_EmberLanternCrown|0.5000",
	"Gem|Cape_Thunder|0.5000",
	"Gem|Trail_Storm|0.5000",
	"Gem|KillFx_Thunder|0.5000",
	"Gem|Aura_Ember|0.5000",
	"Gem|WinFx_Beam|0.5000",
	"Gem|Head_FlameHalo|0.1667",
	"Gem|Title_Mythic|0.1667",
	"Gem|Trail_Void|0.1667",
	"Gem|Cape_Starfall|0.1667",
	"Gem|Head_PrismHalo|0.1667",
	"Gem|Cape_Void|0.1667",
	"Gem|KillFx_Star|0.1667",
	"Gem|Aura_Void|0.1667",
	"Gem|WinFx_Starfall|0.1667",
}

-- Id|Currency|Price: the Workshop's 73 offers.
local APPROVED_WORKSHOP = {
	"Head_PumpkinHat|HubGold|500",
	"Head_Beanie|HubGold|500",
	"Name_Leaf|HubGold|500",
	"Title_Rookie|HubGold|500",
	"Frame_Oak|HubGold|500",
	"Kill_Bonk|HubGold|500",
	"Cape_Red|HubGold|500",
	"Head_AcornCap|HubGold|500",
	"Head_StrawSunHat|HubGold|500",
	"Cape_Patchwork|HubGold|500",
	"Trail_Bubbles|HubGold|500",
	"KillFx_Poof|HubGold|500",
	"Name_Sky|HubGold|900",
	"Title_Bridger|HubGold|900",
	"Frame_Iron|HubGold|900",
	"Kill_Yeet|HubGold|900",
	"Trail_Leaves|HubGold|900",
	"Cape_Autumn|HubGold|900",
	"Head_Nightcap|HubGold|900",
	"Head_BoleteCap|HubGold|900",
	"Cape_PlaidCloak|HubGold|900",
	"Trail_Snow|HubGold|900",
	"KillFx_Confetti|HubGold|900",
	"Aura_Fireflies|HubGold|900",
	"WinFx_Confetti|HubGold|900",
	"Head_KnightHelm|HubGold|1500",
	"Name_Ruby|HubGold|1500",
	"Title_BedBreaker|HubGold|1500",
	"Kill_Leaves|HubGold|1500",
	"Trail_Sparks|HubGold|1500",
	"Cape_Knight|HubGold|1500",
	"Head_TrapperHat|HubGold|1500",
	"Head_CaptainsTricorn|HubGold|1500",
	"Cape_Banner|HubGold|1500",
	"Trail_Petals|HubGold|1500",
	"KillFx_Leaves|HubGold|1500",
	"Aura_Leaves|HubGold|1500",
	"WinFx_Fireworks|HubGold|1500",
	"Title_Untouchable|HubGold|3000",
	"Frame_Diamond|HubGold|3000",
	"Head_StargazerHat|HubGold|3000",
	"Head_AntlerCrown|HubGold|3000",
	"Cape_Frost|HubGold|3000",
	"Name_Emerald|Gems|300",
	"Kill_Pie|Gems|300",
	"Trail_Emerald|Gems|300",
	"Cape_Emerald|Gems|300",
	"Trail_Starlight|Gems|300",
	"KillFx_Pumpkin|Gems|300",
	"Aura_Frost|Gems|300",
	"WinFx_Gold|Gems|300",
	"Head_Crown|Gems|400",
	"Name_Gold|Gems|400",
	"Title_Legend|Gems|400",
	"Frame_Ember|Gems|400",
	"Kill_Thunder|Gems|400",
	"Trail_Ember|Gems|400",
	"Cape_Phoenix|Gems|400",
	"Head_EmberLanternCrown|Gems|400",
	"Cape_Thunder|Gems|400",
	"Trail_Storm|Gems|400",
	"KillFx_Thunder|Gems|400",
	"Aura_Ember|Gems|400",
	"WinFx_Beam|Gems|400",
	"Head_FlameHalo|Gems|500",
	"Title_Mythic|Gems|500",
	"Trail_Void|Gems|500",
	"Cape_Starfall|Gems|500",
	"Head_PrismHalo|Gems|500",
	"Cape_Void|Gems|500",
	"KillFx_Star|Gems|500",
	"Aura_Void|Gems|500",
	"WinFx_Starfall|Gems|500",
}

-- Id|Slot|Rarity|Chests: today's 36 pooled rows (v620; each also InIndex).
local LIVE_V620_ROWS = {
	"Head_PumpkinHat|Head|Common|W",
	"Head_Beanie|Head|Common|W",
	"Head_KnightHelm|Head|Rare|WG",
	"Head_Crown|Head|Legendary|G",
	"Head_FlameHalo|Head|Mythic|G",
	"Name_Leaf|NameColor|Common|W",
	"Name_Sky|NameColor|Uncommon|W",
	"Name_Ruby|NameColor|Rare|WG",
	"Name_Emerald|NameColor|Epic|G",
	"Name_Gold|NameColor|Legendary|G",
	"Title_Rookie|Title|Common|W",
	"Title_Bridger|Title|Uncommon|W",
	"Title_BedBreaker|Title|Rare|WG",
	"Title_Untouchable|Title|Epic|WG",
	"Title_Legend|Title|Legendary|G",
	"Title_Mythic|Title|Mythic|G",
	"Frame_Oak|Frame|Common|W",
	"Frame_Iron|Frame|Uncommon|W",
	"Frame_Diamond|Frame|Epic|WG",
	"Frame_Ember|Frame|Legendary|G",
	"Kill_Bonk|KillMessage|Common|W",
	"Kill_Yeet|KillMessage|Uncommon|WG",
	"Kill_Leaves|KillMessage|Rare|WG",
	"Kill_Pie|KillMessage|Epic|G",
	"Kill_Thunder|KillMessage|Legendary|G",
	"Trail_Leaves|DropTrail|Uncommon|W",
	"Trail_Sparks|DropTrail|Rare|WG",
	"Trail_Emerald|DropTrail|Epic|G",
	"Trail_Ember|DropTrail|Legendary|G",
	"Trail_Void|DropTrail|Mythic|G",
	"Cape_Red|Cape|Common|W",
	"Cape_Autumn|Cape|Uncommon|WG",
	"Cape_Knight|Cape|Rare|WG",
	"Cape_Emerald|Cape|Epic|G",
	"Cape_Phoenix|Cape|Legendary|G",
	"Cape_Starfall|Cape|Mythic|G",
}

-- The two chest rows at v620, as they were.
local V620_CRATES: { [string]: any } = {
	Wood = {
		Id = "Wood",
		Name = "Wood Chest",
		Currency = "HubGold",
		Price = 250,
		Odds = { Common = 62, Uncommon = 26, Rare = 9, Epic = 3 },
		PityAt = 40,
		PityMinRarity = "Epic",
		Refund = { Common = 40, Uncommon = 80, Rare = 160, Epic = 400 },
		PaidRandom = false,
		Enabled = true,
		Placeholder = true,
	},
	Gem = {
		Id = "Gem",
		Name = "Gem Chest",
		Currency = "Gems",
		Price = 100,
		Odds = { Uncommon = 35, Rare = 38, Epic = 19, Legendary = 6.5, Mythic = 1.5 },
		PityAt = 50,
		PityMinRarity = "Legendary",
		Refund = { Uncommon = 10, Rare = 20, Epic = 40, Legendary = 100, Mythic = 250 },
		PaidRandom = true,
		Enabled = true,
		Placeholder = true,
	},
}
-- The nine Index pages at v620, in order.
local V620_PAGE_ORDER = {
	"Classes",
	"Head",
	"NameColor",
	"Title",
	"Frame",
	"KillMessage",
	"DropTrail",
	"Cape",
	"All",
}

local LootHarness = {}

local handlers: { [string]: Handler } = {}
local evidence: { [string]: any } = {}
local markBaseline: () -> () = function() end
local api: any = nil
local deps: any = nil
local session: Session? = nil
local policyTouched = false
local connected = false

-- ─── Helpers ───────────────────────────────────────────────────────────────

local function player(): Player?
	return Players:GetPlayers()[1]
end

-- The services, on first use.
local function live(): any
	if not deps then
		local services = ServerScriptService:WaitForChild("Server"):WaitForChild("Services")
		deps = {
			CrateService = require(services:WaitForChild("CrateService")) :: any,
			IndexService = require(services:WaitForChild("IndexService")) :: any,
			MatchEvents = require(services:WaitForChild("MatchEvents")) :: any,
			PolicyGate = require(services:WaitForChild("PolicyGate")) :: any,
			StatsService = require(services:WaitForChild("StatsService")) :: any,
			StoreService = require(services:WaitForChild("StoreService")) :: any,
		}
	end
	return deps
end

local function mark(pass: boolean, controlFailed: boolean, fmt: string, ...: any): Mark
	return { pass = pass, controlFailed = controlFailed, evidence = string.format(fmt, ...) }
end

local function failList(fails: { string }): string
	local shown = table.move(fails, 1, math.min(#fails, FAIL_LIST_MAX), 1, {})
	return table.concat(shown, "; ")
		.. if #fails > FAIL_LIST_MAX then string.format(" (+%d)", #fails - FAIL_LIST_MAX) else ""
end

local function brief(value: any): string
	local ok, json = pcall(HttpService.JSONEncode, HttpService, value)
	local text = if ok then json else tostring(value)
	return if #text > BRIEF_MAX then string.sub(text, 1, BRIEF_MAX) .. "..." else text
end

local function split(text: string): { string }
	return string.split(text, "|")
end

local function chestsOf(code: string): { string }
	if code == "WG" then
		return { "Wood", "Gem" }
	elseif code == "W" then
		return { "Wood" }
	elseif code == "G" then
		return { "Gem" }
	end
	return {}
end

local function sameSet(a: { any }, b: { any }): boolean
	if #a ~= #b then
		return false
	end
	for _, value in a do
		if not table.find(b, value) then
			return false
		end
	end
	return true
end

local function sameOrder(a: { any }, b: { any }): boolean
	if #a ~= #b then
		return false
	end
	for index, value in a do
		if b[index] ~= value then
			return false
		end
	end
	return true
end

local function mentions(list: { string }, needle: string): boolean
	for _, text in list do
		if string.find(text, needle, 1, true) then
			return true
		end
	end
	return false
end

local function rank(rarity: any): number
	local row = if type(rarity) == "string" then META.Rarities[rarity] else nil
	return if row then row.Rank else 0
end

local function oddsTotal(crate: any): number
	local total = 0
	for _, rarity in META.RarityOrder do
		local weight = crate.Odds[rarity]
		if type(weight) == "number" and weight > 0 then
			total += weight
		end
	end
	return total
end

local function sumOf(entries: { LootRules.Chance }): number
	local sum = 0
	for _, entry in entries do
		sum += entry.Chance
	end
	return sum
end

-- Always the lowest: RollRarity takes the first rarity it may, PickItem the first row.
local function stubRng(): any
	return {
		NextNumber = function(_self: any, low: number, _high: number): number
			return low
		end,
		NextInteger = function(_self: any, low: number, _high: number): number
			return low
		end,
	}
end

local function grant(p: Player, ops: { any }): boolean
	return live().StatsService._Test.Grant(p, ops) == true
end

local function profileOf(p: Player): any
	return live().StatsService.Read(p)
end

local function owned(p: Player, id: string): boolean
	local profile = profileOf(p)
	return profile ~= nil and profile.Owned.Cosmetics[id] == true
end

-- The wallet, the open count and every Pity counter, flat.
local function numbersOf(p: Player): { [string]: number }
	local profile = profileOf(p)
	local out: { [string]: number } = {
		HubGold = profile.HubGold,
		Gems = profile.Gems,
		CrateOpens = profile.CrateOpens,
	}
	for key, value in profile.Pity do
		if type(value) == "number" then
			out["Pity." .. tostring(key)] = value
		end
	end
	return out
end

local function numberFaults(before: { [string]: number }, after: { [string]: number }): { string }
	local fails: { string } = {}
	for key, value in before do
		if after[key] ~= value then
			table.insert(
				fails,
				string.format("%s %s -> %s", key, tostring(value), tostring(after[key]))
			)
		end
	end
	for key, value in after do
		if before[key] == nil then
			table.insert(fails, string.format("%s new %s", key, tostring(value)))
		end
	end
	table.sort(fails)
	return fails
end

local function keptOf(profile: any): Kept
	local cosmetics: { [string]: boolean } = {}
	for id, flag in profile.Owned.Cosmetics do
		if type(id) == "string" and flag == true then
			cosmetics[id] = true
		end
	end
	local equipped: { [string]: string } = {}
	for slot, id in profile.Equipped do
		if type(slot) == "string" and type(id) == "string" then
			equipped[slot] = id
		end
	end
	local numbers: { [string]: number } = {
		HubGold = profile.HubGold,
		Gems = profile.Gems,
		CrateOpens = profile.CrateOpens,
		Matches = profile.Matches,
	}
	for _, field in { "Pity", "IndexClaimed" } do
		for key, value in profile[field] do
			if type(value) == "number" then
				numbers[field .. "." .. tostring(key)] = value
			end
		end
	end
	return { cosmetics = cosmetics, equipped = equipped, numbers = numbers }
end

local function keptFaults(kept: Kept, profile: any): { string }
	local now = keptOf(profile)
	local fails = numberFaults(kept.numbers, now.numbers)
	for id in now.cosmetics do
		if not kept.cosmetics[id] then
			table.insert(fails, "Cosmetics gained " .. id)
		end
	end
	for id in kept.cosmetics do
		if not now.cosmetics[id] then
			table.insert(fails, "Cosmetics lost " .. id)
		end
	end
	for slot in kept.equipped do
		if (now.equipped[slot] or "") ~= kept.equipped[slot] then
			table.insert(fails, "Equipped." .. slot)
		end
	end
	for slot in now.equipped do
		if kept.equipped[slot] == nil and now.equipped[slot] ~= "" then
			table.insert(fails, "Equipped." .. slot)
		end
	end
	table.sort(fails)
	return fails
end

-- The player, his profile and an open t135Begin session, or why not.
local function sessionPlayer(): (Player?, any, string)
	local p = player()
	if not p then
		return nil, nil, "no player"
	end
	if not session then
		return nil, nil, "run t135Begin first: this mark spends and owns"
	end
	local profile = profileOf(p)
	if not profile then
		return nil, nil, "no profile"
	end
	return p, profile, ""
end

local function setPolicy(p: Player, allowed: any)
	policyTouched = true
	if allowed == "pending" then
		live().PolicyGate._TestClear(p)
	else
		live().PolicyGate._TestOverride(p, allowed == true)
	end
end

local function restorePolicy()
	local p = player()
	if p and policyTouched then
		policyTouched = false
		live().PolicyGate.Load(p)
	end
end

local function answerOf(kind: string?, data: { [string]: any }?): Answer
	return { kind = kind, data = data or {} }
end

local function answerText(a: Answer): string
	return tostring(a.kind) .. (if a.data.code then ":" .. tostring(a.data.code) else "")
end

-- The real open (CrateService._TestOpen) with its answer caught here, so no client sees it.
local function openAnswer(p: Player, crateId: string, fixture: { [string]: any }?): Answer
	local got = answerOf(nil, nil)
	local f: { [string]: any } = if fixture then table.clone(fixture) else {}
	f.Result = function(_who: Player, kind: string, data: { [string]: any }?)
		got = answerOf(kind, data)
	end
	live().CrateService._TestOpen(p, crateId, f)
	return got
end

local function buyAnswer(p: Player, id: string): Answer
	local kind, data = live().StoreService._TestBuy(p, id)
	return answerOf(kind, data)
end

local function claimAnswer(
	p: Player,
	pageId: string,
	tier: number,
	fixture: { [string]: any }?
): Answer
	local kind, data = live().IndexService._TestClaim(p, pageId, tier, fixture)
	return answerOf(kind, data)
end

-- The approved tables, keyed.
local function approvedPools(): { [string]: { rarity: string, chests: { string } } }
	local out: { [string]: { rarity: string, chests: { string } } } = {}
	for _, text in APPROVED_POOLS do
		local f = split(text)
		out[f[1]] = { rarity = f[2], chests = chestsOf(f[3]) }
	end
	return out
end

local function approvedOdds(): { [string]: { [string]: number } }
	local out: { [string]: { [string]: number } } = { Wood = {}, Gem = {} }
	for _, text in APPROVED_ODDS do
		local f = split(text)
		out[f[1]][f[2]] = tonumber(f[3]) :: number
	end
	return out
end

local function approvedWorkshop(): { [string]: { currency: string, price: number } }
	local out: { [string]: { currency: string, price: number } } = {}
	for _, text in APPROVED_WORKSHOP do
		local f = split(text)
		out[f[1]] = { currency = f[2], price = tonumber(f[3]) :: number }
	end
	return out
end

-- The 37 Slice 12 rows: approved, and not in today's pools.
local function newIds(): { string }
	local live620: { [string]: boolean } = {}
	for _, text in LIVE_V620_ROWS do
		live620[split(text)[1]] = true
	end
	local out: { string } = {}
	for _, text in APPROVED_POOLS do
		local id = split(text)[1]
		if not live620[id] then
			table.insert(out, id)
		end
	end
	return out
end

-- ─── v620, pasted ──────────────────────────────────────────────────────────
-- CrateService.Pool, WardrobeRules.PerItem and IndexService.Entries as they were at 6f2a8a8a, verbatim but for their
-- tables: COS.List, COS.Rows and META.Crates.Rows read the frozen v620 copies (V620), and Entries has no cache.

local V620 = { List = {} :: { any }, Rows = {} :: { [string]: any }, Crates = V620_CRATES }
for _, text in LIVE_V620_ROWS do
	local f = split(text)
	local row = { Id = f[1], Slot = f[2], Rarity = f[3], Crates = chestsOf(f[4]) }
	table.insert(V620.List, row)
	V620.Rows[row.Id] = row
end

local function v620Pool(crateId: string, rarity: string): { string }
	local pool = {}
	for _, r in V620.List do
		if r.Rarity == rarity and table.find(r.Crates, crateId) then
			table.insert(pool, r.Id)
		end
	end
	return pool
end

local function v620PerItem(id: string, crateId: string): number?
	local row = V620.Rows[id]
	local crate = V620.Crates[crateId]
	if not row or not crate or not table.find(row.Crates, crateId) then
		return nil
	end
	local odds = crate.Odds[row.Rarity]
	local pool = v620Pool(crateId, row.Rarity)
	if type(odds) ~= "number" or #pool == 0 then
		return nil
	end
	return odds / #pool
end

local function v620Entries(pageId: string): { string }
	local list: { string } = {}
	if pageId == "Classes" or pageId == "All" then
		for _, id in META.Classes.Order do
			table.insert(list, id)
		end
	end
	for _, r in V620.List do
		if r.InIndex ~= false and (pageId == "All" or r.Slot == pageId) then
			table.insert(list, r.Id)
		end
	end
	return list
end

-- The v620 rows as a LootRules fixture; drift = DRIFT_ID made Wood-only (mark 12's control).
local function v620Fixture(drift: boolean): LootRules.Fixture
	local list: { any } = {}
	for _, row in V620.List do
		local copy = table.clone(row)
		if drift and row.Id == DRIFT_ID then
			copy.Crates = { "Wood" }
		end
		table.insert(list, copy)
	end
	local pages: { [string]: any } = {}
	for _, pageId in V620_PAGE_ORDER do
		pages[pageId] = { Id = pageId, Name = pageId, Rewards = {} }
	end
	return { Crates = V620_CRATES, List = list, Pages = pages, Order = V620_PAGE_ORDER }
end

-- ─── The seasonal fixture ──────────────────────────────────────────────────

-- S_A in the season `now` falls in, S_B in the next, both PolicyBlocked Gold chests counting in Pity.Season; two rows
-- per rarity each (fixture ids, which no Config row has), and a Season<n> page per chest.
local function seasonFixture(now: number): ({ [string]: any }, number)
	local season = Progression.SeasonAt(now)
	local key = CRATES.SeasonPityKey or SEASON_PITY_KEY
	local prefix = META.Index.SeasonPagePrefix or SEASON_PAGE_PREFIX
	local crates: { [string]: any } = {}
	local list: { any } = {}
	local pages: { [string]: any } = {}
	for index, crateId in { FIXTURE_A, FIXTURE_B } do
		local s = season + index - 1
		crates[crateId] = {
			Id = crateId,
			Name = crateId,
			Currency = "HubGold",
			Price = FIXTURE_PRICE,
			Odds = FIXTURE_ODDS,
			PityAt = FIXTURE_PITY_AT,
			PityMinRarity = FIXTURE_PITY_MIN,
			Refund = {},
			PaidRandom = false,
			PolicyBlocked = true,
			Enabled = true,
			Placeholder = true,
			Season = s,
			PityKey = key,
		}
		for _, rarity in META.RarityOrder do
			if FIXTURE_ODDS[rarity] then
				for n = 1, FIXTURE_ROWS_PER_TIER do
					table.insert(list, {
						Id = string.format("T135_%s_%s%d", crateId, rarity, n),
						Slot = FIXTURE_SLOTS[rarity],
						Name = string.format("%s %s %d", crateId, rarity, n),
						Rarity = rarity,
						Crates = { crateId },
					})
				end
			end
		end
		local pageId = prefix .. s
		pages[pageId] = {
			Id = pageId,
			Name = string.format(META.Index.SeasonPageName or "Season %d", s),
			Season = s,
			Rewards = META.Index.SeasonRewards or { [1] = { Gems = INDEX_GEMS_TIER1 } },
		}
	end
	return { Crates = crates, List = list, Pages = pages }, season
end

local function fixtureIds(fx: { [string]: any }, crateId: string): { string }
	local out: { string } = {}
	for _, row in fx.List do
		if row.Crates[1] == crateId then
			table.insert(out, row.Id)
		end
	end
	return out
end

-- ─── Client evidence ───────────────────────────────────────────────────────

local function clientEvidence(id: string): { [string]: any }?
	local e = evidence[id]
	return if type(e) == "table" then e else nil
end

local function controlOf(e: { [string]: any }?): boolean
	return e ~= nil and type(e.control) == "table" and e.control.failed == true
end

local function missing(id: string): Mark
	return mark(
		false,
		false,
		"no %s evidence: run Controllers.LootProbe.Run:Invoke(%q), then clientEvidence",
		id,
		id
	)
end

local function clientMark(id: string): Mark
	local e = clientEvidence(id)
	if not e then
		return missing(id)
	end
	return mark(
		e.ok == true,
		controlOf(e),
		"%s ok=%s control.failed=%s real=%s",
		id,
		tostring(e.ok),
		tostring(controlOf(e)),
		brief(e.real)
	)
end

-- ─── Marks ─────────────────────────────────────────────────────────────────

-- 1. Pools: every row's chests are the approved table's, the tiers hold 12 / 13 / 13 / 5 and 5 / 13 / 13 / 13 / 9,
-- the kit, champion, starter and completion rows are in no chest, the 37 new rows are in the Index, Validate() = {}.
local function poolsMark(): Mark
	-- The control: an outfit and a Legendary planted in the Wood Chest and the Gem Chest's Mythic tier emptied.
	local planted: { any } = {}
	for _, row in COS.List do
		local copy: any = table.clone(row)
		if row.Id == CONTROL_OUTFIT then
			copy.Crates = { "Wood" }
		elseif row.Id == CONTROL_LEGENDARY then
			copy.Crates = { "Wood", "Gem" }
		elseif row.Rarity == CONTROL_MYTHIC then
			copy.Crates = {}
		end
		table.insert(planted, copy)
	end
	local controlProblems = LootRules.Validate({ List = planted })
	local controlFailed = #controlProblems >= 3
		and mentions(controlProblems, CONTROL_OUTFIT)
		and mentions(controlProblems, CONTROL_LEGENDARY)
		and mentions(controlProblems, CONTROL_MYTHIC)

	local fails: { string } = {}
	local approved = approvedPools()
	local seen = 0
	for _, row in COS.List do
		local want = approved[row.Id]
		if want then
			seen += 1
			if row.Rarity ~= want.rarity or not sameSet(row.Crates, want.chests) then
				table.insert(
					fails,
					string.format(
						"%s is %s in %s, the table %s in %s",
						row.Id,
						row.Rarity,
						table.concat(row.Crates, "+"),
						want.rarity,
						table.concat(want.chests, "+")
					)
				)
			end
		elseif #row.Crates > 0 then
			table.insert(fails, row.Id .. " is in a chest the table does not put it in")
		end
	end
	if seen ~= #APPROVED_POOLS then
		table.insert(fails, string.format("%d of the table's %d rows exist", seen, #APPROVED_POOLS))
	end
	local tiers: { string } = {}
	for _, crateId in CHESTS do
		local counts: { string } = {}
		for _, rarity in META.RarityOrder do
			local want = WANT_TIERS[crateId][rarity] or 0
			local got = #LootRules.Pool(crateId, rarity)
			if got > 0 or want > 0 then
				table.insert(counts, tostring(got))
			end
			if got ~= want then
				table.insert(
					fails,
					string.format("%s %s holds %d, want %d", crateId, rarity, got, want)
				)
			end
		end
		local total = #LootRules.Table(crateId)
		if total ~= WANT_TOTALS[crateId] then
			table.insert(
				fails,
				string.format("%s lists %d, want %d", crateId, total, WANT_TOTALS[crateId])
			)
		end
		table.insert(
			tiers,
			string.format("%s %d = %s", crateId, total, table.concat(counts, " / "))
		)
	end
	for _, id in NO_CHEST do
		local row = COS.Rows[id]
		if not row or #row.Crates > 0 then
			table.insert(fails, id .. " is missing or in a chest")
		end
	end
	for _, id in newIds() do
		local row = COS.Rows[id]
		if not row or row.InIndex == false then
			table.insert(fails, id .. " is missing or not in the Index")
		end
	end
	local problems = LootRules.Validate()
	for _, text in problems do
		table.insert(fails, "Validate: " .. text)
	end
	return mark(
		#fails == 0,
		controlFailed,
		"%s; Validate %d%s | control %d problems",
		table.concat(tiers, ", "),
		#problems,
		if #fails > 0 then ": " .. failList(fails) else "",
		#controlProblems
	)
end

-- 2. Odds: Table lists 43 / 53, sums to 100, each row is weight / sum x 100 / #tier, equals the approved odds and
-- WardrobeRules.PerItem; the per-item odds fall with rarity (reported).
local function oddsMark(): Mark
	-- The control: a fixture chest weighing 90 in all, its rows the Wood Chest's, with NoNormalize on.
	local ninety: any = table.clone(CRATES.Rows.Wood)
	ninety.Id = CONTROL_CRATE
	ninety.Odds = CONTROL_NINETY_ODDS
	local list: { any } = {}
	for _, row in COS.List do
		if table.find(row.Crates, "Wood") then
			local copy: any = table.clone(row)
			copy.Crates = { CONTROL_CRATE }
			table.insert(list, copy)
		end
	end
	local fx: LootRules.Fixture = { Crates = { [CONTROL_CRATE] = ninety }, List = list }
	LootRules._SetBreak("NoNormalize", true)
	local controlSum = sumOf(LootRules.Table(CONTROL_CRATE, fx))
	LootRules._SetBreak("NoNormalize", false)
	local controlFailed = math.abs(controlSum - 100) > SUM_TOLERANCE

	local fails: { string } = {}
	local normalised = sumOf(LootRules.Table(CONTROL_CRATE, fx))
	if math.abs(normalised - 100) > SUM_TOLERANCE then
		table.insert(fails, string.format("the 90 fixture sums to %.12f", normalised))
	end
	local approved = approvedOdds()
	local falls: { string } = {}
	for _, crateId in CHESTS do
		local crate = CRATES.Rows[crateId]
		local entries = LootRules.Table(crateId)
		local total = oddsTotal(crate)
		if #entries ~= WANT_TOTALS[crateId] then
			table.insert(fails, string.format("%s lists %d", crateId, #entries))
		end
		local listed: { [string]: boolean } = {}
		local last = math.huge
		local falling = true
		local lastRarity = ""
		for _, e in entries do
			listed[e.Id] = true
			local want = crate.Odds[e.Rarity] / total * 100 / #LootRules.Pool(crateId, e.Rarity)
			if math.abs(e.Chance - want) > EXACT_TOLERANCE then
				table.insert(
					fails,
					string.format("%s %s %.6f, want %.6f", crateId, e.Id, e.Chance, want)
				)
			end
			local frozen = approved[crateId][e.Id]
			if not frozen or math.abs(e.Chance - frozen) > ODDS_TOLERANCE then
				table.insert(
					fails,
					string.format(
						"%s %s %.6f, approved %s",
						crateId,
						e.Id,
						e.Chance,
						tostring(frozen)
					)
				)
			end
			local room = WardrobeRules.PerItem(e.Id, crateId)
			if room == nil or math.abs(room - e.Chance) > EXACT_TOLERANCE then
				table.insert(
					fails,
					string.format("%s %s Wardrobe %s", crateId, e.Id, tostring(room))
				)
			end
			if e.Rarity ~= lastRarity then
				if e.Chance > last then
					falling = false
				end
				last, lastRarity = e.Chance, e.Rarity
			end
		end
		for id in approved[crateId] do
			if not listed[id] then
				table.insert(fails, string.format("%s does not list %s", crateId, id))
			end
		end
		local sum = sumOf(entries)
		if math.abs(sum - 100) > SUM_TOLERANCE then
			table.insert(fails, string.format("%s sums to %.12f", crateId, sum))
		end
		table.insert(falls, string.format("%s falls=%s", crateId, tostring(falling)))
	end
	return mark(
		#fails == 0,
		controlFailed,
		"Wood %d Gem %d, sums 100; %s%s | control sum %.4f",
		#LootRules.Table("Wood"),
		#LootRules.Table("Gem"),
		table.concat(falls, " "),
		if #fails > 0 then "; " .. failList(fails) else "",
		controlSum
	)
end

-- 3. Rolls: n rolls per chest through RollRarity (no pity) and PickItem.
local function rollFaults(n: number, makeRng: () -> any): ({ string }, string)
	local crateService = live().CrateService
	local fails: { string } = {}
	local parts: { string } = {}
	for _, crateId in CHESTS do
		local crate = CRATES.Rows[crateId]
		local rng = makeRng()
		local byId: { [string]: LootRules.Chance } = {}
		for _, e in LootRules.Table(crateId) do
			byId[e.Id] = e
		end
		local items: { [string]: number } = {}
		local rarities: { [string]: number } = {}
		local unpooled = 0
		for i = 1, n do
			local rarity = crateService.RollRarity(crate, 0, rng, true)
			local id = crateService.PickItem(crate, rarity, rng)
			rarities[rarity] = (rarities[rarity] or 0) + 1
			local entry = if id then byId[id] else nil
			if not entry or entry.Rarity ~= rarity then
				unpooled += 1
			else
				items[id :: string] = (items[id :: string] or 0) + 1
			end
			if i % YIELD_EVERY == 0 then
				task.wait()
			end
		end
		local never = 0
		for id, e in byId do
			local count = items[id] or 0
			if count == 0 then
				never += 1
			elseif math.abs(count / n * 100 - e.Chance) > ITEM_TOLERANCE_PP then
				table.insert(
					fails,
					string.format("%s %s %.2f%% vs %.2f%%", crateId, id, count / n * 100, e.Chance)
				)
			end
		end
		if never > 0 then
			table.insert(fails, string.format("%s: %d rows never rolled", crateId, never))
		end
		if unpooled > 0 then
			table.insert(fails, string.format("%s: %d rolls outside the pool", crateId, unpooled))
		end
		local total = oddsTotal(crate)
		for _, rarity in META.RarityOrder do
			local weight = crate.Odds[rarity]
			local want = if type(weight) == "number" and weight > 0 then weight / total * 100 else 0
			local got = (rarities[rarity] or 0) / n * 100
			if math.abs(got - want) > RARITY_TOLERANCE_PP then
				table.insert(
					fails,
					string.format("%s %s %.2f%% vs %.2f%%", crateId, rarity, got, want)
				)
			end
		end
		local distinct = 0
		for _ in items do
			distinct += 1
		end
		table.insert(parts, string.format("%s %d distinct", crateId, distinct))
	end
	return fails, table.concat(parts, ", ")
end

local function rollsMark(): Mark
	local controlFails = rollFaults(CONTROL_ROLLS, stubRng)
	local fails, summary = rollFaults(ROLLS_PER_CRATE, function(): any
		return Random.new(ROLL_SEED)
	end)
	return mark(
		#fails == 0,
		#controlFails > 0,
		"%d rolls per chest (seed %d): %s%s | control (always low) %d faults",
		ROLLS_PER_CRATE,
		ROLL_SEED,
		summary,
		if #fails > 0 then "; " .. failList(fails) else "",
		#controlFails
	)
end

-- 4. Pity: the stubbed pity opens, a real Gem open at Pity.Gem 49, a v620 record's counters through normalize, and the
-- shared Pity.Season carried from S_A to S_B, Wood and Gem untouched.
local function pityMark(): Mark
	local p, _, why = sessionPlayer()
	if not p then
		return mark(false, false, "%s", why)
	end
	local d = live()
	local fails: { string } = {}
	local now = os.time()
	local fx, season = seasonFixture(now)
	local key = "Pity." .. (CRATES.SeasonPityKey or SEASON_PITY_KEY)
	setPolicy(p, true)
	-- Five opens: FIXTURE_OPENS_IN_A of S_A in its season, the rest of S_B in the next, an always-low rng.
	local function seasonRun(): ({ string }, { string }, { string })
		grant(p, { { Op = "Set", Path = key, Value = 0 } })
		local before = numbersOf(p)
		local rarities: { string } = {}
		local counters: { string } = {}
		for i = 1, FIXTURE_OPENS do
			local inA = i <= FIXTURE_OPENS_IN_A
			local answer = openAnswer(p, if inA then FIXTURE_A else FIXTURE_B, {
				Crates = fx.Crates,
				List = fx.List,
				Now = if inA then now else Progression.SeasonEndsAt(season),
				Rng = stubRng(),
			})
			table.insert(
				rarities,
				if answer.kind == "Roll" then tostring(answer.data.rarity) else answerText(answer)
			)
			table.insert(counters, tostring(numbersOf(p)[key]))
		end
		local after = numbersOf(p)
		local moved: { string } = {}
		for _, chest in CHESTS do
			local field = "Pity." .. chest
			if before[field] ~= after[field] then
				table.insert(moved, field)
			end
		end
		return rarities, counters, moved
	end
	d.CrateService._SetBreak("IgnorePity", true)
	local controlRarities = seasonRun()
	d.CrateService._SetBreak("IgnorePity", false)
	local controlFailed = rank(controlRarities[FIXTURE_OPENS]) < rank(FIXTURE_PITY_MIN)

	local rarities, counters, moved = seasonRun()
	if rank(rarities[FIXTURE_OPENS]) < rank(FIXTURE_PITY_MIN) then
		table.insert(fails, "the season pity open gave " .. tostring(rarities[FIXTURE_OPENS]))
	end
	for i = 1, FIXTURE_OPENS - 1 do
		if counters[i] ~= tostring(i) then
			table.insert(fails, string.format("Pity.Season after open %d is %s", i, counters[i]))
		end
	end
	if counters[FIXTURE_OPENS] ~= "0" then
		table.insert(fails, "Pity.Season did not reset: " .. tostring(counters[FIXTURE_OPENS]))
	end
	if #moved > 0 then
		table.insert(fails, "moved " .. table.concat(moved, ", "))
	end
	-- The stubs at PityAt - 1.
	local stub = stubRng()
	local stubbed: { string } = {}
	for _, crateId in CHESTS do
		local crate = CRATES.Rows[crateId]
		local rolled = d.CrateService.RollRarity(crate, crate.PityAt - 1, stub)
		table.insert(stubbed, crateId .. "=" .. rolled)
		if
			rank(rolled) < rank(crate.PityMinRarity)
			or d.CrateService.NewPity(crate, crate.PityAt - 1, rolled) ~= 0
		then
			table.insert(fails, string.format("%s pity stub gave %s", crateId, rolled))
		end
	end
	-- A real Gem open at Pity.Gem = PityAt - 1.
	local gem = CRATES.Rows.Gem
	grant(p, { { Op = "Set", Path = "Pity.Gem", Value = gem.PityAt - 1 } })
	local real = openAnswer(p, "Gem", { Rng = Random.new() })
	local gemAfter = numbersOf(p)["Pity.Gem"]
	if real.kind ~= "Roll" or rank(real.data.rarity) < rank(gem.PityMinRarity) or gemAfter ~= 0 then
		table.insert(
			fails,
			string.format("real Gem pity open %s, Pity.Gem %s", brief(real), tostring(gemAfter))
		)
	end
	-- A v620 record's counters (and a Pity.Season key) through normalize.
	local migrated = d.StatsService._Test.Migrate({
		SchemaVersion = d.StatsService.SCHEMA_VERSION,
		Pity = { Wood = 17, Gem = 33, Season = 4 },
	})
	if
		migrated.Pity.Wood ~= 17
		or migrated.Pity.Gem ~= 33
		or migrated.Pity.Season ~= 4
		or LootRules.PityOf(migrated, CRATES.Rows.Wood) ~= 17
		or LootRules.PityOf(migrated, gem) ~= 33
	then
		table.insert(fails, "normalize " .. brief(migrated.Pity))
	end
	return mark(
		#fails == 0,
		controlFailed,
		"season opens %s (Pity.Season %s); stubs %s; real Gem %s; normalize %s%s | control 5th %s",
		table.concat(rarities, ","),
		table.concat(counters, ","),
		table.concat(stubbed, " "),
		answerText(real) .. ":" .. tostring(real.data.rarity),
		brief(migrated.Pity),
		if #fails > 0 then "; " .. failList(fails) else "",
		tostring(controlRarities[FIXTURE_OPENS])
	)
end

-- 5. Season: S_A opens in its season and answers "closed" at its end with nothing changed; its rows sell in the
-- Workshop only while it is open; a Season page lists its chest's rows and no slot page or All does; S_B's page
-- refuses a claim before its season and pays after it ends.
local function seasonMark(): Mark
	local p, _, why = sessionPlayer()
	if not p then
		return mark(false, false, "%s", why)
	end
	local fails: { string } = {}
	local now = os.time()
	local fx, season = seasonFixture(now)
	local endsAt = Progression.SeasonEndsAt(season)
	local openFx = function(at: number): { [string]: any }
		return { Crates = fx.Crates, List = fx.List, Now = at, Rng = stubRng() }
	end
	setPolicy(p, true)
	-- The control: NoWindow, so the open at the season's end rolls.
	live().CrateService._SetBreak("NoWindow", true)
	local control = openAnswer(p, FIXTURE_A, openFx(endsAt))
	live().CrateService._SetBreak("NoWindow", false)
	local controlFailed = control.kind == "Roll"

	local inSeason = openAnswer(p, FIXTURE_A, openFx(now))
	if inSeason.kind ~= "Roll" then
		table.insert(fails, "in season: " .. answerText(inSeason))
	end
	local before = numbersOf(p)
	local closed = openAnswer(p, FIXTURE_A, openFx(endsAt))
	if closed.kind ~= "Error" or closed.data.code ~= "closed" then
		table.insert(fails, "at the end: " .. answerText(closed))
	end
	for _, text in numberFaults(before, numbersOf(p)) do
		table.insert(fails, "closed changed " .. text)
	end
	local idsA = fixtureIds(fx, FIXTURE_A)
	local idsB = fixtureIds(fx, FIXTURE_B)
	local rowA = fx.List[1]
	if not LootRules.WorkshopOffer(rowA, false, now, fx) then
		table.insert(fails, "no Workshop offer in season")
	end
	if LootRules.WorkshopOffer(rowA, false, endsAt, fx) then
		table.insert(fails, "a Workshop offer after the season")
	end
	local prefix = META.Index.SeasonPagePrefix or SEASON_PAGE_PREFIX
	local pageA, pageB = prefix .. season, prefix .. (season + 1)
	if not sameSet(LootRules.IndexEntries(pageA, fx), idsA) then
		table.insert(fails, pageA .. " lists " .. brief(LootRules.IndexEntries(pageA, fx)))
	end
	local leaked: { string } = {}
	for _, pageId in { "All", table.unpack(META.Slots) } do
		for _, id in LootRules.IndexEntries(pageId, fx) do
			if table.find(idsA, id) or table.find(idsB, id) then
				table.insert(leaked, pageId .. ":" .. id)
			end
		end
	end
	if #leaked > 0 then
		table.insert(fails, "season rows on " .. table.concat(leaked, ", "))
	end
	local ops: { any } = {}
	for _, id in idsB do
		table.insert(ops, { Op = "Own", Set = "Cosmetics", Id = id })
	end
	grant(p, ops)
	local claimFx = { Crates = fx.Crates, List = fx.List, Pages = fx.Pages, Now = now }
	local early = claimAnswer(p, pageB, 1, claimFx)
	if early.kind ~= "Error" or early.data.code ~= "tier" then
		table.insert(fails, pageB .. " before its season: " .. answerText(early))
	end
	local lateFx = table.clone(claimFx)
	lateFx.Now = Progression.SeasonEndsAt(season + 1) + 1
	local gemsBefore = numbersOf(p).Gems
	local late = claimAnswer(p, pageB, 1, lateFx)
	local paid = numbersOf(p).Gems - gemsBefore
	if late.kind ~= "Claimed" or paid ~= late.data.gems then
		table.insert(
			fails,
			string.format("%s after its season: %s, +%d Gems", pageB, answerText(late), paid)
		)
	end
	return mark(
		#fails == 0,
		controlFailed,
		"season %d: open %s, at end %s; %s lists %d; %s early %s, late %s +%d%s | control %s",
		season,
		answerText(inSeason),
		answerText(closed),
		pageA,
		#idsA,
		pageB,
		answerText(early),
		answerText(late),
		paid,
		if #fails > 0 then "; " .. failList(fails) else "",
		answerText(control)
	)
end

-- 6. Policy: restricted, both chests answer "policy" and nothing changes, no badge, no Wood goal; pending, both
-- "policy" and the Workshop "rotation"; allowed, the Wood goal shows and both chests roll.
local function policyMark(): Mark
	local p, profile, why = sessionPlayer()
	if not p then
		return mark(false, false, "%s", why)
	end
	local startOpens = profile.CrateOpens
	local fails: { string } = {}
	local wood = CRATES.Rows.Wood
	local woodGoal = string.format(META.Goals.OpenWoodCrate, wood.Price)
	-- The Wood goal needs a played match and no open yet.
	local function noOpensYet()
		local now = profileOf(p)
		local ops: { any } = {}
		if now.CrateOpens ~= 0 then
			table.insert(ops, { Op = "Add", Path = "CrateOpens", Amount = -now.CrateOpens })
		end
		if now.Matches == 0 then
			table.insert(ops, { Op = "Add", Path = "Matches", Amount = 1 })
		end
		if #ops > 0 then
			grant(p, ops)
		end
	end
	-- The control: IgnorePolicyField, so a restricted player's Wood rolls.
	setPolicy(p, false)
	live().CrateService._SetBreak("IgnorePolicyField", true)
	local control = openAnswer(p, "Wood", nil)
	live().CrateService._SetBreak("IgnorePolicyField", false)
	local controlFailed = control.kind == "Roll"

	noOpensYet()
	setPolicy(p, false)
	local before = numbersOf(p)
	local woodNo = openAnswer(p, "Wood", nil)
	local gemNo = openAnswer(p, "Gem", nil)
	for _, answer in { woodNo, gemNo } do
		if answer.kind ~= "Error" or answer.data.code ~= "policy" then
			table.insert(fails, "restricted: " .. answerText(answer))
		end
	end
	for _, text in numberFaults(before, numbersOf(p)) do
		table.insert(fails, "restricted changed " .. text)
	end
	local badgeNo = p:GetAttribute("Badge_Crates")
	local goalNo = p:GetAttribute("GoalText")
	if badgeNo ~= 0 then
		table.insert(fails, "restricted Badge_Crates " .. tostring(badgeNo))
	end
	if goalNo == woodGoal then
		table.insert(fails, "restricted goal " .. tostring(goalNo))
	end
	setPolicy(p, "pending")
	local woodPending = openAnswer(p, "Wood", nil)
	local gemPending = openAnswer(p, "Gem", nil)
	local shopPending = buyAnswer(p, GEMS_FIRST)
	for _, answer in { woodPending, gemPending } do
		if answer.kind ~= "Error" or answer.data.code ~= "policy" then
			table.insert(fails, "pending: " .. answerText(answer))
		end
	end
	if shopPending.kind ~= "Error" or shopPending.data.code ~= "rotation" then
		table.insert(fails, "pending Workshop: " .. answerText(shopPending))
	end
	if p:GetAttribute("GoalText") == woodGoal then
		table.insert(fails, "pending goal shows the Wood Chest")
	end
	setPolicy(p, true)
	local goalYes = p:GetAttribute("GoalText")
	local badgeYes = p:GetAttribute("Badge_Crates")
	if goalYes ~= woodGoal then
		table.insert(fails, "allowed goal " .. tostring(goalYes))
	end
	local woodYes = openAnswer(p, "Wood", nil)
	local gemYes = openAnswer(p, "Gem", nil)
	for _, answer in { woodYes, gemYes } do
		if answer.kind ~= "Roll" then
			table.insert(fails, "allowed: " .. answerText(answer))
		end
	end
	return mark(
		#fails == 0,
		controlFailed,
		"restricted %s/%s badge %s; pending %s/%s Workshop %s; allowed goal ok=%s badge %s, %s/%s (start %s)%s | control %s",
		answerText(woodNo),
		answerText(gemNo),
		tostring(badgeNo),
		answerText(woodPending),
		answerText(gemPending),
		answerText(shopPending),
		tostring(goalYes == woodGoal),
		tostring(badgeYes),
		answerText(woodYes),
		answerText(gemYes),
		tostring(startOpens),
		if #fails > 0 then "; " .. failList(fails) else "",
		answerText(control)
	)
end

-- The ids of one Workshop kind (currency, and price when given), the preferred ones first, none featured.
local function candidates(
	first: { string },
	currency: string,
	price: number?,
	featured: string
): { string }
	local workshop = approvedWorkshop()
	local out: { string } = {}
	for _, id in first do
		if id ~= featured then
			table.insert(out, id)
		end
	end
	for _, text in APPROVED_WORKSHOP do
		local f = split(text)
		local row = workshop[f[1]]
		if
			row.currency == currency
			and (price == nil or row.price == price)
			and f[1] ~= featured
			and not table.find(out, f[1])
		then
			table.insert(out, f[1])
		end
	end
	return out
end

local function firstUnowned(p: Player, ids: { string }): string?
	for _, id in ids do
		if not owned(p, id) then
			return id
		end
	end
	return nil
end

-- A real Workshop sale of `id`: Bought at its approved price, the wallet down by it, then "owned".
local function saleFaults(
	p: Player,
	id: string,
	want: { currency: string, price: number }
): { string }
	local fails: { string } = {}
	local before = numbersOf(p)
	local bought = buyAnswer(p, id)
	local spent = before[want.currency] - numbersOf(p)[want.currency]
	if
		bought.kind ~= "Bought"
		or bought.data.workshop ~= true
		or bought.data.currency ~= want.currency
		or bought.data.spend ~= want.price
		or spent ~= want.price
		or not owned(p, id)
	then
		table.insert(fails, string.format("%s: %s, spent %s", id, brief(bought), tostring(spent)))
	end
	local again = buyAnswer(p, id)
	if again.kind ~= "Error" or again.data.code ~= "owned" then
		table.insert(fails, id .. " again: " .. answerText(again))
	end
	return fails
end

-- 7. Workshop: a known restricted player buys at the approved prices (Gems and Gold), is refused when he owns it or is
-- short, gets "rotation" for rows no chest holds, pays the Store price for the featured offer; an allowed player gets
-- "rotation"; all 73 offers equal the approved table.
local function workshopMark(): Mark
	local p, _, why = sessionPlayer()
	if not p then
		return mark(false, false, "%s", why)
	end
	local d = live()
	local fails: { string } = {}
	local notes: { string } = {}
	local featured = d.StoreService.CurrentFeatured()
	local workshop = approvedWorkshop()
	local goldIds = candidates(GOLD_FIRST, "HubGold", nil, featured.OfferId)
	local gemIds = candidates({ GEMS_FIRST }, "Gems", nil, featured.OfferId)
	-- The control and the allowed case use Gold rows other than the spec's, so those stay unowned for their sale.
	local spareIds: { string } = {}
	for _, id in goldIds do
		if not table.find(GOLD_FIRST, id) then
			table.insert(spareIds, id)
		end
	end
	-- The control: an allowed player with WorkshopForAll on buys a chest row.
	setPolicy(p, true)
	local controlId = firstUnowned(p, spareIds)
	local control = answerOf(nil, nil)
	if controlId then
		d.StoreService._SetBreak("WorkshopForAll", true)
		control = buyAnswer(p, controlId)
		d.StoreService._SetBreak("WorkshopForAll", false)
	end
	local controlFailed = control.kind == "Bought"

	local allowedId = firstUnowned(p, spareIds)
	if allowedId then
		local allowed = buyAnswer(p, allowedId)
		if allowed.kind ~= "Error" or allowed.data.code ~= "rotation" then
			table.insert(fails, "allowed " .. allowedId .. ": " .. answerText(allowed))
		end
	else
		table.insert(fails, "no unowned Gold row left for the allowed case")
	end
	setPolicy(p, false)
	-- Every offer equals the approved table.
	local offers = 0
	for id, want in workshop do
		local offer = d.StoreService.WorkshopOffer(p, id)
		if offer and offer.Currency == want.currency and offer.Price == want.price then
			offers += 1
		else
			table.insert(fails, string.format("offer %s %s", id, brief(offer)))
		end
	end
	for _, id in ROTATION_IDS do
		if id ~= featured.OfferId then
			local answer = buyAnswer(p, id)
			if answer.kind ~= "Error" or answer.data.code ~= "rotation" then
				table.insert(fails, id .. ": " .. answerText(answer))
			end
		end
	end
	-- Gems: Head_PrismHalo for 500, unless the walkthrough bought it already (then its Bought is in the log).
	local open = session :: Session
	local boughtInWalk = 0
	for _, entry in open.results do
		if
			entry.kind == "Bought"
			and entry.data.offerId == GEMS_FIRST
			and entry.data.workshop == true
		then
			boughtInWalk += 1
		end
	end
	local gemsSold = 0
	if boughtInWalk > 0 and owned(p, GEMS_FIRST) then
		gemsSold += 1
		table.insert(notes, GEMS_FIRST .. " bought in the walkthrough")
		local again = buyAnswer(p, GEMS_FIRST)
		if again.kind ~= "Error" or again.data.code ~= "owned" then
			table.insert(fails, GEMS_FIRST .. " again: " .. answerText(again))
		end
	else
		local id = firstUnowned(p, gemIds)
		if id then
			for _, text in saleFaults(p, id, workshop[id]) do
				table.insert(fails, text)
			end
			gemsSold += 1
			table.insert(notes, "Gems " .. id)
		end
	end
	-- Gold: KillFx_Poof for 500 and Title_Untouchable for 3,000, each when unowned (an owned one is refused).
	local goldSold = 0
	for _, id in GOLD_FIRST do
		if id ~= featured.OfferId then
			if owned(p, id) then
				local answer = buyAnswer(p, id)
				if answer.kind ~= "Error" or answer.data.code ~= "owned" then
					table.insert(fails, id .. " owned: " .. answerText(answer))
				end
				table.insert(notes, id .. " owned already")
			else
				for _, text in saleFaults(p, id, workshop[id]) do
					table.insert(fails, text)
				end
				goldSold += 1
			end
		end
	end
	if goldSold == 0 then
		local id = firstUnowned(p, goldIds)
		if id then
			for _, text in saleFaults(p, id, workshop[id]) do
				table.insert(fails, text)
			end
			goldSold += 1
			table.insert(notes, "Gold " .. id)
		end
	end
	if gemsSold == 0 or goldSold == 0 then
		table.insert(
			fails,
			string.format("sold Gems %d, Gold %d: no unowned row to sell", gemsSold, goldSold)
		)
	end
	-- Short: FUNDS_LEFT Gems against a 500-Gem row.
	local fundsIds =
		candidates({ FUNDS_FIRST }, "Gems", workshop[FUNDS_FIRST].price, featured.OfferId)
	local fundsId = firstUnowned(p, fundsIds)
	if fundsId then
		local gems = numbersOf(p).Gems
		grant(p, { { Op = "Add", Path = "Gems", Amount = FUNDS_LEFT - gems } })
		local short = buyAnswer(p, fundsId)
		grant(p, { { Op = "Add", Path = "Gems", Amount = gems - FUNDS_LEFT } })
		local wantShort = workshop[fundsId].price - FUNDS_LEFT
		if
			short.kind ~= "Error"
			or short.data.code ~= "funds"
			or short.data.short ~= wantShort
			or short.data.currency ~= "Gems"
		then
			table.insert(fails, string.format("%s short: %s", fundsId, brief(short)))
		end
		if owned(p, fundsId) then
			table.insert(fails, fundsId .. " was granted while short")
		end
	else
		table.insert(fails, "no unowned 500-Gem row for the funds case")
	end
	-- The featured offer: the Store's price, not the Workshop's.
	if owned(p, featured.OfferId) then
		table.insert(notes, featured.OfferId .. " (featured) owned already")
	else
		local before = numbersOf(p)
		local answer = buyAnswer(p, featured.OfferId)
		local spent = before[featured.Currency] - numbersOf(p)[featured.Currency]
		if answer.kind ~= "Bought" or answer.data.workshop == true or spent ~= featured.Price then
			table.insert(
				fails,
				string.format(
					"featured %s: %s, spent %s",
					featured.OfferId,
					brief(answer),
					tostring(spent)
				)
			)
		end
	end
	return mark(
		#fails == 0,
		controlFailed,
		"offers %d of %d; %s%s | control %s %s",
		offers,
		#APPROVED_WORKSHOP,
		table.concat(notes, "; "),
		if #fails > 0 then "; " .. failList(fails) else "",
		tostring(controlId),
		answerText(control)
	)
end

-- 8. Index: the 12 pages' entries and order, no Outfit or Season page, every page listed; the Kill Effect page pays
-- its tier 1 (+10) once at 3 of 6, then "tier"; an empty page never pays; and the client's C135Index reading.
local function indexMark(): Mark
	local p, _, why = sessionPlayer()
	if not p then
		return mark(false, false, "%s", why)
	end
	local d = live()
	local fails: { string } = {}
	local now = os.time()
	-- The control: AllowEmpty, so an empty page pays its tier 1.
	local emptyRewards = { [1] = { Gems = INDEX_GEMS_TIER1 } }
	local gemsBefore = numbersOf(p).Gems
	d.IndexService._SetBreak("AllowEmpty", true)
	local control = claimAnswer(p, CONTROL_PAGE, 1, {
		Pages = {
			[CONTROL_PAGE] = { Id = CONTROL_PAGE, Name = CONTROL_PAGE, Rewards = emptyRewards },
		},
	})
	d.IndexService._SetBreak("AllowEmpty", false)
	local serverControl = control.kind == "Claimed"
		and numbersOf(p).Gems - gemsBefore == INDEX_GEMS_TIER1

	local empty = claimAnswer(p, EMPTY_PAGE, 1, {
		Pages = {
			[EMPTY_PAGE] = { Id = EMPTY_PAGE, Name = EMPTY_PAGE, Rewards = emptyRewards },
		},
	})
	if empty.kind ~= "Error" or empty.data.code ~= "tier" then
		table.insert(fails, "empty page: " .. answerText(empty))
	end
	local counts: { string } = {}
	for _, pageId in WANT_ORDER do
		local got = #d.IndexService.Entries(pageId)
		table.insert(counts, pageId .. " " .. got)
		if got ~= WANT_ENTRIES[pageId] then
			table.insert(fails, string.format("%s %d, want %d", pageId, got, WANT_ENTRIES[pageId]))
		end
		if not LootRules.IndexListed(pageId, now) then
			table.insert(fails, pageId .. " is not listed")
		end
	end
	if not sameOrder(META.Index.Order, WANT_ORDER) then
		table.insert(fails, "Index.Order " .. table.concat(META.Index.Order, ","))
	end
	local prefix = META.Index.SeasonPagePrefix or SEASON_PAGE_PREFIX
	for pageId in META.Index.Pages do
		local season = string.sub(pageId, 1, #prefix) == prefix
		if (pageId == OUTFIT_PAGE or season) and LootRules.IndexListed(pageId, now) then
			table.insert(fails, pageId .. " is listed")
		end
	end
	-- The Kill Effect page: claimed in the walkthrough (its Claimed is in the log), else here at 3 of 6.
	local open = session :: Session
	local paidInWalk = 0
	for _, entry in open.results do
		if
			entry.kind == "Claimed"
			and entry.data.pageId == KILLFX_PAGE
			and entry.data.tier == 1
		then
			paidInWalk += 1
		end
	end
	local paidHere = 0
	local found = #d.IndexService.Found(profileOf(p), KILLFX_PAGE)
	if paidInWalk == 0 then
		local ops: { any } = {}
		for _, id in KILLFX_IDS do
			table.insert(ops, { Op = "Own", Set = "Cosmetics", Id = id })
		end
		grant(p, ops)
		found = #d.IndexService.Found(profileOf(p), KILLFX_PAGE)
		local gems = numbersOf(p).Gems
		local first = claimAnswer(p, KILLFX_PAGE, 1, nil)
		if
			first.kind == "Claimed"
			and first.data.gems == INDEX_GEMS_TIER1
			and numbersOf(p).Gems - gems == INDEX_GEMS_TIER1
		then
			paidHere += 1
		else
			table.insert(fails, "Kill Effect tier 1: " .. brief(first))
		end
	end
	local again = claimAnswer(p, KILLFX_PAGE, 1, nil)
	if again.kind ~= "Error" or again.data.code ~= "tier" then
		table.insert(fails, "Kill Effect again: " .. answerText(again))
	end
	if paidInWalk + paidHere ~= 1 or found < MIN_KILLFX_FOUND then
		table.insert(
			fails,
			string.format(
				"Kill Effect paid %d (walkthrough %d) at %d found",
				paidInWalk + paidHere,
				paidInWalk,
				found
			)
		)
	end
	if (profileOf(p).IndexClaimed[KILLFX_PAGE] or 0) < 1 then
		table.insert(fails, "IndexClaimed.KillFx not set")
	end
	-- The client: its entries are the server's (real.counts, when it reports them), its tabs and claim copy.
	local e = clientEvidence("C135Index")
	if not e then
		table.insert(
			fails,
			'no C135Index evidence: run Controllers.LootProbe.Run:Invoke("C135Index")'
		)
	else
		if e.ok ~= true then
			table.insert(fails, "C135Index " .. brief(e.real))
		end
		local reported = if type(e.real) == "table" then e.real.counts else nil
		if type(reported) == "table" then
			for _, pageId in WANT_ORDER do
				if
					reported[pageId] ~= nil
					and reported[pageId] ~= #d.IndexService.Entries(pageId)
				then
					table.insert(
						fails,
						string.format("client %s %s", pageId, tostring(reported[pageId]))
					)
				end
			end
		end
	end
	return mark(
		#fails == 0,
		serverControl and controlOf(e),
		"%s; Kill Effect paid %d at %d found%s | control empty %s, client %s",
		table.concat(counts, ", "),
		paidInWalk + paidHere,
		found,
		if #fails > 0 then "; " .. failList(fails) else "",
		answerText(control),
		tostring(controlOf(e))
	)
end

-- 11. Sources: Unsourced() = {}; no Slice 10 or 11 row is left in no chest; every pooled row has a Workshop offer for a
-- restricted player; every product-only row is owned by its pack.
local function sourcesMark(): Mark
	local orphan = {
		Id = CONTROL_ORPHAN,
		Slot = "Head",
		Name = CONTROL_ORPHAN,
		Rarity = "Common",
		Crates = {},
	}
	local controlList = LootRules.Unsourced({ List = { orphan } })
	local controlFailed = table.find(controlList, CONTROL_ORPHAN) ~= nil

	local fails: { string } = {}
	local unsourced = LootRules.Unsourced()
	if #unsourced > 0 then
		table.insert(fails, "unsourced " .. table.concat(unsourced, ", "))
	end
	for _, id in newIds() do
		local row = COS.Rows[id]
		if not row or #row.Crates == 0 then
			table.insert(fails, id .. " is in no chest")
		end
	end
	local now = os.time()
	local offers, productOnly = 0, 0
	for _, row in COS.List do
		if #row.Crates > 0 then
			if LootRules.WorkshopOffer(row, false, now) then
				offers += 1
			else
				table.insert(fails, row.Id .. " has no Workshop offer")
			end
		end
		if row.ProductOnly == true then
			productOnly += 1
			local by: string? = nil
			for key, pack in META.Products.Packs do
				if pack.Owns and table.find(pack.Owns, row.Id) then
					by = key
				end
			end
			if not by or (row.Source ~= nil and by ~= row.Source) then
				table.insert(fails, row.Id .. " is owned by " .. tostring(by))
			end
		end
	end
	return mark(
		#fails == 0,
		controlFailed,
		"unsourced %d; offers %d; product-only %d%s | control %s",
		#unsourced,
		offers,
		productOnly,
		if #fails > 0 then "; " .. failList(fails) else "",
		table.concat(controlList, ",")
	)
end

-- What LootRules answers over a fixture that differs from the pasted v620 functions over the v620 rows.
local function parityFaults(fx: LootRules.Fixture): { string }
	local crateService = live().CrateService
	local fails: { string } = {}
	for _, crateId in CHESTS do
		for _, rarity in META.RarityOrder do
			if not sameOrder(LootRules.Pool(crateId, rarity, fx), v620Pool(crateId, rarity)) then
				table.insert(fails, string.format("Pool %s %s", crateId, rarity))
			end
		end
		for _, row in V620.List do
			if LootRules.PerItem(row.Id, crateId, fx) ~= v620PerItem(row.Id, crateId) then
				table.insert(fails, string.format("PerItem %s %s", row.Id, crateId))
			end
		end
		local want: { string } = {}
		for _, rarity in META.RarityOrder do
			for _, id in v620Pool(crateId, rarity) do
				table.insert(want, id)
			end
		end
		local entries = LootRules.Table(crateId, fx)
		local got: { string } = {}
		for _, e in entries do
			table.insert(got, e.Id)
			if e.Chance ~= v620PerItem(e.Id, crateId) then
				table.insert(fails, string.format("Table %s %s", crateId, e.Id))
			end
		end
		if not sameOrder(got, want) then
			table.insert(fails, "Table order " .. crateId)
		end
		local crate = V620_CRATES[crateId]
		for _, allowed in { true, false } do
			local today = crate.PaidRandom and not allowed
			if LootRules.Blocked(crate, allowed) ~= today then
				table.insert(fails, string.format("Blocked %s %s", crateId, tostring(allowed)))
			end
		end
		local shut = table.clone(crate)
		shut.Enabled = false
		if
			LootRules.IsOpen(crate, os.time()) ~= true
			or LootRules.IsOpen(shut, os.time()) ~= false
		then
			table.insert(fails, "IsOpen " .. crateId)
		end
	end
	-- The same seeded opens, the pre-Slice-12 pick and today's.
	local function sequence(pick: (any, string, any) -> string?): { string }
		local rng = Random.new(PARITY_SEED)
		local pity: { [string]: number } = { Wood = 0, Gem = 0 }
		local out: { string } = {}
		for i = 1, PARITY_OPENS do
			local crateId = CHESTS[(i - 1) % #CHESTS + 1]
			local crate = V620_CRATES[crateId]
			local rarity = crateService.RollRarity(crate, pity[crateId], rng)
			out[i] = tostring(pick(crate, rarity, rng))
			pity[crateId] = crateService.NewPity(crate, pity[crateId], rarity)
			if i % YIELD_EVERY == 0 then
				task.wait()
			end
		end
		return out
	end
	local before = sequence(function(crate: any, rarity: string, rng: any): string?
		local pool = v620Pool(crate.Id, rarity)
		if #pool == 0 then
			return nil
		end
		return pool[rng:NextInteger(1, #pool)]
	end)
	local after = sequence(function(crate: any, rarity: string, rng: any): string?
		return crateService.PickItem(crate, rarity, rng, fx)
	end)
	local differ = 0
	for i = 1, PARITY_OPENS do
		if before[i] ~= after[i] then
			differ += 1
		end
	end
	if differ > 0 then
		table.insert(fails, string.format("%d of %d seeded opens differ", differ, PARITY_OPENS))
	end
	for _, pageId in V620_PAGE_ORDER do
		local entries = LootRules.IndexEntries(pageId, fx)
		if #entries ~= LIVE_ENTRIES[pageId] or not sameOrder(entries, v620Entries(pageId)) then
			table.insert(fails, string.format("IndexEntries %s %d", pageId, #entries))
		end
	end
	return fails
end

-- 12. LiveParity: over the v620 rows every LootRules answer is the pre-Slice-12 code's.
local function liveParityMark(): Mark
	local controlFails = parityFaults(v620Fixture(true))
	local fails = parityFaults(v620Fixture(false))
	return mark(
		#fails == 0,
		#controlFails > 0,
		"v620 %d rows: Pool, PerItem, Table, %d seeded opens, Blocked, IsOpen and IndexEntries equal%s | control (%s Wood-only) %d differ",
		#V620.List,
		PARITY_OPENS,
		if #fails > 0 then "; NOT: " .. failList(fails) else "",
		DRIFT_ID,
		#controlFails
	)
end

local MARKS: { [string]: () -> Mark } = {
	Pools = poolsMark,
	Odds = oddsMark,
	Rolls = rollsMark,
	Pity = pityMark,
	Season = seasonMark,
	Policy = policyMark,
	Workshop = workshopMark,
	Index = indexMark,
	Reveal = function(): Mark
		return clientMark("C135Reveal")
	end,
	Sheet = function(): Mark
		return clientMark("C135Sheet")
	end,
	Sources = sourcesMark,
	LiveParity = liveParityMark,
}

local function safe(name: string, fn: () -> Mark): Mark
	local ok, result = pcall(fn)
	if ok then
		return result
	end
	return { pass = false, controlFailed = false, evidence = name .. " error: " .. tostring(result) }
end

-- Every break a mark sets, back to off. A mark that stopped part way leaves none behind.
local function resetOverrides()
	local d = live()
	for _, name in { "IgnorePity", "NoWindow", "IgnorePolicyField" } do
		pcall(d.CrateService._SetBreak, name, false)
	end
	pcall(d.StoreService._SetBreak, "WorkshopForAll", false)
	pcall(d.IndexService._SetBreak, "AllowEmpty", false)
	pcall(LootRules._SetBreak, "NoNormalize", false)
end

-- Marks passed, controls that failed, and every mark.
local function tally(): (number, number, { [string]: Mark })
	local all: { [string]: Mark } = {}
	local passed, controls = 0, 0
	for _, name in MARK_NAMES do
		local m = safe(name, MARKS[name])
		resetOverrides()
		all[name] = m
		if m.controlFailed then
			controls += 1
		end
		if m.pass and m.controlFailed then
			passed += 1
		end
	end
	pcall(restorePolicy)
	script.Parent:SetAttribute(MARK_ATTRIBUTE, passed)
	return passed, controls, all
end

local function c135(): Check
	local n, controls, all = tally()
	local parts: { string } = {}
	for _, name in MARK_NAMES do
		local m = all[name]
		table.insert(
			parts,
			name .. "=" .. (if m.pass and m.controlFailed then "pass" else "FAIL " .. m.evidence)
		)
	end
	return {
		pass = n == #MARK_NAMES,
		evidence = string.format(
			"LootMarks %d of %d; controls=%d/%d failed as expected; ",
			n,
			#MARK_NAMES,
			controls,
			#MARK_NAMES
		) .. table.concat(parts, " | "),
	}
end

-- ─── Commands ──────────────────────────────────────────────────────────────

handlers.t135Begin = function(): { [string]: any }
	local p = player()
	if not p then
		return { ok = false, error = "no player" }
	end
	if session then
		return { ok = false, error = "a C135 session is open: run t135End first" }
	end
	if p:GetAttribute("Mode") ~= nil then
		return { ok = false, error = "t135Begin runs from the hub" }
	end
	local profile = profileOf(p)
	if not profile then
		return { ok = false, error = "no profile" }
	end
	local snapshot = api.metaGrant({ snapshot = true })
	if snapshot.ok ~= true then
		return { ok = false, error = "snapshot: " .. tostring(snapshot.error) }
	end
	session = { kept = keptOf(profile), results = {} }
	for _, id in PROBES do
		evidence[id] = nil
	end
	script.Parent:SetAttribute(MARK_ATTRIBUTE, 0)
	local granted = grant(p, {
		{ Op = "Add", Path = "HubGold", Amount = GRANT_GOLD },
		{ Op = "Add", Path = "Gems", Amount = GRANT_GEMS },
		-- Mark 8's "Rewards claimed" leg (LootProbe C135Index): both Head tiers claimed while the 15-entry page is
		-- short of found. t135End puts IndexClaimed back with the rest of the profile.
		{ Op = "Max", Path = "IndexClaimed.Head", Value = 2 },
	})
	markBaseline()
	return {
		ok = granted,
		error = if granted then nil else "the grant was refused: run t135End to restore",
		pools = { Wood = #LootRules.Table("Wood"), Gem = #LootRules.Table("Gem") },
		snapshot = snapshot,
	}
end

handlers.t135Policy = function(args: { [string]: any }): { [string]: any }
	local p = player()
	if not p then
		return { ok = false, error = "no player" }
	end
	local allowed = args.allowed
	if allowed == nil then
		policyTouched = false
		live().PolicyGate.Load(p)
	elseif allowed == true or allowed == false or allowed == "pending" then
		setPolicy(p, allowed)
	else
		return { ok = false, error = 'allowed is true, false, "pending" or absent' }
	end
	markBaseline()
	return {
		ok = true,
		PaidRandomAllowed = p:GetAttribute("PaidRandomAllowed"),
		known = live().PolicyGate.IsKnown(p),
	}
end

handlers.t135Owned = function(args: { [string]: any }): { [string]: any }
	local p = player()
	if not p then
		return { ok = false, error = "no player" }
	end
	if type(args.ids) ~= "table" then
		return { ok = false, error = "needs ids" }
	end
	local ops: { any } = {}
	local unknown: { string } = {}
	for _, id in args.ids do
		if type(id) == "string" and COS.Rows[id] then
			table.insert(ops, { Op = "Own", Set = "Cosmetics", Id = id })
		else
			table.insert(unknown, tostring(id))
		end
	end
	local ok = #ops > 0 and grant(p, ops)
	markBaseline()
	return { ok = ok and #unknown == 0, owned = #ops, unknown = unknown }
end

handlers.t135End = function(): { [string]: any }
	local p = player()
	local open = session
	resetOverrides()
	if p then
		policyTouched = false
		live().PolicyGate.Load(p)
	end
	local restore = api.metaGrant({ restore = true })
	local profile = if p then profileOf(p) else nil
	local differences: { string } = {}
	if open and profile then
		differences = keptFaults(open.kept, profile)
	elseif open then
		differences = { "no profile" }
	end
	local restored = restore.ok == true and open ~= nil and #differences == 0
	if restored then
		session = nil
	end
	local recovered = open == nil and restore.ok == true
	markBaseline()
	return {
		ok = restored or recovered,
		restored = restored,
		recovered = recovered,
		restore = if restore.ok == true then "ok" else tostring(restore.error),
		differences = differences,
	}
end

-- ─── Entry ─────────────────────────────────────────────────────────────────

function LootHarness.Init(tools: { Evidence: { [string]: any }, Mark: () -> () })
	assert(
		Config.IsStudio and ServerStorage:FindFirstChild("VoxelTest"),
		"LootHarness runs in Studio only"
	)
	evidence = tools.Evidence
	markBaseline = tools.Mark
	if not Theme.KitArt.Enabled then
		return -- C135 reads Slice 12's rows, which exist only with kit art on
	end
	if not connected then
		connected = true
		-- The real Meta_Result answers of a session (the walkthrough's clicks), for marks 7 and 8.
		live().MatchEvents.Connect("MetaResult", function(e: any)
			local open = session
			if open and e.player == player() and #open.results < RESULT_LOG_MAX then
				table.insert(open.results, { kind = tostring(e.kind), data = e.data or {} })
			end
		end)
	end
	local checks: { [string]: (any) -> Check } = {
		[CHECK_ID] = function(): Check
			local ok, r = pcall(c135)
			markBaseline()
			if not ok then
				return { pass = false, evidence = "check error: " .. tostring(r) }
			end
			return r
		end,
	}
	local BotHarness = require(script.Parent:WaitForChild("BotHarness")) :: any
	api = BotHarness.Extend({ checkIds = { CHECK_ID }, checks = checks, handlers = handlers })
end

return LootHarness
