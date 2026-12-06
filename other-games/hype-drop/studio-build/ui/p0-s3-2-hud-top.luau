assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 0, luau-scripter run 3, UI chunk 2 of 11: the HUD's top row (UI Brief A:1060-1069).
-- Replaces DropGui.Hud.HypeMeter, CrowdMeter, GoalChip, Counters, SettingsButton and GearButton by
-- name. Positions are Scale of the 844x390 reference; caps from the brief. Minute one shows only
-- HypeMeter, GoalChip and BeatRing: everything else here starts Visible false (Hud reveals it).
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

local GLASS = Color3.fromHex(Ui.GlassColor)
local STROKE = Color3.fromHex(Ui.GlassStroke)
local TEXT = Color3.fromHex(Ui.TextColor)
local LABELS = Font.new(Ui.FontLabels, Enum.FontWeight.Bold)
local NUMBERS = Font.new(Ui.FontNumbers)
local MIN_TARGET = Vector2.new(Ui.MinTargetPx, Ui.MinTargetPx)
local NO_CAP = Vector2.new(math.huge, math.huge)

local function copy(key)
	local text = Content.Copy[key]
	assert(type(text) == "string", "Content.Copy." .. key .. " is missing")
	return text
end
local function hex(name)
	return Color3.fromHex(Palette[name])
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
local function apply(object, props, parent)
	for key, value in props do
		object[key] = value
	end
	if parent then
		object.Parent = parent
	end
	return object
end
-- The glass style (A:1053): every HUD panel, card, button and panel.
local function glass(object)
	object.BackgroundColor3 = GLASS
	object.BackgroundTransparency = Ui.GlassTransparency
	object.BorderSizePixel = 0
	new("UICorner", { Name = "Corner", CornerRadius = UDim.new(0, Ui.CornerPx) }, object)
	new("UIStroke", {
		Name = "Stroke",
		Color = STROKE,
		Thickness = Ui.GlassStrokeThickness,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, object)
	return object
end
local function styleText(object, text, font, maxSize)
	object.Text = text
	object.FontFace = font
	object.TextColor3 = TEXT
	object.TextScaled = true
	object.TextWrapped = true
	new("UITextSizeConstraint", { Name = "TextSize", MinTextSize = Ui.MinTextPx, MaxTextSize = maxSize }, object)
end
-- A frame that takes no taps (transparent unless glass() or props say otherwise).
local function frame(name, props, parent)
	local object = new("Frame", { Name = name, BackgroundTransparency = 1, BorderSizePixel = 0, Active = false })
	return apply(object, props, parent)
end
local function glassFrame(name, props, parent)
	return apply(glass(frame(name, {})), props, parent)
end
local function label(name, text, font, maxSize, props, parent)
	local object = new("TextLabel", { Name = name, BackgroundTransparency = 1, BorderSizePixel = 0, Active = false })
	styleText(object, text, font, maxSize)
	return apply(object, props, parent)
end
-- A glass button: MinSize 44x44 (A:1051) and an optional size cap.
local function button(name, text, font, maxSize, props, parent, cap)
	local object = glass(new("TextButton", { Name = name, AutoButtonColor = false }))
	styleText(object, text, font, maxSize)
	new("UISizeConstraint", { Name = "SizeLimit", MinSize = MIN_TARGET, MaxSize = cap or NO_CAP }, object)
	return apply(object, props, parent)
end
-- A meter fill: Size.X Scale is the fraction (presenters write it).
local function fill(color, parent)
	local object = frame("Fill", { Size = UDim2.fromScale(0, 1), BackgroundTransparency = 0, BackgroundColor3 = color }, parent)
	new("UICorner", { Name = "Corner", CornerRadius = UDim.new(0, Ui.CornerPx) }, object)
	return object
end

local hud = StarterGui.DropGui.Hud
local OWNED = { "HypeMeter", "CrowdMeter", "GoalChip", "Counters", "SettingsButton", "GearButton" }
for _, name in OWNED do
	local old = hud:FindFirstChild(name)
	if old then
		old:Destroy()
	end
end

-- HypeMeter: top centre, 300x28 at 844x390, max 420x40. Fill.Size.X = HypeMeter / Meter.Max.
local hype = glassFrame("HypeMeter", {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.fromScale(0.5, 0.164),
	Size = UDim2.fromScale(0.355, 0.072),
	Visible = true,
	ZIndex = 2,
})
new("UISizeConstraint", { Name = "SizeLimit", MaxSize = Vector2.new(420, 40) }, hype)
local hypeFill = fill(Color3.new(1, 1, 1), hype)
new("UIGradient", { Name = "Gradient", Color = ColorSequence.new(hex("AuraMagenta"), hex("Ultraviolet")) }, hypeFill)
label("HypeLabel", copy("HypeLabel"), LABELS, 24, {
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.fromScale(0.04, 0.5),
	Size = UDim2.fromScale(0.3, 0.8),
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 2,
}, hype)
label("DropTag", copy("DropTag"), LABELS, 24, {
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.fromScale(0.96, 0.5),
	Size = UDim2.fromScale(0.3, 0.8),
	TextXAlignment = Enum.TextXAlignment.Right,
	ZIndex = 2,
}, hype)

-- CrowdMeter: under HYPE, 200x22, max 300x30; shown when ActivePlayers >= 2 and not in a boss.
local crowd = glassFrame("CrowdMeter", {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.fromScale(0.5, 0.251),
	Size = UDim2.fromScale(0.237, 0.056),
	Visible = false,
	ZIndex = 2,
})
new("UISizeConstraint", { Name = "SizeLimit", MaxSize = Vector2.new(300, 30) }, crowd)
fill(hex("LaserCyan"), crowd)
label("CrowdLabel", "", LABELS, 20, {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(0.92, 0.8),
	ZIndex = 2,
}, crowd)

-- GoalChip: top left, 236x48, max 330x64. Icon is a ViewportFrame of the goal's GearPreview
-- (rev 3 A1 #12); IconGlyph shows the drop and venue goals (Copy.GoalDropGlyph / GoalVenueGlyph).
local chip = button("GoalChip", "", LABELS, 22, {
	Position = UDim2.fromScale(0.019, 0.164),
	Size = UDim2.fromScale(0.28, 0.123),
	Visible = true,
	ZIndex = 2,
}, nil, Vector2.new(330, 64))
new("ViewportFrame", {
	Name = "Icon",
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.fromScale(0.03, 0.5),
	Size = UDim2.fromScale(0.8, 0.8),
	SizeConstraint = Enum.SizeConstraint.RelativeYY,
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Active = false,
	Visible = false,
}, chip)
label("IconGlyph", copy("GoalDropGlyph"), LABELS, 30, {
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.fromScale(0.03, 0.5),
	Size = UDim2.fromScale(0.8, 0.8),
	SizeConstraint = Enum.SizeConstraint.RelativeYY,
}, chip)
label("GoalTitle", copy("GoalFirstDrop"), LABELS, 22, {
	Position = UDim2.fromScale(0.27, 0.1),
	Size = UDim2.fromScale(0.7, 0.42),
	TextXAlignment = Enum.TextXAlignment.Left,
}, chip)
label("GoalProgress", copy("GoalTapOnBeat"), NUMBERS, 18, {
	Position = UDim2.fromScale(0.27, 0.54),
	Size = UDim2.fromScale(0.7, 0.36),
	TextXAlignment = Enum.TextXAlignment.Left,
}, chip)

-- Counters: top right, 180x48, max 250x64; appear at the first Cheers.
local counters = glassFrame("Counters", {
	Position = UDim2.fromScale(0.687, 0.164),
	Size = UDim2.fromScale(0.213, 0.123),
	Visible = false,
	ZIndex = 2,
})
new("UISizeConstraint", { Name = "SizeLimit", MaxSize = Vector2.new(250, 64) }, counters)
label("CheersLabel", "", NUMBERS, 22, {
	Position = UDim2.fromScale(0.06, 0.06),
	Size = UDim2.fromScale(0.88, 0.44),
	TextXAlignment = Enum.TextXAlignment.Right,
}, counters)
label("FansLabel", "", NUMBERS, 22, {
	Position = UDim2.fromScale(0.06, 0.5),
	Size = UDim2.fromScale(0.88, 0.44),
	TextXAlignment = Enum.TextXAlignment.Right,
}, counters)

-- SettingsButton: far top right, max 76.
local settingsButton = button("SettingsButton", copy("ButtonSettings"), LABELS, 26, {
	Position = UDim2.fromScale(0.91, 0.164),
	Size = UDim2.fromScale(0.071, 0.123),
	Visible = false,
	ZIndex = 2,
}, nil, Vector2.new(76, 76))

-- GearButton: right column, 64x60, max 76; Dot shows when something is affordable.
local gearButton = button("GearButton", copy("ButtonGear"), LABELS, 20, {
	Position = UDim2.fromScale(0.905, 0.308),
	Size = UDim2.fromScale(0.076, 0.154),
	Visible = false,
	ZIndex = 2,
}, nil, Vector2.new(76, 76))
local dot = frame("Dot", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.88, 0.12),
	Size = UDim2.fromScale(0.24, 0.24),
	SizeConstraint = Enum.SizeConstraint.RelativeYY,
	BackgroundTransparency = 0,
	BackgroundColor3 = hex("PerfectGold"),
	Visible = false,
	ZIndex = 3,
}, gearButton)
new("UICorner", { Name = "Corner", CornerRadius = UDim.new(0.5, 0) }, dot)

for _, object in { hype, crowd, chip, counters, settingsButton, gearButton } do
	object.Parent = hud
end

local out = {}
for _, name in OWNED do
	local object = hud:FindFirstChild(name)
	table.insert(out, name .. "=" .. (if object then tostring(#object:GetDescendants()) else "MISSING"))
end
return table.concat(out, " ")
