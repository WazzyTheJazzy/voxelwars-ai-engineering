assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d5-06-walk-times.luau (world-builder, giant-pumpkin v2 drop 5 step 0: the world audit, report 120). READ-ONLY (Edit). Writes nothing.
-- Walk times from the green's spawn pad to the places a game could live, by PathfindingService (the Trail agent: radius 2, height 5, cannot jump;
-- and a player agent that can jump), 16 studs/s. Each row: name, straight line, path length (Trail agent), path length (jumping agent), seconds, status.
-- FROM is the spawn pad's top (0, 1, 0); change FROM and TARGETS to measure another pair. Targets stand on the walk surface or the terrain.
local PathfindingService = game:GetService("PathfindingService")
local HttpService = game:GetService("HttpService")
local SPEED = 16
local FROM = Vector3.new(0, 1.2, 0)

local TARGETS: { { string | Vector3 } } = {
	{ "Stall CustomerMark", Vector3.new(-35, 1.2, 0) },
	{ "Stage steps foot", Vector3.new(35, 1.2, 0) },
	{ "Podium ViewMark", Vector3.new(37, 1.2, -19) },
	{ "Records Board foot", Vector3.new(-22, 1.2, -42) },
	{ "Signpost", Vector3.new(15, 1.2, 3) },
	{ "Patch1 gate front", Vector3.new(-44, 1.2, -45) },
	{ "Patch2 gate front", Vector3.new(0, 1.2, -45) },
	{ "Patch3 gate front", Vector3.new(44, 1.2, -45) },
	{ "Patch4 gate front", Vector3.new(-44, 1.2, 45) },
	{ "Patch5 gate front", Vector3.new(0, 1.2, 45) },
	{ "Patch6 gate front", Vector3.new(44, 1.2, 45) },
	{ "Plot7 farm gate (MorePatches)", Vector3.new(-88, 1.2, -45) },
	{ "Plot8 farm gate (MorePatches)", Vector3.new(-88, 1.2, 45) },
	{ "Plot7 behind the gate (Bounds centre)", Vector3.new(-88, 0.5, -73) },
	{ "MarketLane Connection (road)", Vector3.new(-124, 0.5, 15) },
	{ "MarketLane north plot centre", Vector3.new(-157, 0.5, -14) },
	{ "MarketLane south plot centre", Vector3.new(-157, 0.5, 44) },
	{ "FairArch (road)", Vector3.new(-190, 0.5, 15) },
	{ "GlasshouseGarden gate", Vector3.new(90, 1.2, 55) },
	{ "GlasshouseGarden centre (inside the fence)", Vector3.new(128, 0.5, 104) },
	{ "Prize Field gate", Vector3.new(90, 1.2, -55) },
	{ "Prize Field FieldPath end / BedWalk", Vector3.new(90, 1.2, -147) },
	{ "Prize Bed 1 TendAnchor", Vector3.new(116, 1.2, -145) },
	{ "Prize Bed 6 TendAnchor", Vector3.new(176, 1.2, -149) },
	{ "Prize race board (week)", Vector3.new(96, 1.2, -96) },
	{ "Farmstead yard gap (south side)", Vector3.new(-65, 0.5, -140) },
	{ "Farmhouse door", Vector3.new(-36, 0.5, -158) },
	{ "Barn front", Vector3.new(-80, 0.5, -163) },
	{ "Duck pond bank", Vector3.new(-3, 0.5, -145) },
	{ "Paddock cows", Vector3.new(-140, 0.5, -170) },
	{ "Tractor field", Vector3.new(38, 0.5, -130) },
	{ "East stubble gate", Vector3.new(97, 0.5, 0) },
	{ "East plough", Vector3.new(290, 0.5, 0) },
	{ "South corn field", Vector3.new(0, 0.5, 150) },
	{ "Scarecrow south (40,160)", Vector3.new(40, 0.5, 150) },
	{ "Scarecrow west (-150,130)", Vector3.new(-150, 0.5, 125) },
	{ "Windmill foot (hill top)", Vector3.new(352, 24.5, 150) },
	{ "Round bales (170,25)", Vector3.new(170, 0.5, 25) },
	{ "Pumpkin piles by the Glasshouse path (80,54)", Vector3.new(80, 0.5, 54) },
	{ "Pumpkin piles by the arch (-192,0)", Vector3.new(-192, 0.5, 0) },
	{ "Road copse (-84,2)", Vector3.new(-84, 0.5, 2) },
	{ "Boundary east wall (590,0)", Vector3.new(590, 0.5, 0) },
}

local function lengthOf(agent: { [string]: any }, to: Vector3): (string, number?)
	local path = PathfindingService:CreatePath(agent)
	local ok, err = pcall(function() path:ComputeAsync(FROM, to) end)
	if not ok then return "error " .. tostring(err), nil end
	if path.Status ~= Enum.PathStatus.Success then return tostring(path.Status):gsub("Enum.PathStatus.", ""), nil end
	local wps = path:GetWaypoints()
	local len = 0
	for i = 2, #wps do len += (wps[i].Position - wps[i - 1].Position).Magnitude end
	return "Success", len
end

local trail = { AgentRadius = 2, AgentHeight = 5, AgentCanJump = false, AgentCanClimb = false }
local player = { AgentRadius = 2, AgentHeight = 5, AgentCanJump = true, AgentCanClimb = false }
local rows = {}
for _, t in ipairs(TARGETS) do
	local name, pos = t[1] :: string, t[2] :: Vector3
	local straight = (Vector3.new(pos.X, 0, pos.Z) - Vector3.new(FROM.X, 0, FROM.Z)).Magnitude
	local s1, l1 = lengthOf(trail, pos)
	local s2, l2 = lengthOf(player, pos)
	local best = l1 or l2 or straight * 1.05
	table.insert(rows, string.format("%s | straight %.0f | trail %s | jumper %s | %.1f s%s", name, straight,
		l1 and string.format("%.0f", l1) or s1, l2 and string.format("%.0f", l2) or s2, best / SPEED, (l1 or l2) and "" or " (estimate, no path)"))
	task.wait()
end
return table.concat(rows, "\n")
