-- 55_v2_garden.luau (VoxelWars slice 5, phase two part A). Send to execute_luau (Edit) with 50_v2_lib.luau concatenated in front of it,
-- or with the lib already loaded into _G.VW_V2.
-- Rebuilds ServerStorage.MapV2.Garden from scratch. The garden keeps only CameraPoint_Garden (tagged). Its ground is the island's own
-- GrassTop (HubIsland, y 201.0): the old garden had no slab and not one CanCollide part (flower beds, planter trims, step stones, bench,
-- sign, pumpkin patches, 36 blooms: all decoration), so no Keep attribute is needed and nothing walkable or blocking is lost.
-- New: a stone well at the middle with a cross of path stones, four planter boxes, two benches facing the well, hedge rows north and south
-- (open at the path), two big autumn trees, bushes, a pumpkin patch, hay, flowers, leaf piles and rocks, two
-- lantern posts, a firefly anchor and a ground-fog anchor. No tag, attribute, script or kept name.
local V2 = V2 or _G.VW_V2
assert(V2, "55_v2_garden: load 50_v2_lib first")

local ctx = V2.begin("Garden")
local G = V2.GRASS_TOP
local put, at = V2.put, V2.at
local rng = Random.new(5501)

local circles = {}
local function mark(x, z, r)
	table.insert(circles, { x, z, r })
end

put(ctx, "Centre", "Well_Stone", "GardenWell", at(-60, G, -28, 0))
mark(-60, -28, 4.2)
-- Path stones: a north-south arm (yaw 0) and an east-west arm (yaw 90) meeting at the well.
put(ctx, "Paths", "Path_Stones", "PathNorth", at(-60, G, -34.5, 0))
put(ctx, "Paths", "Path_Stones", "PathSouth", at(-60, G, -21.5, 0))
for i, x in ipairs({ -76.5, -67.5, -52.5, -43.5 }) do
	put(ctx, "Paths", "Path_Stones", "PathEastWest_" .. i, at(x, G, -28, 90))
end

-- Four planter boxes at the well's corners, two benches facing it.
for i, p in ipairs({ { -66, -32 }, { -54, -32 }, { -66, -24 }, { -54, -24 } }) do
	put(ctx, "Centre", "Planter_Box", "GardenPlanter_" .. i, at(p[1], G, p[2], 0))
	mark(p[1], p[2], 2.8)
end
put(ctx, "Centre", "Bench_Wood", "GardenBench_West", at(-65.6, G, -28, 90))
put(ctx, "Centre", "Bench_Wood", "GardenBench_East", at(-54.4, G, -28, 270))
mark(-65.6, -28, 2.2)
mark(-54.4, -28, 2.2)

-- Hedge rows along the north (z -35.4) and south (z -20.2) edges, open at the north-south path.
for i, x in ipairs({ -75, -69, -51, -45 }) do
	put(ctx, "Hedges", "Hedge_Block", "HedgeNorth_" .. i, at(x, G, -35.4, 0))
	put(ctx, "Hedges", "Hedge_Block", "HedgeSouth_" .. i, at(x, G, -20.2, 180))
	mark(x, -35.4, 3.4)
	mark(x, -20.2, 3.4)
end

-- Trees: two big autumn ones at the corners (the lever on the hub's triangle budget: the garden has no small ones); bushes at the ends.
put(ctx, "Trees", "Tree_Large_Orange", "GardenTreeOrange", at(-72.5, G, -30.5, 90))
put(ctx, "Trees", "Tree_Large_Red", "GardenTreeRed", at(-47.5, G, -25.5, 180))
mark(-72.5, -30.5, 3.2)
mark(-47.5, -25.5, 3.2)
for i, p in ipairs({ { -77.4, -23 }, { -77.6, -31.4 }, { -39.9, -33.6 }, { -40.4, -23.5 } }) do
	put(ctx, "Trees", "Bush_Round", "GardenBush_" .. i, at(p[1], G, p[2], i * 70))
	mark(p[1], p[2], 2.6)
end

-- Lantern posts where the arms cross.
put(ctx, "Lights", "Lantern_Post_A", "GardenLamp_West", at(-63, G, -26.2, 0))
put(ctx, "Lights", "Lantern_Post_A", "GardenLamp_East", at(-57, G, -30.2, 0))
mark(-63, -26.2, 1.4)
mark(-57, -30.2, 1.4)

-- The harvest: pumpkins in two patches, hay by the east tree.
put(ctx, "Props", "Pumpkin_Large", "Harvest_Large_1", at(-70.2, G, -24.5, 0))
put(ctx, "Props", "Pumpkin_Large", "Harvest_Large_2", at(-49.5, G, -31.5, 0))
put(ctx, "Props", "Pumpkin_Large", "Harvest_Large_3", at(-44, G, -26.5, 0))
mark(-70.2, -24.5, 1.8)
mark(-49.5, -31.5, 1.8)
mark(-44, -26.5, 1.8)
put(ctx, "Props", "Hay_Bale", "Harvest_Hay_1", at(-44.2, G, -30.2, 0))
mark(-44.2, -30.2, 2.6)

local avoid = V2.avoider(circles, { { -61.6, -58.4, -40, -16 }, { -80, -42, -29.6, -26.4 } })
local n = 0
n += V2.scatter(ctx, "Props", "Pumpkin_Small", "HarvestSmall", 6, { -78, -42, -34, -22 }, G, avoid, rng)
n += V2.scatter(ctx, "Props", "Flowers_Asters", "FlowersGarden", 9, { -78, -42, -34.5, -21 }, G, avoid, rng)
n += V2.scatter(ctx, "Props", "Grass_Tuft", "GrassGarden", 14, { -78, -42, -35, -21 }, G, avoid, rng)
n += V2.scatter(ctx, "Props", "Leaves_Pile", "LeavesGarden", 6, { -78, -42, -34, -22 }, G, avoid, rng)
n += V2.scatter(ctx, "Props", "Rock_Small", "RocksGarden", 3, { -78, -42, -34, -22 }, G, avoid, rng)

V2.anchor(ctx, "Fx", "FxAnchor_Fireflies", at(-60, 205, -28, 0), Vector3.new(30, 6, 12))
V2.anchor(ctx, "Fx", "FxAnchor_GroundFog", at(-60, 201.8, -28, 0), Vector3.new(34, 1.5, 12))

V2.publish(ctx)
local res = V2.verify("Garden")
return string.format("Garden built: %d models (%d scatter)\n%s", ctx.models, n, res:match('"issues":%b[]') .. " | tris " .. res:match('"tris":(%d+)') .. " | parts " .. res:match('"parts":(%d+)') .. " | lights " .. res:match('"lights":(%d+)') .. " | " .. res:match('"botWalks":%b{}') .. " | " .. res:match('"overlapsOtherZones":%b{}'))
