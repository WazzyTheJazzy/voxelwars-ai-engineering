assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d5-21-walk-matrix.luau (world-builder, giant-pumpkin v2 drop 5 step 0: the world audit, report 120). READ-ONLY (Edit). Writes nothing.
-- Walk times in seconds (path length / 16 studs per second) between the places the plan names, by PathfindingService with a JUMPING agent (radius 2, height 5: a player hops a 3-stud fence),
-- from each place to every other. A dash is no path. Symmetric in practice; the matrix is computed one way (row -> column) and printed for the upper triangle.
local PathfindingService = game:GetService("PathfindingService")
local SPEED = 16
local NODES: { { string | Vector3 } } = {
	{ "Green", Vector3.new(0, 1.2, 0) },
	{ "Stall", Vector3.new(-35, 1.2, 0) },
	{ "Stage", Vector3.new(35, 1.2, 0) },
	{ "P1gate", Vector3.new(-44, 1.2, -45) },
	{ "P3gate", Vector3.new(44, 1.2, -45) },
	{ "P4gate", Vector3.new(-44, 1.2, 45) },
	{ "P6gate", Vector3.new(44, 1.2, 45) },
	{ "Plot7", Vector3.new(-88, 1.2, -45) },
	{ "Plot8", Vector3.new(-88, 1.2, 45) },
	{ "Market", Vector3.new(-124, 0.5, 15) },
	{ "Glass", Vector3.new(90, 1.2, 55) },
	{ "Field", Vector3.new(90, 1.2, -55) },
	{ "Beds", Vector3.new(138, 1.2, -147) },
	{ "Farm", Vector3.new(-65, 0.5, -140) },
	{ "Mill", Vector3.new(352, 24.5, 150) },
}
local agent = { AgentRadius = 2, AgentHeight = 5, AgentCanJump = true, AgentCanClimb = false }
local function seconds(a: Vector3, b: Vector3): string
	local path = PathfindingService:CreatePath(agent)
	local ok = pcall(function() path:ComputeAsync(a, b) end)
	if not ok or path.Status ~= Enum.PathStatus.Success then return "-" end
	local wps = path:GetWaypoints()
	local len = 0
	for i = 2, #wps do len += (wps[i].Position - wps[i - 1].Position).Magnitude end
	return string.format("%.1f", len / SPEED)
end
local header = { "from\\to" }
for _, n in ipairs(NODES) do table.insert(header, n[1] :: string) end
local lines = { table.concat(header, "\t") }
for i, a in ipairs(NODES) do
	local row = { a[1] :: string }
	for j, b in ipairs(NODES) do
		if j <= i then
			table.insert(row, "")
		else
			table.insert(row, seconds(a[2] :: Vector3, b[2] :: Vector3))
		end
	end
	table.insert(lines, table.concat(row, "\t"))
	task.wait()
end
return table.concat(lines, "\n")
