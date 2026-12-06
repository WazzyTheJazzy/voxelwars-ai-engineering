assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d5-23-pieces-b.luau (world-builder, giant-pumpkin v2 drop 5 step 0 DRAFT: never run in Studio) -- STAGE B of the Drop 5 world install: the games' places, the builders and the pieces B01-B06 (the
-- Mill Pond with its Terrain, the Guess stand, the duck pond and the 16 spots, the pull lanes, Kite Hill, the seats and reactions). Load it after d5-21-pieces-a.luau and before the switch.
-- It registers its pieces with the lib and changes nothing in the place; world/d5-90-install.luau (loaded last) probes, applies and undoes them. Stage B builds on stage A (B06 stands on A10).
-- LAYOUT PLAN (reports/v2/192, drafted in report 187e): B01 puts the RegattaSign on the ground (centre y 2); B02 translates the whole Guess stand by (+13, 0, -2) and paints the GuessSpur; B03 paints the
-- NestPath; B04 moves the PullSign to (78.8, 2, -134) facing -X and the tractor's lap to the north headland (TractorRoute W01 (26, 0, -153), W02 (68, 0, -153)); B05 builds the three flights 8 wide with
-- landings and puts the KiteSign at the hill's foot (272, 2, 141) facing -X. Stage B runs only after the layout gate (world/d5-75 and d5-76) has passed.
-- CORE GAMES FIRST (Aiden, 2026-10-24, the Game Master's scope change): the release ships the blueprint's MUST set. B04 (the pull lanes, S1) is HELD whole, and Kite Hill (S2) is split: B05 is the lookout the
-- Scope cut keeps (the three flights of steps, the bench and its two SitSpots: prop 7 and the duckling spot at the windmill door need the no-jump way up) and B07 is the kite GAME (KiteStand with its start
-- prompt, FlyerSpots and camera, KiteRack, KiteSign), HELD with B04 in d5-90's HOLD table. B06 has no RideSpot row (S3, prop 6: B14 in d5-25). The follow-up release applies B04 and B07
-- through the same switch (ONLY = { "B04", "B07" }, or empty HOLD and apply stage B).
-- FIX PASS (report 227b, the Game Master's rulings on report 227): B08 is the planner guard at Hub.Decor.HayBaleStack_03 (A30's reserve: 2 of 6) with the two signpost boards that hang at head height made
-- walk-through; DuckSpot 04 stands at the green's south-east pumpkin cluster; the Tractor Pull signpost board is B04's (d5-21's A16 hands its row over through EXPORT.pullBoardRow, so the unit waits staged in
-- ServerStorage.Drop5Stage.New until the pull lanes ship); and Trolley3 stands at z 27 (A04, d5-21).
-- DROP 5.1 (report 241): B04 (the pull lanes) and B07 (the kite game) MOVED to world/d5-25-pieces-drop51.luau, which is loaded after this file; there their GameStart marks stand 4 studs above the ground (a
-- ProximityPrompt shows only while its point is on screen). The guess stand's GuessAnchor below stands at y 4 for the same reason (it was y 1; Studio already held 4.0).
local L = (_G :: any).D5Lib
assert(L, "load world/d5-20-lib.luau first (and d5-22-models, d5-12-terrain before it)")

-- SitSpots the install leaves out, by the path of the prop that would hold them. Hub/Decor/HayBaleStack_04's spot at (-20, 0) is 8.7 studs from P2 (the stall front's pause mark at (-28, -3.5)) and
-- the interaction-point rule (reports/v2/185 World Layout 4) asks a SitSpot 14 from every stand-still mark. An exhaustive scan of the stack's whole top face (x -21.5..-18.5, z -2.25..2.25, every 0.05
-- stud) finds no point farther than 11.1 studs from P2, so no spot of that SitGroup passes. Decision 18 (report 187b): skipped, SitSpot is 21 (Hub 7: the green's picnics 4 and stacks 3). The blueprint's
-- 22 comes back by emptying this table ( {} ) and re-running this file, if a seat is found elsewhere on the green (see the report: Green_SignpostPlanter and Green_LeafPile_SouthWest pass).
local SIT_SKIP: { [string]: boolean } = { ["Hub/Decor/HayBaleStack_04"] = true }
-- the trailer ride (S3, prop 6): its RideSpot row MOVED to world/d5-25-pieces-drop51.luau as piece B14 (report 241, the delta 5.3: its own piece, so B06's 21 seats are never re-applied); B06 has no RideSpot row

local ATTPOS = L.ATTPOS
local BOX = L.BOX
local CS = L.CS
local EXPORT = L.EXPORT
local NEW = L.NEW
local PRECISE = L.PRECISE
local PROP = L.PROP
local V3 = L.V3
local addPrompt = L.addPrompt
local attach = L.attach
local boxesOf = L.boxesOf
local decode = L.decode
local dropDoubled = L.dropDoubled
local dropParts = L.dropParts
local floorAt = L.floorAt
local fuse = L.fuse
local hayBenchBoxes = L.hayBenchBoxes
local mergeParts = L.mergeParts
local newPart = L.newPart
local piece = L.piece
local place = L.place
local POSE = L.POSE
local scratch = L.scratch
local solo = L.solo


-- ================================================================ STAGE B builders (the games' places)
-- A unit is a Folder (or a part) under workspace.D5Temp named like its path's last segment; every Attachment is parented to a part of the unit and positioned in the world.
local function unitFolder(name: string): Folder
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = scratch()
	return f
end
local function sitSpot(host: BasePart, name: string, pos: Vector3, look: Vector3, group: string): Attachment
	local a = attach(host, name, pos, look, { "SitSpot" }, { SitGroup = group })
	addPrompt(a, "SitPrompt")
	return a
end
local function gameStart(host: BasePart, name: string, pos: Vector3, gameId: string, lane: number?): Attachment
	local attrs: { [string]: any } = { GameId = gameId }
	if lane then
		attrs.Lane = lane
	end
	local a = attach(host, name, pos, nil, { "GameStart" }, attrs)
	addPrompt(a, "StartPrompt")
	return a
end

-- ---------------------------------------------------------------- the Mill Pond (GlasshouseGarden.MillPond): Dock x 90..96, z 70..134 (top y 1), six lanes 10 apart, the finish banner
local LANE_Z = { 77, 87, 97, 107, 117, 127 }
local function buildMillPond(): Instance
	local folder = unitFolder("MillPond")
	-- the Dock hosts the attachments (the blueprint names them under Dock; an Attachment needs a part, so they sit on Dock.Planks)
	-- (a part that holds separate pieces, the seven rope posts here, collides Precise: a Box union would collide as its bounding box, one long invisible rail along the dock's edge)
	local dock = place("Dock", { pivot = CFrame.new(93, 0, 102), name = "Dock", parent = folder, expect = { "Planks", "Posts" }, collision = { Posts = PRECISE }, flags = { Planks = { CanCollide = true }, Posts = { CanCollide = true } } })
	local planks = dock:FindFirstChild("Planks") :: BasePart
	gameStart(planks, "StartPromptAnchor", V3(93, 2.5, 72), "regatta", nil)
	for k, z in LANE_Z do
		attach(planks, "Lane" .. k .. "Start", V3(102, 0.5, z), V3(1, 0, 0), nil, nil)
		attach(planks, "Lane" .. k .. "Exit", V3(93, 1.5, z), nil, nil, nil)
	end
	attach(planks, "GameCamera", V3(80, 14, 102), V3(1, 0, 0), nil, nil)
	attach(planks, "PondCentre", V3(134, 0, 102), nil, nil, nil)
	attach(planks, "DockBoardAnchor", V3(93, 5, 79), nil, nil, nil) -- the rebase (A4) lowers it from y 9 so the board stays under the HUD row from the start prompt
	-- the ropes start at the dock's rope posts (report 190b #4, 187d): x 95.75..167.75 (the first 0.25 stud inside the deck's east face at x 96), so the pivot is x 132 (it was 133 for the ropes' old x 98.25..167.75)
	place("LaneRopes", { pivot = CFrame.new(132, 0, 102), name = "LaneRopes", parent = folder, expect = { "Floats", "Ropes" }, flags = { Ropes = { CanCollide = false }, Floats = { CanCollide = false } } })
	place("FinishBanner", { pivot = CFrame.new(166.5, 0, 102), name = "FinishBanner", parent = folder, expect = { "Banner", "Posts" }, collision = { Posts = PRECISE }, flags = { Posts = { CanCollide = true }, Banner = { CanCollide = false } } })
	-- two hay benches 6 x 2 x 2 on the north bank, seat side to +Z (the pond), four SitSpots
	local benches: { any } = {}
	for _, cx in { 112, 140 } do
		for _, b in hayBenchBoxes(cx, 64, 6, false) do
			table.insert(benches, b)
		end
	end
	local hb = fuse("HayBenches", CFrame.identity, benches, { collision = PRECISE, cc = true, cq = true, ct = false, parent = folder }) -- two benches 28 studs apart in one union: Precise keeps the gap open
	for i, s in { { 112, -1.5 }, { 112, 1.5 }, { 140, -1.5 }, { 140, 1.5 } } do
		sitSpot(hb, "SitSpot" .. i, V3(s[1] + s[2], 2, 64), V3(0, 0, 1), if i <= 2 then "MillBench1" else "MillBench2")
	end
	-- the sign stands at z 64, 6 studs north of the dock's north end (it was z 66): at z 66 its west end (x 93.5) left the 7-stud route agent no way down the dock's approach (x 90..93.5: the agent needs 3.5 clear of the
	-- sign), so the planner took 40.8 studs round the sign for the last 10.9 and R08 read 10.2 s against 9.0 (report 227, measured by moving the sign: z 64 or x 99.5 restores the straight 10.9; z 64 keeps it beside the approach)
	newPart("RegattaSign", V3(6, 4, 0.4), CFrame.new(96.5, 2, 64), "#f3e3c3", { cc = true, tags = { "GameSign" }, attrs = { GameId = "regatta" }, parent = folder })
	return folder
end

-- ---------------------------------------------------------------- the Guess stand (FestivalField.GuessStand): the cart centred at (118, 0, -84), the stake, the sign
-- LAYOUT PLAN (192 section 4, G2): at (105, -82) the mystery pumpkin's footprint sat 2.5 studs from the week race board, which cannot move (it anchors the trips' crossing band at z -104.5, rebase 1 A05), so
-- the whole unit is translated rigidly by (+13, 0, -2) (GUESS_SHIFT), which keeps report 187d's proved sightlines exactly; the GuessSign also stands on the ground (centre y 2, no longer 2.5).
local GUESS_SHIFT = V3(13, 0, -2)
-- GM decision 22 (the designer's call, report 190): the 4 x 3 TrolleyCart is too small for a pumpkin up to 11.4 studs wide, so StandCart is four TrolleyCart units in a 2 x 2 bed, 8 x 6 studs, the
-- long (4-stud) axis of each unit along x: x 101..109 (the old two-cart bed's x), z -85..-79. The hay top stays y 1.5 (every unit's rim and hay are flush at 1.5), so the PumpkinMark and the
-- pumpkin do not move: the pumpkin sits on the corner where the four rims meet.
local CART_UNITS = {
	{ name = "CartNorthWest", x = 103 + GUESS_SHIFT.X, z = -83.5 + GUESS_SHIFT.Z },
	{ name = "CartNorthEast", x = 107 + GUESS_SHIFT.X, z = -83.5 + GUESS_SHIFT.Z },
	{ name = "CartSouthWest", x = 103 + GUESS_SHIFT.X, z = -80.5 + GUESS_SHIFT.Z },
	{ name = "CartSouthEast", x = 107 + GUESS_SHIFT.X, z = -80.5 + GUESS_SHIFT.Z },
}
local function buildGuessStand(): Instance
	local folder = unitFolder("GuessStand")
	local stand = Instance.new("Model")
	stand.Name = "StandCart"
	stand.Parent = folder
	local cm = decode("TrolleyCart")
	local anchorHost: BasePart? = nil -- the first unit carries the three Attachments, as the left cart did
	for _, u in CART_UNITS do
		local unit = fuse(u.name, CFrame.identity, boxesOf(cm, "Cart", u.x, 0, u.z, nil), { collision = BOX, cc = true, cq = true, ct = false, parent = stand })
		anchorHost = anchorHost or unit
	end
	assert(anchorHost, "StandCart: no unit built")
	stand.WorldPivot = CFrame.new(V3(105, 0, -82) + GUESS_SHIFT)
	attach(anchorHost, "PumpkinMark", V3(105, 1.5, -82) + GUESS_SHIFT, nil, nil, nil)
	-- the guess stand's start mark stands 4 studs above the ground (report 241: a ProximityPrompt shows only while its point is on screen; at y 1 a close camera lost it and E did nothing)
	gameStart(anchorHost, "GuessAnchor", V3(97.5, 4, -82) + GUESS_SHIFT, "guess", nil)
	attach(anchorHost, "GameCamera", V3(90, 9, -70) + GUESS_SHIFT, V3(105 - 90, 3 - 9, -82 + 70), nil, nil)
	solo("GuessTag", "Stake", CFrame.new(V3(98.5, 0, -79) + GUESS_SHIFT) * CFrame.Angles(0, math.rad(90), 0), { collision = BOX, cc = true, cq = true, ct = false, parent = folder })
	-- the sign at (97, 0, -74), still facing +Z (report 190b Part 3; the blueprint's z -76 hid 58 percent of the stake card from the GameCamera, 187c measured it): from (90, 9, -70) the board is then below the
	-- line to the card (0 of 121 samples hidden) and to the mystery pumpkin at every size; its south face is 1.1 studs from Border.Bales' corner (they share only x 100) and 2.1 from the largest pumpkin's footprint
	newPart("GuessSign", V3(6, 4, 0.4), CFrame.new(V3(97, 2, -74) + GUESS_SHIFT) * CFrame.Angles(0, math.rad(180), 0), "#f3e3c3", { cc = true, tags = { "GameSign" }, attrs = { GameId = "guess" }, parent = folder })
	return folder
end

-- ---------------------------------------------------------------- the duck pond (Countryside.Near.DuckPond) and the 16 spots (Countryside.Near.DuckSpots)
local function buildDuckPond(): Instance
	local folder = unitFolder("DuckPond")
	local nest = place("DuckHouse", { pivot = CFrame.new(-3, 0, -143) * CFrame.Angles(0, math.rad(180), 0), name = "NestBox", parent = folder, expect = { "Box", "Roof" }, flags = { Box = { CanCollide = true }, Roof = { CanCollide = true } } })
	local box = nest:FindFirstChild("Box") :: BasePart
	CS:AddTag(box, "GameSign")
	box:SetAttribute("GameId", "ducks")
	attach(box, "HomeMark", V3(-3, 0.5, -149), nil, { "DuckHome" }, nil)
	local react = attach(box, "PondReactAnchor", V3(6, 1, -146), nil, { "PropReaction" }, { ReactKind = "Pond" })
	addPrompt(react, "ReactPrompt")
	-- the mother waits by the nest: the model's bill is at -Z, so yaw +90 turns it to -X, toward the HomeMark (-3, 0.5, -149), which is 2 west and 1 north of her (26.6 degrees off the bill), and shows
	-- her profile to the approach from the south (the nest faces +Z). She is solid (190 #3): 3 x 1.75 studs after the turn, x -2.5..0.5, z -148.875..-147.125, 2.9 studs from the NestBox. One part in
	-- Box fidelity, so there are no gaps to seal.
	solo("MotherDuck", "MotherDuck", CFrame.new(-1, 0.2, -148) * CFrame.Angles(0, math.rad(90), 0), { collision = BOX, cc = true, cq = true, ct = false, parent = folder })
	return folder
end
-- index, area, x, z, expected floor y; each within 2 studs of its prop and (Studio-only) 4 or more from a Trail route; the floor is read from the world
local DUCK_SPOTS = {
	{ 1, "fair", -3, -9, 1 }, -- the green's north picnic (the blanket's south side: its north side, (-3, -15.5), stood 2.4 studs from a required Trail route)
	{ 2, "fair", 8, 15.75, 1 }, -- the green's south picnic (the blanket's north side: its south side, (9, 22.5), stood 2.2 studs from a required Trail route)
	{ 3, "fair", -46, -10, 1 }, -- the stall yard's corn
	{ 4, "fair", 26.5, 19.25, 1 }, -- the green's south-east pumpkin cluster (Green_PumpkinCluster_SE, (29, 22.5)), 1.25 studs from its south-west corner: the Records Board's foot, (-18, -44.6), stood 1.8 studs from a required Trail route and no point within 2 studs of the board passed the 4-stud clause (report 227); here the Trail is 8.6 away, the nearest leg 11.8 and the nearest stand-still mark 19.1 (GM ruling 3, report 227b)
	{ 5, "fair", 103.5, -52.25, 0 }, -- the arch's other pumpkin pile (PumpkinPile_02, (100.5, -52.25)): the west pile's spot (83.5, -54) stood 0.8 studs from a required Trail route
	{ 6, "fair", 97.5, -126, 0 }, -- the Prize Field's hay bench (100, -126)
	{ 7, "fair", -150, -18.5, 0 }, -- the orchard's north picnic
	{ 8, "fair", 171, 120, 0 }, -- the Mill Pond's far (east) bank
	{ 9, "farm", -80, -164.5, 0 }, -- the barn door, inside the yard
	{ 10, "farm", -114, -169.5, 0 }, -- the cow paddock, by its new gap in Fence_YardWest
	{ 11, "farm", 4.5, -132, 0 }, -- the tractor field's west end
	{ 12, "fields", -96.5, 140, 0 }, -- the south bales (-100, 140)
	{ 13, "fields", 40, 157.8, 0 }, -- the south corn scarecrow (40, 160), by the new gap in the SouthCorn fence
	{ 14, "fields", -150, 127.8, 0 }, -- the south-west scarecrow (-150, 130)
	{ 15, "fields", 133.5, -20, 0 }, -- the East stubble bales (130, -20)
	{ 16, "hill", 353, 153, 24 }, -- the windmill door (353, 24, 153)
}
local function buildDuckSpots(): Instance
	local holder = newPart("DuckSpots", V3(1, 1, 1), CFrame.new(0, -2, -120), "#a3a2a5", { transparency = 1, cc = false, cq = false, ct = false, shadow = false })
	for _, s in DUCK_SPOTS do
		local pos = floorAt(s[3], s[4], s[5] + 6)
		attach(holder, string.format("Spot%02d", s[1]), pos, nil, { "DuckSpot" }, { SpotIndex = s[1], Area = s[2] })
	end
	return holder
end

-- ---------------------------------------------------------------- Kite Hill (Countryside.Middle.KiteHill): three flights on the west face, the stand, the rack, a bench, the sign
-- A flight is the StepFlight model: pivot = the flight's start edge at its base, centred on the 6-wide tread (z 148..154), the climb along +X (8 rises of 1 on 2-stud treads); parts Steps
-- and StepCheeks. FLIGHTS = { x0, y0 } plus a fit offset dx the world-builder sets after measuring the smoothed tier edges (within +-4 studs).
-- Layout plan (G5): the flights are 8 wide with a landing each (the StepFlight model, 22 x 11 x 10: tread z 147..155, cheeks z 146..147 and 155..156), at x 276, 296 and 316. The live terrain read of report 187e
-- (z 146.5, 151 and 155.5 are identical, 1 stud apart in x) puts the tiers' plateaus at x 292 (y 8), 312 (y 16) and 332 (y 24) and the ground at 0.0 under x 276, 8.0 under x 296 and 16.0 under x 316: every first
-- tread is within 0.25 of the ground and every landing (x 292..298, 312..318, 332..338) lies on its plateau, so the fit offsets dx are all 0 (the plan allowed +-4).
local FLIGHTS = { { 276, 0, 0 }, { 296, 8, 0 }, { 316, 16, 0 } }
-- B05, the LOOKOUT the Scope cut keeps when S2 is cut: the KiteHill folder (a folder row of the piece, so B07's units can stand in it and its undo refuses while they do), the three flights of steps
-- (Steps, StepCheeks, one union each) and the KiteBench with its two SitSpots, each a unit of its own under that folder
local function buildKiteSteps(partName: string): () -> Instance
	return function(): Instance
		local sm = decode("StepFlight")
		local boxes: { any } = {}
		for _, f in FLIGHTS do
			for _, b in boxesOf(sm, partName, f[1] + f[3], f[2], 151, nil) do
				table.insert(boxes, b)
			end
		end
		return fuse(partName, CFrame.identity, boxes, { collision = PRECISE, cc = true, cq = true, ct = false })
	end
end
local function buildKiteBench(): Instance
	local bench = fuse("KiteBench", CFrame.new(0, 24, 0), hayBenchBoxes(334, 136, 6, true), { collision = BOX, cc = true, cq = true, ct = false })
	sitSpot(bench, "SitSpot1", V3(334, 26, 134.5), V3(-1, 0, 0), "KiteBench")
	sitSpot(bench, "SitSpot2", V3(334, 26, 137.5), V3(-1, 0, 0), "KiteBench")
	return bench
end

-- ---------------------------------------------------------------- B06: seats and reactions on pieces that already stand (one child row each)
local function sitRow(parent: any, name: string, pos: Vector3, look: Vector3, group: string): any
	return {
		kind = "child",
		parent = parent,
		name = name,
		build = function(host: BasePart): Instance
			return sitSpot(host, name, pos, look, group)
		end,
	}
end
local function cowRow(i: number): any
	local path = string.format("Countryside/Near/Animals/Cow_%02d/Body", i)
	return {
		kind = "child",
		parent = path,
		name = "ReactAnchor",
		build = function(host: BasePart): Instance
			local a = attach(host, "ReactAnchor", host.Position + V3(0, 2, 0), nil, { "PropReaction" }, { ReactKind = "Cow" })
			addPrompt(a, "ReactPrompt")
			return a
		end,
	}
end
local function seatRows(): { any }
	local rows: { any } = {}
	-- the green: two picnic blankets (top y 2.1) and four hay stacks (top y 4.25), facing the stage / the middle of the green (Stack04's seat is dropped at the end of this function: SIT_SKIP)
	table.insert(rows, sitRow("Hub/Decor/Green_Picnic_North", "SitSpot1", V3(-4.2, 2.1, -12), V3(1, 0, 0), "PicnicNorth"))
	table.insert(rows, sitRow("Hub/Decor/Green_Picnic_North", "SitSpot2", V3(-1.8, 2.1, -12), V3(1, 0, 0), "PicnicNorth"))
	table.insert(rows, sitRow("Hub/Decor/Green_Picnic_South", "SitSpot1", V3(7.8, 2.1, 19), V3(1, 0, 0), "PicnicSouth"))
	table.insert(rows, sitRow("Hub/Decor/Green_Picnic_South", "SitSpot2", V3(10.2, 2.1, 19), V3(1, 0, 0), "PicnicSouth"))
	table.insert(rows, sitRow("Hub/Decor/HayBaleStack_01", "SitSpot", V3(0, 4.25, -26), V3(0, 0, 1), "Stack01"))
	table.insert(rows, sitRow("Hub/Decor/HayBaleStack_02", "SitSpot", V3(0, 4.25, 26), V3(0, 0, -1), "Stack02"))
	table.insert(rows, sitRow("Hub/Decor/HayBaleStack_03", "SitSpot", V3(20, 4.25, 0), V3(-1, 0, 0), "Stack03"))
	table.insert(rows, sitRow("Hub/Decor/HayBaleStack_04", "SitSpot", V3(-20, 4.25, 0), V3(1, 0, 0), "Stack04"))
	-- the Prize Field's two hay benches (top y 1.75, long side along z)
	table.insert(rows, sitRow("FestivalField/Decor/HayBench_1", "SitSpot1", V3(100, 1.75, -127.1), V3(1, 0, 0), "FieldBench1"))
	table.insert(rows, sitRow("FestivalField/Decor/HayBench_1", "SitSpot2", V3(100, 1.75, -124.9), V3(1, 0, 0), "FieldBench1"))
	table.insert(rows, sitRow("FestivalField/Decor/HayBench_2", "SitSpot1", V3(100, 1.75, -135.1), V3(1, 0, 0), "FieldBench2"))
	table.insert(rows, sitRow("FestivalField/Decor/HayBench_2", "SitSpot2", V3(100, 1.75, -132.9), V3(1, 0, 0), "FieldBench2"))
	-- the Orchard's two picnics (blanket top about y 0.3), facing the road
	table.insert(rows, sitRow("MarketLane/Orchard/Picnic_North/Blanket", "SitSpot1", V3(-151.2, 0.3, -15), V3(0, 0, 1), "OrchardNorth"))
	table.insert(rows, sitRow("MarketLane/Orchard/Picnic_North/Blanket", "SitSpot2", V3(-148.8, 0.3, -15), V3(0, 0, 1), "OrchardNorth"))
	table.insert(rows, sitRow("MarketLane/Orchard/Picnic_South/Blanket", "SitSpot1", V3(-151.2, 0.3, 43), V3(0, 0, -1), "OrchardSouth"))
	table.insert(rows, sitRow("MarketLane/Orchard/Picnic_South/Blanket", "SitSpot2", V3(-148.8, 0.3, 43), V3(0, 0, -1), "OrchardSouth"))
	-- the four cows (the pond's reaction is inside the DuckPond unit); the trailer ride (S3) is B14's, in d5-25
	for i = 1, 4 do
		table.insert(rows, cowRow(i))
	end
	local kept: { any } = {}
	for _, r in rows do
		if not (r.kind == "child" and SIT_SKIP[r.parent]) then
			table.insert(kept, r)
		end
	end
	return kept
end

-- ---------------------------------------------------------------- STAGE B
piece({
	id = "B01", stage = "B", name = "Mill Pond", delta = { ["GlasshouseGarden"] = 8 }, needs = { "Dock", "LaneRopes", "FinishBanner" },
	src = "World Layout 'The Mill Pond': Terrain water x 96..168, z 68..136 (the blueprint's 98..170 snapped, see d5-12) with a two-cell Sand bank; MillPond.Dock (Planks + Posts, x 90..96, z 70..134, top y 1) with StartPromptAnchor (GameStart regatta), Lane1Start..6Start, Lane1Exit..6Exit, GameCamera, PondCentre, DockBoardAnchor; LaneRopes (2: x 95.75..167.75, from the dock's rope posts, 190b #4), FinishBanner (2), HayBenches (1, four SitSpots), RegattaSign (GameSign regatta): 8 parts",
	rows = { { kind = "terrain", name = "MillPond" }, NEW("GlasshouseGarden/MillPond", buildMillPond) },
})
piece({
	id = "B02", stage = "B", name = "Guess stand", delta = { ["FestivalField"] = 6 }, needs = { "TrolleyCart", "GuessTag" },
	src = "World Layout 'Guess the Weight' as GM decision 22 settles it, translated by (+13, 0, -2) by the layout plan (192 G2): the cart centred at (118, 0, -84) is four TrolleyCart units in a 2 x 2 bed, 8 x 6 (x 114..122, z -87..-81, hay top y 1.5; units at (116 or 120, 0, -85.5 or -82.5), 4 unions), the Stake (GuessTag, (111.5, 0, -81), face -X), GuessSign (110, 2, -76) on the ground, face +Z; PumpkinMark (118, 1.5, -84), GuessAnchor (110.5, 1, -84) with StartPrompt (GameStart guess), GameCamera (103, 9, -72) looking at (118, 3, -84): 6 parts; the GuessSpur terrain row (Ground, 8 wide, (94, -82) > (110, -82))",
	rows = { NEW("FestivalField/GuessStand", buildGuessStand), { kind = "terrain", name = "GuessSpur" } },
})
piece({
	id = "B03", stage = "B", name = "Duck pond and the 16 spots", delta = { ["Countryside/Near"] = 4 }, needs = { "DuckHouse", "MotherDuck" },
	src = "World Layout 'Lost Ducklings': DuckPond.NestBox (DuckHouse at (-3, 0, -143), GameSign ducks, HomeMark (DuckHome), PondReactAnchor (PropReaction Pond)), MotherDuck (-1, 0.2, -148, yaw 90 so her bill points toward the HomeMark; CanCollide true, Box: report 190 #3), DuckSpots holder at (0, -2, -120) with Spot01..Spot16 (DuckSpot, SpotIndex, Area): 4 parts",
	rows = { NEW("Countryside/Near/DuckPond", buildDuckPond), NEW("Countryside/Near/DuckSpots", buildDuckSpots), { kind = "terrain", name = "NestPath" } },
})
piece({
	id = "B05", stage = "B", name = "Kite Hill lookout", delta = { ["Countryside/Middle"] = 3 }, needs = { "StepFlight" },
	src = "World Layout 'Kite Hill' as the Scope cut keeps it when S2 is cut (the steps, the stubble gate A08 and the track A20 ship as a lookout; layout plan G5: the flights 8 wide with landings at x 276, 296 and 316): the KiteHill folder, Steps and StepCheeks (three flights, Precise, 2 unions), KiteBench (two SitSpots, prop 4 and 7): 3 parts. The kite game is B07",
	rows = {
		{ kind = "folder", path = "Countryside/Middle/KiteHill" },
		NEW("Countryside/Middle/KiteHill/Steps", buildKiteSteps("Steps")),
		NEW("Countryside/Middle/KiteHill/StepCheeks", buildKiteSteps("StepCheeks")),
		NEW("Countryside/Middle/KiteHill/KiteBench", buildKiteBench),
	},
})
piece({
	id = "B06", stage = "B", name = "Seats and reactions", after = "A10", delta = {}, needs = { "Picnic" },
	src = "Tags table + A10: 15 SitSpots on the Hub picnics and three of the four stacks (HayBaleStack_04's is skipped, SIT_SKIP: it cannot be 14 studs from P2), the Prize Field's two benches and the Orchard's picnics (the other 6 are inside B01 and B05: 21 in all), four cow PropReactions (the trailer's RideSpot is B14's, d5-25); every prompt Style Custom, E, ButtonX, 12 studs, Enabled false",
	rows = seatRows(),
})
-- B08 (report 227b, GM ruling 1, tested in report 227): the three routes R08, R17 and R19 run through Hub.Decor.HayBaleStack_03 (4.5 x 3.25 x 3 studs, solid since A11), which the planner does not see (it
-- ignores a part under about 5 studs across), and R02 runs through Hub.Signpost.Board_Stage, which hangs 3.0 studs above the floor (Board_Stall hangs 1.6). The guard is the A30 kind (one invisible 5 x 5 solid,
-- CanCollide true, CanQuery false, CanTouch false, no shadow, a Note, from the plan's reserve of 6: 2 of 6) centred where a part ALREADY blocks a player; the two boards become walk-through (a sign board is decoration:
-- the proof's exempt class "Board" and my own rule that a decorative solid is CanCollide false, since it corrupts a walker's pathfinding). Measured in report 227: RouteCrossings 4 -> 0 with these three rows.
-- HEIGHT (report 227b, found after the first build): the stack carries Stack03's SitSpot on its top face, (20, 4.25, 0), and the sit pose puts a person above it, so the A30 height of 10 studs would have put
-- the pose inside a solid (and kept anybody off the stack's top). The guard is as tall as the stack, 4.25 studs (y 0..4.25, flush with the top), which the planner sees just the same: measured with the guard 4.25
-- tall, RouteCrossings 0, RoutesOk 19, SlowestRouteRatio 0.998, the same times as with 10. It reaches 0.25 stud beyond the stack's ends and 1 stud beyond its sides at the top's height.
local GUARD_NOTE = "planner guard (report 227b, GM ruling 1): an invisible solid round Hub.Decor.HayBaleStack_03, which the planner does not see (4.5 x 3 studs, under its 5-stud blind limit) and the routes R08, R17 and R19 cut; as tall as the stack (4.25) so that Stack03's SitSpot at its top stands clear; built by world/d5-23-pieces-b.luau B08"
local function buildHayGuard(): Instance
	return newPart("Guard_HayBaleStack_03", V3(5, 4.25, 5), CFrame.new(20, 2.125, 0), "#4a8728", { transparency = 1, cc = true, cq = false, ct = false, shadow = false, attrs = { Note = GUARD_NOTE } })
end
piece({
	id = "B08", stage = "B", name = "Planner guard at the hay stack, sign boards walk-through", after = "A16", delta = { ["PlannerGuards"] = 1 },
	src = "report 227b, GM ruling 1: Map/PlannerGuards/Guard_HayBaleStack_03 (5 x 4.25 x 5 at (20, 2.125, 0), as tall as the stack so that Stack03's SitSpot on its top stands clear; A30's kind otherwise, the reserve's second of 6) and CanCollide true to false on Hub.Signpost.Board_Stall and Board_Stage (they hang 1.6 and 3.0 studs above the floor, across R02's line): 1 part",
	rows = {
		NEW("PlannerGuards/Guard_HayBaleStack_03", buildHayGuard, true),
		PROP("Hub/Signpost/Board_Stall", "CanCollide", true, false),
		PROP("Hub/Signpost/Board_Stage", "CanCollide", true, false),
	},
})

local nB = 0
for _, p in L.PIECES do
	if p.stage == "B" then
		nB += 1
	end
end
return string.format("stage B: %d pieces registered (B01-B03, B05, B06 and B08 here: B05 is the Kite Hill lookout, B08 the planner guard and the walk-through sign boards; B04 and B07 are world/d5-25-pieces-drop51.luau's). Next: world/d5-25-pieces-drop51.luau, then world/d5-90-install.luau", nB)
