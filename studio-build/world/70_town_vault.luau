-- 70_town_vault.luau (VoxelWars slice 5, phase three). Send to execute_luau (Edit) with the lib loaded (_G.VW_V2) or concatenated in front;
-- needs ServerStorage.WorldKit. Rebuilds ServerStorage.MapTown.CrateStage only: the Vault, footprint x 60..104, z 54..104, door (60, z 79)
-- 12 x 14 facing -X, teal (#1F9E8F), slate floor, a south-east turret (x 94..104, z 94..104, y 222.5..250, cone to 260). No counter: two solid
-- plinths 6 x 3.5 x 6 (tops 205.0) at (86, 73) and (86, 85) carry the kept chest displays (Layout moves them there, yaw 90); the kept Beam
-- (86, 231.5, 79) rises between them through the roof. Round-ish vault door and hub on the back wall, two gold piles in the back corners,
-- barred windows on the north and south walls, two chandeliers. The kit word is Word_CHESTS.
local V2 = V2 or _G.VW_V2
assert(V2, "70_town_vault: load 50_v2_lib first")
V2.ROOT = "MapTown"
local ctx = V2.begin("CrateStage")
local HEX = "#1F9E8F"
local r = V2.room(ctx, { side = 1, z0 = 54, z1 = 104, dc = 79, dw = 12, hex = HEX, floorHex = "#6E6E78", floorMat = Enum.Material.Slate, word = "CHESTS" })
local box, up, int = r.box, r.Upper, r.Interior
box(up, "Turret_Body", 94, 104, 222.5, 250, 94, 104, HEX)
for i, w in ipairs({ 9, 7, 5, 3, 1.5 }) do
	box(up, "Turret_Cone_" .. i, 99 - w / 2, 99 + w / 2, 248 + 2 * i, 250 + 2 * i, 99 - w / 2, 99 + w / 2, "#146E64")
end
box(up, "Turret_Window_South", 96, 102, 238, 244, 104, 104.3, "#FFE9B0")
box(up, "Turret_Window_West", 93.7, 94, 238, 244, 96, 102, "#FFE9B0")
box(int, "Plinth_Wood", 83, 89, 201.5, 205, 70, 76, "#8F8A80", { solid = true })
box(int, "Plinth_Gem", 83, 89, 201.5, 205, 82, 88, "#8F8A80", { solid = true })
box(int, "VaultDoor", 100.4, 101, 203, 212, 74.5, 83.5, "#B0B0B8")
box(int, "VaultDoor_Hub", 100, 100.4, 206, 209, 77.5, 80.5, "#8F8F98")
box(int, "GoldPile_North", 96, 101, 201.5, 204, 57, 62, "#E0B030")
box(int, "GoldPile_South", 96, 101, 201.5, 204, 96, 101, "#E0B030")
box(int, "WindowPanel_North", 80, 86, 208, 214, 57, 57.3, "#3A3A42")
box(int, "WindowPanel_South", 80, 86, 208, 214, 100.7, 101, "#3A3A42")
for i, x in ipairs({ 81, 83, 85 }) do
	box(int, "WindowBar_North_" .. i, x - 0.2, x + 0.2, 208, 214, 56.9, 57, "#B0B0B8")
	box(int, "WindowBar_South_" .. i, x - 0.2, x + 0.2, 208, 214, 101, 101.1, "#B0B0B8")
end
r.chandelier(1, 82, 66)
r.chandelier(2, 82, 92)
V2.publish(ctx)
return V2.verifyTown("CrateStage")
