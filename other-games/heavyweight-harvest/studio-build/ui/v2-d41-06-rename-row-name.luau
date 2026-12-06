assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- Giant Pumpkin v2 Drop 4.1 "The fair comes alive", experience-designer build (2026-10-16), write chunk 06: the one
-- deliberate rename from the UI Brief. A child named "Name" is shadowed by the Instance property Name on dotted access
-- (row.Name is the string "Row1", so row.Name.Text errors: found by the capture rig's first call). The shipped game never
-- uses a child called Name; it uses NameLabel everywhere (EventChip, the stall cards, the podium plates, the Season page).
-- So Programme.List.Row1..Row5.Name becomes NameLabel, as Drop 4 renamed FacePicker's Selected to PickedRing. FolkBadge
-- is built with Plate.NameLabel from the start (chunk 07). Idempotent: renames only what is still called Name.
local RF = game:GetService("ReplicatedFirst")
local list = RF:FindFirstChild("LoadingGui")
list = list and list:FindFirstChild("Programme")
list = list and list:FindFirstChild("List")
if list == nil then
	return "MISSING: ReplicatedFirst.LoadingGui.Programme.List"
end
local renamed = 0
for k = 1, 5 do
	local row = list:FindFirstChild("Row" .. k)
	local label = row and row:FindFirstChild("Name")
	if label and label:IsA("TextLabel") then
		label.Name = "NameLabel"
		renamed += 1
	end
end
local now = {}
for k = 1, 5 do
	local row = list:FindFirstChild("Row" .. k)
	table.insert(now, string.format("Row%d.NameLabel %s", k, tostring(row and row:FindFirstChild("NameLabel") ~= nil)))
end
return string.format("renamed %d; %s", renamed, table.concat(now, ", "))
