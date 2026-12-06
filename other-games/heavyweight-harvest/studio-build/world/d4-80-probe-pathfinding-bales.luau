assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-80-probe-pathfinding-bales.luau (world-builder, giant-pumpkin v2 drop 4, follow-up 112; Edit, READ ONLY apart from the dressing it switches, put back to "preopen" at the end; needs _G.D4Install)
-- d4-79 found that every route which cuts across the lawn (Patches 2, 3, 5, 6 in the open dressing) has ONE long straight leg, (93.6, -65.8) -> (130.3, -116.0), whose line passes through the footprint
-- of Border.Bales (x 96..100, z -72.7..-63.3), a solid 4 x 3 x 9.4 Box union. Is the Bales an obstacle to PathfindingService, or is that leg a path-smoothing artefact? Probes, open dressing:
--  1 a raycast along the leg at y 1.5 and y 2.5: what does it hit, and where
--  2 paths with the Trail agent whose straight line crosses the Bales (A: (93, 1.1, -68) -> (103, 1.1, -68); B: the leg itself), each printed with its first waypoints and a count of the segments
--    whose straight line a raycast at y 1.5 or 2.5 says hits the Bales
--  3 a control through another solid of the same kind, Border.CornRing_North (127 x 5.5 x 1.5): C: (140, 1.1, -170) -> (140, 1.1, -190)
local D = _G.D4Install
assert(D, "run d4-90-install first")
local PFS = game:GetService("PathfindingService")
local ff = workspace.Map.FestivalField
local bales = ff.Border.Bales :: any
local AGENT = { AgentRadius = 2, AgentHeight = 5, AgentCanJump = false, WaypointSpacing = 4 }
local V = Vector3.new
local out = {}
local function route(label: string, a: Vector3, b: Vector3)
	local path = PFS:CreatePath(AGENT)
	local ok, err = pcall(function()
		path:ComputeAsync(a, b)
	end)
	if not ok then
		table.insert(out, `{label}: ERROR {err}`)
		return
	end
	local wps = path:GetWaypoints()
	local parts = {}
	for i, w in wps do
		if i <= 14 then
			table.insert(parts, string.format("(%.1f, %.1f)", w.Position.X, w.Position.Z))
		end
	end
	local crossing = 0
	for i = 1, #wps - 1 do
		local p, q = wps[i].Position, wps[i + 1].Position
		local rp = RaycastParams.new()
		rp.FilterType = Enum.RaycastFilterType.Include
		rp.FilterDescendantsInstances = { bales }
		for _, y in { 1.5, 2.5 } do
			if workspace:Raycast(V(p.X, y, p.Z), V(q.X - p.X, 0, q.Z - p.Z), rp) then
				crossing += 1
				break
			end
		end
	end
	table.insert(out, string.format("%s: %s, %d waypoints, %d segment(s) whose straight line hits the Bales; first waypoints %s", label, tostring(path.Status):gsub("^Enum%.PathStatus%.", ""), #wps, crossing, table.concat(parts, " ")))
end
local ok, err = pcall(function()
	D.dress("open")
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Include
	rp.FilterDescendantsInstances = { bales }
	for _, y in { 1.5, 2.5 } do
		local hit = workspace:Raycast(V(93.6, y, -65.8), V(130.3 - 93.6, 0, -116.0 + 65.8), rp)
		table.insert(out, string.format("1 raycast along the leg at y %.1f: %s", y, if hit then string.format("hits Border.Bales at (%.2f, %.2f, %.2f)", hit.Position.X, hit.Position.Y, hit.Position.Z) else "misses"))
	end
	route("2A (93, -68) -> (103, -68)", V(93, 1.1, -68), V(103, 1.1, -68))
	route("2B the leg (93.6, -65.8) -> (130.3, -116.0)", V(93.6, 1.1, -65.8), V(130.3, 1.1, -116))
	route("3C control through CornRing_North (140, -170) -> (140, -190)", V(140, 1.1, -170), V(140, 1.1, -190))
end)
if not ok then
	table.insert(out, "ERROR: " .. tostring(err))
end
table.insert(out, D.dress("preopen"):split("\n")[1])
return table.concat(out, "\n")
