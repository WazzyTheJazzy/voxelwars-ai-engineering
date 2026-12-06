-- 70_town_spine.luau (VoxelWars slice 5, phase three). Send to execute_luau (Edit) with the lib loaded (_G.VW_V2) or concatenated in front.
-- Rebuilds ServerStorage.MapTown.Spine only: the north promenade, the two flat bridges (deck top 201.9, two 3-tall parapets each, 12 clear)
-- and the two bridge-head paving slabs north of the river.
local V2 = V2 or _G.VW_V2
assert(V2, "70_town_spine: load 50_v2_lib first")
V2.ROOT = "MapTown"
local ctx = V2.begin("Spine")
local box = V2.box
box(ctx, "Promenade", "Promenade_North", -118, 118, 201, 201.5, -87, -80, "#A59F93", { solid = true })
for _, b in ipairs({ { "NW", -54, -42 }, { "NE", 42, 54 } }) do
	box(ctx, "Bridge" .. b[1], "Bridge_" .. b[1] .. "_Deck", b[2], b[3], 201.4, 201.9, -104, -84, "#B0A99B", { solid = true })
	box(ctx, "Bridge" .. b[1], "Bridge_" .. b[1] .. "_Parapet_W", b[2] - 1, b[2], 201.5, 204.5, -104, -84, "#7D7D86", { solid = true })
	box(ctx, "Bridge" .. b[1], "Bridge_" .. b[1] .. "_Parapet_E", b[3], b[3] + 1, 201.5, 204.5, -104, -84, "#7D7D86", { solid = true })
end
box(ctx, "BridgeHeads", "BridgeHead_NW", -56, -40, 201, 201.5, -110, -101, "#B8B2A6", { solid = true })
box(ctx, "BridgeHeads", "BridgeHead_NE", 40, 56, 201, 201.5, -110, -101, "#B8B2A6", { solid = true })
V2.publish(ctx)
return V2.verifyTown("Spine")
