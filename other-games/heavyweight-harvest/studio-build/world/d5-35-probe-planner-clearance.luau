assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d5-35-probe-planner-clearance.luau (world-builder, giant-pumpkin v2 drop 4 follow-up 125, trail fences; Edit; creates temporary Parts in Workspace.D5Temp over open flat ground at x 270..300, z -30..30 and destroys them in the same call)
-- How close does the Trail agent's planned path (radius 2, height 5, no jump) come to a collidable wall it has to go round? A wall of thickness T (1, 2, 3, 4) stands 24 studs long along z at x 285 (z -12..12, y 0..6);
-- the path asked goes from (272, 0.5, 0) to (298, 0.5, 0), round either end. For each T the waypoints are printed with their distance in plan to the wall's box (0 = on its face) and the smallest distance.
-- Then the same wall's END turned into a corner pocket test: two walls at right angles with a 1.5-stud and a 2.5-stud gap, to see which gaps the planner will route through.
local PFS = game:GetService("PathfindingService")
local AGENT = { AgentRadius = 2, AgentHeight = 5, AgentCanJump = false, WaypointSpacing = 4 }
local out = {}
local tmp = Instance.new("Folder")
tmp.Name = "D5Temp"
tmp.Parent = workspace
local function wall(name: string, cx: number, cz: number, sx: number, sz: number): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Transparency = 1
	p.CanCollide = true
	p.CanQuery = false
	p.Size = Vector3.new(sx, 6, sz)
	p.CFrame = CFrame.new(cx, 3, cz)
	p.Parent = tmp
	return p
end
local function distToBox(p: Vector3, w: BasePart): number
	local lo, hi = w.Position - w.Size / 2, w.Position + w.Size / 2
	local dx = math.max(lo.X - p.X, 0, p.X - hi.X)
	local dz = math.max(lo.Z - p.Z, 0, p.Z - hi.Z)
	return math.sqrt(dx * dx + dz * dz)
end
local function route(label: string, from: Vector3, to: Vector3, w: { BasePart })
	local path = PFS:CreatePath(AGENT)
	local ok = pcall(function()
		path:ComputeAsync(from, to)
	end)
	if not (ok and path.Status == Enum.PathStatus.Success) then
		table.insert(out, `{label}: {if ok then tostring(path.Status) else "error"}`)
		return
	end
	local wps = path:GetWaypoints()
	local minD, parts = math.huge, {}
	for i, wp in wps do
		local d = math.huge
		for _, b in w do
			d = math.min(d, distToBox(wp.Position, b))
		end
		minD = math.min(minD, d)
		parts[#parts + 1] = string.format("(%.1f,%.1f)%.2f", wp.Position.X, wp.Position.Z, d)
	end
	table.insert(out, string.format("%s: %d waypoints, smallest distance to a wall box %.2f | %s", label, #wps, minD, table.concat(parts, " ")))
end
local ok, err = pcall(function()
	for _, T in { 1, 2, 3, 4 } do
		local w = wall("W" .. T, 285, 0, T, 24)
		task.wait()
		route(`wall {T} thick, round its end`, Vector3.new(272, 0.5, 0), Vector3.new(298, 0.5, 0), { w })
		w:Destroy()
	end
	-- a free-standing 2 x 2 pillar and a 1 x 1 post in the way
	for _, T in { 1, 2, 3 } do
		local w = wall("Post" .. T, 285, 0, T, T)
		task.wait()
		route(`{T} x {T} pillar dead ahead`, Vector3.new(272, 0.5, 0), Vector3.new(298, 0.5, 0), { w })
		w:Destroy()
	end
	-- an L: two 1-thick walls meeting at a corner, a path that has to go round the outside of the corner
	local a = wall("LA", 285, 0, 1, 20)
	local b = wall("LB", 294.5, -9.5, 20, 1)
	task.wait()
	route("L corner (1-thick walls), round the outside", Vector3.new(278, 0.5, 14), Vector3.new(300, 0.5, -14), { a, b })
	a:Destroy()
	b:Destroy()
	-- a 4 x 4 block corner
	local c = wall("C4", 285, 0, 4, 4)
	task.wait()
	route("4 x 4 block, diagonal past its corner", Vector3.new(278, 0.5, 8), Vector3.new(292, 0.5, -8), { c })
	c:Destroy()
end)
tmp:Destroy()
if not ok then
	table.insert(out, "ERROR: " .. tostring(err))
end
table.insert(out, "Workspace.D5Temp left: " .. tostring(workspace:FindFirstChild("D5Temp") ~= nil))
return table.concat(out, "\n")
