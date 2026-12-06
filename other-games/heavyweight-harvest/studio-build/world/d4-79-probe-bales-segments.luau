assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-79-probe-bales-segments.luau (world-builder, giant-pumpkin v2 drop 4, follow-up 112; Edit, READ ONLY apart from the dressing it switches, put back to "preopen" at the end; needs _G.D4Install)
-- d4-78 found no waypoint inside the Bales footprint and none closer than 2.08 studs, yet d4-65's decor scan said 0.00 for Border.Bales. d4-65 measures the SEGMENTS between waypoints, with its own
-- rectangle helpers. This chunk runs those same helpers (copied from d4-65) on the same 12 routes of the open dressing and prints, per route, the segment that comes closest to the Bales footprint:
-- its two waypoints, its distance, and the waypoints before and after it.
local D = _G.D4Install
assert(D, "run d4-90-install first")
local PFS = game:GetService("PathfindingService")
local map = workspace.Map
local ff = map.FestivalField
local AGENT = { AgentRadius = 2, AgentHeight = 5, AgentCanJump = false, WaypointSpacing = 4 }
local feetY = 1.1
local GF = { Vector3.new(-44, feetY, -45), Vector3.new(0, feetY, -45), Vector3.new(44, feetY, -45), Vector3.new(-44, feetY, 45), Vector3.new(0, feetY, 45), Vector3.new(44, feetY, 45) }
local out = {}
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
local bales = ff.Border.Bales :: BasePart
local rect = corners2(bales)
local rc = {}
for _, c in rect do
	table.insert(rc, string.format("(%.2f, %.2f)", c.X, c.Y))
end
table.insert(out, "Bales footprint corners (d4-65's corners2): " .. table.concat(rc, " "))
local ok, err = pcall(function()
	D.dress("open")
	for n = 1, 6 do
		local goal = goalOf(ff.PrizeBeds["Bed" .. n].TendAnchor)
		local arrival = map.Patches["Patch" .. n].Gate.ArrivalPoint.Position
		for _, s in { { "gateFront", GF[n] }, { "arrival", Vector3.new(arrival.X, feetY, arrival.Z) } } do
			local path = PFS:CreatePath(AGENT)
			path:ComputeAsync(s[2], goal)
			local pts = {}
			for _, w in path:GetWaypoints() do
				pts[#pts + 1] = xz(w.Position)
			end
			local best, bi = math.huge, 0
			for i = 1, #pts - 1 do
				local d = rectToSeg(rect, pts[i], pts[i + 1])
				if d < best then
					best, bi = d, i
				end
			end
			local around = {}
			for i = math.max(bi - 1, 1), math.min(bi + 2, #pts) do
				table.insert(around, string.format("#%d (%.1f, %.1f)", i, pts[i].X, pts[i].Y))
			end
			table.insert(out, string.format("Patch%d %-9s: closest segment %d -> %d, distance %.2f; waypoints %s", n, s[1], bi, bi + 1, best, table.concat(around, " ")))
		end
	end
end)
if not ok then
	table.insert(out, "ERROR: " .. tostring(err))
end
table.insert(out, D.dress("preopen"):split("\n")[1])
return table.concat(out, "\n")
