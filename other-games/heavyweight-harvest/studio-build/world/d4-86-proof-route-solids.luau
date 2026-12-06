assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-86-proof-route-solids.luau (world-builder, giant-pumpkin v2 drop 4, follow-up 113, items 2 and 3; Edit, READ ONLY apart from the dressing it switches, put back to "preopen" at the end; needs _G.D4Install)
-- d4-85 measured route segments against plan RECTANGLES, and a rectangle is a bad stand-in for a union with gaps (the garland's gantries, the board posts, a bench): it said 0.00 for several parts. This chunk
-- asks the engine instead, by the parts' ACTUAL collision shape. For the 12 routes of the open and of the Halloween dressing (the Trail agent from each patch's gate front and ArrivalPoint to its own bed's
-- TendAnchor, as d4-65), the colliding FestivalField parts taller than 1 stud with their lowest point under 7 studs (d4-65's candidates, rebuilt AFTER each dressing is applied: a part that is parked
-- in that dressing is not a candidate and one that is shown is), and every route segment that comes within 3 studs of the part's plan rectangle:
--   rays   two thin rays along the segment, 1.5 and 3 studs above the waypoint (an Include list of that one part, so only its own collision answers)
--   block  a 2 x 3 x 2 block (a player's width) swept along the segment from 0.6 above the waypoint (the same Include list)
-- A part any of these hits is crossed by the route; a part whose rectangle is within 1 stud of a segment but nothing hits is a rectangle artefact. Border.Bales is named on its own line.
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
local ok, err = pcall(function()
	for _, state in { "open", "halloween" } do
		table.insert(out, "-- " .. D.dress(state):split("\n")[1])
		local candidates: { BasePart } = {}
		for _, d in ff:GetDescendants() do
			if d:IsA("BasePart") and d.CanCollide and d.Transparency < 1 and d ~= ff.Bounds then
				local lo, hi = yRange(d)
				if (hi - lo) > 1.0001 and lo < 7 then
					table.insert(candidates, d)
				end
			end
		end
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
						pts[#pts + 1] = w.Position
					end
					routes[#routes + 1] = { `P{n} {s[1]}`, pts }
				else
					table.insert(out, `   {state} Patch{n} {s[1]}: {tostring(path.Status)}`)
				end
			end
		end
		local crossed, artefacts, casts = {}, {}, 0
		local balesLine = "Border.Bales: no segment within 3 studs of its plan rectangle"
		for _, part in candidates do
			local r = corners2(part)
			local rp = RaycastParams.new()
			rp.FilterType = Enum.RaycastFilterType.Include
			rp.FilterDescendantsInstances = { part }
			local minRect, hits, first = math.huge, 0, ""
			local nearSegs = 0
			for _, rt in routes do
				local pts = rt[2]
				for i = 1, #pts - 1 do
					local a, b = pts[i], pts[i + 1]
					local dr = rectToSeg(r, xz(a), xz(b))
					minRect = math.min(minRect, dr)
					if dr < 3 then
						nearSegs += 1
						local dir = b - a
						local hit = false
						for _, h in { 1.5, 3 } do
							casts += 1
							if workspace:Raycast(a + Vector3.new(0, h, 0), dir, rp) then
								hit = true
							end
						end
						casts += 1
						if workspace:Blockcast(CFrame.new(a + Vector3.new(0, 2.1, 0)), Vector3.new(2, 3, 2), dir, rp) then
							hit = true
						end
						if hit then
							hits += 1
							if first == "" then
								first = string.format("%s segment %d (%.1f, %.1f) -> (%.1f, %.1f)", rt[1], i, a.X, a.Z, b.X, b.Z)
							end
						end
					end
				end
			end
			local name = (part:GetFullName():gsub("^Workspace%.Map%.FestivalField%.", ""))
			if part == ff.Border.Bales then
				balesLine = string.format("Border.Bales: plan rectangle closest to a segment %.2f; %d segment(s) within 3 studs of it; segments whose ray or swept block hits it: %d -> %s", minRect, nearSegs, hits, if hits == 0 then "PASS" else "FAIL " .. first)
			end
			if hits > 0 then
				table.insert(crossed, string.format("%s x%d (%s)", name, hits, first))
			elseif minRect < 1 then
				table.insert(artefacts, string.format("%s %.2f", name, minRect))
			end
		end
		table.sort(crossed)
		table.sort(artefacts)
		table.insert(out, string.format("   %d routes, %d colliding decor candidates, %d casts", #routes, #candidates, casts))
		table.insert(out, "   " .. balesLine)
		table.insert(out, string.format("   parts a route segment crosses by actual shape: %d %s", #crossed, table.concat(crossed, " | ")))
		table.insert(out, string.format("   plan rectangle within 1 stud of a segment but nothing hits (rectangle artefacts): %d %s", #artefacts, table.concat(artefacts, " | ")))
	end
end)
if not ok then
	table.insert(out, "ERROR: " .. tostring(err))
end
table.insert(out, D.dress("preopen"):split("\n")[1])
return table.concat(out, "\n")
