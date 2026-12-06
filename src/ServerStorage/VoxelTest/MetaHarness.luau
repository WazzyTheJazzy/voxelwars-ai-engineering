--!strict
--[[
	MetaHarness (Studio only)
	=========================
	Adds the hub, meta and fidelity checks C20-C51 and C53 and the commands metaPing, metaGrant,
	metaPolicy, hubBots, clientEvidence and c114Looks to BotHarness (BotHarness.Extend), so the same
	HarnessCall and the same ChecksPassed / ChecksFailed attributes cover the
	bots walkthrough and the hub walkthrough (architecture-hub, PLAY-TEST
	WALKTHROUGH steps 18-37).

	Baselines: metaGrant and every meta check end by taking a baseline (a
	copy of the profile plus the event-log positions). The next check compares
	against it, so the walkthrough's client remote calls between two checks
	are what that check measures.

	With Theme.Polish.Enabled it also has C58-C62, the polish round's: one swing, stance and the edge guard,
	the layered compose, the keeper's arm and the first-person hand. With it off they do not exist.
	GearHarness (class gear) is loaded either way: C125 with the switch on, c114Gear with it on or off.
	KitHarness (C150, the Class Kits) is loaded either way too; a failure there only warns.
	KitArtHarness (C130, the kit art) is loaded either way as well: C130 with Theme.KitArt on, c114Kit always; a
	failure there only warns.
	WardrobeHarness (C133, the dressing room) is loaded either way too: C133 with Theme.Wardrobe on, c114Wardrobe always;
	a failure there only warns.
	WearHarness (C152, Slice 10's final wear; its marks in WearHarnessMarks) is loaded either way too: C152 with
	Theme.KitArt on, nothing with it off; a failure there only warns.
	FeelHarness (C153, R2-S10-FEEL's wardrobe feel) is loaded either way too: C153 with Theme.Wardrobe and Theme.KitArt
	on, nothing with either off; a failure there only warns.
	FxHarness (C134, Slice 11's effects) is loaded either way too: C134 with Theme.KitArt on, nothing with it off; a
	failure there only warns.
	LootHarness (C135, Slice 12's loot: pools, odds, pity, seasons, policy, Workshop, Index, reveal, sheet, sources
	and live parity) is loaded either way too: C135 with Theme.KitArt on, nothing with it off; a failure there only
	warns. C40's Index total counts IndexService.Entries("All"): 81 with Theme.KitArt on (Slice 12), 44 with it off.
	GameplayHarness (C170, Release 3 Wave 1's fight and fall) is loaded either way too: C170, t170Mark and tKnockSweep
	with Config.Gameplay.Enabled on, nothing with it off; a failure there only warns.
	LoopHarness (C171, Release 3 Waves 2 and 3's Bed Wars loop and TNT) is loaded either way too: C171, t171Mark and
	t171PlayAgain with Config.Loop.Enabled or Config.Explosives.Enabled on, nothing with both off; a failure there only
	warns.
	LoadHarness (C172, C174, C175 and C176: Release 4 Wave A's queue and the 50-participant load reading, A2b's waiting
	from Training and A4's close while an arena builds) is loaded either way too: tLoad, t172Mark, t175Mark, t176Mark,
	C172, C174, C175 and C176 with Config.Scale on or off (a C172, C175 or C176 mark answers "switch off" while its
	switch is off); a failure there only warns.
	MapHarness (C173 and C177: Release 4 Wave B's maps fitted to the movement and Wave C's merged ground) is loaded
	either way too: t173Mark, t177Mark, C173 and C177; a failure there only warns.

	C154 (K3b, save format v4: reports/v1/roblox-architect-k3b-addendum.md, Gates and checks) reads StatsService's
	pure _Test transforms on deep copies of fixtures built at run time, never a DataStore: Step, Fresh, Paths, Keep
	and Back, each after its control; SchemaMarks on ServerStorage.VoxelTest counts the marks passed. It is in
	CHECK_IDS only while StatsService.SCHEMA_VERSION is 4 or more. The command c154Old is the one-time reading on the
	v3 build with Theme.KitArt off (step K3b-0's live-parity boot): what a Release 1 server's Migrate makes of a v4
	record. It writes C154Old (boolean) there and refuses on any other build.

	C50, C51 and C53 judge client state, and no remote reaches this module, so the walkthrough carries
	it across: Controllers.CutsceneProbe.Run:Invoke(id) in a Client chunk, then clientEvidence { id, json }
	and check { id } in a Server chunk. With no evidence the check fails and says so.
]]

local CollectionService = game:GetService("CollectionService")
local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local LogService = game:GetService("LogService")
local MaterialService = game:GetService("MaterialService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Blocks = require(Shared:WaitForChild("Blocks"))
local AnimationData = require(Shared:WaitForChild("AnimationData"))
local CharacterRig = require(Shared:WaitForChild("CharacterRig"))
local Grid = require(Shared:WaitForChild("Grid"))
local IconRects = require(Shared:WaitForChild("IconRects"))
local Items = require(Shared:WaitForChild("Items"))
local Net = require(Shared:WaitForChild("Net"))
local Theme = require(Shared:WaitForChild("Theme"))

local Server = ServerScriptService:WaitForChild("Server")
local Services = Server:WaitForChild("Services")
local Participant = require(Server:WaitForChild("Participant"))
local RateLimiter = require(Server:WaitForChild("RateLimiter"))
local StatsService = require(Services:WaitForChild("StatsService"))
local RewardService = require(Services:WaitForChild("RewardService"))
local CrateService = require(Services:WaitForChild("CrateService"))
local IndexService = require(Services:WaitForChild("IndexService"))
local PolicyGate = require(Services:WaitForChild("PolicyGate"))
local ReceiptService = require(Services:WaitForChild("ReceiptService"))
local PassService = require(Services:WaitForChild("PassService"))
local StoreService = require(Services:WaitForChild("StoreService"))
local LeaderboardService = require(Services:WaitForChild("LeaderboardService"))
local BotService = require(Services:WaitForChild("BotService"))
local MatchService = require(Services:WaitForChild("MatchService"))
local MatchEvents = require(Services:WaitForChild("MatchEvents"))
local InventoryService = require(Services:WaitForChild("InventoryService"))
local CosmeticService = require(Services:WaitForChild("CosmeticService"))
local CombatService = require(Services:WaitForChild("CombatService"))
local VoxelService = require(Services:WaitForChild("VoxelService"))
local AnimationCues = require(Services:WaitForChild("AnimationCues"))
local LoadoutService = require(Services:WaitForChild("LoadoutService"))
local StanceService: any = if Theme.Polish.Enabled
	then require(Services:WaitForChild("StanceService"))
	else nil
local BotHarness = require(script.Parent:WaitForChild("BotHarness"))
local MapPrint = require(script.Parent:WaitForChild("MapPrint"))

local META = Config.Meta
local RIG = Config.Character.Rig
local LOCKER_GAP = 0.3 -- past the Locker_Equip remote gap
local ATTACK_GAP = 0.15 -- past the server attack rate limit
local INVULNERABLE_WAIT = 0.6 -- past HitInvulnerability
local CUE_DEDUPE_WAIT = 0.05 -- inside CueMinGap
local BREAK_SLACK = 0.1
local DEATH_WAIT = 0.2
local VOID_MARGIN = 5
local LETHAL_DAMAGE = 100000
local QUATERNION_TOLERANCE = 0.001
local VALUE_TOLERANCE = 0.001
local OCCUPANCY_SCALE = 0.96 -- VoxelService: a placement box is this much of a cell
local HITBOX_ONLY_GAP = 0.7 -- root to cell edge: past the body and root (0.5), inside the Hitbox
-- The All page's entries (Aiden's Slice 12 picks, O1 and S0): 8 classes and 73 chest rows with Theme.KitArt on, else
-- 8 and today's 36. It changes only with those picks.
local INDEX_ALL_TOTAL = if Theme.KitArt.Enabled then 81 else 44
local SNAPSHOT_KEY_PREFIX = "harness_snapshot_"
-- C154 and c154Old (K3b): save format v4 (Aiden's ask 53) and Release 1's v3. Test values, not tunables.
local C154_V4 = 4
local C154_V3 = 3
local CHECK_IDS = {
	"C20",
	"C21",
	"C22",
	"C23",
	"C24",
	"C25",
	"C26",
	"C27",
	"C28",
	"C29",
	"C30",
	"C31",
	"C32",
	"C33",
	"C34",
	"C35",
	"C36",
	"C37",
	"C38",
	"C39",
	"C40",
	"C41",
	"C42",
	"C43",
	"C44",
	"C45",
	"C46",
	"C47",
	"C48",
	"C49",
	"C50",
	"C51",
	"C52",
	"C53",
	"C54",
	"C55",
	"C56",
	"C57",
}
if Theme.Polish.Enabled then
	for _, id in { "C58", "C59", "C60", "C61", "C62" } do
		table.insert(CHECK_IDS, id)
	end
end
-- C154 only on a v4 build (K3b), so a run of every check on the v3 build does not list it as failing.
if StatsService.SCHEMA_VERSION >= C154_V4 then
	table.insert(CHECK_IDS, "C154")
end
local ZONES = {
	"HubIsland",
	"SpawnPad",
	"Plaza",
	"ArenaPortal",
	"Spine",
	"LeaderboardRow",
	"ClassesHall",
	"Garden",
	"IndexLibrary",
	"ShopStall",
	"UpgradesStall",
	"LockerBooth",
	"CrateStage",
	"TrainingYard",
	"Walkways",
	"Decor",
	"HubWaypoints",
}
local TAG_COUNTS: { [string]: number } = {
	HubStation = 15,
	ClassPedestal = 8,
	LeaderboardBoard = 3,
	LeaderboardStatueSlot = 3,
	CrateDisplay = 2,
	HubNpcSpot = 3,
	TrainingDummy = 4,
	HubWaypoint = 12,
}
local META_REMOTES: { [string]: boolean } = {
	Class_Unlock = true,
	Class_Equip = true,
	Upgrade_Buy = true,
	Locker_Equip = true,
	Crate_Open = true,
	Store_Buy = true,
	Index_Claim = true,
	Index_MarkSeen = true,
}
local SPAWN_POINT = Vector3.new(0, 201.6, 56)
local STATIC_PART_BUDGET = 2660 * 1.05
-- The town (architecture-town.md section 7), only while Workspace.Map's TownLayout is true; else the values above.
local TOWN_ATTRIBUTE = "TownLayout" -- on Workspace.Map, HubDress its one writer
local TOWN_SPAWN_POINT = Vector3.new(0, 207.6, 76) -- the terrace
local TOWN_WAYPOINTS = 61 -- 12 moved and 49 cloned by HubDress
local TOWN_STATIC_PART_BUDGET = 3500 -- a reviewed change from 2,793; the greybox expects about 971
-- C43 (d): beside the Plaza's lamps, a light under a part named Layout.ShadowLights.Prefix in a building zone may cast
-- shadows, at most Layout.ShadowLights.PerBuilding per building. With no Layout (Polish off) the town branch never runs.
local TOWN_WORLD = META.Hub.World :: { [string]: any }?
local TOWN_SHADOW_ROW: { [string]: any } = if TOWN_WORLD and TOWN_WORLD.Layout
	then TOWN_WORLD.Layout.ShadowLights
	else {}
local TOWN_SHADOW_PREFIX: string = TOWN_SHADOW_ROW.Prefix or ""
local TOWN_SHADOWS_PER_BUILDING: number = TOWN_SHADOW_ROW.PerBuilding or 0
local TOWN_BUILDING_ZONES =
	{ "IndexLibrary", "ClassesHall", "LockerBooth", "ShopStall", "UpgradesStall", "CrateStage" }
local ROLLS_PER_CRATE = 20000
local ODDS_TOLERANCE_PP = 1.0
local HUB_BOT_MIN_MOVE = 4
local HUB_WAYPOINT_HOLDER = "HubWaypoints" -- hubBots { at }: the waypoints a bot may be stood on
local HUB_BOT_LIFT = 3 -- studs over a waypoint a stood bot starts, to land on the floor
local C114_LOOKS_TAG = "CrateDisplay" -- C114: the kept display chests, which the town's Hides row hides

type CheckResult = { pass: boolean, evidence: string }
type Entry = { [string]: any }

local MetaHarness = {}

local opsLog: { Entry } = {}
local resultLog: { Entry } = {}
local rewardLog: { Entry } = {}
local matchSnapshots: { [number]: Entry } = {}
local baseline: Entry = { profile = {}, ops = 0, results = 0, rewards = 0, logs = 0 }
local handlers: { [string]: (args: { [string]: any }) -> { [string]: any } } = {}
local initialized = false

local function assertStudio()
	assert(RunService:IsStudio(), "MetaHarness runs in Studio only")
end

local function deepCopy(value: any): any
	if type(value) ~= "table" then
		return value
	end
	local out = {}
	for k, v in value do
		out[k] = deepCopy(v)
	end
	return out
end

local function player(): Player?
	return Players:GetPlayers()[1]
end

local function profileOf(p: Player?): any
	return if p then StatsService.Read(p) else nil
end

local function mark()
	local p = player()
	baseline = {
		profile = deepCopy(profileOf(p) or {}),
		ops = #opsLog,
		results = #resultLog,
		rewards = #rewardLog,
		logs = #LogService:GetLogHistory(),
	}
end

local function since(list: { Entry }, index: number): { Entry }
	local out = {}
	for i = index + 1, #list do
		table.insert(out, list[i])
	end
	return out
end

local function delta(field: string): number
	local now = profileOf(player())
	return (if now then now[field] or 0 else 0) - (baseline.profile[field] or 0)
end

local function result(pass: boolean, fmt: string, ...: any): CheckResult
	return { pass = pass, evidence = string.format(fmt, ...) }
end

local function rank(rarity: string): number
	return META.Rarities[rarity].Rank
end

local function logLinesContaining(needle: string, fromIndex: number?): number
	local n = 0
	local history = LogService:GetLogHistory()
	for i = (fromIndex or 0) + 1, #history do
		if string.find(history[i].message, needle, 1, true) then
			n += 1
		end
	end
	return n
end

-- ─── Commands ──────────────────────────────────────────────────────────────

handlers.metaPing = function()
	local p = player()
	local session = if p then StatsService._Test.Session(p) else nil
	return {
		ok = p ~= nil and session ~= nil,
		profileLoaded = p ~= nil and StatsService.IsLoaded(p),
		persistent = session ~= nil and session.Persistent,
		schema = StatsService.SCHEMA_VERSION,
	}
end

-- metaGrant { snapshot = true } keeps the whole profile, in memory and under its own key in the
-- Studio store, so a crashed run can still restore it. It refuses while one is kept, because a
-- second snapshot would save the run's state over the real one; { overwrite = true } allows that.
-- metaGrant { restore = true } writes it over the Studio store and the session, then forgets it.
-- Leaderboard stores are not put back.
local snapshots: { [number]: Entry } = {}

local function studioStore(p: Player): DataStore?
	local session = StatsService._Test.Session(p)
	if session and session.Persistent then
		return DataStoreService:GetDataStore(Config.StudioDataStoreName)
	end
	return nil
end

local function keptSnapshot(p: Player, store: DataStore?): Entry?
	local kept = snapshots[p.UserId]
	if not kept and store then
		local ok, stored = pcall(store.GetAsync, store, SNAPSHOT_KEY_PREFIX .. p.UserId)
		kept = if ok and type(stored) == "table" then stored else nil
	end
	return kept
end

local function walletOf(p: Player, ok: boolean): { [string]: any }
	local now = profileOf(p)
	return {
		ok = ok,
		HubGold = now.HubGold,
		Gems = now.Gems,
		Xp = now.Xp,
		AccountLevel = p:GetAttribute("AccountLevel"),
	}
end

local function takeSnapshot(p: Player, overwrite: boolean): { [string]: any }
	if not StatsService.IsLoaded(p) then
		return { ok = false, error = "profile not loaded" }
	end
	local store = studioStore(p)
	if not overwrite and keptSnapshot(p, store) then
		return { ok = false, error = "a snapshot is already kept: restore it, or pass overwrite" }
	end
	local copy = deepCopy(profileOf(p))
	local saved = true
	if store then
		saved = pcall(store.SetAsync, store, SNAPSHOT_KEY_PREFIX .. p.UserId, copy)
	end
	snapshots[p.UserId] = copy
	return walletOf(p, saved)
end

local function restoreSnapshot(p: Player): { [string]: any }
	if p:GetAttribute("Mode") ~= nil then
		return { ok = false, error = "restore in the hub: a match still pays out" }
	end
	local store = studioStore(p)
	local kept = keptSnapshot(p, store)
	if not kept then
		return { ok = false, error = "no snapshot" }
	end
	-- Saves what is queued, so nothing lands after the write below; Reset drops any later op.
	StatsService._Test.SaveNow(p)
	if store then
		local written = pcall(store.UpdateAsync, store, "p_" .. p.UserId, function(old: any)
			local record = deepCopy(kept)
			record.Lock = if type(old) == "table" then old.Lock else nil
			return record
		end)
		if not written then
			return { ok = false, error = "the Studio store did not take it: nothing changed" }
		end
	end
	StatsService._Test.Reset(p)
	local live = profileOf(p)
	table.clear(live)
	for key, value in deepCopy(kept) do
		live[key] = value
	end
	StatsService.Touch(p, "harness")
	if p.Character then
		CosmeticService.Dress(p, p.Character, nil)
	end
	snapshots[p.UserId] = nil
	local forgotten = true
	if store then
		forgotten = pcall(store.RemoveAsync, store, SNAPSHOT_KEY_PREFIX .. p.UserId)
	end
	mark()
	local out = walletOf(p, true)
	out.forgotten = forgotten
	return out
end

handlers.metaGrant = function(args)
	local p = player()
	if not p then
		return { ok = false, error = "no player" }
	end
	if args.snapshot == true then
		return takeSnapshot(p, args.overwrite == true)
	end
	if args.restore == true then
		return restoreSnapshot(p)
	end
	if args.reset == true then
		StatsService._Test.Reset(p)
	end
	local ops: { StatsService.Op } = {}
	-- Reset is memory only, so worn test picks would come back from the store on the next join.
	-- clearEquipped empties every cosmetic slot in the store too (the class and owned items stay);
	-- without reset, the wallet and the rest of the session's profile are left alone.
	local clearEquipped = args.reset == true or args.clearEquipped == true
	if clearEquipped then
		for _, slot in META.Slots do
			table.insert(ops, { Op = "Set", Path = "Equipped." .. slot, Value = "" })
		end
	end
	local gold = tonumber(args.gold)
	local gems = tonumber(args.gems)
	if gold and gold ~= 0 then
		table.insert(ops, { Op = "Add", Path = "HubGold", Amount = gold })
	end
	if gems and gems ~= 0 then
		table.insert(ops, { Op = "Add", Path = "Gems", Amount = gems })
	end
	if type(args.cosmetics) == "table" then
		for _, id in args.cosmetics do
			local row = if type(id) == "string" then META.Cosmetics.Rows[id] else nil
			if row and not row.ProductOnly then
				table.insert(ops, { Op = "Own", Set = "Cosmetics", Id = id })
			end
		end
	end
	-- wear: { Slot = Id } equips with no ownership check, so a product-only row can be dressed and seen.
	if type(args.wear) == "table" then
		for slot, id in args.wear do
			table.insert(
				ops,
				{ Op = "Set", Path = "Equipped." .. tostring(slot), Value = tostring(id) }
			)
		end
	end
	local ok = #ops == 0 or StatsService._Test.Grant(p, ops)
	if type(args.wear) == "table" and p.Character then
		CosmeticService.Dress(p, p.Character, nil)
	end
	local saved: boolean? = nil
	if clearEquipped then
		if p.Character and p:GetAttribute("Mode") == nil then
			CosmeticService.Dress(p, p.Character, nil)
		end
		saved = StatsService._Test.SaveNow(p)
	end
	mark()
	local profile = profileOf(p)
	return {
		ok = ok,
		HubGold = p:GetAttribute("HubGold"),
		Gems = p:GetAttribute("Gems"),
		AccountLevel = p:GetAttribute("AccountLevel"),
		saved = saved,
		equipped = if clearEquipped and profile then profile.Equipped else nil,
	}
end

handlers.metaPolicy = function(args)
	local p = player()
	if not p then
		return { ok = false, error = "no player" }
	end
	PolicyGate._TestOverride(p, args.paidRandom == true)
	return { ok = true, PaidRandomAllowed = p:GetAttribute("PaidRandomAllowed") }
end

-- C114, the switch off (architecture-vault.md section 7): how the kept display chests look in this session, read by
-- the same MapPrint.Looks an Edit chunk runs on the saved place. With Polish off nothing hides them: the two are equal.
handlers.c114Looks = function()
	local map = workspace:FindFirstChild("Map")
	if not map then
		return { ok = false, error = "no Workspace.Map" }
	end
	local looks = MapPrint.Looks(map, C114_LOOKS_TAG)
	return {
		ok = true,
		polish = Theme.Polish.Enabled,
		parts = looks.parts,
		lights = looks.lights,
		hash = looks.hash,
		lines = looks.lines,
	}
end

-- Studio-only save-race probe (review #25/#26): two concurrent saves of one
-- +amount op against a stand-in store must add it exactly once.
handlers.metaSaveRace = function(args)
	local p = player()
	if not p then
		return { ok = false, error = "no player" }
	end
	local amount = tonumber(args.amount) or 100
	local r = StatsService._Test.SaveRace(p, amount)
	r.amount = amount
	r.exactlyOnce = r.after ~= nil and r.after - r.before == amount
	mark()
	return r
end

-- at (optional): waypoint names under Workspace.Map.HubWaypoints, one per hub bot in turn; each bot then stands on its
-- own, as though it had spawned there, and its brain chooses from where it stands.
handlers.hubBots = function(args)
	local count = tonumber(args.count or args.n)
	BotService.SetHubBotsOverride(if count then math.clamp(math.floor(count), 0, 3) else nil)
	local placed: { string } = {}
	local map = workspace:FindFirstChild("Map")
	local holder = if map then map:FindFirstChild(HUB_WAYPOINT_HOLDER) else nil
	if type(args.at) == "table" and holder then
		for index, bot in BotService.HubBots() do
			local name = args.at[index]
			local point = if type(name) == "string" then holder:FindFirstChild(name) else nil
			local character = (bot :: any).Character
			if point and point:IsA("BasePart") and character and character:IsA("Model") then
				character:PivotTo(CFrame.new(point.Position + Vector3.new(0, HUB_BOT_LIFT, 0)))
				character:SetAttribute("HubSpawnPos", point.Position)
				table.insert(placed, name)
			end
		end
	end
	return { ok = true, hubBots = #BotService.HubBots(), placed = placed }
end

-- ─── Checks ────────────────────────────────────────────────────────────────

local CHECKS: { [string]: (any) -> CheckResult } = {}

CHECKS.C20 = function()
	local p = player()
	if not p then
		return result(false, "no player")
	end
	local ls = p:FindFirstChild("leaderstats")
	local hasStats = ls ~= nil
		and ls:FindFirstChild("Wins") ~= nil
		and ls:FindFirstChild("Kills") ~= nil
	local a = p:GetAttributes()
	local pass = a.ProfileLoaded == true
		and a.EquippedClass == "Brawler"
		and a.HubGold == 0
		and a.Gems == 0
		and a.AccountLevel == 1
		and a.GoalText == META.Goals.FirstMatch
		and hasStats
		and a.Gold == nil
	return result(
		pass,
		"loaded=%s class=%s gold=%s gems=%s lv=%s goal=%q leaderstats=%s matchGoldAttr=%s",
		tostring(a.ProfileLoaded),
		tostring(a.EquippedClass),
		tostring(a.HubGold),
		tostring(a.Gems),
		tostring(a.AccountLevel),
		tostring(a.GoalText),
		tostring(hasStats),
		tostring(a.Gold)
	)
end

CHECKS.C21 = function()
	local M = StatsService._Test.Migrate
	local fails = {}
	local function shape(r: any, wins: number, kills: number): boolean
		return r.Wins == wins
			and r.Kills == kills
			and r.HubGold == 0
			and r.Gems == 0
			and r.Owned.Classes.Brawler == true
			and r.Equipped.Class == "Brawler"
			and r.WinBonus.Banked == 1
			and type(r.Season) == "table"
			and type(r.Season.Id) == "number"
			and r.SchemaVersion == StatsService.SCHEMA_VERSION
	end
	if not shape(M({ SchemaVersion = 1, Wins = 7, Kills = 42 }), 7, 42) then
		table.insert(fails, "v1")
	end
	if not shape(M({ Wins = 1, Kills = 2 }), 1, 2) then
		table.insert(fails, "v0")
	end
	local junk = M({ SchemaVersion = 1, Wins = "x", HubGold = -5 })
	if junk.Wins ~= 0 or junk.HubGold ~= 0 then
		table.insert(fails, "junk")
	end
	local cape = M({ SchemaVersion = 2, Equipped = { Class = "Brawler", Cape = "Cape_Nope" } })
	if cape.Equipped.Cape ~= "" then
		table.insert(fails, "cape")
	end
	-- An owned id without a Config row survives migrate and merge, but is never equipped.
	local retired = M({
		SchemaVersion = 2,
		Owned = { Classes = { Brawler = true }, Cosmetics = { Retired_Hat = true } },
		Equipped = { Class = "Brawler", Head = "Retired_Hat" },
	})
	local merged = StatsService._Test.Merge(retired, { { Op = "Add", Path = "Gems", Amount = 1 } })
	if
		not retired.Owned.Cosmetics.Retired_Hat
		or not merged.Owned.Cosmetics.Retired_Hat
		or merged.Equipped.Head ~= ""
	then
		table.insert(fails, "retired")
	end
	return result(#fails == 0, "migrate cases failed=[%s] of 5", table.concat(fails, ","))
end

local function input(over: { [string]: any }): RewardService.Input
	local i: { [string]: any } = {
		modeId = "Duels",
		practice = false,
		quit = false,
		winner = false,
		counted = false,
		realKills = 0,
		realFinalKills = 0,
		botKills = 0,
		matchSeconds = 60,
		botGoldToday = 0,
		banked = 0,
		goldRushLevel = 0,
		goldPassMult = 1,
		xpPassMult = 1,
	}
	for k, v in over do
		i[k] = v
	end
	return i :: any
end

CHECKS.C22 = function()
	local cases = {
		{ input({ practice = true, winner = true, botKills = 1, banked = 1 }), 201, 54 },
		{ input({ practice = true, winner = true, botKills = 1, banked = 0 }), 51, 54 },
		{ input({ practice = true, winner = true, botKills = 1, botGoldToday = 580 }), 20, 54 },
		{ input({ practice = true, winner = true, botKills = 1, quit = true }), 0, 0 },
		{
			input({
				modeId = "SkyWars",
				winner = true,
				counted = true,
				realKills = 2,
				realFinalKills = 1,
				botKills = 1,
			}),
			196,
			203,
		},
		{ input({ modeId = "BedWars", banked = 1 }), 37, 45 },
		{ input({ practice = true, winner = true, botKills = 1, matchSeconds = 10 }), 0, 0 },
		{ input({ modeId = "TNTRun", practice = true }), 25, 30 },
		{ input({ practice = true, winner = true, botKills = 1, goldRushLevel = 2 }), 56, 54 },
	}
	local fails = {}
	for i, case in cases do
		local r = RewardService.Compute(case[1])
		if r.gold ~= case[2] or r.xp ~= case[3] then
			table.insert(
				fails,
				string.format("#%d got %d/%d want %d/%d", i, r.gold, r.xp, case[2], case[3])
			)
		end
	end
	return result(#fails == 0, "%d cases, failed: %s", #cases, table.concat(fails, "; "))
end

CHECKS.C23 = function()
	local p = player()
	local rewards = since(rewardLog, baseline.rewards)
	local last: Entry? = nil
	for _, e in rewards do
		if e.player == p and e.modeId == "Duels" then
			last = e
		end
	end
	if not p or not last then
		return result(false, "no Duels reward event since the baseline (%d rewards)", #rewards)
	end
	local e = last :: Entry
	local snap = matchSnapshots[e.matchId]
	if not snap then
		return result(false, "no start snapshot for match %s", tostring(e.matchId))
	end
	local i = table.clone(e.input)
	i.banked = snap.banked
	i.botGoldToday = snap.botGoldToday
	local expect = RewardService.Compute(i)
	local now = profileOf(p)
	local goldRise = now.HubGold - snap.HubGold - e.summary.levelGold
	local botGoldRise = now.Daily.BotGold - snap.botGoldToday
	local foreign = 0
	for _, op in since(opsLog, baseline.ops) do
		if typeof(op.player) ~= "Instance" or not op.player:IsA("Player") then
			foreign += 1
		end
	end
	local botProfiles = 0
	local _, store = BotService.Folders()
	for _, identity in if store then store:GetChildren() else {} do
		for _, attr in { "HubGold", "Gems", "AccountLevel" } do
			if identity:GetAttribute(attr) ~= nil then
				botProfiles += 1
			end
		end
	end
	local pass = e.result.gold == expect.gold
		and goldRise == e.result.gold
		and botGoldRise == e.result.botGold
		and now.WinBonus.Banked == math.max(0, snap.banked - (if expect.usedBonus then 1 else 0))
		and foreign == 0
		and botProfiles == 0
	return result(
		pass,
		"reward gold=%d computed=%d hubGoldRise=%d botGoldRise=%d/%d banked %d->%d foreignOps=%d botProfiles=%d",
		e.result.gold,
		expect.gold,
		goldRise,
		botGoldRise,
		e.result.botGold,
		snap.banked,
		now.WinBonus.Banked,
		foreign,
		botProfiles
	)
end

local function opsWithReason(reason: string): number
	local n = 0
	for _, e in since(opsLog, baseline.ops) do
		if e.reason == reason then
			n += 1
		end
	end
	return n
end

CHECKS.C24 = function()
	local now = profileOf(player())
	if not now then
		return result(false, "no profile")
	end
	local blocks, iron = now.Upgrades.StartBlocks or 0, now.Upgrades.StartIron or 0
	local n = opsWithReason("Upgrade_Buy")
	local d = delta("HubGold")
	return result(
		blocks == 1 and iron == 1 and d == -1100 and n == 2,
		"StartBlocks=%d StartIron=%d HubGold delta=%d upgradeOps=%d",
		blocks,
		iron,
		d,
		n
	)
end

local function errorsSince(code: string): number
	local n = 0
	for _, e in since(resultLog, baseline.results) do
		if e.kind == "Error" and e.data.code == code then
			n += 1
		end
	end
	return n
end

CHECKS.C25 = function()
	local p = player()
	local now = profileOf(p)
	if not p or not now then
		return result(false, "no player")
	end
	local wool = InventoryService.Count(p, "Wool")
	local sword = InventoryService.Count(p, "WoodSword")
	local iron = p:GetAttribute("Iron")
	local d = delta("HubGold")
	local pass = now.Owned.Classes.Builder == true
		and d == -1000
		and p:GetAttribute("EquippedClass") == "Builder"
		and not now.Owned.Classes.Forager
		and errorsSince("level") >= 1
		and wool == 24
		and sword == 1
		and iron == 4
	return result(
		pass,
		"Builder=%s HubGold delta=%d class=%s Forager=%s levelErrors=%d Wool=%d WoodSword=%d Iron=%s",
		tostring(now.Owned.Classes.Builder),
		d,
		tostring(p:GetAttribute("EquippedClass")),
		tostring(now.Owned.Classes.Forager),
		errorsSince("level"),
		wool,
		sword,
		tostring(iron)
	)
end

CHECKS.C26 = function()
	local p = player()
	local humanoid = if p then Participant.Humanoid(p) else nil
	if not p or not humanoid then
		return result(false, "no character")
	end
	local items = {}
	for _, slot in InventoryService.Snapshot(p) do
		if slot then
			table.insert(items, slot.Id .. "x" .. slot.Count)
		end
	end
	table.sort(items)
	local inv = table.concat(items, ",")
	local pass = inv == "GoldenApplex3,IronSwordx1"
		and humanoid.MaxHealth == 100
		and humanoid.WalkSpeed == 16
	return result(
		pass,
		"inventory=[%s] MaxHealth=%d WalkSpeed=%d stance=%s",
		inv,
		humanoid.MaxHealth,
		humanoid.WalkSpeed,
		tostring(p.Character and p.Character:GetAttribute(Config.Stance.Attribute))
	)
end

local function rollsSince(): { Entry }
	local out = {}
	for _, e in since(resultLog, baseline.results) do
		if e.kind == "Roll" then
			table.insert(out, e.data)
		end
	end
	return out
end

CHECKS.C27 = function()
	local p = player()
	local now = profileOf(p)
	if not p or not now then
		return result(false, "no player")
	end
	local rolls = rollsSince()
	local wood = META.Crates.Rows.Wood
	local refunds, pity, badRows, missing = 0, baseline.profile.Pity.Wood or 0, 0, 0
	for _, r in rolls do
		local row = META.Cosmetics.Rows[r.itemId]
		if
			r.crateId ~= "Wood"
			or not row
			or row.Rarity ~= r.rarity
			or not table.find(row.Crates, "Wood")
		then
			badRows += 1
		end
		refunds += r.refund
		pity = CrateService.NewPity(wood, pity, r.rarity)
		if not r.duplicate and not now.Owned.Cosmetics[r.itemId] then
			missing += 1
		end
	end
	local d = delta("HubGold")
	local pass = #rolls == 5
		and d == -5 * wood.Price + refunds
		and now.Pity.Wood == pity
		and badRows == 0
		and missing == 0
		and type(p:GetAttribute("Badge_Crates")) == "number"
	return result(
		pass,
		"rolls=%d HubGold delta=%d (refunds %d) pity=%d expect %d badRows=%d notOwned=%d Badge_Crates=%s",
		#rolls,
		d,
		refunds,
		now.Pity.Wood,
		pity,
		badRows,
		missing,
		tostring(p:GetAttribute("Badge_Crates"))
	)
end

CHECKS.C28 = function()
	local fails = {}
	for _, crateId in META.Crates.Order do
		local crate = META.Crates.Rows[crateId]
		local rng = Random.new(7)
		local counts: { [string]: number } = {}
		for _ = 1, ROLLS_PER_CRATE do
			local r = CrateService.RollRarity(crate, 0, rng, true)
			counts[r] = (counts[r] or 0) + 1
		end
		local total = 0
		for _, w in crate.Odds do
			total += w
		end
		for _, id in META.RarityOrder do
			local want = (crate.Odds[id] or 0) / total * 100
			local got = (counts[id] or 0) / ROLLS_PER_CRATE * 100
			if math.abs(got - want) > ODDS_TOLERANCE_PP then
				table.insert(fails, string.format("%s %s %.2f vs %.2f", crateId, id, got, want))
			end
		end
	end
	local stub = {
		NextNumber = function(_self: any, low: number, _high: number): number
			return low
		end,
		NextInteger = function(_self: any, low: number, _high: number): number
			return low
		end,
	}
	local wood, gem = META.Crates.Rows.Wood, META.Crates.Rows.Gem
	local woodPity = CrateService.RollRarity(wood, wood.PityAt - 1, stub)
	local gemPity = CrateService.RollRarity(gem, gem.PityAt - 1, stub)
	if
		rank(woodPity) < rank("Epic")
		or CrateService.NewPity(wood, wood.PityAt - 1, woodPity) ~= 0
	then
		table.insert(fails, "wood pity " .. woodPity)
	end
	if
		rank(gemPity) < rank("Legendary")
		or CrateService.NewPity(gem, gem.PityAt - 1, gemPity) ~= 0
	then
		table.insert(fails, "gem pity " .. gemPity)
	end
	return result(
		#fails == 0,
		"%d rolls per crate within %.1fpp; pity wood=%s gem=%s; failed: %s",
		ROLLS_PER_CRATE,
		ODDS_TOLERANCE_PP,
		woodPity,
		gemPity,
		table.concat(fails, "; ")
	)
end

CHECKS.C29 = function()
	local seq = {}
	local refund = 0
	for _, e in since(resultLog, baseline.results) do
		if e.kind == "Error" and e.data.crateId == "Gem" then
			table.insert(seq, "Error:" .. tostring(e.data.code))
		elseif e.kind == "Roll" and e.data.crateId == "Gem" then
			table.insert(seq, "Roll")
			refund += e.data.refund
		end
	end
	local d = delta("Gems")
	local order = table.concat(seq, ",")
	return result(
		order == "Error:policy,Roll" and d == -META.Crates.Rows.Gem.Price + refund,
		"sequence=[%s] Gems delta=%d (refund %d)",
		order,
		d,
		refund
	)
end

CHECKS.C30 = function()
	local p = player()
	local character = if p then p.Character else nil
	if not p or not character then
		return result(false, "no character")
	end
	local head = character:FindFirstChild("Head")
	local tag = head and head:FindFirstChild("NameTag")
	local title = tag and tag:FindFirstChild("TitleLabel")
	local titleText = if title and title:IsA("TextLabel") then title.Text else ""
	local cape = character:FindFirstChild("Cosmetic_Cape") ~= nil
	local n = opsWithReason("Locker_Equip")
	local pass = p:GetAttribute("Cos_Cape") == "Cape_Red"
		and p:GetAttribute("Cos_Title") == "Title_Rookie"
		and cape
		and titleText == "Rookie"
		and n == 2
	return result(
		pass,
		"Cos_Cape=%s Cos_Title=%s capePart=%s title=%q lockerOps=%d",
		tostring(p:GetAttribute("Cos_Cape")),
		tostring(p:GetAttribute("Cos_Title")),
		tostring(cape),
		titleText,
		n
	)
end

CHECKS.C31 = function()
	local p = player()
	if not p then
		return result(false, "no player")
	end
	local before = profileOf(p).Gems
	local id = "TEST-" .. os.time() .. "-" .. math.random(1000, 9999)
	local receipt = { PlayerId = p.UserId, ProductId = 1, PurchaseId = id }
	local a = ReceiptService._TestProcess(receipt, { Gems = 100 })
	local b = ReceiptService._TestProcess(receipt, { Gems = 100 })
	local now = profileOf(p)
	local granted = Enum.ProductPurchaseDecision.PurchaseGranted
	local pass = a == granted
		and b == granted
		and now.Gems - before == 100
		and now.Receipts[id] ~= nil
	return result(
		pass,
		"first=%s second=%s Gems +%d ledger=%s",
		a.Name,
		b.Name,
		now.Gems - before,
		tostring(now.Receipts[id] ~= nil)
	)
end

CHECKS.C32 = function()
	local fails = {}
	local map = workspace:FindFirstChild("Map")
	local row = map and map:FindFirstChild("LeaderboardRow")
	local guis = 0
	if row then
		for _, inst in row:GetDescendants() do
			if inst:IsA("SurfaceGui") and inst.Name == "BoardGui" then
				guis += 1
				local header = inst:FindFirstChild("Header")
				local rows = inst:FindFirstChild("Rows")
				-- Header: the board title, then "<window> days · ends in <n>d".
				local boardId = inst:GetAttribute("Board")
				local title = if type(boardId) == "string"
					then META.Leaderboards.Titles[boardId]
					else nil
				if
					not header
					or not header:IsA("TextLabel")
					or not title
					or not string.find(header.Text, title, 1, true)
					or not string.find(header.Text, "days", 1, true)
					or not string.find(header.Text, "ends in", 1, true)
				then
					table.insert(fails, "header " .. tostring(inst:GetAttribute("Board")))
				end
				for i = 1, META.Leaderboards.PageSize do
					if not rows or not rows:FindFirstChild("Row" .. i) then
						table.insert(fails, "row" .. i)
						break
					end
				end
			end
		end
	end
	local statues = 0
	for _, slot in CollectionService:GetTagged("LeaderboardStatueSlot") do
		local statue = slot.Parent and slot.Parent:FindFirstChild("Statue")
		if statue and type(statue:GetAttribute("UserId")) == "number" then
			statues += 1
		end
	end
	local states = {}
	for id, s in LeaderboardService.DebugState() do
		table.insert(states, id .. "=" .. s.status)
		if s.status ~= "refreshed" and s.status ~= "nodatastore" then
			table.insert(fails, id .. " " .. s.status)
		end
	end
	local errors = logLinesContaining("[Leaderboard]")
	return result(
		guis == 3 and statues == 3 and #fails == 0 and errors == 0,
		"BoardGuis=%d statues=%d states=[%s] [Leaderboard] lines=%d failed=[%s]",
		guis,
		statues,
		table.concat(states, ","),
		errors,
		table.concat(fails, ",")
	)
end

CHECKS.C33 = function()
	local p = player()
	local now = profileOf(p)
	if not p or not now then
		return result(false, "no player")
	end
	local unseenHead = 0
	for id in now.Owned.Cosmetics do
		local row = META.Cosmetics.Rows[id]
		if row and row.Slot == "Head" and row.InIndex ~= false and not now.IndexSeen[id] then
			unseenHead += 1
		end
	end
	local d = delta("Gems")
	local pass = now.IndexClaimed.Head == 1 and d == 10 and unseenHead == 0
	return result(
		pass,
		"IndexClaimed.Head=%s Gems delta=%d unseen Head ids=%d Badge_Index=%s",
		tostring(now.IndexClaimed.Head),
		d,
		unseenHead,
		tostring(p:GetAttribute("Badge_Index"))
	)
end

CHECKS.C34 = function()
	local fails = {}
	local map = workspace:FindFirstChild("Map")
	if not map then
		return result(false, "Workspace.Map missing (world track)")
	end
	for _, zone in ZONES do
		if not map:FindFirstChild(zone) then
			table.insert(fails, "zone " .. zone)
		end
	end
	local town = map:GetAttribute(TOWN_ATTRIBUTE) == true
	local spawnPoint = if town then TOWN_SPAWN_POINT else SPAWN_POINT
	local budget = if town then TOWN_STATIC_PART_BUDGET else STATIC_PART_BUDGET
	local pad = map:FindFirstChild("SpawnPad")
	local spawn = pad and pad:FindFirstChild("SpawnLocation")
	local portal = map:FindFirstChild("ArenaPortal")
	local anchor = portal and portal:FindFirstChild("PromptAnchor")
	local facing = -1
	if spawn and spawn:IsA("BasePart") and anchor and anchor:IsA("BasePart") then
		facing = spawn.CFrame.LookVector:Dot((anchor.Position - spawn.Position).Unit)
		if (spawn.Position - spawnPoint).Magnitude > 1 or facing <= 0 then
			table.insert(fails, "spawn")
		end
	else
		table.insert(fails, "spawn or portal anchor missing")
	end
	for tag, saved in TAG_COUNTS do
		local want = if town and tag == "HubWaypoint" then TOWN_WAYPOINTS else saved
		local got = #CollectionService:GetTagged(tag)
		if got ~= want then
			table.insert(fails, string.format("%s=%d/%d", tag, got, want))
		end
	end
	local actors = workspace:FindFirstChild(META.Hub.NpcFolderName)
	for _, classId in META.Classes.Order do
		if not actors or not actors:FindFirstChild("Mannequin_" .. classId) then
			table.insert(fails, "mannequin " .. classId)
		end
	end
	local parts = 0
	for _, inst in map:GetDescendants() do
		if inst:IsA("BasePart") then
			parts += 1
		end
	end
	if parts > budget then
		table.insert(fails, "parts " .. parts)
	end
	if workspace:FindFirstChild("Baseplate") then
		table.insert(fails, "Baseplate present")
	end
	return result(
		#fails == 0,
		"map parts=%d spawn dot=%.2f" .. (if town then " town" else "") .. " failed=[%s]",
		parts,
		facing,
		table.concat(fails, ", ")
	)
end

CHECKS.C35 = function()
	local p = player()
	local ops = since(opsLog, baseline.ops)
	local foreign = 0
	for _, e in ops do
		if not META_REMOTES[e.reason] then
			foreign += 1
		end
	end
	local errors = 0
	local history = LogService:GetLogHistory()
	for i = baseline.logs + 1, #history do
		-- Engine DataStore lines (Studio API access off) are not script errors.
		local line = history[i]
		if
			line.messageType == Enum.MessageType.MessageError
			and not string.find(line.message, "DataStoreService:", 1, true)
		then
			errors += 1
		end
	end
	local present = p ~= nil and p.Parent == Players
	return result(
		present and #ops <= 10 and foreign == 0 and errors == 0,
		"present=%s profileOps=%d (non-remote reasons %d; valid-id calls may act) server errors=%d",
		tostring(present),
		#ops,
		foreign,
		errors
	)
end

CHECKS.C36 = function()
	local T = StatsService._Test
	local fails = {}
	local base = T.Migrate({ SchemaVersion = 2, HubGold = 50 })
	base.Owned.Cosmetics.Cape_Red = true
	local merged = T.Merge(base, {
		{ Op = "Add", Path = "HubGold", Amount = 30 },
		{ Op = "Own", Set = "Cosmetics", Id = "Title_Rookie" },
	})
	if
		merged.HubGold ~= 80
		or not merged.Owned.Cosmetics.Cape_Red
		or not merged.Owned.Cosmetics.Title_Rookie
	then
		table.insert(fails, "merge")
	end
	local now = os.time()
	local locked = table.clone(base)
	locked.Lock = { JobId = "other-server", At = now }
	local status = T.Load(locked, now)
	if status ~= "locked" then
		table.insert(fails, "fresh lock " .. status)
	end
	local stale = table.clone(base)
	stale.Lock = { JobId = "other-server", At = now - META.Profile.LockStaleSeconds - 1 }
	local staleStatus, claimed = T.Load(stale, now)
	if staleStatus ~= "ok" or not claimed or claimed.Lock.JobId ~= T.JobId() then
		table.insert(fails, "stale lock " .. staleStatus)
	end
	local poor = T.Migrate({ SchemaVersion = 2, HubGold = 10 })
	if T.Merge(poor, { { Op = "Add", Path = "HubGold", Amount = -999 } }).HubGold ~= 0 then
		table.insert(fails, "clamp")
	end
	local paid = T.Migrate({ SchemaVersion = 2 })
	paid.Receipts["R-1"] = now
	local receiptStatus = T.Receipt(paid, "R-1", { { Op = "Add", Path = "Gems", Amount = 100 } })
	if receiptStatus ~= "already" then
		table.insert(fails, "receipt " .. receiptStatus)
	end
	local seasonal = T.Migrate({ SchemaVersion = 2 })
	seasonal.Season = { Id = 5, Kills = 3, BestStreak = 0, FastestDuels = 0 }
	local older = T.Merge(
		seasonal,
		{ { Op = "Season", Kind = "Add", Field = "Kills", Value = 4, SeasonId = 4 } }
	)
	if older.Season.Id ~= 5 or older.Season.Kills ~= 3 then
		table.insert(fails, "older season")
	end
	local newer = T.Merge(
		seasonal,
		{ { Op = "Season", Kind = "Add", Field = "Kills", Value = 2, SeasonId = 6 } }
	)
	if newer.Season.Id ~= 6 or newer.Season.Kills ~= 2 then
		table.insert(fails, "newer season")
	end
	return result(
		#fails == 0,
		"7 merge/lock/receipt/season cases, failed=[%s]",
		table.concat(fails, ",")
	)
end

CHECKS.C37 = function()
	local ws = BotService.Folders()
	local hub = {}
	for _, model in if ws then ws:GetChildren() else {} do
		if model:GetAttribute("HubIdle") == true then
			table.insert(hub, model)
		end
	end
	local moved, named, inMatch = 0, 0, 0
	for _, bot in BotService.HubBots() do
		local character = bot.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local start = character and character:GetAttribute("HubSpawnPos")
		if root and root:IsA("BasePart") and typeof(start) == "Vector3" then
			local flat = root.Position - start
			if Vector3.new(flat.X, 0, flat.Z).Magnitude >= HUB_BOT_MIN_MOVE then
				moved += 1
			end
		end
		if string.sub(bot.DisplayName, 1, #Config.Bots.NamePrefix) == Config.Bots.NamePrefix then
			named += 1
		end
		if MatchService.GetMatch(bot) then
			inMatch += 1
		end
	end
	local players = #Players:GetPlayers()
	local start = handlers.start({ mode = "Duels", bots = 1, brains = "idle" })
	local active = BotService.ActiveCount()
	if start.ok then
		handlers.stop({})
	end
	local pass = #hub == 2
		and moved == 2
		and named == 2
		and inMatch == 0
		and players == 1
		and start.ok == true
		and active <= Config.Bots.MaxBotsPerServer
	return result(
		pass,
		"hubIdle=%d moved>=%d:%d [BOT] names=%d inMatch=%d players=%d duelsStart=%s active=%d",
		#hub,
		HUB_BOT_MIN_MOVE,
		moved,
		named,
		inMatch,
		players,
		tostring(start.ok),
		active
	)
end

CHECKS.C38 = function()
	local fails = {}
	local colorMapUnreadable = 0
	local textures = META.Textures
	for id, def in Blocks do
		local name = def.Variant
		local pendingVariant = name ~= nil
			and textures.PendingArt[name] == true
			and MaterialService:FindFirstChild(name) == nil
		if name and not pendingVariant then
			local v = MaterialService:FindFirstChild(name)
			local readable, colorMap = pcall(function()
				return (v :: any).ColorMap
			end)
			if not readable then
				colorMapUnreadable += 1
			end
			if
				not v
				or not v:IsA("MaterialVariant")
				or (readable and colorMap == "")
				or v.BaseMaterial ~= def.Material
				or v.StudsPerTile ~= textures.StudsPerTile
				or v.MaterialPattern ~= Enum.MaterialPattern.Regular
			then
				table.insert(fails, "variant " .. name)
			end
		end
		if def.TopFace then
			local assets = ReplicatedStorage:FindFirstChild("Assets")
			local faces = assets and assets:FindFirstChild(textures.FacesFolder)
			local face = faces and faces:FindFirstChild(def.TopFace)
			local pendingFace = textures.PendingArt[def.TopFace] == true and face == nil
			if not pendingFace and (not face or not face:IsA("Texture") or face.Texture == "") then
				table.insert(fails, "face " .. id)
			end
		end
	end
	local sampled: { [string]: boolean } = {}
	local sampledCount = 0
	local grassBad, woolUntinted, arenas = 0, 0, 0
	local arenasRoot = workspace:FindFirstChild("Arenas")
	for _, arena in if arenasRoot then arenasRoot:GetChildren() else {} do
		if string.find(arena.Name, "BedWars", 1, true) then
			arenas += 1
			local folder = arena:FindFirstChild("Blocks")
			for _, part in if folder then folder:GetChildren() else {} do
				local blockId = part:GetAttribute("Block")
				local def = if type(blockId) == "string" then Blocks[blockId] else nil
				if def and def.Variant and part:IsA("BasePart") then
					if not sampled[blockId] then
						sampled[blockId] = true
						sampledCount += 1
						if part.MaterialVariant ~= def.Variant then
							table.insert(fails, "arena " .. blockId)
						end
					end
					if def.TopFace and textures.GrassTopOverlay then
						local faces = 0
						for _, child in part:GetChildren() do
							if child:IsA("Texture") and child.Name == "TopFace" then
								faces += 1
							end
						end
						if faces ~= 1 then
							grassBad += 1
						end
					end
					if blockId == "Wool" and part.Color == Color3.new(1, 1, 1) then
						woolUntinted += 1
					end
				end
			end
		end
	end
	if arenas == 0 then
		table.insert(fails, "no live BedWars arena")
	end
	local hubBad, hubCount = 0, 0
	local map = workspace:FindFirstChild("Map")
	for _, inst in if map then map:GetDescendants() else {} do
		local blockType = inst:GetAttribute("BlockType")
		if type(blockType) == "string" and inst:IsA("BasePart") then
			hubCount += 1
			local def = Blocks[blockType]
			if not def or inst.MaterialVariant ~= def.Variant then
				hubBad += 1
			end
		end
	end
	local island = map and map:FindFirstChild("HubIsland")
	local grassTop = island and island:FindFirstChild("GrassTop")
	local hasTop = false
	for _, child in if grassTop then grassTop:GetChildren() else {} do
		if child:IsA("Texture") and child.Face == Enum.NormalId.Top then
			hasTop = true
		end
	end
	local missing = logLinesContaining("[Voxel] texture variant missing")
	local pass = #fails == 0
		and grassBad == 0
		and woolUntinted == 0
		and hubBad == 0
		and hasTop
		and missing == 0
	return result(
		pass,
		"arena types sampled=%d grassWithoutOneTopFace=%d untintedWool=%d hubTextured=%d bad=%d grassTopTexture=%s missingLines=%d colorMapUnreadable=%d failed=[%s]",
		sampledCount,
		grassBad,
		woolUntinted,
		hubCount,
		hubBad,
		tostring(hasTop),
		missing,
		colorMapUnreadable,
		table.concat(fails, ", ")
	)
end

-- ─── Fidelity checks (C39-C43, architecture-fidelity) ─────────────────────

local NEAR_SIZE = 0.01
local NEAR_JOINT = 0.001
local STAND_TOLERANCE = 0.15
local FEET_TOLERANCE = 0.3
local BOT_RESPAWN_WAIT = 9
local HORIZONTAL = { Vector3.xAxis, -Vector3.xAxis, Vector3.zAxis, -Vector3.zAxis }
local PREFIX = "VW_"

local function nearV(a: Vector3, b: Vector3, tolerance: number): boolean
	return (a - b).Magnitude <= tolerance
end

local function rigIssues(model: Model, label: string, fails: { string })
	local function fail(what: string)
		table.insert(fails, label .. " " .. what)
	end
	local root = model:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") or not nearV(root.Size, RIG.RootSize, NEAR_SIZE) then
		fail("root")
	end
	for name, row in RIG.Parts do
		local part = model:FindFirstChild(name)
		if
			not part
			or not part:IsA("BasePart")
			or not nearV(part.Size, row.Size * RIG.PxStuds, NEAR_SIZE)
		then
			fail("part " .. name)
		end
	end
	local hitbox = model:FindFirstChild(RIG.HitboxName)
	if
		not hitbox
		or not hitbox:IsA("BasePart")
		or not nearV(hitbox.Size, RIG.Hitbox.Size, NEAR_SIZE)
	then
		fail("hitbox")
	end
	for name, frame in CharacterRig.JointFrames() do
		local motor = model:FindFirstChild(name, true)
		local joint = RIG.Pivots[name]
		if
			not motor
			or not motor:IsA("Motor6D")
			or not motor.Part0
			or not motor.Part1
			or (motor.Part0 :: BasePart).Name ~= joint.Part0
			or (motor.Part1 :: BasePart).Name ~= joint.Part1
			or not nearV(motor.C0.Position, frame.C0.Position, NEAR_JOINT)
			or not nearV(motor.C1.Position, frame.C1.Position, NEAR_JOINT)
		then
			fail("joint " .. name)
		end
	end
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	if
		not humanoid
		or humanoid.RigType ~= Enum.HumanoidRigType.R6
		or humanoid.HipHeight ~= RIG.HipHeight
	then
		fail("humanoid")
	end
	if not CollectionService:HasTag(model, RIG.Tag) then
		fail("tag")
	end
	local head = model:FindFirstChild("Head")
	if not head or not head:IsA("BasePart") or head.CanCollide then
		fail("head collide")
	end
end

-- The collidable surface under a rig.
local function groundUnder(model: Model): number?
	local root = model:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") then
		return nil
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { model }
	params.RespectCanCollide = true
	local hit = workspace:Raycast(root.Position, Vector3.new(0, -30, 0), params)
	return if hit then hit.Position.Y else nil
end

CHECKS.C39 = function()
	local fails: { string } = {}
	local StarterPlayer = game:GetService("StarterPlayer")
	if
		not StarterPlayer:FindFirstChild("StarterCharacter")
		or StarterPlayer.LoadCharacterAppearance
	then
		table.insert(fails, "starter character")
	end
	local p = player()
	local character = if p then p.Character else nil
	if not character then
		return result(false, "no character")
	end
	rigIssues(character, "player", fails)
	local hubBot = BotService.HubBots()[1]
	local botCharacter = if hubBot then Participant.Character(hubBot) else nil
	if botCharacter then
		rigIssues(botCharacter, "hubbot", fails)
	else
		table.insert(fails, "no hub bot")
	end
	task.wait(1.5)
	local ground = groundUnder(character)
	local feet = CharacterRig.FeetY(character)
	local leg = character:FindFirstChild("Right Leg")
	local legBottom = if leg and leg:IsA("BasePart")
		then leg.Position.Y - leg.Size.Y / 2
		else math.huge
	if not ground or not feet then
		table.insert(fails, "no ground")
	elseif
		math.abs(legBottom - ground) > STAND_TOLERANCE
		or math.abs(feet - ground) > STAND_TOLERANCE
	then
		table.insert(fails, "standing height")
	end
	local playing = 0
	for _, rig in CollectionService:GetTagged(RIG.Tag) do
		if rig:IsDescendantOf(workspace) then
			local animator = rig:FindFirstChildWhichIsA("Animator", true)
			if animator and animator:IsA("Animator") then
				playing += #animator:GetPlayingAnimationTracks()
			end
		end
	end
	if playing > 0 then
		table.insert(fails, "playing tracks " .. playing)
	end
	local store = game:GetService("ServerStorage"):FindFirstChild("VoxelBots")
	local template = store and store:FindFirstChild("RigTemplate")
	if not template or template:GetAttribute("RigVersion") ~= RIG.Version then
		table.insert(fails, "template")
	end
	-- Boards refresh staggered after boot: give the last statue time to land.
	local statueDeadline = os.clock() + META.Leaderboards.StaggerSeconds
	while os.clock() < statueDeadline do
		local missing = 0
		for _, slot in CollectionService:GetTagged("LeaderboardStatueSlot") do
			if not (slot.Parent and slot.Parent:FindFirstChild("Statue")) then
				missing += 1
			end
		end
		if missing == 0 then
			break
		end
		task.wait(0.5)
	end
	local statues, actors = 0, 0
	for _, slot in CollectionService:GetTagged("LeaderboardStatueSlot") do
		local statue = slot.Parent and slot.Parent:FindFirstChild("Statue")
		if statue and CharacterRig.IsRig(statue) and statue:GetAttribute("Statue") == true then
			statues += 1
		else
			table.insert(fails, "statue " .. slot:GetFullName())
		end
	end
	local folder = workspace:FindFirstChild(META.Hub.NpcFolderName)
	for _, actor in if folder then folder:GetChildren() else {} do
		local root = actor:FindFirstChild("HumanoidRootPart")
		if CharacterRig.IsRig(actor) and root and root:IsA("BasePart") and root.Anchored then
			actors += 1
		else
			table.insert(fails, "actor " .. actor.Name)
		end
	end
	return result(
		#fails == 0,
		"legBottom=%.2f feet=%.2f ground=%.2f playingTracks=%d statues=%d actors=%d failed=[%s]",
		legBottom,
		feet or -1,
		ground or -1,
		playing,
		statues,
		actors,
		table.concat(fails, ",")
	)
end

CHECKS.C40 = function()
	local fails: { string } = {}
	local migrated = StatsService._Test.Migrate({
		SchemaVersion = 2,
		Owned = { Cosmetics = { Head_Crown = true } },
		Equipped = { Class = "Brawler", Head = "Head_Crown" },
	})
	if
		migrated.SchemaVersion ~= StatsService.SCHEMA_VERSION
		or migrated.Equipped.Head ~= "Head_Crown"
		or migrated.Equipped.Skin ~= ""
		or migrated.Owned.Cosmetics.Head_Crown ~= true
	then
		table.insert(fails, "migrate")
	end
	local p = player()
	local character = if p then p.Character else nil
	if not p or not character then
		return result(false, "no character")
	end
	local function equip(slot: string, id: string | boolean)
		CosmeticService._TestEquip(p, slot, id)
		task.wait(LOCKER_GAP)
	end
	-- C40 saves its picks through the real equip path; remember what was worn so the end can put it back.
	local worn: { [string]: string } = {}
	local startProfile = profileOf(p)
	for _, slot in META.Slots do
		local id = if startProfile then startProfile.Equipped[slot] else nil
		worn[slot] = if type(id) == "string" then id else ""
	end
	equip("Skin", "Skin_Tan")
	equip("Hair", "Hair_ShortBlack")
	equip("Eyes", "Eyes_Green")
	for slot, id in { Skin = "Skin_Tan", Hair = "Hair_ShortBlack", Eyes = "Eyes_Green" } do
		if p:GetAttribute("Cos_" .. slot) ~= id or character:GetAttribute("Look" .. slot) ~= id then
			table.insert(fails, "equip " .. slot)
		end
	end
	equip("Hair", "Head_Crown") -- wrong slot
	local profile = profileOf(p)
	local unowned: string? = nil
	for _, row in META.Cosmetics.List do
		if row.Slot == "Head" and not profile.Owned.Cosmetics[row.Id] then
			unowned = row.Id
			break
		end
	end
	local headBefore = profile.Equipped.Head
	if unowned then
		equip("Head", unowned)
	end
	if
		p:GetAttribute("Cos_Hair") ~= "Hair_ShortBlack"
		or profileOf(p).Equipped.Head ~= headBefore
	then
		table.insert(fails, "rejects")
	end
	StatsService._Test.Grant(p, {
		{ Op = "Own", Set = "Cosmetics", Id = "Head_Beanie" },
		{ Op = "Own", Set = "Cosmetics", Id = "Cape_Red" },
	})
	equip("Head", "Head_Beanie")
	equip("Cape", "Cape_Red")
	character = p.Character or character
	local head = character:FindFirstChild("Head")
	local hat = character:FindFirstChild(META.Character.HatName)
	local hatHandle = if hat and hat:IsA("BasePart")
		then hat
		elseif hat then hat:FindFirstChild("Handle", true)
		else nil
	local hatHeight = -1
	if head and head:IsA("BasePart") and hatHandle and hatHandle:IsA("BasePart") then
		hatHeight = hatHandle.Position.Y - head.Position.Y
	end
	if hatHeight < 0.5 or hatHeight > 1.5 + head.Size.Y / 2 then
		table.insert(fails, "hat height")
	end
	local joint = character:FindFirstChild(Config.Anim.CapeJointName, true)
	if
		not character:FindFirstChild("Cosmetic_Cape")
		or not joint
		or not joint:IsA("Motor6D")
		or not joint.Part0
		or (joint.Part0 :: BasePart).Name ~= "Torso"
	then
		table.insert(fails, "cape joint")
	end
	local tag = head and head:FindFirstChild("NameTag")
	if
		not tag
		or not tag:IsA("BillboardGui")
		or math.abs(tag.StudsOffset.Y - META.NameTag.StudsOffsetY) > VALUE_TOLERANCE
	then
		table.insert(fails, "name tag")
	end
	local indexTotal = #IndexService.Entries("All")
	for _, row in META.Cosmetics.List do
		if row.Free == true and (row.InIndex ~= false or #row.Crates > 0) then
			table.insert(fails, "free row " .. row.Id)
		end
	end
	if indexTotal ~= INDEX_ALL_TOTAL then
		table.insert(fails, "index total " .. indexTotal)
	end
	-- Put the player's own look back in memory, on the character and in the Studio store.
	local restore: { StatsService.Op } = {}
	for slot, id in worn do
		table.insert(restore, { Op = "Set", Path = "Equipped." .. slot, Value = id })
	end
	StatsService._Test.Grant(p, restore)
	if p.Character and p:GetAttribute("Mode") == nil then
		CosmeticService.Dress(p, p.Character, nil)
	end
	StatsService._Test.SaveNow(p)
	return result(
		#fails == 0,
		"schema=%d hatHeight=%.2f indexAll=%d failed=[%s]",
		migrated.SchemaVersion,
		hatHeight,
		indexTotal,
		table.concat(fails, ",")
	)
end

-- The harness match, the player and bot @1, with the bot idled and both alive.
local function fightRefs(): (Player?, any, any)
	local p = player()
	local match = if p then MatchService.GetMatch(p) else nil
	local bot = if match then Participant.FindByRef("@1", match) else nil
	if not p or not match or not bot then
		return nil, nil, nil
	end
	BotService.SetCommand(bot, { Kind = "Idle" })
	local deadline = os.clock() + BOT_RESPAWN_WAIT
	while os.clock() < deadline do
		if
			match:IsAlive(p)
			and match:IsAlive(bot)
			and Participant.Root(p)
			and Participant.Root(bot)
		then
			return p, match, bot
		end
		task.wait(0.2)
	end
	return nil, nil, nil
end

local function placeBot(bot: any, at: Vector3)
	local character = Participant.Character(bot)
	local root = Participant.Root(bot)
	if character and root then
		character:PivotTo(CFrame.new(at))
		root.AssemblyLinearVelocity = Vector3.zero
	end
end

-- A floor block 2-3 cells from `from` with air above it: where a test block goes.
local function openFloor(model: Model?, from: Vector3): Vector3?
	local feet = CharacterRig.FeetY(model)
	if not feet then
		return nil
	end
	local start = Grid.ToCell(Vector3.new(from.X, feet - 1, from.Z))
	for _, dir in HORIZONTAL do
		for distance = 2, 3 do
			local floor = start + dir * distance
			if
				VoxelService.Get(floor)
				and not VoxelService.Get(floor + Vector3.yAxis)
				and not VoxelService.Get(floor + Vector3.yAxis * 2)
			then
				return floor
			end
		end
	end
	return nil
end

CHECKS.C41 = function()
	local p, match, bot = fightRefs()
	if not p then
		return result(false, "no harness match with @1 alive")
	end
	local fails: { string } = {}
	local rootP = Participant.Root(p) :: BasePart
	local at = rootP.Position
	placeBot(bot, at + Vector3.new(10, 0, 0))
	local _, nearResult = CombatService.Attack(p, bot)
	if nearResult ~= "ok" and nearResult ~= "invulnerable" then
		table.insert(fails, "near " .. nearResult)
	end
	task.wait(ATTACK_GAP)
	placeBot(bot, at + Vector3.new(16, 0, 0))
	local _, farResult = CombatService.Attack(p, bot)
	if farResult ~= "reach" then
		table.insert(fails, "far " .. farResult)
	end
	task.wait(ATTACK_GAP)
	-- A two-block wall halfway to a bot in reach.
	local wallBase = Grid.ToCell(at + Vector3.new(4.5, -1.5, 0))
	local wall = { wallBase, wallBase + Vector3.yAxis }
	local added: { string } = {}
	for _, cell in wall do
		if not VoxelService.Get(cell) then
			VoxelService.SetBlock(match.Arena, cell, "Wool")
			table.insert(added, Grid.Key(cell))
		end
	end
	placeBot(bot, at + Vector3.new(9, 0, 0))
	local _, wallResult = CombatService.Attack(p, bot)
	for _, key in added do
		VoxelService.Remove(key)
	end
	if wallResult ~= "los" then
		table.insert(fails, "wall " .. wallResult)
	end
	-- Occupancy: the Hitbox never blocks a placement, the body does.
	InventoryService.Give(p, "Wool", 4)
	InventoryService.SelectItem(p, "Wool")
	local floor = openFloor(p.Character, at)
	local hitboxResult, bodyResult = "nofloor", "nofloor"
	if floor then
		local target = floor + Vector3.yAxis
		local center = Grid.Center(target)
		local halfCell = Config.BLOCK / 2 * OCCUPANCY_SCALE
		local standY = Grid.Center(floor).Y + Config.BLOCK / 2 + CharacterRig.RootCenterY()
		-- The cell's edge sits between the body (0.375) and the Hitbox (0.9) on Z.
		placeBot(bot, Vector3.new(center.X, standY, center.Z - halfCell - HITBOX_ONLY_GAP))
		local placed, reason = VoxelService.Request(p, "Place", Grid.Key(floor), Vector3.yAxis)
		hitboxResult = if placed then "ok" else reason
		if placed then
			VoxelService.Remove(Grid.Key(target))
		end
		placeBot(bot, Vector3.new(center.X, standY, center.Z))
		local placedInBody, bodyReason =
			VoxelService.Request(p, "Place", Grid.Key(floor), Vector3.yAxis)
		bodyResult = if placedInBody then "ok" else bodyReason
		if placedInBody then
			VoxelService.Remove(Grid.Key(target))
		end
	end
	if hitboxResult ~= "ok" then
		table.insert(fails, "hitbox place " .. hitboxResult)
	end
	if bodyResult ~= "occupied" then
		table.insert(fails, "body place " .. bodyResult)
	end
	InventoryService.Take(p, "Wool", InventoryService.Count(p, "Wool"))
	-- Feet: the bot settles on the island.
	placeBot(bot, at + Vector3.new(0, 1, 6))
	task.wait(1)
	local botCharacter = Participant.Character(bot)
	local feet = CharacterRig.FeetY(botCharacter)
	local ground = if botCharacter then groundUnder(botCharacter) else nil
	if not feet or not ground or math.abs(feet - ground) > FEET_TOLERANCE then
		table.insert(fails, "feet")
	end
	for _, member in match.Players do
		local team = match:GetTeam(member)
		local character = Participant.Character(member)
		if team and character and character:GetAttribute("TeamColor") ~= team.Color then
			table.insert(fails, "team color " .. Participant.Name(member))
		end
	end
	return result(
		#fails == 0,
		"near=%s far=%s wall=%s hitboxPlace=%s bodyPlace=%s feet=%.2f ground=%.2f failed=[%s]",
		nearResult,
		farResult,
		wallResult,
		hitboxResult,
		bodyResult,
		feet or -1,
		ground or -1,
		table.concat(fails, ",")
	)
end

local function cueClip(model: Instance?): string?
	local value = if model then model:GetAttribute("AnimCue") else nil
	if type(value) ~= "number" then
		return nil
	end
	return Config.Anim.Clips[value % Config.Anim.CueEncodeBase]
end

-- AnimationData against Config: returns the problems found.
local function animationDataIssues(): { string }
	local fails: { string } = {}
	local data: any = AnimationData
	if data.Version == "stub" then
		table.insert(fails, "stub")
	end
	local joints: { [string]: boolean } = {}
	for _, joint in Config.Anim.Joints do
		joints[joint] = true
	end
	for _, id in Config.Anim.Clips do
		local clip = data.Clips[id]
		local row = Config.Anim.ClipRows[id]
		if not clip or not row then
			table.insert(fails, "missing " .. id)
		else
			if clip.Length <= 0 or clip.Loop ~= row.Loop then
				table.insert(fails, "row " .. id)
			end
			for joint, track in clip.Tracks do
				if not joints[joint] then
					table.insert(fails, "joint " .. id .. "." .. joint)
				end
				for _, q in track.Q do
					local norm = math.sqrt(q[1] ^ 2 + q[2] ^ 2 + q[3] ^ 2 + q[4] ^ 2)
					if math.abs(norm - 1) > QUATERNION_TOLERANCE then
						table.insert(fails, "quaternion " .. id .. "." .. joint)
						break
					end
				end
			end
		end
	end
	return fails
end

CHECKS.C42 = function()
	local p, match, bot = fightRefs()
	if not p then
		return result(false, "no harness match with @1 alive")
	end
	local fails: { string } = {}
	local rootP = Participant.Root(p) :: BasePart
	-- (a) A real bot swing cues Swing on the bot and HitFlinch on the player.
	placeBot(bot, rootP.Position + Vector3.new(0, 0, 6))
	task.wait(INVULNERABLE_WAIT)
	local _, attack = CombatService.Attack(bot, p)
	local swing = cueClip(Participant.Character(bot))
	local flinch = cueClip(p.Character)
	-- A blow from in front cues Stumble_Back, with the voxel animation pack on.
	if
		swing ~= "Swing" or (attack == "ok" and flinch ~= "HitFlinch" and flinch ~= "Stumble_Back")
	then
		table.insert(
			fails,
			string.format("cues attack=%s %s/%s", attack, tostring(swing), tostring(flinch))
		)
	end
	-- (b) Place, then mine on and off.
	task.wait(ATTACK_GAP)
	InventoryService.Give(bot, "Wool", 4)
	InventoryService.SelectItem(bot, "Wool")
	local botCharacter = Participant.Character(bot) :: Model
	local botRoot = Participant.Root(bot) :: BasePart
	local floor = openFloor(botCharacter, botRoot.Position)
	local placeResult, breakStart, breakResult = "nofloor", "-", "-"
	local miningOn, miningOff = false, false
	if floor then
		local placed, reason = VoxelService.Request(bot, "Place", Grid.Key(floor), Vector3.yAxis)
		placeResult = if placed then "ok" else reason
		if placed and cueClip(botCharacter) ~= "BlockPlace" then
			table.insert(fails, "place cue " .. tostring(cueClip(botCharacter)))
		end
		local key = Grid.Key(floor + Vector3.yAxis)
		local started, startReason = VoxelService.Request(bot, "BreakStart", key)
		breakStart = if started then "ok" else startReason
		miningOn = botCharacter:GetAttribute("AnimMining") == true
		task.wait(Items.BreakTime("Wool", InventoryService.GetSelected(bot)) + BREAK_SLACK)
		local broke, breakReason = VoxelService.Request(bot, "Break", key)
		breakResult = if broke then "ok" else breakReason
		miningOff = botCharacter:GetAttribute("AnimMining") == false
		if not broke then
			VoxelService.Remove(key)
		end
	end
	if placeResult ~= "ok" or breakResult ~= "ok" or not miningOn or not miningOff then
		table.insert(
			fails,
			string.format(
				"mining place=%s start=%s break=%s on=%s off=%s",
				placeResult,
				breakStart,
				breakResult,
				tostring(miningOn),
				tostring(miningOff)
			)
		)
	end
	-- (c) Two cues inside CueMinGap change the attribute once.
	task.wait(Config.Anim.CueMinGap + ATTACK_GAP)
	local v0 = botCharacter:GetAttribute("AnimCue")
	AnimationCues.Cue(bot, "Swing")
	local v1 = botCharacter:GetAttribute("AnimCue")
	task.wait(CUE_DEDUPE_WAIT)
	AnimationCues.Cue(bot, "Swing")
	local v2 = botCharacter:GetAttribute("AnimCue")
	if v1 == v0 or v2 ~= v1 then
		table.insert(fails, "dedupe")
	end
	-- (d) The clip data matches Config.
	for _, issue in animationDataIssues() do
		table.insert(fails, issue)
	end
	-- (e) A damage death anchors the body where it fell; a void death does not.
	CombatService.Damage(bot, LETHAL_DAMAGE, p, true, "harness")
	task.wait(DEATH_WAIT)
	local deathCue = cueClip(botCharacter)
	local deathAnchored = botRoot.Anchored
	if deathCue ~= "Death" or not deathAnchored then
		table.insert(fails, "damage death " .. tostring(deathCue) .. "/" .. tostring(deathAnchored))
	end
	local deadline = os.clock() + BOT_RESPAWN_WAIT
	while
		os.clock() < deadline
		and (Participant.Character(bot) == botCharacter or not match:IsAlive(bot))
	do
		task.wait(0.2)
	end
	local voidCharacter = Participant.Character(bot)
	local voidRoot = Participant.Root(bot)
	local killY = MatchService.KillY(bot)
	local voidCue, voidAnchored = "-", true
	if voidCharacter and voidCharacter ~= botCharacter and voidRoot and killY then
		voidCharacter:PivotTo(
			CFrame.new(voidRoot.Position.X, killY - VOID_MARGIN, voidRoot.Position.Z)
		)
		local until_ = os.clock() + Config.Character.VoidCheckInterval + DEATH_WAIT * 2
		local humanoid = voidCharacter:FindFirstChildOfClass("Humanoid")
		while os.clock() < until_ and humanoid and humanoid.Health > 0 do
			task.wait(0.05)
		end
		task.wait(DEATH_WAIT)
		voidCue = tostring(cueClip(voidCharacter))
		voidAnchored = voidRoot.Anchored
	end
	if voidCue ~= "Death" or voidAnchored then
		table.insert(fails, "void death " .. voidCue .. "/" .. tostring(voidAnchored))
	end
	return result(
		#fails == 0,
		"attack=%s swing=%s flinch=%s place=%s break=%s data=%s deathAnchored=%s voidAnchored=%s failed=[%s]",
		attack,
		tostring(swing),
		tostring(flinch),
		placeResult,
		breakResult,
		tostring((AnimationData :: any).Version),
		tostring(deathAnchored),
		tostring(voidAnchored),
		table.concat(fails, ";")
	)
end

local function sameValue(have: any, want: any): boolean
	if type(want) == "number" then
		return math.abs(have - want) < VALUE_TOLERANCE
	elseif typeof(want) == "Color3" then
		local dr, dg, db = have.R - want.R, have.G - want.G, have.B - want.B
		return math.abs(dr) + math.abs(dg) + math.abs(db) < VALUE_TOLERANCE * 10
	end
	return have == want
end

CHECKS.C43 = function()
	local fails: { string } = {}
	-- (a) MaterialVariants (maps are unreadable to game scripts: unreadable counts as present).
	local variants, unreadable = 0, 0
	for _, variant in MaterialService:GetChildren() do
		if variant:IsA("MaterialVariant") and string.sub(variant.Name, 1, #PREFIX) == PREFIX then
			variants += 1
			for _, field in { "ColorMap", "NormalMap", "RoughnessMap" } do
				local readable, value = pcall(function()
					return (variant :: any)[field]
				end)
				if not readable then
					unreadable += 1
				elseif value == "" then
					table.insert(fails, variant.Name .. "." .. field)
				end
			end
			if
				variant.StudsPerTile ~= META.Textures.StudsPerTile
				or variant.MaterialPattern ~= Enum.MaterialPattern.Regular
			then
				table.insert(fails, variant.Name .. " tile")
			end
		end
	end
	-- (b) Carriers.
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local function carriers(folder: Instance?, want: number, label: string)
		local count = 0
		for _, child in if folder then folder:GetChildren() else {} do
			if child:IsA("Decal") and child.Texture ~= "" then
				count += 1
			end
		end
		if count ~= want then
			table.insert(fails, string.format("%s %d/%d", label, count, want))
		end
	end
	local character = assets and assets:FindFirstChild(META.Character.AssetsFolder)
	for label, want in { Skin = 6, Hair = 7, Eyes = 5, Band = 1 } do
		carriers(
			character and character:FindFirstChild(META.Character.CarrierFolders[label]),
			want,
			label
		)
	end
	carriers(assets and assets:FindFirstChild(Config.Inventory.ItemSkinsFolder), 6, "ItemSkins")
	-- (c) The lighting stack equals the active preset.
	local preset = META.Hub.LightPresets[META.Hub.LightPreset]
	local fx = preset.PostFx
	local names = META.Hub.PostFxNames
	local function matches(inst: Instance?, rows: { [string]: any }, label: string)
		if not inst then
			table.insert(fails, "missing " .. label)
			return
		end
		for key, want in rows do
			local have = (inst :: any)[key]
			local same = sameValue(have, want)
			if not same then
				table.insert(fails, label .. "." .. key)
			end
		end
	end
	local Lighting = game:GetService("Lighting")
	matches(Lighting, fx.Lighting, "Lighting")
	matches(Lighting:FindFirstChild(names.Bloom), fx.Bloom, names.Bloom)
	matches(Lighting:FindFirstChild(names.Grade), fx.Grade, names.Grade)
	matches(Lighting:FindFirstChild(names.SunRays), fx.SunRays, names.SunRays)
	matches(Lighting:FindFirstChild(names.Sky), fx.Sky, names.Sky)
	matches(workspace.Terrain:FindFirstChild(names.Clouds), fx.Clouds, names.Clouds)
	-- (d) Only the Plaza lamp posts cast point-light shadows. This holds for a Plaza HubDress dressed too: no kit
	-- pane's name holds "Lamp", so every kit Glow light must stay shadowless, and an old lamp world-builder kept with
	-- Keep = true still casts its shadow as saved. In the town a building's Chandelier* lights may cast shadows too, at
	-- most TOWN_SHADOWS_PER_BUILDING of them in each building zone.
	local shadowed, plain = 0, 0
	local map = workspace:FindFirstChild("Map")
	local plaza = map and map:FindFirstChild("Plaza")
	local town = map ~= nil and map:GetAttribute(TOWN_ATTRIBUTE) == true
	local chandeliers: { [string]: number } = {}
	for _, light in if map then map:GetDescendants() else {} do
		if light:IsA("PointLight") then
			local parent = light.Parent
			local isLamp = plaza ~= nil
				and light:IsDescendantOf(plaza)
				and parent ~= nil
				and string.find(parent.Name, "Lamp", 1, true) ~= nil
			local building: string? = nil
			if
				town
				and map
				and parent
				and string.sub(parent.Name, 1, #TOWN_SHADOW_PREFIX) == TOWN_SHADOW_PREFIX
			then
				for _, zone in TOWN_BUILDING_ZONES do
					local folder = map:FindFirstChild(zone)
					if folder and light:IsDescendantOf(folder) then
						building = zone
					end
				end
			end
			if light.Shadows then
				shadowed += 1
			else
				plain += 1
			end
			if building then
				if light.Shadows then
					chandeliers[building] = (chandeliers[building] or 0) + 1
				end
			elseif light.Shadows ~= isLamp then
				table.insert(fails, "shadow " .. light:GetFullName())
			end
		end
	end
	for zone, n in chandeliers do
		if n > TOWN_SHADOWS_PER_BUILDING then
			table.insert(fails, string.format("%s: %d shadowed chandeliers", zone, n))
		end
	end
	-- (e) Held meshes, once Aiden's import exists.
	local models = game:GetService("ServerStorage"):FindFirstChild(Config.Inventory.HeldModelFolder)
	local heldNote = "skipped: import pending"
	if models and models:FindFirstChild("Sword") then
		local p = player()
		local handCharacter = if p then p.Character else nil
		if p and handCharacter then
			InventoryService.Give(p, "WoodSword", 1)
			InventoryService.SelectItem(p, "WoodSword")
			task.wait(Config.Inventory.HeldRefreshDelay + ATTACK_GAP)
			local held = handCharacter:FindFirstChild("HeldItem")
			if not held or not held:IsA("MeshPart") or held.TextureID == "" then
				table.insert(fails, "held mesh")
			end
			heldNote = "checked"
		end
	end
	return result(
		#fails == 0,
		"variants=%d mapsUnreadable=%d lampShadows=%d others=%d held=%s failed=[%s]",
		variants,
		unreadable,
		shadowed,
		plain,
		heldNote,
		table.concat(fails, ";")
	)
end

-- ─── Pass and reward checks (C44-C49, cartoon UI round) ───────────────────

local DEV_OWNED_ATTRIBUTE = "DevOwnedPasses"
local BIG_ROLL_ITEM = "Title_Mythic"
local BIG_ROLL_RARITY = "Mythic"
local BIG_ROLL_POLL = 0.05
local BIG_ROLL_EARLY_SHARE = 0.9 -- of the reveal's length: nothing has fired by then
local BIG_ROLL_LATE = 2 -- seconds past the reveal: it has fired by then
local PAY_MATCH_ID = -44
local PAY_MATCH_SECONDS = 60

local function noop() end

-- Runs body with DevOwnedPasses and the paid-random answer set, then puts both back. The join
-- check's real answers step aside meanwhile, so a check reads the same whoever is playing.
local function withPasses(p: Player, list: string?, paidRandom: boolean, body: () -> ())
	local priorAnswers = PassService._TestSwapOwned(p, {})
	local priorList = ServerStorage:GetAttribute(DEV_OWNED_ATTRIBUTE)
	local priorPolicy = PolicyGate.CanBuyRandomItem(p)
	ServerStorage:SetAttribute(DEV_OWNED_ATTRIBUTE, list)
	PolicyGate._TestOverride(p, paidRandom)
	PassService.Publish(p)
	local ok, err = pcall(body)
	PassService._TestSwapOwned(p, priorAnswers)
	ServerStorage:SetAttribute(DEV_OWNED_ATTRIBUTE, priorList)
	PolicyGate._TestOverride(p, priorPolicy)
	PassService.Publish(p)
	if not ok then
		error(err, 0)
	end
end

-- The code of the newest Error since position `from` in the result log, or "none".
local function errorCodeSince(from: number): string
	for i = #resultLog, from + 1, -1 do
		if resultLog[i].kind == "Error" then
			return tostring(resultLog[i].data.code)
		end
	end
	return "none"
end

local function nameTag(p: Player): Instance?
	local head = if p.Character then p.Character:FindFirstChild("Head") else nil
	return if head then head:FindFirstChild("NameTag") else nil
end

local function titleTextOf(tag: Instance?): string
	local label = if tag then tag:FindFirstChild("TitleLabel") else nil
	return if label and label:IsA("TextLabel") then label.Text else ""
end

CHECKS.C44 = function()
	local p = player()
	if not p or not profileOf(p) then
		return result(false, "no player")
	end
	local gold2x = META.Products.Passes.Gold2x.GoldMult :: number
	local vip = META.Products.Passes.VIP.XpMult :: number
	local bonus = META.Rewards.FirstWinBonusGold
	local practice = { practice = true, winner = true, botKills = 1 }
	local function over(base: { [string]: any }, extra: { [string]: any }): { [string]: any }
		local out = table.clone(base)
		for k, v in extra do
			out[k] = v
		end
		return out
	end
	local doubled = math.floor(51 * gold2x)
	local capped = math.floor(20 * gold2x)
	local real = math.floor(196 * gold2x)
	-- { input, gold, xp, botGold, passGold }: the first row is C22's first case with no pass.
	local cases: { { any } } = {
		{ over(practice, { banked = 1 }), 201, 54, 51, 0 },
		{
			over(practice, { banked = 1, goldPassMult = gold2x }),
			doubled + bonus,
			54,
			51,
			doubled - 51,
		},
		{
			over(practice, { botGoldToday = 580, goldPassMult = gold2x }),
			capped,
			54,
			20,
			capped - 20,
		},
		{ over(practice, { xpPassMult = vip }), 51, math.floor(54 * vip), 51, 0 },
		{
			{
				modeId = "SkyWars",
				winner = true,
				counted = true,
				realKills = 2,
				realFinalKills = 1,
				botKills = 1,
				goldPassMult = gold2x,
				xpPassMult = vip,
			},
			real,
			math.floor(203 * vip),
			3,
			real - 196,
		},
		{ over(practice, { quit = true, goldPassMult = gold2x, xpPassMult = vip }), 0, 0, 0, 0 },
	}
	local fails: { string } = {}
	for i, case in cases do
		local r = RewardService.Compute(input(case[1]))
		if
			r.gold ~= case[2]
			or r.xp ~= case[3]
			or r.botGold ~= case[4]
			or r.passGold ~= case[5]
		then
			table.insert(
				fails,
				string.format("#%d got %d/%d/%d/%d", i, r.gold, r.xp, r.botGold, r.passGold)
			)
		end
	end
	-- The real pay path on a stand-in match: the multipliers reach it, level rewards stay out.
	local stand = {
		Id = PAY_MATCH_ID,
		Source = "C44",
		Data = {},
		Mode = { Id = "Duels" },
		Players = { p },
		PlayerStates = { [p] = { Quit = false, RealKills = 0, RealFinalKills = 0, BotKills = 0 } },
		WinCounted = {},
		Winners = {},
		StartRealCount = 1 + Config.Bots.MinRealOpponentsForWin,
		StartedAt = 0,
		EndedAt = PAY_MATCH_SECONDS,
	}
	local rise, passGold = -1, -1
	withPasses(p, "Gold2x,VIP", true, function()
		local before = profileOf(p).HubGold
		RewardService.OnMatchEnded(stand, {})
		local e = rewardLog[#rewardLog]
		local s = e.summary
		rise = profileOf(p).HubGold - before
		passGold = s.passGold
		local expect = RewardService.Compute(e.input)
		if
			e.matchId ~= PAY_MATCH_ID
			or s.matchId ~= PAY_MATCH_ID
			or e.input.goldPassMult ~= gold2x
			or e.input.xpPassMult ~= vip
			or s.gold ~= expect.gold
			or s.passGold ~= expect.passGold
			or s.passGold <= 0
			or rise ~= s.gold + s.levelGold
		then
			table.insert(fails, "pay path")
		end
	end)
	return result(
		#fails == 0,
		"%d cases, pay path rise=%d passGold=%d, failed: %s",
		#cases,
		rise,
		passGold,
		table.concat(fails, "; ")
	)
end

CHECKS.C45 = function()
	local p = player()
	local now = profileOf(p)
	if not p or not now then
		return result(false, "no player")
	end
	local countKeys = function(t: { [string]: any }): number
		local n = 0
		for _ in t do
			n += 1
		end
		return n
	end
	local gold, gems, receipts = now.HubGold, now.Gems, countKeys(now.Receipts)
	local opsBefore = #opsLog
	local fails: { string } = {}
	withPasses(p, "VIP, Gold2x", true, function()
		if p:GetAttribute("Pass_VIP") ~= true or p:GetAttribute("Pass_Gold2x") ~= true then
			table.insert(fails, "dev list did not turn the passes on")
		end
	end)
	withPasses(p, nil, true, function()
		if
			PassService.Owns(p, "VIP")
			or p:GetAttribute("Pass_VIP") ~= false
			or p:GetAttribute("Pass_Gold2x") ~= false
			or PassService.GoldMultiplier(p) ~= 1
			or PassService.XpMultiplier(p) ~= 1
		then
			table.insert(fails, "no answers and no dev list should be off")
		end
	end)
	if PassService.Owns(p, "NoSuchPass") or PassService.PerkOn(p, "NoSuchPass") then
		table.insert(fails, "an unknown pass should be false")
	end
	local after = profileOf(p)
	local dGold, dGems = after.HubGold - gold, after.Gems - gems
	local dReceipts = countKeys(after.Receipts) - receipts
	local newOps = #opsLog - opsBefore
	return result(
		#fails == 0 and dGold == 0 and dGems == 0 and dReceipts == 0 and newOps == 0,
		"Gold delta=%d Gems delta=%d ledger delta=%d profile ops=%d failed=[%s]",
		dGold,
		dGems,
		dReceipts,
		newOps,
		table.concat(fails, "; ")
	)
end

-- C46 leaves the Studio profile and store as it found them. Only ids this run added, Studio only.
local function forgetStarter(p: Player, ids: { string }, gems: number): boolean
	local now = profileOf(p)
	for _, id in ids do
		now.Owned.Cosmetics[id] = nil
	end
	StatsService._Test.Grant(p, { { Op = "Add", Path = "Gems", Amount = -gems } })
	local session = StatsService._Test.Session(p)
	local clean = true
	if session and session.Persistent then
		local store = DataStoreService:GetDataStore(Config.StudioDataStoreName)
		clean = pcall(store.UpdateAsync, store, "p_" .. p.UserId, function(old: any)
			if type(old) == "table" and type(old.Owned) == "table" then
				for _, id in ids do
					old.Owned.Cosmetics[id] = nil
				end
			end
			return old
		end)
	end
	PassService.Publish(p)
	return clean
end

CHECKS.C46 = function()
	local p = player()
	local start = profileOf(p)
	if not p or not start then
		return result(false, "no player")
	end
	local T = StatsService._Test
	local pack = META.Products.Packs.Starter
	local flag = pack.OwnedFlag :: string
	local ids = pack.Owns :: { string }
	local fails: { string } = {}
	local function fail(what: string)
		table.insert(fails, what)
	end
	if table.find(META.Products.Order, "Starter") then
		fail("row")
	end
	for _, id in ids do
		local row = META.Cosmetics.Rows[id]
		if not row or #row.Crates > 0 or row.InIndex ~= false or row.ProductOnly ~= true then
			fail("cosmetic row " .. id)
		end
	end
	-- (a) The ledger, on a stored record: a retry pays nothing, a racing second receipt pays Gems.
	local ops = ReceiptService.GrantOps(pack)
	local fresh = T.Migrate({ SchemaVersion = 2 })
	local st1, rec1 = T.Receipt(fresh, "S-1", ops)
	local st2 = if rec1 then T.Receipt(rec1, "S-1", ops) else "none"
	local st3: string, rec3: any = "none", nil
	if rec1 then
		st3, rec3 = T.Receipt(rec1, "S-2", ops)
	end
	if st1 ~= "granted" or st2 ~= "already" or st3 ~= "granted" or not rec1 or not rec3 then
		fail(string.format("ledger %s/%s/%s", st1, st2, st3))
	elseif
		rec1.Gems ~= pack.Gems
		or rec3.Gems ~= pack.Gems * 2
		or not rec1.Owned.Cosmetics[flag]
		or not rec3.Owned.Cosmetics[ids[1]]
	then
		fail("ledger amounts")
	end
	-- (e) The row says what it gives: its Desc starts with its Gems.
	if
		type(pack.Desc) ~= "string"
		or pack.Desc:find(string.format("%d Gems", pack.Gems), 1, true) ~= 1
	then
		fail("desc " .. tostring(pack.Desc))
	end
	-- (b) The refusals, read pure.
	local isLive = META.Products.IsOnSale(pack)
	local freshCode = if isLive then nil else "disabled"
	local refuse = StoreService.PackRefusal
	if refuse(pack, fresh, true) ~= freshCode then
		fail("fresh refusal")
	end
	if rec1 and refuse(pack, rec1, true) ~= "owned" then
		fail("owned should refuse")
	end
	if refuse(pack, fresh, false) ~= "notloaded" then
		fail("unloaded should refuse")
	end
	-- (c) The real handlers on the live profile.
	local prompts = 0
	local standPrompt = function()
		prompts += 1
	end
	local function liveRefusal(): string
		RateLimiter.Clear(p)
		local from = #resultLog
		StoreService._TestPrompt(p, "Starter", standPrompt)
		return errorCodeSince(from)
	end
	local wasOwned = start.Owned.Cosmetics[flag] == true
	if not wasOwned and liveRefusal() ~= (freshCode or "none") then
		fail("live before")
	end
	local expectPrompts = if isLive and not wasOwned then 1 else 0
	local granted = Enum.ProductPurchaseDecision.PurchaseGranted
	local gemsBefore = start.Gems
	local id1 = "TEST-S-" .. os.time() .. "-" .. math.random(1000, 9999)
	local receipt = { PlayerId = p.UserId, ProductId = 1, PurchaseId = id1 }
	local first = ReceiptService._TestProcess(receipt, pack)
	local retry = ReceiptService._TestProcess(receipt, pack)
	local afterFirst = profileOf(p).Gems - gemsBefore
	if first ~= granted or retry ~= granted or afterFirst ~= pack.Gems then
		fail("live receipt +" .. afterFirst)
	end
	if not profileOf(p).Receipts[id1] or not profileOf(p).Owned.Cosmetics[flag] then
		fail("live ledger or flag")
	end
	if p:GetAttribute("Pass_Starter") ~= true then
		fail("Pass_Starter")
	end
	if liveRefusal() ~= "owned" then
		fail("live refusal")
	end
	receipt = { PlayerId = p.UserId, ProductId = 1, PurchaseId = id1 .. "-race" }
	local race = ReceiptService._TestProcess(receipt, pack)
	local afterRace = profileOf(p).Gems - gemsBefore
	if race ~= granted or afterRace ~= pack.Gems * 2 then
		fail("racing receipt +" .. afterRace)
	end
	if prompts ~= expectPrompts then
		fail("prompted " .. prompts)
	end
	local clean = wasOwned or forgetStarter(p, ids, afterRace)
	if not clean then
		fail("Studio store not cleaned")
	end
	-- (d) Only the receipt reaches these rows: no chest, store offer or Index page, no unowned equip.
	for _, id in ids do
		local row = META.Cosmetics.Rows[id]
		for _, offer in META.Store.Rotation do
			if offer.OfferId == id then
				fail("store offer " .. id)
			end
		end
		for _, page in META.Index.Pages do
			for _, reward in page.Rewards do
				if reward.Own == id then
					fail("Index reward " .. id)
				end
			end
		end
		for _, crateId in META.Crates.Order do
			if table.find(CrateService.Pool(crateId, row.Rarity), id) then
				fail("chest pool " .. id)
			end
		end
		if not wasOwned and p:GetAttribute("Mode") == nil then
			RateLimiter.Clear(p)
			local from = #resultLog
			CosmeticService._TestEquip(p, row.Slot, id)
			if errorCodeSince(from) ~= "notowned" or profileOf(p).Equipped[row.Slot] == id then
				fail("unowned equip " .. id)
			end
		end
	end
	return result(
		#fails == 0,
		"ledger %s/%s/%s live +%d race +%d prompts=%d wasOwned=%s failed=[%s]",
		st1,
		tostring(st2),
		tostring(st3),
		afterFirst,
		afterRace,
		prompts,
		tostring(wasOwned),
		table.concat(fails, "; ")
	)
end

CHECKS.C47 = function()
	local p = player()
	if not p or not profileOf(p) then
		return result(false, "no player")
	end
	local products = META.Products
	local fails: { string } = {}
	local prompts = 0
	local standPrompt = function()
		prompts += 1
	end
	-- Temporary rows: the real ones have ids now. The Shop draws a card only when IsOnSale passes, so
	-- a row these refuse never renders as buyable. Every prompt in this check is the stand-in.
	local packRows: { [string]: any } = {
		NoId = { Key = "NoId", Gems = 1, Enabled = true, ProductId = nil },
		BadId = { Key = "BadId", Gems = 1, Enabled = true, ProductId = -1 },
		Off = { Key = "Off", Gems = 1, Enabled = false, ProductId = 1 },
	}
	local passRows: { [string]: any } = {
		NoId = { Key = "NoId", Enabled = true, PassId = nil },
		BadId = { Key = "BadId", Enabled = true, PassId = -1 },
		Off = { Key = "Off", Enabled = false, PassId = 1 },
	}
	local checked = 0
	for key, row in packRows do
		checked += 1
		RateLimiter.Clear(p)
		local from = #resultLog
		StoreService._TestPrompt(p, key, standPrompt, packRows)
		local code = errorCodeSince(from)
		if products.IsOnSale(row) or code ~= "disabled" then
			table.insert(fails, "pack " .. key .. " " .. code)
		end
	end
	for key, row in passRows do
		checked += 1
		RateLimiter.Clear(p)
		local from = #resultLog
		PassService._TestPrompt(p, key, standPrompt, passRows)
		local code = errorCodeSince(from)
		if products.IsOnSale(row) or code ~= "disabled" then
			table.insert(fails, "pass " .. key .. " " .. code)
		end
	end
	local junkKeys: { any } = { 42, false, "NoSuchKey", string.rep("x", 200) }
	for _, junk in junkKeys do
		RateLimiter.Clear(p)
		StoreService._TestPrompt(p, junk, standPrompt)
		RateLimiter.Clear(p)
		PassService._TestPrompt(p, junk, standPrompt)
	end
	local refused = prompts
	-- The control: a live row reaches the stand-in, so a zero above means something.
	local control = 0
	for _, key in products.Order do
		local pack = products.Packs[key]
		if pack.Enabled and pack.ProductId then
			RateLimiter.Clear(p)
			StoreService._TestPrompt(p, key, function()
				control += 1
			end)
			break
		end
	end
	for id, pack in products.ByProductId do
		if id == 0 or pack.ProductId ~= id then
			table.insert(fails, "ByProductId " .. id)
		end
	end
	for id, pass in products.PassByPassId do
		if id == 0 or pass.PassId ~= id then
			table.insert(fails, "PassByPassId " .. id)
		end
	end
	for key, pack in products.Packs do
		if pack.ProductId and products.ByProductId[pack.ProductId] ~= pack then
			table.insert(fails, "not in ByProductId " .. key)
		end
	end
	for key, pass in products.Passes do
		if pass.PassId and products.PassByPassId[pass.PassId] ~= pass then
			table.insert(fails, "not in PassByPassId " .. key)
		end
	end
	return result(
		#fails == 0 and refused == 0 and control == 1,
		"temporary rows=%d prompts on them=%d control prompts=%d failed=[%s]",
		checked,
		refused,
		control,
		table.concat(fails, "; ")
	)
end

CHECKS.C48 = function()
	local p = player()
	if not p or p:GetAttribute("Mode") ~= nil then
		return result(false, "needs a player in the hub")
	end
	local fails: { string } = {}
	-- (a) A big roll stays quiet until the reveal is over, notice and stage beam alike.
	local revealEnd = Theme.Reveal.Times.End
	local from = #resultLog
	local function bigRolls(): number
		local n = 0
		for i = from + 1, #resultLog do
			local e = resultLog[i]
			if e.kind == "BigRoll" and e.player == p and e.data.itemId == BIG_ROLL_ITEM then
				n += 1
			end
		end
		return n
	end
	local map = workspace:FindFirstChild("Map")
	local stage = if map then map:FindFirstChild("CrateStage") else nil
	local beamBefore = if stage then stage:GetAttribute("LastBigRoll") else nil
	local startedAt = os.clock()
	CrateService._TestBigRoll(p, BIG_ROLL_ITEM, BIG_ROLL_RARITY)
	task.wait(revealEnd * BIG_ROLL_EARLY_SHARE)
	local early = bigRolls()
	local earlyBeam = stage ~= nil and stage:GetAttribute("LastBigRoll") ~= beamBefore
	local deadline = startedAt + revealEnd + BIG_ROLL_LATE
	while bigRolls() == 0 and os.clock() < deadline do
		task.wait(BIG_ROLL_POLL)
	end
	local elapsed = os.clock() - startedAt
	local lateBeam = stage == nil or stage:GetAttribute("LastBigRoll") ~= beamBefore
	if early ~= 0 or earlyBeam or bigRolls() ~= 1 or elapsed < revealEnd or not lateBeam then
		table.insert(fails, string.format("big roll early=%d beam=%s", early, tostring(earlyBeam)))
	end
	-- (b) Owned where paid random items are restricted: every perk off, and no prompt.
	local gold2x = META.Products.Passes.Gold2x.GoldMult
	local vip = META.Products.Passes.VIP.XpMult
	local standRows = { VIP = { Key = "VIP", Enabled = true, PassId = 1 } }
	local prompts = 0
	local standPrompt = function()
		prompts += 1
	end
	local titleBefore = titleTextOf(nameTag(p))
	local badgeName = META.NameTag.VipBadgeName
	local function badge(): Instance?
		local tag = nameTag(p)
		return if tag then tag:FindFirstChild(badgeName) else nil
	end
	local policyCode = "none"
	withPasses(p, "VIP,Gold2x", false, function()
		if
			PassService.GoldMultiplier(p) ~= 1
			or PassService.XpMultiplier(p) ~= 1
			or p:GetAttribute("Pass_VIP") ~= false
			or p:GetAttribute("Pass_Gold2x") ~= false
			or badge() ~= nil
		then
			table.insert(fails, "restricted perks")
		end
		RateLimiter.Clear(p)
		local codeFrom = #resultLog
		PassService._TestPrompt(p, "VIP", standPrompt, standRows)
		policyCode = errorCodeSince(codeFrom)
	end)
	if policyCode ~= "policy" or prompts ~= 0 then
		table.insert(fails, "restricted prompt " .. policyCode)
	end
	-- (c) The same owner where they are allowed: perks and badge on, title untouched.
	withPasses(p, "VIP,Gold2x", true, function()
		local label = badge()
		if
			PassService.GoldMultiplier(p) ~= gold2x
			or PassService.XpMultiplier(p) ~= vip
			or p:GetAttribute("Pass_VIP") ~= true
			or p:GetAttribute("Pass_Gold2x") ~= true
			or (p.Character ~= nil and label == nil)
			or titleTextOf(nameTag(p)) ~= titleBefore
		then
			table.insert(fails, "allowed perks")
		end
		if
			label
			and label:IsA("TextLabel")
			and label.FontFace.Family ~= Theme.Fonts.Title.Face.Family
		then
			table.insert(fails, "badge font")
		end
	end)
	if (badge() ~= nil) ~= (p:GetAttribute("Pass_VIP") == true) then
		table.insert(fails, "badge does not follow Pass_VIP")
	end
	-- (d) The control: an allowed player with an unowned live row does reach the prompt.
	withPasses(p, nil, true, function()
		RateLimiter.Clear(p)
		PassService._TestPrompt(p, "VIP", standPrompt, standRows)
	end)
	if prompts ~= 1 then
		table.insert(fails, "control prompts " .. prompts)
	end
	return result(
		#fails == 0,
		"bigRoll at %.2fs (reveal %.2fs) early=%d; restricted code=%s; prompts=%d; failed=[%s]",
		elapsed,
		revealEnd,
		early,
		policyCode,
		prompts,
		table.concat(fails, "; ")
	)
end

CHECKS.C49 = function()
	local p = player()
	if not p then
		return result(false, "no player")
	end
	local hud = META.MatchHud
	local seen: { [string]: boolean } = { [hud.Copy.Eliminated] = true }
	local fails: { string } = {}
	local ran = 0
	-- Bed Wars zeroes the match resources on death, so they are put back.
	local saved: { [string]: any } = {}
	for _, name in hud.Resources do
		saved[name] = p:GetAttribute(name)
	end
	for _, module in Server:WaitForChild("Modes"):GetChildren() do
		local mode: any = if module:IsA("ModuleScript") then require(module) else nil
		if mode and mode.OnDeath then
			ran += 1
			local calls = 0
			-- Every match method is a no-op except the one being read.
			local stand: any = setmetatable({}, {
				__index = function(_, method: string): any
					if method ~= "Eliminate" then
						return noop
					end
					return function(_self: any, _who: any, headline: string?)
						calls += 1
						seen[headline or hud.Copy.Eliminated] = true
					end
				end,
			})
			local ok, err = pcall(mode.OnDeath, stand, p, nil)
			if not ok then
				table.insert(fails, module.Name .. " error " .. tostring(err))
			elseif calls == 0 then
				table.insert(fails, module.Name .. " never eliminated")
			end
		end
	end
	-- A death that respawns is not an elimination: Bed Wars' respawn headline must be listed in
	-- RespawnTitles, or the client opens Defeated for it.
	local bedWars: any = require(Server:WaitForChild("Modes"):WaitForChild("BedWars"))
	local respawnTitle = "none"
	local eliminated = 0
	local alive: any = setmetatable({}, {
		__index = function(_, method: string): any
			if method == "GetTeam" then
				return function()
					return { Data = { BedAlive = true } }
				end
			elseif method == "Title" then
				return function(_self: any, _who: any, headline: string)
					respawnTitle = headline
				end
			elseif method == "Eliminate" then
				return function()
					eliminated += 1
				end
			end
			return noop
		end,
	})
	local respawnOk, respawnErr = pcall(bedWars.OnDeath, alive, p, nil)
	local listed = hud.RespawnTitles.BedWars
	if not respawnOk then
		table.insert(fails, "respawn error " .. tostring(respawnErr))
	elseif eliminated > 0 or respawnTitle == "none" then
		table.insert(fails, "respawn eliminated or sent no title")
	elseif not (listed and listed[respawnTitle]) then
		table.insert(fails, "respawn title not in RespawnTitles: " .. respawnTitle)
	end
	for _, name in hud.Resources do
		p:SetAttribute(name, saved[name])
	end
	local list: { string } = {}
	for headline in seen do
		table.insert(list, headline)
		if not hud.EliminateTitles[headline] then
			table.insert(fails, "no title row for " .. headline)
		end
	end
	table.sort(list)
	return result(
		#fails == 0 and ran >= 4,
		"modes with OnDeath=%d headlines=[%s] failed=[%s]",
		ran,
		table.concat(list, ", "),
		table.concat(fails, "; ")
	)
end

-- ─── Voxel round: client evidence (C50, C51, C53) ────────────────────────

local clientEvidence: { [string]: any } = {}
local V4_ONLY_CELLS = 31 -- IconRects.V4Only: the cells atlas v3 does not have
local HELD_READ_SECONDS = 0.1 -- past InventoryService's deferred sync
local HELD_MAX_STUDS = 5
local HELD_RAY_STUDS = 4
local FEED_LEAD_SECONDS = 1.5 -- the client's listener is connected by then
local FEED_GAP_SECONDS = 0.5

handlers.clientEvidence = function(args)
	local id, json = args.id, args.json
	if type(id) ~= "string" or type(json) ~= "string" then
		return { ok = false, error = "needs id and json strings" }
	end
	local ok, decoded = pcall(HttpService.JSONDecode, HttpService, json)
	if not ok or type(decoded) ~= "table" or decoded.id ~= id then
		return { ok = false, error = "not this check's evidence" }
	end
	clientEvidence[id] = decoded
	return { ok = true, id = id }
end

local function noEvidence(id: string): CheckResult
	return result(
		false,
		"no client evidence: run CutsceneProbe.Run:Invoke(%q), then clientEvidence",
		id
	)
end

-- Honesty: every rarity shows the same frames, sounds and length until the lid opens. The probe plays
-- all six on each chest with a clock it turns by hand, so each sample is the same instant.
CHECKS.C50 = function()
	local e = clientEvidence.C50
	if not e then
		return noEvidence("C50")
	end
	if e.stageMissing then
		return result(false, "the stage or chest is missing, so the cutscene did not start")
	end
	local cutscene = Theme.Cutscene
	local fails: { string } = {}
	if Theme.Reveal.Times.End ~= cutscene.Times.End then
		table.insert(fails, "Reveal.Times.End does not follow Cutscene.Times.End")
	end
	if Theme.Reveal.Times.End2D >= cutscene.Times.End then
		table.insert(fails, "the 2D end is not its own shorter row")
	end
	if e.stalled then
		table.insert(fails, "the clock did not reach a sample: " .. tostring(e.stalled))
	end
	for _, seconds in e.times do
		if seconds >= cutscene.Times.LidOpen then
			table.insert(fails, "a sample at or after the lid: " .. seconds)
		end
	end
	local samples = 0
	for _, crateId in META.Crates.Order do
		local perCase = e.crates[crateId] or {}
		local firstRow = perCase[META.RarityOrder[1]] or {}
		for _, rarity in META.RarityOrder do
			if not perCase[rarity] or not perCase[rarity .. ":dup"] then
				table.insert(fails, crateId .. " " .. rarity .. " has no new and duplicate samples")
			end
		end
		for caseKey, digests in perCase do
			if #digests ~= #e.times then
				table.insert(fails, crateId .. " " .. caseKey .. " has no samples")
			else
				for index, value in digests do
					samples += 1
					if value ~= firstRow[index] then
						table.insert(
							fails,
							string.format("%s %s at %.2fs", crateId, caseKey, e.times[index])
						)
					end
				end
			end
		end
	end
	return result(
		#fails == 0 and samples > 0,
		"samples=%d times=%d failed=[%s] first difference: %s",
		samples,
		#e.times,
		table.concat(fails, "; "),
		tostring(e.mismatch)
	)
end

-- Every way out gives back the camera, HUD, panels and controls and takes the stage away, and a
-- missing chest plays the 2D reveal.
CHECKS.C51 = function()
	local e = clientEvidence.C51
	if not e then
		return noEvidence("C51")
	end
	local fails: { string } = {}
	local ran = 0
	for name, row in e.exits do
		ran += 1
		if not row.ok then
			table.insert(fails, name .. " threw: " .. tostring(row.error))
		elseif not row.enteredStage then
			table.insert(fails, name .. " never took over")
		elseif row.difference ~= "" then
			table.insert(fails, name .. " left: " .. row.difference)
		elseif row.midFrame == false then
			table.insert(fails, name .. " showed the wrong frame")
		end
	end
	local fallback = e.fallback or {}
	if not fallback.Reveal or fallback.Cutscene or not fallback.Crate2D then
		table.insert(fails, "a missing chest did not play the 2D reveal")
	end
	if e.touchAfter ~= true then
		table.insert(fails, "touch controls were left off")
	end
	return result(
		#fails == 0 and ran >= 8,
		"exits=%d fallback2D=%s failed=[%s]",
		ran,
		tostring(fallback.Crate2D),
		table.concat(fails, "; ")
	)
end

-- Live icons stay in budget while a panel is open, and none of its own survives its closing: each panel is judged
-- against what was live before it opened (TrainingHud's chest icon stays live after a Training visit, S67
-- final-checks #4). Evidence without those counts is judged against 0.
CHECKS.C53 = function()
	local e = clientEvidence.C53
	if not e then
		return noEvidence("C53")
	end
	local hotbar = clientEvidence.C53Hotbar
	local shop = clientEvidence.C53Shop
	if not hotbar then
		return noEvidence("C53Hotbar")
	elseif not shop then
		return noEvidence("C53Shop")
	end
	local fails: { string } = {}
	local lines: { string } = {}
	local ran = 0
	for name, row in e.panels do
		ran += 1
		table.insert(
			lines,
			string.format(
				"%s live %d moving %d rigs %d",
				name,
				row.peakLive,
				row.peakAnimating,
				row.peakRigsMoving
			)
		)
		if row.peakAnimating > e.limit or row.peakRigsMoving > e.limit then
			table.insert(fails, name .. " over budget")
		end
		if
			row.liveAfter > (row.liveBefore or 0)
			or row.animatingAfter > (row.animatingBefore or 0)
			or row.rigsAfter > (row.rigsBefore or 0)
		then
			table.insert(fails, name .. " left icons or rigs behind")
		end
	end
	if
		(e.panels.ClassesPanel or {}).rigsOpen == 0
		or (e.panels.LockerPanel or {}).rigsOpen == 0
	then
		table.insert(fails, "no rig showed on Classes or the Locker")
	end
	-- A panel that mounted nothing is in budget and broken, and a budget nothing pressed proves nothing.
	for _, name in
		{
			"UpgradesPanel",
			"CratesPanel",
			"ClassesPanel",
			"LockerPanel",
			"ModePicker",
			"IndexPanel",
		}
	do
		local row = e.panels[name]
		if not row or row.peakLive == 0 or row.peakAnimating == 0 then
			table.insert(fails, name .. " mounted nothing")
		end
	end
	local classes = e.panels.ClassesPanel
	if classes and classes.peakLive <= e.limit then
		table.insert(fails, "Classes never had more icons than the budget")
	end
	-- The Index mounts only what fits plus one row, and leaves nothing mounted out of view.
	local index = e.index
	if not index or index.missingGrid or #index.stops == 0 then
		table.insert(fails, "no Index scan")
	else
		for stop, row in index.stops do
			if row.live > row.allowed then
				table.insert(
					fails,
					string.format("Index stop %d live %d > %d", stop, row.live, row.allowed)
				)
			end
			if row.unmounted > 0 or row.outside > 0 then
				table.insert(
					fails,
					string.format(
						"Index stop %d unmounted %d outside %d",
						stop,
						row.unmounted,
						row.outside
					)
				)
			end
		end
		table.insert(
			lines,
			string.format(
				"Index cards %d live %d of %d",
				index.cards,
				index.stops[2].live,
				index.stops[2].allowed
			)
		)
	end
	-- In a match, nothing works per frame while nothing changes.
	local function stillFault(name: string, row: any)
		if not row or row.peakAnimating > 0 or row.loopFrames > 0 then
			table.insert(fails, name .. " works while nothing changes")
		end
	end
	stillFault("hotbar", hotbar.still)
	if hotbar.changed then
		stillFault("hotbar after a change", hotbar.afterChange)
	else
		table.insert(fails, "no change of slot: run C53Hotbar holding two items")
	end
	if not hotbar.mode or hotbar.filled == 0 or hotbar.still.peakLive == 0 then
		table.insert(fails, "no hotbar icons: run C53Hotbar in a match")
	end
	stillFault("Item Shop", shop.still)
	if not shop.open or shop.cells == 0 or shop.mounted == 0 then
		table.insert(fails, "no Item Shop icons: run C53Shop with it open")
	end
	table.insert(
		lines,
		string.format(
			"Hotbar live %d loop %d/%d, Shop live %d of %d cells",
			hotbar.still.peakLive,
			hotbar.still.loopFrames,
			hotbar.still.frames,
			shop.still.peakLive,
			shop.cells
		)
	)
	table.sort(lines)
	return result(
		#fails == 0 and ran >= 7,
		"limit=%d %s failed=[%s]",
		e.limit,
		table.concat(lines, ", "),
		table.concat(fails, "; ")
	)
end

-- Every key the flat atlas served has a mesh, a cube, a rig or a v4 cell, and no live label is on the v3 atlas.
CHECKS.C52 = function()
	local e = clientEvidence.C52
	if not e then
		return noEvidence("C52")
	end
	local counts = e.counts
	return result(
		#e.missing == 0
			and #e.noCell == 0
			and e.v3Live == 0
			and e.atlas == IconRects.Atlas
			and e.atlas ~= IconRects.AtlasV3
			and e.keys > 0
			and e.v4Cells == V4_ONLY_CELLS
			and e.onAtlas == V4_ONLY_CELLS,
		"keys=%d mesh=%d cube=%d head=%d rig=%d atlas=%d v3Live=%d v4Only=%d onAtlas=%d row=%d hidden=%d v3=%d other=%d noCell=[%s] missing=[%s]",
		e.keys,
		counts.mesh,
		counts.cube,
		counts.head,
		counts.rig,
		counts.atlas,
		e.v3Live,
		e.v4Cells,
		e.onAtlas,
		e.fellTo.row,
		e.fellTo.hidden,
		e.fellTo.v3,
		e.fellTo.other,
		table.concat(e.noCell, ","),
		table.concat(e.missing, ",")
	)
end

-- The first character of a session gets the same setup as every later one. It must be read on that
-- first character, because any respawn hides the fault: PlayerAdded's handlers run in no promised order.
local FIRST_LIFE_READ_SECONDS = 0.5
local firstLifeJump: { [Player]: number } = {}

local function watchFirstLife(p: Player)
	local function read(character: Model)
		task.wait(FIRST_LIFE_READ_SECONDS)
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if humanoid and not firstLifeJump[p] then
			firstLifeJump[p] = humanoid.JumpHeight
		end
	end
	if p.Character then
		task.spawn(read, p.Character)
	else
		p.CharacterAdded:Once(read)
	end
end

CHECKS.C54 = function()
	local p = player()
	local jump = if p then firstLifeJump[p] else nil
	if not jump then
		return result(false, "the first character was not read in this session")
	end
	local want = Config.Character.JumpHeight
	return result(math.abs(jump - want) < 0.01, "firstLifeJump=%.2f expected=%.2f", jump, want)
end

-- Every item row, through the real InventoryService: a held model or cube with a grip, nothing a ray can hit,
-- and something for its hotbar slot to draw. The hotbar comes back as it was.
local function heldFault(p: Player, id: string, item: any): string?
	local character = p.Character
	local held = character and character:FindFirstChild("HeldItem")
	if not character or not held or not held:IsA("BasePart") or held:GetAttribute("Item") ~= id then
		return "no held item"
	end
	if item.Kind == "Block" then
		if not held:IsA("Part") then
			return "not a cube"
		end
	elseif not held:IsA("MeshPart") or held.TextureID ~= Theme.Art.VoxelPalette then
		return "not the voxel mesh"
	end
	if held.CanQuery or held.CanCollide or held.CanTouch or held.Anchored or not held.Massless then
		return "physics flags"
	end
	local hand = character:FindFirstChild("Right Arm")
	local weld = held:FindFirstChildOfClass("Weld")
	if not weld or weld.Part0 ~= hand or not hand or not hand:IsA("BasePart") then
		return "no weld to the hand"
	end
	if (held.Position - hand.Position).Magnitude > HELD_MAX_STUDS then
		return "too far from the hand"
	end
	local params = RaycastParams.new()
	local others: { Instance } = {}
	for _, part in character:GetChildren() do
		if part ~= held then
			table.insert(others, part)
		end
	end
	params.FilterDescendantsInstances = others
	params.FilterType = Enum.RaycastFilterType.Exclude
	local from = held.Position + Vector3.new(0, 0, -HELD_RAY_STUDS)
	local hit = workspace:Raycast(from, Vector3.new(0, 0, 2 * HELD_RAY_STUDS), params)
	if hit and hit.Instance == held then
		return "a ray hit it"
	end
	return nil
end

CHECKS.C55 = function()
	local p = player()
	if not p or not p.Character or p:GetAttribute("Mode") ~= nil then
		return result(false, "needs a character in the hub")
	end
	local e = clientEvidence.C55
	if not e then
		return noEvidence("C55")
	end
	local before = InventoryService.Snapshot(p)
	local _, selected = InventoryService.GetSelected(p)
	local fails: { string } = {}
	local count = 0
	for id, item in Items :: any do
		if type(item) == "table" then
			count += 1
			InventoryService.Clear(p)
			InventoryService.Give(p, id, 1)
			task.wait(HELD_READ_SECONDS)
			local fault = heldFault(p, id, item)
			local kind = e.kinds[id]
			if not fault and (kind == nil or kind == "none") then
				fault = "no hotbar visual"
			elseif not fault and item.Kind ~= "Block" and kind ~= "mesh" then
				fault = "hotbar visual is " .. tostring(kind)
			end
			if fault then
				table.insert(fails, id .. ": " .. fault)
			end
		end
	end
	InventoryService.Clear(p)
	for _, slot in before do
		if slot then
			InventoryService.Give(p, slot.Id, slot.Count)
		end
	end
	InventoryService.Select(p, selected)
	table.sort(fails)
	return result(#fails == 0, "items=%d failed=[%s]", count, table.concat(fails, "; "))
end

-- C56: every clip of the voxel animation pack has a row and plays on a rig (the client's half), and the
-- combat numbers are the ones they were before the pack. The pack is display only: the live part runs the
-- real melee path as fast as a spammer could, and the hits must still land HitInvulnerability apart.
local C56_DATA_VERSION = "1a6839b341ed" -- the keeper's grip (MetaConfig) is keyed to Keeper_Hammer, unchanged since 2ef813e2e35a
local C56_CLIP_COUNT = if Theme.Polish.Enabled then 40 else 34
local C56_ATTACK_SECONDS = 1.5
local C56_ATTACK_GAP = 0.05
local C56_GAP_SLACK = 0.03
local anyItems = Items :: any
local C56_PINS: { { Name: string, Have: any, Want: any } } = {
	{ Name = "HitInvulnerability", Have = Config.HitInvulnerability, Want = 0.45 },
	{ Name = "KnockbackHorizontal", Have = Config.KnockbackHorizontal, Want = 38 },
	{ Name = "KnockbackVertical", Have = Config.KnockbackVertical, Want = 26 },
	{ Name = "MaxAttacksPerSecond", Have = Config.MaxAttacksPerSecond, Want = 12 },
	{ Name = "AttackReach", Have = Config.AttackReach, Want = 12 },
	{ Name = "ReachSlack", Have = Config.Combat.ReachSlack, Want = 3 },
	{ Name = "FistDamage", Have = Config.FistDamage, Want = 5 },
	{ Name = "WoodSwordDamage", Have = anyItems.WoodSword.Damage, Want = 20 },
	{ Name = "BreakWoolByHand", Have = anyItems.BreakTime("Wool", nil), Want = 0.6 },
	{ Name = "BreakClayPickaxe", Have = anyItems.BreakTime("Clay", "WoodPickaxe"), Want = 0.8 },
	{ Name = "EatGap", Have = Config.Remote.EatGap, Want = 0.8 },
	{ Name = "ShotCooldownSlack", Have = Config.Remote.ShotCooldownSlack, Want = 0.1 },
	{ Name = "PlaceRepeat", Have = Config.Input.PlaceRepeat, Want = 0.16 },
	{ Name = "BowCooldown", Have = anyItems.Gun.Cooldown, Want = 3 },
	{ Name = "WalkSpeed", Have = Config.Character.WalkSpeed, Want = 16 },
	{ Name = "JumpHeight", Have = Config.Character.JumpHeight, Want = 4.3 },
	{ Name = "CueMinGap", Have = Config.Anim.CueMinGap, Want = 0.15 },
}

CHECKS.C56 = function()
	local e = clientEvidence.C56
	if not e then
		return noEvidence("C56")
	end
	local p, _, bot = fightRefs()
	if not p then
		return result(false, "no harness match with @1 alive")
	end
	local fails: { string } = {}
	if e.noRig then
		table.insert(fails, "no keeper rig to clone")
	else
		for _, list in { "noRow", "noData", "badRow", "notPlaying", "still" } do
			if #e[list] > 0 then
				table.insert(fails, list .. " " .. table.concat(e[list], ","))
			end
		end
	end
	for _, pin in C56_PINS do
		if pin.Have ~= pin.Want then
			table.insert(fails, pin.Name .. "=" .. tostring(pin.Have))
		end
	end
	-- Live: the bot swings far faster than a hit may land; the player is put back after each knockback.
	local rootP = Participant.Root(p) :: BasePart
	local humanoid = (p.Character :: Model):FindFirstChildOfClass("Humanoid") :: Humanoid
	local home = rootP.CFrame
	task.wait(INVULNERABLE_WAIT)
	local hits: { number } = {}
	local started = os.clock()
	while os.clock() - started < C56_ATTACK_SECONDS do
		p.Character:PivotTo(home)
		placeBot(bot, home.Position + Vector3.new(0, 0, 6))
		local ok = CombatService.Attack(bot, p)
		if ok then
			table.insert(hits, os.clock())
			humanoid.Health = humanoid.MaxHealth
		end
		task.wait(C56_ATTACK_GAP)
	end
	local smallest = math.huge
	for index = 2, #hits do
		smallest = math.min(smallest, hits[index] - hits[index - 1])
	end
	if #hits < 2 or smallest < C56_PINS[1].Want - C56_GAP_SLACK then
		table.insert(fails, string.format("hits=%d smallest gap=%.3f", #hits, smallest))
	end
	if e.version ~= C56_DATA_VERSION then
		table.insert(fails, "data " .. tostring(e.version))
	end
	return result(
		#fails == 0 and e.count == C56_CLIP_COUNT,
		"clips=%d data=%s hits=%d smallestGap=%.3f failed=[%s]",
		e.count,
		tostring(e.version),
		#hits,
		smallest,
		table.concat(fails, "; ")
	)
end

-- One real Hud_Notice per Frame row, wearing that row, then a bot's line, which has no Frame. It returns at
-- once: the client's CutsceneProbe.Run:Invoke("C57") is what listens.
local feedPlan: { { Id: string?, Text: string } } = {}

-- True when the real mirror carried it to the attribute every client reads.
local function wearFrame(p: Player, id: string): boolean
	handlers.metaGrant({ wear = { Frame = id } })
	return p:GetAttribute("Cos_Frame") == id
end

-- Ends the player's match now through the real Match.End, with these refs as winners: the only way to reach an
-- ending with a loser still standing without waiting out the mode's clock. { winners = { "@1" } }
handlers.endMatch = function(args)
	local p = player()
	local match = if p then MatchService.GetMatch(p) else nil
	if not p or not match then
		return { ok = false, error = "no match" }
	end
	local winners: { any } = {}
	for _, ref in args.winners or {} do
		local winner = if ref == "@player" then p else Participant.FindByRef(ref, match)
		if winner then
			table.insert(winners, winner)
		end
	end
	match:End(winners, args.headline)
	return { ok = true, winners = #winners }
end

handlers.frameFeed = function()
	local p = player()
	if not p or p:GetAttribute("Mode") == nil then
		return { ok = false, error = "needs a match" }
	end
	local profile = profileOf(p)
	local worn = if profile then profile.Equipped.Frame else ""
	table.clear(feedPlan)
	local notice = Net.Get("Hud_Notice")
	task.delay(FEED_LEAD_SECONDS, function()
		for _, row in META.Cosmetics.List do
			if row.Slot == "Frame" then
				wearFrame(p, row.Id)
				local text = CosmeticService.KillLine(p, p)
				-- As the killer, then as someone else's line: mine false runs the text match, which is how
				-- every other client finds this killer's Frame.
				for _, mine in { true, false } do
					table.insert(feedPlan, { Id = row.Id, Text = text })
					notice:FireClient(p, text, "Kill", mine)
					task.wait(FEED_GAP_SECONDS)
				end
			end
		end
		local text = "Bot_1 struck " .. p.DisplayName .. " down"
		table.insert(feedPlan, { Id = nil, Text = text })
		notice:FireClient(p, text, "Kill", false)
		wearFrame(p, worn or "")
	end)
	return { ok = true }
end

-- Every Frame row draws: on a real board row, a real feed line and its Locker card, and the bot's line has none.
CHECKS.C57 = function()
	local p = player()
	local feed = clientEvidence.C57
	local cards = clientEvidence.C57Cards
	if not p or not feed then
		return noEvidence("C57")
	elseif not cards then
		return noEvidence("C57Cards")
	end
	local fails: { string } = {}
	local profile = profileOf(p)
	local worn = if profile then profile.Equipped.Frame else ""
	local rows = 0
	for _, row in META.Cosmetics.List do
		if row.Slot == "Frame" then
			rows += 1
			if not wearFrame(p, row.Id) then
				table.insert(fails, row.Id .. " not on Cos_Frame")
			end
			local want = row.Color:ToHex()
			local label = LeaderboardService._DrawRow(META.Leaderboards.Order[1], p)
			local stroke = label and label:FindFirstChild(Theme.Voxel3D.FrameStroke.Name)
			if not stroke or not stroke:IsA("UIStroke") or stroke.Color:ToHex() ~= want then
				table.insert(fails, row.Id .. " board")
			end
			if cards.cards[row.Id] ~= want then
				table.insert(fails, row.Id .. " card")
			end
		end
	end
	wearFrame(p, worn or "")
	LeaderboardService._DrawRow(META.Leaderboards.Order[1], p)
	local lines = feed.lines
	for index, plan in feedPlan do
		local line = lines[index]
		local want = if plan.Id then META.Cosmetics.Rows[plan.Id].Color:ToHex() else nil
		if not line or line.text ~= plan.Text or line.shown ~= true then
			table.insert(fails, tostring(plan.Id or "bot") .. " line not shown")
		elseif line.color ~= want then
			table.insert(fails, tostring(plan.Id or "bot") .. " feed " .. tostring(line.color))
		end
	end
	if #feedPlan ~= rows * 2 + 1 then
		table.insert(fails, "feed lines sent " .. #feedPlan)
	end
	return result(
		#fails == 0 and rows > 0,
		"frames=%d lines=%d failed=[%s]",
		rows,
		#lines,
		table.concat(fails, "; ")
	)
end

-- ─── The polish round ──────────────────────────────────────────────────────

local POLISH_OFF = "Theme.Polish is off"

-- An item in the player's hand now, for a look at it. { item = "Gun", count = 1 }
handlers.give = function(args)
	local p = player()
	if not p or not Items[args.item] then
		return { ok = false, error = "no player or item" }
	end
	InventoryService.Give(p, args.item, args.count or 1)
	InventoryService.SelectItem(p, args.item)
	return { ok = true }
end
local C58_BOT_SWINGS = 3
local C58_BOT_GAP = 0.7

-- C58's server half: the items the client's half swings, and a bot really swinging a sword in the meantime.
handlers.c58Setup = function()
	local p, _, bot = fightRefs()
	if not p then
		return { ok = false, error = "no harness match with @1 alive" }
	end
	for _, id in { "WoodSword", "WoodPickaxe", "IronAxe" } do
		InventoryService.Give(p, id, 1)
	end
	InventoryService.Give(bot, "WoodSword", 1)
	InventoryService.SelectItem(bot, "WoodSword")
	task.spawn(function()
		for _ = 1, C58_BOT_SWINGS do
			task.wait(C58_BOT_GAP)
			local rootP = Participant.Root(p)
			local humanoid = Participant.Humanoid(p)
			if rootP and humanoid then
				placeBot(bot, rootP.Position + Vector3.new(0, 0, 6))
				CombatService.Attack(bot, p)
				humanoid.Health = humanoid.MaxHealth
			end
		end
	end)
	return { ok = true }
end

-- One swing: every sword swing, on the player and a bot, plays Swing_Single; so does a tool; bare hands keep
-- Swing_Heavy; and however fast the clicks, the numbers that make a swing are the ones they were.
CHECKS.C58 = function()
	local e = clientEvidence.C58
	if not Theme.Polish.Enabled then
		return result(false, POLISH_OFF)
	elseif not e then
		return noEvidence("C58")
	end
	local fails: { string } = {}
	local function allAre(label: string, list: { string }, want: string, least: number)
		if #list < least then
			table.insert(fails, string.format("%s only %d", label, #list))
		end
		for _, clip in list do
			if clip ~= want then
				table.insert(fails, label .. " played " .. clip)
				break
			end
		end
	end
	allAre("sword", e.sword, "Swing_Single", 1)
	allAre("pick", e.pick, "Swing_Single", 1)
	allAre("axe", e.axe, "Swing_Single", 1)
	allAre("bare", e.bare, "Swing_Heavy", 1)
	allAre("bot", e.bot, "Swing_Single", 1)
	local mostSpam = math.ceil(e.spamSeconds / e.gap) + 1
	if e.spam < 1 or e.spam > mostSpam then
		table.insert(fails, string.format("spam %d swings, most %d", e.spam, mostSpam))
	end
	if e.gap ~= 0.2 then
		table.insert(fails, "SwingMinPlaySeconds=" .. tostring(e.gap))
	end
	for _, pin in C56_PINS do
		if pin.Have ~= pin.Want then
			table.insert(fails, pin.Name .. "=" .. tostring(pin.Have))
		end
	end
	return result(
		#fails == 0,
		"sword=%d pick=%d axe=%d bare=%d bot=%d spam=%d failed=[%s]",
		#e.sword,
		#e.pick,
		#e.axe,
		#e.bare,
		#e.bot,
		e.spam,
		table.concat(fails, "; ")
	)
end

local C59_RATE_GAP = META.Remote.Gaps.Move_Stance + 0.05
local C59_SPEED_TOLERANCE = 0.01
local C59_HELD_OVERHANG = 0.75 -- studs his middle may pass the edge while the guard holds
local C59_HELD_DROP = 0.5 -- less than this and he is still on top
local C59_MIN_JUMP = 2 -- JumpHeight is 4.3
local C59_MIN_SLIDE = 1.5
local C59_MIN_BACK = 1.5
local C59_MIN_DROP = 2 -- the platform is one block, 3 studs
local C59_THROW_SLACK = 0.5 -- studs a blow's throw may differ between crouched and standing
local C59_MIN_RISE = 1 -- 26 studs/s up under this gravity is about 1.7
local c59Blocks: { string } = {}

local function clearC59Stage(p: Player)
	for _, key in c59Blocks do
		VoxelService.Remove(key)
	end
	table.clear(c59Blocks)
	p:SetAttribute("C59Stage", nil)
	p:SetAttribute("C59StageHalf", nil)
end

-- A platform one block high and three across, of real blocks on the real floor: its edge is the drop C59 walks off.
handlers.c59Stage = function()
	local p, match, bot = fightRefs()
	if not p then
		return { ok = false, error = "no harness match with @1 alive" }
	end
	clearC59Stage(p)
	local rootP = Participant.Root(p) :: BasePart
	local feet = CharacterRig.FeetY(p.Character) :: number
	local here = Grid.ToCell(Vector3.new(rootP.Position.X, feet - 1, rootP.Position.Z))
	local function roomAt(center: Vector3): boolean
		for dx = -2, 2 do
			for dz = -2, 2 do
				local floor = center + Vector3.new(dx, 0, dz)
				if not VoxelService.Get(floor) or VoxelService.Get(floor + Vector3.yAxis) then
					return false
				end
			end
		end
		return true
	end
	local center: Vector3? = nil
	for distance = 0, 8 do
		for _, dir in HORIZONTAL do
			if not center and roomAt(here + dir * distance) then
				center = here + dir * distance
			end
		end
	end
	if not center then
		return { ok = false, error = "no open floor" }
	end
	for dx = -1, 1 do
		for dz = -1, 1 do
			local cell = center + Vector3.new(dx, 1, dz)
			VoxelService.SetBlock(match.Arena, cell, "Wool")
			table.insert(c59Blocks, Grid.Key(cell))
		end
	end
	local top = Grid.Center(center + Vector3.yAxis)
	local stand = top + Vector3.new(0, Config.BLOCK / 2 + CharacterRig.RootCenterY() + 0.1, 0)
	p:SetAttribute("C59Stage", stand)
	p:SetAttribute("C59StageHalf", Config.BLOCK * 1.5)
	placeBot(bot, stand + Vector3.new(0, 0, Config.BLOCK * 3))
	return { ok = true, stand = tostring(stand) }
end

-- What a second rig shows: the attribute on a bot's character, which the server alone can set, and walking if asked.
handlers.c59BotStance = function(args)
	local p, _, bot = fightRefs()
	local character = bot and Participant.Character(bot)
	local humanoid = bot and Participant.Humanoid(bot)
	local rootP = p and Participant.Root(p)
	if not character or not humanoid or not rootP then
		return { ok = false, error = "no harness match with @1 alive" }
	end
	character:SetAttribute(Config.Stance.Attribute, args.stance)
	if args.walk then
		humanoid:MoveTo((Participant.Root(bot) :: BasePart).Position + Vector3.new(30, 0, 0))
	else
		humanoid:Move(Vector3.zero, false)
	end
	return { ok = true }
end

CHECKS.C59 = function()
	local e = clientEvidence.C59
	local crouched = clientEvidence.C59Crouch
	local sprinted = clientEvidence.C59Sprint
	if not Theme.Polish.Enabled then
		return result(false, POLISH_OFF)
	elseif not e then
		return noEvidence("C59")
	elseif not crouched then
		return noEvidence("C59Crouch")
	elseif not sprinted then
		return noEvidence("C59Sprint")
	end
	local p, _, bot = fightRefs()
	if not p then
		return result(false, "no harness match with @1 alive")
	end
	clearC59Stage(p)
	local fails: { string } = {}
	local function expect(label: string, have: any, want: any)
		if have ~= want then
			table.insert(
				fails,
				string.format("%s %s want %s", label, tostring(have), tostring(want))
			)
		end
	end
	-- The edge guard, in the client's own numbers.
	if e.noStage then
		table.insert(fails, "no stage")
	else
		if e.overhang > C59_HELD_OVERHANG or e.heldDrop > C59_HELD_DROP then
			table.insert(fails, string.format("not held %.2f %.2f", e.overhang, e.heldDrop))
		end
		if e.guardFrames < 1 then
			table.insert(fails, "guard never acted")
		end
		if e.jumpRise < C59_MIN_JUMP then
			table.insert(fails, string.format("jump %.2f", e.jumpRise))
		end
		if e.afterJumpDrop > C59_HELD_DROP then
			table.insert(fails, string.format("after jump %.2f", e.afterJumpDrop))
		end
		if math.abs(e.slideZ) < C59_MIN_SLIDE or e.slideDrop > C59_HELD_DROP then
			table.insert(fails, string.format("slide %.2f %.2f", e.slideZ, e.slideDrop))
		end
		if e.backX < C59_MIN_BACK then
			table.insert(fails, string.format("back %.2f", e.backX))
		end
		if
			math.abs(e.knockX - e.knockXStanding) > C59_THROW_SLACK
			or e.knockRise < C59_MIN_RISE
		then
			table.insert(
				fails,
				string.format(
					"knock %.2f against %.2f, rise %.2f",
					e.knockX,
					e.knockXStanding,
					e.knockRise
				)
			)
		end
		if e.pushedDrop < C59_MIN_DROP then
			table.insert(fails, string.format("pushed %.2f", e.pushedDrop))
		end
		if e.standingDrop < C59_MIN_DROP then
			table.insert(fails, string.format("control %.2f", e.standingDrop))
		end
	end
	-- A second rig.
	local botName = Participant.Name(bot)
	local function baseOf(list: any): string
		for name, base in list.bases do
			if string.find(name, botName, 1, true) then
				return base
			end
		end
		return "none"
	end
	expect("bot crouched", baseOf(crouched), "Crouch_Idle")
	expect("bot sprinting", baseOf(sprinted), "Sprint")
	local botCharacter = Participant.Character(bot) :: Model
	local botHumanoid = botCharacter:FindFirstChildOfClass("Humanoid") :: Humanoid
	botCharacter:SetAttribute(Config.Stance.Attribute, nil)
	botHumanoid:Move(Vector3.zero, false)
	-- The server's half, through the remote's own handler.
	local character = p.Character :: Model
	local humanoid = character:FindFirstChildOfClass("Humanoid") :: Humanoid
	local stance = Config.Stance
	local function ask(value: any)
		task.wait(C59_RATE_GAP)
		StanceService.Request(p, value)
	end
	local function near(label: string, want: number)
		if math.abs(humanoid.WalkSpeed - want) > C59_SPEED_TOLERANCE then
			table.insert(fails, string.format("%s %.2f want %.2f", label, humanoid.WalkSpeed, want))
		end
	end
	local function writer(speed: number)
		humanoid.WalkSpeed = speed
		task.wait()
	end
	ask("Walk")
	writer(Config.Character.WalkSpeed)
	near("walk", Config.Character.WalkSpeed)
	ask("Sprint")
	expect("attribute", character:GetAttribute(stance.Attribute), "Sprint")
	near("sprint", Config.Character.WalkSpeed * stance.SprintMult)
	ask("Crouch")
	near("crouch", Config.Character.WalkSpeed * stance.CrouchMult)
	-- LoadoutService puts the class speed back at a match spawn: the stance stays and multiplies it.
	LoadoutService.ApplySpawn({ Mode = { Id = "BedWars" }, Source = "live", Data = {} }, p)
	task.wait(C59_RATE_GAP)
	local profile = profileOf(p)
	local classRow = META.Classes.Rows[profile.Equipped.Class]
		or META.Classes.Rows[META.Profile.DefaultClass]
	local classSpeed = math.clamp(
		Config.Character.WalkSpeed + (classRow.Stats.WalkSpeed or 0),
		META.Loadout.WalkSpeedMin,
		META.Loadout.WalkSpeedMax
	)
	near("class crouch", classSpeed * stance.CrouchMult)
	ask("Sprint")
	near("class sprint", classSpeed * stance.SprintMult)
	ask("Walk")
	near("class walk", classSpeed)
	-- A plain class delta, and the clamps.
	writer(META.Loadout.WalkSpeedMax)
	ask("Sprint")
	near("fast sprint", META.Loadout.WalkSpeedMax * stance.SprintMult)
	ask("Walk")
	writer(stance.MaxSpeed * 2)
	ask("Sprint")
	near("clamp high", stance.MaxSpeed)
	ask("Walk")
	writer(1)
	ask("Crouch")
	near("clamp crouch", stance.MinSpeed)
	ask("Sprint")
	near("clamp sprint", META.Loadout.WalkSpeedMin)
	ask("Walk")
	writer(Config.Character.WalkSpeed)
	-- Refused: junk, and a second ask inside the gap.
	for _, junk in { "Fly", "sprint", "", 5, true, {}, Vector3.zero } do
		ask(junk)
		expect("junk", character:GetAttribute(stance.Attribute), "Walk")
	end
	near("after junk", Config.Character.WalkSpeed)
	ask("Sprint")
	StanceService.Request(p, "Crouch")
	expect("rate limit", character:GetAttribute(stance.Attribute), "Sprint")
	-- A bot never has it.
	expect("bot attribute", botCharacter:GetAttribute(stance.Attribute), nil)
	-- Dead: back to Walk, and asking is refused.
	humanoid.Health = 0
	task.wait()
	expect("dead", character:GetAttribute(stance.Attribute), "Walk")
	ask("Sprint")
	expect("dead asks", character:GetAttribute(stance.Attribute), "Walk")
	-- The hub: a new body at Walk and the plain speed.
	handlers.stop({})
	local deadline = os.clock() + BOT_RESPAWN_WAIT
	while
		os.clock() < deadline
		and (
			p:GetAttribute("Mode") ~= nil
			or p.Character == character
			or not Participant.Humanoid(p)
		)
	do
		task.wait(0.1)
	end
	local hubCharacter = p.Character
	local hubHumanoid = Participant.Humanoid(p)
	expect("hub moved", hubCharacter ~= character, true)
	if hubCharacter and hubHumanoid then
		task.wait(0.2)
		expect("hub attribute", hubCharacter:GetAttribute(stance.Attribute), "Walk")
		expect("hub speed", hubHumanoid.WalkSpeed, Config.Character.WalkSpeed)
	else
		table.insert(fails, "no hub character")
	end
	return result(
		#fails == 0,
		"overhang=%.2f heldDrop=%.2f guardFrames=%d jump=%.2f slide=%.2f back=%.2f knock=%.2f/%.2f pushed=%.2f control=%.2f class=%.1f failed=[%s]",
		e.overhang or -1,
		e.heldDrop or -1,
		e.guardFrames or -1,
		e.jumpRise or -1,
		e.slideZ or -1,
		e.backX or -1,
		e.knockX or -1,
		e.knockXStanding or -1,
		e.pushedDrop or -1,
		e.standingDrop or -1,
		classSpeed,
		table.concat(fails, "; ")
	)
end

-- The 5 actions over the 6 bases, through the real compose, and the same over the old one, which must fail.
CHECKS.C60 = function()
	local e = clientEvidence.C60
	if not Theme.Polish.Enabled then
		return result(false, POLISH_OFF)
	elseif not e then
		return noEvidence("C60")
	end
	local fails: { string } = {}
	if e.new.fails > 0 then
		table.insert(fails, "new: " .. table.concat(e.new.named, ","))
	end
	if e.old.fails == 0 then
		table.insert(fails, "the old compose passed, so this proves nothing")
	end
	if not e.live or e.live > e.liveTolerance then
		table.insert(fails, "live " .. tostring(e.live))
	end
	if not e.liveOld or e.liveOld <= e.liveTolerance then
		table.insert(fails, "live control " .. tostring(e.liveOld))
	end
	return result(
		#fails == 0,
		"combos=%d worstMove=%.4f worstLean=%.2f oldFails=%d oldMove=%.3f oldLean=%.1f live=%.3f liveOld=%.3f failed=[%s]",
		e.new.combos,
		e.new.worstMove,
		e.new.worstLean,
		e.old.fails,
		e.old.worstMove,
		e.old.worstLean,
		e.live or -1,
		e.liveOld or -1,
		table.concat(fails, "; ")
	)
end

local C61_LIMIT_DEG = 45 -- check_pack's TURN_LIMIT: Keeper_Hammer's blow is 41.7, and the rest is what fades add
local C61_MIN_SAMPLES = 300

CHECKS.C61 = function()
	local e = clientEvidence.C61
	local control = clientEvidence.C61Control
	local answer = clientEvidence.C61Answer
	if not Theme.Polish.Enabled then
		return result(false, POLISH_OFF)
	elseif not e then
		return noEvidence("C61")
	elseif not control then
		return noEvidence("C61Control")
	elseif not answer then
		return noEvidence("C61Answer")
	end
	local fails: { string } = {}
	if e.pending or e.noRig then
		table.insert(fails, "no sample")
	else
		if e.samples < C61_MIN_SAMPLES then
			table.insert(fails, "samples " .. e.samples)
		end
		if e.peak > C61_LIMIT_DEG then
			table.insert(fails, string.format("peak %.1f", e.peak))
		end
		for _, clip in { "Keeper_Wave", "Keeper_Beckon" } do
			if not table.find(e.started, clip) then
				table.insert(fails, "never played " .. clip)
			end
		end
	end
	if not control.peak or control.peak <= C61_LIMIT_DEG then
		table.insert(fails, "control peak " .. tostring(control.peak))
	end
	if not answer.new or not answer.old or answer.new >= answer.old then
		table.insert(
			fails,
			string.format("answer %s, old %s", tostring(answer.new), tostring(answer.old))
		)
	end
	return result(
		#fails == 0,
		"peak=%.1f at=%.2f clip=%s samples=%d slow=%d control=%.1f answer=%.1f oldAnswer=%.1f failed=[%s]",
		e.peak or -1,
		e.peakAt or -1,
		tostring(e.peakAction or e.peakBase),
		e.samples or 0,
		e.slow or 0,
		control.peak or -1,
		answer.new or -1,
		answer.old or -1,
		table.concat(fails, "; ")
	)
end

-- Shows, follows the hotbar, and leaves no parts behind on leaving, in the cutscene or on death.
CHECKS.C62 = function()
	local e = clientEvidence.C62
	local death = clientEvidence.C62Death
	local cut = clientEvidence.C62Cutscene
	if not Theme.Polish.Enabled then
		return result(false, POLISH_OFF)
	elseif not e then
		return noEvidence("C62")
	elseif not death then
		return noEvidence("C62Death")
	elseif not cut then
		return noEvidence("C62Cutscene")
	end
	local fails: { string } = {}
	local function empty(label: string, state: any)
		if state.shown or state.partCount > 0 or state.models > 0 then
			table.insert(fails, label .. " left parts")
		end
	end
	empty("third person", e.thirdPerson)
	empty("left", e.afterLeave)
	empty("cutscene", cut.inCutscene)
	empty("dead", death.whileDead)
	empty("after all", death.afterAll)
	if not e.shown or e.first.partCount < 1 then
		table.insert(fails, "never shown")
	end
	if e.first.item ~= e.selected then
		table.insert(
			fails,
			"item " .. tostring(e.first.item) .. " in hand " .. tostring(e.selected)
		)
	end
	if not e.followed then
		table.insert(fails, "did not follow to " .. tostring(e.otherId))
	end
	if e.swingMotion ~= "Swing" then
		table.insert(fails, "swing motion " .. tostring(e.swingMotion))
	end
	if not cut.tookOver then
		table.insert(fails, "the cutscene never took over")
	end
	if cut.crouchedFirst ~= "Crouch" or cut.stanceInCutscene ~= "Walk" then
		table.insert(
			fails,
			string.format(
				"stance %s then %s",
				tostring(cut.crouchedFirst),
				tostring(cut.stanceInCutscene)
			)
		)
	end
	if cut.attributeInCutscene ~= "Walk" then
		table.insert(fails, "attribute in cutscene " .. tostring(cut.attributeInCutscene))
	end
	if not cut.afterCutscene or not cut.afterAll then
		table.insert(fails, "not back after the cutscene")
	end
	for name, row in e.first.parts do
		if row.query or row.touch or row.collide or row.shadow or not row.anchored then
			table.insert(fails, name .. " flags")
		end
	end
	local arm = e.first.parts["Right Arm"]
	if not arm or arm.textures < 1 then
		table.insert(fails, "no skin on the arm")
	end
	return result(
		#fails == 0,
		"parts=%d item=%s followed=%s bodyHidden=%d/%d shownBody=[%s] ms=%.3f failed=[%s]",
		e.first.partCount,
		tostring(e.first.item),
		tostring(e.otherId),
		e.body.hidden,
		e.body.total,
		table.concat(e.body.shown, ","),
		e.first.ms,
		table.concat(fails, "; ")
	)
end

-- ─── C154: save format v4 (K3b) ────────────────────────────────────────────

-- roblox-architect-k3b-addendum.md, Gates and checks. Every reading is a pure StatsService._Test transform on a
-- deep copy of fixtures built at run time; nothing here touches a DataStore. R4 is a Release 2 save in the normal
-- form for this build (Pity from Crates.Order at 0, this season, no Lock), so normalize changes nothing but what a
-- mark names. R3v is what a Release 1 (v3) server saves back from R4: stamp 3 and the worn KitArt-only hat and trail
-- reset (F5), everything else as R4 holds it, the four v4 slots included (c154Old reads that on the v3 build). R3 is
-- a Release 1 save as live servers hold it: R3v without the four v4 slots. Test values, not tunables.
local C154_MARK_ATTRIBUTE = "SchemaMarks" -- on ServerStorage.VoxelTest: the C154 marks passed (0-5)
local C154_OLD_ATTRIBUTE = "C154Old" -- on ServerStorage.VoxelTest: c154Old's reading (boolean)
local C154_MARK_NAMES = { "Step", "Fresh", "Paths", "Keep", "Back" }
local C154_V3_SLOTS = {
	"Head",
	"NameColor",
	"Title",
	"Frame",
	"KillMessage",
	"DropTrail",
	"Cape",
	"Skin",
	"Hair",
	"Eyes",
}
local C154_V4_SLOTS = { "Outfit", "KillFx", "Aura", "WinFx" } -- MIGRATIONS[3]'s four (ask 53)
local C154_RELEASE1_RESETS = { "Head", "DropTrail" } -- R4's KitArt-only Head_AcornCap and Trail_Petals (F5)
local C154_CLASS = "Knight"
local C154_OWNED_CLASSES = { "Brawler", "Knight" }
local C154_OWNED: { string } = {
	"Outfit_Knight_SquiresGambeson",
	"Title_Squire",
	"ClassKit_Knight",
	"Head_ChampionHat",
	"Cape_Champion",
	"Bundle_Champion",
	"Head_AcornCap",
	"Trail_Petals",
	"KillFx_Confetti",
	"Aura_Fireflies",
	"WinFx_Confetti",
}
local C154_WORN: { [string]: string } = {
	Head = "Head_AcornCap",
	Title = "Title_Squire",
	DropTrail = "Trail_Petals",
	Cape = "Cape_Champion",
	Outfit = "Outfit_Knight_SquiresGambeson",
	KillFx = "KillFx_Confetti",
	Aura = "Aura_Fireflies",
	WinFx = "WinFx_Confetti",
}
local C154_SEEN = { "Brawler", "Knight", "Head_AcornCap" }
local C154_STORED_RECEIPT = "C154-R0"
local C154_STORED_RECEIPT_AT = 1794700000
local C154_RECEIPT = "C154-R1"
local C154_SECOND_RECEIPT = "C154-R2"
local C154_RECEIPT_GEMS = 10
local C154_RECEIPT_COSMETIC = "Cape_Red"
local C154_UNOWNED_OUTFIT = "Outfit_Brawler_ScrappersGi" -- Keep's control: a real Outfit row R4 does not own
local C154_NOT_A_TABLE = "C154-not-a-table" -- Step's v3 record whose Equipped is not a table

type C154Fixtures = { R4: Entry, R3v: Entry, R3: Entry }
type C154Mark = { pass: boolean, controlFailed: boolean, evidence: string }

local function c154Path(prefix: string, key: any): string
	return if prefix == "" then tostring(key) else prefix .. "." .. tostring(key)
end

-- Every leaf path where a and b differ: added, removed or changed. A leaf is a value that is not a table, or an
-- empty table. A key that is a table on one side lists that table's leaves, and the key itself too unless the other
-- side is nil. Sorted.
local function diffPaths(a: any, b: any): { string }
	local out: { string } = {}
	local function walk(x: any, y: any, prefix: string)
		local xIsTable, yIsTable = type(x) == "table", type(y) == "table"
		if not xIsTable and not yIsTable then
			if x ~= y then
				table.insert(out, prefix)
			end
			return
		end
		if xIsTable ~= yIsTable then
			local other = if xIsTable then y else x
			local only = if xIsTable then x else y
			if other ~= nil or next(only) == nil then
				table.insert(out, prefix)
			end
		end
		local xt: { [any]: any } = if xIsTable then x else {}
		local yt: { [any]: any } = if yIsTable then y else {}
		for key, value in xt do
			walk(value, yt[key], c154Path(prefix, key))
		end
		for key, value in yt do
			if xt[key] == nil then
				walk(nil, value, c154Path(prefix, key))
			end
		end
	end
	walk(a, b, "")
	table.sort(out)
	return out
end

local function pathsAre(have: { string }, want: { string }): boolean
	local sorted = table.clone(want)
	table.sort(sorted)
	if #have ~= #sorted then
		return false
	end
	for i, path in sorted do
		if have[i] ~= path then
			return false
		end
	end
	return true
end

local function showPaths(paths: { string }): string
	return "[" .. table.concat(paths, ",") .. "]"
end

local function slotPaths(slots: { string }): { string }
	local out: { string } = {}
	for _, slot in slots do
		table.insert(out, "Equipped." .. slot)
	end
	return out
end

local function withPaths(base: { string }, more: { string }): { string }
	local out = table.clone(base)
	table.move(more, 1, #more, #out + 1, out)
	return out
end

-- What MIGRATIONS[3] adds to R3: the stamp and the four slots.
local function stepPaths(): { string }
	return withPaths({ "SchemaVersion" }, slotPaths(C154_V4_SLOTS))
end

-- What a Release 1 (v3) server saves back from a v4 record (case (b)): stamp 3, the worn KitArt-only hat and trail
-- reset; everything else as it was, the four v4 slots included.
local function v3BackOf(record: Entry): Entry
	local out = deepCopy(record)
	out.SchemaVersion = C154_V3
	for _, slot in C154_RELEASE1_RESETS do
		out.Equipped[slot] = ""
	end
	return out
end

-- The stand-in step (Step's and Back's control): the four slots set to "" whatever they hold, and stamp 4.
local function overwriteStep(record: Entry): Entry
	local out = deepCopy(record)
	if type(out.Equipped) ~= "table" then
		out.Equipped = {}
	end
	for _, slot in C154_V4_SLOTS do
		out.Equipped[slot] = ""
	end
	out.SchemaVersion = C154_V4
	return out
end

local function c154Fixtures(): C154Fixtures
	local pity: { [string]: number } = {}
	for _, crate in META.Crates.Order do
		pity[crate] = 0
	end
	local equipped: { [string]: string } = { Class = C154_CLASS }
	for _, list in { C154_V3_SLOTS, C154_V4_SLOTS } do
		for _, slot in list do
			equipped[slot] = ""
		end
	end
	for slot, id in C154_WORN do
		equipped[slot] = id
	end
	local function set(ids: { string }): { [string]: boolean }
		local out: { [string]: boolean } = {}
		for _, id in ids do
			out[id] = true
		end
		return out
	end
	local season = StatsService.CurrentSeason()
	local r4: Entry = {
		SchemaVersion = C154_V4,
		Wins = 7,
		Kills = 42,
		HubGold = 4567,
		Gems = 123,
		Xp = 2000,
		LevelRewarded = 5,
		Matches = 30,
		FinalKills = 5,
		CrateOpens = 9,
		BestStreak = 4,
		CurrentStreak = 2,
		FastestWin = { Duels = 905 },
		Season = { Id = season, Kills = 6, BestStreak = 3, FastestDuels = 905 },
		Owned = { Classes = set(C154_OWNED_CLASSES), Cosmetics = set(C154_OWNED) },
		Equipped = equipped,
		Upgrades = { StartBlocks = 2 },
		Pity = pity,
		IndexClaimed = { Head = 1 },
		IndexSeen = set(C154_SEEN),
		WinBonus = { Banked = 2, Day = 0 },
		Daily = { Day = 0, BotGold = 0 },
		Receipts = { [C154_STORED_RECEIPT] = C154_STORED_RECEIPT_AT },
	}
	local r3v = v3BackOf(r4)
	local r3 = deepCopy(r3v)
	for _, slot in C154_V4_SLOTS do
		r3.Equipped[slot] = nil
	end
	return { R4 = r4, R3v = r3v, R3 = r3 }
end

-- A mark passes only when nothing failed and its control failed.
local function c154Mark(fails: { string }, controlFailed: boolean, detail: string): C154Mark
	local parts =
		{ detail, if controlFailed then "control failed as expected" else "CONTROL PASSED" }
	if #fails > 0 then
		table.insert(parts, "failed=[" .. table.concat(fails, "; ") .. "]")
	end
	return {
		pass = #fails == 0 and controlFailed,
		controlFailed = controlFailed,
		evidence = table.concat(parts, "; "),
	}
end

local function c154Safe(name: string, fn: () -> C154Mark): C154Mark
	local ok, out = pcall(fn)
	if ok then
		return out
	end
	return { pass = false, controlFailed = false, evidence = name .. " error: " .. tostring(out) }
end

-- Step: MIGRATIONS alone (MigrateOnly). R3 gains exactly the stamp and the four slots at "", R3v changes only its
-- stamp, a v3 record whose Equipped is not a table gets the four, and R4 runs no step.
local function c154Step(T: any): C154Mark
	local fx = c154Fixtures()
	local fails: { string } = {}
	-- The control first: the stand-in step on R3v must differ from the real step's output on the four slots.
	local real = T.MigrateOnly(fx.R3v)
	local controlPaths = diffPaths(real, overwriteStep(fx.R3v))
	local controlFailed = pathsAre(controlPaths, slotPaths(C154_V4_SLOTS))
	local fromR3 = T.MigrateOnly(fx.R3)
	local r3Paths = diffPaths(fx.R3, fromR3)
	if not pathsAre(r3Paths, stepPaths()) then
		table.insert(fails, "R3 " .. showPaths(r3Paths))
	end
	for _, slot in C154_V4_SLOTS do
		if fromR3.Equipped[slot] ~= "" then
			table.insert(fails, "R3 " .. slot .. " " .. tostring(fromR3.Equipped[slot]))
		end
	end
	local r3vPaths = diffPaths(fx.R3v, real)
	if not pathsAre(r3vPaths, { "SchemaVersion" }) then
		table.insert(fails, "R3v " .. showPaths(r3vPaths))
	end
	if fromR3.SchemaVersion ~= C154_V4 or real.SchemaVersion ~= C154_V4 then
		table.insert(
			fails,
			"stamp " .. tostring(fromR3.SchemaVersion) .. "/" .. tostring(real.SchemaVersion)
		)
	end
	local bare = deepCopy(fx.R3)
	bare.Equipped = C154_NOT_A_TABLE
	local fixed = T.MigrateOnly(bare)
	local fixedEquipped = fixed.Equipped
	local fixedKeys = 0
	if type(fixedEquipped) == "table" then
		for _ in fixedEquipped do
			fixedKeys += 1
		end
		for _, slot in C154_V4_SLOTS do
			if fixedEquipped[slot] ~= "" then
				fixedKeys = -1
			end
		end
	end
	if fixedKeys ~= #C154_V4_SLOTS or fixed.SchemaVersion ~= C154_V4 then
		table.insert(
			fails,
			"not a table: " .. tostring(fixedKeys) .. " keys v" .. tostring(fixed.SchemaVersion)
		)
	end
	local r4Paths = diffPaths(fx.R4, T.MigrateOnly(fx.R4))
	if #r4Paths > 0 then
		table.insert(fails, "R4 " .. showPaths(r4Paths))
	end
	return c154Mark(
		fails,
		controlFailed,
		string.format(
			"R3 %s, R3v %s, not a table %d keys v%s, R4 %s | control: overwrite differs on %s",
			showPaths(r3Paths),
			showPaths(r3vPaths),
			fixedKeys,
			tostring(fixed.SchemaVersion),
			showPaths(r4Paths),
			showPaths(controlPaths)
		)
	)
end

-- What a fresh v4 record should hold: stamp 4, and Equipped with exactly Class and every Meta.Slots key at "".
local function freshIssues(record: any): { string }
	if type(record) ~= "table" or type(record.Equipped) ~= "table" then
		return { "no Equipped" }
	end
	local issues: { string } = {}
	if record.SchemaVersion ~= C154_V4 then
		table.insert(issues, "SchemaVersion " .. tostring(record.SchemaVersion))
	end
	local equipped = record.Equipped
	local wanted: { [string]: boolean } = { Class = true }
	if type(equipped.Class) ~= "string" then
		table.insert(issues, "Equipped.Class missing")
	end
	for _, slot in META.Slots do
		wanted[slot] = true
		local value = equipped[slot]
		if value == nil then
			table.insert(issues, "Equipped." .. slot .. " missing")
		elseif value ~= "" then
			table.insert(issues, "Equipped." .. slot .. " " .. tostring(value))
		end
	end
	for key in equipped do
		if not wanted[key] then
			table.insert(issues, "Equipped." .. tostring(key) .. " extra")
		end
	end
	table.sort(issues)
	return issues
end

-- Fresh: a first load (Load(nil)) is a v4 record whose Equipped is exactly Class and Meta.Slots, which holds the four.
local function c154Fresh(T: any): C154Mark
	local fails: { string } = {}
	local status, fresh = T.Load(nil, os.time())
	if status ~= "ok" or type(fresh) ~= "table" then
		return c154Mark({ "Load(nil) " .. tostring(status) }, false, "no fresh record")
	end
	-- The control first: the comparator on a copy with Equipped.WinFx removed must report it.
	local broken = deepCopy(fresh)
	broken.Equipped.WinFx = nil
	local controlIssues = freshIssues(broken)
	local controlFailed = #controlIssues == 1 and controlIssues[1] == "Equipped.WinFx missing"
	local issues = freshIssues(fresh)
	for _, issue in issues do
		table.insert(fails, issue)
	end
	for _, slot in C154_V4_SLOTS do
		if not table.find(META.Slots, slot) then
			table.insert(fails, "Meta.Slots lacks " .. slot)
		end
	end
	return c154Mark(
		fails,
		controlFailed,
		string.format(
			"fresh v%s, Equipped Class + %d slots | control: %s",
			tostring(fresh.SchemaVersion),
			#META.Slots,
			table.concat(controlIssues, ",")
		)
	)
end

-- Paths: every save path on R3 adds Step's five paths and only what it should (load the lock, a save its op, a
-- receipt its grant and ledger entry), and a replayed receipt pays nothing.
local function c154Paths(T: any): C154Mark
	local fx = c154Fixtures()
	local fails: { string } = {}
	local step = stepPaths()
	local ops: { StatsService.Op } = {
		{ Op = "Add", Path = "Gems", Amount = C154_RECEIPT_GEMS },
		{ Op = "Own", Set = "Cosmetics", Id = C154_RECEIPT_COSMETIC },
	}
	local loadStatus, loaded = T.Load(fx.R3, os.time())
	local loadPaths = if loaded then diffPaths(fx.R3, loaded) else {}
	if
		loadStatus ~= "ok" or not pathsAre(loadPaths, withPaths(step, { "Lock.JobId", "Lock.At" }))
	then
		table.insert(fails, "load " .. tostring(loadStatus) .. " " .. showPaths(loadPaths))
	end
	local merged = T.Merge(fx.R3, { { Op = "Add", Path = "Gems", Amount = 1 } })
	local mergePaths = diffPaths(fx.R3, merged)
	if not pathsAre(mergePaths, withPaths(step, { "Gems" })) or merged.Gems ~= fx.R3.Gems + 1 then
		table.insert(fails, "merge " .. showPaths(mergePaths))
	end
	local grantStatus, granted = T.Receipt(fx.R3, C154_RECEIPT, ops)
	local grantPaths = if granted then diffPaths(fx.R3, granted) else {}
	local grantWant = withPaths(step, {
		"Gems",
		"Owned.Cosmetics." .. C154_RECEIPT_COSMETIC,
		"Receipts." .. C154_RECEIPT,
	})
	if
		grantStatus ~= "granted"
		or not granted
		or not pathsAre(grantPaths, grantWant)
		or granted.Gems ~= fx.R3.Gems + C154_RECEIPT_GEMS
	then
		table.insert(fails, "receipt " .. tostring(grantStatus) .. " " .. showPaths(grantPaths))
	end
	local replayStatus = if granted then T.Receipt(granted, C154_RECEIPT, ops) else "none"
	if replayStatus ~= "already" then
		table.insert(fails, "replay " .. tostring(replayStatus))
	end
	-- The control: a second purchase id over the granted record must pay again.
	local secondStatus: string, second: any = "none", nil
	if granted then
		secondStatus, second = T.Receipt(granted, C154_SECOND_RECEIPT, ops)
	end
	local secondGems = if second and granted then second.Gems - granted.Gems else 0
	local controlFailed = secondStatus == "granted" and secondGems == C154_RECEIPT_GEMS
	return c154Mark(
		fails,
		controlFailed,
		string.format(
			"load %d paths, merge %d, receipt %s %d, replay %s | control: %s %s +%d Gems",
			#loadPaths,
			#mergePaths,
			tostring(grantStatus),
			#grantPaths,
			tostring(replayStatus),
			C154_SECOND_RECEIPT,
			secondStatus,
			secondGems
		)
	)
end

-- Keep: Migrate (migrate and normalize) keeps R4 whole: the owned outfit, kill effect, aura and win effect, the
-- KitArt-only hat and trail, the Champion Cape and the Kit title.
local function c154Keep(T: any): C154Mark
	local fx = c154Fixtures()
	local fails: { string } = {}
	-- The control first: an outfit R4 does not own is reset by the slot rule, and the comparator reports it.
	local wrong = deepCopy(fx.R4)
	wrong.Equipped.Outfit = C154_UNOWNED_OUTFIT
	local wrongOut = T.Migrate(wrong)
	local controlPaths = diffPaths(wrong, wrongOut)
	local controlFailed = pathsAre(controlPaths, { "Equipped.Outfit" })
		and wrongOut.Equipped.Outfit == ""
	local kept = T.Migrate(fx.R4)
	local keepPaths = diffPaths(fx.R4, kept)
	if #keepPaths > 0 then
		table.insert(fails, "R4 " .. showPaths(keepPaths))
	end
	return c154Mark(
		fails,
		controlFailed,
		string.format(
			"R4 %s v%s | control: %s %s",
			showPaths(keepPaths),
			tostring(kept.SchemaVersion),
			C154_UNOWNED_OUTFIT,
			showPaths(controlPaths)
		)
	)
end

-- Back: a record a Release 1 server saved back (R3v) loads at v4 with everything R4 held, but the two documented
-- resets.
local function c154Back(T: any): C154Mark
	local fx = c154Fixtures()
	local fails: { string } = {}
	local resets = slotPaths(C154_RELEASE1_RESETS)
	-- The control first: the stand-in step, then Migrate, must be flagged (the four slots "" against R4).
	local overwritten = T.Migrate(overwriteStep(fx.R3v))
	local controlPaths = diffPaths(fx.R4, overwritten)
	local controlFailed = pathsAre(controlPaths, withPaths(resets, slotPaths(C154_V4_SLOTS)))
	local back = T.Migrate(fx.R3v)
	local backPaths = diffPaths(fx.R4, back)
	if not pathsAre(backPaths, resets) or back.SchemaVersion ~= C154_V4 then
		table.insert(fails, "R3v " .. showPaths(backPaths) .. " v" .. tostring(back.SchemaVersion))
	end
	return c154Mark(
		fails,
		controlFailed,
		string.format(
			"R3v against R4 %s v%s (R3v is the Release 1 output c154Old read at K3b-0) | control: %s",
			showPaths(backPaths),
			tostring(back.SchemaVersion),
			showPaths(controlPaths)
		)
	)
end

CHECKS.C154 = function()
	local folder = script.Parent
	local T: any = StatsService._Test
	if StatsService.SCHEMA_VERSION < C154_V4 or type(T.MigrateOnly) ~= "function" then
		folder:SetAttribute(C154_MARK_ATTRIBUTE, 0)
		return result(
			false,
			"C154 needs save format v4 (K3b): SCHEMA_VERSION %d, MigrateOnly %s",
			StatsService.SCHEMA_VERSION,
			type(T.MigrateOnly)
		)
	end
	if not Theme.KitArt.Enabled then
		folder:SetAttribute(C154_MARK_ATTRIBUTE, 0)
		return result(false, "C154 needs Theme.KitArt on: R4 wears KitArt-only rows")
	end
	local marks: { [string]: C154Mark } = {
		Step = c154Safe("Step", function()
			return c154Step(T)
		end),
		Fresh = c154Safe("Fresh", function()
			return c154Fresh(T)
		end),
		Paths = c154Safe("Paths", function()
			return c154Paths(T)
		end),
		Keep = c154Safe("Keep", function()
			return c154Keep(T)
		end),
		Back = c154Safe("Back", function()
			return c154Back(T)
		end),
	}
	local passed, controls = 0, 0
	local parts: { string } = {}
	for _, name in C154_MARK_NAMES do
		local m = marks[name]
		if m.pass then
			passed += 1
		end
		if m.controlFailed then
			controls += 1
		end
		table.insert(parts, name .. "=" .. (if m.pass then "pass" else "FAIL " .. m.evidence))
	end
	folder:SetAttribute(C154_MARK_ATTRIBUTE, passed)
	return result(
		passed == #C154_MARK_NAMES,
		"SchemaMarks %d of %d; controls=%d/%d failed as expected; %s",
		passed,
		#C154_MARK_NAMES,
		controls,
		#C154_MARK_NAMES,
		table.concat(parts, " | ")
	)
end

-- c154Old (step K3b-0, the live-parity boot: the v3 build with Theme.KitArt off, as live v620 runs): what a Release 1
-- server's Migrate makes of a Release 2 save. It must equal R3v exactly: stamp 3, the four v4 slots as written, Head
-- and DropTrail "", every owned id, currency, receipt and Index entry kept. Control: a stand-in rule that keeps Head
-- must be flagged. Writes C154Old (boolean) on ServerStorage.VoxelTest; refuses on any other build.
handlers.c154Old = function()
	local folder = script.Parent
	folder:SetAttribute(C154_OLD_ATTRIBUTE, nil)
	local version = StatsService.SCHEMA_VERSION
	local kitArt = Theme.KitArt.Enabled
	if version ~= C154_V3 or kitArt ~= false then
		return {
			ok = false,
			error = "c154Old reads the v3 build with Theme.KitArt off (step K3b-0) only",
			version = version,
			kitArt = kitArt,
		}
	end
	local fx = c154Fixtures()
	local out = StatsService._Test.Migrate(fx.R4)
	local diff = diffPaths(fx.R3v, out)
	-- The control: what a rule that kept the worn hat would save; the comparator must report Equipped.Head.
	local keepsHead = deepCopy(fx.R3v)
	keepsHead.Equipped.Head = fx.R4.Equipped.Head
	local flagged = pathsAre(diffPaths(keepsHead, out), { "Equipped.Head" })
	local pass = #diff == 0 and flagged
	folder:SetAttribute(C154_OLD_ATTRIBUTE, pass)
	return {
		ok = true,
		pass = pass,
		version = version,
		kitArt = kitArt,
		diff = diff,
		control = { flagged = flagged },
	}
end

-- Every meta check ends by taking a new baseline (see the header).
local wrapped: { [string]: (any) -> CheckResult } = {}
for id, fn in CHECKS do
	wrapped[id] = function(record: any): CheckResult
		local ok, r = pcall(fn, record)
		mark()
		if not ok then
			return { pass = false, evidence = "check error: " .. tostring(r) }
		end
		return r
	end
end

-- ─── Event capture ─────────────────────────────────────────────────────────

local function subscribe()
	MatchEvents.Connect("ProfileOps", function(e)
		table.insert(opsLog, { player = e.player, reason = e.reason, count = #e.ops })
	end)
	MatchEvents.Connect("MetaResult", function(e)
		table.insert(resultLog, { player = e.player, kind = e.kind, data = e.data })
	end)
	MatchEvents.Connect("Reward", function(e)
		table.insert(rewardLog, {
			player = e.player,
			matchId = e.matchId,
			modeId = e.input.modeId,
			input = e.input,
			result = e.result,
			summary = e.summary,
		})
	end)
	MatchEvents.Connect("MatchStarted", function(e)
		local match = e.match
		if not RewardService.MatchHasMeta(match) then
			return
		end
		local p = player()
		local profile = profileOf(p)
		if p and profile then
			local day = os.time() // 86400
			matchSnapshots[match.Id] = {
				HubGold = profile.HubGold,
				banked = profile.WinBonus.Banked,
				botGoldToday = if profile.Daily.Day == day then profile.Daily.BotGold else 0,
			}
		end
	end)
end

function MetaHarness.Init()
	assertStudio()
	if initialized then
		return
	end
	initialized = true
	local merged =
		BotHarness.Extend({ checkIds = CHECK_IDS, checks = wrapped, handlers = handlers })
	handlers = merged
	subscribe()
	if Theme.Polish.Enabled then
		(require(script.Parent:WaitForChild("TrainingHarness")) :: any).Init({
			Evidence = clientEvidence,
			Mark = mark,
		});
		(require(script.Parent:WaitForChild("AudioHarness")) :: any).Init({
			Evidence = clientEvidence,
			Mark = mark,
		});
		(require(script.Parent:WaitForChild("WorldHarness")) :: any).Init({
			Evidence = clientEvidence,
			Mark = mark,
		});
		(require(script.Parent:WaitForChild("ArenaHarness")) :: any).Init({
			Evidence = clientEvidence,
			Mark = mark,
		})
	end
	(require(script.Parent:WaitForChild("GearHarness")) :: any).Init({
		Evidence = clientEvidence,
		Mark = mark,
	})
	local kitHarness = script.Parent:FindFirstChild("KitHarness")
	if kitHarness and kitHarness:IsA("ModuleScript") then
		local kitStarted, kitError = pcall(function()
			(require(kitHarness) :: any).Init({
				Evidence = clientEvidence,
				Mark = mark,
			})
		end)
		if not kitStarted then
			warn("[MetaHarness] KitHarness failed to start", kitError)
		end
	else
		warn("[MetaHarness] KitHarness is missing; C150 is not registered")
	end
	local kitArt = script.Parent:FindFirstChild("KitArtHarness")
	if kitArt and kitArt:IsA("ModuleScript") then
		local kitArtStarted, kitArtError = pcall(function()
			(require(kitArt) :: any).Init({
				Evidence = clientEvidence,
				Mark = mark,
			})
		end)
		if not kitArtStarted then
			warn("[MetaHarness] KitArtHarness failed to start", kitArtError)
		end
	end
	local wardrobe = script.Parent:FindFirstChild("WardrobeHarness")
	if wardrobe and wardrobe:IsA("ModuleScript") then
		local wardrobeStarted, wardrobeError = pcall(function()
			(require(wardrobe) :: any).Init({
				Evidence = clientEvidence,
				Mark = mark,
			})
		end)
		if not wardrobeStarted then
			warn("[MetaHarness] WardrobeHarness failed to start", wardrobeError)
		end
	end
	local wear = script.Parent:FindFirstChild("WearHarness")
	if wear and wear:IsA("ModuleScript") then
		local wearStarted, wearError = pcall(function()
			(require(wear) :: any).Init({
				Evidence = clientEvidence,
				Mark = mark,
			})
		end)
		if not wearStarted then
			warn("[MetaHarness] WearHarness failed to start", wearError)
		end
	end
	local feel = script.Parent:FindFirstChild("FeelHarness")
	if feel and feel:IsA("ModuleScript") then
		local feelStarted, feelError = pcall(function()
			(require(feel) :: any).Init({
				Evidence = clientEvidence,
				Mark = mark,
			})
		end)
		if not feelStarted then
			warn("[MetaHarness] FeelHarness failed to start", feelError)
		end
	end
	local fx = script.Parent:FindFirstChild("FxHarness")
	if fx and fx:IsA("ModuleScript") then
		local fxStarted, fxError = pcall(function()
			(require(fx) :: any).Init({
				Evidence = clientEvidence,
				Mark = mark,
			})
		end)
		if not fxStarted then
			warn("[MetaHarness] FxHarness failed to start", fxError)
		end
	end
	local loot = script.Parent:FindFirstChild("LootHarness")
	if loot and loot:IsA("ModuleScript") then
		local lootStarted, lootError = pcall(function()
			(require(loot) :: any).Init({
				Evidence = clientEvidence,
				Mark = mark,
			})
		end)
		if not lootStarted then
			warn("[MetaHarness] LootHarness failed to start", lootError)
		end
	end
	local gameplay = script.Parent:FindFirstChild("GameplayHarness")
	if gameplay and gameplay:IsA("ModuleScript") then
		local gameplayStarted, gameplayError = pcall(function()
			(require(gameplay) :: any).Init({
				Evidence = clientEvidence,
				Mark = mark,
			})
		end)
		if not gameplayStarted then
			warn("[MetaHarness] GameplayHarness failed to start", gameplayError)
		end
	end
	local loop = script.Parent:FindFirstChild("LoopHarness")
	if loop and loop:IsA("ModuleScript") then
		local loopStarted, loopError = pcall(function()
			(require(loop) :: any).Init({
				Evidence = clientEvidence,
				Mark = mark,
			})
		end)
		if not loopStarted then
			warn("[MetaHarness] LoopHarness failed to start", loopError)
		end
	end
	local loadHarness = script.Parent:FindFirstChild("LoadHarness")
	if loadHarness and loadHarness:IsA("ModuleScript") then
		local loadStarted, loadError = pcall(function()
			(require(loadHarness) :: any).Init({
				Evidence = clientEvidence,
				Mark = mark,
			})
		end)
		if not loadStarted then
			warn("[MetaHarness] LoadHarness failed to start", loadError)
		end
	end
	local mapHarness = script.Parent:FindFirstChild("MapHarness")
	if mapHarness and mapHarness:IsA("ModuleScript") then
		local mapStarted, mapError = pcall(function()
			(require(mapHarness) :: any).Init({
				Evidence = clientEvidence,
				Mark = mark,
			})
		end)
		if not mapStarted then
			warn("[MetaHarness] MapHarness failed to start", mapError)
		end
	end
	Players.PlayerAdded:Connect(watchFirstLife)
	for _, p in Players:GetPlayers() do
		watchFirstLife(p)
	end
	mark()
	print("[MetaHarness] ready (Studio only)")
end

return MetaHarness
