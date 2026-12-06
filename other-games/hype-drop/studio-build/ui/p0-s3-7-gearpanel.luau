assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 0, luau-scripter run 3, UI chunk 7 of 11: the Gear panel (UI Brief A:1112-1117).
-- Replaces DropGui.GearPanel by name. Every panel: glass, centred, anchor 0.5, Size 0.6x0.72, MinSize
-- 300x260, Title, CloseButton, PopScale (Motion.Settle in, Motion.Leave out), Active (a tap on an
-- open panel never counts as a beat), Visible false. GearPanel.List is a ScrollingFrame whose
-- RowTemplate (Visible false) Panels clones once per Content.Gear row as Row_<id> (computer-player
-- clicks GearPanel.List.Row_lightbars.BuyButton). Rows keep a 5.5:1 shape (UIAspectRatioConstraint).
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
local LIST_GAP_PX = 6
local SCROLL_BAR_PX = 6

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
-- A panel (A:1112) with its Title and CloseButton.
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
-- The panel's List: a vertical ScrollingFrame that grows with its rows.
local function list(parent)
	local scroller = new("ScrollingFrame", {
		Name = "List",
		Position = UDim2.fromScale(0.03, 0.18),
		Size = UDim2.fromScale(0.94, 0.79),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.fromScale(0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = SCROLL_BAR_PX,
		ScrollBarImageColor3 = hex("Ultraviolet"),
	}, parent)
	new("UIListLayout", {
		Name = "Layout",
		FillDirection = Enum.FillDirection.Vertical,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, LIST_GAP_PX),
	}, scroller)
	return scroller
end
-- A row prototype: full width, a fixed shape, hidden.
local function rowTemplate(aspect, parent)
	local row = glass(frame("RowTemplate", { Size = UDim2.fromScale(1, 0), Visible = false }))
	new("UIAspectRatioConstraint", {
		Name = "Aspect",
		AspectRatio = aspect,
		AspectType = Enum.AspectType.ScaleWithParentSize,
		DominantAxis = Enum.DominantAxis.Width,
	}, row)
	row.Parent = parent
	return row
end

local dropGui = StarterGui.DropGui
local old = dropGui:FindFirstChild("GearPanel")
if old then
	old:Destroy()
end

local gearPanel = panel("GearPanel", "TitleGear")
local row = rowTemplate(5.5, list(gearPanel))
new("ViewportFrame", {
	Name = "Icon",
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.fromScale(0.01, 0.5),
	Size = UDim2.fromScale(0.84, 0.84),
	SizeConstraint = Enum.SizeConstraint.RelativeYY,
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Active = false,
}, row)
label("NameLabel", "", LABELS, 20, {
	Position = UDim2.fromScale(0.17, 0.06),
	Size = UDim2.fromScale(0.33, 0.42),
	TextXAlignment = Enum.TextXAlignment.Left,
}, row)
label("EffectLabel", "", LABELS, 16, {
	Position = UDim2.fromScale(0.17, 0.52),
	Size = UDim2.fromScale(0.33, 0.4),
	TextXAlignment = Enum.TextXAlignment.Left,
}, row)
label("LevelLabel", "", NUMBERS, 16, {
	Position = UDim2.fromScale(0.52, 0.06),
	Size = UDim2.fromScale(0.19, 0.42),
}, row)
local levelBar = corner(frame("LevelBar", {
	Position = UDim2.fromScale(0.52, 0.6),
	Size = UDim2.fromScale(0.19, 0.14),
	BackgroundTransparency = 0,
	BackgroundColor3 = hex("NightInk"),
}, row))
corner(frame("Fill", {
	Size = UDim2.fromScale(0, 1),
	BackgroundTransparency = 0,
	BackgroundColor3 = hex("Ultraviolet"),
}, levelBar))
label("StatusLabel", "", LABELS, 14, {
	Position = UDim2.fromScale(0.52, 0.52),
	Size = UDim2.fromScale(0.19, 0.42),
	Visible = false,
}, row)
label("CostLabel", "", NUMBERS, 16, {
	Position = UDim2.fromScale(0.73, 0.06),
	Size = UDim2.fromScale(0.26, 0.34),
}, row)
button("BuyButton", copy("ButtonAdd"), LABELS, 18, {
	Position = UDim2.fromScale(0.73, 0.42),
	Size = UDim2.fromScale(0.26, 0.52),
}, row)

gearPanel.Parent = dropGui
return "GearPanel=" .. #gearPanel:GetDescendants() .. " RowTemplate=" .. #row:GetDescendants()
