assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-35-marks-data.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1; Edit via execute_luau; READ ONLY; needs _G.D41 (d41-30) and _G.D4Install)
-- The FolkMark table as a working draft: _G.D41.marks[id] = { x, z, yaw, kind, y } for every MarkId, with the floor under it read from the world (never typed). yaw is the Y angle of
-- CFrame.Angles(0, rad(yaw), 0), whose LookVector is (-sin yaw, 0, -cos yaw): yaw 0 faces -Z, 90 faces -X, -90 faces +X, 180 faces +Z. "faces" is either a yaw number, a MarkId to face, or a { x, z }.
-- kinds: Walk (a point passed through), Stop (a pause of 8 s or less on the way, the only stops allowed on a Trail corridor), Gather (a stand-still spot at the stage: C), Tend (a bed spot: T),
-- Home (an adopted rig's home: H). Positions are report 140's / the architecture's; the X marks it leaves open are chosen here (comments say why). Edit the table, run again.
-- (Fix round 3 of report 159 added four rows, X_B1e, X_B1t, X_V2ae and X_V2at, so the table has 83 marks; the yaw of those four is typed as a number, not a MarkId to face, so that it equals the install's.
-- That run pasted this text into Studio with the comment lines between the rows left out: no code line differs.)
local D41: any = (_G :: any).D41
assert(D41, "run d41-30-proof-lib first")
local M: { [string]: any } = {}
local ORDER: { string } = {}
local function mk(id: string, x: number, z: number, kind: string, faces: any)
	assert(not M[id], "duplicate MarkId " .. id)
	M[id] = { id = id, x = x, z = z, kind = kind, faces = faces }
	table.insert(ORDER, id)
end
-- Hub: the stage crowd spots (report 140 2D; C1, C3 and C4 are not used)
-- report 140's C2 and C5 stay. C6..C10 are moved 1 to 7 studs (MarkIds kept): against the whole d4-98 set of 126 required routes (84 stall and podium routes AND the 42 own-bed Prize-trail routes;
-- report 140 measured the crowd against the first 84) their old places were 3.4, 0.2, 3.6, 1.5 and 3.2 studs from a Prize-trail route (Patches 4-6 cross the stage yard's south flank, Patch 4's
-- the north flank and the stage's green). Each new place meets every rule of report 140 2D as well (3-wide body free, >= 2 outside the cone, >= 3.4 from the loops, 2 from decor, clear of the subject).
-- C2 (the board regular's gather) moved by the follow-up of report 145 (item 3): (26, -9) was 11 studs from the weigh-in eye and its head filled the lower-left corner of every D 8 to D 14 shot. (19, -38) is out of
-- frame at D 4, 8, 14 and 20 in all three aspects (d41-72, third run), on the north walk's south edge 46.6 studs from the platform, 4.1 from the required routes of both dressings, 3.5 from the nearest leg (N4>N3),
-- its 3 x 5 x 3 body free of every collidable part (a first pick, (20, -38), stood on a bunting pole: d41-73, d41-74)
mk("C2", 19, -38, "Gather", { 46, 0 })
mk("C5", 46.5, 22, "Gather", { 46, 0 })
mk("C6", 49, 25.5, "Gather", { 46, 0 })
mk("C7", 59, 32, "Gather", { 46, 0 })
mk("C8", 62, 35, "Gather", { 46, 0 })
mk("C9", 54.5, -30.5, "Gather", { 46, 0 }) -- 4.6 outside the cone, 13.1 / 5.1 from the hub / own-bed routes; its leg to N6 runs 2.5 or more off the podium's steps (a spot at (53.5, -27.5) put that leg into Podium.Step2)
mk("C10", 58.5, -32.5, "Gather", { 46, 0 }) -- 4.0 outside the cone, 16.3 / 5.0; 4.5 from C9
-- L1 North Walk and Records (the loop's direction: east along the walk, back west along z -31)
mk("N1", -30, -41.5, "Walk", "N2")
mk("N2", -22, -41.5, "Stop", 0) -- the Records Board front
mk("N3", 3, -41.5, "Walk", "N4")
mk("N4", 28, -41.5, "Walk", "N5")
mk("N5", 43, -41.5, "Stop", 0) -- the Patch 3 front
mk("N6", 43, -31, "Walk", "N7")
mk("N7", 18, -31, "Walk", "N8")
mk("N8", -7, -31, "Walk", "N9")
mk("N9", -30, -31, "Walk", "N1")
-- L2 Stall plaza
mk("P1", -28, -12, "Walk", "P2")
mk("P2", -28, -3.5, "Stop", 90) -- the stall front
mk("P3", -28, 8, "Walk", "P4")
mk("P4", -10, 8, "Walk", "P5")
mk("P5", -10, -12, "Walk", "P1")
-- L3 South Walk
mk("S1", -30, 41.5, "Walk", "S2")
mk("S2", -6, 41.5, "Stop", 180) -- the Patch 5 front
mk("S3", 18, 41.5, "Walk", "S4")
mk("S4", 43, 41.5, "Stop", 180) -- the Patch 6 front
mk("S5", 43, 31, "Walk", "S6")
mk("S6", 18, 31, "Walk", "S7")
mk("S7", -7, 31, "Walk", "S8")
mk("S8", -30, 31, "Walk", "S1")
-- L4 Stage south flank
mk("F1", 34, 20, "Walk", "F2")
mk("F2", 44, 27, "Stop", -4) -- by the growers' row, facing the platform
mk("F3", 54, 34, "Walk", "F4")
mk("F4", 47, 39, "Walk", "F5")
mk("F5", 40, 33, "Walk", "F6")
mk("F6", 34, 27, "Walk", "F1")
-- L5 Field path (open dressing only)
mk("R1", 89, -62, "Stop", 0) -- the arch
mk("R2", 89, -92, "Walk", 0)
mk("R3", 89, -122, "Walk", 0)
mk("R4", 89, -140, "Walk", 0)
mk("R5", 91.5, -140, "Walk", 180)
mk("R6", 91.5, -122, "Walk", 180)
mk("R7", 91.5, -92, "Walk", 180)
mk("R8", 91.5, -62, "Walk", 180)
-- tend spots (2B's clear table), feet on Terrain
mk("T4W", 102, -165, "Tend", -90)
mk("T5W", 132, -165, "Tend", -90)
mk("T2R", 146, -115, "Tend", 0)
mk("T3R", 176, -115, "Tend", 0)
mk("T6R", 176, -179, "Tend", 180)
-- homes of the adopted rigs
mk("H_BOARD", -12.5, -45.5, "Home", 69.4)
mk("H_FERN", 58, 14, "Home", 90)
mk("H_THEO", 58, 20, "Home", 90)
mk("H_MABEL", 58, 26, "Home", 90)
-- connectors given in the architecture
mk("X_N1W", -44, -41.5, "Stop", 0)
mk("X_S1W", -44, 41.5, "Stop", 180)
mk("X_E1", 60, -41.5, "Walk", "X_E2")
mk("X_E2", 77, -41.5, "Walk", "X_E3")
mk("X_E3", 90, -45, "Walk", "X_G1")
mk("X_G1", 90, -56, "Walk", "R1")
-- connectors chosen here (the comment says why)
mk("X_F4S4", 45, 40.25, "Walk", "S4") -- F4 to S4 is 4.7 studs: the midpoint
mk("X_S8P3", -29, 19.5, "Walk", "P3") -- S8 to P3 is 23 studs: the midpoint
mk("X_P1N9", -20, -25, "Walk", "N9") -- P1 to N9: north-east of Green_PumpkinCluster_NW (x -31.5..-26.5, z -24..-20), which a mid-line point sits inside; 2.9 and 4.2 studs from it
mk("X_C2N3", 14, -25, "Walk", "N3") -- C2 to N3 was 39.8 studs: one connector over the lawn's north-east corner. With C2 on the north walk (report 145) it is optional: C2 to N3 is 16.4 studs along the walk (board_direct in d41-36); both chains are proved
mk("X_N3HB", -12.5, -41.5, "Walk", "H_BOARD") -- N3 to H_BOARD cuts the TrailFence_North corner at (-10, -45.5): up to the board from the lane, due south of Fairgoer4's home
-- N6 to C7 is 61 studs through the stage: the way over the green west of the weigh-in camera (x -12..-9, behind the eye for every D) in three legs of about 20, then S7
mk("X_N6C7", -9, -10, "Walk", "X_N6C7b")
mk("X_N6C7b", -10.5, 9, "Walk", "X_N6C7c")
mk("X_N6C7c", -12, 29, "Walk", "S7") -- west of Green_PumpkinCluster_South (x -7..-2, z 24.5..28.5), 2.5 from its corner at S7
mk("X_Y1", 50, 30.5, "Walk", "S5") -- the south flank's exit for the three growers' trips (their homes are 9 to 18 studs away)
mk("X_Y2", 52, -36.4, "Walk", "X_E1") -- on the line N6 to X_E1, for the north end of the trips
-- the field
mk("X_B1", 94, -148, "Walk", "X_V4") -- the BedWalk's west end, left of the first garland posts (x 99..101)
-- fix round 3 (report 159, report 154 issue #2): the BedWalk's south face is z -151, 3.0 studs from X_B1 along the leg X_B1 > X_V4, and the floor there steps from the slab (y 1.0) to the Terrain (0.02): an "e" mark
-- 0.01 stud inside the edge (so that a ray down meets the slab) and a "t" mark on the Terrain 1.03 studs beyond it on toward X_V4 (the first pick, 0.5 stud on at (94.96, -151.47), failed the proof's BODY test for the
-- leg that ends on it: d41-170), both on the leg's line and with its yaw (-15.5); d41-165 read the edge
mk("X_B1e", 94.83, -150.99, "Walk", -15.5)
mk("X_B1t", 95.12, -152.03, "Walk", -15.5)
mk("X_V4", 96.5, -157, "Walk", "T4W") -- on the approach to Bed 4's west spot; also the way up the strip west of Bed 4
mk("X_V5a", 96.5, -180.4, "Walk", "X_V5b") -- the back lane's west end (z -183.75 wall face .. -177 fence face)
mk("X_V5b", 113.5, -180.4, "Walk", "X_B2")
mk("X_B2", 131, -180.4, "Walk", "T5W") -- the Bed4/Bed5 gap's back mouth: the Jack piles fill the walk-side mouth in Halloween week
mk("X_V6", 156, -180.4, "Walk", "T6R")
-- Beds 2 and 3 rear spots (T2R, T3R) are reached along z -85 on the entrance side of the beds, clear of the race boards (posts z -121.5..-90.5) and PumpkinPile_1 (reaches z -106.5); the planner
-- climbs the 1-stud edge of the field path only head-on (perpendicular legs plan 1.000 both ways, diagonal ones 1.12 to 1.20 one way), so X_V2a is on the path and X_V2b the first terrain point due east
mk("X_V2a", 92.5, -85, "Walk", "X_V2b")
-- fix round 3 (report 159): the FieldPath's east face is x 94, 1.5 studs from X_V2a along the leg X_V2a > X_V2b: an "e" mark 0.01 stud inside it and a "t" mark on the Terrain 1.02 studs beyond it on toward X_V2b (yaw -90;
-- first picked 0.5 stud on, at (94.49, -85): BODY, d41-170)
mk("X_V2ae", 93.99, -85, "Walk", -90)
mk("X_V2at", 95.02, -85, "Walk", -90)
mk("X_V2b", 101, -85, "Walk", "X_V2c")
mk("X_V2c", 127, -85, "Walk", "X_V2")
mk("X_V2", 146, -100, "Walk", "T2R")
mk("X_V3", 174, -100, "Walk", "T3R")

local out = {}
local nofloor = {}
for _, id in ORDER do
	local m = M[id]
	local f, inst = D41.floorAt(m.x, m.z)
	if f then
		m.y = f.Y
		m.floor = inst and inst.Name or "?"
	else
		m.y = 0
		m.floor = "NONE"
		table.insert(nofloor, id)
	end
end
for _, id in ORDER do
	local m = M[id]
	local yaw = m.faces
	if type(yaw) == "string" then
		local t = M[yaw]
		assert(t, id .. " faces unknown mark " .. yaw)
		yaw = math.deg(math.atan2(-(t.x - m.x), -(t.z - m.z)))
	elseif type(yaw) == "table" then
		yaw = math.deg(math.atan2(-(yaw[1] - m.x), -(yaw[2] - m.z)))
	end
	m.yaw = math.floor(yaw * 10 + 0.5) / 10
end
D41.marks, D41.markOrder = M, ORDER
local kinds = {}
for _, id in ORDER do
	kinds[M[id].kind] = (kinds[M[id].kind] or 0) + 1
end
local kt = {}
for k, v in kinds do
	table.insert(kt, k .. "=" .. v)
end
table.sort(kt)
table.insert(out, string.format("%d marks (%s); no floor under: [%s]", #ORDER, table.concat(kt, " "), table.concat(nofloor, ", ")))
local floors = {}
for _, id in ORDER do
	local m = M[id]
	local k = string.format("%s y %.2f", m.floor, m.y)
	floors[k] = (floors[k] or 0) + 1
end
local ft = {}
for k, v in floors do
	table.insert(ft, k .. " x" .. v)
end
table.sort(ft)
table.insert(out, "floors: " .. table.concat(ft, "; "))
table.insert(out, string.format("C2: (%.1f, %.1f) y %.2f on %s, yaw %.1f", M.C2.x, M.C2.z, M.C2.y, M.C2.floor, M.C2.yaw))
return table.concat(out, "\n")
