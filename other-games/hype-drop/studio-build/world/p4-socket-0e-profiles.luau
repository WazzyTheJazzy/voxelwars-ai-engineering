assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 4 socketing, chunk 0e (inspection only; run as four execute_luau calls, merged here): EditableMesh ray profiles on the identity-orientation clones in
-- Workspace.P4_Stage (native front -Z). A: the stadium shell's top-corner cube (z extent and top height). B: the chrome arch (band depth and underside). C: the wing
-- tower's front tubes and base block. D: the arena sky head's lens glass (centre and radius).
local AssetService = game:GetService("AssetService")
local stage = workspace.P4_Stage
local out = {}

local function open(name)
	local part = stage[name]
	return part, AssetService:CreateEditableMeshAsync(Content.fromUri(part.MeshId)), part.Size / part.MeshSize
end

-- A. stadium cube: top y (above base) by z at several x; '.' = nothing under the ray (the cube is a hollow frame)
do
	local part, em, sc = open("stadium.Shell")
	local hz, hy = part.Size.Z / 2, part.Size.Y / 2
	local function topAt(x, z)
		local face, pos = em:RaycastLocal(Vector3.new(x / sc.X, (hy + 1) / sc.Y, z / sc.Z), Vector3.new(0, -(part.Size.Y + 2) / sc.Y, 0))
		if not face then return nil end
		return pos.Y * sc.Y + hy
	end
	for _, x in ipairs({ -10.8, -10.2, -9.8, -9.4, -8.9, -8.0, -6.0, 0.0 }) do
		local row = {}
		for zi = 0, 34 do
			local y = topAt(x, -hz + 0.05 + zi * (part.Size.Z - 0.1) / 34)
			row[#row + 1] = y and string.format("%.1f", y) or "."
		end
		out[#out + 1] = string.format("stadium x=%+.1f top y for z %.2f..%.2f: %s", x, -hz + 0.05, hz - 0.05, table.concat(row, " "))
	end
	em:Destroy()
end

-- B. chrome arch: top and underside y by z at several x
do
	local part, em, sc = open("space.ChromeArch")
	local hy, hz = part.Size.Y / 2, part.Size.Z / 2
	local function hit(x, z, up)
		local o, d = (up and (-hy - 1) or (hy + 1)), (up and 1 or -1) * (part.Size.Y + 2)
		local face, pos = em:RaycastLocal(Vector3.new(x / sc.X, o / sc.Y, z / sc.Z), Vector3.new(0, d / sc.Y, 0))
		if not face then return nil end
		return pos.Y * sc.Y + hy
	end
	for _, x in ipairs({ 0, -3, -6, -8.8, -10.5 }) do
		local t, b = {}, {}
		for zi = 0, 30 do
			local z = -hz + 0.05 + zi * (part.Size.Z - 0.1) / 30
			local ty, by = hit(x, z, false), hit(x, z, true)
			t[#t + 1] = ty and string.format("%.1f", ty) or "."
			b[#b + 1] = by and string.format("%.1f", by) or "."
		end
		out[#out + 1] = string.format("arch x=%+.1f z %.2f..%.2f\n  top: %s\n  underside: %s", x, -hz + 0.05, hz - 0.05, table.concat(t, " "), table.concat(b, " "))
	end
	em:Destroy()
end

-- C. wing tower: front surface z (native) at the frame tubes, the cabinets and the base block, by height above base
do
	local part, em, sc = open("arena.WingTower")
	local hz, hy = part.Size.Z / 2, part.Size.Y / 2
	local function zAt(x, yab)
		local face, pos = em:RaycastLocal(Vector3.new(x / sc.X, (yab - hy) / sc.Y, (-hz - 1) / sc.Z), Vector3.new(0, 0, (part.Size.Z + 2) / sc.Z))
		if not face then return nil end
		return pos.Z * sc.Z
	end
	for _, x in ipairs({ -2.6, -2.52, -2.4, 0, 2.4, 2.52, 2.6 }) do
		local row = {}
		for _, yab in ipairs({ 1, 3, 5, 6, 8, 12, 16, 20, 22, 23, 23.8 }) do
			local z = zAt(x, yab)
			row[#row + 1] = string.format("y%.1f:%s", yab, z and string.format("%.2f", z) or ".")
		end
		out[#out + 1] = string.format("tower x=%+.2f  %s", x, table.concat(row, " "))
	end
	em:Destroy()
end

-- D. sky head lens glass: where the depth is within 0.06 of the front plane
do
	local part, em, sc = open("arena.SkyHead")
	local hz = part.Size.Z / 2
	local function depthAt(x, y)
		local face, pos = em:RaycastLocal(Vector3.new(x / sc.X, y / sc.Y, (-hz - 1) / sc.Z), Vector3.new(0, 0, (part.Size.Z + 2) / sc.Z))
		if not face then return nil end
		return pos.Z * sc.Z + hz
	end
	local ymin, ymax, xmin, xmax = math.huge, -math.huge, math.huge, -math.huge
	for yi = -50, 50 do
		for xi = -37, 37 do
			local d = depthAt(xi * 0.02, yi * 0.02)
			if d and d < 0.06 then
				ymin, ymax = math.min(ymin, yi * 0.02), math.max(ymax, yi * 0.02)
				xmin, xmax = math.min(xmin, xi * 0.02), math.max(xmax, xi * 0.02)
			end
		end
	end
	out[#out + 1] = string.format("skyhead lens glass: x %.3f..%.3f y %.3f..%.3f -> centre (%.3f, %.3f) radius %.3f (staged size %.3f x %.3f x %.3f)", xmin, xmax, ymin, ymax, (xmin + xmax) / 2, (ymin + ymax) / 2, (xmax - xmin) / 2, part.Size.X, part.Size.Y, part.Size.Z)
	em:Destroy()
end
return table.concat(out, "\n")
