assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d5-18-trail-vs-growers.luau (world-builder, giant-pumpkin v2 drop 5 step 0: the world audit, report 120). READ-ONLY (Edit). Writes nothing.
-- Buglist #28 re-check: the Trail agent (radius 2, height 5, cannot jump) from each patch's gate front and its ArrivalPoint to Podium.ViewMark; for each route the closest
-- approach of its waypoints (and of points every 0.5 stud along its legs) to the three growers' rigs and trolleys (Hub.People.Fairgoer1-3 and Hub.GrowerTrolleys.Trolley1-3), read from the world.
local PathfindingService = game:GetService("PathfindingService")
local map = workspace.Map
local viewMark = map.Hub.Podium.ViewMark.Position
local targets = {}
for i = 1, 3 do
	local npc = map.Hub.People:FindFirstChild("Fairgoer" .. i)
	local trolley = map.Hub.GrowerTrolleys:FindFirstChild("Trolley" .. i)
	if npc then table.insert(targets, { name = "Fairgoer" .. i, pos = npc:GetPivot().Position }) end
	if trolley then table.insert(targets, { name = "Trolley" .. i, pos = trolley:GetPivot().Position }) end
end
local out = {}
local agent = { AgentRadius = 2, AgentHeight = 5, AgentCanJump = false, AgentCanClimb = false }
local function closest(wps: { PathWaypoint }): (number, string)
	local best, bestName = math.huge, ""
	for i = 1, #wps - 1 do
		local a, b = wps[i].Position, wps[i + 1].Position
		local len = (b - a).Magnitude
		local steps = math.max(1, math.ceil(len / 0.5))
		for s = 0, steps do
			local p = a:Lerp(b, s / steps)
			for _, t in ipairs(targets) do
				local d = (Vector3.new(p.X, 0, p.Z) - Vector3.new(t.pos.X, 0, t.pos.Z)).Magnitude
				if d < best then best, bestName = d, t.name end
			end
		end
	end
	return best, bestName
end
for k = 1, 6 do
	local patch = map.Patches:FindFirstChild("Patch" .. k)
	local gate = patch and patch:FindFirstChild("Gate")
	local arrival = gate and gate:FindFirstChild("ArrivalPoint")
	if arrival then
		local gp = arrival.Position
		-- the gate front: the point on the walk 3 studs outside the gate line (the walks run z -48..-35 and 35..48)
		local front = Vector3.new(gp.X, 1.2, if gp.Z < 0 then -45 else 45)
		for _, from in ipairs({ { "gate front", front }, { "arrival", Vector3.new(gp.X, 1.2, gp.Z) } }) do
			local path = PathfindingService:CreatePath(agent)
			local ok = pcall(function() path:ComputeAsync(from[2], viewMark) end)
			if ok and path.Status == Enum.PathStatus.Success then
				local wps = path:GetWaypoints()
				local d, who = closest(wps)
				local len = 0
				for i = 2, #wps do len += (wps[i].Position - wps[i - 1].Position).Magnitude end
				table.insert(out, string.format("Patch%d %s -> ViewMark: Success, %.0f studs, closest approach to a grower or trolley %.1f studs (%s)", k, from[1], len, d, who))
			else
				table.insert(out, string.format("Patch%d %s -> ViewMark: %s", k, from[1], tostring(path.Status)))
			end
		end
	end
	task.wait()
end
table.insert(out, "growers and trolleys read at: " .. table.concat((function() local t = {} for _, x in ipairs(targets) do table.insert(t, string.format("%s (%.1f, %.1f)", x.name, x.pos.X, x.pos.Z)) end return t end)(), "; "))
return table.concat(out, "\n")
