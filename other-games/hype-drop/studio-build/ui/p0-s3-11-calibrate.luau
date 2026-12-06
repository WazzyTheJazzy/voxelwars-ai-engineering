assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 0, luau-scripter run 3, UI chunk 11 of 11: the Calibrate panel (UI Brief A:1134,
-- flow A:578-582). Replaces DropGui.CalibratePanel by name: Title, CloseButton, CalibratePad (a big
-- TextButton, 0.5x0.4 of the panel; BeatInput routes its taps to the calibration sink Panels sets),
-- ResultLabel and ApplyButton (Settings_Set(3, index) through ClientState.requestSetting). The pad
-- carries UiSkipAnim = true, so ButtonFeel adds no press sound over the clicks being timed.
-- Panel conventions as chunk 7.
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

local GLASS = Color3.fromHex(Ui.GlassColor)
local STROKE = Color3.fromHex(Ui.GlassStroke)
local TEXT = Color3.fromHex(Ui.TextColor)
local LABELS = Font.new(Ui.FontLabels, Enum.FontWeight.Bold)
local NUMBERS = Font.new(Ui.FontNumbers)
local MIN_TARGET = Vector2.new(Ui.MinTargetPx, Ui.MinTargetPx)

local function copy(key)
	local text = Content.Copy[key]
	assert(type(text) == "string", "Content.Copy." .. key .. " is missing")
	return text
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
local function frame(name, props, parent)
	local object = new("Frame", { Name = name, BackgroundTransparency = 1, BorderSizePixel = 0, Active = false })
	return apply(object, props, parent)
end
local function label(name, text, font, maxSize, props, parent)
	local object = new("TextLabel", { Name = name, BackgroundTransparency = 1, BorderSizePixel = 0, Active = false })
	styleText(object, text, font, maxSize)
	return apply(object, props, parent)
end
local function button(name, text, font, maxSize, props, parent)
	local object = glass(new("TextButton", { Name = name, AutoButtonColor = false }))
	styleText(object, text, font, maxSize)
	new("UISizeConstraint", { Name = "SizeLimit", MinSize = MIN_TARGET }, object)
	return apply(object, props, parent)
end
local function panel(name, titleKey)
	local object = glass(frame(name, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.6, 0.72),
		Visible = false,
		Active = true,
		ZIndex = 20,
	}))
	new("UIScale", { Name = "PopScale", Scale = 1 }, object)
	new("UISizeConstraint", { Name = "SizeLimit", MinSize = Vector2.new(300, 260) }, object)
	label("Title", copy(titleKey), LABELS, 30, {
		Position = UDim2.fromScale(0.04, 0.03),
		Size = UDim2.fromScale(0.6, 0.12),
		TextXAlignment = Enum.TextXAlignment.Left,
	}, object)
	button("CloseButton", copy("ButtonClose"), LABELS, 20, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(0.97, 0.03),
		Size = UDim2.fromScale(0.2, 0.12),
	}, object)
	return object
end

local dropGui = StarterGui.DropGui
local old = dropGui:FindFirstChild("CalibratePanel")
if old then
	old:Destroy()
end

local calibratePanel = panel("CalibratePanel", "TitleCalibrate")
local pad = button("CalibratePad", copy("CalibratePad"), LABELS, 32, {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.48),
	Size = UDim2.fromScale(0.5, 0.4),
}, calibratePanel)
pad:SetAttribute("UiSkipAnim", true)
label("ResultLabel", "", NUMBERS, 22, {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.fromScale(0.5, 0.71),
	Size = UDim2.fromScale(0.8, 0.1),
}, calibratePanel)
button("ApplyButton", copy("ButtonApply"), LABELS, 22, {
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.fromScale(0.5, 0.96),
	Size = UDim2.fromScale(0.3, 0.12),
}, calibratePanel)

calibratePanel.Parent = dropGui
return "CalibratePanel=" .. #calibratePanel:GetDescendants() .. " children=" .. #calibratePanel:GetChildren()
