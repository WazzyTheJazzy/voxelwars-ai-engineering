assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 4 socketing, chunk 0b (inspection only): ASCII depth maps of the imported shells measured with exact EditableMesh
-- ray casts (AssetService:CreateEditableMeshAsync + RaycastLocal) on the identity-orientation clones in Workspace.P4_Stage.
-- Every import faces -Z natively, so the FRONT is seen by rays travelling +Z from the -Z side. Digit = how far the first surface is behind
-- the front-most plane, 0 (flush with the front) .. 9 (at the back plane); '.' = ray missed (open / background).
-- Rows run from the TOP of the mesh to the bottom; columns run along local +X (so, looking from -Z at the front, from the viewer's RIGHT to LEFT).
local AssetService = game:GetService("AssetService")
local stage = workspace.P4_Stage
local COLS, ROWS = 66, 38

local function depthMap(name, side)
	local part = stage[name]
	local em = AssetService:CreateEditableMeshAsync(Content.fromUri(part.MeshId))
	local sc = part.Size / part.MeshSize
	local hx, hy, hz = part.Size.X / 2, part.Size.Y / 2, part.Size.Z / 2
	local lines = {}
	local minZ, maxZ = math.huge, -math.huge
	local grid = {}
	for r = 1, ROWS do
		grid[r] = {}
		local y = hy - (r - 0.5) * (part.Size.Y / ROWS)
		for c = 1, COLS do
			local x = -hx + (c - 0.5) * (part.Size.X / COLS)
			local oz, dz = -hz - 1, part.Size.Z + 2
			if side == "back" then oz, dz = hz + 1, -(part.Size.Z + 2) end
			local face, pos = em:RaycastLocal(Vector3.new(x / sc.X, y / sc.Y, oz / sc.Z), Vector3.new(0, 0, dz / sc.Z))
			if face then
				local zl = pos.Z * sc.Z
				grid[r][c] = zl
				if zl < minZ then minZ = zl end
				if zl > maxZ then maxZ = zl end
			end
		end
	end
	for r = 1, ROWS do
		local row = table.create(COLS, ".")
		for c = 1, COLS do
			local zl = grid[r][c]
			if zl then
				local d
				if side == "back" then d = (hz - zl) / part.Size.Z else d = (zl + hz) / part.Size.Z end
				row[c] = tostring(math.clamp(math.floor(d * 9.999), 0, 9))
			end
		end
		lines[#lines + 1] = table.concat(row)
	end
	em:Destroy()
	return string.format("== %s (%s) size %.2f x %.2f x %.2f; first-hit z range %.3f .. %.3f\n%s", name, side, part.Size.X, part.Size.Y, part.Size.Z, minZ, maxZ, table.concat(lines, "\n"))
end

local out = {}
-- run as two calls (garage + club, then festival + stadium + chrome arch); merged here
for _, n in ipairs({ "garage.Shell", "club.Shell", "festival.Shell", "stadium.Shell", "space.ChromeArch" }) do
	out[#out + 1] = depthMap(n, "front")
end
return table.concat(out, "\n")
