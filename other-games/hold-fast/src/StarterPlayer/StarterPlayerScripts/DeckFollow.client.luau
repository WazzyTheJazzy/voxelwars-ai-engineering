--!strict
-- DeckFollow: two jobs for the local character, the local collision group and the IdleLock.
-- Local collision (bug #14), in every FollowMode: the server puts every character part in
-- Characters, which never collides with Ships, so a copy that trails a moving deck cannot shove a
-- hull. This client moves only its own character's parts to LocalCharacter, which keeps every
-- default and collides with ships, so the deck stays solid for the player who walks it. Each part
-- re-asserts the group when it changes, because the server's write can arrive after this one.
-- The IdleLock, the assist for standing on a moving deck:
-- The engine's moving-platform support carries walking characters; this stops the slow slide while
-- the character stands still. Each PreSimulation, while Deck.FollowMode is "IdleLock", the Humanoid
-- is alive, unseated and on a floor, a ray straight down finds the deck. The lock is stored and
-- compared by ship (VoxelParts.shipOf), never by the hit part, and relative to its HullRoot.
-- Walking is input (MoveDirection) or an active walk-to: a Humanoid:MoveTo goal from the server,
-- the character_navigation tool or ClickToMove, none of which sets MoveDirection. The lock is taken
-- only while the character stands (Running, RunningNoPhysics or Landed) and its root has settled
-- on the deck (vertical speed relative to it under Deck.SettledSpeed). It corrects horizontal drift
-- only, in the deck's X and Z: the deck-local height and the vertical velocity stay with physics,
-- so a character always lands.
-- A miss, a non-ship floor, walking, sitting, jumping, falling or dying clears the lock.
-- "Engine" (any other FollowMode) turns the assist off; the local collision stays. It only moves
-- the local character, which its player owns once HelmService hands the root back after the helm.
-- M2 (cycle 9): the lock clears on a Sinking ship. The down-ray runs in LocalCharacter, the group
-- this character is in, so it only ever finds a deck the character can stand on: never a
-- practice ship's (AiShips) passing through your hull, nor a settling hull's (SinkingShips).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Balance =
	require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("Balance"))
local VoxelParts = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("VoxelParts"))

local IDLE_LOCK_MODE = "IdleLock"
local LOCAL_CHARACTER_COLLISION_GROUP = "LocalCharacter" -- registered by the server (Main)
local DOWN = Vector3.new(0, -1, 0)
-- The engine drops a Humanoid:MoveTo goal after 8 s unless it is re-issued. This is an engine fact,
-- not a tunable; a re-issue that sets WalkToPoint or WalkToPart again restarts this window too.
local MOVE_TO_TIMEOUT_SECONDS = 8
-- The states of a character standing on a deck. Every other state (Freefall, Jumping, FallingDown,
-- Seated, Climbing, Swimming, Ragdoll and the rest) clears the lock.
local STANDING_STATES: { [Enum.HumanoidStateType]: boolean } = {
	[Enum.HumanoidStateType.Running] = true,
	[Enum.HumanoidStateType.RunningNoPhysics] = true,
	[Enum.HumanoidStateType.Landed] = true,
}

local localPlayer = Players.LocalPlayer

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.RespectCanCollide = true -- sails, anchors and non-colliding decor never count as deck
-- [M2] Only what this character collides with: Ships and the world, never AiShips or SinkingShips.
rayParams.CollisionGroup = LOCAL_CHARACTER_COLLISION_GROUP

local _lockShip: Model? = nil
local _lockOffset: CFrame? = nil -- the root's CFrame in the locked ship's HullRoot space

-- Walk-to tracking for the local character's Humanoid.
local _frame = 0 -- PreSimulation steps so far
local _watchedHumanoid: Humanoid? = nil
local _humanoidConnections: { RBXScriptConnection } = {}
local _walkToChangedAt = -math.huge -- os.clock() of the last WalkToPoint or WalkToPart change
local _walkToChangedFrame = -1
local _walkToFinished = true

local function clearLock()
	_lockShip = nil
	_lockOffset = nil
end

-- The live Humanoid and root of the local character, or nil while either is missing.
local function characterParts(): (Humanoid?, BasePart?)
	local character = localPlayer.Character
	if character == nil then
		return nil, nil
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild("HumanoidRootPart")
	if humanoid and humanoid.Health > 0 and root and root:IsA("BasePart") then
		return humanoid, root
	end
	return nil, nil
end

-- The ship under a hit part and its HullRoot. The hit is usually a Part nested in HullBody,
-- Quarterdeck or QuarterdeckRamp, which carry no tag, so shipOf walks up to the Ship Model.
local function deckOf(hit: Instance): (Model?, BasePart?)
	local ship = VoxelParts.shipOf(hit)
	if ship == nil then
		return nil, nil
	end
	local hullRoot = ship:FindFirstChild("HullRoot")
	if hullRoot and hullRoot:IsA("BasePart") then
		return ship, hullRoot
	end
	return nil, nil
end

-- A MoveTo goal replicates from the server or is set on this client by ClickToMove; either way
-- WalkToPoint or WalkToPart changes, and a new walk starts.
local function onWalkToChanged()
	_walkToChangedAt = os.clock()
	_walkToChangedFrame = _frame
	_walkToFinished = false
end

-- ClickToMove issues its next waypoint from this same event. If that MoveTo already landed in this
-- frame, the finish belongs to the previous waypoint and the new walk stays active.
local function onMoveToFinished(_reached: boolean)
	if _walkToChangedFrame ~= _frame then
		_walkToFinished = true
	end
end

local function unwatchHumanoid()
	for _, connection in _humanoidConnections do
		connection:Disconnect()
	end
	table.clear(_humanoidConnections)
	_watchedHumanoid = nil
	_walkToChangedAt = -math.huge
	_walkToFinished = true
end

-- Connects the walk-to signals of the character's Humanoid once; a new character brings a new one.
local function watchHumanoid(humanoid: Humanoid)
	if _watchedHumanoid == humanoid then
		return
	end
	unwatchHumanoid()
	_watchedHumanoid = humanoid
	local walkToPointChanged = humanoid:GetPropertyChangedSignal("WalkToPoint")
	local walkToPartChanged = humanoid:GetPropertyChangedSignal("WalkToPart")
	table.insert(_humanoidConnections, walkToPointChanged:Connect(onWalkToChanged))
	table.insert(_humanoidConnections, walkToPartChanged:Connect(onWalkToChanged))
	table.insert(_humanoidConnections, humanoid.MoveToFinished:Connect(onMoveToFinished))
end

-- True while a MoveTo goal is being walked to: set within the engine's window and not finished, and
-- either more than Deck.WalkToArriveStuds away horizontally or, inside that radius, the root still
-- crossing the deck. The engine may stop closer than the radius; locking before it stops would pin
-- the character short of its goal.
local function walkToActive(humanoid: Humanoid, root: BasePart, relativeVelocity: Vector3): boolean
	if _walkToFinished or os.clock() - _walkToChangedAt >= MOVE_TO_TIMEOUT_SECONDS then
		return false
	end
	local deckConfig = Balance.Deck
	local walkToPart = humanoid.WalkToPart
	local walkToPoint = humanoid.WalkToPoint
	-- With a WalkToPart, WalkToPoint is held in that part's space, so the goal moves with the ship.
	local goal = if walkToPart then walkToPart.CFrame * walkToPoint else walkToPoint
	local toGoal = goal - root.Position
	if Vector2.new(toGoal.X, toGoal.Z).Magnitude > deckConfig.WalkToArriveStuds then
		return true
	end
	return Vector2.new(relativeVelocity.X, relativeVelocity.Z).Magnitude >= deckConfig.SettledSpeed
end

local function step()
	_frame += 1
	local deckConfig = Balance.Deck
	if deckConfig.FollowMode ~= IDLE_LOCK_MODE then
		clearLock()
		return
	end
	local humanoid, root = characterParts()
	if humanoid == nil or root == nil then
		clearLock()
		return
	end
	watchHumanoid(humanoid)
	if humanoid.SeatPart ~= nil or humanoid.FloorMaterial == Enum.Material.Air then
		clearLock()
		return
	end
	if not STANDING_STATES[humanoid:GetState()] then
		clearLock() -- falling, jumping, climbing or seated: never hold a character off the deck
		return
	end
	if humanoid.MoveDirection.Magnitude >= deckConfig.IdleMoveThreshold then
		clearLock() -- walking by input: the engine's platform support carries the character
		return
	end
	local result = workspace:Raycast(root.Position, DOWN * deckConfig.GroundRayLength, rayParams)
	if result == nil then
		clearLock() -- a deck edge while FloorMaterial is still not Air
		return
	end
	local ship, hullRoot = deckOf(result.Instance)
	if ship == nil or hullRoot == nil then
		clearLock()
		return
	end
	if ship:GetAttribute("Sinking") == true then
		clearLock() -- [M2] a settling hull no longer holds anyone: let the character drop
		return
	end
	local rootVelocity = root.AssemblyLinearVelocity
	local deckVelocity = hullRoot:GetVelocityAtPosition(root.Position)
	local relativeVelocity = rootVelocity - deckVelocity
	if math.abs(relativeVelocity.Y) >= deckConfig.SettledSpeed then
		clearLock() -- still landing: gravity settles the root before any lock
		return
	end
	if walkToActive(humanoid, root, relativeVelocity) then
		clearLock() -- walking to a MoveTo goal: the engine's platform support carries the character
		return
	end
	local offset = _lockOffset
	local current = hullRoot.CFrame:ToObjectSpace(root.CFrame)
	if _lockShip ~= ship or offset == nil then
		_lockShip = ship
		_lockOffset = current
		return
	end
	-- Drift is horizontal, in the deck's own X and Z; the deck-local height belongs to physics.
	local drift = Vector2.new(offset.X - current.X, offset.Z - current.Z).Magnitude
	if drift >= deckConfig.MaxSnapStuds then
		-- Pushed or carried too far to snap back: never teleport far; re-lock where it now stands.
		_lockOffset = current
	elseif drift > deckConfig.DriftToleranceStuds then
		-- Back to the locked X, Z and heading at the current deck height, moving with the deck
		-- horizontally while the root keeps its own vertical speed.
		root.CFrame = hullRoot.CFrame * CFrame.new(offset.X, current.Y, offset.Z) * offset.Rotation
		root.AssemblyLinearVelocity = Vector3.new(deckVelocity.X, rootVelocity.Y, deckVelocity.Z)
	end
end

-- Local collision: each watched part of the local character, and the character's own signals.
local _groupConnections: { [BasePart]: RBXScriptConnection } = {}
local _characterGroupConnections: { RBXScriptConnection } = {}

local function assertLocalGroup(part: BasePart)
	if part.CollisionGroup ~= LOCAL_CHARACTER_COLLISION_GROUP then
		part.CollisionGroup = LOCAL_CHARACTER_COLLISION_GROUP
	end
end

local function watchPartGroup(instance: Instance)
	if not instance:IsA("BasePart") then
		return
	end
	local part: BasePart = instance
	if _groupConnections[part] then
		return
	end
	assertLocalGroup(part)
	_groupConnections[part] = part:GetPropertyChangedSignal("CollisionGroup"):Connect(function()
		assertLocalGroup(part)
	end)
end

local function unwatchPartGroup(instance: Instance)
	if not instance:IsA("BasePart") then
		return
	end
	local part: BasePart = instance
	local connection = _groupConnections[part]
	if connection then
		connection:Disconnect()
		_groupConnections[part] = nil
	end
end

local function unwatchLocalGroup()
	for _, connection in _groupConnections do
		connection:Disconnect()
	end
	table.clear(_groupConnections)
	for _, connection in _characterGroupConnections do
		connection:Disconnect()
	end
	table.clear(_characterGroupConnections)
end

-- Every BasePart of the local character joins LocalCharacter, now and as parts are added.
local function watchLocalGroup(character: Model)
	unwatchLocalGroup()
	for _, descendant in character:GetDescendants() do
		watchPartGroup(descendant)
	end
	table.insert(_characterGroupConnections, character.DescendantAdded:Connect(watchPartGroup))
	table.insert(_characterGroupConnections, character.DescendantRemoving:Connect(unwatchPartGroup))
end

local function onCharacterAdded(character: Model)
	watchLocalGroup(character)
	clearLock()
	unwatchHumanoid()
	rayParams.FilterDescendantsInstances = { character }
end

localPlayer.CharacterAdded:Connect(onCharacterAdded)
local currentCharacter = localPlayer.Character
if currentCharacter then
	onCharacterAdded(currentCharacter)
end
RunService.PreSimulation:Connect(step)
