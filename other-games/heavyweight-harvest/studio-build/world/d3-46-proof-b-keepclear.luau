assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d3-46-proof-b-keepclear.luau (world-builder, giant-pumpkin v2 drop 3, stage A; Edit, READ ONLY)
-- Micro-pass C (2026-10-14): zones 3 and 4 are re-proved by world/d3-57-proof-c-zones.luau with decision 11's restated decor clause; this file keeps the stage A zone 1 and the
-- full decor list, and its bunting pole list and collider footprints (2 x 2) were brought in line with world/d3-33 (not re-run after that edit: d3-57 is the proof of record).
-- F Test 4 b: the B5 keep-clear zones that exist in the core, measured. Zones 2 and 5 (districts) and the road trees are re-proved in stage B.
--  1 the weigh-in cone: from WeighCameraMark (look +X, +-35 degrees), within 300 studs nothing visible stands taller than 8 studs above the ground except the stage unit
--    (WeighStage, Podium, Host) and the growers' row (Fairgoer1-3 and the three trolleys); the part's footprint is sampled at 1-stud steps.
--  3 the walks: NPCs, trolleys and decor taller than 1 stud stand 4 studs or more from every trail route (the PathfindingService routes of d3-43: every ArrivalPoint and gate
--    front to CustomerMark, the steps' foot and ViewMark, the spawn to each gate front, stall to stage); landmarks stand 6 studs or more from every gate -> stall and gate -> stage
--    line that is not their own.
--  4 landmarks: 20 studs or more of open floor between the stall, the stage unit, the Records Board and the arch; the lawn (x, z within +-22) holds nothing over 3.5 studs but the Signpost.
local PFS = game:GetService("PathfindingService")
local map = workspace.Map
local hub, patches, paths = map.Hub, map.Patches, map.FairPaths
local out = {}
local function add(s: string)
	table.insert(out, s)
end
local function xz(v: Vector3): Vector2
	return Vector2.new(v.X, v.Z)
end
-- plan geometry
local function corners2(p: BasePart): { Vector2 }
	local cf, h = p.CFrame, p.Size / 2
	local c = {}
	for _, s in { { -1, -1 }, { 1, -1 }, { 1, 1 }, { -1, 1 } } do
		c[#c + 1] = xz(cf:PointToWorldSpace(Vector3.new(h.X * s[1], 0, h.Z * s[2])))
	end
	return c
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
	-- proper crossing -> 0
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
-- the routes
local AGENT = { AgentRadius = 2, AgentHeight = 5, AgentCanJump = false, WaypointSpacing = 4 }
local routes = {} -- { label, {Vector2...} }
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
local straight = {} -- gate -> stall and gate -> stage straight lines: { label, a, b, own }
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

-- 1: the weigh-in cone
local stageUnit = { hub.WeighStage, hub.Podium, hub.People.Host, hub.People.Fairgoer1, hub.People.Fairgoer2, hub.People.Fairgoer3, hub.GrowerTrolleys }
local mark = hub.WeighStage.WeighCameraMark
local apex = xz(mark.Position)
local look2 = xz(mark.CFrame.LookVector).Unit
local function inCone(p: Vector2): boolean
	local d = p - apex
	return d.Magnitude <= 300 and (d.Magnitude < 1e-3 or math.deg(math.acos(math.clamp(d.Unit:Dot(look2), -1, 1))) <= 35)
end
local coneOffenders, coneChecked = {}, 0
for _, d in map:GetDescendants() do
	if d:IsA("BasePart") and d.Transparency < 1 and not d:IsDescendantOf(map.Ground) then
		local exempt = false
		for _, e in stageUnit do
			if d:IsDescendantOf(e) then
				exempt = true
			end
		end
		local top = d.Position.Y + math.abs(d.CFrame.UpVector.Y) * d.Size.Y / 2 + math.abs(d.CFrame.RightVector.Y) * d.Size.X / 2 + math.abs(d.CFrame.LookVector.Y) * d.Size.Z / 2
		if not exempt and top > 8 then
			coneChecked += 1
			local r = corners2(d)
			local inside = false
			for sx = 0, 1, 0.05 do
				for sz = 0, 1, 0.05 do
					local p = r[1]:Lerp(r[2], sx):Lerp(r[4]:Lerp(r[3], sx), sz)
					if inCone(p) then
						inside = true
					end
				end
			end
			if inside then
				table.insert(coneOffenders, d:GetFullName():gsub("^Workspace%.Map%.", "") .. string.format(" (top %.1f)", top))
			end
		end
	end
end
add(string.format("1 cone: %d visible parts above 8 studs checked outside the stage unit and the growers' row; offenders in the cone: %d %s", coneChecked, #coneOffenders, table.concat(coneOffenders, " | ")))

-- 3: the walks
local function nearestRoute(r: { Vector2 }): (number, string)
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
local things = {} -- { label, rect, kind }
local function addThing(label: string, p: BasePart, kind: string)
	things[#things + 1] = { label, corners2(p), kind }
end
for _, n in { "Host", "Keeper", "Fairgoer1", "Fairgoer2", "Fairgoer3", "Fairgoer4" } do
	local hrp = hub.People[n].HumanoidRootPart
	local c = xz(hrp.Position)
	things[#things + 1] = { "npc " .. n, { c + Vector2.new(-1, -1), c + Vector2.new(1, -1), c + Vector2.new(1, 1), c + Vector2.new(-1, 1) }, "npc" }
end
for _, tr in hub.GrowerTrolleys:GetChildren() do
	for _, d in tr:GetChildren() do
		if d:IsA("BasePart") then
			addThing("trolley " .. tr.Name .. "." .. d.Name, d, "trolley")
		end
	end
end
for _, d in hub.Decor:GetChildren() do
	if string.sub(d.Name, 1, 11) == "BuntingLine" then
		for _, x in { -66, -54, 22, 66 } do -- d3-33's POLES (micro-pass C moved -22 to -54); each pole is measured by its 2 x 2 collider footprint
			local c = Vector2.new(x, d.Position.Z)
			things[#things + 1] = { `{d.Name} pole x={x}`, { c + Vector2.new(-1, -1), c + Vector2.new(1, -1), c + Vector2.new(1, 1), c + Vector2.new(-1, 1) }, "decor" }
		end
	elseif d.Name == "BuntingPoleColliders" or d.Name == "RecordsBoardRearFill" then
		-- invisible colliders of one union / one block: the poles are listed above through their lines; the fill closes the strip behind the Records Board (world/d3-58)
	elseif d:IsA("Model") then
		local post = d:FindFirstChild("Post")
		if post then
			addThing("decor " .. d.Name, post :: BasePart, "decor")
		end
	elseif d:IsA("BasePart") then
		addThing("decor " .. d.Name, d, "decor")
	end
end
for _, d in hub.Signpost:GetChildren() do
	if d:IsA("BasePart") then
		addThing("signpost " .. d.Name, d, "decor")
	end
end
for n = 1, 6 do
	for _, d in patches["Patch" .. n].Decor:GetChildren() do
		local p = if d:IsA("Model") then d:FindFirstChild("Post") else d
		if p and p:IsA("BasePart") then
			addThing(`Patch{n} decor {d.Name}`, p, "decor")
		end
	end
end
local worstByKind, offenders = {}, {}
for _, t in things do
	local m, who = nearestRoute(t[2])
	local k = t[3]
	if not worstByKind[k] or m < worstByKind[k][1] then
		worstByKind[k] = { m, t[1] .. " vs " .. who }
	end
	if m < 4 then
		table.insert(offenders, string.format("%s %.2f vs %s", t[1], m, who))
	end
end
for k, v in worstByKind do
	add(string.format("3 walks: nearest %s to any route: %.2f studs (%s); need >= 4", k, v[1], v[2]))
end
add(string.format("3 walks: %d things measured, %d under 4 studs %s", #things, #offenders, table.concat(offenders, " | ")))
-- landmarks vs the straight gate lines of the other landmark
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
add(string.format("3 landmarks vs the gate lines to the OTHER landmark: nearest %.2f studs (%s); need >= 6", worstLine, worstWho))

-- 4: landmark separation and the lawn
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
add(string.format("4 landmarks: smallest gap between footprints %.1f studs (%s); need >= 20", worstSep, sepWho))
local lawn = {}
for _, d in map:GetDescendants() do
	if d:IsA("BasePart") and d.Transparency < 1 and not d:IsDescendantOf(hub.Signpost) and not d:IsDescendantOf(hub.People) and not d:IsDescendantOf(paths) and not d:IsDescendantOf(patches) and not d:IsDescendantOf(map.Ground) and d.Parent ~= hub and not d:IsDescendantOf(hub.WeighStage) and not d:IsDescendantOf(hub.Podium) and not d:IsDescendantOf(hub.GrowerTrolleys) and not d:IsDescendantOf(hub.SeedStall) and not d:IsDescendantOf(hub.RecordsBoard) then
		local top = d.Position.Y + d.Size.Y / 2
		local c = d.Position
		if math.abs(c.X) <= 22 and math.abs(c.Z) <= 22 and top - 1 > 3.5 then
			table.insert(lawn, d:GetFullName():gsub("^Workspace%.Map%.", "") .. string.format(" height %.2f", top - 1))
		end
	end
end
add(string.format("4 lawn: parts over 3.5 studs inside x,z within +-22 other than the Signpost: %d %s", #lawn, table.concat(lawn, " | ")))
return table.concat(out, "\n")
