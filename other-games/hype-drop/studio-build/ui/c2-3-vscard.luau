assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 2 "Showtime", experience-designer build, chunk 3: ShowGui.VsCard (FD6, spec 4.1).
-- Replaces ShowGui.VsCard by name. A glass strip that reads left to right as a sentence:
-- [YouFace] YOU   VS   DJ VOLT [RivalFace]. Both faces are discs 0.8 of the card height (RelativeYY), so they
-- stay round at every size; at 844x390 that is 94 px, about 0.24 of the screen height (spec: 0.25). YouFace
-- is an ImageLabel Showtime fills with the player's own headshot (Players:GetUserThumbnailAsync, pcall,
-- cached) and rings in the selected glow colour; RivalFace is an empty NightInk disc Showtime fills once with
-- the 12x12 pixel portrait from Content.Rivals. The card is capped at 640x140 for desktop. Hidden by default;
-- Active false everywhere. Run after chunk 1.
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
local function copy(key, fallback)
	local text = Content.Copy[key]
	return if type(text) == "string" then text else fallback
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
-- A disc: UICorner 0.5 plus a 5 px border ring.
local function disc(object, ringColour)
	new("UICorner", { Name = "Disc", CornerRadius = UDim.new(0.5, 0) }, object)
	new("UIStroke", {
		Name = "Ring",
		Color = ringColour,
		Thickness = 5,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, object)
	return object
end

local NUMBERS = Font.new(Ui.FontNumbers)
local LABELS = Font.new(Ui.FontLabels, Enum.FontWeight.Bold)
local CARD_MAX = Vector2.new(640, 140)
local FACE = 0.8 -- disc diameter as a share of the card height
local FACE_INSET = 0.03 -- each disc's outer edge from the card edge (share of the width)
local FACE_Y = 0.47 -- the discs sit a little above the card's centre line, clear of the bottom-right 180x180 zone at 844x390
local LABEL_INSET = 0.22 -- YouLabel's left edge and RivalLabel's right edge (1 - this)
local defaultGlow = Content.Glows[1]
assert(defaultGlow and type(defaultGlow.hex) == "string", "Content.Glows[1].hex is missing")
local rival = Content.Rivals[1]
assert(rival and type(rival.displayName) == "string", "Content.Rivals[1].displayName is missing")

local showGui = StarterGui:FindFirstChild("ShowGui")
assert(showGui and showGui:IsA("ScreenGui"), "StarterGui.ShowGui is missing: run chunk 1 first")
local old = showGui:FindFirstChild("VsCard")
if old then
	old:Destroy()
end

local card = new("Frame", {
	Name = "VsCard",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.42),
	Size = UDim2.fromScale(0.7, 0.3),
	BackgroundColor3 = Color3.fromHex(Ui.GlassColor),
	BackgroundTransparency = Ui.GlassTransparency,
	BorderSizePixel = 0,
	Active = false,
	Visible = false,
	ZIndex = 3,
})
new("UICorner", { Name = "Corner", CornerRadius = UDim.new(0, Ui.CornerPx) }, card)
new("UIStroke", {
	Name = "Stroke",
	Color = hex("Ultraviolet"),
	Thickness = 2,
	ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
}, card)
new("UIScale", { Name = "PopScale", Scale = 1 }, card)
new("UISizeConstraint", { Name = "SizeLimit", MaxSize = CARD_MAX }, card)

disc(new("ImageLabel", {
	Name = "YouFace",
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.fromScale(FACE_INSET, FACE_Y),
	Size = UDim2.fromScale(FACE, FACE),
	SizeConstraint = Enum.SizeConstraint.RelativeYY,
	BackgroundColor3 = hex("NightInk"),
	BackgroundTransparency = 0,
	BorderSizePixel = 0,
	Active = false,
	Image = "", -- the headshot arrives at run time
	ScaleType = Enum.ScaleType.Crop,
	ZIndex = 4,
}, card), Color3.fromHex(defaultGlow.hex))

label("YouLabel", copy("ShowYou", "YOU"), LABELS, 18, hex("ChromeWhite"), {
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.fromScale(LABEL_INSET, 0.5),
	Size = UDim2.fromScale(0.18, 0.3),
	TextXAlignment = Enum.TextXAlignment.Left,
}, card)
label("VsLabel", copy("ShowVs", "VS"), NUMBERS, 36, hex("PerfectGold"), {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(0.16, 0.6),
}, card)
label("RivalLabel", rival.displayName, LABELS, 18, hex("ChromeWhite"), {
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.fromScale(1 - LABEL_INSET, 0.5),
	Size = UDim2.fromScale(0.18, 0.3),
	TextXAlignment = Enum.TextXAlignment.Right,
}, card)

disc(new("Frame", {
	Name = "RivalFace",
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.fromScale(1 - FACE_INSET, FACE_Y),
	Size = UDim2.fromScale(FACE, FACE),
	SizeConstraint = Enum.SizeConstraint.RelativeYY,
	BackgroundColor3 = hex("NightInk"),
	BackgroundTransparency = 0,
	BorderSizePixel = 0,
	Active = false,
	ZIndex = 4,
}, card), hex("LaserCyan"))

card.Parent = showGui
local names = {}
for _, child in card:GetChildren() do
	table.insert(names, child.Name .. ":" .. child.ClassName)
end
table.sort(names)
return string.format("VsCard %d descendants: %s", #card:GetDescendants(), table.concat(names, ", "))
