--!strict
-- HullService: every ship's health, holes and water, the patch and bail prompts, and the cartoon
-- sink. The hull rules live here once: applyHit decides who may hit whom (before M5 a player's ball
-- hurts only an AI ship, and an AI's ball only the ship it duels), health 0 or water 1 sinks the
-- ship, holes come from a damage credit, a patch closes one hole and heals, bailing lowers water.
-- Nothing here ever touches a character: a hit is a ship attribute, and a sink halts the hull,
-- moves it to SinkingShips (which collides with no character, ship or ball) and settles it.
-- Writes the ship attributes MaxHealth, HullHealth, WaterLevel, Holes and Sinking, and the player
-- attributes PracticeHits and ShipsSunk. Requires neither CannonService nor AiShipService: they
-- listen through onHit, onSinking and onSunk. [M3] Each sink credit also adds 1 to the saved
-- stats.shipsSunk (PlayerData.update, in memory, never yields); PlayerData requires no service.
-- [cycle 17, M5c1] On an open-sea server a player's ball may land on a player ship when
-- StealService's PvP decider allows it (setPvpDecider; rules 2-3). No sink credit, no
-- PracticeHits, no ShipsSunk.
-- [cycle 18, M5c2] devSink (Studio only): StealService's DevHooks SinkOwn.
-- [cycle 19, M5d1] Repair and Bail ask CrewService.canCommand Repair; ShipSinking and Leak reach every sailor of
-- the ship (CrewService.playersOf: the owner alone on a Harbor server).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local VoxelParts = require(ReplicatedStorage.Shared.VoxelParts)
local BoardingService = require(script.Parent.BoardingService)
local CrewService = require(script.Parent.CrewService) -- [cycle 19]
local HelmService = require(script.Parent.HelmService)
local PlayerData = require(script.Parent.PlayerData)
local RateLimiter = require(script.Parent.RateLimiter)
local ShipController = require(script.Parent.ShipController)
local ShipRegistry = require(script.Parent.ShipRegistry)

local SINKING_COLLISION_GROUP = "SinkingShips" -- registered by Main
local PROJECTILE_PARTS_NAME = "ProjectileParts"
local HOLE_PATCH_NAME = "HolePatch"
local REPAIR_PROMPT_NAME = "RepairPrompt"
local BAIL_HATCH_NAME = "BailHatch"
local BAIL_PROMPT_NAME = "BailPrompt"
local HOLE_SLOT_PREFIX = "HoleSlot"
local HOLE_SLOT_ATTRIBUTE = "HoleSlot"
local WATER_STEPS_PER_UNIT = 100 -- WaterLevel replicates in 0.01 steps (Data Flow)
local FULL_WATER = 1 -- water at this level sinks the ship
local OPEN_SEA_MODE = "OpenSea" -- [cycle 17] rules 2-3 run in this mode only

export type HitListener = (ship: Model, shooter: Player?, firingShip: Model) -> ()
export type ShipListener = (ship: Model) -> ()

type HoleSlot = {
	index: number,
	attachment: Attachment,
	localPosition: Vector3,
}

type HullState = {
	ship: Model,
	hullRoot: BasePart,
	isPlayerShip: boolean,
	hullMaxHealth: number,
	hullHealth: number,
	water: number,
	rideOffset: number,
	holeCredit: number,
	holes: number,
	slots: { HoleSlot },
	patches: { [BasePart]: number }, -- patch -> its HoleSlot index
	patchBySlot: { [number]: BasePart },
	patchConnections: { [BasePart]: RBXScriptConnection },
	connections: { RBXScriptConnection },
	sinking: boolean,
}

local function remoteEvent(name: string): RemoteEvent
	local folder = ReplicatedStorage:FindFirstChild("Remotes")
	local remote = folder and folder:FindFirstChild(name)
	if remote and remote:IsA("RemoteEvent") then
		return remote
	end
	error("HullService: ReplicatedStorage.Remotes." .. name .. " is missing")
end

local Remotes = {
	Ui_Notify = remoteEvent("Ui_Notify"),
}

local HullService = {}

local _states: { [Model]: HullState } = {}
-- AI ship -> the players whose balls hit it, and when (os.clock()): the sink credit.
local _hitters: { [Model]: { [Player]: number } } = {}
local _hitListeners: { HitListener } = {}
local _sinkingListeners: { ShipListener } = {}
local _sunkListeners: { ShipListener } = {}
local _warnedHitListeners: { [HitListener]: boolean } = {}
local _warnedShipListeners: { [ShipListener]: boolean } = {}
local _warnedShips: { [Model]: boolean } = {}
local _warnedNoPatch = false
local _accumulator = 0
local _initialized = false
local _pvpDecider: ((ship: Model, shooter: Player, firingShip: Model) -> boolean)? = nil -- [cycle 17] StealService (OpenSea)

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
	if messageIndex and player.Parent then
		Remotes.Ui_Notify:FireClient(player, messageIndex, arg)
	end
end

local function numberAttribute(instance: Instance, name: string): number
	local value = instance:GetAttribute(name)
	return if typeof(value) == "number" then value else 0
end

local function setIfChanged(instance: Instance, name: string, value: any)
	if instance:GetAttribute(name) ~= value then
		instance:SetAttribute(name, value)
	end
end

local function isAiShip(ship: Model): boolean
	return ship:GetAttribute("OwnerUserId") == 0
end

local function patchTemplate(): BasePart?
	local folder = ServerStorage:FindFirstChild(PROJECTILE_PARTS_NAME)
	local template = folder and folder:FindFirstChild(HOLE_PATCH_NAME)
	if template and template:IsA("BasePart") then
		return template
	end
	return nil
end

-- Every listener runs in pcall: one failure warns once per listener and never stops the next
-- listener or the caller (ProjectileService's loop).
local function fireHit(ship: Model, shooter: Player?, firingShip: Model)
	for _, listener in _hitListeners do
		local ok, err = pcall(listener, ship, shooter, firingShip)
		if not ok and not _warnedHitListeners[listener] then
			_warnedHitListeners[listener] = true
			warn("HullService: onHit listener failed: " .. tostring(err))
		end
	end
end

local function fireShip(listeners: { ShipListener }, event: string, ship: Model)
	for _, listener in listeners do
		local ok, err = pcall(listener, ship)
		if not ok and not _warnedShipListeners[listener] then
			_warnedShipListeners[listener] = true
			warn("HullService: " .. event .. " listener failed: " .. tostring(err))
		end
	end
end

local function publishHull(state: HullState)
	local ship = state.ship
	setIfChanged(ship, "HullHealth", state.hullHealth)
	setIfChanged(ship, "Holes", state.holes)
end

local function publishWater(state: HullState)
	-- Divide by the step count (never multiply by 0.01), so 0.41 publishes as 0.41 exactly.
	local rounded = math.floor(state.water * WATER_STEPS_PER_UNIT + 0.5) / WATER_STEPS_PER_UNIT
	setIfChanged(state.ship, "WaterLevel", rounded)
end

-- ShipController stays SeaHold's only writer; HullService asks it through setRideOffset.
local function setRide(state: HullState, offset: number)
	if state.rideOffset ~= offset then
		state.rideOffset = offset
		ShipController.setRideOffset(state.ship, offset)
	end
end

local function removePatch(state: HullState, patch: BasePart): boolean
	local slotIndex = state.patches[patch]
	if slotIndex == nil then
		return false
	end
	state.patches[patch] = nil
	if state.patchBySlot[slotIndex] == patch then
		state.patchBySlot[slotIndex] = nil
	end
	local connection = state.patchConnections[patch]
	if connection then
		connection:Disconnect()
		state.patchConnections[patch] = nil
	end
	patch:Destroy() -- its RootWeld is parented to it and goes with it
	state.holes = math.max(0, state.holes - 1)
	return true
end

-- Destroy every patch and close every hole: the crew's patch after a win, an idle AI's restore.
local function clearHoles(state: HullState)
	local patches: { BasePart } = {}
	for patch in state.patches do
		table.insert(patches, patch)
	end
	for _, patch in patches do
		removePatch(state, patch)
	end
	state.holes = 0
	state.holeCredit = 0
end

-- The prompts every hull prompt shares: rate limit, the character guard, [cycle 19] CrewService.canCommand Repair
-- (the owner; on an open-sea server his crew too), not Sinking, aboard (nobody patches or bails from the water),
-- then reach.
local function promptAllowed(
	player: Player,
	state: HullState,
	key: string,
	holder: BasePart,
	prompt: ProximityPrompt
): boolean
	if not RateLimiter.allow(player, key) then
		return false
	end
	local parts = BoardingService.getCharacter(player)
	if not parts then
		return false
	end
	local ship = state.ship
	if not CrewService.canCommand(player, ship, CrewService.Verb.Repair) then
		return false
	end
	if state.sinking or ship:GetAttribute("Sinking") == true then
		return false
	end
	if not BoardingService.isAboard(player, ship) then
		return false
	end
	return BoardingService.inReach(parts.root, holder, prompt.MaxActivationDistance)
end

-- RepairPrompt on a HolePatch: close that hole and heal RepairHealth, capped at MaxHealth.
local function onRepairPrompt(
	player: Player,
	state: HullState,
	patch: BasePart,
	prompt: ProximityPrompt
)
	if not promptAllowed(player, state, "RepairPrompt", patch, prompt) then
		return
	end
	if _states[state.ship] ~= state or not removePatch(state, patch) then
		return
	end
	state.hullHealth = math.min(state.hullMaxHealth, state.hullHealth + Balance.Hull.RepairHealth)
	publishHull(state)
	notify(player, "HolePatched")
end

-- BailPrompt on the BailHatch: lower the water only, floored at 0, while there is water.
local function onBailPrompt(
	player: Player,
	state: HullState,
	hatch: BasePart,
	prompt: ProximityPrompt
)
	if not promptAllowed(player, state, "BailPrompt", hatch, prompt) then
		return
	end
	if _states[state.ship] ~= state or state.water <= 0 then
		return
	end
	state.water = math.max(0, state.water - Balance.Hull.BailAmount)
	setRide(state, state.water * Balance.Hull.SinkDepthAtFull)
	publishWater(state)
end

-- The free HoleSlot on the hit's side (the sign of its HullRoot-local X) nearest along Z, else the
-- nearest free slot.
local function chooseSlot(state: HullState, hitPosition: Vector3): HoleSlot?
	local hitLocal = state.hullRoot.CFrame:PointToObjectSpace(hitPosition)
	local side = math.sign(hitLocal.X)
	local best: HoleSlot? = nil
	local bestScore = math.huge
	if side ~= 0 then
		for _, slot in state.slots do
			if state.patchBySlot[slot.index] == nil and math.sign(slot.localPosition.X) == side then
				local score = math.abs(slot.localPosition.Z - hitLocal.Z)
				if score < bestScore then
					best = slot
					bestScore = score
				end
			end
		end
	end
	if best then
		return best
	end
	for _, slot in state.slots do
		if state.patchBySlot[slot.index] == nil then
			local score = (slot.localPosition - hitLocal).Magnitude
			if score < bestScore then
				best = slot
				bestScore = score
			end
		end
	end
	return best
end

-- A HolePatch clone pivoted to the slot and adopted by the ship. On an AI ship its RepairPrompt is
-- destroyed; on a player ship it gets the hold, the reach and a Triggered handler.
local function openHole(state: HullState, hitPosition: Vector3): boolean
	local slot = chooseSlot(state, hitPosition)
	local template = patchTemplate()
	if slot == nil then
		return false
	end
	if template == nil then
		if not _warnedNoPatch then
			_warnedNoPatch = true
			warn("HullService: ServerStorage.ProjectileParts.HolePatch is missing; no holes open")
		end
		return false
	end
	local patch = template:Clone()
	patch:PivotTo(slot.attachment.WorldCFrame)
	patch:SetAttribute(HOLE_SLOT_ATTRIBUTE, slot.index)
	local prompt = findPrompt(patch, REPAIR_PROMPT_NAME)
	if prompt then
		if state.isPlayerShip then
			local repairPrompt: ProximityPrompt = prompt
			repairPrompt.HoldDuration = Balance.Hull.RepairHoldSeconds
			repairPrompt.MaxActivationDistance = Balance.Hull.RepairPromptMaxDistance
			repairPrompt.RequiresLineOfSight = false
			state.patchConnections[patch] = repairPrompt.Triggered:Connect(function(player: Player)
				onRepairPrompt(player, state, patch, repairPrompt)
			end)
		else
			prompt:Destroy()
		end
	end
	ShipRegistry.adoptPart(state.ship, patch)
	state.patches[patch] = slot.index
	state.patchBySlot[slot.index] = patch
	state.holes += 1
	return true
end

-- The settle: ease the ride offset from where the water left it to Sink.DepthStuds over
-- Sink.Seconds, then a player ship goes back to its berth (sinkDespawn) and an AI ship is released
-- and destroyed (onSunk, then despawnAi). A ship destroyed meanwhile ends the thread quietly.
local function settle(state: HullState)
	local ship = state.ship
	local from = state.rideOffset
	local depth = Balance.Sink.DepthStuds
	local seconds = Balance.Sink.Seconds
	local startedAt = os.clock()
	while true do
		if _states[ship] ~= state or ship.Parent == nil then
			return
		end
		local alpha = math.clamp((os.clock() - startedAt) / seconds, 0, 1)
		local eased = alpha * alpha * (3 - 2 * alpha)
		setRide(state, from + (depth - from) * eased)
		if alpha >= 1 then
			break
		end
		RunService.Heartbeat:Wait()
	end
	if state.isPlayerShip then
		ShipRegistry.sinkDespawn(ship, Balance.Sink.RespawnSeconds)
	else
		fireShip(_sunkListeners, "onSunk", ship)
		if ship.Parent ~= nil then
			ShipRegistry.despawnAi(ship)
		end
	end
end

-- Runs once per ship: Sinking, halt, SinkingShips, the helm and the cannon seats let go (claim
-- first), the owner's toast or the practice ship's sink credit, then the settle thread.
local function beginSinking(state: HullState)
	if state.sinking then
		return
	end
	state.sinking = true
	local ship = state.ship
	ship:SetAttribute("Sinking", true)
	ShipController.setHalted(ship, true)
	for _, part in VoxelParts.baseParts(ship) do
		part.CollisionGroup = SINKING_COLLISION_GROUP
	end
	local released, err = pcall(HelmService.forceRelease, ship)
	if not released then
		warn(
			"HullService: HelmService.forceRelease failed for "
				.. ship.Name
				.. ": "
				.. tostring(err)
		)
	end
	fireShip(_sinkingListeners, "onSinking", ship)
	-- [M4] nothing here: CargoService keeps rack cargo through ShipRegistry.onShipDespawning.
	if state.isPlayerShip then
		-- [cycle 19] everyone who sails her: the owner alone on a Harbor server (CrewService.playersOf)
		for _, sailor in CrewService.playersOf(ship) do
			notify(sailor, "ShipSinking", Balance.Sink.Seconds + Balance.Sink.RespawnSeconds)
		end
	else
		local now = os.clock()
		for player, at in _hitters[ship] or {} do
			if player.Parent == Players and now - at <= Balance.Ai.SinkCreditSeconds then
				player:SetAttribute("ShipsSunk", numberAttribute(player, "ShipsSunk") + 1)
				notify(player, "PracticeSunk")
				local credited, creditError = pcall(
					PlayerData.update,
					player,
					function(profile: PlayerData.Profile)
						profile.stats.shipsSunk += 1
					end
				)
				if not credited then
					warn("HullService: saving the sink credit failed: " .. tostring(creditError))
				end
			end
		end
	end
	task.spawn(settle, state)
end

-- Where the water stops: Hull.PracticeWaterCap, unless the owner's FightComplete is true AND a live
-- duel is on (an AI ship duelling them, Provoked and not Sinking). So the first fight never sinks
-- you by water, and after it only a duel you started can.
local function waterCap(owner: Player?): number
	local cap = Balance.Hull.PracticeWaterCap
	if owner == nil or owner:GetAttribute("FightComplete") ~= true then
		return cap
	end
	for _, ai in ShipRegistry.getAiShips() do
		if
			ai:GetAttribute("DuelTargetUserId") == owner.UserId
			and ai:GetAttribute("Provoked") == true
			and ai:GetAttribute("Sinking") ~= true
		then
			return FULL_WATER
		end
	end
	return cap
end

-- Water, per player ship: open holes fill it (never past the cap; water already above a cap that
-- came back stays), it rides the hull down, and at FULL_WATER the ship sinks. AI ships take none.
local function stepWater(state: HullState, elapsed: number)
	if state.sinking or not state.isPlayerShip then
		return
	end
	if state.holes > 0 then
		local cap = waterCap(ShipRegistry.getOwner(state.ship))
		if state.water < cap then
			local inflow = state.holes * Balance.Hull.WaterPerHolePerSecond * elapsed
			state.water = math.min(cap, state.water + inflow)
		end
	end
	setRide(state, state.water * Balance.Hull.SinkDepthAtFull)
	publishWater(state)
	if state.water >= FULL_WATER then
		beginSinking(state)
	end
end

local function onHeartbeat(dt: number)
	_accumulator += dt
	if _accumulator < 1 / Balance.Hull.CheckHz then
		return
	end
	local elapsed = _accumulator
	_accumulator = 0
	for ship, state in _states do
		local ok, err = pcall(stepWater, state, elapsed)
		if not ok and not _warnedShips[ship] then
			_warnedShips[ship] = true -- one line per ship, never a per-tick flood
			warn("HullService: water step failed for " .. ship.Name .. ": " .. tostring(err))
		end
	end
end

-- Decide a ball's hit (ProjectileService) and apply it. The first match wins:
-- 1. not bound, or Sinking: no hit;
-- 2. [cycle 17] OpenSea: a player's ball on a player ship lands only when the PvP decider allows it
--    (StealRules.hitAllowed);
-- 3. otherwise (Harbor) a player's ball hits only an AI ship;
-- 4. an AI's ball hits only the ship its firing ship duels, and none once that ship is Sinking;
-- 5. otherwise the hit lands: health, holes from the damage credit, onHit, and health 0 sinks it.
-- A ball from neither (no shooter, no AI) never lands.
function HullService.applyHit(
	ship: Model,
	position: Vector3,
	damage: number,
	shooter: Player?,
	firingShip: Model
): boolean
	local state = _states[ship]
	if state == nil or state.sinking or ship:GetAttribute("Sinking") == true then
		return false
	end
	-- [cycle 17, M5c1] Rules 2-3, OpenSea mode only: a player's ball on a player ship lands only when
	-- StealService's decider allows it (neither the target's nor the firing ship's HullRoot inside a
	-- SafeZone grown by 40 (r2), and neither shooter nor target Protected). No decider: no hit (fail
	-- closed). Harbor mode never enters this branch, so the M2 rules below run unchanged there.
	if shooter ~= nil and not isAiShip(ship) and ShipRegistry.serverMode() == OPEN_SEA_MODE then
		local decide = _pvpDecider
		if decide == nil or not decide(ship, shooter, firingShip) then
			return false
		end
	elseif shooter ~= nil then
		if not isAiShip(ship) then
			return false
		end
	elseif isAiShip(firingShip) then
		if firingShip:GetAttribute("Sinking") == true then
			return false
		end
		local duelTarget = firingShip:GetAttribute("DuelTargetUserId")
		if typeof(duelTarget) ~= "number" or duelTarget == 0 then
			return false
		end
		if ship:GetAttribute("OwnerUserId") ~= duelTarget then
			return false
		end
	else
		return false
	end
	if typeof(damage) ~= "number" or damage ~= damage or damage <= 0 then
		return false
	end

	state.hullHealth = math.max(0, state.hullHealth - damage)
	state.holeCredit += damage
	local threshold = Balance.Hull.HoleThresholdDamage
	local holesMax = math.min(Balance.Hull.HolesMax, #state.slots)
	local holesBefore = state.holes
	while state.holeCredit >= threshold and state.holes < holesMax and state.hullHealth > 0 do
		if not openHole(state, position) then
			break
		end
		state.holeCredit -= threshold
	end
	publishHull(state)

	if state.isPlayerShip then
		-- The first hole sends Leak, but only after each sailor's first fight: in it the water cap and
		-- the mercy rule make patching unnecessary, and the guide cues FIRE. [cycle 19] Every sailor of the ship
		-- (CrewService.playersOf: the owner alone on a Harbor server).
		if holesBefore == 0 and state.holes > 0 then
			for _, sailor in CrewService.playersOf(ship) do
				if sailor:GetAttribute("FightComplete") == true then
					notify(sailor, "Leak")
				end
			end
		end
	elseif shooter ~= nil and shooter.Parent == Players then
		-- A ball from a player who has left still deals its damage, but records nothing.
		local hitters = _hitters[ship]
		if hitters == nil then
			hitters = {}
			_hitters[ship] = hitters
		end
		hitters[shooter] = os.clock()
		shooter:SetAttribute("PracticeHits", numberAttribute(shooter, "PracticeHits") + 1)
		if state.hullHealth > 0 then
			notify(shooter, "PracticeHit", math.ceil(state.hullHealth / Balance.Cannon.Damage))
		end
	end

	fireHit(ship, shooter, firingShip)
	if state.hullHealth <= 0 then
		beginSinking(state)
	end
	return true
end

-- [M2] TutorialService calls this (in pcall) in the tick that sets FightComplete: the crew patches
-- her. Every patch goes, holes, water and the hole credit go to 0 and health to full, so the loss
-- drill starts from a clean ship and lifting the water cap never sinks a winner.
function HullService.onFightComplete(player: Player)
	local ship = ShipRegistry.getShip(player)
	local state = if ship then _states[ship] else nil
	if state == nil or state.sinking then
		return
	end
	clearHoles(state)
	state.water = 0
	state.hullHealth = state.hullMaxHealth
	setRide(state, 0)
	publishHull(state)
	publishWater(state)
end

-- [M2] AI ships only (AiShipService calls it every Patrol tick): once nobody has hit it within
-- Ai.SinkCreditSeconds, a damaged practice ship is whole again for the next player.
function HullService.restoreIfIdle(ai: Model)
	local state = _states[ai]
	if state == nil or state.isPlayerShip or state.sinking then
		return
	end
	local hitters = _hitters[ai]
	if hitters then
		local now = os.clock()
		for _, at in hitters do
			if now - at <= Balance.Ai.SinkCreditSeconds then
				return
			end
		end
	end
	if hitters == nil and state.hullHealth >= state.hullMaxHealth and state.holes == 0 then
		return
	end
	clearHoles(state)
	state.hullHealth = state.hullMaxHealth
	_hitters[ai] = nil
	publishHull(state)
end

-- A spawn listener for every ship (player and AI).
function HullService.bindShip(ship: Model)
	if _states[ship] then
		return
	end
	local hullRoot = findPart(ship, "HullRoot")
	if hullRoot == nil then
		error("HullService.bindShip: " .. ship.Name .. " has no HullRoot Part")
	end
	local isPlayerShip = not isAiShip(ship)
	local maxHealth = if isPlayerShip then Balance.Hull.MaxHealth else Balance.Ai.Health
	local slots: { HoleSlot } = {}
	for index = 1, Balance.Hull.HolesMax do
		local attachment = hullRoot:FindFirstChild(HOLE_SLOT_PREFIX .. index)
		if attachment and attachment:IsA("Attachment") then
			table.insert(slots, {
				index = index,
				attachment = attachment,
				localPosition = attachment.Position,
			})
		end
	end
	if #slots < Balance.Hull.HolesMax then
		warn("HullService: " .. ship.Name .. " has " .. #slots .. " HoleSlot attachments")
	end
	local state: HullState = {
		ship = ship,
		hullRoot = hullRoot,
		isPlayerShip = isPlayerShip,
		hullMaxHealth = maxHealth,
		hullHealth = maxHealth,
		water = 0,
		rideOffset = 0,
		holeCredit = 0,
		holes = 0,
		slots = slots,
		patches = {},
		patchBySlot = {},
		patchConnections = {},
		connections = {},
		sinking = false,
	}
	ship:SetAttribute("MaxHealth", maxHealth)
	ship:SetAttribute("HullHealth", maxHealth)
	ship:SetAttribute("WaterLevel", 0)
	ship:SetAttribute("Holes", 0)
	ship:SetAttribute("Sinking", false)
	if isPlayerShip then
		local hatch = findPart(ship, BAIL_HATCH_NAME)
		local prompt = if hatch then findPrompt(hatch, BAIL_PROMPT_NAME) else nil
		if hatch and prompt then
			local hatchPart: BasePart = hatch
			local bailPrompt: ProximityPrompt = prompt
			bailPrompt.HoldDuration = Balance.Hull.BailHoldSeconds
			bailPrompt.MaxActivationDistance = Balance.Hull.BailPromptMaxDistance
			bailPrompt.RequiresLineOfSight = false
			table.insert(
				state.connections,
				bailPrompt.Triggered:Connect(function(player: Player)
					onBailPrompt(player, state, hatchPart, bailPrompt)
				end)
			)
		else
			warn("HullService: " .. ship.Name .. " has no BailHatch.BailPrompt")
		end
	end
	_states[ship] = state
end

function HullService.unbindShip(ship: Model)
	local state = _states[ship]
	if state then
		for _, connection in state.connections do
			connection:Disconnect()
		end
		for _, connection in state.patchConnections do
			connection:Disconnect()
		end
		_states[ship] = nil
	end
	_hitters[ship] = nil
	_warnedShips[ship] = nil
end

-- A ball that landed on a ship: (ship, shooter or nil for an AI's ball, firingShip).
function HullService.onHit(listener: HitListener)
	table.insert(_hitListeners, listener)
end

-- A ship began to sink (CannonService releases its seats; AiShipService is told).
function HullService.onSinking(listener: ShipListener)
	table.insert(_sinkingListeners, listener)
end

-- An AI ship finished its settle, just before it is released and destroyed.
function HullService.onSunk(listener: ShipListener)
	table.insert(_sunkListeners, listener)
end

-- [cycle 17, M5c1] StealService only, once, on an open-sea server: the PvP hit rule (rules 2-3).
function HullService.setPvpDecider(
	decider: (ship: Model, shooter: Player, firingShip: Model) -> boolean
)
	_pvpDecider = decider
end

-- The player is leaving: drop their sink credits.
function HullService.clear(player: Player)
	for _, hitters in _hitters do
		hitters[player] = nil
	end
end

-- [cycle 18, M5c2] Studio only (StealService's DevHooks SinkOwn): the sink exactly as health 0 starts it
-- (beginSinking; the settle, then sinkDespawn and the respawn at the held berth). "sinking=true", or "none".
function HullService.devSink(ship: Model): string
	if not RunService:IsStudio() then
		error("HullService.devSink is Studio only")
	end
	local state = _states[ship]
	if state == nil or state.sinking then
		return "none"
	end
	beginSinking(state)
	return "sinking=true"
end

function HullService.init()
	if _initialized then
		return
	end
	_initialized = true
	if patchTemplate() == nil then
		warn("HullService: ServerStorage.ProjectileParts.HolePatch is missing")
	end
	ShipRegistry.onShipSpawned(function(ship: Model)
		HullService.bindShip(ship)
	end)
	ShipRegistry.onShipDespawning(HullService.unbindShip)
	RunService.Heartbeat:Connect(onHeartbeat)
end

return table.freeze(HullService)
