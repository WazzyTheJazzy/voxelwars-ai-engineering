-- 70_town_island.luau (VoxelWars slice 5, phase three: the town greybox). Send to execute_luau (Edit) with 50_v2_lib.luau concatenated in
-- front of it, or with the lib already loaded into _G.VW_V2. Rebuilds ServerStorage.MapTown.HubIsland only: five stepped underside layers
-- (the cliff art under the 320 x 290 island, none solid). GrassTop and the four EdgeWalls are kept parts moved by Layout, not built here.
local V2 = V2 or _G.VW_V2
assert(V2, "70_town_island: load 50_v2_lib first")
V2.ROOT = "MapTown"
local ctx = V2.begin("HubIsland")
local layers = { { 316, 8, 286, 195 }, { 280, 10, 250, 186 }, { 220, 12, 190, 175 }, { 140, 14, 110, 162 }, { 60, 14, 50, 148 } }
for i, l in ipairs(layers) do
	V2.boxc(ctx, "Underside", "Underside_" .. i, 0, l[4], 0, l[1], l[2], l[3], i % 2 == 1 and "#6B5B4E" or "#5A4B40")
end
V2.publish(ctx)
return V2.verifyTown("HubIsland")
