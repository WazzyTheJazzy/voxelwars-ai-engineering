assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-99-verify-walkable.luau (world-builder, giant-pumpkin v2 drop 4 follow-up 125; Edit via execute_luau): "the North Walk, the patch gates and aisles, every slot's reach, the stall, stage and podium marks, and the
-- cart road keep their walkable width". Measured with a 2 x 5 x 2 body (a Humanoid is 2 wide), the three blockers OFF (CanCollide false, then restored and asserted) and ON, NPC rigs INCLUDED (Fairgoer4 was in the walk):
--   1 gate passages    each of the six gates, a body at x = cx-4.9, cx, cx+4.9 swept through the gate (z 62 .. 38 on the side of the row): no hit expected (the 12-stud opening and the 8-stud aisle stay open)
--   2 walk lanes       the North Walk and the South Walk swept end to end (x -108 .. 92) at z = +-41.5 (the centre line), +-44.4 (the gate-front strip, 0.1 stud clear of the blockers' south face), +-38 and +-36.5; where a
--                      sweep is stopped by something it is listed and the sweep goes on 3 studs past it, so a lane is read to its end: the same list expected with the blockers off and on
--   3 standing spots   a probe part the size of a standing body (2 x 5 x 2, feet at y 1.1 + 0.6) on every PromptAnchor (5 per patch), ArrivalPoint, HostMark, the stall's CustomerMark, the podium's marks, the six TendAnchors
--                      and the SpawnLocations, tested with GetPartsInPart against the parts' real collision shapes (not their bounding boxes, which for a long union overlap everything): the same list expected off and on
--   4 reach            the smallest plan distance from each slot PromptAnchor to a blocker box, and the range of the slot prompts
local map = workspace:WaitForChild("Map")
local blockers = { map.FairPaths.TrailFence_North, map.FairPaths.TrailFence_South, map.FestivalField.TrailFence_PrizeBoardPost }
local out = {}
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
params.FilterDescendantsInstances = {}
params.RespectCanCollide = true
local BODY = Vector3.new(2, 5, 2)
local CX = { -44, 0, 44 }
local function short(inst: Instance): string
	return (inst:GetFullName():gsub("^Workspace%.Map%.", ""))
end
local function sweep(from: Vector3, to: Vector3): string?
	local d = Vector3.new(to.X - from.X, 0, to.Z - from.Z)
	local hit = workspace:Blockcast(CFrame.new(from.X, 1.1 + 0.6 + BODY.Y / 2, from.Z), BODY, d, params)
	return if hit then string.format("%s at (%.1f, %.1f)", short(hit.Instance), hit.Position.X, hit.Position.Z) else nil
end
local function lane(z: number): { string }
	local hits: { string } = {}
	local x = -108
	for _ = 1, 40 do
		if x >= 92 then
			break
		end
		local hit = workspace:Blockcast(CFrame.new(x, 1.1 + 0.6 + BODY.Y / 2, z), BODY, Vector3.new(92 - x, 0, 0), params)
		if not hit then
			break
		end
		table.insert(hits, string.format("%s at x %.1f", short(hit.Instance), hit.Position.X))
		x = math.max(x + 1, hit.Position.X + 3)
	end
	return hits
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
local probe = Instance.new("Part")
probe.Name = "D5Probe"
probe.Size = BODY
probe.Anchored = true
probe.CanCollide = false
probe.CanQuery = false
probe.Transparency = 1
probe.Parent = workspace
local function standing(name: string, pos: Vector3): string?
	probe.CFrame = CFrame.new(pos.X, 1.1 + 0.6 + BODY.Y / 2, pos.Z)
	local op = OverlapParams.new()
	op.FilterType = Enum.RaycastFilterType.Exclude
	op.FilterDescendantsInstances = { probe }
	op.RespectCanCollide = true
	local names = {}
	for _, p in workspace:GetPartsInPart(probe, op) do
		if p ~= workspace.Terrain then
			table.insert(names, short(p))
		end
	end
	table.sort(names)
	return if #names > 0 then `{name}: {table.concat(names, ", ")}` else nil
end
local marks: { { any } } = {}
for n = 1, 6 do
	local patch = map.Patches["Patch" .. n]
	table.insert(marks, { `Patch{n}.Gate.ArrivalPoint`, patch.Gate.ArrivalPoint.Position })
	table.insert(marks, { `Patch{n}.Gate.HostMark`, patch.Gate.HostMark.Position })
	for s = 1, 5 do
		table.insert(marks, { `Patch{n}.Slot{s}.PromptAnchor`, patch["Slot" .. s].PromptAnchor.Position })
	end
end
for _, path in { "Hub.SeedStall.CustomerMark", "Hub.Podium.ViewMark", "Hub.Podium.PodiumMark" } do
	local cur: Instance? = map
	for seg in string.gmatch(path, "[^.]+") do
		cur = if cur then cur:FindFirstChild(seg) else nil
	end
	if cur and cur:IsA("BasePart") then
		table.insert(marks, { path, cur.Position })
	else
		table.insert(out, path .. ": not found (skipped)")
	end
end
for k = 1, 6 do
	table.insert(marks, { `PrizeBeds.Bed{k}.TendAnchor`, map.FestivalField.PrizeBeds["Bed" .. k].TendAnchor.Position })
end
for _, d in workspace:GetDescendants() do
	if d:IsA("SpawnLocation") then
		table.insert(marks, { short(d), d.Position })
	end
end

local results: { [string]: { string } } = {}
local ok, err = pcall(function()
	for _, state in { "off", "on" } do
		setBlockers(state == "on")
		local lines = {}
		for n, cx in CX do
			for _, sgn in { -1, 1 } do
				for _, dx in { -4.9, 0, 4.9 } do
					local hit = sweep(Vector3.new(cx + dx, 1.1, sgn * 62), Vector3.new(cx + dx, 1.1, sgn * 38))
					if hit then
						table.insert(lines, `gate P{if sgn < 0 then n else n + 3} x {cx + dx}: {hit}`)
					end
				end
			end
		end
		for _, sgn in { -1, 1 } do
			for _, z in { 41.5, 44.4, 38, 36.5 } do
				for _, h in lane(sgn * z) do
					table.insert(lines, `lane z {sgn * z}: {h}`)
				end
			end
		end
		for _, m in marks do
			local s = standing(m[1], m[2])
			if s then
				table.insert(lines, "stand " .. s)
			end
		end
		results[state] = lines
	end
end)
probe:Destroy()
for _, b in blockers do
	b.CanCollide = true
end
task.wait()
for _, b in blockers do
	assert(b.CanCollide and not b.CanQuery, b.Name .. " not restored")
end
if not ok then
	table.insert(out, "ERROR: " .. tostring(err))
end
for _, state in { "off", "on" } do
	local lines = results[state] or {}
	table.insert(out, `blockers {state}: {#lines} blocked sweep(s), lane stop(s) and occupied standing spot(s)`)
	for _, l in lines do
		table.insert(out, "   " .. l)
	end
end
local same = results.off ~= nil and results.on ~= nil and #results.off == #results.on
if same then
	for i, l in results.off do
		if l ~= results.on[i] then
			same = false
		end
	end
end
table.insert(out, "lists off and on identical: " .. tostring(same))
-- the reach of each slot: the nearest blocker box (plan)
local rects = {}
for _, cx in CX do
	table.insert(rects, { cx + 6, -49, cx + 10, -45.5 })
	table.insert(rects, { cx - 10, -49, cx - 6, -45.5 })
	table.insert(rects, { cx + 6, -51, cx + 18, -49 })
	table.insert(rects, { cx - 18, -51, cx - 6, -49 })
end
for i = #rects, 1, -1 do
	table.insert(rects, { rects[i][1], -rects[i][4], rects[i][3], -rects[i][2] })
end
local nearest, who = math.huge, ""
local range = 0
for n = 1, 6 do
	for s = 1, 5 do
		local anchor = map.Patches["Patch" .. n]["Slot" .. s].PromptAnchor
		for _, d in anchor:GetChildren() do
			if d:IsA("ProximityPrompt") then
				range = math.max(range, d.MaxActivationDistance)
			end
		end
		for _, b in rects do
			local dx = math.max(b[1] - anchor.Position.X, 0, anchor.Position.X - b[3])
			local dz = math.max(b[2] - anchor.Position.Z, 0, anchor.Position.Z - b[4])
			local dist = math.sqrt(dx * dx + dz * dz)
			if dist < nearest then
				nearest, who = dist, `Patch{n}.Slot{s}`
			end
		end
	end
end
table.insert(out, string.format("reach: the nearest a slot PromptAnchor comes to a blocker box is %.1f studs (%s); the largest MaxActivationDistance on a slot prompt is %.1f; Workspace.D5Probe left: %s", nearest, who, range, tostring(workspace:FindFirstChild("D5Probe") ~= nil)))
return table.concat(out, "\n")
