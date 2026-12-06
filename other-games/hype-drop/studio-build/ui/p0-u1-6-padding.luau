assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 0, ui-designer cycle 1, chunk 6: breathing room for text that fills its own glass.
-- Measured at 844x390 (a client sandbox of the live tree, worst-case strings): these elements draw
-- their text so close to the stroke that glyphs touch it: the CalibratePad's text is 248 of 253 px wide
-- (2.6 px a side), VENUES is 4.5 px from its button's stroke, DropBanner's and HeadlineBanner's text
-- is as tall as the pill (0.4 and 0.8 px of margin). A UIPadding on each shrinks the text box a
-- little, so TextScaled settles one or two sizes lower and the text sits inside the stroke. UIPadding
-- changes neither the element's AbsoluteSize (Hud reads the banners' and the hint's) nor its place.
-- The 14 px floor stays: the UITextSizeConstraint on each is untouched, and the check chunk (p0-u1-9)
-- re-measures the worst-case strings after this chunk.
local StarterGui = game:GetService("StarterGui")

-- { path, left/right px, top/bottom px }
local PADS = {
	{ "DropGui.Hud.LeftColumn.StoreButton", 4, 2 },
	{ "DropGui.Hud.LeftColumn.VenueButton", 4, 2 },
	{ "DropGui.Hud.LeftColumn.StyleButton", 4, 2 },
	{ "DropGui.Hud.DropBanner", 10, 4 },
	{ "DropGui.Hud.HeadlineBanner", 12, 4 },
	{ "DropGui.Hud.DesktopHint", 8, 2 },
	{ "DropGui.Hud.HoloTagButton", 8, 3 },
	{ "DropGui.CalibratePanel.CalibratePad", 14, 8 },
}

local function resolve(path: string): Instance
	local current: Instance = StarterGui
	for name in string.gmatch(path, "[^%.]+") do
		local child = current:FindFirstChild(name)
		assert(child, "missing " .. path .. " at " .. name)
		current = child
	end
	return current
end

local out = {}
for _, row in PADS do
	local object = resolve(row[1])
	assert(object:IsA("TextLabel") or object:IsA("TextButton"), row[1] .. " is not a text object")
	local padding = object:FindFirstChildOfClass("UIPadding")
	if padding == nil then
		padding = Instance.new("UIPadding")
		padding.Name = "Padding"
		padding.Parent = object
	end
	padding.PaddingLeft = UDim.new(0, row[2])
	padding.PaddingRight = UDim.new(0, row[2])
	padding.PaddingTop = UDim.new(0, row[3])
	padding.PaddingBottom = UDim.new(0, row[3])
end
-- Read back, with the constraint that must still be there.
for _, row in PADS do
	local object = resolve(row[1])
	local count = 0
	local padding
	for _, child in object:GetChildren() do
		if child:IsA("UIPadding") then
			count += 1
			padding = child
		end
	end
	local constraint = object:FindFirstChildOfClass("UITextSizeConstraint")
	table.insert(out, string.format("%s UIPadding x%d L/R=%s T/B=%s | TextSize %s-%s", row[1]:gsub("^DropGui%.", ""), count, tostring(padding.PaddingLeft.Offset), tostring(padding.PaddingTop.Offset), constraint and tostring(constraint.MinTextSize) or "-", constraint and tostring(constraint.MaxTextSize) or "-"))
end
return table.concat(out, "\n")
