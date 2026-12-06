assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d5-33-probe-navmesh-canquery.luau (world-builder, giant-pumpkin v2 drop 4 follow-up 125, trail fences; Edit; creates ONE temporary Part in Workspace.D5Temp and destroys it in the same call)
-- Does the navmesh (PathfindingService, the Trail agent) respect an invisible collidable block with CanQuery FALSE? A 12 x 6 x 3 block fills Patch2's gate opening (x -6..6, z -50..-47); the path asked is
-- from the gate front (0, 1.1, -45) to the aisle inside the patch (0, 1.1, -60). Three trials: no block, block CanQuery false, block CanQuery true. Also a 1-stud-thick version of the block (a fence's thickness).
local PFS = game:GetService("PathfindingService")
local AGENT = { AgentRadius = 2, AgentHeight = 5, AgentCanJump = false, WaypointSpacing = 4 }
local out = {}
local function ask(label: string)
	local path = PFS:CreatePath(AGENT)
	local ok = pcall(function()
		path:ComputeAsync(Vector3.new(0, 1.1, -45), Vector3.new(0, 1.1, -60))
	end)
	local len, n = 0, 0
	if ok and path.Status == Enum.PathStatus.Success then
		local prev
		for _, w in path:GetWaypoints() do
			if prev then
				len += (w.Position - prev).Magnitude
			end
			prev = w.Position
			n += 1
		end
	end
	table.insert(out, string.format("%-44s %s, %d waypoints, %.1f studs", label, if ok then tostring(path.Status):gsub("^Enum%.PathStatus%.", "") else "error", n, len))
end
local tmp = Instance.new("Folder")
tmp.Name = "D5Temp"
tmp.Parent = workspace
local ok, err = pcall(function()
	ask("no block")
	local p = Instance.new("Part")
	p.Name = "NavProbeBlock"
	p.Anchored = true
	p.Transparency = 1
	p.CanCollide = true
	p.CanQuery = false
	p.CanTouch = false
	p.Size = Vector3.new(12, 6, 3)
	p.CFrame = CFrame.new(0, 3, -48.5)
	p.Parent = tmp
	task.wait()
	ask("3-thick block, CanCollide true, CanQuery false")
	p.CanQuery = true
	task.wait()
	ask("3-thick block, CanCollide true, CanQuery true")
	p.CanQuery = false
	p.Size = Vector3.new(12, 6, 1)
	p.CFrame = CFrame.new(0, 3, -48.5)
	task.wait()
	ask("1-thick block, CanCollide true, CanQuery false")
	p.CanQuery = true
	task.wait()
	ask("1-thick block, CanCollide true, CanQuery true")
	p.CanQuery = false
	p.CanCollide = false
	p.Size = Vector3.new(12, 6, 3)
	p.CFrame = CFrame.new(0, 3, -48.5)
	task.wait()
	ask("3-thick block, CanCollide FALSE, CanQuery false")
end)
tmp:Destroy()
if not ok then
	table.insert(out, "ERROR: " .. tostring(err))
end
table.insert(out, "Workspace.D5Temp left: " .. tostring(workspace:FindFirstChild("D5Temp") ~= nil))
return table.concat(out, "\n")
