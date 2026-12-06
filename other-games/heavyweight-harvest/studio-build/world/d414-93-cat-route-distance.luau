assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d414-93-cat-route-distance.luau (world-builder, giant-pumpkin v2 Drop 4.1.4 "Marmalade's rounds", report 209b; Edit via execute_luau; READ-ONLY: it writes nothing to the place, only the session cache _G.D414Routes)
-- Playtest 213's route check (Test 4), repeated for the retaken CAT_TAKEOFF: the 19 main routes of reports/v2/192 planned the way world/d5-76-layout-routes.luau plans them (PathfindingService, AgentRadius 3.5, AgentHeight 5,
-- AgentCanJump false, WaypointSpacing 4; spawn pad > the VIA table's points > the arrival mark, shifted 2 and 4 studs toward the spawn when a mark sits in a navmesh pocket; R17 to the Kite Hill foot until stage B's KiteStand
-- stands; the tables below are d5-76's MAIN and VIA verbatim; d5-76 itself dresses the world and writes LayoutProof, so it is not run), then each planned centre line measured against the cat's polylines in plan view,
-- drawn from the placed CatMarks as 213 drew them: lantern (SEAT, LAND, A1-A7, TAKEOFF, SEAT), cornyard (SEAT, LAND, B1-B6, TAKEOFF, SEAT), wash (SEAT, LAND, C1, TAKEOFF, SEAT) and Pip's lane (his home, the lane's two ends,
-- the petting spot). The hop lines are the SEAT>LAND and TAKEOFF>SEAT segments.
--   MODE "plan"     plans the routes MAIN[FIRST..LAST] (batch it: each call yields on the planner) into _G.D414Routes; the file leaves _G.D414RoutesRun(mode, first, last) for the next call
--   MODE "measure"  reads _G.D414Routes and prints, per route, the nearest approach to the cat's lines with CAT_TAKEOFF as placed (the new mark) and at the old mark (-36.6, 7.6), and the nearest approach of the MOVED
--                   features alone (the three round legs that end at the takeoff and the hop up: the segments with CAT_TAKEOFF at an end)
local MODE = "plan"
local FIRST, LAST = 1, 19
local OLD_TAKEOFF = Vector3.new(-36.6, 1.0, 7.6)
local PFS = game:GetService("PathfindingService")
local CS = game:GetService("CollectionService")
local MAP = workspace:WaitForChild("Map")
local V3 = Vector3.new
local G: any = _G
-- d5-76's MAIN: { id, label, targets { { x, z } }, target seconds }
local MAIN: { { any } } = {
	{ "R01", "Seed stall", { { -35, 0 } }, 3 },
	{ "R02", "Weigh stage steps", { { 35, 0 } }, 3 },
	{ "R03", "Records Board", { { -22, -41.5 } }, 4 },
	{ "R04", "Patch gates 1-6", { { -44, -45 }, { 0, -45 }, { 44, -45 }, { -44, 45 }, { 0, 45 }, { 44, 43 } }, 4.5 },
	{ "R05", "Prize Field gate", { { 90, -55 } }, 7.5 },
	{ "R06", "Guess the Weight (GuessAnchor)", { { 110.5, -84 } }, 11 },
	{ "R07", "Prize bed 1 (TendAnchor)", { { 116, -142 } }, 14 },
	{ "R08", "Mill Pond dock", { { 93, 70 } }, 9 },
	{ "R09", "Tractor Pull (Lane2Start)", { { 70, -134 } }, 12 },
	{ "R10", "Ducklings nest bank", { { -5, -137 } }, 14 },
	{ "R11", "Farm yard south gap", { { -65, -142 } }, 12 },
	{ "R12", "Farmhouse door", { { -36, -159 } }, 14 },
	{ "R13", "Barn front", { { -80, -166 } }, 14 },
	{ "R14", "Paddock yard-side gap", { { -112, -169.5 } }, 15.5 },
	{ "R15", "Orchard (Picnic_North)", { { -150, -15 } }, 12 },
	{ "R16", "Plots 7 and 8 gate fronts", { { -94, -45 }, { -94, 45 } }, 7.5 },
	{ "R17", "Kite Hill (StartPromptAnchor)", { { 337, 146 } }, 27 },
	{ "R18", "The lane's end (gate front)", { { -360, 42 } }, 24 },
	{ "R19", "East stubble gate", { { 97, 0 } }, 7 },
}
local KITE_VIA: { { number } } = { { 155, 50 }, { 170, 54 }, { 182, 54 } }
local VIA: { [string]: { { number } } } = {
	R05 = { { 90, -45 } },
	R06 = { { 90, -55 }, { 90, -63 } },
	R07 = { { 90, -55 }, { 90, -63 } },
	R08 = { { 66, 43 }, { 90, 50 }, { 90, 59.5 } },
	R09 = { { 73, -48 }, { 73, -110 } },
	R10 = { { -69, -44 } },
	R11 = { { -69, -44 } },
	R12 = { { -69, -44 }, { -65, -142 }, { -62, -150 } },
	R13 = { { -69, -44 }, { -65, -142 }, { -66, -150 } },
	R14 = { { -69, -44 }, { -65, -142 }, { -100, -169.5 } },
	R15 = { { -40, -26 }, { -120, -15 } },
	["R16#2"] = { { -44, 41.5 } },
	R17 = { { 97, 0 } },
	R18 = { { -124, 15 }, { -200.5, 15 } },
}
for _, v in KITE_VIA do
	table.insert(VIA.R17, v)
end

-- the cat's polylines (plan view) over a table of mark positions
local LINES = {
	lantern = { "CAT_SEAT", "CAT_LAND", "CAT_A1", "CAT_A2", "CAT_A3", "CAT_A4", "CAT_A5", "CAT_A6", "CAT_A7", "CAT_TAKEOFF", "CAT_SEAT" },
	cornyard = { "CAT_SEAT", "CAT_LAND", "CAT_B1", "CAT_B2", "CAT_B3", "CAT_B4", "CAT_B5", "CAT_B6", "CAT_TAKEOFF", "CAT_SEAT" },
	wash = { "CAT_SEAT", "CAT_LAND", "CAT_C1", "CAT_TAKEOFF", "CAT_SEAT" },
	pip = { "PIP_HOME", "KEEPER_LANE_HOME", "KEEPER_LANE_END", "KEEPER_PET" },
}
local LINE_ORDER = { "lantern", "cornyard", "wash", "pip" }
local PIP_HOME = V3(-41.5, 1, 0) -- Hub.People.Keeper's feet (marks.json keeperHome)

local function marksFromWorld(): { [string]: Vector3 }
	local marks: { [string]: Vector3 } = { PIP_HOME = PIP_HOME }
	for _, tagged in CS:GetTagged("CatMark") do
		local id = tagged:GetAttribute("MarkId")
		if tagged:IsA("Attachment") and typeof(id) == "string" then
			marks[id] = (tagged :: Attachment).WorldCFrame.Position
		end
	end
	return marks
end
-- 2D geometry on (x, z)
local function pointSeg(px: number, pz: number, ax: number, az: number, bx: number, bz: number): number
	local dx, dz = bx - ax, bz - az
	local len2 = dx * dx + dz * dz
	local t = if len2 > 0 then math.clamp(((px - ax) * dx + (pz - az) * dz) / len2, 0, 1) else 0
	return math.sqrt((px - (ax + t * dx)) ^ 2 + (pz - (az + t * dz)) ^ 2)
end
local function orient(ax: number, az: number, bx: number, bz: number, cx: number, cz: number): number
	return (bx - ax) * (cz - az) - (bz - az) * (cx - ax)
end
local function segSeg(a: Vector3, b: Vector3, c: Vector3, d: Vector3): number
	local o1, o2 = orient(a.X, a.Z, b.X, b.Z, c.X, c.Z), orient(a.X, a.Z, b.X, b.Z, d.X, d.Z)
	local o3, o4 = orient(c.X, c.Z, d.X, d.Z, a.X, a.Z), orient(c.X, c.Z, d.X, d.Z, b.X, b.Z)
	if o1 * o2 < 0 and o3 * o4 < 0 then
		return 0
	end
	return math.min(pointSeg(a.X, a.Z, c.X, c.Z, d.X, d.Z), pointSeg(b.X, b.Z, c.X, c.Z, d.X, d.Z), pointSeg(c.X, c.Z, a.X, a.Z, b.X, b.Z), pointSeg(d.X, d.Z, a.X, a.Z, b.X, b.Z))
end

local function run(mode: string, first: number, last: number): string
if mode == "plan" then
	local people = MAP.Hub:FindFirstChild("People")
	local solids = RaycastParams.new()
	solids.FilterType = Enum.RaycastFilterType.Exclude
	solids.FilterDescendantsInstances = if people then { people } else {}
	solids.RespectCanCollide = true
	local function floorAt(x: number, z: number): Vector3
		local r = workspace:Raycast(V3(x, 40, z), V3(0, -80, 0), solids)
		return if r then r.Position else V3(x, 0, z)
	end
	local function plan(radius: number, from: Vector3, to: Vector3): (boolean, number, { PathWaypoint }, string)
		local path = PFS:CreatePath({ AgentRadius = radius, AgentHeight = 5, AgentCanJump = false, WaypointSpacing = 4 })
		local ok = pcall(function()
			path:ComputeAsync(from, to)
		end)
		if not ok or path.Status ~= Enum.PathStatus.Success then
			return false, 0, {}, if ok then tostring(path.Status) else "error"
		end
		local pts = path:GetWaypoints()
		local len = 0
		for i = 2, #pts do
			len += (pts[i].Position - pts[i - 1].Position).Magnitude
		end
		return true, len, pts, "Success"
	end
	local function planArrival(radius: number, from: Vector3, x: number, z: number): (boolean, number, { PathWaypoint }, string, number)
		local d = math.sqrt(x * x + z * z)
		local why = "NoPath"
		for _, shift in { 0, 2, 4 } do
			local k = if d > 0 then shift / d else 0
			local ok, len, pts, w = plan(radius, from, floorAt(x * (1 - k), z * (1 - k)) + V3(0, 0.1, 0))
			why = w
			if ok then
				return true, len + shift, pts, w, shift
			end
		end
		return false, 0, {}, why, 0
	end
	local function planNamed(radius: number, from: Vector3, vias: { { number } }, x: number, z: number): (boolean, number, { PathWaypoint }, string, number)
		local pts: { PathWaypoint } = {}
		local total = 0
		local cur = from
		for _, v in vias do
			local to = floorAt(v[1], v[2]) + V3(0, 0.1, 0)
			local ok, len, leg, why = plan(radius, cur, to)
			if not ok then
				return false, 0, {}, string.format("the via (%.1f, %.1f) %s", v[1], v[2], why), 0
			end
			total += len
			for _, w in leg do
				table.insert(pts, w)
			end
			cur = to
		end
		local ok, len, leg, why, shift = planArrival(radius, cur, x, z)
		if not ok then
			return false, 0, {}, why, 0
		end
		total += len
		for _, w in leg do
			table.insert(pts, w)
		end
		return true, total, pts, "Success", shift
	end
	G.D414Routes = G.D414Routes or {}
	local cache: { [string]: any } = G.D414Routes
	local spawnAt = floorAt(0, 0) + V3(0, 0.1, 0)
	local kiteTop = MAP:FindFirstChild("Countryside") and MAP.Countryside:FindFirstChild("Middle") and MAP.Countryside.Middle:FindFirstChild("KiteHill") and MAP.Countryside.Middle.KiteHill:FindFirstChild("KiteStand") ~= nil
	local lines: { string } = {}
	for index = first, last do
		local r = MAIN[index]
		local id, targets = r[1], r[3]
		if id == "R17" and not kiteTop then
			targets = { { 272, 143 } } -- the KiteSign foot, as d5-76 asks until stage B builds the top
		end
		for ti, t in targets do
			local tv: { { number } } = if #targets == 1 then VIA[id] or {} else VIA[id .. "#" .. ti] or {}
			local ok, len, pts, why, shift = planNamed(3.5, spawnAt, tv, t[1], t[2])
			local key = if #targets == 1 then id else id .. "#" .. ti
			local line: { { number } } = {}
			for _, w in pts do
				table.insert(line, { w.Position.X, w.Position.Z })
			end
			cache[key] = { ok = ok, length = len, points = line, shift = shift, why = why }
			table.insert(lines, string.format("%s (%.1f, %.1f): %s, %d waypoints, %.0f studs%s", key, t[1], t[2], if ok then "plans" else "NO PATH (" .. why .. ")", #line, len, if shift > 0 then string.format(", %d studs short of the mark", shift) else ""))
			task.wait()
		end
	end
	return table.concat(lines, "\n")
elseif mode == "measure" then
	local routes: { [string]: any } = assert(G.D414Routes, "no _G.D414Routes: run MODE plan first")
	local newMarks = marksFromWorld()
	local oldMarks = table.clone(newMarks)
	oldMarks.CAT_TAKEOFF = OLD_TAKEOFF
	-- a cat line as a list of positions; "moved" segments are those with CAT_TAKEOFF at an end
	local function segments(marks: { [string]: Vector3 }): { { any } }
		local list: { { any } } = {}
		for _, name in LINE_ORDER do
			local ids = LINES[name]
			for i = 1, #ids - 1 do
				local a, b = marks[ids[i]], marks[ids[i + 1]]
				table.insert(list, { name, a, b, ids[i] == "CAT_TAKEOFF" or ids[i + 1] == "CAT_TAKEOFF" })
			end
		end
		return list
	end
	local newSegs, oldSegs = segments(newMarks), segments(oldMarks)
	local function nearest(line: { { number } }, segs: { { any } }, movedOnly: boolean): (number, string)
		local best, who = math.huge, ""
		for _, s in segs do
			if (not movedOnly) or s[4] then
				for i = 1, #line - 1 do
					local d = segSeg(V3(line[i][1], 0, line[i][2]), V3(line[i + 1][1], 0, line[i + 1][2]), s[2], s[3])
					if d < best then
						best, who = d, s[1]
					end
				end
			end
		end
		return best, who
	end
	local keys: { string } = {}
	for key in routes do
		table.insert(keys, key)
	end
	table.sort(keys)
	local rows: { string } = {}
	local overall: { { any } } = {}
	local minMovedOld, minMovedNew = math.huge, math.huge
	local drops = 0
	local largestDrop = 0
	for _, key in keys do
		local route = routes[key]
		if route.ok then
			local dNew, wNew = nearest(route.points, newSegs, false)
			local dOld, wOld = nearest(route.points, oldSegs, false)
			local mNew = nearest(route.points, newSegs, true)
			local mOld = nearest(route.points, oldSegs, true)
			minMovedOld, minMovedNew = math.min(minMovedOld, mOld), math.min(minMovedNew, mNew)
			largestDrop = math.max(largestDrop, dOld - dNew)
			if dNew < dOld - 1e-6 then
				drops += 1
			end
			table.insert(overall, { key, dNew })
			table.insert(rows, string.format("%-6s nearest cat line: old %.2f (%s), new %.2f (%s) | the moved features alone: old %.2f, new %.2f", key, dOld, wOld, dNew, wNew, mOld, mNew))
		else
			table.insert(rows, string.format("%-6s NOT PLANNED (%s)", key, tostring(route.why)))
		end
	end
	table.sort(overall, function(a, b)
		return a[2] < b[2]
	end)
	local nearestList: { string } = {}
	for i = 1, math.min(5, #overall) do
		table.insert(nearestList, string.format("%s %.2f", overall[i][1], overall[i][2]))
	end
	table.insert(rows, string.format("%d route lines measured; nearest to any cat line (new marks): %s; the moved features alone: old minimum %.2f, new minimum %.2f over all routes; routes whose nearest approach dropped: %d (largest drop %.3f studs)", #overall, table.concat(nearestList, ", "), minMovedOld, minMovedNew, drops, largestDrop))
	return table.concat(rows, "\n")
end
error("MODE must be plan or measure")
end
;(_G :: any).D414RoutesRun = run -- later calls in the same Studio session: return _G.D414RoutesRun("plan", 5, 9), then ("measure", 1, 19)
return run(MODE, FIRST, LAST)
