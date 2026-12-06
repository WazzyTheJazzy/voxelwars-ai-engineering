assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-30-proof-lib.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1; Edit via execute_luau; READ ONLY apart from nothing: it builds no instance)
-- The leg proof of architecture-v2-drop4-1 World Layout ("the proof for every leg a route uses", report 140's method, d4-98's code) as functions in _G.D41, loaded once per Studio session:
--   D41.floorAt(x, z)               the walkable surface under (x, z): a ray from y 8 down 20, RespectCanCollide, the Hub.People rigs excluded
--   D41.leg(id, from, to)           one leg of feet positions: the Trail's agent (radius 2, height 5, cannot jump, spacing 4) must plan Success with a planar path <= 1.03 x the straight leg;
--                                   the leg <= 30 studs; CROSSING = the straight centre line passes through a collidable part (rays 1.5, 3, 4.5 above the higher end, chord 0.5 or more; the NPC rigs excluded);
--                                   BODY = a 2 x 5 x 2 Blockcast along it (RespectCanCollide, level at the higher end + 0.6) hits a collidable part; INSIDE = a planner waypoint or an end is under or inside a solid;
--                                   DECOR = the nearest non-colliding decor taller than 1 stud (its plan footprint, overhead lines BuntingLine* and the LeafSource emitters left out) to the leg must be 1.5 studs or more
--   D41.buildDecor()                rebuilds that decor list from the Map as it stands (call it after every dressing change)
--   D41.routes(stateTag)            the d4-98 "required" Trail routes (each patch's ArrivalPoint, gate front and five Slot PromptAnchors to the Seed Stall CustomerMark, the Podium ViewMark and its own Prize bed
--                                   TendAnchor: 126) plus 6 walk starts per bed (36): planner polylines kept in D41.req = { hub = {...84}, bed = {...78} }
--   D41.zone3(x, z)                 the numbers a still-standing person's mark must meet: nearest required route (hub set, bed set), the lawn, the flower borders, the weigh-in cone margin, the gate openings
-- Needs no other chunk. The two literals below (AGENT, BODY) are the d4-98 ones.
local PFS = game:GetService("PathfindingService")
local map = workspace:WaitForChild("Map")
local G: any = _G
local D41: any = G.D41 or {}
G.D41 = D41

local AGENT = { AgentRadius = 2, AgentHeight = 5, AgentCanJump = false, WaypointSpacing = 4 }
local BODY = Vector3.new(2, 5, 2)
local LIFT = 0.6
local RAY_H = { 1.5, 3, 4.5 }
D41.AGENT = AGENT

local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end
local function planar(a: Vector3, b: Vector3): number
	return flat(b - a).Magnitude
end

local function solidsParams(): RaycastParams
	local p = RaycastParams.new()
	p.FilterType = Enum.RaycastFilterType.Exclude
	local ex: { Instance } = {}
	local people = map.Hub:FindFirstChild("People")
	if people then
		table.insert(ex, people)
	end
	local scratch = workspace:FindFirstChild("WB141Scratch")
	if scratch then
		table.insert(ex, scratch)
	end
	p.FilterDescendantsInstances = ex
	p.RespectCanCollide = true
	return p
end
D41.solidsParams = solidsParams

function D41.floorAt(x: number, z: number): (Vector3?, Instance?)
	local r = workspace:Raycast(Vector3.new(x, 8, z), Vector3.new(0, -20, 0), solidsParams())
	if r then
		return r.Position, r.Instance
	end
	return nil, nil
end

-- d4-98 chordOf: the chord of the straight leg a -> b inside the first collidable part its rays meet (0.5 or more is a CROSSING)
local function chordOf(a: Vector3, b: Vector3): (number, Instance?)
	local solids = solidsParams()
	local d = Vector3.new(b.X - a.X, 0, b.Z - a.Z)
	local len = d.Magnitude
	if len < 0.01 then
		return 0, nil
	end
	local best, who = 0, nil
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
				best, who = chord, r1.Instance
			end
		end
	end
	return best, who
end
local function bodyHit(a: Vector3, b: Vector3): RaycastResult?
	local d = Vector3.new(b.X - a.X, 0, b.Z - a.Z)
	if d.Magnitude < 0.01 then
		return nil
	end
	local y = math.max(a.Y, b.Y) + LIFT + BODY.Y / 2
	return workspace:Blockcast(CFrame.new(a.X, y, a.Z), BODY, d, solidsParams())
end
local function insideSolid(p: Vector3): Instance?
	local r = workspace:Raycast(p + Vector3.new(0, 10, 0), Vector3.new(0, -10, 0), solidsParams())
	if r and r.Position.Y > p.Y + 0.5 then
		return r.Instance
	end
	return nil
end
D41.chordOf, D41.bodyHit, D41.insideSolid = chordOf, bodyHit, insideSolid

-- plan geometry ---------------------------------------------------------------------------------
local function pointSegDist(px: number, pz: number, ax: number, az: number, bx: number, bz: number): number
	local dx, dz = bx - ax, bz - az
	local l2 = dx * dx + dz * dz
	local t = if l2 < 1e-9 then 0 else math.clamp(((px - ax) * dx + (pz - az) * dz) / l2, 0, 1)
	local qx, qz = ax + t * dx, az + t * dz
	return math.sqrt((px - qx) ^ 2 + (pz - qz) ^ 2)
end
D41.pointSegDist = pointSegDist
-- distance from a plan segment to a rectangle (centre c, unit axis e1 = (ux, uz), e2 = (-uz, ux), half sizes hx, hz); 0 when they meet
local function segRectDist(ax: number, az: number, bx: number, bz: number, cx: number, cz: number, ux: number, uz: number, hx: number, hz: number): number
	local function loc(px: number, pz: number): (number, number)
		local rx, rz = px - cx, pz - cz
		return rx * ux + rz * uz, -rx * uz + rz * ux
	end
	local a1, a2 = loc(ax, az)
	local b1, b2 = loc(bx, bz)
	-- Liang-Barsky: does the segment meet the box?
	local t0, t1 = 0, 1
	local d1, d2 = b1 - a1, b2 - a2
	local function clip(p: number, q: number): boolean
		if math.abs(p) < 1e-12 then
			return q >= 0
		end
		local r = q / p
		if p < 0 then
			if r > t1 then
				return false
			end
			t0 = math.max(t0, r)
		else
			if r < t0 then
				return false
			end
			t1 = math.min(t1, r)
		end
		return true
	end
	if clip(-d1, a1 + hx) and clip(d1, hx - a1) and clip(-d2, a2 + hz) and clip(d2, hz - a2) then
		return 0
	end
	local function pr(px: number, pz: number): number
		local ex, ez = math.max(math.abs(px) - hx, 0), math.max(math.abs(pz) - hz, 0)
		return math.sqrt(ex * ex + ez * ez)
	end
	local best = math.min(pr(a1, a2), pr(b1, b2))
	for _, c in { { hx, hz }, { hx, -hz }, { -hx, hz }, { -hx, -hz } } do
		best = math.min(best, pointSegDist(c[1], c[2], a1, a2, b1, b2))
	end
	return best
end
D41.segRectDist = segRectDist

-- decor: non-colliding, visible parts taller than 1 stud above their floor (floor 1.0 when the part stands on a walk, else 0) that can meet a 5.2-stud figure ---------------------------------
function D41.buildDecor(): { any }
	local list = {}
	local people = map.Hub:FindFirstChild("People")
	for _, d in map:GetDescendants() do
		if d:IsA("BasePart") and not d.CanCollide and d.Transparency < 0.95 then
			if people and d:IsDescendantOf(people) then
				continue
			end
			local nm = d.Name
			if string.sub(nm, 1, 4) == "Lawn" or string.sub(nm, 1, 11) == "BuntingLine" or string.sub(nm, 1, 10) == "LeafSource" then
				continue
			end
			local cf, sz = d.CFrame, d.Size
			local r, u, l = cf.RightVector, cf.UpVector, cf.LookVector
			local hy = math.abs(r.Y) * sz.X / 2 + math.abs(u.Y) * sz.Y / 2 + math.abs(l.Y) * sz.Z / 2
			local top, bottom = cf.Position.Y + hy, cf.Position.Y - hy
			local floorY = if bottom >= 0.9 then 1.0 else 0.0
			if top - floorY > 1.05 and bottom - floorY < 5.2 then
				local ux, uz, hx, hz
				if math.abs(u.Y) > 0.99 then
					local e1 = Vector3.new(r.X, 0, r.Z)
					if e1.Magnitude < 1e-6 then
						e1 = Vector3.new(1, 0, 0)
					end
					e1 = e1.Unit
					ux, uz, hx, hz = e1.X, e1.Z, sz.X / 2, sz.Z / 2
				else
					ux, uz = 1, 0
					hx = math.abs(r.X) * sz.X / 2 + math.abs(u.X) * sz.Y / 2 + math.abs(l.X) * sz.Z / 2
					hz = math.abs(r.Z) * sz.X / 2 + math.abs(u.Z) * sz.Y / 2 + math.abs(l.Z) * sz.Z / 2
				end
				table.insert(list, { name = d:GetFullName():gsub("^Workspace%.Map%.", ""), cx = cf.Position.X, cz = cf.Position.Z, ux = ux, uz = uz, hx = hx, hz = hz })
			end
		end
	end
	D41.decor = list
	return list
end
-- ignore: a path prefix (below Workspace.Map) of decor to leave out, used for the three growers' own trolleys on a leg that starts at that grower's home
function D41.decorDist(a: Vector3, b: Vector3, ignore: string?): (number?, string?)
	local best, who = nil, nil
	for _, d in D41.decor or D41.buildDecor() do
		if ignore and string.sub(d.name, 1, #ignore) == ignore then
			continue
		end
		local dist = segRectDist(a.X, a.Z, b.X, b.Z, d.cx, d.cz, d.ux, d.uz, d.hx, d.hz)
		if best == nil or dist < best then
			best, who = dist, d.name
		end
	end
	return best, who
end

-- planner -------------------------------------------------------------------------------------------
function D41.plan(a: Vector3, b: Vector3): (string, { Vector3 }, number)
	local path = PFS:CreatePath(AGENT)
	local ok = pcall(function()
		path:ComputeAsync(a, b)
	end)
	if not ok then
		return "error", {}, 0
	end
	local pts: { Vector3 } = {}
	local len = 0
	if path.Status == Enum.PathStatus.Success then
		for _, w in path:GetWaypoints() do
			if #pts > 0 then
				len += planar(pts[#pts], w.Position)
			end
			table.insert(pts, w.Position)
		end
	end
	return path.Status.Name, pts, len
end

-- one leg: from and to are FEET positions -----------------------------------------------------------
function D41.leg(id: string, from: Vector3, to: Vector3, ignoreDecor: string?): any
	local straight = planar(from, to)
	local status, pts, plen = D41.plan(from + Vector3.new(0, 0.1, 0), to + Vector3.new(0, 0.1, 0))
	local ratio = if status == "Success" and straight > 0.01 then plen / straight else -1
	local chord, who = chordOf(from, to)
	local bh = bodyHit(from, to)
	local insideN = 0
	local ends = { from, to }
	for _, p in ends do
		if insideSolid(p) then
			insideN += 1
		end
	end
	for _, p in pts do
		if insideSolid(p) then
			insideN += 1
		end
	end
	local dmin, dname = D41.decorDist(from, to, ignoreDecor)
	local why = {}
	if status ~= "Success" then
		table.insert(why, "planner " .. status)
	elseif ratio > 1.03 then
		table.insert(why, string.format("ratio %.3f", ratio))
	end
	if straight > 30 then
		table.insert(why, string.format("length %.1f", straight))
	end
	if chord >= 0.5 then
		table.insert(why, string.format("CROSSING %s %.2f", if who then who:GetFullName():gsub("^Workspace%.Map%.", "") else "?", chord))
	end
	if bh then
		table.insert(why, "BODY " .. bh.Instance:GetFullName():gsub("^Workspace%.Map%.", ""))
	end
	if insideN > 0 then
		table.insert(why, "INSIDE " .. insideN)
	end
	if dmin and dmin < 1.5 then
		table.insert(why, string.format("DECOR %.2f %s", dmin, dname or "?"))
	end
	return { id = id, len = straight, status = status, wps = #pts, ratio = ratio, chord = chord, body = bh ~= nil, inside = insideN, decor = dmin, decorName = dname, pass = #why == 0, why = why, from = from, to = to }
end
function D41.legLine(r: any): string
	return string.format("%-22s %5.1f | %s %2d wps %.3f | chord %.2f | body %s | inside %d | decor %s | %s", r.id, r.len, r.status, r.wps, r.ratio, r.chord, if r.body then "HIT" else "clear", r.inside, if r.decor then string.format("%.1f", r.decor) else "none", if r.pass then "PASS" else "FAIL " .. table.concat(r.why, "; "))
end

-- the required Trail routes (zone 3) ----------------------------------------------------------------
local CX = { -44, 0, 44 }
local function goalOf(anchor: BasePart): Vector3
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { anchor }
	local hit = workspace:Raycast(anchor.Position + Vector3.new(0, 6, 0), Vector3.new(0, -12, 0), params)
	return if hit then hit.Position else anchor.Position
end
function D41.routes(tag: string): string
	local feetY = 1.1
	local ff = map.FestivalField
	local patches = map.Patches
	local stall = goalOf(map.Hub.SeedStall.CustomerMark)
	local podium = goalOf(map.Hub.Podium.ViewMark)
	local beds = {}
	for n = 1, 6 do
		beds[n] = goalOf(ff.PrizeBeds["Bed" .. n].TendAnchor)
	end
	local hub, bed, fails = {}, {}, {}
	local function add(set: { any }, label: string, from: Vector3, to: Vector3)
		local status, pts = D41.plan(from, to)
		if status == "Success" then
			table.insert(set, { label = label, pts = pts })
		else
			table.insert(fails, label .. " " .. status)
		end
	end
	local t0 = os.clock()
	for n = 1, 6 do
		local patch = patches["Patch" .. n]
		local arrival = patch.Gate.ArrivalPoint.Position
		local cx = CX[(n - 1) % 3 + 1]
		local gz = if n <= 3 then -45 else 45
		local starts = { { "arrival", Vector3.new(arrival.X, feetY, arrival.Z) }, { "gate", Vector3.new(cx, feetY, gz) } }
		for s = 1, 5 do
			local a = patch["Slot" .. s].PromptAnchor.Position
			table.insert(starts, { "slot" .. s, Vector3.new(a.X, feetY, a.Z) })
		end
		for _, st in starts do
			add(hub, `P{n} {st[1]}->stall`, st[2], stall)
			add(hub, `P{n} {st[1]}->podium`, st[2], podium)
			add(bed, `P{n} {st[1]}->bed`, st[2], beds[n])
		end
		task.wait()
	end
	-- six walk starts per bed (the north walk for beds 1-3, the south walk for beds 4-6)
	for n = 1, 6 do
		local z = if n <= 3 then -41.5 else 41.5
		for _, x in { -96, -60, -24, 12, 48, 84 } do
			add(bed, `walk ({x}, {z})->bed{n}`, Vector3.new(x, feetY, z), beds[n])
		end
		task.wait()
	end
	D41.req = { hub = hub, bed = bed, tag = tag }
	local nseg = 0
	for _, set in { hub, bed } do
		for _, r in set do
			nseg += #r.pts - 1
		end
	end
	return string.format("required routes (%s): hub %d, bed %d planned Success, %d failed; %d segments; %.1f s %s", tag, #hub, #bed, #fails, nseg, os.clock() - t0, table.concat(fails, "; "):sub(1, 300))
end
-- walk: nil = every route of the set, true = only the walk-start routes (label "walk ..."), false = all but those
local function setDist(set: { any }, x: number, z: number, walk: boolean?): number
	local best = math.huge
	for _, r in set do
		local isWalk = string.sub(r.label, 1, 4) == "walk"
		if walk == nil or walk == isWalk then
			for i = 1, #r.pts - 1 do
				local a, b = r.pts[i], r.pts[i + 1]
				best = math.min(best, pointSegDist(x, z, a.X, a.Z, b.X, b.Z))
			end
		end
	end
	return best
end

-- zone 3 for a standing mark ----------------------------------------------------------------------------
local FLOWER = { { 0, -23.5, 49, 2 }, { 0, 23.5, 49, 2 }, { -23.5, 0, 2, 45 }, { 23.5, 0, 2, 45 } } -- Green_FlowerBorder_North/South/West/East: centre x, z, size x, z
function D41.zone3(x: number, z: number): any
	local req = D41.req
	local dHub = if req then setDist(req.hub, x, z) else -1
	local dBed = if req then setDist(req.bed, x, z, false) else -1 -- the 42 own-bed routes of the 126
	local dWalk = if req then setDist(req.bed, x, z, true) else -1 -- the 36 walk-start routes to a bed (report 140's wider set; not in the 126)
	local lawn = math.max(math.abs(x) - 22, math.abs(z) - 22) -- > 0 off the lawn
	local flower = math.huge
	for _, f in FLOWER do
		flower = math.min(flower, segRectDist(x, z, x, z, f[1], f[2], 1, 0, f[3] / 2, f[4] / 2))
	end
	local cone = if x <= 19 then math.huge else (math.abs(z) - math.tan(math.rad(35)) * (x - 19)) * math.cos(math.rad(35))
	local gate = math.huge
	for _, cxg in CX do
		for _, gz in { -48.5, 48.5 } do
			gate = math.min(gate, pointSegDist(x, z, cxg - 6, gz, cxg + 6, gz))
		end
	end
	local routes = math.min(if dHub >= 0 then dHub else math.huge, if dBed >= 0 then dBed else math.huge)
	local pass = routes >= 4 and lawn > 0 and flower >= 1.5 and cone > 0 and gate >= 4
	return { hub = dHub, bed = dBed, walk = dWalk, routes = routes, lawn = lawn, flower = flower, cone = cone, gate = gate, pass = pass }
end
function D41.zone3Line(id: string, x: number, z: number): string
	local q = D41.zone3(x, z)
	return string.format("%-8s (%7.2f, %7.2f) | routes hub %.1f own-bed %.1f walk-bed %.1f | lawn %.1f | flower %.1f | cone %s | gate %.1f | %s", id, x, z, q.hub, q.bed, q.walk, q.lawn, q.flower, if q.cone == math.huge then "behind" else string.format("%.1f", q.cone), q.gate, if q.pass then "OK" else "FAIL")
end
D41.buildDecor()
return string.format("_G.D41 loaded: floorAt, leg, legLine, plan, buildDecor, decorDist, routes, zone3, zone3Line, segRectDist; %d decor parts listed", #D41.decor)
