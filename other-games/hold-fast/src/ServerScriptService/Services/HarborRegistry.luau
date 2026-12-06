--!strict
-- HarborRegistry [cycle 15, M5b]: the friends-routing registry, the second store module. One hash
-- map (Balance.Harbors.MapName) holds three kinds of key, each value carrying v = 1 and an at:
--   s_<psid>   { v, psid, code, at }                       a reserved harbor's access code
--   h_<psid>   { v, members, claims = { [userId] = t }, at } its members and berth claims
--   u_<userId> { v, psid, at }                             the harbor a player is in
-- A reader treats any other shape, or an at older than Harbors.FreshSeconds, as absent. The berth
-- cap is #World.HarborBerthOrder; a claim is one cancelling UpdateAsync transform (it touches no
-- Instance, never yields and resets its outcome at its top). Codes live only in server memory:
-- never in a print, an attribute, a remote payload or a dev string.
-- Live and not in Studio, the map is MemoryStoreService's, resolved lazily inside a pcall at first
-- use (never at module scope). Studio always uses the Memory adapter below. Every adapter call
-- anywhere in this file is written pcall(adapter.X, adapter, ...), inside call()'s bounded retry
-- and its token bucket (Harbors.BaseUnitsPerMinute + UnitsPerPlayerPerMinute x #Players, refilled
-- each minute; Get, Set and Remove cost 1, Update 2). An error, a timeout or an empty bucket
-- means "absent": it fails closed. While dark (every live server before M5g) every public
-- function returns failure before any engine call. Only MatchmakingService requires it, and
-- TeleportPort's Studio fake reads devCodeFor.
-- [cycle 16, M5b2] announce takes a party's members expected to follow as extra claims in the same
-- h_ transform, and forget removes one u_ (a party's reserver whose own voyage did not land).

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)

export type MemberHarbor = { psid: string, free: number }
export type SeedFriend = { id: number, psid: string, code: string, free: number }
export type SeedHarbor = { psid: string, code: string }

type MemEntry = { json: string, expires: number }
type Attempt = () -> (boolean, any)
type Transform = (old: any) -> any

local VALUE_VERSION = 1
local SERVER_PREFIX = "s_"
local HARBOR_PREFIX = "h_"
local USER_PREFIX = "u_"
local SERVER_FIELDS = 4 -- v, psid, code, at
local HARBOR_FIELDS = 4 -- v, members, claims, at
local USER_FIELDS = 3 -- v, psid, at
local COST_READ = 1 -- Get, Set and Remove
local COST_UPDATE = 2
local BUCKET_PERIOD_SECONDS = 60 -- the "per minute" of Harbors.*UnitsPerMinute, not a tunable
local THROTTLE_ERROR = "PartitionRequestsOverLimit"
local TRACE_PREFIX = "[HF-M5] "
local TRACE_ERROR_CHARS = 40
local STATE_LISTED = "listed"
local STATE_UNLISTED = "unlisted"
local STATE_FINDING = "finding"

local HarborRegistry = {}

local _initialized = false
local _live = false
local _isStudio = false
local _map: any = nil -- the resolved live hash map (live and not Studio only)
local _clockOffset = 0 -- Studio only (dev clock)
local _bucket = 0
local _bucketRefillAt = -math.huge
local _units = 0 -- units spent through call() (devUnits)
local _throttle = 0 -- Studio only (dev throttle): adapter tries that fail on purpose
local _state = STATE_UNLISTED
local _harborPsid: string? = nil
local _harborCode: string? = nil
local _closing = false
local _mem: { [string]: MemEntry } = {} -- Studio Memory adapter: key -> JSON and expiry
local _seeded: { SeedFriend } = {} -- Studio only: the seeded friends' harbors
local _seededHarbors: { SeedHarbor } = {}
local _expired: { [number]: boolean } = {} -- Studio only: seeded friends the drill expired
local _refresherStarted = false

local function now(): number
	return os.time() + (if _isStudio then _clockOffset else 0)
end

local function trace(line: string)
	if _live then
		print(TRACE_PREFIX .. line)
	end
end

local function isFiniteNumber(value: any): boolean
	return type(value) == "number" and value == value and math.abs(value) ~= math.huge
end

local function isWhole(value: any, minimum: number, maximum: number): boolean
	return isFiniteNumber(value) and value % 1 == 0 and value >= minimum and value <= maximum
end

local function isText(value: any): boolean
	return type(value) == "string" and value ~= ""
end

local function fieldCount(value: { [any]: any }): number
	local count = 0
	for _ in value do
		count += 1
	end
	return count
end

local function isFresh(at: any): boolean
	return isFiniteNumber(at) and now() - at <= Balance.Harbors.FreshSeconds
end

local function cap(): number
	return #Balance.World.HarborBerthOrder
end

-- Studio Memory mode: a module-local stand-in with the hash map's contract. JSON copies, expiry
-- against now(), a nil transform result cancels (the PlayerData _localStore contract), and it
-- yields like the service: task.wait() before and after each call, never in between, so an
-- UpdateAsync reads, transforms and writes in one segment. Table fields, so every caller writes
-- pcall(adapter.X, adapter, ...); the bodies touch only _mem and call no adapter method.
-- An expired entry reads as absent and is left in place (a dev clock move must not delete it).
local function memRead(key: string): any
	local entry = _mem[key]
	if entry == nil or entry.expires <= now() then
		return nil
	end
	return HttpService:JSONDecode(entry.json)
end

local function memWrite(key: string, value: any, expiration: number)
	_mem[key] = { json = HttpService:JSONEncode(value), expires = now() + expiration }
end

local _memoryAdapter = {
	GetAsync = function(_self: any, key: string): any
		task.wait()
		local value = memRead(key)
		task.wait()
		return value
	end,
	SetAsync = function(_self: any, key: string, value: any, expiration: number): boolean
		task.wait()
		memWrite(key, value, expiration)
		task.wait()
		return true
	end,
	UpdateAsync = function(_self: any, key: string, transform: Transform, expiration: number): any
		task.wait()
		local result = transform(memRead(key))
		if result ~= nil then
			memWrite(key, result, expiration)
		end
		task.wait()
		return result
	end,
	RemoveAsync = function(_self: any, key: string): nil
		task.wait()
		_mem[key] = nil
		task.wait()
		return nil
	end,
}

-- The adapter for this server: the Memory adapter in Studio; live, the hash map, resolved lazily
-- inside a pcall at first use. Nil while dark or when the resolve failed (fails closed).
local function adapter(): any
	if not _live then
		return nil
	end
	if _isStudio then
		return _memoryAdapter
	end
	if _map ~= nil then
		return _map
	end
	local serviceOk, service = pcall(game.GetService, game, "MemoryStoreService")
	if not serviceOk or service == nil then
		return nil
	end
	local mapOk, map = pcall(service.GetHashMap, service, Balance.Harbors.MapName)
	if not mapOk or map == nil then
		return nil
	end
	_map = map
	return map
end

local function bucketFull(): number
	local harbors = Balance.Harbors
	return harbors.BaseUnitsPerMinute + harbors.UnitsPerPlayerPerMinute * #Players:GetPlayers()
end

local function takeUnits(units: number): boolean
	local clock = os.clock()
	if clock >= _bucketRefillAt then
		_bucket = bucketFull()
		_bucketRefillAt = clock + BUCKET_PERIOD_SECONDS
	end
	if _bucket < units then
		return false
	end
	_bucket -= units
	_units += units
	return true
end

-- Every registry request: the bucket, then Harbors.RetryAttempts tries at RetryBaseSeconds x 2^n.
-- throttleable: the Studio throttle drill fails this call's tries (memberHarbor, resolveCode and
-- claim only). False, nil after a failure, with one [HF-M5] Registry line while live.
local function call(
	op: string,
	units: number,
	attempt: Attempt,
	throttleable: boolean?
): (boolean, any)
	local harbors = Balance.Harbors
	local lastError: any = "no attempt ran"
	for tryIndex = 1, harbors.RetryAttempts do
		if not takeUnits(units) then
			lastError = "bucket empty"
			break
		end
		local ok, result
		if throttleable and _throttle > 0 then
			_throttle -= 1
			ok, result = false, THROTTLE_ERROR
		else
			ok, result = attempt()
		end
		if ok then
			return true, result
		end
		lastError = result
		if tryIndex < harbors.RetryAttempts then
			task.wait(harbors.RetryBaseSeconds * 2 ^ (tryIndex - 1))
		end
	end
	trace(
		string.format(
			"Registry op=%s err=%s",
			op,
			string.sub(tostring(lastError), 1, TRACE_ERROR_CHARS)
		)
	)
	return false, nil
end

local function getValue(op: string, key: string, throttleable: boolean?): any
	local map = adapter()
	if map == nil then
		return nil
	end
	local ok, value = call(op, COST_READ, function(): (boolean, any)
		return pcall(map.GetAsync, map, key)
	end, throttleable)
	return if ok then value else nil
end

local function setValue(op: string, key: string, value: any, expiration: number): boolean
	local map = adapter()
	if map == nil then
		return false
	end
	local ok = call(op, COST_READ, function(): (boolean, any)
		return pcall(map.SetAsync, map, key, value, expiration)
	end)
	return ok
end

local function updateValue(
	op: string,
	key: string,
	transform: Transform,
	expiration: number,
	throttleable: boolean?
): (boolean, any)
	local map = adapter()
	if map == nil then
		return false, nil
	end
	return call(op, COST_UPDATE, function(): (boolean, any)
		return pcall(map.UpdateAsync, map, key, transform, expiration)
	end, throttleable)
end

local function removeValue(op: string, key: string): boolean
	local map = adapter()
	if map == nil then
		return false
	end
	local ok = call(op, COST_READ, function(): (boolean, any)
		return pcall(map.RemoveAsync, map, key)
	end)
	return ok
end

-- Readers: the exact shape, v == 1 and fresh; anything else is nil.
local function validServer(value: any, psid: string): boolean
	return type(value) == "table"
		and fieldCount(value) == SERVER_FIELDS
		and value.v == VALUE_VERSION
		and value.psid == psid
		and isText(value.code)
		and isFresh(value.at)
end

local function validUser(value: any): boolean
	return type(value) == "table"
		and fieldCount(value) == USER_FIELDS
		and value.v == VALUE_VERSION
		and isText(value.psid)
		and isFresh(value.at)
end

-- The claims map: string keys and finite number values.
local function validClaims(claims: any): boolean
	if type(claims) ~= "table" then
		return false
	end
	for key, expiresAt in claims do
		if type(key) ~= "string" or not isFiniteNumber(expiresAt) then
			return false
		end
	end
	return true
end

local function validHarbor(value: any): boolean
	return type(value) == "table"
		and fieldCount(value) == HARBOR_FIELDS
		and value.v == VALUE_VERSION
		and isWhole(value.members, 0, math.huge)
		and validClaims(value.claims)
		and isFresh(value.at)
end

-- The unexpired claims, as a fresh table.
local function liveClaims(claims: { [string]: number }): { [string]: number }
	local t = now()
	local kept: { [string]: number } = {}
	for key, expiresAt in claims do
		if expiresAt > t then
			kept[key] = expiresAt
		end
	end
	return kept
end

local function freeBerths(harbor: any): number
	return math.max(0, cap() - harbor.members - fieldCount(liveClaims(harbor.claims)))
end

local function serverValue(psid: string, code: string): any
	return { v = VALUE_VERSION, psid = psid, code = code, at = now() }
end

local function userValue(psid: string): any
	return { v = VALUE_VERSION, psid = psid, at = now() }
end

-- The h_ create rule: every h_ transform except claim and unclaim creates this when the value is
-- absent or malformed.
local function newHarbor(members: number): any
	return { v = VALUE_VERSION, members = members, claims = {}, at = now() }
end

-- A harbor's members and claims after a refresh or a join: members = count, expired claims and the
-- claims of the ids in drop pruned, created when absent or malformed.
local function membersTransform(count: number, drop: { [string]: boolean }): Transform
	return function(old: any): any
		if not validHarbor(old) then
			return newHarbor(count)
		end
		local claims = liveClaims(old.claims)
		for key in drop do
			claims[key] = nil
		end
		return { v = VALUE_VERSION, members = count, claims = claims, at = now() }
	end
end

-- The claim transform: absent or malformed cancels; members plus the other unexpired claims at the
-- cap cancels; otherwise this user's claim for Harbors.ClaimSeconds. Outcome reset at its top.
local function claimTransform(userId: number, outcome: { claimed: boolean }): Transform
	local mine = tostring(userId)
	return function(old: any): any
		outcome.claimed = false
		if not validHarbor(old) then
			return nil
		end
		local claims = liveClaims(old.claims)
		local others = 0
		for key in claims do
			if key ~= mine then
				others += 1
			end
		end
		if old.members + others >= cap() then
			return nil
		end
		local t = now()
		claims[mine] = t + Balance.Harbors.ClaimSeconds
		outcome.claimed = true
		return { v = VALUE_VERSION, members = old.members, claims = claims, at = t }
	end
end

local function presentUserIds(except: number?): { number }
	local ids: { number } = {}
	for _, player in Players:GetPlayers() do
		if player.UserId ~= except then
			table.insert(ids, player.UserId)
		end
	end
	return ids
end

-- One refresh of a listed harbor: s_ (the same code, a new at), a u_ per present player, then h_
-- (members = #Players, expired claims and present players' claims pruned, created when absent).
-- It re-Sets s_ and u_ every time, so a raced removal heals within RefreshSeconds. An empty harbor
-- writes nothing: memberLeft (the last member gone) or withdraw (the reserver never came) removed
-- its keys, and a refresh must never list an empty reserved server again.
local function refresh()
	local psid, code = _harborPsid, _harborCode
	if psid == nil or code == nil or _state ~= STATE_LISTED or _closing then
		return
	end
	if #Players:GetPlayers() == 0 then
		return
	end
	local harbors = Balance.Harbors
	setValue("refresh", SERVER_PREFIX .. psid, serverValue(psid, code), harbors.ExpirySeconds)
	local ids = presentUserIds(nil)
	local drop: { [string]: boolean } = {}
	for _, id in ids do
		drop[tostring(id)] = true
		setValue("refresh", USER_PREFIX .. id, userValue(psid), harbors.ExpirySeconds)
	end
	updateValue(
		"refresh",
		HARBOR_PREFIX .. psid,
		membersTransform(#ids, drop),
		harbors.ExpirySeconds
	)
end

function HarborRegistry.init(live: boolean, isStudio: boolean)
	if _initialized then
		return
	end
	_initialized = true
	_live = live
	_isStudio = isStudio
end

function HarborRegistry.listedState(): string
	return _state
end

-- The reserving server, before its teleport: s_ (a reserved server cannot learn its own code), h_
-- with the reserver's claim, and the reserver's u_ for ClaimSeconds, so a friend who follows during
-- the handoff or the harbor's boot finds it. The harbor's refresh then owns the keys. [cycle 16]
-- extraClaims: a party's members expected to follow, claimed in the same h_ transform (at most
-- cap - 1 of them, the reserver skipped), so no outsider takes their berths first; no u_ for them.
function HarborRegistry.announce(
	psid: string,
	code: string,
	userId: number,
	extraClaims: { number }?
): boolean
	if not _live or not isText(psid) or not isText(code) then
		return false
	end
	local harbors = Balance.Harbors
	local mine = tostring(userId)
	local extras: { string } = {}
	for _, id in extraClaims or {} do
		if #extras >= cap() - 1 then
			break
		end
		if id ~= userId then
			table.insert(extras, tostring(id))
		end
	end
	if
		not setValue(
			"announce",
			SERVER_PREFIX .. psid,
			serverValue(psid, code),
			harbors.ExpirySeconds
		)
	then
		return false
	end
	local created = updateValue("announce", HARBOR_PREFIX .. psid, function(old: any): any
		local value = if validHarbor(old) then old else newHarbor(0)
		local claims = liveClaims(value.claims)
		local expiresAt = now() + harbors.ClaimSeconds
		claims[mine] = expiresAt
		for _, key in extras do
			claims[key] = expiresAt
		end
		return { v = VALUE_VERSION, members = value.members, claims = claims, at = now() }
	end, harbors.ExpirySeconds)
	if not created then
		return false
	end
	return setValue("announce", USER_PREFIX .. userId, userValue(psid), harbors.ClaimSeconds)
end

-- After a final ReserveSolo failure: the reserver's u_, then s_ and h_.
function HarborRegistry.withdraw(psid: string, userId: number)
	if not _live or not isText(psid) then
		return
	end
	removeValue("withdraw", USER_PREFIX .. userId)
	removeValue("withdraw", SERVER_PREFIX .. psid)
	removeValue("withdraw", HARBOR_PREFIX .. psid)
end

-- [cycle 16, M5b2] A party's reserver whose own voyage did not land: its announce-time u_ goes, so no
-- friend is shown a harbor that player is not in. Only while it still names that harbor: a later
-- voyage's u_ stays. The harbor's other keys stay.
function HarborRegistry.forget(userId: number, psid: string)
	if not _live or not isText(psid) then
		return
	end
	local user = getValue("forget", USER_PREFIX .. userId)
	if type(user) == "table" and user.psid == psid then
		removeValue("forget", USER_PREFIX .. userId)
	end
end

-- The harbor a user is in, with its free berths (cap - members - unexpired claims, at least 0).
function HarborRegistry.memberHarbor(userId: number): MemberHarbor?
	if not _live then
		return nil
	end
	local user = getValue("member", USER_PREFIX .. userId, true)
	if not validUser(user) then
		return nil
	end
	local psid: string = user.psid
	local harbor = getValue("member", HARBOR_PREFIX .. psid, true)
	if not validHarbor(harbor) then
		return nil
	end
	return { psid = psid, free = freeBerths(harbor) }
end

-- The access code of a harbor, or nil. Never printed, never sent to a client.
function HarborRegistry.resolveCode(psid: string): string?
	if not _live or not isText(psid) then
		return nil
	end
	local value = getValue("resolve", SERVER_PREFIX .. psid, true)
	if not validServer(value, psid) then
		return nil
	end
	return value.code
end

-- One atomic berth claim (the harbor's four-berth cap): true only when the stored result is
-- non-nil.
function HarborRegistry.claim(psid: string, userId: number): boolean
	if not _live or not isText(psid) then
		return false
	end
	local outcome = { claimed = false }
	local ok, result = updateValue(
		"claim",
		HARBOR_PREFIX .. psid,
		claimTransform(userId, outcome),
		Balance.Harbors.ExpirySeconds,
		true
	)
	return ok and result ~= nil and outcome.claimed
end

-- Removes one claim; cancels when the value is absent or malformed.
function HarborRegistry.unclaim(psid: string, userId: number)
	if not _live or not isText(psid) then
		return
	end
	local mine = tostring(userId)
	updateValue("unclaim", HARBOR_PREFIX .. psid, function(old: any): any
		if not validHarbor(old) or old.claims[mine] == nil then
			return nil
		end
		local claims = liveClaims(old.claims)
		claims[mine] = nil
		return { v = VALUE_VERSION, members = old.members, claims = claims, at = old.at }
	end, Balance.Harbors.ExpirySeconds)
end

-- A harbor server's boot: s_<psid> for up to BootFindSeconds (backoff RetryBaseSeconds x 2^n, the
-- last wait cut to what is left). Found: listed, one refresh at once, then one every
-- RefreshSeconds while the server runs. Not found: unlisted, and it never writes anything.
function HarborRegistry.bootHarbor(psid: string)
	if not _live or not isText(psid) or _harborPsid ~= nil then
		return
	end
	local harbors = Balance.Harbors
	_state = STATE_FINDING
	local deadline = os.clock() + harbors.BootFindSeconds
	local waitSeconds = harbors.RetryBaseSeconds
	local code: string? = nil
	while true do
		local value = getValue("boot", SERVER_PREFIX .. psid, false)
		if validServer(value, psid) then
			code = value.code
			break
		end
		local left = deadline - os.clock()
		if left <= 0 then
			break
		end
		task.wait(math.min(waitSeconds, left))
		waitSeconds *= 2
	end
	if code == nil then
		_state = STATE_UNLISTED
		trace("Harbor listed=false")
		return
	end
	_harborPsid = psid
	_harborCode = code
	_state = STATE_LISTED
	trace("Harbor listed=true")
	refresh()
	while _state == STATE_LISTED and not _closing do
		task.wait(harbors.RefreshSeconds)
		refresh()
	end
end

-- A player arrived in a listed harbor: u_, s_ (the same code, a fresh at), then h_ (members =
-- #Players, this claim dropped, created when absent). While still finding, the first refresh
-- writes u_ for every present player.
function HarborRegistry.memberJoined(psid: string, userId: number)
	local code = _harborCode
	if not _live or _state ~= STATE_LISTED or psid ~= _harborPsid or code == nil then
		return
	end
	local harbors = Balance.Harbors
	setValue("joined", USER_PREFIX .. userId, userValue(psid), harbors.ExpirySeconds)
	setValue("joined", SERVER_PREFIX .. psid, serverValue(psid, code), harbors.ExpirySeconds)
	local drop = { [tostring(userId)] = true }
	local count = #presentUserIds(nil)
	updateValue(
		"joined",
		HARBOR_PREFIX .. psid,
		membersTransform(count, drop),
		harbors.ExpirySeconds
	)
end

-- A player left a listed harbor: u_, then h_ with the players still present. When none are left,
-- s_ and h_ go too, so a stale tile finds the harbor gone and never refills an empty reserved
-- server.
function HarborRegistry.memberLeft(psid: string, userId: number)
	if not _live or _state ~= STATE_LISTED or psid ~= _harborPsid then
		return
	end
	local harbors = Balance.Harbors
	removeValue("left", USER_PREFIX .. userId)
	local remaining = #presentUserIds(userId)
	if remaining > 0 then
		updateValue(
			"left",
			HARBOR_PREFIX .. psid,
			membersTransform(remaining, {}),
			harbors.ExpirySeconds
		)
		return
	end
	removeValue("left", SERVER_PREFIX .. psid)
	removeValue("left", HARBOR_PREFIX .. psid)
end

-- BindToClose (listed only): best effort within Harbors.CloseSeconds, u_ for present players, then
-- s_ and h_.
function HarborRegistry.close()
	local psid = _harborPsid
	if not _live or _state ~= STATE_LISTED or psid == nil then
		return
	end
	_closing = true
	local done = false
	task.spawn(function()
		for _, id in presentUserIds(nil) do
			removeValue("close", USER_PREFIX .. id)
		end
		removeValue("close", SERVER_PREFIX .. psid)
		removeValue("close", HARBOR_PREFIX .. psid)
		done = true
	end)
	local deadline = os.clock() + Balance.Harbors.CloseSeconds
	while not done and os.clock() < deadline do
		task.wait()
	end
end

-- Studio only ------------------------------------------------------------------------------------

local function requireStudio(label: string)
	if not _isStudio then
		error("HarborRegistry." .. label .. " is Studio only")
	end
end

-- The seeded refresher: every RefreshSeconds (paused while the dev clock is moved) it Sets s_ and
-- u_ and Updates h_ with members = cap - free and a new at, keeping unexpired claims; it never
-- clears a claim and skips entries the drill expired. It calls the adapter directly, never
-- through call(), so it spends no bucket and is never throttled.
local function seededRefresh()
	local map = adapter()
	if map == nil then
		return
	end
	local harbors = Balance.Harbors
	for _, entry in _seeded do
		if not _expired[entry.id] then
			local members = cap() - entry.free
			pcall(
				map.SetAsync,
				map,
				SERVER_PREFIX .. entry.psid,
				serverValue(entry.psid, entry.code),
				harbors.ExpirySeconds
			)
			pcall(
				map.SetAsync,
				map,
				USER_PREFIX .. entry.id,
				userValue(entry.psid),
				harbors.ExpirySeconds
			)
			pcall(map.UpdateAsync, map, HARBOR_PREFIX .. entry.psid, function(old: any): any
				if not validHarbor(old) then
					return newHarbor(members)
				end
				return {
					v = VALUE_VERSION,
					members = members,
					claims = liveClaims(old.claims),
					at = now(),
				}
			end, harbors.ExpirySeconds)
		end
	end
	for _, harbor in _seededHarbors do
		if harbor.psid ~= _harborPsid then
			pcall(
				map.SetAsync,
				map,
				SERVER_PREFIX .. harbor.psid,
				serverValue(harbor.psid, harbor.code),
				harbors.ExpirySeconds
			)
		end
	end
end

-- Seeds the Memory adapter from DevFriendsJson with no yield (init never yields): per friend or
-- error entry with a psid, s_, h_ (members = cap - free) and u_; per harbors entry, s_. Then the
-- seeded refresher starts.
function HarborRegistry.devSeed(friends: { SeedFriend }, harbors: { SeedHarbor })
	requireStudio("devSeed")
	local expiry = Balance.Harbors.ExpirySeconds
	for _, entry in friends do
		table.insert(_seeded, entry)
		memWrite(SERVER_PREFIX .. entry.psid, serverValue(entry.psid, entry.code), expiry)
		memWrite(HARBOR_PREFIX .. entry.psid, newHarbor(cap() - entry.free), expiry)
		memWrite(USER_PREFIX .. entry.id, userValue(entry.psid), expiry)
	end
	for _, harbor in harbors do
		table.insert(_seededHarbors, harbor)
		memWrite(SERVER_PREFIX .. harbor.psid, serverValue(harbor.psid, harbor.code), expiry)
	end
	if _refresherStarted or (#_seeded == 0 and #_seededHarbors == 0) then
		return
	end
	_refresherStarted = true
	task.spawn(function()
		while true do
			task.wait(Balance.Harbors.RefreshSeconds)
			if _clockOffset == 0 then
				seededRefresh()
			end
		end
	end)
end

-- Deletes a seeded friend's u_, h_ and s_ from _mem (no yield, no adapter call) and stops its
-- refresh.
function HarborRegistry.devExpire(userId: unknown): string
	requireStudio("devExpire")
	for _, entry in _seeded do
		if entry.id == userId then
			_expired[entry.id] = true
			_mem[USER_PREFIX .. entry.id] = nil
			_mem[HARBOR_PREFIX .. entry.psid] = nil
			_mem[SERVER_PREFIX .. entry.psid] = nil
			return "expired"
		end
	end
	return "unknown"
end

function HarborRegistry.devUnits(): number
	requireStudio("devUnits")
	return _units
end

-- The code in _mem's s_<psid>, seeded or announced (TeleportPort's fake only; never printed).
function HarborRegistry.devCodeFor(psid: string?): string?
	requireStudio("devCodeFor")
	if psid == nil then
		return nil
	end
	local value = memRead(SERVER_PREFIX .. psid)
	if type(value) == "table" and isText(value.code) then
		return value.code
	end
	return nil
end

local function devPeek(psid: string): string
	local harbor = memRead(HARBOR_PREFIX .. psid)
	if not validHarbor(harbor) then
		return "absent"
	end
	return string.format(
		"members=%d claims=%d free=%d code=%s",
		harbor.members,
		fieldCount(liveClaims(harbor.claims)),
		freeBerths(harbor),
		if validServer(memRead(SERVER_PREFIX .. psid), psid) then "set" else "none"
	)
end

local function devMember(userId: number?): string
	if userId == nil then
		return "absent"
	end
	local user = memRead(USER_PREFIX .. userId)
	if not validUser(user) then
		return "absent"
	end
	return string.format("psid=%s fresh=%s", user.psid, tostring(isFresh(user.at)))
end

-- Two claims (ids -1 and -2) on a harbor set to cap - 1 members, in two threads, bypassing the
-- bucket: exactly one must win.
local function devRace(psid: string): string
	local map = adapter()
	if map == nil then
		return "dark"
	end
	local key = HARBOR_PREFIX .. psid
	local expiry = Balance.Harbors.ExpirySeconds
	local setOk = pcall(map.UpdateAsync, map, key, function(_old: any): any
		return newHarbor(cap() - 1)
	end, expiry)
	if not setOk then
		return "failed"
	end
	local won, lost, finished = 0, 0, 0
	for _, racer in { -1, -2 } do
		task.spawn(function()
			local outcome = { claimed = false }
			local ok, result =
				pcall(map.UpdateAsync, map, key, claimTransform(racer, outcome), expiry)
			if ok and result ~= nil and outcome.claimed then
				won += 1
			else
				lost += 1
			end
			finished += 1
		end)
	end
	local deadline = os.clock() + Balance.Harbors.CloseSeconds
	while finished < 2 and os.clock() < deadline do
		task.wait()
	end
	return string.format("won=%d lost=%d", won, lost)
end

local function wholeArgument(text: string): number?
	local value = tonumber(text)
	if value == nil or not isWhole(value, -math.huge, math.huge) then
		return nil
	end
	return value
end

-- Studio drills (MatchmakingService.dev "Registry"): peek:<psid>, member:<userId>, race:<psid>,
-- throttle:<n>, clock:<seconds>, bucket:<n> and bucket:reset. Never a code.
function HarborRegistry.dev(arg: unknown): string
	requireStudio("dev")
	if type(arg) ~= "string" then
		return "bad arguments"
	end
	local verb, rest = string.match(arg, "^(%a+):(.+)$")
	if verb == nil or rest == nil then
		return "bad arguments"
	end
	if verb == "peek" then
		return devPeek(rest)
	elseif verb == "member" then
		return devMember(wholeArgument(rest))
	elseif verb == "race" then
		return devRace(rest)
	elseif verb == "throttle" then
		local count = wholeArgument(rest)
		if count == nil or count < 0 then
			return "bad arguments"
		end
		_throttle = count
		return "throttle n=" .. count
	elseif verb == "clock" then
		local offset = wholeArgument(rest)
		if offset == nil then
			return "bad arguments"
		end
		_clockOffset = offset
		return "clock=" .. offset
	elseif verb == "bucket" then
		_bucketRefillAt = os.clock() + BUCKET_PERIOD_SECONDS
		if rest == "reset" then
			_bucket = bucketFull()
			return "bucket=" .. _bucket
		end
		local units = wholeArgument(rest)
		if units == nil or units < 0 then
			return "bad arguments"
		end
		_bucket = units
		return "bucket=" .. units
	end
	return "bad arguments"
end

return table.freeze(HarborRegistry)
