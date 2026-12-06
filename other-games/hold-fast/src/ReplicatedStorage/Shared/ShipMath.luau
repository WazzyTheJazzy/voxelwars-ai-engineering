--!strict
-- ShipMath: pure helpers shared by the server services and the HUD.
-- Heading convention: heading 0 is north (-Z), heading 90 is east (+X); a positive rudder notch
-- turns clockwise seen from above (to starboard), so heading grows.

local Balance = require(script.Parent.Config.Balance)

local FULL_TURN_DEG = 360
local HALF_TURN_DEG = 180

local ShipMath = {}

-- Unit vector the bow points along for a heading in radians.
function ShipMath.forward(headingRad: number): Vector3
	return Vector3.new(math.sin(headingRad), 0, -math.cos(headingRad))
end

-- Compass bearing in degrees [0, 360) from one point to another, on the XZ plane.
function ShipMath.bearingDeg(from: Vector3, to: Vector3): number
	local dx = to.X - from.X
	local dz = to.Z - from.Z
	return math.deg(math.atan2(dx, -dz)) % FULL_TURN_DEG
end

-- Signed angle in degrees from heading a to heading b, wrapped to [-180, 180).
-- Positive means b lies clockwise of a (steer right, rudder +).
function ShipMath.relDeg(a: number, b: number): number
	return (b - a + HALF_TURN_DEG) % FULL_TURN_DEG - HALF_TURN_DEG
end

-- True when the point lies inside the box of a functional box Part (GateTrigger, AboardVolume,
-- BankZone, SafeZone). Never called on a voxel named part.
function ShipMath.inBox(part: BasePart, point: Vector3): boolean
	local localPoint = part.CFrame:PointToObjectSpace(point)
	local half = part.Size * 0.5
	return math.abs(localPoint.X) <= half.X
		and math.abs(localPoint.Y) <= half.Y
		and math.abs(localPoint.Z) <= half.Z
end

-- Turn rate in radians per second for a rudder notch at a speed in studs per second.
-- A stopped ship still turns at Ship.MinTurnFactor of the full rate.
function ShipMath.turnRate(rudderNotch: number, speed: number): number
	local ship = Balance.Ship
	local topSpeed = ship.SailSpeeds[#ship.SailSpeeds]
	local speedFactor = math.clamp(speed / topSpeed, ship.MinTurnFactor, 1)
	return math.rad(ship.MaxTurnDegPerSec) * (rudderNotch / ship.RudderNotchMax) * speedFactor
end

return table.freeze(ShipMath)
