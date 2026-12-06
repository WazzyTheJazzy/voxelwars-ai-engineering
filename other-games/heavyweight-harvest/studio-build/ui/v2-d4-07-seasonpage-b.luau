assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- Giant Pumpkin v2 Drop 4, experience-designer build (2026-10-15), replay file 7: SeasonPage sections 5 and 6 (run after file 6).
--   5 Evenings (AR 3.0; the event chip's tap scrolls here): Title (added; static Copy.EveningsTitle "Fair evenings"),
--     Evening1..3, paper strips, each NowGlow (added, hidden: the evening that is on now), Icon (the evening's portrait, empty,
--     default PortraitKey), NameLabel ("Lantern Night"), LookLabel (added: Copy.EventLook "More Jack-o'-Lantern pumpkins"),
--     TimeLabel (right: a local start time "5:07 PM", or the live one's "12:34 left")
--   6 WeekCard (AR 6.4, card): Portrait (this week's variety, empty, default Crops.porcelain.plain), TitleLabel (added; static
--     Copy.WeekThis "This week"), NameLabel (the variety, or Copy.WeekEncore in the encore week), UntilLabel (Copy.StallUntil
--     with a local date and time), NextLabel (Copy.WeekNext: the next variety and its day)
-- Runtime texts ship empty. One execute_luau call, Edit. Refuses to run twice.
local page = game:GetService("StarterGui").SatchelGui.Satchel.Pages.SeasonPage
assert(page:FindFirstChild("Evenings") == nil and page:FindFirstChild("WeekCard") == nil, "sections 5-6 already built")

local LG = Font.new("rbxasset://fonts/families/LuckiestGuy.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
local NH = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Heavy, Enum.FontStyle.Normal)
local INK, MUTED, PAPER, EDGE = "#4a2e1a", "#6b5240", "#fbf3df", "#6e4527"
local function hex(h: string): Color3 return Color3.fromHex(h) end
local function make(class: string, props: { [string]: any }, parent: Instance?): any
	local i = Instance.new(class)
	for k, v in props do (i :: any)[k] = v end
	if parent then i.Parent = parent end
	return i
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
local function picture(parent: Instance, key: string, size: number): ImageLabel
	local p = make("ImageLabel", {
		Name = if parent.Name == "WeekCard" then "Portrait" else "Icon", BackgroundTransparency = 1, BorderSizePixel = 0, Image = "",
		ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0.012, 0, 0.5, 0),
		Size = UDim2.new(0, 0, size, 0), ZIndex = 6,
	}, parent)
	p:SetAttribute("PortraitKey", key) -- a default; the presenter writes the key it shows
	square(p)
	return p
end

-- 5 Evenings ---------------------------------------------------------------------------------------------------------
local evenings = make("Frame", { Name = "Evenings", LayoutOrder = 5, BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 0), ZIndex = 5 }, nil)
make("UIAspectRatioConstraint", { AspectRatio = 3.0, AspectType = Enum.AspectType.ScaleWithParentSize, DominantAxis = Enum.DominantAxis.Width }, evenings)
local title = label(evenings, "Title", NH, MUTED, UDim2.new(0.01, 0, 0, 0), UDim2.new(0.6, 0, 0.15, 0), 14, 16)
title.Text = "Fair evenings" -- Copy.EveningsTitle (SeasonPage writes it again at init)
for k, key in { "Items.Event_GoldenHour", "Items.Event_FirstFrost", "Items.Event_HarvestMoon" } do
	local row = make("Frame", {
		Name = "Evening" .. k, BackgroundColor3 = hex(PAPER), BorderSizePixel = 0, ZIndex = 5,
		Position = UDim2.new(0, 0, 0.17 + (k - 1) * 0.28, 0), Size = UDim2.new(1, 0, 0.26, 0),
	}, evenings)
	corner(row, 0, 8)
	stroke(row, "#c9b08a", 2)
	local glow = make("Frame", { Name = "NowGlow", BackgroundColor3 = hex("#ffd65a"), BackgroundTransparency = 0.82, BorderSizePixel = 0,
		Visible = false, Size = UDim2.fromScale(1, 1), ZIndex = 5 }, row)
	corner(glow, 0, 8)
	stroke(glow, "#f2c230", 3)
	picture(row, key, 0.86)
	label(row, "NameLabel", LG, INK, UDim2.new(0.095, 0, 0.04, 0), UDim2.new(0.5, 0, 0.46, 0), 14, 16)
	label(row, "LookLabel", NH, MUTED, UDim2.new(0.095, 0, 0.5, 0), UDim2.new(0.5, 0, 0.46, 0), 14, 15)
	label(row, "TimeLabel", LG, INK, UDim2.new(0.985, 0, 0.5, 0), UDim2.new(0.36, 0, 0.62, 0), 14, 16, Enum.TextXAlignment.Right, Vector2.new(1, 0.5))
end

-- 6 WeekCard ---------------------------------------------------------------------------------------------------------
local week = make("Frame", { Name = "WeekCard", LayoutOrder = 6, BackgroundColor3 = hex(PAPER), BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 0), ZIndex = 5 }, nil)
make("UIAspectRatioConstraint", { AspectRatio = 6.4, AspectType = Enum.AspectType.ScaleWithParentSize, DominantAxis = Enum.DominantAxis.Width }, week)
corner(week, 0, 10)
stroke(week, EDGE, 2)
picture(week, "Crops.porcelain.plain", 0.88)
local weekTitle = label(week, "TitleLabel", NH, MUTED, UDim2.new(0.17, 0, 0.06, 0), UDim2.new(0.5, 0, 0.27, 0), 14, 15)
weekTitle.Text = "This week" -- Copy.WeekThis (SeasonPage writes it again at init)
label(week, "NameLabel", LG, INK, UDim2.new(0.17, 0, 0.35, 0), UDim2.new(0.5, 0, 0.33, 0), 14, 20)
label(week, "UntilLabel", NH, MUTED, UDim2.new(0.17, 0, 0.7, 0), UDim2.new(0.5, 0, 0.25, 0), 14, 15)
label(week, "NextLabel", NH, MUTED, UDim2.new(0.985, 0, 0.5, 0), UDim2.new(0.3, 0, 0.8, 0), 14, 15, Enum.TextXAlignment.Right, Vector2.new(1, 0.5))

evenings.Parent = page
week.Parent = page
return string.format("built %s (%d) and %s (%d); SeasonPage now %d descendants", evenings.Name, #evenings:GetDescendants(), week.Name, #week:GetDescendants(), #page:GetDescendants())
