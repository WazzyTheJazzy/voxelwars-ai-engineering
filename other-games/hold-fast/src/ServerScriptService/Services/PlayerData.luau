--!strict
-- PlayerData: the only module that reads or writes the player store. It holds each player's
-- session profile and publishes the player attributes DataState ("Loading" | "Ready" |
-- "Unsaved"), Loadout<SlotId> and, from M4, the wallet: Doubloons, ChestsBanked and
-- OwnedCosmetics. It requires PlayerSchema, Balance, Content and DayMath, reads Remotes.Ui_Notify,
-- and requires no service.
--
-- Store: Data.StoreName (key "u_<UserId>"), UpdateAsync only, every call written
-- pcall(store.UpdateAsync, store, key, transform) inside withRetry. The store is resolved lazily
-- by the first load, never at module scope or in init. A live server always uses the real store
-- and never reads a Dev attribute; Studio uses the in-memory _localStore unless ServerStorage says
-- DevDataMode "Store" with a valid DevStoreTag, and then HoldFastPlayer_v1_Studio_<tag>. Studio
-- never opens the launch store.
--
-- Session lock: each load stamps _lock = { id = lockId, at = os.time() }, where lockId is
-- SESSION_ID .. ":" .. GUID, fresh per load. Every save writes only while the stored lock is well
-- formed and this session's (a missing or malformed lock counts as taken). A release saves at once
-- with _lock = nil and never waits for an autosave. A held lock is re-read every LockPollSeconds and
-- taken over after LockWaitSeconds, only if it is still the lock first seen held.
--
-- Transform contract: a transform never yields, touches no Instance, attribute or remote, never
-- warns, resets its outcome upvalues at its top, and may run more than once; the caller acts on the
-- last run's outcome after UpdateAsync returns. Every writing transform returns value, { userId }.
--
-- Writers: ShipwrightService (loadout), TutorialService, HullService, BankService (the economy:
-- credit, spend, grantGift and, from cycle 12, grantChart) from M4 (ShopService and ReceiptService
-- from M6). update commits only a reconcile-clean draft, and an economy change is saved about
-- Data.EconomySaveDelaySeconds later (save-soon); no remote path ever waits on a store call.
--
-- [cycle 15, M5b] beginHandoff/endHandoff freeze a session for a teleport (MatchmakingService); the
-- lock is kept and released as always. PlayerData is the only writer of the Handoff attribute.

local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local DayMath = require(ReplicatedStorage.Shared.DayMath)
local PlayerSchema = require(script.Parent.PlayerSchema)

export type Profile = PlayerSchema.Profile
export type Loadout = PlayerSchema.Loadout
export type Progress = {
	tutorialComplete: boolean,
	fightComplete: boolean,
	treasureComplete: boolean, -- [M4] derived: stats.chestsBanked >= 1
}

type Session = {
	player: Player,
	userId: number,
	key: string,
	lockId: string,
	state: string, -- "loading" | "resolved" | "left"
	outcome: string?, -- "New" | "Loaded" | "Failed" | "Newer" once resolved
	writable: boolean,
	profile: Profile,
	dirty: boolean,
	changes: number, -- bumped by every committed update
	leaving: boolean, -- a release asked a running load to stop
	releasing: boolean,
	releaseDone: boolean,
	saving: boolean,
	store: any, -- the resolved store, or nil when none resolved
	lastSaveAt: number,
	handoff: number?, -- [cycle 15] os.clock() at beginHandoff; nil otherwise
}

type Attempt = () -> (boolean, any)
type Transform = (old: any) -> (any, any)

local MODE_MEMORY = "Memory"
local MODE_DATASTORE = "DataStore"
local STUDIO_STORE_REQUEST = "Store" -- the only DevDataMode value that opens a real Studio store
local STATE_LOADING = "loading"
local STATE_RESOLVED = "resolved"
local STATE_LEFT = "left"
local OUTCOME_NEW = "New"
local OUTCOME_LOADED = "Loaded"
local OUTCOME_FAILED = "Failed"
local OUTCOME_NEWER = "Newer"
local OUTCOME_LEFT = "Left"
local OUTCOME_HELD = "Held" -- acquire only: a foreign fresh lock; never a session outcome
local SAVE_SAVED = "saved"
local SAVE_LOST = "lost"
local SAVE_SKIPPED = "skipped"
local SAVE_FAILED = "failed"
local KIND_AUTOSAVE = "autosave"
local KIND_SAVE_NOW = "SaveNow"
local KIND_RELEASE = "release"
-- [cycle 15, M5b] The voyage handoff: one frozen table, one local.
local HANDOFF = table.freeze({
	Kind = "handoff", -- runSave kind: keeps the lock, like an autosave
	Attribute = "Handoff", -- the player attribute the curtain reads; PlayerData is its only writer
	Sailing = "Sailing",
})
local DATA_STATE = "DataState"
local LOADOUT_ATTRIBUTE_PREFIX = "Loadout"
local DOUBLOONS_ATTRIBUTE = "Doubloons" -- [M4] the wallet attributes (display only)
local CHESTS_BANKED_ATTRIBUTE = "ChestsBanked"
local OWNED_COSMETICS_ATTRIBUTE = "OwnedCosmetics"
local DEV_DAY_OFFSET_ATTRIBUTE = "DevDayOffset" -- [M4] Studio drills only
local KEY_PREFIX = "u_"
local LOCK_FIELD = "_lock"
local MAX_STORE_NAME_LENGTH = 50 -- the engine's DataStore name limit
local MAX_STORE_TAG_LENGTH = 20
local STORE_TAG_PATTERN = "^[%w_]+$"
local AUTOSAVE_TICK_SECONDS = 1 -- the autosave accumulator's tick, not a tunable
local DEV_FOREIGN_LOCK_ID = "dev-foreign"
local DEV_JUNK_LOCK = "junk"
local DEV_UNLOCK_AGE = -1
local DEV_JUNK_AGE = -2
-- Fields whose value is a set of Ids: keep every string key whose value is true.
local SET_FIELDS: { [string]: boolean } = { ownedCosmetics = true, ownedWeapons = true }
local RECEIPTS_FIELD = "receipts"
-- [M4, v2] Whole-number maps (claim Id -> UTC day, upgrade Id -> level, record Id -> number).
local WHOLE_MAP_FIELDS: { [string]: boolean } =
	{ dailyClaims = true, upgrades = true, records = true }
-- [M4] Studio-only dev UpdateProbe values: each must be refused by update.
local UPDATE_PROBE_VALUES: { [string]: number } = {
	nan = math.sqrt(-1), -- NaN
	negative = -1,
	fraction = 0.5,
}

local SCHEMA_VERSION = PlayerSchema.SCHEMA_VERSION
local DEFAULTS = PlayerSchema.DEFAULTS
local MIGRATIONS = PlayerSchema.MIGRATIONS

local function remoteEvent(name: string): RemoteEvent
	local folder = ReplicatedStorage:FindFirstChild("Remotes")
	local remote = folder and folder:FindFirstChild(name)
	if remote and remote:IsA("RemoteEvent") then
		return remote
	end
	error("PlayerData: ReplicatedStorage.Remotes." .. name .. " is missing")
end

local Remotes = {
	Ui_Notify = remoteEvent("Ui_Notify"),
}

local PlayerData = {}

local _initialized = false
local _mode: string? = nil
local _storeName: string? = nil
local _store: any = nil -- the resolved real DataStore (DataStore mode only)
local _storeFailed = false -- a failed resolve makes every later load Failed
local _sessionId = ""
local _sessions: { [Player]: Session } = {}
local _releasing: { [number]: number } = {} -- UserId -> releases started and not yet finished
local _closing = false
local _closeDeadline = math.huge
local _failNext = 0 -- Studio only (dev FailNext): acquire attempts that fail on purpose
local _autosaveAccumulator = 0
local _memoryData: { [string]: string } = {} -- Studio Memory mode: key -> JSON
local _warnedDayOffset: any = nil -- Studio only: the last bad DevDayOffset value warned about

local function deepCopy<T>(value: T): T
	if type(value) ~= "table" then
		return value
	end
	local copy = {}
	for key, child in value :: any do
		copy[deepCopy(key)] = deepCopy(child)
	end
	return (copy :: any) :: T
end

local function notify(player: Player, messageId: string)
	local messageIndex = Content.MessageIndex[messageId]
	if messageIndex and player.Parent == Players then
		Remotes.Ui_Notify:FireClient(player, messageIndex)
	end
end

local function isWellFormedLock(lock: any): boolean
	return type(lock) == "table"
		and type(lock.id) == "string"
		and type(lock.at) == "number"
		and lock.at == lock.at
		and math.abs(lock.at) ~= math.huge
end

local function isFiniteNumber(value: any): boolean
	return type(value) == "number" and value == value and math.abs(value) ~= math.huge
end

local function findOption(slotId: string, optionId: string): Content.LoadoutOption?
	local options = Content.LoadoutOptions[slotId]
	if options == nil then
		return nil
	end
	for _, row in options do
		if row.Id == optionId then
			return row
		end
	end
	return nil
end

-- The one ownership rule (Shipwright_Equip and reconcile): a slot's default is always owned, a
-- price-0 row is owned, and otherwise the slot's owned set decides. M3 never writes an owned set.
function PlayerData.isOwned(
	profile: Profile,
	slot: Content.LoadoutSlot,
	row: Content.LoadoutOption
): boolean
	if row.Id == slot.Default or row.PriceDoubloons == 0 then
		return true
	end
	local owned = (profile :: any)[slot.OwnedSet]
	return type(owned) == "table" and owned[row.Id] == true
end

-- A reconciled set: every string key whose value is true, unknown Ids included, so a renamed row
-- never deletes something paid for later.
local function reconcileSet(field: string, value: any, default: any, warnings: { string }): any
	if type(value) ~= "table" then
		table.insert(warnings, field .. " was missing or not a table")
		return deepCopy(default)
	end
	local result: { [string]: boolean } = {}
	for key, flag in value do
		if type(key) == "string" and flag == true then
			result[key] = true
		else
			table.insert(warnings, field .. " dropped a bad entry")
		end
	end
	return result
end

-- The M6 ledger: string keys with number values.
local function reconcileReceipts(field: string, value: any, warnings: { string }): any
	if type(value) ~= "table" then
		table.insert(warnings, field .. " was missing or not a table")
		return {}
	end
	local result: { [string]: number } = {}
	for key, at in value do
		if type(key) == "string" and isFiniteNumber(at) then
			result[key] = at
		else
			table.insert(warnings, field .. " dropped a bad entry")
		end
	end
	return result
end

-- [M4, v2] A reconciled whole-number map (dailyClaims, upgrades, records): every non-empty string
-- key whose value is a finite number is kept, unknown Ids included, and clamped to
-- max(0, floor(x)); a non-string key, a non-number, NaN or +-inf is dropped. A missing or
-- non-table map becomes {}. One warning per change.
local function reconcileWholeMap(field: string, value: any, warnings: { string }): any
	if type(value) ~= "table" then
		table.insert(warnings, field .. " was missing or not a table")
		return {}
	end
	local result: { [string]: number } = {}
	for key, amount in value do
		if type(key) == "string" and key ~= "" and isFiniteNumber(amount) then
			local clamped = math.max(0, math.floor(amount))
			if clamped ~= amount then
				table.insert(warnings, field .. "." .. key .. " clamped to " .. clamped)
			end
			result[key] = clamped
		else
			table.insert(warnings, field .. " dropped a bad entry")
		end
	end
	return result
end

-- [M4] The sorted string keys of a set or map, joined with "," (the OwnedCosmetics attribute,
-- matched by exact token on the client; also the key-set comparison for save-soon).
local function joinedKeys(set: any): string
	local keys: { string } = {}
	if type(set) == "table" then
		for key in set do
			if type(key) == "string" then
				table.insert(keys, key)
			end
		end
	end
	table.sort(keys)
	return table.concat(keys, ",")
end

-- [M4] True when two maps hold the same keys with the same values.
local function sameMap(a: any, b: any): boolean
	if type(a) ~= "table" or type(b) ~= "table" then
		return a == b
	end
	for key, value in a do
		if b[key] ~= value then
			return false
		end
	end
	for key in b do
		if a[key] == nil then
			return false
		end
	end
	return true
end

-- Reconcile one table against its DEFAULTS table, field by field. Unknown keys are kept.
local function reconcileTable(path: string, default: any, value: any, warnings: { string }): any
	local source: { [any]: any } = if type(value) == "table" then value else {}
	local result: { [any]: any } = {}
	for key, defaultValue in default do
		local field = path .. tostring(key)
		local current = source[key]
		if SET_FIELDS[key] then
			result[key] = reconcileSet(field, current, defaultValue, warnings)
		elseif key == RECEIPTS_FIELD then
			result[key] = reconcileReceipts(field, current, warnings)
		elseif WHOLE_MAP_FIELDS[key] then
			result[key] = reconcileWholeMap(field, current, warnings)
		elseif type(defaultValue) == "table" then
			if type(current) ~= "table" then
				table.insert(warnings, field .. " was missing or not a table")
			end
			result[key] = reconcileTable(field .. ".", defaultValue, current, warnings)
		elseif type(defaultValue) == "number" then
			if not isFiniteNumber(current) then
				table.insert(warnings, field .. " was missing or not a finite number")
				result[key] = defaultValue
			else
				local clamped = math.max(0, math.floor(current))
				if clamped ~= current then
					table.insert(warnings, field .. " clamped to " .. clamped)
				end
				result[key] = clamped
			end
		elseif type(current) == type(defaultValue) then
			result[key] = current
		else
			table.insert(warnings, field .. " was missing or of the wrong type")
			result[key] = defaultValue
		end
	end
	for key, current in source do
		if default[key] == nil then
			result[key] = deepCopy(current)
		end
	end
	return result
end

-- A new, reconciled profile and the list of what it changed. It never mutates raw and never warns,
-- so it is safe inside a transform: the caller warns the list once.
local function reconcile(raw: any): (Profile, { string })
	local warnings: { string } = {}
	local result = reconcileTable("", DEFAULTS, raw, warnings)
	result[LOCK_FIELD] = nil -- only the lock code owns the lock
	result.SCHEMA_VERSION = SCHEMA_VERSION
	local loadout = result.loadout
	for _, slot in Content.LoadoutSlots do
		local optionId = loadout[slot.Field]
		local row = if type(optionId) == "string" then findOption(slot.Id, optionId) else nil
		if row == nil or not PlayerData.isOwned(result, slot, row) then
			if optionId ~= slot.Default then
				table.insert(warnings, "loadout." .. slot.Field .. " reset to " .. slot.Default)
			end
			loadout[slot.Field] = slot.Default -- only this slot, never the whole loadout
		end
	end
	return (result :: any) :: Profile, warnings
end

local function warnList(player: Player, warnings: { string })
	if #warnings > 0 then
		warn(
			"PlayerData: reconciled the profile of "
				.. player.Name
				.. ": "
				.. table.concat(warnings, "; ")
		)
	end
end

-- The Studio seed fields (DevSeedJson and dev Seed): tutorialComplete, fightComplete,
-- stats.shipsSunk and loadout.*; from M4 also doubloons, loginDay, loginStreak, ownedCosmetics
-- (Id -> true, merged into the set), stats.chestsBanked, valueBanked and voyagesBanked, and the v2
-- maps dailyClaims, upgrades and records (a map given as a JSON object replaces the stored map
-- wholesale, so {} clears it). reconcile checks their types afterwards.
local SEED_TOP_FIELDS: { string } = {
	"tutorialComplete",
	"fightComplete",
	"doubloons",
	"loginDay",
	"loginStreak",
}
-- [cycle 17, M5c1] The steal drills seed the three v2 steal stats too (Studio only, as every seed).
local SEED_STATS_FIELDS: { string } = {
	"shipsSunk",
	"chestsBanked",
	"valueBanked",
	"voyagesBanked",
	"protectedVoyagesLeft",
	"robberies",
	"timesRobbed",
}

local function mergeSeed(base: any, seed: any): any
	if type(seed) ~= "table" then
		return base
	end
	for _, field in SEED_TOP_FIELDS do
		if seed[field] ~= nil then
			base[field] = seed[field]
		end
	end
	if type(seed.stats) == "table" then
		if type(base.stats) ~= "table" then
			base.stats = {}
		end
		for _, field in SEED_STATS_FIELDS do
			if seed.stats[field] ~= nil then
				base.stats[field] = seed.stats[field]
			end
		end
	end
	if type(seed.ownedCosmetics) == "table" then
		if type(base.ownedCosmetics) ~= "table" then
			base.ownedCosmetics = {}
		end
		for id, flag in seed.ownedCosmetics do
			base.ownedCosmetics[id] = flag
		end
	end
	for field in WHOLE_MAP_FIELDS do
		if type(seed[field]) == "table" then
			base[field] = deepCopy(seed[field])
		end
	end
	if type(seed.loadout) == "table" then
		if type(base.loadout) ~= "table" then
			base.loadout = {}
		end
		for field, optionId in seed.loadout do
			if type(field) == "string" then
				base.loadout[field] = optionId
			end
		end
	end
	return base
end

-- Studio Memory mode: a module-local stand-in with the DataStore's UpdateAsync contract. Every save
-- is a JSON copy, a value that cannot be serialized fails, a nil result cancels the write, and it
-- yields like a DataStore, with the decode, transform and store atomic between the two waits.
-- The functions are table fields so every caller writes pcall(store.UpdateAsync, store, ...).
local _localStore = {
	UpdateAsync = function(_self: any, key: string, transform: Transform): any
		task.wait()
		local raw = _memoryData[key]
		local old = if raw ~= nil then HttpService:JSONDecode(raw) else nil
		local result = transform(old)
		if result ~= nil then
			_memoryData[key] = HttpService:JSONEncode(result)
		end
		task.wait()
		return result
	end,
	GetAsync = function(_self: any, key: string, _options: any): any
		task.wait()
		local raw = _memoryData[key]
		return if raw ~= nil then HttpService:JSONDecode(raw) else nil
	end,
}

local function keyFor(userId: number): string
	return KEY_PREFIX .. tostring(userId)
end

local function deadlineNow(deadline: number?): number
	local limit = deadline or math.huge
	if _closing then
		limit = math.min(limit, _closeDeadline)
	end
	return limit
end

-- Wait up to seconds, never past the deadline (and closeDeadline once closing). False when the
-- deadline cut the wait short.
local function waitWithin(seconds: number, deadline: number?): boolean
	local limit = deadlineNow(deadline)
	local now = os.clock()
	if now >= limit then
		return false
	end
	local waitFor = math.min(seconds, limit - now)
	task.wait(waitFor)
	return waitFor >= seconds
end

-- luau-notes' withRetry with no wait after the last attempt, an optional deadline (and
-- closeDeadline once closing, whoever started the run), and in DataStore mode one budget read
-- before the first attempt: an empty UpdateAsync budget waits BudgetWaitSeconds, once per run.
local function withRetry(label: string, attempt: Attempt, deadline: number?): (boolean, any)
	local data = Balance.Data
	local lastError: any = "no attempt ran"
	if _mode == MODE_DATASTORE then
		local budgetOk, budget = pcall(
			DataStoreService.GetRequestBudgetForRequestType,
			DataStoreService,
			Enum.DataStoreRequestType.UpdateAsync
		)
		if budgetOk and budget == 0 then
			waitWithin(data.BudgetWaitSeconds, deadline)
		end
	end
	for tryIndex = 1, data.RetryAttempts do
		if os.clock() >= deadlineNow(deadline) then
			return false, "deadline passed"
		end
		local ok, result = attempt()
		if ok then
			return true, result
		end
		lastError = result
		warn("PlayerData: " .. label .. " try " .. tryIndex .. " failed: " .. tostring(result))
		if tryIndex < data.RetryAttempts then
			if not waitWithin(data.RetryBaseSeconds * 2 ^ (tryIndex - 1), deadline) then
				return false, "deadline passed"
			end
		end
	end
	return false, lastError
end

-- The store for this server, resolved lazily by the first load. Never at module scope.
local function resolveStore(): any
	if _mode == MODE_MEMORY then
		return _localStore
	end
	if _store ~= nil then
		return _store
	end
	if _storeFailed or _storeName == nil then
		return nil
	end
	local name: string = _storeName
	if #name > MAX_STORE_NAME_LENGTH then
		warn("PlayerData: store name " .. name .. " is too long; no store")
		_storeFailed = true
		return nil
	end
	if RunService:IsStudio() and name == Balance.Data.StoreName then
		warn("PlayerData: Studio never opens the launch store; no store")
		_storeFailed = true
		return nil
	end
	local ok, store = pcall(DataStoreService.GetDataStore, DataStoreService, name)
	if not ok or store == nil then
		warn("PlayerData: could not open store " .. name .. ": " .. tostring(store))
		_storeFailed = true
		return nil
	end
	_store = store
	return store
end

local function publishLoadout(player: Player, loadout: Loadout)
	if player.Parent ~= Players then
		return
	end
	for _, slot in Content.LoadoutSlots do
		player:SetAttribute(LOADOUT_ATTRIBUTE_PREFIX .. slot.Id, (loadout :: any)[slot.Field])
	end
end

-- [M4] The wallet attributes, for display only (the session profile stays the authority). Runs
-- wherever publishLoadout runs for a resolved session, and from update when one of them changed.
local function publishWallet(player: Player, profile: Profile)
	if player.Parent ~= Players then
		return
	end
	player:SetAttribute(DOUBLOONS_ATTRIBUTE, profile.doubloons)
	player:SetAttribute(CHESTS_BANKED_ATTRIBUTE, profile.stats.chestsBanked)
	player:SetAttribute(OWNED_COSMETICS_ATTRIBUTE, joinedKeys(profile.ownedCosmetics))
end

-- [M4] True when the commit changed anything save-soon covers: doubloons, loginDay, loginStreak,
-- stats.chestsBanked, [cycle 17] stats.protectedVoyagesLeft, the key set of a SET_FIELDS entry,
-- or any key or value of a v2 map.
local function economyChanged(before: Profile, after: Profile): boolean
	if
		before.doubloons ~= after.doubloons
		or before.loginDay ~= after.loginDay
		or before.loginStreak ~= after.loginStreak
		or before.stats.chestsBanked ~= after.stats.chestsBanked
		or before.stats.protectedVoyagesLeft ~= after.stats.protectedVoyagesLeft -- [cycle 17] the grab, an open-sea bank
	then
		return true
	end
	for field in SET_FIELDS do
		if joinedKeys((before :: any)[field]) ~= joinedKeys((after :: any)[field]) then
			return true
		end
	end
	for field in WHOLE_MAP_FIELDS do
		if not sameMap((before :: any)[field], (after :: any)[field]) then
			return true
		end
	end
	return false
end

local function newSession(player: Player): Session
	return {
		player = player,
		userId = player.UserId,
		key = keyFor(player.UserId),
		lockId = _sessionId .. ":" .. HttpService:GenerateGUID(false),
		state = STATE_LOADING,
		outcome = nil,
		writable = false,
		profile = deepCopy(DEFAULTS),
		dirty = false,
		changes = 0,
		leaving = false,
		releasing = false,
		releaseDone = false,
		saving = false,
		store = nil,
		lastSaveAt = os.clock(),
		handoff = nil,
	}
end

-- Clears this session's own lock and nothing else; never writes profile data.
local function makeUnlockTransform(session: Session): Transform
	return function(old: any): (any, any)
		if
			type(old) == "table"
			and isWellFormedLock(old[LOCK_FIELD])
			and old[LOCK_FIELD].id == session.lockId
		then
			local value = table.clone(old)
			value[LOCK_FIELD] = nil
			return value, { session.userId }
		end
		return nil, nil
	end
end

-- One best-effort unlock write, skipped when no store resolved. An errored acquire may have
-- committed our lock after its reply was lost; unlockTransform only ever clears our own lockId.
local function bestEffortUnlock(session: Session)
	local store = session.store
	if store == nil then
		return
	end
	local ok, err = pcall(store.UpdateAsync, store, session.key, makeUnlockTransform(session))
	if not ok then
		warn("PlayerData: best-effort unlock failed for " .. session.key .. ": " .. tostring(err))
	end
end

local function isAbandoned(session: Session): boolean
	return session.leaving
		or session.player.Parent ~= Players
		or _sessions[session.player] ~= session
end

-- Mid-load exit: one best-effort unlock, drop the session if it is still ours, and report Left.
local function leaveLoad(session: Session): string
	bestEffortUnlock(session)
	session.state = STATE_LEFT
	if _sessions[session.player] == session then
		_sessions[session.player] = nil
	end
	return OUTCOME_LEFT
end

local function resolveFailed(session: Session, reason: string)
	warn("PlayerData: load Failed for " .. session.player.Name .. " (" .. reason .. "); unsaved")
	session.outcome = OUTCOME_FAILED
	session.writable = false
	session.profile = deepCopy(DEFAULTS)
	session.state = STATE_RESOLVED
end

type AcquireResult = {
	outcome: string?,
	profile: Profile?,
	warnings: { string },
	heldId: string?,
	tookOver: boolean,
	malformed: boolean,
	reason: string?,
}

-- The acquire transform: decides the load outcome from the stored value. Defaults are written only
-- when the store holds nothing; a corrupt, unversioned or newer value is never overwritten.
local function makeAcquireTransform(
	session: Session,
	seed: any,
	takeOverId: string?,
	result: AcquireResult
): Transform
	return function(old: any): (any, any)
		result.outcome = nil
		result.profile = nil
		result.warnings = {}
		result.heldId = nil
		result.tookOver = false
		result.malformed = false
		result.reason = nil
		local now = os.time()
		if old == nil then
			local profile: Profile
			if seed ~= nil then
				local merged = mergeSeed(deepCopy(DEFAULTS), seed)
				local reconciled, warnings = reconcile(merged)
				profile = reconciled
				result.warnings = warnings
				result.outcome = OUTCOME_LOADED
			else
				profile = deepCopy(DEFAULTS)
				result.outcome = OUTCOME_NEW
			end
			result.profile = profile
			local value = deepCopy(profile) :: any
			value[LOCK_FIELD] = { id = session.lockId, at = now }
			return value, { session.userId }
		end
		if type(old) ~= "table" then
			result.outcome = OUTCOME_FAILED
			result.reason = "corrupt value"
			return nil, nil
		end
		local version = old.SCHEMA_VERSION
		if not isFiniteNumber(version) or version < 1 or version % 1 ~= 0 then
			result.outcome = OUTCOME_FAILED
			result.reason = "unversioned value"
			return nil, nil
		end
		if version > SCHEMA_VERSION then
			local reconciled, warnings = reconcile(old)
			result.outcome = OUTCOME_NEWER
			result.profile = reconciled
			result.warnings = warnings
			result.reason = "profile from a newer build (v" .. tostring(version) .. ")"
			return nil, nil
		end
		local lock = old[LOCK_FIELD]
		if isWellFormedLock(lock) then
			if lock.id ~= session.lockId and now - lock.at < Balance.Data.LockStaleSeconds then
				if takeOverId ~= nil and lock.id == takeOverId then
					result.tookOver = true
				else
					result.outcome = OUTCOME_HELD
					result.heldId = lock.id
					return nil, nil
				end
			end
		elseif lock ~= nil then
			result.malformed = true -- counts as stale: taken below
		end
		local value = deepCopy(old)
		local at = version
		while at < SCHEMA_VERSION do
			local migrate = MIGRATIONS[at]
			if migrate == nil then
				result.outcome = OUTCOME_FAILED
				result.reason = "missing migration from v" .. tostring(at)
				return nil, nil
			end
			-- [cycle 11] A migration that returns anything but a table is Failed and never written,
			-- so a forgotten return can never reconcile a profile into defaults.
			local migrated = migrate(value)
			if type(migrated) ~= "table" then
				result.outcome = OUTCOME_FAILED
				result.reason = "migration from v"
					.. tostring(at)
					.. " returned "
					.. typeof(migrated)
				return nil, nil
			end
			value = migrated
			at += 1
		end
		local reconciled, warnings = reconcile(value)
		result.outcome = OUTCOME_LOADED
		result.profile = reconciled
		result.warnings = warnings
		local stored = deepCopy(reconciled) :: any
		stored[LOCK_FIELD] = { id = session.lockId, at = now }
		return stored, { session.userId }
	end
end

-- The body of load, run inside xpcall. Returns the outcome.
local function loadBody(player: Player, session: Session): string
	local data = Balance.Data
	-- 2. Wait for any release of this user still running in this server.
	local waitStart = os.clock()
	while (_releasing[session.userId] or 0) > 0 do
		if os.clock() - waitStart >= data.CloseBudgetSeconds then
			warn("PlayerData: a release for " .. player.Name .. " is still running; loading anyway")
			break
		end
		RunService.Heartbeat:Wait()
		if isAbandoned(session) then
			return leaveLoad(session)
		end
	end

	-- 3. Studio only: a DevSeedJson seed for a key the store does not hold yet.
	local seed: any = nil
	if RunService:IsStudio() then
		local seedJson = ServerStorage:GetAttribute("DevSeedJson")
		if type(seedJson) == "string" then
			local decoded, value = pcall(HttpService.JSONDecode, HttpService, seedJson)
			if decoded and type(value) == "table" then
				seed = value
			else
				warn("PlayerData: DevSeedJson is not a JSON object; ignored")
			end
		end
	end

	-- The store, resolved lazily.
	local store = resolveStore()
	if store == nil then
		resolveFailed(session, "no store")
		return OUTCOME_FAILED
	end
	session.store = store

	-- 4. Acquire, with the held-lock wait and one take-over.
	local result: AcquireResult = {
		outcome = nil,
		profile = nil,
		warnings = {},
		heldId = nil,
		tookOver = false,
		malformed = false,
		reason = nil,
	}
	local hadError = false
	local heldId: string? = nil
	local heldSince = os.clock()
	local takeOverId: string? = nil
	while true do
		local transform = makeAcquireTransform(session, seed, takeOverId, result)
		local ok, err = withRetry("load " .. session.key, function(): (boolean, any)
			if _failNext > 0 then
				_failNext -= 1
				hadError = true
				return false, "dev FailNext"
			end
			local attempted, attemptError = pcall(store.UpdateAsync, store, session.key, transform)
			if not attempted then
				hadError = true
			end
			return attempted, attemptError
		end, nil)
		if isAbandoned(session) then
			return leaveLoad(session)
		end
		if not ok then
			resolveFailed(session, "every attempt errored: " .. tostring(err))
			bestEffortUnlock(session)
			return OUTCOME_FAILED
		end
		if result.outcome ~= OUTCOME_HELD then
			break
		end
		if result.heldId ~= heldId then
			heldId = result.heldId -- a different foreign lock restarts the clock
			heldSince = os.clock()
			takeOverId = nil
		end
		if os.clock() - heldSince >= data.LockWaitSeconds then
			takeOverId = heldId -- the next attempt takes it, if it is still this lock
		else
			task.wait(data.LockPollSeconds)
			if isAbandoned(session) then
				return leaveLoad(session)
			end
		end
	end

	local outcome = result.outcome or OUTCOME_FAILED
	warnList(player, result.warnings)
	if result.tookOver then
		warn("PlayerData: took over a held lock for " .. player.Name)
	end
	if result.malformed then
		warn("PlayerData: malformed lock for " .. player.Name .. "; taken as stale")
	end
	if outcome == OUTCOME_NEW or outcome == OUTCOME_LOADED then
		session.outcome = outcome
		session.writable = true
		session.profile = result.profile or deepCopy(DEFAULTS)
		session.lastSaveAt = os.clock()
		session.state = STATE_RESOLVED
	elseif outcome == OUTCOME_NEWER then
		warn(
			"PlayerData: "
				.. tostring(result.reason)
				.. " for "
				.. player.Name
				.. "; shown, never written"
		)
		session.outcome = OUTCOME_NEWER
		session.writable = false
		session.profile = result.profile or deepCopy(DEFAULTS)
		session.state = STATE_RESOLVED
	else
		resolveFailed(session, tostring(result.reason or "unknown"))
		if hadError then
			bestEffortUnlock(session)
		end
		return OUTCOME_FAILED
	end
	return outcome
end

-- Load the player's profile (yields). Returns "New", "Loaded", "Failed", "Newer" or "Left".
function PlayerData.load(player: Player): string
	local session = newSession(player)
	-- 1. Before the first yield: the attribute and the session exist.
	_sessions[player] = session
	player:SetAttribute(DATA_STATE, "Loading")
	if not _initialized then
		resolveFailed(session, "PlayerData.init has not run")
		publishLoadout(player, session.profile.loadout)
		publishWallet(player, session.profile)
		return OUTCOME_FAILED
	end
	local ok, outcome = xpcall(loadBody, function(err: any): string
		return debug.traceback(tostring(err))
	end, player, session)
	if not ok then
		warn("PlayerData: load threw for " .. player.Name .. ": " .. tostring(outcome))
		bestEffortUnlock(session)
		if _sessions[player] == session then
			resolveFailed(session, "load body threw")
			publishLoadout(player, session.profile.loadout)
			publishWallet(player, session.profile)
		else
			session.state = STATE_LEFT
		end
		return OUTCOME_FAILED
	end
	if outcome ~= OUTCOME_LEFT then
		publishLoadout(player, session.profile.loadout) -- DataState stays Loading until markReady
		publishWallet(player, session.profile)
	end
	return outcome
end

-- Main only, when an error escapes load: a resolved Failed session on defaults, never written.
function PlayerData.failSession(player: Player)
	local session = newSession(player)
	session.outcome = OUTCOME_FAILED
	session.state = STATE_RESOLVED
	_sessions[player] = session
	publishLoadout(player, session.profile.loadout)
	publishWallet(player, session.profile)
end

-- Ready for a writable session; otherwise Unsaved and one NotSaved toast.
function PlayerData.markReady(player: Player)
	if player.Parent ~= Players then
		return
	end
	local session = _sessions[player]
	if session and session.state == STATE_RESOLVED and session.writable then
		player:SetAttribute(DATA_STATE, "Ready")
	else
		player:SetAttribute(DATA_STATE, "Unsaved")
		notify(player, "NotSaved")
	end
end

-- The session stops saving: its lock is missing or taken.
local function markLost(session: Session)
	session.writable = false
	local player = session.player
	warn("PlayerData: lock missing or taken for " .. player.Name .. "; this session stops saving")
	if player.Parent == Players then
		player:SetAttribute(DATA_STATE, "Unsaved")
		notify(player, "NotSaved")
	end
end

-- One save of the session (autosave, dev SaveNow or the release). The release writes _lock = nil.
-- Returns "saved", "lost", "skipped" or "failed".
local function runSave(session: Session, kind: string): string
	local store = session.store
	if store == nil then
		return SAVE_SKIPPED
	end
	local snapshot = deepCopy(session.profile)
	local changesAtSnapshot = session.changes
	local final = kind == KIND_RELEASE
	local saveOutcome = SAVE_SKIPPED
	local function saveTransform(old: any): (any, any)
		saveOutcome = SAVE_SKIPPED
		if
			not session.writable
			or (session.outcome ~= OUTCOME_NEW and session.outcome ~= OUTCOME_LOADED)
		then
			return nil, nil
		end
		if
			type(old) ~= "table"
			or not isWellFormedLock(old[LOCK_FIELD])
			or old[LOCK_FIELD].id ~= session.lockId
		then
			saveOutcome = SAVE_LOST
			return nil, nil
		end
		local value = deepCopy(snapshot) :: any
		value[LOCK_FIELD] = if final then nil else { id = session.lockId, at = os.time() }
		saveOutcome = SAVE_SAVED
		return value, { session.userId }
	end
	local ok, err = withRetry(kind .. " " .. session.key, function(): (boolean, any)
		return pcall(store.UpdateAsync, store, session.key, saveTransform)
	end, nil)
	if not ok then
		warn("PlayerData: " .. kind .. " failed for " .. session.key .. ": " .. tostring(err))
		return SAVE_FAILED
	end
	if saveOutcome == SAVE_SAVED then
		if session.changes == changesAtSnapshot then
			session.dirty = false
		end
	elseif saveOutcome == SAVE_LOST then
		if kind == KIND_RELEASE then
			warn("PlayerData: release refused for " .. session.key .. ": lock missing or taken")
		elseif not session.releasing then
			markLost(session)
		end
	end
	return saveOutcome
end

local function autosaveThread(session: Session)
	local ok, result = pcall(runSave, session, KIND_AUTOSAVE)
	session.saving = false -- always cleared, so a thrown save never blocks the next window
	if not ok then
		warn("PlayerData: autosave threw for " .. session.key .. ": " .. tostring(result))
	end
	-- [M4] A failed save of a dirty session retries after Data.EconomyRetrySeconds, not the full
	-- AutosaveSeconds (withRetry has already spent its attempts). math.min keeps a sooner save-soon
	-- stamp set by a bank during the failed save.
	if (not ok or result == SAVE_FAILED) and session.dirty then
		local data = Balance.Data
		session.lastSaveAt = math.min(
			session.lastSaveAt,
			os.clock() - data.AutosaveSeconds + data.EconomyRetrySeconds
		)
	end
end

local function onHeartbeat(dt: number)
	_autosaveAccumulator += dt
	if _autosaveAccumulator < AUTOSAVE_TICK_SECONDS then
		return
	end
	_autosaveAccumulator = 0
	if _closing then
		return
	end
	local now = os.clock()
	for _, session in _sessions do
		if
			session.state == STATE_RESOLVED
			and session.writable
			and not session.releasing
			and not session.saving
			and session.handoff == nil
			and now - session.lastSaveAt >= Balance.Data.AutosaveSeconds
		then
			session.saving = true
			session.lastSaveAt = now
			task.spawn(autosaveThread, session)
		end
	end
end

-- Wait (Heartbeat poll) until done() or the budget (and closeDeadline once closing) runs out.
local function waitFor(done: () -> boolean, budgetSeconds: number): boolean
	local deadline = os.clock() + budgetSeconds
	while not done() do
		if os.clock() >= deadlineNow(deadline) then
			return false
		end
		RunService.Heartbeat:Wait()
	end
	return true
end

local function releaseBody(player: Player, session: Session?)
	if session == nil then
		return
	end
	local budget = Balance.Data.CloseBudgetSeconds
	if session.state == STATE_LOADING then
		session.leaving = true -- the load clears its own lock and returns Left
		if
			not waitFor(function(): boolean
				return session.state ~= STATE_LOADING
			end, budget)
		then
			warn("PlayerData: release of " .. player.Name .. " timed out waiting for its load")
			return
		end
		if session.state ~= STATE_RESOLVED then
			return
		end
		-- A load that resolved after its last check falls through to the normal release below.
	end
	if session.releasing then
		waitFor(function(): boolean
			return session.releaseDone
		end, budget)
		return
	end
	session.releasing = true -- no new autosave starts and update returns false from here on
	if session.writable then
		runSave(session, KIND_RELEASE)
	end
	session.releaseDone = true
end

-- Release the player's session (yields): one final save that clears our lock, at once.
function PlayerData.release(player: Player)
	local userId = player.UserId
	_releasing[userId] = (_releasing[userId] or 0) + 1
	local session = _sessions[player]
	local ok, err = xpcall(releaseBody, function(message: any): string
		return debug.traceback(tostring(message))
	end, player, session)
	if not ok then
		warn("PlayerData: release threw for " .. player.Name .. ": " .. tostring(err))
	end
	local remaining = (_releasing[userId] or 1) - 1
	_releasing[userId] = if remaining > 0 then remaining else nil
	if session and _sessions[player] == session then
		_sessions[player] = nil
	end
end

-- BindToClose: release every session and wait for every release in flight, within the budget.
local function closeAll()
	_closing = true
	_closeDeadline = os.clock() + Balance.Data.CloseBudgetSeconds
	if _mode == MODE_MEMORY then
		return
	end
	local toRelease: { Player } = {}
	for player, session in _sessions do
		if not session.releasing then
			table.insert(toRelease, player)
		end
	end
	for _, player in toRelease do
		task.spawn(PlayerData.release, player)
	end
	while next(_sessions) ~= nil or next(_releasing) ~= nil do
		if os.clock() >= _closeDeadline then
			warn("PlayerData: release cut by close")
			return
		end
		RunService.Heartbeat:Wait()
	end
end

-- Change the in-memory profile (never yields). False unless the session is loaded, writable and
-- not releasing ([cycle 15] or handing off). The next autosave tick saves a first tutorialComplete
-- or fightComplete at once.
-- [M4] A draft commits only when reconcile leaves it unchanged; any reconcile warning (a
-- non-finite, negative or fractional number, a missing or wrong-typed field, an unowned loadout, a
-- bad map entry) refuses the update: nothing changes, nothing is published, nothing is marked
-- dirty. An economy change pulls the next save to Data.EconomySaveDelaySeconds later (save-soon).
-- A committed no-op still returns true, so a caller that must know whether its mutator applied
-- keeps its own flag.
function PlayerData.update(player: Player, mutator: (Profile) -> ()): boolean
	local session = _sessions[player]
	if
		session == nil
		or session.state ~= STATE_RESOLVED
		or not session.writable
		or session.releasing
		or session.handoff ~= nil
	then
		return false
	end
	local draft = deepCopy(session.profile)
	local ok, err = pcall(mutator, draft)
	if not ok then
		warn("PlayerData: update mutator failed for " .. player.Name .. ": " .. tostring(err))
		return false
	end
	local profile, warnings = reconcile(draft)
	if #warnings > 0 then
		warn(
			"PlayerData: update refused for " .. player.Name .. ": " .. table.concat(warnings, "; ")
		)
		return false
	end
	local before = session.profile
	session.profile = profile
	session.dirty = true
	session.changes += 1
	local loadoutChanged = false
	for _, slot in Content.LoadoutSlots do
		if (before.loadout :: any)[slot.Field] ~= (profile.loadout :: any)[slot.Field] then
			loadoutChanged = true
		end
	end
	if loadoutChanged then
		publishLoadout(player, profile.loadout)
	end
	if
		before.doubloons ~= profile.doubloons
		or before.stats.chestsBanked ~= profile.stats.chestsBanked
		or joinedKeys(before.ownedCosmetics) ~= joinedKeys(profile.ownedCosmetics)
	then
		publishWallet(player, profile)
	end
	if
		(profile.tutorialComplete and not before.tutorialComplete)
		or (profile.fightComplete and not before.fightComplete)
	then
		session.lastSaveAt = -math.huge -- a milestone: the next autosave tick saves it
	end
	if economyChanged(before, profile) then
		-- [M4] Save-soon: the first autosave tick at least EconomySaveDelaySeconds from now writes
		-- it; a burst coalesces into one write, and nothing here yields.
		local data = Balance.Data
		session.lastSaveAt = math.min(
			session.lastSaveAt,
			os.clock() - data.AutosaveSeconds + data.EconomySaveDelaySeconds
		)
	end
	return true
end

-- A deep copy of the session profile, or nil until the load resolves.
function PlayerData.get(player: Player): Profile?
	local session = _sessions[player]
	if session == nil or session.state ~= STATE_RESOLVED then
		return nil
	end
	return deepCopy(session.profile)
end

-- The session's loadout, or DEFAULTS.loadout until loaded (and for a Failed session).
function PlayerData.getLoadout(player: Player): Loadout
	local session = _sessions[player]
	if session == nil or session.state ~= STATE_RESOLVED then
		return deepCopy(DEFAULTS.loadout)
	end
	return deepCopy(session.profile.loadout)
end

-- The saved progress for New, Loaded and Newer; nil for Failed and until loaded.
function PlayerData.getProgress(player: Player): Progress?
	local session = _sessions[player]
	if
		session == nil
		or session.state ~= STATE_RESOLVED
		or session.outcome == nil
		or session.outcome == OUTCOME_FAILED
	then
		return nil
	end
	return {
		tutorialComplete = session.profile.tutorialComplete,
		fightComplete = session.profile.fightComplete,
		treasureComplete = session.profile.stats.chestsBanked >= 1, -- [M4] derived, never saved
	}
end

-- [M4] The server's UTC day (DayMath over os.time()). In Studio only, the ServerStorage attribute
-- DevDayOffset shifts it by a whole number of days for the walkthrough drills; any other value is
-- ignored with one warning. Live servers never read it.
function PlayerData.today(): number
	local offset = 0
	if RunService:IsStudio() then
		local value = ServerStorage:GetAttribute(DEV_DAY_OFFSET_ATTRIBUTE)
		if value ~= nil then
			if type(value) == "number" and isFiniteNumber(value) and value % 1 == 0 then
				offset = value
			elseif _warnedDayOffset ~= value then
				_warnedDayOffset = value
				warn(
					"PlayerData: DevDayOffset "
						.. tostring(value)
						.. " is not a whole number; ignored"
				)
			end
		end
	end
	return DayMath.utcDay(os.time()) + offset
end

-- Loaded, writable and DataState Ready.
function PlayerData.canWrite(player: Player): boolean
	local session = _sessions[player]
	return session ~= nil
		and session.state == STATE_RESOLVED
		and session.writable
		and not session.releasing
		and session.handoff == nil
		and player:GetAttribute(DATA_STATE) == "Ready"
end

-- [cycle 15, M5b] Unfreeze one session. The attribute is cleared only while the Player's current
-- session (if any) is not itself handing off (a Studio DevHooks Rejoin reuses the Player).
local function unfreeze(player: Player, session: Session?)
	if session ~= nil then
		session.handoff = nil
	end
	local current = _sessions[player]
	if
		(current == nil or current.handoff == nil)
		and player.Parent == Players
		and player:GetAttribute(HANDOFF.Attribute) ~= nil
	then
		player:SetAttribute(HANDOFF.Attribute, nil)
	end
end

-- [cycle 15, M5b] Freeze the session for a teleport. From here update and canWrite refuse and no
-- autosave starts, so the stored snapshot stays the last word. Waits (bounded) for a running save,
-- then always writes once, keeping the lock: the write also refreshes _lock.at, so a destination
-- never meets a lock stale enough to take outright. True only when that write returned "saved";
-- anything else unfreezes and returns false with the reason, so the caller never teleports. Yields.
-- Never releases the lock: PlayerRemoving's release (or BindToClose) clears it as always, and the
-- destination's load takes it.
function PlayerData.beginHandoff(player: Player): (boolean, string)
	local session = _sessions[player]
	if
		session == nil
		or player.Parent ~= Players
		or session.state ~= STATE_RESOLVED
		or not session.writable
		or (session.outcome ~= OUTCOME_NEW and session.outcome ~= OUTCOME_LOADED)
		or session.releasing
		or session.leaving
		or session.handoff ~= nil
		or _closing
	then
		return false, "refused"
	end
	session.handoff = os.clock()
	player:SetAttribute(HANDOFF.Attribute, HANDOFF.Sailing)
	local idle = waitFor(function(): boolean
		return not session.saving
	end, Balance.Voyage.HandoffSaveWaitSeconds)
	if session.releasing or _sessions[player] ~= session then
		unfreeze(player, session)
		return false, "left"
	end
	if not idle then
		unfreeze(player, session)
		return false, "busy"
	end
	if not session.writable then
		unfreeze(player, session)
		return false, SAVE_LOST
	end
	session.saving = true
	local saveAtBefore = session.lastSaveAt
	session.lastSaveAt = os.clock()
	local ok, result = pcall(runSave, session, HANDOFF.Kind)
	session.saving = false
	if ok and result == SAVE_SAVED then
		return true, SAVE_SAVED
	end
	-- As autosaveThread: a write that did not land keeps any sooner save-soon stamp, and a dirty
	-- session whose write failed retries after Data.EconomyRetrySeconds, not AutosaveSeconds.
	session.lastSaveAt = saveAtBefore
	if (not ok or result == SAVE_FAILED) and session.dirty then
		local data = Balance.Data
		session.lastSaveAt = math.min(
			session.lastSaveAt,
			os.clock() - data.AutosaveSeconds + data.EconomyRetrySeconds
		)
	end
	unfreeze(player, session)
	return false, if ok then tostring(result) else SAVE_FAILED
end

-- [cycle 15, M5b] Unfreeze after a teleport that did not happen. It never writes the store and
-- never touches the lock or DataState: the session simply saves again as before. With no session
-- (Main's Studio devRejoin, after the release) it only clears the attribute.
function PlayerData.endHandoff(player: Player)
	unfreeze(player, _sessions[player])
end

-- [cycle 15, M5b] MatchmakingService starts no handoff once BindToClose runs.
function PlayerData.isClosing(): boolean
	return _closing
end

local function sessionForUser(userId: number): Session?
	for _, session in _sessions do
		if session.userId == userId then
			return session
		end
	end
	return nil
end

local function devSeed(userId: any, json: any): string
	if type(userId) ~= "number" or type(json) ~= "string" then
		return "bad arguments"
	end
	if sessionForUser(userId) ~= nil then
		return "busy"
	end
	local decoded, seed = pcall(HttpService.JSONDecode, HttpService, json)
	if not decoded or type(seed) ~= "table" then
		return "bad json"
	end
	local store = resolveStore()
	if store == nil then
		return "no store"
	end
	local seedOutcome = "failed"
	local function seedTransform(old: any): (any, any)
		seedOutcome = "failed"
		local lock = if type(old) == "table" then old[LOCK_FIELD] else nil
		if isWellFormedLock(lock) then
			seedOutcome = "locked"
			return nil, nil
		end
		local base = if type(old) == "table" then deepCopy(old) else deepCopy(DEFAULTS)
		local profile = reconcile(mergeSeed(base, seed))
		local value = deepCopy(profile) :: any
		value[LOCK_FIELD] = lock -- a nil or malformed lock, kept verbatim
		seedOutcome = "seeded"
		return value, { userId }
	end
	local key = keyFor(userId)
	local ok, err = withRetry("dev Seed " .. key, function(): (boolean, any)
		return pcall(store.UpdateAsync, store, key, seedTransform)
	end, nil)
	if not ok then
		return "failed: " .. tostring(err)
	end
	return seedOutcome
end

-- [M4, round 2] Writes the decoded table verbatim (no merge, no reconcile), so a drill can store a
-- v1 or a v3 profile. Only while no session exists for that user, and never over a well-formed
-- stored lock.
local function devSeedRaw(userId: any, json: any): string
	if type(userId) ~= "number" or type(json) ~= "string" then
		return "bad arguments"
	end
	if sessionForUser(userId) ~= nil then
		return "busy"
	end
	local decoded, raw = pcall(HttpService.JSONDecode, HttpService, json)
	if not decoded or type(raw) ~= "table" then
		return "bad json"
	end
	local store = resolveStore()
	if store == nil then
		return "no store"
	end
	local rawOutcome = "failed"
	local function rawTransform(old: any): (any, any)
		rawOutcome = "failed"
		if type(old) == "table" and isWellFormedLock(old[LOCK_FIELD]) then
			rawOutcome = "locked"
			return nil, nil
		end
		rawOutcome = "seeded raw"
		return deepCopy(raw), { userId }
	end
	local key = keyFor(userId)
	local ok, err = withRetry("dev SeedRaw " .. key, function(): (boolean, any)
		return pcall(store.UpdateAsync, store, key, rawTransform)
	end, nil)
	if not ok then
		return "failed: " .. tostring(err)
	end
	return rawOutcome
end

local function devSeedLock(userId: any, ageSeconds: any): string
	if type(userId) ~= "number" or not isFiniteNumber(ageSeconds) then
		return "bad arguments"
	end
	local store = resolveStore()
	if store == nil then
		return "no store"
	end
	local lockOutcome = "empty"
	local function lockTransform(old: any): (any, any)
		lockOutcome = "empty"
		if type(old) ~= "table" then
			return nil, nil
		end
		local value = table.clone(old)
		if ageSeconds == DEV_UNLOCK_AGE then
			value[LOCK_FIELD] = nil
			lockOutcome = "unlocked"
		elseif ageSeconds == DEV_JUNK_AGE then
			value[LOCK_FIELD] = DEV_JUNK_LOCK
			lockOutcome = "junked"
		elseif ageSeconds >= 0 then
			value[LOCK_FIELD] = { id = DEV_FOREIGN_LOCK_ID, at = os.time() - ageSeconds }
			lockOutcome = "locked"
		else
			lockOutcome = "bad age"
			return nil, nil
		end
		return value, { userId }
	end
	local key = keyFor(userId)
	local ok, err = withRetry("dev SeedLock " .. key, function(): (boolean, any)
		return pcall(store.UpdateAsync, store, key, lockTransform)
	end, nil)
	if not ok then
		return "failed: " .. tostring(err)
	end
	return lockOutcome
end

local function devSaveNow(player: any): string
	if typeof(player) ~= "Instance" or not player:IsA("Player") then
		return "no player"
	end
	local session = _sessions[player]
	if session == nil then
		return "no session"
	end
	if session.state ~= STATE_RESOLVED or not session.writable then
		return "refused"
	end
	if session.saving or session.releasing or session.handoff ~= nil then
		return "busy"
	end
	session.saving = true
	session.lastSaveAt = os.clock()
	local ok, result = pcall(runSave, session, KIND_SAVE_NOW)
	session.saving = false
	if not ok then
		return "failed: " .. tostring(result)
	end
	if result == SAVE_SAVED then
		return "saved"
	elseif result == SAVE_FAILED then
		return "failed"
	end
	return "refused"
end

local function devPeekStore(userId: any): string
	if type(userId) ~= "number" then
		return "bad arguments"
	end
	local store = resolveStore()
	if store == nil then
		return "no store"
	end
	local options: any = nil
	if _mode == MODE_DATASTORE then
		local getOptions = Instance.new("DataStoreGetOptions")
		getOptions.UseCache = false -- never a value up to 4 s old
		options = getOptions
	end
	local ok, value = pcall(store.GetAsync, store, keyFor(userId), options)
	if not ok then
		return "failed: " .. tostring(value)
	end
	return HttpService:JSONEncode(value)
end

local function devSession(player: any): string
	if typeof(player) ~= "Instance" or not player:IsA("Player") then
		return "no player"
	end
	local session = _sessions[player]
	if session == nil then
		return "no session"
	end
	return HttpService:JSONEncode({
		state = session.state,
		writable = session.writable,
		dirty = session.dirty,
		outcome = session.outcome,
		lockId = session.lockId,
		handoff = session.handoff ~= nil,
		loadout = session.profile.loadout,
		tutorialComplete = session.profile.tutorialComplete,
		fightComplete = session.profile.fightComplete,
		shipsSunk = session.profile.stats.shipsSunk,
		-- [M4]
		doubloons = session.profile.doubloons,
		ownedCosmetics = session.profile.ownedCosmetics,
		loginDay = session.profile.loginDay,
		loginStreak = session.profile.loginStreak,
		chestsBanked = session.profile.stats.chestsBanked,
		valueBanked = session.profile.stats.valueBanked,
		voyagesBanked = session.profile.stats.voyagesBanked,
		protectedVoyagesLeft = session.profile.stats.protectedVoyagesLeft, -- [cycle 17]
		robberies = session.profile.stats.robberies,
		timesRobbed = session.profile.stats.timesRobbed,
		dailyClaims = session.profile.dailyClaims,
	})
end

-- [M4] Runs update with a mutator that writes a bad doubloons value ("nan", "negative" or
-- "fraction"). "refused" is the pass; "applied" is a finding.
local function devUpdateProbe(player: any, kind: any): string
	if typeof(player) ~= "Instance" or not player:IsA("Player") then
		return "no player"
	end
	local value = if type(kind) == "string" then UPDATE_PROBE_VALUES[kind] else nil
	if value == nil then
		return "bad arguments"
	end
	local updated = PlayerData.update(player, function(draft: Profile)
		draft.doubloons = value
	end)
	return if updated then "applied" else "refused"
end

-- [cycle 15] Studio drills: "begin" and "end" run the real functions; "probe" runs update with a
-- no-op mutator ("applied" or "refused"), which is the freeze's proof.
local function devHandoff(player: any, mode: any): string
	if typeof(player) ~= "Instance" or not player:IsA("Player") then
		return "no player"
	end
	if mode == "begin" then
		local ok, result = PlayerData.beginHandoff(player)
		return (if ok then "ok " else "refused ") .. result
	elseif mode == "end" then
		PlayerData.endHandoff(player)
		return "ended"
	elseif mode == "probe" then
		local updated = PlayerData.update(player, function(_draft: Profile) end)
		return if updated then "applied" else "refused"
	end
	return "bad arguments"
end

-- Studio only; only Main's DevHooks reaches it (Build Order M3 drills). Returns a short string.
function PlayerData.dev(op: string, first: any, second: any): string
	if not RunService:IsStudio() then
		error("PlayerData.dev is Studio only")
	end
	if op == "Seed" then
		return devSeed(first, second)
	elseif op == "SeedLock" then
		return devSeedLock(first, second)
	elseif op == "FailNext" then
		if not isFiniteNumber(first) or first < 0 or first % 1 ~= 0 then
			return "bad arguments"
		end
		_failNext = first
		return "failing next " .. tostring(first)
	elseif op == "SaveNow" then
		return devSaveNow(first)
	elseif op == "PeekStore" then
		return devPeekStore(first)
	elseif op == "Session" then
		return devSession(first)
	elseif op == "UpdateProbe" then
		return devUpdateProbe(first, second)
	elseif op == "SeedRaw" then
		return devSeedRaw(first, second)
	elseif op == "Handoff" then
		return devHandoff(first, second)
	end
	return "unknown op"
end

-- Picks the store mode, checks the schema against Content, starts the autosave and binds
-- BindToClose. Never touches a store.
function PlayerData.init()
	if _initialized then
		return
	end
	_initialized = true
	_sessionId = HttpService:GenerateGUID(false)
	local data = Balance.Data
	if not RunService:IsStudio() then
		_mode = MODE_DATASTORE
		_storeName = data.StoreName
	else
		local requested = ServerStorage:GetAttribute("DevDataMode")
		if requested == nil then
			requested = Balance.Dev.StudioDataMode
		end
		if requested == STUDIO_STORE_REQUEST then
			local tag = ServerStorage:GetAttribute("DevStoreTag")
			if tag == nil then
				tag = Balance.Dev.StudioStoreTag
			end
			if
				type(tag) == "string"
				and #tag <= MAX_STORE_TAG_LENGTH
				and string.match(tag, STORE_TAG_PATTERN) ~= nil
			then
				_mode = MODE_DATASTORE
				_storeName = data.StoreName .. data.StudioStoreSuffix .. tag
			else
				warn("PlayerData: DevStoreTag " .. tostring(tag) .. " is not valid; using Memory")
				_mode = MODE_MEMORY
			end
		else
			if requested ~= MODE_MEMORY then
				warn(
					"PlayerData: DevDataMode "
						.. tostring(requested)
						.. " is not Store; using Memory"
				)
			end
			_mode = MODE_MEMORY
		end
	end
	ServerStorage:SetAttribute("PlayerDataMode", _mode)
	if _mode == MODE_MEMORY then
		warn("PlayerData: mode Memory (in-memory store, Studio only; nothing persists)")
	else
		warn("PlayerData: mode DataStore (store " .. tostring(_storeName) .. ")")
	end
	for _, slot in Content.LoadoutSlots do
		assert(
			(DEFAULTS.loadout :: any)[slot.Field] == slot.Default,
			"PlayerData: DEFAULTS.loadout." .. slot.Field .. " differs from " .. slot.Default
		)
	end
	RunService.Heartbeat:Connect(onHeartbeat)
	game:BindToClose(closeAll)
end

return table.freeze(PlayerData)
