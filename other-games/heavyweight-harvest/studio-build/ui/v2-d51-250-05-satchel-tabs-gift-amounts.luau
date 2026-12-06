assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405)
-- Giant Pumpkin v2 Drop 5.1, ui-designer finisher (report 250), chunk 05: the 360-pt phones in the sweep (buglist #10, "the Satchel Treats tab label is marginal").
-- Seen in a play client's rig at 640x360: the tab labels "Seeds", "Treats" and "Season" lost their last letter ("Seed", "Treat", "Seaso"),
-- and the Day 5 gift amount "10,000" lost its last zero. Both fit at 844x390 and 667x375 already (49 px of 49.2 for the amount).
--   SatchelGui.Satchel.Tabs.SeedsTab, IndexTab, TreatsTab, SeasonTab: Label Size X now runs to the tab's right edge (X + width = 1):
--     Seeds 0.60 -> 0.64, Index 0.5833 -> 0.625, Treats 0.6296 -> 0.6667, Season 0.6429 -> 0.6786 (position and height unchanged; the
--     text is left-aligned, so nothing moves on larger phones; the hidden Gift and Ribbons labels are not touched).
--   SatchelGui.Satchel.Pages.GiftPage.Tiles.Tile1..7.AmountLabel: Size X 0.94 -> 1.0 (centred: it was 47.8 px at 640x360, now 50.8).
-- Visual properties only; idempotent.
local sat = game:GetService("StarterGui").SatchelGui.Satchel
local done = {}
for _, name in { "SeedsTab", "IndexTab", "TreatsTab", "SeasonTab" } do
	local label = sat.Tabs[name].Label :: TextLabel
	label.Size = UDim2.new(1 - label.Position.X.Scale, 0, label.Size.Y.Scale, label.Size.Y.Offset)
	table.insert(done, string.format("%s.Label pos X %.5f size X %.5f", name, label.Position.X.Scale, label.Size.X.Scale))
end
local tiles = sat.Pages.GiftPage.Tiles
for n = 1, 7 do
	local amount = tiles["Tile" .. n].AmountLabel :: TextLabel
	amount.Size = UDim2.new(1, 0, amount.Size.Y.Scale, amount.Size.Y.Offset)
end
table.insert(done, "Tile1..7 AmountLabel size " .. tostring(tiles.Tile1.AmountLabel.Size))
return table.concat(done, "\n")
