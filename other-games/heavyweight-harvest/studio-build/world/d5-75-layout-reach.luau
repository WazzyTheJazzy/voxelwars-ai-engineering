assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d5-75-layout-reach.luau (world-builder, giant-pumpkin v2, the layout pass, report 187e: DRAFT, written in the repo, never run in Studio; Edit via execute_luau; READ ONLY on the world; writes ONLY the
-- attributes of ServerStorage.LayoutProof, a Folder it makes when missing; needs the layout pieces A21-A29 applied (Workspace.Map.Boundary))
-- The proofs of reports/v2/192 (Play-Test Walkthrough, Playtester manifest deltas, the layout gate) that the EDGE is shut. Five parts, each writing its attributes (all expected 0):
--   FACE    FaceGaps   a ray from 4 studs inside each run's inner face, every stud along the run's whole band, at y 0.5, 2.5, 4.5, 6.5 and 7.5, 12 studs toward the outside, with RespectCanCollide and the
--                      filter Include = { Workspace.Map.Boundary }: it must hit a boundary part (a hedge union, the cap or the LaneGate) within 6.5 studs. No hit, or a farther one, is a gap (a hedge that is
--                      recessed by more than 2.5 studs, a union missing a module, a corner square not built). A ray whose ORIGIN is inside a collidable boundary part is closed (a ray does not hit the part it
--                      starts in; the 12 corner squares owned by the neighbouring run: 144 such rays on the built edge; see startsInside, report 194).
--   CAP     CapGaps    the same from 4 inside at y 9, 13 ... 37, 39.5, every 2 studs: it must hit a Cap_<Run> (an invisible part: Edit-mode queries see CanQuery false parts, asserted first by a ray at Cap_North).
--   REACH   WaysOut    the jumper's reach, 191's method in Luau on a 1-stud grid: every collidable part's footprint is rasterised with the height of its top above the ground (terrain, read by ray in the hill's
--                      window); a cell holding a part taller than 6.5 above the ground is blocked (a jumper clears 6.5, report 191); parts whose bottom is 5.2 or more above the ground are overhead and ignored;
--                      a flood from the spawn (0, 0) through the 8 neighbours without cutting a blocked corner counts the reached cells OUTSIDE the inner-face polygon. 0 = a jumper cannot leave. (A perch is not a
--                      cell: KEEP-CLEAR covers it.)
--   KEEP    KeepClearHits and TerrainOff   no collidable part taller than 1 stud above its ground (and not overhead) within 10 studs of an inner face except the boundary (a jumper's feet stay above y 8 for
--                      1.8-6.9 studs of travel from a 3-stud perch: plan 1.4), and the ground within 10 studs of an inner face at y 0 +- 0.5 (2-stud lattice, rays at the terrain). KeepClearHits = both counts.
--   SLITS   Slits      no DEAD slit 1.5-6 studs wide and 3 or more long between two collidable parts, one of them 12 or more long (plan section 5), where dead = the slit is closed at one end by a third part and
--                      nothing stands in it. The list of accepted pairs, SLIT_ACCEPT, has one entry (the Prize beds' 6.0-wide lanes, Drop 3): an accepted slit is the architect's decision, written there with its reason.
--                      Report 187e (issue 1): the plan's own geometry left two 1.75-wide dead slits nobody had accepted: the garden's open gate leaf (Entrance.Gate, x 84.25..84.75) against the rebuilt
--                      Border.Hedge_West (east face x 82.5), 9.8 long; and Near.PumpkinPile_02 (made solid by A11) against FieldFence_EastStubble_N, 3.5 long (and its mirror PumpkinPile_04 against ..._S). The
--                      drafts close them with three small moves (A06: the leaf at x 82.75, resting on the hedge; A11: both piles into their corners), so Slits reads 0. To ACCEPT them instead, strike
--                      those moves and add two lines to SLIT_ACCEPT: the architect's call.
-- MODE "all" runs the five; "face", "cap", "reach", "keep", "slits" run one (a long chunk is one call too many for a slow Studio). Attributes written: FaceGaps, CapGaps, WaysOut, KeepClearHits,
-- TerrainOff, Slits, ReachCells, RanAt. d5-76-layout-routes.luau writes the rest; world/d5-90-install.luau's status line "LAYOUT GATE" reads them all.
-- Cache (report 194b): the body is a function; running this file leaves _G.D5Reach(mode), so a later proof run in the same Studio session is `return _G.D5Reach("all")` (the world is read as it stands each time).
local DEFAULT_MODE = "all" -- "all" | "face" | "cap" | "reach" | "keep" | "slits"

local function run(MODE: string): string
local SS = game:GetService("ServerStorage")
local MAP = workspace:WaitForChild("Map")
local TERRAIN = workspace.Terrain
local V3 = Vector3.new
local boundary = MAP:FindFirstChild("Boundary")
assert(boundary, "Workspace.Map.Boundary is missing: apply the layout pieces A21-A29 (world/d5-90-install.luau, ONLY = { ... }) first")

-- the inner-face polygon, clockwise (plan 1.1 with report 187e's HillNorth z 83 and HillEast x 445), and the 20 runs { name, axis, across lo, across hi, along lo, along hi, inner side }: both mirror d5-24
local POLY: { { number } } = {
	{ 218, -212 }, { 218, -62 }, { 334, -62 }, { 334, 83 }, { 445, 83 }, { 445, 226 }, { 270, 226 }, { 270, 164 }, { 182, 164 }, { 182, 150 }, { 63, 150 }, { 63, 203 }, { -161, 203 }, { -161, 64 },
	{ -362, 64 }, { -362, -6 }, { -198, -6 }, { -198, -38 }, { -170, -38 }, { -170, -212 },
}
local RUNS: { { any } } = {
	{ "North", "x", -216, -212, -174, 222, "S" }, { "PrizeEast", "z", 218, 222, -216, -62, "W" }, { "PloughNorth", "x", -66, -62, 218, 338, "S" }, { "PloughEast", "z", 334, 338, -66, 83, "W" },
	{ "HillNorth", "x", 79, 83, 334, 449, "S" }, { "HillEast", "z", 445, 449, 79, 230, "W" }, { "HillSouth", "x", 226, 230, 266, 449, "N" }, { "HillWest", "z", 266, 270, 164, 230, "E" },
	{ "ApproachSouth", "x", 164, 168, 178, 270, "N" }, { "GardenCorner", "z", 178, 182, 150, 168, "E" }, { "GardenBack", "x", 150, 154, 63, 182, "N" }, { "CornEast", "z", 63, 67, 150, 207, "W" },
	{ "South", "x", 203, 207, -165, 67, "N" }, { "StubbleWest", "z", -165, -161, 64, 207, "E" }, { "LaneSouth", "x", 64, 68, -366, -161, "N" }, { "LaneGate", "z", -366, -362, -10, 68, "E" },
	{ "LaneNorth", "x", -10, -6, -366, -198, "S" }, { "OrchardWest", "z", -202, -198, -42, -6, "E" }, { "OrchardNorth", "x", -42, -38, -202, -170, "S" }, { "PaddockWest", "z", -174, -170, -216, -38, "E" },
}
local RANGE, JUMP_CLEARS, HEAD = 10, 6.5, 5.2
-- accepted slits: { name of one part, name of the other, the reason }. The Prize beds are 24 x 24 fenced squares 6.0 studs apart (Drop 3, unchanged): the lanes between them lead nowhere and no route or
-- prompt sends anyone into them; 6.0 is the rule's own upper edge. Nothing else is accepted: an accepted slit is the architect's decision.
local SLIT_ACCEPT: { { string } } = { { "PrizeBeds.Bed", "PrizeBeds.Bed", "the 6.0-wide lanes between the Prize beds (Drop 3, unchanged): fenced squares, nobody is led there" } }

-- ---------------------------------------------------------------- the LayoutProof folder
local proof = SS:FindFirstChild("LayoutProof")
if not proof then
	proof = Instance.new("Folder")
	proof.Name = "LayoutProof"
	proof.Parent = SS
end
local function write(name: string, value: any)
	(proof :: Instance):SetAttribute(name, value)
end

-- ---------------------------------------------------------------- geometry helpers
local function segDist(px: number, pz: number, a: { number }, b: { number }): number
	local dx, dz = b[1] - a[1], b[2] - a[2]
	local l2 = dx * dx + dz * dz
	local t = if l2 > 0 then math.clamp(((px - a[1]) * dx + (pz - a[2]) * dz) / l2, 0, 1) else 0
	return math.sqrt((px - (a[1] + t * dx)) ^ 2 + (pz - (a[2] + t * dz)) ^ 2)
end
local function insidePoly(x: number, z: number): boolean
	local c = false
	local j = #POLY
	for i = 1, #POLY do
		local a, b = POLY[i], POLY[j]
		if (a[2] > z) ~= (b[2] > z) and x < (b[1] - a[1]) * (z - a[2]) / (b[2] - a[2]) + a[1] then
			c = not c
		end
		j = i
	end
	return c
end
local function distToPoly(x: number, z: number): number
	local best = math.huge
	for i = 1, #POLY do
		best = math.min(best, segDist(x, z, POLY[i], POLY[i % #POLY + 1]))
	end
	return best
end
local terrainParams = RaycastParams.new()
terrainParams.FilterType = Enum.RaycastFilterType.Include
terrainParams.FilterDescendantsInstances = { TERRAIN }
terrainParams.IgnoreWater = true
local function groundAt(x: number, z: number): number
	local r = workspace:Raycast(V3(x, 80, z), V3(0, -160, 0), terrainParams)
	return if r then r.Position.Y else 0
end
-- the part's world extents (an axis-aligned box round it) and its footprint corners (the bottom face, in plan). Snapped to 0.0001 stud (report 194d): a union turned 90 degrees about Y (the PatchHedge strips)
-- reads x -25.000000000000004 .. -18.999999999999996 from its CFrame, which the integer grid of reach() and the cell ranges of the rasteriser took for one more cell on each side (300 cells became 416 a strip,
-- 464 fewer reachable cells in all): the snap makes the box what the world has
local function snap(v: number): number
	return math.floor(v * 1e4 + 0.5) / 1e4
end
local function extents(p: BasePart): (number, number, number, number, number, number)
	local cf, s = p.CFrame, p.Size
	local r, u, l = cf.RightVector, cf.UpVector, cf.LookVector
	local hx = (math.abs(r.X) * s.X + math.abs(u.X) * s.Y + math.abs(l.X) * s.Z) / 2
	local hy = (math.abs(r.Y) * s.X + math.abs(u.Y) * s.Y + math.abs(l.Y) * s.Z) / 2
	local hz = (math.abs(r.Z) * s.X + math.abs(u.Z) * s.Y + math.abs(l.Z) * s.Z) / 2
	return snap(cf.X - hx), snap(cf.X + hx), snap(cf.Y - hy), snap(cf.Y + hy), snap(cf.Z - hz), snap(cf.Z + hz)
end
local function corners(p: BasePart): { { number } }
	local cf, s = p.CFrame, p.Size
	local out = {}
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			local w = cf:PointToWorldSpace(V3(sx * s.X / 2, 0, sz * s.Z / 2))
			table.insert(out, { w.X, w.Z })
		end
	end
	-- order the four as a ring: (-,-), (+,-), (+,+), (-,+)
	return { out[1], out[3], out[4], out[2] }
end
local function inBoundary(inst: Instance): boolean
	return inst:IsDescendantOf(boundary)
end
-- every collidable BasePart under the Map that is not the boundary, the Far ring's walls or the people
local function collidables(): { BasePart }
	local list: { BasePart } = {}
	local far = MAP:FindFirstChild("Countryside") and MAP.Countryside:FindFirstChild("Far")
	local people = MAP.Hub:FindFirstChild("People")
	for _, d in MAP:GetDescendants() do
		if d:IsA("BasePart") and d.CanCollide and not inBoundary(d) and not (far and d:IsDescendantOf(far)) and not (people and d:IsDescendantOf(people)) then
			table.insert(list, d)
		end
	end
	return list
end
local function short(inst: Instance): string
	return (string.gsub(inst:GetFullName(), "^Workspace%.Map%.", ""))
end
local out: { string } = {}

-- ---------------------------------------------------------------- FACE and CAP rays
local FACE_HEIGHTS = { 0.5, 2.5, 4.5, 6.5, 7.5 }
local CAP_HEIGHTS = { 9, 13, 17, 21, 25, 29, 33, 37, 39.5 }
local ray = RaycastParams.new()
ray.FilterType = Enum.RaycastFilterType.Include
ray.FilterDescendantsInstances = { boundary }
ray.RespectCanCollide = true
local function rayOf(run: { any }, along: number, y: number): (Vector3, Vector3)
	local axis, a0, a1, inner = run[2], run[3], run[4], run[7]
	if axis == "x" then
		return if inner == "S" then V3(along, y, a1 + 4) else V3(along, y, a0 - 4), if inner == "S" then V3(0, 0, -12) else V3(0, 0, 12)
	end
	return if inner == "E" then V3(a1 + 4, y, along) else V3(a0 - 4, y, along), if inner == "E" then V3(-12, 0, 0) else V3(12, 0, 0)
end
-- Report 194 (the Studio run): a ray that STARTS inside a part does not hit it, and at 12 of the 20 corners the corner square (the band of the run's own start or end) belongs to the NEIGHBOURING run's
-- union (North_2 covers x 218..222, z -216..-212; PrizeEast's union starts at z -212), so the 4 studs of that band (every stud, y 0.5, 2.5, 4.5 = 12 rays a corner, 144 in all) start inside the neighbour's
-- Box union and read "no hit": the first run of this proof said FaceGaps 144 on a closed edge (all 144 origins inside a boundary part, none in the open). An origin inside a collidable boundary part IS
-- hedge, so it counts as closed (`startsInside`), and the number of such rays is printed so that nothing is hidden: 144 is the figure of a sound edge, any other number is a hole or a changed corner.
local startParams = OverlapParams.new()
startParams.FilterType = Enum.RaycastFilterType.Include
startParams.FilterDescendantsInstances = { boundary }
startParams.RespectCanCollide = true
local function startsInside(o: Vector3): boolean
	return #workspace:GetPartBoundsInBox(CFrame.new(o), V3(0.05, 0.05, 0.05), startParams) > 0
end
local function faceAndCap(which: string)
	local capPart = boundary:FindFirstChild("Cap_North")
	assert(capPart and capPart:IsA("BasePart"), "no Cap_North")
	local selfTest = workspace:Raycast(V3(0, 20, -204), V3(0, 0, -12), ray)
	assert(selfTest and selfTest.Instance == capPart, "a ray from (0, 20, -204) toward -z must hit Cap_North (Edit-mode queries see CanQuery false parts): " .. tostring(selfTest and selfTest.Instance))
	local gaps, rays, inCorner = 0, 0, 0
	local worst: { string } = {}
	for _, run in RUNS do
		local step = if which == "face" then 1 else 2
		local heights = if which == "face" then FACE_HEIGHTS else CAP_HEIGHTS
		local lo, hi = run[5], run[6]
		for along = lo + 0.5, hi - 0.5, step do
			for _, y in heights do
				local o, d = rayOf(run, along, y)
				local r = workspace:Raycast(o, d, ray)
				rays += 1
				local ok
				if which == "face" then
					ok = r ~= nil and r.Distance <= 6.5
				else
					ok = r ~= nil and string.sub(r.Instance.Name, 1, 4) == "Cap_"
				end
				if not ok and startsInside(o) then
					ok = true
					inCorner += 1
				end
				if not ok then
					gaps += 1
					if #worst < 8 then
						table.insert(worst, string.format("%s %s at along %.1f y %.1f: %s", run[1], which, along, y, if r then string.format("hit %s at %.1f", r.Instance.Name, r.Distance) else "no hit"))
					end
				end
			end
		end
		task.wait()
	end
	write(if which == "face" then "FaceGaps" else "CapGaps", gaps)
	table.insert(out, string.format("%s: %d rays over the 20 runs, %d gaps (%d rays start inside a boundary part, the corner squares: counted closed)%s", string.upper(which), rays, gaps, inCorner, if gaps > 0 then " | " .. table.concat(worst, "; ") else ""))
end

-- ---------------------------------------------------------------- REACH (the jumper's flood on a 1-stud grid)
local GX0, GZ0, GW, GH = -380, -230, 840, 480
local function reach()
	local t0 = os.clock()
	local rel = table.create(GW * GH, 0) -- the tallest obstacle top above the ground in each cell (0 = none)
	local nParts, nSampled = 0, 0
	local only = RaycastParams.new()
	only.FilterType = Enum.RaycastFilterType.Include
	only.RespectCanCollide = true
	for _, p in collidables() do
		local x0, x1, y0, y1, z0, z1 = extents(p)
		local cx, cz = (x0 + x1) / 2, (z0 + z1) / 2
		local ground = if cx > 262 and cx < 452 and cz > 78 and cz < 236 then groundAt(cx, cz) else 0
		local height = y1 - ground
		if height > 1.25 and y0 - ground < HEAD then
			nParts += 1
			local boxLike = not p:IsA("UnionOperation") or p.CollisionFidelity == Enum.CollisionFidelity.Box
			-- a union that is not a Box (its collision has holes: the bunting poles' 134 x 79 box is air round eight poles) is sampled: a ray down through it for the top, one up for the underside
			if not boxLike then
				nSampled += 1
				only.FilterDescendantsInstances = { p }
			end
			for xi = math.max(0, math.floor(x0 - GX0)), math.min(GW - 1, math.ceil(x1 - GX0) - 1) do
				for zi = math.max(0, math.floor(z0 - GZ0)), math.min(GH - 1, math.ceil(z1 - GZ0) - 1) do
					local k = zi * GW + xi + 1
					local topY, botY = y1, y0
					local covered = true
					if not boxLike then
						local wx, wz = GX0 + xi + 0.5, GZ0 + zi + 0.5
						local down = workspace:Raycast(V3(wx, y1 + 1, wz), V3(0, -(y1 - y0 + 2), 0), only)
						covered = down ~= nil
						if down then
							topY = down.Position.Y
							local up = workspace:Raycast(V3(wx, y0 - 1, wz), V3(0, y1 - y0 + 2, 0), only)
							botY = if up then up.Position.Y else y0
						end
					end
					if covered and topY - ground > 1.25 and botY - ground < HEAD and topY - ground > rel[k] then
						rel[k] = topY - ground
					end
				end
			end
		end
	end
	-- the boundary itself: every hedge union and the gate, by their boxes (a Box union IS its box)
	for _, p in boundary:GetChildren() do
		if p:IsA("BasePart") and p.CanCollide and string.sub(p.Name, 1, 4) ~= "Cap_" then
			local x0, x1, y0, y1, z0, z1 = extents(p)
			if y1 > JUMP_CLEARS and y0 < HEAD then
				for xi = math.max(0, math.floor(x0 - GX0)), math.min(GW - 1, math.ceil(x1 - GX0) - 1) do
					for zi = math.max(0, math.floor(z0 - GZ0)), math.min(GH - 1, math.ceil(z1 - GZ0) - 1) do
						rel[zi * GW + xi + 1] = math.max(rel[zi * GW + xi + 1], y1)
					end
				end
			end
		end
	end
	task.wait()
	local seen = table.create(GW * GH, false)
	local queue = table.create(GW * GH, 0)
	local head, tail = 1, 0
	local sx, sz = math.floor(0 - GX0), math.floor(0 - GZ0)
	local function blocked(xi: number, zi: number): boolean
		return xi < 0 or zi < 0 or xi >= GW or zi >= GH or rel[zi * GW + xi + 1] > JUMP_CLEARS
	end
	local start = sz * GW + sx + 1
	seen[start] = true
	tail += 1
	queue[tail] = start
	local outside, escapes, inside = 0, {}, 0
	local steps = 0
	while head <= tail do
		local k = queue[head]
		head += 1
		local xi, zi = (k - 1) % GW, (k - 1) // GW
		local wx, wz = GX0 + xi + 0.5, GZ0 + zi + 0.5
		if insidePoly(wx, wz) then
			inside += 1
		else
			outside += 1
			if #escapes < 6 then
				table.insert(escapes, string.format("(%.0f, %.0f)", wx, wz))
			end
		end
		for dz = -1, 1 do
			for dx = -1, 1 do
				if dx ~= 0 or dz ~= 0 then
					local nx, nz = xi + dx, zi + dz
					if not blocked(nx, nz) and not (dx ~= 0 and dz ~= 0 and (blocked(xi + dx, zi) or blocked(xi, zi + dz))) then
						local nk = nz * GW + nx + 1
						if not seen[nk] then
							seen[nk] = true
							tail += 1
							queue[tail] = nk
						end
					end
				end
			end
		end
		steps += 1
		if steps % 30000 == 0 then
			task.wait()
		end
	end
	write("WaysOut", outside)
	write("ReachCells", inside)
	table.insert(out, string.format("REACH: %d obstacle parts rasterised on a %d x %d grid (%d of them non-Box unions, sampled by ray); the jumper's flood from the spawn reaches %d cells inside the edge and %d OUTSIDE it%s (%.1f s)", nParts, GW, GH, nSampled, inside, outside, if outside > 0 then ": first at " .. table.concat(escapes, ", ") else "", os.clock() - t0))
end

-- ---------------------------------------------------------------- KEEP-CLEAR and the terrain
local function keep()
	local hits, marginal = {}, {}
	local scanned = 0
	for _, p in collidables() do
		local x0, x1, y0, y1, z0, z1 = extents(p)
		local cx, cz = (x0 + x1) / 2, (z0 + z1) / 2
		local ground = math.max(groundAt(cx, cz), 0)
		local top, bottom = y1 - ground, y0 - ground
		if top > 0.8 and bottom < HEAD then
			-- the footprint's boundary every stud (and its corners), only the part of it inside the edge
			local ring = corners(p)
			local best = math.huge
			for i = 1, 4 do
				local a, b = ring[i], ring[i % 4 + 1]
				local len = math.sqrt((b[1] - a[1]) ^ 2 + (b[2] - a[2]) ^ 2)
				local n = math.max(1, math.ceil(len))
				for s = 0, n do
					local x, z = a[1] + (b[1] - a[1]) * s / n, a[2] + (b[2] - a[2]) * s / n
					if insidePoly(x, z) then
						best = math.min(best, distToPoly(x, z))
					end
				end
			end
			scanned += 1
			if best < RANGE - 0.01 then
				table.insert(if top > 1.0001 then hits else marginal, string.format("%s: top %.2f above its ground, %.1f from the inner face", short(p), top, best))
			end
		end
		if scanned % 40 == 0 then
			task.wait()
		end
	end
	-- the ground within 10 studs of an inner face, y 0 +- 0.5, on a 2-stud lattice
	local off, sampled, worst = 0, 0, 0
	local offAt = {}
	for x = -366, 450, 2 do
		for z = -216, 232, 2 do
			if insidePoly(x + 0.5, z + 0.5) and distToPoly(x + 0.5, z + 0.5) <= RANGE then
				sampled += 1
				local h = groundAt(x + 0.5, z + 0.5)
				if math.abs(h) > 0.5001 then
					off += 1
					worst = math.max(worst, math.abs(h))
					if #offAt < 6 then
						table.insert(offAt, string.format("(%d, %d) y %.2f", x, z, h))
					end
				end
			end
		end
		task.wait()
	end
	write("KeepClearHits", #hits + off)
	write("TerrainOff", off)
	table.insert(out, string.format("KEEP-CLEAR: %d collidable parts scanned, %d taller than 1 stud within %d of an inner face%s; %d between 0.8 and 1; terrain: %d lattice points within %d of a face, %d off y 0 +- 0.5 (worst %.2f)%s", scanned, #hits, RANGE, if #hits > 0 then ": " .. table.concat(hits, "; ") else "", #marginal, sampled, RANGE, off, worst, if off > 0 then ": " .. table.concat(offAt, ", ") else ""))
end

-- ---------------------------------------------------------------- SLITS
-- a probe box 1.6..5 studs above the ground (a walk floor, 1 high, never counts): does a collidable part taller than a step (not a cap) stand in it? `skip` parts are not counted
local function stands(op: OverlapParams, cx: number, cz: number, sx: number, sz: number, skip: { Instance }): boolean
	op.FilterDescendantsInstances = skip
	for _, hit in workspace:GetPartBoundsInBox(CFrame.new(cx, 3.3, cz), V3(math.max(sx, 0.2), 3.4, math.max(sz, 0.2)), op) do
		local _, _, _, y1 = extents(hit)
		if y1 > 1.25 and string.sub(hit.Name, 1, 4) ~= "Cap_" then
			return true
		end
	end
	return false
end
local function slits()
	local list: { any } = {}
	for _, p in collidables() do
		local x0, x1, y0, y1, z0, z1 = extents(p)
		local cx, cz = (x0 + x1) / 2, (z0 + z1) / 2
		local ground = if cx > 262 and cx < 452 and cz > 78 and cz < 236 then groundAt(cx, cz) else 0
		local boxLike = not p:IsA("UnionOperation") or p.CollisionFidelity == Enum.CollisionFidelity.Box
		if boxLike and y1 - ground > 1.25 and y0 - ground < HEAD and (insidePoly(cx, cz) or distToPoly(cx, cz) < 12) then
			table.insert(list, { part = p, x0 = x0, x1 = x1, z0 = z0, z1 = z1, long = math.max(x1 - x0, z1 - z0) })
		end
	end
	local cells: { [string]: { any } } = {}
	for i, e in list do
		e.i = i
		for cx = math.floor(e.x0 / 8), math.floor(e.x1 / 8) do
			for cz = math.floor(e.z0 / 8), math.floor(e.z1 / 8) do
				local key = cx .. "," .. cz
				cells[key] = cells[key] or {}
				table.insert(cells[key], e)
			end
		end
	end
	local op = OverlapParams.new()
	op.FilterType = Enum.RaycastFilterType.Exclude
	op.RespectCanCollide = true
	local found: { string } = {}
	local seen: { [string]: boolean } = {}
	local checked = 0
	for _, a in list do
		local near: { [any]: boolean } = {}
		for cx = math.floor((a.x0 - 6) / 8), math.floor((a.x1 + 6) / 8) do
			for cz = math.floor((a.z0 - 6) / 8), math.floor((a.z1 + 6) / 8) do
				for _, b in cells[cx .. "," .. cz] or {} do
					near[b] = true
				end
			end
		end
		for b in near do
			local sameGroup = a.part.Parent == b.part.Parent and a.part.Name == b.part.Name
			if b.i > a.i and (a.long >= 12 or b.long >= 12) and not sameGroup then
				-- the parts' boxes overlap along one axis and are apart along the other: a slit of that width and that length (a corner-to-corner gap is none)
				local ox = math.min(a.x1, b.x1) - math.max(a.x0, b.x0)
				local oz = math.min(a.z1, b.z1) - math.max(a.z0, b.z0)
				local alongX, width, depth = nil, 0, 0
				if ox > 0 and oz < 0 then
					alongX, width, depth = true, -oz, ox
				elseif oz > 0 and ox < 0 then
					alongX, width, depth = false, -ox, oz
				end
				if alongX ~= nil and width >= 1.5 and width <= 6 and depth >= 3 then
					checked += 1
					local gx0, gx1, gz0, gz1
					if alongX then
						gx0, gx1 = math.max(a.x0, b.x0), math.min(a.x1, b.x1)
						gz0, gz1 = if a.z1 <= b.z0 then a.z1 else b.z1, if a.z1 <= b.z0 then b.z0 else a.z0
					else
						gz0, gz1 = math.max(a.z0, b.z0), math.min(a.z1, b.z1)
						gx0, gx1 = if a.x1 <= b.x0 then a.x1 else b.x1, if a.x1 <= b.x0 then b.x0 else a.x0
					end
					local skip = { a.part, b.part }
					local mx, mz = (gx0 + gx1) / 2, (gz0 + gz1) / 2
					-- filled: something stands in the gap (a hedge strip between two fences) and it is no slit
					if not stands(op, mx, mz, gx1 - gx0 - 0.4, gz1 - gz0 - 0.4, skip) then
						-- dead: a third part closes one end of the slit
						local closed
						if alongX then
							closed = stands(op, gx0 - 0.5, mz, 0.6, (gz1 - gz0) * 0.5, skip) or stands(op, gx1 + 0.5, mz, 0.6, (gz1 - gz0) * 0.5, skip)
						else
							closed = stands(op, mx, gz0 - 0.5, (gx1 - gx0) * 0.5, 0.6, skip) or stands(op, mx, gz1 + 0.5, (gx1 - gx0) * 0.5, 0.6, skip)
						end
						local key = a.i .. "_" .. b.i
						if closed and not seen[key] then
							seen[key] = true
							local accepted = false
							local pa, pb = short(a.part), short(b.part)
							for _, acc in SLIT_ACCEPT do
								if (string.find(pa, acc[1], 1, true) and string.find(pb, acc[2], 1, true)) or (string.find(pa, acc[2], 1, true) and string.find(pb, acc[1], 1, true)) then
									accepted = true
								end
							end
							if not accepted then
								table.insert(found, string.format("%.2f wide x %.1f long at (%.0f, %.0f): %s | %s", width, depth, mx, mz, pa, pb))
							end
						end
					end
				end
			end
		end
		if a.i % 50 == 0 then
			task.wait()
		end
	end
	write("Slits", #found)
	table.insert(out, string.format("SLITS: %d parts, %d candidate pairs (1.5-6 wide, 3+ long, one 12+ long), %d dead slits not in SLIT_ACCEPT%s", #list, checked, #found, if #found > 0 then ": " .. table.concat(found, "; ") else ""))
end

-- ---------------------------------------------------------------- run
local t0 = os.clock()
if MODE == "all" or MODE == "face" then
	faceAndCap("face")
end
if MODE == "all" or MODE == "cap" then
	faceAndCap("cap")
end
if MODE == "all" or MODE == "reach" then
	reach()
end
if MODE == "all" or MODE == "keep" then
	keep()
end
if MODE == "all" or MODE == "slits" then
	slits()
end
write("RanAt", os.date("%Y-%m-%d %H:%M:%S"))
local lines = { `d5-75 layout reach, MODE {MODE}: {string.format("%.1f", os.clock() - t0)} s` }
for _, l in out do
	table.insert(lines, l)
end
local bad = 0
for _, k in { "FaceGaps", "CapGaps", "WaysOut", "KeepClearHits", "Slits" } do
	local v = (proof :: Instance):GetAttribute(k)
	table.insert(lines, `LayoutProof.{k} = {tostring(v)}`)
	if v ~= nil and v ~= 0 then
		bad += 1
	end
end
table.insert(lines, if bad == 0 then "D5-75: every attribute written so far is 0" else `D5-75: {bad} attribute(s) not 0`)
return table.concat(lines, "\n")
end
;(_G :: any).D5Reach = run
return run(DEFAULT_MODE)
