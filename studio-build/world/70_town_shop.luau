-- 70_town_shop.luau (VoxelWars slice 5, phase three). Send to execute_luau (Edit) with the lib loaded (_G.VW_V2) or concatenated in front;
-- needs ServerStorage.WorldKit. Rebuilds ServerStorage.MapTown.ShopStall only: the east Shop, footprint x 60..104, z -80..-30, door (60, z -55)
-- 12 x 14 facing -X, purple (#7A4FD0), wood floor. Interior: a solid counter (x 80..83, z -64..-46, y 201.5..205.5; Maple stands behind it at
-- (86, -55), the prompt anchor 3 studs in front at (77, -55)), shelves on the back wall (x 98..101, 9 tall), crates and a sack on the north
-- wall, scales on the counter, two display tables, two chandeliers.
local V2 = V2 or _G.VW_V2
assert(V2, "70_town_shop: load 50_v2_lib first")
V2.ROOT = "MapTown"
local ctx = V2.begin("ShopStall")
local r = V2.room(ctx, { side = 1, z0 = -80, z1 = -30, dc = -55, dw = 12, hex = "#7A4FD0", floorHex = "#A8743F", floorMat = Enum.Material.WoodPlanks, word = "SHOP" })
local box, int = r.box, r.Interior
local WOOD, DARK = "#8B5A2B", "#6B4423"
box(int, "Counter", 80, 83, 201.5, 205.5, -64, -46, WOOD, { solid = true })
box(int, "Shelves_Back", 98, 101, 201.5, 210.5, -77, -33, DARK, { solid = true })
box(int, "Crate_1", 66, 69, 201.5, 204.5, -77, -74, "#B07A3C", { solid = true })
box(int, "Crate_2", 70, 73, 201.5, 204.5, -77, -74, "#B07A3C", { solid = true })
box(int, "Sack_1", 75, 77.5, 201.5, 203.5, -77, -74.5, "#D9C9A0")
box(int, "Scales", 81, 82.5, 205.5, 206.5, -56, -54, "#B0B0B8")
for i, z in ipairs({ -70, -40 }) do
	box(int, "DisplayTable_" .. i, 69.5, 74.5, 201.5, 204.5, z - 1.5, z + 1.5, WOOD, { solid = true })
end
r.chandelier(1, 82, -66)
r.chandelier(2, 82, -44)
V2.publish(ctx)
return V2.verifyTown("ShopStall")
