assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 4 socketing, chunk 0c (inspection only): zoomed ASCII depth maps of a region of one imported mesh (EditableMesh exact
-- ray casts on the identity-orientation clones in Workspace.P4_Stage; the native front is -Z, rays travel +Z from the -Z side).
-- Digit = depth of the first surface behind the front-most plane in tenths of WINDOW studs (0 = at the front plane, 9 = WINDOW or more behind), '.' = miss.
-- Coordinates are the part-local studs of the staged clone (x along native +X, y up from the centre). Edit REGIONS to look elsewhere.
local AssetService = game:GetService("AssetService")
local stage = workspace.P4_Stage

-- run as two calls (the stadium corner, then the three small pieces whole); merged here
local REGIONS = {
	-- name, x0, x1, y0, y1 (part-local, centre origin), cols, rows, window
	{ "stadium.Shell", -11, -5, 2.0, 7.625, 60, 36, 3.41 }, -- the top-left corner: cube frame, top truss, grille lamp plate
	{ "stadium.LampHousing", -1.5, 1.5, -1.3135, 1.3135, 60, 40, 1.52 }, -- the whole housing: rim ring, opening, cavity, bracket
	{ "arena.SkyHead", -0.75, 0.75, -0.9975, 0.9975, 40, 32, 1.453 }, -- the whole head: mount, lens glass
	{ "arena.WingTower", -3.32, 3.32, -12.005, 12.005, 33, 60, 6.739 }, -- the whole tower: base block, front tubes, cabinets
}

local out = {}
for _, rg in ipairs(REGIONS) do
	local name, x0, x1, y0, y1, cols, rows, window = table.unpack(rg)
	local part = stage[name]
	local em = AssetService:CreateEditableMeshAsync(Content.fromUri(part.MeshId))
	local sc = part.Size / part.MeshSize
	local hz = part.Size.Z / 2
	local lines = {}
	local zmin, zmax = math.huge, -math.huge
	for r = 1, rows do
		local y = y1 - (r - 0.5) * (y1 - y0) / rows
		local row = table.create(cols, ".")
		for c = 1, cols do
			local x = x0 + (c - 0.5) * (x1 - x0) / cols
			local face, pos = em:RaycastLocal(Vector3.new(x / sc.X, y / sc.Y, (-hz - 1) / sc.Z), Vector3.new(0, 0, (part.Size.Z + 2) / sc.Z))
			if face then
				local zl = pos.Z * sc.Z
				zmin = math.min(zmin, zl)
				zmax = math.max(zmax, zl)
				row[c] = tostring(math.clamp(math.floor((zl + hz) / window * 9.999), 0, 9))
			end
		end
		lines[#lines + 1] = table.concat(row)
	end
	em:Destroy()
	out[#out + 1] = string.format("== %s x %.2f..%.2f y %.2f..%.2f (cols %d rows %d, window %.2f): first-hit z %.3f .. %.3f (part z half %.3f; centre-origin y: add %.3f for height above the base)\n%s",
		name, x0, x1, y0, y1, cols, rows, window, zmin, zmax, hz, part.Size.Y / 2, table.concat(lines, "\n"))
end
return table.concat(out, "\n")
