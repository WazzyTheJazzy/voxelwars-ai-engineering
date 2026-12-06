--!strict
--[[
	BowFlight
	=========
	The bow's numbers in studs, and the one equation an arrow flies by, so the server's arrow and every client's
	are the same arrow. Read only with Theme.Polish.Enabled. Config.Combat.Bow has Minecraft's numbers in blocks;
	one block is Config.BLOCK studs, the size Grid builds with.

	  Power(held)                  t = held / FullDrawSeconds, capped at 1; power = (t * t + 2 * t) / 3, Minecraft's
	  Position(origin, velocity, t)  where an arrow is t seconds after it left
	  Velocity(velocity, t)        which way it is going by then
]]

local Config = require(script.Parent:WaitForChild("Config"))

local BOW = Config.Combat.Bow

local BowFlight = {
	Speed = BOW.ArrowBlocksPerSecond * Config.BLOCK, -- studs per second at full power
	Gravity = Vector3.new(0, -BOW.ArrowGravityBlocks * Config.BLOCK, 0), -- studs per second squared
}

function BowFlight.Fraction(held: number): number
	return math.clamp(held / BOW.FullDrawSeconds, 0, 1)
end

function BowFlight.Power(held: number): number
	local t = BowFlight.Fraction(held)
	return (t * t + 2 * t) / 3
end

function BowFlight.Position(origin: Vector3, velocity: Vector3, t: number): Vector3
	return origin + velocity * t + BowFlight.Gravity * (0.5 * t * t)
end

function BowFlight.Velocity(velocity: Vector3, t: number): Vector3
	return velocity + BowFlight.Gravity * t
end

return BowFlight
