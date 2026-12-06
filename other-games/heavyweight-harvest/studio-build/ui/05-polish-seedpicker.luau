-- 05-polish-seedpicker.luau: ui-designer, cycle 1, step 4b. Visual polish of StarterGui.GardenGui.SeedPicker
-- (the seed bag / plant picker) and its RowTemplate prototype, so every Row_<id> clone GardenController
-- makes inherits the look. Colours, fonts, UICorner / UIStroke / UIGradient / UIPadding /
-- UITextSizeConstraint / UISizeConstraint, Scale sizes and positions, button AnchorPoint (0.5, 0.5).
-- Visible, Interactable, Text, ZIndex, names, parents and scripts are not touched. Idempotent.
-- Run through execute_luau, datamodel_type "Edit".
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
local gui = game:GetService("StarterGui"):FindFirstChild("GardenGui")
assert(gui and gui:IsA("ScreenGui"), "no StarterGui.GardenGui")

local function hex(h: string): Color3
	return Color3.fromHex(h)
end
local C = {
	cream = "#f3e3c3",
	creamLight = "#fbf1da",
	card = "#fbf3df",
	cardStroke = "#d7b987",
	chip = "#efdcb0",
	text = "#6e4527",
	muted = "#7a5a3a",
	wood = "#8a5a35",
	woodDark = "#6e4527",
	woodDeep = "#4a2f19",
	red = "#c8473a",
	redDark = "#8e2f25",
	green = "#44702a",
	greenDark = "#2f5019",
}
local BOLD, MEDIUM = Enum.Font.GothamBold, Enum.Font.GothamMedium
local PILL = UDim.new(0.5, 0)
local function find(root: Instance, path: string): any
	local cur = root
	for part in string.gmatch(path, "[^%.]+") do
		local nxt = cur:FindFirstChild(part)
		assert(nxt, "missing " .. path .. " at " .. part)
		cur = nxt
	end
	return cur
end
local function mod(parent: Instance, className: string, name: string): any
	local m = parent:FindFirstChildOfClass(className)
	if not m then
		m = Instance.new(className)
		m.Name = name
		m.Parent = parent
	end
	return m
end
local function corner(o: Instance, radius: UDim)
	mod(o, "UICorner", "Corner").CornerRadius = radius
end
local function stroke(o: Instance, colorHex: string, thickness: number)
	local s = mod(o, "UIStroke", "Stroke")
	s.Color = hex(colorHex)
	s.Thickness = thickness
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.LineJoinMode = Enum.LineJoinMode.Round
end
local function pad(o: Instance, l: number, r: number, t: number, b: number)
	local p = mod(o, "UIPadding", "Padding")
	p.PaddingLeft, p.PaddingRight, p.PaddingTop, p.PaddingBottom = UDim.new(l, 0), UDim.new(r, 0), UDim.new(t, 0), UDim.new(b, 0)
end
local function padPx(o: Instance, l: number, r: number, t: number, b: number)
	local p = mod(o, "UIPadding", "Padding")
	p.PaddingLeft, p.PaddingRight, p.PaddingTop, p.PaddingBottom = UDim.new(0, l), UDim.new(0, r), UDim.new(0, t), UDim.new(0, b)
end
local function textLimit(o: Instance, maxSize: number)
	local t = mod(o, "UITextSizeConstraint", "TextSizeLimit")
	t.MinTextSize = 14
	t.MaxTextSize = maxSize
end
local function sizeLimit(o: Instance, minSize: Vector2?, maxSize: Vector2)
	local s = mod(o, "UISizeConstraint", "SizeLimit")
	if minSize then
		s.MinSize = minSize
	end
	s.MaxSize = maxSize
end
local function look(o: any, fillHex: string, fillTransparency: number, textHex: string, font: Enum.Font)
	o.BackgroundColor3 = hex(fillHex)
	o.BackgroundTransparency = fillTransparency
	o.TextColor3 = hex(textHex)
	o.Font = font
	o.BorderSizePixel = 0
end

-- A panel: wooden frame, parchment fill, title sign, red close button.
local function stylePanel(panel: Frame, size: UDim2, maxSize: Vector2, titleWidth: number)
	panel.BackgroundColor3 = hex(C.cream)
	panel.BorderSizePixel = 0
	panel.Size = size
	corner(panel, UDim.new(0, 18))
	stroke(panel, C.wood, 5)
	local g = mod(panel, "UIGradient", "Gradient")
	g.Rotation = 90
	g.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(238, 226, 205))
	local limit = panel:FindFirstChildOfClass("UISizeConstraint")
	assert(limit, "panel has no UISizeConstraint")
	limit.MaxSize = maxSize -- MinSize 300x260 (PanelMinSize) stays
	local title = find(panel, "Title")
	look(title, C.wood, 0, C.creamLight, BOLD)
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.AnchorPoint = Vector2.new(0, 0.5)
	title.Position = UDim2.fromScale(0.025, 0.1)
	title.Size = UDim2.fromScale(titleWidth, 0.15)
	corner(title, UDim.new(0, 12))
	stroke(title, C.woodDark, 2)
	pad(title, 0.04, 0.02, 0.08, 0.08)
	textLimit(title, 34)
	sizeLimit(title, Vector2.new(0, 40), Vector2.new(math.huge, 64))
	local close = find(panel, "CloseButton")
	look(close, C.red, 0, C.creamLight, BOLD)
	close.AnchorPoint = Vector2.new(0.5, 0.5)
	close.Position = UDim2.fromScale(0.925, 0.1)
	close.Size = UDim2.fromScale(0.1, 0.15)
	corner(close, UDim.new(0, 12))
	stroke(close, C.redDark, 2)
	pad(close, 0.1, 0.1, 0.1, 0.1)
	textLimit(close, 30)
	close.TextStrokeColor3 = hex("#6d1f17")
	close.TextStrokeTransparency = 0.5
	local touch = close:FindFirstChildOfClass("UISizeConstraint")
	assert(touch, "close button lost its TouchMinSize")
	touch.MaxSize = Vector2.new(64, 64)
end
local function styleList(list: ScrollingFrame, y: number, height: number)
	list.Position = UDim2.fromScale(0, y)
	list.Size = UDim2.fromScale(1, height)
	list.ScrollBarThickness = 8
	list.ScrollBarImageColor3 = hex(C.wood)
	list.BorderSizePixel = 0
	padPx(list, 6, 6, 4, 4)
end
local function styleRow(row: Frame)
	row.BackgroundColor3 = hex(C.card)
	row.BackgroundTransparency = 0
	row.BorderSizePixel = 0
	corner(row, UDim.new(0, 12))
	stroke(row, C.cardStroke, 2)
end
local function rowLabel(o: any, font: Enum.Font, colorHex: string, maxText: number, xAlign: Enum.TextXAlignment, ax: number, x: number, w: number, h: number)
	o.Font = font
	o.TextColor3 = hex(colorHex)
	o.BackgroundTransparency = 1
	o.TextXAlignment = xAlign
	o.AnchorPoint = Vector2.new(ax, 0.5)
	o.Position = UDim2.fromScale(x, 0.5)
	o.Size = UDim2.fromScale(w, h)
	textLimit(o, maxText)
end
local function chip(o: any, ax: number, x: number, w: number, h: number, font: Enum.Font, colorHex: string, maxText: number)
	look(o, C.chip, 0, colorHex, font)
	o.AnchorPoint = Vector2.new(ax, 0.5)
	o.Position = UDim2.fromScale(x, 0.5)
	o.Size = UDim2.fromScale(w, h)
	corner(o, PILL)
	pad(o, 0.08, 0.08, 0, 0)
	textLimit(o, maxText)
	sizeLimit(o, nil, Vector2.new(math.huge, 44))
end
local function button(o: any, fillHex: string, strokeHex: string, maxText: number, maxSize: Vector2, x: number, y: number, w: number, h: number)
	look(o, fillHex, 0, C.creamLight, BOLD)
	o.AnchorPoint = Vector2.new(0.5, 0.5)
	o.Position = UDim2.fromScale(x, y)
	o.Size = UDim2.fromScale(w, h)
	corner(o, UDim.new(0, 12))
	stroke(o, strokeHex, 2)
	pad(o, 0.06, 0.06, 0.1, 0.1)
	textLimit(o, maxText)
	local touch = o:FindFirstChildOfClass("UISizeConstraint")
	assert(touch, o.Name .. " lost its TouchMinSize")
	touch.MaxSize = maxSize
end

local panel = find(gui, "SeedPicker")
stylePanel(panel, UDim2.fromScale(0.72, 0.88), Vector2.new(880, 640), 0.76)
styleList(find(panel, "List"), 0.2, 0.78)

local row = find(panel, "List.RowTemplate")
styleRow(row)
rowLabel(find(row, "NameLabel"), BOLD, C.text, 26, Enum.TextXAlignment.Left, 0, 0.035, 0.42, 0.8)
rowLabel(find(row, "MoonLabel"), BOLD, C.text, 26, Enum.TextXAlignment.Center, 0.5, 0.53, 0.09, 0.8)
chip(find(row, "CountLabel"), 0.5, 0.655, 0.15, 0.56, BOLD, C.text, 22)
button(find(row, "PlantButton"), C.green, C.greenDark, 26, Vector2.new(170, 64), 0.865, 0.5, 0.22, 0.76)

local empty = find(panel, "EmptyLabel")
rowLabel(empty, MEDIUM, C.muted, 24, Enum.TextXAlignment.Center, 0.5, 0.5, 0.9, 0.2)
empty.Position = UDim2.fromScale(0.5, 0.45) -- a free-standing label: centred in the list area, not a row
button(find(panel, "ShopLinkButton"), C.green, C.greenDark, 26, Vector2.new(320, 64), 0.5, 0.68, 0.46, 0.14)

return "SeedPicker polished"
