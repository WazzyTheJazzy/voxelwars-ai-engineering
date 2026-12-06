-- v2-99-verify.luau  (world-builder, giant-pumpkin v2 drop 1)  READ ONLY except a temporary PivotTo of the seed cart (restored), run after v2-01..10 (v2-98 holds the part A camera and sign proofs)
-- Whole-map verification: zone counts against the budget, tags, anchoring, default names, thin and phantom solids, scripts under Map, spawn, NPC placement and clearance from the spawn walk lanes, precise overlaps of the
-- new pieces, PathfindingService from the spawn to the six arrival points, the customer mark, the stage steps and the board front, and the seed cart's ten parts swept along its route (precise, both headings at every vertex).
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
local out = {}
local CS = game:GetService("CollectionService")
local map = workspace.Map
local function f(v)
	return string.format("(%.2f, %.2f, %.2f)", v.X, v.Y, v.Z)
end
local function short(inst)
	return (inst:GetFullName():gsub("Workspace.Map.", ""))
end
local function inRig(inst)
	local p = inst.Parent
	while p and p ~= map do
		if p:IsA("Model") and p:FindFirstChildOfClass("Humanoid") then
			return true
		end
		p = p.Parent
	end
	return false
end
local GROUND = { Grass = true, PlazaFloor = true, WestPath = true, EastPath = true, Aisle = true, PlazaBorder = true }

-- ===== 1. counts =====
local total, zones = 0, {}
for _, z in ipairs(map:GetChildren()) do
	local n = 0
	for _, d in ipairs(z:GetDescendants()) do
		if d:IsA("BasePart") then
			n += 1
		end
	end
	zones[#zones + 1] = z.Name .. "=" .. n
	total += n
end
out[#out + 1] = "TOTAL PART COUNT (Workspace.Map BaseParts): " .. total .. " / 520 (hard limit 1,200) | " .. table.concat(zones, " ")

-- ===== 2. tags =====
local tagLine = {}
for _, t in ipairs({ "Patch", "PatchSlot", "SeasonalDecor", "CameraPoint", "FairNpc", "FreePatchDecor" }) do
	tagLine[#tagLine + 1] = t .. "=" .. #CS:GetTagged(t)
end
out[#out + 1] = "tags: " .. table.concat(tagLine, " ") .. " (expect 6 30 75 5 6 6)"
local npcAttr = {}
for _, rig in ipairs(CS:GetTagged("FairNpc")) do
	npcAttr[#npcAttr + 1] = rig.Name .. "[" .. tostring(rig:GetAttribute("Role")) .. "/" .. tostring(rig:GetAttribute("Home")) .. "]"
end
table.sort(npcAttr)
out[#out + 1] = "FairNpc: " .. table.concat(npcAttr, " ")

-- ===== 3. anchoring, names, thin/phantom solids, scripts, spawn =====
local unanchored, defaultNames, thin, phantom, scripts = {}, {}, {}, {}, {}
local rigParts, rigUnanchored, rigHandles, rigCollide = 0, 0, 0, 0
for _, inst in ipairs(map:GetDescendants()) do
	if inst:IsA("LuaSourceContainer") then
		scripts[#scripts + 1] = inst:GetFullName()
	end
	if inRig(inst) then
		if inst:IsA("BasePart") then
			rigParts += 1
			if not inst.Anchored then
				rigUnanchored += 1
			end
			if inst.CanCollide then
				rigCollide += 1
			end
			if inst.Name == "Handle" then
				rigHandles += 1
			end
		end
	else
		if inst.Name == inst.ClassName and inst.ClassName ~= "SpawnLocation" then
			defaultNames[#defaultNames + 1] = inst:GetFullName()
		end
		if inst:IsA("BasePart") then
			if not inst.Anchored then
				unanchored[#unanchored + 1] = inst:GetFullName()
			end
			local s = { inst.Size.X, inst.Size.Y, inst.Size.Z }
			table.sort(s)
			if inst.CanCollide and s[1] < 1 then
				thin[#thin + 1] = inst:GetFullName()
			elseif not inst.CanCollide and s[1] <= 2 and s[2] >= 4 and #CS:GetTags(inst) == 0 and inst.Transparency < 1 then
				phantom[#phantom + 1] = short(inst)
			end
		end
	end
end
out[#out + 1] = "scripts under Map: " .. #scripts .. (#scripts > 0 and (" " .. table.concat(scripts, ", ")) or "")
out[#out + 1] = "unanchored (outside the NPC rigs): " .. #unanchored .. (#unanchored > 0 and (" " .. table.concat(unanchored, ", ")) or "")
out[#out + 1] = string.format("NPC rigs: %d BaseParts, %d unanchored (limbs and accessory handles by design), %d accessory handles, %d CanCollide", rigParts, rigUnanchored, rigHandles, rigCollide)
local rootsAnchored = 0
for _, rig in ipairs(CS:GetTagged("FairNpc")) do
	if rig.HumanoidRootPart.Anchored then
		rootsAnchored += 1
	end
end
out[#out + 1] = "HumanoidRootParts anchored: " .. rootsAnchored .. " / " .. #CS:GetTagged("FairNpc")
out[#out + 1] = "default-named instances (outside rigs): " .. #defaultNames .. (#defaultNames > 0 and (" " .. table.concat(defaultNames, ", ")) or "")
out[#out + 1] = "thin solids (CanCollide, under 1 stud, outside rigs): " .. #thin .. (#thin > 0 and (" " .. table.concat(thin, ", ")) or "")
local phantomCount = {}
for _, n in ipairs(phantom) do
	phantomCount[n] = true
end
local pl = {}
for k in pairs(phantomCount) do
	pl[#pl + 1] = k
end
table.sort(pl)
out[#out + 1] = "untagged non-colliding slabs (decor and trim, not floors): " .. #phantom .. " | " .. table.concat(pl, "; ")
local spawns, enabled = 0, 0
for _, d in ipairs(workspace:GetDescendants()) do
	if d:IsA("SpawnLocation") then
		spawns += 1
		if d.Enabled then
			enabled += 1
		end
	end
end
out[#out + 1] = "SpawnLocations: " .. spawns .. " (enabled " .. enabled .. ") at " .. f(map.Hub.SpawnLocation.Position)

-- ===== 4. NPCs: precise overlaps with other geometry, and clearance from the walk lanes =====
local people = map.Hub.People
local function distSeg(p, a, b)
	local ab = b - a
	local t = math.clamp((p - a):Dot(ab) / math.max(ab:Dot(ab), 1e-6), 0, 1)
	return (p - (a + ab * t)).Magnitude
end
local PFS = game:GetService("PathfindingService")
local start = Vector3.new(0, 3.2, 0)
local cartStop = map.FairPaths.CartRoute.CartStop.Position
local laneTargets = { map.Hub.SeedStall.CustomerMark.Position + Vector3.new(0, 2.2, 0), Vector3.new(0, 3.2, 12), Vector3.new(19, 3.2, 0) }
for i = 1, 6 do
	table.insert(laneTargets, map.Patches["Patch" .. i].Gate.ArrivalPoint.Position - Vector3.new(0, 0.8, 0))
end
local lanes, laneStatus = {}, {}
for i, t in ipairs(laneTargets) do
	local path = PFS:CreatePath({ AgentRadius = 2, AgentHeight = 5, AgentCanJump = true })
	local ok = pcall(function()
		path:ComputeAsync(start, t)
	end)
	laneStatus[#laneStatus + 1] = (ok and path.Status == Enum.PathStatus.Success) and "Success" or "FAIL"
	if ok and path.Status == Enum.PathStatus.Success then
		local pts = {}
		for _, w in ipairs(path:GetWaypoints()) do
			table.insert(pts, Vector3.new(w.Position.X, 0, w.Position.Z))
		end
		table.insert(lanes, pts)
	end
end
local straight = {
	{ Vector3.new(0, 0, 0), Vector3.new(-28, 0, 0) }, { Vector3.new(0, 0, 0), Vector3.new(28, 0, 0) },
	{ Vector3.new(0, 0, 0), Vector3.new(0, 0, -11) }, { Vector3.new(0, 0, 0), Vector3.new(0, 0, 9) },
}
out[#out + 1] = "PathfindingService from the spawn to CustomerMark, stage steps, board front, Patch1..6 arrival points: " .. table.concat(laneStatus, " ")
for _, rig in ipairs(people:GetChildren()) do
	local hrp = rig.HumanoidRootPart
	local p = Vector3.new(hrp.Position.X, 0, hrp.Position.Z)
	local straightBest, laneBest = math.huge, math.huge
	for _, l in ipairs(straight) do
		straightBest = math.min(straightBest, distSeg(p, l[1], l[2]))
	end
	straightBest = math.min(straightBest, (Vector3.new(math.clamp(p.X, -4, 4), 0, math.clamp(p.Z, 9, 11)) - p).Magnitude)
	for _, r in ipairs(lanes) do
		for i = 1, #r - 1 do
			laneBest = math.min(laneBest, distSeg(p, r[i], r[i + 1]))
		end
	end
	local op = OverlapParams.new()
	op.FilterType = Enum.RaycastFilterType.Exclude
	op.FilterDescendantsInstances = { rig }
	local hits = {}
	for _, part in ipairs(rig:GetDescendants()) do
		if part:IsA("BasePart") then
			for _, other in ipairs(workspace:GetPartsInPart(part, op)) do
				if not GROUND[other.Name] and not inRig(other) then
					hits[short(other)] = true
				end
			end
		end
	end
	local hl = {}
	for k in pairs(hits) do
		hl[#hl + 1] = k
	end
	table.sort(hl)
	out[#out + 1] = string.format("  %s root %s feet y %.2f facing %s: straight lines (z=0 mouths, stall front, steps) %.1f | spawn paths %.1f | precise overlaps: %s", rig.Name, f(hrp.Position), hrp.Position.Y - hrp.Size.Y / 2 - rig.Humanoid.HipHeight, f(hrp.CFrame.LookVector), straightBest, laneBest, #hl == 0 and "none" or table.concat(hl, ", "))
end

-- ===== 5. precise overlaps of the new world pieces with collidable solids =====
local function overlapsSolids(inst)
	local op = OverlapParams.new()
	op.FilterType = Enum.RaycastFilterType.Exclude
	op.FilterDescendantsInstances = { map.Ground }
	local names = {}
	for _, part in ipairs(workspace:GetPartsInPart(inst, op)) do
		if part.CanCollide and part ~= inst then
			names[short(part)] = true
		end
	end
	local l = {}
	for k in pairs(names) do
		l[#l + 1] = k
	end
	return l
end
local checks = {
	{ "Hub.SeedStall.CustomerMark", map.Hub.SeedStall.CustomerMark },
	{ "Hub.WeighStage.WeighCameraMark", map.Hub.WeighStage.WeighCameraMark },
	{ "Hub.LeafSource", map.Hub.LeafSource },
}
for _, t in ipairs(map.Hub.WeighStage.ScaleTower:GetChildren()) do
	table.insert(checks, { "Hub.WeighStage.ScaleTower." .. t.Name, t })
end
for i = 1, 6 do
	local g = map.Patches["Patch" .. i].Gate
	table.insert(checks, { "Patch" .. i .. ".Gate.ArrivalPoint", g.ArrivalPoint })
	table.insert(checks, { "Patch" .. i .. ".Gate.SpawnCameraMark", g.SpawnCameraMark })
	table.insert(checks, { "Patch" .. i .. ".Gate.HostMark", g.HostMark })
end
local buried = {}
for _, c in ipairs(checks) do
	local l = overlapsSolids(c[2])
	if #l > 0 then
		buried[#buried + 1] = c[1] .. " overlaps " .. table.concat(l, ",")
	end
end
-- the crates: a probe shrunk 0.06 on every side (a touching face is not an overlap)
local probes = Instance.new("Folder")
probes.Name = "V2Probe_Temp"
probes.Parent = workspace
for i = 1, 4 do
	local c = map.Hub.SeedStall.Crates["Crate" .. i]
	local probe = Instance.new("Part")
	probe.Anchored = true
	probe.CanCollide = false
	probe.Transparency = 1
	probe.Size = c.Size - Vector3.new(0.12, 0.12, 0.12)
	probe.CFrame = c.CFrame
	probe.Parent = probes
	local op = OverlapParams.new()
	op.FilterType = Enum.RaycastFilterType.Exclude
	op.FilterDescendantsInstances = { probes, c }
	local hits = {}
	for _, other in ipairs(workspace:GetPartsInPart(probe, op)) do
		hits[#hits + 1] = short(other)
	end
	if #hits > 0 then
		buried[#buried + 1] = c.Name .. " overlaps " .. table.concat(hits, ",")
	end
end
probes:Destroy()
out[#out + 1] = "marks, crates (shrunk probe) and tower overlapping any other part (precise): " .. (#buried == 0 and "none" or table.concat(buried, " | "))

-- ===== 6. the seed cart =====
local cart = map.FairPaths.SeedCart
local cartLoose = 0
local cartParts = 0
for _, d in ipairs(cart:GetDescendants()) do
	if d:IsA("BasePart") then
		cartParts += 1
		if d.CanCollide or d.CanQuery or d.CanTouch or not d.Anchored then
			cartLoose += 1
		end
	end
end
out[#out + 1] = "SeedCart: " .. cartParts .. " parts, " .. cartLoose .. " that collide, query, touch or are unanchored; pivot " .. f(cart:GetPivot().Position) .. " (route start " .. f(map.FairPaths.CartRoute.Waypoint01.Position) .. ")"
local route = {}
for _, p in ipairs(map.FairPaths.CartRoute:GetChildren()) do
	route[p:GetAttribute("RouteIndex")] = p.Position
end
local home = cart:GetPivot()
local cop = OverlapParams.new()
cop.FilterType = Enum.RaycastFilterType.Exclude
cop.FilterDescendantsInstances = { cart, map.FairPaths.CartRoute, map.FairPaths.LeafSourceWest, map.FairPaths.LeafSourceEast, map.Hub.LeafSource }
local sweep, poses = {}, 0
local function pose(pos, dir)
	poses += 1
	cart:PivotTo(CFrame.lookAt(pos, pos + dir))
	for _, p in ipairs(cart:GetDescendants()) do
		if p:IsA("BasePart") then
			for _, other in ipairs(workspace:GetPartsInPart(p, cop)) do
				if not GROUND[other.Name] then
					sweep[p.Name .. " x " .. short(other)] = true
				end
			end
		end
	end
end
for i = 2, #route do
	local a, b = route[i - 1], route[i]
	local dir = (b - a).Unit
	local len = (b - a).Magnitude
	local d = 0
	while d <= len do
		pose(a + dir * d, dir)
		d += 1
	end
	pose(b, dir)
	if route[i + 1] then
		pose(b, (route[i + 1] - b).Unit)
	end
end
cart:PivotTo(home)
local sl = {}
for k in pairs(sweep) do
	sl[#sl + 1] = k
end
table.sort(sl)
out[#out + 1] = "cart parts swept at " .. poses .. " poses along the route (every 1 stud, both headings at every vertex; precise; ground slabs excepted): " .. (#sl == 0 and "no overlaps" or table.concat(sl, "; "))
local stop = route[#route]
local nose = stop + Vector3.new(11, 0, 0)
out[#out + 1] = string.format("CartStop %s: pony nose x %.1f z %.1f..%.1f; counter front z -14 (x -7..7); CustomerMark %s is %.1f from the stop and %.1f from the nose; cart restored at %s", f(stop), nose.X, nose.Z - 1, nose.Z + 1, f(map.Hub.SeedStall.CustomerMark.Position), (stop - map.Hub.SeedStall.CustomerMark.Position).Magnitude, (nose - map.Hub.SeedStall.CustomerMark.Position).Magnitude, f(cart:GetPivot().Position))
return table.concat(out, "\n")
