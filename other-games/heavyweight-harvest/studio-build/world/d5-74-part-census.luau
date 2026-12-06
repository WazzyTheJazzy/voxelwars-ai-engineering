assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d5-74-part-census.luau (world-builder, giant-pumpkin v2 drop 5 step 0 DRAFT: written in the repo, never run in Studio; Edit via execute_luau; READ ONLY; needs nothing else)
-- The part count per folder against the Part Budget of the layout plan (reports/v2/192, which supersedes architecture-v2-drop5's and rebase 185's: Hub 205, Boundary 45 new, the Map line 900), the Map
-- against its line (900; the hard limit is 1,200), and the tags the install creates against the Tags table. STAGE says what is expected: "0" the world as it stands today (4.1.1: 827), "A1" Drop 4.1.2 "The
-- fair grounds" (GM decision 31): stage A MINUS A04, A05 and A16, which ship with Drop 5's code (842: the layout, Boundary 42 of its line 45; A04 and A05 cost no part, A16's three signpost boards stay out; 843 with
-- A30's one planner guard, GM decision 32 / report 194b: the new folder Map/PlannerGuards, line 6; 847 with A14's four patch-strip caps, report 194d: Map/Patches 269 + 4 = 273, its line raised from 270 to 274),
-- "A" the whole stage A (850 with the guard and the caps), "AB" after stage B (888 of 900 with the guard and the caps, 883 without both: Boundary 42 of 45). The plan's 41 and 882 count no union split: North (396 studs) splits at d5-24's MAX_UNION_STUDS 240 into
-- BoundaryHedge_North_1 and _2, a second union booked from the plan's reserve (it allows up to 3 second unions; report 193 issue 2). BOUNDARY_SPLITS is the number of extra unions d5-24 makes (its summary
-- line says; one, North, is expected). The same numbers are in the switch's MODE "status" (it reads them from the pieces); this chunk needs no cache and can run on a fresh session.
-- Client-local parts (the line is <= 290 in the rebase, 185 in the blueprint) are not Map parts and not this install's: it adds none; the figure is Test 7's, measured in play.
-- DROP 4.1.4 "Marmalade's rounds" (report 209, GM decisions 55 and 59): CAT_PARKED = true reads the world after the park. Today's 3-part Map cat (Hub.SeedStall.Marmalade: Body, Head, Tail) is parked whole at
-- ServerStorage.D414Stage.Superseded.Marmalade (world/d414-90-cat-install.luau, MODE "park") and the walking cat is a CLIENT template (ReplicatedStorage.Assets.People.Marmalade, 8 unions, no Map part): the Hub goes
-- 200 -> 197 of its 205 line (Drop 5's A16 +2 still fits: 199; it was +3 before report 227b) and the Map 847 -> 844. The cat lines at the end check that the cat is where CAT_PARKED says and that the 21 CatMark attachments (not parts) stand.
-- DROP 5, CORE GAMES FIRST (Aiden, 2026-10-24, the Game Master's scope change): the release ships the MUST set. CORE_ONLY = true reads stage B as that release builds it: B01 (Mill Pond, GlasshouseGarden +8), B02 (Guess
-- stand, FestivalField +6), B03 (duck pond and spots, Near +4), B05 (the Kite Hill lookout: Steps, StepCheeks, KiteBench, Middle +3) and B06 (seats and reactions, 0 parts); B04 (the pull lanes, S1, Near +14) and B07 (the kite
-- game, S2, Middle +3) are held, and so are S3's RideSpot and the Tags they would add (GameStart 2, GameSign 3, RideSpot 0). The Map is then 868 of 900 (846 after stage A with A16's two boards, +22: B08's planner
-- guard counts one, B01..B05 the rest); CORE_ONLY = false is the whole stage B (886: +40, with B04's Tractor Pull signpost board and B08's guard) for the follow-up release.
-- DROP 5.1 (report 241): B04 (the pull lanes, with the Tractor Pull signpost board) and B07 (the kite game) are built: CORE_ONLY false reads the whole stage B (Map 886: Hub 200, Near 149, Middle 48), GameStart 6 (regatta 1,
-- guess 1, pull 3, kite 1), GameSign 5, RideSpot 1 (S3: B14 puts it on the big tractor's Trailer, 0 parts; RIDE_SPOT false reads RideSpot 0 before B14).
-- FIX PASS (report 227b, GM rulings): A16 builds Board_Regatta and Board_Kite only (Hub +2; Board_Pull is B04's, d5-21 PULL_BOARD_WITH_B04), B08 adds the second planner guard (PlannerGuards 2 of 6), and Trolley3 stands at
-- z 27 (A04): none of these changes the count of the other folders.
local STAGE = "AB" -- "0" | "A1" (Drop 4.1.2: stage A minus A04, A05, A16, with A30's planner guard and A14's four caps: 847) | "A" (the whole stage A: 849) | "AB" (886 whole, 868 with CORE_ONLY)
local CORE_ONLY = false -- true: Drop 5's core-games release (stage B without B04 (S1) and B07 (S2's game): 868); false: Drop 5.1, the whole stage B (886, report 241)
local RIDE_SPOT = true -- S3 (the trailer ride, prop 6): B14 (d5-25) puts the one RideSpot on the big tractor's Trailer, 0 parts: RideSpot 1 in the full stage B (the Game Master's follow-up of 2026-10-26); false before B14
local BOUNDARY_SPLITS = 1 -- extra hedge unions d5-24 makes (MAX_UNION_STUDS): North (396 studs) is two unions, booked from the plan's reserve of up to 3 second unions: Boundary 42 of 45, Map 883 of 900
local PLANNER_GUARDS = 1 -- A30 (GM decision 32, report 194b): the invisible 5 x 10 x 5 guard of Map/PlannerGuards, from the plan's reserve of 6: Map +1 (the 842 of the first build plus this)
local PATCH_CAPS = 4 -- A14 (report 194d, the designer's P3, GM yes): the invisible cap over each patch strip, Map/Patches/Cap_HedgeStrip_12/_23/_45/_56 (6 x 31.5 x 50, y 8.5..40): Patches +4, Map +4
local CAT_PARKED = true -- Drop 4.1.4 (report 209): today's 3-part Map cat is parked (Hub -3: 200 -> 197, Map 847 -> 844) and the walking cat is a client template (no Map part). false while the old cat still stands at the stall.
local CAT_STAGE_FINAL = true -- Drop 4.1.4's release preflight (GM decision 67) destroys ServerStorage.D414Stage (the parked cat): from then on nothing is parked and the undo is Version History. false while the stage still holds the parked cat.
local CS = game:GetService("CollectionService")
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local MAP = workspace:WaitForChild("Map")

local LINES: { [string]: number } = {
	["Hub"] = 205, ["Patches"] = 274, ["FairPaths"] = 35, ["Ground"] = 1, ["MorePatches"] = 30, ["MarketLane"] = 20, ["GlasshouseGarden"] = 25, ["FestivalField"] = 75,
	["Countryside/Near"] = 230, ["Countryside/Middle"] = 70, ["Countryside/Far"] = 30, ["Boundary"] = 45, ["PlannerGuards"] = 6,
}
local ORDER = { "Hub", "Patches", "FairPaths", "Ground", "MorePatches", "MarketLane", "GlasshouseGarden", "FestivalField", "Countryside/Near", "Countryside/Middle", "Countryside/Far", "Boundary", "PlannerGuards" }
local TODAY: { [string]: number } = {
	["Hub"] = 199, ["Patches"] = 269, ["FairPaths"] = 34, ["Ground"] = 1, ["MorePatches"] = 15, ["MarketLane"] = 7, ["GlasshouseGarden"] = 11, ["FestivalField"] = 55,
	["Countryside/Near"] = 177, ["Countryside/Middle"] = 42, ["Countryside/Far"] = 17, ["Boundary"] = 0, ["PlannerGuards"] = 0,
}
-- the part cost of each piece by folder (the pieces' delta tables of world/d5-21-pieces-a.luau, d5-24-pieces-layout.luau and d5-23-pieces-b.luau):
-- Near: A01 -24 (12 trees), A02 -6, A08 +1, A21 -2, A22 -4, A25 -4, A26 -2, A28 -1, A29 -4 = -46; MorePatches A09 +10; MarketLane A10 +10; GlasshouseGarden A06 -1 (Hedge_InnerEast) and A24 -1 (FenceRun_Back);
-- Hub A15 +1 (and A16 +2, held back from Drop 4.1.2: STAGE_A_HELD; the third board is B04's); Boundary 20 hedge unions + 20 caps + the LaneGate = 41, plus one per extra union (North's second: 42); Far 0 (A12 is dropped);
-- Patches A14 +4 (the strips are swaps, 0 parts; the four caps are new)
local STAGE_A: { [string]: number } = {
	["Countryside/Near"] = -24 - 6 + 1 - 2 - 4 - 4 - 2 - 1 - 4, ["MorePatches"] = 10, ["MarketLane"] = 10, ["GlasshouseGarden"] = -1 - 1, ["Hub"] = 1, ["Boundary"] = 41 + BOUNDARY_SPLITS, ["PlannerGuards"] = PLANNER_GUARDS, ["Patches"] = PATCH_CAPS,
}
local STAGE_A_HELD: { [string]: number } = { ["Hub"] = 2 } -- A16, the signpost's two new boards (Regatta, Kite): Drop 5's (A04 and A05 cost no part); the Tractor Pull board is B04's (Hub +1 in STAGE_B_FULL)
-- FestivalField is 4 + 2: the Guess cart is four TrolleyCart units, not two (GM decision 22), so stage B adds 40 in all (B04's pull board in the Hub and B08's planner guard included) and the Map is 886 after stage B
local STAGE_B_FULL: { [string]: number } = {
	["GlasshouseGarden"] = 8, ["FestivalField"] = 4 + 2, ["Countryside/Near"] = 4 + 14, ["Countryside/Middle"] = 3 + 3, ["Hub"] = 1, ["PlannerGuards"] = 1,
}
-- the core-games release: no pull lanes (B04: Near's 14 and the pull board) and no kite game (B07: Middle's 3 of the 6; B05's lookout is 3); B08's guard is in
local STAGE_B_CORE: { [string]: number } = {
	["GlasshouseGarden"] = 8, ["FestivalField"] = 4 + 2, ["Countryside/Near"] = 4, ["Countryside/Middle"] = 3, ["PlannerGuards"] = 1,
}
local STAGE_B = if CORE_ONLY then STAGE_B_CORE else STAGE_B_FULL
local expect: { [string]: number } = table.clone(TODAY)
if STAGE == "A1" or STAGE == "A" or STAGE == "AB" then
	for k, v in STAGE_A do
		expect[k] += v
	end
end
if STAGE == "A" or STAGE == "AB" then
	for k, v in STAGE_A_HELD do
		expect[k] += v
	end
end
if STAGE == "AB" then
	for k, v in STAGE_B do
		expect[k] += v
	end
end
if CAT_PARKED then
	expect["Hub"] -= 3 -- Drop 4.1.4: the old cat's Body, Head and Tail leave the Hub (parked in ServerStorage.D414Stage); the template is in ReplicatedStorage
end
local function parts(root: Instance?): number
	if not root then
		return 0
	end
	local n = if root:IsA("BasePart") then 1 else 0
	for _, d in root:GetDescendants() do
		if d:IsA("BasePart") then
			n += 1
		end
	end
	return n
end
local function at(path: string): Instance?
	local cur: Instance? = MAP
	for seg in string.gmatch(path, "[^/]+") do
		cur = if cur then cur:FindFirstChild(seg) else nil
	end
	return cur
end
local out: { string } = {}
local problems = 0
local total, expectTotal = 0, 0
for _, f in ORDER do
	local n = parts(at(f))
	total += n
	expectTotal += expect[f]
	local verdict = if n > LINES[f] then "OVER ITS LINE" elseif n ~= expect[f] then "DIFFERS from the install's count" else "ok"
	if n > LINES[f] or n ~= expect[f] then
		problems += 1
	end
	table.insert(out, string.format("%-20s %4d / line %3d | expected %4d | %s", f, n, LINES[f], expect[f], verdict))
end
local mapParts = parts(MAP)
table.insert(out, string.format("Map folders summed %d, Workspace.Map in all %d (expected %d for stage %s; the line is 900, the hard limit 1200)%s", total, mapParts, expectTotal, STAGE, if mapParts > 900 then " OVER THE LINE" else ""))
if mapParts > 900 or mapParts ~= expectTotal then
	problems += 1
end
-- (SitSpot 21: the Tags table says 22, decision 18 skips HayBaleStack_04's seat: SIT_SKIP in d5-23-pieces-b.luau)
local TAGS_FULL: { [string]: number } = { GameStart = 6, GameSign = 5, DuckSpot = 16, DuckHome = 1, PropReaction = 5, SitSpot = 21, RideSpot = if RIDE_SPOT then 1 else 0 }
-- core games first: GameStart 2 (regatta, guess), GameSign 3 (regatta, guess, ducks), RideSpot 0 (S3); SitSpot stays 21 (the Kite Hill bench is the lookout's)
local TAGS_CORE: { [string]: number } = { GameStart = 2, GameSign = 3, DuckSpot = 16, DuckHome = 1, PropReaction = 5, SitSpot = 21, RideSpot = 0 }
local TAGS = if CORE_ONLY then TAGS_CORE else TAGS_FULL
local tagWanted = STAGE == "AB"
local names: { string } = {}
for tag in TAGS do
	table.insert(names, tag)
end
table.sort(names)
local cells = {}
for _, tag in names do
	local n = #CS:GetTagged(tag)
	table.insert(cells, string.format("%s %d/%d", tag, n, if tagWanted then TAGS[tag] else 0))
	if n ~= (if tagWanted then TAGS[tag] else 0) then
		problems += 1
	end
end
table.insert(out, "tags (found / the Tags table once stage B is applied, else 0): " .. table.concat(cells, ", "))
-- the layout plan adds no tag: no boundary part is tagged
local boundaryTags = 0
local boundary = at("Boundary")
if boundary then
	for _, d in boundary:GetDescendants() do
		if #CS:GetTags(d) > 0 then
			boundaryTags += 1
		end
	end
end
table.insert(out, `tagged instances under Boundary: {boundaryTags} (must be 0: the plan adds no tag)`)
if boundaryTags > 0 then
	problems += 1
end
local storage = 0
for _, inst in game:GetService("ServerStorage"):GetDescendants() do
	if #CS:GetTags(inst) > 0 then
		storage += 1
	end
end
if storage > 0 then
	problems += 1
end
table.insert(out, `tagged instances under ServerStorage: {storage} (must be 0: the install keeps parked tags in attributes)`)
-- Drop 4.1.4: where the cat is (the stall's Marmalade, the one parked in ServerStorage.D414Stage.Superseded, the template in ReplicatedStorage.Assets.People) and the CatMark attachments (not BaseParts)
local stall = at("Hub/SeedStall")
local standing = if stall then stall:FindFirstChild("Marmalade") else nil
local stage = SS:FindFirstChild("D414Stage")
local superseded = if stage then stage:FindFirstChild("Superseded") else nil
local parkedCat = if superseded then superseded:FindFirstChild("Marmalade") else nil
local assets = RS:FindFirstChild("Assets")
local people = if assets then assets:FindFirstChild("People") else nil
local template = if people then people:FindFirstChild("Marmalade") else nil
local catMarks = #CS:GetTagged("CatMark")
table.insert(out, `Marmalade (Drop 4.1.4): at the stall {if standing then parts(standing) .. " parts" else "no"}, parked {if parkedCat then parts(parkedCat) .. " parts" else "no"}, client template {if template then parts(template) .. " parts" else "no"}, CatMark attachments {catMarks}; expected {if CAT_PARKED then (if CAT_STAGE_FINAL then "template, 21 marks, nothing parked (stage final)" else "parked, template, 21 marks") else "at the stall, nothing parked"}`)
if CAT_PARKED then
	if standing ~= nil or template == nil or catMarks ~= 21 or (parkedCat == nil) ~= CAT_STAGE_FINAL then
		problems += 1
	end
elseif standing == nil or parkedCat ~= nil then
	problems += 1
end
table.insert(out, if problems == 0 then "PART CENSUS: PASS" else `PART CENSUS: {problems} line(s) differ`)
return table.concat(out, "\n")
