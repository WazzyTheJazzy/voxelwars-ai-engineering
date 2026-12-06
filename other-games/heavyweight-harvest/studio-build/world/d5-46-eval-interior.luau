assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d5-46-eval-interior.luau (d5-44 with MODE "interior": starts INSIDE the three north patches, on a lattice of x cx-15..cx+15 every 6 and z -53..-94 (8 rows), to the patch's own bed and the Seed Stall; sets A and C) (world-builder, giant-pumpkin v2 drop 4 follow-up 125, trail fences; Edit. READ ONLY apart from the dressing it switches ("open" while it measures, "preopen" put back) and the temporary Parts of ONE candidate
-- in Workspace.D5Temp at a time, destroyed before the next; needs _G.D4Install). d5-38 plus:
--   * GUARDS: extra plain boxes (y 0..6) outside the patch rows, built as separate Parts named TrailFenceGuard<n> - candidates for the one crossing set B leaves in the 126 required routes, the 14 legs that clip the south post
--     of FestivalField.PrizeRaceBoard.Posts at (99.25..100.25, -121.5..-120.5)
--   * DEEP crossings of a blocker: a leg whose centre line comes 0.5 stud or more inside a blocker face (axis distance, sampled every 0.1 stud along the chord; the planner's own fuzz is 0.1-0.5 stud, d5-39 and d5-41)
-- MODE "required" = the 126 routes of d5-31; MODE "walk" = d5-39's walk family. A box is { x0, z0, x1, z1 } in plan, y 0..6.
local MODE = "interior"
local SETS_TO_RUN = { 1, 3 }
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
local function gateEnds(south: number): { { number } }
	local l = {}
	for _, cx in CX do
		table.insert(l, { cx + 6, -49, cx + 10, south })
		table.insert(l, { cx - 10, -49, cx - 6, south })
	end
	return l
end
local function slabs(depth: number): { { number } }
	local l = {}
	for _, cx in CX do
		table.insert(l, { cx + 6, -49 - depth, cx + 18, -49 })
		table.insert(l, { cx - 18, -49 - depth, cx - 6, -49 })
	end
	return l
end
local function corners(): { { number } }
	return { { -65, -51, -61, -47 }, { 61, -51, 65, -47 } }
end
local function s3(): { { number } }
	return add(add(mirrored(gateEnds(-45.5)), mirrored(slabs(2))), mirrored(corners()))
end
local SETS: { { name: string, boxes: { { number } }, guards: { { number } } } } = {
	{ name = "A none", boxes = {}, guards = {} },
	{ name = "B patch blockers (gate ends to z -45.5, slabs 2, corners)", boxes = s3(), guards = {} },
	{ name = "C set B + guard x 98.25..101.25, z -122.5..-119.5 (1 stud round the Prize board's south post)", boxes = s3(), guards = { { 98.25, -122.5, 101.25, -119.5 } } },
	{ name = "D set B + guard x 98.75..100.75, z -122..-120 (0.5 stud round the post)", boxes = s3(), guards = { { 98.75, -122, 100.75, -120 } } },
	{ name = "E set B + guard x 98.25..102.25, z -123..-119.5 (more to the east, where the legs come from)", boxes = s3(), guards = { { 98.25, -123, 102.25, -119.5 } } },
}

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
-- depth of a plan point inside the union of rectangles: the shortest axis run to the outside (0 when outside)
local function inRects(x: number, z: number, rects: { { number } }): boolean
	for _, b in rects do
		if x >= b[1] and x <= b[3] and z >= b[2] and z <= b[4] then
			return true
		end
	end
	return false
end
local function run(x: number, z: number, dx: number, dz: number, rects: { { number } }): number
	local d = 0
	while d < 3 do
		d += 0.1
		if not inRects(x + dx * d, z + dz * d, rects) then
			return d
		end
	end
	return 3
end
local function depthAt(x: number, z: number, rects: { { number } }): number
	if not inRects(x, z, rects) then
		return 0
	end
	return math.min(run(x, z, 1, 0, rects), run(x, z, -1, 0, rects), run(x, z, 0, 1, rects), run(x, z, 0, -1, rects))
end
local tmp = Instance.new("Folder")
tmp.Name = "D5Temp"
tmp.Parent = workspace
local function makeBox(name: string, b: { number }): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = Vector3.new(b[3] - b[1], Y1 - Y0, b[4] - b[2])
	p.CFrame = CFrame.new((b[1] + b[3]) / 2, (Y0 + Y1) / 2, (b[2] + b[4]) / 2)
	p.Anchored = true
	p.Transparency = 1
	p.CanCollide = true
	p.CanQuery = true
	p.CanTouch = false
	p.CastShadow = false
	p.Parent = tmp
	return p
end
local function buildCandidate(boxes: { { number } }, guards: { { number } })
	local made = {}
	if #boxes > 0 then
		local ps = {}
		for i, b in boxes do
			ps[i] = makeBox("TrailFenceBox" .. i, b)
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
		u.CanQuery = true
		u.CanTouch = false
		u.CastShadow = false
		u.Parent = tmp
		if u:IsA("UnionOperation") then
			u.CollisionFidelity = Enum.CollisionFidelity.PreciseConvexDecomposition
		end
		table.insert(made, u)
	end
	for i, g in guards do
		table.insert(made, makeBox("TrailFenceGuard" .. i, g))
	end
	task.wait()
	task.wait()
	return made
end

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
	elseif MODE == "interior" then
		for n = 1, 3 do
			local cx = CX[n]
			for _, dx in { -15, -9, -3, 3, 9, 15 } do
				for _, z in { -53, -58, -64, -70, -76, -82, -88, -94 } do
					for _, g in { { "bed", beds[n] }, { "stall", stall } } do
						table.insert(list, { string.format("P%d interior (%d, %d)->%s", n, cx + dx, z, g[1]), Vector3.new(cx + dx, feetY, z), g[2], nil })
					end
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
		for x = -99, 93, 12 do
			for _, z in { -44.5, -41.5 } do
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
		local set = SETS[idx]
		local rects = {}
		for _, b in set.boxes do
			table.insert(rects, b)
		end
		for _, g in set.guards do
			table.insert(rects, g)
		end
		local t0 = os.clock()
		local made = buildCandidate(set.boxes, set.guards)
		local routes, fails = computeRoutes(list)
		local legs, total, worst, inside = 0, 0, 0, 0
		local cnt = { pa = { cross = 0, nick = 0, bodyReal = 0, bodyBlock = 0, crossBlock = 0, deep = 0 }, fi = { cross = 0, nick = 0, bodyReal = 0 } }
		local crossGroups: { [string]: { count: number, first: string } } = {}
		local bodyGroups: { [string]: { count: number, first: string } } = {}
		local ratios = {}
		for _, rt in routes do
			total += rt.len
			if rt.ratio then
				worst = math.max(worst, rt.ratio)
			end
			for i, p in rt.pts do
				if insideSolid(p) then
					inside += 1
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
								local dir = Vector3.new(b.X - a.X, 0, b.Z - a.Z).Unit
								local deepest, t = 0, 0
								while t <= chord do
									local q = (at :: Vector3) + dir * t
									deepest = math.max(deepest, depthAt(q.X, q.Z, rects))
									t += 0.1
								end
								if deepest >= 0.5 then
									cnt.pa.deep += 1
								end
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
			if rt.ratio then
				table.insert(ratios, string.format("%s %.3f", rt.label, rt.ratio))
			end
		end
		table.insert(out, string.format("SET %s: %d boxes + %d guards; %d routes Success, %d failed; %d legs", set.name, #set.boxes, #set.guards, #routes, fails, legs))
		table.insert(out, string.format("   CROSSINGS (centre line inside a solid, chord 0.5+): patches and hub %d (into a blocker %d, of them DEEP 0.5+ %d); field %d. NICKS: patches and hub %d, field %d", cnt.pa.cross, cnt.pa.crossBlock, cnt.pa.deep, cnt.fi.cross, cnt.pa.nick, cnt.fi.nick))
		table.insert(out, string.format("   BODY HITS (2 x 5 x 2): real patch and hub parts %d, a blocker %d, field %d; WAYPOINTS inside or under a solid: %d; Test 4 worst ratio %.3f; total route length %.0f; %.1f s", cnt.pa.bodyReal, cnt.pa.bodyBlock, cnt.fi.bodyReal, inside, worst, total, os.clock() - t0))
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
		top(crossGroups, "CROSS", 12)
		top(bodyGroups, "BODY", 8)
		if MODE == "required" then
			table.insert(out, "   TEST 4 ratios: " .. table.concat(ratios, "; "))
		end
		for _, m in made do
			m:Destroy()
		end
	end
end)
tmp:Destroy()
if not ok then
	table.insert(out, "ERROR: " .. tostring(err))
end
table.insert(out, D.dress("preopen"):split("\n")[1] .. "; Workspace.D5Temp left: " .. tostring(workspace:FindFirstChild("D5Temp") ~= nil))
return table.concat(out, "\n")
