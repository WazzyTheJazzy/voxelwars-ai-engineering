assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 2 "Showtime", experience-designer build, chunk 2: ShowGui.ShowCard (FD6, spec 4.1).
-- Replaces ShowGui.ShowCard by name. One shared card, three looks: the attribute Style ("Venue", "Result" or
-- "Loss", set by Showtime per moment) names a Configuration under ShowCard.Styles whose attributes Showtime
-- applies (palette keys, "Accent" = the venue's accentHex, font roles "Numbers" = Ui.FontNumbers and
-- "Labels" = Ui.FontLabels Bold). The card is built in the Result style with a realistic sample, so a
-- capture reads true. A vertical UIListLayout stacks Title, AccentBar, Subtitle and Detail, so a hidden
-- AccentBar or Detail collapses; AutomaticSize Y lets the card grow past its Scale height when a style's
-- text needs it, inside the 720x200 cap. Hidden by default; Active false everywhere. Run after chunk 1.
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
local function label(name, text, font, size, colour, props, parent)
	assert(size >= Ui.MinTextPx, name .. " below Ui.MinTextPx")
	local object = new("TextLabel", {
		Name = name,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = false,
		Text = text,
		FontFace = font,
		TextSize = size,
		TextScaled = false,
		TextWrapped = false,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextColor3 = colour,
		ZIndex = 4,
	})
	for key, value in props do
		object[key] = value
	end
	object.Parent = parent
	return object
end

local NUMBERS = Font.new(Ui.FontNumbers)
local LABELS = Font.new(Ui.FontLabels, Enum.FontWeight.Bold)
local CARD_MAX = Vector2.new(720, 200) -- FD6
local PAD_Y, PAD_X, GAP = 10, 16, 4 -- px
local club = Content.VenueById and Content.VenueById.club
assert(club and type(club.accentHex) == "string", "Content.VenueById.club.accentHex is missing")
local CLUB_ACCENT = club.accentHex -- the sample venue's accent (the Club, AuraMagenta)

-- The three looks of spec 4.1. Colours are Content.Palette keys or "Accent"; "" = none. MaxWidth/MaxHeight
-- set SizeLimit per style inside FD6's 720x200 cap, so a short card stays compact on desktop (its text is
-- fixed px); on a phone the Scale size is below every cap.
local STYLES = {
	Venue = {
		CardWidth = 0.62, CardHeight = 0.3, MaxWidth = 720, MaxHeight = 200, Glass = false, StrokePalette = "",
		TitleFont = "Numbers", TitleSize = 44, TitleColor = "ChromeWhite", TitleGlow = true,
		TitleGlowThickness = 2, TitleGlowTransparency = 0.35,
		AccentBar = true, AccentBarWidth = 0.36, AccentBarPx = 4,
		SubtitleFont = "Labels", SubtitleSize = 22, SubtitleColor = "Accent",
		DetailSize = 16, DetailColor = "ChromeWhite", DetailPill = true,
	},
	Result = {
		CardWidth = 0.62, CardHeight = 0.26, MaxWidth = 600, MaxHeight = 140, Glass = true, StrokePalette = "PerfectGold",
		TitleFont = "Numbers", TitleSize = 30, TitleColor = "ChromeWhite", TitleGlow = false,
		TitleGlowThickness = 2, TitleGlowTransparency = 0.35,
		AccentBar = false, AccentBarWidth = 0.36, AccentBarPx = 4,
		SubtitleFont = "Numbers", SubtitleSize = 20, SubtitleColor = "ChromeWhite",
		DetailSize = 18, DetailColor = "PerfectGold", DetailPill = false,
	},
	Loss = {
		CardWidth = 0.46, CardHeight = 0.2, MaxWidth = 460, MaxHeight = 110, Glass = true, StrokePalette = "Ultraviolet",
		TitleFont = "Numbers", TitleSize = 28, TitleColor = "ChromeWhite", TitleGlow = false,
		TitleGlowThickness = 2, TitleGlowTransparency = 0.35,
		AccentBar = false, AccentBarWidth = 0.36, AccentBarPx = 4,
		SubtitleFont = "Labels", SubtitleSize = 18, SubtitleColor = "ChromeShade",
		DetailSize = 16, DetailColor = "ChromeShade", DetailPill = false,
	},
}

local showGui = StarterGui:FindFirstChild("ShowGui")
assert(showGui and showGui:IsA("ScreenGui"), "StarterGui.ShowGui is missing: run chunk 1 first")
local old = showGui:FindFirstChild("ShowCard")
if old then
	old:Destroy()
end

local look = STYLES.Result
local card = new("Frame", {
	Name = "ShowCard",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.40),
	Size = UDim2.fromScale(look.CardWidth, look.CardHeight),
	AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundColor3 = Color3.fromHex(Ui.GlassColor),
	BackgroundTransparency = Ui.GlassTransparency,
	BorderSizePixel = 0,
	Active = false,
	Visible = false,
	ZIndex = 3,
})
card:SetAttribute("Style", "Result")
new("UICorner", { Name = "Corner", CornerRadius = UDim.new(0, Ui.CornerPx) }, card)
new("UIStroke", {
	Name = "Stroke",
	Color = hex(look.StrokePalette),
	Thickness = 2,
	ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
}, card)
new("UIScale", { Name = "PopScale", Scale = 1 }, card)
assert(look.MaxWidth <= CARD_MAX.X and look.MaxHeight <= CARD_MAX.Y, "a style cap above FD6's 720x200")
new("UISizeConstraint", { Name = "SizeLimit", MaxSize = Vector2.new(look.MaxWidth, look.MaxHeight) }, card)
new("UIPadding", {
	Name = "Padding",
	PaddingTop = UDim.new(0, PAD_Y),
	PaddingBottom = UDim.new(0, PAD_Y),
	PaddingLeft = UDim.new(0, PAD_X),
	PaddingRight = UDim.new(0, PAD_X),
}, card)
new("UIListLayout", {
	Name = "Stack",
	FillDirection = Enum.FillDirection.Vertical,
	HorizontalAlignment = Enum.HorizontalAlignment.Center,
	VerticalAlignment = Enum.VerticalAlignment.Center,
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, GAP),
}, card)

local title = label("Title", "YOU BEAT DJ VOLT!", NUMBERS, look.TitleSize, hex(look.TitleColor), {
	LayoutOrder = 1,
	Size = UDim2.new(1, 0, 0, 0),
	AutomaticSize = Enum.AutomaticSize.Y,
}, card)
new("UIStroke", {
	Name = "Glow", -- the Venue style's accent glow on the title text
	Color = Color3.fromHex(CLUB_ACCENT),
	Thickness = look.TitleGlowThickness,
	Transparency = look.TitleGlowTransparency,
	ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
	Enabled = look.TitleGlow,
}, title)
new("Frame", {
	Name = "AccentBar",
	LayoutOrder = 2,
	Size = UDim2.new(look.AccentBarWidth, 0, 0, look.AccentBarPx),
	BackgroundColor3 = Color3.fromHex(CLUB_ACCENT),
	BackgroundTransparency = 0,
	BorderSizePixel = 0,
	Active = false,
	Visible = look.AccentBar,
	ZIndex = 4,
}, card)
local subtitle = label("Subtitle", "+4,200 👏 +200 👥 🏆", NUMBERS, look.SubtitleSize, hex(look.SubtitleColor), {
	LayoutOrder = 3,
	Size = UDim2.new(1, 0, 0, 0),
	AutomaticSize = Enum.AutomaticSize.Y,
}, card)
new("UIStroke", {
	Name = "Outline", -- keeps the Venue style's accent subtitle readable with no glass behind it
	Color = hex("NightInk"),
	Thickness = 1.5,
	Transparency = 0.2,
	ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
}, subtitle)
local detail = label("Detail", "New glow: Lime ✨", LABELS, look.DetailSize, hex(look.DetailColor), {
	LayoutOrder = 4,
	Size = UDim2.new(0, 0, 0, 0),
	AutomaticSize = Enum.AutomaticSize.XY,
	BackgroundColor3 = Color3.fromHex(Ui.GlassColor),
	BackgroundTransparency = if look.DetailPill then Ui.GlassTransparency else 1,
	TextTruncate = Enum.TextTruncate.None,
}, card)
new("UICorner", { Name = "Corner", CornerRadius = UDim.new(0.5, 0) }, detail)
new("UIPadding", {
	Name = "Padding",
	PaddingTop = UDim.new(0, 3),
	PaddingBottom = UDim.new(0, 3),
	PaddingLeft = UDim.new(0, 12),
	PaddingRight = UDim.new(0, 12),
}, detail)

-- The looks, as data Showtime applies (no colour, size or font literal in code).
local styles = new("Folder", { Name = "Styles" }, card)
for styleName, values in STYLES do
	local config = new("Configuration", { Name = styleName }, styles)
	for key, value in values do
		config:SetAttribute(key, value)
	end
end

card.Parent = showGui
local styleNames = {}
for _, child in styles:GetChildren() do
	local count = 0
	for _ in child:GetAttributes() do
		count += 1
	end
	table.insert(styleNames, child.Name .. "(" .. count .. ")")
end
table.sort(styleNames)
return string.format(
	"ShowCard %d descendants, Style=%s, styles %s, Title %q ts=%d, Detail %q pill=%s",
	#card:GetDescendants(),
	tostring(card:GetAttribute("Style")),
	table.concat(styleNames, " "),
	title.Text,
	title.TextSize,
	detail.Text,
	tostring(detail.BackgroundTransparency < 1)
)
