--!strict
-- CannonService: the four deck cannons of a player ship. CannonPrompt seats the owner through
-- SeatStation (the helm's seat protocol), Cannon_Command aims, fires and leaves, and the server
-- computes every muzzle and ball: the client sends only an index into Content.CannonCommands.
-- Cannons load on sitting and after each reload, and only inside the cannon zone (inCannonZone:
-- SparringWaters in Harbor mode, [cycle 14] outside every SafeZone in OpenSea mode), only after
-- the tutorial, and never on a Sinking ship.
-- Writes the player attribute AtCannon and the cannon attributes Loaded, AimYawDeg, AimPitchDeg
-- and Gunner. AI ships are not bound here: AiShipService aims and fires their cannons itself.
-- [cycle 19, M5d1] CannonPrompt and Cannon_Command ask CrewService.canCommand Cannon; a member who leaves a crew
-- lets go of its cannons (onMemberLeft, never placed).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local CannonMath = require(ReplicatedStorage.Shared.CannonMath)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local VoxelParts = require(ReplicatedStorage.Shared.VoxelParts)
local BoardingService = require(script.Parent.BoardingService)
local CrewService = require(script.Parent.CrewService) -- [cycle 19]
local HullService = require(script.Parent.HullService)
local ProjectileService = require(script.Parent.ProjectileService)
local RateLimiter = require(script.Parent.RateLimiter)
local SeatStation = require(script.Parent.SeatStation)
local ShipRegistry = require(script.Parent.ShipRegistry)

-- The Sloop's cannon Models (World Layout: CannonPort1/2 at x -8, CannonStarboard1/2 at x +8).
local CANNON_NAMES = { "CannonPort1", "CannonPort2", "CannonStarboard1", "CannonStarboard2" }
local CARRIAGE_NAME = "Carriage"
local AIM_MOTOR_NAME = "AimMotor"
local CANNON_SEAT_NAME = "CannonSeat"
local CANNON_PROMPT_NAME = "CannonPrompt"
-- Rate-limit keys, one per Cannon_Command kind (Balance.RemoteCooldowns), and the prompt's.
local AIM_KEY = "Cannon_Aim"
local FIRE_KEY = "Cannon_Fire"
local LEAVE_KEY = "Cannon_Leave"
local PROMPT_KEY = "CannonPrompt"
local HORIZONTAL = Vector3.new(1, 0, 1)
local OPEN_SEA_MODE = "OpenSea"

type CannonState = {
	ship: Model,
	cannon: Model,
	seat: Seat,
	motor: Motor6D,
	baseC0: CFrame,
	yaw: number,
	pitch: number,
	readyAt: number, -- os.clock() before which this cannon cannot fire (its reload)
}

type CommandHandler = (player: Player, state: CannonState) -> ()

local function remoteEvent(name: string): RemoteEvent
	local folder = ReplicatedStorage:FindFirstChild("Remotes")
	local remote = folder and folder:FindFirstChild(name)
	if remote and remote:IsA("RemoteEvent") then
		return remote
	end
	error("CannonService: ReplicatedStorage.Remotes." .. name .. " is missing")
end

local Remotes = {
	Cannon_Command = remoteEvent("Cannon_Command"),
}

local CannonService = {}

local _cannons: { [Seat]: CannonState } = {} -- the bound CannonSeats
local _shipCannons: { [Model]: { CannonState } } = {}
local _shipConnections: { [Model]: { RBXScriptConnection } } = {}
local _claimToken: { [Seat]: number } = {}
local _readyAt: { [Player]: number } = {} -- the gunner's own reload, whichever cannon they man
local _initialized = false

local function findPart(parent: Instance, name: string): BasePart?
	local child = parent:FindFirstChild(name)
	if child and child:IsA("BasePart") then
		return child
	end
	return nil
end

-- The ship's HullRoot within Sparring.RadiusStuds (flat) of Sparring.Center: the Harbor-mode
-- cannon zone (inCannonZone). No cannon fire over the berths where new players spawn.
local function inSparring(ship: Model): boolean
	local hullRoot = findPart(ship, "HullRoot")
	if hullRoot == nil then
		return false
	end
	local offset = (hullRoot.Position - Balance.Sparring.Center) * HORIZONTAL
	return offset.Magnitude <= Balance.Sparring.RadiusStuds
end

-- [cycle 14, M5a] The cannon zone. Harbor mode: SparringWaters (M2, unchanged). OpenSea mode: the
-- HullRoot outside every SafeZone-tagged Part, so no cannon fires from the harbor's safe water.
-- A Protected shooter may fire and the hit decides (M5c).
local function inCannonZone(ship: Model): boolean
	if ShipRegistry.serverMode() ~= OPEN_SEA_MODE then
		return inSparring(ship)
	end
	local hullRoot = findPart(ship, "HullRoot")
	return hullRoot ~= nil and not ShipRegistry.inSafeZone(hullRoot.Position)
end

local function applyAim(state: CannonState)
	state.motor.C0 = state.baseC0
		* CFrame.fromOrientation(math.rad(state.pitch), math.rad(state.yaw), 0)
	state.cannon:SetAttribute("AimYawDeg", state.yaw)
	state.cannon:SetAttribute("AimPitchDeg", state.pitch)
end

-- Loaded goes true at `at` only while the same claim (token) and the same player still hold the
-- seat, so a fast leave and re-sit never leaves two timers running.
local function loadAt(state: CannonState, player: Player, at: number)
	local seat = state.seat
	local token = _claimToken[seat]
	task.delay(math.max(0, at - os.clock()), function()
		if _claimToken[seat] == token and SeatStation.occupantOf(seat) == player then
			state.cannon:SetAttribute("Loaded", true)
		end
	end)
end

local function onClaim(state: CannonState, player: Player)
	local seat = state.seat
	_claimToken[seat] = (_claimToken[seat] or 0) + 1
	player:SetAttribute("AtCannon", true)
	state.cannon:SetAttribute("Gunner", player.UserId)
	state.cannon:SetAttribute("Loaded", false)
	-- The guide never shows FIRE while a reload (this gunner's or this cannon's) would refuse it.
	local now = os.clock()
	loadAt(
		state,
		player,
		math.max(now + Balance.Cannon.LoadSeconds, _readyAt[player] or 0, state.readyAt)
	)
end

local function onRelease(state: CannonState, player: Player)
	if player.Parent then
		player:SetAttribute("AtCannon", false)
	end
	state.cannon:SetAttribute("Gunner", 0)
	state.cannon:SetAttribute("Loaded", false)
end

-- CannonPrompt: rate limit, the character guard, [cycle 19] canCommand Cannon (the owner, or his crew), not Sinking, the
-- tutorial done, inside the cannon zone, an empty unclaimed seat and a standing character, reach.
local function onCannonPrompt(player: Player, state: CannonState, prompt: ProximityPrompt)
	if not RateLimiter.allow(player, PROMPT_KEY) then
		return
	end
	local parts = BoardingService.getCharacter(player)
	if not parts then
		return
	end
	local ship = state.ship
	if not CrewService.canCommand(player, ship, CrewService.Verb.Cannon) then -- [cycle 19]
		return
	end
	if ship:GetAttribute("Sinking") == true then
		return
	end
	if player:GetAttribute("TutorialComplete") ~= true then
		return
	end
	if not inCannonZone(ship) then
		return
	end
	local seat = state.seat
	if player:GetAttribute("Carrying") == true then -- [M4] a carrier never mans a cannon
		return
	end
	if
		parts.humanoid.SeatPart ~= nil
		or seat.Occupant ~= nil
		or SeatStation.occupantOf(seat) ~= nil
	then
		return
	end
	if not BoardingService.inReach(parts.root, seat, prompt.MaxActivationDistance) then
		return
	end
	SeatStation.sit(seat, player, parts)
end

local function aimBy(state: CannonState, yawStep: number, pitchStep: number)
	local cannon = Balance.Cannon
	local yaw = math.clamp(state.yaw + yawStep, -cannon.YawLimitDeg, cannon.YawLimitDeg)
	local pitch = math.clamp(state.pitch + pitchStep, cannon.PitchMinDeg, cannon.PitchMaxDeg)
	if yaw == state.yaw and pitch == state.pitch then
		return -- already at the limit
	end
	state.yaw = yaw
	state.pitch = pitch
	applyAim(state)
end

-- Keyed by Content.CannonCommands Id. Positive yaw turns the barrel to the gunner's left.
local _commandHandlers: { [string]: CommandHandler } = {
	AimLeft = function(_player: Player, state: CannonState)
		aimBy(state, Balance.Cannon.AimStepDeg, 0)
	end,
	AimRight = function(_player: Player, state: CannonState)
		aimBy(state, -Balance.Cannon.AimStepDeg, 0)
	end,
	AimUp = function(_player: Player, state: CannonState)
		aimBy(state, 0, Balance.Cannon.AimStepDeg)
	end,
	AimDown = function(_player: Player, state: CannonState)
		aimBy(state, 0, -Balance.Cannon.AimStepDeg)
	end,
	-- Fire: loaded, both reloads over, and inside the cannon zone. The server computes the muzzle
	-- from the cannon's pivot and aim; it never trusts the replicated Muzzle attachment.
	Fire = function(player: Player, state: CannonState)
		local now = os.clock()
		if state.cannon:GetAttribute("Loaded") ~= true then
			return
		end
		if now < math.max(state.readyAt, _readyAt[player] or 0) then
			return
		end
		if not inCannonZone(state.ship) then
			return
		end
		local muzzle =
			CannonMath.muzzleCFrame(VoxelParts.pivotOf(state.cannon), state.yaw, state.pitch)
		local fired = ProjectileService.spawn(
			state.ship,
			player,
			muzzle,
			Balance.Cannon.BallSpeed,
			Balance.Cannon.Damage
		)
		if not fired then
			return
		end
		local readyAt = now + Balance.Cannon.ReloadSeconds
		state.readyAt = readyAt
		_readyAt[player] = readyAt
		state.cannon:SetAttribute("Loaded", false)
		loadAt(state, player, readyAt)
	end,
	LeaveCannon = function(_player: Player, state: CannonState)
		SeatStation.unseat(state.seat) -- the Occupant handler releases and runs the exit
	end,
}

-- Cannon_Command: commandIndex into Content.CannonCommands. The kind's rate-limit key is chosen
-- from the raw payload before any type check (== never errors, and an invalid payload is charged
-- to Cannon_Aim), and it is the handler's first call. Then type, range, seat, ship, state. Silent
-- on every failure.
local function onCannonCommand(player: Player, commandIndex: unknown)
	local key = if commandIndex == Content.CannonCommandIndex.Fire
		then FIRE_KEY
		elseif commandIndex == Content.CannonCommandIndex.LeaveCannon then LEAVE_KEY
		else AIM_KEY
	if not RateLimiter.allow(player, key) then
		return
	end
	if typeof(commandIndex) ~= "number" then
		return
	end
	if commandIndex ~= commandIndex or commandIndex ~= math.floor(commandIndex) then
		return -- NaN or not an integer
	end
	if commandIndex < 1 or commandIndex > #Content.CannonCommands then
		return
	end
	local parts = BoardingService.getCharacter(player)
	if not parts then
		return
	end
	local seatPart = parts.humanoid.SeatPart
	if seatPart == nil or not seatPart:IsA("Seat") then
		return -- standing players are rejected before any lookup
	end
	local state = _cannons[seatPart]
	if state == nil then
		return
	end
	local seat = state.seat
	if seat.Occupant ~= parts.humanoid or SeatStation.occupantOf(seat) ~= player then
		return
	end
	local ship = state.ship
	if not CrewService.canCommand(player, ship, CrewService.Verb.Cannon) then -- [cycle 19] the owner, or his crew
		return
	end
	if ship:GetAttribute("Sinking") == true then
		return
	end
	if player:GetAttribute("TutorialComplete") ~= true then
		return
	end
	local handler = _commandHandlers[Content.CannonCommands[commandIndex].Id]
	if handler then
		handler(player, state)
	end
end

-- Bind the four cannons of a player ship. ShipRegistry calls this through its spawn listener; an AI
-- ship (OwnerUserId 0) returns at once.
function CannonService.bindShip(ship: Model)
	if _shipCannons[ship] or ship:GetAttribute("OwnerUserId") == 0 then
		return
	end
	local states: { CannonState } = {}
	local connections: { RBXScriptConnection } = {}
	for _, cannonName in CANNON_NAMES do
		local cannon = ship:FindFirstChild(cannonName)
		local carriage = if cannon then findPart(cannon, CARRIAGE_NAME) else nil
		local motor = if carriage then carriage:FindFirstChild(AIM_MOTOR_NAME) else nil
		local seat = if cannon then cannon:FindFirstChild(CANNON_SEAT_NAME) else nil
		local prompt = if seat then seat:FindFirstChild(CANNON_PROMPT_NAME) else nil
		if
			cannon
			and cannon:IsA("Model")
			and motor
			and motor:IsA("Motor6D")
			and seat
			and seat:IsA("Seat")
			and prompt
			and prompt:IsA("ProximityPrompt")
		then
			local cannonModel: Model = cannon
			local cannonPrompt: ProximityPrompt = prompt
			local state: CannonState = {
				ship = ship,
				cannon = cannonModel,
				seat = seat,
				motor = motor,
				baseC0 = motor.C0,
				yaw = 0,
				pitch = 0,
				readyAt = 0,
			}
			cannonModel:SetAttribute("Loaded", false)
			cannonModel:SetAttribute("AimYawDeg", 0)
			cannonModel:SetAttribute("AimPitchDeg", 0)
			cannonModel:SetAttribute("Gunner", 0)
			cannonPrompt.MaxActivationDistance = Balance.Cannon.PromptMaxDistance
			cannonPrompt.RequiresLineOfSight = false
			SeatStation.bind(seat, ship, {
				exitCFrame = function(): CFrame?
					if cannonModel.Parent == nil then
						return nil
					end
					return VoxelParts.pivotOf(cannonModel) * CFrame.new(Balance.Cannon.ExitOffset)
				end,
				onClaim = function(player: Player)
					onClaim(state, player)
				end,
				onRelease = function(player: Player)
					onRelease(state, player)
				end,
			})
			_cannons[seat] = state
			table.insert(states, state)
			table.insert(
				connections,
				cannonPrompt.Triggered:Connect(function(player: Player)
					onCannonPrompt(player, state, cannonPrompt)
				end)
			)
		else
			warn("CannonService: " .. ship.Name .. " has no complete " .. cannonName)
		end
	end
	_shipCannons[ship] = states
	_shipConnections[ship] = connections
end

function CannonService.unbindShip(ship: Model)
	local connections = _shipConnections[ship]
	if connections then
		for _, connection in connections do
			connection:Disconnect()
		end
		_shipConnections[ship] = nil
	end
	local states = _shipCannons[ship]
	if states then
		for _, state in states do
			SeatStation.unbind(state.seat)
			_cannons[state.seat] = nil
			_claimToken[state.seat] = nil
		end
		_shipCannons[ship] = nil
	end
end

-- A ship began to sink: every cannon seat lets go, the claim first (never placed).
local function onSinking(ship: Model)
	local states = _shipCannons[ship]
	if states then
		for _, state in states do
			SeatStation.forceRelease(state.seat)
		end
	end
end

-- The player is leaving: release their cannon claim (never placed) and forget their reload.
function CannonService.clear(player: Player)
	SeatStation.clear(player)
	_readyAt[player] = nil
end

function CannonService.init()
	if _initialized then
		return
	end
	_initialized = true
	for _, row in Content.CannonCommands do
		if _commandHandlers[row.Id] == nil then
			warn("CannonService: no handler for CannonCommands row " .. row.Id)
		end
	end
	ShipRegistry.onShipSpawned(function(ship: Model)
		CannonService.bindShip(ship)
	end)
	ShipRegistry.onShipDespawning(CannonService.unbindShip)
	HullService.onSinking(onSinking)
	-- [cycle 19, M5d1] A member who leaves a crew lets go of its cannons, never placed. Never fires on a Harbor
	-- server.
	CrewService.onMemberLeft(function(player: Player, ship: Model?)
		local states = if ship then _shipCannons[ship] else nil
		if states == nil then
			return
		end
		for _, state in states do
			if SeatStation.occupantOf(state.seat) == player then
				SeatStation.forceRelease(state.seat)
			end
		end
	end)
	Remotes.Cannon_Command.OnServerEvent:Connect(function(player: Player, commandIndex: unknown)
		onCannonCommand(player, commandIndex)
	end)
end

return table.freeze(CannonService)
