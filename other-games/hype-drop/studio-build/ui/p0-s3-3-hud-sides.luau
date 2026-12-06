assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 0, luau-scripter run 3, UI chunk 3 of 11: the HUD's columns, boost bar, hologram tag
-- and desktop hint (UI Brief A:1069-1074, A:1085-1086). Replaces DropGui.Hud.LeftColumn, BoostBar,
-- HoloTagButton and DesktopHint by name. All start Visible false (progressive reveal, A:1097-1103;
-- HoloShop shows the tag, Hud the rest). HypeShotButton and CrowdPushButton carry the attribute
-- BoostIndex (their Content.Boosts row).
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
local NO_CAP = Vector2.new(math.huge, math.huge)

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
local function button(name, text, font, maxSize, props, parent, cap)
	local object = glass(new("TextButton", { Name = name, AutoButtonColor = false }))
	styleText(object, text, font, maxSize)
	new("UISizeConstraint", { Name = "SizeLimit", MinSize = MIN_TARGET, MaxSize = cap or NO_CAP }, object)
	return apply(object, props, parent)
end

local hud = StarterGui.DropGui.Hud
local OWNED = { "LeftColumn", "BoostBar", "HoloTagButton", "DesktopHint" }
for _, name in OWNED do
	local old = hud:FindFirstChild(name)
	if old then
		old:Destroy()
	end
end

-- LeftColumn: three 64x60 buttons (UIAspectRatioConstraint 1.07), padding 0.017 of the screen
-- height (0.034 of the column); appears at TutorialStep 3.
local column = frame("LeftColumn", {
	Position = UDim2.fromScale(0.019, 0.308),
	Size = UDim2.fromScale(0.076, 0.5),
	Visible = false,
	ZIndex = 2,
})
new("UIListLayout", {
	Name = "Layout",
	FillDirection = Enum.FillDirection.Vertical,
	HorizontalAlignment = Enum.HorizontalAlignment.Center,
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0.034, 0),
}, column)
for order, entry in { { "StoreButton", "ButtonShop" }, { "VenueButton", "ButtonVenues" }, { "StyleButton", "ButtonStyle" } } do
	local columnButton = button(entry[1], copy(entry[2]), LABELS, 18, {
		Size = UDim2.fromScale(1, 0.3),
		LayoutOrder = order,
	}, column, Vector2.new(76, 71))
	new("UIAspectRatioConstraint", {
		Name = "Aspect",
		AspectRatio = 1.07,
		AspectType = Enum.AspectType.FitWithinMaxSize,
		DominantAxis = Enum.DominantAxis.Width,
	}, columnButton)
end

-- BoostBar: bottom left; hidden at 0 tokens, the buttons disabled in a Gap (Hud).
local boostBar = frame("BoostBar", {
	Position = UDim2.fromScale(0.019, 0.815),
	Size = UDim2.fromScale(0.17, 0.154),
	Visible = false,
	ZIndex = 2,
})
new("UIListLayout", {
	Name = "Layout",
	FillDirection = Enum.FillDirection.Horizontal,
	VerticalAlignment = Enum.VerticalAlignment.Center,
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0.04, 0),
}, boostBar)
for order, name in { "HypeShotButton", "CrowdPushButton" } do
	local row = Content.Boosts[order]
	local boostButton = button(name, row.icon, NUMBERS, 22, {
		Size = UDim2.fromScale(0.47, 1),
		LayoutOrder = order,
	}, boostBar)
	boostButton:SetAttribute("BoostIndex", order)
end

-- HoloTagButton: placed by HoloShop over the hologram (rev 3.1 RB16 clamp); gold stroke when
-- affordable; Visible only while a hologram shows.
local holoTag = button("HoloTagButton", "", LABELS, 20, {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.44),
	Size = UDim2.fromScale(0.25, 0.1),
	Visible = false,
	ZIndex = 5,
}, nil, Vector2.new(300, 52))

-- DesktopHint: a chip under the ring (Hud keeps it there), keyboard or mouse only, first track only.
local hint = label("DesktopHint", copy("DesktopHint"), LABELS, 18, {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.fromScale(0.5, 0.78),
	Size = UDim2.fromScale(0.3, 0.06),
	Visible = false,
	ZIndex = 3,
})
glass(hint)

for _, object in { column, boostBar, holoTag, hint } do
	object.Parent = hud
end

local out = {}
for _, name in OWNED do
	local object = hud:FindFirstChild(name)
	table.insert(out, name .. "=" .. (if object then tostring(#object:GetDescendants()) else "MISSING"))
end
return table.concat(out, " ")
