assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-134-folk-schedule-read.luau (world-builder, giant-pumpkin v2 drop 4.1 ad-capture run, report 155; Edit via execute_luau, READ ONLY)
-- Where each walking person of the fair stands at every round time tau (0..590, step 10): the real routes (Content.FolkRoutes) compiled by FolkRules on the real FolkMarks (the same inputs FairFolk compiles with), so
-- a frame can be set at a tau when the family or Rosie and Bert are where the picture wants them (not beside the growers' row). Distances are to the growers' row at (58, 20). Writes nothing.
-- (An Edit-mode require() of FolkRules runs the module in the Edit VM; it is a pure module and was not edited this run, so its table is the one FairFolk uses.)
local RS = game:GetService("ReplicatedStorage")
local CS = game:GetService("CollectionService")
local Content = require(RS.Shared.Config.Content)
local Balance = require(RS.Shared.Config.Balance)
local FolkRules = require(RS.Shared.FolkRules)
local marks = {}
for _, a in CS:GetTagged("FolkMark") do
	local id = a:GetAttribute("MarkId")
	if a:IsA("Attachment") and typeof(id) == "string" and marks[id] == nil then
		local _, yaw = a.WorldCFrame:ToOrientation()
		marks[id] = { position = a.WorldPosition, yaw = yaw }
	end
end
local out = {}
local who = { { "parent", "family", false }, { "child", "family", true }, { "rosie_away", "rosie_away", false }, { "bert_away", "bert_away", false }, { "board", "board", false }, { "rosie", "rosie", false }, { "bert", "bert", false } }
local timelines = {}
for _, w in who do
	local route = Content.FolkRouteById[w[2]]
	local tl, problem = FolkRules.compileRoute(route, marks, Balance.Contest.RoundSeconds)
	timelines[w[1]] = tl
	if tl == nil then
		table.insert(out, w[1] .. ": does not compile: " .. tostring(problem))
	else
		table.insert(out, string.format("%s: route %s anchorLeave %.0f anchorArrive %.0f slack %.0f", w[1], w[2], tl.anchorLeave, tl.anchorArrive, tl.slack))
	end
end
local row = Vector3.new(58, 1, 20)
for tau = 0, 590, 10 do
	local cells = {}
	for _, w in who do
		local tl = timelines[w[1]]
		if tl then
			local pose = FolkRules.poseAt(tl, tau, if w[3] then Balance.Folk.GroupGapStuds else nil)
			local p = pose.position
			table.insert(cells, string.format("%s (%d,%d) %s %dd", w[1], p.X, p.Z, string.sub(pose.kind, 1, 4), (Vector3.new(p.X, 1, p.Z) - row).Magnitude))
		end
	end
	table.insert(out, string.format("tau %3d: %s", tau, table.concat(cells, " | ")))
end
return table.concat(out, "\n")
