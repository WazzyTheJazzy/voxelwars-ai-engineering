-- 70_town_yard.luau (VoxelWars slice 5, phase three). Send to execute_luau (Edit) with the lib loaded (_G.VW_V2) or concatenated in front;
-- needs ServerStorage.WorldKit. Rebuilds ServerStorage.MapTown.TrainingYard only (north-east of the river): the dirt ground x 80..120,
-- z -140..-104 (solid, top 201.5), five solid fence pieces (1 wide, 3 tall) with the entrance gap in the west fence at z -115.4..-106.6, a
-- three-part arch over the gap carrying the kit Word_TRAINING at 0.7 scale, four archery targets and four hay bales (non-solid), and the
-- 8-wide path x 56..80, z -114..-106 that joins the NE bridge head. The four dummies are kept parts moved by (40, 0, -68) to (92/108, -130/-116);
-- TrainingService builds the gate at run time at (115, 201.5, -123) facing -X (pillars at z -129 and -117).
local V2 = V2 or _G.VW_V2
assert(V2, "70_town_yard: load 50_v2_lib first")
V2.ROOT = "MapTown"
local ctx = V2.begin("TrainingYard")
local box = V2.box
local FENCE = "#7A5230"
box(ctx, "Ground", "YardGround", 80, 120, 201, 201.5, -140, -104, "#8A5A3B", { solid = true })
box(ctx, "Ground", "YardPath", 56, 80, 201, 201.5, -114, -106, "#BDB5A5", { solid = true })
box(ctx, "Fence", "Fence_North", 80, 120, 201.5, 204.5, -140, -139, FENCE, { solid = true })
box(ctx, "Fence", "Fence_South", 80, 120, 201.5, 204.5, -105, -104, FENCE, { solid = true })
box(ctx, "Fence", "Fence_East", 119, 120, 201.5, 204.5, -139, -105, FENCE, { solid = true })
box(ctx, "Fence", "Fence_West_North", 80, 81, 201.5, 204.5, -139, -115.4, FENCE, { solid = true })
box(ctx, "Fence", "Fence_West_South", 80, 81, 201.5, 204.5, -106.6, -105, FENCE, { solid = true })
box(ctx, "Arch", "Arch_Post_North", 79, 81, 201.5, 208, -117.4, -115.4, "#6E6E78")
box(ctx, "Arch", "Arch_Post_South", 79, 81, 201.5, 208, -106.6, -104.6, "#6E6E78")
box(ctx, "Arch", "Arch_Lintel", 79, 81, 208, 210, -117.4, -104.6, "#8F8A80")
local word = V2.put(ctx, "Arch", "Word_TRAINING", "TrainingWord", V2.at(79 - 0.5 + 0.6 * 0.7, 210, -111, 270))
word:ScaleTo(0.7)
for i, x in ipairs({ 88, 96, 104, 112 }) do
	box(ctx, "Targets", "Target_" .. i, x - 1.5, x + 1.5, 202.5, 205.5, -138.9, -138.5, "#E8E0C8")
end
for i, p in ipairs({ { 84, -137 }, { 116, -137 }, { 116, -107 }, { 84, -107 } }) do
	box(ctx, "Hay", "Hay_" .. i, p[1] - 1, p[1] + 1, 201.5, 203.5, p[2] - 1, p[2] + 1, "#E0C060")
end
V2.publish(ctx)
return V2.verifyTown("TrainingYard")
