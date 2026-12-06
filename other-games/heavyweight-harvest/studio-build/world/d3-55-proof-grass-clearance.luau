assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d3-55-proof-grass-clearance.luau (world-builder, giant-pumpkin v2 drop 3, stage B; Edit, READ ONLY, needs the applied Drop 3 layout and _G.D3PlanScenery for the generated rings)
-- Game Master decision 9: Grass terrain draws grass blades (Terrain.Decoration cannot be read or set at the MCP's security level), so no part may stand on or within 4 studs of a Grass cell.
-- Method: read every Grass-topped 4 x 4 column of the Terrain (x, z -1200..1200) with its rendered surface height (a half-filled top cell renders 2 studs above its occupancy height), then
--   1  every visible part under Workspace.Map outside Ground and the Middle and Far unions: the exact horizontal distance from its footprint rectangle to each Grass cell rectangle is 4 or more
--      wherever the cell's surface is within 4 studs of the part's underside (blades poke up about 2 studs; a part 4 or more above a surface is clear)
--   2  every tree, crown (coarse voxel boxes: trunk and canopy tiers as d3-52 builds them), bale, scarecrow and hedge run of the generated plan, the same rule
-- Result lines: counts and offenders. Rerun after any change to d3_plan.py, d3-12-terrain.luau or a part near a hill or pasture.
local t0 = os.clock()
local T = workspace.Terrain
local map = workspace.Map
local PLAN = (_G :: any).D3PlanScenery
assert(PLAN and T:CountCells() > 0 and map:GetAttribute("Layout") == "Drop3", "apply the Drop 3 swap and register the scenery plan first")
local grass: { [number]: number } = {} -- column key -> rendered surface height of a Grass-topped column
local X0, Z0, Y0 = -1200, -1200, -16
for b = 1, 6 do
	local x0 = X0 + (b - 1) * 400
	local region = Region3.new(Vector3.new(x0, Y0, Z0), Vector3.new(x0 + 400, 96, -Z0)) -- grid aligned (multiples of 4)
	local mats, occ = T:ReadVoxels(region, 4)
	local sz = mats.Size
	for x = 1, sz.X do
		local mx, ox = mats[x], occ[x]
		for z = 1, sz.Z do
			for y = sz.Y, 1, -1 do
				local m = mx[y][z]
				if m ~= Enum.Material.Air and m ~= Enum.Material.Water then
					if m == Enum.Material.Grass then
						local wx = x0 + (x - 1) * 4 + 2
						local wz = Z0 + (z - 1) * 4 + 2
						grass[math.floor(wx / 4) * 4096 + math.floor(wz / 4)] = Y0 + (y - 1) * 4 + ox[y][z] * 4 + 2
					end
					break
				end
			end
		end
	end
end
local function boxBad(x0: number, y0: number, z0: number, x1: number, y1: number, z1: number): boolean
	for cx = math.floor((x0 - 4) / 4) - 1, math.floor((x1 + 4) / 4) + 1 do
		for cz = math.floor((z0 - 4) / 4) - 1, math.floor((z1 + 4) / 4) + 1 do
			local gTop = grass[cx * 4096 + cz]
			if gTop and y0 - gTop < 4 and y1 > gTop - 4 then
				local dx = math.max(cx * 4 - x1, x0 - (cx * 4 + 4), 0)
				local dz = math.max(cz * 4 - z1, z0 - (cz * 4 + 4), 0)
				if math.sqrt(dx * dx + dz * dz) < 4 then
					return true
				end
			end
		end
	end
	return false
end
local out = {}
local nGrass = 0
for _ in grass do
	nGrass += 1
end
table.insert(out, string.format("Grass-topped columns: %d", nGrass))

-- 1 parts
local checked, bad = 0, {}
for _, d in map:GetDescendants() do
	if d:IsA("BasePart") and not d:IsDescendantOf(map.Ground) and not d:IsDescendantOf(map.Countryside.Middle) and not d:IsDescendantOf(map.Countryside.Far) and d.Transparency < 1 then
		local cf, h = d.CFrame, d.Size / 2
		local lox, hix, loy, hiy, loz, hiz = math.huge, -math.huge, math.huge, -math.huge, math.huge, -math.huge
		for _, sx in { -1, 1 } do
			for _, sy in { -1, 1 } do
				for _, sz in { -1, 1 } do
					local c = cf:PointToWorldSpace(Vector3.new(h.X * sx, h.Y * sy, h.Z * sz))
					lox, hix, loy, hiy, loz, hiz = math.min(lox, c.X), math.max(hix, c.X), math.min(loy, c.Y), math.max(hiy, c.Y), math.min(loz, c.Z), math.max(hiz, c.Z)
				end
			end
		end
		checked += 1
		if hix - lox < 400 and hiz - loz < 400 and boxBad(lox, loy, loz, hix, hiy, hiz) then
			table.insert(bad, (d:GetFullName():gsub("^Workspace%.Map%.", "")))
		end
	end
end
table.insert(out, string.format("1 parts: %d visible parts checked (rings excluded), within 4 studs of a Grass cell: %d %s", checked, #bad, table.concat(bad, " | "):sub(1, 500)))

-- 2 the plan's items, built as d3-52 builds them
local function treeBad(t: { any }): boolean
	local x, z, kind, s, y = t[1], t[2], t[3], t[5], math.floor(t[6] + 0.5)
	if kind == "A" then
		return boxBad(x - s, y, z - s, x + s, y + 5 * s, z + s)
			or boxBad(x - 4.5 * s, y + 4 * s, z - 4.5 * s, x + 4.5 * s, y + 8 * s, z + 4.5 * s)
			or boxBad(x - 3 * s, y + 8 * s, z - 3 * s, x + 3 * s, y + 11 * s, z + 3 * s)
	end
	return boxBad(x - 0.5 * s, y, z - 0.5 * s, x + 0.5 * s, y + 3 * s, z + 0.5 * s)
		or boxBad(x - 4.5 * s, y + 2 * s, z - 4.5 * s, x + 4.5 * s, y + 5 * s, z + 4.5 * s)
		or boxBad(x - 3.5 * s, y + 5 * s, z - 3.5 * s, x + 3.5 * s, y + 8 * s, z + 3.5 * s)
		or boxBad(x - 2.5 * s, y + 8 * s, z - 2.5 * s, x + 2.5 * s, y + 11 * s, z + 2.5 * s)
		or boxBad(x - 1.5 * s, y + 11 * s, z - 1.5 * s, x + 1.5 * s, y + 14 * s, z + 1.5 * s)
end
for _, spec in { { "trees", PLAN.trees }, { "crowns", PLAN.crowns } } do
	local n, nbad, ex = 0, 0, {}
	for _, g in spec[2] do
		for _, t in g do
			n += 1
			if treeBad(t) then
				nbad += 1
				if #ex < 8 then
					table.insert(ex, string.format("(%.0f,%.0f %s s%.2f)", t[1], t[2], t[3], t[5]))
				end
			end
		end
	end
	table.insert(out, string.format("2 %s: %d, a Grass cell within 4 studs: %d %s", spec[1], n, nbad, table.concat(ex, " ")))
end
do
	local n, nbad, ex = 0, 0, {}
	for _, g in PLAN.furniture do
		for _, f in g do
			n += 1
			local x, z = f[2], f[3]
			local bale = f[1] == "bale"
			local half = if bale then 2 else 2.25
			if boxBad(x - half, 0, z - half, x + half, if bale then 3 else 7.5, z + half) then
				nbad += 1
				table.insert(ex, string.format("%s(%.0f,%.0f)", f[1], x, z))
			end
		end
	end
	table.insert(out, string.format("2 furniture: %d, within 4 studs of Grass: %d %s", n, nbad, table.concat(ex, " ")))
	local hn, hbad, hex = 0, 0, {}
	for _, g in PLAN.hedges do
		for _, h in g do
			hn += 1
			local len = math.max(math.abs(h[3] - h[1]), math.abs(h[4] - h[2]))
			local steps = math.max(1, math.ceil(len / 2))
			for i = 0, steps do
				local f = i / steps
				local x, z = h[1] + (h[3] - h[1]) * f, h[2] + (h[4] - h[2]) * f
				if boxBad(x - 1.5, 0, z - 1.5, x + 1.5, 3, z + 1.5) then
					hbad += 1
					table.insert(hex, string.format("{%d,%d,%d,%d}", h[1], h[2], h[3], h[4]))
					break
				end
			end
		end
	end
	table.insert(out, string.format("2 hedges: %d runs, within 4 studs of Grass: %d %s", hn, hbad, table.concat(hex, " ")))
end
table.insert(out, string.format("%.2fs", os.clock() - t0))
return table.concat(out, "\n")
