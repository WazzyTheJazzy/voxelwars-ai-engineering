assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d5-04-terrain-scan.luau (world-builder, giant-pumpkin v2 drop 5 step 0: the world audit, report 120). READ-ONLY (Edit). Writes nothing.
-- Casts straight down at RES-stud spacing over x, z in -EXTENT..EXTENT against Workspace.Terrain only (ray from y 300, 600 long) and reports
-- the heightfield and the surface materials as two ASCII maps (row = z from north (-z) to south, column = x from west to east), plus
-- the number of misses, the highest cell, the water cells, and the big steps between neighbouring cells (hill terraces).
-- Height map: '.' under 0.5, then 1 = 0.5-4, 2 = 4-8, 3 = 8-12, 4 = 12-16, 5 = 16-24, 6 = 24-32, 7 = 32-48, 8 = 48-64, 9 = above 64, '#' = miss, '~' = water.
-- Material map: g Grass, l LeafyGrass, r Ground (the road and tracks), m Mud, s Sand, ~ Water, ? other.
local EXTENT, RES = 640, 10
local terrain = workspace.Terrain
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Include
rp.FilterDescendantsInstances = { terrain }
rp.IgnoreWater = false

local hband = function(y: number): string
	if y < 0.5 then return "." end
	if y < 4 then return "1" end
	if y < 8 then return "2" end
	if y < 12 then return "3" end
	if y < 16 then return "4" end
	if y < 24 then return "5" end
	if y < 32 then return "6" end
	if y < 48 then return "7" end
	if y < 64 then return "8" end
	return "9"
end
local mchar = function(m: Enum.Material): string
	if m == Enum.Material.Grass then return "g" end
	if m == Enum.Material.LeafyGrass then return "l" end
	if m == Enum.Material.Ground then return "r" end
	if m == Enum.Material.Mud then return "m" end
	if m == Enum.Material.Sand then return "s" end
	if m == Enum.Material.Water then return "~" end
	return "?"
end

local n = math.floor(EXTENT * 2 / RES) + 1
local H = table.create(n)
local rowsH, rowsM = {}, {}
local miss, water, maxY, maxAt = 0, 0, -1e9, ""
local matCount: { [string]: number } = {}
for j = 1, n do
	local z = -EXTENT + (j - 1) * RES
	local rh, rm = table.create(n), table.create(n)
	local hrow = table.create(n)
	for i = 1, n do
		local x = -EXTENT + (i - 1) * RES
		local hit = workspace:Raycast(Vector3.new(x, 300, z), Vector3.new(0, -600, 0), rp)
		if hit then
			local y = hit.Position.Y
			hrow[i] = y
			if hit.Material == Enum.Material.Water then
				rh[i] = "~"; water += 1
			else
				rh[i] = hband(y)
			end
			rm[i] = mchar(hit.Material)
			matCount[tostring(hit.Material)] = (matCount[tostring(hit.Material)] or 0) + 1
			if y > maxY then maxY = y; maxAt = string.format("(%d, %d)", x, z) end
		else
			hrow[i] = -999
			rh[i] = "#"; rm[i] = "#"; miss += 1
		end
	end
	H[j] = hrow
	table.insert(rowsH, table.concat(rh))
	table.insert(rowsM, table.concat(rm))
	if j % 20 == 0 then task.wait() end
end

-- steps between neighbours (a terrace edge is a step of 6 studs or more); count and the biggest
local steps, bigStep, bigAt = 0, 0, ""
for j = 1, n do
	for i = 1, n do
		local y = H[j][i]
		if y > -900 then
			for _, d in ipairs({ { 1, 0 }, { 0, 1 } }) do
				local i2, j2 = i + d[1], j + d[2]
				if i2 <= n and j2 <= n and H[j2][i2] > -900 then
					local s = math.abs(H[j2][i2] - y)
					if s >= 6 then steps += 1 end
					if s > bigStep then bigStep = s; bigAt = string.format("(%d, %d)", -EXTENT + (i - 1) * RES, -EXTENT + (j - 1) * RES) end
				end
			end
		end
	end
end
local mats = {}
for k, v in pairs(matCount) do table.insert(mats, k .. "=" .. v) end
table.sort(mats)
return string.format("RES %d EXTENT %d cols %d misses %d water %d maxY %.1f at %s steps>=6: %d biggest %.1f at %s materials %s\nHEIGHT (row 1 = z %d, col 1 = x %d)\n%s\nMATERIAL\n%s",
	RES, EXTENT, n, miss, water, maxY, maxAt, steps, bigStep, bigAt, table.concat(mats, " "), -EXTENT, -EXTENT, table.concat(rowsH, "\n"), table.concat(rowsM, "\n"))
