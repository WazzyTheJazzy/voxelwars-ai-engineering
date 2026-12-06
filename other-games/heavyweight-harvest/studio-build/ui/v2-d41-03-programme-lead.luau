assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- Giant Pumpkin v2 Drop 4.1 "The fair comes alive", experience-designer build (2026-10-16), write chunk 03:
-- LoadingGui.Programme (hidden until config) and Programme.Lead (architecture A1, A5; UI Brief "Programme").
-- - Programme: the safe area less 16 px each side and 6 px top and bottom, capped by its UISizeConstraint "Bounds"
--   (1300 x 460 wide, so a desktop gets a centred programme, not a stretched one). Its attributes carry the two
--   arrangements: Arrangement (hook, "Wide" as authored), TallBelowAspect (1.25: a screen narrower than that uses Tall),
--   WideMaxSize and TallMaxSize; Lead, List and Footer carry WidePosition/WideSize and TallPosition/TallSize.
-- - Lead: the picture fills its column (ScaleType Crop, so every screen fills it with no letterbox), with a cross-fade
--   layer (PictureNext), the row's icon while its picture loads (Glyph), a scrim, the when chip (Chip), the position
--   dots (Dots.Dot1..Dot5, filled = shown, ring = the others: shape, not colour alone), the Headline and the Line.
-- Every label ships empty and every runtime-shown piece ships hidden; pictures ship Image "" with a PortraitKey.
-- Refuses to run twice.
local RF = game:GetService("ReplicatedFirst")
local gui = RF:FindFirstChild("LoadingGui")
if gui == nil then
	return "MISSING: ReplicatedFirst.LoadingGui (run chunk 02 first)"
end
if gui:FindFirstChild("Programme") then
	return "LoadingGui.Programme exists: skipped"
end
local NUNITO = "rbxasset://fonts/families/Nunito.json"
local LUCKIEST = Font.fromEnum(Enum.Font.LuckiestGuy)
local HEAVY = Font.new(NUNITO, Enum.FontWeight.Heavy)
local function hex(h: string): Color3
	return Color3.fromHex(h)
end
local function make(class: string, props: { [string]: any }, parent: Instance?): any
	local inst = Instance.new(class)
	for key, value in props do
		(inst :: any)[key] = value
	end
	if parent then
		inst.Parent = parent
	end
	return inst
end
local function corner(parent: Instance, radius: UDim)
	make("UICorner", { CornerRadius = radius }, parent)
end
local function stroke(parent: Instance, colour: string, thickness: number, mode: Enum.ApplyStrokeMode?): UIStroke
	return make("UIStroke", {
		Color = hex(colour),
		Thickness = thickness,
		ApplyStrokeMode = mode or Enum.ApplyStrokeMode.Border,
		LineJoinMode = Enum.LineJoinMode.Round,
	}, parent)
end
local function arrangement(inst: Instance, wideP: UDim2, wideS: UDim2, tallP: UDim2, tallS: UDim2)
	inst:SetAttribute("WidePosition", wideP)
	inst:SetAttribute("WideSize", wideS)
	inst:SetAttribute("TallPosition", tallP)
	inst:SetAttribute("TallSize", tallS)
end

local programme = make("Frame", {
	Name = "Programme",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.new(1, -32, 1, -12),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Visible = false,
	ZIndex = 1,
})
make("UISizeConstraint", { Name = "Bounds", MinSize = Vector2.new(0, 0), MaxSize = Vector2.new(1300, 460) }, programme)
programme:SetAttribute("Arrangement", "Wide")
programme:SetAttribute("TallBelowAspect", 1.25)
programme:SetAttribute("WideMaxSize", Vector2.new(1300, 460))
programme:SetAttribute("TallMaxSize", Vector2.new(900, 1400))

local lead = make("Frame", {
	Name = "Lead",
	Position = UDim2.fromScale(0, 0),
	Size = UDim2.new(0.53, 0, 1, -50),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ZIndex = 1,
}, programme)
arrangement(lead, UDim2.fromScale(0, 0), UDim2.new(0.53, 0, 1, -50), UDim2.fromScale(0, 0), UDim2.fromScale(1, 0.38))
local shadow = make("Frame", {
	Name = "Shadow",
	Position = UDim2.fromOffset(0, 4),
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = hex("#4a2e1a"),
	BorderSizePixel = 0,
	ZIndex = 1,
}, lead)
corner(shadow, UDim.new(0, 12))
local picture = make("ImageLabel", {
	Name = "Picture",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = hex("#6e4527"),
	BackgroundTransparency = 0,
	BorderSizePixel = 0,
	Image = "",
	ScaleType = Enum.ScaleType.Crop,
	ZIndex = 2,
}, lead)
picture:SetAttribute("PortraitKey", "Loading.Opening")
corner(picture, UDim.new(0, 12))
stroke(picture, "#4a2e1a", 3).Name = "Stroke"
local pictureNext = make("ImageLabel", {
	Name = "PictureNext",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Image = "",
	ImageTransparency = 1,
	ScaleType = Enum.ScaleType.Crop,
	ZIndex = 3,
}, lead)
pictureNext:SetAttribute("PortraitKey", "Loading.Opening")
corner(pictureNext, UDim.new(0, 12))
local glyph = make("ImageLabel", {
	Name = "Glyph",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.4),
	Size = UDim2.fromScale(0, 0.4),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Image = "",
	ScaleType = Enum.ScaleType.Fit,
	Visible = false,
	ZIndex = 4,
}, lead)
glyph:SetAttribute("PortraitKey", "Items.Prize")
make("UIAspectRatioConstraint", {
	AspectRatio = 1,
	AspectType = Enum.AspectType.ScaleWithParentSize,
	DominantAxis = Enum.DominantAxis.Height,
}, glyph)
local scrim = make("Frame", {
	Name = "Scrim",
	Position = UDim2.fromScale(0, 0.36),
	Size = UDim2.fromScale(1, 0.64),
	BackgroundColor3 = hex("#1f130a"),
	BackgroundTransparency = 0,
	BorderSizePixel = 0,
	ZIndex = 5,
}, lead)
make("UIGradient", {
	Name = "Fade",
	Rotation = 90,
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.4, 0.6),
		NumberSequenceKeypoint.new(1, 0.12),
	}),
}, scrim)
corner(scrim, UDim.new(0, 12))
local chip = make("TextLabel", {
	Name = "Chip",
	Position = UDim2.fromOffset(12, 12),
	Size = UDim2.fromOffset(0, 0),
	AutomaticSize = Enum.AutomaticSize.XY,
	BackgroundColor3 = hex("#fbf3df"),
	BackgroundTransparency = 0,
	BorderSizePixel = 0,
	FontFace = HEAVY,
	TextSize = 15,
	TextColor3 = hex("#4a2e1a"),
	TextWrapped = true,
	TextScaled = false,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Center,
	Text = "",
	ZIndex = 6,
}, lead)
make("UIPadding", {
	PaddingLeft = UDim.new(0, 10),
	PaddingRight = UDim.new(0, 10),
	PaddingTop = UDim.new(0, 4),
	PaddingBottom = UDim.new(0, 4),
}, chip)
make("UISizeConstraint", { MinSize = Vector2.new(0, 0), MaxSize = Vector2.new(260, 60) }, chip)
corner(chip, UDim.new(0, 12))
stroke(chip, "#6e4527", 2)
local dots = make("Frame", {
	Name = "Dots",
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -12, 0, 14),
	Size = UDim2.fromOffset(0, 18),
	AutomaticSize = Enum.AutomaticSize.X,
	BackgroundColor3 = hex("#1f130a"),
	BackgroundTransparency = 0.45,
	BorderSizePixel = 0,
	Visible = false,
	ZIndex = 6,
}, lead)
make("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	HorizontalAlignment = Enum.HorizontalAlignment.Right,
	VerticalAlignment = Enum.VerticalAlignment.Center,
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, 5),
}, dots)
make("UIPadding", { PaddingLeft = UDim.new(0, 7), PaddingRight = UDim.new(0, 7) }, dots)
corner(dots, UDim.new(0.5, 0))
for k = 1, 5 do
	local dot = make("Frame", {
		Name = "Dot" .. k,
		LayoutOrder = k,
		Size = UDim2.fromOffset(9, 9),
		BackgroundColor3 = hex("#fff3dc"),
		BackgroundTransparency = if k == 1 then 0 else 1,
		BorderSizePixel = 0,
		ZIndex = 7,
	}, dots)
	corner(dot, UDim.new(0.5, 0))
	stroke(dot, "#fff3dc", 1.5)
end
local headline = make("TextLabel", {
	Name = "Headline",
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.new(0, 14, 1, -48),
	Size = UDim2.new(1, -28, 0, 26),
	BackgroundTransparency = 1,
	FontFace = LUCKIEST,
	TextSize = 24,
	TextColor3 = hex("#fff3dc"),
	TextWrapped = true,
	TextScaled = false,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Bottom,
	Text = "",
	ZIndex = 6,
}, lead)
stroke(headline, "#4a2e1a", 2, Enum.ApplyStrokeMode.Contextual).Name = "Outline"
make("TextLabel", {
	Name = "Line",
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.new(0, 14, 1, -12),
	Size = UDim2.new(1, -28, 0, 34),
	AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundTransparency = 1,
	FontFace = HEAVY,
	TextSize = 16,
	TextColor3 = hex("#fff3dc"),
	TextWrapped = true,
	TextScaled = false,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	Text = "",
	ZIndex = 6,
}, lead)

-- Programme goes in before Plain and SkipButton, so the tree reads in order.
programme.Parent = gui
return string.format("built %s: %d descendants (Lead %d)", programme:GetFullName(), #programme:GetDescendants(), #lead:GetDescendants())
