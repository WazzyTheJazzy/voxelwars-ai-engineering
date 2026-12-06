--!strict
-- PlayerData: the only module that reads or writes the player store. It holds each player's session
-- profile and publishes two player attributes: DataState ("Loading" | "Ready" | "Unsaved") and
-- DataSaving (true while this session's saves reach a store). It requires PlayerSchema, Balance,
-- Content and DayMath, reads Remotes.Ui_Notify, and requires no service. Ported from Giant
-- Pumpkin's PlayerData (architecture.md revision 2 A:303-309): the session lock, retries, autosave,
-- close, Studio store modes, migrations, reconcile, receipts ledger, today() and dev ops are kept;
-- the field lists are HYPE DROP's, reconcile also keeps venue, glow and settings inside their
-- Content rows, and a Studio session never fails (below).
--
-- Store: Data.StoreName (key "u_<UserId>"), UpdateAsync only, every call written
-- pcall(store.UpdateAsync, store, key, transform) inside withRetry. The store is resolved lazily by
-- the first load, never at module scope or in init. A live server always uses the real store and
-- never reads a Dev attribute; Studio uses the in-memory _localStore unless ServerStorage says
-- DevDataMode "Store" with a valid DevStoreTag, and then HypeDropPlayer_v1_Studio_<tag>. Studio
-- never opens the launch store.
--
-- Studio never fails a session (Studio API access, gate #4, may be off): when a Studio load cannot
-- use its store (no store; every attempt errored or ran past Balance.Dev.StudioLoadBudgetSeconds;
-- a corrupt, unversioned or newer value; a missing migration) or throws, the session plays Offline
-- on the schema DEFAULTS: writable, DataState "Ready", DataSaving false, nothing ever written, one
-- warn. A lost lock in Studio also keeps playing with saving off. A drill that needs the live
-- behaviour sets the ServerStorage attribute DevLiveFailures to true. A live server keeps the spec:
-- a failed load is "Failed" (DataState "Unsaved", one NotSaved toast, never written).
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
-- Writers: RhythmService (cheers, lifetimeEarned, fans, stats, tutorial 0 -> 1 -> 2),
-- ProgressionService (gear, venue, settings, glow, glowsOwned, streak, boost tokens spent, fan
-- mail, lastSeen, stats.playSeconds, tutorial 2 -> 3), MonetizationService (receipts, boost
-- tokens bought, the Gold glow) and StoryService (story). update commits only a reconcile-clean
-- draft (whole, non-negative numbers of the right type, Content-indexed values in range: venue,
-- glow, settings and the story's chapter fields) and never yields; the autosave writes it within
-- Data.AutosaveSeconds, and saveNow writes at once (ProcessReceipt's write-before-grant, and
-- ModeService's save before a story teleport). Schema v2 (reports/c4) loads every v1 save through
-- PlayerSchema.MIGRATIONS[1].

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

type Session = {
	player: Player,
	userId: number,
	key: string,
	lockId: string,
	state: string, -- "loading" | "resolved" | "left"
	outcome: string?, -- an Outcomes value once resolved
	writable: boolean,
	profile: Profile,
	dirty: boolean,
	changes: number, -- bumped by every committed update
	leaving: boolean, -- a release asked a running load to stop
	releasing: boolean,
	releaseDone: boolean,
	saving: boolean,
	store: any, -- the resolved store, or nil when none resolved (Offline sessions never have one)
	lastSaveAt: number,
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
local OUTCOME_OFFLINE = "Offline" -- Studio only: plays on defaults, writable, saving off
local OUTCOME_HELD = "Held" -- acquire only: a foreign fresh lock; never a session outcome
local SAVE_SAVED = "saved"
local SAVE_LOST = "lost"
local SAVE_SKIPPED = "skipped"
local SAVE_FAILED = "failed"
local KIND_AUTOSAVE = "autosave"
local KIND_SAVE_NOW = "SaveNow"
local KIND_RELEASE = "release"
local DATA_STATE = Content.Attributes.DataState
local DATA_SAVING = Content.Attributes.DataSaving
local DATA_STATE_LOADING = Content.Values.DataLoading
local DATA_STATE_READY = Content.Values.DataReady
local DATA_STATE_UNSAVED = Content.Values.DataUnsaved
local DEV_DATA_MODE_ATTRIBUTE = "DevDataMode" -- Studio only, set in Edit
local DEV_STORE_TAG_ATTRIBUTE = "DevStoreTag" -- Studio only, set in Edit
local DEV_SEED_JSON_ATTRIBUTE = "DevSeedJson" -- Studio only, set in Edit
local DEV_DAY_OFFSET_ATTRIBUTE = "DevDayOffset" -- Studio drills only
local DEV_LIVE_FAILURES_ATTRIBUTE = "DevLiveFailures" -- Studio drills only: fail like a live server
local DATA_MODE_ATTRIBUTE = "PlayerDataMode" -- ServerStorage, for drills: "Memory" | "DataStore"
local NOT_SAVED_MESSAGE = "NotSaved"
local KEY_PREFIX = "u_"
local LOCK_FIELD = "_lock"
local MAX_STORE_NAME_LENGTH = 50 -- the engine's DataStore name limit
local MAX_STORE_TAG_LENGTH = 20
local STORE_TAG_PATTERN = "^[%w_]+$"
local AUTOSAVE_TICK_SECONDS = 1 -- the autosave accumulator's tick, not a tunable
local MIN_VENUE = 1 -- the first Content.Venues index
local NO_CHAPTER = 0 -- story.active and story.checkpoint: none
local INTRO_SEEN_MAX = 1 -- story.introSeen is 0 or 1
local STORY_FIELDS: { string } =
	{ "introSeen", "cleared", "active", "checkpoint", "scenesSeen", "records" }
local DEV_FOREIGN_LOCK_ID = "dev-foreign"
local DEV_JUNK_LOCK = "junk"
local DEV_UNLOCK_AGE = -1
local DEV_JUNK_AGE = -2
-- Fields whose value is a set of ids: keep every string key whose value is true (glowId -> true,
-- story.scenesSeen sceneId -> true). reconcileTable applies them at every depth.
local SET_FIELDS: { [string]: boolean } = { glowsOwned = true, scenesSeen = true }
local RECEIPTS_FIELD = "receipts"
-- Whole-number maps: gear (gearId -> level) and story.records (anthemKey -> os.time()); both key
-- names are unique in the profile. stats, settings, streak, boosts and story are NOT: they are
-- nested tables and reconcile field by field against DEFAULTS.
local WHOLE_MAP_FIELDS: { [string]: boolean } = { gear = true, records = true }
-- The Studio seed fields (DevSeedJson and dev Seed): these top-level values are copied as given;
-- stats, settings, streak, boosts and story merge field by field (a story.scenesSeen or
-- story.records given replaces that map); gear is replaced wholesale (a JSON object given for it
-- replaces the stored map, so {} clears it) and glowsOwned (glowId -> true) merges into the set.
-- reconcile checks every type afterwards.
local SEED_TOP_FIELDS: { string } = {
	"cheers",
	"fans",
	"venue",
	"lifetimeEarned",
	"tutorialStep",
	"lastSeen",
	"glow",
}
local SEED_NESTED_FIELDS: { string } = { "stats", "settings", "streak", "boosts", "story" }
-- Studio-only dev UpdateProbe values: each must be refused by update.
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

-- The load outcomes PlayerData.load returns (Main logs the funnel's Spawn on New).
PlayerData.Outcomes = table.freeze({
	New = OUTCOME_NEW,
	Loaded = OUTCOME_LOADED,
	Failed = OUTCOME_FAILED,
	Newer = OUTCOME_NEWER,
	Left = OUTCOME_LEFT,
	Offline = OUTCOME_OFFLINE,
})

local _initialized = false
local _mode: string? = nil
local _storeName: string? = nil
local _store: any = nil -- the resolved real DataStore (DataStore mode only)
local _storeFailed = false -- a failed resolve makes every later load fail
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

-- True in Studio unless a drill asked for the live failure behaviour (DevLiveFailures).
local function studioNeverFails(): boolean
	return RunService:IsStudio() and ServerStorage:GetAttribute(DEV_LIVE_FAILURES_ATTRIBUTE) ~= true
end

-- A reconciled set: every string key whose value is true, unknown ids included, so a renamed row
-- never deletes something earned.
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

-- The receipts ledger: string keys with number values.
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

-- A reconciled whole-number map (gear): every non-empty string key whose value is a finite number
-- is kept, unknown ids included, and clamped to max(0, floor(x)); a non-string key, a non-number,
-- NaN or +-inf is dropped. A missing or non-table map becomes {}. One warning per change.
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

-- story.introSeen 0..1; story.cleared and story.active 0..#Content.Chapters; story.checkpoint
-- 0..#Content.Chapters[active].flow (0 while active is 0). Clamps add warnings like venue's.
local function reconcileStory(story: any, warnings: { string })
	local chapterCount = #Content.Chapters
	if story.introSeen > INTRO_SEEN_MAX then
		table.insert(warnings, "story.introSeen clamped to " .. INTRO_SEEN_MAX)
		story.introSeen = INTRO_SEEN_MAX
	end
	if story.cleared > chapterCount then
		table.insert(warnings, "story.cleared clamped to " .. chapterCount)
		story.cleared = chapterCount
	end
	if story.active > chapterCount then
		table.insert(warnings, "story.active clamped to " .. chapterCount)
		story.active = chapterCount
	end
	local chapter = Content.Chapters[story.active]
	local flowLength = if story.active > NO_CHAPTER and chapter then #chapter.flow else NO_CHAPTER
	if story.checkpoint > flowLength then
		table.insert(warnings, "story.checkpoint clamped to " .. flowLength)
		story.checkpoint = flowLength
	end
end

-- The values that index Content stay inside their rows: venue within 1..#Content.Venues, glow a
-- Content.Glows id, each setting within its Content.Settings row's min..max, and the story's
-- chapter fields (reconcileStory). A correction adds a warning, so update refuses a draft that
-- writes an out-of-range value and a load corrects a stored one.
local function reconcileContent(result: any, warnings: { string })
	local venueCount = #Content.Venues
	if result.venue < MIN_VENUE or result.venue > venueCount then
		local clamped = math.clamp(result.venue, MIN_VENUE, venueCount)
		table.insert(warnings, "venue clamped to " .. clamped)
		result.venue = clamped
	end
	if Content.GlowById[result.glow] == nil then
		table.insert(warnings, "glow " .. tostring(result.glow) .. " is not a glow; reset")
		result.glow = DEFAULTS.glow
	end
	local profileSettings = result.settings
	for _, row in Content.Settings do
		local value = profileSettings[row.key]
		if type(value) == "number" and (value < row.min or value > row.max) then
			local clamped = math.clamp(value, row.min, row.max)
			table.insert(warnings, "settings." .. row.key .. " clamped to " .. clamped)
			profileSettings[row.key] = clamped
		end
	end
	reconcileStory(result.story, warnings)
end

-- A new, reconciled profile and the list of what it changed. It never mutates raw and never warns,
-- so it is safe inside a transform: the caller warns the list once.
local function reconcile(raw: any): (Profile, { string })
	local warnings: { string } = {}
	local result = reconcileTable("", DEFAULTS, raw, warnings)
	reconcileContent(result, warnings)
	result[LOCK_FIELD] = nil -- only the lock code owns the lock
	result.SCHEMA_VERSION = SCHEMA_VERSION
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

-- Copy every string-keyed field of source into target (deep copies).
local function mergeFields(target: any, source: any)
	for field, value in source do
		if type(field) == "string" then
			target[field] = deepCopy(value)
		end
	end
end

-- Merge a Studio seed into base (see SEED_TOP_FIELDS).
local function mergeSeed(base: any, seed: any): any
	if type(seed) ~= "table" then
		return base
	end
	for _, field in SEED_TOP_FIELDS do
		if seed[field] ~= nil then
			base[field] = seed[field]
		end
	end
	for _, field in SEED_NESTED_FIELDS do
		if type(seed[field]) == "table" then
			if type(base[field]) ~= "table" then
				base[field] = {}
			end
			mergeFields(base[field], seed[field])
		end
	end
	-- Top-level maps and sets only (story.records and story.scenesSeen arrive with story above).
	local defaults = DEFAULTS :: any
	for field in WHOLE_MAP_FIELDS do
		if defaults[field] ~= nil and type(seed[field]) == "table" then
			base[field] = deepCopy(seed[field])
		end
	end
	for field in SET_FIELDS do
		if defaults[field] ~= nil and type(seed[field]) == "table" then
			if type(base[field]) ~= "table" then
				base[field] = {}
			end
			mergeFields(base[field], seed[field])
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

-- Live: a resolved Failed session on defaults, never written.
local function resolveFailed(session: Session, reason: string)
	warn("PlayerData: load Failed for " .. session.player.Name .. " (" .. reason .. "); unsaved")
	session.outcome = OUTCOME_FAILED
	session.writable = false
	session.profile = deepCopy(DEFAULTS)
	session.state = STATE_RESOLVED
end

-- Studio: a resolved Offline session on defaults, writable, with no store, so nothing is ever
-- written. Call any best-effort unlock before this (it clears the store).
local function resolveOffline(session: Session, reason: string)
	warn(
		"PlayerData: "
			.. reason
			.. " for "
			.. session.player.Name
			.. "; Studio plays this session on defaults with saving off (DataSaving false)"
	)
	session.outcome = OUTCOME_OFFLINE
	session.writable = true
	session.store = nil
	session.profile = deepCopy(DEFAULTS)
	session.dirty = false
	session.lastSaveAt = os.clock()
	session.state = STATE_RESOLVED
end

-- A load that cannot use the store: Offline in Studio, Failed on a live server. Returns the outcome.
local function failLoad(session: Session, reason: string): string
	if studioNeverFails() then
		resolveOffline(session, reason)
		return OUTCOME_OFFLINE
	end
	resolveFailed(session, reason)
	return OUTCOME_FAILED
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
			-- A migration that returns anything but a table is Failed and never written, so a
			-- forgotten return can never reconcile a profile into defaults.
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

-- The retry deadline of one acquire run: Studio gives up after StudioLoadBudgetSeconds.
local function acquireDeadline(): number?
	if RunService:IsStudio() then
		return os.clock() + Balance.Dev.StudioLoadBudgetSeconds
	end
	return nil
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
		local seedJson = ServerStorage:GetAttribute(DEV_SEED_JSON_ATTRIBUTE)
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
		return failLoad(session, "no store")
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
		end, acquireDeadline())
		if isAbandoned(session) then
			return leaveLoad(session)
		end
		if not ok then
			bestEffortUnlock(session)
			return failLoad(session, "every attempt errored: " .. tostring(err))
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
	elseif outcome == OUTCOME_NEWER and not studioNeverFails() then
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
		if hadError then
			bestEffortUnlock(session)
		end
		return failLoad(session, tostring(result.reason or "unknown"))
	end
	return outcome
end

-- Load the player's profile (yields). Returns an Outcomes value: "New", "Loaded", "Failed",
-- "Newer", "Left" or (Studio only) "Offline". DataState stays "Loading" until markReady.
function PlayerData.load(player: Player): string
	local session = newSession(player)
	-- 1. Before the first yield: the attribute and the session exist.
	_sessions[player] = session
	player:SetAttribute(DATA_STATE, DATA_STATE_LOADING)
	if not _initialized then
		return failLoad(session, "PlayerData.init has not run")
	end
	local ok, outcome = xpcall(loadBody, function(err: any): string
		return debug.traceback(tostring(err))
	end, player, session)
	if not ok then
		warn("PlayerData: load threw for " .. player.Name .. ": " .. tostring(outcome))
		bestEffortUnlock(session)
		if _sessions[player] == session then
			return failLoad(session, "load body threw")
		end
		session.state = STATE_LEFT
		return OUTCOME_FAILED
	end
	return outcome
end

-- Main only, when an error escapes load: a resolved session on defaults that is never written
-- (Failed live, Offline in Studio).
function PlayerData.failSession(player: Player)
	local session = newSession(player)
	_sessions[player] = session
	failLoad(session, "an error escaped load")
end

-- Ready (and DataSaving) for a writable session; otherwise Unsaved and one NotSaved toast.
function PlayerData.markReady(player: Player)
	if player.Parent ~= Players then
		return
	end
	local session = _sessions[player]
	if session and session.state == STATE_RESOLVED and session.writable then
		player:SetAttribute(DATA_SAVING, session.store ~= nil)
		player:SetAttribute(DATA_STATE, DATA_STATE_READY)
	else
		player:SetAttribute(DATA_SAVING, false)
		player:SetAttribute(DATA_STATE, DATA_STATE_UNSAVED)
		notify(player, NOT_SAVED_MESSAGE)
	end
end

-- The session's lock is missing or taken. Live: it stops saving and writing (Unsaved). Studio:
-- it keeps playing with saving off.
local function markLost(session: Session)
	local player = session.player
	if studioNeverFails() then
		session.store = nil
		warn(
			"PlayerData: lock missing or taken for "
				.. player.Name
				.. "; Studio plays on, saving off"
		)
		if player.Parent == Players then
			player:SetAttribute(DATA_SAVING, false)
		end
		return
	end
	session.writable = false
	warn("PlayerData: lock missing or taken for " .. player.Name .. "; this session stops saving")
	if player.Parent == Players then
		player:SetAttribute(DATA_SAVING, false)
		player:SetAttribute(DATA_STATE, DATA_STATE_UNSAVED)
		notify(player, NOT_SAVED_MESSAGE)
	end
end

-- One save of the session (autosave, SaveNow or the release). The release writes _lock = nil.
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

-- A dirty session whose write did not land tries again after Data.EconomyRetrySeconds instead of
-- the full Data.AutosaveSeconds (withRetry has already spent its attempts).
local function retrySoon(session: Session)
	if session.dirty then
		local data = Balance.Data
		session.lastSaveAt = math.min(
			session.lastSaveAt,
			os.clock() - data.AutosaveSeconds + data.EconomyRetrySeconds
		)
	end
end

local function autosaveThread(session: Session)
	local ok, result = pcall(runSave, session, KIND_AUTOSAVE)
	session.saving = false -- always cleared, so a thrown save never blocks the next window
	if not ok then
		warn("PlayerData: autosave threw for " .. session.key .. ": " .. tostring(result))
	end
	if not ok or result == SAVE_FAILED then
		retrySoon(session)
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
			and session.store ~= nil
			and not session.releasing
			and not session.saving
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

-- Change the in-memory profile (never yields). False unless the session is loaded, writable and not
-- releasing. A draft commits only when reconcile leaves it unchanged: any reconcile warning (a
-- non-finite, negative or fractional number, a missing or wrong-typed field, a bad map entry, a
-- venue, glow or setting outside its Content row) refuses the update, and then nothing changes
-- and nothing is marked dirty. The mutator runs once, inside pcall; a committed no-op still returns
-- true, so a caller that must know whether its mutator applied keeps its own flag. The next
-- autosave writes the change.
function PlayerData.update(player: Player, mutator: (Profile) -> ()): boolean
	local session = _sessions[player]
	if
		session == nil
		or session.state ~= STATE_RESOLVED
		or not session.writable
		or session.releasing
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
	session.profile = profile
	session.dirty = true
	session.changes += 1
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

-- The server's UTC day (DayMath over os.time()). In Studio only, the ServerStorage attribute
-- DevDayOffset shifts it by a whole number of days for the drills; any other value is ignored with
-- one warning. Live servers never read it.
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

-- Loaded, writable, not releasing and DataState Ready.
function PlayerData.canWrite(player: Player): boolean
	local session = _sessions[player]
	return session ~= nil
		and session.state == STATE_RESOLVED
		and session.writable
		and not session.releasing
		and player:GetAttribute(DATA_STATE) == DATA_STATE_READY
end

-- Still on the way to Ready: no session yet (PlayerAdded not handled), the load running, or a
-- writable load whose markReady has not run yet.
local function isStillLoading(player: Player, session: Session?): boolean
	if session == nil or session.state == STATE_LOADING then
		return true
	end
	return session.state == STATE_RESOLVED
		and session.writable
		and not session.releasing
		and player:GetAttribute(DATA_STATE) == DATA_STATE_LOADING
end

-- Yields until canWrite(player) (true), or until the profile resolves unwritable, the player leaves,
-- the server closes or timeoutSeconds pass (false). ProcessReceipt waits here: Roblox re-sends a
-- pending receipt when the player joins, while the profile is still loading.
function PlayerData.waitForWritable(player: Player, timeoutSeconds: number): boolean
	local deadline = os.clock() + timeoutSeconds
	while player.Parent == Players and not _closing do
		if PlayerData.canWrite(player) then
			return true
		end
		if not isStillLoading(player, _sessions[player]) or os.clock() >= deadline then
			return false
		end
		RunService.Heartbeat:Wait()
	end
	return false
end

-- Save the session at once (yields): ProcessReceipt's write-before-grant. Waits up to
-- Data.SaveNowWaitSeconds for an autosave already in flight, then writes. True only when that write
-- returned "saved"; false for a session that is not loaded and writable, is releasing, stayed busy,
-- has no store (Studio Offline), or whose write failed or found its lock missing.
function PlayerData.saveNow(player: Player): boolean
	local session = _sessions[player]
	if
		session == nil
		or session.state ~= STATE_RESOLVED
		or not session.writable
		or session.releasing
	then
		return false
	end
	local idle = waitFor(function(): boolean
		return not session.saving
	end, Balance.Data.SaveNowWaitSeconds)
	if not idle or _sessions[player] ~= session or not session.writable or session.releasing then
		return false
	end
	session.saving = true
	session.lastSaveAt = os.clock()
	local ok, result = pcall(runSave, session, KIND_SAVE_NOW)
	session.saving = false
	if not ok then
		warn("PlayerData: saveNow threw for " .. session.key .. ": " .. tostring(result))
	end
	if not ok or result == SAVE_FAILED then
		retrySoon(session)
	end
	return ok and result == SAVE_SAVED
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

-- Writes the decoded table verbatim (no merge, no reconcile), so a drill can store a corrupt,
-- unversioned or newer profile. Only while no session exists for that user, and never over a
-- well-formed stored lock.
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
	if session.store == nil then
		return "saving off"
	end
	if session.saving or session.releasing then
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
	local profile = session.profile
	return HttpService:JSONEncode({
		state = session.state,
		outcome = session.outcome,
		writable = session.writable,
		saving = session.store ~= nil,
		dirty = session.dirty,
		cheers = profile.cheers,
		fans = profile.fans,
		venue = profile.venue,
		tutorialStep = profile.tutorialStep,
		gear = profile.gear,
		drops = profile.stats.drops,
		boosts = profile.boosts,
		glow = profile.glow,
		story = profile.story,
	})
end

-- Runs update with a mutator that writes a bad cheers value ("nan", "negative" or "fraction").
-- "refused" is the pass; "applied" is a finding.
local function devUpdateProbe(player: any, kind: any): string
	if typeof(player) ~= "Instance" or not player:IsA("Player") then
		return "no player"
	end
	local value = if type(kind) == "string" then UPDATE_PROBE_VALUES[kind] else nil
	if value == nil then
		return "bad arguments"
	end
	local updated = PlayerData.update(player, function(draft: Profile)
		draft.cheers = value
	end)
	return if updated then "applied" else "refused"
end

-- Studio only; only Main's DevHooks reaches it. Returns a short string.
function PlayerData.dev(op: string, first: any, second: any): string
	if not RunService:IsStudio() then
		error("PlayerData.dev is Studio only")
	end
	if op == "Seed" then
		return devSeed(first, second)
	elseif op == "SeedRaw" then
		return devSeedRaw(first, second)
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
	end
	return "unknown op"
end

-- The schema and Content must agree: every Content.Settings key with its default, the default
-- glows, every Content.Boosts field, and the six story fields. A mismatch is a build error, raised
-- at boot.
local function checkSchemaAgainstContent()
	for _, row in Content.Settings do
		if DEFAULTS.settings[row.key] ~= row.default then
			error(
				"PlayerData: PlayerSchema settings." .. row.key .. " differs from Content.Settings"
			)
		end
	end
	if Content.GlowById[DEFAULTS.glow] == nil then
		error("PlayerData: PlayerSchema glow " .. DEFAULTS.glow .. " is not a Content.Glows id")
	end
	for glowId in DEFAULTS.glowsOwned do
		if Content.GlowById[glowId] == nil then
			error("PlayerData: PlayerSchema glowsOwned " .. glowId .. " is not a Content.Glows id")
		end
	end
	for _, row in Content.Boosts do
		if DEFAULTS.boosts[row.field] == nil then
			error(
				"PlayerData: Content.Boosts field " .. row.field .. " is not in PlayerSchema boosts"
			)
		end
	end
	local storyDefaults = DEFAULTS.story :: any
	for _, field in STORY_FIELDS do
		if storyDefaults[field] == nil then
			error("PlayerData: PlayerSchema DEFAULTS.story lacks " .. field)
		end
	end
end

-- Checks the schema against Content, picks the store mode, starts the autosave and binds
-- BindToClose. Never touches a store.
function PlayerData.init()
	if _initialized then
		return
	end
	checkSchemaAgainstContent()
	_initialized = true
	_sessionId = HttpService:GenerateGUID(false)
	local data = Balance.Data
	if not RunService:IsStudio() then
		_mode = MODE_DATASTORE
		_storeName = data.StoreName
	else
		local requested = ServerStorage:GetAttribute(DEV_DATA_MODE_ATTRIBUTE)
		if requested == nil then
			requested = Balance.Dev.StudioDataMode
		end
		if requested == STUDIO_STORE_REQUEST then
			local tag = ServerStorage:GetAttribute(DEV_STORE_TAG_ATTRIBUTE)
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
	ServerStorage:SetAttribute(DATA_MODE_ATTRIBUTE, _mode)
	if _mode == MODE_MEMORY then
		warn("PlayerData: mode Memory (in-memory store, Studio only; nothing persists)")
	else
		warn("PlayerData: mode DataStore (store " .. tostring(_storeName) .. ")")
	end
	RunService.Heartbeat:Connect(onHeartbeat)
	game:BindToClose(closeAll)
end

return table.freeze(PlayerData)
