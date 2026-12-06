assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-65-proof-trail-decor-entry.luau (world-builder, giant-pumpkin v2 drop 4, follow-up 109, item 1; Edit; READ ONLY apart from the dressing it switches, which it puts back to "preopen" at the end)
-- d4-42 (Trail), d4-46 (decision 11's decor clause) and d4-47 (where each route enters the field) in one pass: the 12 routes of a dressing are computed ONCE and used by all three.
-- Run with the five Border pieces colliding (the PROPS rows of d4-90): the Trail should now enter by the gate in every dressing where the gate is open.
--  Trail   PathfindingService, the Trail agent (Client.Trail AGENT: radius 2, height 5, AgentCanJump false, spacing 4) from each patch's gate front (feet y 1.1) and ArrivalPoint to its OWN bed's
--          TendAnchor (Patch n -> Bed n); the goal is what Client.Trail.goalOf makes of the anchor (a raycast 12 studs down from 6 above its centre: the terrain, y 0.02). Limit: 110% of the Connection
--          Point table (16.7, 15.8, 14.9, 19.4, 18.9, 18.4 s at 16 studs/s from each gate front; for an ArrivalPoint start the table plus the straight flat run to the gate front).
--  Entry   where each gate-front route first crosses into Bounds x 78..208, z -186..-58: "gate" when it crosses the south edge (z -58) between x 85 and 95 (the 10-stud gate opening), else "corn"
--          (through the border) with the crossing point.
--  Decor   decision 11 (Drop 3): no NON-COLLIDING visible FestivalField part taller than 1 stud with its lowest point under 7 studs within 4 studs of any of the 12 routes, measured as in d3-57
--          (the part's oriented footprint rectangle against every route segment, in plan). Colliding decor is informational (the Trail bends round it).
-- "preopen" is computed too, for the record: the closed Gate and the solid border seal the field, so its routes are expected to be NoPath (no Prize goal exists before the opening).
local STATES = { "open", "halloween", "preopen" }
local D = _G.D4Install
assert(D, "run d4-90-install first")
local PFS = game:GetService("PathfindingService")
local map = workspace.Map
local ff = map.FestivalField
local AGENT = { AgentRadius = 2, AgentHeight = 5, AgentCanJump = false, WaypointSpacing = 4 }
local TABLE_S = { 16.7, 15.8, 14.9, 19.4, 18.9, 18.4 }
local SPEED = 16
local feetY = 1.1
local GF = { Vector3.new(-44, feetY, -45), Vector3.new(0, feetY, -45), Vector3.new(44, feetY, -45), Vector3.new(-44, feetY, 45), Vector3.new(0, feetY, 45), Vector3.new(44, feetY, 45) }
local BX0, BX1, BZ0, BZ1 = 78, 208, -186, -58 -- the field's Bounds in plan
local out = {}
local t00 = os.clock()

local function xz(v: Vector3): Vector2
	return Vector2.new(v.X, v.Z)
end
local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end
local function goalOf(anchor: BasePart): Vector3
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { anchor }
	local hit = workspace:Raycast(anchor.Position + Vector3.new(0, 6, 0), Vector3.new(0, -12, 0), params)
	return if hit then hit.Position else anchor.Position
end
local function inBounds(p: Vector2): boolean
	return p.X >= BX0 and p.X <= BX1 and p.Y <= BZ1 and p.Y >= BZ0
end
-- the point where the segment a (outside) -> b (inside) crosses into the Bounds
local function enterPoint(a: Vector2, b: Vector2): Vector2
	local t = 0
	if a.X < BX0 and b.X >= BX0 then
		t = math.max(t, (BX0 - a.X) / (b.X - a.X))
	end
	if a.Y > BZ1 and b.Y <= BZ1 then
		t = math.max(t, (BZ1 - a.Y) / (b.Y - a.Y))
	end
	return a:Lerp(b, math.clamp(t, 0, 1))
end

-- plan geometry for the decor clause (as d4-46 / d3-57)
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

for _, STATE in STATES do
	local t0 = os.clock()
	table.insert(out, D.dress(STATE):split("\n")[1])
	local routes, okCount, fails, worst = {}, 0, 0, 0
	local gate, corn = 0, {}
	for n = 1, 6 do
		local goal = goalOf(ff.PrizeBeds["Bed" .. n].TendAnchor)
		local arrival = map.Patches["Patch" .. n].Gate.ArrivalPoint.Position
		local tableLen = TABLE_S[n] * SPEED
		local starts = { { "gateFront", GF[n], tableLen }, { "arrival", Vector3.new(arrival.X, feetY, arrival.Z), tableLen + (flat(GF[n]) - Vector3.new(arrival.X, 0, arrival.Z)).Magnitude } }
		for _, s in starts do
			local path = PFS:CreatePath(AGENT)
			local ok = pcall(function()
				path:ComputeAsync(s[2], goal)
			end)
			local status = if ok then (tostring(path.Status):gsub("^Enum%.PathStatus%.", "")) else "error"
			if ok and path.Status == Enum.PathStatus.Success then
				okCount += 1
				local wps = path:GetWaypoints()
				local len, prev, pts = 0, nil, {}
				for _, w in wps do
					if prev then
						len += (w.Position - prev).Magnitude
					end
					prev = w.Position
					pts[#pts + 1] = xz(w.Position)
				end
				local ratio = len / s[3]
				worst = math.max(worst, ratio)
				if ratio > 1.10 then
					fails += 1
				end
				routes[#routes + 1] = { `Patch{n} {s[1]}`, pts }
				local entry = "never enters"
				for i = 2, #pts do
					if not inBounds(pts[i - 1]) and inBounds(pts[i]) then
						local e = enterPoint(pts[i - 1], pts[i])
						local byGate = math.abs(e.Y - BZ1) < 0.6 and e.X >= 85 and e.X <= 95
						entry = string.format("enters at (%.1f, %.1f) %s", e.X, e.Y, if byGate then "BY THE GATE" else "through the corn")
						if s[1] == "gateFront" then
							if byGate then
								gate += 1
							else
								table.insert(corn, `Patch{n}`)
							end
						end
						break
					end
				end
				table.insert(out, string.format("  %s Patch%d %-9s -> Bed%d (goal %.1f, %.2f, %.1f): %s length %6.1f; table/reference %6.1f studs (%.1f s); ratio %.3f; %d waypoints; %s", STATE, n, s[1], n, goal.X, goal.Y, goal.Z, status, len, s[3], s[3] / SPEED, ratio, #wps, entry))
			else
				fails += 1
				table.insert(out, string.format("  %s Patch%d %-9s -> Bed%d (goal %.1f, %.2f, %.1f): %s", STATE, n, s[1], n, goal.X, goal.Y, goal.Z, status))
			end
		end
	end
	table.insert(out, string.format("TRAIL (%s): %d of 12 routes Success; %d failures or ratios over 1.10; worst ratio %.3f (limit 1.10); gate-front routes entering by the gate: %d of 6%s", STATE, okCount, fails, worst, gate, if #corn > 0 then "; through the corn: " .. table.concat(corn, ", ") else ""))
	if #routes > 0 then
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
		table.insert(out, string.format("DECOR CLAUSE (%s, %d routes): %d visible FestivalField parts taller than 1 stud with their lowest point under 7 studs scanned; NON-COLLIDING within 4 studs of a route: %d %s; colliding within 4 (the Trail bends round them, informational): %d", STATE, #routes, scanned, #nonColliding, table.concat(nonColliding, " | "), #colliding))
		table.insert(out, "   colliding: " .. table.concat(colliding, " | "):sub(1, 600))
	end
	table.insert(out, string.format("(%s took %.1f s)", STATE, os.clock() - t0))
end
table.insert(out, D.dress("preopen"):split("\n")[1] .. string.format(" (all states %.1f s)", os.clock() - t00))
return table.concat(out, "\n")
