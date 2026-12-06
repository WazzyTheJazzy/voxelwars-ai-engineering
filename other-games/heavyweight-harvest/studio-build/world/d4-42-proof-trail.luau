assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-42-proof-trail.luau (world-builder, giant-pumpkin v2 drop 4, build step 2; Edit; READ ONLY apart from the dressing it switches; needs _G.D4Install)
-- Test 4 delta: PathfindingService with the Trail's agent (Client.Trail AGENT: radius 2, height 5, AgentCanJump false, spacing 4) from each patch's gate front and ArrivalPoint to its
-- OWN bed's TendAnchor (Patch n -> Bed n), in each dressing STATE (preopen: the closed Gate; open: GateOpen; halloween: open plus the Halloween set). The three states run in one
-- call (12 routes each, about 1.5 s per state); the field goes back to "preopen" at the end.
-- The goal is what Client.Trail.goalOf makes of the anchor: a raycast 12 studs down from 6 studs above the anchor's centre, the first hit (the Terrain under the anchor).
-- The Connection Point table gives the walk times from each gate front at 16 studs/s: 16.7, 15.8, 14.9, 19.4, 18.9, 18.4 s (267, 253, 238, 310, 302, 294 studs); a route may be 110% of that.
-- For an ArrivalPoint start the reference is the straight flat distance ArrivalPoint -> gate front plus the table's length (the table has no arrival rows), also 110%.
local STATES = { "preopen", "open", "halloween" }
local D = _G.D4Install
assert(D, "run d4-90-install first")
local PFS = game:GetService("PathfindingService")
local map = workspace.Map
local ff = map.FestivalField
local AGENT = { AgentRadius = 2, AgentHeight = 5, AgentCanJump = false, WaypointSpacing = 4 }
local TABLE_S = { 16.7, 15.8, 14.9, 19.4, 18.9, 18.4 }
local SPEED = 16
local feetY = 1.1
local GF = { Vector3.new(-44, feetY, -45), Vector3.new(0, feetY, -45), Vector3.new(44, feetY, -45), Vector3.new(-44, feetY, 45), Vector3.new(0, feetY, 45), Vector3.new(44, feetY, 45) }
local out = {}
local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end
local function goalOf(anchor: BasePart): Vector3
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { anchor }
	local hit = workspace:Raycast(anchor.Position + Vector3.new(0, 6, 0), Vector3.new(0, -12, 0), params)
	return if hit then hit.Position else anchor.Position
end
local function route(from: Vector3, to: Vector3): (boolean, number, number, string)
	local path = PFS:CreatePath(AGENT)
	local ok = pcall(function()
		path:ComputeAsync(from, to)
	end)
	if not ok or path.Status ~= Enum.PathStatus.Success then
		return false, 0, 0, if ok then tostring(path.Status) else "error"
	end
	local len, prev = 0, nil
	local wps = path:GetWaypoints()
	for _, w in wps do
		if prev then
			len += (w.Position - prev).Magnitude
		end
		prev = w.Position
	end
	return true, len, #wps, "Success"
end
for _, STATE in STATES do
	table.insert(out, D.dress(STATE):split("\n")[1])
	local fails, worst, okCount = 0, 0, 0
	local t0 = os.clock()
	for n = 1, 6 do
		local bed = ff.PrizeBeds["Bed" .. n]
		local anchor = bed.TendAnchor
		local goal = goalOf(anchor)
		local arrival = map.Patches["Patch" .. n].Gate.ArrivalPoint.Position
		local tableLen = TABLE_S[n] * SPEED
		local starts = { { "gateFront", GF[n], tableLen }, { "arrival", Vector3.new(arrival.X, feetY, arrival.Z), tableLen + (flat(GF[n]) - Vector3.new(arrival.X, 0, arrival.Z)).Magnitude } }
		for _, s in starts do
			local ok, len, wps, status = route(s[2], goal)
			local ratio = if ok then len / s[3] else 0
			if ok then
				okCount += 1
			end
			if not ok or ratio > 1.10 then
				fails += 1
			end
			worst = math.max(worst, ratio)
			table.insert(out, string.format("  %s Patch%d %-9s -> Bed%d anchor (goal %.1f, %.2f, %.1f): %s length %6.1f; table/reference %6.1f studs (%.1f s); ratio %.3f; straight %.1f; %d waypoints", STATE, n, s[1], n, goal.X, goal.Y, goal.Z, status, len, s[3], s[3] / SPEED, ratio, (flat(goal) - flat(s[2])).Magnitude, wps))
		end
	end
	table.insert(out, string.format("SUMMARY (%s): %d of 12 routes Success; %d failures or ratios over 1.10; worst ratio %.3f (limit 1.10); %.1f s", STATE, okCount, fails, worst, os.clock() - t0))
end
table.insert(out, D.dress("preopen"):split("\n")[1])
return table.concat(out, "\n")
