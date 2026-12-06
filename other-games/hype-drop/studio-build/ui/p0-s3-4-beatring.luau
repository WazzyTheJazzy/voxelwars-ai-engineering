assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 0, luau-scripter run 3, UI chunk 4 of 11: the BeatRing (UI Brief A:1075-1084).
-- Replaces DropGui.Hud.BeatRing by name. Size 0.267 of the screen height (SizeConstraint RelativeYY),
-- max 148; Hud moves it onto the projection of DeckSpot + (0, Stage.RingHeightOffset, 0) and to
-- (Ui.RingWideShotX, Ui.RingWideShotY) in the wide shot. Visible at minute one with TAP inside it.
-- ApproachRing holds the two pooled rings (Ring1, Ring2: UIScale "Scale" from Ui.ApproachScale to 1
-- on each beat); PatternTicks holds Tick1..Tick8 clockwise from the top (boss rows, beatHelper on).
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

local TEXT = Color3.fromHex(Ui.TextColor)
local LABELS = Font.new(Ui.FontLabels, Enum.FontWeight.Bold)
local NUMBERS = Font.new(Ui.FontNumbers)
local TICKS = 8 -- the brief's 8 pattern ticks
local TICK_SIZE = 0.12 -- a tick's diameter as a share of the ring
local RING_STROKE = 3 -- TargetRing stroke px (A:1079)
local APPROACH_STROKE = 2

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
local function frame(name, props, parent)
	local object = new("Frame", { Name = name, BackgroundTransparency = 1, BorderSizePixel = 0, Active = false })
	return apply(object, props, parent)
end
local function label(name, text, font, maxSize, props, parent)
	local object = new("TextLabel", {
		Name = name,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = false,
		Text = text,
		FontFace = font,
		TextColor3 = TEXT,
		TextScaled = true,
		TextWrapped = true,
	})
	new("UITextSizeConstraint", { Name = "TextSize", MinTextSize = Ui.MinTextPx, MaxTextSize = maxSize }, object)
	return apply(object, props, parent)
end
-- A circle outline: UICorner 0.5 plus a border stroke.
local function circle(object, color, thickness)
	new("UICorner", { Name = "Corner", CornerRadius = UDim.new(0.5, 0) }, object)
	new("UIStroke", {
		Name = "Stroke",
		Color = color,
		Thickness = thickness,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, object)
	return object
end

local hud = StarterGui.DropGui.Hud
local old = hud:FindFirstChild("BeatRing")
if old then
	old:Destroy()
end

local ring = frame("BeatRing", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.6),
	Size = UDim2.fromScale(0.267, 0.267),
	SizeConstraint = Enum.SizeConstraint.RelativeYY,
	Visible = true,
	ZIndex = 3,
})
new("UISizeConstraint", { Name = "SizeLimit", MaxSize = Vector2.new(148, 148) }, ring)

local target = circle(frame("TargetRing", { Size = UDim2.fromScale(1, 1), ZIndex = 3 }, ring), hex("ChromeWhite"), RING_STROKE)
new("UIScale", { Name = "PulseScale", Scale = 1 }, target)

local approach = frame("ApproachRing", { Size = UDim2.fromScale(1, 1), ZIndex = 2 }, ring)
for index = 1, 2 do
	local pooled = circle(frame("Ring" .. index, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		Visible = false,
	}, approach), hex("Ultraviolet"), APPROACH_STROKE)
	new("UIScale", { Name = "Scale", Scale = Ui.ApproachScale }, pooled)
end

local ticks = frame("PatternTicks", { Size = UDim2.fromScale(1, 1), Visible = false, ZIndex = 4 }, ring)
for index = 1, TICKS do
	local angle = (index - 1) * 2 * math.pi / TICKS
	local marker = frame("Tick" .. index, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5 + 0.5 * math.sin(angle), 0.5 - 0.5 * math.cos(angle)),
		Size = UDim2.fromScale(TICK_SIZE, TICK_SIZE),
		BackgroundTransparency = 0,
		BackgroundColor3 = hex("PerfectGold"),
		LayoutOrder = index,
	}, ticks)
	circle(marker, hex("PerfectGold"), APPROACH_STROKE)
end

label("TapHint", copy("TapHint"), LABELS, 32, {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(0.7, 0.35),
	Visible = true,
	ZIndex = 5,
}, ring)

local judge = label("JudgeLabel", "", LABELS, 36, {
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.fromScale(0.5, -0.04),
	Size = UDim2.fromScale(1.8, 0.36),
	Visible = false,
	ZIndex = 6,
}, ring)
new("UIScale", { Name = "PopScale", Scale = 1 }, judge)

local combo = frame("ComboLabel", {
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.fromScale(1.12, 0.5),
	Size = UDim2.fromScale(0.9, 0.5),
	Visible = false,
	ZIndex = 5,
}, ring)
new("UIScale", { Name = "PopScale", Scale = 1 }, combo)
label("Value", Content.ComboTiers[1].label, NUMBERS, 32, {
	Position = UDim2.fromScale(0, 0),
	Size = UDim2.fromScale(1, 0.62),
	TextXAlignment = Enum.TextXAlignment.Left,
}, combo)
label("Word", copy("ComboWord"), LABELS, 16, {
	Position = UDim2.fromScale(0, 0.62),
	Size = UDim2.fromScale(1, 0.38),
	TextXAlignment = Enum.TextXAlignment.Left,
}, combo)

ring.Parent = hud
return "BeatRing=" .. #ring:GetDescendants() .. " children=" .. #ring:GetChildren()
