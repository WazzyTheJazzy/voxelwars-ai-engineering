assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d5-48-list-inside-waypoints.luau (world-builder, giant-pumpkin v2 drop 4 follow-up 125; Edit via execute_luau; needs _G.D4Install, leaves the field pre-opening): d4-98b's walk family reports 13 WAYPOINTS under or inside a solid
-- with the blockers on. Which routes, which waypoints, which part? Same routes, same Trail agent, same insideSolid test as d4-98; the blockers as built.
local D = (_G :: any).D4Install
local PFS = game:GetService("PathfindingService")
local map = workspace.Map
local ff = map.FestivalField
local AGENT = { AgentRadius = 2, AgentHeight = 5, AgentCanJump = false, WaypointSpacing = 4 }
local feetY = 1.1
local out = {}
local function goalOf(anchor: BasePart): Vector3
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { anchor }
	local hit = workspace:Raycast(anchor.Position + Vector3.new(0, 6, 0), Vector3.new(0, -12, 0), params)
	return if hit then hit.Position else anchor.Position
end
local npcFolder = map.Hub:FindFirstChild("People")
local solids = RaycastParams.new()
solids.FilterType = Enum.RaycastFilterType.Exclude
solids.FilterDescendantsInstances = if npcFolder then { npcFolder } else {}
solids.RespectCanCollide = true
local function insideSolid(p: Vector3): Instance?
	local r = workspace:Raycast(p + Vector3.new(0, 10, 0), Vector3.new(0, -10, 0), solids)
	if r and r.Position.Y > p.Y + 0.5 then
		return r.Instance
	end
	return nil
end
local stall = goalOf(map.Hub.SeedStall.CustomerMark)
local podium = goalOf(map.Hub.Podium.ViewMark)
local beds = {}
for n = 1, 6 do
	beds[n] = goalOf(ff.PrizeBeds["Bed" .. n].TendAnchor)
end
local list = {}
for _, r in { { -39.3, -55.3 }, { -15, -43.7 }, { -36.8, -47 }, { 6.96, -47.03 }, { 50.97, -47.06 }, { 17.2, -50 }, { 4, -46 } } do
	local from = Vector3.new(r[1], feetY, r[2])
	for _, g in { { "bed1", beds[1] }, { "stall", stall }, { "podium", podium } } do
		table.insert(list, { string.format("reported (%.2f, %.2f)->%s", r[1], r[2], g[1]), from, g[2] })
	end
end
for x = -99, 93, 12 do
	for _, z in { -44.5, -41.5 } do
		for _, g in { { "bed1", beds[1] }, { "bed3", beds[3] }, { "stall", stall }, { "podium", podium } } do
			table.insert(list, { string.format("north walk (%d, %.1f)->%s", x, z, g[1]), Vector3.new(x, feetY, z), g[2] })
		end
		for _, g in { { "bed4", beds[4] }, { "bed6", beds[6] }, { "stall", stall }, { "podium", podium } } do
			table.insert(list, { string.format("south walk (%d, %.1f)->%s", x, -z, g[1]), Vector3.new(x, feetY, -z), g[2] })
		end
	end
end
local ok, err = pcall(function()
	table.insert(out, D.dress("open"):split("\n")[1])
	task.wait()
	local n, inside = 0, 0
	for _, sp in list do
		local path = PFS:CreatePath(AGENT)
		local okc = pcall(function()
			path:ComputeAsync(sp[2], sp[3])
		end)
		if okc and path.Status == Enum.PathStatus.Success then
			n += 1
			for i, w in path:GetWaypoints() do
				local who = insideSolid(w.Position)
				if who then
					inside += 1
					table.insert(out, string.format("%s waypoint %d (%.1f, %.1f) under/in %s", sp[1], i, w.Position.X, w.Position.Z, (who:GetFullName():gsub("^Workspace%.Map%.", ""))))
				end
			end
		end
	end
	table.insert(out, `{n} routes planned, {inside} waypoints under or inside a solid`)
end)
if not ok then
	table.insert(out, "ERROR: " .. tostring(err))
end
table.insert(out, D.dress("preopen"):split("\n")[1])
return table.concat(out, "\n")
