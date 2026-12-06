-- 07-polish-gift.luau: ui-designer, cycle 1, step 4b. Visual polish of StarterGui.GardenGui.GiftPanel:
-- the panel frame, the seven day tiles (Tile1..Tile7, each with its TodayStroke, which GardenController
-- toggles) and the Collect button (dimmed by GardenController when no gift waits). The tile keeps its
-- three labels but the check moves to the top-right corner so the reward text gets the whole lower
-- part of the tile ("2 Jarrahdale seeds" needs three lines on a phone). Day 7, the Atlantic seed, gets
-- a warm tint. Visible, Interactable, Text, ZIndex, names, parents, scripts untouched. Idempotent.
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
	today = "#e07b1a",
	tileSpecial = "#f6e6b4",
}
local BOLD, MEDIUM = Enum.Font.GothamBold, Enum.Font.GothamMedium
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

local function stylePanel(panel: Frame, size: UDim2, maxSize: Vector2, titleWidth: number)
	panel.BackgroundColor3 = hex(C.cream)
	panel.BorderSizePixel = 0
	panel.AnchorPoint = Vector2.new(0.5, 0)
	panel.Position = UDim2.fromScale(0.5, 0.16)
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
local function tileLabel(o: any, font: Enum.Font, colorHex: string, maxText: number, xAlign: Enum.TextXAlignment, ax: number, x: number, y: number, w: number, h: number)
	o.Font = font
	o.TextColor3 = hex(colorHex)
	o.BackgroundTransparency = 1
	o.TextXAlignment = xAlign
	o.AnchorPoint = Vector2.new(ax, 0)
	o.Position = UDim2.fromScale(x, y)
	o.Size = UDim2.fromScale(w, h)
	textLimit(o, maxText)
end

local panel = find(gui, "GiftPanel")
stylePanel(panel, UDim2.fromScale(0.72, 0.82), Vector2.new(880, 640), 0.76)
local tiles = find(panel, "Tiles")
tiles.Position = UDim2.fromScale(0.03, 0.19)
tiles.Size = UDim2.fromScale(0.94, 0.6)
for number = 1, 7 do
	local tile = find(tiles, "Tile" .. number)
	tile.BackgroundColor3 = hex(if number == 7 then C.tileSpecial else C.card)
	tile.BackgroundTransparency = 0
	tile.BorderSizePixel = 0
	corner(tile, UDim.new(0, 12))
	local today = find(tile, "TodayStroke")
	today.Color = hex(C.today)
	today.Thickness = 5
	tileLabel(find(tile, "DayLabel"), BOLD, C.muted, 20, Enum.TextXAlignment.Left, 0, 0.07, 0.04, 0.6, 0.24)
	tileLabel(find(tile, "CheckLabel"), BOLD, C.text, 22, Enum.TextXAlignment.Center, 1, 0.95, 0.04, 0.26, 0.24)
	tileLabel(find(tile, "GiftLabel"), BOLD, C.text, 24, Enum.TextXAlignment.Center, 0, 0.05, 0.3, 0.9, 0.66)
end
local claim = find(panel, "ClaimButton")
look(claim, C.green, 0, C.creamLight, BOLD)
claim.AnchorPoint = Vector2.new(0.5, 0.5)
claim.Position = UDim2.fromScale(0.5, 0.885)
claim.Size = UDim2.fromScale(0.5, 0.14)
corner(claim, UDim.new(0, 12))
stroke(claim, C.greenDark, 2)
pad(claim, 0.06, 0.06, 0.1, 0.1)
textLimit(claim, 26)
local touch = claim:FindFirstChildOfClass("UISizeConstraint")
assert(touch, "ClaimButton lost its TouchMinSize")
touch.MaxSize = Vector2.new(360, 64)

return "GiftPanel polished"
