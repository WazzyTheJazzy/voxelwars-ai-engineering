assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-46-proof-walks-decor.luau (world-builder, giant-pumpkin v2 drop 4, build step 2; Edit, READ ONLY apart from the dressing it switches; needs _G.D4Install)
-- Test 4 b zone 3 (decision 11's decor clause: no NON-COLLIDING visible part taller than 1 stud and under 7 studs off the ground within 4 studs of a route; colliding decor makes the
-- Trail bend round it) for the field's own 12 routes (each patch's gate front and ArrivalPoint to its own bed's TendAnchor, the Trail agent), measured as in d3-57 (the part's
-- oriented footprint rectangle against every route segment, in plan) over every visible part under Map.FestivalField in the dressing STATE, and where each route enters the field.
local STATE = "halloween" -- run once for "open" and once for "halloween" (the worst case: the Halloween set is up)
local D = _G.D4Install
assert(D, "run d4-90-install first")
local PFS = game:GetService("PathfindingService")
local map = workspace.Map
local ff = map.FestivalField
local AGENT = { AgentRadius = 2, AgentHeight = 5, AgentCanJump = false, WaypointSpacing = 4 }
local feetY = 1.1
local GF = { Vector3.new(-44, feetY, -45), Vector3.new(0, feetY, -45), Vector3.new(44, feetY, -45), Vector3.new(-44, feetY, 45), Vector3.new(0, feetY, 45), Vector3.new(44, feetY, 45) }
local t0 = os.clock()
local out = { D.dress(STATE):split("\n")[1] }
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
local function goalOf(anchor: BasePart): Vector3
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { anchor }
	local hit = workspace:Raycast(anchor.Position + Vector3.new(0, 6, 0), Vector3.new(0, -12, 0), params)
	return if hit then hit.Position else anchor.Position
end
local routes = {}
for n = 1, 6 do
	local goal = goalOf(ff.PrizeBeds["Bed" .. n].TendAnchor)
	local arrival = map.Patches["Patch" .. n].Gate.ArrivalPoint.Position
	for _, s in { { "gateFront", GF[n] }, { "arrival", Vector3.new(arrival.X, feetY, arrival.Z) } } do
		local path = PFS:CreatePath(AGENT)
		path:ComputeAsync(s[2], goal)
		assert(path.Status == Enum.PathStatus.Success, `route Patch{n} {s[1]} failed`)
		local pts = {}
		for _, w in path:GetWaypoints() do
			pts[#pts + 1] = xz(w.Position)
		end
		routes[#routes + 1] = { `Patch{n} {s[1]}`, pts }
	end
end
local scanned, nonColliding, colliding = 0, {}, {}
for _, d in ff:GetDescendants() do
	if d:IsA("BasePart") and d.Transparency < 1 and d ~= ff.Bounds then
		local lo, hi = yRange(d)
		if (hi - lo) > 1.0001 and lo < 7 then
			scanned += 1
			local r = corners2(d)
			local m, who = math.huge, "-"
			for _, rt in routes do
				local pts = rt[2]
				for i = 1, #pts - 1 do
					local dd = rectToSeg(r, pts[i], pts[i + 1])
					if dd < m then
						m, who = dd, rt[1]
					end
				end
			end
			if m < 4 then
				local name = (d:GetFullName():gsub("^Workspace%.Map%.FestivalField%.", ""))
				if d.CanCollide then
					table.insert(colliding, string.format("%s %.2f", name, m))
				else
					table.insert(nonColliding, string.format("%s %.2f (h %.1f, vs %s)", name, m, hi - lo, who))
				end
			end
		end
	end
end
table.insert(out, string.format("zone 3 decor clause, %s, 12 routes: %d visible FestivalField parts taller than 1 stud with their lowest point under 7 studs scanned; NON-COLLIDING within 4 studs of a route: %d %s; colliding within 4 (the Trail bends round them, informational): %d %s", STATE, scanned, #nonColliding, table.concat(nonColliding, " | "), #colliding, table.concat(colliding, " | "):sub(1, 700)))
table.insert(out, D.dress("preopen"):split("\n")[1] .. string.format(" (%.1f s)", os.clock() - t0))
return table.concat(out, "\n")
