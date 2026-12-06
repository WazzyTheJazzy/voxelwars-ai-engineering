assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 0, ui-designer cycle 1, chunk 7: the left column's three buttons read as a set.
-- Measured at 844x390: VENUES at 18 px is 54 px wide in a 63 px button (4.5 px from the stroke) while
-- SHOP and STYLE are 37 and 41 px wide. Chunk 6's 4 px padding did not move it (the word still fits
-- at 18 in the padded box). Each of the three now caps its text at 16 px (UITextSizeConstraint
-- MaxTextSize 18 -> 16; the 14 px floor stays) with 3 px side padding, so SHOP, VENUES and STYLE
-- all draw at 16 px and VENUES sits about 7.5 px inside its stroke. Their size, place, Visible and
-- the VenueButton's run-time stroke (Hud) are untouched.
local StarterGui = game:GetService("StarterGui")

local MAX_TEXT = 16
local SIDE_PADDING = 3
local TOP_BOTTOM_PADDING = 2

local column = StarterGui.DropGui.Hud.LeftColumn
local out = {}
for _, name in { "StoreButton", "VenueButton", "StyleButton" } do
	local button = column[name]
	local constraint = button:FindFirstChildOfClass("UITextSizeConstraint")
	assert(constraint, name .. " has no UITextSizeConstraint")
	constraint.MaxTextSize = MAX_TEXT
	local padding = button:FindFirstChildOfClass("UIPadding")
	assert(padding, name .. " has no UIPadding (chunk 6)")
	padding.PaddingLeft = UDim.new(0, SIDE_PADDING)
	padding.PaddingRight = UDim.new(0, SIDE_PADDING)
	padding.PaddingTop = UDim.new(0, TOP_BOTTOM_PADDING)
	padding.PaddingBottom = UDim.new(0, TOP_BOTTOM_PADDING)
	table.insert(out, string.format("%s TextSize %d-%d | padding L/R=%d T/B=%d | Text=%q Visible=%s", name, constraint.MinTextSize, constraint.MaxTextSize, padding.PaddingLeft.Offset, padding.PaddingTop.Offset, button.Text, tostring(button.Visible)))
end
return table.concat(out, "\n")
