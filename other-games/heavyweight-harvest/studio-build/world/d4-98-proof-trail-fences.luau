assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-98-proof-trail-fences.luau (world-builder, giant-pumpkin v2 drop 4 follow-up 125; Edit via execute_luau; needs _G.D4Install, which d4-90-install.luau leaves)
-- The proof of decision 25 on the REAL blockers (d4-94): the swept-body segment test of d5-31 on every route the game's Trail draws, before and after, in the open dressing, with the Trail's own agent
-- (radius 2, height 5, no jump, spacing 4). The field is left pre-opening. Run once per MODE (this file is saved with MODE "required"; d4-98b and d4-98c differ in the MODE line only):
--   "required"  the GM's 126 routes: each patch's ArrivalPoint, gate front and five Slot PromptAnchors (6 x 7 = 42 starts, feet y 1.1) to that patch's own Prize bed TendAnchor, Hub.SeedStall.CustomerMark and
--               Hub.Podium.ViewMark (the three goals as the Trail's goalOf puts them: a ray down from the anchor), plus Test 4's ratios (path length against the Connection Point table x 16 studs/s, limit 1.10)
--   "walk"      the Trail re-plans as the character walks: the seven points report 122 names, and a lattice on the North Walk (x -99..93 every 12, z -44.5 and -41.5) and the South Walk mirrored
--   "interior"  starts inside the three north patches (x cx-15..cx+15 every 6, z -53..-94 in 8 rows) to their own bed and the Seed Stall
-- BEFORE = the three blockers' CanCollide false (restored to true at the end, asserted), AFTER = as built. Both are measured by the same code:
--   CROSSING  the leg's centre line passes through a collidable part: rays along the leg at 1.5, 3 and 4.5 studs above its higher waypoint, the NPC rigs excluded; the chord inside one part (entry to exit) of 0.5 stud or more
--   DEEP      a crossing of a blocker whose centre line comes 0.5 stud or more inside a blocker face (the planner's own fuzz at a face it hugs is 0.1-0.5 stud, d5-39 / d5-41)
--   BODY      a 2 x 5 x 2 body Blockcast (RespectCanCollide, NPC rigs excluded, level at the higher waypoint + 0.6) along the leg touches a collidable part; split into real parts, a blocker, and the field
--   INSIDE    a waypoint under or inside a solid
-- Edit-mode queries see CanQuery false parts (d5-47), so the blockers are seen by every ray and cast here; the chunk asserts it first.
local MODE = "required"
local D = (_G :: any).D4Install
assert(D, "run d4-90-install first")
local PFS = game:GetService("PathfindingService")
local map = workspace.Map
local ff = map.FestivalField
local patches = map.Patches
local blockers = { map.FairPaths.TrailFence_North, map.FairPaths.TrailFence_South, ff.TrailFence_PrizeBoardPost }
local AGENT = { AgentRadius = 2, AgentHeight = 5, AgentCanJump = false, WaypointSpacing = 4 }
local BODY = Vector3.new(2, 5, 2)
local LIFT = 0.6
local RAY_H = { 1.5, 3, 4.5 }
local TABLE_S = { 16.7, 15.8, 14.9, 19.4, 18.9, 18.4 }
local SPEED = 16
local feetY = 1.1
local CX = { -44, 0, 44 }
local GF = { Vector3.new(-44, feetY, -45), Vector3.new(0, feetY, -45), Vector3.new(44, feetY, -45), Vector3.new(-44, feetY, 45), Vector3.new(0, feetY, 45), Vector3.new(44, feetY, 45) }
local out = {}

-- the plan boxes of d4-94, for the depth measure
local rects: { { number } } = {}
for _, cx in CX do
	table.insert(rects, { cx + 6, -49, cx + 10, -45.5 })
	table.insert(rects, { cx - 10, -49, cx - 6, -45.5 })
	table.insert(rects, { cx + 6, -51, cx + 18, -49 })
	table.insert(rects, { cx - 18, -51, cx - 6, -49 })
end
table.insert(rects, { -65, -51, -61, -47 })
table.insert(rects, { 61, -51, 65, -47 })
for i = #rects, 1, -1 do
	local b = rects[i]
	table.insert(rects, { b[1], -b[4], b[3], -b[2] })
end
table.insert(rects, { 98.25, -122.5, 101.25, -119.5 })
local function inRects(x: number, z: number): boolean
	for _, b in rects do
		if x >= b[1] and x <= b[3] and z >= b[2] and z <= b[4] then
			return true
		end
	end
	return false
end
local function run(x: number, z: number, dx: number, dz: number): number
	local d = 0
	while d < 3 do
		d += 0.1
		if not inRects(x + dx * d, z + dz * d) then
			return d
		end
	end
	return 3
end
local function depthAt(x: number, z: number): number
	if not inRects(x, z) then
		return 0
	end
	return math.min(run(x, z, 1, 0), run(x, z, -1, 0), run(x, z, 0, 1), run(x, z, 0, -1))
end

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
local function isBlocker(inst: Instance): boolean
	return string.sub(inst.Name, 1, 10) == "TrailFence"
end
local function inField(inst: Instance): boolean
	return string.sub(short(inst), 1, 13) == "FestivalField"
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
local function computeRoutes(list: { { any } }, failsOut: { string })
	local routes = {}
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
			table.insert(failsOut, `{sp[1]} {if ok then tostring(path.Status) else "error"}`)
		end
	end
	return routes
end
local KEY = { ["P1 slot1->bed"] = true, ["reported (-39.30, -55.30)->bed1"] = true }
local function evaluate(state: string, list: { { any } })
	local t0 = os.clock()
	local fails: { string } = {}
	local routes = computeRoutes(list, fails)
	local legs, total, worst, inside = 0, 0, 0, 0
	local cnt = { pa = { cross = 0, nick = 0, bodyReal = 0, bodyBlock = 0, crossBlock = 0, deep = 0 }, fi = { cross = 0, nick = 0, bodyReal = 0 } }
	local crossGroups: { [string]: { count: number, first: string } } = {}
	local bodyGroups: { [string]: { count: number, first: string } } = {}
	local ratios, keyLines = {}, {}
	for _, rt in routes do
		total += rt.len
		if rt.ratio then
			worst = math.max(worst, rt.ratio)
			table.insert(ratios, string.format("%s %.3f", rt.label, rt.ratio))
		end
		local longest, longAt = 0, ""
		for i, p in rt.pts do
			if insideSolid(p) then
				inside += 1
			end
			if i < #rt.pts then
				legs += 1
				local a, b = p, rt.pts[i + 1]
				local legLen = Vector3.new(b.X - a.X, 0, b.Z - a.Z).Magnitude
				if legLen > longest then
					longest, longAt = legLen, string.format("(%.1f, %.1f) -> (%.1f, %.1f)", a.X, a.Z, b.X, b.Z)
				end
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
								deepest = math.max(deepest, depthAt(q.X, q.Z))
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
		if KEY[rt.label] then
			table.insert(keyLines, string.format("   KEY ROUTE %s: %d waypoints, %.1f studs, longest straight leg %.1f studs %s", rt.label, #rt.pts, rt.len, longest, longAt))
		end
	end
	table.insert(out, string.format("%s: %d routes Success, %d failed; %d legs; %.1f s", state, #routes, #fails, legs, os.clock() - t0))
	table.insert(out, string.format("   CROSSINGS (centre line inside a solid, chord 0.5+): patches and hub %d (into a blocker %d, of them DEEP %d); field %d. NICKS (0.05..0.5): patches and hub %d, field %d", cnt.pa.cross, cnt.pa.crossBlock, cnt.pa.deep, cnt.fi.cross, cnt.pa.nick, cnt.fi.nick))
	table.insert(out, string.format("   BODY HITS (2 x 5 x 2): real patch and hub parts %d, a blocker %d, field %d; WAYPOINTS inside or under a solid %d; total route length %.0f; Test 4 worst ratio %.3f", cnt.pa.bodyReal, cnt.pa.bodyBlock, cnt.fi.bodyReal, inside, total, worst))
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
	top(bodyGroups, "BODY", 6)
	for _, l in keyLines do
		table.insert(out, l)
	end
	if #ratios > 0 then
		table.insert(out, "   TEST 4 ratios: " .. table.concat(ratios, "; "))
	end
	if #fails > 0 then
		table.insert(out, `   failed routes ({#fails}): ` .. table.concat(fails, "; "):sub(1, 700))
	end
end

local function setBlockers(on: boolean)
	for _, b in blockers do
		b.CanCollide = on
	end
	task.wait()
	task.wait()
	task.wait()
	for _, b in blockers do
		assert(b.CanCollide == on, b.Name .. " CanCollide did not take")
	end
end
-- the blockers as built (d4-94)
for _, b in blockers do
	assert(b.CanCollide and not b.CanQuery and b.Anchored and b.Transparency == 1 and #game:GetService("CollectionService"):GetTags(b) == 0, b.Name .. " is not as d4-94 built it")
end
local selfTest = workspace:Raycast(Vector3.new(8, 3, -44), Vector3.new(0, 0, -10), solids)
assert(selfTest and selfTest.Instance == blockers[1], "a ray must hit TrailFence_North at its south face (Edit-mode queries see CanQuery false parts)")
table.insert(out, string.format("self-test: a ray from (8, 3, -44) toward -z hits %s at z %.2f", selfTest.Instance.Name, selfTest.Position.Z))

local ok, err = pcall(function()
	table.insert(out, D.dress("open"):split("\n")[1])
	task.wait()
	local list = specs()
	table.insert(out, `MODE {MODE}: {#list} routes asked`)
	setBlockers(false)
	evaluate("BEFORE (blockers off)", list)
	setBlockers(true)
	evaluate("AFTER (blockers as built)", list)
end)
for _, b in blockers do
	b.CanCollide = true
end
task.wait()
if not ok then
	table.insert(out, "ERROR: " .. tostring(err))
end
for _, b in blockers do
	assert(b.CanCollide and not b.CanQuery, b.Name .. " not restored")
end
table.insert(out, D.dress("preopen"):split("\n")[1] .. "; blockers restored (CanCollide true, CanQuery false); Workspace.D5Temp left: " .. tostring(workspace:FindFirstChild("D5Temp") ~= nil))
return table.concat(out, "\n")
