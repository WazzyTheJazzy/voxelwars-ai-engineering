assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d5-08-terrain-detail.luau (world-builder, giant-pumpkin v2 drop 5 step 0: the world audit, report 120). READ-ONLY (Edit). Writes nothing.
-- Terrain profiles at 1-stud spacing (rays against Workspace.Terrain only) for the places the 10-stud scan (d5-04) raised questions:
--   A the windmill hill's west flank along z 150 (x 250..330): are its tiers real 8-stud walls or can a player walk up?
--   B a low-ring mesa's edge along z -510 (x 0..110)
--   C the duck pond along x -3 (z -175..-140) and along z -157 (x -28..22): the bank, the water, the way out
--   D the far hill nearest the boundary on the east (x 560..640 along z 0 and z 200)
-- and the jumping agent's path to the windmill's foot: its waypoints with a Jump action, with the height they climb.
local PathfindingService = game:GetService("PathfindingService")
local terrain = workspace.Terrain
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Include
rp.FilterDescendantsInstances = { terrain }
rp.IgnoreWater = false

local out = {}
local function profile(label: string, axis: string, fixed: number, from: number, to: number, step: number)
	local cells = {}
	local prev
	for t = from, to, step do
		local x, z = if axis == "x" then t else fixed, if axis == "x" then fixed else t
		local hit = workspace:Raycast(Vector3.new(x, 300, z), Vector3.new(0, -600, 0), rp)
		if hit then
			local mark = if hit.Material == Enum.Material.Water then "~" else ""
			local y = hit.Position.Y
			local d = if prev then y - prev else 0
			table.insert(cells, string.format("%d:%.1f%s%s", t, y, mark, if math.abs(d) >= 1.5 then string.format("[%+.1f]", d) else ""))
			prev = y
		else
			table.insert(cells, string.format("%d:none", t))
		end
	end
	table.insert(out, label .. " (" .. axis .. " along, fixed " .. (if axis == "x" then "z " else "x ") .. fixed .. "): " .. table.concat(cells, " "))
end
profile("A windmill hill west flank", "x", 150, 250, 330, 1)
profile("A windmill hill north flank", "z", 355, 85, 165, 1)
profile("B low-ring mesa", "x", -510, 0, 110, 1)
profile("C pond, north-south", "z", -3, -176, -138, 1)
profile("C pond, east-west", "x", -157, -30, 24, 1)
profile("D east far hill along z 0", "x", 0, 560, 640, 2)
profile("D east far hill along z 200", "x", 200, 540, 640, 2)

-- the jumping agent's way to the windmill hill top
do
	local path = PathfindingService:CreatePath({ AgentRadius = 2, AgentHeight = 5, AgentCanJump = true, AgentCanClimb = false })
	local ok = pcall(function() path:ComputeAsync(Vector3.new(250, 0.5, 150), Vector3.new(352, 24.5, 150)) end)
	if ok and path.Status == Enum.PathStatus.Success then
		local wps = path:GetWaypoints()
		local jumps = {}
		for i, w in ipairs(wps) do
			if w.Action == Enum.PathWaypointAction.Jump then
				local before = wps[i - 1] and wps[i - 1].Position.Y or w.Position.Y
				local after = wps[i + 1] and wps[i + 1].Position.Y or w.Position.Y
				table.insert(jumps, string.format("(%.0f, %.1f, %.0f) from y %.1f to y %.1f", w.Position.X, w.Position.Y, w.Position.Z, before, after))
			end
		end
		table.insert(out, string.format("windmill hill path (jumping agent): %d waypoints, %d jumps: %s", #wps, #jumps, table.concat(jumps, " | ")))
		local pts = {}
		for i, w in ipairs(wps) do if i % 3 == 1 then table.insert(pts, string.format("(%.0f, %.1f, %.0f)", w.Position.X, w.Position.Y, w.Position.Z)) end end
		table.insert(out, "   every 3rd waypoint: " .. table.concat(pts, " "))
	else
		table.insert(out, "windmill hill path: " .. tostring(path.Status))
	end
end
return table.concat(out, "\n")
