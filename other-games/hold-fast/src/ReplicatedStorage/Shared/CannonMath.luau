--!strict
-- CannonMath: the one ballistics shared by ProjectileService, CannonService, AiShipService and the
-- guide. Pure: it requires nothing, touches no instance or clock, and callers pass the Balance
-- numbers (Cannon.BallSpeed, Cannon.BallGravity), so it can be table-tested in Edit.
-- Frame: a cannon's pivot sits at the deck-top origin, its -Z faces outboard (the bore at rest).
-- Positive yaw turns the barrel to the gunner's left and positive pitch raises it: the AimMotor
-- convention, AimMotor.C0 = baseC0 * CFrame.fromOrientation(rad(pitch), rad(yaw), 0).

-- The Cannon.json contract: the trunnion sits this far above the pivot, the muzzle this far out.
local TRUNNION_Y = 1
local MUZZLE_LENGTH = 1.5
local HALF = 0.5

local CannonMath = {}

CannonMath.TRUNNION_Y = TRUNNION_Y
CannonMath.MUZZLE_LENGTH = MUZZLE_LENGTH

-- One ballistic step under the ball's own gravity (never workspace.Gravity).
function CannonMath.step(
	position: Vector3,
	velocity: Vector3,
	gravity: number,
	dt: number
): (Vector3, Vector3)
	local nextPosition = position + velocity * dt - Vector3.new(0, gravity * dt * dt * HALF, 0)
	local nextVelocity = velocity - Vector3.new(0, gravity * dt, 0)
	return nextPosition, nextVelocity
end

-- The muzzle CFrame for a cannon pivot and an aim; its LookVector is the bore.
function CannonMath.muzzleCFrame(pivot: CFrame, yawLeftDeg: number, pitchDeg: number): CFrame
	return pivot
		* CFrame.new(0, TRUNNION_Y, 0)
		* CFrame.fromOrientation(math.rad(pitchDeg), math.rad(yawLeftDeg), 0)
		* CFrame.new(0, 0, -MUZZLE_LENGTH)
end

-- The flat distance at which a ball fired along muzzle.LookVector descends through targetY, or
-- nil if it never gets there.
function CannonMath.flatRange(
	muzzle: CFrame,
	speed: number,
	gravity: number,
	targetY: number
): number?
	if gravity <= 0 or speed <= 0 then
		return nil
	end
	local look = muzzle.LookVector
	local verticalSpeed = look.Y * speed
	local flatSpeed = Vector2.new(look.X, look.Z).Magnitude * speed
	local drop = muzzle.Position.Y - targetY
	local discriminant = verticalSpeed * verticalSpeed + 2 * gravity * drop
	if discriminant < 0 then
		return nil
	end
	local seconds = (verticalSpeed + math.sqrt(discriminant)) / gravity
	if seconds < 0 then
		return nil
	end
	return flatSpeed * seconds
end

-- The low-arc pitch in degrees that reaches a point distance studs away and dy studs above the
-- muzzle, or nil when it is out of range.
function CannonMath.solvePitchDeg(
	speed: number,
	gravity: number,
	distance: number,
	dy: number
): number?
	if gravity <= 0 or speed <= 0 or distance <= 0 then
		return nil
	end
	local speedSquared = speed * speed
	local discriminant = speedSquared * speedSquared
		- gravity * (gravity * distance * distance + 2 * dy * speedSquared)
	if discriminant < 0 then
		return nil
	end
	return math.deg(math.atan((speedSquared - math.sqrt(discriminant)) / (gravity * distance)))
end

-- The aim that puts a ball on target, in the pivot's space: yaw to the gunner's left, and the
-- low-arc pitch (nil when out of range). The caller clamps both to the cannon's limits.
function CannonMath.aimAt(
	pivot: CFrame,
	target: Vector3,
	speed: number,
	gravity: number
): (number, number?)
	local localTarget = pivot:PointToObjectSpace(target)
	local yawLeftDeg = math.deg(math.atan2(-localTarget.X, -localTarget.Z))
	local distance = Vector2.new(localTarget.X, localTarget.Z).Magnitude - MUZZLE_LENGTH
	local dy = localTarget.Y - TRUNNION_Y
	return yawLeftDeg, CannonMath.solvePitchDeg(speed, gravity, distance, dy)
end

return table.freeze(CannonMath)
