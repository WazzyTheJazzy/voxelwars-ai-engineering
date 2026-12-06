-- 04c-polish-hud-anchors.luau: ui-designer, cycle 1, step 4b. UIAnimations presses a button with a
-- UIScale, and a UIScale shrinks an element around its AnchorPoint (measured in Studio: anchor (0,0)
-- keeps the top-left corner fixed, so the press sinks toward the corner). Buttons get AnchorPoint
-- (0.5, 0.5) so the press shrinks toward the middle. The four bar buttons are UIListLayout children:
-- a layout places the rectangle by its top-left whatever the anchor (measured), so nothing moves.
-- The bag button (not in a layout) keeps its on-screen centre: Position becomes the centre point.
-- Run through execute_luau, datamodel_type "Edit".
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
local gui = game:GetService("StarterGui"):FindFirstChild("GardenGui")
assert(gui and gui:IsA("ScreenGui"), "no StarterGui.GardenGui")
local hud = gui.Hud
local bag = hud.BagButton
bag.AnchorPoint = Vector2.new(0.5, 0.5)
bag.Position = UDim2.fromScale(0.2 + 0.11 / 2, 0.02 + 0.085 / 2)
for _, name in ipairs({ "ShopButton", "IndexButton", "GiftButton", "StoreButton" }) do
	hud.ButtonBar[name].AnchorPoint = Vector2.new(0.5, 0.5)
end
return "hud anchors set"
