assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d5-79-keepsake-loop.luau (world-builder, giant-pumpkin v2 Drop 5.1, report 241 follow-up; Edit via execute_luau; READ ONLY)
-- The proof of report 239 section 5.6 (S6, the duckling keepsake): the four Ducks.KeepsakeLoop points, given in Gate.ArrivalPoint's frame (x to the right, z INTO the patch), checked in all six patches:
--   FRAME   a point is arrival.CFrame:PointToWorldSpace(Vector3.new(x, 0, z)): local +X is the part's right and local +Z is -LookVector. Every ArrivalPoint looks out of the patch toward its gate (patches 1-3 look
--           (0.21, 0, 0.98), patches 4-6 (0.21, 0, -0.98): the arrival frame's 12 degree turn), so +Z runs deeper into the patch, away from the gate. (The scripter reads the same: arrival.CFrame * Vector3.new(x, 0, z).)
--   FLOOR   a ray from 3 studs above the arrival's floor, 10 down, against what collides, hits within FLOOR_TOL (0.5) of the floor under the ArrivalPoint itself
--   CLEAR   the point is MIN_CLEAR (1.5) studs or more, on the plane, from every collidable part of the Map that reaches into the duckling's band (floor + 0.1 .. floor + 2): soils, fences, gate posts, lantern posts, hay
--           (the Aisle and the walks are floors, not obstacles); a part is measured by its own oriented footprint (a Box union by its bounding box). The patch's FreeDecor is not counted: the owner's patch has none in play
--   INSIDE  the point lies inside the patch's fence (between the two long fences and between the back fence and the front fences), so not on the walk
--   EDGES   the four straight legs of the loop, sampled every 0.25 stud, keep the same clearance and floor (the duckling walks them)
-- The body is a function, left as _G.D5Keepsake(mode, loop). MODE "check" judges LOOP; MODE "scan" searches the rectangles x x0..x1, z z0..z1 for the largest area that passes in all six patches with z0 >= Z_MIN (3: the player stands at z 0), symmetric ones on
-- the 0.25 grid and all others on the 0.5 grid, and prints the best few. Needs nothing else; changes nothing.
local MODE = "check" -- "check" | "scan"
-- THE FINAL OFFSETS (report 241 follow-up): 2 wide x 4 deep, behind the arrival point (least clearance 1.57 on the points and the legs, floor ok and inside in all six patches). The delta's proposal
-- { -3, 3 }, { 3, 3 }, { 3, 7 }, { -3, 7 } FAILS 30 checks: the aisle is 8 wide between the soils and the arrival frame is turned 12 degrees to it, so its right-hand points stand 0.44 and 0.00 studs from
-- Slot4's soil (it is mirrored in patches 4-6). Wider options that pass: the taper { -1.75, 3 }, { 1.75, 3 }, { 0.8, 8 }, { -0.8, 8 } (perimeter 15.3) and the strip { -0.75, 3 }, { 0.75, 3 }, { 0.75, 10 }, { -0.75, 10 } (17).
local LOOP: { { number } } = { { -1, 3 }, { 1, 3 }, { 1, 7 }, { -1, 7 } }
local MIN_CLEAR, FLOOR_TOL, Z_MIN, STEP = 1.5, 0.5, 3, 0.25

local MAP = workspace:WaitForChild("Map")
local V3 = Vector3.new

type Obstacle = { cf: CFrame, hx: number, hz: number, name: string }
type PatchFacts = { index: number, arrival: BasePart, frame: CFrame, floorY: number, obstacles: { Obstacle }, xMin: number, xMax: number, zMin: number, zMax: number }

local people = MAP.Hub:FindFirstChild("People")
local floorParams = RaycastParams.new()
floorParams.FilterType = Enum.RaycastFilterType.Exclude
floorParams.FilterDescendantsInstances = if people then { people } else {}
floorParams.RespectCanCollide = true

local function extents(p: BasePart): (number, number, number, number, number, number)
	local cf, s = p.CFrame, p.Size
	local r, u, l = cf.RightVector, cf.UpVector, cf.LookVector
	local hx = (math.abs(r.X) * s.X + math.abs(u.X) * s.Y + math.abs(l.X) * s.Z) / 2
	local hy = (math.abs(r.Y) * s.X + math.abs(u.Y) * s.Y + math.abs(l.Y) * s.Z) / 2
	local hz = (math.abs(r.Z) * s.X + math.abs(u.Z) * s.Y + math.abs(l.Z) * s.Z) / 2
	return cf.X - hx, cf.X + hx, cf.Y - hy, cf.Y + hy, cf.Z - hz, cf.Z + hz
end

local function floorAt(x: number, y: number, z: number): number?
	local r = workspace:Raycast(V3(x, y, z), V3(0, -10, 0), floorParams)
	return if r then r.Position.Y else nil
end

local function facts(index: number): PatchFacts
	local patch = MAP.Patches["Patch" .. index]
	local arrival = patch.Gate.ArrivalPoint :: BasePart
	local floorY = floorAt(arrival.Position.X, arrival.Position.Y + 2, arrival.Position.Z)
	assert(floorY, "no floor under Patch" .. index .. "'s ArrivalPoint")
	local freeDecor = patch:FindFirstChild("FreeDecor")
	local obstacles: { Obstacle } = {}
	for _, d in MAP:GetDescendants() do
		if d:IsA("BasePart") and d.CanCollide and d ~= patch.Aisle and not (people and d:IsDescendantOf(people)) and not (freeDecor and d:IsDescendantOf(freeDecor)) then
			local x0, x1, y0, y1, z0, z1 = extents(d)
			local nearSq = math.max(x0 - arrival.Position.X, 0, arrival.Position.X - x1) ^ 2 + math.max(z0 - arrival.Position.Z, 0, arrival.Position.Z - z1) ^ 2
			-- reaches into the duckling's band: not under the floor, not above 2 studs over it (an invisible cap over a hedge is not in its way). The soils stand flush with the aisle (top at the floor) and DO count
			local isSoil = d.Name == "Soil"
			if nearSq <= 30 * 30 and (y1 > floorY + 0.1 or isSoil) and y0 < floorY + 2 then
				-- a floor (a walk, a yard) has its top at the floor level and is not a Soil
				local isFloor = y1 <= floorY + 0.05 and not isSoil
				if not isFloor then
					table.insert(obstacles, { cf = d.CFrame, hx = d.Size.X / 2, hz = d.Size.Z / 2, name = (string.gsub(d:GetFullName(), "^Workspace%.Map%.", "")) })
				end
			end
		end
	end
	-- the patch's inside: between the two long fences, and between the back fence and the front fences
	local ax0, ax1 = extents(patch.FenceRun_Left)
	local bx0, bx1 = extents(patch.FenceRun_Right)
	local aLow = ax0 + ax1 < bx0 + bx1
	local xMin = if aLow then ax1 else bx1
	local xMax = if aLow then bx0 else ax0
	local _, _, _, _, kz0, kz1 = extents(patch.FenceRun_Back)
	local _, _, _, _, fz0, fz1 = extents(patch.FenceRun_FrontLeft)
	local backIsLow = kz0 + kz1 < fz0 + fz1
	local zMin = if backIsLow then kz1 else fz1
	local zMax = if backIsLow then fz0 else kz0
	return { index = index, arrival = arrival, frame = arrival.CFrame, floorY = floorY, obstacles = obstacles, xMin = xMin, xMax = xMax, zMin = zMin, zMax = zMax }
end

-- the planar distance from (x, z) to the oriented footprint of an obstacle (0 inside)
local function dist(o: Obstacle, x: number, z: number): number
	local l = o.cf:PointToObjectSpace(V3(x, o.cf.Y, z))
	local dx, dz = math.max(math.abs(l.X) - o.hx, 0), math.max(math.abs(l.Z) - o.hz, 0)
	return math.sqrt(dx * dx + dz * dz)
end

local function clearAt(f: PatchFacts, x: number, z: number): (number, string)
	local best, who = math.huge, ""
	for _, o in f.obstacles do
		local d = dist(o, x, z)
		if d < best then
			best, who = d, o.name
		end
	end
	return best, who
end

local function world(f: PatchFacts, lx: number, lz: number): Vector3
	return f.frame:PointToWorldSpace(V3(lx, 0, lz))
end

local function floorOk(f: PatchFacts, p: Vector3): (boolean, number)
	local y = floorAt(p.X, f.floorY + 3, p.Z)
	return y ~= nil and math.abs((y :: number) - f.floorY) <= FLOOR_TOL, if y then y else -999
end

local function inside(f: PatchFacts, p: Vector3): boolean
	return p.X > f.xMin and p.X < f.xMax and p.Z > f.zMin and p.Z < f.zMax
end

local function run(MODE: string, LOOP: { { number } }): string
local out: { string } = {}
local all: { PatchFacts } = {}
for i = 1, 6 do
	table.insert(all, facts(i))
end

if MODE == "check" then
	local failing = 0
	for _, f in all do
		table.insert(out, string.format("Patch%d: ArrivalPoint (%.2f, %.2f, %.2f), floor %.2f, look (%.2f, %.2f), %d obstacles near, inside x %.1f..%.1f z %.1f..%.1f", f.index, f.arrival.Position.X, f.arrival.Position.Y, f.arrival.Position.Z, f.floorY, f.frame.LookVector.X, f.frame.LookVector.Z, #f.obstacles, f.xMin, f.xMax, f.zMin, f.zMax))
		for k, pt in LOOP do
			local p = world(f, pt[1], pt[2])
			local ok, y = floorOk(f, p)
			local c, who = clearAt(f, p.X, p.Z)
			local ins = inside(f, p)
			local pass = ok and c >= MIN_CLEAR and ins
			if not pass then
				failing += 1
			end
			table.insert(out, string.format("  point %d (%+.2f, %+.2f) -> world (%.2f, %.2f): floor %.2f %s, clear %.2f from %s, inside %s %s", k, pt[1], pt[2], p.X, p.Z, y, if ok then "ok" else "OFF", c, who, tostring(ins), if pass then "PASS" else "FAIL"))
		end
		for k = 1, #LOOP do
			local a, b = LOOP[k], LOOP[k % #LOOP + 1]
			local len = math.sqrt((b[1] - a[1]) ^ 2 + (b[2] - a[2]) ^ 2)
			local n = math.max(1, math.ceil(len / STEP))
			local worst, worstAt = math.huge, ""
			local floorBad = 0
			for s = 0, n do
				local lx, lz = a[1] + (b[1] - a[1]) * s / n, a[2] + (b[2] - a[2]) * s / n
				local p = world(f, lx, lz)
				local c = clearAt(f, p.X, p.Z)
				if c < worst then
					worst, worstAt = c, string.format("(%.2f, %.2f)", lx, lz)
				end
				if not floorOk(f, p) then
					floorBad += 1
				end
			end
			if worst < MIN_CLEAR or floorBad > 0 then
				failing += 1
			end
			table.insert(out, string.format("  leg %d>%d: %.1f studs, least clearance %.2f at local %s, %d floor samples off", k, k % #LOOP + 1, len, worst, worstAt, floorBad))
		end
	end
	table.insert(out, if failing == 0 then "KEEPSAKE LOOP: PASS (six patches)" else string.format("KEEPSAKE LOOP: %d FAIL(S)", failing))
else
	-- the clearance field in each patch's arrival frame on the 0.25 grid, x -6..6, z 0..12 (floor and inside folded in as a clearance of -1)
	local NX, NZ = 49, 49
	local field: { { { number } } } = {}
	for fi, f in all do
		field[fi] = {}
		for ix = 1, NX do
			local lx = -6 + (ix - 1) * STEP
			field[fi][ix] = {}
			for iz = 1, NZ do
				local lz = (iz - 1) * STEP
				local p = world(f, lx, lz)
				local c = clearAt(f, p.X, p.Z)
				local ok = floorOk(f, p)
				if not ok or not inside(f, p) then
					c = -1
				end
				field[fi][ix][iz] = c
			end
		end
	end
	local function xi(lx: number): number
		return math.floor((lx + 6) / STEP + 0.5) + 1
	end
	local function zi(lz: number): number
		return math.floor(lz / STEP + 0.5) + 1
	end
	-- a rectangle x0..x1, z0..z1: the least field value over its four sides in all six patches
	local function rectClear(x0: number, x1: number, z0: number, z1: number): number
		local worst = math.huge
		local ia, ib, ja, jb = xi(x0), xi(x1), zi(z0), zi(z1)
		for fi = 1, 6 do
			local fld = field[fi]
			for ix = ia, ib do
				worst = math.min(worst, fld[ix][ja], fld[ix][jb])
			end
			for iz = ja, jb do
				worst = math.min(worst, fld[ia][iz], fld[ib][iz])
			end
			if worst < MIN_CLEAR then
				return worst
			end
		end
		return worst
	end
	local best: { { number } } = {}
	local sym: { { number } } = {}
	-- symmetric rectangles x -w..w on the 0.25 grid, all z ranges
	for w = 0.5, 4, STEP do
		for z0 = Z_MIN, 8, STEP do
			for z1 = z0 + 2, 10, STEP do
				local c = rectClear(-w, w, z0, z1)
				if c >= MIN_CLEAR then
					table.insert(sym, { 2 * w * (z1 - z0), -w, w, z0, z1, c })
				end
			end
		end
	end
	-- the rest on the 0.5 grid
	for x0 = -4, 3.5, 0.5 do
		for x1 = x0 + 2, 4, 0.5 do
			for z0 = Z_MIN, 8, 0.5 do
				for z1 = z0 + 2, 10, 0.5 do
					local c = rectClear(x0, x1, z0, z1)
					if c >= MIN_CLEAR then
						table.insert(best, { (x1 - x0) * (z1 - z0), x0, x1, z0, z1, c })
					end
				end
			end
		end
	end
	local function byArea(a: { number }, b: { number }): boolean
		if a[1] ~= b[1] then
			return a[1] > b[1]
		end
		return math.abs(a[2] + a[3]) < math.abs(b[2] + b[3])
	end
	table.sort(best, byArea)
	table.sort(sym, byArea)
	table.insert(out, string.format("scan: clearance >= %.1f on all four sides, floor and inside, in all six patches, z0 >= %g. Symmetric (x -w..w, 0.25 grid): %d pass; the others (0.5 grid): %d pass", MIN_CLEAR, Z_MIN, #sym, #best))
	table.insert(out, "the largest symmetric rectangles:")
	for i = 1, math.min(10, #sym) do
		local b = sym[i]
		table.insert(out, string.format("  area %.2f: x %.2f..%.2f, z %.2f..%.2f (least clearance %.2f)", b[1], b[2], b[3], b[4], b[5], b[6]))
	end
	table.insert(out, "the largest of the others:")
	for i = 1, math.min(8, #best) do
		local b = best[i]
		table.insert(out, string.format("  area %.2f: x %.2f..%.2f, z %.2f..%.2f (least clearance %.2f)", b[1], b[2], b[3], b[4], b[5], b[6]))
	end
end
return table.concat(out, "\n")
end
-- Cache: running this file leaves _G.D5Keepsake(mode, loop), so a later run in the same Studio session is `return _G.D5Keepsake("check", { { -2, 3 }, ... })` or `return _G.D5Keepsake("scan", LOOP)`.
;(_G :: any).D5Keepsake = run
return run(MODE, LOOP)
