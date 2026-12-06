--!strict
-- AiShipService: the practice sloop (Ai.MaxShips of them), red-and-white and friendly.
-- It patrols a hexagon round Sparring.Center. It engages only an anchored player ship inside
-- SparringWaters whose owner finished the tutorial, comes alongside Ai.DuelRangeStuds off that
-- ship's beam and anchors, and fires only after that ship's owner hits it (Provoked), holding fire
-- while the target has Ai.MercyHoles open holes. It steers only through
-- ShipController.setAiIntent, aims with CannonMath and fires through ProjectileService; HullService
-- decides every hit. It never touches a character.
-- Writes the AI ship attributes AiState (Patrol, Approach, Duel, Sinking), DuelTargetUserId and
-- Provoked. A released AI ship respawns after Ai.RespawnSeconds (PracticeBack), except the one an
-- approach timeout replaces at the duel point.
-- [cycle 14] Harbor mode only: an open-sea server spawns no practice ship.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local CannonMath = require(ReplicatedStorage.Shared.CannonMath)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local ShipMath = require(ReplicatedStorage.Shared.ShipMath)
local VoxelParts = require(ReplicatedStorage.Shared.VoxelParts)
local HullService = require(script.Parent.HullService)
local ProjectileService = require(script.Parent.ProjectileService)
local ShipController = require(script.Parent.ShipController)
local ShipRegistry = require(script.Parent.ShipRegistry)

local ROUTE_ID = "Sparring"
local STATE_PATROL = "Patrol"
local STATE_APPROACH = "Approach"
local STATE_DUEL = "Duel"
local STATE_SINKING = "Sinking"
local HARBOR_MODE = "Harbor" -- M2 runs in Harbor mode only
local CANNON_NAMES = { "CannonPort1", "CannonPort2", "CannonStarboard1", "CannonStarboard2" }
local CARRIAGE_NAME = "Carriage"
local AIM_MOTOR_NAME = "AimMotor"
local HORIZONTAL = Vector3.new(1, 0, 1)
local NORTH = Vector3.new(0, 0, -1)
local TWO_PI = 2 * math.pi
local MIN_FLAT_LENGTH = 1e-3

type AiCannon = {
	model: Model,
	motor: Motor6D,
	baseC0: CFrame, -- recorded at spawn: CannonService.bindShip returns for AI ships
	localX: number, -- which side of the ship it stands on
}

type AiState = {
	ship: Model,
	hullRoot: BasePart,
	route: Content.AiRoute,
	waypointIndex: number,
	approachStartedAt: number,
	entryDone: boolean,
	settling: boolean, -- within Ai.ArriveStuds of P: turning parallel to the target, then anchoring
	lastFireAt: number,
	cannons: { AiCannon },
}

local function remoteEvent(name: string): RemoteEvent
	local folder = ReplicatedStorage:FindFirstChild("Remotes")
	local remote = folder and folder:FindFirstChild(name)
	if remote and remote:IsA("RemoteEvent") then
		return remote
	end
	error("AiShipService: ReplicatedStorage.Remotes." .. name .. " is missing")
end

local Remotes = {
	Ui_Notify = remoteEvent("Ui_Notify"),
}

local AiShipService = {}

local _ai: { [Model]: AiState } = {}
-- A ship the approach timeout replaces: its release schedules no respawn and no PracticeBack.
local _noRespawn: { [Model]: boolean } = {}
local _thinkList: { AiState } = {}
local _warnedShips: { [Model]: boolean } = {}
local _random = Random.new()
local _accumulator = 0
local _initialized = false

local function findPart(parent: Instance, name: string): BasePart?
	local child = parent:FindFirstChild(name)
	if child and child:IsA("BasePart") then
		return child
	end
	return nil
end

local function notify(player: Player, messageId: string)
	local messageIndex = Content.MessageIndex[messageId]
	if messageIndex and player.Parent then
		Remotes.Ui_Notify:FireClient(player, messageIndex)
	end
end

local function numberAttribute(instance: Instance, name: string): number
	local value = instance:GetAttribute(name)
	return if typeof(value) == "number" then value else 0
end

local function flatDistance(a: Vector3, b: Vector3): number
	return ((a - b) * HORIZONTAL).Magnitude
end

local function inSparring(position: Vector3): boolean
	return flatDistance(position, Balance.Sparring.Center) <= Balance.Sparring.RadiusStuds
end

-- Every carrot (a waypoint, the entry point, a side step or the duel point) is clamped to the flat
-- disc of radius Ai.LeashStuds round Sparring.Center, at sea level.
local function leashed(point: Vector3): Vector3
	local center = Balance.Sparring.Center
	local offset = (point - center) * HORIZONTAL
	if offset.Magnitude > Balance.Ai.LeashStuds then
		offset = offset.Unit * Balance.Ai.LeashStuds
	end
	return Vector3.new(center.X + offset.X, Balance.World.SeaLevelY, center.Z + offset.Z)
end

-- Two turn radii at full speed: 2 x Ship.SailSpeeds[max] / rad(Ship.MaxTurnDegPerSec), for a ship
-- that turns Ai.TurnRateScale times faster (ShipController scales every AI ship's turn).
local function turnDiameter(): number
	local shipProps = Balance.Ship
	local maxTurnRad = math.rad(shipProps.MaxTurnDegPerSec) * Balance.Ai.TurnRateScale
	return 2 * shipProps.SailSpeeds[#shipProps.SailSpeeds] / maxTurnRad
end

local function relToDeg(state: AiState, point: Vector3): number
	local bearing = ShipMath.bearingDeg(state.hullRoot.Position, point)
	return ShipMath.relDeg(numberAttribute(state.ship, "HeadingDeg"), bearing)
end

-- A carrot counts once within Ai.ArriveStuds, or once it lies more than Ai.PassedWaypointDeg off
-- the bow within two turn radii (the ship has gone by it and would only circle back).
local function reachedOrPassed(state: AiState, point: Vector3): boolean
	local distance = flatDistance(state.hullRoot.Position, point)
	if distance <= Balance.Ai.ArriveStuds then
		return true
	end
	return distance <= turnDiameter()
		and math.abs(relToDeg(state, point)) > Balance.Ai.PassedWaypointDeg
end

-- Steering by heading: rudder 0 within Ai.SteerCenterDeg, hard over beyond Ai.SteerHardDeg, one
-- notch between.
local function steerTo(state: AiState, carrot: Vector3, sailNotch: number)
	local rel = relToDeg(state, leashed(carrot))
	local magnitude = math.abs(rel)
	local rudder = 0
	if magnitude > Balance.Ai.SteerHardDeg then
		rudder = Balance.Ship.RudderNotchMax * math.sign(rel)
	elseif magnitude > Balance.Ai.SteerCenterDeg then
		rudder = math.sign(rel)
	end
	ShipController.setAiIntent(state.ship, sailNotch, rudder, false)
end

-- A valid target: a player ship whose owner finished the tutorial, anchored, not Sinking, with its
-- HullRoot inside SparringWaters, in Harbor mode.
local function isValidTarget(owner: Player, ship: Model): boolean
	if ShipRegistry.serverMode() ~= HARBOR_MODE or owner.Parent ~= Players then
		return false
	end
	if owner:GetAttribute("TutorialComplete") ~= true then
		return false
	end
	if ship:GetAttribute("AnchorDown") ~= true or ship:GetAttribute("Sinking") == true then
		return false
	end
	local hullRoot = findPart(ship, "HullRoot")
	return hullRoot ~= nil and inSparring(hullRoot.Position)
end

-- The duel target's owner and ship while they are still a valid target.
local function targetOf(state: AiState): (Player?, Model?)
	local userId = state.ship:GetAttribute("DuelTargetUserId")
	if typeof(userId) ~= "number" or userId == 0 then
		return nil, nil
	end
	local owner = Players:GetPlayerByUserId(userId)
	local ship = if owner then ShipRegistry.getShip(owner) else nil
	if owner and ship and isValidTarget(owner, ship) then
		return owner, ship
	end
	return nil, nil
end

-- Another AI ship already duels this player (Ai.MaxShips 2 from M5).
local function claimedByOther(state: AiState, userId: number): boolean
	for ship in _ai do
		if ship ~= state.ship and ship:GetAttribute("DuelTargetUserId") == userId then
			return true
		end
	end
	return false
end

local function nearestTarget(state: AiState): Player?
	local best: Player? = nil
	local bestDistance = math.huge
	for _, player in Players:GetPlayers() do
		local ship = ShipRegistry.getShip(player)
		local hullRoot = if ship then findPart(ship, "HullRoot") else nil
		if
			ship
			and hullRoot
			and isValidTarget(player, ship)
			and not claimedByOther(state, player.UserId)
		then
			local distance = flatDistance(hullRoot.Position, state.hullRoot.Position)
			if distance < bestDistance then
				best = player
				bestDistance = distance
			end
		end
	end
	return best
end

-- The duel point P = the target's HullRoot CFrame * (s x Ai.DuelRangeStuds, 0, 0), with s putting
-- P on the side nearer Sparring.Center (a flat offset, so the hull's roll never flips it; a tie
-- goes to starboard), and the target's flat forward.
local function duelGeometry(targetRoot: BasePart): (Vector3, Vector3, number)
	local frame = targetRoot.CFrame
	local toCenter = (Balance.Sparring.Center - targetRoot.Position) * HORIZONTAL
	local side = if toCenter:Dot(frame.RightVector) >= 0 then 1 else -1
	local duelPoint = leashed((frame * CFrame.new(side * Balance.Ai.DuelRangeStuds, 0, 0)).Position)
	local forward = frame.LookVector * HORIZONTAL
	forward = if forward.Magnitude > MIN_FLAT_LENGTH then forward.Unit else NORTH
	return duelPoint, forward, side
end

-- The entry point E = P +- forward x Ai.DuelLeadStuds: whichever end is nearer the AI and within
-- Ai.LeashStuds of the centre; nil when neither is.
local function entryPoint(duelPoint: Vector3, forward: Vector3, aiPosition: Vector3): Vector3?
	local best: Vector3? = nil
	local bestDistance = math.huge
	for _, direction in { 1, -1 } do
		local candidate = duelPoint + forward * (direction * Balance.Ai.DuelLeadStuds)
		if flatDistance(candidate, Balance.Sparring.Center) <= Balance.Ai.LeashStuds then
			local distance = flatDistance(candidate, aiPosition)
			if distance < bestDistance then
				best = candidate
				bestDistance = distance
			end
		end
	end
	return best
end

local function nearestWaypoint(route: Content.AiRoute, position: Vector3): number
	local best = 1
	local bestDistance = math.huge
	for index, waypoint in route.Waypoints do
		local distance = flatDistance(waypoint, position)
		if distance < bestDistance then
			best = index
			bestDistance = distance
		end
	end
	return best
end

local function backToPatrol(state: AiState)
	local ship = state.ship
	ship:SetAttribute("DuelTargetUserId", 0)
	ship:SetAttribute("Provoked", false)
	ship:SetAttribute("AiState", STATE_PATROL)
	state.entryDone = false
	state.settling = false
	state.waypointIndex = nearestWaypoint(state.route, state.hullRoot.Position)
	ShipController.setAiIntent(ship, Balance.Ai.PatrolSailNotch, 0, false)
end

local function startApproach(state: AiState, userId: number, provoked: boolean, now: number)
	local ship = state.ship
	ship:SetAttribute("DuelTargetUserId", userId)
	ship:SetAttribute("Provoked", provoked)
	ship:SetAttribute("AiState", STATE_APPROACH)
	state.approachStartedAt = now
	state.entryDone = false
	state.settling = false
	state.lastFireAt = now
end

-- Record the cannons and their rest C0s (CannonService.bindShip returns for AI ships).
local function readCannons(ship: Model, hullRoot: BasePart): { AiCannon }
	local cannons: { AiCannon } = {}
	for _, cannonName in CANNON_NAMES do
		local model = ship:FindFirstChild(cannonName)
		local carriage = if model then findPart(model, CARRIAGE_NAME) else nil
		local motor = if carriage then carriage:FindFirstChild(AIM_MOTOR_NAME) else nil
		if model and model:IsA("Model") and motor and motor:IsA("Motor6D") then
			local pivot = VoxelParts.pivotOf(model)
			table.insert(cannons, {
				model = model,
				motor = motor,
				baseC0 = motor.C0,
				localX = hullRoot.CFrame:PointToObjectSpace(pivot.Position).X,
			})
		end
	end
	return cannons
end

-- Spawn one AI ship on the route (at `pivot`, or its first waypoint) and start thinking for it.
local function spawnShip(pivot: CFrame?): Model?
	local route = Content.AiRoutes[ROUTE_ID]
	local ship = ShipRegistry.spawnAi(ROUTE_ID, pivot)
	if ship == nil or route == nil then
		return nil
	end
	local hullRoot = findPart(ship, "HullRoot")
	if hullRoot == nil then
		return nil
	end
	local cannons = readCannons(ship, hullRoot)
	if #cannons < #CANNON_NAMES then
		warn("AiShipService: " .. ship.Name .. " has " .. #cannons .. " complete cannons")
	end
	local state: AiState = {
		ship = ship,
		hullRoot = hullRoot,
		route = route,
		-- Spawned on waypoint 1 facing waypoint 2, or at a duel point.
		waypointIndex = if pivot then nearestWaypoint(route, hullRoot.Position) else 2,
		approachStartedAt = 0,
		entryDone = false,
		settling = false,
		lastFireAt = 0,
		cannons = cannons,
	}
	ship:SetAttribute("DuelTargetUserId", 0)
	ship:SetAttribute("Provoked", false)
	_ai[ship] = state
	ShipController.setAiIntent(ship, Balance.Ai.PatrolSailNotch, 0, false)
	return ship
end

-- A replacement after Ai.RespawnSeconds, if a slot is still free. PracticeBack goes to every
-- player in the fight chain only when a ship really spawned.
local function scheduleRespawn(announce: boolean)
	task.delay(Balance.Ai.RespawnSeconds, function()
		if #ShipRegistry.getAiShips() >= Balance.Ai.MaxShips then
			return
		end
		local ship = spawnShip(nil)
		if ship == nil then
			warn("AiShipService: the practice ship did not respawn")
			return
		end
		if announce then
			for _, player in Players:GetPlayers() do
				if numberAttribute(player, "FightStep") >= 1 then
					notify(player, "PracticeBack")
				end
			end
		end
	end)
end

-- An approach slower than Ai.ApproachTimeoutSeconds: release this ship at once (so its index is
-- free) and spawn a new one at the duel point with the target's heading, straight into Duel with
-- the same target. No 15 s respawn is queued for the old ship and no PracticeBack is sent.
local function respawnAtDuelPoint(state: AiState, targetRoot: BasePart)
	local ship = state.ship
	local duelPoint, forward = duelGeometry(targetRoot)
	local targetUserId = numberAttribute(ship, "DuelTargetUserId")
	local provoked = ship:GetAttribute("Provoked") == true
	_noRespawn[ship] = true
	ShipRegistry.despawnAi(ship)
	_noRespawn[ship] = nil -- the despawn listener has already read it
	local newShip = spawnShip(CFrame.lookAt(duelPoint, duelPoint + forward))
	local newState = if newShip then _ai[newShip] else nil
	if newShip == nil or newState == nil then
		warn("AiShipService: the practice ship could not respawn at the duel point")
		scheduleRespawn(false)
		return
	end
	newShip:SetAttribute("DuelTargetUserId", targetUserId)
	newShip:SetAttribute("Provoked", provoked)
	newShip:SetAttribute("AiState", STATE_DUEL)
	newState.lastFireAt = os.clock()
	ShipController.setAiIntent(newShip, 0, 0, true)
end

-- Fire once at the target: the cannon on the target's side nearest it, aimed (clamped to the
-- cannon's limits) at its HullRoot + Cannon.AimLiftStuds plus a random offset in a flat disc of
-- radius Ai.AimErrorStuds. AimMotor shows the look; the server computes the muzzle.
local function fireAt(state: AiState, targetRoot: BasePart): boolean
	local targetPosition = targetRoot.Position
	local side = math.sign(state.hullRoot.CFrame:PointToObjectSpace(targetPosition).X)
	local best: AiCannon? = nil
	local bestDistance = math.huge
	for _, cannon in state.cannons do
		if side == 0 or math.sign(cannon.localX) == side then
			local distance = (VoxelParts.pivotOf(cannon.model).Position - targetPosition).Magnitude
			if distance < bestDistance then
				best = cannon
				bestDistance = distance
			end
		end
	end
	if best == nil then
		return false
	end
	local cannonProps = Balance.Cannon
	local angle = _random:NextNumber() * TWO_PI
	local radius = Balance.Ai.AimErrorStuds * math.sqrt(_random:NextNumber())
	local aimPoint = targetPosition
		+ Vector3.new(radius * math.cos(angle), cannonProps.AimLiftStuds, radius * math.sin(angle))
	local pivot = VoxelParts.pivotOf(best.model)
	local yaw, pitch =
		CannonMath.aimAt(pivot, aimPoint, cannonProps.BallSpeed, cannonProps.BallGravity)
	if pitch == nil then
		return false -- out of range: hold fire
	end
	yaw = math.clamp(yaw, -cannonProps.YawLimitDeg, cannonProps.YawLimitDeg)
	pitch = math.clamp(pitch, cannonProps.PitchMinDeg, cannonProps.PitchMaxDeg)
	best.motor.C0 = best.baseC0 * CFrame.fromOrientation(math.rad(pitch), math.rad(yaw), 0)
	return ProjectileService.spawn(
		state.ship,
		nil,
		CannonMath.muzzleCFrame(pivot, yaw, pitch),
		cannonProps.BallSpeed,
		Balance.Ai.Damage
	)
end

-- Approach (cycle 9 review round 2): on the far side of the target, alongside its hull (within
-- Ai.CrossClearStuds of its centre fore or aft), a rounding point on the AI's own side past the
-- nearer end, so it never crosses the target's hull; else a side step while the AI lies within
-- Ai.KeepAwayStuds + Ai.SideStepMarginStuds of the target's centre line; else the entry point until
-- reached, passed or Ai.EntryTimeoutSeconds old; then the duel point. Within Ai.ArriveStuds of P it
-- drops sail and turns to within Ai.SettleDeg of the target's heading (either way), so its
-- broadside bears, then anchors and duels.
local function approach(state: AiState, now: number)
	local _, targetShip = targetOf(state)
	local targetRoot = if targetShip then findPart(targetShip, "HullRoot") else nil
	if targetRoot == nil then
		backToPatrol(state)
		return
	end
	if now - state.approachStartedAt > Balance.Ai.ApproachTimeoutSeconds then
		respawnAtDuelPoint(state, targetRoot)
		return
	end
	local ai = Balance.Ai
	local duelPoint, forward, side = duelGeometry(targetRoot)
	local position = state.hullRoot.Position
	if state.settling or flatDistance(position, duelPoint) <= ai.ArriveStuds then
		state.settling = true
		local heading = numberAttribute(state.ship, "HeadingDeg")
		local targetHeading = ShipMath.bearingDeg(Vector3.zero, forward)
		local rel = ShipMath.relDeg(heading, targetHeading)
		local relAstern = ShipMath.relDeg(heading, targetHeading + 180)
		if math.abs(relAstern) < math.abs(rel) then
			rel = relAstern
		end
		if math.abs(rel) <= ai.SettleDeg then
			ShipController.setAiIntent(state.ship, 0, 0, true)
			state.ship:SetAttribute("AiState", STATE_DUEL)
		else
			local rudder = Balance.Ship.RudderNotchMax * math.sign(rel)
			ShipController.setAiIntent(state.ship, 0, rudder, false)
		end
		return
	end
	local aiLocal = targetRoot.CFrame:PointToObjectSpace(position)
	local carrot = duelPoint
	if aiLocal.X * side < 0 and math.abs(aiLocal.Z) < ai.CrossClearStuds then
		local endZ = (if aiLocal.Z >= 0 then 1 else -1) * (ai.CrossClearStuds + ai.ArriveStuds)
		carrot = (targetRoot.CFrame * CFrame.new(-side * ai.DuelRangeStuds, 0, endZ)).Position
	elseif math.abs(aiLocal.X) < ai.KeepAwayStuds + ai.SideStepMarginStuds then
		local stepOut = side * (ai.DuelRangeStuds + ai.KeepAwayStuds)
		carrot = (targetRoot.CFrame * CFrame.new(stepOut, 0, aiLocal.Z)).Position
	elseif not state.entryDone then
		local entry = entryPoint(duelPoint, forward, position)
		if
			entry
			and not reachedOrPassed(state, entry)
			and now - state.approachStartedAt <= ai.EntryTimeoutSeconds
		then
			carrot = entry
		else
			state.entryDone = true
		end
	end
	steerTo(state, carrot, ai.PatrolSailNotch)
end

-- Duel: hold anchored; while Provoked, fire every Ai.FireIntervalSeconds unless the target has
-- Ai.MercyHoles open holes. A target that stops being valid sends the ship back to Patrol.
local function duel(state: AiState, now: number)
	local _, targetShip = targetOf(state)
	local targetRoot = if targetShip then findPart(targetShip, "HullRoot") else nil
	if targetShip == nil or targetRoot == nil then
		backToPatrol(state)
		return
	end
	ShipController.setAiIntent(state.ship, 0, 0, true)
	if state.ship:GetAttribute("Provoked") ~= true then
		return
	end
	if now - state.lastFireAt < Balance.Ai.FireIntervalSeconds then
		return
	end
	if numberAttribute(targetShip, "Holes") >= Balance.Ai.MercyHoles then
		return
	end
	if fireAt(state, targetRoot) then
		state.lastFireAt = now
	end
end

-- Patrol: restore an idle hull, look for the nearest valid target, and sail the route (back to the
-- centre from beyond the leash).
local function patrol(state: AiState, now: number)
	HullService.restoreIfIdle(state.ship)
	local target = nearestTarget(state)
	if target then
		startApproach(state, target.UserId, false, now)
		approach(state, now)
		return
	end
	local position = state.hullRoot.Position
	if flatDistance(position, Balance.Sparring.Center) > Balance.Ai.LeashStuds then
		steerTo(state, Balance.Sparring.Center, Balance.Ai.PatrolSailNotch)
		return
	end
	local waypoints = state.route.Waypoints
	if reachedOrPassed(state, waypoints[state.waypointIndex]) then
		state.waypointIndex = state.waypointIndex % #waypoints + 1
	end
	steerTo(state, waypoints[state.waypointIndex], Balance.Ai.PatrolSailNotch)
end

local function think(state: AiState, now: number)
	local ship = state.ship
	if ship.Parent == nil or ship:GetAttribute("Sinking") == true then
		return
	end
	local aiState = ship:GetAttribute("AiState")
	if aiState == STATE_SINKING then
		return
	elseif aiState == STATE_APPROACH then
		approach(state, now)
	elseif aiState == STATE_DUEL then
		duel(state, now)
	else
		patrol(state, now)
	end
end

local function onHeartbeat(dt: number)
	_accumulator += dt
	if _accumulator < 1 / Balance.Ai.ThinkHz then
		return
	end
	_accumulator = 0
	local now = os.clock()
	-- A snapshot: an approach timeout replaces a ship (and its state) mid-loop.
	table.clear(_thinkList)
	for _, state in _ai do
		table.insert(_thinkList, state)
	end
	for _, state in _thinkList do
		local ship = state.ship
		if _ai[ship] == state then
			local ok, err = pcall(think, state, now)
			if not ok and not _warnedShips[ship] then
				_warnedShips[ship] = true -- one line per ship, never a per-tick flood
				warn("AiShipService: think failed for " .. ship.Name .. ": " .. tostring(err))
			end
		end
	end
end

-- HullService.onHit: only the duel target's owner provokes it; a ball from anyone else counts only
-- for the sink credit (HullService). With no duel target, a hitter whose ship is a valid target
-- becomes the target, provoked.
local function onHit(ship: Model, shooter: Player?, _firingShip: Model)
	local state = _ai[ship]
	if state == nil or shooter == nil or ship:GetAttribute("Sinking") == true then
		return
	end
	local now = os.clock()
	local duelTarget = numberAttribute(ship, "DuelTargetUserId")
	if duelTarget ~= 0 then
		if shooter.UserId == duelTarget and ship:GetAttribute("Provoked") ~= true then
			ship:SetAttribute("Provoked", true)
			state.lastFireAt = now -- the first return shot comes one interval later
		end
		return
	end
	local shooterShip = ShipRegistry.getShip(shooter)
	if
		shooterShip
		and isValidTarget(shooter, shooterShip)
		and not claimedByOther(state, shooter.UserId)
	then
		startApproach(state, shooter.UserId, true, now)
	end
end

local function onSinking(ship: Model)
	if _ai[ship] then
		ship:SetAttribute("AiState", STATE_SINKING)
	end
end

-- Any AI ship released for any reason (a sink or a destroy) respawns after Ai.RespawnSeconds,
-- unless the approach timeout is replacing it.
local function onShipDespawning(ship: Model)
	if ship:GetAttribute("OwnerUserId") ~= 0 then
		return
	end
	_ai[ship] = nil
	_warnedShips[ship] = nil
	if _noRespawn[ship] then
		_noRespawn[ship] = nil
		return
	end
	scheduleRespawn(true)
end

-- The player is leaving: an AI duelling their ship goes back to Patrol. A Sinking AI only drops
-- the target: its settle ends in despawnAi, so it keeps AiState Sinking and its halted notches.
function AiShipService.clear(player: Player)
	for ship, state in _ai do
		if ship:GetAttribute("DuelTargetUserId") == player.UserId then
			if ship:GetAttribute("Sinking") == true then
				ship:SetAttribute("DuelTargetUserId", 0)
				ship:SetAttribute("Provoked", false)
			else
				backToPatrol(state)
			end
		end
	end
end

function AiShipService.init()
	if _initialized then
		return
	end
	_initialized = true
	if Content.AiRoutes[ROUTE_ID] == nil then
		warn("AiShipService: Content.AiRoutes has no " .. ROUTE_ID .. " row; no practice ship")
		return
	end
	ShipRegistry.onShipDespawning(onShipDespawning)
	HullService.onHit(onHit)
	HullService.onSinking(onSinking)
	RunService.Heartbeat:Connect(onHeartbeat)
	-- After every init: the practice ships spawn in a deferred thread. [cycle 14, M5a] Harbor mode
	-- only: an open-sea server has no practice ship (the fight chain belongs to a harbor).
	task.defer(function()
		if ShipRegistry.serverMode() ~= HARBOR_MODE then
			return
		end
		for _ = 1, Balance.Ai.MaxShips do
			if spawnShip(nil) == nil then
				warn("AiShipService: the practice ship did not spawn")
			end
		end
	end)
end

return table.freeze(AiShipService)
