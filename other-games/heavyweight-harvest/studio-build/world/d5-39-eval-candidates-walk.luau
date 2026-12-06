assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d5-39-eval-candidates-walk.luau (d5-38 with MODE "walk" and sets 0 and 3) (world-builder, giant-pumpkin v2 drop 4 follow-up 125, trail fences; Edit. READ ONLY apart from the dressing it switches ("open" while it measures, "preopen" put back) and ONE temporary union in
-- Workspace.D5Temp per candidate set, destroyed before the next; needs _G.D4Install). d5-37 with the hub-post blockers dropped (d5-37: the planner cuts straight through them, they only added crossings), more variants of the
-- gate-end / slab / corner blockers, and two route families chosen by MODE:
--   "required"  the 126 routes of d5-31 (42 starts x 3 goals), Test 4's ratios
--   "walk"      the re-plan scenario of report 122 (the Trail recomputes as the character walks): the seven points report 122 names (feet (-39.3, -55.3), (-15, -43.7), (-36.8, -47.0), (6.96, -47.03), (50.97, -47.06),
--               (17.2, -50.0), (4, -46)) to Bed1, the Seed Stall and the Podium, and a lattice of walk points (x -100..92 every 12, z -46 and -41.5 on the North Walk; the South Walk mirrored) to the far beds of the row
--               (Bed1 and Bed3; Bed4 and Bed6) and to the Seed Stall and the Podium
-- Measures (d5-35 and d5-36 showed the planner keeps 2+ studs from an obstacle only over open terrain; on the walks' raised floors it hugs a face at 0.1-0.5 stud, cuts a corner by up to a stud and threads a 1-stud slot,
-- so a 2-wide body sweep touches any face the planner hugs and cannot be zero):
--   CROSSING   the leg's centre line passes through a collidable part: three rays along the leg at 1.5, 3 and 4.5 studs above its higher waypoint (RespectCanCollide, the NPC rigs excluded); the chord inside the part is the entry
--              to the exit (a ray back from the far end, limited to that part). A chord of 0.5 stud or more is a CROSSING; 0.05 to 0.5 is a nick (numeric slop of a leg that follows a face).
--   BODY       the 2 x 5 x 2 swept body of d5-31 touches a collidable part (a graze when the centre line is outside)
--   INSIDE     a waypoint lies inside or under a solid (a vertical ray from 10 studs above hits a part whose top is more than 0.5 above the waypoint)
-- A box is { x0, z0, x1, z1 } in plan, y 0..6; the south row is the north row mirrored in z.
local MODE = "walk"
local SETS_TO_RUN = { 0, 3 }
local D = (_G :: any).D4Install
assert(D, "run d4-90-install first")
local PFS = game:GetService("PathfindingService")
local map = workspace.Map
local ff = map.FestivalField
local patches = map.Patches
local AGENT = { AgentRadius = 2, AgentHeight = 5, AgentCanJump = false, WaypointSpacing = 4 }
local BODY = Vector3.new(2, 5, 2)
local LIFT, Y0, Y1 = 0.6, 0, 6
local RAY_H = { 1.5, 3, 4.5 }
local TABLE_S = { 16.7, 15.8, 14.9, 19.4, 18.9, 18.4 }
local SPEED = 16
local feetY = 1.1
local CX = { -44, 0, 44 }
local GF = { Vector3.new(-44, feetY, -45), Vector3.new(0, feetY, -45), Vector3.new(44, feetY, -45), Vector3.new(-44, feetY, 45), Vector3.new(0, feetY, 45), Vector3.new(44, feetY, 45) }
local out = {}

-- ---------------------------------------------------------------- the candidate sets
local function mirrored(list: { { number } }): { { number } }
	local all = {}
	for _, b in list do
		table.insert(all, b)
	end
	for _, b in list do
		table.insert(all, { b[1], -b[4], b[3], -b[2] })
	end
	return all
end
local function add(l: { { number } }, more: { { number } }): { { number } }
	for _, b in more do
		table.insert(l, b)
	end
	return l
end
-- gate ends: from the fence's north face to z south, on each side of every gate, from the gate post's inner face to 1 stud past the lantern post
local function gateEnds(south: number): { { number } }
	local l = {}
	for _, cx in CX do
		table.insert(l, { cx + 6, -49, cx + 10, south })
		table.insert(l, { cx - 10, -49, cx - 6, south })
	end
	return l
end
-- slabs behind the front fences, inside the patch, from the gate's edge to the side fence, `depth` studs thick
local function slabs(depth: number): { { number } }
	local l = {}
	for _, cx in CX do
		table.insert(l, { cx + 6, -49 - depth, cx + 18, -49 })
		table.insert(l, { cx - 18, -49 - depth, cx - 6, -49 })
	end
	return l
end
local function corners(): { { number } } -- the outer corners at the two ends of the row
	return { { -65, -51, -61, -47 }, { 61, -51, 65, -47 } }
end
local SETS: { { name: string, boxes: { { number } } } } = {
	{ name = "0 none", boxes = {} },
	{ name = "1 gate ends to z -45.5 + slabs 3 + corners", boxes = add(add(mirrored(gateEnds(-45.5)), mirrored(slabs(3))), mirrored(corners())) },
	{ name = "2 gate ends to z -45.5 + corners (no slabs)", boxes = add(mirrored(gateEnds(-45.5)), mirrored(corners())) },
	{ name = "3 gate ends to z -45.5 + slabs 2 + corners", boxes = add(add(mirrored(gateEnds(-45.5)), mirrored(slabs(2))), mirrored(corners())) },
}

-- ---------------------------------------------------------------- helpers
local function goalOf(anchor: BasePart): Vector3
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { anchor }
	local hit = workspace:Raycast(anchor.Position + Vector3.new(0, 6, 0), Vector3.new(0, -12, 0), params)
	return if hit then hit.Position else anchor.Position
end
local function short(inst: Instance): string
	return (inst:GetFullName():gsub("^Workspace%.Map%.", ""))
end
local npcFolder = map.Hub:FindFirstChild("People")
local solids = RaycastParams.new()
solids.FilterType = Enum.RaycastFilterType.Exclude
solids.FilterDescendantsInstances = if npcFolder then { npcFolder } else {}
solids.RespectCanCollide = true
local function bodyHit(a: Vector3, b: Vector3): RaycastResult?
	local d = Vector3.new(b.X - a.X, 0, b.Z - a.Z)
	if d.Magnitude < 0.01 then
		return nil
	end
	local y = math.max(a.Y, b.Y) + LIFT + BODY.Y / 2
	return workspace:Blockcast(CFrame.new(a.X, y, a.Z), BODY, d, solids)
end
-- the longest chord of the leg's centre line inside one part, over the three ray heights: chord, the part, the entry point
local function chordOf(a: Vector3, b: Vector3): (number, Instance?, Vector3?)
	local d = Vector3.new(b.X - a.X, 0, b.Z - a.Z)
	local len = d.Magnitude
	if len < 0.01 then
		return 0, nil, nil
	end
	local best, who, at = 0, nil, nil
	for _, h in RAY_H do
		local y = math.max(a.Y, b.Y) + h
		local r1 = workspace:Raycast(Vector3.new(a.X, y, a.Z), d, solids)
		if r1 then
			local only = RaycastParams.new()
			only.FilterType = Enum.RaycastFilterType.Include
			only.FilterDescendantsInstances = { r1.Instance }
			only.RespectCanCollide = true
			local r2 = workspace:Raycast(Vector3.new(b.X, y, b.Z), -d, only)
			local exitAt = if r2 then len - r2.Distance else len
			local chord = math.max(exitAt - r1.Distance, 0)
			if chord > best then
				best, who, at = chord, r1.Instance, r1.Position
			end
		end
	end
	return best, who, at
end
local function insideSolid(p: Vector3): Instance?
	local r = workspace:Raycast(p + Vector3.new(0, 10, 0), Vector3.new(0, -10, 0), solids)
	if r and r.Position.Y > p.Y + 0.5 then
		return r.Instance
	end
	return nil
end
local tmp = Instance.new("Folder")
tmp.Name = "D5Temp"
tmp.Parent = workspace
local function buildUnion(boxes: { { number } }): BasePart?
	if #boxes == 0 then
		return nil
	end
	local ps = {}
	for i, b in boxes do
		local p = Instance.new("Part")
		p.Name = "TrailFenceBox" .. i
		p.Size = Vector3.new(b[3] - b[1], Y1 - Y0, b[4] - b[2])
		p.CFrame = CFrame.new((b[1] + b[3]) / 2, (Y0 + Y1) / 2, (b[2] + b[4]) / 2)
		p.Anchored = true
		p.Parent = tmp
		ps[i] = p
	end
	local first = table.remove(ps, 1) :: Part
	local u: BasePart = first
	if #ps > 0 then
		u = first:UnionAsync(ps, Enum.CollisionFidelity.PreciseConvexDecomposition, Enum.RenderFidelity.Precise)
		first:Destroy()
		for _, p in ps do
			p:Destroy()
		end
	end
	u.Name = "TrailFenceCandidate"
	u.Anchored = true
	u.Transparency = 1
	u.CanCollide = true
	u.CanQuery = true -- the candidate is queryable so the rays can see it; the shipped blockers are CanQuery false (d5-33: the navmesh respects them either way) and the proof chunk turns it on for its rays
	u.CanTouch = false
	u.CastShadow = false
	u.Parent = tmp
	if u:IsA("UnionOperation") then
		u.CollisionFidelity = Enum.CollisionFidelity.PreciseConvexDecomposition
	end
	task.wait()
	task.wait()
	return u
end

-- the route specs of the MODE: { label, from, to, ref (Test 4's reference length in studs or nil) }
local function specs(): { { any } }
	local list = {}
	local stall = goalOf(map.Hub.SeedStall.CustomerMark)
	local podium = goalOf(map.Hub.Podium.ViewMark)
	local beds = {}
	for n = 1, 6 do
		beds[n] = goalOf(ff.PrizeBeds["Bed" .. n].TendAnchor)
	end
	if MODE == "required" then
		for n = 1, 6 do
			local patch = patches["Patch" .. n]
			local arrival = patch.Gate.ArrivalPoint.Position
			local starts = { { "arrival", Vector3.new(arrival.X, feetY, arrival.Z) }, { "gate", GF[n] } }
			for s = 1, 5 do
				local a = patch["Slot" .. s].PromptAnchor
				table.insert(starts, { "slot" .. s, Vector3.new(a.Position.X, feetY, a.Position.Z) })
			end
			for _, st in starts do
				for _, g in { { "bed", beds[n] }, { "stall", stall }, { "podium", podium } } do
					local ref = nil
					if g[1] == "bed" and (st[1] == "gate" or st[1] == "arrival") then
						local tableLen = TABLE_S[n] * SPEED
						ref = if st[1] == "gate" then tableLen else tableLen + (Vector3.new(GF[n].X, 0, GF[n].Z) - Vector3.new(arrival.X, 0, arrival.Z)).Magnitude
					end
					table.insert(list, { `P{n} {st[1]}->{g[1]}`, st[2], g[2], ref })
				end
			end
		end
	else
		for _, r in { { -39.3, -55.3 }, { -15, -43.7 }, { -36.8, -47 }, { 6.96, -47.03 }, { 50.97, -47.06 }, { 17.2, -50 }, { 4, -46 } } do
			local from = Vector3.new(r[1], feetY, r[2])
			for _, g in { { "bed1", beds[1] }, { "stall", stall }, { "podium", podium } } do
				table.insert(list, { string.format("reported (%.2f, %.2f)->%s", r[1], r[2], g[1]), from, g[2], nil })
			end
		end
		for x = -100, 92, 12 do
			for _, z in { -46, -41.5 } do
				for _, g in { { "bed1", beds[1] }, { "bed3", beds[3] }, { "stall", stall }, { "podium", podium } } do
					table.insert(list, { string.format("north walk (%d, %.1f)->%s", x, z, g[1]), Vector3.new(x, feetY, z), g[2], nil })
				end
				for _, g in { { "bed4", beds[4] }, { "bed6", beds[6] }, { "stall", stall }, { "podium", podium } } do
					table.insert(list, { string.format("south walk (%d, %.1f)->%s", x, -z, g[1]), Vector3.new(x, feetY, -z), g[2], nil })
				end
			end
		end
	end
	return list
end
local function computeRoutes(list: { { any } })
	local routes, fails = {}, 0
	for _, sp in list do
		local path = PFS:CreatePath(AGENT)
		local ok = pcall(function()
			path:ComputeAsync(sp[2], sp[3])
		end)
		if ok and path.Status == Enum.PathStatus.Success then
			local pts, len = {}, 0
			for _, w in path:GetWaypoints() do
				if #pts > 0 then
					len += (w.Position - pts[#pts]).Magnitude
				end
				table.insert(pts, w.Position)
			end
			table.insert(routes, { label = sp[1], pts = pts, len = len, ratio = if sp[4] then len / sp[4] else nil })
		else
			fails += 1
			table.insert(out, `  {sp[1]}: {if ok then tostring(path.Status) else "error"}`)
		end
	end
	return routes, fails
end
local function isBlocker(inst: Instance): boolean
	return string.sub(inst.Name, 1, 10) == "TrailFence"
end
local function inField(inst: Instance): boolean
	return string.sub(short(inst), 1, 13) == "FestivalField"
end

local ok, err = pcall(function()
	table.insert(out, D.dress("open"):split("\n")[1])
	task.wait()
	local list = specs()
	table.insert(out, `MODE {MODE}: {#list} routes asked`)
	for _, idx in SETS_TO_RUN do
		local set = SETS[idx + 1]
		local t0 = os.clock()
		local u = buildUnion(set.boxes)
		local routes, fails = computeRoutes(list)
		local legs, total, worst, inside = 0, 0, 0, 0
		-- counters: region "pa" patches and hub, "fi" field
		local cnt = { pa = { cross = 0, nick = 0, bodyReal = 0, bodyBlock = 0, crossBlock = 0 }, fi = { cross = 0, nick = 0, bodyReal = 0 } }
		local crossGroups: { [string]: { count: number, first: string } } = {}
		local bodyGroups: { [string]: { count: number, first: string } } = {}
		local insideGroups: { [string]: number } = {}
		for _, rt in routes do
			total += rt.len
			if rt.ratio then
				worst = math.max(worst, rt.ratio)
			end
			for i, p in rt.pts do
				local who = insideSolid(p)
				if who then
					inside += 1
					local k = short(who)
					insideGroups[k] = (insideGroups[k] or 0) + 1
				end
				if i < #rt.pts then
					legs += 1
					local a, b = p, rt.pts[i + 1]
					local chord, part, at = chordOf(a, b)
					if part then
						local r = if inField(part) then cnt.fi else cnt.pa
						if chord >= 0.5 then
							r.cross += 1
							if isBlocker(part) then
								cnt.pa.crossBlock += 1
							end
							local key = string.format("%s @ (%.1f, %.1f)", short(part), math.floor((at :: Vector3).X * 2 + 0.5) / 2, math.floor((at :: Vector3).Z * 2 + 0.5) / 2)
							local g = crossGroups[key] or { count = 0, first = "" }
							crossGroups[key] = g
							g.count += 1
							if g.first == "" then
								g.first = string.format("%s leg %d (%.1f, %.1f) -> (%.1f, %.1f) chord %.2f", rt.label, i, a.X, a.Z, b.X, b.Z, chord)
							end
						elseif chord >= 0.05 then
							r.nick += 1
						end
					end
					local hit = bodyHit(a, b)
					if hit then
						if inField(hit.Instance) then
							cnt.fi.bodyReal += 1
						elseif isBlocker(hit.Instance) then
							cnt.pa.bodyBlock += 1
						else
							cnt.pa.bodyReal += 1
							local key = string.format("%s @ (%.1f, %.1f)", short(hit.Instance), math.floor(hit.Position.X * 2 + 0.5) / 2, math.floor(hit.Position.Z * 2 + 0.5) / 2)
							local g = bodyGroups[key] or { count = 0, first = "" }
							bodyGroups[key] = g
							g.count += 1
							if g.first == "" then
								g.first = string.format("%s leg %d (%.1f, %.1f) -> (%.1f, %.1f)", rt.label, i, a.X, a.Z, b.X, b.Z)
							end
						end
					end
				end
			end
		end
		table.insert(out, string.format("SET %s: %d boxes%s; %d routes Success, %d failed; %d legs", set.name, #set.boxes, if u then string.format(" (union %s, %.1f x %.1f x %.1f)", u.ClassName, u.Size.X, u.Size.Y, u.Size.Z) else "", #routes, fails, legs))
		table.insert(out, string.format("   CROSSINGS (centre line inside a solid, chord 0.5+): patches and hub %d (into the blocker %d); field %d. NICKS (0.05..0.5): patches and hub %d, field %d", cnt.pa.cross, cnt.pa.crossBlock, cnt.fi.cross, cnt.pa.nick, cnt.fi.nick))
		table.insert(out, string.format("   BODY HITS (2 x 5 x 2): real patch and hub parts %d, the blocker %d, field %d; WAYPOINTS inside or under a solid: %d; Test 4 worst ratio %.3f; total route length %.0f; %.1f s", cnt.pa.bodyReal, cnt.pa.bodyBlock, cnt.fi.bodyReal, inside, worst, total, os.clock() - t0))
		local function top(groups: { [string]: { count: number, first: string } }, label: string, n: number)
			local keys = {}
			for k in groups do
				table.insert(keys, k)
			end
			table.sort(keys, function(x, y)
				return groups[x].count > groups[y].count
			end)
			for i, k in keys do
				if i <= n then
					table.insert(out, string.format("   %s %s x%d | %s", label, k, groups[k].count, groups[k].first))
				end
			end
		end
		top(crossGroups, "CROSS", 16)
		top(bodyGroups, "BODY", 8)
		local ik = {}
		for k, v in insideGroups do
			table.insert(ik, `{k} x{v}`)
		end
		table.sort(ik)
		if #ik > 0 then
			table.insert(out, "   INSIDE: " .. table.concat(ik, " | "))
		end
		if u then
			u:Destroy()
		end
	end
end)
tmp:Destroy()
if not ok then
	table.insert(out, "ERROR: " .. tostring(err))
end
table.insert(out, D.dress("preopen"):split("\n")[1] .. "; Workspace.D5Temp left: " .. tostring(workspace:FindFirstChild("D5Temp") ~= nil))
return table.concat(out, "\n")
