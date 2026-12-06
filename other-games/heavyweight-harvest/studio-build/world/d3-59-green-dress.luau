assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d3-59-green-dress.luau (world-builder, giant-pumpkin v2 drop 3, world micro-pass D, 2026-10-14; Edit via execute_luau, applied (Layout Drop3) state; self-contained: needs no d3-20-lib)
-- Game Master decision 53, W1: low dressing for the 76-stud green so that it reads as cared-for and festive and stays an open village green (fresh eyes run 1, images 9 and 12:
-- "a big flat, bare lawn with a single wooden board lying on it"). Sixteen new Drop 3 pieces, each ONE UnionOperation (voxel boxes fused, SmoothPlastic, per-box colours), all under
-- Workspace.Map.Hub.Decor, all born with D3 = true and the tag SeasonalDecor (a real tag in the applied state; d3-90's undo turns it into SwapTags), all CanCollide false, CanQuery false,
-- CanTouch false, so none touches the navmesh, a ray or a Trail route:
--   4  Green_FlowerBorder_North/South/West/East   a 2-stud bed (green base 0.5, 1 x 1 flower blocks 0.5, 1.0 tall in all) along each side of the 44 x 44 lawn, 0.5 stud off its edge; an 8-stud gap
--                                                 at the middle of each side (the hay bench of that side; on the east side it also keeps the weigh-in cone's near field clear)
--   1  Green_SpawnRing                            a flat mosaic (0.5 tall, so the Trail's dots hover above it) round the spawn pad (the pad itself is untouched) with a 2 x 2 pumpkin, 1.0 tall, in each corner
--   1  Green_SignpostPlanter                      the same flat mosaic, a ring 2 studs wide round the Signpost's foot (the post and its boards are untouched)
--   4  Green_PumpkinCluster_NW/West/South/SE      a 5 x 4 straw mat with heirloom pumpkins (orange, white, red, blue-grey, gold: the shop's own varieties) and two gourds, up to 2.5 tall; each stands in an
--                                                 open pocket of the Trail's route lattice, 4 studs or more from every route (world/d3-59b-check measures it; d3-57 is the proof of record)
--   2  Green_PumpkinMinis_SW/NE                   two 2 x 2 pumpkins and a gourd on a mat, 1.0 tall (the two pockets there are too small for a 4-stud clearance at a taller height)
--   2  Green_Picnic_North/South                   a gingham blanket 5 x 4 with a basket of bread, two mugs and a pie; 0.9 tall at the basket
--   2  Green_LeafPile_NorthEast/SouthWest         a mound of fallen leaves 3.5 x 3, 1.0 tall, with strewn leaves
-- Re-running this file REPLACES the pieces of these names (they are this pass's own). The Hub cap is 200 (decision 55): 183 + 16 = 199.
local CollectionService = game:GetService("CollectionService")
local MAP = workspace:WaitForChild("Map")
assert(MAP:GetAttribute("Layout") == "Drop3", "apply the swap first")
local decor = MAP.Hub.Decor
local V = Vector3.new
local t0 = os.clock()

local function hexToColor(h: string): Color3
	return Color3.fromRGB(tonumber(h:sub(2, 3), 16) or 0, tonumber(h:sub(4, 5), 16) or 0, tonumber(h:sub(6, 7), 16) or 0)
end

-- palette: the fair's own hexes (hedge greens, the pumpkin varieties of Pumpkin.json with a lighter top course, hay, wood, the bunting's red and cream)
local LEAF, LEAF2 = "#4a8728", "#5c9a3c"
local FLOWERS = { "#f0841c", "#e2b53a", "#c8473a", "#f3e3c3", "#a58bd6" } -- marigold, golden rod, crimson, cream, aster
local PUMP = { -- rim course, body, top course
	O = { "#db7100", "#f0841c", "#f9993a" }, -- Patch
	W = { "#dbd2bf", "#efe6d2", "#f8f2e6" }, -- Lumina
	R = { "#c32f14", "#d8452b", "#e85c40" }, -- Cinderella
	B = { "#6d8695", "#7f98a8", "#93adbd" }, -- Jarrahdale
	G = { "#deaf00", "#f2c230", "#f8d55a" }, -- Golden
}
local STEM = "#7a6232"
local STRAW, STRAW_EDGE = "#d9b95f", "#b8933a"

type Box = { any }
local function box(bx: { Box }, hex: string, x0: number, y0: number, z0: number, x1: number, y1: number, z1: number)
	table.insert(bx, { hex, math.min(x0, x1), math.min(y0, y1), math.min(z0, z1), math.max(x0, x1), math.max(y0, y1), math.max(z0, z1) })
end

-- a fused union from corner boxes in world coordinates; the boxes live in workspace.D3Temp while UnionAsync runs
local function fuse(name: string, bx: { Box }, shadow: boolean): BasePart
	local old = decor:FindFirstChild(name)
	if old then
		old:Destroy()
	end
	local tmp = workspace:FindFirstChild("D3Temp") or Instance.new("Folder")
	tmp.Name = "D3Temp"
	tmp.Parent = workspace
	local ps = {}
	for i, b in bx do
		local p = Instance.new("Part")
		p.Name = name .. "_Box" .. i
		p.Size = V(b[5] - b[2], b[6] - b[3], b[7] - b[4])
		p.CFrame = CFrame.new(V((b[2] + b[5]) / 2, (b[3] + b[6]) / 2, (b[4] + b[7]) / 2))
		p.Color = hexToColor(b[1])
		p.Material = Enum.Material.SmoothPlastic
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Anchored = true
		p.Parent = tmp
		ps[i] = p
	end
	local result: any
	if #ps == 1 then
		result = ps[1]
	else
		local first = table.remove(ps, 1) :: Part
		local ok, union = pcall(function()
			return first:UnionAsync(ps, Enum.CollisionFidelity.Box, Enum.RenderFidelity.Precise)
		end)
		assert(ok and union, "UnionAsync failed for " .. name .. ": " .. tostring(union))
		union.UsePartColor = false
		first:Destroy()
		for _, p in ps do
			p:Destroy()
		end
		result = union
	end
	result.Name = name
	result.Anchored = true
	result.CanCollide = false
	result.CanQuery = false
	result.CanTouch = false
	result.CastShadow = shadow
	result:SetAttribute("D3", true)
	CollectionService:AddTag(result, "SeasonalDecor")
	result.Parent = decor
	return result
end

-- a 2-stud flower bed along `axis` from a0 to a1 across b0..b0+2, base at y0, with gaps {lo, hi} along the axis left empty. Green base 0.5 tall; 1 x 1 flower blocks 0.5 tall on it, one per
-- stud along the bed, alternating between the bed's two rows; the colour changes every third block, `shift` starts the colour cycle elsewhere so no two beds match
local function bed(bx: { Box }, axis: string, a0: number, a1: number, b0: number, y0: number, gaps: { { number } }, shift: number)
	local segs, cur = {}, a0
	for _, g in gaps do
		if g[1] > cur then
			table.insert(segs, { cur, g[1] })
		end
		cur = math.max(cur, g[2])
	end
	if cur < a1 then
		table.insert(segs, { cur, a1 })
	end
	local function rect(hex: string, u0: number, u1: number, v0: number, v1: number, ya: number, yb: number)
		if axis == "x" then
			box(bx, hex, u0, ya, v0, u1, yb, v1)
		else
			box(bx, hex, v0, ya, u0, v1, yb, u1)
		end
	end
	for _, s in segs do
		rect(LEAF, s[1], s[2], b0, b0 + 2, y0, y0 + 0.5)
		for k = 0, math.floor(s[2] - s[1] + 0.001) - 1 do
			local u0, row = s[1] + k, (k + shift) % 2
			rect(FLOWERS[(math.floor(k / 3) + shift) % #FLOWERS + 1], u0, u0 + 1, b0 + row, b0 + row + 1, y0 + 0.5, y0 + 1)
		end
	end
end

-- a flat mosaic (0.5 tall in all) for the places the Trail's dots hover over (they float 0.5 to 1.0 above the floor): 1 x 1 cells in two rows along `axis`, flower colours alternating with green
local function mosaic(bx: { Box }, axis: string, a0: number, a1: number, b0: number, y0: number, shift: number)
	for k = 0, math.floor(a1 - a0 + 0.001) - 1 do
		for row = 0, 1 do
			local hex = if (k + row + shift) % 2 == 0 then FLOWERS[(math.floor(k / 2) + shift) % #FLOWERS + 1] else LEAF
			local u0, v0 = a0 + k, b0 + row
			if axis == "x" then
				box(bx, hex, u0, y0, v0, u0 + 1, y0 + 0.5, v0 + 1)
			else
				box(bx, hex, v0, y0, u0, v0 + 1, y0 + 0.5, u0 + 1)
			end
		end
	end
end

-- one pumpkin of footprint w (3, 2, 1.5 or 1) centred on (cx, cz): rim course, body, lighter top course, stem
local function pumpkin(bx: { Box }, cx: number, cz: number, w: number, y0: number, k: string)
	local dark, body, light = PUMP[k][1], PUMP[k][2], PUMP[k][3]
	local h = w / 2
	if w >= 3 then
		box(bx, dark, cx - 1, y0, cz - 1, cx + 1, y0 + 0.5, cz + 1)
		box(bx, body, cx - h, y0 + 0.5, cz - h, cx + h, y0 + 1.5, cz + h)
		box(bx, light, cx - 1, y0 + 1.5, cz - 1, cx + 1, y0 + 2, cz + 1)
		box(bx, STEM, cx - 0.5, y0 + 2, cz - 0.5, cx + 0.5, y0 + 2.5, cz + 0.5)
	elseif w >= 2 then
		box(bx, dark, cx - 0.5, y0, cz - 0.5, cx + 0.5, y0 + 0.5, cz + 0.5)
		box(bx, body, cx - h, y0 + 0.5, cz - h, cx + h, y0 + 1, cz + h)
		box(bx, light, cx - 0.75, y0 + 1, cz - 0.75, cx + 0.75, y0 + 1.5, cz + 0.75)
		box(bx, STEM, cx - 0.25, y0 + 1.5, cz - 0.25, cx + 0.25, y0 + 2, cz + 0.25)
	elseif w >= 1.5 then
		box(bx, body, cx - h, y0, cz - h, cx + h, y0 + 0.5, cz + h)
		box(bx, light, cx - 0.5, y0 + 0.5, cz - 0.5, cx + 0.5, y0 + 1, cz + 0.5)
		box(bx, STEM, cx - 0.25, y0 + 1, cz - 0.25, cx + 0.25, y0 + 1.5, cz + 0.25)
	else
		box(bx, body, cx - h, y0, cz - h, cx + h, y0 + 0.5, cz + h)
		box(bx, light, cx - 0.25, y0 + 0.5, cz - 0.25, cx + 0.25, y0 + 1, cz + 0.25)
	end
end

-- a 2 x 2 pumpkin that is 1.0 tall (the spawn ring's corners, which the Trail's spawn routes cross, and the two minis): a rim course, then a ring with the green stem flush in its middle
local function miniPumpkin(bx: { Box }, cx: number, cz: number, y0: number)
	box(bx, PUMP.O[1], cx - 1, y0, cz - 1, cx + 1, y0 + 0.5, cz + 1)
	local t = y0 + 0.5
	box(bx, PUMP.O[2], cx - 0.75, t, cz - 0.75, cx + 0.75, t + 0.5, cz - 0.25)
	box(bx, PUMP.O[2], cx - 0.75, t, cz + 0.25, cx + 0.75, t + 0.5, cz + 0.75)
	box(bx, PUMP.O[2], cx - 0.75, t, cz - 0.25, cx - 0.25, t + 0.5, cz + 0.25)
	box(bx, PUMP.O[2], cx + 0.25, t, cz - 0.25, cx + 0.75, t + 0.5, cz + 0.25)
	box(bx, LEAF2, cx - 0.25, t, cz - 0.25, cx + 0.25, t + 0.5, cz + 0.25)
end

-- a straw mat (an edge course and a lighter top course, 0.2 tall) under a cluster
local function mat(bx: { Box }, x0: number, z0: number, x1: number, z1: number, y0: number)
	box(bx, STRAW_EDGE, x0, y0, z0, x1, y0 + 0.1, z1)
	box(bx, STRAW, x0 + 0.25, y0 + 0.1, z0 + 0.25, x1 - 0.25, y0 + 0.2, z1 - 0.25)
end

-- a cluster on a 5 x 4 mat about (cx, cz): the pumpkins as {dx, dz, w, kind} offsets, mirrored by mx and mz (+1 or -1)
local function cluster(bx: { Box }, cx: number, cz: number, y0: number, mx: number, mz: number, items: { { any } })
	mat(bx, cx - 2.5, cz - 2, cx + 2.5, cz + 2, y0)
	for _, it in items do
		pumpkin(bx, cx + mx * it[1], cz + mz * it[2], it[3], y0, it[4])
	end
end

local PIECES = {}
local function piece(name: string, shadow: boolean, build: ({ Box }) -> ())
	table.insert(PIECES, { name, shadow, build })
end

-- the four borders: 0.5 stud off the lawn's edge (the lawn is x, z within 22), 8 studs open at the middle of each side
local GAP = { { -4, 4 } }
piece("Green_FlowerBorder_North", false, function(bx)
	bed(bx, "x", -24.5, 24.5, -24.5, 1.0, GAP, 0)
end)
piece("Green_FlowerBorder_South", false, function(bx)
	bed(bx, "x", -24.5, 24.5, 22.5, 1.0, GAP, 2)
end)
piece("Green_FlowerBorder_West", false, function(bx)
	bed(bx, "z", -22.5, 22.5, -24.5, 1.0, GAP, 1)
end)
piece("Green_FlowerBorder_East", false, function(bx)
	bed(bx, "z", -22.5, 22.5, 22.5, 1.0, GAP, 3)
end)

-- round the spawn pad (6 x 6 at the origin, top y 2): 0.5 stud off its edge, 2 studs wide, on the lawn (y 1.2); a 2 x 2 pumpkin, 1.0 tall, in each corner
piece("Green_SpawnRing", false, function(bx)
	mosaic(bx, "x", -3.5, 3.5, -5.5, 1.2, 0)
	mosaic(bx, "x", -3.5, 3.5, 3.5, 1.2, 3)
	mosaic(bx, "z", -3.5, 3.5, -5.5, 1.2, 1)
	mosaic(bx, "z", -3.5, 3.5, 3.5, 1.2, 4)
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			miniPumpkin(bx, sx * 4.5, sz * 4.5, 1.2)
		end
	end
end)

-- round the Signpost's foot (post 2 x 2 at (15, 6), on the lawn): a ring 2 studs wide, 6 x 6 outside
piece("Green_SignpostPlanter", false, function(bx)
	mosaic(bx, "x", 12, 18, 3, 1.2, 2)
	mosaic(bx, "x", 12, 18, 7, 1.2, 0)
	mosaic(bx, "z", 5, 7, 12, 1.2, 1)
	mosaic(bx, "z", 5, 7, 16, 1.2, 3)
end)

-- clusters of heirloom pumpkins. Big: L 3 wide, M 2, S 1.5, two gourds, on a 5 x 4 mat (the offsets are about the mat's centre); four palettes
local BIG_A = { { -1.0, -0.5, 3, "O" }, { 1.5, -1.0, 2, "W" }, { 1.25, 0.75, 1.5, "R" }, { -2.0, 1.5, 1, "B" }, { -0.5, 1.5, 1, "G" } }
local BIG_B = { { -1.0, -0.5, 3, "R" }, { 1.5, -1.0, 2, "O" }, { 1.25, 0.75, 1.5, "B" }, { -2.0, 1.5, 1, "W" }, { -0.5, 1.5, 1, "O" } }
local BIG_C = { { -1.0, -0.5, 3, "O" }, { 1.5, -1.0, 2, "B" }, { 1.25, 0.75, 1.5, "W" }, { -2.0, 1.5, 1, "R" }, { -0.5, 1.5, 1, "G" } }
local BIG_D = { { -1.0, -0.5, 3, "W" }, { 1.5, -1.0, 2, "O" }, { 1.25, 0.75, 1.5, "R" }, { -2.0, 1.5, 1, "B" }, { -0.5, 1.5, 1, "G" } }
piece("Green_PumpkinCluster_NW", true, function(bx)
	cluster(bx, -29, -22, 1.0, 1, 1, BIG_A)
end)
piece("Green_PumpkinCluster_West", true, function(bx)
	cluster(bx, -15, 1.5, 1.2, -1, 1, BIG_B)
end)
piece("Green_PumpkinCluster_South", true, function(bx)
	cluster(bx, -4.5, 26.5, 1.0, 1, -1, BIG_C)
end)
piece("Green_PumpkinCluster_SE", true, function(bx)
	cluster(bx, 29, 22.5, 1.0, -1, -1, BIG_D)
end)

-- two minis and a gourd on a 4 x 3 mat, 1.0 tall
local function minis(bx: { Box }, cx: number, cz: number, y0: number, mx: number, k: string)
	mat(bx, cx - 2, cz - 1.5, cx + 2, cz + 1.5, y0)
	miniPumpkin(bx, cx - mx * 1.0, cz - 0.5, y0)
	miniPumpkin(bx, cx + mx * 1.0, cz - 0.5, y0)
	pumpkin(bx, cx, cz + 1.0, 1, y0, k)
end
piece("Green_PumpkinMinis_SW", true, function(bx)
	minis(bx, -30, 17.5, 1.0, 1, "B")
end)
piece("Green_PumpkinMinis_NE", true, function(bx)
	minis(bx, 12, -20, 1.2, -1, "G")
end)

-- a gingham blanket 5 x 4 (x, z) with a basket of bread, two mugs and a pie, 0.9 tall at the basket
local function picnic(bx: { Box }, cx: number, cz: number, y0: number, flip: number)
	for i = 0, 4 do
		for j = 0, 3 do
			box(bx, if (i + j) % 2 == 0 then "#c8473a" else "#f3e3c3", cx - 2.5 + i, y0, cz - 2 + j, cx - 1.5 + i, y0 + 0.2, cz - 1 + j)
		end
	end
	local bxm = cx + flip * 0.75 -- the basket's centre x
	box(bx, "#b69158", bxm - 0.75, y0 + 0.2, cz - 0.5, bxm + 0.75, y0 + 0.7, cz + 0.5) -- the basket
	box(bx, "#8a5a35", bxm - 0.75, y0 + 0.2, cz - 0.5, bxm + 0.75, y0 + 0.3, cz + 0.5) -- its foot
	box(bx, "#8a5a35", bxm - 0.75, y0 + 0.7, cz - 0.5, bxm + 0.75, y0 + 0.9, cz - 0.25) -- its rim, four sides
	box(bx, "#8a5a35", bxm - 0.75, y0 + 0.7, cz + 0.25, bxm + 0.75, y0 + 0.9, cz + 0.5)
	box(bx, "#8a5a35", bxm - 0.75, y0 + 0.7, cz - 0.25, bxm - 0.5, y0 + 0.9, cz + 0.25)
	box(bx, "#8a5a35", bxm + 0.5, y0 + 0.7, cz - 0.25, bxm + 0.75, y0 + 0.9, cz + 0.25)
	box(bx, "#e2b53a", bxm - 0.5, y0 + 0.7, cz - 0.25, bxm + 0.5, y0 + 0.9, cz + 0.25) -- the loaf inside
	box(bx, "#e2b53a", cx - flip * 1.75, y0 + 0.2, cz - 1.5, cx - flip * 1.25, y0 + 0.7, cz - 1)
	box(bx, "#f3e3c3", cx - flip * 1.25, y0 + 0.2, cz - 1, cx - flip * 0.75, y0 + 0.7, cz - 0.5)
	box(bx, "#e8a33a", cx - flip * 1.75, y0 + 0.2, cz + 0.5, cx - flip * 0.75, y0 + 0.5, cz + 1.5)
end
piece("Green_Picnic_North", true, function(bx)
	picnic(bx, -3, -12, 1.2, 1)
end)
piece("Green_Picnic_South", true, function(bx)
	picnic(bx, 9, 19, 1.2, -1)
end)

-- a mound of fallen leaves: 3.5 x 3 base in two colours, a smaller top course, six strewn leaves; 1.0 tall
local function leafPile(bx: { Box }, cx: number, cz: number, y0: number, a: string, b: string, top: string)
	box(bx, a, cx - 1.75, y0, cz - 1.5, cx, y0 + 0.5, cz + 1.5)
	box(bx, b, cx, y0, cz - 1.5, cx + 1.75, y0 + 0.5, cz + 1.5)
	box(bx, top, cx - 1, y0 + 0.5, cz - 0.75, cx + 1, y0 + 1.0, cz + 0.75)
	local strewn = { { 2.25, 0.5, a }, { -2.25, -0.5, b }, { 0.5, 2.0, top }, { -0.75, -2.0, a }, { 2.0, -1.5, top }, { -2.0, 1.75, b } }
	for _, s in strewn do
		box(bx, s[3], cx + s[1] - 0.25, y0, cz + s[2] - 0.25, cx + s[1] + 0.25, y0 + 0.2, cz + s[2] + 0.25)
	end
end
piece("Green_LeafPile_NorthEast", true, function(bx)
	leafPile(bx, 29.5, -31.5, 1.0, "#f0841c", "#e2b53a", "#c8473a")
end)
piece("Green_LeafPile_SouthWest", true, function(bx)
	leafPile(bx, -18.5, 37, 1.0, "#c8473a", "#f0841c", "#e2b53a")
end)

-- this pass's earlier names (the first builds had two 2.0-tall trios, and a leaf pile in the north ring where the Trail's routes run)
for _, gone in { "Green_PumpkinTrio_SW", "Green_PumpkinTrio_NE", "Green_LeafPile_North" } do
	local old = decor:FindFirstChild(gone)
	if old then
		old:Destroy()
	end
end
local only = (_G :: any).D3GreenOnly -- optional: a set of piece names to (re)build, to split the run across calls
local out = {}
for _, p in PIECES do
	if only == nil or only[p[1]] then
		local bx = {}
		p[3](bx)
		local t1 = os.clock()
		local u = fuse(p[1], bx, p[2])
		table.insert(out, string.format("%s %d boxes %.2fs size %.1f x %.1f x %.1f at (%.2f, %.2f, %.2f)", p[1], #bx, os.clock() - t1, u.Size.X, u.Size.Y, u.Size.Z, u.Position.X, u.Position.Y, u.Position.Z))
	end
end
local tmp = workspace:FindFirstChild("D3Temp")
if tmp and #tmp:GetChildren() == 0 then
	tmp:Destroy()
end
return string.format("%d pieces; total %.2fs\n%s", #out, os.clock() - t0, table.concat(out, "\n"))
