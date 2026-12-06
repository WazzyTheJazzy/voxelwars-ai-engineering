--!strict
-- CrewService [cycle 19, M5d1]: crews on an open-sea server (architecture "Crews"). A crew is a captain, who
-- owns the crew ship, and up to Crew.MaxSize - 1 members, in server memory only. shipFor resolves the ship a
-- player serves on, canCommand decides one verb on one ship (CrewRules), and membersOf/playersOf answer who a
-- ship's StopWhenEmpty count and toasts reach. On a Harbor server (every live server while
-- Balance.Server.OpenSeaEnabled is false) init returns after its config asserts: no crew can exist, nothing is
-- written, and each answer is the old owner expression (shipFor = ShipRegistry.getShip, canCommand =
-- getOwner(ship) == player, membersOf = {}, playersOf = {owner}, bankPlan = nil).
-- A member keeps his own ship laid up in safe water (the join rule) and commands only the crew ship while he
-- serves. A leave, a removal or a disband never moves an avatar: onMemberLeft listeners (HelmService,
-- CannonService) release his seats. The one replicated fact is the player attribute CrewShipId (the crew ship's
-- ShipId, for the captain too), written only here and only on an open-sea server; no server code reads it.
-- A real member is also a persistent streaming player of a real captain's crew ship while he serves, so his HUD
-- and ReturnButton keep it at any distance (ShipRegistry persists a ship for its owner only).
-- M5d1 forms crews only through the Studio DevHooks below; M5d2 adds the invite remotes and CrewView.
-- Requires ShipRegistry, PlayerData, MatchmakingRules (pure), CrewRules (pure), Balance and Content only, so
-- every service that asks it can require it without a cycle.

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local CrewRules = require(script.Parent.CrewRules)
local MatchmakingRules = require(script.Parent.MatchmakingRules)
local PlayerData = require(script.Parent.PlayerData)
local ShipRegistry = require(script.Parent.ShipRegistry)

local OPEN_SEA_MODE = "OpenSea"
local CREW_SHIP_ATTRIBUTE = "CrewShipId"
local HULL_ROOT_NAME = "HullRoot"
local SHIPS_FOLDER_NAME = "Ships"
local DARK = "dark"
local JOINED_PREFIX = "joined "
local VERB_ORDER = { -- the DevHooks reads' fixed order
	CrewRules.Verb.Helm,
	CrewRules.Verb.Cannon,
	CrewRules.Verb.Stow,
	CrewRules.Verb.Repair,
	CrewRules.Verb.Ashore,
	CrewRules.Verb.Bank,
}

export type Payee = { key: number, player: Player?, writable: boolean } -- player nil: a Studio synthetic
export type BankPlan = { captainKey: number, captain: Player?, members: { Payee } }
export type LeftListener = (player: Player, ship: Model?) -> ()
type Member = { key: number, player: Player? }
type Crew = {
	captainKey: number, -- a UserId, or (Studio) a rival key
	captain: Player?, -- nil only for a Studio synthetic captain (a DevHooks rival)
	shipId: string, -- the crew ship's ShipId, fixed at forming (Ship_<UserId> or Rival_<n>; stable across a respawn)
	members: { Member }, -- never the captain; join order
}
type Hop = { a: number, b: number, untilAt: number } -- os.clock() until
type Synth = { voyagesLeft: number, writable: boolean } -- Studio only

local function remoteEvent(name: string): RemoteEvent
	local folder = ReplicatedStorage:FindFirstChild("Remotes")
	local remote = folder and folder:FindFirstChild(name)
	if remote and remote:IsA("RemoteEvent") then
		return remote
	end
	error("CrewService: ReplicatedStorage.Remotes." .. name .. " is missing")
end

local Remotes = {
	Ui_Notify = remoteEvent("Ui_Notify"),
}

local CrewService = {}
CrewService.Verb = CrewRules.Verb -- the closed verb set every call site names

local EMPTY: { Player } = table.freeze({})
local _initialized = false
local _live = false -- an open-sea server: the only place a crew can exist
local _crews: { [number]: Crew } = {} -- captain key -> crew
local _crewOf: { [number]: Crew } = {} -- the captain key and every member key -> crew
local _hops: { [string]: Hop } = {} -- CrewRules.pairKey -> the crew-hop lock
local _leftListeners: { LeftListener } = {}
local _synth: { [number]: Synth } = {} -- Studio only: synthetic members (never filled live)
local _synthPaid: { [number]: number } = {} -- Studio only: the synthetic payees' ledger
local _synthCount = 0 -- Studio only

local function notify(player: Player?, messageId: string?, arg: number?)
	local messageIndex = if messageId then Content.MessageIndex[messageId] else nil
	if player ~= nil and messageIndex ~= nil and player.Parent == Players then
		Remotes.Ui_Notify:FireClient(player, messageIndex, arg)
	end
end

local function ownerKeyOf(ship: Model): number
	local key = ship:GetAttribute("OwnerUserId")
	return if typeof(key) == "number" then key else 0
end

-- The crew ship: the captain's ShipRegistry ship (nil while it respawns), or in Studio a rival's.
local function captainShip(crew: Crew): Model?
	local captain = crew.captain
	if captain ~= nil then
		return ShipRegistry.getShip(captain)
	end
	return if RunService:IsStudio() then ShipRegistry.devRivalShip(crew.captainKey) else nil
end

-- The crew this ship carries (its owner key captains one), or nil. Always nil on a Harbor server.
local function crewOfShip(ship: Model): Crew?
	if not _live then
		return nil
	end
	local key = ownerKeyOf(ship)
	return if key ~= 0 then _crews[key] else nil
end

local function crewOfPlayer(player: Player): Crew?
	return if _live then _crewOf[player.UserId] else nil
end

local function isMemberKey(crew: Crew, key: number): boolean
	for _, member in crew.members do
		if member.key == key then
			return true
		end
	end
	return false
end

local function setCrewShipId(player: Player?, shipId: string?)
	if
		player ~= nil
		and player.Parent == Players
		and player:GetAttribute(CREW_SHIP_ATTRIBUTE) ~= shipId
	then
		player:SetAttribute(CREW_SHIP_ATTRIBUTE, shipId)
	end
end

-- A real member keeps a real captain's crew ship streamed (ShipRegistry makes it persistent for its owner only):
-- HudController's commanded ship, ReturnButton and marker need it at any distance. A Studio rival (Atomic) and a
-- synthetic member (no Player) are skipped. Never errors: it runs inside a spawn listener and the leave path.
local function setPersistent(ship: Model?, player: Player?, on: boolean)
	if
		ship == nil
		or player == nil
		or ship.ModelStreamingMode ~= Enum.ModelStreamingMode.PersistentPerPlayer
	then
		return
	end
	local ok, err = pcall(function()
		if on then
			ship:AddPersistentPlayer(player)
		else
			ship:RemovePersistentPlayer(player)
		end
	end)
	if not ok then
		warn("CrewService: crew ship persistence failed: " .. tostring(err))
	end
end

-- A crew-hop lock between two keys, both ways; expired locks go when a new one is set.
local function lockHop(a: number, b: number)
	local now = os.clock()
	for key, hop in _hops do
		if hop.untilAt <= now then
			_hops[key] = nil
		end
	end
	_hops[CrewRules.pairKey(a, b)] =
		{ a = a, b = b, untilAt = now + Balance.Crew.LeaveGrabLockSeconds }
end

-- One member leaves (a leave, a removal or a disband), in one frame: the record, the hop locks (the leaver with
-- the captain and with every member who stays), CrewShipId, the persistence, the seat listeners (given the crew
-- ship as it is now, nil while it respawns) and the toast. Never moves an avatar.
local function removeMember(crew: Crew, member: Member, messageId: string?)
	local index = table.find(crew.members, member)
	if index == nil then
		return
	end
	table.remove(crew.members, index)
	_crewOf[member.key] = nil
	_synth[member.key] = nil
	lockHop(member.key, crew.captainKey)
	for _, other in crew.members do
		lockHop(member.key, other.key)
	end
	local player = member.player
	if player ~= nil then
		setCrewShipId(player, nil)
		local ship = captainShip(crew)
		setPersistent(ship, player, false)
		for _, listener in _leftListeners do
			local ok, err = pcall(listener, player, ship)
			if not ok then
				warn("CrewService: a member-left listener failed: " .. tostring(err))
			end
		end
		notify(player, messageId)
	end
end

-- A crew with no member left ends: the captain is crewless again.
local function dissolveIfEmpty(crew: Crew)
	if #crew.members > 0 or _crews[crew.captainKey] ~= crew then
		return
	end
	_crews[crew.captainKey] = nil
	_crewOf[crew.captainKey] = nil
	setCrewShipId(crew.captain, nil)
end

-- Every member out (the captain left the crew or the server, or a Studio rival's ship went), then the crew ends.
local function disband(crew: Crew)
	for _, member in table.clone(crew.members) do
		removeMember(crew, member, "CrewEnded")
	end
	dissolveIfEmpty(crew)
end

-- One real member leaves on his own (DevHooks CrewLeave, a server leave or a Rejoin).
local function leaveCrew(crew: Crew, player: Player): boolean
	for _, member in crew.members do
		if member.player == player then
			removeMember(crew, member, "CrewLeft")
			notify(crew.captain, "CrewMateLeft")
			dissolveIfEmpty(crew)
			return true
		end
	end
	return false
end

-- Graduation is derived, never stored (MatchmakingService.graduatedOf's rule).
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

-- Own ship laid up: present, not Sinking, anchored, its HullRoot inside a SafeZone.
local function laidUp(player: Player): boolean
	local ship = ShipRegistry.getShip(player)
	local root = if ship then ship:FindFirstChild(HULL_ROOT_NAME) else nil
	return ship ~= nil
		and root ~= nil
		and root:IsA("BasePart")
		and ship:GetAttribute("Sinking") ~= true
		and ship:GetAttribute("AnchorDown") == true
		and ShipRegistry.inSafeZone(root.Position)
end

-- Own rack empty: CargoService's CargoCount attribute is exactly 0 (a missing attribute fails closed).
local function rackEmpty(player: Player): boolean
	local ship = ShipRegistry.getShip(player)
	return ship ~= nil and ship:GetAttribute("CargoCount") == 0
end

local function isSeated(player: Player): boolean
	local character = player.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	return (humanoid ~= nil and humanoid.SeatPart ~= nil)
		or player:GetAttribute("AtHelm") == true
		or player:GetAttribute("AtCannon") == true
end

local function hopLockedWith(key: number, captainKey: number, crew: Crew?): boolean
	if CrewService.hopLocked(key, captainKey) then
		return true
	end
	if crew ~= nil then
		for _, member in crew.members do
			if CrewService.hopLocked(key, member.key) then
				return true
			end
		end
	end
	return false
end

-- Join a member to captainKey's crew (forming it on the first member), after CrewRules.joinRefusal. The joiner
-- is a Player, or in Studio a synthetic key (joiner nil). "joined captain=<k> ship=<id> size=<n>" or
-- "refused <reason>".
local function join(
	captainKey: number,
	captain: Player?,
	joinerKey: number,
	joiner: Player?
): string
	local crew = _crews[captainKey]
	local ship: Model? = nil
	if crew ~= nil then
		ship = captainShip(crew)
	elseif captain ~= nil then
		ship = ShipRegistry.getShip(captain)
	elseif RunService:IsStudio() then
		ship = ShipRegistry.devRivalShip(captainKey)
	end
	local captainCrew = _crewOf[captainKey]
	local refusal = CrewRules.joinRefusal({
		live = _live,
		synthetic = joiner == nil,
		captainIsJoiner = joinerKey == captainKey,
		joinerInCrew = _crewOf[joinerKey] ~= nil,
		captainIsMember = captainCrew ~= nil and captainCrew.captainKey ~= captainKey,
		captainGraduated = captain == nil or graduatedOf(captain),
		joinerGraduated = joiner == nil or graduatedOf(joiner),
		captainShipOk = ship ~= nil and ship:GetAttribute("Sinking") ~= true,
		crewSize = if crew then #crew.members + 1 else 1,
		maxSize = Balance.Crew.MaxSize,
		hopLocked = hopLockedWith(joinerKey, captainKey, crew),
		joinerWritable = joiner ~= nil and PlayerData.canWrite(joiner),
		carrying = joiner ~= nil and joiner:GetAttribute("Carrying") == true,
		seated = joiner ~= nil and isSeated(joiner),
		ownShipLaidUp = joiner ~= nil and laidUp(joiner),
		ownRackEmpty = joiner ~= nil and rackEmpty(joiner),
	})
	local shipId = if ship then ship:GetAttribute("ShipId") else nil
	if refusal == nil and type(shipId) ~= "string" then
		refusal = "captainship"
	end
	if refusal ~= nil then
		return "refused " .. refusal
	end
	local crewShipId: string = if type(shipId) == "string" then shipId else ""
	local formed: Crew = crew
		or { captainKey = captainKey, captain = captain, shipId = crewShipId, members = {} }
	if crew == nil then
		_crews[captainKey] = formed
		_crewOf[captainKey] = formed
		setCrewShipId(captain, formed.shipId)
	end
	table.insert(formed.members, { key = joinerKey, player = joiner })
	_crewOf[joinerKey] = formed
	setCrewShipId(joiner, formed.shipId)
	setPersistent(ship, joiner, true)
	notify(joiner, "CrewJoined")
	notify(formed.captain, "CrewMateJoined")
	return string.format(
		"joined captain=%d ship=%s size=%d",
		captainKey,
		formed.shipId,
		#formed.members + 1
	)
end

-- The ship this player serves on: his crew's ship while he is in a crew on an open-sea server (nil while it
-- respawns), else his own (ShipRegistry.getShip, exactly as before).
function CrewService.shipFor(player: Player): Model?
	local crew = crewOfPlayer(player)
	if crew == nil then
		return ShipRegistry.getShip(player)
	end
	return captainShip(crew)
end

-- May this player use verb (a CrewService.Verb value) on this ship? With no crew (every Harbor server) it is
-- exactly getOwner(ship) == player for every known verb; an unknown verb is always refused (CrewRules).
function CrewService.canCommand(player: Player, ship: Model, verb: string): boolean
	local crew = crewOfPlayer(player)
	return CrewRules.canCommand({
		verb = verb,
		live = _live,
		inCrew = crew ~= nil,
		isOwner = ShipRegistry.getOwner(ship) == player,
		isCrewShip = crew ~= nil and captainShip(crew) == ship,
		isCaptain = crew ~= nil and crew.captain == player,
	})
end

-- The real non-captain members of the crew this ship carries, or the shared empty list (no crew, and always on a
-- Harbor server). BoardingService.countAboard calls it every Heartbeat, so the empty path allocates nothing.
function CrewService.membersOf(ship: Model): { Player }
	local crew = crewOfShip(ship)
	if crew == nil then
		return EMPTY
	end
	local list: { Player } = {}
	for _, member in crew.members do
		local player = member.player
		if player ~= nil then
			table.insert(list, player)
		end
	end
	return list
end

-- Everyone a ship's toasts reach: its owner, then its crew's members. {owner} (or {}) on a Harbor server.
function CrewService.playersOf(ship: Model): { Player }
	local list: { Player } = {}
	local owner = ShipRegistry.getOwner(ship)
	if owner then
		table.insert(list, owner)
	end
	for _, member in CrewService.membersOf(ship) do
		table.insert(list, member)
	end
	return list
end

function CrewService.inCrew(player: Player): boolean
	return crewOfPlayer(player) ~= nil
end

-- A crew member who is not its captain (StealService's M5d1 interim grab refusal; M5d2 lifts it).
function CrewService.isMember(player: Player): boolean
	local crew = crewOfPlayer(player)
	return crew ~= nil and crew.captain ~= player
end

-- The player's crew holds key (its captain or a member). False with no crew.
function CrewService.sameCrew(player: Player, key: number): boolean
	local crew = crewOfPlayer(player)
	return crew ~= nil and (crew.captainKey == key or isMemberKey(crew, key))
end

-- A crew-hop lock pairs these two keys (either order) right now.
function CrewService.hopLocked(a: number, b: number): boolean
	local hop = _hops[CrewRules.pairKey(a, b)]
	return hop ~= nil and hop.untilAt > os.clock()
end

-- Every member of the crew this ship carries is Protected (protectedOf decides a real member; a Studio synthetic
-- member by its flags: writable with voyages left). True with no crew, so a solo ship's rule is its owner's.
function CrewService.everyMemberProtected(ship: Model, protectedOf: (Player) -> boolean): boolean
	local crew = crewOfShip(ship)
	if crew == nil then
		return true
	end
	for _, member in crew.members do
		local player = member.player
		if player ~= nil then
			if not protectedOf(player) then
				return false
			end
		else
			local synth = _synth[member.key]
			if synth == nil or not synth.writable or synth.voyagesLeft <= 0 then
				return false
			end
		end
	end
	return true
end

-- The crew bank's payees for BankService (decided in the bank's frame): nil with no crew or no member (every
-- Harbor server). writable is PlayerData.canWrite for a real member, the Studio flag for a synthetic one.
function CrewService.bankPlan(ship: Model): BankPlan?
	local crew = crewOfShip(ship)
	if crew == nil or #crew.members == 0 then
		return nil
	end
	local members: { Payee } = {}
	for _, member in crew.members do
		local player = member.player
		local writable = false
		if player ~= nil then
			writable = PlayerData.canWrite(player)
		else
			local synth = _synth[member.key]
			writable = RunService:IsStudio() and synth ~= nil and synth.writable
		end
		table.insert(members, { key = member.key, player = player, writable = writable })
	end
	return { captainKey = crew.captainKey, captain = crew.captain, members = members }
end

-- Studio only (BankService's crew split): a synthetic payee's part goes to a ledger instead of a profile, so the
-- drills add up every part. False, with nothing recorded, outside Studio or for a key in no crew. Never errors,
-- because it runs inside the bank's frame.
function CrewService.devPay(key: number, amount: number): boolean
	if not RunService:IsStudio() or _crewOf[key] == nil then
		return false
	end
	_synthPaid[key] = (_synthPaid[key] or 0) + amount
	return true
end

-- HelmService and CannonService release a leaving member's seats on the crew ship (never placed).
function CrewService.onMemberLeft(listener: LeftListener)
	table.insert(_leftListeners, listener)
end

-- Main's leave (every server; nothing with no crew) and a DevHooks Rejoin: a captain's crew disbands, a member
-- leaves. Main runs it first in a leave, so seats on the crew ship are released while the ships exist.
function CrewService.clear(player: Player)
	local crew = _crewOf[player.UserId]
	if crew == nil then
		return
	end
	if crew.captain == player then
		disband(crew)
	else
		leaveCrew(crew, player)
	end
end

-- Studio DevHooks ---------------------------------------------------------------------------------------------

local function verbMatrix(player: Player, ship: Model?): string
	if ship == nil then
		return "none"
	end
	local parts: { string } = {}
	for _, verb in VERB_ORDER do
		table.insert(parts, verb .. ":" .. tostring(CrewService.canCommand(player, ship, verb)))
	end
	return table.concat(parts, ",")
end

local function countLocks(key: number): number
	local count = 0
	for _, hop in _hops do
		if hop.untilAt > os.clock() and (hop.a == key or hop.b == key) then
			count += 1
		end
	end
	return count
end

-- CrewProbe (any mode): canCommand against the owner test on every ship in Workspace.Ships, for every verb.
local function devProbe(player: Player): string
	local total, same, crews = 0, 0, 0
	local folder = workspace:FindFirstChild(SHIPS_FOLDER_NAME)
	if folder then
		for _, ship in folder:GetChildren() do
			if ship:IsA("Model") then
				local owned = ShipRegistry.getOwner(ship) == player
				for _, verb in VERB_ORDER do
					total += 1
					if CrewService.canCommand(player, ship, verb) == owned then
						same += 1
					end
				end
			end
		end
	end
	for _ in _crews do
		crews += 1
	end
	local own = ShipRegistry.getShip(player)
	local served = CrewService.shipFor(player)
	return string.format(
		"mode=%s live=%s crews=%d crewShipId=%s shipFor=%s getShip=%s own=%s parity=%d/%d",
		ShipRegistry.serverMode(),
		tostring(_live),
		crews,
		tostring(player:GetAttribute(CREW_SHIP_ATTRIBUTE)),
		if served then served.Name else "nil",
		if own then own.Name else "nil",
		verbMatrix(player, own),
		same,
		total
	)
end

-- Crew (any mode): the player's crew as JSON.
local function devRead(player: Player): string
	local crew = crewOfPlayer(player)
	local members: { { [string]: any } } = {}
	if crew ~= nil then
		for _, member in crew.members do
			local mp = member.player
			local synth = _synth[member.key]
			table.insert(members, {
				key = member.key,
				real = mp ~= nil,
				left = if synth then synth.voyagesLeft else nil,
				writable = if synth
					then synth.writable
					elseif mp then PlayerData.canWrite(mp)
					else false,
			})
		end
	end
	local paid: { [string]: number } = {}
	for key, amount in _synthPaid do
		paid[tostring(key)] = amount
	end
	local served = CrewService.shipFor(player)
	return HttpService:JSONEncode({
		mode = ShipRegistry.serverMode(),
		live = _live,
		role = if crew == nil then "none" elseif crew.captain == player then "captain" else "member",
		captainKey = if crew then crew.captainKey else 0,
		crewShipId = tostring(player:GetAttribute(CREW_SHIP_ATTRIBUTE)),
		shipFor = if served then served.Name else "nil",
		own = verbMatrix(player, ShipRegistry.getShip(player)),
		served = verbMatrix(player, served),
		members = members,
		hops = countLocks(player.UserId),
		synthPaid = paid,
	})
end

-- CrewAddSynth(voyagesLeft?, writable?): a synthetic member joins the player's crew (the player is, or becomes,
-- its captain).
local function devAddSynth(player: Player, voyagesLeft: unknown, writable: unknown): string
	local left = if voyagesLeft == nil then 0 else voyagesLeft
	if type(left) ~= "number" or left % 1 ~= 0 or left < 0 then
		return "bad voyages"
	end
	if writable ~= nil and type(writable) ~= "boolean" then
		return "bad writable"
	end
	local own = _crewOf[player.UserId]
	if own ~= nil and own.captain ~= player then
		return "refused member"
	end
	_synthCount += 1
	local key = Balance.Dev.CrewSynthKeyBase - _synthCount
	if ShipRegistry.devRivalShip(key) ~= nil or Players:GetPlayerByUserId(key) ~= nil then
		return "refused key"
	end
	_synth[key] = { voyagesLeft = left, writable = writable ~= false }
	local reply = join(player.UserId, player, key, nil)
	if string.sub(reply, 1, #JOINED_PREFIX) ~= JOINED_PREFIX then
		_synth[key] = nil
		return reply
	end
	return reply .. " key=" .. tostring(key)
end

-- CrewKickSynth(key): the captain removes one synthetic member.
local function devKickSynth(player: Player, key: unknown): string
	local crew = _crewOf[player.UserId]
	if crew == nil or crew.captain ~= player or type(key) ~= "number" then
		return "refused nocrew"
	end
	for _, member in crew.members do
		if member.key == key and member.player == nil then
			removeMember(crew, member, nil)
			notify(player, "CrewMateLeft")
			dissolveIfEmpty(crew)
			return string.format("removed key=%d size=%d", key, #crew.members + 1)
		end
	end
	return "refused nomember"
end

-- CrewJoinRival(rivalKey): the player joins the crew of the Studio rival with that key (a synthetic captain).
local function devJoinRival(player: Player, rivalKey: unknown): string
	if type(rivalKey) ~= "number" or rivalKey % 1 ~= 0 or rivalKey >= Balance.Dev.RivalKeyBase then
		return "bad key"
	end
	if ShipRegistry.devRivalShip(rivalKey) == nil then
		return "refused norival"
	end
	return join(rivalKey, nil, player.UserId, player)
end

-- CrewLeave: a member leaves; a captain disbands.
local function devLeave(player: Player): string
	local crew = _crewOf[player.UserId]
	if crew == nil then
		return "refused nocrew"
	end
	if crew.captain == player then
		local count = #crew.members
		disband(crew)
		return string.format("disbanded members=%d", count)
	end
	local captainKey = crew.captainKey
	leaveCrew(crew, player)
	return string.format("left captain=%d locks=%d", captainKey, countLocks(player.UserId))
end

-- CrewLockEnd: every hop lock that touches the player goes.
local function devLockEnd(player: Player): string
	local cleared = 0
	for key, hop in _hops do
		if hop.a == player.UserId or hop.b == player.UserId then
			_hops[key] = nil
			cleared += 1
		end
	end
	return "cleared=" .. tostring(cleared)
end

-- Studio DevHooks only (Main): the reads Crew and CrewProbe answer in any mode; CrewAddSynth, CrewKickSynth,
-- CrewJoinRival, CrewLeave and CrewLockEnd answer "dark" off the open sea, before any write.
function CrewService.dev(op: string, player: Player, first: unknown, second: unknown): string
	if not RunService:IsStudio() then
		error("CrewService.dev is Studio only")
	end
	if op == "Crew" then
		return devRead(player)
	elseif op == "CrewProbe" then
		return devProbe(player)
	end
	if not _live then
		return DARK
	end
	if op == "CrewAddSynth" then
		return devAddSynth(player, first, second)
	elseif op == "CrewKickSynth" then
		return devKickSynth(player, first)
	elseif op == "CrewJoinRival" then
		return devJoinRival(player, first)
	elseif op == "CrewLeave" then
		return devLeave(player)
	elseif op == "CrewLockEnd" then
		return devLockEnd(player)
	end
	return "unknown op"
end

-- Config asserts on every server (a bad row stops the boot), then the binds on an open-sea server only.
function CrewService.init()
	if _initialized then
		return
	end
	_initialized = true
	local rows = Balance.Crew
	assert(
		rows.MaxSize % 1 == 0 and rows.MaxSize >= 2,
		"CrewService: Crew.MaxSize must be a whole number of at least 2"
	)
	assert(
		rows.LeaveGrabLockSeconds >= 0,
		"CrewService: Crew.LeaveGrabLockSeconds must be at least 0"
	)
	assert(
		Balance.Dev.CrewSynthKeyBase % 1 == 0
			and Balance.Dev.CrewSynthKeyBase < Balance.Dev.RivalKeyBase,
		"CrewService: Dev.CrewSynthKeyBase must be a whole number below Dev.RivalKeyBase"
	)
	if ShipRegistry.serverMode() ~= OPEN_SEA_MODE then
		return -- Harbor: no crew, no listener, no attribute (every live server before M5g)
	end
	_live = true
	ShipRegistry.onShipDespawning(function(ship: Model)
		local crew = crewOfShip(ship)
		if crew ~= nil and crew.captain == nil then
			disband(crew) -- Studio: a synthetic captain's rival went, so its crew ends
		end
	end)
	-- A captain's crew ship came back (a sink respawn or a DevHooks Respawn): its real members are persistent
	-- players of the new model again. setPersistent never errors, so this listener never aborts a spawn.
	ShipRegistry.onShipSpawned(function(ship: Model)
		local crew = crewOfShip(ship)
		if crew ~= nil then
			for _, member in crew.members do
				setPersistent(ship, member.player, true)
			end
		end
	end)
end

return table.freeze(CrewService)
