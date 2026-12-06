assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- Giant Pumpkin v2 Drop 4, experience-designer build (2026-10-15), replay file 6 of the Season page: SatchelGui.Satchel.Pages.SeasonPage
-- (architecture-v2-drop4 UI Brief, A4, A6, Copy keys) as a vertical ScrollingFrame (AutomaticCanvasSize None, like the Index
-- Rows: SeasonPage sets CanvasSize from the UIListLayout; VerticalScrollBarInset ScrollBar so the 6 px bar never covers text),
-- then its first four sections, each Size {1, 0, 0, 0} held by a width-dominant UIAspectRatioConstraint (the Index rows'
-- recipe), so the page reads the same at 460 px (844x390) and 437.7 px (667x375) of content width:
--   1 Header (8.0): TitleLabel, FinaleLabel, DaysLeftLabel (a red pill; hidden until written)
--   2 ResultCard (6.2, hidden until the Grand Weigh-Off result): Picture, ResultLabel
--   3 PrizeCard (4.3): Portrait (Items.Prize), WeightLabel, DaysLabel, NextMedalLabel (added), StatusLabel, ShowMeButton
--     (hidden; its Label holds the static Copy.PrizeShowMe word)
--   4 Medals (5.8): Bronze, Silver, Gold, Champion, each Picture (Items.Medal_<tier>), LbsLabel, Check (drawn tick, hidden),
--     NextOutline (hidden)
-- Every runtime text ships empty; dynamic pictures ship with no image and a default PortraitKey. Built unparented, parented once.
-- One execute_luau call, Edit. Refuses to run twice.
local pages = game:GetService("StarterGui").SatchelGui.Satchel.Pages
assert(pages:FindFirstChild("SeasonPage") == nil, "SeasonPage already built")

local LG = Font.new("rbxasset://fonts/families/LuckiestGuy.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
local NH = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Heavy, Enum.FontStyle.Normal)
local NXB = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.ExtraBold, Enum.FontStyle.Normal)
local INK, MUTED, PAPER, EDGE, RED, CREAM = "#4a2e1a", "#6b5240", "#fbf3df", "#6e4527", "#c8473a", "#fff3dc"
local function hex(h: string): Color3 return Color3.fromHex(h) end
local function make(class: string, props: { [string]: any }, parent: Instance?): any
	local i = Instance.new(class)
	for k, v in props do (i :: any)[k] = v end
	if parent then i.Parent = parent end
	return i
end
local portraitsSource = game:GetService("ReplicatedStorage").Shared.Config.Portraits.Source
local function itemImage(key: string): string
	local id = string.match(portraitsSource, "\n%s*" .. key .. " = (%d+)")
	assert(id, "Portraits.Items." .. key .. " not found")
	return "rbxassetid://" .. id
end
local function corner(parent: Instance, scale: number, offset: number)
	make("UICorner", { CornerRadius = UDim.new(scale, offset) }, parent)
end
local function stroke(parent: Instance, color: string, thickness: number)
	make("UIStroke", { Name = "Stroke", Color = hex(color), Thickness = thickness, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, parent)
end
local function square(parent: Instance)
	make("UIAspectRatioConstraint", { AspectRatio = 1, AspectType = Enum.AspectType.ScaleWithParentSize, DominantAxis = Enum.DominantAxis.Height }, parent)
end
local function label(parent: Instance, name: string, font: Font, color: string, position: UDim2, size: UDim2, minSize: number, maxSize: number,
	align: Enum.TextXAlignment?, anchor: Vector2?): TextLabel
	local t = make("TextLabel", {
		Name = name, Text = "", FontFace = font, TextScaled = true, TextWrapped = true, TextColor3 = hex(color),
		TextXAlignment = align or Enum.TextXAlignment.Left, BackgroundTransparency = 1, BorderSizePixel = 0,
		AnchorPoint = anchor or Vector2.zero, Position = position, Size = size, ZIndex = 6,
	}, parent)
	make("UITextSizeConstraint", { MinTextSize = minSize, MaxTextSize = maxSize }, t)
	return t
end
local function section(page: Instance, name: string, order: number, aspect: number, card: boolean): Frame
	local f = make("Frame", {
		Name = name, LayoutOrder = order, BackgroundColor3 = hex(PAPER), BackgroundTransparency = if card then 0 else 1,
		BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 0), ZIndex = 5,
	}, page)
	make("UIAspectRatioConstraint", { AspectRatio = aspect, AspectType = Enum.AspectType.ScaleWithParentSize, DominantAxis = Enum.DominantAxis.Width }, f)
	if card then
		corner(f, 0, 10)
		stroke(f, EDGE, 2)
	end
	return f
end

local page = make("ScrollingFrame", {
	Name = "SeasonPage", Visible = false, BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 4,
	ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 6, ScrollBarImageColor3 = hex("#8a5a35"),
	AutomaticCanvasSize = Enum.AutomaticSize.None, CanvasSize = UDim2.new(0, 0, 0, 0),
	VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar, ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
}, nil)
make("UIListLayout", {
	FillDirection = Enum.FillDirection.Vertical, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6),
	HorizontalAlignment = Enum.HorizontalAlignment.Center,
}, page)
make("UIPadding", { PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4), PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 6) }, page)

-- 1 Header -----------------------------------------------------------------------------------------------------------
local header = section(page, "Header", 1, 8.0, false)
label(header, "TitleLabel", LG, RED, UDim2.new(0.01, 0, 0.04, 0), UDim2.new(0.62, 0, 0.52, 0), 14, 24)
label(header, "FinaleLabel", NH, INK, UDim2.new(0.01, 0, 0.58, 0), UDim2.new(0.62, 0, 0.38, 0), 14, 16)
local days = label(header, "DaysLeftLabel", LG, CREAM, UDim2.new(0.99, 0, 0.5, 0), UDim2.new(0.33, 0, 0.62, 0), 14, 18,
	Enum.TextXAlignment.Center, Vector2.new(1, 0.5))
days.BackgroundColor3 = hex(RED)
days.BackgroundTransparency = 0
days.Visible = false
corner(days, 0.5, 0)
stroke(days, INK, 2)
make("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 2) }, days)

-- 2 ResultCard -------------------------------------------------------------------------------------------------------
local result = section(page, "ResultCard", 2, 6.2, true)
result.Visible = false
local picture = make("ImageLabel", {
	Name = "Picture", BackgroundTransparency = 1, BorderSizePixel = 0, Image = "", ScaleType = Enum.ScaleType.Fit,
	AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0.015, 0, 0.5, 0), Size = UDim2.new(0, 0, 0.88, 0), ZIndex = 6,
}, result)
picture:SetAttribute("PortraitKey", "Items.Medal_Entry") -- default; the result's medal (or Medal_Entry below Bronze)
square(picture)
label(result, "ResultLabel", NH, INK, UDim2.new(0.18, 0, 0.5, 0), UDim2.new(0.8, 0, 0.8, 0), 14, 18, nil, Vector2.new(0, 0.5))

-- 3 PrizeCard --------------------------------------------------------------------------------------------------------
local prize = section(page, "PrizeCard", 3, 4.3, true)
local portrait = make("ImageLabel", {
	Name = "Portrait", BackgroundTransparency = 1, BorderSizePixel = 0, Image = itemImage("Prize"), ScaleType = Enum.ScaleType.Fit,
	AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0.015, 0, 0.5, 0), Size = UDim2.new(0, 0, 0.9, 0), ZIndex = 6,
}, prize)
portrait:SetAttribute("PortraitKey", "Items.Prize")
square(portrait)
label(prize, "WeightLabel", LG, INK, UDim2.new(0.245, 0, 0.07, 0), UDim2.new(0.44, 0, 0.36, 0), 14, 32)
label(prize, "DaysLabel", NH, INK, UDim2.new(0.245, 0, 0.47, 0), UDim2.new(0.44, 0, 0.2, 0), 14, 16)
label(prize, "NextMedalLabel", NH, MUTED, UDim2.new(0.245, 0, 0.71, 0), UDim2.new(0.44, 0, 0.2, 0), 14, 15)
label(prize, "StatusLabel", NH, INK, UDim2.new(0.7, 0, 0.06, 0), UDim2.new(0.285, 0, 0.44, 0), 14, 16, Enum.TextXAlignment.Center)
local showMe = make("ImageButton", {
	Name = "ShowMeButton", BackgroundTransparency = 1, BorderSizePixel = 0, Image = "", AutoButtonColor = false, Visible = false,
	AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0.7, 0, 0.94, 0), Size = UDim2.new(0.285, 0, 0.4, 0), ZIndex = 6,
}, prize)
make("UISizeConstraint", { MinSize = Vector2.new(44, 44), MaxSize = Vector2.new(math.huge, math.huge) }, showMe)
make("UIScale", { Name = "PressScale", Scale = 1 }, showMe)
local showShadow = make("Frame", { Name = "Shadow", BackgroundColor3 = hex(INK), BorderSizePixel = 0, Position = UDim2.new(0, 0, 0, 3), Size = UDim2.fromScale(1, 1), ZIndex = 6 }, showMe)
corner(showShadow, 0, 10)
stroke(showShadow, INK, 2.5)
local showFace = make("Frame", { Name = "Face", BackgroundColor3 = hex("#ffffff"), BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 7 }, showMe)
corner(showFace, 0, 10)
stroke(showFace, INK, 2.5)
make("UIGradient", { Rotation = 90, Color = ColorSequence.new(hex("#74b24f"), hex("#5c9a3c")) }, showFace)
local showLabel = make("TextLabel", {
	Name = "Label", Text = "Show me", FontFace = LG, TextScaled = true, TextWrapped = true, TextColor3 = hex(CREAM),
	BackgroundTransparency = 1, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 1),
	Size = UDim2.new(0.86, 0, 0.62, 0), ZIndex = 8,
}, showMe)
make("UIStroke", { Name = "Outline", Color = hex(INK), Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual }, showLabel)
make("UITextSizeConstraint", { MinTextSize = 14, MaxTextSize = 18 }, showLabel)

-- 4 Medals -----------------------------------------------------------------------------------------------------------
local medals = section(page, "Medals", 4, 5.8, false)
make("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0.012, 0),
	HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center,
}, medals)
for order, tier in { "Bronze", "Silver", "Gold", "Champion" } do
	local cell = make("Frame", {
		Name = tier, LayoutOrder = order, BackgroundColor3 = hex(PAPER), BorderSizePixel = 0, Size = UDim2.new(0.241, 0, 1, 0), ZIndex = 5,
	}, medals)
	corner(cell, 0, 8)
	stroke(cell, EDGE, 2)
	local pic = make("ImageLabel", {
		Name = "Picture", BackgroundTransparency = 1, BorderSizePixel = 0, Image = itemImage("Medal_" .. tier), ScaleType = Enum.ScaleType.Fit,
		AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.06, 0), Size = UDim2.new(0, 0, 0.6, 0), ZIndex = 6,
	}, cell)
	pic:SetAttribute("PortraitKey", "Items.Medal_" .. tier)
	square(pic)
	label(cell, "LbsLabel", NXB, INK, UDim2.new(0.5, 0, 0.69, 0), UDim2.new(0.94, 0, 0.26, 0), 14, 15, Enum.TextXAlignment.Center, Vector2.new(0.5, 0))
	local check = make("Frame", {
		Name = "Check", BackgroundColor3 = hex("#5c9a3c"), BorderSizePixel = 0, Visible = false, ZIndex = 8,
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.86, 0, 0.16, 0), Size = UDim2.new(0, 0, 0.3, 0),
	}, cell)
	square(check)
	corner(check, 0.5, 0)
	stroke(check, INK, 2)
	make("Frame", { Name = "TickShort", BackgroundColor3 = hex(CREAM), BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.37, 0, 0.58, 0), Size = UDim2.new(0.32, 0, 0.14, 0), Rotation = 45, ZIndex = 9 }, check)
	make("Frame", { Name = "TickLong", BackgroundColor3 = hex(CREAM), BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.6, 0, 0.47, 0), Size = UDim2.new(0.54, 0, 0.14, 0), Rotation = -50, ZIndex = 9 }, check)
	local outline = make("Frame", {
		Name = "NextOutline", BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false, Size = UDim2.fromScale(1, 1), ZIndex = 8,
	}, cell)
	corner(outline, 0, 8)
	stroke(outline, RED, 2.5)
end

page.Parent = pages
return string.format("built %s (%d descendants so far)", page:GetFullName(), #page:GetDescendants())
