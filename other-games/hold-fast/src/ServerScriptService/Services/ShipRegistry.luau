--!strict
-- ShipRegistry: one ship per player, at a berth, plus the AI ships [M2]. Spawns and despawns ships
-- and answers lookups. Services that bind to a ship (ShipController, BoardingService, HelmService,
-- HullService, CannonService) register listeners in their init(); Main inits them in that order, so
-- a spawn runs attach, then the binds. This keeps ShipRegistry free of require cycles (those
-- services require ShipRegistry), and adoptPart re-asserts ownership itself for the same reason.
-- [M2] spawnAi / despawnAi, adoptPart, held berths and the sink respawn. [cycle 14, M5a] The server
-- mode, cached at init; the berth order by mode, inSafeZone (SafeZone-tagged Parts) and devState
-- (Studio). [cycle 17, M5c1] releasePart, inSafeZoneGrown, and the Studio-only
-- devSpawnRival/devDespawnRival (synthetic rivals in _rivalShips; never filled on a live server).
-- [cycle 19, M5d1] devRivalShip (Studio only): a rival by owner key, for CrewService's synthetic captains.
-- [M3] onShipPreparing: the pre-live hook of spawnFor step 7, where LoadoutService applies the
-- player's look to the anchored, unparented clone. ShipRegistry never requires LoadoutService or
-- PlayerData; spawnAi never runs these listeners.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local ShipMath = require(ReplicatedStorage.Shared.ShipMath)
local VoxelParts = require(ReplicatedStorage.Shared.VoxelParts)

local SHIP_TAG = "Ship"
local AI_SHIP_TAG = "AiShip"
local BERTH_TAG = "Berth"
local INTERACTABLE_TAG = "Interactable"
local SAFE_ZONE_TAG = "SafeZone" -- [cycle 14, M5a] the harbor apron; outposts from M5e
local SHIPS_COLLISION_GROUP = "Ships"
local AI_SHIPS_COLLISION_GROUP = "AiShips" -- registered by Main; never collides with any character
local HARBOR_MODE = "Harbor"
local OPEN_SEA_MODE = "OpenSea"
local LADDER_NAMES = { "LadderPort", "LadderStarboard" }
local AI_NAME_PREFIX = "Ai_"
local RIVAL_NAME_PREFIX = "Rival_" -- [cycle 17] Studio rivals: Rival_<n>, key Dev.RivalKeyBase - n
local RIVAL_PLATE_TEXT = "Rival" -- [cycle 17] a fixed plate; never a name
local LOOT_FOLDER_NAME = "Loot" -- [cycle 17] releasePart's destination, created by Main
local DEFAULT_COLLISION_GROUP = "Default" -- [cycle 17] a released part leaves the ship's group
local AI_PATROL_STATE = "Patrol"
local ROOT_WELD_NAME = "RootWeld"
-- The AI livery (Content.AiRoutes Livery): the sail on the three sail Parts, the stripe on the two
-- hull stripes and the mast flag. All are single Parts, so VoxelParts.setColor accepts them.
local AI_SAIL_PARTS = { "SailFull", "SailHalf", "SailFurled" }
local AI_STRIPE_PARTS = { "HullStripePort", "HullStripeStarboard", "MastFlag" }
-- A sink respawn that finds no berth tries once more before it gives up (cycle 9).
local SINK_RESPAWN_RETRIES = 1

export type SpawnListener = (ship: Model, headingRad: number) -> ()
export type DespawnListener = (ship: Model) -> ()
export type RespawnListener = (player: Player, ship: Model) -> ()
export type PreparingListener = (ship: Model, player: Player) -> ()
export type AdoptOptions = {
	collide: boolean?, -- keep CanCollide / CanQuery (default: off)
}

local function remoteEvent(name: string): RemoteEvent
	local folder = ReplicatedStorage:FindFirstChild("Remotes")
	local remote = folder and folder:FindFirstChild(name)
	if remote and remote:IsA("RemoteEvent") then
		return remote
	end
	error("ShipRegistry: ReplicatedStorage.Remotes." .. name .. " is missing")
end

local Remotes = {
	Ui_Notify = remoteEvent("Ui_Notify"),
}

local ShipRegistry = {}

local _shipByPlayer: { [Player]: Model } = {}
local _ownerByShip: { [Model]: Player } = {}
local _berthByShip: { [Model]: number } = {}
local _shipByBerth: { [number]: Model } = {}
local _aiShips: { [Model]: number } = {} -- AI ship -> its index n in Ai_<n>
local _rivalShips: { [Model]: number } = {} -- [cycle 17] Studio rival -> its owner key (never filled live)
local _heldBerth: { [number]: Player } = {} -- a berth kept for a sunk ship's owner
local _respawnThreads: { [Player]: thread } = {}
local _releasing: { [Model]: boolean } = {}
local _destroyingConnections: { [Model]: RBXScriptConnection } = {}
local _spawnListeners: { SpawnListener } = {}
local _despawnListeners: { DespawnListener } = {}
local _respawnListeners: { RespawnListener } = {}
local _preparingListeners: { PreparingListener } = {}
local _bootMode: string? = nil -- [cycle 14] set once by init (Main's step-4 mode)

local function notify(player: Player, messageId: string)
	local messageIndex = Content.MessageIndex[messageId]
	if messageIndex and player.Parent then
		Remotes.Ui_Notify:FireClient(player, messageIndex)
	end
end

local function serverMode(): string
	if _bootMode then
		return _bootMode
	end
	local mode = ReplicatedStorage:GetAttribute("ServerMode")
	return if type(mode) == "string" then mode else Balance.World.DefaultServerMode
end

-- [cycle 14, M5a] The fill order for this server's mode (the mode is fixed at boot).
local function berthOrder(): { number }
	return if serverMode() == OPEN_SEA_MODE
		then Balance.World.OpenSeaBerthOrder
		else Balance.World.HarborBerthOrder
end

local function findPart(parent: Instance, name: string): BasePart?
	local child = parent:FindFirstChild(name)
	if child and child:IsA("BasePart") then
		return child
	end
	return nil
end

local function getTemplate(): Model?
	local templates = ServerStorage:FindFirstChild("ShipTemplates")
	local template = templates and templates:FindFirstChild("Sloop")
	if template and template:IsA("Model") then
		return template
	end
	return nil
end

-- The Berth-tagged Bollard Part for a berth index, or nil.
local function findBerthPart(index: number): BasePart?
	for _, tagged in CollectionService:GetTagged(BERTH_TAG) do
		if tagged:IsA("BasePart") and tagged:GetAttribute("BerthIndex") == index then
			return tagged
		end
	end
	return nil
end

-- Berth<index>.ShipPivot: the Bollard's parent is the Berth Model.
local function findShipPivot(index: number): BasePart?
	local berthPart = findBerthPart(index)
	local berthModel = berthPart and berthPart.Parent
	if not berthModel then
		return nil
	end
	return findPart(berthModel, "ShipPivot")
end

-- Heading in radians of a CFrame's look vector (0 = north, -Z).
local function headingOf(cframe: CFrame): number
	local look = cframe.LookVector
	return math.atan2(look.X, -look.Z)
end

local function countPlayerShips(): number
	local count = 0
	for ship in _ownerByShip do
		if ship:GetAttribute("OwnerUserId") ~= 0 then
			count += 1
		end
	end
	return count
end

-- Forget a ship and tell every listener it is going. Idempotent; the caller destroys the Model.
-- A ship is known when it has an owner, a berth or an AI index (cycle 9: an AI ship has neither of
-- the first two, and returning early for it leaked every listener's state).
local function release(ship: Model)
	local owner = _ownerByShip[ship]
	if
		_releasing[ship]
		or (
			owner == nil
			and _berthByShip[ship] == nil
			and _aiShips[ship] == nil
			and _rivalShips[ship] == nil -- [cycle 17] a Studio rival (never on a live server)
		)
	then
		return
	end
	_releasing[ship] = true
	for _, listener in _despawnListeners do
		local ok, err = pcall(listener, ship)
		if not ok then
			warn("ShipRegistry: despawn listener failed for " .. ship.Name .. ": " .. tostring(err))
		end
	end
	local berthIndex = _berthByShip[ship]
	if berthIndex and _shipByBerth[berthIndex] == ship then
		_shipByBerth[berthIndex] = nil
	end
	if owner and _shipByPlayer[owner] == ship then
		_shipByPlayer[owner] = nil
	end
	_ownerByShip[ship] = nil
	_berthByShip[ship] = nil
	local connection = _destroyingConnections[ship]
	if connection then
		connection:Disconnect()
		_destroyingConnections[ship] = nil
	end
	_aiShips[ship] = nil -- last: the caller's next spawnAi finds this index free
	_rivalShips[ship] = nil -- [cycle 17]
	_releasing[ship] = nil
end

local function abortSpawn(ship: Model, reason: string)
	warn("ShipRegistry: spawn of " .. ship.Name .. " aborted: " .. reason)
	release(ship)
	ship:Destroy()
end

-- Collision group and CanTouch everywhere; density on HullBody's parts only; Massless on every
-- other part except HullRoot. HullBody is a Model, so it never gets properties itself.
local function applyHullPhysics(ship: Model, hullRoot: BasePart, hullBody: Instance, group: string)
	local shipProps = Balance.Ship
	local hullProperties = PhysicalProperties.new(
		shipProps.HullDensity,
		shipProps.HullFriction,
		shipProps.HullElasticity,
		shipProps.HullFrictionWeight,
		shipProps.HullElasticityWeight
	)
	local isHullBodyPart: { [BasePart]: boolean } = {}
	for _, part in VoxelParts.baseParts(hullBody) do
		isHullBodyPart[part] = true
		part.CustomPhysicalProperties = hullProperties
		part.Massless = false
	end
	for _, part in VoxelParts.baseParts(ship) do
		part.CollisionGroup = group
		part.CanTouch = false
		if part ~= hullRoot and not isHullBodyPart[part] then
			part.Massless = true
		end
	end
end

-- The spawn attributes every ship starts with; ShipController, HelmService and CourseService own
-- their rows from here on.
local function setSpawnAttributes(ship: Model, ownerUserId: number, berthIndex: number)
	CollectionService:AddTag(ship, SHIP_TAG)
	ship:SetAttribute("OwnerUserId", ownerUserId)
	ship:SetAttribute("ShipId", ship.Name)
	ship:SetAttribute("BerthIndex", berthIndex)
	ship:SetAttribute("SailNotch", 0)
	ship:SetAttribute("RudderNotch", 0)
	ship:SetAttribute("AnchorDown", true)
	ship:SetAttribute("Speed", 0)
	ship:SetAttribute("HeadingDeg", 0)
	ship:SetAttribute("Helmsman", 0)
	ship:SetAttribute("NextGateIndex", 1)
	ship:SetAttribute("NextGateBearingDeg", 0)
	ship:SetAttribute("NextGateRelDeg", 0)
end

local function setNameLabel(ship: Model, text: string)
	local namePlate = ship:FindFirstChild("NamePlate")
	local nameGui = namePlate and namePlate:FindFirstChild("NameGui")
	local nameLabel = nameGui and nameGui:FindFirstChild("NameLabel")
	if nameLabel and nameLabel:IsA("TextLabel") then
		nameLabel.Text = text
	end
end

-- Steps 11-12 of every spawn: unanchor everything, assert, server ownership (also turns
-- auto-ownership off), then the spawn listeners. Returns false after aborting the spawn.
local function goLive(ship: Model, hullRoot: BasePart, heading: number): boolean
	for _, part in VoxelParts.baseParts(ship) do
		part.Anchored = false
	end
	if VoxelParts.anyAnchored(ship) then
		abortSpawn(ship, "a part stayed Anchored")
		return false
	end
	local owned, ownerError = pcall(hullRoot.SetNetworkOwner, hullRoot, nil)
	if not owned then
		abortSpawn(ship, "SetNetworkOwner failed: " .. tostring(ownerError))
		return false
	end
	for _, listener in _spawnListeners do
		local ok, err = pcall(listener, ship, heading)
		if not ok then
			abortSpawn(ship, "spawn listener failed: " .. tostring(err))
			return false
		end
	end
	return true
end

-- A berth this player may take: free, not held for someone else, and present in the world.
local function berthAvailable(index: number, player: Player): BasePart?
	if _shipByBerth[index] ~= nil then
		return nil
	end
	local holder = _heldBerth[index]
	if holder ~= nil and holder ~= player then
		return nil
	end
	return findShipPivot(index)
end

function ShipRegistry.init()
	_bootMode = serverMode() -- [cycle 14] fixed for the server's life
	local berthCount = #CollectionService:GetTagged(BERTH_TAG)
	if berthCount ~= Balance.World.BerthCount then
		warn(
			string.format(
				"ShipRegistry: %d Berth-tagged parts, Balance.World.BerthCount is %d",
				berthCount,
				Balance.World.BerthCount
			)
		)
	end
	-- [cycle 14, M5a] Both fill orders: whole indices in 1..BerthCount, no repeats, each with a
	-- Berth-tagged Bollard and a ShipPivot; the open-sea order fills every berth.
	for _, order in { Balance.World.HarborBerthOrder, Balance.World.OpenSeaBerthOrder } do
		local seen: { [number]: boolean } = {}
		for _, index in order do
			if index % 1 ~= 0 or index < 1 or index > Balance.World.BerthCount or seen[index] then
				warn("ShipRegistry: bad or repeated berth " .. tostring(index) .. " in an order")
			end
			seen[index] = true
			if not findShipPivot(index) then
				warn("ShipRegistry: Berth" .. index .. " has no Berth-tagged Bollard or ShipPivot")
			end
		end
	end
	if #Balance.World.OpenSeaBerthOrder ~= Balance.World.BerthCount then
		warn("ShipRegistry: #Balance.World.OpenSeaBerthOrder differs from Balance.World.BerthCount")
	end
	if #CollectionService:GetTagged(SAFE_ZONE_TAG) == 0 then
		warn("ShipRegistry: no SafeZone-tagged Part; open-sea cannons would fire over the berths")
	end
	if not getTemplate() then
		warn("ShipRegistry: ServerStorage.ShipTemplates.Sloop is missing; no ship can spawn")
	end
end

-- [cycle 14] The mode Main wrote at boot step 4 (MatchmakingRules.modeFor), cached by init; the
-- ReplicatedStorage attribute ServerMode is its replica for clients.
function ShipRegistry.serverMode(): string
	return serverMode()
end

function ShipRegistry.onShipSpawned(listener: SpawnListener)
	table.insert(_spawnListeners, listener)
end

function ShipRegistry.onShipDespawning(listener: DespawnListener)
	table.insert(_despawnListeners, listener)
end

-- [M2] Called with the owner and the new ship after a sink respawn (BoardingService boards them).
function ShipRegistry.onShipRespawned(listener: RespawnListener)
	table.insert(_respawnListeners, listener)
end

-- [M3] The pre-live hook for spawnFor step 7 only (LoadoutService registers it). Each listener runs
-- in pcall on the anchored, unparented clone at the template pivot.
function ShipRegistry.onShipPreparing(listener: PreparingListener)
	table.insert(_preparingListeners, listener)
end

-- Spawn the player's ship at the first free berth in the mode's berth order; a preferred berth
-- held for this player [M2] is taken first. Returns the existing ship when called twice; nil when
-- the harbor is full or the world is missing.
function ShipRegistry.spawnFor(player: Player, preferredBerth: number?): Model?
	if player.Parent == nil then
		return nil
	end
	local existing = _shipByPlayer[player]
	if existing then
		return existing
	end
	local shipsFolder = workspace:FindFirstChild("Ships")
	local template = getTemplate()
	if shipsFolder == nil or template == nil then
		warn(
			"ShipRegistry: Workspace.Ships or the Sloop template is missing; no ship for "
				.. player.Name
		)
		return nil
	end

	-- 1. The first free berth in this mode's order; a preferred berth is taken only when it is in
	-- that order (a sink respawn's berth always is). The OpenSea cap [M5] counts player ships
	-- only, never AI ships. A berth held for someone else (their ship is settling or respawning)
	-- is skipped.
	local mode = serverMode()
	if mode == OPEN_SEA_MODE and countPlayerShips() >= Balance.Server.OpenSeaMaxShips then
		notify(player, "HarborFull")
		return nil
	end
	local order = berthOrder()
	local berthIndex: number? = nil
	local pivotPart: BasePart? = nil
	if preferredBerth ~= nil and table.find(order, preferredBerth) ~= nil then
		local candidate = berthAvailable(preferredBerth, player)
		if candidate then
			berthIndex = preferredBerth
			pivotPart = candidate
		end
	end
	if berthIndex == nil then
		for _, index in order do
			local candidate = berthAvailable(index, player)
			if candidate then
				berthIndex = index
				pivotPart = candidate
				break
			end
		end
	end
	if berthIndex == nil or pivotPart == nil then
		notify(player, "HarborFull")
		return nil
	end
	if _heldBerth[berthIndex] == player then
		_heldBerth[berthIndex] = nil
	end

	-- 2. Clone.
	local ship = template:Clone()
	ship.Name = "Ship_" .. player.UserId
	local hullRoot = findPart(ship, "HullRoot")
	local hullBody = ship:FindFirstChild("HullBody")
	if hullRoot == nil or hullBody == nil then
		warn("ShipRegistry: the Sloop template has no HullRoot Part or HullBody")
		ship:Destroy()
		return nil
	end

	-- 3. Tag and attributes; ClimbPrompt OwnerOnly by ServerMode.
	setSpawnAttributes(ship, player.UserId, berthIndex)
	for _, ladderName in LADDER_NAMES do
		local ladder = ship:FindFirstChild(ladderName)
		local prompt = ladder and ladder:FindFirstChild("ClimbPrompt")
		if prompt and prompt:IsA("ProximityPrompt") then
			prompt:SetAttribute("OwnerOnly", mode == HARBOR_MODE)
		end
	end

	-- 4. Name plate: the Roblox display name only; players never type ship names.
	setNameLabel(ship, player.DisplayName)

	-- 5-6. Collision group, CanTouch, density and Massless.
	applyHullPhysics(ship, hullRoot, hullBody, SHIPS_COLLISION_GROUP)

	-- 7. [M3] The pre-live hook: the player's loadout (the session's, or the defaults before the
	-- load lands) on the still anchored, unparented clone; swapped parts go through adoptPart and
	-- step 8's PivotTo carries them. A listener error warns and keeps the template look: it never
	-- aborts a spawn, so a sink respawn always gets its ship.
	for _, listener in _preparingListeners do
		local ok, err = pcall(listener, ship, player)
		if not ok then
			warn(
				"ShipRegistry: preparing listener failed for " .. ship.Name .. ": " .. tostring(err)
			)
		end
	end

	-- 8-10. Pivot to the berth, stream mode before parenting, then parent and persist for owner.
	ship:PivotTo(pivotPart.CFrame)
	ship.ModelStreamingMode = Enum.ModelStreamingMode.PersistentPerPlayer
	ship.Parent = shipsFolder
	ship:AddPersistentPlayer(player)

	_shipByPlayer[player] = ship
	_ownerByShip[ship] = player
	_berthByShip[ship] = berthIndex
	_shipByBerth[berthIndex] = ship
	_destroyingConnections[ship] = ship.Destroying:Connect(function()
		release(ship)
	end)

	-- 11-12. Unanchor, assert, ownership, then attach and the binds (listener order).
	if not goLive(ship, hullRoot, headingOf(pivotPart.CFrame)) then
		return nil
	end
	return ship
end

-- [M2] Spawn an AI ship on a Content.AiRoutes row: like spawnFor, but with no berth, no owner and
-- no loadout. It is named and keyed Ai_<n> (n = the first free index in 1..Ai.MaxShips; nil when
-- none is free), stripped of every prompt and Interactable tag, painted in the route's livery, put
-- in AiShips, and pivoted to `pivot` or to its first waypoint facing the second.
function ShipRegistry.spawnAi(routeId: string, pivot: CFrame?): Model?
	local route = Content.AiRoutes[routeId]
	if route == nil or #route.Waypoints < 2 then
		warn("ShipRegistry: no AI route " .. tostring(routeId) .. " with two waypoints")
		return nil
	end
	local used: { [number]: boolean } = {}
	for _, index in _aiShips do
		used[index] = true
	end
	local aiIndex: number? = nil
	for index = 1, Balance.Ai.MaxShips do
		if not used[index] then
			aiIndex = index
			break
		end
	end
	if aiIndex == nil then
		return nil
	end
	local shipsFolder = workspace:FindFirstChild("Ships")
	local template = getTemplate()
	if shipsFolder == nil or template == nil then
		warn("ShipRegistry: Workspace.Ships or the Sloop template is missing; no AI ship")
		return nil
	end

	-- 2. Clone.
	local ship = template:Clone()
	ship.Name = AI_NAME_PREFIX .. aiIndex
	local hullRoot = findPart(ship, "HullRoot")
	local hullBody = ship:FindFirstChild("HullBody")
	if hullRoot == nil or hullBody == nil then
		warn("ShipRegistry: the Sloop template has no HullRoot Part or HullBody")
		ship:Destroy()
		return nil
	end

	-- 3. Tags and attributes, then strip it: an AI ship never shows a prompt or a marker.
	setSpawnAttributes(ship, 0, 0)
	CollectionService:AddTag(ship, AI_SHIP_TAG)
	ship:SetAttribute("Route", route.Id)
	ship:SetAttribute("AiState", AI_PATROL_STATE)
	for _, descendant in ship:GetDescendants() do
		if descendant:IsA("ProximityPrompt") then
			descendant:Destroy()
		elseif CollectionService:HasTag(descendant, INTERACTABLE_TAG) then
			CollectionService:RemoveTag(descendant, INTERACTABLE_TAG)
		end
	end

	-- 4. The plank name and the livery.
	setNameLabel(ship, route.DisplayName)
	local sailColor = Color3.fromHex(route.Livery.Sail)
	local stripeColor = Color3.fromHex(route.Livery.Stripe)
	for _, name in AI_SAIL_PARTS do
		local part = findPart(ship, name)
		if part then
			VoxelParts.setColor(part, sailColor)
		end
	end
	for _, name in AI_STRIPE_PARTS do
		local part = findPart(ship, name)
		if part then
			VoxelParts.setColor(part, stripeColor)
		end
	end

	-- 5-6. As spawnFor, in AiShips: no character, player ship or other AI ship is pushed by it.
	applyHullPhysics(ship, hullRoot, hullBody, AI_SHIPS_COLLISION_GROUP)

	-- 8-9. Pivot, then Atomic streaming before parenting (no persistent player).
	local waypoints = route.Waypoints
	local spawnPivot = pivot or CFrame.lookAt(waypoints[1], waypoints[2])
	ship:PivotTo(spawnPivot)
	ship.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	ship.Parent = shipsFolder

	_aiShips[ship] = aiIndex
	_destroyingConnections[ship] = ship.Destroying:Connect(function()
		release(ship)
	end)

	-- 11-12. Unanchor, assert, ownership, then the spawn listeners with the pivot's heading.
	if not goLive(ship, hullRoot, headingOf(spawnPivot)) then
		return nil
	end
	return ship
end

-- [M2] Every deliberate AI destroy: release synchronously (so the index is free for the caller's
-- next spawnAi under Deferred and Immediate signals alike), then destroy.
function ShipRegistry.despawnAi(ship: Model)
	if _aiShips[ship] == nil then
		return
	end
	release(ship)
	ship:Destroy()
end

-- [M2] Attach a BasePart or a Model to a ship: its parts join the ship's collision group, go
-- Massless and CanTouch false (CanCollide / CanQuery off unless opts.collide), and each gets a
-- RootWeld to HullRoot parented to itself, except a Motor6D Part1, which rides its motor. On a live
-- ship it re-asserts server ownership in place (never through ShipController: a require cycle).
function ShipRegistry.adoptPart(ship: Model, inst: Instance, opts: AdoptOptions?)
	local hullRoot = findPart(ship, "HullRoot")
	if hullRoot == nil then
		error("ShipRegistry.adoptPart: " .. ship.Name .. " has no HullRoot Part")
	end
	local collide = opts ~= nil and opts.collide == true
	local group = if ship:GetAttribute("OwnerUserId") == 0
		then AI_SHIPS_COLLISION_GROUP
		else SHIPS_COLLISION_GROUP
	local motorDriven: { [BasePart]: boolean } = {}
	local function noteMotor(candidate: Instance)
		if candidate:IsA("Motor6D") and candidate.Part1 then
			motorDriven[candidate.Part1] = true
		end
	end
	noteMotor(inst)
	for _, descendant in inst:GetDescendants() do
		noteMotor(descendant)
	end
	local parts = VoxelParts.baseParts(inst)
	for _, part in parts do
		part.CollisionGroup = group
		part.Massless = true
		part.CanTouch = false
		if not collide then
			part.CanCollide = false
			part.CanQuery = false
		end
		if not motorDriven[part] and part:FindFirstChild(ROOT_WELD_NAME) == nil then
			local weld = Instance.new("WeldConstraint")
			weld.Name = ROOT_WELD_NAME
			weld.Part0 = hullRoot
			weld.Part1 = part
			weld.Parent = part
		end
	end
	inst.Parent = ship
	for _, part in parts do
		part.Anchored = hullRoot.Anchored
	end
	if not hullRoot.Anchored and hullRoot:IsDescendantOf(workspace) then
		local ok, err = pcall(hullRoot.SetNetworkOwner, hullRoot, nil)
		if not ok then
			warn("ShipRegistry: adoptPart could not re-assert ownership: " .. tostring(err))
		end
	end
end

-- [M2] The end of a player ship's settle (HullService): hold the berth for the owner, release and
-- destroy the ship, and respawn it at that berth after respawnSeconds. A spawn that fails holds the
-- berth again and retries once after Sink.RespawnSeconds; a second failure says the harbor is full
-- and frees the hold, so a berth is never held forever. despawn(player) cancels a pending respawn.
local function scheduleRespawn(
	owner: Player,
	berthIndex: number,
	delaySeconds: number,
	retries: number
)
	_respawnThreads[owner] = task.delay(delaySeconds, function()
		_respawnThreads[owner] = nil
		if _heldBerth[berthIndex] == owner then
			_heldBerth[berthIndex] = nil
		end
		if owner.Parent ~= Players then
			return
		end
		local ship = ShipRegistry.spawnFor(owner, berthIndex)
		if ship then
			for _, listener in _respawnListeners do
				local ok, err = pcall(listener, owner, ship)
				if not ok then
					warn("ShipRegistry: respawn listener failed: " .. tostring(err))
				end
			end
			return
		end
		if retries > 0 then
			warn("ShipRegistry: respawn for " .. owner.Name .. " found no ship; retrying once")
			_heldBerth[berthIndex] = owner
			scheduleRespawn(owner, berthIndex, Balance.Sink.RespawnSeconds, retries - 1)
		else
			warn("ShipRegistry: respawn for " .. owner.Name .. " failed twice; berth freed")
			notify(owner, "HarborFull")
		end
	end)
end

function ShipRegistry.sinkDespawn(ship: Model, respawnSeconds: number)
	local owner = _ownerByShip[ship]
	local berthIndex = _berthByShip[ship]
	if owner == nil or berthIndex == nil then
		release(ship)
		ship:Destroy()
		return
	end
	_heldBerth[berthIndex] = owner
	release(ship)
	ship:Destroy()
	if owner.Parent == Players then
		scheduleRespawn(owner, berthIndex, respawnSeconds, SINK_RESPAWN_RETRIES)
	else
		_heldBerth[berthIndex] = nil
	end
end

-- Destroy the player's ship and free its berth. [M2] First cancel a pending respawn and free a
-- berth held for the player, then return if they have no ship.
function ShipRegistry.despawn(player: Player)
	local thread = _respawnThreads[player]
	if thread then
		_respawnThreads[player] = nil
		local ok, err = pcall(task.cancel, thread)
		if not ok then
			warn(
				"ShipRegistry: could not cancel the respawn for "
					.. player.Name
					.. ": "
					.. tostring(err)
			)
		end
	end
	for berthIndex, holder in _heldBerth do
		if holder == player then
			_heldBerth[berthIndex] = nil
		end
	end
	local ship = _shipByPlayer[player]
	if not ship then
		return
	end
	release(ship)
	ship:Destroy()
end

function ShipRegistry.getShip(player: Player): Model?
	return _shipByPlayer[player]
end

-- A player ship or [M2] an AI ship, by its ShipId attribute.
function ShipRegistry.getShipById(shipId: string): Model?
	for ship in _ownerByShip do
		if ship:GetAttribute("ShipId") == shipId then
			return ship
		end
	end
	for ship in _aiShips do
		if ship:GetAttribute("ShipId") == shipId then
			return ship
		end
	end
	return nil
end

-- [M2] Every live AI ship, in index order.
function ShipRegistry.getAiShips(): { Model }
	local ships: { Model } = {}
	for ship in _aiShips do
		table.insert(ships, ship)
	end
	table.sort(ships, function(a: Model, b: Model): boolean
		return (_aiShips[a] or 0) < (_aiShips[b] or 0)
	end)
	return ships
end

-- The owning player, or nil (AI ships and ships already released).
function ShipRegistry.getOwner(ship: Model): Player?
	return _ownerByShip[ship]
end

function ShipRegistry.getShipFromPart(part: Instance?): Model?
	return VoxelParts.shipOf(part)
end

-- Berth<index>.ShipPivot.CFrame, or nil when the world lacks that berth.
function ShipRegistry.berthPivot(index: number): CFrame?
	local pivot = findShipPivot(index)
	return if pivot then pivot.CFrame else nil
end

-- [cycle 14, M5a] True when the point lies inside any SafeZone-tagged Part (ShipMath.inBox). The
-- server holds every tagged Part (it streams nothing); no client calls this.
function ShipRegistry.inSafeZone(point: Vector3): boolean
	for _, zone in CollectionService:GetTagged(SAFE_ZONE_TAG) do
		if zone:IsA("BasePart") and ShipMath.inBox(zone, point) then
			return true
		end
	end
	return false
end

-- [cycle 17, M5c1] The inverse of adoptPart, built with its first callers (CargoService's grab and
-- let-go): every BasePart of inst loses its RootWeld and goes back to the Default group; Motor6Ds (a
-- chest's LidMotor) stay; inst moves to Workspace.Loot. It never anchors: the caller welds or
-- anchors in the same frame. False, with nothing changed, without Workspace.Loot or when inst is
-- not part of ship.
function ShipRegistry.releasePart(ship: Model, inst: Instance): boolean
	local loot = workspace:FindFirstChild(LOOT_FOLDER_NAME)
	if loot == nil or not inst:IsDescendantOf(ship) then
		return false
	end
	for _, part in VoxelParts.baseParts(inst) do
		local weld = part:FindFirstChild(ROOT_WELD_NAME)
		if weld then
			weld:Destroy()
		end
		part.CollisionGroup = DEFAULT_COLLISION_GROUP
	end
	inst.Parent = loot
	return true
end

-- [cycle 17, M5c1] inSafeZone with every SafeZone grown by margin on X and Z (a negative margin
-- shrinks it); Y keeps the box. StealService only: the grab, the PvP hit rule, the BankZone check.
function ShipRegistry.inSafeZoneGrown(point: Vector3, margin: number): boolean
	for _, zone in CollectionService:GetTagged(SAFE_ZONE_TAG) do
		if zone:IsA("BasePart") then
			local localPoint = zone.CFrame:PointToObjectSpace(point)
			local half = zone.Size * 0.5
			if
				math.abs(localPoint.X) <= half.X + margin
				and math.abs(localPoint.Y) <= half.Y
				and math.abs(localPoint.Z) <= half.Z + margin
			then
				return true
			end
		end
	end
	return false
end

-- [cycle 17, M5c1] Studio only (StealService's DevHooks SpawnRival), OpenSea only: a synthetic rival,
-- a Sloop whose OwnerUserId is a negative key no Player has. Every service binds it as an ownerless
-- player ship (no helm, cannon, stow or bank for anyone; ladders open, as on every open-sea ship).
-- No berth, no loadout, no persistent player; _rivalShips keeps release() complete for it.
function ShipRegistry.devSpawnRival(ownerKey: number, pivot: CFrame): Model?
	if not RunService:IsStudio() then
		error("ShipRegistry.devSpawnRival is Studio only")
	end
	if
		serverMode() ~= OPEN_SEA_MODE
		or ownerKey % 1 ~= 0
		or ownerKey >= Balance.Dev.RivalKeyBase
		or Players:GetPlayerByUserId(ownerKey) ~= nil
	then
		return nil
	end
	for _, key in _rivalShips do
		if key == ownerKey then
			return nil
		end
	end
	local shipsFolder = workspace:FindFirstChild("Ships")
	local template = getTemplate()
	if shipsFolder == nil or template == nil then
		return nil
	end
	local ship = template:Clone()
	ship.Name = RIVAL_NAME_PREFIX .. tostring(Balance.Dev.RivalKeyBase - ownerKey)
	local hullRoot = findPart(ship, "HullRoot")
	local hullBody = ship:FindFirstChild("HullBody")
	if hullRoot == nil or hullBody == nil then
		ship:Destroy()
		return nil
	end
	setSpawnAttributes(ship, ownerKey, 0)
	for _, ladderName in LADDER_NAMES do
		local ladder = ship:FindFirstChild(ladderName)
		local prompt = ladder and ladder:FindFirstChild("ClimbPrompt")
		if prompt and prompt:IsA("ProximityPrompt") then
			prompt:SetAttribute("OwnerOnly", false)
		end
	end
	setNameLabel(ship, RIVAL_PLATE_TEXT)
	applyHullPhysics(ship, hullRoot, hullBody, SHIPS_COLLISION_GROUP)
	ship:PivotTo(pivot)
	ship.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	ship.Parent = shipsFolder
	_rivalShips[ship] = ownerKey
	_destroyingConnections[ship] = ship.Destroying:Connect(function()
		release(ship)
	end)
	if not goLive(ship, hullRoot, headingOf(pivot)) then
		return nil
	end
	return ship
end

-- [cycle 17] Studio only: release (the despawn listeners run) and destroy a rival.
function ShipRegistry.devDespawnRival(ship: Model)
	if not RunService:IsStudio() then
		error("ShipRegistry.devDespawnRival is Studio only")
	end
	if _rivalShips[ship] == nil then
		return
	end
	release(ship)
	ship:Destroy()
end

-- [cycle 19, M5d1] Studio only (CrewService: a synthetic captain's crew ship, and the DevHooks key checks): the
-- live rival with this owner key, or nil. getShipById stays byte-identical.
function ShipRegistry.devRivalShip(ownerKey: number): Model?
	if not RunService:IsStudio() then
		error("ShipRegistry.devRivalShip is Studio only")
	end
	for ship, key in _rivalShips do
		if key == ownerKey then
			return ship
		end
	end
	return nil
end

-- [cycle 14] Studio only (DevHooks Mode): the mode's berth order and the live counts.
function ShipRegistry.devState(): string
	if not RunService:IsStudio() then
		error("ShipRegistry.devState is Studio only")
	end
	local order: { string } = {}
	for _, index in berthOrder() do
		table.insert(order, tostring(index))
	end
	return string.format(
		"order=%s berths=%d safeZones=%d aiShips=%d playerShips=%d",
		table.concat(order, ","),
		#CollectionService:GetTagged(BERTH_TAG),
		#CollectionService:GetTagged(SAFE_ZONE_TAG),
		#ShipRegistry.getAiShips(),
		countPlayerShips()
	)
end

return table.freeze(ShipRegistry)
