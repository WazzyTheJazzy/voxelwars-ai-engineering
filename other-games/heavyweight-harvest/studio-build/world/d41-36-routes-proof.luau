assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-36-routes-proof.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1; Edit via execute_luau; needs _G.D41 (d41-30, -32, -35) and _G.D4Install)
-- Every leg of every route of architecture-v2-drop4-1 B2's table, proved in each dressing of STATES ("preopen", "open", "halloween"; the world goes back to "preopen" afterwards, pcall'd):
-- planner Success at <= 1.03 x the straight leg, leg <= 30, no CROSSING, BODY clear, INSIDE 0, DECOR >= 1.5, and the subject rule (no overlap with the pumpkin, the display or the platform in the
-- real weigh-in shot, D 4 / 8 / 14 / 20 at 16:9 and 844 x 390). Field legs (a mark at x > 80 and z < -50) are skipped in "preopen": the gate is shut. PRINT_ALL lists every leg of the states named
-- there, the failures of every state are always listed. At the end: for every standing mark (Gather, Tend, Home) the nearest leg that does not start or end at it (a walker passing a person).
-- Fairgoer4's torsos are set non-colliding for the length of the run (the intended #64 world; the task changes five rigs and reports his) and put back, asserted.
-- (After the follow-up of report 145 his torsos are installed false, so the set and the put-back change nothing. Comment added after the last run; no code line is changed by it.)
-- The routes are B2's step lists with the connector chains this world needed (comments below say where and why). A leg that starts or ends at an H_ mark leaves the grower's own trolley out of the decor test.
local STATES = { "preopen", "open", "halloween" }
local PRINT_ALL = {} -- (the final run of report 141 printed every leg of "open"; the follow-up of report 145 prints the legs that touch C2 in every dressing and every failure)
local D41: any = (_G :: any).D41
local D4: any = (_G :: any).D4Install
assert(D41 and D4 and D41.marks and D41.subjectAt, "load d41-30, d41-32, d41-35 and d4-90-install first")
local M = D41.marks
local ROUTES: { [string]: string } = {
	-- B2: C5 F2 F3 F4 X_F4S4 S4 S3 S2 S1 X_S1W S1 S8 X_S8P3 P3 P2 P1 X_P1N9 N9 N1 X_N1W N1 N2 N3 N4 N5 N6 X_N6C7 C7 C5. N6 to C7 is 61 studs through the stage: the chain N6 N7 N8 X_N6C7 X_N6C7b X_N6C7c S7 S6 S5 C7
	-- crosses the green west of the weigh-in camera instead
	family = "C5 F2 F3 F4 X_F4S4 S4 S3 S2 S1 X_S1W S1 S8 X_S8P3 P3 P2 P1 X_P1N9 N9 N1 X_N1W N1 N2 N3 N4 N5 N6 N7 N8 X_N6C7 X_N6C7b X_N6C7c S7 S6 S5 C7 C5",
	family_child_anchor = "C5 C6 C5",
	family_child_linger = "C7 C8 C7",
	rosie = "C9 N6 N5 X_E1 X_E2 X_E3 X_G1 R1 R2 R3 R4 X_B1 X_V4 T4W X_V4 X_B1 R5 R6 R7 R8 X_G1 X_E3 X_E2 X_E1 N5 N6 C9",
	rosie_away = "C9 N6 N5 N4 N3 N2 N1 N9 N8 N7 N6 C9",
	-- B2: R4 X_B1 X_B2 T5W "back the same way". The Halloween Jack piles fill the Bed4/Bed5 gap 2 to 6 studs inside its walk-side mouth, so Bert enters the gap from its back mouth along the back lane
	-- (X_B2 is that mouth), and comes home by the east lane R5 to R8 as Rosie does (the west lane's R3 to R2 plans 1.16 times the straight line backwards)
	bert = "C10 N6 N5 X_E1 X_E2 X_E3 X_G1 R1 R2 R3 R4 X_B1 X_V4 X_V5a X_V5b X_B2 T5W X_B2 X_V5b X_V5a X_V4 X_B1 R5 R6 R7 R8 X_G1 X_E3 X_E2 X_E1 N5 N6 C10",
	bert_away = "C10 N6 N5 N4 N3 N4 N5 N6 C10",
	-- an optional way off the stage for Bert: C10 to N6 direct passes 1.6 studs from Rosie standing at C9 (the table at the end); via X_Y2 the same trip stays 3.8 studs from her both ways (the leg C10 > X_Y2
	-- passes 3.77 from C9, the leg X_Y2 > N6 6.4). X_Y2 > N6 and N6 > X_Y2 are in the growers' trips; C10 > X_Y2 and X_Y2 > C10 are proved here for the first time.
	-- (The comment said "4 or more" when this ran; 3.8 is the measured number, corrected afterwards. Nothing else in the file changed after the run.)
	bert_via_y2_out = "C10 X_Y2 N6",
	bert_via_y2_in = "N6 X_Y2 C10",
	-- B2: C2 X_C2N3 N3 H_BOARD (linger) N3 X_C2N3 C2; X_N3HB keeps the last leg off TrailFence_North's corner
	board = "C2 X_C2N3 N3 X_N3HB H_BOARD X_N3HB N3 X_C2N3 C2",
	-- (report 145, item 3) C2 moved to (19, -38) on the north walk, so the chain over X_C2N3 is a detour now but stays proved; the direct chain along the walk (C2 to N3 is 16.4 studs) is proved too and recommended
	board_direct = "C2 N3 X_N3HB H_BOARD X_N3HB N3 C2",
	-- B2: home X_Y1 X_Y2 X_E2 X_E3 X_G1 R1 R2 R3 X_V# T#R, back. X_Y1 and X_Y2 at (62, 8) and (62, -35) lie behind the scale, inside the weigh-in frame (any crossing of the middle band east of the camera
	-- overlaps it in the 2D test), so the trips leave the south flank west and cross the green with the family's chain; Fern and Theo leave the field path at X_V2a (z -85, head-on) and come back to R8
	trip_fern = "H_FERN X_Y1 S5 S6 S7 X_N6C7c X_N6C7b X_N6C7 N8 N7 N6 X_Y2 X_E1 X_E2 X_E3 X_G1 R1 X_V2a X_V2b X_V2c X_V2 T2R",
	trip_fern_back = "T2R X_V2 X_V2c X_V2b X_V2a R8 X_G1 X_E3 X_E2 X_E1 X_Y2 N6 N7 N8 X_N6C7 X_N6C7b X_N6C7c S7 S6 S5 X_Y1 H_FERN",
	trip_theo = "H_THEO X_Y1 S5 S6 S7 X_N6C7c X_N6C7b X_N6C7 N8 N7 N6 X_Y2 X_E1 X_E2 X_E3 X_G1 R1 X_V2a X_V2b X_V2c X_V2 X_V3 T3R",
	trip_theo_back = "T3R X_V3 X_V2 X_V2c X_V2b X_V2a R8 X_G1 X_E3 X_E2 X_E1 X_Y2 N6 N7 N8 X_N6C7 X_N6C7b X_N6C7c S7 S6 S5 X_Y1 H_THEO",
	trip_mabel = "H_MABEL X_Y1 S5 S6 S7 X_N6C7c X_N6C7b X_N6C7 N8 N7 N6 X_Y2 X_E1 X_E2 X_E3 X_G1 R1 R2 R3 R4 X_B1 X_V4 X_V5a X_V5b X_B2 X_V6 T6R",
	trip_mabel_back = "T6R X_V6 X_B2 X_V5b X_V5a X_V4 X_B1 R5 R6 R7 R8 X_G1 X_E3 X_E2 X_E1 X_Y2 N6 N7 N8 X_N6C7 X_N6C7b X_N6C7c S7 S6 S5 X_Y1 H_MABEL",
}
local legs: { { string } } = {}
local seen: { [string]: boolean } = {}
local usedBy: { [string]: { string } } = {}
local function addRoute(name: string, ids: { string })
	for i = 1, #ids - 1 do
		local key = ids[i] .. ">" .. ids[i + 1]
		if not seen[key] then
			seen[key] = true
			table.insert(legs, { ids[i], ids[i + 1] })
			usedBy[key] = {}
		end
		if not table.find(usedBy[key], name) then
			table.insert(usedBy[key], name)
		end
	end
end
for name, s in ROUTES do
	addRoute(name, string.split(s, " "))
end
table.sort(legs, function(a, b)
	return a[1] .. ">" .. a[2] < b[1] .. ">" .. b[2]
end)
local function isField(id: string): boolean
	local m = M[id]
	return m.x > 80 and m.z < -50
end
local out = {}
local f4 = workspace.Map.Hub.People.Fairgoer4
local f4was = f4.UpperTorso.CanCollide
D41.legResults = {}
local ok, err = pcall(function()
	f4.UpperTorso.CanCollide = false
	f4.LowerTorso.CanCollide = false
	for _, STATE in STATES do
		local results: { [string]: any } = {}
		table.insert(out, D4.dress(STATE):split("\n")[1])
		task.wait()
		D41.buildDecor()
		local t0 = os.clock()
		local n, fails, skipped, worstRatio, minDecor, maxLen = 0, 0, 0, 0, math.huge, 0
		local subjectFails = 0
		for _, lg in legs do
			local a, b = M[lg[1]], M[lg[2]]
			assert(a and b, "unknown mark in leg " .. lg[1] .. ">" .. lg[2])
			if STATE == "preopen" and (isField(lg[1]) or isField(lg[2])) then
				skipped += 1
				continue
			end
			local id = lg[1] .. ">" .. lg[2]
			local home = string.sub(lg[1], 1, 2) == "H_" or string.sub(lg[2], 1, 2) == "H_"
			local r = D41.leg(id, Vector3.new(a.x, a.y, a.z), Vector3.new(b.x, b.y, b.z), if home then "Hub.GrowerTrolleys" else nil)
			-- the subject rule on a leg at an H_ mark leaves out the first 5 studs from the home: Fern's own home (58, 14) overlaps the D20 pumpkin's rectangle (it did before 4.1; reported apart)
			local sa, sb = r.from, r.to
			if string.sub(lg[1], 1, 2) == "H_" and r.len > 5 then
				sa = r.from:Lerp(r.to, 5 / r.len)
			elseif string.sub(lg[2], 1, 2) == "H_" and r.len > 5 then
				sb = r.to:Lerp(r.from, 5 / r.len)
			end
			local sok, swhy = D41.legSubject(sa, sb)
			if not sok then
				r.pass = false
				table.insert(r.why, "SUBJECT " .. swhy)
				subjectFails += 1
			end
			results[id] = r
			n += 1
			if not r.pass then
				fails += 1
			end
			worstRatio = math.max(worstRatio, r.ratio)
			minDecor = math.min(minDecor, r.decor or math.huge)
			maxLen = math.max(maxLen, r.len)
			if PRINT_ALL[STATE] or not r.pass or lg[1] == "C2" or lg[2] == "C2" then
				table.insert(out, D41.legLine(r) .. "  [" .. table.concat(usedBy[id], ",") .. "]")
			end
		end
		table.insert(out, string.format("%s: %d legs run (%d skipped), %d failing (%d on the subject rule), worst ratio %.3f, longest %.1f, nearest decor %.2f; %.1f s", STATE, n, skipped, fails, subjectFails, worstRatio, maxLen, minDecor, os.clock() - t0))
		D41.legResults[STATE] = results
	end
end)
if not ok then
	table.insert(out, "ERROR: " .. tostring(err))
end
f4.UpperTorso.CanCollide = f4was
f4.LowerTorso.CanCollide = f4was
table.insert(out, D4.dress("preopen"):split("\n")[1])
table.insert(out, "Fairgoer4 torsos restored to " .. tostring(f4.UpperTorso.CanCollide) .. "/" .. tostring(f4.LowerTorso.CanCollide))
-- a walker passing a person who stands still: the nearest leg that does not start or end at the standing mark
for _, id in D41.markOrder do
	local m = M[id]
	if m.kind == "Gather" or m.kind == "Tend" or m.kind == "Home" then
		local best, who = math.huge, ""
		for _, lg in legs do
			if lg[1] ~= id and lg[2] ~= id then
				local a, b = M[lg[1]], M[lg[2]]
				local d = D41.pointSegDist(m.x, m.z, a.x, a.z, b.x, b.z)
				if d < best then
					best, who = d, lg[1] .. ">" .. lg[2]
				end
			end
		end
		table.insert(out, string.format("%-8s (%6.1f, %6.1f): nearest other leg %s at %.1f", id, m.x, m.z, who, best))
	end
end
return table.concat(out, "\n")
