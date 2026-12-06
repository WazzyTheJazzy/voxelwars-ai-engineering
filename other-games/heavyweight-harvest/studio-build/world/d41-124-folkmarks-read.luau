assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-124-folkmarks-read.luau (world-builder, giant-pumpkin v2 drop 4.1 ad-capture run, report 155; Edit via execute_luau, READ ONLY)
-- Every FolkMark attachment (the fair people's stand points): MarkId, its attributes, and its world position, in MarkId order; with the Hub fairgoer rigs' attributes (Role, GrowerIndex, Home) and facing.
-- The cameras for the Meet-the-growers and the podium frames are planned from these. Writes nothing.
local CS = game:GetService("CollectionService")
local out = {}
local rows = {}
for _, a in CS:GetTagged("FolkMark") do
	if a:IsA("Attachment") then
		local at = a.WorldPosition
		local attrs = {}
		for k, v in a:GetAttributes() do
			if k ~= "MarkId" then
				table.insert(attrs, k .. "=" .. tostring(v))
			end
		end
		table.sort(attrs)
		table.insert(rows, { id = tostring(a:GetAttribute("MarkId")), line = string.format("%-8s (%.1f, %.1f, %.1f) %s  [%s]", tostring(a:GetAttribute("MarkId")), at.X, at.Y, at.Z, table.concat(attrs, " "), a.Parent and a.Parent.Name or "?") })
	end
end
table.sort(rows, function(x, y)
	return x.id < y.id
end)
for _, r in rows do
	table.insert(out, r.line)
end
table.insert(out, "-- hub rigs")
for _, m in workspace.Map.Hub.People:GetChildren() do
	local look = m:GetPivot().LookVector
	local attrs = {}
	for k, v in m:GetAttributes() do
		table.insert(attrs, k .. "=" .. tostring(v))
	end
	table.sort(attrs)
	table.insert(out, string.format("%s at (%.1f, %.1f, %.1f) facing (%.2f, %.2f) %s", m.Name, m:GetPivot().Position.X, m:GetPivot().Position.Y, m:GetPivot().Position.Z, look.X, look.Z, table.concat(attrs, " ")))
end
return #rows .. " marks\n" .. table.concat(out, "\n")
