--!strict
-- ShipController: authoritative ship motion. One unanchored, server-owned assembly per ship, driven
-- by three constraints on HullRoot.DriveAttachment (Drive, SeaHold, Attitude) from notch state the
-- server owns. The client only ever sends a command index (HelmService validates it first).
-- Writes the ship attributes SailNotch, RudderNotch, AnchorDown, Speed, HeadingDeg and [cycle 14]
-- InSafeZone (player ships, OpenSea only), and the Workspace.Ships attribute AttachedShips [M2].
-- [M2] AiShipService steers AI ships through setAiIntent; HullService halts a Sinking ship and
-- rides its hull down through setRideOffset, so ShipController stays SeaHold's only writer.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local ShipMath = require(ReplicatedStorage.Shared.ShipMath)
local BoardingService = require(script.Parent.BoardingService)
local ShipRegistry = require(script.Parent.ShipRegistry)

local OPEN_SEA_MODE = "OpenSea"
local DYNAMIC_MOTION = "Dynamic"
local SHIPS_FOLDER_NAME = "Ships"
local ATTACHED_SHIPS_ATTRIBUTE = "AttachedShips"
local TWO_PI = 2 * math.pi
local HORIZONTAL = Vector3.new(1, 0, 1)

type ShipState = {
	ship: Model,
	hullRoot: BasePart,
	drive: LinearVelocity,
	seaHold: AlignPosition,
	attitude: AlignOrientation,
	isPlayerShip: boolean,
	rideOffset: number, -- [M2] studs below the ride height (HullService's water and settle)
	halted: boolean, -- [M2] a Sinking ship: no speed and no turn, whatever the notches
	sailNotch: number,
	rudderNotch: number,
	anchorDown: boolean,
	raising: boolean,
	anchorBusyUntil: number,
	speed: number,
	heading: number,
	emptySince: number?,
	lastPublish: number,
	warned: boolean,
}

type CommandHandler = (state: ShipState, now: number) -> (boolean, string?)

local ShipController = {}

local _states: { [Model]: ShipState } = {}
local _attachedCount = 0
local _initialized = false

local function findPart(parent: Instance, name: string): BasePart?
	local child = parent:FindFirstChild(name)
	if child and child:IsA("BasePart") then
		return child
	end
	return nil
end

local function findAttachment(parent: Instance, name: string): Attachment?
	local child = parent:FindFirstChild(name)
	if child and child:IsA("Attachment") then
		return child
	end
	return nil
end

local function currentBounds(): typeof(Balance.World.HarborBounds)
	if ShipRegistry.serverMode() == OPEN_SEA_MODE then
		return Balance.World.OpenSeaBounds
	end
	return Balance.World.HarborBounds
end

-- Outside the box, or beyond the cove arms (|x| > ArmSpanX) south of OutsideArmsMaxZ.
local function isOutOfBounds(position: Vector3, bounds: typeof(Balance.World.HarborBounds)): boolean
	return position.X < bounds.MinX
		or position.X > bounds.MaxX
		or position.Z < bounds.MinZ
		or position.Z > bounds.MaxZ
		or (math.abs(position.X) > bounds.ArmSpanX and position.Z > bounds.OutsideArmsMaxZ)
end

local function publishNotches(state: ShipState)
	local ship = state.ship
	ship:SetAttribute("SailNotch", state.sailNotch)
	ship:SetAttribute("RudderNotch", state.rudderNotch)
	ship:SetAttribute("AnchorDown", state.anchorDown)
end

-- [M2] The attached-ship count on Workspace.Ships, written on every attach and detach: a require
-- from execute_luau runs in the MCP's own VM, so the playtester's leak check reads this, never count().
local function publishAttachedCount()
	local shipsFolder = workspace:FindFirstChild(SHIPS_FOLDER_NAME)
	if shipsFolder then
		shipsFolder:SetAttribute(ATTACHED_SHIPS_ATTRIBUTE, _attachedCount)
	end
end

-- Speed is measured, never the commanded speed (bug #13): the horizontal speed of HullRoot's
-- assembly, so a pinned ship (on a pier or the shore; [cycle 14] course buoys no longer collide)
-- reads 0 and the HUD, the wake and the tutorial see the stop.
local function publishMotion(state: ShipState)
	local velocity = state.hullRoot.AssemblyLinearVelocity
	state.ship:SetAttribute("Speed", (velocity * HORIZONTAL).Magnitude)
	state.ship:SetAttribute("HeadingDeg", math.deg(state.heading))
	-- [cycle 14, M5a] Open sea only: whether a player ship's HullRoot is inside a SafeZone. The
	-- HUD's cannon filter reads it; CannonService checks ShipRegistry.inSafeZone itself, fresh.
	if state.isPlayerShip and ShipRegistry.serverMode() == OPEN_SEA_MODE then
		state.ship:SetAttribute("InSafeZone", ShipRegistry.inSafeZone(state.hullRoot.Position))
	end
end

local _commandHandlers: { [string]: CommandHandler } = {
	SailUp = function(state: ShipState): (boolean, string?)
		if state.sailNotch >= #Balance.Ship.SailSpeeds - 1 then
			return false, nil
		end
		state.sailNotch += 1
		publishNotches(state)
		return true, nil
	end,
	SailDown = function(state: ShipState): (boolean, string?)
		if state.sailNotch <= 0 then
			return false, nil
		end
		state.sailNotch -= 1
		publishNotches(state)
		return true, nil
	end,
	RudderLeft = function(state: ShipState): (boolean, string?)
		if state.rudderNotch <= -Balance.Ship.RudderNotchMax then
			return false, nil
		end
		state.rudderNotch -= 1
		publishNotches(state)
		return true, nil
	end,
	RudderRight = function(state: ShipState): (boolean, string?)
		if state.rudderNotch >= Balance.Ship.RudderNotchMax then
			return false, nil
		end
		state.rudderNotch += 1
		publishNotches(state)
		return true, nil
	end,
	RudderCenter = function(state: ShipState): (boolean, string?)
		state.rudderNotch = 0
		publishNotches(state)
		return true, nil
	end,
	-- Dropping is instant. Raising takes Anchor.RaiseSeconds; toggles are ignored meanwhile.
	AnchorToggle = function(state: ShipState, now: number): (boolean, string?)
		if state.anchorBusyUntil > now then
			return false, nil
		end
		if state.anchorDown then
			state.raising = true
			state.anchorBusyUntil = now + Balance.Anchor.RaiseSeconds
			return true, "AnchorRaising"
		end
		state.anchorDown = true
		publishNotches(state)
		return true, nil
	end,
}

local function stepShip(
	state: ShipState,
	dt: number,
	now: number,
	bounds: typeof(Balance.World.HarborBounds)
)
	local shipProps = Balance.Ship
	local sailSpeeds = shipProps.SailSpeeds

	if state.raising and now >= state.anchorBusyUntil then
		state.raising = false
		state.anchorDown = false
		publishNotches(state)
	end

	-- 1. Target speed. StopWhenEmpty: player ships only; AiShipService [M2] stops its own ships.
	-- A halted ship [M2] stops like an anchored one, whatever its notches.
	local stopped = state.anchorDown or state.halted
	local target = if stopped then 0 else sailSpeeds[state.sailNotch + 1]
	if state.isPlayerShip and shipProps.StopWhenEmpty then
		if BoardingService.countAboard(state.ship) == 0 then
			local since = state.emptySince or now
			state.emptySince = since
			if now - since > shipProps.EmptyGraceSeconds then
				target = 0
			end
		else
			state.emptySince = nil
		end
	end

	-- 2. Speed toward target.
	if state.speed < target then
		state.speed = math.min(target, state.speed + shipProps.Acceleration * dt)
	else
		local deceleration = if stopped then Balance.Anchor.Deceleration else shipProps.Deceleration
		state.speed = math.max(target, state.speed - deceleration * dt)
	end

	-- 3. Turn from the rudder (none while anchored or halted). [M2] An AI ship turns
	-- Ai.TurnRateScale times faster (cycle 9 review round 2).
	local maxTurn = math.rad(shipProps.MaxTurnDegPerSec)
	local turnScale = if state.isPlayerShip then 1 else Balance.Ai.TurnRateScale
	local turn = if stopped
		then 0
		else ShipMath.turnRate(state.rudderNotch, state.speed) * turnScale

	-- 4. Out of bounds: steer toward (0,0,0) at the ship's maximum rate (an AI ship's is turnScale
	-- times a player ship's, as in step 3) and cap the speed.
	local position = state.hullRoot.Position
	if not stopped and isOutOfBounds(position, bounds) then
		local homeBearing = ShipMath.bearingDeg(position, Vector3.zero)
		local offset = math.rad(ShipMath.relDeg(math.deg(state.heading), homeBearing))
		local maxHomeTurn = maxTurn * turnScale
		turn = math.clamp(offset / dt, -maxHomeTurn, maxHomeTurn)
		state.speed = math.min(state.speed, Balance.World.OutOfBoundsMaxSpeed)
	end
	state.heading = (state.heading + turn * dt) % TWO_PI

	-- 5. Horizontal velocity along the heading.
	local heading = state.heading
	state.drive.PlaneVelocity =
		Vector2.new(math.sin(heading) * state.speed, -math.cos(heading) * state.speed)

	-- 6. Heading plus a slow swell and a lean into turns.
	local swellPhase = TWO_PI * now / shipProps.RockPeriodSeconds
	local roll = math.rad(shipProps.RollAmplitudeDeg) * math.sin(swellPhase)
		- math.rad(shipProps.BankPerTurnDeg) * math.clamp(turn / maxTurn, -1, 1)
	local pitch = math.rad(shipProps.PitchAmplitudeDeg) * math.cos(swellPhase)
	state.attitude.CFrame = CFrame.Angles(0, -heading, 0) * CFrame.Angles(pitch, 0, roll)

	-- 7. Replicate Speed and HeadingDeg at Ship.AttributeHz only.
	if now - state.lastPublish >= 1 / shipProps.AttributeHz then
		state.lastPublish = now
		publishMotion(state)
	end
end

local function onHeartbeat(dt: number)
	if dt <= 0 then
		return
	end
	local now = os.clock()
	local bounds = currentBounds()
	for ship, state in _states do
		local ok, err = pcall(stepShip, state, dt, now, bounds)
		if not ok and not state.warned then
			state.warned = true -- one line per ship, never a per-frame flood
			warn("ShipController: step failed for " .. ship.Name .. ": " .. tostring(err))
		end
	end
end

-- Create the Drive, SeaHold and Attitude constraints and start driving the ship.
function ShipController.attach(ship: Model, headingRad: number)
	local hullRoot = findPart(ship, "HullRoot")
	if not hullRoot then
		error("ShipController.attach: " .. ship.Name .. " has no HullRoot Part")
	end
	local driveAttachment = findAttachment(hullRoot, "DriveAttachment")
	if not driveAttachment then
		error("ShipController.attach: " .. ship.Name .. " has no HullRoot.DriveAttachment")
	end
	local shipProps = Balance.Ship
	local heading = headingRad % TWO_PI

	local drive = Instance.new("LinearVelocity")
	drive.Name = "Drive"
	drive.Attachment0 = driveAttachment
	drive.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
	drive.RelativeTo = Enum.ActuatorRelativeTo.World
	drive.PrimaryTangentAxis = Vector3.xAxis
	drive.SecondaryTangentAxis = Vector3.zAxis
	drive.ForceLimitMode = Enum.ForceLimitMode.Magnitude
	drive.MaxForce = shipProps.DriveMaxForce
	drive.PlaneVelocity = Vector2.zero
	drive.Parent = hullRoot

	local seaHold = Instance.new("AlignPosition")
	seaHold.Name = "SeaHold"
	seaHold.Mode = Enum.PositionAlignmentMode.OneAttachment
	seaHold.Attachment0 = driveAttachment
	seaHold.ForceLimitMode = Enum.ForceLimitMode.PerAxis
	seaHold.ForceRelativeTo = Enum.ActuatorRelativeTo.World
	seaHold.MaxAxesForce = Vector3.new(0, shipProps.HoldForceY, 0)
	seaHold.Responsiveness = shipProps.HoldResponsiveness
	seaHold.Position = Vector3.new(
		hullRoot.Position.X,
		Balance.World.SeaLevelY + shipProps.RideHeight,
		hullRoot.Position.Z
	)
	seaHold.Parent = hullRoot

	local attitude = Instance.new("AlignOrientation")
	attitude.Name = "Attitude"
	attitude.Mode = Enum.OrientationAlignmentMode.OneAttachment
	attitude.Attachment0 = driveAttachment
	attitude.MaxTorque = shipProps.AttitudeMaxTorque
	attitude.Responsiveness = shipProps.AttitudeResponsiveness
	attitude.CFrame = CFrame.Angles(0, -heading, 0)
	attitude.Parent = hullRoot

	local state: ShipState = {
		ship = ship,
		hullRoot = hullRoot,
		drive = drive,
		seaHold = seaHold,
		attitude = attitude,
		isPlayerShip = ship:GetAttribute("OwnerUserId") ~= 0,
		rideOffset = 0,
		halted = false,
		sailNotch = 0,
		rudderNotch = 0,
		anchorDown = true,
		raising = false,
		anchorBusyUntil = 0,
		speed = 0,
		heading = heading,
		emptySince = nil,
		lastPublish = 0,
		warned = false,
	}
	if _states[ship] == nil then
		_attachedCount += 1
	end
	_states[ship] = state
	publishNotches(state)
	publishMotion(state)
	publishAttachedCount()
end

function ShipController.detach(ship: Model)
	if _states[ship] ~= nil then
		_states[ship] = nil
		_attachedCount -= 1
		publishAttachedCount()
	end
end

-- [M2] The number of attached ships (also on Workspace.Ships as AttachedShips).
function ShipController.count(): number
	return _attachedCount
end

-- [M2] AiShipService's only way to steer: AI ships only (a player ship is ignored). Clamps like
-- applyCommand, drops and raises the anchor at once (no Anchor.RaiseSeconds) and publishes the
-- notches when they change.
function ShipController.setAiIntent(
	ship: Model,
	sailNotch: number,
	rudderNotch: number,
	anchorDown: boolean
)
	local state = _states[ship]
	if state == nil or state.isPlayerShip then
		return
	end
	local rudderMax = Balance.Ship.RudderNotchMax
	local sail = math.clamp(math.floor(sailNotch), 0, #Balance.Ship.SailSpeeds - 1)
	local rudder = math.clamp(math.floor(rudderNotch), -rudderMax, rudderMax)
	state.raising = false
	state.anchorBusyUntil = 0
	if state.sailNotch ~= sail or state.rudderNotch ~= rudder or state.anchorDown ~= anchorDown then
		state.sailNotch = sail
		state.rudderNotch = rudder
		state.anchorDown = anchorDown
		publishNotches(state)
	end
end

-- [M2] While halted, the target speed is 0 (Anchor.Deceleration) and the turn is 0, whatever the
-- notches. HullService halts a Sinking ship.
function ShipController.setHalted(ship: Model, halted: boolean)
	local state = _states[ship]
	if state then
		state.halted = halted
	end
end

-- [M2] Ride the hull dy studs below its ride height; only SeaHold's Y acts. HullService's water
-- and its sink settle call this, so ShipController stays SeaHold's only writer.
function ShipController.setRideOffset(ship: Model, dy: number)
	local state = _states[ship]
	if state == nil or state.rideOffset == dy then
		return
	end
	state.rideOffset = dy
	local current = state.seaHold.Position
	state.seaHold.Position =
		Vector3.new(current.X, Balance.World.SeaLevelY + Balance.Ship.RideHeight - dy, current.Z)
end

-- Apply one Content.HelmCommands row (LeaveHelm is HelmService's). Returns whether the command
-- changed anything, and a Content.Messages Id to show the helmsman ("AnchorRaising"), if any.
function ShipController.applyCommand(ship: Model, commandIndex: number): (boolean, string?)
	local state = _states[ship]
	local row = Content.HelmCommands[commandIndex]
	if state == nil or row == nil then
		return false, nil
	end
	local handler = _commandHandlers[row.Id]
	if handler == nil then
		return false, nil
	end
	return handler(state, os.clock())
end

-- Re-assert server ownership of the ship assembly (and turn auto-ownership off). HelmService calls
-- it after every Sit, and SeatStation after every cannon Sit [M2], because a seated occupant would
-- otherwise take the whole ship.
function ShipController.setNetworkOwnerCheck(ship: Model)
	local state = _states[ship]
	local hullRoot = if state then state.hullRoot else findPart(ship, "HullRoot")
	if hullRoot and hullRoot:IsDescendantOf(workspace) and not hullRoot.Anchored then
		local ok, err = pcall(hullRoot.SetNetworkOwner, hullRoot, nil)
		if not ok then
			warn(
				"ShipController: SetNetworkOwner(nil) failed on "
					.. ship.Name
					.. ": "
					.. tostring(err)
			)
		end
	end
end

function ShipController.init()
	if _initialized then
		return
	end
	_initialized = true
	if Balance.Ship.MotionMode ~= DYNAMIC_MOTION then
		warn(
			"ShipController: Ship.MotionMode '"
				.. Balance.Ship.MotionMode
				.. "' is not built in M1; using Dynamic"
		)
	end
	for _, row in Content.HelmCommands do
		if _commandHandlers[row.Id] == nil and row.Id ~= "LeaveHelm" then
			warn("ShipController: no handler for HelmCommands row " .. row.Id)
		end
	end
	ShipRegistry.onShipSpawned(ShipController.attach)
	ShipRegistry.onShipDespawning(ShipController.detach)
	RunService.Heartbeat:Connect(onHeartbeat)
end

return table.freeze(ShipController)
