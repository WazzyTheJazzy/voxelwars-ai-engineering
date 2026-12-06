assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-94-marks-table-read.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1; Edit via execute_luau; READ ONLY)
-- The installed FolkMarks as the report's table: MarkId | Kind | x | y (feet) | z | yaw (degrees, CFrame.Angles(0, rad(yaw), 0): 0 faces -Z, 90 faces -X) | the instance the Attachment is on, in the order of d41-90's MARKS.
local D: any = (_G :: any).D41Install
assert(D, "load d41-90-install.luau first")
local CS = game:GetService("CollectionService")
local byId: { [string]: Attachment } = {}
for _, a in CS:GetTagged("FolkMark") do
	if a:IsA("Attachment") then
		byId[tostring(a:GetAttribute("MarkId"))] = a
	end
end
local out = {}
for _, row in D.MARKS do
	local a = byId[row[1]]
	if not a then
		table.insert(out, row[1] .. " | MISSING")
	else
		local cf = a.WorldCFrame
		local yaw = math.deg(math.atan2(-cf.LookVector.X, -cf.LookVector.Z))
		local p = a.Parent
		local where = if p == workspace.Terrain then "Workspace.Terrain" else (p :: Instance):GetFullName():gsub("^Workspace%.Map%.", "")
		table.insert(out, string.format("%s | %s | %.2f | %.2f | %.2f | %.1f | %s | %s", row[1], tostring(a:GetAttribute("Kind")), cf.X, cf.Y, cf.Z, yaw, where, a.Name))
	end
end
return table.concat(out, "\n")
