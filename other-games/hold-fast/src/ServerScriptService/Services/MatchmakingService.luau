--!strict
-- MatchmakingService [cycle 15, M5b]: voyages and friends routing. It owns the route on join
-- (Main.joinData, before finishJoin), Voyage_Request, Harbor_FriendHint and Harbor_Join, the
-- Harbor_FriendList push, the VoyageBoard clone and its VoyagePrompt, the handoff runner (the
-- teleport attempts, their retries and the watchdog) and the derived Graduated. It writes the
-- player attributes Graduated and VoyageOpen and, in Studio only, ReplicatedStorage.DevFriendNames.
-- Dark until M5g, by one predicate: Main passes voyagesLive once at boot. While it is false, each of
-- the three remotes runs its rate limit and then returns, onJoin returns false as its first
-- statement, init reads no Dev attribute, and no board, attribute, loop, seed, port call or print
-- happens. Lit (Studio, or a live server with the switch on), the ports are TeleportPort,
-- FriendsPort and HarborRegistry, each with a Studio fake.
-- [cycle 16, M5b2] Party routing at join: the party facts (FriendsPort), one server-local record per
-- party that owns its harbor's reservation and announce, and one JoinParty hand per member, each
-- with its own beginHandoff, claim and single-player teleport on the record's code.
-- The client sends intent or an index only: a destination index into Content.Voyages, a hint of
-- ids it thinks are online friends (validated and verified here), or an index and a version into
-- this player's own verified list. No remote ever accepts a code or an id to teleport to, and no
-- code reaches an attribute, a payload, a print or a dev string.
-- Every voyage keeps the data lock: PlayerData.beginHandoff writes once with the lock kept before
-- any teleport, and a teleport that does not happen ends in PlayerData.endHandoff.
-- Requires Balance, Content, MatchmakingRules, RateLimiter, ShipRegistry, PlayerData,
-- BoardingService, CargoService, TeleportPort, FriendsPort and HarborRegistry; only Main requires
-- it.

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local BoardingService = require(script.Parent.BoardingService)
local CargoService = require(script.Parent.CargoService)
local FriendsPort = require(script.Parent.FriendsPort)
local HarborRegistry = require(script.Parent.HarborRegistry)
local MatchmakingRules = require(script.Parent.MatchmakingRules)
local PlayerData = require(script.Parent.PlayerData)
local RateLimiter = require(script.Parent.RateLimiter)
local ShipRegistry = require(script.Parent.ShipRegistry)
local TeleportPort = require(script.Parent.TeleportPort)

-- Every name this module uses, in one frozen table.
local VOYAGE = table.freeze({
	-- RateLimiter keys (Balance.RemoteCooldowns rows), never a remote lookup
	RequestKey = "Voyage_Request",
	HintKey = "Harbor_FriendHint",
	JoinKey = "Harbor_Join",
	PromptKey = "VoyagePrompt",
	-- attributes this module writes (player) or reads
	OpenAttribute = "VoyageOpen",
	GraduatedAttribute = "Graduated",
	FriendNamesAttribute = "DevFriendNames", -- ReplicatedStorage, Studio only
	HandoffAttribute = "Handoff", -- PlayerData's; read for the dev report only
	ChestsBankedAttribute = "ChestsBanked",
	AtHelmAttribute = "AtHelm",
	AtCannonAttribute = "AtCannon",
	SinkingAttribute = "Sinking",
	AfterTreasureAttribute = "AfterTreasure",
	-- Edit-only ServerStorage attributes, read once in init in a lit Studio only
	DevRouteOnJoin = "DevRouteOnJoin",
	DevFriendsJson = "DevFriendsJson",
	DevHarborId = "DevHarborId",
	DevTeleportScript = "DevTeleportScript",
	-- world
	TemplatesFolder = "WorldTemplates",
	BoardName = "VoyageBoard",
	BoardPartName = "Board",
	PromptName = "VoyagePrompt",
	MapFolder = "Map",
	CoveFolder = "HarborCove",
	HullRootName = "HullRoot",
	-- modes, rows, outcomes and labels
	HarborMode = "Harbor",
	OpenSeaMode = "OpenSea",
	OpenSeaRow = "OpenSea", -- the Content.Voyages row that sails to the open sea
	ReservedReason = "Reserved",
	OutcomeNew = "New",
	OutcomeLoaded = "Loaded",
	LabelOpenSea = "OpenSea",
	LabelReserveSolo = "ReserveSolo",
	LabelJoinHarbor = "JoinHarbor",
	LabelJoinParty = "JoinParty", -- [cycle 16] a member's hand into its party's record harbor
	ListedState = "listed",
	DevEndArgument = "end", -- VoyageFake "end"
	DevExpirePrefix = "expire:", -- VoyageFake "expire:<userId>"
	-- teleport results and retry decisions (MatchmakingRules.teleportRetry)
	ResultFailure = "Failure",
	ResultFlooded = "Flooded",
	ResultGameFull = "GameFull",
	ResultGameEnded = "GameEnded",
	DecisionRetry = "retry",
	DecisionIgnore = "ignore",
	HandoffLost = "lost",
	HandoffLeft = "left",
	-- the evidence prefix: every line printed here starts with it (only while live)
	Trace = "[HF-M5] ",
	GatherPollSeconds = 0.25, -- the follow gather's poll for a friend's psid (not a tunable)
	MaxUserId = 2 ^ 53,
})

-- The refusal tags (the Voyage read's refused=).
local TAG = table.freeze({
	Distance = "Distance",
	Closing = "Closing",
	Busy = "Busy",
	Cooldown = "Cooldown",
	Cargo = "Cargo",
	Moor = "Moor",
	NotSaving = "NotSaving",
	Index = "Index",
	Mode = "Mode",
	Graduation = "Graduation",
	Version = "Version",
	Full = "Full",
	Gone = "Gone",
	Claim = "Claim",
	Friend = "Friend",
	Handoff = "Handoff",
	Failed = "Failed",
	Timeout = "Timeout",
	DevEnd = "DevEnd",
})

-- The Content.Messages rows this module sends.
local MESSAGE = table.freeze({
	BankFirst = "BankFirst",
	MoorFirst = "MoorFirst",
	FriendHarborGone = "FriendHarborGone",
	VoyageFailed = "VoyageFailed",
	NotSavingVoyage = "NotSavingVoyage",
	PartyHarborFull = "PartyHarborFull", -- [cycle 16]
})

-- [cycle 16, M5b2] Party routing names: record states, the NextJoinFacts member places, the route
-- reasons this module acts on, the Party line's "not asked" and the Studio synthetic id range.
local PARTY = table.freeze({
	Reserving = "reserving",
	Ready = "ready",
	Failed = "failed",
	AtJoining = "joining", -- here, loaded and still joining (graduation from the fake)
	AtPlaying = "playing", -- here, playing (decided, no voyage)
	AtSailing = "sailing", -- went ahead into this server's record (Studio seeds the record)
	AtAway = "away", -- in a harbor on another server (the fake partyAway row)
	HarborReason = "PartyHarbor",
	FullReason = "PartyFull",
	NotAsked = "-",
	DevIdMin = 9000000001, -- Studio synthetic ids only (the DevFriendsJson range)
	DevIdMax = 9000000099,
	DevMaxMembers = 5,
	DevMaxIdChars = 64,
})

-- [cycle 16] One party's harbor in this server: it owns the reservation and the announce; every
-- member's JoinParty hand waits for it and then claims its own berth. Server memory only.
type PartyRecord = {
	state: string, -- PARTY.Reserving | Ready | Failed
	psid: string?,
	code: string?, -- server memory only
	listed: boolean, -- announce succeeded: members claim berths; false: they sail unclaimed
	first: number, -- the reserver (announce's userId)
	order: { number }, -- the members' places, the reserver first; a place above the berths overflows
	open: number, -- JoinParty hands not yet ended
	landed: boolean, -- a member's teleport may have arrived: the harbor is never withdrawn
	departed: { [number]: boolean }, -- members whose sent hand ended: the record is absent for them
	firstFailed: boolean, -- the reserver's hand ended without landing: its u_ must go
	expiresAt: number, -- os.clock(): no longer joinable from here after this (Party.RecordSeconds)
}
type PartyLocal = {
	record: PartyRecord?,
	joining: { number },
	joiningGraduated: boolean,
	playing: number,
	rank: number,
}
type AwayFound = { ok: string, psid: string?, free: number }
type DevPartyMember = { id: number, at: string, graduated: boolean, psid: string? } -- Studio fake
type DevParty = { id: string, fails: boolean, members: { DevPartyMember } } -- Studio fake

type Target = {
	label: string, -- VOYAGE.LabelOpenSea | LabelReserveSolo | LabelJoinHarbor | LabelJoinParty
	kind: string, -- TeleportPort.Kind
	psid: string?, -- a harbor's PrivateServerId (JoinHarbor; ReserveSolo after its reserve)
	friendUserId: number?, -- a JoinHarbor from the remote: re-verified before the handoff
	party: PartyRecord?, -- [cycle 16] JoinParty only
}

type Resume = (Player, boolean?) -> ()

type Hand = {
	target: Target,
	code: string?, -- server memory only
	attempt: number,
	inFlight: boolean,
	failedAttempt: number,
	sent: boolean,
	deadline: number,
	resume: Resume?,
	claimed: boolean,
}

type Entry = { userId: number, psid: string, free: number }
type FriendList = { version: number, entries: { Entry } }
type NextFacts = { followUserId: number?, followPresent: boolean?, party: DevParty? }
type Gathered = { friend: boolean?, present: boolean?, harbor: boolean?, psid: string? }
type DevFriend = { id: number, name: string, psid: string?, code: string?, free: number? }
type DevHarbor = { psid: string, code: string }
type DevWorld = { friends: { DevFriend }, errors: { DevFriend }, harbors: { DevHarbor } }
export type InitOptions = { live: boolean, isStudio: boolean, reason: string }

local function remoteEvent(name: string): RemoteEvent
	local folder = ReplicatedStorage:FindFirstChild("Remotes")
	local remote = folder and folder:FindFirstChild(name)
	if remote and remote:IsA("RemoteEvent") then
		return remote
	end
	error("MatchmakingService: ReplicatedStorage.Remotes." .. name .. " is missing")
end

local Remotes = {
	Voyage_Request = remoteEvent("Voyage_Request"),
	Harbor_FriendHint = remoteEvent("Harbor_FriendHint"),
	Harbor_Join = remoteEvent("Harbor_Join"),
	Harbor_FriendList = remoteEvent("Harbor_FriendList"),
	Ui_Notify = remoteEvent("Ui_Notify"),
}

local MatchmakingService = {}

local _initialized = false
local _live = false
local _isStudio = false
local _reason = ""
local _harborId: string? = nil
local _routeOnJoin = false
local _board: BasePart? = nil
local _openAt: { [Player]: BasePart } = {}
local _hand: { [Player]: Hand } = {}
local _voyages: { [Player]: number } = {}
local _failUntil: { [Player]: number } = {}
local _verified: { [Player]: FriendList } = {}
local _listSeq = 0 -- module-wide: every new list takes the next version, so none goes backwards
local _hintBusy: { [Player]: boolean } = {}
local _gradConn: { [Player]: RBXScriptConnection } = {}
local _refused: { [Player]: string } = {}
local _nextFacts: { [number]: NextFacts } = {} -- Studio only, by UserId (survives a DevHooks Rejoin)
local _parties: { [string]: PartyRecord } = {} -- [cycle 16] by party id; server memory only
local _decided: { [Player]: boolean } = {} -- [cycle 16] onJoin has decided this player's route
local _joinWritable: { [Player]: boolean } = {} -- [cycle 16] this join's load was New or Loaded (set before decideJoin's first yield)
local _hints = 0 -- accepted hints, server-wide
local _accumulator = 0

-- Helpers ---------------------------------------------------------------------------------------

local function trace(format: string, ...: any)
	if _live then
		print(VOYAGE.Trace .. string.format(format, ...))
	end
end

local function isWhole(value: unknown, minimum: number, maximum: number): boolean
	if type(value) ~= "number" then
		return false
	end
	local n = value :: number
	return n == n and n % 1 == 0 and n >= minimum and n <= maximum
end

local function isText(value: unknown): boolean
	return type(value) == "string" and value ~= ""
end

local function notify(player: Player, messageId: string)
	local messageIndex = Content.MessageIndex[messageId]
	if messageIndex and player.Parent == Players then
		Remotes.Ui_Notify:FireClient(player, messageIndex)
	end
end

local function refuse(player: Player, tag: string, messageId: string?): boolean
	if player.Parent == Players then
		_refused[player] = tag
	end
	if messageId ~= nil then
		notify(player, messageId)
	end
	return false
end

-- Graduation is derived, never stored: MatchmakingRules.graduated() over the session profile. A
-- missing profile (not loaded, or left) is not graduated.
local function graduatedOf(player: Player): boolean
	local profile = PlayerData.get(player)
	if profile == nil then
		return false
	end
	return MatchmakingRules.graduated(
		profile.tutorialComplete,
		profile.fightComplete,
		profile.stats.voyagesBanked,
		Balance.Graduation.MinBankedVoyages
	)
end

local function publishGraduated(player: Player)
	if player.Parent == Players then
		player:SetAttribute(VOYAGE.GraduatedAttribute, graduatedOf(player))
	end
end

local function closePanel(player: Player)
	_openAt[player] = nil
	if player.Parent == Players then
		player:SetAttribute(VOYAGE.OpenAttribute, false)
	end
end

local function sendList(player: Player, list: FriendList)
	local payload: { { userId: number, freeBerths: number } } = {}
	for _, entry in list.entries do
		table.insert(payload, { userId = entry.userId, freeBerths = entry.free })
	end
	if player.Parent == Players then
		Remotes.Harbor_FriendList:FireClient(player, list.version, payload)
	end
end

-- Party records [cycle 16, M5b2] ----------------------------------------------------------------

-- This server's record for a party, or nil. A failed record, or an idle one past its time, is
-- dropped here.
local function liveRecord(partyId: string): PartyRecord?
	local record = _parties[partyId]
	if record == nil then
		return nil
	end
	if record.state == PARTY.Failed or (record.open == 0 and os.clock() >= record.expiresAt) then
		_parties[partyId] = nil
		return nil
	end
	return record
end

-- Withdraws a ready harbor that no member can have reached: no hand left open, and none landed.
local function closeIfIdle(record: PartyRecord)
	local psid = record.psid
	if record.state ~= PARTY.Ready or record.open > 0 or record.landed or psid == nil then
		return
	end
	record.state = PARTY.Failed
	task.spawn(HarborRegistry.withdraw, psid, record.first)
end

-- One member's JoinParty hand ended (finish) or was cleared (a leave). landed: its teleport may have
-- arrived (a sent hand the player left during, or a Timeout after a send); that member never routes
-- into this record again. A reserver that did not land loses its announce-time u_ at once, or right
-- after the announce when the reservation is still running (reserveParty).
local function partyHandDone(record: PartyRecord, userId: number, landed: boolean)
	record.open = math.max(0, record.open - 1)
	if landed then
		record.landed = true
		record.departed[userId] = true
	elseif userId == record.first then
		record.firstFailed = true
		local psid = record.psid
		if psid ~= nil then
			task.spawn(HarborRegistry.forget, userId, psid)
		end
	end
	closeIfIdle(record)
end

-- The record's reservation, once per record, off the join path: reserve, then announce with the
-- members expected to follow (order[2..berths]) pre-claimed. A failed announce leaves the harbor
-- unlisted (listed false: members sail unclaimed). A failed reserve fails every waiting hand.
local function reserveParty(record: PartyRecord)
	local reserved, code, psid = TeleportPort.reserve()
	trace("Reserve u=%d ok=%s", record.first, tostring(reserved))
	if not reserved or code == nil or psid == nil then
		record.state = PARTY.Failed
		return
	end
	record.psid = psid
	record.code = code
	local extras: { number } = {}
	for index = 2, math.min(#record.order, #Balance.World.HarborBerthOrder) do
		table.insert(extras, record.order[index])
	end
	record.listed = HarborRegistry.announce(psid, code, record.first, extras)
	if record.firstFailed then
		task.spawn(HarborRegistry.forget, record.first, psid) -- announce wrote its u_ after the hand ended
	end
	record.state = PARTY.Ready
	closeIfIdle(record)
end

local function startReservation(record: PartyRecord)
	task.spawn(function()
		local ok, err = pcall(reserveParty, record)
		if ok then
			return
		end
		warn("MatchmakingService: the party reservation failed: " .. tostring(err))
		if record.state == PARTY.Ready then
			return -- the throw came after Ready: the hands go on, and closeIfIdle still closes it
		end
		record.state = PARTY.Failed
		local psid = record.psid
		if psid ~= nil and not record.landed then
			task.spawn(HarborRegistry.withdraw, psid, record.first) -- no hand sends before Ready
		end
	end)
end

-- A new record for partyId: the reserver first, then the loaded members here still joining. Idle
-- records past their time are swept first, so _parties never grows with old parties. A hand keeps
-- its own reference, so a record replaced here still ends cleanly.
local function newRecord(
	partyId: string,
	first: number,
	joining: { number },
	landed: boolean
): PartyRecord
	for id, old in _parties do
		if old.state == PARTY.Failed or (old.open == 0 and os.clock() >= old.expiresAt) then
			_parties[id] = nil
		end
	end
	local order = { first }
	for _, id in joining do
		if not table.find(order, id) then
			table.insert(order, id)
		end
	end
	local record: PartyRecord = {
		state = PARTY.Reserving,
		psid = nil,
		code = nil,
		listed = false,
		first = first,
		order = order,
		open = 0,
		landed = landed,
		departed = {},
		firstFailed = false,
		expiresAt = os.clock() + Balance.Party.RecordSeconds,
	}
	_parties[partyId] = record
	return record
end

-- The handoff runner --------------------------------------------------------------------------

local attempt: (player: Player, hand: Hand) -> () -- forward declaration (onFailed retries it)

-- A stale hand gives back what it holds: a berth claim, or a ReserveSolo harbor it announced.
local function releaseStale(player: Player, hand: Hand)
	local target = hand.target
	local psid = target.psid
	if psid == nil then
		return
	end
	if hand.claimed then
		task.spawn(HarborRegistry.unclaim, psid, player.UserId)
	elseif target.label == VOYAGE.LabelReserveSolo and hand.code ~= nil then
		task.spawn(HarborRegistry.withdraw, psid, player.UserId)
	end
end

-- Ends one hand, at most once: a finished or replaced hand does nothing (no endHandoff, toast,
-- cooldown or resume), so finishJoin runs at most once per join. tag is the refused= value
-- (why by default).
local function finish(player: Player, messageId: string?, why: string, hand: Hand, tag: string?)
	if _hand[player] ~= hand then
		return
	end
	_hand[player] = nil
	local target = hand.target
	if hand.claimed and target.psid ~= nil then
		task.spawn(HarborRegistry.unclaim, target.psid, player.UserId)
	elseif target.label == VOYAGE.LabelReserveSolo and target.psid ~= nil then
		task.spawn(HarborRegistry.withdraw, target.psid, player.UserId)
	end
	-- [cycle 16] A JoinParty hand leaves its record: only a Timeout after a send may have landed.
	local record = target.party
	if record ~= nil then
		partyHandDone(record, player.UserId, why == TAG.Timeout and hand.sent)
	end
	PlayerData.endHandoff(player)
	if player.Parent == Players then
		_failUntil[player] = os.clock() + Balance.Voyage.FailCooldownSeconds
		_refused[player] = tag or why
		trace("Unfreeze u=%d why=%s", player.UserId, why)
		if messageId ~= nil then
			notify(player, messageId)
		end
	end
	local resume = hand.resume
	if resume ~= nil and player.Parent == Players then
		task.spawn(resume, player, why == TAG.Timeout and hand.sent)
	end
end

-- One TeleportInitFailed (real or scripted) or a send that threw: one failure per attempt; a
-- late, repeated or foreign event does nothing.
local function onFailed(player: Player, resultName: string)
	local hand = _hand[player]
	if hand == nil or hand.inFlight ~= true or hand.failedAttempt == hand.attempt then
		return
	end
	local decision =
		MatchmakingRules.teleportRetry(resultName, hand.attempt, Balance.Teleport.MaxAttempts)
	trace("InitFailed u=%d result=%s decision=%s", player.UserId, tostring(resultName), decision)
	if decision == VOYAGE.DecisionIgnore then
		return
	end
	hand.inFlight = false
	hand.failedAttempt = hand.attempt
	if decision == VOYAGE.DecisionRetry then
		local teleport = Balance.Teleport
		task.delay(
			if resultName == VOYAGE.ResultFlooded
				then teleport.FloodedBackoffSeconds
				else teleport.RetryBackoffSeconds,
			attempt,
			player,
			hand
		)
		return
	end
	local friendGone = hand.target.label == VOYAGE.LabelJoinHarbor
		and (resultName == VOYAGE.ResultGameFull or resultName == VOYAGE.ResultGameEnded)
	finish(
		player,
		if friendGone then MESSAGE.FriendHarborGone else MESSAGE.VoyageFailed,
		resultName,
		hand,
		TAG.Failed
	)
end

-- One teleport attempt. The cargo re-check runs with no yield before the send: a spawn chest picked
-- up during the resolve would otherwise be destroyed by the departure. hand.sent is set before the
-- send, which yields live (TeleportAsync): a watchdog Timeout during it must still skip the gift.
-- [cycle 16] Nothing is sent once BindToClose runs: reserve, announce, claim and the party wait
-- yield after runVoyage's check.
function attempt(player: Player, hand: Hand)
	if _hand[player] ~= hand or player.Parent ~= Players then
		return
	end
	if PlayerData.isClosing() then
		finish(player, nil, TAG.Closing, hand)
		return
	end
	if CargoService.hasAny(player) then
		finish(player, MESSAGE.BankFirst, TAG.Cargo, hand)
		return
	end
	hand.attempt += 1
	hand.inFlight = true
	hand.sent = true
	local target = hand.target
	trace("Teleport u=%d kind=%s attempt=%d", player.UserId, target.kind, hand.attempt)
	local sent = TeleportPort.teleport({ player }, {
		label = target.label,
		kind = target.kind,
		code = hand.code,
		psid = target.psid,
		attempt = hand.attempt,
	})
	if not sent and _hand[player] == hand then
		onFailed(player, VOYAGE.ResultFailure)
	end
end

-- The voyage, off the handler path. After every yield the hand is re-checked: a replaced or
-- cleared hand stops here (and gives back a claim or an announced harbor).
-- [cycle 16] A JoinParty hand counts in its record from its creation until it ends.
local function runVoyage(player: Player, target: Target, resume: Resume?)
	if player.Parent ~= Players or _hand[player] ~= nil then
		return
	end
	local hand: Hand = {
		target = target,
		code = nil,
		attempt = 0,
		inFlight = false,
		failedAttempt = 0,
		sent = false,
		deadline = os.clock() + Balance.Voyage.HandoffTimeoutSeconds,
		resume = resume,
		claimed = false,
	}
	_hand[player] = hand
	_voyages[player] = (_voyages[player] or 0) + 1
	local record = target.party
	if record ~= nil then
		record.open += 1
	end
	local friendUserId = target.friendUserId
	if friendUserId ~= nil then
		local stillFriend = FriendsPort.isFriend(player, friendUserId)
		if _hand[player] ~= hand then
			return
		end
		if not stillFriend then
			finish(player, MESSAGE.FriendHarborGone, TAG.Friend, hand)
			return
		end
	end
	local began, result = PlayerData.beginHandoff(player)
	trace("Handoff u=%d ok=%s result=%s", player.UserId, tostring(began), result)
	if _hand[player] ~= hand then
		return
	end
	if not began then
		local quiet = result == VOYAGE.HandoffLost or result == VOYAGE.HandoffLeft
		finish(player, if quiet then nil else MESSAGE.VoyageFailed, TAG.Handoff, hand)
		return
	end
	if CargoService.hasAny(player) then
		finish(player, MESSAGE.BankFirst, TAG.Cargo, hand)
		return
	end
	if PlayerData.isClosing() then
		finish(player, nil, TAG.Closing, hand)
		return
	end
	if target.label == VOYAGE.LabelJoinHarbor then
		local psid = target.psid
		if psid == nil then
			finish(player, MESSAGE.FriendHarborGone, TAG.Gone, hand)
			return
		end
		local code = HarborRegistry.resolveCode(psid)
		if _hand[player] ~= hand then
			return
		end
		if code == nil then
			finish(player, MESSAGE.FriendHarborGone, TAG.Gone, hand)
			return
		end
		hand.code = code
		local claimed = HarborRegistry.claim(psid, player.UserId)
		hand.claimed = claimed
		if _hand[player] ~= hand then
			releaseStale(player, hand)
			return
		end
		trace("Claim u=%d ok=%s", player.UserId, tostring(claimed))
		if not claimed then
			finish(player, MESSAGE.FriendHarborGone, TAG.Claim, hand)
			return
		end
	elseif target.label == VOYAGE.LabelReserveSolo then
		local reserved, code, psid = TeleportPort.reserve()
		if _hand[player] ~= hand then
			return
		end
		trace("Reserve u=%d ok=%s", player.UserId, tostring(reserved))
		if not reserved or code == nil or psid == nil then
			finish(player, MESSAGE.VoyageFailed, TAG.Failed, hand)
			return
		end
		target.psid = psid
		hand.code = code
		-- A failed announce leaves the harbor unlisted; the voyage still sails.
		HarborRegistry.announce(psid, code, player.UserId)
		if _hand[player] ~= hand then
			releaseStale(player, hand)
			return
		end
	elseif target.label == VOYAGE.LabelJoinParty then
		if record == nil then
			finish(player, MESSAGE.VoyageFailed, TAG.Failed, hand)
			return
		end
		local party: PartyRecord = record
		-- [cycle 16] Wait inside this hand (the watchdog bounds it) for the record's reservation.
		while party.state == PARTY.Reserving and _hand[player] == hand do
			task.wait(VOYAGE.GatherPollSeconds)
		end
		if _hand[player] ~= hand then
			return
		end
		local psid, code = party.psid, party.code
		if party.state ~= PARTY.Ready or psid == nil or code == nil then
			finish(player, MESSAGE.VoyageFailed, TAG.Failed, hand)
			return
		end
		target.psid = psid
		hand.code = code
		-- An unlisted harbor (announce failed) has no h_ to claim: sail unclaimed, as ReserveSolo.
		if party.listed then
			local claimed = HarborRegistry.claim(psid, player.UserId)
			hand.claimed = claimed
			if _hand[player] ~= hand then
				releaseStale(player, hand)
				return
			end
			trace("Claim u=%d ok=%s", player.UserId, tostring(claimed))
			if not claimed then
				finish(player, MESSAGE.PartyHarborFull, TAG.Claim, hand)
				return
			end
		end
	end
	attempt(player, hand)
end

-- Route on join ---------------------------------------------------------------------------------

-- The follow facts, gathered in one thread against a Voyage.JoinFactsSeconds deadline; whatever
-- is missing at the deadline counts as absent. studioPresent is the Studio NextJoinFacts override
-- of presence (Studio has no hand lookup).
local function gatherFollowFacts(
	player: Player,
	followUserId: number,
	studioPresent: boolean?
): Gathered
	local found: Gathered = { friend = nil, present = nil, harbor = nil, psid = nil }
	local done = false
	local deadline = os.clock() + Balance.Voyage.JoinFactsSeconds
	task.spawn(function()
		local ok, err = pcall(function()
			local friend = FriendsPort.isFriend(player, followUserId)
			found.friend = friend
			if not friend then
				return
			end
			if _isStudio then
				if studioPresent == true then
					found.present = true
					return
				end
			else
				local followed = Players:GetPlayerByUserId(followUserId)
				if followed ~= nil then
					local hand = _hand[followed]
					if hand == nil then
						found.present = true
						return
					end
					found.present = false -- mid-handoff: heading to their target harbor
					while
						hand.target.psid == nil
						and hand.target.label ~= VOYAGE.LabelOpenSea
						and _hand[followed] == hand
						and os.clock() < deadline
					do
						task.wait(VOYAGE.GatherPollSeconds)
					end
					local psid = hand.target.psid
					if psid ~= nil then
						found.harbor = true
						found.psid = psid
					end
					return
				end
			end
			local entry = HarborRegistry.memberHarbor(followUserId)
			if entry ~= nil and entry.free > 0 then
				found.harbor = true
				found.psid = entry.psid
			end
		end)
		if not ok then
			warn("MatchmakingService: the follow gather failed: " .. tostring(err))
		end
		done = true
	end)
	while not done and os.clock() < deadline do
		task.wait()
	end
	return {
		friend = found.friend,
		present = found.present,
		harbor = found.harbor,
		psid = found.psid,
	}
end

-- [cycle 16] The party facts this server knows with no call: its record (absent for a member who
-- already sailed from it), the members here still joining whose own decision began on a writable
-- load (each one's graduation; any other is not counted: it decides on its own arrival, or Stays
-- unsaved) and the members here
-- playing (decided, no voyage). In Studio the NextJoinFacts members join the real ones.
local function localPartyFacts(player: Player, partyId: string, studioParty: DevParty?): PartyLocal
	local record = liveRecord(partyId)
	if record ~= nil and record.departed[player.UserId] then
		record = nil
	end
	local joining: { number } = {}
	local joiningGraduated = true
	local playing = 0
	for _, peer in FriendsPort.partyPeers(player, partyId) do
		if _hand[peer] == nil then
			if _decided[peer] then
				playing += 1
			elseif _joinWritable[peer] == true then
				table.insert(joining, peer.UserId)
				if not graduatedOf(peer) then
					joiningGraduated = false
				end
			end
		end
	end
	if studioParty ~= nil then
		for _, member in studioParty.members do
			if member.at == PARTY.AtPlaying then
				playing += 1
			elseif member.at == PARTY.AtJoining then
				table.insert(joining, member.id)
				if not member.graduated then
					joiningGraduated = false
				end
			end
		end
	end
	local rank = 0
	if record ~= nil then
		rank = table.find(record.order, player.UserId) or #record.order + 1
	end
	return {
		record = record,
		joining = joining,
		joiningGraduated = joiningGraduated,
		playing = playing,
		rank = rank,
	}
end

-- [cycle 16] The party facts that wait, against the join's deadline (whatever is missing then is
-- absent): while a party member here has not begun its own decision, a poll until each has (so its
-- graduation is known); then, only for a joiner who is not graduated, with no record and no member
-- playing here, the away harbor: the first party member (platform order) in a private or reserved
-- server of this place who is a verified friend and whose registry entry names that same harbor.
-- ok is the FriendsPort.partyAway outcome ("-" when it was not asked).
local function gatherPartyFacts(
	player: Player,
	partyId: string,
	graduated: boolean,
	studioParty: DevParty?,
	deadline: number
): AwayFound
	local found: AwayFound = { ok = PARTY.NotAsked, psid = nil, free = 0 }
	local done = false
	task.spawn(function()
		local ok, err = pcall(function()
			while os.clock() < deadline do
				local loading = false
				for _, peer in FriendsPort.partyPeers(player, partyId) do
					local undecided = not _decided[peer] and _hand[peer] == nil
					if undecided and _joinWritable[peer] == nil then
						loading = true
						break
					end
				end
				if not loading then
					break
				end
				task.wait(VOYAGE.GatherPollSeconds)
			end
			local known = localPartyFacts(player, partyId, studioParty)
			if graduated or known.record ~= nil or known.playing > 0 or os.clock() >= deadline then
				return
			end
			local away = FriendsPort.partyAway(player, partyId)
			found.ok = tostring(away ~= nil)
			for _, member in away or {} do
				if player.Parent ~= Players or os.clock() >= deadline then
					return
				end
				if FriendsPort.isFriend(player, member.userId) then
					local entry = HarborRegistry.memberHarbor(member.userId)
					if entry ~= nil and entry.psid == member.psid then
						found.psid = entry.psid
						found.free = entry.free
						return
					end
				end
			end
		end)
		if not ok then
			warn("MatchmakingService: the party gather failed: " .. tostring(err))
		end
		done = true
	end)
	while not done and os.clock() < deadline do
		task.wait()
	end
	return { ok = found.ok, psid = found.psid, free = found.free }
end

-- [cycle 16] Studio only: the FriendsPort fake from a NextJoinFacts party (its id, its error switch
-- and its "away" members with their psids).
local function devPartyPort(fake: DevParty?): FriendsPort.PartyFake?
	if fake == nil then
		return nil
	end
	local away: { FriendsPort.AwayMember } = {}
	for _, member in fake.members do
		local psid = member.psid
		if member.at == PARTY.AtAway and psid ~= nil then
			table.insert(away, { userId = member.id, psid = psid })
		end
	end
	return { id = fake.id, fails = fake.fails, away = away }
end

-- [cycle 16] Studio only: NextJoinFacts members "sailing" went ahead into this server's record,
-- which this seeds once (the first of them reserves; landed, so a failure of the real player never
-- withdraws it).
local function devSeedRecord(partyId: string, fake: DevParty)
	if liveRecord(partyId) ~= nil then
		return
	end
	local sailing: { number } = {}
	for _, member in fake.members do
		if member.at == PARTY.AtSailing then
			table.insert(sailing, member.id)
		end
	end
	if #sailing > 0 then
		startReservation(newRecord(partyId, sailing[1], sailing, true))
	end
end

-- [cycle 16] The route decision (mirror 15c's onJoin body, plus the party facts). False: the join
-- goes on (Main runs finishJoin). True: a voyage is under way, and it runs resume itself if the
-- player stays. A party's facts are gathered against the same deadline as the follow facts; from
-- the local facts to the record's creation or registration nothing yields, so this server makes one
-- decision per party at a time.
local function decideJoin(
	player: Player,
	loadOutcome: string,
	loadSeconds: number,
	resume: Resume
): boolean
	-- [cycle 16] First, before any yield: party peers count this join as joining only when writable.
	_joinWritable[player] = loadOutcome == VOYAGE.OutcomeNew or loadOutcome == VOYAGE.OutcomeLoaded
	publishGraduated(player)
	local previous = _gradConn[player]
	if previous then
		previous:Disconnect()
	end
	_gradConn[player] = player
		:GetAttributeChangedSignal(VOYAGE.ChestsBankedAttribute)
		:Connect(function()
			publishGraduated(player)
		end)
	local harborId = _harborId
	if harborId ~= nil and HarborRegistry.listedState() == VOYAGE.ListedState then
		task.spawn(HarborRegistry.memberJoined, harborId, player.UserId)
	end
	local followUserId: number = 0
	local studioPresent: boolean? = nil
	local studioParty: DevParty? = nil
	if _isStudio then
		local nextFacts = _nextFacts[player.UserId]
		_nextFacts[player.UserId] = nil
		if nextFacts ~= nil then
			followUserId = nextFacts.followUserId or 0
			studioPresent = nextFacts.followPresent
			studioParty = nextFacts.party
		end
		FriendsPort.devSetParty(player.UserId, devPartyPort(studioParty))
	else
		followUserId = player.FollowUserId
	end
	local partyId = FriendsPort.partyIdOf(player)
	local deadline = os.clock() + Balance.Voyage.JoinFactsSeconds
	local facts: MatchmakingRules.RouteFacts = {
		live = true,
		routeOnJoin = _routeOnJoin,
		mode = ShipRegistry.serverMode(),
		reason = _reason,
		writable = loadOutcome == VOYAGE.OutcomeNew or loadOutcome == VOYAGE.OutcomeLoaded,
		graduated = graduatedOf(player),
		followUserId = followUserId,
		followFriend = nil,
		followPresent = nil,
		followHarbor = nil,
		partyId = partyId,
		partyRecord = nil,
		partyRank = nil,
		partyFree = nil,
		partyPlaying = nil,
		partyHarbor = nil,
		partyJoiningGraduated = nil,
	}
	local outcome, why = MatchmakingRules.route(facts)
	local needsParty = MatchmakingRules.needsPartyFacts(why, partyId)
	local followPsid: string? = nil
	if MatchmakingRules.needsFollowFacts(why, followUserId) then
		local gathered = gatherFollowFacts(player, followUserId, studioPresent)
		if player.Parent ~= Players then
			return false -- left during the gather; clear has already run
		end
		facts.followFriend = gathered.friend
		facts.followPresent = gathered.present
		facts.followHarbor = gathered.harbor
		followPsid = gathered.psid
		outcome, why = MatchmakingRules.route(facts)
	end
	local here: PartyLocal? = nil
	local awayPsid: string? = nil
	if needsParty then
		if studioParty ~= nil then
			devSeedRecord(partyId, studioParty)
		end
		local away =
			gatherPartyFacts(player, partyId, facts.graduated == true, studioParty, deadline)
		if player.Parent ~= Players then
			return false -- left during the gather; clear has already run
		end
		-- From here to the record's creation or registration nothing yields.
		local found = localPartyFacts(player, partyId, studioParty)
		here = found
		awayPsid = away.psid
		facts.partyRecord = found.record ~= nil
		facts.partyRank = found.rank
		facts.partyPlaying = found.playing
		facts.partyJoiningGraduated = found.joiningGraduated
		if found.record ~= nil then
			facts.partyFree = #Balance.World.HarborBerthOrder
		elseif away.psid ~= nil then
			facts.partyHarbor = true
			facts.partyFree = away.free
		end
		outcome, why = MatchmakingRules.route(facts)
		trace(
			"Party u=%d ok=%s here=%d playing=%d harbor=%s rank=%d",
			player.UserId,
			away.ok,
			#found.joining,
			found.playing,
			if found.record ~= nil then "local" elseif away.psid ~= nil then "away" else "-",
			found.rank
		)
	end
	if outcome == MatchmakingRules.Route.ReserveParty and liveRecord(partyId) ~= nil then
		-- [cycle 16] Only a member who sailed from this server's live record gets here (the record is
		-- hidden from it). It never opens a second record beside the one its party uses: M5b's
		-- default instead, the route without the party (a graduated player stays, any other gets a
		-- harbor of its own). route is pure: no yield.
		local solo = table.clone(facts)
		solo.partyId = ""
		outcome, why = MatchmakingRules.route(solo)
	end
	trace(
		"Join u=%d load=%s wait=%.1f route=%s/%s",
		player.UserId,
		loadOutcome,
		loadSeconds,
		outcome,
		why
	)
	if why == PARTY.FullReason then
		notify(player, MESSAGE.PartyHarborFull)
	end
	local route = MatchmakingRules.Route
	local record = if here then here.record else nil
	if record ~= nil and not table.find(record.order, player.UserId) then
		table.insert(record.order, player.UserId) -- a place, kept even past the berths
	end
	local target: Target
	if outcome == route.ReserveParty and here ~= nil then
		local created = newRecord(partyId, player.UserId, here.joining, false)
		task.spawn(runVoyage, player, {
			label = VOYAGE.LabelJoinParty,
			kind = TeleportPort.Kind.Reserved,
			party = created,
		}, resume)
		startReservation(created)
		return true
	elseif record ~= nil and why == PARTY.HarborReason then
		target =
			{ label = VOYAGE.LabelJoinParty, kind = TeleportPort.Kind.Reserved, party = record }
	elseif awayPsid ~= nil and why == PARTY.HarborReason then
		target =
			{ label = VOYAGE.LabelJoinHarbor, kind = TeleportPort.Kind.Reserved, psid = awayPsid }
	elseif outcome == route.JoinHarbor and followPsid ~= nil then
		target =
			{ label = VOYAGE.LabelJoinHarbor, kind = TeleportPort.Kind.Reserved, psid = followPsid }
	elseif outcome == route.ReserveSolo then
		target = { label = VOYAGE.LabelReserveSolo, kind = TeleportPort.Kind.Reserved }
	else
		return false
	end
	task.spawn(runVoyage, player, target, resume)
	return true
end

-- Main.joinData, after the load and before finishJoin. False: the join goes on (Main runs
-- finishJoin). True: a voyage is under way, and it runs resume itself if the player stays.
-- [cycle 16] Once decided, even by an error (Main's pcall then runs finishJoin), a player who is
-- still here counts as playing for its party's later members.
function MatchmakingService.onJoin(
	player: Player,
	loadOutcome: string,
	loadSeconds: number,
	resume: Resume
): boolean
	if not _live then
		return false
	end
	local ok, result = pcall(decideJoin, player, loadOutcome, loadSeconds, resume)
	if player.Parent == Players then
		_decided[player] = true
	end
	if not ok then
		error(result, 0)
	end
	return result == true
end

-- The board and the remotes ---------------------------------------------------------------------

-- The voyage checks shared by Voyage_Request and Harbor_Join, in order; silent unless noted.
local function canVoyage(player: Player): boolean
	local parts = BoardingService.getCharacter(player)
	if parts == nil or parts.humanoid.SeatPart ~= nil then
		return refuse(player, TAG.Distance)
	end
	local holder = _openAt[player]
	if
		holder == nil
		or (parts.root.Position - holder.Position).Magnitude > Balance.Voyage.MaxDistance
	then
		return refuse(player, TAG.Distance)
	end
	if PlayerData.isClosing() then
		return refuse(player, TAG.Closing)
	end
	if _hand[player] ~= nil then
		return refuse(player, TAG.Busy)
	end
	if
		(_voyages[player] or 0) >= Balance.Voyage.MaxPerSession
		or os.clock() < (_failUntil[player] or 0)
	then
		return refuse(player, TAG.Cooldown, MESSAGE.VoyageFailed)
	end
	if CargoService.hasAny(player) then
		return refuse(player, TAG.Cargo, MESSAGE.BankFirst)
	end
	local ship = ShipRegistry.getShip(player)
	local hull = if ship then ship:FindFirstChild(VOYAGE.HullRootName) else nil
	if
		(ship ~= nil and ship:GetAttribute(VOYAGE.SinkingAttribute) == true)
		or (
			ShipRegistry.serverMode() == VOYAGE.OpenSeaMode
			and not (
				hull ~= nil
				and hull:IsA("BasePart")
				and ShipRegistry.inSafeZone(hull.Position)
			)
		)
	then
		return refuse(player, TAG.Moor, MESSAGE.MoorFirst)
	end
	if not PlayerData.canWrite(player) then
		return refuse(player, TAG.NotSaving, MESSAGE.NotSavingVoyage)
	end
	return true
end

-- Voyage_Request after its rate limit and the dark check (Data Flow): the index, the row's mode,
-- the server's own graduation, then canVoyage; then the panel closes and the voyage runs.
local function onVoyageRequest(player: Player, destinationIndex: unknown)
	if not isWhole(destinationIndex, 1, #Content.Voyages) then
		refuse(player, TAG.Index)
		return
	end
	local row = Content.Voyages[destinationIndex :: number]
	if row.FromMode ~= ShipRegistry.serverMode() then
		refuse(player, TAG.Mode)
		return
	end
	if row.NeedsGraduation and not graduatedOf(player) then
		refuse(player, TAG.Graduation)
		return
	end
	if not canVoyage(player) then
		return
	end
	closePanel(player)
	local target: Target = if row.Id == VOYAGE.OpenSeaRow
		then { label = VOYAGE.LabelOpenSea, kind = TeleportPort.Kind.Public }
		else { label = VOYAGE.LabelReserveSolo, kind = TeleportPort.Kind.Reserved }
	task.spawn(runVoyage, player, target, nil)
end

-- Off the handler path: each hinted id not in this server is verified (FriendsPort) and looked up
-- (HarborRegistry) for verified ids only. The list goes to this player alone, as userIds and free
-- berths; results are discarded if the player left.
local function buildList(player: Player, ids: { number })
	local entries: { Entry } = {}
	for _, id in ids do
		if player.Parent ~= Players then
			return
		end
		if Players:GetPlayerByUserId(id) == nil and FriendsPort.isFriend(player, id) then
			local found = HarborRegistry.memberHarbor(id)
			if found ~= nil then
				table.insert(entries, { userId = id, psid = found.psid, free = found.free })
			end
		end
	end
	if player.Parent ~= Players then
		return
	end
	_listSeq += 1
	local list: FriendList = { version = _listSeq, entries = entries }
	_verified[player] = list
	sendList(player, list)
	trace("Hint u=%d ids=%d listed=%d", player.UserId, #ids, #entries)
end

-- A hint: dropped while a job runs for this player (never queued), refused unless cleanHint
-- accepts it, else one job. "busy", "refused" or "accepted".
local function acceptHint(player: Player, raw: unknown): string
	if _hintBusy[player] then
		return "busy"
	end
	local cleaned = MatchmakingRules.cleanHint(raw, player.UserId, Balance.Harbors.MaxHintIds)
	if cleaned == nil then
		return "refused"
	end
	local ids: { number } = cleaned
	_hints += 1
	_hintBusy[player] = true
	task.spawn(function()
		local ok, err = pcall(buildList, player, ids)
		if not ok then
			warn("MatchmakingService: buildList failed: " .. tostring(err))
		end
		if player.Parent == Players then
			_hintBusy[player] = nil
		end
	end)
	return "accepted"
end

-- Harbor_Join after its rate limit and the dark check (Data Flow): the player's own list and its
-- version, the index, canVoyage, a free berth; then the panel closes and the voyage runs.
local function onJoinRequest(player: Player, friendIndex: unknown, listVersion: unknown)
	local list = _verified[player]
	if list == nil then
		refuse(player, TAG.Version)
		return
	end
	if
		not isWhole(friendIndex, 1, VOYAGE.MaxUserId)
		or not isWhole(listVersion, 1, VOYAGE.MaxUserId)
	then
		refuse(player, TAG.Index)
		return
	end
	if listVersion ~= list.version then
		refuse(player, TAG.Version, MESSAGE.FriendHarborGone)
		sendList(player, list)
		return
	end
	local index = friendIndex :: number
	if index > #list.entries then
		refuse(player, TAG.Index)
		return
	end
	if not canVoyage(player) then
		return
	end
	local entry = list.entries[index]
	if entry.free <= 0 then
		refuse(player, TAG.Full, MESSAGE.FriendHarborGone)
		return
	end
	closePanel(player)
	task.spawn(runVoyage, player, {
		label = VOYAGE.LabelJoinHarbor,
		kind = TeleportPort.Kind.Reserved,
		psid = entry.psid,
		friendUserId = entry.userId,
	}, nil)
end

-- VoyagePrompt: the rate limit, the character guard (alive, not seated) and the reach re-check;
-- then Graduated is republished before the open, so the panel always opens on a fresh value.
local function onPromptTriggered(player: Player, prompt: ProximityPrompt)
	if not RateLimiter.allow(player, VOYAGE.PromptKey) then
		return
	end
	local parts = BoardingService.getCharacter(player)
	local board = _board
	if parts == nil or parts.humanoid.SeatPart ~= nil or board == nil then
		return
	end
	if not BoardingService.inReach(parts.root, board, prompt.MaxActivationDistance) then
		return
	end
	publishGraduated(player)
	_openAt[player] = board
	if player.Parent == Players then
		player:SetAttribute(VOYAGE.OpenAttribute, true)
	end
end

-- The runtime board: a clone of ServerStorage.WorldTemplates.VoyageBoard in HarborCove, only while
-- lit. An OpenSea server's clone drops the AfterTreasure filter (the Harbor row needs no
-- graduation, so a friend-following kid who has not banked can still sail home).
local function mountBoard()
	local templates = ServerStorage:FindFirstChild(VOYAGE.TemplatesFolder)
	local template = if templates then templates:FindFirstChild(VOYAGE.BoardName) else nil
	local map = workspace:FindFirstChild(VOYAGE.MapFolder)
	local cove = if map then map:FindFirstChild(VOYAGE.CoveFolder) else nil
	if template == nil or cove == nil then
		warn("MatchmakingService: no VoyageBoard template or HarborCove; the board is not mounted")
		return
	end
	local clone = template:Clone()
	local board = clone:FindFirstChild(VOYAGE.BoardPartName)
	local prompt = if board then board:FindFirstChild(VOYAGE.PromptName) else nil
	if not (board and board:IsA("BasePart") and prompt and prompt:IsA("ProximityPrompt")) then
		warn("MatchmakingService: the VoyageBoard template lacks Board.VoyagePrompt; not mounted")
		clone:Destroy()
		return
	end
	local boardPart: BasePart = board
	local voyagePrompt: ProximityPrompt = prompt
	if ShipRegistry.serverMode() == VOYAGE.OpenSeaMode then
		voyagePrompt:SetAttribute(VOYAGE.AfterTreasureAttribute, nil)
	end
	voyagePrompt.MaxActivationDistance = Balance.Voyage.PromptMaxDistance
	voyagePrompt.HoldDuration = 0
	voyagePrompt.RequiresLineOfSight = false
	voyagePrompt.Triggered:Connect(function(player: Player)
		onPromptTriggered(player, voyagePrompt)
	end)
	_board = boardPart
	clone.Parent = cove
end

-- At Voyage.CheckHz: the close poll (beyond MaxDistance, no character, AtHelm or AtCannon) and the
-- handoff watchdog (a hand past its deadline with the player still here ends as Timeout).
local function onHeartbeat(dt: number)
	_accumulator += dt
	if _accumulator < 1 / Balance.Voyage.CheckHz then
		return
	end
	_accumulator = 0
	local closing: { Player } = {}
	for player, holder in _openAt do
		local parts = BoardingService.getCharacter(player)
		if
			player.Parent ~= Players
			or parts == nil
			or (parts.root.Position - holder.Position).Magnitude > Balance.Voyage.MaxDistance
			or player:GetAttribute(VOYAGE.AtHelmAttribute) == true
			or player:GetAttribute(VOYAGE.AtCannonAttribute) == true
		then
			table.insert(closing, player)
		end
	end
	for _, player in closing do
		closePanel(player)
	end
	local clock = os.clock()
	local expired: { Player } = {}
	for player, hand in _hand do
		if clock >= hand.deadline and player.Parent == Players then
			table.insert(expired, player)
		end
	end
	for _, player in expired do
		local hand = _hand[player]
		if hand ~= nil then
			finish(player, MESSAGE.VoyageFailed, TAG.Timeout, hand)
		end
	end
end

-- Studio: DevFriendsJson ------------------------------------------------------------------------

-- One friend or error row: a whole id and a name; with a psid, also a code and free berths.
local function parseFriend(raw: any): DevFriend?
	if type(raw) ~= "table" or not isWhole(raw.id, 1, VOYAGE.MaxUserId) or not isText(raw.name) then
		return nil
	end
	local friend: DevFriend = { id = raw.id, name = raw.name }
	if raw.psid ~= nil then
		if not (isText(raw.psid) and isText(raw.code)) then
			return nil
		end
		if not isWhole(raw.free, 0, #Balance.World.HarborBerthOrder) then
			return nil
		end
		friend.psid = raw.psid
		friend.code = raw.code
		friend.free = raw.free
	end
	return friend
end

-- {"friends":[{id,name,psid?,code?,free?}],"errors":[...],"harbors":[{psid,code}]}: nil when the
-- value is present and not that shape. An absent attribute is the empty world.
local function parseDevWorld(json: unknown): DevWorld?
	local world: DevWorld = { friends = {}, errors = {}, harbors = {} }
	if json == nil then
		return world
	end
	if type(json) ~= "string" then
		return nil
	end
	local decoded, value = pcall(HttpService.JSONDecode, HttpService, json)
	if not decoded or type(value) ~= "table" then
		return nil
	end
	for key, list in value do
		if (key ~= "friends" and key ~= "errors" and key ~= "harbors") or type(list) ~= "table" then
			return nil
		end
		for index, raw in list do
			if type(index) ~= "number" then
				return nil
			end
			if key == "harbors" then
				if type(raw) ~= "table" or not isText(raw.psid) or not isText(raw.code) then
					return nil
				end
				table.insert(world.harbors, { psid = raw.psid, code = raw.code })
			else
				local friend = parseFriend(raw)
				if friend == nil then
					return nil
				end
				table.insert(if key == "friends" then world.friends else world.errors, friend)
			end
		end
	end
	return world
end

-- Init and leave --------------------------------------------------------------------------------

function MatchmakingService.init(options: InitOptions)
	if _initialized then
		return
	end
	_initialized = true
	_live = options.live == true
	_isStudio = options.isStudio == true
	_reason = options.reason
	-- 1. The handlers, always: on a dark server each refuses right after its rate limit.
	Remotes.Voyage_Request.OnServerEvent:Connect(function(player: Player, destinationIndex: unknown)
		if not RateLimiter.allow(player, VOYAGE.RequestKey) then
			return
		end
		if not _live then
			return
		end
		onVoyageRequest(player, destinationIndex)
	end)
	Remotes.Harbor_FriendHint.OnServerEvent:Connect(function(player: Player, ids: unknown)
		if not RateLimiter.allow(player, VOYAGE.HintKey) then
			return
		end
		if not _live then
			return
		end
		acceptHint(player, ids)
	end)
	Remotes.Harbor_Join.OnServerEvent:Connect(
		function(player: Player, friendIndex: unknown, listVersion: unknown)
			if not RateLimiter.allow(player, VOYAGE.JoinKey) then
				return
			end
			if not _live then
				return
			end
			onJoinRequest(player, friendIndex, listVersion)
		end
	)
	-- 2. The Edit-only Dev attributes, read once and only in a lit Studio.
	local world: DevWorld = { friends = {}, errors = {}, harbors = {} }
	local devHarborId: unknown = nil
	local devRouteOnJoin = false
	local devScript: string? = nil
	if _live and _isStudio then
		local parsed = parseDevWorld(ServerStorage:GetAttribute(VOYAGE.DevFriendsJson))
		if parsed == nil then
			warn(
				"MatchmakingService: DevFriendsJson is not a valid friends object; no fake friends"
			)
		else
			world = parsed
		end
		devHarborId = ServerStorage:GetAttribute(VOYAGE.DevHarborId)
		devRouteOnJoin = ServerStorage:GetAttribute(VOYAGE.DevRouteOnJoin) == true
		local rawScript = ServerStorage:GetAttribute(VOYAGE.DevTeleportScript)
		if type(rawScript) == "string" then
			devScript = rawScript
		elseif rawScript ~= nil then
			warn("MatchmakingService: DevTeleportScript is not a string; every attempt succeeds")
		end
	end
	-- 3. The ports.
	local friendIds: { number } = {}
	local errorIds: { number } = {}
	for _, friend in world.friends do
		table.insert(friendIds, friend.id)
	end
	for _, friend in world.errors do
		table.insert(errorIds, friend.id)
	end
	TeleportPort.setInitFailedHandler(onFailed)
	TeleportPort.init(_live, _isStudio, devScript)
	FriendsPort.init(_live, _isStudio, friendIds, errorIds)
	HarborRegistry.init(_live, _isStudio)
	-- 4. Dark: nothing else.
	if not _live then
		return
	end
	-- 5. Studio: seed the Memory registry and name the synthetic friends for the client.
	if _isStudio then
		local seeds: { HarborRegistry.SeedFriend } = {}
		local names: { { id: number, name: string } } = {}
		for _, group in { world.friends, world.errors } do
			for _, friend in group do
				table.insert(names, { id = friend.id, name = friend.name })
				local psid, code, free = friend.psid, friend.code, friend.free
				if psid ~= nil and code ~= nil and free ~= nil then
					table.insert(seeds, { id = friend.id, psid = psid, code = code, free = free })
				end
			end
		end
		HarborRegistry.devSeed(seeds, world.harbors)
		ReplicatedStorage:SetAttribute(VOYAGE.FriendNamesAttribute, HttpService:JSONEncode(names))
	end
	-- 6. Route on join: always live; in Studio only with DevRouteOnJoin.
	_routeOnJoin = not _isStudio or devRouteOnJoin
	-- 7. A harbor server lists itself: live, a reserved server; Studio, a non-empty DevHarborId.
	if _isStudio then
		if isText(devHarborId) then
			_harborId = devHarborId :: string
		end
	elseif _reason == VOYAGE.ReservedReason and game.PrivateServerId ~= "" then
		_harborId = game.PrivateServerId
	end
	local harborId = _harborId
	if harborId ~= nil then
		task.spawn(HarborRegistry.bootHarbor, harborId)
		game:BindToClose(HarborRegistry.close)
	end
	-- 8. The board, 9. the close poll and the watchdog, 10. the boot line.
	mountBoard()
	RunService.Heartbeat:Connect(onHeartbeat)
	trace(
		"Boot mode=%s reason=%s live=true harbor=%s",
		ShipRegistry.serverMode(),
		_reason,
		if harborId ~= nil then "yes" else "-"
	)
end

-- Main's leave (also a DevHooks Rejoin). No endHandoff (the release writes the frozen snapshot)
-- and no unclaim (a departing joiner may be arriving at that harbor; the claim expires or is
-- pruned on arrival).
-- [cycle 16] A JoinParty hand leaves its record: one that sent may have arrived, so the harbor is
-- never withdrawn for it, and that member is never routed back into it.
function MatchmakingService.clear(player: Player)
	local hand = _hand[player]
	local record = if hand then hand.target.party else nil
	if hand ~= nil and record ~= nil then
		partyHandDone(record, player.UserId, hand.sent)
	end
	_hand[player] = nil
	_decided[player] = nil
	_joinWritable[player] = nil
	if _openAt[player] ~= nil then
		closePanel(player)
	end
	_verified[player] = nil
	_hintBusy[player] = nil
	_voyages[player] = nil
	_failUntil[player] = nil
	_refused[player] = nil
	FriendsPort.clear(player)
	local connection = _gradConn[player]
	if connection then
		connection:Disconnect()
		_gradConn[player] = nil
	end
	local harborId = _harborId
	if harborId ~= nil and HarborRegistry.listedState() == VOYAGE.ListedState then
		task.spawn(HarborRegistry.memberLeft, harborId, player.UserId)
	end
end

-- Studio only -----------------------------------------------------------------------------------

-- [cycle 16] The Voyage read's party=: "-", or "<state>,<open>,<landed>" of the record for this
-- player's party id (no psid, no code).
local function devPartySummary(player: Player): string
	local record = _parties[FriendsPort.partyIdOf(player)]
	if record == nil then
		return "-"
	end
	return string.format("%s,%d,%s", record.state, record.open, tostring(record.landed))
end

-- [cycle 16] NextJoinFacts "party": {"id", "fails"?, "members"}: id text of 1..64 characters, fails a
-- boolean, members an array of 1..5 rows {"id", "at", "graduated"?, "psid"?}: a synthetic id in
-- PARTY.DevIdMin..DevIdMax (never the caller, never twice), at one of joining | playing | sailing |
-- away, graduated a boolean for joining only, psid text for away only (and required there). Any
-- other key or value: nil.
local function parseDevParty(raw: any, callerId: number): DevParty?
	if type(raw) ~= "table" then
		return nil
	end
	for key in raw do
		if key ~= "id" and key ~= "fails" and key ~= "members" then
			return nil
		end
	end
	local partyId, fails, rows = raw.id, raw.fails, raw.members
	if not isText(partyId) or #partyId > PARTY.DevMaxIdChars then
		return nil
	end
	if (fails ~= nil and type(fails) ~= "boolean") or type(rows) ~= "table" then
		return nil
	end
	local count = 0
	for _ in rows do
		count += 1
	end
	if count < 1 or count > PARTY.DevMaxMembers then
		return nil
	end
	local members: { DevPartyMember } = {}
	local seen: { [number]: boolean } = {}
	for index = 1, count do
		local row = rows[index]
		if type(row) ~= "table" then
			return nil
		end
		for key in row do
			if key ~= "id" and key ~= "at" and key ~= "graduated" and key ~= "psid" then
				return nil
			end
		end
		local id, at, graduated, psid = row.id, row.at, row.graduated, row.psid
		if not isWhole(id, PARTY.DevIdMin, PARTY.DevIdMax) or id == callerId or seen[id] then
			return nil
		end
		if
			at ~= PARTY.AtJoining
			and at ~= PARTY.AtPlaying
			and at ~= PARTY.AtSailing
			and at ~= PARTY.AtAway
		then
			return nil
		end
		if graduated ~= nil and (type(graduated) ~= "boolean" or at ~= PARTY.AtJoining) then
			return nil
		end
		if psid ~= nil and not isText(psid) then
			return nil
		end
		if (at == PARTY.AtAway) ~= (psid ~= nil) then
			return nil
		end
		seen[id] = true
		table.insert(members, { id = id, at = at, graduated = graduated == true, psid = psid })
	end
	return { id = partyId, fails = fails == true, members = members }
end

local function devVoyage(player: Player): string
	local harborId = _harborId
	local list = _verified[player]
	local handoff = player:GetAttribute(VOYAGE.HandoffAttribute)
	return string.format(
		"live=%s mode=%s harbor=%s graduated=%s handoff=%s busy=%s voyages=%d list=%d/%d hints=%d fake=%s units=%d friendCalls=%d refused=%s partyCalls=%d party=%s",
		tostring(_live),
		ShipRegistry.serverMode(),
		if harborId ~= nil then harborId .. ":" .. HarborRegistry.listedState() else "-",
		tostring(player:GetAttribute(VOYAGE.GraduatedAttribute)),
		if type(handoff) == "string" then handoff else "",
		tostring(_hand[player] ~= nil),
		_voyages[player] or 0,
		if list then list.version else 0,
		if list then #list.entries else 0,
		_hints,
		TeleportPort.devRecord(),
		HarborRegistry.devUnits(),
		FriendsPort.devCalls(),
		_refused[player] or "-",
		FriendsPort.devPartyCalls(),
		devPartySummary(player)
	)
end

local function devNextFacts(player: Player, json: unknown): string
	if type(json) ~= "string" then
		return "bad arguments"
	end
	local decoded, value = pcall(HttpService.JSONDecode, HttpService, json)
	if not decoded or type(value) ~= "table" then
		return "bad json"
	end
	local followUserId = value.followUserId
	local followPresent = value.followPresent
	if followUserId ~= nil and not isWhole(followUserId, 1, VOYAGE.MaxUserId) then
		return "bad json"
	end
	if followPresent ~= nil and type(followPresent) ~= "boolean" then
		return "bad json"
	end
	local party: DevParty? = nil
	if value.party ~= nil then
		party = parseDevParty(value.party, player.UserId)
		if party == nil then
			return "bad json"
		end
	end
	_nextFacts[player.UserId] =
		{ followUserId = followUserId, followPresent = followPresent, party = party }
	return "set"
end

-- Studio drills through Main's DevHooks: Voyage (a read), VoyageFake (a script, "end" or
-- "expire:<userId>"), NextJoinFacts, FriendHint (acceptHint without the remote's rate limit) and
-- Registry (HarborRegistry.dev).
-- [cycle 16] NextJoinFacts also takes "party" (parseDevParty).
function MatchmakingService.dev(op: string, player: Player, a: unknown, _b: unknown): string
	if not RunService:IsStudio() then
		error("MatchmakingService.dev is Studio only")
	end
	if op == "Voyage" then
		return devVoyage(player)
	elseif op == "VoyageFake" then
		if a == VOYAGE.DevEndArgument then
			local hand = _hand[player]
			if hand == nil then
				return "none"
			end
			finish(player, MESSAGE.VoyageFailed, TAG.DevEnd, hand)
			return "ended"
		end
		local prefix = VOYAGE.DevExpirePrefix
		if type(a) == "string" and string.sub(a, 1, #prefix) == prefix then
			return HarborRegistry.devExpire(tonumber(string.sub(a, #prefix + 1)))
		end
		return TeleportPort.devScript(a)
	elseif op == "NextJoinFacts" then
		return devNextFacts(player, a)
	elseif op == "FriendHint" then
		if not _live then
			return "dark"
		end
		local decoded, value =
			pcall(HttpService.JSONDecode, HttpService, if type(a) == "string" then a else "")
		return acceptHint(player, if decoded then value else nil)
	elseif op == "Registry" then
		return HarborRegistry.dev(a)
	end
	return "unknown op"
end

return table.freeze(MatchmakingService)
