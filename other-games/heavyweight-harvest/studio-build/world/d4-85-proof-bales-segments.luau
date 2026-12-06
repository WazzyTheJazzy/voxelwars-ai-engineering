assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-85-proof-bales-segments.luau (world-builder, giant-pumpkin v2 drop 4, follow-up 113, items 2 and 3; Edit, READ ONLY apart from the dressing it switches, put back to "preopen" at the end; needs _G.D4Install)
-- d4-79's segment test on the final world, widened. For the 12 routes of the open and of the Halloween dressing (the Trail agent from each patch's gate front and ArrivalPoint to its own bed's TendAnchor,
-- exactly as d4-65 computes them, the segments between consecutive waypoints):
--  1 Border.Bales (now moved 4 studs east): its footprint, how many route SEGMENTS cross it (distance 0 by d4-65's own rectangle helpers), how many waypoints lie inside it, and the closest approach of any segment
--  2 every colliding FestivalField part taller than 1 stud with its lowest point under 7 studs (d4-65's decor candidates, the BedWalk and the soil are 1 stud and so are not) whose footprint comes within
--    1 stud of a route segment, printed WITHOUT d4-65's 600-character cut: FieldArch and FarmGate.Posts read 0.00 because their plan rectangles span the doorway the routes pass through, and anything else
--    that shows is a leg cutting a solid
--  3 the plan gaps of the moved pile to the things it must stay clear of: the BedWalk, both race boards (every part), the lantern string's Posts, the FieldPath's east edge, CornRing_South and the FieldArch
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
local bales = ff.Border.Bales :: BasePart
local rect = corners2(bales)
table.insert(out, string.format("Border.Bales now: centre (%.2f, %.2f, %.2f), size (%.1f, %.1f, %.1f), footprint x %.2f..%.2f, z %.2f..%.2f, cc=%s", bales.Position.X, bales.Position.Y, bales.Position.Z, bales.Size.X, bales.Size.Y, bales.Size.Z, rect[1].X, rect[2].X, rect[1].Y, rect[3].Y, tostring(bales.CanCollide)))
local candidates: { BasePart } = {}
for _, d in ff:GetDescendants() do
	if d:IsA("BasePart") and d.CanCollide and d.Transparency < 1 and d ~= ff.Bounds then
		local lo, hi = yRange(d)
		if (hi - lo) > 1.0001 and lo < 7 then
			table.insert(candidates, d)
		end
	end
end
local ok, err = pcall(function()
	for _, state in { "open", "halloween" } do
		D.dress(state)
		local routes = {}
		for n = 1, 6 do
			local goal = goalOf(ff.PrizeBeds["Bed" .. n].TendAnchor)
			local arrival = map.Patches["Patch" .. n].Gate.ArrivalPoint.Position
			for _, s in { { "gateFront", GF[n] }, { "arrival", Vector3.new(arrival.X, feetY, arrival.Z) } } do
				local path = PFS:CreatePath(AGENT)
				path:ComputeAsync(s[2], goal)
				if path.Status == Enum.PathStatus.Success then
					local pts = {}
					for _, w in path:GetWaypoints() do
						pts[#pts + 1] = xz(w.Position)
					end
					routes[#routes + 1] = { `Patch{n} {s[1]}`, pts }
				else
					table.insert(out, `   {state} Patch{n} {s[1]}: {tostring(path.Status)}`)
				end
			end
		end
		-- 1 the Bales
		local crossings, inside, closest, longest = 0, 0, math.huge, 0
		for _, rt in routes do
			local pts = rt[2]
			for i = 1, #pts do
				if inRect(pts[i], rect) then
					inside += 1
				end
			end
			for i = 1, #pts - 1 do
				local d = rectToSeg(rect, pts[i], pts[i + 1])
				closest = math.min(closest, d)
				if d == 0 then
					crossings += 1
				end
				longest = math.max(longest, (pts[i + 1] - pts[i]).Magnitude)
			end
		end
		table.insert(out, string.format("1 %s dressing: %d routes; segments crossing the Bales footprint: %d; waypoints inside it: %d; closest approach of any segment: %.2f studs (the Trail agent's radius is 2); longest segment %.1f studs -> %s", state, #routes, crossings, inside, closest, longest, if crossings == 0 and inside == 0 then "PASS" else "FAIL"))
		-- 2 every other colliding candidate within 1 stud of a segment
		local near = {}
		for _, d in candidates do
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
			if m < 1 then
				table.insert(near, string.format("%s %.2f (%s)", (d:GetFullName():gsub("^Workspace%.Map%.FestivalField%.", "")), m, who))
			end
		end
		table.sort(near)
		table.insert(out, string.format("2 %s dressing: %d colliding decor candidates (taller than 1 stud, lowest point under 7), %d within 1 stud of a route segment: %s", state, #candidates, #near, table.concat(near, " | ")))
	end
end)
if not ok then
	table.insert(out, "ERROR: " .. tostring(err))
end

-- 3 plan gaps of the moved pile (axis-aligned bounding rectangles of the parts, so a union's gap is to its bounding box: the truth is at least this)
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
local bl, bh = aabb(bales)
local function gap(p: BasePart): number
	local lo, hi = aabb(p)
	local dx = math.max(0, lo.X - bh.X, bl.X - hi.X)
	local dz = math.max(0, lo.Z - bh.Z, bl.Z - hi.Z)
	return math.sqrt(dx * dx + dz * dz)
end
local function gapTo(label: string, inst: Instance): string
	local m, who = math.huge, "-"
	local list = if inst:IsA("BasePart") then { inst } else inst:GetDescendants()
	for _, d in list do
		if d:IsA("BasePart") then
			local g = gap(d :: BasePart)
			if g < m then
				m, who = g, d.Name
			end
		end
	end
	local lo, hi = nil, nil
	if inst:IsA("BasePart") then
		lo, hi = aabb(inst)
	end
	return string.format("%s %.2f (%s%s)", label, m, who, if lo and hi then string.format(": x %.2f..%.2f, z %.2f..%.2f", lo.X, hi.X, lo.Z, hi.Z) else "")
end
table.insert(out, string.format("3 plan gaps of the pile (x %.2f..%.2f, z %.2f..%.2f): %s | %s | %s | %s | %s | %s | %s | %s | %s", bl.X, bh.X, bl.Z, bh.Z, gapTo("BedWalk", ff.BedWalk), gapTo("WeekRaceBoard", ff.WeekRaceBoard), gapTo("PrizeRaceBoard", ff.PrizeRaceBoard), gapTo("LanternString_Path.Posts", ff.Decor.LanternString_Path.Posts), gapTo("FieldPath", ff.FieldPath), gapTo("CornRing_South", ff.Border.CornRing_South), gapTo("FieldArch", ff.Entrance.FieldArch), gapTo("CornRing_East", ff.Border.CornRing_East), gapTo("PrizeBeds (all)", ff.PrizeBeds)))
table.insert(out, D.dress("preopen"):split("\n")[1])
return table.concat(out, "\n")
