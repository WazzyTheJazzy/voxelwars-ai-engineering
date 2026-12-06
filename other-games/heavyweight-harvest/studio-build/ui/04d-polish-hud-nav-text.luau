-- 04d-polish-hud-nav-text.luau: ui-designer, cycle 1, step 4b. Preview at 667x339 showed the 44 px bar
-- buttons clipping "Index" and "Store" to "Inde" / "Stor": UIPadding makes the label's text area
-- clip, and 12% side padding left 33 px for a 38 px word. Side padding drops to 3% (word fits 42 px),
-- and the largest text on the 88 px desktop buttons drops to 20 so all four labels stay on one line there
-- (and on two lines, emoji over word, on a phone). Padding and text cap only.
-- Run through execute_luau, datamodel_type "Edit".
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
local gui = game:GetService("StarterGui"):FindFirstChild("GardenGui")
assert(gui and gui:IsA("ScreenGui"), "no StarterGui.GardenGui")
for _, name in ipairs({ "ShopButton", "IndexButton", "GiftButton", "StoreButton" }) do
	local b = gui.Hud.ButtonBar[name]
	local p = b:FindFirstChildOfClass("UIPadding")
	assert(p, name .. " has no UIPadding")
	p.PaddingLeft, p.PaddingRight = UDim.new(0.03, 0), UDim.new(0.03, 0)
	local t = b:FindFirstChildOfClass("UITextSizeConstraint")
	assert(t, name .. " has no UITextSizeConstraint")
	t.MaxTextSize = 20
end
return "bar nav text set"
