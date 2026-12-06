assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 0, luau-scripter run 3, UI chunk 8 of 11: the Venue panel (UI Brief A:1118-1124).
-- Replaces DropGui.VenuePanel by name. Its pieces sit directly under the panel (computer-player
-- clicks DropGui.VenuePanel.BookButton and .CloseButton): CurrentLabel, NextLabel, FansBar (Fill,
-- FansLabel), GearChecklist (a RowTemplate cell: Icon ViewportFrame + CheckLabel "✓", rev 3 A1 #12),
-- UnlockList (a RowTemplate line per unlock), KeepNote (Copy.VenueKeep) and BookButton (Panels
-- enables it when VenueReady). Panel conventions as chunk 7.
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

local dropGui = StarterGui.DropGui
local old = dropGui:FindFirstChild("VenuePanel")
if old then
	old:Destroy()
end

local venuePanel = panel("VenuePanel", "TitleVenues")
label("CurrentLabel", "", LABELS, 18, {
	Position = UDim2.fromScale(0.04, 0.17),
	Size = UDim2.fromScale(0.92, 0.09),
	TextXAlignment = Enum.TextXAlignment.Left,
}, venuePanel)
label("NextLabel", "", LABELS, 24, {
	Position = UDim2.fromScale(0.04, 0.27),
	Size = UDim2.fromScale(0.92, 0.1),
	TextXAlignment = Enum.TextXAlignment.Left,
}, venuePanel)

-- FansBar: Fans / the next venue's fansRequired.
local fansBar = corner(frame("FansBar", {
	Position = UDim2.fromScale(0.04, 0.39),
	Size = UDim2.fromScale(0.92, 0.07),
	BackgroundTransparency = 0,
	BackgroundColor3 = hex("NightInk"),
}, venuePanel))
corner(frame("Fill", {
	Size = UDim2.fromScale(0, 1),
	BackgroundTransparency = 0,
	BackgroundColor3 = hex("LaserCyan"),
}, fansBar))
label("FansLabel", "", NUMBERS, 16, {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(0.96, 0.9),
	ZIndex = 2,
}, fansBar)

-- GearChecklist: one square cell per unlocked gear row, ✓ when on stage.
local checklist = frame("GearChecklist", {
	Position = UDim2.fromScale(0.04, 0.49),
	Size = UDim2.fromScale(0.92, 0.12),
}, venuePanel)
new("UIListLayout", {
	Name = "Layout",
	FillDirection = Enum.FillDirection.Horizontal,
	VerticalAlignment = Enum.VerticalAlignment.Center,
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0.01, 0),
}, checklist)
local cell = glass(frame("RowTemplate", {
	Size = UDim2.fromScale(1, 1),
	SizeConstraint = Enum.SizeConstraint.RelativeYY,
	Visible = false,
}))
new("ViewportFrame", {
	Name = "Icon",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Active = false,
}, cell)
label("CheckLabel", copy("CheckMark"), LABELS, 18, {
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.fromScale(1, 1),
	Size = UDim2.fromScale(0.55, 0.55),
	TextColor3 = hex("PerfectGold"),
	Visible = false,
	ZIndex = 2,
}, cell)
cell.Parent = checklist

-- UnlockList: "×2 👏", "Gear up to LV 10", "New: ...", "Crowd: 60" (Copy.VenueMult, VenueCap,
-- the next row's newGearText, VenueCrowd).
local unlocks = frame("UnlockList", {
	Position = UDim2.fromScale(0.04, 0.63),
	Size = UDim2.fromScale(0.6, 0.25),
}, venuePanel)
new("UIListLayout", {
	Name = "Layout",
	FillDirection = Enum.FillDirection.Vertical,
	SortOrder = Enum.SortOrder.LayoutOrder,
}, unlocks)
label("RowTemplate", "", LABELS, 16, {
	Size = UDim2.fromScale(1, 0.25),
	TextXAlignment = Enum.TextXAlignment.Left,
	Visible = false,
}, unlocks)

label("KeepNote", copy("VenueKeep"), LABELS, 14, {
	Position = UDim2.fromScale(0.04, 0.9),
	Size = UDim2.fromScale(0.6, 0.07),
	TextXAlignment = Enum.TextXAlignment.Left,
}, venuePanel)
button("BookButton", copy("ButtonBook"), LABELS, 24, {
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.fromScale(0.96, 0.96),
	Size = UDim2.fromScale(0.3, 0.16),
}, venuePanel)

venuePanel.Parent = dropGui
return "VenuePanel=" .. #venuePanel:GetDescendants() .. " children=" .. #venuePanel:GetChildren()
