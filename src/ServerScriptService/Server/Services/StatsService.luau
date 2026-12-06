--!strict
--[[
	StatsService
	============
	Owns the saved player profile (SCHEMA_VERSION 4): lifetime Wins/Kills on the
	player list plus the hub account (Gold, Gems, XP, classes, cosmetics,
	upgrades, crates pity, Index, season stats, receipt ledger).

	Writes are ops, never a whole-profile overwrite, so replaying them over
	whatever another server stored is always correct:
	  Add    { Op = "Add", Path, Amount }        currencies and counters
	  Own    { Op = "Own", Set, Id }              union into Owned.Classes / Owned.Cosmetics / IndexSeen
	  Max    { Op = "Max", Path, Value }          upgrade levels, BestStreak, LevelRewarded, IndexClaimed.<page>
	  Min    { Op = "Min", Path, Value }          FastestWin.<mode> (0 = none)
	  Set    { Op = "Set", Path, Value }          Equipped, CurrentStreak, Pity, WinBonus, Daily
	  Season { Op = "Season", Kind = "Add"|"Max"|"Min", Field, Value, SeasonId }
	Apply() changes the in-memory profile at once and queues the ops; a save
	runs one UpdateAsync that applies the queued ops to the stored record and
	clears only what it applied. Spending is protected by a session lock in the
	record (Lock = { JobId, At }) claimed at load, refreshed by autosave and
	released on leave. Until a profile loads, spends and equips are refused
	(IsLoaded) and Set ops are dropped (they would be derived from defaults).
	Studio without DataStore access gets an in-memory profile (Persistent false).

	Saved record (SCHEMA_VERSION 4):
	  SchemaVersion, Wins, Kills, HubGold, Gems, Xp, LevelRewarded, Matches,
	  FinalKills, CrateOpens, BestStreak, CurrentStreak, FastestWin {[mode]: tenths},
	  Season { Id, Kills, BestStreak, FastestDuels }, Owned { Classes, Cosmetics },
	  Equipped { Class, Head, NameColor, Title, Frame, KillMessage, DropTrail, Cape,
	             Skin, Hair, Eyes, Outfit, KillFx, Aura, WinFx },
	  Upgrades {[id]: level}, Pity { Wood, Gem }, IndexClaimed {[page]: tier},
	  IndexSeen {[id]: true}, WinBonus { Banked, Day }, Daily { Day, BotGold },
	  Receipts {[purchaseId]: unix}, Lock { JobId, At }?
	Version 1 was { SchemaVersion = 1, Wins, Kills }; version 0 the same without
	the stamp. MIGRATIONS[1] adds every v2 field at its default; MIGRATIONS[2]
	adds the look slots Equipped.Skin/Hair/Eyes = "" (= Config.Meta.Character
	.DefaultLook). MIGRATIONS[3] (Release 2, Aiden's ask 53) adds
	Equipped.Outfit/KillFx/Aura/WinFx = "" where absent and never overwrites one:
	a Release 1 (v3) server that loads a v4 record runs no step, keeps those four
	(its Meta.Slots lacks them) and stamps 3, and the next v4 load keeps what they
	hold. Look rows are Free: equipped without being owned, never saved
	into Owned. PeekLook(userId) reads another player's look for a statue
	(memory, else one budgeted read-only GetAsync, cached per season).
]]

local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Net = require(Shared:WaitForChild("Net"))
local Progression = require(Shared:WaitForChild("Progression"))
local MatchEvents = require(script.Parent:WaitForChild("MatchEvents"))
local RateLimiter = require(script.Parent.Parent:WaitForChild("RateLimiter"))

local SCHEMA_VERSION = 4
-- MIGRATIONS[3]'s slots (save format v4, Release 2, Aiden's ask 53). A fixed list, not
-- Meta.Slots: a step records what its version added, whatever a switch says later.
local V4_EQUIPPED_SLOTS = { "Outfit", "KillFx", "Aura", "WinFx" }
local META = Config.Meta
local PROFILE = META.Profile
local RETRY_ATTEMPTS = Config.Stats.RetryAttempts
local RETRY_BASE_SECONDS = Config.Stats.RetryBaseSeconds
local SHUTDOWN_WAIT_SECONDS = Config.Stats.ShutdownWaitSeconds
local SHUTDOWN_POLL_SECONDS = 0.1
local SAVE_WAIT_POLL_SECONDS = 0.1
local LEADERSTATS = { "Wins", "Kills" }
local CURRENCIES = { "HubGold", "Gems" }
local JOB_ID = if game.JobId ~= "" then game.JobId else "studio-" .. HttpService:GenerateGUID(false)

-- Which paths each op kind may touch. "Parent.*" allows any child key.
local FIELDS: { [string]: { [string]: boolean } } = {
	Add = {
		Wins = true,
		Kills = true,
		HubGold = true,
		Gems = true,
		Xp = true,
		Matches = true,
		FinalKills = true,
		CrateOpens = true,
	},
	Max = {
		BestStreak = true,
		LevelRewarded = true,
		["Upgrades.*"] = true,
		["IndexClaimed.*"] = true,
	},
	Min = { ["FastestWin.*"] = true },
	Set = {
		CurrentStreak = true,
		["Equipped.*"] = true,
		["Pity.*"] = true,
		["WinBonus.Banked"] = true,
		["WinBonus.Day"] = true,
		["Daily.Day"] = true,
		["Daily.BotGold"] = true,
	},
	Own = { Classes = true, Cosmetics = true, IndexSeen = true },
	Season = { Kills = true, BestStreak = true, FastestDuels = true },
}

export type Op = { [string]: any }
export type Profile = { [string]: any }
type Pending = {
	Add: { [string]: number },
	Own: { [string]: { [string]: boolean } },
	Max: { [string]: number },
	Min: { [string]: number },
	Set: { [string]: any },
	Season: {
		Id: number,
		Add: { [string]: number },
		Max: { [string]: number },
		Min: { [string]: number },
	}?,
}
type Session = {
	Profile: Profile,
	Pending: Pending,
	Loaded: boolean,
	Persistent: boolean,
	SyncQueued: boolean,
	Leaving: boolean,
	Saving: boolean,
}

local StatsService = {}
StatsService.SCHEMA_VERSION = SCHEMA_VERSION

local store: DataStore? = nil
local testStore: any = nil -- Studio-only stand-in store for the save-race test
local storeResolved = false
local sessions: { [Player]: Session } = {}
local inFlight = 0
local changedListeners: { (Player, string) -> () } = {}
local savedListeners: { (Player, Profile) -> () } = {}
local viewFields: { [string]: (Player) -> any } = {}
local syncRemote = Net.Get("Profile_Sync")
local resultRemote = Net.Get("Meta_Result")

-- ─── Pure helpers ──────────────────────────────────────────────────────────

local function isNumber(v: any): boolean
	return type(v) == "number" and v == v and math.abs(v) ~= math.huge
end

local function num(v: any, default: number): number
	return if isNumber(v) then v else default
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

local function today(): number
	return Progression.Day(os.time())
end

function StatsService.CurrentSeason(): number
	return Progression.SeasonAt(os.time())
end

local function emptyPending(): Pending
	return { Add = {}, Own = {}, Max = {}, Min = {}, Set = {}, Season = nil }
end

local function defaultProfile(): Profile
	local equipped: { [string]: string } = { Class = PROFILE.DefaultClass }
	for _, slot in META.Slots do
		equipped[slot] = ""
	end
	return {
		SchemaVersion = SCHEMA_VERSION,
		Wins = 0,
		Kills = 0,
		HubGold = 0,
		Gems = 0,
		Xp = 0,
		LevelRewarded = 1,
		Matches = 0,
		FinalKills = 0,
		CrateOpens = 0,
		BestStreak = 0,
		CurrentStreak = 0,
		FastestWin = {},
		Season = { Id = StatsService.CurrentSeason(), Kills = 0, BestStreak = 0, FastestDuels = 0 },
		Owned = { Classes = { [PROFILE.DefaultClass] = true }, Cosmetics = {} },
		Equipped = equipped,
		Upgrades = {},
		Pity = { Wood = 0, Gem = 0 },
		IndexClaimed = {},
		IndexSeen = { [PROFILE.DefaultClass] = true },
		WinBonus = { Banked = META.Rewards.WinBonusStartBanked, Day = 0 },
		Daily = { Day = 0, BotGold = 0 },
		Receipts = {},
	}
end

local MIGRATIONS: { [number]: (Profile) -> Profile } = {
	-- v0 had no stamp and the same Wins/Kills shape.
	[0] = function(data)
		data.SchemaVersion = 1
		return data
	end,
	-- v1 -> v2: keep Wins/Kills (and any unknown keys), add every v2 field.
	[1] = function(data)
		local fresh = defaultProfile()
		for k, v in fresh do
			if data[k] == nil then
				data[k] = v
			end
		end
		data.SchemaVersion = 2
		return data
	end,
	-- v2 -> v3: the look slots (empty = default look); every other key is kept.
	[2] = function(data)
		local equipped = data.Equipped
		if type(equipped) ~= "table" then
			equipped = {}
			data.Equipped = equipped
		end
		for _, slot in META.Cosmetics.LookSlots do
			if equipped[slot] == nil then
				equipped[slot] = ""
			end
		end
		data.SchemaVersion = 3
		return data
	end,
	-- v3 -> v4: the four wardrobe slots, "" where absent. Only where nil: a v4 record that a
	-- Release 1 (v3) server saved back still carries them (its normalize reads Meta.Slots only)
	-- and keeps what they hold.
	[3] = function(data)
		local equipped = data.Equipped
		if type(equipped) ~= "table" then
			equipped = {}
			data.Equipped = equipped
		end
		for _, slot in V4_EQUIPPED_SLOTS do
			if equipped[slot] == nil then
				equipped[slot] = ""
			end
		end
		data.SchemaVersion = 4
		return data
	end,
}

local function migrate(data: Profile): Profile
	local version = if type(data.SchemaVersion) == "number" then data.SchemaVersion else 0
	while version < SCHEMA_VERSION do
		local step = MIGRATIONS[version]
		if not step then
			break
		end
		data = step(data)
		version += 1
	end
	return data
end

local function tableField(data: Profile, key: string, fallback: any): { [string]: any }
	local value = data[key]
	if type(value) ~= "table" then
		value = deepCopy(fallback)
		data[key] = value
	end
	return value
end

-- Keeps every well-formed owned id, known to Config or not: an id whose row
-- is missing today (renamed, retired, a bad deploy) must survive the next
-- save, because ownership is never re-derivable. Only junk entries go.
local function idSet(t: { [string]: any })
	for id, v in t do
		if type(id) ~= "string" or v ~= true then
			t[id] = nil
		end
	end
end

local function isClass(id: string): boolean
	return META.Classes.Rows[id] ~= nil
end

-- Coerces every field to its type, clamps currencies, keeps every owned id
-- and resets equipped ids that are not owned. Unknown top-level keys stay.
local function normalize(data: Profile): Profile
	local fresh = defaultProfile()
	for _, key in
		{
			"Wins",
			"Kills",
			"HubGold",
			"Gems",
			"Xp",
			"LevelRewarded",
			"Matches",
			"FinalKills",
			"CrateOpens",
			"BestStreak",
			"CurrentStreak",
		}
	do
		data[key] = math.floor(num(data[key], fresh[key]))
	end
	for _, key in CURRENCIES do
		data[key] = math.max(0, data[key])
	end
	data.LevelRewarded = math.max(1, data.LevelRewarded)
	data.SchemaVersion = SCHEMA_VERSION

	local season = tableField(data, "Season", fresh.Season)
	for _, key in { "Id", "Kills", "BestStreak", "FastestDuels" } do
		season[key] = num(season[key], fresh.Season[key])
	end
	local owned = tableField(data, "Owned", fresh.Owned)
	local classes = tableField(owned, "Classes", fresh.Owned.Classes)
	local cosmetics = tableField(owned, "Cosmetics", {})
	idSet(classes)
	classes[PROFILE.DefaultClass] = true
	idSet(cosmetics)
	local seen = tableField(data, "IndexSeen", fresh.IndexSeen)
	idSet(seen)

	local equipped = tableField(data, "Equipped", fresh.Equipped)
	if
		type(equipped.Class) ~= "string"
		or not classes[equipped.Class]
		or not isClass(equipped.Class)
	then
		equipped.Class = PROFILE.DefaultClass
	end
	for _, slot in META.Slots do
		local id = equipped[slot]
		local row = if type(id) == "string" then META.Cosmetics.Rows[id] else nil
		if not row or row.Slot ~= slot or not (cosmetics[id] or row.Free == true) then
			equipped[slot] = ""
		end
	end

	for _, key in { "FastestWin", "Upgrades", "IndexClaimed" } do
		local t = tableField(data, key, {})
		for k, v in t do
			if type(k) ~= "string" or not isNumber(v) then
				t[k] = nil
			end
		end
	end
	local pity = tableField(data, "Pity", fresh.Pity)
	for _, crate in META.Crates.Order do
		pity[crate] = math.max(0, math.floor(num(pity[crate], 0)))
	end
	local bonus = tableField(data, "WinBonus", fresh.WinBonus)
	bonus.Banked = math.clamp(math.floor(num(bonus.Banked, 0)), 0, META.Rewards.WinBonusBankCap)
	bonus.Day = num(bonus.Day, 0)
	local daily = tableField(data, "Daily", fresh.Daily)
	daily.Day = num(daily.Day, 0)
	daily.BotGold = math.max(0, num(daily.BotGold, 0))
	tableField(data, "Receipts", {})
	if data.Lock ~= nil and type(data.Lock) ~= "table" then
		data.Lock = nil
	end
	return data
end

-- Path "A" or "A.b" -> parent table and key (creating the parent table).
local function resolve(data: Profile, path: string): ({ [string]: any }, string)
	local head, tail = string.match(path, "^([^%.]+)%.(.+)$")
	if head and tail then
		local parent = data[head]
		if type(parent) ~= "table" then
			parent = {}
			data[head] = parent
		end
		return parent, tail
	end
	return data, path
end

local function allowed(kind: string, path: string): boolean
	local list = FIELDS[kind]
	if not list then
		return false
	end
	if list[path] then
		return true
	end
	local head = string.match(path, "^([^%.]+)%.[^%.]+$")
	return head ~= nil and list[head .. ".*"] == true
end

local function validOp(op: Op): boolean
	if type(op) ~= "table" then
		return false
	end
	local kind = op.Op
	if kind == "Add" then
		return type(op.Path) == "string" and allowed("Add", op.Path) and isNumber(op.Amount)
	elseif kind == "Max" or kind == "Min" then
		return type(op.Path) == "string" and allowed(kind, op.Path) and isNumber(op.Value)
	elseif kind == "Set" then
		local v = op.Value
		return type(op.Path) == "string"
			and allowed("Set", op.Path)
			and (isNumber(v) or type(v) == "string")
	elseif kind == "Own" then
		return type(op.Set) == "string" and allowed("Own", op.Set) and type(op.Id) == "string"
	elseif kind == "Season" then
		return (op.Kind == "Add" or op.Kind == "Max" or op.Kind == "Min")
			and type(op.Field) == "string"
			and allowed("Season", op.Field)
			and isNumber(op.Value)
			and isNumber(op.SeasonId)
	end
	return false
end

-- Merges one op into a pending set (sum, union, max, min, last write).
local function mergeOp(p: Pending, op: Op)
	local kind = op.Op
	if kind == "Add" then
		p.Add[op.Path] = (p.Add[op.Path] or 0) + op.Amount
	elseif kind == "Own" then
		local set = p.Own[op.Set]
		if not set then
			set = {}
			p.Own[op.Set] = set
		end
		set[op.Id] = true
	elseif kind == "Max" then
		local cur = p.Max[op.Path]
		p.Max[op.Path] = if cur then math.max(cur, op.Value) else op.Value
	elseif kind == "Min" then
		local cur = p.Min[op.Path]
		p.Min[op.Path] = if cur then math.min(cur, op.Value) else op.Value
	elseif kind == "Set" then
		p.Set[op.Path] = op.Value
	elseif kind == "Season" then
		local s = p.Season
		if not s or op.SeasonId > s.Id then
			s = { Id = op.SeasonId, Add = {}, Max = {}, Min = {} }
			p.Season = s
		end
		if not s or op.SeasonId < s.Id then
			return
		end
		local bucket = (s :: any)[op.Kind] :: { [string]: number }
		local cur = bucket[op.Field]
		if op.Kind == "Add" then
			bucket[op.Field] = (cur or 0) + op.Value
		elseif op.Kind == "Max" then
			bucket[op.Field] = if cur then math.max(cur, op.Value) else op.Value
		else
			bucket[op.Field] = if cur then math.min(cur, op.Value) else op.Value
		end
	end
end

local OWN_TARGET: { [string]: (Profile) -> { [string]: any } } = {
	Classes = function(data)
		return data.Owned.Classes
	end,
	Cosmetics = function(data)
		return data.Owned.Cosmetics
	end,
	IndexSeen = function(data)
		return data.IndexSeen
	end,
}

-- Applies a pending set to a (normalized) record in the documented order:
-- Season, Add, Own, Max, Min, Set, then clamps currencies at >= 0.
local function applyPending(data: Profile, p: Pending): Profile
	local s = p.Season
	if s then
		local season = data.Season
		if s.Id > season.Id then
			season = { Id = s.Id, Kills = 0, BestStreak = 0, FastestDuels = 0 }
			data.Season = season
		end
		if s.Id == season.Id then
			for field, amount in s.Add do
				season[field] = num(season[field], 0) + amount
			end
			for field, value in s.Max do
				season[field] = math.max(num(season[field], 0), value)
			end
			for field, value in s.Min do
				local cur = num(season[field], 0)
				season[field] = if cur > 0 then math.min(cur, value) else value
			end
		end
	end
	for path, amount in p.Add do
		local parent, key = resolve(data, path)
		parent[key] = num(parent[key], 0) + amount
	end
	for set, ids in p.Own do
		local target = OWN_TARGET[set]
		if target then
			local t = target(data)
			for id in ids do
				t[id] = true
			end
		end
	end
	for path, value in p.Max do
		local parent, key = resolve(data, path)
		parent[key] = math.max(num(parent[key], 0), value)
	end
	for path, value in p.Min do
		local parent, key = resolve(data, path)
		local cur = num(parent[key], 0)
		parent[key] = if cur > 0 then math.min(cur, value) else value
	end
	for path, value in p.Set do
		local parent, key = resolve(data, path)
		parent[key] = value
	end
	for _, key in CURRENCIES do
		data[key] = math.max(0, num(data[key], 0))
	end
	return data
end

-- Removes from `live` what `applied` (a snapshot of it) wrote.
local function subtractPending(live: Pending, applied: Pending)
	for path, amount in applied.Add do
		local left = (live.Add[path] or 0) - amount
		live.Add[path] = if left ~= 0 then left else nil
	end
	for set, ids in applied.Own do
		local liveSet = live.Own[set]
		if liveSet then
			for id in ids do
				liveSet[id] = nil
			end
			if next(liveSet) == nil then
				live.Own[set] = nil
			end
		end
	end
	for _, kind in { "Max", "Min", "Set" } do
		local a = (applied :: any)[kind] :: { [string]: any }
		local l = (live :: any)[kind] :: { [string]: any }
		for path, value in a do
			if l[path] == value then
				l[path] = nil
			end
		end
	end
	local a, l = applied.Season, live.Season
	if a and l and a.Id == l.Id then
		for field, amount in a.Add do
			local left = (l.Add[field] or 0) - amount
			l.Add[field] = if left ~= 0 then left else nil
		end
		for _, kind in { "Max", "Min" } do
			local ab = (a :: any)[kind] :: { [string]: number }
			local lb = (l :: any)[kind] :: { [string]: number }
			for field, value in ab do
				if lb[field] == value then
					lb[field] = nil
				end
			end
		end
		if next(l.Add) == nil and next(l.Max) == nil and next(l.Min) == nil then
			live.Season = nil
		end
	end
end

local function pendingEmpty(p: Pending): boolean
	return next(p.Add) == nil
		and next(p.Own) == nil
		and next(p.Max) == nil
		and next(p.Min) == nil
		and next(p.Set) == nil
		and p.Season == nil
end

local function toPending(ops: { Op }): Pending
	local p = emptyPending()
	for _, op in ops do
		mergeOp(p, op)
	end
	return p
end

local function lockIsForeign(data: Profile, now: number): boolean
	local lock = data.Lock
	return type(lock) == "table"
		and lock.JobId ~= JOB_ID
		and isNumber(lock.At)
		and now - lock.At < PROFILE.LockStaleSeconds
end

-- Load transform: returns ("locked", nil) to write nothing, else ("ok", record).
local function loadTransform(old: any, now: number, steal: boolean): (string, Profile?)
	local data: Profile = if type(old) == "table" then old else defaultProfile()
	if not steal and lockIsForeign(data, now) then
		return "locked", nil
	end
	data = normalize(migrate(data))
	data.Lock = { JobId = JOB_ID, At = now }
	return "ok", data
end

local function saveTransform(old: any, applying: Pending, now: number, lockMode: string): Profile
	local data = normalize(migrate(if type(old) == "table" then old else defaultProfile()))
	applyPending(data, applying)
	local lock = data.Lock
	local ours = type(lock) == "table" and lock.JobId == JOB_ID
	if lockMode == "refresh" and (ours or lock == nil) then
		data.Lock = { JobId = JOB_ID, At = now }
	elseif lockMode == "release" and ours then
		data.Lock = nil
	end
	return data
end

local function trimReceipts(receipts: { [string]: any })
	local list = {}
	for id, at in receipts do
		table.insert(list, { id = id, at = num(at, 0) })
	end
	if #list <= PROFILE.ReceiptLedgerMax then
		return
	end
	table.sort(list, function(a, b)
		return a.at > b.at
	end)
	for i = PROFILE.ReceiptLedgerMax + 1, #list do
		receipts[list[i].id] = nil
	end
end

-- Receipt transform: ("already", nil) when the ledger has the id (no write).
local function receiptTransform(old: any, purchaseId: string, grant: Pending): (string, Profile?)
	local data = normalize(migrate(if type(old) == "table" then old else defaultProfile()))
	if data.Receipts[purchaseId] ~= nil then
		return "already", nil
	end
	applyPending(data, grant)
	data.Receipts[purchaseId] = os.time()
	trimReceipts(data.Receipts)
	return "granted", data
end

-- ─── DataStore ─────────────────────────────────────────────────────────────

local function key(player: Player): string
	return "p_" .. player.UserId
end

local function getStore(): DataStore?
	if testStore then
		return testStore
	end
	if storeResolved then
		return store
	end
	storeResolved = true
	local storeName = if Config.IsStudio then Config.StudioDataStoreName else Config.DataStoreName
	local ok, result = pcall(function()
		return DataStoreService:GetDataStore(storeName)
	end)
	if ok then
		store = result
	end
	return store
end

local peekCache: { [string]: { [string]: string } } = {}

local function lookOf(equipped: any): { [string]: string }
	local look: { [string]: string } = {}
	for _, slot in META.Cosmetics.LookSlots do
		local id = if type(equipped) == "table" then equipped[slot] else nil
		local row = if type(id) == "string" then META.Cosmetics.Rows[id] else nil
		look[slot] = if row
				and row.Slot == slot
				and row.Free == true
			then id
			else (META.Character.DefaultLook :: any)[slot]
	end
	return look
end

local function getBudget(): number
	local ok, value = pcall(function()
		return DataStoreService:GetRequestBudgetForRequestType(Enum.DataStoreRequestType.GetAsync)
	end)
	return if ok and type(value) == "number" then value else 0
end

local function withRetry(label: string, attempt: () -> (boolean, any)): (boolean, any)
	for tryIndex = 1, RETRY_ATTEMPTS do
		local ok, result = attempt()
		if ok then
			return true, result
		end
		warn(`[Stats] {label} try {tryIndex} failed: {result}`)
		if tryIndex < RETRY_ATTEMPTS then
			task.wait(RETRY_BASE_SECONDS * 2 ^ (tryIndex - 1))
		end
	end
	return false, nil
end

-- ─── Attributes, sync, listeners ───────────────────────────────────────────

local function view(player: Player, session: Session): { [string]: any }
	local p = session.Profile
	local level, into, toNext = Progression.FromXp(p.Xp)
	local v: { [string]: any } = {
		HubGold = p.HubGold,
		Gems = p.Gems,
		Xp = p.Xp,
		Level = level,
		XpInto = into,
		XpToNext = toNext,
		Wins = p.Wins,
		Kills = p.Kills,
		Matches = p.Matches,
		CrateOpens = p.CrateOpens,
		BestStreak = p.BestStreak,
		CurrentStreak = p.CurrentStreak,
		FastestWin = deepCopy(p.FastestWin),
		Season = {
			Id = p.Season.Id,
			EndsAt = Progression.SeasonEndsAt(p.Season.Id),
			Kills = p.Season.Kills,
			BestStreak = p.Season.BestStreak,
			FastestDuels = p.Season.FastestDuels,
		},
		Owned = deepCopy(p.Owned),
		Equipped = deepCopy(p.Equipped),
		Upgrades = deepCopy(p.Upgrades),
		Pity = deepCopy(p.Pity),
		IndexClaimed = deepCopy(p.IndexClaimed),
		IndexSeen = deepCopy(p.IndexSeen),
		WinBonusBanked = p.WinBonus.Banked,
		BotGoldToday = if p.Daily.Day == today() then p.Daily.BotGold else 0,
		Persistent = session.Persistent,
		Loaded = session.Loaded,
	}
	for name, fn in viewFields do
		local ok, value = pcall(fn, player)
		if ok then
			v[name] = value
		end
	end
	return v
end

local function setAttributes(player: Player, session: Session)
	local p = session.Profile
	local level, into, toNext = Progression.FromXp(p.Xp)
	player:SetAttribute("ProfileLoaded", session.Loaded)
	player:SetAttribute("HubGold", p.HubGold)
	player:SetAttribute("Gems", p.Gems)
	player:SetAttribute("AccountLevel", level)
	player:SetAttribute("AccountXp", into)
	player:SetAttribute("AccountXpNext", toNext)
	player:SetAttribute("EquippedClass", p.Equipped.Class)
	local leaderstats = player:FindFirstChild("leaderstats")
	if leaderstats then
		for _, name in LEADERSTATS do
			local v = leaderstats:FindFirstChild(name)
			if v and v:IsA("IntValue") then
				v.Value = p[name]
			end
		end
	end
end

local function queueSync(player: Player, session: Session)
	if session.SyncQueued then
		return
	end
	session.SyncQueued = true
	task.delay(PROFILE.SyncCoalesceSeconds, function()
		session.SyncQueued = false
		if sessions[player] == session and player.Parent == Players then
			syncRemote:FireClient(player, view(player, session))
		end
	end)
end

local function changed(player: Player, session: Session, reason: string)
	setAttributes(player, session)
	queueSync(player, session)
	for _, fn in table.clone(changedListeners) do
		local ok, err = pcall(fn, player, reason)
		if not ok then
			warn("[Stats] change listener error", err)
		end
	end
end

-- ─── Load and save ─────────────────────────────────────────────────────────

local function save(player: Player, session: Session, lockMode: string): boolean
	local s = getStore()
	if not s or not session.Persistent then
		return false
	end
	-- An unloaded session is written only when it ends (release or shutdown),
	-- so a save can never race the load that would replay the same ops.
	if not session.Loaded and lockMode == "refresh" then
		return false
	end
	-- One save at a time per session: the same pending ops are never applied twice.
	inFlight += 1
	while session.Saving do
		task.wait(SAVE_WAIT_POLL_SECONDS)
	end
	if pendingEmpty(session.Pending) and lockMode == "none" then
		inFlight -= 1
		return true
	end
	session.Saving = true
	-- An unloaded session must not touch the lock another server may own.
	local mode = if session.Loaded then lockMode else "none"
	local applying = deepCopy(session.Pending) :: Pending
	local ok = withRetry("save " .. player.UserId, function()
		return pcall(s.UpdateAsync, s, key(player), function(old: any)
			return saveTransform(old, applying, os.time(), mode)
		end)
	end)
	if ok then
		subtractPending(session.Pending, applying)
		local snapshot = deepCopy(session.Profile)
		for _, fn in table.clone(savedListeners) do
			task.spawn(fn, player, snapshot)
		end
	end
	session.Saving = false
	inFlight -= 1
	return ok
end

local function accrue(session: Session)
	-- Daily accruals on a freshly loaded profile, persisted as Set ops.
	local p = session.Profile
	local day = today()
	local ops: { Op } = {}
	local bonus = p.WinBonus
	if bonus.Day > 0 and day > bonus.Day then
		local banked = math.min(META.Rewards.WinBonusBankCap, bonus.Banked + (day - bonus.Day))
		table.insert(ops, { Op = "Set", Path = "WinBonus.Banked", Value = banked })
	end
	if bonus.Day ~= day then
		table.insert(ops, { Op = "Set", Path = "WinBonus.Day", Value = day })
	end
	if p.Daily.Day ~= day then
		table.insert(ops, { Op = "Set", Path = "Daily.Day", Value = day })
		table.insert(ops, { Op = "Set", Path = "Daily.BotGold", Value = 0 })
	end
	local season = StatsService.CurrentSeason()
	if season > p.Season.Id then
		table.insert(
			ops,
			{ Op = "Season", Kind = "Add", Field = "Kills", Value = 0, SeasonId = season }
		)
	end
	local pending = toPending(ops)
	applyPending(p, pending)
	for _, op in ops do
		mergeOp(session.Pending, op)
	end
end

local function finishLoad(player: Player, session: Session, record: Profile, persistent: boolean)
	local profile = normalize(record)
	profile.Lock = nil
	-- Earnings that accrued before the load are replayed on top.
	applyPending(profile, session.Pending)
	session.Profile = profile
	session.Loaded = true
	session.Persistent = persistent
	accrue(session)
	changed(player, session, "load")
end

local function tryLoad(player: Player, session: Session): boolean
	local s = getStore()
	if not s then
		return false
	end
	local deadline = os.clock() + PROFILE.LockWaitSeconds
	while sessions[player] == session do
		local steal = os.clock() >= deadline
		local status, record = "error", nil
		local ok = withRetry("load " .. player.UserId, function()
			return pcall(s.UpdateAsync, s, key(player), function(old: any)
				local st, rec = loadTransform(old, os.time(), steal)
				status = st
				record = if rec then deepCopy(rec) else nil
				return rec
			end)
		end)
		if not ok then
			return false
		end
		if status == "ok" and record then
			if sessions[player] == session then
				finishLoad(player, session, record, true)
			else
				-- Left while loading: give the lock back instead of leaving it to go stale.
				withRetry("unlock " .. player.UserId, function()
					return pcall(s.UpdateAsync, s, key(player), function(old: any)
						return saveTransform(old, emptyPending(), os.time(), "release")
					end)
				end)
			end
			return true
		end
		task.wait(PROFILE.LockRetrySeconds)
	end
	return false
end

local function loadLoop(player: Player, session: Session)
	if tryLoad(player, session) or sessions[player] ~= session then
		return
	end
	if Config.IsStudio then
		-- Studio without DataStore access: an in-memory profile.
		finishLoad(player, session, defaultProfile(), false)
		return
	end
	warn("[Stats] profile load failed for", player.UserId, "- spends are off until it loads")
	while sessions[player] == session and not session.Loaded do
		task.wait(PROFILE.LoadRetrySeconds)
		if sessions[player] == session and tryLoad(player, session) then
			return
		end
	end
end

local function onPlayerAdded(player: Player)
	if sessions[player] then
		return
	end
	local session: Session = {
		Profile = defaultProfile(),
		Pending = emptyPending(),
		Loaded = false,
		Persistent = true,
		SyncQueued = false,
		Leaving = false,
		Saving = false,
	}
	sessions[player] = session
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	for _, name in LEADERSTATS do
		local value = Instance.new("IntValue")
		value.Name = name
		value.Parent = leaderstats
	end
	leaderstats.Parent = player
	setAttributes(player, session)
	loadLoop(player, session)
end

-- ─── Public API ────────────────────────────────────────────────────────────

function StatsService.IsLoaded(player: Player): boolean
	local session = sessions[player]
	return session ~= nil and session.Loaded
end

-- The live profile. Treat it as read-only; change it only through Apply.
function StatsService.Read(player: Player): Profile?
	local session = sessions[player]
	return if session then session.Profile else nil
end

--[[
	Another player's look { Skin, Hair, Eyes } for a statue: the live profile when
	they are here, else one read-only GetAsync of their record under the request
	budget (Leaderboards.MinBudget), cached per user per season. Never writes and
	never migrates; nil when nothing could be read (the caller uses the default).
]]
function StatsService.PeekLook(userId: number): { [string]: string }?
	if type(userId) ~= "number" or userId <= 0 then
		return nil
	end
	local present = Players:GetPlayerByUserId(userId)
	local session = present and sessions[present]
	if session and session.Loaded then
		return lookOf(session.Profile.Equipped)
	end
	local cacheKey = StatsService.CurrentSeason() .. ":" .. userId
	local cached = peekCache[cacheKey]
	if cached then
		return cached
	end
	local s = getStore()
	if not s or getBudget() < META.Leaderboards.MinBudget then
		return nil
	end
	local ok, record = pcall(s.GetAsync, s, "p_" .. userId)
	if not ok then
		return nil
	end
	local look = lookOf(if type(record) == "table" then record.Equipped else nil)
	peekCache[cacheKey] = look
	return look
end

function StatsService.View(player: Player): { [string]: any }?
	local session = sessions[player]
	return if session then view(player, session) else nil
end

--[[
	Validates and applies ops to the in-memory profile, queues them for the
	next save, updates attributes and the client snapshot. Returns false (and
	changes nothing) when any op is malformed. Set ops are dropped while the
	profile is not loaded.
]]
function StatsService.Apply(player: Player, ops: { Op }, reason: string): boolean
	local session = sessions[player]
	if not session or type(ops) ~= "table" then
		return false
	end
	local kept: { Op } = {}
	for _, op in ops do
		if not validOp(op) then
			warn("[Stats] rejected op", reason, op.Op, op.Path or op.Set or op.Field)
			return false
		end
		if op.Op ~= "Set" or session.Loaded then
			table.insert(kept, op)
		end
	end
	if #kept == 0 then
		return true
	end
	applyPending(session.Profile, toPending(kept))
	for _, op in kept do
		mergeOp(session.Pending, op)
	end
	MatchEvents.Fire("ProfileOps", { player = player, ops = kept, reason = reason })
	changed(player, session, reason)
	return true
end

-- Legacy stat entry point (MatchService.OnStat): lifetime Wins and Kills.
function StatsService.Add(player: Player, stat: string, amount: number)
	if not isNumber(amount) or not table.find(LEADERSTATS, stat) then
		return
	end
	StatsService.Apply(player, { { Op = "Add", Path = stat, Amount = amount } }, "stat")
end

function StatsService.Get(player: Player, stat: string): number
	local session = sessions[player]
	return if session then num(session.Profile[stat], 0) else 0
end

--[[
	The only paid grant path (ReceiptService.Process): one UpdateAsync that
	writes the grant and the ledger entry together. Returns (true, "granted" |
	"already") or (false, reason). The memory profile is updated without
	queueing, because the ops are already persisted.
]]
function StatsService.CommitReceipt(
	player: Player,
	purchaseId: string,
	ops: { Op }
): (boolean, string)
	local session = sessions[player]
	if not session or not session.Loaded then
		return false, "notloaded"
	end
	for _, op in ops do
		if not validOp(op) or op.Op == "Set" then
			return false, "badop"
		end
	end
	local grant = toPending(ops)
	if not session.Persistent then
		local status, record = receiptTransform(session.Profile, purchaseId, grant)
		if status == "granted" and record then
			session.Profile = record
			MatchEvents.Fire("ProfileOps", { player = player, ops = ops, reason = "receipt" })
			changed(player, session, "receipt")
		end
		return true, status
	end
	local s = getStore()
	if not s then
		return false, "nostore"
	end
	local status = "error"
	local ok = withRetry("receipt " .. player.UserId, function()
		return pcall(s.UpdateAsync, s, key(player), function(old: any)
			local st, rec = receiptTransform(old, purchaseId, grant)
			status = st
			return rec
		end)
	end)
	if not ok then
		return false, "error"
	end
	if status == "granted" and sessions[player] == session then
		applyPending(session.Profile, grant)
		session.Profile.Receipts[purchaseId] = os.time()
		MatchEvents.Fire("ProfileOps", { player = player, ops = ops, reason = "receipt" })
		changed(player, session, "receipt")
	end
	return true, status
end

-- Sends a Meta_Result to the client and the server event bus.
function StatsService.Result(player: Player, kind: string, data: { [string]: any }?)
	local payload = data or {}
	if player.Parent == Players then
		resultRemote:FireClient(player, kind, payload)
	end
	MatchEvents.Fire("MetaResult", { player = player, kind = kind, data = payload })
end

-- Re-sends attributes and the snapshot (after a policy or rotation change).
function StatsService.Touch(player: Player, reason: string?)
	local session = sessions[player]
	if session then
		changed(player, session, reason or "touch")
	end
end

function StatsService.OnChanged(fn: (Player, string) -> ())
	table.insert(changedListeners, fn)
end

function StatsService.OnSaved(fn: (Player, Profile) -> ())
	table.insert(savedListeners, fn)
end

-- Extra snapshot fields owned by other services (PaidRandomAllowed, Store).
function StatsService.AddViewField(name: string, fn: (Player) -> any)
	viewFields[name] = fn
end

function StatsService.Init()
	getStore()
	Players.PlayerAdded:Connect(onPlayerAdded)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayerAdded, player)
	end
	Players.PlayerRemoving:Connect(function(player)
		local session = sessions[player]
		sessions[player] = nil
		if session then
			session.Leaving = true
			save(player, session, "release")
		end
	end)

	Net.Get("Profile_Ready").OnServerEvent:Connect(function(player: Player)
		if not RateLimiter.Guard(player, "Profile_Ready", false, false) then
			return
		end
		local session = sessions[player]
		if session then
			syncRemote:FireClient(player, view(player, session))
		end
	end)

	task.spawn(function()
		while true do
			task.wait(PROFILE.AutosaveSeconds)
			for player, session in sessions do
				task.spawn(save, player, session, "refresh")
			end
		end
	end)

	game:BindToClose(function()
		for player, session in sessions do
			sessions[player] = nil
			task.spawn(save, player, session, "release")
		end
		local deadline = os.clock() + SHUTDOWN_WAIT_SECONDS
		while inFlight > 0 and os.clock() < deadline do
			task.wait(SHUTDOWN_POLL_SECONDS)
		end
	end)
end

-- ─── Studio-only test hooks (MetaHarness) ──────────────────────────────────

local function assertStudio()
	assert(Config.IsStudio, "StatsService test hooks run in Studio only")
end

StatsService._Test = {
	Migrate = function(record: Profile): Profile
		assertStudio()
		return normalize(migrate(deepCopy(record)))
	end,
	-- The migration steps alone, without normalize (C154): what MIGRATIONS does whatever
	-- Meta.Slots holds.
	MigrateOnly = function(record: Profile): Profile
		assertStudio()
		return migrate(deepCopy(record))
	end,
	-- Applies ops to a stored record the way a save does.
	Merge = function(record: Profile, ops: { Op }): Profile
		assertStudio()
		return saveTransform(deepCopy(record), toPending(ops), os.time(), "none")
	end,
	Load = function(record: Profile?, now: number): (string, Profile?)
		assertStudio()
		return loadTransform(deepCopy(record), now, false)
	end,
	Receipt = function(record: Profile, purchaseId: string, ops: { Op }): (string, Profile?)
		assertStudio()
		return receiptTransform(deepCopy(record), purchaseId, toPending(ops))
	end,
	JobId = function(): string
		return JOB_ID
	end,
	-- Replaces the live profile with a fresh default (memory only).
	Reset = function(player: Player)
		assertStudio()
		local session = sessions[player]
		if session then
			session.Profile = defaultProfile()
			session.Profile.WinBonus.Day = today()
			session.Profile.Daily.Day = today()
			session.Pending = emptyPending()
			changed(player, session, "harness")
		end
	end,
	Grant = function(player: Player, ops: { Op }): boolean
		assertStudio()
		return StatsService.Apply(player, ops, "harness")
	end,
	-- Writes the queued ops now, as an autosave does; false when no store can take them.
	SaveNow = function(player: Player): boolean
		assertStudio()
		local session = sessions[player]
		return session ~= nil and save(player, session, "refresh")
	end,
	-- Runs two saves of the live session against an in-memory stand-in store
	-- (a slow UpdateAsync) in the same frame after Add HubGold `amount`, then
	-- reloads; returns the stored HubGold before and after and the write count.
	SaveRace = function(player: Player, amount: number): { [string]: any }
		assertStudio()
		local session = sessions[player]
		if not session then
			return { ok = false, error = "no session" }
		end
		local k = key(player)
		local fake = { data = {} :: { [string]: any }, writes = 0 }
		function fake.UpdateAsync(self: any, storeKey: string, fn: (any) -> any): any
			local current = deepCopy(self.data[storeKey])
			task.wait(0.3)
			local new = fn(current)
			if new ~= nil then
				self.data[storeKey] = deepCopy(new)
				self.writes += 1
			end
			return new
		end
		local seed = deepCopy(session.Profile)
		seed.Owned.Cosmetics.Retired_Hat = true -- an owned id with no Config row
		fake.data[k] = seed
		local before = seed.HubGold
		local wasPersistent = session.Persistent
		testStore = fake
		session.Persistent = true
		-- The body runs under pcall so the fake store and the session flag are
		-- always restored, even when an assertion or a save throws.
		local ran, outcome = pcall(function(): { [string]: any }
			StatsService.Apply(
				player,
				{ { Op = "Add", Path = "HubGold", Amount = amount } },
				"harness"
			)
			local done = 0
			task.spawn(function()
				save(player, session, "refresh")
				done += 1
			end)
			task.spawn(function()
				save(player, session, "none")
				done += 1
			end)
			local deadline = os.clock() + 10
			while done < 2 and os.clock() < deadline do
				task.wait(0.05)
			end
			local afterSave = deepCopy(fake.data[k])
			local status, reloaded = loadTransform(deepCopy(fake.data[k]), os.time(), true)
			return {
				ok = done == 2,
				before = before,
				after = afterSave.HubGold,
				writes = fake.writes,
				retiredKept = afterSave.Owned.Cosmetics.Retired_Hat == true
					and status == "ok"
					and reloaded ~= nil
					and reloaded.Owned.Cosmetics.Retired_Hat == true,
				pendingLeft = not pendingEmpty(session.Pending),
			}
		end)
		session.Persistent = wasPersistent
		testStore = nil
		if not ran then
			return { ok = false, error = tostring(outcome) }
		end
		return outcome
	end,
	Session = function(player: Player): { Loaded: boolean, Persistent: boolean }?
		assertStudio()
		local session = sessions[player]
		return if session then { Loaded = session.Loaded, Persistent = session.Persistent } else nil
	end,
}

return StatsService
