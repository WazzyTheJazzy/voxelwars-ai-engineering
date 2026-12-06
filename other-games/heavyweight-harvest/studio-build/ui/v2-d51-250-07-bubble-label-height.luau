assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405)
-- Giant Pumpkin v2 Drop 5.1, ui-designer finisher (report 250), chunk 07: report 228 ISSUES #7 (LOW, never closed), found again in the sweep.
-- The bubble buttons' word boxes were 13.9 px tall at 844x390 for 14 px text (TextFits false by 0.1 px) on the nine shipped buttons
-- (Label Size Y 0.1829) and 14.4 px on PropButton, LookButton and CheerButton (0.19); at 640x360 every one was under 14. Now 0.195 on all
-- twelve word labels: 14.8 px at 844x390, 15.2 at 667x375, 14.2 at 640x360. Each label hangs from the button's bottom edge
-- (AnchorPoint 0.5, 1) and its top (0.805) stays clear of the disc (ends at 0.7317). TendButton and GameButton (side labels) are not touched.
-- Visual properties only; idempotent.
local buttons = game:GetService("StarterGui").ActionGui.Bubble.Buttons
local done = {}
for _, name in { "PlantButton", "WaterButton", "BoostButton", "WeighButton", "NewPlotButton", "TreatButton", "StallButton", "FindSeedsButton", "FaceButton",
	"PropButton", "LookButton", "CheerButton" } do
	local label = buttons[name].Label :: TextLabel
	label.Size = UDim2.new(label.Size.X.Scale, label.Size.X.Offset, 0.195, 0)
	table.insert(done, string.format("%s %s", name, tostring(label.Size)))
end
return table.concat(done, "\n")
