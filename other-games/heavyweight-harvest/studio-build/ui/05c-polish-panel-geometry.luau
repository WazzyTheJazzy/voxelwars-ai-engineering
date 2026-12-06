-- 05c-polish-panel-geometry.luau: ui-designer, cycle 1, step 4b. One panel geometry for every panel so
-- they never jump between opens: AnchorPoint (0.5, 0), Position (0.5, 0.16), Size (0.72, 0.82) (the
-- Index panel is wider, set in its own chunk). The 44 px bag/coin row ends at 15% of a 339 px phone
-- screen, the panel starts at 16%; row heights stay at 44 px or more on a phone. Applied here to the
-- SeedPicker; ShopPanel, GiftPanel and StorePanel get the same numbers in their own chunks.
-- Run through execute_luau, datamodel_type "Edit".
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
local gui = game:GetService("StarterGui"):FindFirstChild("GardenGui")
assert(gui and gui:IsA("ScreenGui"), "no StarterGui.GardenGui")
local panel = gui.SeedPicker
panel.AnchorPoint = Vector2.new(0.5, 0)
panel.Position = UDim2.fromScale(0.5, 0.16)
panel.Size = UDim2.fromScale(0.72, 0.82)
return "SeedPicker geometry set"
