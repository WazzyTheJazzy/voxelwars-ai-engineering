assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d3-56-proof-c-poles.luau (world-builder, giant-pumpkin v2 drop 3, micro-pass C, 2026-10-14; Edit, swapped state)
-- Read-only, except that Hub.Decor.BuntingPoleColliders.CanCollide is switched off for 2.5 s to get the unobstructed routes and put back (the chunk checks it).
--  1 F Test 4 d: the 43 Trail routes (PathfindingService, the Trail agent: radius 2, height 5, AgentCanJump false) all Success; every gate-front route within 110% of A6's length
--  2 buglist #46 / decision 26: for each of the eight bunting poles, the nearest approach of the real routes (colliders ON) and of the unobstructed routes (colliders OFF) to its
--    2 x 2 collider footprint, the routes that run through the footprint with and without the colliders, and a synthetic crossing path along the rope line through the pole
--  3 decision 26: sightlines from (x, 6, z) at z -30.5, -20, -10, 0 (x -22 are the four requested eyes; x -40, -31, -13, -4 a wider fan) to a 3 x 3 grid on the Records Board's face
--    (its centre included): blocked by a pole (the colliders by raycast; the visible 1 x 1 poles and the 2 x 2 colliders by plan-view intersection), blocked by anything else, and
--    the count the old pole at (-22, -38.5) would have blocked
-- POLES is d3-33's list; change both together.
local PFS = game:GetService("PathfindingService")
local map = workspace.Map
local hub, patches = map.Hub, map.Patches
local out = {}
local function add(s: string)
	table.insert(out, s)
end
local function xz(v: Vector3): Vector2
	return Vector2.new(v.X, v.Z)
end
local function segPt(p: Vector2, s: Vector2, e: Vector2): number
	local se = e - s
	local t = math.clamp((p - s):Dot(se) / math.max(se:Dot(se), 1e-9), 0, 1)
	return (p - (s + se * t)).Magnitude
end
local function orient(p: Vector2, q: Vector2, r: Vector2): number
	return (q.X - p.X) * (r.Y - p.Y) - (q.Y - p.Y) * (r.X - p.X)
end
local function segSeg(a: Vector2, b: Vector2, c: Vector2, d: Vector2): number
	local o1, o2, o3, o4 = orient(a, b, c), orient(a, b, d), orient(c, d, a), orient(c, d, b)
	if o1 * o2 < 0 and o3 * o4 < 0 then
		return 0
	end
	return math.min(segPt(a, c, d), segPt(b, c, d), segPt(c, a, b), segPt(d, a, b))
end
local function footprint(x: number, z: number, h: number): { Vector2 } -- axis-aligned square of half-width h
	return { Vector2.new(x - h, z - h), Vector2.new(x + h, z - h), Vector2.new(x + h, z + h), Vector2.new(x - h, z + h) }
end
local function inSquare(p: Vector2, r: { Vector2 }): boolean
	return p.X >= r[1].X and p.X <= r[3].X and p.Y >= r[1].Y and p.Y <= r[3].Y
end
local function rectToSeg(r: { Vector2 }, a: Vector2, b: Vector2): number
	if inSquare(a, r) or inSquare(b, r) then
		return 0
	end
	local m = math.huge
	for i = 1, 4 do
		m = math.min(m, segSeg(a, b, r[i], r[i % 4 + 1]))
	end
	return m
end
local function nearest(r: { Vector2 }, routes: { any }): (number, string)
	local m, who = math.huge, "-"
	for _, rt in routes do
		for i = 1, #rt.pts - 1 do
			local d = rectToSeg(r, rt.pts[i], rt.pts[i + 1])
			if d < m then
				m, who = d, rt.label
			end
		end
	end
	return m, who
end
local function through(r: { Vector2 }, routes: { any }): number -- routes whose polyline enters the square
	local n = 0
	for _, rt in routes do
		for i = 1, #rt.pts - 1 do
			if rectToSeg(r, rt.pts[i], rt.pts[i + 1]) == 0 then
				n += 1
				break
			end
		end
	end
	return n
end

-- ------------------------------------------------------------ the routes
local AGENT = { AgentRadius = 2, AgentHeight = 5, AgentCanJump = false, WaypointSpacing = 4 }
local feetY = 1.1
local GF = { Vector3.new(-44, feetY, -45), Vector3.new(0, feetY, -45), Vector3.new(44, feetY, -45), Vector3.new(-44, feetY, 45), Vector3.new(0, feetY, 45), Vector3.new(44, feetY, 45) }
local targets = { { "stall", hub.SeedStall.CustomerMark.Position }, { "stage", Vector3.new(35, 1, 0) }, { "podium", hub.Podium.ViewMark.Position } }
local A6 = { { 46, 91, 85 }, { 57, 57, 47 }, { 91, 46, 27 }, { 46, 91, 103 }, { 57, 57, 71 }, { 91, 46, 65 } } -- architecture A6, gate front to stall / stage / podium
local function computeAll(): ({ any }, { string })
	local routes, fails = {}, {}
	local function route(label: string, from: Vector3, to: Vector3, a6: number?)
		local path = PFS:CreatePath(AGENT)
		local ok = pcall(function()
			path:ComputeAsync(from, to)
		end)
		if ok and path.Status == Enum.PathStatus.Success then
			local pts, len, prev = {}, 0, nil
			for _, w in path:GetWaypoints() do
				pts[#pts + 1] = xz(w.Position)
				if prev then
					len += (w.Position - prev).Magnitude
				end
				prev = w.Position
			end
			routes[#routes + 1] = { label = label, pts = pts, len = len, a6 = a6, straight = (xz(to) - xz(from)).Magnitude }
		else
			fails[#fails + 1] = label
		end
	end
	for n = 1, 6 do
		local arrival = patches["Patch" .. n].Gate.ArrivalPoint.Position
		for ti, t in targets do
			route(`Patch{n} arrival->{t[1]}`, Vector3.new(arrival.X, feetY, arrival.Z), t[2], nil)
			route(`Patch{n} gateFront->{t[1]}`, GF[n], t[2], A6[n][ti])
		end
		route(`spawn->Patch{n} gateFront`, Vector3.new(0, feetY, 0), GF[n], nil)
	end
	route("stall->stage", hub.SeedStall.CustomerMark.Position, Vector3.new(35, 1, 0), nil)
	return routes, fails
end

local col = hub.Decor.BuntingPoleColliders
local was = col.CanCollide
local routesOn, failsOn = computeAll()
col.CanCollide = false
task.wait(2.5)
local routesOff, failsOff = computeAll()
col.CanCollide = was
assert(col.CanCollide == was, "collider CanCollide not restored")

-- 1: Test 4 d
do
	local worst, worstWho, over = 0, "", {}
	for _, rt in routesOn do
		if rt.a6 then
			local ratio = rt.len / rt.a6
			if ratio > worst then
				worst, worstWho = ratio, rt.label
			end
			if ratio > 1.10 then
				table.insert(over, string.format("%s %.1f vs A6 %d (%.3f)", rt.label, rt.len, rt.a6, ratio))
			end
		end
	end
	local arrivalWorst, arrivalWho = 0, ""
	local sparse = {}
	for _, rt in routesOn do
		if not rt.a6 and string.find(rt.label, "arrival", 1, true) and rt.straight > 0 then
			local ratio = rt.len / rt.straight
			if ratio > arrivalWorst then
				arrivalWorst, arrivalWho = ratio, rt.label
			end
		end
		if string.find(rt.label, "spawn", 1, true) or rt.label == "stall->stage" then
			table.insert(sparse, string.format("%s %.1f (straight %.1f, %.3f)", rt.label, rt.len, rt.straight, rt.len / rt.straight))
		end
	end
	add(string.format("1 TEST 4 d: %d routes Success (%d failed %s); gate-front routes (18) worst ratio to A6 %.3f (%s), over 1.10: %d %s | arrival-start routes worst %.3f of the straight line (%s) | %s", #routesOn, #failsOn, table.concat(failsOn, ";"), worst, worstWho, #over, table.concat(over, "; "), arrivalWorst, arrivalWho, table.concat(sparse, " | ")))
	add(string.format("  unobstructed set (colliders off): %d Success, %d failed", #routesOff, #failsOff))
end

-- 2: the poles against the routes
local POLES = { -66, -54, 22, 66 }
do
	-- 2b: where on each rope line a 2 x 2 pole stands 4 studs or more from every unobstructed route (the colliders off), x -66..66 in 1-stud steps
	for _, z in { -38.5, 38.5 } do
		local ranges, from, best, bestAt = {}, nil, 0, 0
		for x = -66, 66 do
			local d = nearest(footprint(x, z, 1), routesOff)
			if d >= 4 then
				from = from or x
			elseif from then
				table.insert(ranges, string.format("%d..%d", from, x - 1))
				from = nil
			end
			if x > -44 and x < 44 and d > best then
				best, bestAt = d, x
			end
		end
		if from then
			table.insert(ranges, string.format("%d..66", from))
		end
		add(string.format("2b z %.1f: x ranges at 4+ studs from every unobstructed route: %s; best between x -44 and 44 is %.1f at x %d", z, table.concat(ranges, ", "), best, bestAt))
	end
end
do
	local rows = {}
	for _, z in { -38.5, 38.5 } do
		for _, x in POLES do
			local c = Vector2.new(x, z)
			local sq2 = footprint(x, z, 1)
			local dOn, whoOn = nearest(sq2, routesOn)
			local dOff, whoOff = nearest(sq2, routesOff)
			local dCenOn = math.huge
			for _, rt in routesOn do
				for i = 1, #rt.pts - 1 do
					dCenOn = math.min(dCenOn, segPt(c, rt.pts[i], rt.pts[i + 1]))
				end
			end
			-- a synthetic crossing along the rope line, straight through the pole: nearest approach of its waypoints and of its polyline to the centre
			local path = PFS:CreatePath(AGENT)
			local ok = pcall(function()
				path:ComputeAsync(Vector3.new(x - 10, feetY, z), Vector3.new(x + 10, feetY, z))
			end)
			local synth = "no path"
			if ok and path.Status == Enum.PathStatus.Success then
				local pts, wpBest = {}, math.huge
				for _, w in path:GetWaypoints() do
					pts[#pts + 1] = xz(w.Position)
					wpBest = math.min(wpBest, (xz(w.Position) - c).Magnitude)
				end
				local poly = math.huge
				for i = 1, #pts - 1 do
					poly = math.min(poly, segPt(c, pts[i], pts[i + 1]))
				end
				synth = string.format("waypoints %.2f, polyline %.2f from the centre (%d wp)", wpBest, poly, #pts)
			end
			table.insert(rows, string.format("pole (%d, %.1f): routes ON nearest to the 2x2 footprint %.2f (%s), to the centre %.2f; routes through the footprint ON %d, OFF %d (nearest OFF %.2f %s); synthetic crossing %s", x, z, dOn, whoOn, dCenOn, through(sq2, routesOn), through(sq2, routesOff), dOff, whoOff, synth))
		end
	end
	add("2 POLES vs the 43 routes (2 x 2 colliders; edge distances in studs):\n  " .. table.concat(rows, "\n  "))
end

-- 3: the Records Board's sightlines
do
	local board = hub.RecordsBoard
	local face = board.BoardFace
	local normal = face.CFrame.RightVector -- local X is the 1-stud thickness axis
	if normal.Z < 0 then
		normal = -normal
	end
	local lateral, up = face.CFrame.LookVector, face.CFrame.UpVector -- local Z (12 wide) and Y (8 tall)
	local centre = face.Position + normal * (face.Size.X / 2 + 0.05)
	local faceTargets = {}
	for _, v in { -3.5, 0, 3.5 } do
		for _, u in { -5.5, 0, 5.5 } do
			table.insert(faceTargets, centre + lateral * u + up * v)
		end
	end
	local rpPoles = RaycastParams.new()
	rpPoles.FilterType = Enum.RaycastFilterType.Include
	rpPoles.FilterDescendantsInstances = { col }
	local rpAll = RaycastParams.new()
	rpAll.FilterType = Enum.RaycastFilterType.Exclude
	rpAll.FilterDescendantsInstances = { workspace.Terrain }
	local agg = {
		req = { total = 0, ray = 0, geo = 0, other = 0, old = 0, close = math.huge, who = "" },
		fan = { total = 0, ray = 0, geo = 0, other = 0, old = 0, close = math.huge, who = "" },
	}
	local others = {}
	local function eye(x: number, z: number, kind: string): string
		local a = agg[kind]
		local e = Vector3.new(x, 6, z)
		local nRay, nGeo, nOther, nOld = 0, 0, 0, 0
		for _, tpt in faceTargets do
			a.total += 1
			if workspace:Raycast(e, tpt - e, rpPoles) then
				nRay += 1
			end
			local hit = workspace:Raycast(e, tpt - e, rpAll)
			if hit then
				nOther += 1
				table.insert(others, string.format("(%g, %g)->%s", x, z, (hit.Instance:GetFullName():gsub("^Workspace%.Map%.", ""))))
			end
			local p0, p1 = xz(e), xz(tpt)
			local geo = false
			for _, pz in { -38.5, 38.5 } do
				for _, px in POLES do
					local d1 = rectToSeg(footprint(px, pz, 0.5), p0, p1)
					if d1 < a.close then
						a.close, a.who = d1, string.format("visible pole (%d, %.1f) from (%g, %g)", px, pz, x, z)
					end
					if d1 == 0 or rectToSeg(footprint(px, pz, 1), p0, p1) == 0 then
						geo = true
					end
				end
			end
			if geo then
				nGeo += 1
			end
			if rectToSeg(footprint(-22, -38.5, 0.5), p0, p1) == 0 then
				nOld += 1
			end
		end
		a.ray += nRay
		a.geo += nGeo
		a.other += nOther
		a.old += nOld
		return string.format("(%g, %g): ray %d, plan %d, other %d, old pole %d", x, z, nRay, nGeo, nOther, nOld)
	end
	local req, fan = {}, {}
	for _, z in { -30.5, -20, -10, 0 } do
		table.insert(req, eye(-22, z, "req"))
	end
	for _, x in { -40, -31, -13, -4 } do
		for _, z in { -30.5, -20, -10, 0 } do
			table.insert(fan, eye(x, z, "fan"))
		end
	end
	for _, kind in { "req", "fan" } do
		local a = agg[kind]
		add(string.format("3 BOARD SIGHTLINES %s: %d sightlines; blocked by the pole colliders (raycast) %d, by any visible 1x1 pole or 2x2 collider (plan view) %d, by anything else %d; the old pole (-22, -38.5) would have blocked %d; closest a sightline passes a visible 1x1 pole %.2f studs (%s)", if kind == "req" then "(the four requested eyes at x -22)" else "(wider fan x -40, -31, -13, -4)", a.total, a.ray, a.geo, a.other, a.old, a.close, a.who))
	end
	add("  per eye: " .. table.concat(req, " | ") .. " || " .. table.concat(fan, " | "))
	if #others > 0 then
		add("  blocked by something other than a pole: " .. table.concat(others, " ", 1, math.min(#others, 12)))
	end
end
return table.concat(out, "\n") .. string.format("\ncollider CanCollide restored: %s", tostring(col.CanCollide == was))
