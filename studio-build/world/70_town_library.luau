-- 70_town_library.luau (VoxelWars slice 5, phase three). Send to execute_luau (Edit) with the lib loaded (_G.VW_V2) or concatenated in front;
-- needs ServerStorage.WorldKit. Rebuilds ServerStorage.MapTown.IndexLibrary only: the west Library, footprint x -104..-60, z -80..-30, door
-- (-60, z -55) 12 x 14 facing +X, pink (#D9479A), wood floor. V2.room gives the shell (Floor, Walls, Collision, Ceiling, Upper, InteriorVolume,
-- Facade, Interior); this adds the north-west turret (x -70..-60, z -80..-70, y 222.5..252, cone to 262) and the interior: a solid desk
-- (x -83..-80, z -60..-50, y 201.5..205.5) 3 studs behind the prompt anchor (-77, 203, -55), shelves round three walls, two reading tables,
-- a globe, a ladder, candles, two chandeliers. Coordinates below are the EAST frame (x mirrored for this west building).
local V2 = V2 or _G.VW_V2
assert(V2, "70_town_library: load 50_v2_lib first")
V2.ROOT = "MapTown"
local ctx = V2.begin("IndexLibrary")
local HEX = "#D9479A"
local r = V2.room(ctx, { side = -1, z0 = -80, z1 = -30, dc = -55, dw = 12, hex = HEX, floorHex = "#A8743F", floorMat = Enum.Material.WoodPlanks, word = "INDEX" })
local box, up, int = r.box, r.Upper, r.Interior
box(up, "Turret_Body", 60, 70, 222.5, 252, -80, -70, HEX)
for i, w in ipairs({ 9, 7, 5, 3, 1.5 }) do
	box(up, "Turret_Cone_" .. i, 65 - w / 2, 65 + w / 2, 250 + 2 * i, 252 + 2 * i, -75 - w / 2, -75 + w / 2, "#8E2D63")
end
box(up, "Turret_Window_Front", 59.7, 60, 238, 244, -77, -73, "#FFE9B0")
box(up, "Turret_Window_North", 62, 68, 238, 244, -80.3, -80, "#FFE9B0")
local WOOD, DARK = "#8B5A2B", "#6B4423"
box(int, "Desk", 80, 83, 201.5, 205.5, -60, -50, WOOD, { solid = true })
box(int, "Shelves_Back", 99, 101, 201.5, 210.5, -77, -33, DARK, { solid = true })
box(int, "Shelves_North", 75, 99, 201.5, 210.5, -77, -75.5, DARK, { solid = true })
box(int, "Shelves_South", 75, 99, 201.5, 210.5, -34.5, -33, DARK, { solid = true })
for i, z in ipairs({ -66, -44 }) do
	box(int, "ReadingTable_" .. i, 90.5, 95.5, 201.5, 204.5, z - 1.5, z + 1.5, WOOD, { solid = true })
	box(int, "Candles_" .. i, 92.5, 93.5, 204.5, 205.5, z - 0.5, z + 0.5, "#F5E6A8")
end
box(int, "Globe", 89, 91, 201.5, 203.5, -56, -54, "#3E7FB0")
box(int, "Ladder", 98, 99, 201.5, 209, -50, -48.5, WOOD)
r.chandelier(1, 82, -66)
r.chandelier(2, 82, -44)
V2.publish(ctx)
return V2.verifyTown("IndexLibrary")
