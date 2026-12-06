-- 10-polish-overlays.luau: ui-designer, cycle 1, step 4b. Visual polish of the four overlays
-- GardenController shows on demand: HarvestCard (weight / mutation / coins), ToastStack and its
-- RowTemplate toast, ShoutBanner, WaitingFrame. The three top-centre overlays used to overlap each
-- other (card 0.12-0.32, toasts 0.02-0.20, shout 0.22-0.29): they now stack shout (0.02), card (0.14),
-- toasts (0.44, under the card). The toast template keeps Size.Y.Scale 0.3 (GardenController derives
-- how many toasts fit from it); its height is bounded by a UISizeConstraint instead.
-- Visible, Text, ZIndex, names, parents, scripts untouched; no animation; positive copy untouched.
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
	text = "#6e4527",
	wood = "#8a5a35",
	woodDark = "#6e4527",
	red = "#c8473a",
	redText = "#a8372c",
	green = "#44702a",
	hay = "#e2c25a",
	toast = "#6e4527",
	toastStroke = "#c9a46a",
}
local BOLD = Enum.Font.GothamBold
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
local function gradient(o: Instance, bottom: Color3)
	local g = mod(o, "UIGradient", "Gradient")
	g.Rotation = 90
	g.Color = ColorSequence.new(Color3.new(1, 1, 1), bottom)
end
local function label(o: any, font: Enum.Font, colorHex: string, maxText: number, x: number, y: number, w: number, h: number)
	o.Font = font
	o.TextColor3 = hex(colorHex)
	o.BackgroundTransparency = 1
	o.TextXAlignment = Enum.TextXAlignment.Center
	o.Position = UDim2.fromScale(x, y)
	o.Size = UDim2.fromScale(w, h)
	textLimit(o, maxText)
end

-- Harvest card: the weigh-in result, shown at once (weight, mutation, coins)
local card = find(gui, "HarvestCard")
card.BackgroundColor3 = hex(C.cream)
card.BorderSizePixel = 0
card.Position = UDim2.fromScale(0.5, 0.14)
card.Size = UDim2.fromScale(0.46, 0.26)
corner(card, UDim.new(0, 20))
stroke(card, C.wood, 5)
gradient(card, Color3.fromRGB(238, 226, 205))
sizeLimit(card, Vector2.new(260, 96), Vector2.new(640, 280))
label(find(card, "WeightLabel"), BOLD, C.text, 64, 0.05, 0.04, 0.9, 0.44)
label(find(card, "MutationLabel"), BOLD, C.redText, 30, 0.05, 0.49, 0.9, 0.2)
label(find(card, "CoinsLabel"), BOLD, C.green, 40, 0.05, 0.7, 0.9, 0.26)

-- Toasts: dark-wood pills under the card; the template keeps its 0.3 height share
local stack = find(gui, "ToastStack")
stack.Position = UDim2.fromScale(0.5, 0.44)
stack.Size = UDim2.fromScale(0.54, 0.2)
local toast = find(stack, "RowTemplate")
toast.Font = BOLD
toast.TextColor3 = hex(C.creamLight)
toast.BackgroundColor3 = hex(C.toast)
toast.BackgroundTransparency = 0.05
toast.BorderSizePixel = 0
corner(toast, PILL)
stroke(toast, C.toastStroke, 2)
pad(toast, 0.04, 0.04, 0.06, 0.06)
textLimit(toast, 22)
sizeLimit(toast, Vector2.new(0, 28), Vector2.new(math.huge, 46))

-- Fair shout: red banner with a hay rim, at the very top
local banner = find(gui, "ShoutBanner")
banner.BackgroundColor3 = hex(C.red)
banner.BorderSizePixel = 0
banner.Position = UDim2.fromScale(0.5, 0.02)
banner.Size = UDim2.fromScale(0.7, 0.085)
corner(banner, UDim.new(0, 14))
stroke(banner, C.hay, 3)
gradient(banner, Color3.fromRGB(236, 214, 208))
sizeLimit(banner, Vector2.new(0, 34), Vector2.new(900, 64))
local shout = find(banner, "ShoutLabel")
label(shout, BOLD, C.creamLight, 26, 0.02, 0.05, 0.96, 0.9)
shout.TextStrokeColor3 = hex("#5a1d15")
shout.TextStrokeTransparency = 0.5

-- Waiting frame (no patch yet)
local waiting = find(gui, "WaitingFrame")
waiting.BackgroundColor3 = hex(C.cream)
waiting.BorderSizePixel = 0
waiting.Size = UDim2.fromScale(0.56, 0.2)
corner(waiting, UDim.new(0, 18))
stroke(waiting, C.wood, 5)
gradient(waiting, Color3.fromRGB(238, 226, 205))
sizeLimit(waiting, Vector2.new(260, 70), Vector2.new(640, 200))
label(find(waiting, "WaitingLabel"), BOLD, C.text, 26, 0.04, 0.08, 0.92, 0.84)

return "overlays polished"
