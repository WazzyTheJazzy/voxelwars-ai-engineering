assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-72-c2-candidates.luau (world-builder, giant-pumpkin v2 drop 4.1 follow-up, report 145 item 3; Edit via execute_luau; READ ONLY apart from the dressing, put back; needs _G.D41 (d41-30, -32, -35, -36) and _G.D4Install)
-- Where the board regular's gather mark C2 may stand so that it is out of frame in the real weigh-in shots (WeighIn.beginFull, D 4, 8, 14 and 20, at 16:9, 844 x 390 and the capture's 2556 x 1153) and meets
-- every rule at once: zone 3 restated (4+ studs from every required Trail route in BOTH the open and the Halloween dressing, off the lawn, 1.5+ from the flower borders, outside the cone, 4+ from a gate opening),
-- no subject overlap, a floor at y 1.0, a 3 x 5 x 3 body free, 2+ studs from non-colliding decor, 4+ studs from every other standing mark, 2.5+ studs from every proved leg except the board's own (the legs
-- among C2, X_C2N3, N3, X_N3HB and H_BOARD: the person who stands at C2 is the one who walks them), and off the podium (2.5+ from its parts, 6+ from its ViewMark). Candidates are on a grid; the survivors are
-- listed nearest to the ScalePlatform first. The board regular's home is north (the Records Board), so only the north half (z -40 to -23) is searched.
-- (First run: the whole map, x step 2, 4+ studs from every leg but C2's own: 51 survivors, none usable: south or far west. Second run: the north half only, 67 survivors, but its body check was a Blockcast,
-- which does not report a part the shape starts inside: the pick (20, -38) stood on a bunting pole (d41-73 found Hub.Decor.BuntingPoleColliders in both bodies there). This text is the third run: the body
-- check is a real-shape overlap, workspace:GetPartsInPart with a 3 x 5 x 3 probe.)
-- The board's gather is "Watch" at the bell: near the stage is better, behind the camera or beside the frame is allowed.
local D41: any = (_G :: any).D41
local D4: any = (_G :: any).D4Install
assert(D41 and D4 and D41.marks and D41.subjectAt and D41.legResults and D41.legResults.halloween, "load d41-30, d41-32, d41-35, run d41-36 and d4-90-install first")
local map = workspace.Map
local ASPECTS = { 16 / 9, 844 / 390, 2556 / 1153 }
local DS = { 4, 8, 14, 20 }
local out = {}
-- the required routes of both dressings are planned once and kept in D41.reqSets (the world does not change between runs of this chunk)
local reqs: { [string]: any } = D41.reqSets or {}
if not (reqs.open and reqs.halloween) then
	local okRoutes, errRoutes = pcall(function()
		for _, st in { "open", "halloween" } do
			D4.dress(st)
			task.wait()
			D41.buildDecor()
			local line = D41.routes(st)
			table.insert(out, line)
			reqs[st] = D41.req
		end
	end)
	pcall(function()
		D4.dress("preopen")
		task.wait()
		D41.buildDecor()
	end)
	if not okRoutes then
		return "ERROR while planning the required routes: " .. tostring(errRoutes)
	end
	D41.reqSets = reqs
else
	table.insert(out, "required routes of the open and Halloween dressings: kept from the first run")
end
-- the board's own legs are the ones among C2, X_C2N3, N3, X_N3HB and H_BOARD; every other proved leg is "other"
local BOARD = { C2 = true, X_C2N3 = true, N3 = true, X_N3HB = true, H_BOARD = true }
local others: { { a: Vector3, b: Vector3, id: string } } = {}
for id, r in D41.legResults.halloween do
	local from, to = unpack(string.split(id, ">"))
	if not (BOARD[from] and BOARD[to]) then
		table.insert(others, { a = r.from, b = r.to, id = id })
	end
end
local standing: { { id: string, x: number, z: number } } = {}
for _, id in D41.markOrder do
	local m = D41.marks[id]
	if id ~= "C2" and (m.kind == "Gather" or m.kind == "Tend" or m.kind == "Home") then
		table.insert(standing, { id = id, x = m.x, z = m.z })
	end
end
local podium = map.Hub:FindFirstChild("Podium")
local viewMark = if podium then podium:FindFirstChild("ViewMark") :: BasePart? else nil
local podiumParts: { BasePart } = {}
if podium then
	for _, d in podium:GetDescendants() do
		if d:IsA("BasePart") and d.CanCollide then
			table.insert(podiumParts, d)
		end
	end
end
local function visible(r: { number }?): boolean
	return r ~= nil and r[2] > -1 and r[1] < 1 and r[4] > -1 and r[3] < 1
end
local stale = workspace:FindFirstChild("WB145Probe")
if stale then
	stale:Destroy()
end
local probe = Instance.new("Part")
probe.Name = "WB145Probe"
probe.Anchored = true
probe.CanCollide = false
probe.CanQuery = false
probe.CanTouch = false
probe.Transparency = 1
probe.Size = Vector3.new(3, 5, 3)
probe.Parent = workspace
local overlap = OverlapParams.new()
overlap.RespectCanCollide = true
overlap.FilterType = Enum.RaycastFilterType.Exclude
overlap.FilterDescendantsInstances = { map.Hub.People, probe }
local function bodyFree(x: number, y: number, z: number): boolean
	probe.CFrame = CFrame.new(x, y + 0.6 + 2.5, z)
	return #workspace:GetPartsInPart(probe, overlap) == 0
end
local function podiumDist(x: number, z: number): number
	local best = math.huge
	for _, p in podiumParts do
		local cf, sz = p.CFrame, p.Size
		local e1 = Vector3.new(cf.RightVector.X, 0, cf.RightVector.Z)
		if e1.Magnitude < 1e-6 then
			e1 = Vector3.new(1, 0, 0)
		end
		e1 = e1.Unit
		local hx = math.abs(cf.RightVector.X) * sz.X / 2 + math.abs(cf.UpVector.X) * sz.Y / 2 + math.abs(cf.LookVector.X) * sz.Z / 2
		local hz = math.abs(cf.RightVector.Z) * sz.X / 2 + math.abs(cf.UpVector.Z) * sz.Y / 2 + math.abs(cf.LookVector.Z) * sz.Z / 2
		best = math.min(best, D41.segRectDist(x, z, x, z, cf.Position.X, cf.Position.Z, 1, 0, hx, hz))
	end
	return best
end
local found = {}
local tried = 0
for z = -40, -23, 1 do
	for x = -44, 44, 1 do
		tried += 1
		local pos = D41.floorAt(x, z)
		if not pos or math.abs(pos.Y - 1.0) > 0.05 then
			continue
		end
		-- zone 3 against both dressings' required routes
		local worst = { routes = math.huge, walk = math.huge, flower = math.huge, cone = math.huge, gate = math.huge, lawn = math.huge }
		for _, st in { "open", "halloween" } do
			D41.req = reqs[st]
			local q = D41.zone3(x, z)
			worst.routes, worst.walk = math.min(worst.routes, q.routes), math.min(worst.walk, q.walk)
			worst.flower, worst.cone, worst.gate, worst.lawn = math.min(worst.flower, q.flower), math.min(worst.cone, q.cone), math.min(worst.gate, q.gate), math.min(worst.lawn, q.lawn)
		end
		if not (worst.routes >= 4 and worst.lawn > 0 and worst.flower >= 1.5 and worst.cone > 0 and worst.gate >= 4) then
			continue
		end
		if #D41.subjectAt(x, z, 1.0) > 0 then
			continue
		end
		local seen = {}
		local inFrame = false
		for _, D in DS do
			local any = false
			for _, asp in ASPECTS do
				if visible(D41.personRects(x, z, 1.0, D, asp)) then
					any = true
				end
			end
			if any then
				table.insert(seen, "D" .. D)
				if D == 8 or D == 14 then
					inFrame = true
				end
			end
		end
		if inFrame then
			continue
		end
		if not bodyFree(x, 1.0, z) then
			continue
		end
		local dd = D41.decorDist(Vector3.new(x, 1, z), Vector3.new(x, 1, z))
		if dd and dd < 2 then
			continue
		end
		local nm, nid = math.huge, ""
		for _, s in standing do
			local d = math.sqrt((s.x - x) ^ 2 + (s.z - z) ^ 2)
			if d < nm then
				nm, nid = d, s.id
			end
		end
		if nm < 4 then
			continue
		end
		local nl, nlid = math.huge, ""
		for _, l in others do
			local d = D41.pointSegDist(x, z, l.a.X, l.a.Z, l.b.X, l.b.Z)
			if d < nl then
				nl, nlid = d, l.id
			end
		end
		if nl < 2.5 then
			continue
		end
		local pd = podiumDist(x, z)
		local vd = if viewMark then math.sqrt((viewMark.Position.X - x) ^ 2 + (viewMark.Position.Z - z) ^ 2) else math.huge
		if pd < 2.5 or vd < 6 then
			continue
		end
		local toPlatform = math.sqrt((46 - x) ^ 2 + z ^ 2)
		table.insert(found, { x = x, z = z, plat = toPlatform, routes = worst.routes, walk = worst.walk, flower = worst.flower, cone = worst.cone, gate = worst.gate, decor = dd, nm = nm, nid = nid, nl = nl, nlid = nlid, pd = pd, vd = vd, seen = table.concat(seen, ",") })
	end
	task.wait()
end
probe:Destroy()
table.sort(found, function(a, b)
	return a.plat < b.plat
end)
table.insert(out, string.format("tried %d grid points (x -44..44, z -40..-23, step 1), %d survive every rule; the nearest to the platform first (x, z | studs to the platform | routes / walk-start / flower / cone / gate | decor | nearest mark | nearest other leg | podium / ViewMark | in frame at):", tried, #found))
for i = 1, math.min(#found, 40) do
	local f = found[i]
	table.insert(out, string.format("(%5.1f, %5.1f) | %5.1f | %4.1f / %4.1f / %4.1f / %5.1f / %5.1f | %s | %s %4.1f | %s %4.1f | %4.1f / %4.1f | [%s]", f.x, f.z, f.plat, f.routes, f.walk, f.flower, f.cone, f.gate, if f.decor then string.format("%.1f", f.decor) else "none", f.nid, f.nm, f.nlid, f.nl, f.pd, f.vd, f.seen))
end
return table.concat(out, "\n")
