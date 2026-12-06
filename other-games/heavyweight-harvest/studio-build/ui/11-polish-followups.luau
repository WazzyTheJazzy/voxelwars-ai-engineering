-- 11-polish-followups.luau: ui-designer, cycle 1, step 4b. Fixes found by the 667x339 preview rig:
--  1. The 8 px scroll bar of every list drew over the rows' right edge: right padding 6 -> 12 px on the
--     four lists (SeedPicker, ShopPanel, StorePanel, IndexPanel) and on the Index Headers (columns stay
--     aligned with the grid).
--  2. The shout banner covered the coin / bag / tokens pills on a narrow screen: the overlays now stack
--     below the HUD row: shout 0.155, harvest card 0.265, toasts 0.56 (cue label sits at 0.85).
--  3. Index cell: name and weight were separate lines floating in tall cells on a big screen; the name
--     now sits at the bottom of its box and the weight at the top of its box, so the pair reads as one
--     caption under the art; both may grow to 22 on a big screen.
-- Padding, positions, text alignment and a text-size cap only; nothing behavioural.
-- Run through execute_luau, datamodel_type "Edit".
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
local gui = game:GetService("StarterGui"):FindFirstChild("GardenGui")
assert(gui and gui:IsA("ScreenGui"), "no StarterGui.GardenGui")

local function padRight(o: Instance, right: number)
	local p = o:FindFirstChildOfClass("UIPadding")
	assert(p, o:GetFullName() .. " has no UIPadding")
	p.PaddingRight = UDim.new(0, right)
end
for _, path in ipairs({ "SeedPicker.List", "ShopPanel.List", "StorePanel.List", "IndexPanel.List", "IndexPanel.Headers" }) do
	local o = gui
	for part in string.gmatch(path, "[^%.]+") do
		o = o[part]
	end
	padRight(o, 12)
end

gui.ShoutBanner.Position = UDim2.fromScale(0.5, 0.155)
gui.HarvestCard.Position = UDim2.fromScale(0.5, 0.265)
gui.ToastStack.Position = UDim2.fromScale(0.5, 0.56)

local cell = gui.IndexPanel.List.Grid.RowTemplate
cell.NameLabel.TextYAlignment = Enum.TextYAlignment.Bottom
cell.LbsLabel.TextYAlignment = Enum.TextYAlignment.Top
cell.NameLabel:FindFirstChildOfClass("UITextSizeConstraint").MaxTextSize = 22
cell.LbsLabel:FindFirstChildOfClass("UITextSizeConstraint").MaxTextSize = 22

return "followups applied"
