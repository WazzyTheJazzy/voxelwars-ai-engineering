assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-78-probe-bales-routes.luau (world-builder, giant-pumpkin v2 drop 4, follow-up 112; Edit, READ ONLY apart from the dressing it switches, put back to "preopen" at the end; needs _G.D4Install)
-- d4-65's decor scan listed Border.Bales at 0.00 studs from a route in the open and Halloween dressings (report 109 had it at 3.73). This chunk says why: for each of the 12 routes of the open
-- dressing (the Trail agent, gate front and ArrivalPoint to the own bed's TendAnchor, as d4-65) the closest approach of the route to the Bales footprint in plan, the Bales' own geometry (position,
-- size, CanCollide, CollisionFidelity), and the route's waypoints within 6 studs of it, so a footprint-rectangle artifact (a route passing through the empty part of the union's box) can be told from
-- a route that really crosses a solid.
local D = _G.D4Install
assert(D, "run d4-90-install first")
local PFS = game:GetService("PathfindingService")
local map = workspace.Map
local ff = map.FestivalField
local AGENT = { AgentRadius = 2, AgentHeight = 5, AgentCanJump = false, WaypointSpacing = 4 }
local feetY = 1.1
local GF = { Vector3.new(-44, feetY, -45), Vector3.new(0, feetY, -45), Vector3.new(44, feetY, -45), Vector3.new(-44, feetY, 45), Vector3.new(0, feetY, 45), Vector3.new(44, feetY, 45) }
local out = {}
local bales = ff.Border.Bales :: any
local cf, sz = bales.CFrame, bales.Size
table.insert(out, string.format("Bales: %s %s cc=%s at (%.2f, %.2f, %.2f) size (%.2f, %.2f, %.2f), look (%.2f, %.2f, %.2f); footprint x %.2f..%.2f, z %.2f..%.2f (axis aligned: %s)", bales.ClassName, (bales :: any).CollisionFidelity.Name, tostring(bales.CanCollide), bales.Position.X, bales.Position.Y, bales.Position.Z, sz.X, sz.Y, sz.Z, cf.LookVector.X, cf.LookVector.Y, cf.LookVector.Z, bales.Position.X - sz.X / 2, bales.Position.X + sz.X / 2, bales.Position.Z - sz.Z / 2, bales.Position.Z + sz.Z / 2, tostring(math.abs(cf.LookVector.Z) > 0.999 or math.abs(cf.LookVector.X) > 0.999)))
local function goalOf(anchor: BasePart): Vector3
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { anchor }
	local hit = workspace:Raycast(anchor.Position + Vector3.new(0, 6, 0), Vector3.new(0, -12, 0), params)
	return if hit then hit.Position else anchor.Position
end
local function inBox(p: Vector3): boolean -- a point (plan) inside the footprint, with the part's own orientation
	local rel = cf:PointToObjectSpace(Vector3.new(p.X, bales.Position.Y, p.Z))
	return math.abs(rel.X) <= sz.X / 2 and math.abs(rel.Z) <= sz.Z / 2
end
local ok, err = pcall(function()
	D.dress("open")
	for n = 1, 6 do
		local goal = goalOf(ff.PrizeBeds["Bed" .. n].TendAnchor)
		local arrival = map.Patches["Patch" .. n].Gate.ArrivalPoint.Position
		for _, s in { { "gateFront", GF[n] }, { "arrival", Vector3.new(arrival.X, feetY, arrival.Z) } } do
			local path = PFS:CreatePath(AGENT)
			path:ComputeAsync(s[2], goal)
			local wps = path:GetWaypoints()
			local inside, near = 0, {}
			local minD = math.huge
			for _, w in wps do
				local rel = cf:PointToObjectSpace(Vector3.new(w.Position.X, bales.Position.Y, w.Position.Z))
				local dx, dz = math.max(math.abs(rel.X) - sz.X / 2, 0), math.max(math.abs(rel.Z) - sz.Z / 2, 0)
				local d = math.sqrt(dx * dx + dz * dz)
				minD = math.min(minD, d)
				if inBox(w.Position) then
					inside += 1
				end
				if d < 6 then
					table.insert(near, string.format("(%.1f, %.1f)", w.Position.X, w.Position.Z))
				end
			end
			table.insert(out, string.format("Patch%d %-9s: %s, %d waypoints, closest waypoint to the Bales footprint %.2f, waypoints inside it: %d, within 6: %s", n, s[1], tostring(path.Status):gsub("^Enum%.PathStatus%.", ""), #wps, minD, inside, if #near > 0 then table.concat(near, " ") else "none"))
		end
	end
end)
if not ok then
	table.insert(out, "ERROR: " .. tostring(err))
end
table.insert(out, D.dress("preopen"):split("\n")[1])
return table.concat(out, "\n")
