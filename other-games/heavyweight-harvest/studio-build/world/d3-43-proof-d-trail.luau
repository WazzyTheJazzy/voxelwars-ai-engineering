assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d3-43-proof-d-trail.luau (world-builder, giant-pumpkin v2 drop 3, stage A; Edit, READ ONLY)
-- F Test 4 d: PathfindingService with the Trail's agent (Client.Trail AGENT: radius 2, height 5, AgentCanJump false, spacing 4) from every
-- ArrivalPoint and every gate front to CustomerMark, the steps' foot (35, 1, 0) and ViewMark, and from the spawn to each gate front.
-- Success is required; the length is compared with the straight line (A6's numbers are straight lines over continuous floor) and must be within 110%.
local PFS = game:GetService("PathfindingService")
local map = workspace.Map
local hub = map.Hub
local out, fails, worst = {}, 0, 0
local AGENT = { AgentRadius = 2, AgentHeight = 5, AgentCanJump = false, WaypointSpacing = 4 }
local function route(from: Vector3, to: Vector3): (boolean, number, number)
	local path = PFS:CreatePath(AGENT)
	local ok = pcall(function()
		path:ComputeAsync(from, to)
	end)
	if not ok or path.Status ~= Enum.PathStatus.Success then
		return false, 0, 0
	end
	local len, prev = 0, nil
	local wps = path:GetWaypoints()
	for _, w in wps do
		if prev then
			len += (w.Position - prev).Magnitude
		end
		prev = w.Position
	end
	return true, len, #wps
end
local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end
local feetY = 1.1
local targets = {
	{ "CustomerMark", hub.SeedStall.CustomerMark.Position },
	{ "stepsFoot(35,1,0)", Vector3.new(35, 1, 0) },
	{ "ViewMark", hub.Podium.ViewMark.Position },
}
local GF = { Vector3.new(-44, feetY, -45), Vector3.new(0, feetY, -45), Vector3.new(44, feetY, -45), Vector3.new(-44, feetY, 45), Vector3.new(0, feetY, 45), Vector3.new(44, feetY, 45) }
for n = 1, 6 do
	local gate = map.Patches["Patch" .. n].Gate
	local arrival = gate.ArrivalPoint.Position
	local starts = { { "ArrivalPoint", Vector3.new(arrival.X, feetY, arrival.Z) }, { "gateFront", GF[n] } }
	for _, s in starts do
		for _, t in targets do
			local ok, len, wps = route(s[2], t[2])
			local straight = (flat(t[2]) - flat(s[2])).Magnitude
			local ratio = if straight > 0 then len / straight else 0
			if not ok then
				fails += 1
			end
			worst = math.max(worst, if s[1] == "gateFront" then ratio else 0)
			table.insert(out, string.format("Patch%d %-12s -> %-18s %s length %6.1f straight %6.1f ratio %.3f (%d waypoints)", n, s[1], t[1], if ok then "Success" else "FAILED ", len, straight, ratio, wps))
		end
	end
end
local spawn = Vector3.new(0, feetY, 0)
for n = 1, 6 do
	local ok, len, wps = route(spawn, GF[n])
	local straight = (flat(GF[n]) - flat(spawn)).Magnitude
	if not ok then
		fails += 1
	end
	table.insert(out, string.format("spawn -> Patch%d gateFront %s length %6.1f straight %6.1f ratio %.3f", n, if ok then "Success" else "FAILED ", len, straight, len / straight))
end
local ok, len = route(hub.SeedStall.CustomerMark.Position, Vector3.new(35, 1, 0))
table.insert(out, string.format("stall -> stage %s length %.1f straight 70.0", if ok then "Success" else "FAILED", len))
table.insert(out, string.format("SUMMARY: %d failures; worst gate-front ratio %.3f (limit 1.10)", fails, worst))
return table.concat(out, "\n")
