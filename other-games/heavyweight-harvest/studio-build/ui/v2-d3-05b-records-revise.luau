assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- v2-d3-05b-records-revise.luau (experience-designer, giant-pumpkin v2 drop 3, build; execute_luau, Edit, in the Drop 3 layout; run after 05)
-- Revision after the first measurement (v2-d3-99): shrinking the three record rows by 12% (05) cost the board's content more than it needed. Now the
-- room for the "Players' best" tab comes mostly from the title, which had room to spare (58 px; 17-21 px on a phone from the board):
--   * Title gets a D3 UIScale "Drop3Scale" 0.85 about its top centre (Title is re-anchored (0, 0) -> (0.5, 0) with its Position moved by the same
--     amount, so the Drop 2 board draws as before): 49.3 px, its line moved up inside the unchanged red band;
--   * the tab now overlaps the band's empty lower part: SubTab 90-134, its shadow to 139, the sub-line centred at 112;
--   * the rows' Drop3Scale goes 0.88 -> 0.96: rows 141.8-232, 247.8-338, 353.8-444, row text 38.4 px (Drop 2: 40).
local gui = workspace.Map.Hub.RecordsBoard.BoardFace.BoardGui
local title = gui.Title :: TextLabel
assert(title:FindFirstChild("Drop3Scale") == nil, "Title already has Drop3Scale")
local before = { title.AbsolutePosition, title.AbsoluteSize }
local d = Vector2.new(0.5, 0) - title.AnchorPoint
local p, s = title.Position, title.Size
title.Position = UDim2.new(p.X.Scale + s.X.Scale * d.X, p.X.Offset + math.round(s.X.Offset * d.X), p.Y.Scale + s.Y.Scale * d.Y, p.Y.Offset + math.round(s.Y.Offset * d.Y))
title.AnchorPoint = Vector2.new(0.5, 0)
task.wait()
local moved = (title.AbsolutePosition - before[1]).Magnitude + (title.AbsoluteSize - before[2]).Magnitude
assert(moved < 0.05, "Title moved by " .. moved .. " px when re-anchored")
local scale = Instance.new("UIScale")
scale.Name = "Drop3Scale"
scale.Scale = 0.85
scale:SetAttribute("D3", true)
scale.Parent = title
gui.SubTab.Position = UDim2.new(0.5, 0, 0, 112)
gui.SubTabShadow.Position = UDim2.new(0.5, 0, 0, 117)
gui.SubLabel.Position = UDim2.new(0.5, 0, 0, 112)
for _, name in { "RowStrip1", "Row1", "RowStrip2", "Row2", "RowStrip3", "Row3" } do
	gui[name].Drop3Scale.Scale = 0.96
end
task.wait()
return string.format("v2-d3-05b: Title box y %.1f-%.1f (%.1f px text); tab y %d-%d; shadow to %d; RowStrip1 y %.1f-%.1f; row text %.1f px",
	title.AbsolutePosition.Y, title.AbsolutePosition.Y + title.AbsoluteSize.Y, title.TextSize * 0.85, gui.SubTab.AbsolutePosition.Y,
	gui.SubTab.AbsolutePosition.Y + gui.SubTab.AbsoluteSize.Y, gui.SubTabShadow.AbsolutePosition.Y + gui.SubTabShadow.AbsoluteSize.Y,
	gui.RowStrip1.AbsolutePosition.Y, gui.RowStrip1.AbsolutePosition.Y + gui.RowStrip1.AbsoluteSize.Y, gui.Row1.TextSize * 0.96)
