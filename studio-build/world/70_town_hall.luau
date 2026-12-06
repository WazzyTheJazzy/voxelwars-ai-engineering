-- 70_town_hall.luau (VoxelWars slice 5, phase three). Send to execute_luau (Edit) with the lib loaded (_G.VW_V2) or concatenated in front.
-- Rebuilds ServerStorage.MapTown.LeaderboardRow only (the Hall of Fame, north of the river): paving x -40..40, z -141..-101 (solid, top 201.5),
-- a 4-tall solid back wall at z -141..-139 and four PostLight lamps at (+-12, -116) and (+-36, -116). The three boards (Board_TopKills,
-- Board_BestStreak, Board_FastestWin, with their podiums and plates) are kept parts that Layout moves by (0, 0, -66) onto this paving; their
-- statues are made at run time.
local V2 = V2 or _G.VW_V2
assert(V2, "70_town_hall: load 50_v2_lib first")
V2.ROOT = "MapTown"
local ctx = V2.begin("LeaderboardRow")
V2.box(ctx, "Hall", "HallOfFame_Paving", -40, 40, 201, 201.5, -141, -101, "#B8B2A6", { solid = true })
V2.box(ctx, "Hall", "HallOfFame_BackWall", -40, 40, 201.5, 205.5, -141, -139, "#6E6E78", { solid = true })
for i, x in ipairs({ -36, -12, 12, 36 }) do
	V2.lamp(ctx, "Lamps", i, x, -116)
end
V2.publish(ctx)
return V2.verifyTown("LeaderboardRow")
