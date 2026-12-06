--!strict
-- MatchmakingRules [cycle 14, M5a]: the pure rules of Hold Fast's server mode. It requires nothing
-- and calls no engine API: Main passes plain facts once at boot, and drills call it with tables.
-- [cycle 15, M5b] voyagesLive, graduated, route, needsFollowFacts, cleanHint and teleportRetry.
-- [cycle 16, M5b2] route gains the party rows and ReserveParty; needsPartyFacts.

export type ModeFacts = {
	isStudio: boolean, -- RunService:IsStudio()
	devMode: unknown, -- ServerStorage.DevServerMode; Main passes nil on a live server
	privateServerId: unknown, -- game.PrivateServerId
	privateServerOwnerId: unknown, -- game.PrivateServerOwnerId
	openSeaEnabled: unknown, -- Balance.Server.OpenSeaEnabled
	studioDefault: unknown, -- Balance.Dev.StudioServerMode
}

local HARBOR_MODE = "Harbor"
local OPEN_SEA_MODE = "OpenSea"

local MatchmakingRules = {}

local function asMode(value: unknown): string?
	if value == HARBOR_MODE or value == OPEN_SEA_MODE then
		return value :: any
	end
	return nil
end

-- The server mode and why.
-- Studio: a valid DevServerMode ("StudioAttribute"); no DevServerMode: Dev.StudioServerMode
-- ("StudioDefault"). An invalid DevServerMode falls to a valid Dev.StudioServerMode, and an
-- invalid Dev.StudioServerMode to Harbor (both "StudioInvalid").
-- Live: a reserved server is a Harbor ("Reserved"); any other server is a Harbor while
-- OpenSeaEnabled is not exactly true ("Disabled"), else OpenSea ("Vip" for a paid private
-- server, "Public" otherwise). A live server never reads devMode.
function MatchmakingRules.modeFor(facts: ModeFacts): (string, string)
	if facts.isStudio == true then
		local default = asMode(facts.studioDefault)
		local fallback = default or HARBOR_MODE
		if facts.devMode == nil then
			return fallback, if default then "StudioDefault" else "StudioInvalid"
		end
		local dev = asMode(facts.devMode)
		if dev then
			return dev, "StudioAttribute"
		end
		return fallback, "StudioInvalid"
	end
	local rawId = facts.privateServerId
	local rawOwner = facts.privateServerOwnerId
	local privateServerId = if type(rawId) == "string" then rawId else ""
	local ownerId = if type(rawOwner) == "number" then rawOwner else 0
	if privateServerId ~= "" and ownerId == 0 then
		return HARBOR_MODE, "Reserved"
	end
	if facts.openSeaEnabled ~= true then
		return HARBOR_MODE, "Disabled"
	end
	if privateServerId ~= "" then
		return OPEN_SEA_MODE, "Vip"
	end
	return OPEN_SEA_MODE, "Public"
end

-- [cycle 15, M5b] Voyages and friends routing. Plain values in, plain values out.

export type LiveFacts = {
	isStudio: unknown, -- RunService:IsStudio()
	openSeaEnabled: unknown, -- the Balance switch
	devDark: unknown, -- the Edit-only dark override; Main passes nil on a live server
}

export type RouteFacts = {
	live: unknown, -- the boot-fixed voyagesLive
	routeOnJoin: unknown, -- true live; in Studio only when the Edit-only route switch is true
	mode: unknown, -- ShipRegistry.serverMode()
	reason: unknown, -- ServerModeReason
	writable: unknown, -- the load outcome was New or Loaded
	graduated: unknown, -- the derived graduation
	followUserId: unknown, -- Player.FollowUserId (0 when none)
	followFriend: unknown, -- FriendsPort.isFriend(player, followUserId)
	followPresent: unknown, -- the followed user is in this server and not handing off
	followHarbor: unknown, -- the followed user's harbor is known, fresh, with a free berth
	-- [cycle 16, M5b2] Party facts: nil until MatchmakingService gathers them.
	partyId: unknown, -- the player's party id (FriendsPort.partyIdOf): text of 1..64 characters, or ""
	partyRecord: unknown, -- this server holds the party's record and this player has not sailed from it
	partyRank: unknown, -- this member's place in that record (the reserver is 1)
	partyFree: unknown, -- berths open to the party: a record's berth count, or the away entry's free
	partyPlaying: unknown, -- party members in this server already playing (decided, no voyage)
	partyHarbor: unknown, -- a party member's harbor elsewhere is confirmed (friend, registry, psid)
	partyJoiningGraduated: unknown, -- every loaded party member here still joining is graduated
}

local ROUTE = table.freeze({
	Stay = "Stay",
	ReserveSolo = "ReserveSolo",
	JoinHarbor = "JoinHarbor",
	ReserveParty = "ReserveParty", -- [cycle 16] a new harbor for the party, owned by its record
})
-- A first-pass reason no follow fact can change.
local FINAL_REASONS: { [string]: boolean } =
	table.freeze({ Dark = true, StudioOff = true, Harbor = true, Vip = true, NotSaving = true })
-- TeleportResult names worth another attempt with the same code; IsTeleporting is ignored.
local RETRY_KINDS: { [string]: string } =
	table.freeze({ Failure = "retry", Flooded = "retry", IsTeleporting = "ignore" })
local MAX_USER_ID = 2 ^ 53
local MAX_PARTY_ID_CHARS = 64 -- [cycle 16] a platform party id is a 36-character GUID

local function isWhole(value: unknown, minimum: number, maximum: number): boolean
	if type(value) ~= "number" then
		return false
	end
	local n = value :: number
	return n == n and n % 1 == 0 and n >= minimum and n <= maximum
end

-- [cycle 16] A party id: text of 1..64 characters.
local function isPartyText(value: unknown): boolean
	return type(value) == "string" and value ~= "" and #(value :: string) <= MAX_PARTY_ID_CHARS
end

-- [cycle 16] A party member past the harbor's berths keeps M5b's own default without the party: a
-- graduated player stays, any other gets a harbor of its own. MatchmakingService sends one toast.
local function partyFull(graduated: unknown): (string, string)
	if graduated == true then
		return ROUTE.Stay, "PartyFull"
	end
	return ROUTE.ReserveSolo, "PartyFull"
end

MatchmakingRules.Route = ROUTE

-- Studio: live unless the dark override is exactly true. Live: only while the switch is exactly
-- true (false in every build before M5g); a live server never reads the override.
function MatchmakingRules.voyagesLive(facts: LiveFacts): boolean
	if facts.isStudio == true then
		return facts.devDark ~= true
	end
	return facts.openSeaEnabled == true
end

-- Derived, never stored: both chains done and at least minimum banked voyages. Junk is false.
function MatchmakingRules.graduated(
	tutorialComplete: unknown,
	fightComplete: unknown,
	voyagesBanked: unknown,
	minimum: unknown
): boolean
	if tutorialComplete ~= true or fightComplete ~= true then
		return false
	end
	if type(voyagesBanked) ~= "number" or type(minimum) ~= "number" then
		return false
	end
	local banked, needed = voyagesBanked :: number, minimum :: number
	return banked == banked and needed == needed and banked >= needed
end

-- The route on join, in order: the final reasons; [cycle 16] the party in this server; the follow
-- rows; [cycle 16] the party elsewhere and a new party harbor; graduation. Only a public (or
-- Studio) open-sea server, lit and routing, with a writable session, ever returns anything but
-- Stay. A friend who is here beats a harbor entry (a stale registry key never sends a player away
-- from a friend in this server).
function MatchmakingRules.route(facts: RouteFacts): (string, string)
	if facts.live ~= true then
		return ROUTE.Stay, "Dark"
	end
	if facts.routeOnJoin ~= true then
		return ROUTE.Stay, "StudioOff"
	end
	if facts.mode ~= "OpenSea" then
		return ROUTE.Stay, "Harbor"
	end
	if facts.reason == "Vip" then
		return ROUTE.Stay, "Vip"
	end
	if facts.writable ~= true then
		return ROUTE.Stay, "NotSaving"
	end
	-- [cycle 16, M5b2] A party in this server, before any follow: its record here (a member who
	-- sailed from it is never routed back: MatchmakingService leaves partyRecord unset), then a party
	-- member already playing here (the FollowFriend precedent). An unknown fact is absent.
	local partied = isPartyText(facts.partyId)
	if partied then
		if facts.partyRecord == true then
			if
				isWhole(facts.partyRank, 1, math.huge)
				and isWhole(facts.partyFree, 0, math.huge)
				and (facts.partyRank :: number) <= (facts.partyFree :: number)
			then
				return ROUTE.JoinHarbor, "PartyHarbor"
			end
			return partyFull(facts.graduated)
		end
		if isWhole(facts.partyPlaying, 1, math.huge) then
			return ROUTE.Stay, "PartyHere"
		end
	end
	if isWhole(facts.followUserId, 1, MAX_USER_ID) and facts.followFriend == true then
		if facts.followPresent == true then
			return ROUTE.Stay, "FollowFriend"
		end
		if facts.followHarbor == true then
			return ROUTE.JoinHarbor, "FollowHarbor"
		end
	end
	-- [cycle 16, M5b2] Then, for a player who is not graduated, a party member's harbor elsewhere (a
	-- graduated player who sailed out is never pulled back), and a new harbor for the party unless
	-- everyone joining is graduated. An unknown graduation counts as not graduated.
	if partied then
		if facts.graduated ~= true and facts.partyHarbor == true then
			if isWhole(facts.partyFree, 1, math.huge) then
				return ROUTE.JoinHarbor, "PartyHarbor"
			end
			return partyFull(facts.graduated)
		end
		if facts.graduated ~= true or facts.partyJoiningGraduated ~= true then
			return ROUTE.ReserveParty, "Party"
		end
	end
	if facts.graduated == true then
		return ROUTE.Stay, "Graduated"
	end
	return ROUTE.ReserveSolo, "Ungraduated"
end

-- True when a first pass (follow facts unknown) could still change with them.
function MatchmakingRules.needsFollowFacts(reason: string, followUserId: unknown): boolean
	return FINAL_REASONS[reason] ~= true and isWhole(followUserId, 1, MAX_USER_ID)
end

-- [cycle 16] True when a first pass (party facts unknown) could still change with them: a party id
-- and a reason that is not final. A harbor, VIP, NotSaving, StudioOff or dark server never asks.
function MatchmakingRules.needsPartyFacts(reason: string, partyId: unknown): boolean
	return FINAL_REASONS[reason] ~= true and isPartyText(partyId)
end

-- A validated hint: an array (keys exactly 1..n) of at most maxIds whole ids in 1..2^53, the
-- caller and duplicates dropped. Nil for anything else. The count stops at maxIds + 1.
function MatchmakingRules.cleanHint(raw: unknown, callerId: number, maxIds: number): { number }?
	if type(raw) ~= "table" then
		return nil
	end
	local source = raw :: { [unknown]: unknown }
	local count = 0
	for _ in source do
		count += 1
		if count > maxIds then
			return nil
		end
	end
	local seen: { [number]: boolean } = {}
	local ids: { number } = {}
	for index = 1, count do
		local value = source[index]
		if not isWhole(value, 1, MAX_USER_ID) then
			return nil
		end
		local id = value :: number
		if id ~= callerId and not seen[id] then
			seen[id] = true
			table.insert(ids, id)
		end
	end
	return ids
end

-- "retry" (same code, after a backoff), "ignore" (a teleport is already under way) or "final".
function MatchmakingRules.teleportRetry(
	resultName: unknown,
	attempt: unknown,
	maxAttempts: unknown
): string
	local kind = if type(resultName) == "string" then RETRY_KINDS[resultName :: string] else nil
	if kind == "ignore" then
		return "ignore"
	end
	if
		kind == "retry"
		and isWhole(attempt, 1, math.huge)
		and isWhole(maxAttempts, 1, math.huge)
		and (attempt :: number) < (maxAttempts :: number)
	then
		return "retry"
	end
	return "final"
end

return table.freeze(MatchmakingRules)
