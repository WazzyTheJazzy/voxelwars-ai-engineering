--!strict
-- FriendsPort [cycle 15, M5b]: the only file that names IsFriendsWith. One question, "is this
-- user the player's friend?", answered live by IsFriendsWithAsync in a pcall (an error is "no"),
-- and in Studio by a fake built from the Edit-only DevFriendsJson (MatchmakingService passes the
-- synthetic friend and error ids), so no real friend of anyone reaches a Studio drill. Every
-- verdict, errors too, is cached per pair for Friends.CacheSeconds. While dark (every live server
-- before M5g) isFriend is false before any engine call. Requires Balance.
-- [cycle 16, M5b2] The party questions too; the only file that names SocialService, PartyId or
-- GetPartyAsync: partyIdOf (Player.PartyId, server-only), partyPeers (the players here with that id;
-- no call), partyAway (SocialService:GetPartyAsync in a pcall) and the pure awayRows (this place's
-- members in another private or reserved server, as userId and PrivateServerId only; the JobId is
-- compared and dropped, and no access code is ever read). One answer per party for
-- Party.CacheSeconds. While dark each answers "", {} or nil before any property read or engine
-- call; Studio answers from the NextJoinFacts fake.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)

type Verdict = { friend: boolean, at: number }
export type AwayMember = { userId: number, psid: string } -- [cycle 16]
export type PartyFake = { id: string, fails: boolean, away: { AwayMember } } -- [cycle 16] Studio
type PartyAnswer = { members: { AwayMember }?, at: number } -- [cycle 16]

local MAX_USER_ID = 2 ^ 53
local FAKE_ERROR = "fake friends error"
local MAX_PARTY_ID_CHARS = 64 -- [cycle 16] a platform party id is a 36-character GUID
local FAKE_PARTY_ERROR = "fake party error" -- [cycle 16]

local FriendsPort = {}

local _initialized = false
local _live = false
local _fake = false
local _friendsSet: { [number]: boolean } = {} -- Studio fake
local _errorsSet: { [number]: boolean } = {} -- Studio fake: these ids throw
local _cache: { [Player]: { [number]: Verdict } } = {}
local _calls = 0 -- Studio fake: calls that were not cached
local _social: any = nil -- [cycle 16] SocialService, resolved at first live use (never in Studio)
local _partyFakes: { [number]: PartyFake } = {} -- [cycle 16] Studio fake, by UserId
local _partyCache: { [string]: PartyAnswer } = {} -- [cycle 16] by party id
local _partyCalls = 0 -- [cycle 16] Studio fake: partyAway answers that were not cached

function FriendsPort.init(
	live: boolean,
	isStudio: boolean,
	devFriends: { number }?,
	devErrors: { number }?
)
	if _initialized then
		return
	end
	_initialized = true
	_live = live
	_fake = isStudio
	if not isStudio then
		return
	end
	for _, id in devFriends or {} do
		_friendsSet[id] = true
	end
	for _, id in devErrors or {} do
		_errorsSet[id] = true
	end
end

-- True only for a verified friend. Dark: false. A cached verdict younger than
-- Friends.CacheSeconds answers at once; otherwise one call (it yields live), cached whatever it
-- says. A departed player's verdict is never cached.
function FriendsPort.isFriend(player: Player, userId: number): boolean
	if not _live then
		return false
	end
	if
		type(userId) ~= "number"
		or userId ~= userId
		or userId % 1 ~= 0
		or userId < 1
		or userId > MAX_USER_ID
	then
		return false
	end
	local perPlayer = _cache[player]
	local cached = if perPlayer then perPlayer[userId] else nil
	if cached ~= nil and os.clock() - cached.at < Balance.Friends.CacheSeconds then
		return cached.friend
	end
	local friend: boolean
	if _fake then
		_calls += 1
		local ok, result = pcall(function(): boolean
			if _errorsSet[userId] then
				error(FAKE_ERROR)
			end
			return _friendsSet[userId] == true
		end)
		friend = ok and result == true
	else
		local ok, result = pcall(player.IsFriendsWithAsync, player, userId)
		friend = ok and result == true
	end
	if player.Parent == Players then
		local verdicts = _cache[player]
		if verdicts == nil then
			verdicts = {}
			_cache[player] = verdicts
		end
		verdicts[userId] = { friend = friend, at = os.clock() }
	end
	return friend
end

-- Main's leave, through MatchmakingService.clear: the player's verdicts go.
function FriendsPort.clear(player: Player)
	_cache[player] = nil
end

-- [cycle 16] A whole user id in 1..2^53.
local function isUserId(value: unknown): boolean
	if type(value) ~= "number" then
		return false
	end
	local n = value :: number
	return n == n and n % 1 == 0 and n >= 1 and n <= MAX_USER_ID
end

-- [cycle 16] Player.PartyId, or "" while dark, outside a party, in Studio without a fake, on a read
-- error, or for anything that is not text of at most 64 characters.
function FriendsPort.partyIdOf(player: Player): string
	if not _live then
		return ""
	end
	if _fake then
		local fake = _partyFakes[player.UserId]
		return if fake then fake.id else ""
	end
	local ok, value = pcall(function(): any
		return (player :: any).PartyId
	end)
	if ok and type(value) == "string" and #value <= MAX_PARTY_ID_CHARS then
		return value
	end
	return ""
end

-- [cycle 16] The other players in this server with this party id: no call, no yield. None while
-- dark, in Studio (one player; MatchmakingService adds the synthetic members) or with no id.
function FriendsPort.partyPeers(player: Player, partyId: string): { Player }
	local peers: { Player } = {}
	if not _live or _fake or partyId == "" then
		return peers
	end
	for _, other in Players:GetPlayers() do
		if other ~= player and FriendsPort.partyIdOf(other) == partyId then
			table.insert(peers, other)
		end
	end
	return peers
end

-- [cycle 16] Pure: the party rows of this place in another server that is private or reserved, at
-- most maxRows read, as { userId, psid } in the given order. Only UserId, PlaceId, JobId and
-- PrivateServerId are read; the JobId is compared and dropped. Nil when rows is not a table.
function FriendsPort.awayRows(
	rows: unknown,
	placeId: number,
	jobId: string,
	maxRows: number
): { AwayMember }?
	if type(rows) ~= "table" then
		return nil
	end
	local list = rows :: { any }
	local away: { AwayMember } = {}
	for index = 1, math.min(#list, maxRows) do
		local row = list[index]
		if type(row) == "table" then
			local userId, psid = row.UserId, row.PrivateServerId
			if
				isUserId(userId)
				and row.PlaceId == placeId
				and type(row.JobId) == "string"
				and row.JobId ~= jobId
				and type(psid) == "string"
				and psid ~= ""
			then
				table.insert(away, { userId = userId, psid = psid })
			end
		end
	end
	return away
end

-- [cycle 16] One live GetPartyAsync, filtered by awayRows; nil on any error. SocialService is
-- resolved here, at first use, in a pcall.
local function livePartyAway(partyId: string): { AwayMember }?
	local social = _social
	if social == nil then
		local found, service = pcall(game.GetService, game, "SocialService")
		if not found or service == nil then
			return nil
		end
		social = service
		_social = service
	end
	local ok, rows = pcall(social.GetPartyAsync, social, partyId)
	if not ok then
		return nil
	end
	return FriendsPort.awayRows(rows, game.PlaceId, game.JobId, Balance.Party.MaxMembers)
end

-- [cycle 16] The party's members in a harbor of this place on another server: { userId, psid }, in
-- the platform's order (invite acceptance). Nil while dark and on any error (fail closed: no away
-- fact). Every answer, an error too, is cached per party for Party.CacheSeconds; it yields live.
function FriendsPort.partyAway(player: Player, partyId: string): { AwayMember }?
	if not _live or partyId == "" then
		return nil
	end
	local clock = os.clock()
	for id, answer in _partyCache do
		if clock - answer.at >= Balance.Party.CacheSeconds then
			_partyCache[id] = nil
		end
	end
	local cached = _partyCache[partyId]
	if cached ~= nil then
		return cached.members
	end
	local members: { AwayMember }? = nil
	if _fake then
		_partyCalls += 1
		local fake = _partyFakes[player.UserId]
		local ok, result = pcall(function(): { AwayMember }
			if fake == nil or fake.id ~= partyId then
				return {}
			end
			if fake.fails then
				error(FAKE_PARTY_ERROR)
			end
			return table.clone(fake.away)
		end)
		members = if ok then result else nil
	else
		members = livePartyAway(partyId)
	end
	_partyCache[partyId] = { members = members, at = os.clock() }
	return members
end

-- Studio only: the fake calls made so far (the Voyage read's friendCalls).
function FriendsPort.devCalls(): number
	if not _fake then
		error("FriendsPort.devCalls is Studio only")
	end
	return _calls
end

-- [cycle 16] Studio only: the party fake for one user, set by MatchmakingService at each Studio join
-- from NextJoinFacts (nil clears it). Keyed by UserId, so a DevHooks Rejoin's clear keeps it.
function FriendsPort.devSetParty(userId: number, fake: PartyFake?)
	if not _fake then
		error("FriendsPort.devSetParty is Studio only")
	end
	_partyFakes[userId] = fake
end

-- [cycle 16] Studio only: the partyAway answers that were not cached (the Voyage read's partyCalls).
function FriendsPort.devPartyCalls(): number
	if not _fake then
		error("FriendsPort.devPartyCalls is Studio only")
	end
	return _partyCalls
end

return table.freeze(FriendsPort)
