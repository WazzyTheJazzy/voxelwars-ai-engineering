assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-167-install-marks-load.luau (world-builder, giant-pumpkin v2 drop 4.1 fix round 3, world part, report 159; Edit via execute_luau; changes only the Luau table of the cached module _G.D41Install, nothing in the place)
-- (FIRST LOAD of the edge marks, with the t marks 0.5 stud beyond the face: X_B1t (94.96, -151.47) and X_V2at (94.49, -85). Superseded by d41-171, which moved both t marks to 1.0 stud and more beyond the face after the
-- proof's BODY test failed the legs that end on them, d41-169 first run and d41-170.)
-- The Studio session already holds the d41-90 module of report 145 (_G.D41Install, its code unchanged since). The file's MARKS table has 83 rows now (four edge marks added); pasting the whole 800-line file again would move
-- no code line, so this chunk puts the file's 83 rows (copied below from world/d41-90-install.luau, comments left out) into the cached module's MARKS table IN PLACE (the module's functions read that same table), after
-- checking that the 79 rows it replaces are exactly the 79 the file kept and that the four new ids are the only difference. Then it returns the module's status (FolkMark: 79 tagged of 83 until the apply).
local D: any = (_G :: any).D41Install
assert(D and D.MARKS and D.run, "no cached d41-90 module: run world/d41-90-install.luau with MODE status first")
local ROWS = {
	{ "C2", 19, -38, "Gather", -144.6 },
	{ "C5", 46.5, 22, "Gather", 1.3 },
	{ "C6", 49, 25.5, "Gather", 6.7 },
	{ "C7", 59, 32, "Gather", 22.1 },
	{ "C8", 62, 35, "Gather", 24.6 },
	{ "C9", 54.5, -30.5, "Gather", 164.4 },
	{ "C10", 58.5, -32.5, "Gather", 159 },
	{ "N1", -30, -41.5, "Walk", -90 },
	{ "N2", -22, -41.5, "Stop", 0 },
	{ "N3", 3, -41.5, "Walk", -90 },
	{ "N4", 28, -41.5, "Walk", -90 },
	{ "N5", 43, -41.5, "Stop", 0 },
	{ "N6", 43, -31, "Walk", 90 },
	{ "N7", 18, -31, "Walk", 90 },
	{ "N8", -7, -31, "Walk", 90 },
	{ "N9", -30, -31, "Walk", 0 },
	{ "P1", -28, -12, "Walk", -180 },
	{ "P2", -28, -3.5, "Stop", 90 },
	{ "P3", -28, 8, "Walk", -90 },
	{ "P4", -10, 8, "Walk", 0 },
	{ "P5", -10, -12, "Walk", 90 },
	{ "S1", -30, 41.5, "Walk", -90 },
	{ "S2", -6, 41.5, "Stop", 180 },
	{ "S3", 18, 41.5, "Walk", -90 },
	{ "S4", 43, 41.5, "Stop", 180 },
	{ "S5", 43, 31, "Walk", 90 },
	{ "S6", 18, 31, "Walk", 90 },
	{ "S7", -7, 31, "Walk", 90 },
	{ "S8", -30, 31, "Walk", -180 },
	{ "F1", 34, 20, "Walk", -125 },
	{ "F2", 44, 27, "Stop", -4 },
	{ "F3", 54, 34, "Walk", 125.5 },
	{ "F4", 47, 39, "Walk", 49.4 },
	{ "F5", 40, 33, "Walk", 45 },
	{ "F6", 34, 27, "Walk", 0 },
	{ "R1", 89, -62, "Stop", 0 },
	{ "R2", 89, -92, "Walk", 0 },
	{ "R3", 89, -122, "Walk", 0 },
	{ "R4", 89, -140, "Walk", 0 },
	{ "R5", 91.5, -140, "Walk", 180 },
	{ "R6", 91.5, -122, "Walk", 180 },
	{ "R7", 91.5, -92, "Walk", 180 },
	{ "R8", 91.5, -62, "Walk", 180 },
	{ "T4W", 102, -165, "Tend", -90 },
	{ "T5W", 132, -165, "Tend", -90 },
	{ "T2R", 146, -115, "Tend", 0 },
	{ "T3R", 176, -115, "Tend", 0 },
	{ "T6R", 176, -179, "Tend", 180 },
	{ "H_BOARD", -12.5, -45.5, "Home", 69.4 },
	{ "H_FERN", 58, 14, "Home", 90 },
	{ "H_THEO", 58, 20, "Home", 90 },
	{ "H_MABEL", 58, 26, "Home", 90 },
	{ "X_N1W", -44, -41.5, "Stop", 0 },
	{ "X_S1W", -44, 41.5, "Stop", 180 },
	{ "X_E1", 60, -41.5, "Walk", -90 },
	{ "X_E2", 77, -41.5, "Walk", -74.9 },
	{ "X_E3", 90, -45, "Walk", 0 },
	{ "X_G1", 90, -56, "Walk", 9.5 },
	{ "X_F4S4", 45, 40.25, "Walk", 122 },
	{ "X_S8P3", -29, 19.5, "Walk", -5 },
	{ "X_P1N9", -20, -25, "Walk", 59 },
	{ "X_C2N3", 14, -25, "Walk", 33.7 },
	{ "X_N3HB", -12.5, -41.5, "Walk", 0 },
	{ "X_N6C7", -9, -10, "Walk", 175.5 },
	{ "X_N6C7b", -10.5, 9, "Walk", 175.7 },
	{ "X_N6C7c", -12, 29, "Walk", -111.8 },
	{ "X_Y1", 50, 30.5, "Walk", 94.1 },
	{ "X_Y2", 52, -36.4, "Walk", -57.5 },
	{ "X_B1", 94, -148, "Walk", -15.5 },
	{ "X_B1e", 94.83, -150.99, "Walk", -15.5 },
	{ "X_B1t", 94.96, -151.47, "Walk", -15.5 },
	{ "X_V4", 96.5, -157, "Walk", -34.5 },
	{ "X_V5a", 96.5, -180.4, "Walk", -90 },
	{ "X_V5b", 113.5, -180.4, "Walk", -90 },
	{ "X_B2", 131, -180.4, "Walk", -176.3 },
	{ "X_V6", 156, -180.4, "Walk", -94 },
	{ "X_V2a", 92.5, -85, "Walk", -90 },
	{ "X_V2ae", 93.99, -85, "Walk", -90 },
	{ "X_V2at", 94.49, -85, "Walk", -90 },
	{ "X_V2b", 101, -85, "Walk", -90 },
	{ "X_V2c", 127, -85, "Walk", -51.7 },
	{ "X_V2", 146, -100, "Walk", 0 },
	{ "X_V3", 174, -100, "Walk", -7.6 },
}
local M: { any } = D.MARKS
local old: { [string]: any } = {}
for _, r in M do
	old[r[1]] = r
end
local same, added, changed = 0, {}, {}
for _, r in ROWS do
	local o = old[r[1]]
	if o == nil then
		table.insert(added, r[1])
	elseif o[2] == r[2] and o[3] == r[3] and o[4] == r[4] and o[5] == r[5] then
		same += 1
		old[r[1]] = nil
	else
		table.insert(changed, r[1])
		old[r[1]] = nil
	end
end
local dropped = {}
for id in old do
	table.insert(dropped, id)
end
assert(#ROWS == 83 and #changed == 0 and #dropped == 0 and #added == 4 and same == #M, `the file's table is not the cached table plus four rows: same {same}, added [{table.concat(added, ",")}], changed [{table.concat(changed, ",")}], dropped [{table.concat(dropped, ",")}], cached {#M}`)
for i = #M, 1, -1 do
	M[i] = nil
end
for i, r in ROWS do
	M[i] = r
end
return `cached MARKS: {same} rows unchanged, {#added} added ({table.concat(added, ", ")}), now {#M}\n` .. D.status()
