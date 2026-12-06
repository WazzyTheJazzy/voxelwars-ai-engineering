-- 70_town_decor.luau (VoxelWars slice 5, phase three). Send to execute_luau (Edit) with the lib loaded (_G.VW_V2) or concatenated in front.
-- Rebuilds ServerStorage.MapTown.Decor only: the Lookout at the south end (paving x -24..24, z 131..144, a solid 48 x 3 x 0.6 edge rail at
-- z 143.4..144, a telescope, two benches facing out, a flag; Bridge_S lands on it), 18 trees (solid trunks on the grass) and 8 rocks in the
-- east and west bands outside the river (x +-132..+-160; reached by wading), and the north-east rock outcrop (x 120..160, z -145..-101, solid,
-- y 201..208; the architecture's x 122 start leaves a 2-stud lane against the yard fence, so it starts at 120) that keeps anyone out of the
-- Training gate's 16-stud range from behind the yard.
local V2 = V2 or _G.VW_V2
assert(V2, "70_town_decor: load 50_v2_lib first")
V2.ROOT = "MapTown"
local ctx = V2.begin("Decor")
local box = V2.box
box(ctx, "Lookout", "Lookout_Paving", -24, 24, 201, 201.5, 131, 144, "#B8B2A6", { solid = true })
box(ctx, "Lookout", "LookoutRail", -24, 24, 201.5, 204.5, 143.4, 144, "#6E6E78", { solid = true })
box(ctx, "Lookout", "Telescope_Post", 9.5, 10.5, 201.5, 204, 137.5, 138.5, "#4A4A52")
box(ctx, "Lookout", "Telescope_Tube", 9, 11, 204, 205.2, 137, 141, "#8F8F98")
V2.bench(ctx, "Lookout", "LookoutBench_1", -8, 140, 0)
V2.bench(ctx, "Lookout", "LookoutBench_2", 8, 140, 0)
box(ctx, "Lookout", "Flag_Pole", -19.5, -18.5, 201.5, 212, 138, 139, "#4A4A52")
box(ctx, "Lookout", "Flag_Cloth", -18.5, -14, 208, 211, 138.3, 138.7, "#C9302C")
local west = { { -142, -90 }, { -150, -70 }, { -140, -45 }, { -152, -20 }, { -143, 5 }, { -150, 30 }, { -141, 55 }, { -151, 80 }, { -144, 105 } }
local east = { { 141, -85 }, { 151, -60 }, { 139, -38 }, { 152, -10 }, { 142, 15 }, { 150, 50 }, { 140, 72 }, { 152, 95 }, { 143, 118 } }
local function canopy(i)
	return i % 4 == 0 and "#D9822B" or (i % 2 == 0 and "#4F8F45" or "#5FA050")
end
for i, t in ipairs(west) do
	V2.tree(ctx, "Trees", "TreeWest_" .. i, t[1], t[2], canopy(i), 201)
end
for i, t in ipairs(east) do
	V2.tree(ctx, "Trees", "TreeEast_" .. i, t[1], t[2], canopy(i + 1), 201)
end
for i, p in ipairs({ { -140, -60 }, { -155, 10 }, { -138, 70 }, { -152, 100 }, { 140, -30 }, { 152, 40 }, { 138, 90 }, { 150, 120 } }) do
	box(ctx, "Rocks", "Rock_" .. i, p[1] - 2, p[1] + 2, 201, 203.5, p[2] - 1.5, p[2] + 1.5, "#8A857E")
end
-- The architecture says x 122..160; that leaves a 2-stud lane between the yard's east fence (x 119..120) and the rock where a player could
-- stand at (121, -123), 6 studs from the gate anchor and outside the fence. Starting the rock at x 120 closes it (CORRECTION, see the report).
box(ctx, "Outcrop", "NE_Outcrop", 120, 160, 201, 208, -145, -101, "#7A7570", { solid = true })
V2.publish(ctx)
return V2.verifyTown("Decor")
