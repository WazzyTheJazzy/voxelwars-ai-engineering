assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d5-42-probe-blocker-surroundings.luau (world-builder, giant-pumpkin v2 drop 4 follow-up 125, trail fences; Edit, READ ONLY).
-- What stands in, beside or on the 28 plan boxes of the chosen blocker set (set 3 of d5-38: gate ends x cx+-6..10, z -49..-45.5; slabs x cx+-6..18, z -51..-49; corners (-65..-61 and 61..65, z -51..-47); south row mirrored)?
-- Lists every BasePart under Workspace (not the characters) whose bounding box touches a box inflated by 0.6 stud in plan (y -2..8): path, class, CanCollide, CanQuery, tags, size, position.
-- Also: the Hub.People NPC pivots and the Seed Cart route points nearest to any box; ProximityPrompt and ClickDetector host parts within 6 studs of a box; and Humanoid-sized free width left at each gate (the gate opening x cx+-6 stays open).
local CS = game:GetService("CollectionService")
local CX = { -44, 0, 44 }
local boxes: { { any } } = {}
local function addBox(name: string, x0: number, z0: number, x1: number, z1: number)
	table.insert(boxes, { name, x0, z0, x1, z1 })
	table.insert(boxes, { name .. "_S", x0, -z1, x1, -z0 })
end
for i, cx in CX do
	addBox(`P{i}_gateEast`, cx + 6, -49, cx + 10, -45.5)
	addBox(`P{i}_gateWest`, cx - 10, -49, cx - 6, -45.5)
	addBox(`P{i}_slabEast`, cx + 6, -51, cx + 18, -49)
	addBox(`P{i}_slabWest`, cx - 18, -51, cx - 6, -49)
end
addBox("cornerW", -65, -51, -61, -47)
addBox("cornerE", 61, -51, 65, -47)
local out = {}
local seen: { [Instance]: { string } } = {}
local op = OverlapParams.new()
op.FilterType = Enum.RaycastFilterType.Exclude
op.FilterDescendantsInstances = {}
op.RespectCanCollide = false
local function short(inst: Instance): string
	return (inst:GetFullName():gsub("^Workspace%.", ""))
end
for _, b in boxes do
	local x0, z0, x1, z1 = b[2] - 0.6, b[3] - 0.6, b[4] + 0.6, b[5] + 0.6
	local cf = CFrame.new((x0 + x1) / 2, 3, (z0 + z1) / 2)
	local size = Vector3.new(x1 - x0, 10, z1 - z0)
	for _, p in workspace:GetPartBoundsInBox(cf, size, op) do
		if p ~= workspace.Terrain and not p:IsDescendantOf(workspace.Map:FindFirstChild("Hub") and workspace.Map.Hub:FindFirstChild("People") or workspace.Terrain) then
			seen[p] = seen[p] or {}
			table.insert(seen[p], b[1])
		end
	end
end
local rows = {}
for p, names in seen do
	local tags = table.concat(CS:GetTags(p), ",")
	table.insert(rows, string.format("%s | %s cc=%s cq=%s size (%.1f, %.1f, %.1f) at (%.1f, %.1f, %.1f)%s | boxes: %s", short(p), p.ClassName, tostring(p.CanCollide), tostring(p.CanQuery), p.Size.X, p.Size.Y, p.Size.Z, p.Position.X, p.Position.Y, p.Position.Z, if tags ~= "" then " tags " .. tags else "", table.concat(names, " ")))
end
table.sort(rows)
table.insert(out, `PARTS touching the boxes (+0.6 stud): {#rows}`)
for _, r in rows do
	table.insert(out, "  " .. r)
end
-- prompts and click detectors near a box
local near = {}
for _, d in workspace:GetDescendants() do
	if d:IsA("ProximityPrompt") or d:IsA("ClickDetector") then
		local host = d.Parent
		local pos: Vector3? = nil
		if host and host:IsA("BasePart") then
			pos = host.Position
		elseif host and host:IsA("Attachment") then
			pos = host.WorldPosition
		end
		if pos then
			for _, b in boxes do
				local dx = math.max(b[2] - pos.X, 0, pos.X - b[4])
				local dz = math.max(b[3] - pos.Z, 0, pos.Z - b[5])
				local dist = math.sqrt(dx * dx + dz * dz)
				if dist <= 6 then
					table.insert(near, string.format("%s (%s) at (%.1f, %.1f, %.1f) is %.1f from %s", short(d), d.ClassName, pos.X, pos.Y, pos.Z, dist, b[1]))
					break
				end
			end
		end
	end
end
table.sort(near)
table.insert(out, `PROMPTS / CLICK DETECTORS within 6 studs (plan) of a box: {#near}`)
for _, r in near do
	table.insert(out, "  " .. r)
end
-- the nearest NPC pivot and cart route point to any box
local function nearest(pos: Vector3): (number, string)
	local best, who = math.huge, ""
	for _, b in boxes do
		local dx = math.max(b[2] - pos.X, 0, pos.X - b[4])
		local dz = math.max(b[3] - pos.Z, 0, pos.Z - b[5])
		local dist = math.sqrt(dx * dx + dz * dz)
		if dist < best then
			best, who = dist, b[1]
		end
	end
	return best, who
end
local people = workspace.Map.Hub:FindFirstChild("People")
if people then
	for _, m in people:GetChildren() do
		if m:IsA("Model") then
			local d, who = nearest(m:GetPivot().Position)
			if d <= 10 then
				table.insert(out, string.format("NPC %s pivot (%.1f, %.1f, %.1f) is %.1f from %s", m.Name, m:GetPivot().Position.X, m:GetPivot().Position.Y, m:GetPivot().Position.Z, d, who))
			end
		end
	end
end
local fp = workspace.Map:FindFirstChild("FairPaths")
if fp then
	local route = fp:FindFirstChild("CartRoute")
	local count, minD, minAt = 0, math.huge, ""
	if route then
		for _, w in route:GetDescendants() do
			if w:IsA("BasePart") or w:IsA("Attachment") then
				count += 1
				local pos = if w:IsA("BasePart") then w.Position else w.WorldPosition
				local d, who = nearest(pos)
				if d < minD then
					minD, minAt = d, string.format("%s at (%.1f, %.1f, %.1f) near %s", w.Name, pos.X, pos.Y, pos.Z, who)
				end
			end
		end
	end
	table.insert(out, string.format("CartRoute points: %d; nearest to a box: %.1f studs (%s)", count, minD, minAt))
	local cart = fp:FindFirstChild("SeedCart")
	if cart then
		table.insert(out, string.format("SeedCart %s pivot (%.1f, %.1f, %.1f)", cart.ClassName, cart:GetPivot().Position.X, cart:GetPivot().Position.Y, cart:GetPivot().Position.Z))
	end
end
return table.concat(out, "\n")
