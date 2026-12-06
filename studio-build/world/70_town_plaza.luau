-- 70_town_plaza.luau (VoxelWars slice 5, phase three). Send to execute_luau (Edit) with the lib loaded (_G.VW_V2) or concatenated in front;
-- needs ServerStorage.WorldKit (49_file_worldkit). Rebuilds ServerStorage.MapTown.Plaza only: ten paving slabs (solid, top 201.5), the fountain
-- (four solid rims, non-solid water, a solid column, bowl and top), the six mode statues (kit ModeStatue_*, base y 201.45, fronts turned to the
-- lane, Atomic), twelve PostLight lamps (solid posts, Neon heads with a PointLight Range 16, no shadows), four trees (solid trunks), six
-- benches and six planters (non-solid).
local V2 = V2 or _G.VW_V2
assert(V2, "70_town_plaza: load 50_v2_lib first")
V2.ROOT = "MapTown"
local ctx = V2.begin("Plaza")
local box = V2.box
for _, s in ipairs({
	{ "Square", -44, 44, -58, 50 }, { "West", -60, -44, -80, 50 }, { "East_N", 44, 60, -80, -4 }, { "East_S", 44, 60, 28, 50 },
	{ "NorthW", -44, -20, -80, -58 }, { "NorthE", 20, 44, -80, -58 }, { "StairW", -30, -20, 50, 62 }, { "StairE", 20, 30, 50, 62 },
	{ "Court_W", -60, -30, 50, 104 }, { "Court_E", 30, 60, 50, 104 },
}) do
	box(ctx, "Paving", "Paving_" .. s[1], s[2], s[3], 201, 201.5, s[4], s[5], "#B8B2A6", { solid = true })
end
local ST = "#B5AFA3"
box(ctx, "Fountain", "FountainRim_North", -10, 10, 201.5, 203, -14, -12.5, ST, { solid = true })
box(ctx, "Fountain", "FountainRim_South", -10, 10, 201.5, 203, 4.5, 6, ST, { solid = true })
box(ctx, "Fountain", "FountainRim_West", -10, -8.5, 201.5, 203, -12.5, 4.5, ST, { solid = true })
box(ctx, "Fountain", "FountainRim_East", 8.5, 10, 201.5, 203, -12.5, 4.5, ST, { solid = true })
box(ctx, "Fountain", "FountainWater", -8.5, 8.5, 201.7, 202.3, -12.5, 4.5, "#4DA3D9", { tr = 0.25, ghost = true })
box(ctx, "Fountain", "FountainColumn", -1.5, 1.5, 201.5, 207.5, -5.5, -2.5, ST, { solid = true })
box(ctx, "Fountain", "FountainBowl", -4, 4, 207.5, 208.5, -8, 0, ST)
box(ctx, "Fountain", "FountainTop", -1, 1, 208.5, 211.5, -5, -3, ST)
for _, s in ipairs({ { "BedWars", -28, 30, 90 }, { "SkyWars", 28, 30, 270 }, { "Duels", -28, 4, 90 }, { "TNTRun", 28, 4, 270 }, { "Spleef", -28, -22, 90 }, { "MurderMystery", 28, -22, 270 } }) do
	V2.put(ctx, "ModeStatues", "ModeStatue_" .. s[1], "ModeStatue_" .. s[1], V2.at(s[2], 201.45, s[3], s[4]), { atomic = true })
end
for i, p in ipairs({ { -20, 40 }, { 20, 40 }, { -20, 14 }, { 20, 14 }, { -20, -14 }, { 20, -14 }, { -20, -42 }, { 20, -42 }, { -38, 60 }, { 38, 60 }, { -38, 92 }, { 38, 92 } }) do
	V2.lamp(ctx, "Lamps", i, p[1], p[2])
end
V2.tree(ctx, "Trees", "Tree_NorthWest", -38, -50, "#5FA050")
V2.tree(ctx, "Trees", "Tree_NorthEast", 38, -50, "#5FA050")
V2.tree(ctx, "Trees", "Tree_SouthWest", -36, 44, "#D9822B")
V2.tree(ctx, "Trees", "Tree_SouthEast", 36, 44, "#D9822B")
for i, b in ipairs({ { 0, 10, 180 }, { 0, -18, 0 }, { -36, 17, 90 }, { 36, 17, 270 }, { -36, -9, 90 }, { 36, -9, 270 } }) do
	V2.bench(ctx, "Benches", "Bench_" .. i, b[1], b[2], b[3])
end
for i, p in ipairs({ { -57, -40 }, { -57, 30 }, { -57, 62 }, { 57, -40 }, { 57, 40 }, { 57, 62 } }) do
	box(ctx, "Planters", "Planter_" .. i, p[1] - 1.5, p[1] + 1.5, 201.5, 202.9, p[2] - 1.5, p[2] + 1.5, "#6B8E4E")
end
V2.publish(ctx)
return V2.verifyTown("Plaza")
