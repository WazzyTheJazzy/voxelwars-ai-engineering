-- 08-polish-index.luau: ui-designer, cycle 1, step 4b. Visual polish of StarterGui.GardenGui.IndexPanel
-- (the pumpkin Index) and its two prototypes: the header label (Headers.RowTemplate) and the cell
-- (List.Grid.RowTemplate with Viewport / NameLabel / LbsLabel), which GardenController clones 35 + 5
-- times. The panel is wider than the others (a five-column grid: 0.96 of a phone, capped on desktop);
-- the completion badge moves into the title row; the headers get two lines of height ("Harvest Festival
-- 2026"); the art window gets a dark-wood backdrop so every pumpkin colour (even the cream Lumina)
-- reads. GardenController sets the grid's cell sizes at run time; only the cell's insides are set here.
-- Visible, Interactable, Text, ZIndex, names, parents, scripts untouched. Idempotent.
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
	text = "#6e4527",
	muted = "#7a5a3a",
	wood = "#8a5a35",
	woodDark = "#6e4527",
	woodDeep = "#4a2f19",
	red = "#c8473a",
	redDark = "#8e2f25",
	hay = "#e2c25a",
	display = "#5b3f27",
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

local function stylePanel(panel: Frame, size: UDim2, y: number, maxSize: Vector2, titleWidth: number)
	panel.BackgroundColor3 = hex(C.cream)
	panel.BorderSizePixel = 0
	panel.AnchorPoint = Vector2.new(0.5, 0)
	panel.Position = UDim2.fromScale(0.5, y)
	panel.Size = size
	corner(panel, UDim.new(0, 18))
	stroke(panel, C.wood, 5)
	local g = mod(panel, "UIGradient", "Gradient")
	g.Rotation = 90
	g.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(238, 226, 205))
	local limit = panel:FindFirstChildOfClass("UISizeConstraint")
	assert(limit, "panel has no UISizeConstraint")
	limit.MaxSize = maxSize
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
local function cellLabel(o: any, font: Enum.Font, colorHex: string, maxText: number, y: number, h: number)
	o.Font = font
	o.TextColor3 = hex(colorHex)
	o.BackgroundTransparency = 1
	o.TextXAlignment = Enum.TextXAlignment.Center
	o.AnchorPoint = Vector2.new(0, 0)
	o.Position = UDim2.fromScale(0.03, y)
	o.Size = UDim2.fromScale(0.94, h)
	textLimit(o, maxText)
end

local panel = find(gui, "IndexPanel")
stylePanel(panel, UDim2.fromScale(0.96, 0.84), 0.145, Vector2.new(1080, 720), 0.46)

-- completion badge, in the title row between the title sign and the close button
local badge = find(panel, "CompletionLabel")
look(badge, C.hay, 0, C.text, BOLD)
badge.TextXAlignment = Enum.TextXAlignment.Center
badge.AnchorPoint = Vector2.new(0.5, 0.5)
badge.Position = UDim2.fromScale(0.675, 0.1)
badge.Size = UDim2.fromScale(0.3, 0.15)
corner(badge, PILL)
pad(badge, 0.06, 0.06, 0, 0)
textLimit(badge, 26)
sizeLimit(badge, Vector2.new(90, 40), Vector2.new(320, 64))

-- column headers (same side padding as the list, so the columns line up)
local headers = find(panel, "Headers")
headers.Position = UDim2.fromScale(0, 0.185)
headers.Size = UDim2.fromScale(1, 0.12)
padPx(headers, 6, 6, 0, 0)
local headerTemplate = find(headers, "RowTemplate")
headerTemplate.Font = BOLD
headerTemplate.TextColor3 = hex(C.text)
headerTemplate.BackgroundTransparency = 1
headerTemplate.TextXAlignment = Enum.TextXAlignment.Center
textLimit(headerTemplate, 18)

-- the scrolling grid
local list = find(panel, "List")
list.Position = UDim2.fromScale(0, 0.31)
list.Size = UDim2.fromScale(1, 0.67)
list.ScrollBarThickness = 8
list.ScrollBarImageColor3 = hex(C.wood)
list.BorderSizePixel = 0
padPx(list, 6, 6, 4, 4)

-- the cell prototype
local cell = find(list, "Grid.RowTemplate")
cell.BackgroundColor3 = hex(C.card)
cell.BackgroundTransparency = 0
cell.BorderSizePixel = 0
corner(cell, UDim.new(0, 10))
stroke(cell, C.cardStroke, 2)
local view = find(cell, "Viewport")
view.BackgroundColor3 = hex(C.display)
view.BackgroundTransparency = 0
view.BorderSizePixel = 0
view.AnchorPoint = Vector2.new(0.5, 0)
view.Position = UDim2.fromScale(0.5, 0.04)
view.Size = UDim2.fromScale(0.9, 0.46)
corner(view, UDim.new(0, 8))
cellLabel(find(cell, "NameLabel"), MEDIUM, C.text, 18, 0.5, 0.25)
cellLabel(find(cell, "LbsLabel"), BOLD, C.text, 18, 0.76, 0.21)

return "IndexPanel polished"
