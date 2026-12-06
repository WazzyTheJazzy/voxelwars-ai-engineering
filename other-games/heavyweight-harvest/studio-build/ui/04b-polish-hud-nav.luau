-- 04b-polish-hud-nav.luau: ui-designer, cycle 1, step 4b. Follow-up to 04-polish-hud.luau after the
-- first read-back: "📖 Index" wrapped onto two lines while the other three bar buttons stayed on one,
-- so the four labels now share one stacked layout (wider side padding makes every label wrap the same
-- way: emoji over word). Padding only; no other property.
-- Run through execute_luau, datamodel_type "Edit".
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
local gui = game:GetService("StarterGui"):FindFirstChild("GardenGui")
assert(gui and gui:IsA("ScreenGui"), "no StarterGui.GardenGui")
local bar = gui.Hud.ButtonBar
for _, name in ipairs({ "ShopButton", "IndexButton", "GiftButton", "StoreButton" }) do
	local p = bar[name]:FindFirstChildOfClass("UIPadding")
	assert(p, name .. " has no UIPadding")
	p.PaddingLeft, p.PaddingRight = UDim.new(0.12, 0), UDim.new(0.12, 0)
end
return "bar padding set"
