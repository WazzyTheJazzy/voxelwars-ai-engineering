assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- Giant Pumpkin v2 Drop 4.1, ui-designer finisher (2026-10-16): the ROLLBACK of every change this run made (chunks 55, 56, 59 and 60;
-- chunk 59 also raised the chip's height cap to 120 and chunk 60 put it back to 60, so the chip's net change is its width cap).
-- It puts back exactly the values the write chunks read before they wrote (each chunk's return line has them). Nothing else was
-- changed by the ui-designer: no instance was created, renamed, re-parented or deleted, and no script was written.
--   ReplicatedStorage.Assets.Ui.GrowerSign.Panel.GrowerMark.Size   {0.33, 0}, {0.173, 0}  ->  {0.3, 0}, {0.173, 0}
--   ReplicatedFirst.LoadingGui.Programme.Lead.Chip.UISizeConstraint.MaxSize   (230, 60)  ->  (260, 60)
--   ReplicatedFirst.LoadingGui.Programme.Lead.Headline.AutomaticSize   Y  ->  None
-- It also clears the UiDesignerBaseline attribute from the five roots if one is still there (chunk 96 removes it after the last check).
-- Idempotent. Run it only to undo the ui-designer's pass; Studio's Undo history is not available to an MCP session.
local RF = game:GetService("ReplicatedFirst")
local RS = game:GetService("ReplicatedStorage")
local out: { string } = {}
local ui = RS:FindFirstChild("Assets") and RS.Assets:FindFirstChild("Ui")
local mark = ui and ui:FindFirstChild("GrowerSign") and ui.GrowerSign:FindFirstChild("Panel") and ui.GrowerSign.Panel:FindFirstChild("GrowerMark")
if mark and mark:IsA("TextLabel") then
	local before = mark.Size
	mark.Size = UDim2.new(0.3, before.X.Offset, before.Y.Scale, before.Y.Offset)
	table.insert(out, string.format("GrowerMark.Size %s -> %s", tostring(before), tostring(mark.Size)))
else
	table.insert(out, "MISSING GrowerSign.Panel.GrowerMark")
end
local lead = RF:FindFirstChild("LoadingGui") and RF.LoadingGui:FindFirstChild("Programme") and RF.LoadingGui.Programme:FindFirstChild("Lead")
local chip = lead and lead:FindFirstChild("Chip")
local cap = chip and chip:FindFirstChildOfClass("UISizeConstraint")
if cap then
	local before = cap.MaxSize
	cap.MaxSize = Vector2.new(260, 60)
	table.insert(out, string.format("Chip MaxSize %s -> %s", tostring(before), tostring(cap.MaxSize)))
else
	table.insert(out, "MISSING Lead.Chip.UISizeConstraint")
end
local headline = lead and lead:FindFirstChild("Headline")
if headline and headline:IsA("TextLabel") then
	local before = headline.AutomaticSize
	headline.AutomaticSize = Enum.AutomaticSize.None
	table.insert(out, string.format("Headline.AutomaticSize %s -> %s", before.Name, headline.AutomaticSize.Name))
else
	table.insert(out, "MISSING Lead.Headline")
end
for _, root in { RF:FindFirstChild("LoadingBackdrop"), RF:FindFirstChild("LoadingGui"), ui and ui:FindFirstChild("FolkBadge"), ui and ui:FindFirstChild("FolkSay"), ui and ui:FindFirstChild("GrowerSign") } do
	if root and root:GetAttribute("UiDesignerBaseline") ~= nil then
		root:SetAttribute("UiDesignerBaseline", nil)
		table.insert(out, "removed UiDesignerBaseline from " .. root:GetFullName())
	end
end
return table.concat(out, "\n")
