-- 70_town_locker.luau (VoxelWars slice 5, phase three). Send to execute_luau (Edit) with the lib loaded (_G.VW_V2) or concatenated in front;
-- needs ServerStorage.WorldKit. Rebuilds ServerStorage.MapTown.LockerBooth only: the west Locker, footprint x -104..-60, z 54..104, door
-- (-60, z 79) 12 x 14 facing +X, orange (#F0A020), wood floor, two front dormers. Interior (east frame): a solid counter (x -83..-80,
-- z 70..88, y 201.5..205.5; Juniper stands behind it at (-86, 79), the prompt anchor 3 studs in front at (-77, 79)), three wardrobes on the
-- back wall, a mirror, two mannequins, the dressing panel (x -100..-96, z 62..64; not named Screen), a rug, two chandeliers.
local V2 = V2 or _G.VW_V2
assert(V2, "70_town_locker: load 50_v2_lib first")
V2.ROOT = "MapTown"
local ctx = V2.begin("LockerBooth")
local HEX = "#F0A020"
local r = V2.room(ctx, { side = -1, z0 = 54, z1 = 104, dc = 79, dw = 12, hex = HEX, floorHex = "#A8743F", floorMat = Enum.Material.WoodPlanks, word = "LOCKER" })
local box, up, int = r.box, r.Upper, r.Interior
for i, z in ipairs({ 62, 90 }) do
	box(up, "Dormer_" .. i, 60, 67, 236.5, 243, z, z + 6, HEX)
	box(up, "Dormer_Window_" .. i, 59.7, 60, 238, 242, z + 1, z + 5, "#FFE9B0")
end
local WOOD, DARK = "#8B5A2B", "#6B4423"
box(int, "Counter", 80, 83, 201.5, 205.5, 70, 88, WOOD, { solid = true })
for i, z in ipairs({ 66, 77, 88 }) do
	box(int, "Wardrobe_" .. i, 97, 101, 201.5, 209.5, z, z + 8, DARK, { solid = true })
end
box(int, "Mirror", 89, 95, 203, 208, 57, 57.2, "#BFD9E8")
box(int, "Mannequin_1", 94, 96, 201.5, 207.5, 95.25, 96.75, "#E8D8C0")
box(int, "Mannequin_2", 88, 90, 201.5, 207.5, 95.25, 96.75, "#E8D8C0")
box(int, "DressingPanel", 96, 100, 201.5, 207.5, 62, 64, WOOD, { solid = true })
box(int, "Rug", 66, 76, 201.5, 201.6, 74, 84, "#9B2D30")
r.chandelier(1, 82, 66)
r.chandelier(2, 82, 92)
V2.publish(ctx)
return V2.verifyTown("LockerBooth")
