assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-69-probes-2.luau (world-builder, giant-pumpkin v2 drop 4, follow-up 109; Edit; READ ONLY apart from the dressing it switches, put back to "preopen" at the end; needs _G.D4Install)
-- With the Border solid, is the pre-opening field really sealed? Between the south end of CornRing_West and the FarmGate's west post there is an opening in the border (the Edge was never closed
-- there). The Trail agent (radius 2) cannot use it, a smaller body could. For agent radii 2, 1.5, 1 and 0.75 this finds a route from Patch1's gate front (-44, 1.1, -45) to Bed1's TendAnchor in the
-- pre-opening dressing (closed Gate) and in the open dressing, and says where it enters the field (the gate opening x 85..95, or the gap).
local D = _G.D4Install
assert(D, "run d4-90-install first")
local PFS = game:GetService("PathfindingService")
local ff = workspace.Map.FestivalField
local out = {}
local west: any = ff.Border.CornRing_West
local posts: any = ff.Entrance.FarmGate.Posts
local westSouthEnd = west.Position.Z + west.Size.X / 2 -- CornRing_West is turned 90 degrees: its length runs along z
table.insert(out, string.format("CornRing_West: x %.2f..%.2f, z %.2f..%.2f (cc %s); FarmGate.Posts: x %.2f..%.2f, z %.2f..%.2f; the opening between them at the south edge: x %.2f..%.2f = %.2f studs", west.Position.X - west.Size.Z / 2, west.Position.X + west.Size.Z / 2, west.Position.Z - west.Size.X / 2, westSouthEnd, tostring(west.CanCollide), posts.Position.X - posts.Size.X / 2, posts.Position.X + posts.Size.X / 2, posts.Position.Z - posts.Size.Z / 2, posts.Position.Z + posts.Size.Z / 2, west.Position.X + west.Size.Z / 2, posts.Position.X - posts.Size.X / 2, (posts.Position.X - posts.Size.X / 2) - (west.Position.X + west.Size.Z / 2)))
local function goalOf(anchor: BasePart): Vector3
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { anchor }
	local hit = workspace:Raycast(anchor.Position + Vector3.new(0, 6, 0), Vector3.new(0, -12, 0), params)
	return if hit then hit.Position else anchor.Position
end
local goal = goalOf(ff.PrizeBeds.Bed1.TendAnchor)
local start = Vector3.new(-44, 1.1, -45)
for _, state in { "preopen", "open" } do
	D.dress(state)
	for _, radius in { 2, 1.5, 1, 0.75 } do
		local path = PFS:CreatePath({ AgentRadius = radius, AgentHeight = 5, AgentCanJump = false, WaypointSpacing = 4 })
		local ok = pcall(function()
			path:ComputeAsync(start, goal)
		end)
		local status = if ok then (tostring(path.Status):gsub("^Enum%.PathStatus%.", "")) else "error"
		local entry = "-"
		local len = 0
		if ok and path.Status == Enum.PathStatus.Success then
			local prev
			local pts = {}
			for _, w in path:GetWaypoints() do
				if prev then
					len += (w.Position - prev).Magnitude
				end
				prev = w.Position
				table.insert(pts, w.Position)
			end
			for i = 2, #pts do
				local a, b = pts[i - 1], pts[i]
				if (a.Z > -58 and b.Z <= -58) then
					local t = (-58 - a.Z) / (b.Z - a.Z)
					local x = a.X + (b.X - a.X) * t
					entry = string.format("crosses z -58 at x %.1f (%s)", x, if x >= 85 and x <= 95 then "the gate opening" else "NOT the gate: the gap west of it or the corn")
					break
				end
			end
		end
		table.insert(out, string.format("%-8s agent radius %.2f: %s, length %.1f; %s", state, radius, status, len, entry))
	end
end
table.insert(out, D.dress("preopen"):split("\n")[1])
return table.concat(out, "\n")
