assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-105-c2-mark-read.luau (world-builder, giant-pumpkin v2 drop 4.1 follow-up run, report 145; Edit via execute_luau; READ ONLY)
-- (a one-off read of the moved mark and its neighbours' standing data for report 145; read only)
-- The installed Folk_C2 and the marks the board's chains pass (X_C2N3, N3, X_N3HB, H_BOARD): parent, WorldCFrame, yaw, Kind, tags; the size of Hub.Decor.BuntingPoleColliders; any WB* leftover in Workspace.
-- (Saved after it ran: the file name and this description are the only lines added; the code is as sent.)
local CS = game:GetService("CollectionService")
local out = {}
for _, a in CS:GetTagged("FolkMark") do
	local id = a:GetAttribute("MarkId")
	if id == "C2" or id == "X_C2N3" or id == "N3" or id == "H_BOARD" or id == "X_N3HB" then
		local cf = (a :: Attachment).WorldCFrame
		local yaw = math.deg(math.atan2(-cf.LookVector.X, -cf.LookVector.Z))
		table.insert(out, string.format("%s: %s, parent %s, WorldCFrame (%.2f, %.2f, %.2f) yaw %.1f, Kind %s, tags [%s]", tostring(id), a.Name, a.Parent and a.Parent:GetFullName() or "nil", cf.X, cf.Y, cf.Z, yaw, tostring(a:GetAttribute("Kind")), table.concat(CS:GetTags(a), ",")))
	end
end
table.sort(out)
local pole = workspace.Map.Hub.Decor:FindFirstChild("BuntingPoleColliders")
table.insert(out, "BuntingPoleColliders: " .. (if pole then string.format("%s size (%.0f, %.0f, %.0f) CanCollide %s", pole.ClassName, (pole :: BasePart).Size.X, (pole :: BasePart).Size.Y, (pole :: BasePart).Size.Z, tostring((pole :: BasePart).CanCollide)) else "not found"))
local stray = {}
for _, c in workspace:GetChildren() do
	if string.sub(c.Name, 1, 2) == "WB" then
		table.insert(stray, c.Name)
	end
end
table.insert(out, "WB* in Workspace: " .. (if #stray == 0 then "none" else table.concat(stray, ", ")))
return table.concat(out, "\n")
