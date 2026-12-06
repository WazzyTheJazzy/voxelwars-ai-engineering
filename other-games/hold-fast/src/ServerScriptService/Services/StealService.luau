--!strict
-- StealService [cycle 17, M5c1]: the steal layer on an open-sea server (architecture "Steal rules").
-- It owns the runtime StealPrompt on each player ship's RackBase.StealPoint (present only while the
-- ship can be robbed), the grab's server checks and server-side hold timing, each ship's shield
-- deadline and Protected state (server memory only, never an attribute), the pair lock, the PvP
-- decider it hands to HullService, and the let-go on a landed hit on a carrier's own ship (and, r3,
-- on the Heartbeat while that ship could not take the hit: carryUnanswerable).
-- CargoService holds and places every item; BankService makes every saved write. On a Harbor server
-- (every live server while Balance.Server.OpenSeaEnabled is false) init returns after its config
-- asserts: no prompt, listener or decider exists. Studio only: dev() for the DevHooks drills. Only
-- Main requires it.
-- [cycle 18, M5c2] Splash and chase: Crew_Splash is connected on every server before init's Harbor return
-- (the rate limit, then _live, then the cooldown, the character, the zone and the first-victim search over
-- CargoService's real carries plus the Studio RivalCarrier); the owner-only Steal_State push (FireClient,
-- numbers only, on a change); the respawn grace (server memory: armed by onShipRespawned, started outside the
-- grown zone, ended by the owner's grab or own cannon contact); ProtectedVoyages and ProtectedShot; Studio
-- ops RaidMe "carry", SpawnRival "farport"/"farstarboard", SinkOwn, GraceStart and GraceEnd.
-- [cycle 18 fix round 1] The Studio RivalCarrier sits in DevNoCollide, a collision group registered at first
-- use (Studio only) that collides with no group: the engine forces an R15's torso CanCollide back on.
-- [cycle 19, M5d1] Crews (CrewService): a crew ship is Protected only while its captain and every member are; the
-- badge follows the crew ship; ownShip covers the crew, crewhop and the interim crew refusal join the grab; Raided
-- reaches the crew; a shot ends the firing ship's grace. The shooter side stays the shooter's own Protected, and
-- ProtectedShot reads it (ownProtection).

local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local PhysicsService = game:GetService("PhysicsService") -- [cycle 18 fix round 1] carrierGroupReady only
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local BankService = require(script.Parent.BankService)
local BoardingService = require(script.Parent.BoardingService)
local CargoService = require(script.Parent.CargoService)
local CrewService = require(script.Parent.CrewService) -- [cycle 19]
local HullService = require(script.Parent.HullService)
local PlayerData = require(script.Parent.PlayerData)
local PlayerSchema = require(script.Parent.PlayerSchema)
local RateLimiter = require(script.Parent.RateLimiter)
local ShipRegistry = require(script.Parent.ShipRegistry)
local StealRules = require(script.Parent.StealRules)

local OPEN_SEA_MODE = "OpenSea"
local PROMPT_KEY = "StealPrompt"
local PROMPT_NAME = "StealPrompt"
local POINT_NAME = "StealPoint"
local RACK_BASE_NAME = "RackBase"
local HULL_ROOT_NAME = "HullRoot"
local BANK_ZONE_TAG = "BankZone"
local SAFE_ZONE_TAG = "SafeZone"
local NOT_OWN_SHIP_ATTRIBUTE = "NotOwnShip"
local WHEN_EMPTY_HANDED_ATTRIBUTE = "WhenEmptyHanded"
local PROMPT_ACTION_TEXT = "🧰 Grab"
local PORT_SIDE = "port"
local RIVAL_TARGET = "rival"
local SPLASH_KEY = "Crew_Splash" -- [cycle 18] the RateLimiter key (Balance.RemoteCooldowns.Crew_Splash)
local CARRY_MODE = "carry" -- [cycle 18] RaidMe's other mode: the RivalCarrier holds the chest
local CARRIER_NAME = "RivalCarrier" -- [cycle 18] Studio only: the dummy's Model name, in Workspace
local HUMANOID_ROOT_NAME = "HumanoidRootPart"
local FAR_PORT_SIDE = "farport" -- [cycle 18] SpawnRival at Dev.RivalFarAbeamStuds
local FAR_STARBOARD_SIDE = "farstarboard"
local GRABBED_PREFIX = "grabbed " -- [cycle 18] devRaidMe's success reply starts with this
local CARRIER_COLLISION_GROUP = "DevNoCollide" -- [cycle 18 fix round 1] Studio only: collides with no group
local DEFAULT_COLLISION_GROUP = "Default"

type ShipSteal = {
	ship: Model,
	rack: BasePart,
	point: Attachment,
	prompt: ProximityPrompt?,
	connections: { RBXScriptConnection },
}
type Hold = { prompt: ProximityPrompt, at: number, endedAt: number?, standing: boolean }
type Rival = { key: number, ship: Model, tier: number }
type Carry = { uid: number, root: BasePart, grabbedAt: number, carrier: Player?, key: number? } -- [cycle 18]
type View = { shieldUntil: number, protected: boolean, left: number, chase: number } -- [cycle 18] one push
type Carrier = { key: number, model: Model, root: BasePart, rig: string } -- [cycle 18] Studio only

local function remoteEvent(name: string): RemoteEvent
	local folder = ReplicatedStorage:FindFirstChild("Remotes")
	local remote = folder and folder:FindFirstChild(name)
	if remote and remote:IsA("RemoteEvent") then
		return remote
	end
	error("StealService: ReplicatedStorage.Remotes." .. name .. " is missing")
end

local Remotes = {
	Ui_Notify = remoteEvent("Ui_Notify"),
	Crew_Splash = remoteEvent("Crew_Splash"), -- [cycle 18] connected in init on every server
	Steal_State = remoteEvent("Steal_State"), -- [cycle 18] server -> one client (FireClient only)
}

local StealService = {}

local _initialized = false
local _live = false -- an open-sea server with steal on
local _ships: { [Model]: ShipSteal } = {}
local _shieldUntil: { [number]: number } = {} -- owner key (UserId or Studio rival key) -> the shield deadline (GetServerTimeNow seconds); never an attribute. [r2] Keyed by owner, so a sink or a respawn keeps it
local _protected: { [Model]: boolean } = {} -- the last refreshed Protected state; never an attribute
local _holds: { [Player]: Hold } = {}
local _pairLocks: { [string]: number } = {} -- "thiefKey:victimKey" -> os.clock() until
local _lastResult: { [Player]: string } = {} -- the last grab outcome (DevHooks Steal reads it)
local _lastPvp = "" -- the PvP decider's last verdict (DevHooks Steal reads it)
local _warned: { [Model]: boolean } = {}
local _warnedCarry = false -- [r3] one warning for the carry check
local _rival: Rival? = nil -- Studio only: the one live synthetic rival
local _rivalCount = 0 -- Studio only
local _accumulator = 0
-- [cycle 18, M5c2] Server memory only, never an attribute.
local _graceArmed: { [number]: boolean } = {} -- owner UserId -> respawned after a sink; starts outside the grown zone
local _graceUntil: { [number]: number } = {} -- owner key -> the grace deadline (GetServerTimeNow seconds)
local _splashReadyAt: { [Player]: number } = {} -- os.clock() before which a press is refused (never extended)
local _lastSplash: { [Player]: string } = {} -- the last splash outcome (DevHooks Steal reads it)
local _sent: { [Player]: View } = {} -- the last Steal_State pushed to that player
local _toldVoyages: { [Player]: number } = {} -- the count the last ProtectedVoyages named
local _voyagesPending: { [Player]: {} } = {} -- the token of the scheduled ProtectedVoyages (clear cancels it)
local _shotToldAt: { [Player]: number } = {} -- os.clock() of the last ProtectedShot
local _rivalCarrier: Carrier? = nil -- Studio only: written only by placeCarrier (RaidMe "carry")
local _warnedPush = false -- one warning for the Steal_State push

local function notify(player: Player?, messageId: string, arg: number?)
	local messageIndex = Content.MessageIndex[messageId]
	if player ~= nil and messageIndex ~= nil and player.Parent == Players then
		Remotes.Ui_Notify:FireClient(player, messageIndex, arg)
	end
end

local function serverNow(): number
	return workspace:GetServerTimeNow()
end

local function findPart(parent: Instance, name: string): BasePart?
	local child = parent:FindFirstChild(name)
	if child and child:IsA("BasePart") then
		return child
	end
	return nil
end

-- A player's UserId, a Studio rival's negative key, or 0 (an AI ship).
local function ownerKeyOf(ship: Model): number
	local key = ship:GetAttribute("OwnerUserId")
	return if typeof(key) == "number" then key else 0
end

local function shieldUntilOf(ship: Model): number
	return _shieldUntil[ownerKeyOf(ship)] or 0 -- [r2] keyed by owner
end

local function pairKey(thiefKey: number, victimKey: number): string
	return tostring(thiefKey) .. ":" .. tostring(victimKey)
end

local function inGrownZone(point: Vector3): boolean
	return ShipRegistry.inSafeZoneGrown(point, Balance.Steal.SafeZoneMarginStuds)
end

local function isRivalShip(ship: Model): boolean
	local rival = _rival
	return rival ~= nil and rival.ship == ship
end

-- Protected, failing closed: a session that cannot write, or protected voyages left (owner only
-- until M5d).
local function isPlayerProtected(player: Player): boolean
	local profile = if PlayerData.canWrite(player) then PlayerData.get(player) else nil
	return StealRules.isProtected(
		profile ~= nil,
		if profile then profile.stats.protectedVoyagesLeft else 0
	)
end

-- [cycle 19, M5d1] A crew member counts as Protected only with a writable profile and voyages left: a member whose
-- session cannot write never lends protection to a crew ship (the owner's own rule above fails closed).
local function memberProtected(member: Player): boolean
	local profile = if PlayerData.canWrite(member) then PlayerData.get(member) else nil
	return profile ~= nil and profile.stats.protectedVoyagesLeft > 0
end

-- A Studio rival is never Protected; any other ownerless ship (AI, released) always is. [cycle 19] A crew ship is
-- Protected only while its captain is (failing closed) and every member is (memberProtected; a Studio synthetic
-- member by its flags). Without a crew it is the owner's rule, as before.
local function isShipProtected(ship: Model): boolean
	local owner = ShipRegistry.getOwner(ship)
	if owner then
		return isPlayerProtected(owner) and CrewService.everyMemberProtected(ship, memberProtected)
	end
	return not isRivalShip(ship)
end

-- [cycle 18, M5c2] The respawn grace (keyed by owner): a graced ship takes no player hit and shows no
-- StealPrompt, and a graced carrier's carry is unanswerable. It ends at its deadline, at the owner's grab and
-- at the owner's own cannon contact with a player ship.
local function graced(key: number): boolean
	return (_graceUntil[key] or 0) > serverNow()
end

local function endGrace(key: number)
	_graceUntil[key] = nil
	_graceArmed[key] = nil
end

-- [cycle 18] Protected or graced: what the grab, the StealPrompt and RaidMe test on the target side.
local function isShipGuarded(ship: Model): boolean
	return isShipProtected(ship) or graced(ownerKeyOf(ship))
end

-- [cycle 18] The player's own view of protection: Protected only for a writable profile with voyages left, and
-- the voyages left (0 while the session cannot write). The server's fail-closed rule (isPlayerProtected,
-- isShipGuarded) is unchanged. [cycle 19] ProtectedShot reads this: your own protection refused the shot.
local function ownProtection(player: Player): (boolean, number)
	local profile = if PlayerData.canWrite(player) then PlayerData.get(player) else nil
	if profile == nil then
		return false, 0
	end
	local left = profile.stats.protectedVoyagesLeft
	return StealRules.isProtected(true, left), left
end

-- [cycle 19] What the badge, the hint and ProtectedVoyages show: your own view, and in a crew Protected also needs
-- the crew ship to be Protected, so the badge never shows on a ship that can be hit. Voyages left stay your own.
-- Without a crew (every Harbor server) it is ownProtection, as in cycle 18.
local function protectionOf(player: Player): (boolean, number)
	local protected, left = ownProtection(player)
	if protected and CrewService.inCrew(player) then
		local crewShip = CrewService.shipFor(player)
		protected = crewShip ~= nil and isShipProtected(crewShip)
	end
	return protected, left
end

-- [cycle 18] Studio only in effect (_rivalCarrier is set only there): the RivalCarrier goes.
local function dropCarrier()
	local carrier = _rivalCarrier
	_rivalCarrier = nil
	if carrier then
		carrier.model:Destroy()
	end
end

local function flatDistance(a: Vector3, b: Vector3): number
	return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
end

local function tierOfShip(ship: Model): number
	local rival = _rival
	if rival ~= nil and rival.ship == ship then
		return rival.tier
	end
	return StealRules.tierOf(ShipRegistry.getOwner(ship))
end

-- The root or its lead point within reach of StealPoint (the engine measures the prompt the same way).
local function inStealReach(root: BasePart, entry: ShipSteal, hullRoot: BasePart?): boolean
	local target = entry.point.WorldPosition
	local reach = Balance.Steal.PromptMaxDistance + Balance.Steal.ServerSlackStuds
	if (root.Position - target).Magnitude <= reach then
		return true
	end
	if hullRoot == nil then
		return false
	end
	local lead = root.Position
		+ hullRoot:GetVelocityAtPosition(root.Position) * Balance.Boarding.LagLeadSeconds
	return (lead - target).Magnitude <= reach
end

-- The ray's origin: the root lifted Steal.RayLiftStuds (clears the Capstan; still inside the hull).
local function rayOrigin(root: BasePart): Vector3
	return root.Position + Vector3.new(0, Balance.Steal.RayLiftStuds, 0)
end

-- The rack ray: from origin to StealPoint (plus RayOvershootStuds), the target ship only. Clear when
-- the first hit is RackBase (rack chests are CanQuery false).
local function rackRay(entry: ShipSteal, origin: Vector3): (boolean, string)
	local offset = entry.point.WorldPosition - origin
	local distance = offset.Magnitude
	if distance == 0 then
		return false, "none"
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { entry.ship }
	params.IgnoreWater = true
	local result = workspace:Raycast(
		origin,
		offset.Unit * (distance + Balance.Steal.RayOvershootStuds),
		params
	)
	local hit = if result then result.Instance else nil
	return hit == entry.rack, if hit then hit.Name else "none"
end

local function shipOpen(entry: ShipSteal, protected: boolean): boolean
	local ship = entry.ship
	local hullRoot = findPart(ship, HULL_ROOT_NAME)
	return hullRoot ~= nil
		and StealRules.shipOpen({
			sinking = ship:GetAttribute("Sinking") == true,
			bankBusy = BankService.isBusy(ship),
			protected = protected,
			now = serverNow(),
			shieldUntil = shieldUntilOf(ship),
			inZone = inGrownZone(hullRoot.Position),
			hasStealable = CargoService.canGrab(ship),
		})
end

local function dropPrompt(entry: ShipSteal)
	for _, connection in entry.connections do
		connection:Disconnect()
	end
	table.clear(entry.connections)
	local prompt = entry.prompt
	entry.prompt = nil
	if prompt then
		prompt:Destroy()
	end
end

local function onHoldBegan(player: Player, entry: ShipSteal, prompt: ProximityPrompt)
	_holds[player] = {
		prompt = prompt,
		at = os.clock(),
		endedAt = nil,
		standing = BoardingService.standingOn(player, entry.ship),
	}
end

local function onHoldEnded(player: Player, prompt: ProximityPrompt)
	local hold = _holds[player]
	if hold ~= nil and hold.prompt == prompt and hold.endedAt == nil then
		hold.endedAt = os.clock()
	end
end

local function grabFacts(
	thief: Player,
	entry: ShipSteal,
	prompt: ProximityPrompt
): StealRules.GrabFacts
	local ship = entry.ship
	local parts = BoardingService.getCharacter(thief)
	local hullRoot = findPart(ship, HULL_ROOT_NAME)
	local thiefShip = ShipRegistry.getShip(thief) -- [r2] the carry must stay answerable by a hit on it
	local thiefHull = if thiefShip then findPart(thiefShip, HULL_ROOT_NAME) else nil
	local hold = _holds[thief]
	local clock = os.clock()
	local steal = Balance.Steal
	return {
		mode = ShipRegistry.serverMode(),
		character = parts ~= nil and parts.humanoid.SeatPart == nil,
		carrying = CargoService.isCarrying(thief),
		ownShip = ownerKeyOf(ship) == thief.UserId
			or ShipRegistry.getOwner(ship) == thief
			or CrewService.sameCrew(thief, ownerKeyOf(ship)), -- [cycle 19] your crew's ship or a crewmate's laid-up one
		crewHop = CrewService.hopLocked(thief.UserId, ownerKeyOf(ship)), -- [cycle 19]
		crewMember = CrewService.isMember(thief), -- [cycle 19, M5d1 interim] lifted in M5d2
		sinking = ship:GetAttribute("Sinking") == true,
		bankBusy = BankService.isBusy(ship),
		protected = isShipGuarded(ship), -- [cycle 18] Protected or graced
		now = serverNow(),
		shieldUntil = shieldUntilOf(ship),
		pairLocked = (_pairLocks[pairKey(thief.UserId, ownerKeyOf(ship))] or 0) > clock,
		targetInZone = hullRoot == nil or inGrownZone(hullRoot.Position),
		thiefInZone = parts == nil or inGrownZone(parts.root.Position),
		thiefShipInZone = thiefShip == nil
			or thiefHull == nil
			or thiefShip:GetAttribute("Sinking") == true -- [r3] takes no hit (rule 1), respawns at its berth
			or inGrownZone(thiefHull.Position),
		standing = parts ~= nil and BoardingService.standingOn(thief, ship),
		inReach = parts ~= nil and inStealReach(parts.root, entry, hullRoot),
		rayClear = parts ~= nil and (rackRay(entry, rayOrigin(parts.root))),
		holdOk = hold ~= nil and hold.prompt == prompt and hold.standing and StealRules.holdOk(
			hold.at,
			hold.endedAt,
			clock,
			steal.GrabHoldSeconds,
			steal.HoldFraction,
			steal.HoldGraceSeconds
		),
		writable = PlayerData.canWrite(thief),
		hasStealable = CargoService.canGrab(ship),
	}
end

-- StealPrompt.Triggered: the rate limit first, then every check (StealRules.grabRefusal, silent), then
-- one frame: the end of the thief's protection, the grab, the shield, the pair lock, the toasts.
local function onGrab(thief: Player, entry: ShipSteal, prompt: ProximityPrompt)
	if not RateLimiter.allow(thief, PROMPT_KEY) then
		return
	end
	if entry.prompt ~= prompt or _ships[entry.ship] ~= entry then
		return
	end
	local refusal = StealRules.grabRefusal(grabFacts(thief, entry, prompt))
	if refusal ~= nil then
		_lastResult[thief] = "refused " .. refusal
		return
	end
	local ship = entry.ship
	local victimKey = ownerKeyOf(ship)
	local wasProtected = isPlayerProtected(thief)
	if wasProtected and not BankService.endProtection(thief) then
		_lastResult[thief] = "refused notsaving"
		return
	end
	local steal = Balance.Steal
	local percent = StealRules.payoutPercent(
		StealRules.tierOf(thief),
		tierOfShip(ship),
		steal.LevelGapThreshold,
		steal.LowTargetPayoutPercent
	)
	local item = CargoService.grabFromRack(thief, ship, percent)
	if item == nil then
		warn("StealService: a checked grab found nothing to move on " .. ship.Name)
		_lastResult[thief] = "refused nothing"
		return
	end
	_shieldUntil[victimKey] = serverNow() + steal.ShieldSeconds -- [r2] keyed by owner
	_pairLocks[pairKey(thief.UserId, victimKey)] = os.clock() + steal.RepeatVictimLockSeconds
	_holds[thief] = nil
	endGrace(thief.UserId) -- [cycle 18] a grab ends your own grace: a carrier is never graced
	dropPrompt(entry)
	_lastResult[thief] = "grabbed uid=" .. tostring(item.uid)
	notify(thief, "GrabbedChest")
	for _, sailor in CrewService.playersOf(ship) do -- [cycle 19] the owner and his crew (no names)
		notify(sailor, "Raided")
	end
	if wasProtected then
		task.delay(steal.ProtectionToastDelaySeconds, notify, thief, "ProtectionOver")
	end
end

local function makePrompt(entry: ShipSteal)
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = PROMPT_NAME
	prompt.ActionText = PROMPT_ACTION_TEXT
	prompt.ObjectText = ""
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.HoldDuration = Balance.Steal.GrabHoldSeconds
	prompt.MaxActivationDistance = Balance.Steal.PromptMaxDistance
	prompt.RequiresLineOfSight = false
	prompt:SetAttribute(NOT_OWN_SHIP_ATTRIBUTE, true)
	prompt:SetAttribute(WHEN_EMPTY_HANDED_ATTRIBUTE, true)
	table.insert(
		entry.connections,
		prompt.PromptButtonHoldBegan:Connect(function(player: Player)
			onHoldBegan(player, entry, prompt)
		end)
	)
	table.insert(
		entry.connections,
		prompt.PromptButtonHoldEnded:Connect(function(player: Player)
			onHoldEnded(player, prompt)
		end)
	)
	table.insert(
		entry.connections,
		prompt.Triggered:Connect(function(player: Player)
			onGrab(player, entry, prompt)
		end)
	)
	entry.prompt = prompt
	prompt.Parent = entry.point
end

-- Protected follows the owner (server memory); the prompt exists exactly while the ship can be robbed.
local function refreshShip(entry: ShipSteal)
	local ship = entry.ship
	local protected = isShipProtected(ship)
	_protected[ship] = protected
	local open = shipOpen(entry, protected or graced(ownerKeyOf(ship))) -- [cycle 18]
	if open and entry.prompt == nil then
		makePrompt(entry)
	elseif not open and entry.prompt ~= nil then
		dropPrompt(entry)
	end
end

-- The spawn listener (OpenSea only): every player ship and Studio rival gets RackBase.StealPoint.
local function bindShip(ship: Model)
	if ownerKeyOf(ship) == 0 or _ships[ship] ~= nil then
		return
	end
	local rack = findPart(ship, RACK_BASE_NAME)
	if rack == nil then
		warn("StealService: " .. ship.Name .. " has no RackBase")
		return
	end
	local point = Instance.new("Attachment")
	point.Name = POINT_NAME
	point.Position = Balance.Steal.StealPointOffset
	point.Parent = rack
	local entry: ShipSteal =
		{ ship = ship, rack = rack, point = point, prompt = nil, connections = {} }
	_ships[ship] = entry
	refreshShip(entry)
end

local function unbindShip(ship: Model)
	local entry = _ships[ship]
	if entry then
		dropPrompt(entry)
		_ships[ship] = nil
	end
	-- [r2] _shieldUntil is keyed by owner and outlives this Model; the Heartbeat sweep drops it
	_protected[ship] = nil
	_warned[ship] = nil
	if isRivalShip(ship) then
		_rival = nil
	end
	local carrier = _rivalCarrier -- [cycle 18] its rival goes, by any path (SpawnRival clears _rival first)
	if carrier ~= nil and carrier.key == ownerKeyOf(ship) then
		dropCarrier()
	end
end

-- HullService.onHit: a landed hit on a carrier's own ship lets go what that carrier holds.
local function onHit(ship: Model, _shooter: Player?, _firingShip: Model)
	CargoService.letGoFromShip(ship)
end

-- [cycle 18] ProtectedShot: the shooter only, only when his own protection refused the hit (never the
-- target's state), at most once per Steal.ProtectedShotToastSeconds. A departed shooter (his ball still lands,
-- HullService) and a session that cannot write (refused, failing closed, but not Protected in his own view)
-- get no toast and no table entry, so nothing is kept after StealService.clear.
local function tellProtectedShot(shooter: Player)
	if shooter.Parent ~= Players then
		return
	end
	local protected = ownProtection(shooter) -- [cycle 19] your own protection refused the shot
	if not protected then
		return
	end
	local clock = os.clock()
	local last = _shotToldAt[shooter]
	if last == nil or clock - last >= Balance.Steal.ProtectedShotToastSeconds then
		_shotToldAt[shooter] = clock
		notify(shooter, "ProtectedShot")
	end
end

-- HullService's PvP decider (rules 2-3). StealRules.hitAllowed decides; the verdict is kept for the
-- Studio Steal read only. [cycle 18] Your own ball on a player ship ends your grace first; a graced target
-- takes no hit. [cycle 19] A shot ends the FIRING SHIP's grace (its owner's key), whoever fired. The shooter side
-- stays the shooter's own Protected, so a Protected player never lands a hit from any ship.
local function pvpAllowed(ship: Model, shooter: Player, firingShip: Model): boolean
	endGrace(ownerKeyOf(firingShip)) -- [cycle 19] the firing ship's grace, whoever fired
	local hullRoot = findPart(ship, HULL_ROOT_NAME)
	local firingRoot = findPart(firingShip, HULL_ROOT_NAME) -- [r2] the shooter's own ship
	if hullRoot == nil or firingRoot == nil then
		_lastPvp = "refused nohull"
		return false
	end
	local facts: StealRules.HitFacts = {
		mode = ShipRegistry.serverMode(),
		targetInZone = inGrownZone(hullRoot.Position),
		shooterInZone = inGrownZone(firingRoot.Position), -- [r2] no shelter for a harbor-mouth camper
		shooterProtected = isPlayerProtected(shooter),
		targetProtected = isShipProtected(ship),
		targetGraced = graced(ownerKeyOf(ship)), -- [cycle 18]
	}
	local allowed = StealRules.hitAllowed(facts)
	_lastPvp = if allowed
		then "allowed"
		elseif facts.mode ~= OPEN_SEA_MODE then "refused mode"
		elseif facts.targetInZone then "refused zone"
		elseif facts.shooterInZone then "refused shooterzone"
		elseif facts.shooterProtected then "refused shooter"
		elseif facts.targetProtected then "refused target"
		else "refused grace"
	if _lastPvp == "refused shooter" then
		tellProtectedShot(shooter)
	end
	return allowed
end

-- [cycle 17 r3] A carry stays answerable only while a landed hit on the carrier's own ship could land
-- (pvpAllowed's target side): the ship exists, is not Sinking (HullService rule 1), its HullRoot is
-- outside the grown zone, and the carrier is not Protected (a session that cannot write fails closed).
-- An unhelmed ship keeps its SailNotch until Ship.EmptyGraceSeconds after its last crew leaves
-- (StopWhenEmpty), which is far enough to cross into the 40-stud band during a carry.
local function carryUnanswerable(carrier: Player): boolean
	local own = ShipRegistry.getShip(carrier)
	local root = if own then findPart(own, HULL_ROOT_NAME) else nil
	return own == nil
		or root == nil
		or own:GetAttribute("Sinking") == true
		or inGrownZone(root.Position)
		or isPlayerProtected(carrier)
		or graced(carrier.UserId) -- [cycle 18] defence in depth: a grab already ended it
end

-- [cycle 18, M5c2] Every carry of a chest whose first victim is victimKey: real carriers from CargoService (a
-- read of its carries; never a Workspace scan), plus, in Studio only, the RivalCarrier's chest.
local function carriesFrom(victimKey: number): { Carry }
	local list: { Carry } = {}
	for _, carry in CargoService.stolenCarriedFrom(victimKey) do
		local parts = BoardingService.getCharacter(carry.carrier)
		if parts then
			table.insert(list, {
				uid = carry.uid,
				root = parts.root,
				grabbedAt = carry.grabbedAt,
				carrier = carry.carrier,
				key = nil,
			})
		end
	end
	local dummy = _rivalCarrier
	if dummy ~= nil and RunService:IsStudio() then
		local item = CargoService.devSynthItem(dummy.key)
		local grabbedAt = if item then item.grabbedAt else nil
		if
			item ~= nil
			and grabbedAt ~= nil
			and item.stolenFromUserId == victimKey
			and dummy.root:IsDescendantOf(workspace)
		then
			table.insert(list, {
				uid = item.uid,
				root = dummy.root,
				grabbedAt = grabbedAt,
				carrier = nil,
				key = dummy.key,
			})
		end
	end
	return list
end

-- [cycle 18] A client-owned root's server copy trails a moving deck (bug #14): for a player aboard his own ship
-- (AboardShipId, server-written), the root plus that ship's velocity at the root x Boarding.LagLeadSeconds
-- (inStealReach's rule). The root itself for the Studio dummy, a swimmer and a player on another ship's deck
-- (AboardShipId names only your own ship).
local function splashLead(player: Player?, root: BasePart): Vector3
	local aboard = if player then player:GetAttribute("AboardShipId") else nil
	local deck = if type(aboard) == "string" and aboard ~= ""
		then ShipRegistry.getShipById(aboard)
		else nil
	local hullRoot = if deck then findPart(deck, HULL_ROOT_NAME) else nil
	return if hullRoot
		then root.Position
			+ hullRoot:GetVelocityAtPosition(root.Position) * Balance.Boarding.LagLeadSeconds
		else root.Position
end

-- [cycle 18, M5c2] Crew_Splash (Data Flow). The client sends nothing; every argument is ignored. In order, all
-- silent: the rate limit, _live, the cooldown (a refused press never extends it; every later press is
-- charged, hit or miss), the character guard, the caller outside the grown zone, then the search: the nearest
-- carry of a chest whose first victim is the caller that StealRules.splashMiss passes, from the server's copy
-- of the caller's root and facing (a range or cone miss is judged once more at the lead points). Then, in the
-- same frame, that chest lets go home. No avatar is touched.
local function onSplash(player: Player)
	if not RateLimiter.allow(player, SPLASH_KEY) then
		return
	end
	if not _live then
		return
	end
	local clock = os.clock()
	if clock < (_splashReadyAt[player] or 0) then
		_lastSplash[player] = "refused cooldown"
		return
	end
	local splash = Balance.Splash
	_splashReadyAt[player] = clock + splash.CooldownSeconds - splash.ServerCooldownSlackSeconds
	local parts = BoardingService.getCharacter(player)
	if parts == nil or parts.humanoid.SeatPart ~= nil then
		_lastSplash[player] = "refused character"
		return
	end
	local callerRoot = parts.root
	local callerPos = callerRoot.Position
	if inGrownZone(callerPos) then
		_lastSplash[player] = "refused zone"
		return
	end
	local best: Carry? = nil
	local bestDistance = math.huge
	local nearestMiss: string? = nil
	local nearestMissDistance = math.huge
	for _, carry in carriesFrom(player.UserId) do
		local targetPos = carry.root.Position
		local facts: StealRules.SplashTarget = {
			callerPos = callerPos,
			callerLook = callerRoot.CFrame.LookVector,
			targetPos = targetPos,
			targetInZone = inGrownZone(targetPos),
			sinceGrab = clock - carry.grabbedAt,
		}
		local miss =
			StealRules.splashMiss(facts, splash.Range, splash.ConeDeg, splash.TargetImmunitySeconds)
		if miss == "range" or miss == "cone" then
			facts.callerPos = splashLead(player, callerRoot)
			facts.targetPos = splashLead(carry.carrier, carry.root)
			if
				StealRules.splashMiss(
					facts,
					splash.Range,
					splash.ConeDeg,
					splash.TargetImmunitySeconds
				) == nil
			then
				miss = nil
			end
		end
		local distance = flatDistance(callerPos, targetPos)
		if miss == nil then
			if distance < bestDistance then
				best = carry
				bestDistance = distance
			end
		elseif distance < nearestMissDistance then
			nearestMiss = miss
			nearestMissDistance = distance
		end
	end
	if best == nil then
		_lastSplash[player] = "refused " .. (nearestMiss or "none")
		return
	end
	local carrier = best.carrier
	local key = best.key
	local result = "none"
	if carrier ~= nil then
		result = CargoService.splashLetGo(carrier, best.uid, player.UserId)
	elseif key ~= nil and RunService:IsStudio() then
		result = CargoService.devSynthLetGo(key) -- the empty-handed dummy stays until its rival goes
	end
	_lastSplash[player] = "splashed uid=" .. tostring(best.uid) .. " result=" .. result
end

-- [cycle 18, M5c2] One victim's chase uid: the carry nearest the victim's root, else 0. A chest on a rack,
-- floating or banked is never chased: the StealPrompt, the LootBeacon and the toasts lead there.
local function chaseUidFor(player: Player): number
	local parts = BoardingService.getCharacter(player)
	local origin = if parts then parts.root.Position else nil
	local bestUid, bestDistance = 0, math.huge
	for _, carry in carriesFrom(player.UserId) do
		local distance = if origin then flatDistance(origin, carry.root.Position) else 0
		if distance < bestDistance then
			bestUid = carry.uid
			bestDistance = distance
		end
	end
	return bestUid
end

-- [cycle 18] ProtectedVoyages: when the count is first known this session, and after each decrease that
-- leaves it above 0. Never at 0: ProtectionOver covers that. A clear (leave or Rejoin) drops the token, so a
-- toast scheduled in an earlier session never fires.
local function tellVoyages(player: Player, token: {})
	if _voyagesPending[player] ~= token then
		return
	end
	_voyagesPending[player] = nil
	if player.Parent ~= Players or not _live then
		return
	end
	local protected, left = protectionOf(player)
	if protected and left > 0 and _toldVoyages[player] ~= left then
		_toldVoyages[player] = left
		notify(player, "ProtectedVoyages", left)
	end
end

-- [cycle 18, M5c2] The owner-only push: each player's own shield deadline, Protected, voyages left and chase
-- uid, to that player only (FireClient), only on a change. A replicated attribute would tell every client
-- who was robbed and who is new.
local function pushStates()
	local steal = Balance.Steal
	for _, player in Players:GetPlayers() do
		local protected, left = protectionOf(player)
		local view: View = {
			shieldUntil = _shieldUntil[player.UserId] or 0,
			protected = protected,
			left = left,
			chase = chaseUidFor(player),
		}
		local sent = _sent[player]
		if
			sent == nil
			or sent.shieldUntil ~= view.shieldUntil
			or sent.protected ~= view.protected
			or sent.left ~= view.left
			or sent.chase ~= view.chase
		then
			_sent[player] = view
			Remotes.Steal_State:FireClient(
				player,
				view.shieldUntil,
				view.protected,
				view.left,
				view.chase
			)
		end
		if
			protected
			and left > 0
			and _toldVoyages[player] ~= left
			and _voyagesPending[player] == nil
		then
			local token = {}
			_voyagesPending[player] = token
			task.delay(
				if _toldVoyages[player] == nil
					then steal.VoyagesToastDelaySeconds
					else steal.ProtectionToastDelaySeconds,
				tellVoyages,
				player,
				token
			)
		end
	end
end

-- [cycle 18] An armed grace starts the first tick the respawned ship's HullRoot is outside the grown zone;
-- expired graces go.
local function refreshGraces()
	for key in _graceArmed do
		local owner = Players:GetPlayerByUserId(key)
		local ship = if owner then ShipRegistry.getShip(owner) else nil
		local root = if ship then findPart(ship, HULL_ROOT_NAME) else nil
		if owner == nil then
			_graceArmed[key] = nil
		elseif
			ship ~= nil
			and root ~= nil
			and ship:GetAttribute("Sinking") ~= true
			and not inGrownZone(root.Position)
		then
			_graceArmed[key] = nil
			_graceUntil[key] = serverNow() + Balance.Steal.RespawnGraceSeconds
		end
	end
	for key, untilAt in _graceUntil do
		if serverNow() >= untilAt then
			_graceUntil[key] = nil
		end
	end
end

-- [cycle 18] ShipRegistry.onShipRespawned: sink respawns only (bound after _live).
local function onRespawned(owner: Player, _ship: Model)
	_graceUntil[owner.UserId] = nil
	_graceArmed[owner.UserId] = true
end

local function onHeartbeat(dt: number)
	_accumulator += dt
	if _accumulator < 1 / Balance.Steal.CheckHz then
		return
	end
	_accumulator = 0
	refreshGraces() -- [cycle 18] before the refresh: a graced ship shows no prompt this tick
	for ship, entry in _ships do
		local ok, err = pcall(refreshShip, entry)
		if not ok and not _warned[ship] then
			_warned[ship] = true -- one line per ship
			warn("StealService: refresh failed for " .. ship.Name .. ": " .. tostring(err))
		end
	end
	local clock = os.clock()
	local carryOk, carryErr = pcall(CargoService.letGoUnanswerable, carryUnanswerable) -- [r3]
	if not carryOk and not _warnedCarry then
		_warnedCarry = true -- one line per server
		warn("StealService: the carry check failed: " .. tostring(carryErr))
	end
	for key, untilAt in _shieldUntil do -- [r2] expired shields (keyed by owner)
		if serverNow() >= untilAt then
			_shieldUntil[key] = nil
		end
	end
	for key, untilClock in _pairLocks do
		if clock >= untilClock then
			_pairLocks[key] = nil
		end
	end
	local stale = Balance.Steal.GrabHoldSeconds + Balance.Steal.HoldGraceSeconds
	for player, hold in _holds do
		if clock - hold.at > stale then
			_holds[player] = nil
		end
	end
	local pushOk, pushErr = pcall(pushStates) -- [cycle 18] after the shield sweep
	if not pushOk and not _warnedPush then
		_warnedPush = true -- one line per server
		warn("StealService: the Steal_State push failed: " .. tostring(pushErr))
	end
end

-- Every BankZone's flat corners lie inside a SafeZone shrunk by the margin (no grab mid-bank by
-- geometry). Outposts arrive in M5e; a failure keeps steal off.
local function bankZonesInsideShrunkSafeZones(): boolean
	local margin = Balance.Steal.SafeZoneMarginStuds
	for _, zone in CollectionService:GetTagged(BANK_ZONE_TAG) do
		if zone:IsA("BasePart") then
			local half = zone.Size * 0.5
			for _, corner in
				{
					Vector3.new(half.X, 0, half.Z),
					Vector3.new(-half.X, 0, half.Z),
					Vector3.new(half.X, 0, -half.Z),
					Vector3.new(-half.X, 0, -half.Z),
				}
			do
				if
					not ShipRegistry.inSafeZoneGrown(zone.CFrame:PointToWorldSpace(corner), -margin)
				then
					return false
				end
			end
		end
	end
	return true
end

-- Main's leave: the hold record only (CargoService.clear already let go any stolen chest). Pair locks
-- stay: they are keyed by UserId and outlive a rejoin in this server.
function StealService.clear(player: Player)
	_holds[player] = nil
	_lastResult[player] = nil
	_splashReadyAt[player] = nil -- [cycle 18]
	_lastSplash[player] = nil
	_sent[player] = nil
	_toldVoyages[player] = nil
	_voyagesPending[player] = nil -- a scheduled toast finds no token and stays silent
	_shotToldAt[player] = nil
	endGrace(player.UserId)
end

-- Studio DevHooks -------------------------------------------------------------------------------

-- A rival spot must be open water: no colliding part (a pier, a bollard) in a hull-sized box. Ships,
-- loose chests, characters, terrain water and the zone volumes are not obstacles. [cycle 18 fix round 1] Nor is
-- the RivalCarrier: it goes with its rival (onShipDespawning), which devSpawnRival despawns once this passes.
local function rivalSpotBlocked(pivot: CFrame): boolean
	local exclude: { Instance } = { workspace.Terrain }
	for _, folderName in { "Ships", "Loot" } do
		local folder = workspace:FindFirstChild(folderName)
		if folder then
			table.insert(exclude, folder)
		end
	end
	for _, other in Players:GetPlayers() do
		if other.Character then
			table.insert(exclude, other.Character)
		end
	end
	local carrier = _rivalCarrier -- [cycle 18 fix round 1]
	if carrier ~= nil then
		table.insert(exclude, carrier.model)
	end
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = exclude
	local box = pivot * Balance.Dev.RivalClearanceOffset
	for _, part in workspace:GetPartBoundsInBox(box, Balance.Dev.RivalClearanceSize, params) do
		if
			part.CanCollide
			and not CollectionService:HasTag(part, SAFE_ZONE_TAG)
			and not CollectionService:HasTag(part, BANK_ZONE_TAG)
		then
			return true
		end
	end
	return false
end

local function devSpawnRival(player: Player, tier: unknown, side: unknown): string
	local tierNumber = if tier == nil then 0 else tier
	if
		type(tierNumber) ~= "number"
		or tierNumber % 1 ~= 0
		or math.abs(tierNumber) > Balance.Dev.RivalMaxTier
	then
		return "bad tier"
	end
	local own = ShipRegistry.getShip(player)
	local ownRoot = if own then findPart(own, HULL_ROOT_NAME) else nil
	if ownRoot == nil then
		return "no ship"
	end
	local far = side == FAR_PORT_SIDE or side == FAR_STARBOARD_SIDE -- [cycle 18] the travel-floor drill
	local sign = if side == PORT_SIDE or side == FAR_PORT_SIDE then -1 else 1
	local abeam = if far then Balance.Dev.RivalFarAbeamStuds else Balance.Dev.RivalAbeamStuds
	local _, yaw, _ = ownRoot.CFrame:ToOrientation()
	local spot = ownRoot.CFrame:PointToWorldSpace(Vector3.new(sign * abeam, 0, 0))
	local pivot = CFrame.new(spot.X, ownRoot.Position.Y, spot.Z) * CFrame.fromOrientation(0, yaw, 0)
	if inGrownZone(pivot.Position) then
		return "refused safezone"
	end
	if rivalSpotBlocked(pivot) then
		return "refused blocked"
	end
	local previous = _rival
	if previous then
		_rival = nil
		ShipRegistry.devDespawnRival(previous.ship)
	end
	_rivalCount += 1
	local key = Balance.Dev.RivalKeyBase - _rivalCount
	local ship = ShipRegistry.devSpawnRival(key, pivot)
	if ship == nil then
		return "none"
	end
	local count, value = CargoService.devRivalRack(ship)
	_rival = { key = key, ship = ship, tier = tierNumber :: number }
	local entry = _ships[ship]
	if entry then
		refreshShip(entry)
	end
	return string.format(
		"rival=%s key=%d tier=%d cargo=%d value=%d inSafe=false",
		ship.Name,
		key,
		tierNumber :: number,
		count,
		value
	)
end

-- [fix round 1, review c17 #1] RaidMe's optional second argument: "stow" racks the synthetic carry on the
-- rival (DevHooks only).
local STOW_MODE = "stow"

-- [cycle 18 fix round 1] Studio only (RaidMe "carry"): CARRIER_COLLISION_GROUP exists and collides with no
-- group, itself and Default included. The engine turns CanCollide back on for an R15's UpperTorso and LowerTorso
-- (SP1 read collide=2 with EvaluateStateMachine false), and a CanCollide part ignores CanQuery. A group that
-- collides with nothing holds in physics and in every spatial query run in a group (Raycast/OverlapParams
-- CollisionGroup, Default when unset). Registered at first use, so no live server ever holds it; paired again at
-- every carry. False on any error (an unregistered group and the 32-group limit both throw).
local function carrierGroupReady(): boolean
	if not RunService:IsStudio() then
		return false
	end
	local group = CARRIER_COLLISION_GROUP
	local ok, ready = pcall(function(): boolean
		if not PhysicsService:IsCollisionGroupRegistered(group) then
			PhysicsService:RegisterCollisionGroup(group)
		end
		local names = { DEFAULT_COLLISION_GROUP }
		for _, info in PhysicsService:GetRegisteredCollisionGroups() do
			table.insert(names, info.name)
		end
		for _, name in names do
			PhysicsService:CollisionGroupSetCollidable(group, name, false)
		end
		for _, name in names do
			if PhysicsService:CollisionGroupsAreCollidable(group, name) then
				return false
			end
		end
		return true
	end)
	return ok and ready == true
end

-- [cycle 18, M5c2] Studio only (RaidMe "carry"): the RivalCarrier is built BEFORE the grab, because the R15 build
-- yields (it loads the default body) and the chest's grabbedAt must start at the grab. An R15 from a blank
-- HumanoidDescription, else a 1-part rig. Every part is Anchored with CanTouch and CanQuery false; no name or
-- health shows. [cycle 18 fix round 1] Every part is also in CARRIER_COLLISION_GROUP (devRaidCarry checked that it
-- collides with no group), so it can never push an avatar or answer a query, whatever the engine does to CanCollide.
local function buildCarrier(): (Model, string)
	local built, made = pcall(function(): Model
		return Players:CreateHumanoidModelFromDescriptionAsync(
			Instance.new("HumanoidDescription"),
			Enum.HumanoidRigType.R15
		)
	end)
	local rig = "R15"
	local model: Model
	if
		built
		and typeof(made) == "Instance"
		and made:IsA("Model")
		and findPart(made, HUMANOID_ROOT_NAME) ~= nil
		and made:FindFirstChildOfClass("Humanoid") ~= nil
	then
		model = made
	else
		if built and typeof(made) == "Instance" then
			made:Destroy()
		end
		rig = "min"
		model = Instance.new("Model")
		local rootPart = Instance.new("Part")
		rootPart.Name = HUMANOID_ROOT_NAME
		rootPart.Size = Vector3.new(2, 2, 1)
		rootPart.Parent = model
		local fallbackHumanoid = Instance.new("Humanoid")
		fallbackHumanoid.RequiresNeck = false -- no Head: it must never enter Dead
		fallbackHumanoid.BreakJointsOnDeath = false
		fallbackHumanoid.Parent = model
		model.PrimaryPart = rootPart
	end
	model.Name = CARRIER_NAME
	local humanoid = model:FindFirstChildOfClass("Humanoid") :: Humanoid
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	humanoid.EvaluateStateMachine = false -- no state logic (it does not stop the forced torso CanCollide)
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			part.Anchored = true
			part.CanCollide = false
			part.CanTouch = false
			part.CanQuery = false
			part.CollisionGroup = CARRIER_COLLISION_GROUP -- [cycle 18 fix round 1]
		end
	end
	return model, rig
end

-- [cycle 18] Studio only, no yield: the old RivalCarrier goes (it holds nothing, because the grab needed an empty
-- synthetic carry). The new one stands on the rival deck below Dev.RivalCarrierOffset (a down ray, Include the
-- rival) and takes the synthetic carry into its hands (CargoService.devSynthHold). Only _rivalCarrier admits
-- it to the splash and the chase.
local function placeCarrier(rival: Rival, model: Model, rig: string): string
	dropCarrier()
	local rivalRoot = findPart(rival.ship, HULL_ROOT_NAME)
	local root = findPart(model, HUMANOID_ROOT_NAME)
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	if rivalRoot == nil or root == nil or humanoid == nil then
		model:Destroy()
		return " carrier=none"
	end
	local spot = rivalRoot.CFrame * Balance.Dev.RivalCarrierOffset
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { rival.ship }
	local hit = workspace:Raycast(
		spot.Position,
		Vector3.new(0, -Balance.Dev.RivalCarrierRayStuds, 0),
		params
	)
	local floorY = if hit then hit.Position.Y else rivalRoot.Position.Y
	local _, yaw, _ = rivalRoot.CFrame:ToOrientation()
	model:PivotTo(
		CFrame.new(spot.Position.X, floorY + humanoid.HipHeight + root.Size.Y / 2, spot.Position.Z)
			* CFrame.fromOrientation(0, yaw, 0)
	)
	model.Parent = workspace
	if not CargoService.devSynthHold(rival.key, root) then
		model:Destroy()
		return " carrier=none"
	end
	_rivalCarrier = { key = rival.key, model = model, root = root, rig = rig }
	return " carrier=" .. CARRIER_NAME .. " rig=" .. rig
end

-- RaidMe: the rival's synthetic thief grabs your top non-personal chest under every target-side rule.
-- [fix round 1] With mode STOW_MODE it then racks the chest on the rival's lowest free slot, still stolen
-- (CargoService.devSynthStow), so you can grab it back from the rival's rack; the reply gains
-- " stowed=<slot>" (0 when the stow was refused and the synthetic carry stays).
local function devRaidMe(player: Player, mode: unknown): string
	local rival = _rival
	if rival == nil or rival.ship.Parent == nil then
		return "refused norival"
	end
	local ship = ShipRegistry.getShip(player)
	local hullRoot = if ship then findPart(ship, HULL_ROOT_NAME) else nil
	if ship == nil or hullRoot == nil then
		return "refused noship"
	end
	local top = CargoService.stealableItem(ship)
	local refusal = StealRules.grabRefusal({
		mode = ShipRegistry.serverMode(),
		character = true,
		carrying = false,
		ownShip = false,
		sinking = ship:GetAttribute("Sinking") == true,
		bankBusy = BankService.isBusy(ship),
		protected = isShipGuarded(ship), -- [cycle 18]
		now = serverNow(),
		shieldUntil = shieldUntilOf(ship),
		pairLocked = (_pairLocks[pairKey(rival.key, player.UserId)] or 0) > os.clock(),
		-- [r2, r3] the rival is the thief's ship (SpawnRival refused the grown zone); a Sinking rival
		-- refuses, as a real thief's Sinking ship does
		thiefShipInZone = rival.ship:GetAttribute("Sinking") == true,
		targetInZone = inGrownZone(hullRoot.Position),
		thiefInZone = false,
		standing = true,
		inReach = true,
		rayClear = true,
		holdOk = true,
		writable = true,
		hasStealable = top ~= nil and CargoService.canGrab(ship),
	})
	if refusal ~= nil then
		return "refused " .. refusal
	end
	local slot = if top then top.slot else nil
	local steal = Balance.Steal
	local percent = StealRules.payoutPercent(
		rival.tier,
		StealRules.tierOf(player),
		steal.LevelGapThreshold,
		steal.LowTargetPayoutPercent
	)
	local item = CargoService.devSynthGrab(rival.key, rival.ship, ship, percent)
	if item == nil then
		return "refused nothing"
	end
	_shieldUntil[player.UserId] = serverNow() + steal.ShieldSeconds -- [r2] keyed by owner
	_pairLocks[pairKey(rival.key, player.UserId)] = os.clock() + steal.RepeatVictimLockSeconds
	local entry = _ships[ship]
	if entry then
		refreshShip(entry)
	end
	notify(player, "Raided")
	local reply = string.format(
		"grabbed uid=%d type=%s slot=%d shieldLeft=%d",
		item.uid,
		item.typeId,
		slot or 0,
		steal.ShieldSeconds
	)
	if mode == STOW_MODE then
		local stowed = CargoService.devSynthStow(rival.key)
		local rivalEntry = _ships[rival.ship]
		if rivalEntry then
			refreshShip(rivalEntry) -- the rival's prompt opens at once on the racked chest
		end
		reply ..= " stowed=" .. tostring(stowed or 0)
	end
	return reply
end

-- [cycle 18, M5c2] Studio only: RaidMe "carry". The rig is built first (it yields), then devRaidMe's grab under
-- every target-side rule, then, in the grab's frame, placeCarrier. A refused grab destroys the rig and leaves any
-- existing RivalCarrier alone. [cycle 18 fix round 1] Without a collide-nothing group there is no rig and no grab.
local function devRaidCarry(player: Player): string
	if not carrierGroupReady() then
		return "refused carriergroup"
	end
	local model, rig = buildCarrier()
	local reply = devRaidMe(player, nil)
	local rival = _rival
	if rival == nil or string.sub(reply, 1, #GRABBED_PREFIX) ~= GRABBED_PREFIX then
		model:Destroy()
		return reply
	end
	return reply .. placeCarrier(rival, model, rig)
end

local function devRivalBank(): string
	local rival = _rival
	local item = if rival then CargoService.devSynthTake(rival.key) else nil
	if item == nil then
		return "none"
	end
	local salvage = StealRules.salvageOf(item.value, Balance.Steal.SalvagePercent)
	local victim = Players:GetPlayerByUserId(item.stolenFromUserId or 0)
	local paid = victim ~= nil and BankService.salvage(victim, salvage)
	return string.format("banked salvage=%d paid=%s", if paid then salvage else 0, tostring(paid))
end

local function devShieldEnd(player: Player, target: unknown): string
	local rival = _rival
	local ship = if target == RIVAL_TARGET
		then (if rival then rival.ship else nil)
		else ShipRegistry.getShip(player)
	if ship == nil then
		return "none"
	end
	_shieldUntil[ownerKeyOf(ship)] = serverNow() -- [r2] keyed by owner
	local entry = _ships[ship]
	if entry then
		refreshShip(entry)
	end
	return "shield=0"
end

-- The landed-hit let-go on your own ship, exactly as onHit runs it (a rival cannot fire, and a player
-- cannot shell his own ship).
local function devHitOwn(player: Player): string
	local own = ShipRegistry.getShip(player)
	if own == nil then
		return "none"
	end
	return "released=" .. tostring(CargoService.letGoFromShip(own))
end

-- [cycle 18] Studio only: your own ship sinks exactly as at health 0 (HullService.devSink).
local function devSinkOwn(player: Player): string
	local own = ShipRegistry.getShip(player)
	return if own then HullService.devSink(own) else "none"
end

-- [cycle 18] Studio only: GraceStart / GraceEnd on your ship ("own") or the rival ("rival"). The reply rounds
-- the time left up, so a fresh grace reads graceLeft=60.
local function devGrace(player: Player, target: unknown, start: boolean): string
	local rival = _rival
	local key = if target == RIVAL_TARGET then (if rival then rival.key else nil) else player.UserId
	local ship = if target == RIVAL_TARGET
		then (if rival then rival.ship else nil)
		else ShipRegistry.getShip(player)
	if key == nil then
		return "none"
	end
	if start then
		_graceArmed[key] = nil
		_graceUntil[key] = serverNow() + Balance.Steal.RespawnGraceSeconds
	else
		endGrace(key)
	end
	local entry = if ship then _ships[ship] else nil
	if entry then
		refreshShip(entry)
	end
	return "graceLeft=" .. tostring(math.max(0, math.ceil((_graceUntil[key] or 0) - serverNow())))
end

local function shipView(ship: Model?): { [string]: any }?
	if ship == nil then
		return nil
	end
	local entry = _ships[ship]
	return {
		name = ship.Name,
		key = ownerKeyOf(ship),
		cargo = ship:GetAttribute("CargoCount"),
		value = ship:GetAttribute("CargoValue"),
		protected = _protected[ship],
		shieldLeft = math.max(0, math.floor(shieldUntilOf(ship) - serverNow())),
		graceLeft = math.max(0, math.floor((_graceUntil[ownerKeyOf(ship)] or 0) - serverNow())), -- [cycle 18]
		prompt = entry ~= nil and entry.prompt ~= nil,
		hull = ship:GetAttribute("HullHealth"),
		sinking = ship:GetAttribute("Sinking") == true,
	}
end

local function devRead(player: Player): string
	local rival = _rival
	local carrier = _rivalCarrier
	local sent = _sent[player]
	local lockCount = 0
	for _ in _pairLocks do
		lockCount += 1
	end
	return HttpService:JSONEncode({
		mode = ShipRegistry.serverMode(),
		own = shipView(ShipRegistry.getShip(player)),
		rival = shipView(if rival then rival.ship else nil),
		rivalTier = if rival then rival.tier else nil,
		onRival = rival ~= nil and BoardingService.standingOn(player, rival.ship),
		last = _lastResult[player] or "",
		pvp = _lastPvp,
		holding = _holds[player] ~= nil,
		pairLocks = lockCount,
		cargo = CargoService.devStealState(player),
		graceArmed = _graceArmed[player.UserId] == true, -- [cycle 18]
		splash = {
			last = _lastSplash[player] or "",
			readyIn = math.max(
				0,
				math.ceil(((_splashReadyAt[player] or 0) - os.clock()) * 10) / 10
			),
		},
		view = if sent
			then {
				shieldLeft = math.max(0, math.floor(sent.shieldUntil - serverNow())),
				protected = sent.protected,
				left = sent.left,
				chase = sent.chase,
			}
			else nil,
		carrier = if carrier
			then {
				name = carrier.model.Name,
				rig = carrier.rig,
				standing = carrier.model:IsDescendantOf(workspace),
				holding = CargoService.devSynthItem(carrier.key) ~= nil,
			}
			else nil,
	})
end

local function devRay(player: Player): string
	local rival = _rival
	local entry = if rival then _ships[rival.ship] else nil
	local parts = BoardingService.getCharacter(player)
	if entry == nil or parts == nil then
		return "none"
	end
	local clear, hitName = rackRay(entry, rayOrigin(parts.root))
	return string.format("hit=%s clear=%s", hitName, tostring(clear))
end

-- Studio DevHooks only (Main): SpawnRival ([cycle 18] side "farport"/"farstarboard"), RaidMe ([fix round 1]
-- optionally "stow"; [cycle 18] or "carry"), RivalLetGo, RivalBank, ShieldEnd, HitOwn, Steal, StealRay,
-- [cycle 18] SinkOwn, GraceStart and GraceEnd.
function StealService.dev(op: string, player: Player, first: unknown, second: unknown): string
	if not RunService:IsStudio() then
		error("StealService.dev is Studio only")
	end
	if not _live then
		return "dark"
	end
	if op == "SpawnRival" then
		return devSpawnRival(player, first, second)
	elseif op == "RaidMe" then
		-- [fix round 1] first: nil, or "stow"; [cycle 18] or "carry" (the rig is built before the grab)
		return if first == CARRY_MODE then devRaidCarry(player) else devRaidMe(player, first)
	elseif op == "RivalLetGo" then
		local rival = _rival
		return if rival then CargoService.devSynthLetGo(rival.key) else "none"
	elseif op == "RivalBank" then
		return devRivalBank()
	elseif op == "ShieldEnd" then
		return devShieldEnd(player, first)
	elseif op == "HitOwn" then
		return devHitOwn(player)
	elseif op == "Steal" then
		return devRead(player)
	elseif op == "StealRay" then
		return devRay(player)
	elseif op == "SinkOwn" then
		return devSinkOwn(player)
	elseif op == "GraceStart" then
		return devGrace(player, first, true)
	elseif op == "GraceEnd" then
		return devGrace(player, first, false)
	end
	return "unknown op"
end

-- Config asserts on every server (a bad row stops the boot), then the binds on an open-sea server only.
function StealService.init()
	if _initialized then
		return
	end
	_initialized = true
	local steal = Balance.Steal
	assert(
		Balance.NewPlayer.ProtectedVoyages == PlayerSchema.DEFAULTS.stats.protectedVoyagesLeft,
		"StealService: NewPlayer.ProtectedVoyages differs from PlayerSchema's default"
	)
	assert(
		steal.SalvagePercent % 1 == 0 and steal.SalvagePercent > 0 and steal.SalvagePercent < 100,
		"StealService: Steal.SalvagePercent must be a whole number in 1..99"
	)
	assert(
		steal.LowTargetPayoutPercent % 1 == 0
			and steal.LowTargetPayoutPercent > 0
			and steal.LowTargetPayoutPercent <= 100,
		"StealService: Steal.LowTargetPayoutPercent must be a whole number in 1..100"
	)
	local minValue = math.huge
	for _, row in Content.TreasureTypes do
		minValue = math.min(minValue, row.Value)
	end
	assert(
		StealRules.thiefPayout(minValue, steal.LowTargetPayoutPercent, steal.SalvagePercent) >= 1
			and StealRules.salvageOf(minValue, steal.SalvagePercent) >= 1,
		"StealService: the smallest chest must pay at least 1 to the thief and to the victim"
	)
	assert(
		steal.StowTravelSlackStuds >= 0
			and steal.StowTravelSlackStuds < Balance.Cargo.MaxStowFromPickupStuds,
		"StealService: Steal.StowTravelSlackStuds must be in 0..Cargo.MaxStowFromPickupStuds"
	)
	local splash = Balance.Splash
	assert(
		splash.Range > 0
			and splash.ConeDeg > 0
			and splash.ConeDeg <= 360
			and splash.ServerCooldownSlackSeconds >= 0
			and splash.ServerCooldownSlackSeconds < splash.CooldownSeconds,
		"StealService: Splash.Range > 0, ConeDeg in 1..360, and 0 <= ServerCooldownSlackSeconds < CooldownSeconds"
	)
	-- [cycle 18, M5c2] On EVERY server, before the Harbor return: a Harbor server rate-limits Crew_Splash and
	-- drops it at `_live` (nothing queues unhandled, nothing is written).
	Remotes.Crew_Splash.OnServerEvent:Connect(onSplash)
	if ShipRegistry.serverMode() ~= OPEN_SEA_MODE then
		return -- Harbor: nothing binds (every live server before M5g)
	end
	if not bankZonesInsideShrunkSafeZones() then
		warn(
			"StealService: a BankZone reaches within Steal.SafeZoneMarginStuds of a SafeZone edge; steal and PvP hits stay off"
		)
		return
	end
	_live = true
	HullService.setPvpDecider(pvpAllowed)
	HullService.onHit(onHit)
	-- A spawn listener that throws would abort the spawn: the bind runs in pcall.
	ShipRegistry.onShipSpawned(function(ship: Model)
		local ok, err = pcall(bindShip, ship)
		if not ok then
			warn("StealService: binding " .. ship.Name .. " failed: " .. tostring(err))
		end
	end)
	ShipRegistry.onShipDespawning(unbindShip)
	ShipRegistry.onShipRespawned(onRespawned) -- [cycle 18] the respawn grace (sink respawns only)
	RunService.Heartbeat:Connect(onHeartbeat)
end

return table.freeze(StealService)
