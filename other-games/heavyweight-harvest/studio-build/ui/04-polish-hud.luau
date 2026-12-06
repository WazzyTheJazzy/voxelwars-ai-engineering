-- 04-polish-hud.luau: ui-designer, cycle 1, step 4b. Visual polish of StarterGui.GardenGui.Hud (coin
-- pill, seed bag button, tokens pill, the four-button bar, the guide cue label). Colours, fonts,
-- UICorner / UIStroke / UIPadding / UITextSizeConstraint / UISizeConstraint, Scale sizing and Scale
-- positions only: no name, parent, Visible, Interactable, Text, ZIndex or script is touched.
-- The HUD becomes one top-left row (coins, bag, tokens) because the old vertical stack overlapped
-- on phones (a 44 px bag button grew over the tokens pill). Idempotent: a modifier that exists is
-- adjusted, never doubled (the four bar buttons keep their Pulse stroke untouched but for its width).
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
	text = "#6e4527",
	wood = "#8a5a35",
	woodDark = "#6e4527",
	woodDeep = "#4a2f19",
	red = "#c8473a",
	hay = "#e2c25a",
	brass = "#c9a13b",
}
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
local PILL = UDim.new(0.5, 0)
local BOLD = Enum.Font.GothamBold

-- Coins pill (informational)
local coins = find(gui, "Hud.CoinsLabel")
look(coins, C.card, 0.04, C.text, BOLD)
coins.Position = UDim2.fromScale(0.02, 0.02)
coins.Size = UDim2.fromScale(0.17, 0.085)
corner(coins, PILL)
stroke(coins, C.wood, 3)
pad(coins, 0.08, 0.08, 0.05, 0.05)
textLimit(coins, 30)
sizeLimit(coins, Vector2.new(110, 44), Vector2.new(260, 60))

-- Seed bag button (wood, a control)
local bag = find(gui, "Hud.BagButton")
look(bag, C.wood, 0, C.creamLight, BOLD)
bag.Position = UDim2.fromScale(0.2, 0.02)
bag.Size = UDim2.fromScale(0.11, 0.085)
corner(bag, PILL)
stroke(bag, C.woodDeep, 3)
pad(bag, 0.1, 0.1, 0.05, 0.05)
textLimit(bag, 28)
sizeLimit(bag, nil, Vector2.new(150, 60)) -- keeps the existing TouchMinSize 44x44 MinSize

-- Tokens pill (hidden at 0; the controller shows it)
local tokens = find(gui, "Hud.TokensLabel")
look(tokens, C.card, 0.04, C.text, BOLD)
tokens.Position = UDim2.fromScale(0.32, 0.02)
tokens.Size = UDim2.fromScale(0.09, 0.085)
corner(tokens, PILL)
stroke(tokens, C.brass, 3)
pad(tokens, 0.08, 0.08, 0.05, 0.05)
textLimit(tokens, 28)
sizeLimit(tokens, Vector2.new(70, 44), Vector2.new(130, 60))

-- Button bar: wood signboard buttons, hugging the right edge, clear of the phone jump button
local bar = find(gui, "Hud.ButtonBar")
bar.Position = UDim2.fromScale(0.92, 0.3)
bar.Size = UDim2.fromScale(0.075, 0.44)
for _, name in ipairs({ "ShopButton", "IndexButton", "GiftButton", "StoreButton" }) do
	local b = find(bar, name)
	look(b, C.wood, 0, C.creamLight, BOLD)
	corner(b, UDim.new(0, 14))
	pad(b, 0.05, 0.05, 0.08, 0.08)
	textLimit(b, 22)
	sizeLimit(b, nil, Vector2.new(88, 88))
	local pulse = find(b, "Pulse")
	pulse.Thickness = 4 -- colour (hay) and Enabled stay as built; the controller drives Enabled/Transparency
end

-- Guide cue (one at a time: hay pill, dark text)
local cue = find(gui, "Hud.CueLabel")
look(cue, C.hay, 0.02, C.text, BOLD)
cue.Size = UDim2.fromScale(0.5, 0.075)
corner(cue, PILL)
stroke(cue, C.woodDark, 3)
pad(cue, 0.05, 0.05, 0.08, 0.08)
textLimit(cue, 28)
sizeLimit(cue, Vector2.new(180, 36), Vector2.new(560, 60))

return "Hud polished"
