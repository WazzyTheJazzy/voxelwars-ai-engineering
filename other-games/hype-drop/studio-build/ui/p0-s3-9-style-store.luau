assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 0, luau-scripter run 3, UI chunk 9 of 11: the Style and Store panels (UI Brief
-- A:1125-1126). Replaces DropGui.StylePanel and StorePanel by name. StylePanel.List.RowTemplate
-- (cloned as Row_<glow id>): Swatch, NameLabel, LockLabel ("🏆 1", "Day 3", "Festival", "VIP"),
-- SelectButton. StorePanel.List.RowTemplate (cloned as Row_<product key>): NameLabel, BlurbLabel
-- (exactly what it gives), PriceLabel (Price_<Key>), BuyButton ("Owned ✓" when owned); EmptyLabel
-- shows while no row has a real id (pricing gate). No timers, no odds, nothing random: Close is as
-- visible as Buy. Panel conventions as chunk 7.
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
for _, name in { "StylePanel", "StorePanel" } do
	local old = dropGui:FindFirstChild(name)
	if old then
		old:Destroy()
	end
end

-- StylePanel: one row per Content.Glows row (picked from the list, never typed).
local stylePanel = panel("StylePanel", "TitleStyle")
local styleRow = rowTemplate(7, list(stylePanel))
local swatch = corner(frame("Swatch", {
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.fromScale(0.02, 0.5),
	Size = UDim2.fromScale(0.7, 0.7),
	SizeConstraint = Enum.SizeConstraint.RelativeYY,
	BackgroundTransparency = 0,
	BackgroundColor3 = hex("AuraMagenta"),
}, styleRow), UDim.new(0.5, 0))
new("UIStroke", {
	Name = "Stroke",
	Color = hex("ChromeWhite"),
	Thickness = Ui.GlassStrokeThickness,
	ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
}, swatch)
label("NameLabel", "", LABELS, 20, {
	Position = UDim2.fromScale(0.16, 0.1),
	Size = UDim2.fromScale(0.45, 0.8),
	TextXAlignment = Enum.TextXAlignment.Left,
}, styleRow)
label("LockLabel", "", LABELS, 16, {
	Position = UDim2.fromScale(0.62, 0.1),
	Size = UDim2.fromScale(0.14, 0.8),
	Visible = false,
}, styleRow)
button("SelectButton", copy("ButtonSelect"), LABELS, 18, {
	Position = UDim2.fromScale(0.77, 0.12),
	Size = UDim2.fromScale(0.21, 0.76),
}, styleRow)

-- StorePanel: one row per Products row with a real id (none until the pricing gate closes).
local storePanel = panel("StorePanel", "TitleShop")
local storeRow = rowTemplate(4, list(storePanel))
label("NameLabel", "", LABELS, 22, {
	Position = UDim2.fromScale(0.03, 0.06),
	Size = UDim2.fromScale(0.6, 0.32),
	TextXAlignment = Enum.TextXAlignment.Left,
}, storeRow)
label("BlurbLabel", "", LABELS, 16, {
	Position = UDim2.fromScale(0.03, 0.4),
	Size = UDim2.fromScale(0.66, 0.54),
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
}, storeRow)
label("PriceLabel", "", NUMBERS, 20, {
	Position = UDim2.fromScale(0.71, 0.06),
	Size = UDim2.fromScale(0.26, 0.32),
}, storeRow)
button("BuyButton", copy("ButtonBuy"), LABELS, 20, {
	Position = UDim2.fromScale(0.71, 0.44),
	Size = UDim2.fromScale(0.26, 0.5),
}, storeRow)
label("EmptyLabel", copy("StoreEmpty"), LABELS, 22, {
	Position = UDim2.fromScale(0.06, 0.42),
	Size = UDim2.fromScale(0.88, 0.2),
	Visible = false,
}, storePanel)

stylePanel.Parent = dropGui
storePanel.Parent = dropGui
return "StylePanel=" .. #stylePanel:GetDescendants() .. " StorePanel=" .. #storePanel:GetDescendants()
