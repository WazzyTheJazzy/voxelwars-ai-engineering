-- 70_town_classes.luau (VoxelWars slice 5, phase three). Send to execute_luau (Edit) with the lib loaded (_G.VW_V2) or concatenated in front;
-- needs ServerStorage.WorldKit. Rebuilds ServerStorage.MapTown.ClassesHall only: the west Classes hall, footprint x -104..-60, z -20..44 (64
-- long: eight bays at a 6-stud pitch need 42 + 2 x 11), door (-60, z 12) 12 x 14 facing +X, blue (#2F7FD6), wood floor, three storeys (an
-- attic to 248.5, ridge 262.4) and the gate tower (x -70..-58, z 6..18, y 222.5..270, cone to 282) carrying the kit Word_CLASSES at full
-- scale on its front face (23.3 wide, past the tower's 12; half scale read too small at Gate L). Interior (east frame): a gold carpet, three chandeliers, two braziers, four banners, two weapon walls. The bays
-- (ClassesHall.Bays, kept, moved by Layout to x -100..-91) are not built here; nothing of this zone stands in their footprint.
local V2 = V2 or _G.VW_V2
assert(V2, "70_town_classes: load 50_v2_lib first")
V2.ROOT = "MapTown"
local ctx = V2.begin("ClassesHall")
local HEX = "#2F7FD6"
local r = V2.room(ctx, { side = -1, z0 = -20, z1 = 44, dc = 12, dw = 12, hex = HEX, floorHex = "#A8743F", floorMat = Enum.Material.WoodPlanks, upperTop = 248.5, word = "CLASSES", wordFace = 58 })
local box, up, int = r.box, r.Upper, r.Interior
box(up, "Tower_Body", 58, 70, 222.5, 270, 6, 18, HEX)
for i, w in ipairs({ 11, 9, 7, 5, 3, 1.5 }) do
	box(up, "Tower_Cone_" .. i, 64 - w / 2, 64 + w / 2, 268 + 2 * i, 270 + 2 * i, 12 - w / 2, 12 + w / 2, "#1B4F8F")
end
box(up, "Tower_Window_1", 57.7, 58, 240, 248, 8, 11, "#FFE9B0")
box(up, "Tower_Window_2", 57.7, 58, 240, 248, 13, 16, "#FFE9B0")
box(int, "Carpet", 63, 91, 201.5, 201.6, 9, 15, "#D8B040")
for i, z in ipairs({ -4, 12, 28 }) do
	r.chandelier(i, 82, z)
end
box(int, "Brazier_North", 69, 71, 201.5, 203.5, -13, -11, "#5A5A62")
box(int, "Brazier_South", 69, 71, 201.5, 203.5, 35, 37, "#5A5A62")
for i, x in ipairs({ 70, 90 }) do
	box(int, "Banner_North_" .. i, x - 1.5, x + 1.5, 207, 214, -17, -16.8, "#C9302C")
	box(int, "Banner_South_" .. i, x - 1.5, x + 1.5, 207, 214, 40.8, 41, "#C9302C")
end
box(int, "WeaponWall_North", 74, 96, 203, 208, -17, -16, "#6E6E78")
box(int, "WeaponWall_South", 74, 96, 203, 208, 40, 41, "#6E6E78")
V2.publish(ctx)
return V2.verifyTown("ClassesHall")
