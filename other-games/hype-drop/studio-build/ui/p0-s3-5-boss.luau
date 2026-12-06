assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 0, luau-scripter run 3, UI chunk 5 of 11: the Boss HUD (UI Brief A:1087-1089).
-- Replaces DropGui.Hud.TugBar and SongBar by name. TugBar takes HypeMeter's place and SongBar
-- CrowdMeter's during boss rows (both start Visible false; Hud swaps them). TugBar: YouFill (your
-- glow), VoltFill (the rival's tugHex), Knot (at RhythmMath.tugPosition), YouLabel "YOU", VoltLabel
-- (the rival's displayName, written by Hud). SongBar: Fill and SongLabel (Copy.SongLabel).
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
local function corner(object, radius)
	new("UICorner", { Name = "Corner", CornerRadius = radius or UDim.new(0, Ui.CornerPx) }, object)
	return object
end
local function glass(object)
	object.BackgroundColor3 = GLASS
	object.BackgroundTransparency = Ui.GlassTransparency
	object.BorderSizePixel = 0
	corner(object)
	new("UIStroke", {
		Name = "Stroke",
		Color = STROKE,
		Thickness = Ui.GlassStrokeThickness,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, object)
	return object
end
local function frame(name, props, parent)
	local object = new("Frame", { Name = name, BackgroundTransparency = 1, BorderSizePixel = 0, Active = false })
	return apply(object, props, parent)
end
local function label(name, text, maxSize, props, parent)
	local object = new("TextLabel", {
		Name = name,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = false,
		Text = text,
		FontFace = LABELS,
		TextColor3 = TEXT,
		TextScaled = true,
		TextWrapped = true,
	})
	new("UITextSizeConstraint", { Name = "TextSize", MinTextSize = Ui.MinTextPx, MaxTextSize = maxSize }, object)
	return apply(object, props, parent)
end

local hud = StarterGui.DropGui.Hud
for _, name in { "TugBar", "SongBar" } do
	local old = hud:FindFirstChild(name)
	if old then
		old:Destroy()
	end
end

-- TugBar: HypeMeter's place and size (A:1061), max 420x40.
local tug = glass(frame("TugBar", {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.fromScale(0.5, 0.164),
	Size = UDim2.fromScale(0.355, 0.072),
	Visible = false,
	ZIndex = 2,
}))
new("UISizeConstraint", { Name = "SizeLimit", MaxSize = Vector2.new(420, 40) }, tug)
corner(frame("YouFill", {
	Size = UDim2.fromScale(0.5, 1),
	BackgroundTransparency = 0,
	BackgroundColor3 = hex("AuraMagenta"),
	ZIndex = 1,
}, tug))
corner(frame("VoltFill", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.fromScale(1, 0),
	Size = UDim2.fromScale(0.5, 1),
	BackgroundTransparency = 0,
	BackgroundColor3 = Color3.fromHex(Content.Rivals[1].tugHex),
	ZIndex = 1,
}, tug))
local knot = corner(frame("Knot", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(1.3, 1.3),
	SizeConstraint = Enum.SizeConstraint.RelativeYY,
	BackgroundTransparency = 0,
	BackgroundColor3 = hex("ChromeWhite"),
	ZIndex = 3,
}, tug), UDim.new(0.5, 0))
new("UIStroke", {
	Name = "Stroke",
	Color = hex("NightInk"),
	Thickness = Ui.GlassStrokeThickness,
	ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
}, knot)
label("YouLabel", copy("TugYou"), 22, {
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.fromScale(0.03, 0.5),
	Size = UDim2.fromScale(0.3, 0.8),
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 4,
}, tug)
label("VoltLabel", "", 22, {
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.fromScale(0.97, 0.5),
	Size = UDim2.fromScale(0.4, 0.8),
	TextXAlignment = Enum.TextXAlignment.Right,
	ZIndex = 4,
}, tug)

-- SongBar: CrowdMeter's place and size (A:1062), max 300x30.
local song = glass(frame("SongBar", {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.fromScale(0.5, 0.251),
	Size = UDim2.fromScale(0.237, 0.056),
	Visible = false,
	ZIndex = 2,
}))
new("UISizeConstraint", { Name = "SizeLimit", MaxSize = Vector2.new(300, 30) }, song)
corner(frame("Fill", {
	Size = UDim2.fromScale(0, 1),
	BackgroundTransparency = 0,
	BackgroundColor3 = hex("PerfectGold"),
	ZIndex = 1,
}, song))
label("SongLabel", "", 20, {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(0.92, 0.8),
	ZIndex = 2,
}, song)

tug.Parent = hud
song.Parent = hud
return "TugBar=" .. #tug:GetDescendants() .. " SongBar=" .. #song:GetDescendants()
