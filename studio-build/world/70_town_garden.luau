-- 70_town_garden.luau (VoxelWars slice 5, phase three). Send to execute_luau (Edit) with the lib loaded (_G.VW_V2) or concatenated in front.
-- Rebuilds ServerStorage.MapTown.Garden only (the park north-west of the river, x -156..-56, z -143..-101): four 6-wide gravel paths (solid, top
-- 201.5), the pond (a solid sand bed x -114..-86, z -132..-116, non-solid water 26 x 14, a 1-wide solid kerb ring with its top at 202.1), four
-- benches facing the pond (non-solid), eight trees (solid trunks on the grass) and six flower beds (non-solid).
local V2 = V2 or _G.VW_V2
assert(V2, "70_town_garden: load 50_v2_lib first")
V2.ROOT = "MapTown"
local ctx = V2.begin("Garden")
local box = V2.box
local PATH, STONE = "#BDB5A5", "#7D7D86"
box(ctx, "Paths", "GardenPath_South", -132, -56, 201, 201.5, -111, -105, PATH, { solid = true })
box(ctx, "Paths", "GardenPath_North", -130, -72, 201, 201.5, -141, -135, PATH, { solid = true })
box(ctx, "Paths", "GardenPath_West", -127, -121, 201, 201.5, -135, -111, PATH, { solid = true })
box(ctx, "Paths", "GardenPath_East", -81, -75, 201, 201.5, -135, -111, PATH, { solid = true })
box(ctx, "Pond", "PondBed", -114, -86, 201, 201.1, -132, -116, "#6B6F5A", { solid = true, mat = Enum.Material.Sand })
box(ctx, "Pond", "PondWater", -113, -87, 201.1, 201.8, -131, -117, "#3E8FC9", { tr = 0.4, ghost = true })
box(ctx, "Pond", "PondKerb_North", -114, -86, 201, 202.1, -132, -131, STONE, { solid = true })
box(ctx, "Pond", "PondKerb_South", -114, -86, 201, 202.1, -117, -116, STONE, { solid = true })
box(ctx, "Pond", "PondKerb_West", -114, -113, 201, 202.1, -131, -117, STONE, { solid = true })
box(ctx, "Pond", "PondKerb_East", -87, -86, 201, 202.1, -131, -117, STONE, { solid = true })
for i, b in ipairs({ { -107, -113.5, 180 }, { -93, -113.5, 180 }, { -107, -134, 0 }, { -93, -134, 0 } }) do
	V2.bench(ctx, "Benches", "GardenBench_" .. i, b[1], b[2], b[3])
end
for i, t in ipairs({ { -146, -116 }, { -146, -132 }, { -138, -124 }, { -66, -118 }, { -66, -132 }, { -62, -125 }, { -150, -104 }, { -70, -140 } }) do
	V2.tree(ctx, "Trees", "GardenTree_" .. i, t[1], t[2], i % 3 == 0 and "#D9822B" or "#5FA050", 201)
end
for i, x in ipairs({ -130, -118, -106, -80, -68, -60 }) do
	box(ctx, "Beds", "FlowerBed_" .. i, x - 1.5, x + 1.5, 201, 201.8, -104, -101, i % 2 == 0 and "#E0A030" or "#C75A8A")
end
V2.publish(ctx)
return V2.verifyTown("Garden")
