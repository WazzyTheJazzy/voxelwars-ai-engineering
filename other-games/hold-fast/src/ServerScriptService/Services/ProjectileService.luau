--!strict
-- ProjectileService: server-stepped cannonballs. The server computes every muzzle, every step and
-- every hit; a client never sends a position, an outcome or an amount.
-- A ball is an anchored, non-colliding Part in Workspace.Projectiles, stepped under its own gravity
-- (Cannon.BallGravity, never workspace.Gravity) with one raycast per ball per step. Each ray runs in
-- the Cannonballs collision group, which collides with no character (Characters, LocalCharacter) and
-- no Sinking ship, and excludes the firing ship and every ball: a ray never stops on an avatar or
-- on your own ship, at any yaw. Who may hurt whom is HullService.applyHit's decision alone.
-- Writes the ball attributes FromShipId and Impact (Water, Hull or World); ShipVisuals draws the
-- effects from them, so there is no remote.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local CannonMath = require(ReplicatedStorage.Shared.CannonMath)
local HullService = require(script.Parent.HullService)
local ShipRegistry = require(script.Parent.ShipRegistry)

local PROJECTILES_FOLDER_NAME = "Projectiles" -- created by Main
local PROJECTILE_PARTS_NAME = "ProjectileParts"
local CANNONBALL_NAME = "Cannonball"
local CANNONBALLS_COLLISION_GROUP = "Cannonballs" -- registered by Main
local IMPACT_WATER = "Water"
local IMPACT_HULL = "Hull"
local IMPACT_WORLD = "World"
local HIDDEN = 1

type Ball = {
	part: BasePart,
	position: Vector3,
	velocity: Vector3,
	born: number,
	firingShip: Model,
	shooter: Player?,
	damage: number,
	params: RaycastParams,
}

local ProjectileService = {}

local _balls: { Ball } = {}
-- Reused every Heartbeat for the one BulkMoveTo, so a frame allocates nothing beyond the records.
local _moveParts: { BasePart } = {}
local _moveCFrames: { CFrame } = {}
local _warnedMissing = false
local _initialized = false

local function projectilesFolder(): Instance?
	return workspace:FindFirstChild(PROJECTILES_FOLDER_NAME)
end

local function ballTemplate(): BasePart?
	local folder = ServerStorage:FindFirstChild(PROJECTILE_PARTS_NAME)
	local template = folder and folder:FindFirstChild(CANNONBALL_NAME)
	if template and template:IsA("BasePart") then
		return template
	end
	return nil
end

local function destroyBall(ball: Ball)
	ball.part:Destroy()
end

-- The ball has landed: decide the kind (HullService decides a hull hit), park the ball at the
-- impact point invisible, and let the Impact attribute replicate before it goes.
local function impact(ball: Ball, result: RaycastResult)
	local kind = IMPACT_WORLD
	if result.Material == Enum.Material.Water then
		kind = IMPACT_WATER
	else
		local ship = ShipRegistry.getShipFromPart(result.Instance)
		if
			ship
			and HullService.applyHit(
				ship,
				result.Position,
				ball.damage,
				ball.shooter,
				ball.firingShip
			)
		then
			kind = IMPACT_HULL
		end
	end
	local part = ball.part
	part.CFrame = CFrame.new(result.Position)
	part.Transparency = HIDDEN
	part:SetAttribute("Impact", kind)
	task.delay(Balance.Cannon.ImpactHoldSeconds, function()
		part:Destroy()
	end)
end

-- One step of one ball: true while it flies (its new CFrame is queued for the BulkMoveTo), false
-- once it has landed or outlived Cannon.BallMaxLifeSeconds.
local function stepBall(ball: Ball, dt: number, now: number): boolean
	if now - ball.born > Balance.Cannon.BallMaxLifeSeconds or ball.part.Parent == nil then
		destroyBall(ball)
		return false
	end
	local nextPosition, nextVelocity =
		CannonMath.step(ball.position, ball.velocity, Balance.Cannon.BallGravity, dt)
	local result = workspace:Raycast(ball.position, nextPosition - ball.position, ball.params)
	if result then
		impact(ball, result)
		return false
	end
	ball.position = nextPosition
	ball.velocity = nextVelocity
	table.insert(_moveParts, ball.part)
	table.insert(_moveCFrames, CFrame.new(nextPosition))
	return true
end

local function onHeartbeat(dt: number)
	if #_balls == 0 or dt <= 0 then
		return
	end
	local now = os.clock()
	table.clear(_moveParts)
	table.clear(_moveCFrames)
	local index = 1
	while index <= #_balls do
		local ball = _balls[index]
		local ok, result = pcall(stepBall, ball, dt, now)
		if not ok then
			-- One failure warns once for this ball and removes it; the loop and the move go on.
			warn("ProjectileService: a cannonball step failed: " .. tostring(result))
			pcall(destroyBall, ball)
		end
		if ok and result then
			index += 1
		else
			table.remove(_balls, index)
		end
	end
	if #_moveParts > 0 then
		workspace:BulkMoveTo(_moveParts, _moveCFrames, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

-- Fire one ball from the server-computed muzzle along its LookVector. shooter is the player who
-- fired, or nil for an AI ship's ball. Returns false and fires nothing at Cannon.MaxBallsInFlight,
-- or when the ball Part or Workspace.Projectiles is missing.
function ProjectileService.spawn(
	firingShip: Model,
	shooter: Player?,
	muzzle: CFrame,
	speed: number,
	damage: number
): boolean
	if #_balls >= Balance.Cannon.MaxBallsInFlight then
		return false
	end
	local folder = projectilesFolder()
	local template = ballTemplate()
	if folder == nil or template == nil then
		if not _warnedMissing then
			_warnedMissing = true
			warn(
				"ProjectileService: Workspace.Projectiles or ProjectileParts.Cannonball is missing"
			)
		end
		return false
	end
	local part = template:Clone()
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CollisionGroup = CANNONBALLS_COLLISION_GROUP
	part.CFrame = CFrame.new(muzzle.Position)
	part:SetAttribute("FromShipId", firingShip:GetAttribute("ShipId"))
	part.Parent = folder

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { firingShip, folder }
	params.CollisionGroup = CANNONBALLS_COLLISION_GROUP
	params.IgnoreWater = false
	params.RespectCanCollide = true

	table.insert(_balls, {
		part = part,
		position = muzzle.Position,
		velocity = muzzle.LookVector * speed,
		born = os.clock(),
		firingShip = firingShip,
		shooter = shooter,
		damage = damage,
		params = params,
	})
	return true
end

function ProjectileService.init()
	if _initialized then
		return
	end
	_initialized = true
	if ballTemplate() == nil then
		warn("ProjectileService: ServerStorage.ProjectileParts.Cannonball is missing")
	end
	RunService.Heartbeat:Connect(onHeartbeat)
end

return table.freeze(ProjectileService)
