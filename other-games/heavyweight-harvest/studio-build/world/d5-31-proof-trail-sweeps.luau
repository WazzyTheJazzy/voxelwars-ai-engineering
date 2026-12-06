assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d5-31-proof-trail-sweeps.luau (world-builder, giant-pumpkin v2 drop 4 follow-up 125, trail fences; Edit. READ ONLY apart from (1) the dressing it switches: "open" while it measures, "preopen" put back at the end,
-- and (2) the CanQuery of the Patches.TrailFence_* blockers (when they exist), which it turns on for its blocker pass and puts back; needs _G.D4Install, which running d4-90-install.luau (MODE "status") leaves)
-- Every route the game's Trail can draw from a patch, with the Trail's own agent (Client.Trail AGENT: radius 2, height 5, AgentCanJump false, WaypointSpacing 4) in the open dressing:
--   starts  per patch (6): its ArrivalPoint, its gate front, its five Slot PromptAnchors = 7, the point under each at feet height 1.1 (the gate fronts are d4-65's (+-44 or 0, 1.1, -+45))  -> 42 starts
--   goals   what Client.Trail.goalOf makes of the target (a raycast 12 studs down from 6 above it): that patch's own Prize bed TendAnchor (Bed n = Patch n), Hub.SeedStall.CustomerMark, Hub.Podium.ViewMark -> 3 goals
--   = 126 routes. Each leg (consecutive waypoints) is swept with a 2 x 5 x 2 body (workspace:Blockcast, RespectCanCollide true, the NPC rigs under Hub.People excluded as characters), level at the leg's higher
--   waypoint plus 0.6, so a floor curb never hits and a fence, post, hedge or wall does. A leg the sweep hits "crosses a solid"; hits are grouped by the part. (Blockcast ignores CanQuery false parts, so the
--   TrailFence_* blockers are swept in a second pass with their CanQuery on, to prove no leg crosses them either.)
--   Test 4 (the playtester's): the 12 gate-front and ArrivalPoint routes to the patch's own bed must stay within 110% of the Connection Point table (16.7, 15.8, 14.9, 19.4, 18.9, 18.4 s at 16 studs/s
--   from each gate front; an ArrivalPoint start adds the straight flat run to the gate front), as d4-65 computes them.
-- FROM, TO is the range of patches (the whole 1..6 is one run).
local FROM, TO = 1, 6
local D = (_G :: any).D4Install
assert(D, "run d4-90-install first (its default MODE status leaves _G.D4Install)")
local PFS = game:GetService("PathfindingService")
local map = workspace.Map
local ff = map.FestivalField
local patches = map.Patches
local AGENT = { AgentRadius = 2, AgentHeight = 5, AgentCanJump = false, WaypointSpacing = 4 }
local BODY = Vector3.new(2, 5, 2)
local LIFT = 0.6
local TABLE_S = { 16.7, 15.8, 14.9, 19.4, 18.9, 18.4 }
local SPEED = 16
local feetY = 1.1
local GF = { Vector3.new(-44, feetY, -45), Vector3.new(0, feetY, -45), Vector3.new(44, feetY, -45), Vector3.new(-44, feetY, 45), Vector3.new(0, feetY, 45), Vector3.new(44, feetY, 45) }
local out = {}
local t00 = os.clock()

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
local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

local solids = RaycastParams.new()
solids.FilterType = Enum.RaycastFilterType.Exclude
local npcFolder = map.Hub:FindFirstChild("People")
solids.FilterDescendantsInstances = if npcFolder then { npcFolder } else {}
solids.RespectCanCollide = true

local function sweep(a: Vector3, b: Vector3, params: RaycastParams): RaycastResult?
	local d = Vector3.new(b.X - a.X, 0, b.Z - a.Z)
	if d.Magnitude < 0.01 then
		return nil
	end
	local y = math.max(a.Y, b.Y) + LIFT + BODY.Y / 2
	return workspace:Blockcast(CFrame.new(a.X, y, a.Z), BODY, d, params)
end

local blockers: { BasePart } = {}
for _, c in patches:GetChildren() do
	if c:IsA("BasePart") and string.sub(c.Name, 1, 10) == "TrailFence" then
		table.insert(blockers, c)
	end
end
table.insert(out, `blockers present: {#blockers} ({#blockers} part(s) under Patches named TrailFence*)`)

local ok, err = pcall(function()
	table.insert(out, D.dress("open"):split("\n")[1])
	task.wait()
	local stall = goalOf(map.Hub.SeedStall.CustomerMark)
	local podium = goalOf(map.Hub.Podium.ViewMark)
	local routes = {}
	local statuses: { [string]: number } = {}
	local t4, t4over, t4worst = {}, 0, 0
	for n = FROM, TO do
		local patch = patches["Patch" .. n]
		local bed = goalOf(ff.PrizeBeds["Bed" .. n].TendAnchor)
		local arrival = patch.Gate.ArrivalPoint.Position
		local starts = { { "arrival", Vector3.new(arrival.X, feetY, arrival.Z) }, { "gate", GF[n] } }
		for s = 1, 5 do
			local a = patch["Slot" .. s].PromptAnchor
			table.insert(starts, { "slot" .. s, Vector3.new(a.Position.X, feetY, a.Position.Z) })
		end
		local goals = { { "bed", bed }, { "stall", stall }, { "podium", podium } }
		for _, st in starts do
			for _, g in goals do
				local path = PFS:CreatePath(AGENT)
				local okc = pcall(function()
					path:ComputeAsync(st[2], g[2])
				end)
				local status = if okc then (tostring(path.Status):gsub("^Enum%.PathStatus%.", "")) else "error"
				statuses[status] = (statuses[status] or 0) + 1
				local label = `P{n} {st[1]}->{g[1]}`
				if okc and path.Status == Enum.PathStatus.Success then
					local pts, len = {}, 0
					for _, w in path:GetWaypoints() do
						if #pts > 0 then
							len += (w.Position - pts[#pts]).Magnitude
						end
						table.insert(pts, w.Position)
					end
					table.insert(routes, { label = label, pts = pts, n = n, len = len })
					if g[1] == "bed" and (st[1] == "gate" or st[1] == "arrival") then
						local tableLen = TABLE_S[n] * SPEED
						local ref = if st[1] == "gate" then tableLen else tableLen + (flat(GF[n]) - Vector3.new(arrival.X, 0, arrival.Z)).Magnitude
						local ratio = len / ref
						t4worst = math.max(t4worst, ratio)
						if ratio > 1.10 then
							t4over += 1
						end
						table.insert(t4, string.format("%s %.1f studs vs %.1f (%.1f s) = %.3f", label, len, ref, ref / SPEED, ratio))
					end
				else
					table.insert(out, `  {label}: {status}`)
				end
			end
		end
	end
	local stat = {}
	for k, v in statuses do
		table.insert(stat, `{k}={v}`)
	end
	table.sort(stat)
	table.insert(out, string.format("routes asked %d (patches %d..%d x 7 starts x 3 goals); statuses: %s", (TO - FROM + 1) * 21, FROM, TO, table.concat(stat, " ")))

	-- pass 1: the solids as shipped (CanQuery as it stands)
	local legs, longest, crossed = 0, 0, 0
	local groups: { [string]: { count: number, routes: { [string]: boolean }, first: string } } = {}
	local perPatch: { [number]: { routes: number, hit: number } } = {}
	for _, rt in routes do
		local pp = perPatch[rt.n] or { routes = 0, hit = 0 }
		perPatch[rt.n] = pp
		pp.routes += 1
		local anyHit = false
		for i = 1, #rt.pts - 1 do
			local a, b = rt.pts[i], rt.pts[i + 1]
			legs += 1
			longest = math.max(longest, (b - a).Magnitude)
			local hit = sweep(a, b, solids)
			if hit then
				crossed += 1
				anyHit = true
				local key = short(hit.Instance)
				local g = groups[key] or { count = 0, routes = {}, first = "" }
				groups[key] = g
				g.count += 1
				g.routes[rt.label] = true
				if g.first == "" then
					g.first = string.format("%s leg %d (%.1f, %.1f) -> (%.1f, %.1f) hits at (%.1f, %.1f, %.1f)", rt.label, i, a.X, a.Z, b.X, b.Z, hit.Position.X, hit.Position.Y, hit.Position.Z)
				end
			end
		end
		if anyHit then
			pp.hit += 1
		end
	end
	local pl = {}
	for n = FROM, TO do
		local pp = perPatch[n]
		if pp then
			table.insert(pl, `P{n} {pp.hit}/{pp.routes}`)
		end
	end
	table.insert(out, string.format("PASS 1 solids as shipped: %d routes, %d legs (longest %.1f studs), legs crossing a solid: %d, routes with a crossing: %s", #routes, legs, longest, crossed, table.concat(pl, ", ")))
	local keys = {}
	for k in groups do
		table.insert(keys, k)
	end
	table.sort(keys, function(x, y)
		return groups[x].count > groups[y].count
	end)
	for _, k in keys do
		local g = groups[k]
		local rl = {}
		for l in g.routes do
			table.insert(rl, l)
		end
		table.sort(rl)
		table.insert(out, string.format("  %s x%d in %d route(s) | first: %s | routes: %s", k, g.count, #rl, g.first, table.concat(rl, ", "):sub(1, 160)))
	end

	-- pass 2: the blockers themselves (CanQuery on for the sweep, put back)
	if #blockers > 0 then
		local before = {}
		for _, b in blockers do
			before[b] = b.CanQuery
			b.CanQuery = true
		end
		local bp = RaycastParams.new()
		bp.FilterType = Enum.RaycastFilterType.Include
		bp.FilterDescendantsInstances = blockers
		bp.RespectCanCollide = true
		local crossedB, groupsB = 0, {}
		for _, rt in routes do
			for i = 1, #rt.pts - 1 do
				local hit = sweep(rt.pts[i], rt.pts[i + 1], bp)
				if hit then
					crossedB += 1
					local key = short(hit.Instance)
					groupsB[key] = (groupsB[key] or 0) + 1
				end
			end
		end
		for b, v in before do
			b.CanQuery = v
		end
		local kb = {}
		for k, v in groupsB do
			table.insert(kb, `{k} x{v}`)
		end
		table.sort(kb)
		table.insert(out, string.format("PASS 2 blockers (CanQuery on for this pass, put back): legs crossing a blocker: %d %s", crossedB, table.concat(kb, " | ")))
	end

	table.sort(t4)
	table.insert(out, string.format("TEST 4 (12 routes to the own bed): worst ratio %.3f, over 1.10: %d", t4worst, t4over))
	for _, l in t4 do
		table.insert(out, "  " .. l)
	end
end)
if not ok then
	table.insert(out, "ERROR: " .. tostring(err))
end
table.insert(out, D.dress("preopen"):split("\n")[1] .. string.format(" (took %.1f s)", os.clock() - t00))
return table.concat(out, "\n")
