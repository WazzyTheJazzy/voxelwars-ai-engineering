assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 2 "Showtime", experience-designer build, chunk 4: ShowGui.Ticker (FD6, spec 4.1 and the
-- accepted 7.2 pop-out). Replaces ShowGui.Ticker by name. A glass strip at the bottom centre, clear of the
-- BoostBar (x <= 0.19) and the bottom-right 180x180 zone: [Icon or Glyph] TickerLabel. Icon (a ViewportFrame
-- for a gear piece, NightInk, corner 8) and Glyph (an emoji line mark, 20 px) share one square slot 0.87 of
-- the strip height (34 px at 844x390, 49 px in the 56 px desktop strip); only one shows. Icon is anchored at
-- its bottom-right corner, so the GearUnbox pop-out only changes its Size (to UDim2.fromOffset(P, P), P =
-- PopHeightFraction of the screen height clamped PopMinPx..PopMaxPx, then back to its built Size): it rises
-- and leans out to the left over the strip while TickerLabel stays put; its LaserCyan Stroke and one Sweep
-- pass play during the pop-out. The sample is the between-songs line. Hidden by default; Active false
-- everywhere. Run after chunk 1.
local StarterGui = game:GetService("StarterGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local function fresh(module)
	local copy = module:Clone()
	local ok, result = pcall(require, copy)
	copy:Destroy()
	assert(ok, result)
	return result
end
local Balance = fresh(ReplicatedStorage.Shared.Config.Balance)
local Content = fresh(ReplicatedStorage.Shared.Config.Content)
local Ui = Balance.Ui
local Boss = Balance.Boss
local Palette = Content.Palette

local function hex(name)
	local value = Palette[name]
	assert(type(value) == "string", "Content.Palette." .. name .. " is missing")
	return Color3.fromHex(value)
end
local function new(className, props, parent)
	local instance = Instance.new(className)
	for key, value in props do
		instance[key] = value
	end
	if parent then
		instance.Parent = parent
	end
	return instance
end

local LABELS = Font.new(Ui.FontLabels, Enum.FontWeight.Bold)
local STRIP_MAX = Vector2.new(560, 56) -- FD6
local SLOT = 0.87 -- the slot's side as a share of the strip height (spec 4.1: 34 pt at 844x390)
local SLOT_RIGHT = 0.096 -- the slot's right edge, where Icon and Glyph are anchored (share of the width)
local SLOT_BOTTOM = 1 - (1 - SLOT) / 2 -- Icon's bottom edge: the slot centred vertically
local LABEL_LEFT = 0.114 -- TickerLabel's left edge, 8 px right of the slot at 844x390 and on desktop
local LABEL_RIGHT = 0.03
local TEXT_SIZE = 16 -- Sarpanch Bold 16
local GLYPH_SIZE = 20
assert(TEXT_SIZE >= Ui.MinTextPx and GLYPH_SIZE >= Ui.MinTextPx, "ticker text below Ui.MinTextPx")
local direction = Boss.ViewLightDirection -- the view lighting VOLT's RivalView uses (D5)

local showGui = StarterGui:FindFirstChild("ShowGui")
assert(showGui and showGui:IsA("ScreenGui"), "StarterGui.ShowGui is missing: run chunk 1 first")
local old = showGui:FindFirstChild("Ticker")
if old then
	old:Destroy()
end

local strip = new("Frame", {
	Name = "Ticker",
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.fromScale(0.5, 0.96),
	Size = UDim2.fromScale(0.5, 0.1),
	BackgroundColor3 = Color3.fromHex(Ui.GlassColor),
	BackgroundTransparency = Ui.GlassTransparency,
	BorderSizePixel = 0,
	Active = false,
	Visible = false,
	ZIndex = 5,
})
strip:SetAttribute("SlideFromY", 0.06) -- slides up from this far below its spot (Motion.Settle)
-- While ShowGui.Letterbox is in (a card-version ticker line during another moment's cutscene, or the NEXT line
-- in a cutscene gap), the strip's Position Y is this instead of 0.96, so it sits above the BottomBar (at
-- 844x390: y 312..351 against the bar's 358); it moves with the bars on Motion.Settle / Motion.Leave.
strip:SetAttribute("LetterboxY", 0.9)
new("UICorner", { Name = "Corner", CornerRadius = UDim.new(0, Ui.CornerPx) }, strip)
new("UIStroke", {
	Name = "Stroke", -- Ultraviolet; PerfectGold for milestones, booking and first-time lines
	Color = Color3.fromHex(Ui.GlassStroke),
	Thickness = Ui.GlassStrokeThickness,
	ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
}, strip)
new("UIScale", { Name = "PopScale", Scale = 1 }, strip)
new("UISizeConstraint", { Name = "SizeLimit", MaxSize = STRIP_MAX }, strip)

local icon = new("ViewportFrame", {
	Name = "Icon",
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.fromScale(SLOT_RIGHT, SLOT_BOTTOM),
	Size = UDim2.fromScale(SLOT, SLOT),
	SizeConstraint = Enum.SizeConstraint.RelativeYY,
	BackgroundColor3 = hex("NightInk"),
	BackgroundTransparency = 0,
	BorderSizePixel = 0,
	Active = false,
	Visible = false, -- shown for gear lines (GearUnbox, TierUp); the sample line uses the Glyph
	ClipsDescendants = true,
	Ambient = Color3.fromHex(Boss.ViewAmbient),
	LightColor = Color3.fromHex(Boss.ViewLightColor),
	LightDirection = Vector3.new(direction[1], direction[2], direction[3]),
	ZIndex = 6,
})
icon:SetAttribute("PopHeightFraction", 0.18) -- 7.2: the pop-out grows to this share of the screen height
icon:SetAttribute("PopMinPx", 64)
icon:SetAttribute("PopMaxPx", 160)
icon:SetAttribute("TurnRevPerSecond", 0.15) -- the piece turns slowly (none under Reduced Motion)
new("UICorner", { Name = "Corner", CornerRadius = UDim.new(0, 8) }, icon)
new("UIStroke", {
	Name = "Stroke", -- the pop-out's frame
	Color = hex("LaserCyan"),
	Thickness = 2,
	ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	Enabled = false,
}, icon)
local sweep = new("Frame", {
	Name = "Sweep", -- one soft band crosses the pop-out once (Position X from -0.4 to 1.4)
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(-0.4, 0.5),
	Size = UDim2.fromScale(0.3, 1.6),
	Rotation = 20,
	BackgroundColor3 = hex("ChromeWhite"),
	BackgroundTransparency = 0.55,
	BorderSizePixel = 0,
	Active = false,
	Visible = false,
	ZIndex = 7,
}, icon)
new("UIGradient", {
	Name = "Soft",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.5, 0),
		NumberSequenceKeypoint.new(1, 1),
	}),
}, sweep)
icon.Parent = strip

new("TextLabel", {
	Name = "Glyph",
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.fromScale(SLOT_RIGHT, 0.5),
	Size = UDim2.fromScale(SLOT, SLOT),
	SizeConstraint = Enum.SizeConstraint.RelativeYY,
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Active = false,
	Visible = true,
	Text = "🎧",
	FontFace = LABELS,
	TextSize = GLYPH_SIZE,
	TextScaled = false,
	TextColor3 = hex("ChromeWhite"),
	ZIndex = 6,
}, strip)
new("TextLabel", {
	Name = "TickerLabel",
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.fromScale(LABEL_LEFT, 0.5),
	Size = UDim2.fromScale(1 - LABEL_LEFT - LABEL_RIGHT, 1),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Active = false,
	Text = "NEXT · Groove Line · 120 BPM",
	FontFace = LABELS,
	TextSize = TEXT_SIZE,
	TextScaled = false,
	TextWrapped = false,
	TextTruncate = Enum.TextTruncate.AtEnd,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextColor3 = Color3.fromHex(Ui.TextColor),
	ZIndex = 6,
}, strip)

strip.Parent = showGui
local names = {}
for _, child in strip:GetChildren() do
	table.insert(names, child.Name .. ":" .. child.ClassName)
end
table.sort(names)
return string.format(
	"Ticker %d descendants: %s | Icon attrs pop %s..%s @%s",
	#strip:GetDescendants(),
	table.concat(names, ", "),
	tostring(icon:GetAttribute("PopMinPx")),
	tostring(icon:GetAttribute("PopMaxPx")),
	tostring(icon:GetAttribute("PopHeightFraction"))
)
