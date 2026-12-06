-- 15-polish-card-position.luau: ui-designer, cycle 1, step 4b. The numeric overlap check on the 667x339
-- rig found the harvest card (top 0.14 = 47 px) overlapping the 44 px bag / tokens pills (bottom 51 px)
-- by 3 px. The card moves to 0.15 (toasts stay at 0.44, below the card's bottom edge at 0.43).
-- Position only, in Scale. Run through execute_luau, datamodel_type "Edit".
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
local gui = game:GetService("StarterGui"):FindFirstChild("GardenGui")
assert(gui and gui:IsA("ScreenGui"), "no StarterGui.GardenGui")
gui.HarvestCard.Position = UDim2.fromScale(0.5, 0.15)
return "harvest card at 0.15"
