assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d3-59b-check.luau (world-builder, giant-pumpkin v2 drop 3, world micro-pass D; Edit, applied state, READ ONLY)
-- A quick measure of the pieces d3-59 / d3-60 add (every instance named Green_* or Field_* that carries D3): bounding box, height, the nearest distance from its footprint to the 43
-- Trail routes (the same routes and the same rectToSeg as d3-57), and the other parts its box overlaps. A piece taller than 1 stud must stand 4 studs or more from every route
-- (B5 zone 3 as restated by decision 11); d3-57 stays the proof of record, this is the design-time check.
local PFS = game:GetService("PathfindingService")
local map = workspace.Map
local hub, patches = map.Hub, map.Patches
local function xz(v: Vector3): Vector2
	return Vector2.new(v.X, v.Z)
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
local function inRect(p: Vector2, lo: Vector2, hi: Vector2): boolean
	return p.X >= lo.X and p.X <= hi.X and p.Y >= lo.Y and p.Y <= hi.Y
end
local function rectToSeg(lo: Vector2, hi: Vector2, a: Vector2, b: Vector2): number
	if inRect(a, lo, hi) or inRect(b, lo, hi) then
		return 0
	end
	local c = { lo, Vector2.new(hi.X, lo.Y), hi, Vector2.new(lo.X, hi.Y) }
	local m = math.huge
	for i = 1, 4 do
		m = math.min(m, segSeg(a, b, c[i], c[i % 4 + 1]))
	end
	return m
end
local AGENT = { AgentRadius = 2, AgentHeight = 5, AgentCanJump = false, WaypointSpacing = 4 }
local routes = {}
local function route(from: Vector3, to: Vector3)
	local path = PFS:CreatePath(AGENT)
	local ok = pcall(function()
		path:ComputeAsync(from, to)
	end)
	if ok and path.Status == Enum.PathStatus.Success then
		local pts = {}
		for _, w in path:GetWaypoints() do
			pts[#pts + 1] = xz(w.Position)
		end
		routes[#routes + 1] = pts
	end
end
local feetY = 1.1
local GF = { Vector3.new(-44, feetY, -45), Vector3.new(0, feetY, -45), Vector3.new(44, feetY, -45), Vector3.new(-44, feetY, 45), Vector3.new(0, feetY, 45), Vector3.new(44, feetY, 45) }
local targets = { hub.SeedStall.CustomerMark.Position, Vector3.new(35, 1, 0), hub.Podium.ViewMark.Position }
for n = 1, 6 do
	local arrival = patches["Patch" .. n].Gate.ArrivalPoint.Position
	for _, t in targets do
		route(Vector3.new(arrival.X, feetY, arrival.Z), t)
		route(GF[n], t)
	end
	route(Vector3.new(0, feetY, 0), GF[n])
end
route(hub.SeedStall.CustomerMark.Position, Vector3.new(35, 1, 0))
local function nearest(lo: Vector2, hi: Vector2): number
	local m = math.huge
	for _, pts in routes do
		for i = 1, #pts - 1 do
			m = math.min(m, rectToSeg(lo, hi, pts[i], pts[i + 1]))
		end
	end
	return m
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
local mine = {}
for _, d in map:GetDescendants() do
	if d:IsA("BasePart") and d:GetAttribute("D3") and (string.sub(d.Name, 1, 6) == "Green_" or string.sub(d.Name, 1, 6) == "Field_") then
		table.insert(mine, d)
	end
end
table.sort(mine, function(a, b)
	return a.Name < b.Name
end)
local out = { string.format("%d routes; %d pieces (Green_* / Field_* with D3)", #routes, #mine) }
for _, p in mine do
	local lo, hi = aabb(p)
	local d = nearest(Vector2.new(lo.X, lo.Z), Vector2.new(hi.X, hi.Z))
	local over = {}
	for _, o in map:GetDescendants() do
		if o:IsA("BasePart") and o ~= p and not (string.sub(o.Name, 1, 6) == "Green_" or string.sub(o.Name, 1, 6) == "Field_") and o.Transparency < 1 then
			local olo, ohi = aabb(o)
			local e = 0.02
			if lo.X < ohi.X - e and hi.X > olo.X + e and lo.Y < ohi.Y - e and hi.Y > olo.Y + e and lo.Z < ohi.Z - e and hi.Z > olo.Z + e then
				table.insert(over, o.Name)
			end
		end
	end
	local tall = hi.Y - lo.Y
	table.insert(out, string.format("%-30s x %.2f..%.2f z %.2f..%.2f y %.2f..%.2f h %.2f cc=%s cq=%s route %.2f %s%s", p.Name, lo.X, hi.X, lo.Z, hi.Z, lo.Y, hi.Y, tall, tostring(p.CanCollide), tostring(p.CanQuery), d,
		if tall > 1.0001 and not p.CanCollide then (if d >= 4 then "OK(>1 tall, 4+)" else "OFFENDER(>1 tall, <4)") else "exempt(<=1 tall or colliding)", if #over > 0 then " OVERLAPS " .. table.concat(over, ",") else ""))
end
return table.concat(out, "\n")
