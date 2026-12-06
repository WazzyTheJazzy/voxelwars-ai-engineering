-- 05b-polish-seedpicker-place.luau: ui-designer, cycle 1, step 4b. At 667x339 the centred 0.72x0.88
-- panel sat over the top-left HUD row and cut the coin pill in half ("12,3"). Panels now hang under the
-- HUD row: AnchorPoint (0.5, 0), Position (0.5, 0.17), Size (0.72, 0.8) (top edge below the 44 px pills,
-- bottom edge inside the screen). Position, anchor and size only; Scale throughout.
-- Run through execute_luau, datamodel_type "Edit".
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
local gui = game:GetService("StarterGui"):FindFirstChild("GardenGui")
assert(gui and gui:IsA("ScreenGui"), "no StarterGui.GardenGui")
local panel = gui.SeedPicker
panel.AnchorPoint = Vector2.new(0.5, 0)
panel.Position = UDim2.fromScale(0.5, 0.17)
panel.Size = UDim2.fromScale(0.72, 0.8)
return "SeedPicker placed"
