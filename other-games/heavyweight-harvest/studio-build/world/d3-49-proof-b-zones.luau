assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d3-49-proof-b-zones.luau (world-builder, giant-pumpkin v2 drop 3, stage B; Edit, READ ONLY, needs _G.D3PlanScenery for the generated rings)
-- F Test 4 b, the six B5 keep-clear zones with the Game Master's decision 11 restatement of zone 3's decor clause (no NON-COLLIDING decor taller than 1 stud within 4 studs of
-- a route; colliding decor makes the Trail bend round it). Every offender is listed.
--  1 weigh-in cone: from WeighCameraMark (look +X, +-35 degrees) within 300 studs nothing visible stands taller than 8 studs except the stage unit and the growers' row; the
--    Middle and Far rings are checked from the plan's trees (a union's bounding box would be conservative), the Terrain by raycasts every 6 studs
--  2 arrival views: no district Bounds and no hero building inside each SpawnCameraMark's 844 x 390 frame within 150 studs
--  3 walks: every PathfindingService route (the Trail's agent) against NPCs, trolleys (4 studs), non-colliding decor (4 studs), landmarks (6 studs, d3-46 covers those)
--  5 districts: inside a Bounds only its own Edge, Bounds and Connection (every other part's oriented box against the Bounds box; the plan's hedges and trees for the rings)
--  6 road: no tree within 9 studs of the road's centre line
local PFS = game:GetService("PathfindingService")
local map = workspace.Map
local hub, patches = map.Hub, map.Patches
local out = {}
local function add(s: string)
	table.insert(out, s)
end
local function short(inst: Instance): string
	return (inst:GetFullName():gsub("^Workspace%.Map%.", ""))
end
local function xz(v: Vector3): Vector2
	return Vector2.new(v.X, v.Z)
end
local function corners2(p: BasePart): { Vector2 }
	local cf, h = p.CFrame, p.Size / 2
	local c = {}
	for _, s in { { -1, -1 }, { 1, -1 }, { 1, 1 }, { -1, 1 } } do
		c[#c + 1] = xz(cf:PointToWorldSpace(Vector3.new(h.X * s[1], 0, h.Z * s[2])))
	end
	return c
end
local function yRange(p: BasePart): (number, number)
	local cf, s = p.CFrame, p.Size
	local half = math.abs(cf.UpVector.Y) * s.Y / 2 + math.abs(cf.RightVector.Y) * s.X / 2 + math.abs(cf.LookVector.Y) * s.Z / 2
	return p.Position.Y - half, p.Position.Y + half
end
local function inRect(p: Vector2, r: { Vector2 }): boolean
	local sign = 0
	for i = 1, 4 do
		local a, b = r[i], r[i % 4 + 1]
		local cross = (b - a).X * (p - a).Y - (b - a).Y * (p - a).X
		if cross ~= 0 then
			if sign == 0 then
				sign = if cross > 0 then 1 else -1
			elseif (cross > 0) ~= (sign > 0) then
				return false
			end
		end
	end
	return true
end
local function segSeg(a: Vector2, b: Vector2, c: Vector2, d: Vector2): number
	local function pt(p: Vector2, s: Vector2, e: Vector2): number
		local se = e - s
		local t = math.clamp((p - s):Dot(se) / math.max(se:Dot(se), 1e-9), 0, 1)
		return (p - (s + se * t)).Magnitude
	end
	local function orient(p: Vector2, q: Vector2, r: Vector2): number
		return (q.X - p.X) * (r.Y - p.Y) - (q.Y - p.Y) * (r.X - p.X)
	end
	local o1, o2, o3, o4 = orient(a, b, c), orient(a, b, d), orient(c, d, a), orient(c, d, b)
	if o1 * o2 < 0 and o3 * o4 < 0 then
		return 0
	end
	return math.min(pt(a, c, d), pt(b, c, d), pt(c, a, b), pt(d, a, b))
end
local function rectToSeg(r: { Vector2 }, a: Vector2, b: Vector2): number
	if inRect(a, r) or inRect(b, r) then
		return 0
	end
	local m = math.huge
	for i = 1, 4 do
		m = math.min(m, segSeg(a, b, r[i], r[i % 4 + 1]))
	end
	return m
end
local PLAN = (_G :: any).D3PlanScenery
local ROAD = { { -60, 15 }, { -200, 15 }, { -240, 22 }, { -280, 34 }, { -320, 40 }, { -344, 38 }, { -420, 52 }, { -520, 40 }, { -640, 60 }, { -900, 70 }, { -1024, 72 } }
local function roadDist(x: number, z: number): number
	local m = math.huge
	for i = 1, #ROAD - 1 do
		local a, b = ROAD[i], ROAD[i + 1]
		local d = segSeg(Vector2.new(x, z), Vector2.new(x, z), Vector2.new(a[1], a[2]), Vector2.new(b[1], b[2]))
		m = math.min(m, d)
	end
	return m
end
local function isRing(d: Instance): boolean
	return d:IsDescendantOf(map.Countryside.Middle) or d:IsDescendantOf(map.Countryside.Far)
end

-- ------------------------------------------------------------ zone 1
local mark = hub.WeighStage.WeighCameraMark
local apex = xz(mark.Position)
local look2 = xz(mark.CFrame.LookVector).Unit
local function inCone(p: Vector2, maxD: number, deg: number): boolean
	local d = p - apex
	return d.Magnitude <= maxD and (d.Magnitude < 1e-3 or math.deg(math.acos(math.clamp(d.Unit:Dot(look2), -1, 1))) <= deg)
end
do
	local exemptRoots = { hub.WeighStage, hub.Podium, hub.People.Host, hub.People.Fairgoer1, hub.People.Fairgoer2, hub.People.Fairgoer3, hub.GrowerTrolleys }
	local offenders, checked = {}, 0
	for _, d in map:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 1 and not isRing(d) and not d:IsDescendantOf(map.Ground) then
			local exempt = false
			for _, e in exemptRoots do
				if d:IsDescendantOf(e) then
					exempt = true
				end
			end
			local _, top = yRange(d)
			if not exempt and top > 8 then
				checked += 1
				local r = corners2(d)
				local inside = false
				for sx = 0, 1, 0.05 do
					for sz = 0, 1, 0.05 do
						if inCone(r[1]:Lerp(r[2], sx):Lerp(r[4]:Lerp(r[3], sx), sz), 300, 35) then
							inside = true
						end
					end
				end
				if inside then
					table.insert(offenders, short(d) .. string.format(" (top %.1f)", top))
				end
			end
		end
	end
	-- the rings from the plan: any tree (broadleaf or pine, 12+ tall) in the cone within 300
	local ringTrees = 0
	for _, s in PLAN.trees do
		for _, t in s do
			if inCone(Vector2.new(t[1], t[2]), 300, 35) then
				ringTrees += 1
			end
		end
	end
	for _, s in PLAN.crowns do
		for _, t in s do
			if inCone(Vector2.new(t[1], t[2]), 300, 35) then
				ringTrees += 1
			end
		end
	end
	-- the Windmill (backdrop beyond 300) and the nearest edge of anything in Middle or Far inside the cone
	local mill = map.Countryside.Middle.Windmill
	local millD = (xz(mill:GetPivot().Position) - apex).Magnitude - 11
	-- the Terrain: highest surface inside the cone within 300 studs (raycasts every 6 studs)
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Include
	rp.FilterDescendantsInstances = { workspace.Terrain }
	local maxH, maxAt, rays = -math.huge, Vector2.zero, 0
	for r = 12, 300, 6 do
		for a = -35, 35, 2 do
			local p = apex + look2:Lerp(Vector2.zero, 0) * 0
			local dir = CFrame.Angles(0, math.rad(-a), 0):VectorToWorldSpace(Vector3.new(look2.X, 0, look2.Y)) * r
			local hit = workspace:Raycast(Vector3.new(apex.X + dir.X, 150, apex.Y + dir.Z), Vector3.new(0, -300, 0), rp)
			rays += 1
			if hit and hit.Position.Y > maxH then
				maxH, maxAt = hit.Position.Y, Vector2.new(apex.X + dir.X, apex.Y + dir.Z)
			end
		end
	end
	add(string.format("ZONE 1 cone: %d visible parts above 8 studs outside the stage unit and the growers' row checked (rings excluded); offenders %d %s | ring trees inside the cone within 300: %d | Windmill's nearest point %.0f studs out (backdrop beyond 300) | Terrain: highest surface in the cone within 300 is %.2f at (%.0f, %.0f) over %d rays (8 allowed) -> %s",
		checked, #offenders, table.concat(offenders, " | "), ringTrees, millD, maxH, maxAt.X, maxAt.Y, rays, if #offenders == 0 and ringTrees == 0 and maxH <= 8.1 then "PASS" else "FAIL"))
end

-- ------------------------------------------------------------ zone 2
do
	local W, H = 844, 390
	local tanHalf = math.tan(math.rad(35))
	local boundsList = {}
	for _, f in { map.MorePatches.Plot7, map.MorePatches.Plot8, map.MarketLane, map.FestivalField, map.GlasshouseGarden } do
		table.insert(boundsList, { f.Name, f.Bounds })
	end
	local heroes = { map.Countryside.Near.Farmstead.Barn, map.Countryside.Near.Farmstead.Silo, map.Countryside.Near.Farmstead.Farmhouse, map.Countryside.Middle.Windmill }
	local function visible(cam: CFrame, p: Vector3): (boolean, number)
		local v = cam:PointToObjectSpace(p)
		if v.Z >= -0.1 then
			return false, 0
		end
		local nx, ny = (v.X / -v.Z) / (tanHalf * W / H), (v.Y / -v.Z) / tanHalf
		return math.abs(nx) <= 1 and math.abs(ny) <= 1, p.Magnitude
	end
	local rows, bad = {}, 0
	for n = 1, 6 do
		local cam = patches["Patch" .. n].Gate.SpawnCameraMark.CFrame
		local hits = {}
		local function probe(label: string, part: BasePart)
			local cf, h = part.CFrame, part.Size / 2
			local best = math.huge
			for ix = -1, 1, 0.5 do
				for iy = -1, 1, 0.5 do
					for iz = -1, 1, 0.5 do
						local p = cf:PointToWorldSpace(Vector3.new(h.X * ix, h.Y * iy, h.Z * iz))
						local vis = visible(cam, p)
						local dist = (p - cam.Position).Magnitude
						if vis and dist <= 150 and dist < best then
							best = dist
						end
					end
				end
			end
			if best < math.huge then
				table.insert(hits, string.format("%s %.0f", label, best))
			end
		end
		for _, b in boundsList do
			probe("Bounds:" .. b[1], b[2])
		end
		for _, hroot in heroes do
			for _, d in hroot:GetDescendants() do
				if d:IsA("BasePart") then
					probe("hero:" .. hroot.Name, d)
					break
				end
			end
		end
		if #hits > 0 then
			bad += 1
		end
		table.insert(rows, string.format("Patch%d: %s", n, if #hits == 0 then "clear" else table.concat(hits, ", ")))
	end
	add("ZONE 2 arrival views (nearest visible sample, studs, within 150): " .. table.concat(rows, " | ") .. " -> " .. (if bad == 0 then "PASS" else bad .. " of 6 frames list an offender"))
end

-- ------------------------------------------------------------ zone 3
local AGENT = { AgentRadius = 2, AgentHeight = 5, AgentCanJump = false, WaypointSpacing = 4 }
local routes = {}
do
	local function route(label: string, from: Vector3, to: Vector3)
		local path = PFS:CreatePath(AGENT)
		local ok = pcall(function()
			path:ComputeAsync(from, to)
		end)
		if ok and path.Status == Enum.PathStatus.Success then
			local pts = {}
			for _, w in path:GetWaypoints() do
				pts[#pts + 1] = xz(w.Position)
			end
			routes[#routes + 1] = { label, pts }
		else
			add("route FAILED: " .. label)
		end
	end
	local feetY = 1.1
	local GF = { Vector3.new(-44, feetY, -45), Vector3.new(0, feetY, -45), Vector3.new(44, feetY, -45), Vector3.new(-44, feetY, 45), Vector3.new(0, feetY, 45), Vector3.new(44, feetY, 45) }
	local targets = { { "stall", hub.SeedStall.CustomerMark.Position }, { "stage", Vector3.new(35, 1, 0) }, { "podium", hub.Podium.ViewMark.Position } }
	for n = 1, 6 do
		local arrival = patches["Patch" .. n].Gate.ArrivalPoint.Position
		for _, t in targets do
			route(`Patch{n} arrival->{t[1]}`, Vector3.new(arrival.X, feetY, arrival.Z), t[2])
			route(`Patch{n} gateFront->{t[1]}`, GF[n], t[2])
		end
		route(`spawn->Patch{n} gateFront`, Vector3.new(0, feetY, 0), GF[n])
	end
	route("stall->stage", hub.SeedStall.CustomerMark.Position, Vector3.new(35, 1, 0))
	local function nearest(r: { Vector2 }): (number, string)
		local m, who = math.huge, "-"
		for _, rt in routes do
			local pts = rt[2]
			for i = 1, #pts - 1 do
				local d = rectToSeg(r, pts[i], pts[i + 1])
				if d < m then
					m, who = d, rt[1]
				end
			end
		end
		return m, who
	end
	-- NPCs and trolleys
	local npcWorst, npcWho, trWorst, trWho = math.huge, "", math.huge, ""
	for _, n in { "Host", "Keeper", "Fairgoer1", "Fairgoer2", "Fairgoer3", "Fairgoer4" } do
		local c = xz(hub.People[n].HumanoidRootPart.Position)
		local m, who = nearest({ c + Vector2.new(-1, -1), c + Vector2.new(1, -1), c + Vector2.new(1, 1), c + Vector2.new(-1, 1) })
		if m < npcWorst then
			npcWorst, npcWho = m, n .. " vs " .. who
		end
	end
	for _, tr in hub.GrowerTrolleys:GetChildren() do
		for _, d in tr:GetDescendants() do
			if d:IsA("BasePart") then
				local m, who = nearest(corners2(d))
				if m < trWorst then
					trWorst, trWho = m, tr.Name .. "." .. d.Name .. " vs " .. who
				end
			end
		end
	end
	-- every non-colliding visible part taller than 1 stud with its lowest point under 7 studs (not overhead), outside the landmarks/people/trolleys/patch interiors' invisible marks
	local skipRoots = { hub.People, hub.SeedStall, hub.WeighStage, hub.Podium, hub.GrowerTrolleys, hub.RecordsBoard }
	local scanned, offenders, collidingNear = 0, {}, {}
	for _, d in map:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 1 and not isRing(d) and not d:IsDescendantOf(map.Ground) then
			local skip = false
			for _, s in skipRoots do
				if d:IsDescendantOf(s) then
					skip = true
				end
			end
			if string.sub(d.Name, 1, 11) == "BuntingLine" then
				skip = true -- the rope and pennants hang 14 studs over the walk; their poles are carried by BuntingPoleColliders (colliding, listed below)
			end
			local lo, hi = yRange(d)
			if not skip and (hi - lo) > 1.0001 and lo < 7 and d.Position.Magnitude < 400 then
				scanned += 1
				local m, who = nearest(corners2(d))
				if m < 4 then
					if d.CanCollide then
						table.insert(collidingNear, string.format("%s %.2f", short(d), m))
					else
						table.insert(offenders, string.format("%s %.2f (h %.1f) vs %s", short(d), m, hi - lo, who))
					end
				end
			end
		end
	end
	add(string.format("ZONE 3 walks: %d routes; nearest NPC %.2f (%s), nearest trolley %.2f (%s) (4 needed); %d visible parts taller than 1 stud and under 7 studs off the ground scanned; NON-COLLIDING within 4 studs of a route: %d %s; colliding within 4 (the Trail bends round them, informational): %d %s",
		#routes, npcWorst, npcWho, trWorst, trWho, scanned, #offenders, table.concat(offenders, " | "), #collidingNear, table.concat(collidingNear, " | "):sub(1, 700)))
end

-- ------------------------------------------------------------ zone 5
do
	local offenders, bnd = {}, {}
	for _, f in { map.MorePatches.Plot7, map.MorePatches.Plot8, map.MarketLane, map.FestivalField, map.GlasshouseGarden } do
		bnd[#bnd + 1] = { f.Name, f, f.Bounds }
	end
	local function aabb(p: BasePart): (Vector3, Vector3)
		local cf, h = p.CFrame, p.Size / 2
		local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
		for _, sx in { -1, 1 } do
			for _, sy in { -1, 1 } do
				for _, sz in { -1, 1 } do
					local c = cf:PointToWorldSpace(Vector3.new(h.X * sx, h.Y * sy, h.Z * sz))
					lo = Vector3.new(math.min(lo.X, c.X), math.min(lo.Y, c.Y), math.min(lo.Z, c.Z))
					hi = Vector3.new(math.max(hi.X, c.X), math.max(hi.Y, c.Y), math.max(hi.Z, c.Z))
				end
			end
		end
		return lo, hi
	end
	local checked = 0
	for _, d in map:GetDescendants() do
		if d:IsA("BasePart") and not d:IsDescendantOf(map.Ground) and not isRing(d) then
			local lo, hi = aabb(d)
			for _, b in bnd do
				if not d:IsDescendantOf(b[2]) and d ~= b[3] then
					local bl, bh = aabb(b[3])
					checked += 1
					if lo.X < bh.X and hi.X > bl.X and lo.Z < bh.Z and hi.Z > bl.Z and lo.Y < bh.Y and hi.Y > bl.Y then
						table.insert(offenders, short(d) .. " in " .. b[1])
					end
				end
			end
		end
	end
	-- the rings from the plan (field hedges and trees against each Bounds, 2-stud margin)
	local ringHits = 0
	for _, b in bnd do
		local bl, bh = aabb(b[3])
		for _, list in { PLAN.trees, PLAN.crowns } do
			for _, s in list do
				for _, t in s do
					if t[1] > bl.X - 6 and t[1] < bh.X + 6 and t[2] > bl.Z - 6 and t[2] < bh.Z + 6 then
						ringHits += 1
					end
				end
			end
		end
		for _, s in PLAN.hedges do
			for _, h in s do
				if math.max(h[1], h[3]) > bl.X - 2 and math.min(h[1], h[3]) < bh.X + 2 and math.max(h[2], h[4]) > bl.Z - 2 and math.min(h[2], h[4]) < bh.Z + 2 then
					ringHits += 1
				end
			end
		end
		for _, s in PLAN.furniture do
			for _, f in s do
				if f[2] > bl.X - 4 and f[2] < bh.X + 4 and f[3] > bl.Z - 4 and f[3] < bh.Z + 4 then
					ringHits += 1
				end
			end
		end
	end
	add(string.format("ZONE 5 districts: %d part/Bounds pairs tested, offenders inside a Bounds: %d %s | ring plan items inside a Bounds: %d -> %s", checked, #offenders, table.concat(offenders, " | "), ringHits, if #offenders == 0 and ringHits == 0 then "PASS" else "FAIL"))
end

-- ------------------------------------------------------------ zone 6
do
	local worst, who = math.huge, ""
	local count = 0
	local function test(label: string, x: number, z: number)
		count += 1
		local d = roadDist(x, z)
		if d < worst then
			worst, who = d, label
		end
	end
	local near = map.Countryside.Near
	for _, c in near:GetChildren() do
		if string.match(c.Name, "^AutumnTree_%d+$") then
			test(c.Name, c:GetPivot().X, c:GetPivot().Z)
		end
	end
	for _, c in near.FieldTrees:GetChildren() do
		test(c.Name, c:GetPivot().X, c:GetPivot().Z)
	end
	-- the poplar rows: positions as built (rows 1-2 at z 4 and 26, rows 3-6 at the road's centre line +- 11.5)
	local pops = { { 4, { -112, -98, -84, -70 } }, { 26, { -112, -98, -84, -70 } }, { -11.5, { -210, -222, -234, -246 } }, { 11.5, { -240, -252, -264, -276 } }, { -11.5, { -270, -282, -294, -306 } }, { 11.5, { -294, -306, -318, -330 } } }
	local pts = { { -200, 15 }, { -240, 22 }, { -280, 34 }, { -320, 40 }, { -344, 38 } }
	local function roadZ(x: number): number
		for k = 1, #pts - 1 do
			local a, b = pts[k], pts[k + 1]
			if x <= a[1] and x >= b[1] then
				return a[2] + (b[2] - a[2]) * (x - a[1]) / (b[1] - a[1])
			end
		end
		return 15
	end
	for i, r in pops do
		for _, x in r[2] do
			test(`PoplarRow_{i} x={x}`, x, if i <= 2 then r[1] else roadZ(x) + r[1])
		end
	end
	for _, list in { PLAN.trees, PLAN.crowns } do
		for _, s in list do
			for _, t in s do
				test("ring tree", t[1], t[2])
			end
		end
	end
	add(string.format("ZONE 6 road: %d trees measured; nearest to the road's centre line %.1f studs (%s); need >= 9 -> %s", count, worst, who, if worst >= 9 then "PASS" else "FAIL"))
end
return table.concat(out, "\n")
