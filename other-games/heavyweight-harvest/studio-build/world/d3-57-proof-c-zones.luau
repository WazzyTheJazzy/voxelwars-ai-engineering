assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d3-57-proof-c-zones.luau (world-builder, giant-pumpkin v2 drop 3, micro-pass C, 2026-10-14; Edit, swapped state, READ ONLY)
-- F Test 4 b zones 3 and 4 in one chunk (d3-49 zone 3 and d3-46 zones 3-4 with their numbers unchanged; they need no generated ring plan):
--  3 walks: every PathfindingService route (the Trail's agent) against NPCs and trolleys (4 studs), the restated decor clause (decision 11: no NON-COLLIDING visible part taller than
--    1 stud and under 7 studs off the ground within 4 studs of a route; colliding decor makes the Trail bend round it, listed for information) and the landmarks against the gate lines
--    to the other landmark (6 studs)
--  4 landmarks: 20 studs or more of open floor between the stall, the stage unit, the Records Board and the arch; the lawn (x, z within +-22) holds nothing over 3.5 studs but the Signpost
local PFS = game:GetService("PathfindingService")
local map = workspace.Map
local hub, patches, paths = map.Hub, map.Patches, map.FairPaths
local out = {}
local function add(s: string)
	table.insert(out, s)
end
local function short(inst: Instance): string
	return (inst:GetFullName():gsub("^Workspace%.Map%.", ""))
end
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
local function isRing(d: Instance): boolean
	return d:IsDescendantOf(map.Countryside.Middle) or d:IsDescendantOf(map.Countryside.Far)
end

-- the 43 routes
local AGENT = { AgentRadius = 2, AgentHeight = 5, AgentCanJump = false, WaypointSpacing = 4 }
local routes, straight = {}, {}
local function route(label: string, from: Vector3, to: Vector3)
	local path = PFS:CreatePath(AGENT)
	local ok = pcall(function()
		path:ComputeAsync(from, to)
	end)
	if ok and path.Status == Enum.PathStatus.Success then
		local pts = {}
		for _, w in path:GetWaypoints() do
			pts[#pts + 1] = xz(w.Position)
		end
		routes[#routes + 1] = { label, pts }
	else
		add("route FAILED: " .. label)
	end
end
local feetY = 1.1
local GF = { Vector3.new(-44, feetY, -45), Vector3.new(0, feetY, -45), Vector3.new(44, feetY, -45), Vector3.new(-44, feetY, 45), Vector3.new(0, feetY, 45), Vector3.new(44, feetY, 45) }
local targets = { { "stall", hub.SeedStall.CustomerMark.Position }, { "stage", Vector3.new(35, 1, 0) }, { "podium", hub.Podium.ViewMark.Position } }
for n = 1, 6 do
	local arrival = patches["Patch" .. n].Gate.ArrivalPoint.Position
	for _, t in targets do
		route(`Patch{n} arrival->{t[1]}`, Vector3.new(arrival.X, feetY, arrival.Z), t[2])
		route(`Patch{n} gateFront->{t[1]}`, GF[n], t[2])
		if t[1] ~= "podium" then
			straight[#straight + 1] = { `Patch{n} gateFront->{t[1]}`, xz(GF[n]), xz(t[2]), t[1] }
		end
	end
	route(`spawn->Patch{n} gateFront`, Vector3.new(0, feetY, 0), GF[n])
end
route("stall->stage", hub.SeedStall.CustomerMark.Position, Vector3.new(35, 1, 0))
add(`routes computed: {#routes} navmesh routes, {#straight} straight gate lines`)
local function nearest(r: { Vector2 }): (number, string)
	local m, who = math.huge, "-"
	for _, rt in routes do
		local pts = rt[2]
		for i = 1, #pts - 1 do
			local d = rectToSeg(r, pts[i], pts[i + 1])
			if d < m then
				m, who = d, rt[1]
			end
		end
	end
	return m, who
end

-- ------------------------------------------------------------ zone 3
do
	local npcWorst, npcWho, trWorst, trWho = math.huge, "", math.huge, ""
	for _, n in { "Host", "Keeper", "Fairgoer1", "Fairgoer2", "Fairgoer3", "Fairgoer4" } do
		local c = xz(hub.People[n].HumanoidRootPart.Position)
		local m, who = nearest({ c + Vector2.new(-1, -1), c + Vector2.new(1, -1), c + Vector2.new(1, 1), c + Vector2.new(-1, 1) })
		if m < npcWorst then
			npcWorst, npcWho = m, n .. " vs " .. who
		end
	end
	for _, tr in hub.GrowerTrolleys:GetChildren() do
		for _, d in tr:GetDescendants() do
			if d:IsA("BasePart") then
				local m, who = nearest(corners2(d))
				if m < trWorst then
					trWorst, trWho = m, tr.Name .. "." .. d.Name .. " vs " .. who
				end
			end
		end
	end
	local skipRoots = { hub.People, hub.SeedStall, hub.WeighStage, hub.Podium, hub.GrowerTrolleys, hub.RecordsBoard }
	local scanned, offenders, collidingNear = 0, {}, {}
	for _, d in map:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 1 and not isRing(d) and not d:IsDescendantOf(map.Ground) then
			local skip = false
			for _, s in skipRoots do
				if d:IsDescendantOf(s) then
					skip = true
				end
			end
			if string.sub(d.Name, 1, 11) == "BuntingLine" then
				skip = true -- the rope and pennants hang 14 studs over the walk; their poles are carried by BuntingPoleColliders (colliding, listed below)
			end
			local lo, hi = yRange(d)
			if not skip and (hi - lo) > 1.0001 and lo < 7 and d.Position.Magnitude < 400 then
				scanned += 1
				local m, who = nearest(corners2(d))
				if m < 4 then
					if d.CanCollide then
						table.insert(collidingNear, string.format("%s %.2f", short(d), m))
					else
						table.insert(offenders, string.format("%s %.2f (h %.1f) vs %s", short(d), m, hi - lo, who))
					end
				end
			end
		end
	end
	-- the eight pole colliders (invisible, 2 x 2 studs): nearest route to each footprint
	local poleRows = {}
	local colPart = hub.Decor.BuntingPoleColliders
	for _, z in { -38.5, 38.5 } do
		for _, x in { -66, -54, 22, 66 } do -- d3-33's POLES
			local c = Vector2.new(x, z)
			local m = nearest({ c + Vector2.new(-1, -1), c + Vector2.new(1, -1), c + Vector2.new(1, 1), c + Vector2.new(-1, 1) })
			table.insert(poleRows, string.format("(%d, %.1f) %.2f", x, z, m))
		end
	end
	add(string.format("3 ZONE 3 walks: %d routes; nearest NPC %.2f (%s), nearest trolley %.2f (%s) (4 needed); %d visible parts taller than 1 stud and under 7 studs off the ground scanned; NON-COLLIDING within 4 studs of a route: %d %s; colliding within 4 (the Trail bends round them, informational): %d %s",
		#routes, npcWorst, npcWho, trWorst, trWho, scanned, #offenders, table.concat(offenders, " | "), #collidingNear, table.concat(collidingNear, " | "):sub(1, 900)))
	add("  bunting pole colliders (" .. colPart.Name .. ", invisible, colliding) nearest route to each 2 x 2 footprint: " .. table.concat(poleRows, " | "))
end

-- ------------------------------------------------------------ zones 3 (landmarks) and 4
local function rectOf(parts: { BasePart }): { Vector2 }
	local lo, hi = Vector2.new(math.huge, math.huge), Vector2.new(-math.huge, -math.huge)
	for _, p in parts do
		for _, c in corners2(p) do
			lo, hi = Vector2.new(math.min(lo.X, c.X), math.min(lo.Y, c.Y)), Vector2.new(math.max(hi.X, c.X), math.max(hi.Y, c.Y))
		end
	end
	return { lo, Vector2.new(hi.X, lo.Y), hi, Vector2.new(lo.X, hi.Y) }
end
local function sub(model: Instance, names: { string }): { BasePart }
	local l = {}
	for _, n in names do
		table.insert(l, model:FindFirstChild(n, true) :: BasePart)
	end
	return l
end
local stallParts = sub(hub.SeedStall, { "StallBody", "Counter", "StallSign" })
local stageParts = sub(hub.WeighStage, { "StageDeck", "ScaleBase", "ScalePlatform", "ScaleDisplay", "TowerFrame", "TowerLegs" })
for _, n in { "Step1", "Step2", "Step3", "Beam" } do
	table.insert(stageParts, hub.Podium[n])
end
local boardParts = sub(hub.RecordsBoard, { "BoardFrame", "BoardFace" })
local archParts = {}
for _, d in paths.FairArch:GetDescendants() do
	if d:IsA("BasePart") then
		table.insert(archParts, d)
	end
end
local L = { stall = rectOf(stallParts), stage = rectOf(stageParts), board = rectOf(boardParts), arch = rectOf(archParts) }
do
	local worstLine, worstWho = math.huge, ""
	for _, ln in straight do
		for name, r in L do
			if name ~= ln[4] then
				local d = rectToSeg(r, ln[2], ln[3])
				if d < worstLine then
					worstLine, worstWho = d, name .. " vs " .. ln[1]
				end
			end
		end
	end
	add(string.format("3 ZONE 3 landmarks vs the straight gate lines to the OTHER landmark: nearest %.2f studs (%s); need >= 6 -> %s", worstLine, worstWho, if worstLine >= 6 then "PASS" else "FAIL"))
end
do
	local names = { "stall", "stage", "board", "arch" }
	local worstSep, sepWho = math.huge, ""
	for i = 1, 4 do
		for j = i + 1, 4 do
			local a, b = L[names[i]], L[names[j]]
			local m = math.huge
			for k = 1, 4 do
				m = math.min(m, rectToSeg(b, a[k], a[k % 4 + 1]))
			end
			for k = 1, 4 do
				m = math.min(m, rectToSeg(a, b[k], b[k % 4 + 1]))
			end
			if m < worstSep then
				worstSep, sepWho = m, names[i] .. "-" .. names[j]
			end
		end
	end
	add(string.format("4 ZONE 4 landmarks: smallest gap between footprints %.1f studs (%s); need >= 20 -> %s", worstSep, sepWho, if worstSep >= 20 then "PASS" else "FAIL"))
	local lawn = {}
	for _, d in map:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 1 and not d:IsDescendantOf(hub.Signpost) and not d:IsDescendantOf(hub.People) and not d:IsDescendantOf(paths) and not d:IsDescendantOf(patches) and not d:IsDescendantOf(map.Ground) and d.Parent ~= hub and not d:IsDescendantOf(hub.WeighStage) and not d:IsDescendantOf(hub.Podium) and not d:IsDescendantOf(hub.GrowerTrolleys) and not d:IsDescendantOf(hub.SeedStall) and not d:IsDescendantOf(hub.RecordsBoard) then
			local top = d.Position.Y + d.Size.Y / 2
			local c = d.Position
			if math.abs(c.X) <= 22 and math.abs(c.Z) <= 22 and top - 1 > 3.5 then
				table.insert(lawn, short(d) .. string.format(" height %.2f", top - 1))
			end
		end
	end
	add(string.format("4 ZONE 4 lawn: parts over 3.5 studs inside x,z within +-22 other than the Signpost: %d %s -> %s", #lawn, table.concat(lawn, " | "), if #lawn == 0 then "PASS" else "FAIL"))
end
return table.concat(out, "\n")
