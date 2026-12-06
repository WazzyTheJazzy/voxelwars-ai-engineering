-- d41-168-edge-marks-readback.luau (world-builder, giant-pumpkin v2 drop 4.1 fix round 3, world part, report 159; Edit via execute_luau; READ ONLY)
-- (Run twice: after the first install, with the t marks 0.5 stud beyond the face (X_B1t at (94.96, -151.47), X_V2at at (94.49, -85)), and after the second, the final one (X_B1t (95.12, -152.03), X_V2at (95.02, -85)).)
-- The four edge marks as the install left them: the Attachment's parent, tag, MarkId and Kind attributes, WorldCFrame position and yaw, and the floor a ray down finds under each (the install's floorAt), plus the
-- totals: FolkMark tagged, how many on Workspace.Terrain and how many on Map parts, and the Walk count.
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
local CS = game:GetService("CollectionService")
local MAP = workspace:WaitForChild("Map")
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
params.FilterDescendantsInstances = { MAP.Hub:FindFirstChild("People") }
params.RespectCanCollide = true
local out = {}
local byId: { [string]: Attachment } = {}
local terrain, onMap, walk = 0, 0, 0
for _, inst in CS:GetTagged("FolkMark") do
	if inst:IsA("Attachment") then
		byId[tostring(inst:GetAttribute("MarkId"))] = inst
		if inst.Parent == workspace.Terrain then
			terrain += 1
		else
			onMap += 1
		end
		if inst:GetAttribute("Kind") == "Walk" then
			walk += 1
		end
	end
end
for _, id in { "X_B1", "X_B1e", "X_B1t", "X_V4", "X_V2a", "X_V2ae", "X_V2at", "X_V2b" } do
	local a = byId[id]
	if a == nil then
		table.insert(out, id .. ": MISSING")
	else
		local wcf = a.WorldCFrame
		local yaw = math.deg(math.atan2(-wcf.LookVector.X, -wcf.LookVector.Z))
		local r = workspace:Raycast(Vector3.new(wcf.X, 8, wcf.Z), Vector3.new(0, -20, 0), params)
		table.insert(out, string.format("%-7s on %s: tags [%s], MarkId %s, Kind %s, feet (%.2f, %.2f, %.2f), yaw %.2f; floor under it %s y %.3f (the mark stands %.3f above it)", id, a.Parent and a.Parent:GetFullName():gsub("^Workspace%.Map%.", "") or "?", table.concat(CS:GetTags(a), ","), tostring(a:GetAttribute("MarkId")), tostring(a:GetAttribute("Kind")), wcf.X, wcf.Y, wcf.Z, yaw, r and r.Instance.Name or "NONE", r and r.Position.Y or 0, r and (wcf.Y - r.Position.Y) or 0))
	end
end
local total = 0
for _ in byId do
	total += 1
end
table.insert(out, string.format("FolkMark tagged %d (%d on Workspace.Terrain, %d on Map floor parts); Walk %d", total, terrain, onMap, walk))
return table.concat(out, "\n")
