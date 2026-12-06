assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-87-probe-preopen-entry.luau (world-builder, giant-pumpkin v2 drop 4, follow-up 113; Edit, READ ONLY; the dressing stays "preopen")
-- d4-65 now says that in the PRE-OPENING dressing the Trail agent (radius 2) finds a route into the field (12 of 12 Success, entering at (98.2, -58.0) "through the corn"); in report 112 the same
-- dressing gave NoPath for all twelve, and the only change since is Border.Bales moved 4 studs east (x 96..100 -> 100..104). What does the route do there? For Patch1's gate-front route and
-- Patch6's: every waypoint from the first one at x 80 or more on (the field's west edge is x 78), with a raycast along each segment against the colliding Border and Entrance pieces (which piece the segment's line goes through,
-- if any), the plan gaps near the entrance (CornRing_South, the FarmGate posts, the pile), and agents of radius 2, 1.5 and 1 asked for the same route (does a thinner body get in, and where).
local D = _G.D4Install
assert(D, "run d4-90-install first")
local PFS = game:GetService("PathfindingService")
local map = workspace.Map
local ff = map.FestivalField
local out = {}
local st = D.status():split("\n")
table.insert(out, "dressing now: " .. st[1] .. " | " .. st[3])
local function describe(p: BasePart): string
	local cf, s = p.CFrame, p.Size
	local lo = cf.Position - Vector3.new(s.X / 2, s.Y / 2, s.Z / 2)
	return string.format("%s x %.2f..%.2f, z %.2f..%.2f, y %.2f..%.2f, cc=%s", p.Name, cf.Position.X - s.X / 2, cf.Position.X + s.X / 2, cf.Position.Z - s.Z / 2, cf.Position.Z + s.Z / 2, lo.Y, lo.Y + s.Y, tostring(p.CanCollide))
end
for _, n in { "CornRing_South", "CornRing_West", "Bales" } do
	table.insert(out, "Border." .. describe(ff.Border[n] :: BasePart))
end
for _, n in { "FarmGate", "Gate", "FieldArch", "FieldArchCrossbar" } do
	local inst = ff.Entrance:FindFirstChild(n)
	if inst then
		if inst:IsA("BasePart") then
			table.insert(out, "Entrance." .. describe(inst))
		else
			for _, d in inst:GetChildren() do
				if d:IsA("BasePart") then
					table.insert(out, "Entrance." .. n .. "." .. describe(d))
				end
			end
		end
	end
end
local feetY = 1.1
local GF = { Vector3.new(-44, feetY, -45), Vector3.new(0, feetY, -45), Vector3.new(44, feetY, -45), Vector3.new(-44, feetY, 45), Vector3.new(0, feetY, 45), Vector3.new(44, feetY, 45) }
local function goalOf(anchor: BasePart): Vector3
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { anchor }
	local hit = workspace:Raycast(anchor.Position + Vector3.new(0, 6, 0), Vector3.new(0, -12, 0), params)
	return if hit then hit.Position else anchor.Position
end
local solids = {}
for _, d in ff:GetDescendants() do
	if d:IsA("BasePart") and d.CanCollide and (d:IsDescendantOf(ff.Border) or d:IsDescendantOf(ff.Entrance)) then
		table.insert(solids, d)
	end
end
for _, radius in { 2, 1.5, 1 } do
	for _, n in { 1, 6 } do
		local agent = { AgentRadius = radius, AgentHeight = 5, AgentCanJump = false, WaypointSpacing = 4 }
		local path = PFS:CreatePath(agent)
		path:ComputeAsync(GF[n], goalOf(ff.PrizeBeds["Bed" .. n].TendAnchor))
		local wps = path:GetWaypoints()
		local lines = {}
		local through = {}
		local started = false
		for i, w in wps do
			if w.Position.X < 80 and not started then
				continue
			end
			started = true
			if #lines < 14 then
				table.insert(lines, string.format("%d(%.1f, %.1f)", i, w.Position.X, w.Position.Z))
			end
			if i < #wps then
				local nxt = wps[i + 1].Position
				for _, s in solids do
					local rp = RaycastParams.new()
					rp.FilterType = Enum.RaycastFilterType.Include
					rp.FilterDescendantsInstances = { s }
					for _, h in { 1.5, 3 } do
						if workspace:Raycast(w.Position + Vector3.new(0, h, 0), nxt - w.Position, rp) then
							table.insert(through, string.format("%s (segment %d (%.1f, %.1f) -> (%.1f, %.1f), y+%.1f)", s:GetFullName():gsub("^Workspace%.Map%.FestivalField%.", ""), i, w.Position.X, w.Position.Z, nxt.X, nxt.Z, h))
							break
						end
					end
				end
			end
		end
		table.insert(out, string.format("radius %.1f Patch%d gateFront: %s, %d waypoints; from x 80 on: %s; segments whose straight line a ray says goes through a Border or Entrance solid: %d %s", radius, n, tostring(path.Status):gsub("^Enum%.PathStatus%.", ""), #wps, table.concat(lines, " "), #through, table.concat(through, " | ")))
	end
end
return table.concat(out, "\n")
