assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d5-24-pieces-layout.luau (world-builder, giant-pumpkin v2, the layout pass, report 187e: DRAFT, written in the repo, never run in Studio; Edit via execute_luau)
-- STAGE A of the layout plan (reports/v2/192, GM decision 27; Aiden, 2026-10-20: "go with the hedgerow, open plots, and option A"): the pieces A21-A29 (and A30, the planner guards, GM decision 32, report 194b).
-- Nine atomic pieces build the edge, the lane gate and the
-- clutter fates: the 20 straight hedge runs of plan 1.2, each ONE voxel union tiled from the experience-designer's 8-stud modules (BoundaryHedge_Straight, _Corner and _End, 8 x 9 x 4, report 193) with its
-- invisible cap, the LaneGate union in the road's gap, the Middle hedge sectors rebuilt without the segments the boundary meets, the near hedges and fences parked or rebuilt shorter, the trees and the four
-- corn rows moved. Load order: d5-22-models, d5-12-terrain, d5-20-lib, d5-21-pieces-a, THIS FILE, d5-23-pieces-b, d5-90-install. It registers its pieces with the lib and changes nothing in the place.
--
-- THE MODEL CONTRACTS (plan 1.3; the models' own notes say the same). Each module is ONE part (Hedge; LaneGate), 1-stud grid, y -1..8 (the base row sunk 1 stud), pivot = the base centre on the ground,
-- +X along the run, -Z the front (the play area), +Z the back; the Corner has its 4 x 4 corner square at the +X end (the run that comes first clockwise from North builds a corner, the next run starts at the
-- square's far long face), the End a free end at +X (it meets the gate's pillar). moduleBoxes() normalises any pivot, so only INNER_Z, PITCH and the three model names are assumed. LaneGate is placed
-- at (-364, 0, 42) with yaw -90 (the model's note). The modules are in shared-assets/voxel/models/giant-pumpkin/ and packed into d5-22-models.luau by tools/d5-pack-models.mjs: a changed model is one re-run.
--
-- HOW A RUN IS BUILT. A run's band is the 4-deep box of the table (plan 1.2). Going clockwise from North each run builds its END corner square and starts at the previous corner's far face (North builds both
-- of its corners, PaddockWest stops at the North corner's face), so the corner squares are built once. Along a run, in travel order: [start module] straights [end module], where a start module is the Corner
-- (North's first 8 studs) or the End (after the LaneGate's gap), placed TURNED 180 degrees about the vertical (its feature, the square or the free end, lies at the start; the bush beside it then stands on
-- the other face than the first straight's, which breaks the flat run at the seam: report 193), an end module is the Corner or the End (before the gap), and the straights are whole 8-stud modules from the
-- start, the last one, when it is shorter than a module, cut as a WINDOW of the remainder centred on the straight's bush boundary (x 5; x 3 when turned): s0 = clamp(boundary - floor(r / 2), 0, 8 - r), the
-- window s0 .. s0 + r shifted back by s0, so the short piece always holds an in-out step (the first draft clipped it to its first r studs, and with a mirrored start module left faces up to 13 studs flat
-- where the plan allows 8: report 193 issue 1, tilecheck.mjs); every 7-module mix turns some straights 180 degrees about the vertical (the designer's "turn it 180 degrees on a fixed mix to vary the rhythm":
-- turned(k, run)). The boxes of all modules are mapped into world stud boxes (the front face on the run's inner side) and fused into ONE union with Box collision (CanCollide true, CanQuery true, CanTouch
-- false, CastShadow true). A run longer than MAX_UNION_STUDS is split at a module seam into two or more unions of one run (the plan's 10,000-triangle limit per union: North expected, at most 3 runs; SPLIT
-- overrides per run). The LaneGate run's union box covers the gate's gap (Box collision), and the LaneGate union stands in it.
-- OFFLINE CHECKS (node, no Studio): tools/layout-offline/runcheck.mjs ports this run builder and checks the 20 runs on the real module JSON (extent, base row, inner face, seams, box count per union: 9,371 hedge
-- boxes, South the biggest union at 826); tools/board-layout/tilecheck.mjs (the experience-designer's) checks the flat faces (longest flat 8, none over 8). The same code run on the registered models in Studio,
-- in memory, gave the same numbers (report 187e).
--
-- THE CAPS. One invisible Part per run over the whole band, y 6..40: Transparency 1, CanCollide true, CanQuery false, CanTouch false, CastShadow false, Anchored, Attribute Note.
-- A solo jumper never touches a cap (its feet top out at 7.2 and the hedge's face stops the body first); it stops a player standing on another player's head.
--
-- Part counts (plan Part Budget, Boundary line 45): per run one hedge union plus one cap (plus one per extra union), the LaneGate 1: 41 with no split. North (396 studs) splits at MAX_UNION_STUDS 240 into
-- BoundaryHedge_North_1 and _2: a second union booked from the plan's reserve (it allows up to 3 second unions), so the Boundary is 42 of 45 and the Map 883 of 900 after stage B (report 193 issue 2).
local L = (_G :: any).D5Lib
assert(L, "load world/d5-20-lib.luau first (and d5-22-models, d5-12-terrain before it)")
local EXPORT = L.EXPORT
local runRebuild = EXPORT.runRebuild
local districtFence = EXPORT.districtFence
local fieldHedgeRebuild = EXPORT.fieldHedgeRebuild
assert(runRebuild and districtFence and fieldHedgeRebuild, "load world/d5-21-pieces-a.luau before this file")

local BOX = L.BOX
local NEW = L.NEW
local POS = L.POS
local POSE = L.POSE
local V3 = L.V3
local assertSameBox = L.assertSameBox
local clipBoxes = L.clipBoxes
local fuse = L.fuse
local mirrorBoxes = L.mirrorBoxes
local moduleBoxes = L.moduleBoxes
local newPart = L.newPart
local parkRows = L.parkRows
local piece = L.piece
local solo = L.solo
local turnBoxes = L.turnBoxes

-- ---------------------------------------------------------------- the contracts and the knobs
local STRAIGHT, CORNER, END_CAP, GATE = "BoundaryHedge_Straight", "BoundaryHedge_Corner", "BoundaryHedge_End", "LaneGate"
local PITCH = 8 -- the modules' length along the run
local BAND = 4 -- the band's depth across the run; the corner square is BAND x BAND
local INNER_Z = -1 -- the side of a module's local z that is its front, the face toward the play area (-1: the front is -Z; +1 if a model were authored the other way round)
local MAX_UNION_STUDS = 240 -- a run longer than this is split at a module seam (the 10,000-triangle limit; the real counts come from the designer's modules: read them before the first apply)
local SPLIT: { [string]: number } = {} -- per run name, the number of unions to force, e.g. { North = 3 }
local CAP_Y0, CAP_Y1 = 6, 40
local CAP_NOTE = "layout cap: stops a jump from another player's head"
local GATE_AT = V3(-364, 0, 42)
local GATE_YAW = -90 -- degrees; local +X runs along world +Z, the front (-Z) faces +X, the lane

-- ---------------------------------------------------------------- the 20 runs (plan 1.2, in clockwise order from North)
-- across = the band's thin range (x for a run along z, z for a run along x), along = its long range, inner = the side of the play area (N S E W), travel = the clockwise direction along the axis (+1 / -1).
-- Report 187e moves two bands one stud out for the keep-flat rule: HillNorth z 79..83 (the plan: 80..84) and HillEast x 445..449 (444..448); the hill's ramp stands 1.0 high 10 studs out otherwise
-- (live terrain read: z 94 and x 434 are 1.0, z 93 and x 435 are 0.5). HillSouth stands as planned (z 216 is 0.0); PloughEast, HillNorth, HillEast and HillSouth change their lengths by 1 stud.
local function R(id: number, name: string, axis: string, a0: number, a1: number, l0: number, l1: number, inner: string, travel: number, extra: any?): any
	local r: any = { id = id, name = name, axis = axis, across = { a0, a1 }, along = { l0, l1 }, inner = inner, travel = travel, startCorner = false, endCorner = id < 20 }
	for k, v in extra or {} do
		r[k] = v
	end
	return r
end
local RUNS: { any } = {
	R(1, "North", "x", -216, -212, -174, 222, "S", 1, { startCorner = true }),
	R(2, "PrizeEast", "z", 218, 222, -216, -62, "W", 1),
	R(3, "PloughNorth", "x", -66, -62, 218, 338, "S", 1),
	R(4, "PloughEast", "z", 334, 338, -66, 83, "W", 1),
	R(5, "HillNorth", "x", 79, 83, 334, 449, "S", 1),
	R(6, "HillEast", "z", 445, 449, 79, 230, "W", 1),
	R(7, "HillSouth", "x", 226, 230, 266, 449, "N", -1),
	R(8, "HillWest", "z", 266, 270, 164, 230, "E", -1),
	R(9, "ApproachSouth", "x", 164, 168, 178, 270, "N", -1),
	R(10, "GardenCorner", "z", 178, 182, 150, 168, "E", -1),
	R(11, "GardenBack", "x", 150, 154, 63, 182, "N", -1),
	R(12, "CornEast", "z", 63, 67, 150, 207, "W", 1),
	R(13, "South", "x", 203, 207, -165, 67, "N", -1),
	R(14, "StubbleWest", "z", -165, -161, 64, 207, "E", -1),
	R(15, "LaneSouth", "x", 64, 68, -366, -161, "N", -1),
	R(16, "LaneGate", "z", -366, -362, -10, 68, "E", -1, { gap = { 34, 50 } }),
	R(17, "LaneNorth", "x", -10, -6, -366, -198, "S", 1),
	R(18, "OrchardWest", "z", -202, -198, -42, -6, "E", -1),
	R(19, "OrchardNorth", "x", -42, -38, -202, -170, "S", 1),
	R(20, "PaddockWest", "z", -174, -170, -216, -38, "E", -1),
}

-- ---------------------------------------------------------------- the geometry of a run
local function alongAt(run: any, u: number): number -- the world coordinate along the axis at distance u from the run's clockwise start
	local tStart = if run.travel > 0 then run.along[1] else run.along[2]
	return tStart + run.travel * u
end
-- the stretches a run builds, in u: { { uA, uB, startKind, endKind } }; the LaneGate run has two, with a free End on each side of the gap
local function segmentsOf(run: any): { any }
	local len = run.along[2] - run.along[1]
	local u0 = if run.startCorner then 0 else BAND
	local u1 = if run.endCorner then len else len - BAND
	local sk = if run.startCorner then "corner" else "plain"
	local ek = if run.endCorner then "corner" else "plain"
	if not run.gap then
		return { { u0, u1, sk, ek } }
	end
	local ga, gb = (run.gap[1] - alongAt(run, 0)) * run.travel, (run.gap[2] - alongAt(run, 0)) * run.travel
	if ga > gb then
		ga, gb = gb, ga
	end
	return { { u0, ga, sk, "end" }, { gb, u1, "end", ek } }
end
-- a stretch as module placements in travel order: the start module (turned 180 degrees: its feature is at the module's +X end, which must lie at the start; a turn, not a mirror, so the bush beside the
-- square or the free end stands on the other face than the first straight's: report 193), whole straights, the last one, when it is shorter than a module, a window of the remainder (s0), the end module
local function turned(k: number, id: number): boolean
	return (k * 5 + id * 3) % 7 < 3
end
-- the Straight's in-out step, the boundary between its 5-stud bush and its 3-stud bush: local x 5, or x 3 when the module is turned (report 193)
local BUSH_STEP, BUSH_STEP_TURNED = 5, 3
local function placementsOf(run: any, seg: any): { any }
	local uA, uB, sk, ek = seg[1], seg[2], seg[3], seg[4]
	local list: { any } = {}
	local from, to = uA, uB
	if sk ~= "plain" then
		table.insert(list, { kind = sk, u = uA, len = PITCH, turn = true })
		from += PITCH
	end
	if ek ~= "plain" then
		table.insert(list, { kind = ek, u = uB - PITCH, len = PITCH, mirror = false })
		to -= PITCH
	end
	local k = 0
	local u = from
	while u < to - 0.001 do
		local r = math.min(PITCH, to - u)
		local isTurned = turned(k, run.id)
		-- a remainder shorter than a module is the window s0 .. s0 + r of the placed module, centred on its bush step (it then always holds an in-out step), not its first r studs
		local s0 = if r < PITCH - 0.001 then math.clamp((if isTurned then BUSH_STEP_TURNED else BUSH_STEP) - math.floor(r / 2), 0, PITCH - r) else 0
		table.insert(list, { kind = "straight", u = u, len = r, turn = isTurned, s0 = s0 })
		u += PITCH
		k += 1
	end
	table.sort(list, function(a, b)
		return a.u < b.u
	end)
	return list
end
local MODEL_OF = { straight = STRAIGHT, corner = CORNER, ["end"] = END_CAP }
-- the world stud boxes ({ hex, x, y, z, sx, sy, sz }) of one placement: the module's boxes (mirrored, turned or clipped), their along range mapped to world, their depth to the band with the front toward the inner side
local function placementBoxes(run: any, pl: any): { any }
	local boxes, len = moduleBoxes(MODEL_OF[pl.kind])
	assert(math.abs(len - PITCH) < 0.01, string.format("%s is %.2f studs long, the run builder tiles %d-stud modules", MODEL_OF[pl.kind], len, PITCH))
	local src = boxes
	if pl.mirror then
		src = mirrorBoxes(boxes, len)
	elseif pl.turn then
		src = turnBoxes(boxes, len)
	end
	if pl.len < len - 0.001 then
		local s0 = pl.s0 or 0
		src = clipBoxes(src, { { s0, s0 + pl.len } })
		if s0 > 0 then
			local shifted: { any } = {}
			for _, b in src do
				table.insert(shifted, { b[1], b[2] - s0, b[3], b[4], b[5], b[6], b[7] })
			end
			src = shifted
		end
	end
	local across = (run.across[1] + run.across[2]) / 2
	local dsign = if run.inner == "S" or run.inner == "E" then 1 else -1
	local out: { any } = {}
	for _, b in src do
		local a0, a1 = alongAt(run, pl.u + b[2]), alongAt(run, pl.u + b[2] + b[5])
		if a0 > a1 then
			a0, a1 = a1, a0
		end
		local w0, w1 = b[4] * INNER_Z, (b[4] + b[7]) * INNER_Z
		if w0 > w1 then
			w0, w1 = w1, w0
		end
		local c0, c1 = across + dsign * w0, across + dsign * w1
		if c0 > c1 then
			c0, c1 = c1, c0
		end
		if run.axis == "x" then
			table.insert(out, { b[1], a0, b[3], c0, a1 - a0, b[6], c1 - c0 })
		else
			table.insert(out, { b[1], c0, b[3], a0, c1 - c0, b[6], a1 - a0 })
		end
	end
	return out
end
-- how many unions a run is (its built length over MAX_UNION_STUDS, or SPLIT) and what they are called
local function unionCount(run: any): number
	local forced = SPLIT[run.name]
	if forced then
		return forced
	end
	local total = 0
	for _, seg in segmentsOf(run) do
		total += seg[2] - seg[1]
	end
	return math.max(1, math.ceil(total / MAX_UNION_STUDS - 0.001))
end
local function unionNames(run: any): { string }
	local n = unionCount(run)
	local names: { string } = {}
	for i = 1, n do
		table.insert(names, if n == 1 then "BoundaryHedge_" .. run.name else string.format("BoundaryHedge_%s_%d", run.name, i))
	end
	return names
end
-- the boxes of each union of a run: the placements in order, cut into n groups at module seams (a placement belongs to the group its middle falls in)
local GROUPS: { [number]: { { any } } } = {}
local function runGroups(run: any): { { any } }
	local cached = GROUPS[run.id]
	if cached then
		return cached
	end
	local places: { any } = {}
	local total = 0
	for _, seg in segmentsOf(run) do
		for _, pl in placementsOf(run, seg) do
			table.insert(places, pl)
			total += pl.len
		end
	end
	local n = unionCount(run)
	local groups: { { any } } = {}
	for i = 1, n do
		groups[i] = {}
	end
	local acc = 0
	for _, pl in places do
		local g = math.min(n, math.floor((acc + pl.len / 2) / total * n) + 1)
		for _, b in placementBoxes(run, pl) do
			table.insert(groups[g], b)
		end
		acc += pl.len
	end
	GROUPS[run.id] = groups
	return groups
end

-- ---------------------------------------------------------------- the builders
local function capBuild(run: any): () -> Instance
	return function(): Instance
		local a0, a1, l0, l1 = run.across[1], run.across[2], run.along[1], run.along[2]
		local sx, sz = if run.axis == "x" then l1 - l0 else a1 - a0, if run.axis == "x" then a1 - a0 else l1 - l0
		local cx, cz = if run.axis == "x" then (l0 + l1) / 2 else (a0 + a1) / 2, if run.axis == "x" then (a0 + a1) / 2 else (l0 + l1) / 2
		return newPart("Cap_" .. run.name, V3(sx, CAP_Y1 - CAP_Y0, sz), CFrame.new(cx, (CAP_Y0 + CAP_Y1) / 2, cz), "#4a8728", { transparency = 1, cc = true, cq = false, ct = false, shadow = false, attrs = { Note = CAP_NOTE } })
	end
end
-- the rows of a run: its hedge union(s) and its cap, new units under Workspace.Map.Boundary (the folder is made by the first piece that needs it and removed with the last unit)
local function runRows(run: any): { any }
	local rows: { any } = {}
	for i, nm in unionNames(run) do
		table.insert(
			rows,
			NEW("Boundary/" .. nm, function(): Instance
				return fuse(nm, CFrame.identity, runGroups(run)[i], { collision = BOX, cc = true, cq = true, ct = false, shadow = true })
			end, true)
		)
	end
	table.insert(rows, NEW("Boundary/Cap_" .. run.name, capBuild(run), true))
	return rows
end
-- rows and part count of a set of runs (by id)
local function boundaryOf(ids: { number }): ({ any }, number)
	local rows: { any } = {}
	local parts = 0
	for _, id in ids do
		local run = RUNS[id]
		assert(run and run.id == id, "no run " .. tostring(id))
		for _, r in runRows(run) do
			table.insert(rows, r)
		end
		parts += unionCount(run) + 1
	end
	return rows, parts
end
local function buildLaneGate(): Instance
	return solo(GATE, "LaneGate", CFrame.new(GATE_AT) * CFrame.Angles(0, math.rad(GATE_YAW), 0), { collision = BOX, cc = true, cq = true, ct = false, shadow = true })
end

-- ---------------------------------------------------------------- the Middle hedge sectors 03, 04 and 05 rebuilt without the segments the boundary meets (d3-plan.json, the data d3-52 built them from)
-- Each sector is the union of its segments' two boxes (a 3-wide, 2-tall base and a 2-wide, 1-tall top); the unclipped rebuild is checked against the union that stands (assertSameBox), then the new union is built
-- with the clipped and removed segments: HedgeSector_03 #10 ends at z -216 (the north run's outer face), HedgeSector_04 #1 starts at x 222 (PrizeEast's outer face), HedgeSector_05 loses #3 (inside the Kite
-- approach, on the track), #4 and #5 (in the way of runs 9 and 8). 0 parts: each is a swap.
local HEDGE_SEGMENTS: { [number]: { { number } } } = {
	[3] = {
		{ 74, -416, 74, -352 }, -- #1
		{ -8, -342, 72, -342 }, -- #2
		{ 74, -340, 74, -284 }, -- #3
		{ 198, -528, 198, -388 }, -- #4
		{ 84, -378, 128, -378 }, -- #5
		{ 140, -378, 176, -378 }, -- #6
		{ 178, -376, 178, -284 }, -- #7
		{ 242, -376, 242, -284 }, -- #8
		{ 252, -378, 284, -378 }, -- #9
		{ 190, -272, 190, -200 }, -- #10
	},
	[4] = {
		{ 220, -194, 264, -194 }, -- #1
		{ 266, -192, 266, -160 }, -- #2
		{ 386, -352, 386, -308 }, -- #3
		{ 296, -298, 368, -298 }, -- #4
		{ 370, -296, 370, -236 }, -- #5
		{ 296, -226, 368, -226 }, -- #6
		{ 370, -224, 370, -176 }, -- #7
		{ 380, -238, 424, -238 }, -- #8
		{ 296, -166, 332, -166 }, -- #9
		{ 334, -164, 334, -100 }, -- #10
		{ 410, -164, 410, -100 }, -- #11
		{ 410, -88, 410, 8 }, -- #12
	},
	[5] = {
		{ 176, 194, 228, 194 }, -- #1
		{ 230, 196, 230, 252 }, -- #2
		{ 244, 122, 276, 122 }, -- #3
		{ 240, 170, 276, 170 }, -- #4
		{ 278, 172, 278, 240 }, -- #5
		{ 364, 18, 448, 18 }, -- #6
		{ 450, 20, 450, 84 }, -- #7
		{ 240, 250, 320, 250 }, -- #8
		{ 390, 252, 390, 312 }, -- #9
	},
}
local function sectorBoxes(k: number, skip: { [number]: boolean }?, clip: { [number]: { number } }?): { any }
	local boxes: { any } = {}
	for i, h in HEDGE_SEGMENTS[k] do
		if not (skip and skip[i]) then
			local seg = if clip and clip[i] then clip[i] else h
			if seg[2] == seg[4] then -- along x at z = seg[2]
				local len = seg[3] - seg[1]
				table.insert(boxes, { "#5c9a3c", seg[1], 0, seg[2] - 1.5, len, 2, 3 })
				table.insert(boxes, { "#6ead4f", seg[1], 2, seg[2] - 1, len, 1, 2 })
			else -- along z at x = seg[1]
				local len = seg[4] - seg[2]
				table.insert(boxes, { "#5c9a3c", seg[1] - 1.5, 0, seg[2], 3, 2, len })
				table.insert(boxes, { "#6ead4f", seg[1] - 1, 2, seg[2], 2, 1, len })
			end
		end
	end
	return boxes
end
local function sectorRebuild(k: number, skip: { [number]: boolean }?, clip: { [number]: { number } }?): (any) -> Instance
	return function(old: Instance): Instance
		assertSameBox(old, CFrame.identity, sectorBoxes(k, nil, nil), 0.6)
		local u = fuse(old.Name, CFrame.identity, sectorBoxes(k, skip, clip), { collision = BOX, cc = false, cq = false, ct = false, shadow = false })
		;(u :: any).RenderFidelity = Enum.RenderFidelity.Automatic
		return u
	end
end
-- the plan's fallback for HedgeSector_05 when its rebuild fails its check: park the whole sector (-1 part) so no ghost hedge stays on the Kite track
local SECTOR_05_FALLBACK = false

-- ---------------------------------------------------------------- the pieces A21 - A29 (each atomic: the rows are applied in order and undone in reverse; a failed row rolls the piece back)
local NEAR = "Countryside/Near/"
local HEDGES = NEAR .. "Hedges/"
local function concat(...: { any }): { any }
	local out: { any } = {}
	for _, list in { ... } do
		for _, r in list do
			table.insert(out, r)
		end
	end
	return out
end

local rows21, parts21 = boundaryOf({ 1 })
piece({
	-- after = "A03" (report 194): AutumnTreeNew_09 moves with its canopy, which A03 swaps for a rebuilt one. Applied the other way round (A21 first) A03 parks the ORIGINAL canopy at the moved place, and an undo
	-- (A21 first, then A03) returns it 10 studs off its trunk: the first round trip of report 194 read exactly that (2 differences: this canopy and AutumnTreeNew_03's, A25). A03 first parks it where it stands.
	id = "A21", stage = "A", name = "Boundary: North", after = "A03", delta = { ["Boundary"] = parts21, ["Countryside/Near"] = -2 }, needs = { STRAIGHT, CORNER },
	src = "Plan 1.2 run 1 (North, z -216..-212, x -174..222, 396 studs) with its cap; parks Fence_YardNorth and Fence_PaddockNorth (the paddock grows to z -212); Fence_YardEast rebuilt z -202..-171 (10 studs short of the run); HedgeSector_03 rebuilt with #10 clipped to z <= -216; AutumnTreeNew_09 moves to (120, 0, -200)",
	rows = concat(
		parkRows({ NEAR .. "Farmstead/Fence_YardNorth", NEAR .. "Farmstead/Fence_PaddockNorth" }),
		{
			L.SWAP(NEAR .. "Farmstead/Fence_YardEast", runRebuild({ axis = "z", fixed = -18, lo = -212, hi = -170, n = 5, pitch = 8 }, "fence", { { -214, -202 } })),
			L.SWAP("Countryside/Middle/HedgeSector_03", sectorRebuild(3, nil, { [10] = { 190, -272, 190, -216 } })),
			POS(NEAR .. "FieldTrees/AutumnTreeNew_09", V3(120, 0, -210), V3(120, 0, -200)),
		},
		rows21
	),
})
local rows22, parts22 = boundaryOf({ 2, 3, 4 })
piece({
	id = "A22", stage = "A", name = "Boundary: PrizeEast, PloughNorth, PloughEast", delta = { ["Boundary"] = parts22, ["Countryside/Near"] = -4 }, needs = { STRAIGHT, CORNER },
	src = "Plan 1.2 runs 2 (PrizeEast x 218..222, z -216..-62), 3 (PloughNorth z -66..-62, x 218..338) and 4 (PloughEast x 334..338, z -66..83) with their caps; parks Hedge_EastPlough_N, _E, _W and _S (the plough's boundary is its north and east now); HedgeSector_04 rebuilt with #1 clipped to x >= 222",
	rows = concat(
		parkRows({ HEDGES .. "Hedge_EastPlough_N", HEDGES .. "Hedge_EastPlough_E", HEDGES .. "Hedge_EastPlough_W", HEDGES .. "Hedge_EastPlough_S" }),
		{ L.SWAP("Countryside/Middle/HedgeSector_04", sectorRebuild(4, nil, { [1] = { 222, -194, 264, -194 } })) },
		rows22
	),
})
local rows23, parts23 = boundaryOf({ 5, 6, 7, 8 })
local sector05: { any } = if SECTOR_05_FALLBACK then { { kind = "park", path = "Countryside/Middle/HedgeSector_05" } } else { L.SWAP("Countryside/Middle/HedgeSector_05", sectorRebuild(5, { [3] = true, [4] = true, [5] = true })) }
piece({
	id = "A23", stage = "A", name = "Boundary: the windmill hill", delta = { ["Boundary"] = parts23, ["Countryside/Middle"] = if SECTOR_05_FALLBACK then -1 else 0 }, needs = { STRAIGHT, CORNER },
	src = "Plan 1.2 runs 5 (HillNorth z 79..83, x 334..449), 6 (HillEast x 445..449, z 79..230), 7 (HillSouth z 226..230, x 266..449) and 8 (HillWest x 266..270, z 164..230) with their caps (HillNorth and HillEast one stud out from the plan, for the keep-flat rule: report 187e); HedgeSector_05 rebuilt without #3, #4 and #5 (SECTOR_05_FALLBACK parks the whole sector instead)",
	rows = concat(sector05, rows23),
})
local rows24, parts24 = boundaryOf({ 9, 10, 11 })
piece({
	id = "A24", stage = "A", name = "Boundary: the Mill Pond garden's south", after = "A06", delta = { ["Boundary"] = parts24, ["GlasshouseGarden"] = -1 }, needs = { STRAIGHT, CORNER },
	src = "Plan 1.2 runs 9 (ApproachSouth z 164..168, x 178..270), 10 (GardenCorner x 178..182, z 150..168) and 11 (GardenBack z 150..154, x 63..182) with their caps; parks Border.FenceRun_Back (GardenBack replaces it); Border.FenceRun_East rebuilt z 58..140 (10 studs short of the run); needs A06 (the Edge -> Border rename)",
	rows = concat(
		{ { kind = "park", path = "GlasshouseGarden/Border/FenceRun_Back" }, L.SWAP("GlasshouseGarden/Border/FenceRun_East", districtFence("z", 177.5, 58, 150, { { 140, 151 } })) },
		rows24
	),
})
local rows25, parts25 = boundaryOf({ 12, 13 })
piece({
	-- after = "A03": AutumnTreeNew_03 moves with its canopy (see A21)
	id = "A25", stage = "A", name = "Boundary: the corn field's east and south", after = "A03", delta = { ["Boundary"] = parts25, ["Countryside/Near"] = -4 }, needs = { STRAIGHT, CORNER },
	src = "Plan 1.2 runs 12 (CornEast x 63..67, z 150..207) and 13 (South z 203..207, x -165..67) with their caps; parks Hedge_SouthCorn_E, Hedge_SouthCorn_S, Hedge_SouthStubble_S and Rows.Bales_05; FieldFence_SouthCorn_W rebuilt z 118..193 (10 studs short of the run); AutumnTreeNew_03 moves to (76, 0, 172)",
	rows = concat(
		parkRows({ HEDGES .. "Hedge_SouthCorn_E", HEDGES .. "Hedge_SouthCorn_S", HEDGES .. "Hedge_SouthStubble_S", NEAR .. "Rows/Bales_05" }),
		{
			L.SWAP(NEAR .. "FieldFences/FieldFence_SouthCorn_W", runRebuild({ axis = "z", fixed = -62, lo = 120, hi = 200, n = 10, pitch = 8 }, "fence", {}, { 118, 193 })),
			POS(NEAR .. "FieldTrees/AutumnTreeNew_03", V3(66, 0, 172), V3(76, 0, 172)),
		},
		rows25
	),
})
local rows26, parts26 = boundaryOf({ 14, 15 })
piece({
	id = "A26", stage = "A", name = "Boundary: the south stubble's west and the lane's south", delta = { ["Boundary"] = parts26, ["Countryside/Near"] = -2 }, needs = { STRAIGHT, CORNER, "FieldHedge", "Hedgerow" },
	src = "Plan 1.2 runs 14 (StubbleWest x -165..-161, z 64..207) and 15 (LaneSouth z 64..68, x -366..-161) with their caps; parks Hedge_SouthStubble_W and _E; Hedge_SouthStubble_N rebuilt SOLID from FieldHedge at z 107, x -151..-80 (it ends 10 studs short of the run)",
	rows = concat(
		parkRows({ HEDGES .. "Hedge_SouthStubble_W", HEDGES .. "Hedge_SouthStubble_E" }),
		{ L.SWAP(HEDGES .. "Hedge_SouthStubble_N", fieldHedgeRebuild({ axis = "x", fixed = 105, lo = -162, hi = -66, n = 6, pitch = 16 }, { -151, -80 }, 107)) },
		rows26
	),
})
local rows27, parts27 = boundaryOf({ 17, 16 })
piece({
	id = "A27", stage = "A", name = "Boundary: the lane's north and the lane gate", delta = { ["Boundary"] = parts27 + 1 }, needs = { STRAIGHT, CORNER, END_CAP, GATE },
	src = "Plan 1.2 runs 17 (LaneNorth z -10..-6, x -366..-198) and 16 (LaneGate x -366..-362, z -10..68, the road's gap z 34..50) with their caps, and the LaneGate union (two pillars and two closed board leaves, 16 x 9 x 2) at (-364, 0, 42), yaw -90: the road ends at a closed gate in the hedge, 18 studs west of the seed cart's Waypoint01",
	rows = concat(rows27, { NEW("Boundary/LaneGate", buildLaneGate, true) }),
})
local rows28, parts28 = boundaryOf({ 18, 19, 20 })
piece({
	id = "A28", stage = "A", name = "Boundary: the Orchard and the paddock", delta = { ["Boundary"] = parts28, ["Countryside/Near"] = -1 }, needs = { STRAIGHT, CORNER },
	src = "Plan 1.2 runs 18 (OrchardWest x -202..-198, z -42..-6), 19 (OrchardNorth z -42..-38, x -202..-170) and 20 (PaddockWest x -174..-170, z -216..-38) with their caps; parks Fence_PaddockWest (PaddockWest replaces it); Fence_PaddockSouth rebuilt x -160..-113 (10 studs short of the run)",
	rows = concat(
		parkRows({ NEAR .. "Farmstead/Fence_PaddockWest" }),
		{ L.SWAP(NEAR .. "Farmstead/Fence_PaddockSouth", runRebuild({ axis = "x", fixed = -135, lo = -170, hi = -112, n = 7, pitch = 8 }, "fence", { { -170, -160 } })) },
		rows28
	),
})
local cornRows: { any } = {}
for _, c in { { "E1", 66, -75, 15.5, 126 }, { "E2", 66, 75, 15.5, 134 }, { "W1", -66, -75, -30.5, 184 }, { "W2", -66, 75, -30.5, 192 } } do
	-- the four corn rows leave the lanes and run along x in the South corn field (the pose is read at init by CountrysideLife, which leans each row about its pivot: a visual check in play)
	table.insert(cornRows, POSE(NEAR .. "Rows/Corn_" .. c[1], CFrame.new(c[2], 0, c[3]) * CFrame.Angles(0, math.rad(90), 0), CFrame.new(c[4], 0, c[5])))
end
piece({
	id = "A29", stage = "A", name = "Field clutter", delta = { ["Countryside/Near"] = -4 },
	src = "Plan section 2: parks the four Hedge_TractorField_* (W, N_E, E, N_W: the tractor field's hedges go, the pull lanes and the duck pond's bank clear); the four corn rows turn to yaw 0 and move into the South corn field (Corn_E1 (15.5, 0, 126), Corn_E2 (15.5, 0, 134), Corn_W1 (-30.5, 0, 184), Corn_W2 (-30.5, 0, 192); CountryMover Corn kept); FestivalField.Border.Bales moves to (82.5, 1.5, -63.7), closing the X2 slot beside the Prize Field gate",
	rows = concat(
		parkRows({ HEDGES .. "Hedge_TractorField_W", HEDGES .. "Hedge_TractorField_N_E", HEDGES .. "Hedge_TractorField_E", HEDGES .. "Hedge_TractorField_N_W" }),
		cornRows,
		{ POS("FestivalField/Border/Bales", V3(102, 1.5, -68), V3(82.5, 1.5, -63.7)) }
	),
})

-- ---------------------------------------------------------------- A30: the planner guards (GM decision 32, report 194b)
-- PathfindingService does not register a thin part (a 1 x 1 lantern post, a 2 x 2 bunting pole), nor a guard of 3 x 3 or 4 x 4 on it: measured in Studio (report 194b) on the real route spawn > WestYard, the path
-- through the post's place did not change for guards of 3 x 3 and 4 x 4 and went round it for 5 x 5 and 6 x 6. So a route can cut such a part and the d5-76 proof counts it a CROSSING. A guard is one invisible
-- 5 x 10 x 5 solid (CanCollide true, CanQuery false, CanTouch false, CastShadow false, Transparency 1, SmoothPlastic, anchored, no tag, a Note), centred where a part ALREADY blocks a player, as report 125's
-- TrailFence blockers were (10 tall: a jumper's apex over the walk is 6.4 studs, so nobody lands on top of one). They live in Map/PlannerGuards (made by the first unit, removed with the last: NEW rows with
-- makeParent). The reserve is 6 (plan 192, Part Budget); ONE is used: the d5-76 proof runs the plan's NAMED paths (the via-point table), and the lantern post is the only part those paths still cut (R15 and R18).
-- The crossings that stay as information lines of d5-76 (the free plans) are not guarded one by one: a long thin fence (Fence_YardWest, the EastStubble_S fence) cannot be covered by a guard at its end, the
-- planner crosses it elsewhere (prototyped in report 194b: the free R14 crossing moved 3.4 studs along the fence), and the south-east bunting pole (65.4, 37.5) is off the named R08 (its via-points run 5.5 studs
-- south of it): a guard there was built, measured and taken out again, because the free R08 plan still cuts it (the planner's long diagonal over the walk ignores the guard: chord 1.95 on the pole became 4.30 on
-- the guard), so it bought no proof and only widened an invisible obstruction 2 studs from the standing mark C8.
local GUARD_NOTE = "planner guard (report 194b, GM decision 32): an invisible solid round a part that already blocks a player, so that PathfindingService sees it; built by world/d5-24-pieces-layout.luau A30"
local function buildGuard(name: string, x: number, z: number): () -> Instance
	return function(): Instance
		return newPart(name, V3(5, 10, 5), CFrame.new(x, 5, z), "#4a8728", { transparency = 1, cc = true, cq = false, ct = false, shadow = false, attrs = { Note = GUARD_NOTE } })
	end
end
local GUARDS: { { any } } = {
	-- Hub.Decor.LanternPost_06.Post (1 x 6 x 1 at (-33, 4, 11)), on the green's way to the WestYard: R15 and R18 cut it (chord 1.01)
	{ "Guard_LanternPost_06", -33, 11 },
}
local guardRows: { any } = {}
for _, g in GUARDS do
	table.insert(guardRows, NEW("PlannerGuards/" .. g[1], buildGuard(g[1], g[2], g[3]), true))
end
piece({
	id = "A30", stage = "A", name = "Planner guards", delta = { ["PlannerGuards"] = #GUARDS },
	src = "GM decision 32 (report 194b): " .. #GUARDS .. " invisible 5 x 10 x 5 planner guard from the reserve of 6, on the one part the named-path routes of d5-76 still cut: the lantern post LanternPost_06 (R15, R18)",
	rows = guardRows,
})

-- what the install's status line reads: the run names (a union of a split run is BoundaryHedge_<Run>_<n>)
local runNames: { [string]: boolean } = {}
for _, run in RUNS do
	runNames[run.name] = true
end
EXPORT.boundaryRuns = runNames
EXPORT.boundaryRunCount = #RUNS
local totalParts = 1 -- the gate
for _, run in RUNS do
	totalParts += unionCount(run) + 1
end
return string.format("layout pieces A21-A30 registered; %d runs, Boundary %d parts (line 45), %d planner guards (A30); modules %s / %s / %s / %s. Next: world/d5-23-pieces-b.luau or world/d5-90-install.luau", #RUNS, totalParts, #GUARDS, STRAIGHT, CORNER, END_CAP, GATE)
