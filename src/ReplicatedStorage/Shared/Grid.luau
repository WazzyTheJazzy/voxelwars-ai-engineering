--!strict
--[[
	Grid
	====
	Converts between world positions and integer block cells.
	Cell (x, y, z) occupies world space [x*B, x*B + B) on each axis.
]]

local Config = require(script.Parent.Config)

local B = Config.BLOCK

local Grid = {}

function Grid.ToCell(pos: Vector3): Vector3
	return Vector3.new(math.floor(pos.X / B), math.floor(pos.Y / B), math.floor(pos.Z / B))
end

function Grid.Center(cell: Vector3): Vector3
	return cell * B + Vector3.new(B, B, B) / 2
end

function Grid.Key(cell: Vector3): string
	return string.format("%d,%d,%d", cell.X, cell.Y, cell.Z)
end

function Grid.FromKey(key: string): Vector3?
	local x, y, z = string.match(key, "^(-?%d+),(-?%d+),(-?%d+)$")
	if not x then
		return nil
	end
	return Vector3.new(tonumber(x) :: number, tonumber(y) :: number, tonumber(z) :: number)
end

-- Snaps a surface normal to the nearest axis (±X, ±Y or ±Z).
function Grid.SnapNormal(n: Vector3): Vector3
	local ax, ay, az = math.abs(n.X), math.abs(n.Y), math.abs(n.Z)
	if ax >= ay and ax >= az then
		return Vector3.new(math.sign(n.X), 0, 0)
	elseif ay >= az then
		return Vector3.new(0, math.sign(n.Y), 0)
	end
	return Vector3.new(0, 0, math.sign(n.Z))
end

return Grid
