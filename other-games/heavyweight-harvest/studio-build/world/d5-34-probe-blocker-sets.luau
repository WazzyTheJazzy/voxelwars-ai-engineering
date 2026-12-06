assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d5-34-probe-blocker-sets.luau (world-builder, giant-pumpkin v2 drop 4 follow-up 125, trail fences; Edit. READ ONLY apart from the dressing it switches ("open" while it measures, "preopen" put back) and ONE temporary
-- union in Workspace.D5Temp per candidate set, destroyed before the next; needs _G.D4Install)
-- Candidate sets of invisible blockers (CanCollide true, CanQuery false, Transparency 1) are built as ONE union each (disjoint boxes, PreciseConvexDecomposition), the 126 routes of d5-31 are computed with the
-- Trail agent in the open dressing, and every leg is swept with the 2 x 5 x 2 body (d5-31's rule). Per set: statuses, legs whose swept body hits a solid OUTSIDE the field (patches and hub) and how many of those the leg's
-- centre line (a 0.4 x 5 x 0.4 block) also hits, the same for the field's solids (counts only), legs crossing the blocker union itself (its CanQuery on for that pass), Test 4's worst ratio and the routes' total length.
-- A box is { x0, z0, x1, z1 } in plan, y 0..6; the south row is the north row mirrored in z. CX are the patch centres' x.
local SETS_TO_RUN = { 0, 1, 2, 3 }
local D = (_G :: any).D4Install
assert(D, "run d4-90-install first")
local PFS = game:GetService("PathfindingService")
local map = workspace.Map
local ff = map.FestivalField
local patches = map.Patches
local AGENT = { AgentRadius = 2, AgentHeight = 5, AgentCanJump = false, WaypointSpacing = 4 }
local BODY, THIN = Vector3.new(2, 5, 2), Vector3.new(0.4, 5, 0.4)
local LIFT, Y0, Y1 = 0.6, 0, 6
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
local function gateEnds(): { { number } } -- the gate post, the gap and the lantern post on each side of every gate, one stud past the lantern post
	local l = {}
	for _, cx in CX do
		table.insert(l, { cx + 6, -49, cx + 10, -45 })
		table.insert(l, { cx - 10, -49, cx - 6, -45 })
	end
	return l
end
local function slabs(): { { number } } -- three studs behind each front fence section, inside the patch, from the gate's edge to the side fence
	local l = {}
	for _, cx in CX do
		table.insert(l, { cx + 6, -52, cx + 18, -49 })
		table.insert(l, { cx - 18, -52, cx - 6, -49 })
	end
	return l
end
local function corners(): { { number } } -- the outer corners at the two ends of the row
	return { { -65, -51, -61, -47 }, { 61, -51, 65, -47 } }
end
local function hubPosts(): { { number } } -- 3 x 3 round the hub's four corner lantern posts
	local l = {}
	for _, p in { { -35, -35 }, { 35, -35 }, { -35, 35 }, { 35, 35 } } do
		table.insert(l, { p[1] - 1.5, p[2] - 1.5, p[1] + 1.5, p[2] + 1.5 })
	end
	return l
end
local SETS: { { name: string, boxes: { { number } } } } = {
	{ name = "0 none", boxes = {} },
	{ name = "1 gate ends (3 gates x 2 sides, both rows)", boxes = mirrored(gateEnds()) },
	{ name = "2 gate ends + slabs behind the front fences", boxes = (function()
		local l = mirrored(gateEnds())
		for _, b in mirrored(slabs()) do
			table.insert(l, b)
		end
		return l
	end)() },
	{ name = "3 gate ends + slabs + outer corners + hub corner posts", boxes = (function()
		local l = mirrored(gateEnds())
		for _, b in mirrored(slabs()) do
			table.insert(l, b)
		end
		for _, b in mirrored(corners()) do
			table.insert(l, b)
		end
		for _, b in hubPosts() do
			table.insert(l, b)
		end
		return l
	end)() },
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
local solids = RaycastParams.new()
solids.FilterType = Enum.RaycastFilterType.Exclude
local npcFolder = map.Hub:FindFirstChild("People")
solids.FilterDescendantsInstances = if npcFolder then { npcFolder } else {}
solids.RespectCanCollide = true
local function sweep(a: Vector3, b: Vector3, size: Vector3, params: RaycastParams): RaycastResult?
	local d = Vector3.new(b.X - a.X, 0, b.Z - a.Z)
	if d.Magnitude < 0.01 then
		return nil
	end
	local y = math.max(a.Y, b.Y) + LIFT + BODY.Y / 2
	return workspace:Blockcast(CFrame.new(a.X, y, a.Z), size, d, params)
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
	u.CanQuery = false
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

local function computeRoutes()
	local stall = goalOf(map.Hub.SeedStall.CustomerMark)
	local podium = goalOf(map.Hub.Podium.ViewMark)
	local routes, fails = {}, 0
	for n = 1, 6 do
		local patch = patches["Patch" .. n]
		local bed = goalOf(ff.PrizeBeds["Bed" .. n].TendAnchor)
		local arrival = patch.Gate.ArrivalPoint.Position
		local starts = { { "arrival", Vector3.new(arrival.X, feetY, arrival.Z) }, { "gate", GF[n] } }
		for s = 1, 5 do
			local a = patch["Slot" .. s].PromptAnchor
			table.insert(starts, { "slot" .. s, Vector3.new(a.Position.X, feetY, a.Position.Z) })
		end
		for _, st in starts do
			for _, g in { { "bed", bed }, { "stall", stall }, { "podium", podium } } do
				local path = PFS:CreatePath(AGENT)
				local ok = pcall(function()
					path:ComputeAsync(st[2], g[2])
				end)
				if ok and path.Status == Enum.PathStatus.Success then
					local pts, len = {}, 0
					for _, w in path:GetWaypoints() do
						if #pts > 0 then
							len += (w.Position - pts[#pts]).Magnitude
						end
						table.insert(pts, w.Position)
					end
					local ratio = nil
					if g[1] == "bed" and (st[1] == "gate" or st[1] == "arrival") then
						local tableLen = TABLE_S[n] * SPEED
						local ref = if st[1] == "gate" then tableLen else tableLen + (Vector3.new(GF[n].X, 0, GF[n].Z) - Vector3.new(arrival.X, 0, arrival.Z)).Magnitude
						ratio = len / ref
					end
					table.insert(routes, { label = `P{n} {st[1]}->{g[1]}`, pts = pts, len = len, ratio = ratio })
				else
					fails += 1
				end
			end
		end
	end
	return routes, fails
end

local ok, err = pcall(function()
	table.insert(out, D.dress("open"):split("\n")[1])
	task.wait()
	for _, idx in SETS_TO_RUN do
		local set = SETS[idx + 1]
		local t0 = os.clock()
		local u = buildUnion(set.boxes)
		local routes, fails = computeRoutes()
		local legs, patchBody, patchThin, fieldBody, fieldThin, total, worst = 0, 0, 0, 0, 0, 0, 0
		local groups: { [string]: { count: number, first: string } } = {}
		for _, rt in routes do
			total += rt.len
			if rt.ratio then
				worst = math.max(worst, rt.ratio)
			end
			for i = 1, #rt.pts - 1 do
				legs += 1
				local a, b = rt.pts[i], rt.pts[i + 1]
				local hit = sweep(a, b, BODY, solids)
				if hit then
					local thin = sweep(a, b, THIN, solids)
					local name = short(hit.Instance)
					if string.sub(name, 1, 13) == "FestivalField" then
						fieldBody += 1
						if thin then
							fieldThin += 1
						end
					else
						patchBody += 1
						if thin then
							patchThin += 1
						end
						local key = string.format("%s @ (%.1f, %.1f)", name, math.floor(hit.Position.X * 2 + 0.5) / 2, math.floor(hit.Position.Z * 2 + 0.5) / 2)
						local g = groups[key] or { count = 0, first = "" }
						groups[key] = g
						g.count += 1
						if g.first == "" then
							g.first = string.format("%s leg %d (%.1f, %.1f) -> (%.1f, %.1f) %s", rt.label, i, a.X, a.Z, b.X, b.Z, if thin then "THROUGH" else "graze")
						end
					end
				end
			end
		end
		local crossedB = 0
		if u then
			u.CanQuery = true
			local bp = RaycastParams.new()
			bp.FilterType = Enum.RaycastFilterType.Include
			bp.FilterDescendantsInstances = { u }
			bp.RespectCanCollide = true
			for _, rt in routes do
				for i = 1, #rt.pts - 1 do
					if sweep(rt.pts[i], rt.pts[i + 1], BODY, bp) then
						crossedB += 1
					end
				end
			end
			u.CanQuery = false
		end
		table.insert(out, string.format("SET %s: %d boxes%s; %d routes Success, %d failed; %d legs; PATCH/HUB solids: swept body hits %d (centre line through %d); field solids: body hits %d (centre line through %d); legs crossing the blocker union: %d; Test 4 worst ratio %.3f; total route length %.0f; %.1f s", set.name, #set.boxes, if u then string.format(" (union %s, %.1f x %.1f x %.1f)", u.ClassName, u.Size.X, u.Size.Y, u.Size.Z) else "", #routes, fails, legs, patchBody, patchThin, fieldBody, fieldThin, crossedB, worst, total, os.clock() - t0))
		local keys = {}
		for k in groups do
			table.insert(keys, k)
		end
		table.sort(keys, function(x, y)
			return groups[x].count > groups[y].count
		end)
		for i, k in keys do
			if i <= 14 then
				table.insert(out, string.format("    %s x%d | %s", k, groups[k].count, groups[k].first))
			end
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
