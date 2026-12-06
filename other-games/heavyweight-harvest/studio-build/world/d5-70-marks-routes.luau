assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d5-70-marks-routes.luau (world-builder, giant-pumpkin v2 drop 5 step 0 DRAFT: written in the repo, never run in Studio; Edit via execute_luau; READ ONLY; needs _G.D41 from d41-30)
-- The common ground of the Drop 5 proofs (d5-71 legs, d5-72 subject at the homes, d5-73 interaction points and the cart). It takes the place of d41-35's typed table: it READS the 83 FolkMark
-- attachments from the world (so the proof covers what stands, and a mark the install did not move shows up), builds _G.D41.marks / D41.markOrder in d41-35's shape ({ id, x, z, y, kind, floor, yaw })
-- so that d41-42-zone3.luau runs on it unchanged, checks the seven positions Drop 5 moves, and publishes _G.D5Proof = { marks, routes, legs, used, moved, reverse, standing, field }:
--   routes    the folk routes of Content.FolkRoutes as mark chains: the live 4.1.1 chains with the rebase's R2 and R7 inserted in trip_fern and trip_theo (World Layout 1; without them R1 > X_V2a is 43 studs)
--   legs      the distinct directed legs of those chains (a mark to the same mark is no leg): 132 (the architecture's number; 4.1.1 has 132 as well: R1>X_V2a and X_V2a>R8 go, R2>X_V2a and X_V2a>R7 come)
--   moved     the legs that touch a mark Drop 5 moves (H_FERN, H_MABEL, X_V2a, X_V2ae, X_V2at, X_V2b, X_V2c) and the three the rebase names (R2>X_V2a, X_V2a>R7, X_V2c>X_V2); reverse = the same legs the
--             other way round (the planner is not symmetric: a diagonal climb of the 1-stud path edge plans 1.12 to 1.20 one way), proved as extra legs "both directions"
--   standing  the marks where a person stands still (the interaction-point rule, decision 18 / Q8): EVERY mark a route step waits on, whatever its kind (pause, linger, tend, anchor, and the pairMark where
--             a follower stands meanwhile), so C7, C8 and H_BOARD (lingers) and C6 (a pairMark) are in it. It is read from Content.FolkRoutes when that loads (any step whose kind is not "walk"); the base it is
--             added to, and the whole of it when Content does not load, is the FolkMark kinds Stop, Gather, Tend and Home plus N3 (a pause in bert_away). 26 marks in 4.1.1 and in Drop 5 either way.
-- If ReplicatedStorage.Shared.Config.Content loads, its FolkRoutes are compared with the chains (an informational line: before the scripter's Content rows land, R2 and R7 are not in it yet).
local CS = game:GetService("CollectionService")
local D41: any = (_G :: any).D41
assert(D41, "run d41-30-proof-lib (and d41-32-subject-lib) first")

-- the seven marks Drop 5 moves: x, z (World Layout 1 and B2 of reports/v2/185); the install's A04 and A05 write them
local MOVED_MARKS: { [string]: { number } } = {
	H_FERN = { 58, 12 },
	H_MABEL = { 58, 28 },
	X_V2a = { 92.5, -104.5 },
	X_V2ae = { 93.99, -104.5 },
	X_V2at = { 95.02, -104.5 },
	X_V2b = { 110, -104.5 },
	X_V2c = { 128, -102.5 },
}
local EXPECT_MARKS = 83

local M: { [string]: any } = {}
local ORDER: { string } = {}
for _, inst in CS:GetTagged("FolkMark") do
	if inst:IsA("Attachment") then
		local id = tostring(inst:GetAttribute("MarkId"))
		assert(not M[id], "duplicate MarkId " .. id)
		local cf = inst.WorldCFrame
		local look = cf.LookVector
		M[id] = {
			id = id,
			x = cf.X,
			y = cf.Y,
			z = cf.Z,
			kind = tostring(inst:GetAttribute("Kind")),
			yaw = math.floor(math.deg(math.atan2(-look.X, -look.Z)) * 10 + 0.5) / 10,
			floor = if inst.Parent then inst.Parent.Name else "?",
		}
		table.insert(ORDER, id)
	end
end
table.sort(ORDER)
D41.marks, D41.markOrder = M, ORDER

local out: { string } = {}
local problems: { string } = {}
if #ORDER ~= EXPECT_MARKS then
	table.insert(problems, `{#ORDER} FolkMarks, expected {EXPECT_MARKS}`)
end
for id, want in MOVED_MARKS do
	local m = M[id]
	if not m then
		table.insert(problems, "no FolkMark " .. id)
	elseif math.abs(m.x - want[1]) > 0.02 or math.abs(m.z - want[2]) > 0.02 then
		table.insert(problems, string.format("%s is at (%.2f, %.2f), Drop 5 puts it at (%.2f, %.2f): stage A (A04, A05) is not applied, or the mark was moved by hand", id, m.x, m.z, want[1], want[2]))
	end
end

-- the Drop 5 chains. Each is a round trip over mark ids (Content.FolkRoutes steps; the child routes are the pair legs C5 C6 C5 and C7 C8 C7)
local ROUTES: { [string]: string } = {
	family = "C5 F2 F3 F4 X_F4S4 S4 S3 S2 S1 X_S1W S1 S8 X_S8P3 P3 P2 P1 X_P1N9 N9 N1 X_N1W N1 N2 N3 N4 N5 N6 N7 N8 X_N6C7 X_N6C7b X_N6C7c S7 S6 S5 C7 C5",
	rosie = "C9 N6 N5 X_E1 X_E2 X_E3 X_G1 R1 R2 R3 R4 X_B1 X_B1e X_B1t X_V4 T4W X_V4 X_B1t X_B1e X_B1 R5 R6 R7 R8 X_G1 X_E3 X_E2 X_E1 N5 N6 C9",
	rosie_away = "C9 N6 N5 N4 N3 N2 N1 N9 N8 N7 N6 C9 C9",
	bert = "C10 C10 X_Y2 N6 N5 X_E1 X_E2 X_E3 X_G1 R1 R2 R3 R4 X_B1 X_B1e X_B1t X_V4 X_V5a X_V5b X_B2 T5W X_B2 X_V5b X_V5a X_V4 X_B1t X_B1e X_B1 R5 R6 R7 R8 X_G1 X_E3 X_E2 X_E1 N5 N6 X_Y2 C10",
	bert_away = "C10 X_Y2 N6 N5 N4 N3 N4 N5 N6 X_Y2 C10 C10",
	board = "C2 N3 X_N3HB H_BOARD X_N3HB N3 C2",
	trip_fern = "H_FERN X_Y1 S5 S6 S7 X_N6C7c X_N6C7b X_N6C7 N8 N7 N6 X_Y2 X_E1 X_E2 X_E3 X_G1 R1 R2 X_V2a X_V2ae X_V2at X_V2b X_V2c X_V2 T2R X_V2 X_V2c X_V2b X_V2at X_V2ae X_V2a R7 R8 X_G1 X_E3 X_E2 X_E1 X_Y2 N6 N7 N8 X_N6C7 X_N6C7b X_N6C7c S7 S6 S5 X_Y1 H_FERN",
	trip_theo = "H_THEO X_Y1 S5 S6 S7 X_N6C7c X_N6C7b X_N6C7 N8 N7 N6 X_Y2 X_E1 X_E2 X_E3 X_G1 R1 R2 X_V2a X_V2ae X_V2at X_V2b X_V2c X_V2 X_V3 T3R X_V3 X_V2 X_V2c X_V2b X_V2at X_V2ae X_V2a R7 R8 X_G1 X_E3 X_E2 X_E1 X_Y2 N6 N7 N8 X_N6C7 X_N6C7b X_N6C7c S7 S6 S5 X_Y1 H_THEO",
	trip_mabel = "H_MABEL X_Y1 S5 S6 S7 X_N6C7c X_N6C7b X_N6C7 N8 N7 N6 X_Y2 X_E1 X_E2 X_E3 X_G1 R1 R2 R3 R4 X_B1 X_B1e X_B1t X_V4 X_V5a X_V5b X_B2 X_V6 T6R X_V6 X_B2 X_V5b X_V5a X_V4 X_B1t X_B1e X_B1 R5 R6 R7 R8 X_G1 X_E3 X_E2 X_E1 X_Y2 N6 N7 N8 X_N6C7 X_N6C7b X_N6C7c S7 S6 S5 X_Y1 H_MABEL",
	family_child_anchor = "C5 C6 C5",
	family_child_linger = "C7 C8 C7",
}
local LEGS: { { string } } = {}
local SEEN: { [string]: boolean } = {}
local USED: { [string]: { string } } = {}
local routeNames: { string } = {}
for name in ROUTES do
	table.insert(routeNames, name)
end
table.sort(routeNames)
for _, name in routeNames do
	local ids = string.split(ROUTES[name], " ")
	for i = 1, #ids - 1 do
		local a, b = ids[i], ids[i + 1]
		if a ~= b then
			assert(M[a], `route {name}: no FolkMark {a}`)
			assert(M[b], `route {name}: no FolkMark {b}`)
			local key = a .. ">" .. b
			if not SEEN[key] then
				SEEN[key] = true
				table.insert(LEGS, { a, b })
				USED[key] = {}
			end
			if not table.find(USED[key], name) then
				table.insert(USED[key], name)
			end
		end
	end
end
table.sort(LEGS, function(a, b)
	return a[1] .. ">" .. a[2] < b[1] .. ">" .. b[2]
end)
if #LEGS ~= 132 then
	table.insert(problems, `{#LEGS} distinct legs in the chains, the architecture says 132`)
end
local longest, longestId = 0, ""
for _, lg in LEGS do
	local a, b = M[lg[1]], M[lg[2]]
	local len = math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2)
	if len > longest then
		longest, longestId = len, lg[1] .. ">" .. lg[2]
	end
	if len > 30 then
		table.insert(problems, string.format("leg %s>%s is %.1f studs, past the 30-stud limit", lg[1], lg[2], len))
	end
end

-- the legs that touch a moved mark, and their reverse
local RENAMED_LEGS = { "R2>X_V2a", "X_V2a>R7", "X_V2c>X_V2", "H_FERN>X_Y1", "X_Y1>H_FERN", "H_MABEL>X_Y1", "X_Y1>H_MABEL" }
local MOVED: { { string } } = {}
local REVERSE: { { string } } = {}
for _, lg in LEGS do
	local key = lg[1] .. ">" .. lg[2]
	if MOVED_MARKS[lg[1]] or MOVED_MARKS[lg[2]] or table.find(RENAMED_LEGS, key) then
		table.insert(MOVED, lg)
		if not SEEN[lg[2] .. ">" .. lg[1]] then
			table.insert(REVERSE, { lg[2], lg[1] })
		end
	end
end
for _, key in RENAMED_LEGS do
	if not SEEN[key] then
		table.insert(problems, "the moved chains lack the leg " .. key)
	end
end

-- who stands still
local STANDING: { string } = {}
local standingSet: { [string]: boolean } = {}
for _, id in ORDER do
	local k = M[id].kind
	if k == "Stop" or k == "Gather" or k == "Tend" or k == "Home" then
		standingSet[id] = true
	end
end
standingSet.N3 = true -- a pause in bert_away ("Patch 2 front") on a Walk mark
for id in standingSet do
	table.insert(STANDING, id)
end
table.sort(STANDING)

-- Content.FolkRoutes, when it loads: its legs against the chains (informational), and its pauses and lingers added to the standing marks
local contentNote = "Content not read"
local okC, Content = pcall(function()
	return require(game:GetService("ReplicatedStorage").Shared.Config.Content)
end)
if okC and type(Content) == "table" and type(Content.FolkRoutes) == "table" then
	local live: { [string]: boolean } = {}
	for _, route in Content.FolkRoutes do
		local prev: string? = nil
		for _, step in route.steps do
			if step.kind ~= "walk" and M[step.mark] then
				standingSet[step.mark] = true -- a pause, a linger, a tend or an anchor: the person waits here
			end
			if prev and prev ~= step.mark then
				live[prev .. ">" .. step.mark] = true
			end
			prev = step.mark
			if step.pairMark and step.pairMark ~= step.mark then
				live[step.mark .. ">" .. step.pairMark] = true
				live[step.pairMark .. ">" .. step.mark] = true
				if M[step.pairMark] then
					standingSet[step.pairMark] = true -- the follower stands there meanwhile
				end
			end
		end
	end
	local missing, extra, nLive = {}, {}, 0
	for key in live do
		nLive += 1
		if not SEEN[key] then
			table.insert(extra, key)
		end
	end
	for key in SEEN do
		if not live[key] then
			table.insert(missing, key)
		end
	end
	table.sort(missing)
	table.sort(extra)
	contentNote = string.format("Content.FolkRoutes: %d live legs; not yet in Content (the Drop 5 chains need them): [%s]; in Content but not in the chains: [%s]", nLive, table.concat(missing, ", "):sub(1, 160), table.concat(extra, ", "):sub(1, 160))
	STANDING = {}
	for id in standingSet do
		table.insert(STANDING, id)
	end
	table.sort(STANDING)
end

local function isField(id: string): boolean
	local m = M[id]
	return m.x > 80 and m.z < -50
end
;(_G :: any).D5Proof = {
	marks = M,
	routes = ROUTES,
	legs = LEGS,
	used = USED,
	moved = MOVED,
	reverse = REVERSE,
	standing = STANDING,
	isField = isField,
	movedMarks = MOVED_MARKS,
}

local kinds: { [string]: number } = {}
for _, id in ORDER do
	kinds[M[id].kind] = (kinds[M[id].kind] or 0) + 1
end
local kt = {}
for k, v in kinds do
	table.insert(kt, k .. "=" .. v)
end
table.sort(kt)
table.insert(out, `{#ORDER} FolkMarks ({table.concat(kt, " ")}); {#LEGS} distinct directed legs (longest {longestId} {string.format("%.1f", longest)}); {#MOVED} moved legs + {#REVERSE} reverse legs; {#STANDING} standing marks`)
for id, want in MOVED_MARKS do
	local m = M[id]
	if m then
		table.insert(out, string.format("%-7s (%6.2f, %6.2f) y %.2f on %s, yaw %.1f  [Drop 5: (%.2f, %.2f)]", id, m.x, m.z, m.y, m.floor, m.yaw, want[1], want[2]))
	end
end
table.insert(out, contentNote)
local inSet: { [string]: boolean } = {}
for _, id in STANDING do
	inSet[id] = true
end
local lingers: { string } = {}
for _, id in { "C6", "C7", "C8", "H_BOARD", "N3" } do -- the lingers and pairs the rule must count (decision 18, Q8)
	table.insert(lingers, id .. (if inSet[id] then " yes" else " NO"))
	if not inSet[id] then
		table.insert(problems, "the stand-still set lacks " .. id)
	end
end
table.insert(out, `stand-still set, {#STANDING} marks; lingers and pairs in it: {table.concat(lingers, ", ")}`)
table.insert(out, if #problems == 0 then "MARKS AND ROUTES OK: the world holds the Drop 5 marks, 132 legs, none past 30" else "PROBLEMS: " .. table.concat(problems, " | "))
return table.concat(out, "\n")
