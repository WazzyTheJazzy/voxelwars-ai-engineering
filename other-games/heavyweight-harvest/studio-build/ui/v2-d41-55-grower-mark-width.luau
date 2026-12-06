assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- Giant Pumpkin v2 Drop 4.1, ui-designer finisher (2026-10-16), write chunk 55: GrowerSign.Panel.GrowerMark is widened.
-- Why: review 147 #1 and the Game Master's task item 1. GrowerBeds keeps the clone's PixelsPerStud at the template's 80, where
-- "Fair grower" (Nunito ExtraBold 32) is 132 px wide (chunk 54b) in a label 0.30 x 448 = 134.4 px wide: 2.4 px (1.8%) spare, so
-- one font or locale rounding away from "Fair gro...". At 0.33 the label is 147.8 px: 15.8 px (12.0%) spare. The label is left
-- aligned and its Position is untouched, so the text, the sun hat beside it and the pair's centring on the panel do not move;
-- only the invisible right edge grows (to x 0.736 of the panel, inside it). Size X scale only; Y and the offsets are kept.
-- Idempotent: it sets the value, so a second run changes nothing.
local GROWER_MARK_WIDTH = 0.33
local RS = game:GetService("ReplicatedStorage")
local ui = RS:FindFirstChild("Assets") and RS.Assets:FindFirstChild("Ui")
local sign = ui and ui:FindFirstChild("GrowerSign")
local panel = sign and sign:FindFirstChild("Panel")
local mark = panel and panel:FindFirstChild("GrowerMark")
if mark == nil or not mark:IsA("TextLabel") then
	return "MISSING: ReplicatedStorage.Assets.Ui.GrowerSign.Panel.GrowerMark"
end
local before = mark.Size
mark.Size = UDim2.new(GROWER_MARK_WIDTH, before.X.Offset, before.Y.Scale, before.Y.Offset)
local after = mark.Size
return string.format("GrowerMark.Size %s -> %s | Position %s (unchanged) | Text %q | TextXAlignment %s | TextTruncate %s", tostring(before), tostring(after), tostring(mark.Position), mark.Text, mark.TextXAlignment.Name, mark.TextTruncate.Name)
