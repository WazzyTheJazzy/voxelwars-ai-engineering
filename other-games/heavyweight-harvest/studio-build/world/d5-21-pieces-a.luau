assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d5-21-pieces-a.luau (world-builder, giant-pumpkin v2 drop 5 step 0 DRAFT: never run in Studio) -- STAGE A of the Drop 5 world install: the builders and the pieces A01-A20 (W1-W15 with W4's mark
-- moves and the moved crossing, Plots 7-8, the Orchard, the stubble gate, the tracks and gaps, the signpost), in the form the layout plan (reports/v2/192, GM decision 27; drafted in report 187e) gives them:
-- A01 also parks AutumnTree_01 and _11; A06 parks Hedge_InnerEast and rebuilds Hedge_West solid; A08 rebuilds the stubble's west hedges solid and its north and east fences to their new ends (plus the fair-edge
-- fences 1.5 studs east, an addition of report 187e); A09 moves Plots 7-8 6 studs west (PLOT_GATE "open", Aiden's pick of 2026-10-20); A11 makes more props solid; A12 (the Far ring's road gate and edge hedges) is
-- DROPPED: the boundary replaces it (d5-24-pieces-layout.luau holds the boundary, A21-A29); A14 builds the four patch strips 6 wide from the PatchHedge model (report 193b, 194d) and caps them; A19 and A20 carry the new gaps and terrain. Load d5-22-models, d5-12-terrain and
-- d5-20-lib first; this file registers its pieces with the lib and changes nothing in the place. world/d5-90-install.luau (loaded last) is the switch that probes, applies and undoes them.
local L = (_G :: any).D5Lib
assert(L, "load world/d5-20-lib.luau first (and d5-22-models, d5-12-terrain before it)")

-- Plots 7 and 8 (layout plan section 3, Aiden 2026-10-20 "go with the hedgerow, open plots, and option A"): "open" is the only variant drafted: the full fence (A09) stays, the gate leaf stands open inside along
-- x -99.5 and the posts are Precise, so a player can walk in to the hay wagon. (The plan's "closedTall", a tall hedge and gate round each plot, is not drafted.)
local PLOT_GATE = "open"
-- (report 187e, an addition to the plan) the fair-edge fences east of the weigh stage move this far east in A08: the passage between the ScaleBase (x 60.25) and the fence (x 67.5) is 7.25 studs (7.46 on the
-- diagonal at the opening's mouth), short of the 8 the plan asks of R17 and R19; 1.5 gives 8.75. 0 = the plan as written (no rows): the 3.5-radius agent then takes the North Walk and its 7.5-wide pole pinch to the stubble gate, 134 studs and 8.3 s (R19) and 27.8 s (R17), against 124 studs, 7.7 s and 27.1 s with the shift.
local FAIR_EDGE_SHIFT = 1.5

local ATTR = L.ATTR
local BOX = L.BOX
local CS = L.CS
local EXPORT = L.EXPORT
local MAP = L.MAP
local MARK = L.MARK
local NEW = L.NEW
local POS = L.POS
local PRECISE = L.PRECISE
local PROP = L.PROP
local SWAP = L.SWAP
local TERRAIN = L.TERRAIN
local V3 = L.V3
local assertFlat = L.assertFlat
local assertFlatBoxes = L.assertFlatBoxes
local assertSameBox = L.assertSameBox
local at = L.at
local boxesOf = L.boxesOf
local buildModel = L.buildModel
local copyFlags = L.copyFlags
local decode = L.decode
local dropDoubled = L.dropDoubled
local fenceBoxes = L.fenceBoxes
local frameOf = L.frameOf
local fuse = L.fuse
local localRange = L.localRange
local rangeIntervals = L.rangeIntervals
local fieldHedgeBoxes = L.fieldHedgeBoxes
local moduleIntervals = L.moduleIntervals
local newPart = L.newPart
local oldFidelity = L.oldFidelity
local parkRows = L.parkRows
local partBounds = L.partBounds
local partOf = L.partOf
local piece = L.piece
local place = L.place
local railBoxes = L.railBoxes
local runBoxes = L.runBoxes
local scratch = L.scratch
local solo = L.solo
local splitKey = L.splitKey
local stageAt = L.stageAt
local stretchPost = L.stretchPost
local subtractGaps = L.subtractGaps
local treePaths = L.treePaths


-- ================================================================ STAGE A builders
-- ---------------------------------------------------------------- W2: the eight models that double cells (report 120 D2), rebuilt in place
-- loser = the part that gives up the doubled cells (the base geometry loses to the detail laid over it: walls to trim, roof to chimney, posts to beam and pumpkins, body to trim, post to
-- body, pony to mane; the AutumnTree is the one exception, the designer's call in report 190 and GM decision 22: its CANOPY gives up the 9 cells, so the trunk keeps its two branch stubs and
-- the canopy loses the two lowest layers of its core column (8 cells, so its bottom edge rises 1 stud and its box centre 0.5) and the one cell the second stub passes through); anchor = a
-- sibling part that is NOT rebuilt, so its CFrame and its bounding box in the model give the build pivot back (a union sits at the centre of its box). The priority was asked in report 187
-- and answered in decision 18 Q2 and decision 22.
local W2_MODELS: { [string]: { loser: string, anchor: string } } = {
	Barn = { loser = "Walls", anchor = "Roof" },
	Farmhouse = { loser = "Roof", anchor = "Walls" },
	FairArch = { loser = "Posts", anchor = "Beam" },
	Tractor = { loser = "Body", anchor = "Wheels" },
	Scarecrow = { loser = "Post", anchor = "Body" },
	CartPony = { loser = "PonyBody", anchor = "PonyLegs" },
	AutumnTree = { loser = "Canopy", anchor = "Trunk" },
}
local W2_NEEDS = { "Barn", "Farmhouse", "FairArch", "Tractor", "Scarecrow", "CartPony", "AutumnTree", "Poplar" }
local function w2Build(modelName: string): (any) -> Instance
	local spec = W2_MODELS[modelName]
	return function(old: Instance): Instance
		local modelInst = old.Parent :: Instance
		local m = decode(modelName)
		dropDoubled(m, spec.loser)
		local anchor = modelInst:FindFirstChild(spec.anchor)
		assert(anchor and anchor:IsA("BasePart"), modelInst:GetFullName() .. " has no anchor part " .. spec.anchor)
		local lo, hi = partBounds(m, partOf(m, spec.anchor))
		local pivot = (anchor :: BasePart).CFrame * CFrame.new(-(lo + hi) / 2)
		local built = buildModel(m, { pivot = pivot, only = { spec.loser }, variant = modelInst:GetAttribute("VoxelVariant"), collision = { [spec.loser] = oldFidelity(old) } })
		local part = built:FindFirstChild(spec.loser) :: BasePart
		assert(part, modelName .. ": the rebuild made no " .. spec.loser)
		part.Parent = scratch()
		built:Destroy()
		copyFlags(old, part)
		assertFlat(old, part, 1.25)
		assert((part.Position - (old :: BasePart).Position).Magnitude < 1.5, string.format("%s.%s drifted %.2f studs from the original: the pivot is wrong", modelName, spec.loser, (part.Position - (old :: BasePart).Position).Magnitude))
		return part
	end
end
-- the poplar rows (d3-53 ROWS): each row's Trunks union, rebuilt from the Poplar model's trunks with the doubled cells given up to the canopy
local POPLAR_ROWS = {
	{ 4, { -112, -98, -84, -70 } },
	{ 26, { -112, -98, -84, -70 } },
	{ -11.5, { -210, -222, -234, -246 } },
	{ 11.5, { -240, -252, -264, -276 } },
	{ -11.5, { -270, -282, -294, -306 } },
	{ 11.5, { -294, -306, -318, -330 } },
}
local function roadZ(x: number): number -- the road's centre line between (-200, 15) and (-344, 38) (d3-53)
	local pts = { { -200, 15 }, { -240, 22 }, { -280, 34 }, { -320, 40 }, { -344, 38 } }
	for k = 1, #pts - 1 do
		local a, b = pts[k], pts[k + 1]
		if x <= a[1] and x >= b[1] then
			return a[2] + (b[2] - a[2]) * (x - a[1]) / (b[1] - a[1])
		end
	end
	return 15
end
local function poplarTrunks(i: number): (any) -> Instance
	return function(old: Instance): Instance
		local m = decode("Poplar")
		dropDoubled(m, "Trunk")
		local row = POPLAR_ROWS[i]
		local boxes = {}
		for _, x in row[2] do
			local z = if i <= 2 then row[1] else roadZ(x) + row[1]
			for _, b in boxesOf(m, "Trunk", x, 0, z, nil) do
				table.insert(boxes, b)
			end
		end
		assertFlatBoxes(old, CFrame.identity, boxes, 1.25)
		local u = fuse("Trunks", CFrame.identity, boxes, { collision = oldFidelity(old), cc = false, cq = false, ct = false })
		copyFlags(old, u)
		return u
	end
end
local function w2Rows(): { any }
	local rows = {}
	local function add(path: string, build: (any) -> Instance, extra: any?)
		local r: any = { kind = "swap", path = path, build = build }
		for k, v in extra or {} do
			r[k] = v
		end
		table.insert(rows, r)
	end
	add("Countryside/Near/Farmstead/Barn/Walls", w2Build("Barn"))
	add("Countryside/Near/Farmstead/Farmhouse/Roof", w2Build("Farmhouse"))
	add("FairPaths/FairArch/Posts", w2Build("FairArch"))
	add("Countryside/Near/Animals/Tractor/Body", w2Build("Tractor"))
	add("Countryside/Near/Animals/Scarecrow_01/Post", w2Build("Scarecrow"))
	add("Countryside/Near/Animals/Scarecrow_02/Post", w2Build("Scarecrow"))
	-- the pony Model has PonyBody as its PrimaryPart: the new body takes that over, and undo gives it back
	add("FairPaths/SeedCart/Pony/PonyBody", w2Build("CartPony"), {
		onInstall = function(new: Instance, parent: Instance)
			if parent:IsA("Model") then
				parent.PrimaryPart = new :: BasePart
			end
		end,
		onRestore = function(old: Instance, parent: Instance)
			if parent:IsA("Model") then
				parent.PrimaryPart = old :: BasePart
			end
		end,
	})
	-- the AutumnTree rebuilds its CANOPY (the other nine models rebuild the part the report names): the Trunk stays, with its two branch stubs, and anchors the pivot
	for i = 1, 10 do
		add(string.format("Countryside/Near/FieldTrees/AutumnTreeNew_%02d/Canopy", i), w2Build("AutumnTree"))
	end
	for i = 1, 6 do
		add(string.format("Countryside/Near/PoplarRows/PoplarRow_%02d/Trunks", i), poplarTrunks(i))
	end
	return rows
end

-- ---------------------------------------------------------------- runs with a gap (W15) and a district fence with a gap (the Orchard)
-- spec: { axis, fixed, lo, hi, n, pitch } is how d3 built the run (B.run: n modules of `pitch` centred on the middle of lo..hi); gaps are WORLD intervals along the axis. kind "fence" makes
-- SplitRailFence stretches (railBoxes), kind "hedge" clips the Hedgerow modules. Returns the swap row's build function.
-- A run with a gap INSIDE it is two stretches in one union, and a Box-fidelity union collides as its bounding box, which would seal the gap again (W5's lesson, buglist #56): such a union is built
-- PreciseConvexDecomposition; a run whose gap is at its end stays one stretch and keeps the original's fidelity.
local function stretchCount(ivs: { { number } }): number
	local n, prevHi: number? = 0, nil
	for _, iv in ivs do
		if prevHi == nil or iv[1] - prevHi > 0.001 then
			n += 1
		end
		prevHi = iv[2]
	end
	return n
end
-- range (optional, "fence" only): the WORLD interval the rebuilt run covers when its ends move (the layout plan lengthens or shortens FieldFence_EastStubble_N/_E/_S, FieldFence_SouthCorn_W): whole modules from the
-- low end, the last one the remainder (L.rangeIntervals); without it the run keeps the original's modules. The gaps are cut out of either.
local function runRebuild(spec: any, kind: string, gaps: { { number } }, range: { number }?): (any) -> Instance
	return function(old: Instance): Instance
		local mid = (spec.lo + spec.hi) / 2
		-- the run rebuilt without its gap must be the run that stands (same box, same place), else this spec is not what d3 built
		local whole: { any } = {}
		if kind == "fence" then
			for _, iv in moduleIntervals(spec.n, spec.pitch) do
				for _, b in railBoxes(iv[1], iv[2]) do
					table.insert(whole, b)
				end
			end
		else
			whole = runBoxes(decode("Hedgerow"), "Hedge", spec.n, spec.pitch, nil)
		end
		assertSameBox(old, frameOf(spec.axis, spec.fixed, mid), whole, 0.6)
		local lgaps = {}
		for _, g in gaps do
			table.insert(lgaps, localRange(spec.axis, mid, g[1], g[2]))
		end
		local base = moduleIntervals(spec.n, spec.pitch)
		if range then
			assert(kind == "fence", "a new range is for fences")
			local lr = localRange(spec.axis, mid, range[1], range[2])
			base = rangeIntervals(lr[1], lr[2], spec.pitch)
		end
		local ivs = subtractGaps(base, lgaps)
		local boxes: { any } = {}
		if kind == "fence" then
			for _, iv in ivs do
				if iv[2] - iv[1] >= 2 then
					for _, b in railBoxes(iv[1], iv[2]) do
						table.insert(boxes, b)
					end
				end
			end
		else
			boxes = runBoxes(decode("Hedgerow"), "Hedge", spec.n, spec.pitch, ivs)
		end
		local o: any = old
		local collision = if stretchCount(ivs) > 1 then PRECISE else oldFidelity(old)
		return fuse(old.Name, frameOf(spec.axis, spec.fixed, mid), boxes, { collision = collision, cc = o.CanCollide, cq = o.CanQuery, ct = o.CanTouch, shadow = o.CastShadow })
	end
end
-- d3-54's district fence (fenceBoxes of each stretch) with gaps: the stretches are the interval lo..hi minus the world gaps, fused as one union in the original's frame
local function districtFence(axis: string, fixed: number, lo: number, hi: number, gaps: { { number } }): (any) -> Instance
	return function(old: Instance): Instance
		local mid = (lo + hi) / 2
		assertSameBox(old, frameOf(axis, fixed, mid), fenceBoxes(hi - lo), 0.6)
		local stretches = subtractGaps({ { lo, hi } }, gaps)
		local boxes: { any } = {}
		for _, s in stretches do
			local shift = if axis == "x" then (s[1] + s[2]) / 2 - mid else mid - (s[1] + s[2]) / 2
			for _, b in fenceBoxes(s[2] - s[1]) do
				table.insert(boxes, { b[1], b[2] + shift, b[3], b[4], b[5], b[6], b[7] })
			end
		end
		local o: any = old
		local collision = if #stretches > 1 then PRECISE else oldFidelity(old) -- a gap inside the fence must stay open (see runRebuild)
		return fuse(old.Name, frameOf(axis, fixed, mid), boxes, { collision = collision, cc = o.CanCollide, cq = o.CanQuery, ct = o.CanTouch, shadow = o.CastShadow })
	end
end
local function districtFenceNew(name: string, axis: string, fixed: number, lo: number, hi: number): () -> Instance
	return function(): Instance
		return fuse(name, frameOf(axis, fixed, (lo + hi) / 2), fenceBoxes(hi - lo), { collision = BOX, cc = true, cq = true, ct = false })
	end
end
-- a Hedgerow run rebuilt SOLID from the FieldHedge model (the layout plan's field edges: real, 3-tall hedges that bound something): spec is how d3 built the run that stands (the same record as runRebuild's, so
-- the original is checked against the Hedgerow model first), `range` the world interval of the new run along the same axis, `fixed` (optional) the new line when it moves (Hedge_SouthStubble_N: z 105 -> 107).
-- One union, Box collision (a straight run's box is its band), CanCollide true.
local function fieldHedgeRebuild(spec: any, range: { number }, fixed: number?): (any) -> Instance
	return function(old: Instance): Instance
		local mid = (spec.lo + spec.hi) / 2
		assertSameBox(old, frameOf(spec.axis, spec.fixed, mid), runBoxes(decode("Hedgerow"), "Hedge", spec.n, spec.pitch, nil), 0.6)
		local boxes, frame = fieldHedgeBoxes(spec.axis, fixed or spec.fixed, range[1], range[2])
		local o: any = old
		return fuse(old.Name, frame, boxes, { collision = BOX, cc = true, cq = o.CanQuery, ct = o.CanTouch, shadow = o.CastShadow })
	end
end
EXPORT.runRebuild = runRebuild
EXPORT.districtFence = districtFence
EXPORT.districtFenceNew = districtFenceNew
EXPORT.fieldHedgeRebuild = fieldHedgeRebuild

-- ---------------------------------------------------------------- the East stubble gate (W5): the FarmGate model across the hedge's gap at (97, 0), the leaf standing open inside
local function buildStubbleGate(): Instance
	local gate = place("FarmGate", {
		pivot = CFrame.new(97, 0, 0) * CFrame.Angles(0, math.rad(90), 0),
		name = "Field_Gate_EastStubble",
		expect = { "Gate", "Posts" },
		collision = { Posts = PRECISE },
		flags = { Posts = { CanCollide = true }, Gate = { CanCollide = true } },
	})
	-- the leaf: hinged on the north post (its centre z -5.5), lying along +X into the field for its 10 studs; the opening z -5..5 stays free, the Kite track leaves to the south-east
	local leaf = gate:FindFirstChild("Gate") :: BasePart
	leaf.Name = "GateOpen"
	leaf.CFrame = CFrame.new(102.25, leaf.Position.Y, -5.5)
	return gate
end

-- ---------------------------------------------------------------- Plots 7 and 8 (W6, W7): four fence runs closed round each plot, a hay wagon inside; layout plan: every child moves 6 studs west
-- (the farm lane between Plot 7 and Patch 1 is 12 wide, x -75..-63, 10 at its mouth; the south lane likewise), and the plots are OPEN: the gate leaf lies inside along x -99.5 and the Posts are Precise
local PLOT_DX = -6
local PLOTS = {
	{ id = "Plot7", sgn = -1, back = -98, lo = -98, hi = -48, wagonZ = -76 },
	{ id = "Plot8", sgn = 1, back = 98, lo = 48, hi = 98, wagonZ = 76 },
}
local function buildHayWagon(z: number): () -> Instance
	return function(): Instance
		return place("HayTrailer", {
			pivot = CFrame.new(-94, 0, z),
			name = "HayWagon",
			rename = { Trailer = "Wagon", Bales = "Hay" },
			expect = { "Bales", "Trailer" },
			flags = { Trailer = { CanCollide = true }, Bales = { CanCollide = true } },
		})
	end
end

-- ---------------------------------------------------------------- the Orchard (MarketLane): apple rows either side of the road, two picnics
local ORCHARD_XS = { -182, -172, -162, -152, -142, -132 }
local ORCHARD_PLOTS = { { "North", { -8, -22 } }, { "South", { 36, 50 } } }
local ORCHARD_PALETTE = { l = "#6f9a42", g = "#84ab4f", R = "#d0453a" } -- canopies #6f9a42 / #84ab4f, apples #d0453a (architecture World Layout, Orchard colours)
local function buildOrchard(): Instance
	local folder = Instance.new("Folder")
	folder.Name = "Orchard"
	folder.Parent = scratch()
	local m = decode("AppleTree")
	dropDoubled(m, "Trunk") -- the trunk's top voxel stands inside the canopy (4 doubled cells)
	splitKey(m, "Canopy", "R", "Apples")
	for _, plot in ORCHARD_PLOTS do
		local trunks, canopies, apples = {}, {}, {}
		for _, z in plot[2] do
			for _, x in ORCHARD_XS do
				for _, b in boxesOf(m, "Trunk", x, 0, z, ORCHARD_PALETTE) do
					table.insert(trunks, b)
				end
				for _, b in boxesOf(m, "Canopy", x, 0, z, ORCHARD_PALETTE) do
					table.insert(canopies, b)
				end
				for _, b in boxesOf(m, "Apples", x, 0, z, ORCHARD_PALETTE) do
					table.insert(apples, b)
				end
			end
		end
		local o = { collision = BOX, cc = false, cq = false, ct = false, parent = folder }
		fuse("Trunks_" .. plot[1], CFrame.identity, trunks, o)
		local c = fuse("Canopies_" .. plot[1], CFrame.identity, canopies, o)
		local a = fuse("Apples_" .. plot[1], CFrame.identity, apples, o)
		CS:AddTag(c, "SeasonalDecor")
		CS:AddTag(a, "SeasonalDecor")
	end
	for _, pk in { { "Picnic_North", -15 }, { "Picnic_South", 43 } } do
		place("Picnic", { pivot = CFrame.new(-150, 0, pk[2]), name = pk[1], parent = folder, expect = { "Basket", "Blanket" }, flags = { Blanket = { CanCollide = false }, Basket = { CanCollide = false } } })
	end
	return folder
end

-- ---------------------------------------------------------------- the Far ring walls: the status output's terrain read (W8, dropped by the layout plan: the boundary of d5-24-pieces-layout.luau replaces the
-- road gate and the edge hedges; the four +-600 walls stay as an unreachable backstop)
local function terrainHeight(x: number, z: number): number
	local p = RaycastParams.new()
	p.FilterType = Enum.RaycastFilterType.Include
	p.FilterDescendantsInstances = { TERRAIN }
	p.IgnoreWater = true
	local r = workspace:Raycast(V3(x, 300, z), V3(0, -600, 0), p)
	return if r then r.Position.Y else 0
end
local WALL_FIXED = { East = 596, West = -596, North = -596, South = 596 }
-- the intervals where the terrain stands 4 studs or higher along a wall line (x or z = +-596): a read-only line of the status output (the walls stay as the backstop behind the boundary)
local function scanWall(side: string): string
	local axis = if side == "East" or side == "West" then "z" else "x"
	local ivs, cur = {}, nil
	for u = -600, 600, 4 do
		local h = if axis == "z" then terrainHeight(WALL_FIXED[side], u) else terrainHeight(u, WALL_FIXED[side])
		if h >= 4 then
			if not cur then
				cur = { u, u, h }
			end
			cur[2] = u
			cur[3] = math.max(cur[3], h)
		elseif cur then
			table.insert(ivs, cur)
			cur = nil
		end
	end
	if cur then
		table.insert(ivs, cur)
	end
	local t = {}
	for _, v in ivs do
		table.insert(t, string.format("[%d..%d] max %.0f", v[1], v[2], v[3]))
	end
	return side .. " wall: " .. (if #t > 0 then table.concat(t, " | ") else "no hill 4 studs high")
end

-- ---------------------------------------------------------------- W10: the headless furniture scarecrows (Middle.FurnitureSector_02..04, d3-52's plan data)
local FURNITURE: { [number]: { { any } } } = {
	[2] = {
		{ "bale", 55.2, -399.1, 0 }, { "bale", 20.4, -387.3, 0 }, { "bale", 31.9, -382.9, 0 }, { "bale", 38.0, -292.3, 0 },
		{ "bale", 30.4, -315.5, 0 }, { "bale", 5.3, -313.1, 0 }, { "scarecrow", 120.0, -225.2, 180 },
	},
	[3] = {
		{ "bale", 36.0, 351.9, 90 }, { "bale", 28.3, 328.9, 90 }, { "bale", 31.6, 316.4, 0 }, { "scarecrow", 148.7, 281.9, 0 },
		{ "bale", 187.8, 208.0, 0 }, { "bale", 218.1, 223.6, 90 }, { "bale", 206.1, 236.3, 0 }, { "bale", 207.4, 231.4, 90 },
		{ "bale", 194.9, 374.6, 90 }, { "bale", 219.3, 340.3, 90 }, { "bale", 208.3, 373.4, 90 }, { "bale", 250.6, 190.2, 0 },
		{ "bale", 259.1, 204.3, 0 }, { "bale", 251.2, 198.4, 90 }, { "bale", 255.5, 229.8, 0 },
	},
	[4] = {
		{ "bale", -382.2, 143.3, 90 }, { "bale", -345.9, 145.6, 0 }, { "scarecrow", -299.1, 92.3, 270 }, { "bale", -260.1, 190.6, 90 },
		{ "bale", -260.8, 216.7, 90 }, { "bale", -271.7, 217.1, 0 }, { "bale", -106.5, 258.6, 90 }, { "bale", -153.6, 264.2, 0 },
		{ "bale", -158.0, 294.0, 0 }, { "bale", -110.5, 281.3, 90 }, { "bale", -120.4, 344.7, 90 }, { "bale", -147.9, 338.5, 0 },
		{ "bale", -147.8, 359.3, 90 }, { "scarecrow", -35.3, 328.5, 270 }, { "bale", -55.2, 397.5, 0 }, { "bale", -22.1, 387.3, 90 },
		{ "bale", -25.7, 399.3, 0 },
	},
}
local function furnitureSector(k: number): (any) -> Instance
	return function(old: Instance): Instance
		local boxes: { any } = {}
		for _, f in FURNITURE[k] do
			local x, z, yaw = f[2], f[3], f[4]
			local turned = yaw == 90 or yaw == 270
			if f[1] == "bale" then
				table.insert(boxes, { "#e2c25a", x - (if turned then 1.5 else 2), 0, z - (if turned then 2 else 1.5), if turned then 3 else 4, 3, if turned then 4 else 3 })
			else
				table.insert(boxes, { "#6e4527", x - 0.5, 0, z - 0.5, 1, 5, 1 }) -- post
				table.insert(boxes, { "#c8473a", x - 1, 2, z - 0.5, 2, 4, 1 }) -- body
				table.insert(boxes, { "#8a5a35", x - (if turned then 0.25 else 2.25), 4.5, z - (if turned then 2.25 else 0.25), if turned then 0.5 else 4.5, 0.5, if turned then 4.5 else 0.5 }) -- arms
				table.insert(boxes, { "#f3e3c3", x - 1.25, 5.5, z - 0.5, 2.5, 1.5, 1 }) -- the head the plan left out (Scarecrow.json's cream face, 2.5 wide)
				table.insert(boxes, { "#e2c25a", x - 1.75, 7, z - 1.25, 3.5, 1, 2.5 }) -- the hat, now sitting on the head (it floated at 6.5)
			end
		end
		local u = fuse(old.Name, CFrame.identity, boxes, { collision = BOX, cc = false, cq = false, ct = false, shadow = false })
		u.RenderFidelity = Enum.RenderFidelity.Automatic
		-- the heads and the hat change only the height: the footprint must equal the original's, or the plan data here is not what stands in the world
		local o: any = old
		assert(math.abs(u.Size.X - o.Size.X) < 0.2 and math.abs(u.Size.Z - o.Size.Z) < 0.2, string.format("%s: footprint %.1f x %.1f, the original is %.1f x %.1f: d3-52's furniture plan differs from the world", old.Name, u.Size.X, u.Size.Z, o.Size.X, o.Size.Z))
		return u
	end
end

-- ---------------------------------------------------------------- W11: the patch hedge strips at 8.5 studs, 6 wide (fence to fence), the experience-designer's PatchHedge (report 193b); d3-31's checker stays only as the footprint check of the strip that stands
local HEDGE_H = 8.5
-- d3-31's boxes for a strip of width w (3 = the strip that stands, the footprint check below; 6 was the checker the 4.1.2 build used before PatchHedge), 50 long, centred on the origin
local function stripBoxes(w: number): { any }
	local hedge = { { "#4a8728", -w / 2, 0, -25, w, 1, 50 }, { "#5c9a3c", -w / 2, 1, -25, w, 1, 50 } }
	local full = math.floor(HEDGE_H)
	for y = 2, math.ceil(HEDGE_H) - 1 do
		local height = if y < full then 1 else HEDGE_H - full
		local shift = (y - 2) * 2
		for i = -1, 16 do
			local a = -25 + i * 5 - shift
			for _, seg in { { a, a + 3, "#6ead4f" }, { a + 3, a + 5, "#5c9a3c" } } do
				local lo, hi = math.max(seg[1], -25), math.min(seg[2], 25)
				if hi - lo > 0.01 then
					table.insert(hedge, { seg[3], -w / 2, y, lo, w, height, hi - lo })
				end
			end
		end
	end
	return hedge
end
-- Report 193b / 194d: the strips are no longer d3-31's checker (the two-tone slabs of the 4.1.2 captures, "random long grass blocks"): each is the experience-designer's PatchHedge, nine bushes in the
-- boundary hedge's family. The model: one part `Hedge`, 50 x 10 x 6 voxels (168 boxes against the checker's 146), origin (-25, -1.5, -3): the pivot is the base centre on the ground and the voxel grid starts 1.5 studs
-- below it (the first row is sunk), +X along the strip with voxel x 0 at the WALK end. Placed at the strip's centre with yaw +90 for z < 0 (voxel x 0 at z -48) and -90 for z > 0 (at z +48), the unit's box is
-- x +-19..+-25, z +-48..+-98, y -1.5..8.5: above the ground exactly the checker strip's box (collisions, raycasts and the edge proofs meet the same solid), 1.5 studs more of it sunk in the terrain. One union per
-- strip, Box collision, the old strip's CanCollide, CanQuery, CanTouch and CastShadow. The union keeps the frame's turn, so its Size reads (50, 10, 6) with a 90 degree CFrame: a check reads the box (extents), not Size.
local function hedgeStrip(x: number, z: number): (any) -> Instance
	return function(old: Instance): Instance
		-- the 3-wide pattern is the strip that stands (its footprint is checked against the original); PatchHedge's 6 wide fills the gap between the two fences (x +-19..+-25) so no 1.5-stud slit is left
		assertFlatBoxes(old, CFrame.new(x, 0, z), stripBoxes(3), 0.6)
		local o: any = old
		local yaw = if z < 0 then 90 else -90
		return solo("PatchHedge", old.Name, CFrame.new(x, 0, z) * CFrame.Angles(0, math.rad(yaw), 0), { collision = BOX, cc = o.CanCollide, cq = o.CanQuery, ct = o.CanTouch, shadow = o.CastShadow })
	end
end
-- The caps (the designer's P3, GM 194d: yes). A player who climbs a strip from the 4.25-stud patch fence would stand on the box top at y 8.5, and over the eight dips between the bushes (the leaves sit 1-2 studs
-- lower) would seem to stand on air. One invisible Part over each strip's footprint, y 8.5..40, like the boundary's caps: Transparency 1, CanCollide true, CanQuery false, CanTouch false, CastShadow false, anchored, a Note.
-- A solo jumper never touches one (the strip's own wall stops the body first); it only stops a stand on top. 6 x 31.5 x 50 at the strip's centre, y 24.25. They are NEW rows of A14 (staged in Drop5Stage.New on undo).
local PATCH_CAP_Y0, PATCH_CAP_Y1 = 8.5, 40
local PATCH_CAP_NOTE = "layout cap: no standing on the patch hedge"
local function patchCap(name: string, x: number, z: number): () -> Instance
	return function(): Instance
		return newPart(name, V3(6, PATCH_CAP_Y1 - PATCH_CAP_Y0, 50), CFrame.new(x, (PATCH_CAP_Y0 + PATCH_CAP_Y1) / 2, z), "#4a8728", { transparency = 1, cc = true, cq = false, ct = false, shadow = false, attrs = { Note = PATCH_CAP_NOTE } })
	end
end

-- ---------------------------------------------------------------- W12: the signpost (post 12 tall, boards 6 x 2 x 0.4, three new boards)
local SIGN_AXIS = V3(15, 0, 6) -- the post's axis (x, z)
-- the four boards: path, old centre, bearing target index; heights re-seated at a 1.4 pitch so that seven boards fit the 12-stud post (3.6 .. 12.0)
local SIGN_OLD = {
	{ "Board_Stall", V3(12.716, 3.6, 5.726) },
	{ "Board_Stage", V3(17.203, 5.1, 5.339) },
	{ "Board_Patches", V3(14.174, 6.6, 8.147) },
	{ "Board_Records", V3(13.667, 8.1, 4.126) },
}
local SIGN_NEW = { -- name, word, target (x, z) the board points at, the architecture's bearings: the GlasshousePath, the access track, the stubble gate
	{ "Board_Regatta", "Mill Pond", V3(90, 0, 53) },
	{ "Board_Pull", "Tractor Pull", V3(73, 0, -48) },
	{ "Board_Kite", "Kite Hill", V3(97, 0, 0) },
}
local SIGN_REACH = 3.5 -- the new centre's distance from the post's axis: the inner end stays where it was (old centre 2.3 out, half length 1.8; new half length 3.0)
local function signHeight(i: number): number
	return 3.6 + (i - 1) * 1.4
end
local function signCentre(old: Vector3, i: number): Vector3
	local d = V3(old.X - SIGN_AXIS.X, 0, old.Z - SIGN_AXIS.Z).Unit
	return V3(SIGN_AXIS.X + d.X * SIGN_REACH, signHeight(i), SIGN_AXIS.Z + d.Z * SIGN_REACH)
end
local function buildSignBoard(name: string, word: string, target: Vector3, i: number): () -> Instance
	return function(): Instance
		local tpl = assert(at(MAP, "Hub/Signpost/Board_Stage") or stageAt("Superseded", "Hub/Signpost/Board_Stage"), "no Board_Stage to clone")
		local b = tpl:Clone() :: Part
		b.Name = name
		local d = V3(target.X - SIGN_AXIS.X, 0, target.Z - SIGN_AXIS.Z).Unit
		local centre = V3(SIGN_AXIS.X + d.X * SIGN_REACH, signHeight(i), SIGN_AXIS.Z + d.Z * SIGN_REACH)
		-- the board's long axis lies along the bearing and its front (-Z) looks along (d.Z, -d.X): the convention of the four old boards (Board_Stage faces (-0.29, 0, -0.96) for a bearing (0.96, 0, -0.29))
		b.Size = V3(6, 2, 0.4)
		b.CFrame = CFrame.lookAt(centre, centre + V3(d.Z, 0, -d.X))
		for _, gname in { "FrontGui", "BackGui" } do
			local gui = b:FindFirstChild(gname)
			local label = gui and gui:FindFirstChild("WordLabel")
			if label and label:IsA("TextLabel") then
				label.Text = word
				label.TextSize = 64
			end
			local pic = gui and gui:FindFirstChild("Picture")
			if pic and pic:IsA("ImageLabel") then
				pic.Image = ""
			end
		end
		b.Parent = scratch()
		return b
	end
end
local function buildSignPost(old: Instance): Instance
	local m = decode("Signpost")
	stretchPost(m, 6)
	local o: any = old
	local post = fuse("Post", CFrame.new(15, 1, 6), boxesOf(m, "Post", 0, 0, 0, nil), { collision = oldFidelity(old), cc = o.CanCollide, cq = o.CanQuery, ct = o.CanTouch, shadow = o.CastShadow })
	return post
end
-- ---------------------------------------------------------------- STAGE A
piece({
	id = "A01", stage = "A", name = "W1 tree belts and the lane canopies", delta = { ["Countryside/Near"] = -24 },
	src = "architecture-v2-drop5 W1 (D1, #54): delete AutumnTree_02/04/06/08/10 (north belt) and 12/14/16/18/20 (south belt); Studio proof: no test camera inside a canopy at slots 3-5 (yaw +-30). Layout plan (192 section 2): also AutumnTree_01 (-60, -104) and _11 (-60, 104), whose canopies hang over the farm lane and the south lane (the 4-stud rule of the two lanes): 12 trees, 24 parts",
	rows = parkRows(treePaths({ 1, 2, 4, 6, 8, 10, 11, 12, 14, 16, 18, 20 })),
})
piece({
	id = "A02", stage = "A", name = "W3 road copse", delta = { ["Countryside/Near"] = -6 },
	src = "W3 (D3): delete AutumnTree_22, 23 and 24 (AutumnTree_21 stays)",
	rows = parkRows(treePaths({ 22, 23, 24 })),
})
piece({
	id = "A03", stage = "A", name = "W2 doubled voxel cells", delta = {}, needs = W2_NEEDS,
	src = "W2 (D2, report 120): rebuild the lower-priority union of Barn.Walls, Farmhouse.Roof, FairArch.Posts, Tractor.Body, Scarecrow_01/_02.Post, Pony.PonyBody, AutumnTreeNew_01..10.Canopy (the one exception: the canopy gives up the 9 cells and the trunk keeps its branch stubs, GM decision 22) and PoplarRow_01..06.Trunks in place (23 swaps, 0 parts); the FairArch's SignBoard is not rebuilt (decision 17)",
	rows = w2Rows(),
})
piece({
	id = "A04", stage = "A", name = "W4 growers", delta = {},
	src = "W4 (D4, #54) with GM decision 3 and rebase B2: Fern to (58, 12), Mabel to (58, 28) (Theo stays at 20), trolleys 3 studs behind at x 61 (Trolley3 at z 27, one stud north of Mabel's: report 227b, GM ruling 4: at z 28 its 5 x 5 display pumpkin stood 0.86 studs from the family leg C7>C5 and 1.47-1.50 from C7>C8, C8>C7 and S5>C7, the proof asks 1.5; z 27 clears every leg by 1.64 or more, the smallest move that does so and keeps the row at x 61: z 27.18 is the threshold); H_FERN and H_MABEL move with them, MarkIds kept. Fairgoer4 stays (decision 3)",
	rows = {
		POS("Hub/People/Fairgoer1", V3(58, 4.192, 14), V3(58, 4.192, 12)),
		POS("Hub/People/Fairgoer3", V3(58, 4.192, 26), V3(58, 4.192, 28)),
		POS("Hub/GrowerTrolleys/Trolley1", V3(61, 1, 14), V3(61, 1, 12)),
		POS("Hub/GrowerTrolleys/Trolley3", V3(61, 1, 26), V3(61, 1, 27)),
		MARK("H_FERN", { 58, 14, 90, "Home" }, { 58, 12, 90 }),
		MARK("H_MABEL", { 58, 26, 90, "Home" }, { 58, 28, 90 }),
	},
})
piece({
	id = "A05", stage = "A", name = "Trips' lawn crossing", delta = {},
	src = "rebase World Layout 1: X_V2a, X_V2ae, X_V2at, X_V2b, X_V2c move out of the Guess cart to the band z -104.5 between the race boards (MarkIds kept; Content gains R2 and R7 in trip_fern and trip_theo)",
	rows = {
		MARK("X_V2a", { 92.5, -85, -90, "Walk" }, { 92.5, -104.5, -90 }),
		MARK("X_V2ae", { 93.99, -85, -90, "Walk" }, { 93.99, -104.5, -90 }),
		MARK("X_V2at", { 95.02, -85, -90, "Walk" }, { 95.02, -104.5, -90 }),
		MARK("X_V2b", { 101, -85, -90, "Walk" }, { 110, -104.5, -96.3 }),
		MARK("X_V2c", { 127, -85, -51.7, "Walk" }, { 128, -102.5, -97.9 }),
	},
})
piece({
	id = "A06", stage = "A", name = "Glasshouse Garden opens", delta = { ["GlasshouseGarden"] = -1 }, needs = { "FieldHedge", "Hedgerow" },
	src = "W5/W6 (D5, D6, #56): Status Open; the gate moves from Edge into Entrance and the rest of Edge becomes Border; Entrance.FarmGate.Posts Precise; Entrance.Gate swung open inside along z 58.5..68.5, at x 82.75 (report 187e issue 1: the blueprint's x 84.5 stood 1.75 from the rebuilt hedge, a dead slit 9.8 long; the leaf now rests against the hedge's east face at x 82.5, like a gate pinned back). Layout plan (192 sections 2 and 3): Border.Hedge_InnerEast is PARKED (the east bank is 9.25 wide and the 1.75 slit goes; -1 part) and Border.Hedge_West is rebuilt SOLID at x 81, z 58.75..140 from the FieldHedge model (3 tall, the garden's west edge: 0 parts)",
	rows = {
		{ kind = "folder", path = "GlasshouseGarden/Entrance" },
		{ kind = "move", from = "GlasshouseGarden/Edge/FarmGate/Gate", to = "GlasshouseGarden/Entrance" },
		{ kind = "move", from = "GlasshouseGarden/Edge/FarmGate", to = "GlasshouseGarden/Entrance" },
		{ kind = "rename", path = "GlasshouseGarden/Edge", to = "Border" },
		PROP({ "GlasshouseGarden/Entrance/FarmGate/Posts", "GlasshouseGarden/Edge/FarmGate/Posts" }, "CollisionFidelity", BOX, PRECISE),
		PROP({ "GlasshouseGarden/Entrance/Gate", "GlasshouseGarden/Edge/FarmGate/Gate" }, "CFrame", CFrame.new(90, 2.25, 58.5), CFrame.new(82.75, 2.25, 63.5) * CFrame.Angles(0, math.rad(90), 0)),
		SWAP("GlasshouseGarden/Border/Hedge_West", fieldHedgeRebuild({ axis = "z", fixed = 81, lo = 62, hi = 142, n = 5, pitch = 16 }, { 58.75, 140 })),
		{ kind = "park", path = "GlasshouseGarden/Border/Hedge_InnerEast" },
		ATTR("GlasshouseGarden", "Status", "Reserved", "Open"),
	},
})
piece({
	id = "A07", stage = "A", name = "Race board posts", delta = {},
	src = "W5 (D5, #56): FestivalField.WeekRaceBoard.Posts and PrizeRaceBoard.Posts CollisionFidelity Box -> PreciseConvexDecomposition (a 3-stud gap under each face stops being a block)",
	rows = {
		PROP("FestivalField/WeekRaceBoard/Posts", "CollisionFidelity", BOX, PRECISE),
		PROP("FestivalField/PrizeRaceBoard/Posts", "CollisionFidelity", BOX, PRECISE),
	},
})
local stubbleRows: { any } = {
	{ kind = "park", path = "Countryside/Near/FieldFences/Field_GatePosts_EastStubble" },
	NEW("Countryside/Near/FieldFences/Field_Gate_EastStubble", buildStubbleGate),
	-- the two west runs rebuilt SOLID from the FieldHedge model (they are the stubble's west edge now: layout plan section 2), z -51..-6 and 6..51 so they meet the gate posts (z +-6)
	SWAP("Countryside/Near/Hedges/Hedge_EastStubble_W_N", fieldHedgeRebuild({ axis = "z", fixed = 97, lo = -51, hi = -3, n = 3, pitch = 16 }, { -51, -6 })),
	SWAP("Countryside/Near/Hedges/Hedge_EastStubble_W_S", fieldHedgeRebuild({ axis = "z", fixed = 97, lo = 3, hi = 51, n = 3, pitch = 16 }, { 6, 51 })),
	-- the north fence runs x 98.5..242 (from the hedge's east face to the east fence) and the east fence z -50..50 (from corner to corner), so the stubble's four corners close (layout plan A08)
	SWAP("Countryside/Near/FieldFences/FieldFence_EastStubble_N", runRebuild({ axis = "x", fixed = -50, lo = 102, hi = 238, n = 17, pitch = 8 }, "fence", {}, { 98.5, 242 })),
	SWAP("Countryside/Near/FieldFences/FieldFence_EastStubble_E", runRebuild({ axis = "z", fixed = 242, lo = -48, hi = 48, n = 12, pitch = 8 }, "fence", {}, { -50, 50 })),
}
if FAIR_EDGE_SHIFT ~= 0 then
	-- (report 187e) the two fair-edge fences east of the weigh stage, 1.5 studs east: the ScaleBase-to-fence passage is 7.25 and the opening's diagonal 7.46; 8.75 and 8.9 after
	table.insert(stubbleRows, POS("Countryside/Near/FieldFences/Field_FairEdgeFence_North", V3(67.75, 1.5, -20.5), V3(67.75 + FAIR_EDGE_SHIFT, 1.5, -20.5)))
	table.insert(stubbleRows, POS("Countryside/Near/FieldFences/Field_FairEdgeFence_South", V3(67.75, 1.5, 20.5), V3(67.75 + FAIR_EDGE_SHIFT, 1.5, 20.5)))
end
piece({
	id = "A08", stage = "A", name = "East stubble gate", delta = { ["Countryside/Near"] = 1 }, needs = { "FarmGate", "Hedgerow", "FieldHedge" },
	src = "W5/W15, World Layout 'Kite Hill and the way there': Field_GatePosts_EastStubble replaced by Field_Gate_EastStubble (FarmGate: Posts Precise, 10-wide opening z -5..5 at (97, 0), leaf GateOpen standing open inside, +1 part); layout plan (192 section 2 and Script Modifications): the stubble's west hedge runs rebuilt SOLID from FieldHedge to meet the posts (z +-6, 0 parts), FieldFence_EastStubble_N rebuilt to x 98.5..242 and _E to z -50..50 (0 parts); report 187e adds the fair-edge fences 1.5 studs east (FAIR_EDGE_SHIFT, 0 parts)",
	rows = stubbleRows,
})
assert(PLOT_GATE == "open", "only the open plots are drafted (Aiden, 2026-10-20)")
local plotRows: { any } = {}
for _, p in PLOTS do
	local base = "MorePatches/" .. p.id .. "/"
	local gateZ = p.sgn * 48.5
	-- the moves first (the fence rows below stand against the moved stubs): Bounds, Connection, the gate's posts and leaf (swung inside), the two front stubs, the bale
	table.insert(plotRows, POS(base .. "Bounds", V3(-88, 30, p.sgn * 73), V3(-88 + PLOT_DX, 30, p.sgn * 73)))
	table.insert(plotRows, POS(base .. "Connection", V3(-88, 1.1, p.sgn * 45), V3(-88 + PLOT_DX, 1.1, p.sgn * 45)))
	table.insert(plotRows, POS(base .. "Edge/FarmGate/Posts", V3(-88, 2.75, gateZ), V3(-88 + PLOT_DX, 2.75, gateZ)))
	table.insert(plotRows, PROP(base .. "Edge/FarmGate/Posts", "CollisionFidelity", BOX, PRECISE))
	table.insert(plotRows, PROP(base .. "Edge/FarmGate/Gate", "CFrame", CFrame.new(-88, 2.25, gateZ), CFrame.new(-99.5, 2.25, p.sgn * 53.5) * CFrame.Angles(0, math.rad(90), 0)))
	table.insert(plotRows, POS(base .. "Edge/FenceRun_FrontLeft", V3(-100.5, 1.5, gateZ), V3(-100.5 + PLOT_DX, 1.5, gateZ)))
	table.insert(plotRows, POS(base .. "Edge/FenceRun_FrontRight", V3(-75.5, 1.5, gateZ), V3(-75.5 + PLOT_DX, 1.5, gateZ)))
	table.insert(plotRows, POS(base .. "Edge/Bale/Bale", V3(-100, 1.5, p.sgn * 53.5), V3(-100 + PLOT_DX, 1.5, p.sgn * 53.5)))
	table.insert(plotRows, PROP(base .. "Edge/Bale/Bale", "CanCollide", false, true))
	table.insert(plotRows, NEW(base .. "Edge/FenceRun_Left", districtFenceNew("FenceRun_Left", "z", -113, p.lo, p.hi)))
	table.insert(plotRows, NEW(base .. "Edge/FenceRun_Right", districtFenceNew("FenceRun_Right", "z", -75, p.lo, p.hi)))
	table.insert(plotRows, NEW(base .. "Edge/FenceRun_Back", districtFenceNew("FenceRun_Back", "x", p.back, -113, -75)))
	table.insert(plotRows, NEW(base .. "Edge/HayWagon", buildHayWagon(p.wagonZ)))
end
piece({
	id = "A09", stage = "A", name = "Plots 7 and 8", delta = { ["MorePatches"] = 10 }, needs = { "HayTrailer" },
	src = "Plots 7 and 8 (W6, W7) as the layout plan (192 sections 3 and 4) has them, PLOT_GATE open: every child moves 6 studs west (Bounds x -113..-75, Connection, the gate's Posts (Precise) and Gate, FenceRun_FrontLeft/_FrontRight, Bale); the Gate leaf lies inside along x -99.5; FenceRun_Left (x -113), FenceRun_Right (x -75) and FenceRun_Back (z -98 / 98) close all four sides with the moved front stubs; a HayWagon at (-94, 0, -76 / 76); the walk-through Bale becomes solid; Status stays Reserved. The farm lane between Plot 7 and Patch 1 is 12 wide (x -75..-63), 10 at its mouth beside TrailFence_North's corner box",
	rows = plotRows,
})
piece({
	id = "A10", stage = "A", name = "Orchard (Market Lane opens)", delta = { ["MarketLane"] = 10 }, needs = { "AppleTree", "Picnic" },
	src = "The Orchard (W6, W7): Status Open; Edge becomes Border; both plot fences rebuilt with an 8-wide gap at x -154..-146; Bales_NorthPlot/_SouthPlot to (-186, 1.5, -15 / 43), solid; Orchard folder: Trunks/Canopies/Apples for each plot (6 unions, apple rows every 10 studs from x -182 to -132 at z -8, -22, 36, 50) and Picnic_North/_South at (-150, 0, -15 / 43)",
	rows = {
		SWAP("MarketLane/Border/FenceRun_NorthPlot", districtFence("x", 2, -190, -124, { { -154, -146 } })),
		SWAP("MarketLane/Border/FenceRun_SouthPlot", districtFence("x", 28, -190, -124, { { -154, -146 } })),
		POS("MarketLane/Border/Bales_NorthPlot", V3(-170, 1.5, -6), V3(-186, 1.5, -15)),
		POS("MarketLane/Border/Bales_SouthPlot", V3(-170, 1.5, 34), V3(-186, 1.5, 43)),
		PROP("MarketLane/Border/Bales_NorthPlot", "CanCollide", false, true),
		PROP("MarketLane/Border/Bales_SouthPlot", "CanCollide", false, true),
		ATTR("MarketLane", "Status", "Reserved", "Open"),
		{ kind = "rename", path = "MarketLane/Edge", to = "Border" },
		NEW("MarketLane/Orchard", buildOrchard),
	},
})
local baleRows: { any } = {}
for n = 1, 6 do
	table.insert(baleRows, PROP(string.format("Patches/Patch%d/Decor/HayBaleStack", n), "CanCollide", false, true))
	table.insert(baleRows, PROP(string.format("Patches/Patch%d/FreeDecor/HayBale", n), "CanCollide", false, true))
end
-- layout plan (192 section 2, "Every bale inside the edge collides" and the decor ghosts): the four near bale rows in the two stubbles, the four pumpkin piles at the district gates and the green's four
-- pumpkin clusters become solid props (all Box already), so routes stop cutting through them
for n = 1, 4 do
	table.insert(baleRows, PROP(string.format("Countryside/Near/Rows/Bales_%02d", n), "CanCollide", false, true))
	table.insert(baleRows, PROP(string.format("Countryside/Near/PumpkinPile_%02d", n), "CanCollide", false, true))
end
for _, c in { "NW", "West", "South", "SE" } do
	table.insert(baleRows, PROP("Hub/Decor/Green_PumpkinCluster_" .. c, "CanCollide", false, true))
end
-- report 187e issue 1: PumpkinPile_02 and _04 (4 x 2 x 4, solid above) stand 1.75 from the stubble's north and south fences, a dead slit 3.5 long closed by the hedge end; each moves into its corner, 0.5 east and
-- 1.75 toward the fence, so it touches the fence (z -50.25 / 50.25) and the hedge end (x 98.5) and no slit is left. Offline: every route, keep-clear and reach number is unchanged
table.insert(baleRows, POS("Countryside/Near/PumpkinPile_02", V3(100, 1, -54), V3(100.5, 1, -52.25)))
table.insert(baleRows, POS("Countryside/Near/PumpkinPile_04", V3(100, 1, 54), V3(100.5, 1, 52.25)))
piece({
	id = "A11", stage = "A", name = "Solid hay bales and pumpkin props", delta = {},
	src = "W7 (D7, decision 11 extended): every hay bale in the fair collides: the six patch HayBaleStacks and the six FreeDecor HayBales (the Hub stacks, the Prize Field benches and piles, the two plot bales and the two Market Lane bale groups are solid already or handled in A09/A10); layout plan (192 section 2): also Near.Rows.Bales_01..04, Near.PumpkinPile_01..04 and Hub.Decor.Green_PumpkinCluster_NW/_West/_South/_SE (Bales_05 is parked in A25); report 187e issue 1: PumpkinPile_02 and _04 move into the corners of the stubble's fence and hedge end (0.5 east, 1.75 toward the fence) so no 1.75 dead slit is left beside them",
	rows = baleRows,
})
piece({
	id = "A13", stage = "A", name = "Furniture scarecrows get heads", delta = {},
	src = "W10 (D10): FurnitureSector_02, _03 and _04 (the sectors with scarecrows) rebuilt from d3-52's plan data with the Scarecrow's cream head and the hat seated on it (0 parts)",
	rows = {
		SWAP("Countryside/Middle/FurnitureSector_02", furnitureSector(2)),
		SWAP("Countryside/Middle/FurnitureSector_03", furnitureSector(3)),
		SWAP("Countryside/Middle/FurnitureSector_04", furnitureSector(4)),
	},
})
piece({
	id = "A14", stage = "A", name = "Patch hedge strips: PatchHedge bushes 8.5 tall, 6 wide, with caps", delta = { ["Patches"] = 4 }, needs = { "PatchHedge" },
	src = "W11 (D11, #54): Patches.HedgeStrip_12/_23/_45/_56 rebuilt 8.5 tall (JumpHeight 7.2 no longer clears them); each strip stays one union (#92: no heavier arrival). Layout plan (192 section 2): 6 wide, x +-19..+-25 (fence to fence), z +-48..+-98, so no 1.5-stud slit is left beside either fence. Report 193b / 194d: built from the experience-designer's PatchHedge (one part Hedge, 168 boxes, y -1.5..8.5) instead of d3-31's checker, yaw +90 at z < 0 and -90 at z > 0, Box collision, the old strip's flags; plus 4 invisible caps Cap_HedgeStrip_12/_23/_45/_56 (6 x 31.5 x 50, y 8.5..40, CanQuery false, Note) so nobody stands on the bushes' dips (the designer's P3; Patches +4)",
	rows = {
		SWAP("Patches/HedgeStrip_12", hedgeStrip(-22, -73)),
		SWAP("Patches/HedgeStrip_23", hedgeStrip(22, -73)),
		SWAP("Patches/HedgeStrip_45", hedgeStrip(-22, 73)),
		SWAP("Patches/HedgeStrip_56", hedgeStrip(22, 73)),
		NEW("Patches/Cap_HedgeStrip_12", patchCap("Cap_HedgeStrip_12", -22, -73)),
		NEW("Patches/Cap_HedgeStrip_23", patchCap("Cap_HedgeStrip_23", 22, -73)),
		NEW("Patches/Cap_HedgeStrip_45", patchCap("Cap_HedgeStrip_45", -22, 73)),
		NEW("Patches/Cap_HedgeStrip_56", patchCap("Cap_HedgeStrip_56", 22, 73)),
	},
})
-- (report 187e, found by the status run against the live v586) the stock SpawnPadMark decal already reads Transparency 1 there (the d4/d5 baselines say 0): a row that needs no change would read "applied" before the
-- piece starts and make A15 PARTIAL, which the apply's preflight refuses. The decal row is part of the piece only while the decal still reads 0 when this file is loaded (a decal that is already hidden is left as found)
local padMark = at(MAP, "Hub/SpawnLocation/SpawnPadMark")
local spawnMarkRows: { any } = {
	NEW("Hub/SpawnPumpkinMark", function(): Instance
		return solo("SpawnPumpkinMark", "SpawnPumpkinMark", CFrame.new(0, 2, 0), { collision = BOX, cc = false, cq = false, ct = false, shadow = false })
	end),
}
if padMark and (padMark :: any).Transparency < 0.5 then
	table.insert(spawnMarkRows, PROP("Hub/SpawnLocation/SpawnPadMark", "Transparency", 0, 1))
end
piece({
	id = "A15", stage = "A", name = "Spawn pumpkin mark", delta = { ["Hub"] = 1 }, needs = { "SpawnPumpkinMark" },
	src = "W11 (D11): Hub.SpawnPumpkinMark, a flat voxel pumpkin (0.5 grid, 4 x 0.2 x 4, #f0841c / #db7100), inert, on the pad's top (y 2.0); the illegible SpawnPadMark decal gets Transparency 1 (a row only while it still reads 0: the live v586 has it hidden already)",
	rows = spawnMarkRows,
})
local signRows: { any } = { SWAP("Hub/Signpost/Post", buildSignPost) }
for i, s in SIGN_OLD do
	local path = "Hub/Signpost/" .. s[1]
	table.insert(signRows, PROP(path, "Size", V3(3.6, 1.4, 0.4), V3(6, 2, 0.4)))
	table.insert(signRows, POS(path, s[2], signCentre(s[2], i)))
end
-- CORE GAMES FIRST (report 227b, GM ruling 6): the Tractor Pull board points at S1's lanes, which the core games' release does not build, so A16 builds Board_Regatta and Board_Kite (Hub +2) and hands the
-- Board_Pull row (same index 6 on the post, same height and bearing) to d5-23 through EXPORT.pullBoardRow: it belongs to B04, which installs the unit staged in ServerStorage.Drop5Stage.New when the pull lanes
-- ship (or builds it). false builds the three boards here again.
local PULL_BOARD_WITH_B04 = true
local pullBoardRow: any = nil
for j, s in SIGN_NEW do
	local row = NEW("Hub/Signpost/" .. s[1], buildSignBoard(s[1], s[2], s[3], 4 + j))
	if PULL_BOARD_WITH_B04 and s[1] == "Board_Pull" then
		pullBoardRow = row
	else
		table.insert(signRows, row)
	end
end
EXPORT.pullBoardRow = pullBoardRow
piece({
	id = "A16", stage = "A", name = "Signpost", delta = { ["Hub"] = if pullBoardRow then 2 else 3 }, needs = { "Signpost" },
	src = "W12 (#48): the post rebuilt 12 tall, the four boards 6 x 2 x 0.4 (centres 3.5 from the post axis, re-seated on a 1.4 pitch), new boards Board_Regatta, Board_Pull, Board_Kite cloned from Board_Stage and aimed at the GlasshousePath, the access track and the stubble gate (Board_Pull belongs to B04 while PULL_BOARD_WITH_B04 is true: the core games' release builds two new boards)",
	rows = signRows,
})
piece({
	id = "A17", stage = "A", name = "Board text sizes", delta = {},
	src = "W12 (#48, #62 folded): Records Board Row1..Row3 TextSize 40 -> 52; both race boards' Sub 28 -> 32; Board_Stage's word 48 -> 64 (box rows 75..107 of the race boards are NOT set: see the report's questions)",
	rows = {
		PROP("Hub/RecordsBoard/BoardFace/BoardGui/Row1", "TextSize", 40, 52),
		PROP("Hub/RecordsBoard/BoardFace/BoardGui/Row2", "TextSize", 40, 52),
		PROP("Hub/RecordsBoard/BoardFace/BoardGui/Row3", "TextSize", 40, 52),
		PROP("FestivalField/WeekRaceBoard/RaceFace/RaceGui/Sub", "TextSize", 28, 32),
		PROP("FestivalField/PrizeRaceBoard/RaceFace/RaceGui/Sub", "TextSize", 28, 32),
		PROP("Hub/Signpost/Board_Stage/FrontGui/WordLabel", "TextSize", 48, 64),
		PROP("Hub/Signpost/Board_Stage/BackGui/WordLabel", "TextSize", 48, 64),
	},
})
piece({
	id = "A18", stage = "A", name = "Cart clearances", delta = {},
	src = "W13 (#52): Hub.Decor.CornStalks_02 to z 8 (was 10); Countryside.Near.Rows.PumpkinRow_02 to z 27 (was 23): the cart sweep (Test 4 e) meets only floors and Terrain",
	rows = {
		POS("Hub/Decor/CornStalks_02", V3(-49, 4, 10), V3(-49, 4, 8)),
		POS("Countryside/Near/Rows/PumpkinRow_02", V3(-52, 0.75, 23), V3(-52, 0.75, 27)),
	},
})
piece({
	id = "A19", stage = "A", name = "Access gaps", delta = {},
	src = "W15: unions rebuilt with a gap, 0 parts: FieldFence_TractorField_S (x 68..78, so it ends at 68), FieldFence_EastStubble_S (x 150..160, the Kite track's crossing; layout plan: x 98.5..242, to the hedge's face and the east fence), FieldFence_SouthCorn_N (x 36..44, spot 13; layout plan: and x -58..-50, a new gap for the corn's north-west corner, which leaves a 2-stud stub of two posts at x -60..-58) and Fence_YardWest (z -173.5..-165.5, the paddock's yard side; layout plan: and cut to z -202..-133.5, 10 studs short of the north run)",
	rows = {
		SWAP("Countryside/Near/FieldFences/FieldFence_TractorField_S", runRebuild({ axis = "x", fixed = -110, lo = 6, hi = 70, n = 8, pitch = 8 }, "fence", { { 68, 78 } })),
		SWAP("Countryside/Near/FieldFences/FieldFence_EastStubble_S", runRebuild({ axis = "x", fixed = 50, lo = 102, hi = 238, n = 17, pitch = 8 }, "fence", { { 150, 160 } }, { 98.5, 242 })),
		SWAP("Countryside/Near/FieldFences/FieldFence_SouthCorn_N", runRebuild({ axis = "x", fixed = 118, lo = -60, hi = 60, n = 15, pitch = 8 }, "fence", { { -58, -50 }, { 36, 44 } })),
		SWAP("Countryside/Near/Farmstead/Fence_YardWest", runRebuild({ axis = "z", fixed = -112, lo = -212, hi = -135, n = 10, pitch = 8 }, "fence", { { -214, -202 }, { -173.5, -165.5 } })),
	},
})
piece({
	id = "A20", stage = "A", name = "Terrain tracks", delta = {},
	src = "World Layout 'Ground': d5-12-terrain.luau KiteTrack (Ground, 8 wide, (100, 0) > (155, 50) > (160, 54) > (182, 54) > (274, 150): out of the stubble's south gap along the lane between the stubble's south fence and the garden's front fence, painted 6 wide there (one voxel row, read as the lane's 8), then to the hill's foot; report 197: the drafted straight (155, 50) > (274, 150) met the garden's two north-east fences) and PullTrack (Ground, 8 wide, (73, -48) > (73, -122)); layout plan (192 World Layout, Ground): FarmLane (Ground, 8 wide, (-69, -48) > (-69, -142), axis-aligned since report 194c, joining the farm track) and FieldEdgeTidy (LeafyGrass over the Mud pumpkin field's strip x 72..188, z -216..-200 inside the north run, from the run's own band since report 194c) and RoadGaps (report 197b, GM decision 41: Ground, 12 wide, repainting the two in-bounds stretches of d3-12's road that never took their paint: (-200, 15) > (-240, 22) west of the arch and (-344, 38) > (-362, 41) at the lane's end, as short legs whose lookAt vectors paint); the cell-sample hash proves each clear",
	rows = { { kind = "terrain", name = "KiteTrack" }, { kind = "terrain", name = "PullTrack" }, { kind = "terrain", name = "FarmLane" }, { kind = "terrain", name = "FieldEdgeTidy" }, { kind = "terrain", name = "RoadGaps" } },
})

-- the status output reads the terrain along the four walls (scanWall)
EXPORT.scanWall = scanWall

local nA = 0
for _, p in L.PIECES do
	if p.stage == "A" then
		nA += 1
	end
end
return string.format("stage A: %d pieces registered (A01-A20; A12 dropped by the layout plan). Next: world/d5-24-pieces-layout.luau (A21-A29), world/d5-23-pieces-b.luau (stage B) or world/d5-90-install.luau", nA)
