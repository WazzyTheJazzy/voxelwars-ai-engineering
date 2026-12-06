assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-76-tag-census.luau (world-builder, giant-pumpkin v2 drop 4, follow-up 112; Edit; READ ONLY)
-- Every tag that has an instance anywhere in the place, how many, and how many of those stand under Workspace.Map (the tags table's expected counts: PrizeBed 6, SeasonalDecor 135 after the Drop 4 pieces,
-- CameraPoint 9; the others are Drop 3's and unchanged by this run), plus the tagged instances under ServerStorage (must be 0).
local CS = game:GetService("CollectionService")
local map = workspace.Map
local SS = game:GetService("ServerStorage")
local rows = {}
for _, tag in CS:GetAllTags() do
	local all = CS:GetTagged(tag)
	local underMap, underSS = 0, 0
	for _, inst in all do
		if inst:IsDescendantOf(map) then
			underMap += 1
		elseif inst:IsDescendantOf(SS) then
			underSS += 1
		end
	end
	table.insert(rows, string.format("%s: %d (%d under Map, %d under ServerStorage)", tag, #all, underMap, underSS))
end
table.sort(rows)
return table.concat(rows, "\n")
