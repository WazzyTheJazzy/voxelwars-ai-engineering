assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d5-41-probe-walk-clearance.luau (world-builder, giant-pumpkin v2 drop 4 follow-up 125, trail fences; Edit; creates temporary Parts in Workspace.D5Temp and destroys them in the same call).
-- d5-39 showed the planner's legs run 0.1-0.4 stud INSIDE the south face of the candidate blocker (z -45.5) over the North Walk. d5-35 showed 2.1+ studs of clearance over open terrain.
-- Is it the blocker's vertical span? A 4 x 5 x 4 box at (x 20..24, z -44..-40) over the North Walk (floor top y 1) is built three ways and a path is planned past it along z -42:
--   A  y 0..6 (the d5-37..39 candidates: bottom below the floor top, crossing the floor part)
--   B  y 1..7 (sitting on the floor top)
--   C  y -5..6 (through the floor)
-- plus the same B on the open terrain beside the walk (x 120..124, z 0..4 is open ground? the cart road is elsewhere: we use the walk only).
-- For each the waypoints are printed with their plan distance to the box (0 = on its face; a negative distance = inside) and the smallest distance.
local PFS = game:GetService("PathfindingService")
local AGENT = { AgentRadius = 2, AgentHeight = 5, AgentCanJump = false, WaypointSpacing = 4 }
local out = {}
local tmp = Instance.new("Folder")
tmp.Name = "D5Temp"
tmp.Parent = workspace
local function box(name: string, x0: number, z0: number, x1: number, z1: number, y0: number, y1: number, canQuery: boolean): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Transparency = 1
	p.CanCollide = true
	p.CanQuery = canQuery
	p.Size = Vector3.new(x1 - x0, y1 - y0, z1 - z0)
	p.CFrame = CFrame.new((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2)
	p.Parent = tmp
	return p
end
local function signedDist(p: Vector3, x0: number, z0: number, x1: number, z1: number): number
	local dx = math.max(x0 - p.X, 0, p.X - x1)
	local dz = math.max(z0 - p.Z, 0, p.Z - z1)
	if dx == 0 and dz == 0 then
		return -math.min(p.X - x0, x1 - p.X, p.Z - z0, z1 - p.Z)
	end
	return math.sqrt(dx * dx + dz * dz)
end
local function route(label: string, from: Vector3, to: Vector3, x0: number, z0: number, x1: number, z1: number)
	local path = PFS:CreatePath(AGENT)
	local ok = pcall(function()
		path:ComputeAsync(from, to)
	end)
	if not (ok and path.Status == Enum.PathStatus.Success) then
		table.insert(out, `{label}: {if ok then tostring(path.Status) else "error"}`)
		return
	end
	local minD, parts = math.huge, {}
	for _, wp in path:GetWaypoints() do
		local d = signedDist(wp.Position, x0, z0, x1, z1)
		minD = math.min(minD, d)
		table.insert(parts, string.format("(%.1f,%.1f)%.2f", wp.Position.X, wp.Position.Z, d))
	end
	table.insert(out, string.format("%s: %d waypoints, smallest signed distance to the box %.2f | %s", label, #parts, minD, table.concat(parts, " ")))
end
local ok, err = pcall(function()
	for _, v in {
		{ "A y 0..6 CanQuery true", 0, 6, true },
		{ "A y 0..6 CanQuery false", 0, 6, false },
		{ "B y 1..7 CanQuery false", 1, 7, false },
		{ "C y -5..6 CanQuery false", -5, 6, false },
		{ "D y 0.5..6.5 CanQuery false", 0.5, 6.5, false },
	} do
		local b = box("Probe", 20, -44, 24, -40, v[2], v[3], v[4])
		task.wait()
		route(`{v[1]}, z -42 straight past (10 -> 34)`, Vector3.new(10, 1.1, -42), Vector3.new(34, 1.1, -42), 20, -44, 24, -40)
		route(`{v[1]}, z -44.5 hugging (10 -> 34)`, Vector3.new(10, 1.1, -44.5), Vector3.new(34, 1.1, -44.5), 20, -44, 24, -40)
		route(`{v[1]}, z -39.5 hugging the south side (10 -> 34)`, Vector3.new(10, 1.1, -39.5), Vector3.new(34, 1.1, -39.5), 20, -44, 24, -40)
		b:Destroy()
	end
end)
tmp:Destroy()
if not ok then
	table.insert(out, "ERROR: " .. tostring(err))
end
table.insert(out, "Workspace.D5Temp left: " .. tostring(workspace:FindFirstChild("D5Temp") ~= nil))
return table.concat(out, "\n")
