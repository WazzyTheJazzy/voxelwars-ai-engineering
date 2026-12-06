--!strict
-- CargoService [M4]: every cargo item and its one holder, in server memory only. An item is held
-- by exactly one of: a spawn point ("spawn"), a carrier ("carried"), a ship's rack ("rack"),
-- floating loot ("floating"), a despawned ship's data ("held"), or the bank's lid pop ("banked").
-- holder is the only authority; a model's parent or prompt state never is. Unbanked cargo never
-- reaches a profile, and CargoService never calls PlayerData.update: banking (BankService) is the
-- only write.
-- Only writer of the player attribute Carrying, the ship attributes CargoCount and CargoValue, the
-- chest-Base attributes TypeId, Value, Holder and Uid, and the Chest tag.
-- The Harbor rule (all of M4): a rack chest has no PickupPrompt; floating loot is pickable only by
-- its carrier; a leave destroys all of the player's cargo; a sink or respawn keeps the rack
-- (onShipDespawning holds the data, onShipPreparing restores it); a stow is refused far from the
-- first pickup point (anti-teleport); a death always ends the carry.
-- Requires ShipRegistry, BoardingService, RateLimiter and VoxelParts; ShipRegistry reaches it only
-- through its listeners, and only BankService, TreasureSpawner and Main require it.
-- BankService's helpers: the gift stow (stowGift) and [cycle 12] the chart stow (stowChart).
-- [cycle 17, M5c1] The steal layer's cargo half: stolen fields on an item (server memory only, never
-- an attribute), the personal flag (gift and chart chests), canGrab and grabFromRack (a chest grabbed
-- back by its own victim is his again), the one let-go placement releaseStolen (death, drop off your
-- own deck, a hit on the carrier's own ship, clear), CargoValue at the thief's payout, and the
-- Studio-only synthetic carry (_synthCarried) for DevHooks rivals. Harbor never sets a stolen field,
-- so every M4 path behaves exactly as before. Requires StealRules (pure).
-- [cycle 17 fix round 1, review c17 #1-#3] A stolen chest keeps its first victim through every later grab
-- (stampStolen), so its let-go, its salvage and its reclaim follow that victim and a robbed robber never
-- gets it back clean. A real carrier's let-go runs under the r4 pcall (letGoCarried, letGoUnanswerable, the
-- death watch); a let-go of a chest no real carrier holds (clear, a despawn, a failed restore) runs under
-- letGoInClear. Studio only: devSynthStow racks a synthetic carry on its rival (DevHooks RaidMe "stow").
-- [cycle 18, M5c2] grabbedAt (os.clock) lives only on stolen items: set by stampStolen at every grab, cleared
-- with the stolen fields. withinStowRange adds the stolen stow's travel-time floor (StealRules.stowTravelOk),
-- reached only when grabbedAt is set. stolenCarriedFrom and splashLetGo serve StealService's splash and
-- chase; an OpenSea sink lets a stolen rack chest go home as held data instead of holding it. Studio only:
-- devSynthItem, devSynthHold (the RivalCarrier).
-- [cycle 19, M5d1] The own-deck tests (stowSlot, placeOnDeath, onDrop) ask CrewService.canCommand Stow: the owner,
-- or on an open-sea server a member of the crew the ship carries. Every steal path is unchanged until M5d2.

local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local VoxelParts = require(ReplicatedStorage.Shared.VoxelParts)
local BoardingService = require(script.Parent.BoardingService)
local CrewService = require(script.Parent.CrewService) -- [cycle 19]
local RateLimiter = require(script.Parent.RateLimiter)
local ShipRegistry = require(script.Parent.ShipRegistry)
local StealRules = require(script.Parent.StealRules) -- [cycle 17]

local CHEST_TAG = "Chest"
local LOOT_FOLDER_NAME = "Loot" -- Workspace.Loot, created by Main
local LOOT_MODELS_NAME = "LootModels" -- ServerStorage.LootModels
local BASE_NAME = "Base"
local HULL_ROOT_NAME = "HullRoot"
local HOLD_HATCH_NAME = "HoldHatch"
local RACK_BASE_NAME = "RackBase"
local SLOT_PREFIX = "Slot"
local STOW_PROMPT_NAME = "StowPrompt"
local PICKUP_PROMPT_NAME = "PickupPrompt"
local CARRY_WELD_NAME = "CarryWeld"
local GLOW_NAME = "ChestGlow"
local BEACON_NAME = "LootBeacon"
local BEACON_GLYPH_NAME = "BeaconGlyph"
local BEACON_GLYPH = "🧰"
local PICKUP_ACTION_TEXT = "🧰 Pick up"
local VALUE_SEPARATOR = " · "
local VALUE_SUFFIX = " 🟡"
local STREAK_TYPE_ID = "Streak"
local CARRYING_ATTRIBUTE = "Carrying"
local PICKUP_KEY = "PickupPrompt"
local STOW_KEY = "StowPrompt"
local DROP_KEY = "Cargo_Drop"
local HOLDER_SPAWN = "spawn"
local HOLDER_CARRIED = "carried"
local HOLDER_RACK = "rack"
local HOLDER_FLOATING = "floating"
local HOLDER_HELD = "held"
local HOLDER_BANKED = "banked"
local HORIZONTAL = Vector3.new(1, 0, 1)
local FULL_PERCENT = 100 -- [cycle 17] the payout percent of a chest stolen from a peer
-- [cycle 18, M5c2] The fastest a body travels: the top sail speed plus a carrier's walk on that deck
-- (22 + 16 x 0.8 = 34.8 studs/s). The stolen stow's floor divides distance by it (StealRules.stowTravelOk).
local MAX_TRAVEL_SPEED = math.max(table.unpack(Balance.Ship.SailSpeeds))
	+ StarterPlayer.CharacterWalkSpeed * Balance.Cargo.CarrySpeedFactor

export type CargoItem = {
	uid: number,
	typeId: string,
	value: number,
	originUserId: number,
	holder: string,
	model: Model?,
	slot: number?,
	pointIndex: number?,
	pickupPos: Vector3?, -- set at the first pickup from a spawn point; [cycle 17] reset at a grab (the victim hull) and at a stolen chest's float (the float point)
	floatUntil: number?,
	-- [cycle 17, M5c1] Server memory only. Set by stampStolen at a grab, cleared by releaseStolen.
	-- [fix round 1] stolenFromUserId and stolenFromShipId name the chest's first victim (the rack owner at the
	-- grab that first made it stolen); a later grab keeps them. Only that victim's reclaim, a let-go or a
	-- bank ends them.
	stolenFromUserId: number?, -- the first victim's key (a UserId, or a Studio rival key)
	stolenFromShipId: string?, -- the first victim's ship at that grab
	payoutPercent: number?, -- StealRules.payoutPercent, re-stamped at every grab (this thief, this rack owner)
	grabbedAt: number?, -- [cycle 18] os.clock() at the last grab; non-nil exactly while stolenFromUserId is (stampStolen sets it)
	personal: boolean?, -- gift and chart chests: never stealable
}

-- A carrier's Died and CharacterRemoving connections, and the humanoid that carries.
type Watch = {
	humanoid: Humanoid,
	connections: { RBXScriptConnection },
}

-- [cycle 18, M5c2] One real carry of a stolen chest (stolenCarriedFrom).
export type StolenCarry = { carrier: Player, uid: number, grabbedAt: number }

local function remoteEvent(name: string): RemoteEvent
	local folder = ReplicatedStorage:FindFirstChild("Remotes")
	local remote = folder and folder:FindFirstChild(name)
	if remote and remote:IsA("RemoteEvent") then
		return remote
	end
	error("CargoService: ReplicatedStorage.Remotes." .. name .. " is missing")
end

local Remotes = {
	Cargo_Drop = remoteEvent("Cargo_Drop"),
	Ui_Notify = remoteEvent("Ui_Notify"),
}

local CargoService = {}

local _items: { [number]: CargoItem } = {}
local _carried: { [Player]: CargoItem } = {}
local _shipCargo: { [Model]: { CargoItem } } = {}
local _held: { [Player]: { CargoItem } } = {} -- data only, between a despawn and the next spawnFor
local _floating: { CargoItem } = {} -- oldest first
local _watch: { [Player]: Watch } = {}
local _stowConnections: { [Model]: RBXScriptConnection } = {}
local _spawnTakenListeners: { (pointIndex: number) -> () } = {}
local _synthCarried: { [number]: CargoItem } = {} -- [cycle 17] Studio only: a rival key's carried chest
local _synthShip: { [number]: Model } = {} -- [cycle 17] Studio only: that key's rival ship
local _nextUid = 0
local _accumulator = 0
local _initialized = false

-- Forward declaration: a floating chest's new PickupPrompt calls it.
local onPickup: (player: Player, item: CargoItem, prompt: ProximityPrompt) -> ()

local function findPart(parent: Instance, name: string): BasePart?
	local child = parent:FindFirstChild(name)
	if child and child:IsA("BasePart") then
		return child
	end
	return nil
end

local function findPrompt(parent: Instance, name: string): ProximityPrompt?
	local child = parent:FindFirstChild(name)
	if child and child:IsA("ProximityPrompt") then
		return child
	end
	return nil
end

local function notify(player: Player, messageId: string, arg: number?)
	local messageIndex = Content.MessageIndex[messageId]
	if messageIndex and player.Parent == Players then
		Remotes.Ui_Notify:FireClient(player, messageIndex, arg)
	end
end

local function isSinking(ship: Model): boolean
	return ship:GetAttribute("Sinking") == true
end

local function lootFolder(): Instance?
	return workspace:FindFirstChild(LOOT_FOLDER_NAME)
end

local function baseOf(item: CargoItem): BasePart?
	local model = item.model
	return if model then findPart(model, BASE_NAME) else nil
end

local function destroyChild(parent: Instance?, name: string)
	local child = if parent then parent:FindFirstChild(name) else nil
	if child then
		child:Destroy()
	end
end

-- The Holder attribute follows item.holder, the only authority.
local function setHolder(item: CargoItem, holder: string)
	item.holder = holder
	local base = baseOf(item)
	if base then
		base:SetAttribute("Holder", holder)
	end
end

-- The chest beacon shows only for the holders "spawn" and "floating".
local function setBeacon(item: CargoItem, enabled: boolean)
	local base = baseOf(item)
	local beacon = if base then base:FindFirstChild(BEACON_NAME) else nil
	if beacon and beacon:IsA("BillboardGui") then
		beacon.Enabled = enabled
	end
end

-- Drop an item for good: its model goes and it leaves _items.
local function forget(item: CargoItem)
	local model = item.model
	item.model = nil
	if model then
		model:Destroy()
	end
	if _items[item.uid] == item then
		_items[item.uid] = nil
	end
end

local function removeFromList(list: { CargoItem }, item: CargoItem)
	local index = table.find(list, item)
	if index then
		table.remove(list, index)
	end
end

-- CargoCount = the rack's item count, CargoValue = the sum of their values.
local function publishCargo(ship: Model)
	local count, value = 0, 0
	for _, item in _shipCargo[ship] or {} do
		count += 1
		-- [cycle 17] a stolen chest counts at the thief's bank payout (the HUD agrees with the bank)
		value += if item.stolenFromUserId ~= nil
			then StealRules.thiefPayout(
				item.value,
				item.payoutPercent or FULL_PERCENT,
				Balance.Steal.SalvagePercent
			)
			else item.value
	end
	ship:SetAttribute("CargoCount", count)
	ship:SetAttribute("CargoValue", value)
end

local function carrierOf(item: CargoItem): Player?
	for player, carried in _carried do
		if carried == item then
			return player
		end
	end
	return nil
end

local function unwatch(player: Player)
	local watch = _watch[player]
	if watch then
		_watch[player] = nil
		for _, connection in watch.connections do
			connection:Disconnect()
		end
	end
end

-- The carry ends: _carried and Carrying clear, the watch goes, and (when asked) the same humanoid
-- walks at StarterPlayer.CharacterWalkSpeed again while it is alive. Never a multiple.
local function endCarry(player: Player, restoreSpeed: boolean)
	local watch = _watch[player]
	_carried[player] = nil
	if player.Parent == Players then
		player:SetAttribute(CARRYING_ATTRIBUTE, false)
	end
	if restoreSpeed and watch and watch.humanoid.Health > 0 and watch.humanoid.Parent ~= nil then
		watch.humanoid.WalkSpeed = StarterPlayer.CharacterWalkSpeed
	end
	unwatch(player)
end

-- A new item, registered in _items only once its model exists.
local function newItem(
	typeId: string,
	value: number,
	originUserId: number,
	holder: string
): CargoItem
	_nextUid += 1
	return {
		uid = _nextUid,
		typeId = typeId,
		value = value,
		originUserId = originUserId,
		holder = holder,
		model = nil,
		slot = nil,
		pointIndex = nil,
		pickupPos = nil,
		floatUntil = nil,
		stolenFromUserId = nil,
		stolenFromShipId = nil,
		payoutPercent = nil,
		grabbedAt = nil,
		personal = nil,
	}
end

-- A fresh chest for the item's TreasureTypes row: the LootModels clone (Atomic, PrimaryPart Base)
-- plus one glow for every tier, the chest beacon (off until a spawn or floating holder turns it
-- on), the Chest tag and the four Base attributes. nil, with a warning, when anything is missing.
local function cloneChest(item: CargoItem): Model?
	local row = Content.TreasureTypes[item.typeId]
	local folder = ServerStorage:FindFirstChild(LOOT_MODELS_NAME)
	local source = if row and folder then folder:FindFirstChild(row.Model) else nil
	if source == nil or not source:IsA("Model") then
		warn("CargoService: no LootModels chest for the TreasureTypes row " .. item.typeId)
		return nil
	end
	local chest = source:Clone()
	local base = findPart(chest, BASE_NAME)
	if base == nil or chest.PrimaryPart ~= base then
		warn("CargoService: LootModels." .. source.Name .. " has no Base PrimaryPart")
		chest:Destroy()
		return nil
	end
	local cargo = Balance.Cargo
	local glow = Instance.new("PointLight")
	glow.Name = GLOW_NAME
	glow.Color = Color3.fromHex(cargo.GlowColorHex)
	glow.Range = cargo.GlowRange
	glow.Brightness = cargo.GlowBrightness
	glow.Shadows = false
	glow.Parent = base
	local beacon = Instance.new("BillboardGui")
	beacon.Name = BEACON_NAME
	beacon.Size = UDim2.fromOffset(cargo.BeaconSizePx, cargo.BeaconSizePx)
	beacon.StudsOffset = Vector3.new(0, cargo.BeaconLiftStuds, 0)
	beacon.AlwaysOnTop = true
	beacon.LightInfluence = 0
	beacon.MaxDistance = cargo.BeaconMaxStuds
	beacon.Enabled = false
	local glyph = Instance.new("TextLabel")
	glyph.Name = BEACON_GLYPH_NAME
	glyph.Size = UDim2.fromScale(1, 1)
	glyph.BackgroundTransparency = 1
	glyph.TextScaled = true
	glyph.Text = BEACON_GLYPH
	glyph.Parent = beacon
	beacon.Parent = base
	CollectionService:AddTag(base, CHEST_TAG)
	base:SetAttribute("TypeId", item.typeId)
	base:SetAttribute("Value", item.value)
	base:SetAttribute("Holder", item.holder)
	base:SetAttribute("Uid", item.uid)
	return chest
end

-- The chest's PickupPrompt: its value shows before pickup. Never OwnerOnly; floating loot carries
-- ForUserId, and the server refuses anyone else too.
local function makePickupPrompt(item: CargoItem)
	local base = baseOf(item)
	local row = Content.TreasureTypes[item.typeId]
	if base == nil or row == nil then
		return
	end
	destroyChild(base, PICKUP_PROMPT_NAME)
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = PICKUP_PROMPT_NAME
	prompt.ActionText = PICKUP_ACTION_TEXT
	prompt.ObjectText = row.DisplayName .. VALUE_SEPARATOR .. item.value .. VALUE_SUFFIX
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.HoldDuration = Balance.Cargo.PickupHoldSeconds
	prompt.MaxActivationDistance = Balance.Cargo.PickupPromptMaxDistance
	prompt.RequiresLineOfSight = false
	prompt:SetAttribute("WhenEmptyHanded", true)
	if item.holder == HOLDER_FLOATING then
		prompt:SetAttribute("ForUserId", item.originUserId)
	end
	prompt.Triggered:Connect(function(player: Player)
		onPickup(player, item, prompt)
	end)
	prompt.Parent = base
end

local function slotTaken(ship: Model, slot: number): boolean
	for _, item in _shipCargo[ship] or {} do
		if item.slot == slot then
			return true
		end
	end
	return false
end

-- The lowest free rack slot, 1..Cargo.MaxSlots, or nil when the rack is full.
function CargoService.freeSlot(ship: Model): number?
	for slot = 1, Balance.Cargo.MaxSlots do
		if not slotTaken(ship, slot) then
			return slot
		end
	end
	return nil
end

-- Anti-teleport: the ship's HullRoot is within Cargo.MaxStowFromPickupStuds (flat) of where the
-- chest was first picked up. Ships move only on the server. A nil pickupPos (a gift or a dev chest)
-- is refused.
-- [cycle 18, M5c2] A stolen chest (grabbedAt set, only by stampStolen) also waits out its travel-time floor.
-- Harbor never sets grabbedAt, so a Harbor stow never reaches the test.
local function withinStowRange(ship: Model, item: CargoItem): boolean
	local pickupPos = item.pickupPos
	local hullRoot = findPart(ship, HULL_ROOT_NAME)
	if pickupPos == nil or hullRoot == nil then
		return false
	end
	local grabbedAt = item.grabbedAt
	if
		grabbedAt ~= nil
		and not StealRules.stowTravelOk(
			((hullRoot.Position - pickupPos) * HORIZONTAL).Magnitude,
			os.clock() - grabbedAt,
			Balance.Steal.StowTravelSlackStuds,
			MAX_TRAVEL_SPEED
		)
	then
		return false
	end
	return ((hullRoot.Position - pickupPos) * HORIZONTAL).Magnitude
		<= Balance.Cargo.MaxStowFromPickupStuds
end

-- Put a chest on a rack slot, in one frame: the carry weld goes, the chest pivots to the slot (the
-- slots face aft, so the lock faces the hatch) and is adopted (Base RootWelded, Lid on its motor),
-- the holder becomes "rack" with the beacon off and no PickupPrompt, a carry of this item ends, and
-- the ship's cargo attributes publish. A gift or a restore never touches a carry in progress.
-- False, with nothing changed, when the ship, the rack slot or the chest is missing.
local function stowInto(ship: Model, item: CargoItem, slot: number): boolean
	local model = item.model
	local base = baseOf(item)
	local rack = findPart(ship, RACK_BASE_NAME)
	local attachment = if rack then rack:FindFirstChild(SLOT_PREFIX .. slot) else nil
	if
		model == nil
		or base == nil
		or findPart(ship, HULL_ROOT_NAME) == nil
		or attachment == nil
		or not attachment:IsA("Attachment")
	then
		return false
	end
	destroyChild(base, CARRY_WELD_NAME)
	destroyChild(base, PICKUP_PROMPT_NAME)
	model:PivotTo(attachment.WorldCFrame)
	ShipRegistry.adoptPart(ship, model)
	setHolder(item, HOLDER_RACK)
	item.slot = slot
	item.floatUntil = nil
	setBeacon(item, false)
	local list = _shipCargo[ship]
	if list == nil then
		list = {}
		_shipCargo[ship] = list
	end
	if table.find(list, item) == nil then
		table.insert(list, item)
	end
	local carrier = carrierOf(item)
	if carrier then
		endCarry(carrier, true)
	end
	publishCargo(ship)
	return true
end

-- Turn a placed chest into floating loot: the carry weld goes, the chest is anchored at cf in
-- Workspace.Loot with a ForUserId PickupPrompt and its beacon, and it lives
-- Cargo.FloatingLootLifetimeSeconds. pickupPos never moves. Past Cargo.FloatingLootMax the oldest
-- goes. A carry of this item ends. It never bobs (a later client vfx job).
local function floatItem(item: CargoItem, cf: CFrame)
	local model = item.model
	local base = baseOf(item)
	local loot = lootFolder()
	if model == nil or base == nil or loot == nil then
		local lostCarrier = carrierOf(item)
		forget(item)
		if lostCarrier then
			endCarry(lostCarrier, true)
		end
		return
	end
	destroyChild(base, CARRY_WELD_NAME)
	model:PivotTo(cf)
	base.Anchored = true
	model.Parent = loot
	setHolder(item, HOLDER_FLOATING)
	item.slot = nil
	item.floatUntil = os.clock() + Balance.Cargo.FloatingLootLifetimeSeconds
	makePickupPrompt(item)
	setBeacon(item, true)
	table.insert(_floating, item)
	while #_floating > Balance.Cargo.FloatingLootMax do
		local oldest = table.remove(_floating, 1)
		if oldest then
			forget(oldest)
		end
	end
	local carrier = carrierOf(item)
	if carrier then
		endCarry(carrier, true)
	end
end

-- A flat rotation with the yaw of cf.
local function yawOf(cf: CFrame): CFrame
	local _, yaw, _ = cf:ToOrientation()
	return CFrame.fromOrientation(0, yaw, 0)
end

-- The drop ray: straight down Cargo.DropRayStuds from a root, past Workspace.Loot and every
-- character (and the dropping character, even mid-removal), ignoring water.
local function dropRay(origin: Vector3, character: Instance?): RaycastResult?
	local exclude: { Instance } = {}
	local loot = lootFolder()
	if loot then
		table.insert(exclude, loot)
	end
	if character then
		table.insert(exclude, character)
	end
	for _, other in Players:GetPlayers() do
		if other.Character and other.Character ~= character then
			table.insert(exclude, other.Character)
		end
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = exclude
	params.IgnoreWater = true
	return workspace:Raycast(origin, Vector3.new(0, -Balance.Cargo.DropRayStuds, 0), params)
end

-- [cycle 17, M5c1] The grab's stamp. [fix round 1, review c17 #1] A chest that is not yet stolen gets its
-- first victim, the rack owner: stolenFromUserId, stolenFromShipId and originUserId (SET, never kept from an
-- earlier owner). A chest that is already stolen keeps all three through every later grab (robbing a
-- robber), so its let-go goes home to that first victim, its bank pays that victim the salvage, and only
-- that victim's grab is a reclaim (grabFromRack). Every grab re-stamps the payout percent (this thief
-- against this rack owner) and resets the stow anchor to the robbed ship's HullRoot (flat).
local function stampStolen(item: CargoItem, victimShip: Model, payoutPercent: number)
	local hullRoot = findPart(victimShip, HULL_ROOT_NAME)
	if item.stolenFromUserId == nil then
		local key = victimShip:GetAttribute("OwnerUserId")
		local shipId = victimShip:GetAttribute("ShipId")
		local victimKey = if typeof(key) == "number" then key else 0
		item.stolenFromUserId = victimKey
		item.stolenFromShipId = if typeof(shipId) == "string" then shipId else nil
		item.originUserId = victimKey
	end
	item.payoutPercent = payoutPercent
	item.pickupPos = if hullRoot then hullRoot.Position * HORIZONTAL else nil
	item.grabbedAt = os.clock() -- [cycle 18] every grab, a re-grab too (the travel floor, the splash immunity)
end

-- [cycle 17] Where a let-go chest floats: outboard of the ship under it (the root's side, at sea level),
-- on the ground, or at sea level where it was.
local function letGoTarget(position: Vector3): CFrame
	local result = dropRay(position, nil)
	local ship = if result then VoxelParts.shipOf(result.Instance) else nil
	local hullRoot = if ship then findPart(ship, HULL_ROOT_NAME) else nil
	if hullRoot then
		local localPosition = hullRoot.CFrame:PointToObjectSpace(position)
		local side = if localPosition.X >= 0 then 1 else -1
		local outboard = hullRoot.CFrame
			* CFrame.new(side * Balance.Cargo.OutboardStuds, 0, localPosition.Z)
		return CFrame.new(outboard.X, Balance.World.SeaLevelY, outboard.Z) * yawOf(hullRoot.CFrame)
	elseif result then
		return CFrame.new(result.Position)
	end
	return CFrame.new(position.X, Balance.World.SeaLevelY, position.Z)
end

-- [cycle 17, M5c1] The let-go rule (Steal rules), the only placement of a stolen chest, from every path
-- that ends a stolen carry or empties a thief's hold. One frame, no yield: the chest leaves its holder
-- (a carrier's hands, a synthetic carry, a rack, or held data); the stolen fields clear and originUserId
-- becomes the victim's; it goes back on the victim's rack when the victim is in this server with a ship
-- that is not Sinking and has a free slot (ChestBack), else it floats for the victim (ChestFloating)
-- with its stow anchor at the float point. A real carrier hears ChestSlipped. Never the carrier's own
-- deck, never a profile write. "back", "floated", "lost" (no model or no place) or "none" (not stolen).
local function releaseStolen(item: CargoItem): string
	local victimKey = item.stolenFromUserId
	if victimKey == nil then
		return "none"
	end
	local carrier = carrierOf(item)
	for key, synth in _synthCarried do
		if synth == item then
			_synthCarried[key] = nil
			_synthShip[key] = nil
		end
	end
	local model = item.model
	if item.holder == HOLDER_RACK and model ~= nil then
		local rackShip = VoxelParts.shipOf(model)
		if rackShip ~= nil then
			removeFromList(_shipCargo[rackShip] or {}, item)
			ShipRegistry.releasePart(rackShip, model)
			publishCargo(rackShip)
		end
	end
	local base = baseOf(item)
	local letGoAt: CFrame? = if base ~= nil and base:IsDescendantOf(workspace)
		then letGoTarget(base.Position)
		else nil
	item.stolenFromUserId = nil
	item.stolenFromShipId = nil
	item.payoutPercent = nil
	item.grabbedAt = nil -- [cycle 18]
	item.originUserId = victimKey
	if item.model == nil then
		item.model = cloneChest(item) -- a held chest had data only
	end
	local victim = Players:GetPlayerByUserId(victimKey) -- nil for a Studio rival key
	local victimShip = if victim then ShipRegistry.getShip(victim) else nil
	if item.model ~= nil and victimShip ~= nil and not isSinking(victimShip) then
		local slot = CargoService.freeSlot(victimShip)
		if slot ~= nil and stowInto(victimShip, item, slot) then
			if victim then
				notify(victim, "ChestBack")
			end
			if carrier then
				notify(carrier, "ChestSlipped")
			end
			return "back"
		end
	end
	if letGoAt == nil and victimShip ~= nil then
		local hullRoot = findPart(victimShip, HULL_ROOT_NAME)
		if hullRoot then
			local outboard = hullRoot.CFrame * CFrame.new(Balance.Cargo.OutboardStuds, 0, 0)
			letGoAt = CFrame.new(outboard.X, Balance.World.SeaLevelY, outboard.Z)
				* yawOf(hullRoot.CFrame)
		end
	end
	if item.model == nil or letGoAt == nil then
		forget(item)
		if carrier and _carried[carrier] == item then
			endCarry(carrier, true)
		end
		return "lost"
	end
	-- The victim's stow anchor is where the server floats it: ships move only on the server, so the
	-- anti-teleport rule holds, and a victim who sailed on can still stow it.
	item.pickupPos = letGoAt.Position * HORIZONTAL
	floatItem(item, letGoAt)
	if victim then
		notify(victim, "ChestFloating")
	end
	if carrier then
		notify(carrier, "ChestSlipped")
	end
	return "floated"
end

-- [cycle 17 r2] The let-go of a stolen chest that no real carrier holds: clear's carried, racked and held
-- chests and, [fix round 1, review c17 #3] a despawn's (a Studio rival's synthetic carry or rack; an
-- owner-gone rack) and a failed restore's. An error never stops the caller's loop (Main's safeCall would
-- only warn, and the other chests would leak). A chest whose stolen fields were not yet cleared is
-- forgotten (a loss, never a chest kept as anyone's own); the caller then drops its lists as usual.
local function letGoInClear(item: CargoItem, where: string?)
	local ok, err = pcall(releaseStolen, item)
	if not ok then
		warn("CargoService: a let-go failed in " .. (where or "clear") .. ": " .. tostring(err))
		if item.stolenFromUserId ~= nil then
			forget(item)
		end
	end
end

-- [fix round 1, review c17 #2] A real carrier's stolen let-go with the r4 rule (onCarrierDown's and
-- letGoUnanswerable's): a releaseStolen that throws while the chest is still carried forgets it and ends
-- the carry, so it is never kept, stowed or banked as the carrier's own. True when the let-go ran.
local function letGoCarried(player: Player, item: CargoItem): boolean
	local ok, err = pcall(releaseStolen, item)
	if ok then
		return true
	end
	warn("CargoService: a stolen let-go failed for " .. player.Name .. ": " .. tostring(err))
	if _carried[player] == item then
		forget(item)
		endCarry(player, true)
	end
	return false
end

-- Stow checks 3-9 for a carrier whose character guard already passed: [cycle 19] canCommand Stow (the owner, or
-- his crew on an open-sea server), not Sinking, still carrying this item, aboard, the hatch reach when one is given (Drop's
-- auto-stow has none), a free slot (else RackFull), and the anti-teleport distance. The slot, or
-- nil.
local function stowSlot(
	player: Player,
	ship: Model,
	item: CargoItem,
	inHatchReach: (() -> boolean)?
): number?
	if not CrewService.canCommand(player, ship, CrewService.Verb.Stow) or isSinking(ship) then
		return nil
	end
	if _carried[player] ~= item then
		return nil
	end
	if not BoardingService.isAboard(player, ship) then
		return nil
	end
	if inHatchReach and not inHatchReach() then
		return nil
	end
	local slot = CargoService.freeSlot(ship)
	if slot == nil then
		notify(player, "RackFull")
		return nil
	end
	if not withinStowRange(ship, item) then
		return nil
	end
	return slot
end

-- Death (humanoid.Died, or CharacterRemoving while this item is still carried) never refuses and
-- always ends the carry. It never calls getCharacter, isAboard or inReach: a dead humanoid fails
-- them all. The chest stows onto your own deck when the stow rules pass; otherwise it floats
-- outboard of the hull, sits on the ground, or floats where you were.
local function placeOnDeath(player: Player, item: CargoItem, humanoid: Humanoid)
	local character = humanoid.Parent
	local rootInstance = if character then character:FindFirstChild("HumanoidRootPart") else nil
	local root = if rootInstance and rootInstance:IsA("BasePart") then rootInstance else nil
	local base = baseOf(item)
	if root == nil or base == nil or not base:IsDescendantOf(workspace) then
		forget(item)
	else
		local result = dropRay(root.Position, character)
		local ship = if result then VoxelParts.shipOf(result.Instance) else nil
		local stowed = false
		if
			ship
			and CrewService.canCommand(player, ship, CrewService.Verb.Stow)
			and not isSinking(ship)
		then -- [cycle 19]
			local slot = CargoService.freeSlot(ship)
			if slot and withinStowRange(ship, item) then
				stowed = stowInto(ship, item, slot)
			end
		end
		if not stowed then
			local hullRoot = if ship then findPart(ship, HULL_ROOT_NAME) else nil
			local target: CFrame
			if hullRoot then
				-- Outboard of the hull on the root's side, at its local Z, at sea level.
				local localRoot = hullRoot.CFrame:PointToObjectSpace(root.Position)
				local side = if localRoot.X >= 0 then 1 else -1
				local outboard = hullRoot.CFrame
					* CFrame.new(side * Balance.Cargo.OutboardStuds, 0, localRoot.Z)
				target = CFrame.new(outboard.X, Balance.World.SeaLevelY, outboard.Z)
					* yawOf(hullRoot.CFrame)
			elseif result then
				target = CFrame.new(result.Position) * yawOf(root.CFrame)
			else
				target = CFrame.new(root.Position.X, Balance.World.SeaLevelY, root.Position.Z)
					* yawOf(root.CFrame)
			end
			floatItem(item, target)
		end
	end
end

local function onCarrierDown(player: Player, item: CargoItem, humanoid: Humanoid)
	if _carried[player] ~= item then
		return
	end
	-- [cycle 17, M5c1] A stolen chest never follows the death rule (which could stow it on the thief's
	-- own deck): it lets go. Harbor never sets stolenFromUserId.
	local ok: boolean, err: unknown
	if item.stolenFromUserId ~= nil then
		ok, err = pcall(releaseStolen, item)
	else
		ok, err = pcall(placeOnDeath, player, item, humanoid)
	end
	if not ok then
		-- Never a stuck carrier or a chest with two holders: a chest the rule could not place goes.
		warn("CargoService: the death rule failed for " .. player.Name .. ": " .. tostring(err))
		if item.holder == HOLDER_CARRIED then
			forget(item)
		end
	end
	-- Every branch: the carry ends. WalkSpeed is left alone; the next character starts at the default.
	if _carried[player] == item then
		endCarry(player, false)
	else
		unwatch(player)
	end
end

local function watchCarrier(player: Player, item: CargoItem, humanoid: Humanoid)
	unwatch(player)
	_watch[player] = {
		humanoid = humanoid,
		connections = {
			humanoid.Died:Connect(function()
				onCarrierDown(player, item, humanoid)
			end),
			player.CharacterRemoving:Connect(function()
				onCarrierDown(player, item, humanoid)
			end),
		},
	}
end

-- PickupPrompt. Checks, in order and silent: rate limit, the character guard (alive, not seated),
-- empty-handed, the item is this one and a spawn or [floating and yours] chest, and reach. Then one
-- frame, no yield: the prompt goes, the spawn point frees, the carry weld to the
-- HumanoidRootPart, Carrying, and the carrier's slower walk.
onPickup = function(player: Player, item: CargoItem, prompt: ProximityPrompt)
	if not RateLimiter.allow(player, PICKUP_KEY) then
		return
	end
	local parts = BoardingService.getCharacter(player)
	if not parts or parts.humanoid.SeatPart ~= nil then
		return
	end
	if _carried[player] ~= nil then
		return
	end
	if _items[item.uid] ~= item then
		return
	end
	if item.holder ~= HOLDER_SPAWN and item.holder ~= HOLDER_FLOATING then
		return
	end
	if item.holder == HOLDER_FLOATING and item.originUserId ~= player.UserId then
		return -- M4: nobody takes another player's cargo
	end
	local model = item.model
	local base = baseOf(item)
	if model == nil or base == nil then
		return
	end
	if not BoardingService.inReach(parts.root, base, prompt.MaxActivationDistance) then
		return
	end
	-- 1. The prompt goes; a spawn point frees, floating loot leaves _floating.
	prompt:Destroy()
	if item.holder == HOLDER_SPAWN then
		local pointIndex = item.pointIndex
		item.pointIndex = nil
		if pointIndex then
			for _, listener in _spawnTakenListeners do
				local ok, err = pcall(listener, pointIndex)
				if not ok then
					warn("CargoService: a spawn-taken listener failed: " .. tostring(err))
				end
			end
		end
	else
		removeFromList(_floating, item)
		item.floatUntil = nil
	end
	-- 2. The carrier holds it; the first spawn-point pickup fixes the stow anchor for good.
	setHolder(item, HOLDER_CARRIED)
	item.originUserId = player.UserId
	item.pickupPos = item.pickupPos or base.Position
	-- 3. Unanchor Base first (a weld to an anchored Base would anchor the carrier), then no mass, no
	-- collision, no query, no touch, and no beacon.
	base.Anchored = false
	for _, part in VoxelParts.baseParts(model) do
		part.Massless = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
	end
	setBeacon(item, false)
	-- 4-5. Held upright in front, lock forward (R15 and R6 alike), welded to the root, so every
	-- character:PivotTo moves the chest too.
	model:PivotTo(parts.root.CFrame * Balance.Cargo.CarryOffset)
	local weld = Instance.new("WeldConstraint")
	weld.Name = CARRY_WELD_NAME
	weld.Part0 = parts.root
	weld.Part1 = base
	weld.Parent = base
	-- 6-7. Carrying, the burdened walk (from the default, never a multiple of the current), and the
	-- death watch.
	_carried[player] = item
	player:SetAttribute(CARRYING_ATTRIBUTE, true)
	parts.humanoid.WalkSpeed = StarterPlayer.CharacterWalkSpeed * Balance.Cargo.CarrySpeedFactor
	watchCarrier(player, item, parts.humanoid)
end

-- HoldHatch.StowPrompt: rate limit, the character guard, then stow checks 3-9 with the hatch reach.
local function onStowPrompt(player: Player, ship: Model, hatch: BasePart, prompt: ProximityPrompt)
	if not RateLimiter.allow(player, STOW_KEY) then
		return
	end
	local parts = BoardingService.getCharacter(player)
	if not parts or parts.humanoid.SeatPart ~= nil then
		return
	end
	local item = _carried[player]
	if item == nil then
		return
	end
	local slot = stowSlot(player, ship, item, function(): boolean
		return BoardingService.inReach(parts.root, hatch, prompt.MaxActivationDistance)
	end)
	if slot then
		stowInto(ship, item, slot)
	end
end

-- Cargo_Drop (Data Flow): the client sends nothing; extra arguments are ignored. Rate limit, a
-- carry, the character guard (alive, not seated); then the server's own drop ray decides: your own
-- deck auto-stows (stow checks 3-9, no hatch reach; refused, the chest stays carried), another
-- ship refuses, the map takes it on the ground, and open water floats it at sea level.
local function onDrop(player: Player)
	if not RateLimiter.allow(player, DROP_KEY) then
		return
	end
	local item = _carried[player]
	if item == nil then
		return
	end
	local parts = BoardingService.getCharacter(player)
	if not parts or parts.humanoid.SeatPart ~= nil then
		return
	end
	local root = parts.root
	local result = dropRay(root.Position, parts.character)
	local ship = if result then VoxelParts.shipOf(result.Instance) else nil
	-- [cycle 17, M5c1] A stolen chest dropped anywhere but your own deck lets go (Steal rules).
	if
		item.stolenFromUserId ~= nil
		and (ship == nil or not CrewService.canCommand(player, ship, CrewService.Verb.Stow)) -- [cycle 19]
	then
		letGoCarried(player, item) -- [fix round 1, review c17 #2] the r4 rule
		return
	end
	if ship then
		if not CrewService.canCommand(player, ship, CrewService.Verb.Stow) then -- [cycle 19] your deck, or your crew's
			return
		end
		local slot = stowSlot(player, ship, item, nil)
		if slot then
			stowInto(ship, item, slot)
		end
		return
	end
	local position = if result
		then result.Position
		else Vector3.new(root.Position.X, Balance.World.SeaLevelY, root.Position.Z)
	floatItem(item, CFrame.new(position) * yawOf(root.CFrame))
end

-- Floating loot expires after Cargo.FloatingLootLifetimeSeconds.
local function onHeartbeat(dt: number)
	_accumulator += dt
	if _accumulator < 1 / Balance.Cargo.CheckHz then
		return
	end
	_accumulator = 0
	local now = os.clock()
	for index = #_floating, 1, -1 do
		local item = _floating[index]
		local floatUntil = item.floatUntil
		if floatUntil and now >= floatUntil then
			table.remove(_floating, index)
			forget(item)
		end
	end
end

-- The spawn listener: binds HoldHatch.StowPrompt on player ships and publishes the cargo
-- attributes (0 on a fresh ship; a restored rack was published by onShipPreparing).
local function bindShip(ship: Model)
	if ship:GetAttribute("OwnerUserId") == 0 or _stowConnections[ship] then
		return
	end
	local hatch = findPart(ship, HOLD_HATCH_NAME)
	local prompt = if hatch then findPrompt(hatch, STOW_PROMPT_NAME) else nil
	if hatch and prompt then
		local hatchPart: BasePart = hatch
		local stowPrompt: ProximityPrompt = prompt
		stowPrompt.HoldDuration = Balance.Cargo.StowHoldSeconds
		stowPrompt.MaxActivationDistance = Balance.Cargo.StowPromptMaxDistance
		stowPrompt.RequiresLineOfSight = false
		_stowConnections[ship] = stowPrompt.Triggered:Connect(function(player: Player)
			onStowPrompt(player, ship, hatchPart, stowPrompt)
		end)
	else
		warn("CargoService: " .. ship.Name .. " has no HoldHatch.StowPrompt")
	end
	publishCargo(ship)
end

-- A despawn (a sink's settle end, a DevHooks Respawn, an abort) holds the rack as data for an
-- owner still in the game; the visuals go with the ship. Otherwise the items are forgotten.
-- [fix round 1, review c17 #3] A stolen chest is never destroyed with a ship: it lets go to its first
-- victim (a Studio rival's rack; for a real owner the branch is defensive, because Main's leave runs
-- clear first).
local function onShipDespawning(ship: Model)
	-- [cycle 17] Studio: a rival going away first lets go of what its synthetic thief holds.
	-- [fix round 1] under letGoInClear's pcall, so an error never skips the rack below
	for key, rivalShip in table.clone(_synthShip) do
		local synth = _synthCarried[key]
		if rivalShip == ship and synth ~= nil then
			letGoInClear(synth, "a rival despawn")
		end
	end
	local connection = _stowConnections[ship]
	if connection then
		connection:Disconnect()
		_stowConnections[ship] = nil
	end
	local items = _shipCargo[ship]
	_shipCargo[ship] = nil
	if items == nil or #items == 0 then
		return
	end
	local owner = ShipRegistry.getOwner(ship)
	if owner and owner.Parent == Players then
		local held = _held[owner] or {}
		local sinking = isSinking(ship) -- [cycle 18] a sink never carries a stolen chest home
		for _, item in items do
			item.model = nil
			setHolder(item, HOLDER_HELD)
			if sinking and item.stolenFromUserId ~= nil then
				-- [cycle 18, M5c2] as held data: home to its first victim's rack (ChestBack), else outboard of
				-- the victim's ship (ChestFloating), else lost (no victim ship). Never the drop ray under a
				-- sinking hull. Harbor never holds a stolen item.
				letGoInClear(item, "a sink")
			else
				table.insert(held, item)
			end
		end
		_held[owner] = held
	else
		for _, item in items do
			if item.stolenFromUserId ~= nil then
				letGoInClear(item, "a despawn") -- [fix round 1, review c17 #3]
			else
				forget(item)
			end
		end
	end
end

-- spawnFor step 7, on the anchored clone (after LoadoutService): the held rack is re-created at its
-- old slots through stowInto, and step 8's PivotTo carries the chests. A harbor sink keeps your
-- cargo. [fix round 1, review c17 #3] A held stolen chest that cannot be restored lets go to its first
-- victim instead of being destroyed.
local function onShipPreparing(ship: Model, player: Player)
	local held = _held[player]
	if held == nil then
		return
	end
	_held[player] = nil
	local restored = 0
	for _, item in held do
		local chest = cloneChest(item)
		local slot = item.slot
		item.model = chest
		if
			chest == nil
			or slot == nil
			or slotTaken(ship, slot)
			or not stowInto(ship, item, slot)
		then
			warn("CargoService: a held " .. item.typeId .. " chest could not be restored")
			if item.stolenFromUserId ~= nil then
				letGoInClear(item, "a restore") -- [fix round 1, review c17 #3] it goes home
			else
				forget(item)
			end
		else
			restored += 1
		end
	end
	publishCargo(ship)
	if restored > 0 then
		task.defer(notify, player, "CargoSaved")
	end
end

-- A new item on the rack at a free slot of the player's own ship (the gift, [cycle 12] the chart
-- chest and the dev chest; [cycle 17] a Studio rival's rack, under its owner key): no pickupPos,
-- no profile write, and a carry in progress is never touched. [cycle 17] personal marks the gift
-- and chart chests, which are never stealable.
local function placeOnRack(
	ownerUserId: number,
	ship: Model,
	typeId: string,
	value: number,
	slot: number,
	personal: boolean
): boolean
	local item = newItem(typeId, value, ownerUserId, HOLDER_RACK)
	item.personal = personal -- [cycle 17] gift and chart chests are never stealable
	local chest = cloneChest(item)
	if chest == nil then
		return false
	end
	item.model = chest
	_items[item.uid] = item
	local ok, stowed = pcall(stowInto, ship, item, slot)
	if not (ok and stowed) then
		-- [cycle 12] A stow that failed, or threw before the rack list took the item, leaves no stray: forget
		-- destroys the model and drops the registration, so freeSlot never hands its slot to a second chest.
		if table.find(_shipCargo[ship] or {}, item) == nil then
			forget(item)
		end
		if not ok then
			error(stowed, 0) -- re-raised for the caller's pcall (grantGift, grantChart)
		end
		return false
	end
	return true
end

-- TreasureSpawner's only entry: a spawn chest at a ChestSpawn point. Anchored, holder "spawn",
-- originUserId 0, with its PickupPrompt and beacon, in Workspace.Loot.
function CargoService.spawnChest(
	row: Content.TreasureType,
	pointIndex: number,
	cframe: CFrame
): CargoItem?
	local loot = lootFolder()
	if loot == nil then
		return nil
	end
	local item = newItem(row.Id, row.Value, 0, HOLDER_SPAWN)
	local chest = cloneChest(item)
	if chest == nil then
		return nil
	end
	item.model = chest
	item.pointIndex = pointIndex
	_items[item.uid] = item
	chest:PivotTo(cframe)
	local base = baseOf(item)
	if base then
		base.Anchored = true
	end
	makePickupPrompt(item)
	setBeacon(item, true)
	chest.Parent = loot
	return item
end

-- A listener list, so CargoService never requires TreasureSpawner.
function CargoService.onSpawnTaken(listener: (pointIndex: number) -> ())
	table.insert(_spawnTakenListeners, listener)
end

-- [round 2] BankService.grantGift's only helper, in the frame its update committed: a Streak chest
-- on the lowest free slot of the player's own ship. It re-checks the ship, Sinking and a free slot,
-- writes nothing to the profile, and never touches a carry in progress.
function CargoService.stowGift(player: Player, value: number): boolean
	local ship = ShipRegistry.getShip(player)
	if ship == nil or isSinking(ship) then
		return false
	end
	local slot = CargoService.freeSlot(ship)
	if slot == nil then
		return false
	end
	return placeOnRack(player.UserId, ship, STREAK_TYPE_ID, value, slot, true)
end

-- True when the player has a Streak item in any holder.
function CargoService.hasStreakItem(player: Player): boolean
	for _, item in _items do
		if item.typeId == STREAK_TYPE_ID and item.originUserId == player.UserId then
			return true
		end
	end
	return false
end

-- [cycle 12] BankService.grantChart's only helper, in the frame its update committed: one item of a
-- weight-0, non-Streak TreasureTypes row on the lowest free slot of the player's own ship, at the row's
-- fixed Value. It re-checks the row, the ship, Sinking and a free slot, writes nothing to the profile,
-- and never touches a carry in progress.
function CargoService.stowChart(player: Player, typeId: string): boolean
	local row = Content.TreasureTypes[typeId]
	if row == nil or row.Weight ~= 0 or typeId == STREAK_TYPE_ID then
		return false
	end
	local ship = ShipRegistry.getShip(player)
	if ship == nil or isSinking(ship) then
		return false
	end
	local slot = CargoService.freeSlot(ship)
	if slot == nil then
		return false
	end
	return placeOnRack(player.UserId, ship, row.Id, row.Value, slot, true)
end

-- [cycle 12] The player's own rack items of this type (grantChart's undo test). Only an item in the
-- rack list can be banked, so a stow that threw before the rack list took its item counts 0 (placeOnRack forgets it).
function CargoService.countRackItems(player: Player, typeId: string): number
	local ship = ShipRegistry.getShip(player)
	local list = if ship then _shipCargo[ship] else nil
	if list == nil then
		return 0
	end
	local count = 0
	for _, item in list do
		if item.typeId == typeId and item.holder == HOLDER_RACK then
			count += 1
		end
	end
	return count
end

-- A copy of the rack list (the same items).
function CargoService.rackItems(ship: Model): { CargoItem }
	return table.clone(_shipCargo[ship] or {})
end

-- BankService only, synchronous: the items leave the rack and _items (holder "banked") in the same
-- frame the profile changed, and the models come back for the lid pop.
function CargoService.takeForBank(ship: Model, items: { CargoItem }): { Model }
	local list = _shipCargo[ship]
	local models: { Model } = {}
	for _, item in items do
		if list then
			removeFromList(list, item)
		end
		if _items[item.uid] == item then
			_items[item.uid] = nil
		end
		setHolder(item, HOLDER_BANKED)
		local model = item.model
		if model then
			table.insert(models, model)
		end
	end
	publishCargo(ship)
	return models
end

function CargoService.isCarrying(player: Player): boolean
	return _carried[player] ~= nil
end

-- [cycle 15, M5b] True while the player has a chest in any holder: carried, on their ship's rack, in
-- a held (sinking) rack, or floating as theirs. A voyage refuses on it (BankFirst), so a teleport's
-- leave never destroys a chest in CargoService.clear.
function CargoService.hasAny(player: Player): boolean
	if _carried[player] ~= nil then
		return true
	end
	local ship = ShipRegistry.getShip(player)
	local list = if ship then _shipCargo[ship] else nil
	if list ~= nil and #list > 0 then
		return true
	end
	local held = _held[player]
	if held ~= nil and #held > 0 then
		return true
	end
	for _, item in _floating do
		if item.originUserId == player.UserId then
			return true
		end
	end
	return false
end

-- [cycle 17, M5c1] The top stealable rack chest: the highest occupied slot whose item is not personal.
function CargoService.stealableItem(ship: Model): CargoItem?
	local best: CargoItem? = nil
	local bestSlot = 0
	for _, item in _shipCargo[ship] or {} do
		local slot = item.slot
		if
			item.holder == HOLDER_RACK
			and item.personal ~= true
			and item.model ~= nil
			and slot ~= nil
			and slot > bestSlot
		then
			best = item
			bestSlot = slot
		end
	end
	return best
end

-- [cycle 17, M5c1] grabFromRack would move a chest right now (StealService checks this before it ends
-- the thief's protection, so a profile write never happens for a grab that moves nothing).
function CargoService.canGrab(ship: Model): boolean
	local item = CargoService.stealableItem(ship)
	return item ~= nil
		and item.model ~= nil
		and baseOf(item) ~= nil
		and _items[item.uid] == item
		and (item.model :: Model):IsDescendantOf(ship) -- [r2] releasePart's own test, so canGrab is exact
		and lootFolder() ~= nil
end

-- [cycle 17, M5c1] The grab (StealService only, after every steal check, in the same frame): the top
-- non-personal chest of victimShip moves to the thief's hands. One frame, no yield: it leaves the
-- victim's rack list and the victim ship (releasePart -> Workspace.Loot), so a victim sink, despawn or
-- bank can never hold, destroy or bank it again; stampStolen (a chest stolen from the thief himself is
-- reclaimed: his own again); then onPickup's steps 3-7 (never its order, which would overwrite
-- originUserId). nil, with nothing changed, when anything is missing.
function CargoService.grabFromRack(
	thief: Player,
	victimShip: Model,
	payoutPercent: number
): CargoItem?
	local parts = BoardingService.getCharacter(thief)
	if parts == nil or parts.humanoid.SeatPart ~= nil or _carried[thief] ~= nil then
		return nil
	end
	local item = CargoService.stealableItem(victimShip)
	local model = if item then item.model else nil
	local base = if item then baseOf(item) else nil
	if item == nil or model == nil or base == nil or _items[item.uid] ~= item then
		return nil
	end
	if not ShipRegistry.releasePart(victimShip, model) then
		return nil
	end
	removeFromList(_shipCargo[victimShip] or {}, item)
	local reclaim = item.stolenFromUserId == thief.UserId
	stampStolen(item, victimShip, payoutPercent)
	if reclaim then
		-- [cycle 17] your own chest back: no longer stolen (full value, no salvage, no robbery)
		item.stolenFromUserId = nil
		item.stolenFromShipId = nil
		item.payoutPercent = nil
		item.grabbedAt = nil -- [cycle 18]
		item.originUserId = thief.UserId
	end
	setHolder(item, HOLDER_CARRIED)
	item.slot = nil
	base.Anchored = false
	for _, part in VoxelParts.baseParts(model) do
		part.Massless = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
	end
	setBeacon(item, false)
	model:PivotTo(parts.root.CFrame * Balance.Cargo.CarryOffset)
	local weld = Instance.new("WeldConstraint")
	weld.Name = CARRY_WELD_NAME
	weld.Part0 = parts.root
	weld.Part1 = base
	weld.Parent = base
	_carried[thief] = item
	thief:SetAttribute(CARRYING_ATTRIBUTE, true)
	parts.humanoid.WalkSpeed = StarterPlayer.CharacterWalkSpeed * Balance.Cargo.CarrySpeedFactor
	watchCarrier(thief, item, parts.humanoid)
	publishCargo(victimShip)
	return item
end

-- [cycle 17, M5c1] StealService's onHit listener (and the Studio HitOwn): a landed hit on a carrier's
-- own ship (a real thief's ShipRegistry ship, or a Studio rival) makes every stolen chest that carrier
-- holds let go. [fix round 1, review c17 #2] A real carrier's let-go has the r4 rule (letGoCarried), one
-- pcall per chest, so one failure never stops the rest and counts nothing.
function CargoService.letGoFromShip(ship: Model): number
	local released = 0
	for player, item in table.clone(_carried) do
		if
			item.stolenFromUserId ~= nil
			and _carried[player] == item
			and ShipRegistry.getShip(player) == ship
			and letGoCarried(player, item)
		then
			released += 1
		end
	end
	for key, rivalShip in table.clone(_synthShip) do
		local item = _synthCarried[key]
		if rivalShip == ship and item ~= nil then
			releaseStolen(item)
			released += 1
		end
	end
	return released
end

-- [cycle 17 r3] StealService's Heartbeat (OpenSea only): a real carrier's stolen chest lets go while
-- the hit that answers the carry could not land (unanswerable(carrier) is true). Studio synthetic
-- carries are not in _carried. Returns how many let go. [r4] Each chest has its own pcall: a let-go
-- that throws while the chest is still carried forgets it (onCarrierDown's rule), so it is never
-- banked as the carrier's own and never throws again on the next tick.
function CargoService.letGoUnanswerable(unanswerable: (Player) -> boolean): number
	local released = 0
	for player, item in table.clone(_carried) do
		if item.stolenFromUserId ~= nil and _carried[player] == item and unanswerable(player) then
			local ok, err = pcall(releaseStolen, item)
			if ok then
				released += 1
			elseif _carried[player] == item then
				-- onCarrierDown's rule: never kept as the carrier's own; a loss, never a leak
				warn("CargoService: an unanswerable let-go failed: " .. tostring(err))
				forget(item)
				endCarry(player, true)
			end
		end
	end
	return released
end

-- [cycle 18, M5c2] StealService's splash search and chase (OpenSea only): every real carry of a chest whose
-- first victim is victimKey. A read of _carried only: never a rack, a float, a held list or a synthetic carry.
function CargoService.stolenCarriedFrom(victimKey: number): { StolenCarry }
	local list: { StolenCarry } = {}
	for carrier, item in _carried do
		local grabbedAt = item.grabbedAt
		if item.stolenFromUserId == victimKey and grabbedAt ~= nil then
			table.insert(list, { carrier = carrier, uid = item.uid, grabbedAt = grabbedAt })
		end
	end
	return list
end

-- [cycle 18, M5c2] The splash's let-go of a real carrier's chest, in the search's frame. It re-checks that this
-- carrier still holds this uid and that its first victim is victimKey, then runs letGoCarried (the r4 rule).
-- "back", "floated", "lost", or "none" (nothing changed).
function CargoService.splashLetGo(carrier: Player, uid: number, victimKey: number): string
	local item = _carried[carrier]
	if item == nil or item.uid ~= uid or item.stolenFromUserId ~= victimKey then
		return "none"
	end
	if not letGoCarried(carrier, item) then
		return "lost"
	end
	if item.holder == HOLDER_RACK then
		return "back"
	elseif item.holder == HOLDER_FLOATING then
		return "floated"
	end
	return "lost"
end

-- Main's leave, first of every clear: the carried chest, the rack of the player's ship, the held
-- rack and the player's floating loot are all destroyed, so nothing of theirs is left for anyone.
-- [cycle 17] A stolen chest is never destroyed with its thief: it lets go to its victim
-- (releaseStolen).
function CargoService.clear(player: Player)
	local carried = _carried[player]
	_carried[player] = nil
	unwatch(player)
	if carried then
		-- [cycle 17] a stolen chest is never destroyed with its thief: it lets go
		if carried.stolenFromUserId ~= nil then
			letGoInClear(carried)
		else
			forget(carried)
		end
	end
	local ship = ShipRegistry.getShip(player)
	if ship then
		local items = _shipCargo[ship]
		_shipCargo[ship] = nil
		for _, item in items or {} do
			if item.stolenFromUserId ~= nil then
				letGoInClear(item) -- [cycle 17]
			else
				forget(item)
			end
		end
		publishCargo(ship)
	end
	local held = _held[player]
	_held[player] = nil
	for _, item in held or {} do
		if item.stolenFromUserId ~= nil then
			letGoInClear(item) -- [cycle 17]
		else
			forget(item)
		end
	end
	for index = #_floating, 1, -1 do
		local item = _floating[index]
		if item.originUserId == player.UserId then
			table.remove(_floating, index)
			forget(item)
		end
	end
	if player.Parent == Players then
		player:SetAttribute(CARRYING_ATTRIBUTE, false) -- a DevHooks Rejoin keeps the player
	end
	if carried then
		local character = player.Character
		local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
		if humanoid and humanoid.Health > 0 then
			humanoid.WalkSpeed = StarterPlayer.CharacterWalkSpeed
		end
	end
end

-- Studio DevHooks "GiveChest" only: one chest of a TreasureTypes row at a free slot of the
-- player's own ship, with no pickupPos and no profile write. It mints a bankable chest, so no live
-- path may reach it.
function CargoService.devGive(player: Player, typeId: unknown, slot: unknown): string
	if not RunService:IsStudio() then
		error("CargoService.devGive is Studio only")
	end
	local ship = ShipRegistry.getShip(player)
	if ship == nil or isSinking(ship) then
		return "refused"
	end
	local row = if type(typeId) == "string" then Content.TreasureTypes[typeId] else nil
	if row == nil then
		return "refused"
	end
	if type(slot) ~= "number" or slot % 1 ~= 0 or slot < 1 or slot > Balance.Cargo.MaxSlots then
		return "refused"
	end
	if slotTaken(ship, slot) then
		return "refused"
	end
	return if placeOnRack(player.UserId, ship, row.Id, row.Value, slot, false)
		then "given"
		else "refused"
end

-- Studio DevHooks "Cargo" only: a read-only JSON view of one player's cargo.
function CargoService.devState(player: Player): string
	if not RunService:IsStudio() then
		error("CargoService.devState is Studio only")
	end
	local carried = _carried[player]
	local ship = ShipRegistry.getShip(player)
	local rack = {}
	for _, item in (if ship then _shipCargo[ship] else nil) or {} do
		table.insert(rack, { typeId = item.typeId, value = item.value, slot = item.slot })
	end
	local floatingOwn, spawn = 0, 0
	for _, item in _floating do
		if item.originUserId == player.UserId then
			floatingOwn += 1
		end
	end
	for _, item in _items do
		if item.holder == HOLDER_SPAWN then
			spawn += 1
		end
	end
	return HttpService:JSONEncode({
		carrying = if carried then { typeId = carried.typeId, value = carried.value } else nil,
		rack = rack,
		held = #(_held[player] or {}),
		floatingOwn = floatingOwn,
		spawn = spawn,
	})
end

-- [cycle 17] Studio only (SpawnRival): the rival's rack from Dev.RivalRackTypes, never personal.
function CargoService.devRivalRack(ship: Model): (number, number)
	if not RunService:IsStudio() then
		error("CargoService.devRivalRack is Studio only")
	end
	local key = ship:GetAttribute("OwnerUserId")
	if typeof(key) ~= "number" or key >= 0 then
		return 0, 0
	end
	for slot, typeId in Balance.Dev.RivalRackTypes do
		local row = Content.TreasureTypes[typeId]
		if row and not slotTaken(ship, slot) then
			placeOnRack(key, ship, row.Id, row.Value, slot, false)
		end
	end
	local count, value = 0, 0
	for _, item in _shipCargo[ship] or {} do
		count += 1
		value += item.value
	end
	return count, value
end

-- [cycle 17] Studio only (RaidMe): a rival key's synthetic thief grabs the victim's top chest. The
-- chest rests welded to the rival HullRoot (never to a character). Target-side rules are checked by
-- StealService first.
function CargoService.devSynthGrab(
	thiefKey: number,
	rivalShip: Model,
	victimShip: Model,
	payoutPercent: number
): CargoItem?
	if not RunService:IsStudio() then
		error("CargoService.devSynthGrab is Studio only")
	end
	if thiefKey >= 0 or _synthCarried[thiefKey] ~= nil then
		return nil
	end
	local item = CargoService.stealableItem(victimShip)
	local rivalRoot = findPart(rivalShip, HULL_ROOT_NAME)
	local model = if item then item.model else nil
	local base = if item then baseOf(item) else nil
	if item == nil or rivalRoot == nil or model == nil or base == nil then
		return nil
	end
	if not ShipRegistry.releasePart(victimShip, model) then
		return nil
	end
	removeFromList(_shipCargo[victimShip] or {}, item)
	stampStolen(item, victimShip, payoutPercent)
	setHolder(item, HOLDER_CARRIED)
	item.slot = nil
	base.Anchored = false
	for _, part in VoxelParts.baseParts(model) do
		part.Massless = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
	end
	model:PivotTo(rivalRoot.CFrame * Balance.Dev.RivalHoldOffset)
	local weld = Instance.new("WeldConstraint")
	weld.Name = CARRY_WELD_NAME
	weld.Part0 = rivalRoot
	weld.Part1 = base
	weld.Parent = base
	_synthCarried[thiefKey] = item
	_synthShip[thiefKey] = rivalShip
	publishCargo(victimShip)
	return item
end

-- [cycle 17] Studio only (RivalLetGo): "back slot=<n>", "floated", "lost" or "none".
function CargoService.devSynthLetGo(thiefKey: number): string
	if not RunService:IsStudio() then
		error("CargoService.devSynthLetGo is Studio only")
	end
	local item = _synthCarried[thiefKey]
	if item == nil then
		return "none"
	end
	local result = releaseStolen(item)
	if result == "back" then
		return "back slot=" .. tostring(item.slot)
	end
	return result
end

-- [cycle 18] Studio only (StealService's RivalCarrier): the synthetic carry of a rival key, or nil. Read only.
function CargoService.devSynthItem(thiefKey: number): CargoItem?
	if not RunService:IsStudio() then
		error("CargoService.devSynthItem is Studio only")
	end
	return _synthCarried[thiefKey]
end

-- [cycle 18] Studio only (RaidMe "carry"): the synthetic carry moves into the RivalCarrier's hands. The old weld
-- goes first, so the pivot moves the chest alone; then a new CarryWeld to holder, at holder x Cargo.CarryOffset.
-- False, with nothing changed, without a carry or a chest.
function CargoService.devSynthHold(thiefKey: number, holder: BasePart): boolean
	if not RunService:IsStudio() then
		error("CargoService.devSynthHold is Studio only")
	end
	local item = _synthCarried[thiefKey]
	local model = if item then item.model else nil
	local base = if item then baseOf(item) else nil
	if item == nil or model == nil or base == nil then
		return false
	end
	destroyChild(base, CARRY_WELD_NAME)
	model:PivotTo(holder.CFrame * Balance.Cargo.CarryOffset)
	local weld = Instance.new("WeldConstraint")
	weld.Name = CARRY_WELD_NAME
	weld.Part0 = holder
	weld.Part1 = base
	weld.Parent = base
	return true
end

-- [fix round 1, review c17 #1] Studio only (RaidMe "stow"): the synthetic thief racks its carry on the
-- rival's lowest free slot, still stolen (a real thief's stow keeps the fields too), so a real player can
-- grab it back from the rival's rack. The slot, or nil with nothing changed (no carry, the rival gone or
-- Sinking, or a full rack).
function CargoService.devSynthStow(thiefKey: number): number?
	if not RunService:IsStudio() then
		error("CargoService.devSynthStow is Studio only")
	end
	local item = _synthCarried[thiefKey]
	local ship = _synthShip[thiefKey]
	if item == nil or ship == nil or not ship:IsDescendantOf(workspace) or isSinking(ship) then
		return nil
	end
	local slot = CargoService.freeSlot(ship)
	if slot == nil or not stowInto(ship, item, slot) then
		return nil
	end
	_synthCarried[thiefKey] = nil
	_synthShip[thiefKey] = nil
	return slot
end

-- [cycle 17] Studio only (RivalBank): the synthetic thief banks; the item leaves _items and its model
-- goes, then StealService pays the victim's salvage once. Returns the item's last data.
function CargoService.devSynthTake(thiefKey: number): CargoItem?
	if not RunService:IsStudio() then
		error("CargoService.devSynthTake is Studio only")
	end
	local item = _synthCarried[thiefKey]
	if item == nil then
		return nil
	end
	_synthCarried[thiefKey] = nil
	_synthShip[thiefKey] = nil
	if _items[item.uid] == item then
		_items[item.uid] = nil
	end
	setHolder(item, HOLDER_BANKED)
	local model = item.model
	item.model = nil
	if model then
		model:Destroy()
	end
	return item
end

-- [cycle 17] Studio only (DevHooks Steal): a read-only view of the steal fields. [fix round 1] A synthetic
-- carry's row also names its first victim (stolenFrom).
function CargoService.devStealState(player: Player): { [string]: any }
	if not RunService:IsStudio() then
		error("CargoService.devStealState is Studio only")
	end
	local carried = _carried[player]
	local ship = ShipRegistry.getShip(player)
	local rack = {}
	for _, item in (if ship then _shipCargo[ship] else nil) or {} do
		table.insert(rack, {
			slot = item.slot,
			typeId = item.typeId,
			stolenFrom = item.stolenFromUserId,
			personal = item.personal == true,
		})
	end
	local synth = {}
	for key, item in _synthCarried do
		local model = item.model
		table.insert(synth, {
			key = key,
			uid = item.uid,
			typeId = item.typeId,
			holder = item.holder,
			model = model ~= nil and model:IsDescendantOf(workspace),
			stolenFrom = item.stolenFromUserId, -- [fix round 1] the first victim, kept through a re-grab
			since = if item.grabbedAt
				then math.floor((os.clock() - item.grabbedAt) * 10) / 10
				else nil, -- [cycle 18]
		})
	end
	local floatingFor: { [string]: number } = {}
	for _, item in _floating do
		local id = tostring(item.originUserId)
		floatingFor[id] = (floatingFor[id] or 0) + 1
	end
	local carriedAt = if carried then carried.grabbedAt else nil
	return {
		carrying = if carried
			then {
				uid = carried.uid,
				typeId = carried.typeId,
				stolenFrom = carried.stolenFromUserId,
				percent = carried.payoutPercent,
				since = if carriedAt then math.floor((os.clock() - carriedAt) * 10) / 10 else nil, -- [cycle 18]
			}
			else nil,
		rack = rack,
		synth = synth,
		floatingFor = floatingFor,
	}
end

function CargoService.init()
	if _initialized then
		return
	end
	_initialized = true
	local lootModels = ServerStorage:FindFirstChild(LOOT_MODELS_NAME)
	for _, row in Content.TreasureTypes do
		if lootModels == nil or lootModels:FindFirstChild(row.Model) == nil then
			warn("CargoService: ServerStorage.LootModels." .. row.Model .. " is missing")
		end
	end
	if lootFolder() == nil then
		warn("CargoService: Workspace.Loot is missing; no chest can spawn or float")
	end
	-- A spawn listener that throws would abort the spawn: the bind runs in pcall.
	ShipRegistry.onShipSpawned(function(ship: Model)
		local ok, err = pcall(bindShip, ship)
		if not ok then
			warn("CargoService: binding " .. ship.Name .. " failed: " .. tostring(err))
		end
	end)
	ShipRegistry.onShipDespawning(onShipDespawning)
	ShipRegistry.onShipPreparing(onShipPreparing)
	Remotes.Cargo_Drop.OnServerEvent:Connect(function(player: Player)
		onDrop(player)
	end)
	RunService.Heartbeat:Connect(onHeartbeat)
end

return table.freeze(CargoService)
