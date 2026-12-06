assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 0, luau-scripter run 3, UI chunk 10 of 11: the Settings panel (UI Brief
-- A:1127-1133). Replaces DropGui.SettingsPanel by name. SettingsPanel.List holds one row per control
-- (LayoutOrder in this order): ReducedMotionRow (ReducedMotionButtons: Auto / Off / On),
-- CameraKickRow (CameraKickToggle), MusicRow (MusicDown, MusicLabel, MusicUp), SfxRow (SfxDown,
-- SfxLabel, SfxUp), BeatHelperRow (BeatHelperToggle), EffectsRow (EffectsButtons: Auto / Low / Mid /
-- High), OffsetRow (OffsetDown, OffsetLabel, OffsetUp), CalibrateRow (CalibrateButton), BeatClickRow
-- (BeatClickToggle), LineupRow (LineupButton, held for the wide shot) and InviteRow (InviteButton;
-- Visible false until CanSendGameInviteAsync says yes). Every setting row carries the attribute
-- SettingKey (its Content.Settings key); every option button the attribute Value (the setting value
-- it selects). Each row label is a TextLabel named Label. No TextBox anywhere. Panel as chunk 7.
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
local ROW_ASPECT = 7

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

local dropGui = StarterGui.DropGui
local old = dropGui:FindFirstChild("SettingsPanel")
if old then
	old:Destroy()
end

local settingsPanel = panel("SettingsPanel", "TitleSettings")
local rows = list(settingsPanel)
local order = 0

-- One row: a 7:1 transparent frame with its Label on the left; controls go at x 0.4..0.98.
local function row(name, labelKey, settingKey)
	order += 1
	local object = frame(name, { Size = UDim2.fromScale(1, 0), LayoutOrder = order }, rows)
	new("UIAspectRatioConstraint", {
		Name = "Aspect",
		AspectRatio = ROW_ASPECT,
		AspectType = Enum.AspectType.ScaleWithParentSize,
		DominantAxis = Enum.DominantAxis.Width,
	}, object)
	label("Label", copy(labelKey), LABELS, 20, {
		Position = UDim2.fromScale(0.02, 0.1),
		Size = UDim2.fromScale(0.36, 0.8),
		TextXAlignment = Enum.TextXAlignment.Left,
	}, object)
	if settingKey then
		assert(Content.SettingByKey[settingKey], "Content.Settings has no row " .. settingKey)
		object:SetAttribute("SettingKey", settingKey)
	end
	return object
end
-- A segmented choice: one button per option, each with the attribute Value.
local function choices(parent, name, options)
	local group = frame(name, { Position = UDim2.fromScale(0.4, 0.1), Size = UDim2.fromScale(0.58, 0.8) }, parent)
	new("UIListLayout", {
		Name = "Layout",
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0.02, 0),
	}, group)
	local width = (1 - 0.02 * (#options - 1)) / #options
	for index, option in options do
		local choice = button(option[1], copy(option[2]), LABELS, 18, {
			Size = UDim2.fromScale(width, 1),
			LayoutOrder = index,
		}, group)
		choice:SetAttribute("Value", option[3])
	end
	return group
end
-- A down / value / up stepper.
local function stepper(parent, prefix)
	button(prefix .. "Down", copy("StepDown"), NUMBERS, 22, {
		Position = UDim2.fromScale(0.4, 0.1),
		Size = UDim2.fromScale(0.16, 0.8),
	}, parent)
	label(prefix .. "Label", "", NUMBERS, 20, {
		Position = UDim2.fromScale(0.58, 0.1),
		Size = UDim2.fromScale(0.2, 0.8),
	}, parent)
	button(prefix .. "Up", copy("StepUp"), NUMBERS, 22, {
		Position = UDim2.fromScale(0.8, 0.1),
		Size = UDim2.fromScale(0.16, 0.8),
	}, parent)
end
local function toggle(parent, name, textKey)
	return button(name, copy(textKey), LABELS, 18, {
		Position = UDim2.fromScale(0.4, 0.1),
		Size = UDim2.fromScale(0.3, 0.8),
	}, parent)
end

choices(row("ReducedMotionRow", "SetReducedMotion", "reducedMotion"), "ReducedMotionButtons", {
	{ "Auto", "OptAuto", 0 },
	{ "Off", "OptOff", 1 },
	{ "On", "OptOn", 2 },
})
toggle(row("CameraKickRow", "SetCameraKick", "cameraKick"), "CameraKickToggle", "OptOn")
stepper(row("MusicRow", "SetMusic", "musicVolume"), "Music")
stepper(row("SfxRow", "SetSfx", "sfxVolume"), "Sfx")
toggle(row("BeatHelperRow", "SetBeatHelper", "beatHelper"), "BeatHelperToggle", "OptOn")
choices(row("EffectsRow", "SetEffects", "effects"), "EffectsButtons", {
	{ "Auto", "OptAuto", 1 },
	{ "Low", "OptLow", 2 },
	{ "Mid", "OptMid", 3 },
	{ "High", "OptHigh", 4 },
})
stepper(row("OffsetRow", "SetOffset", "audioOffset"), "Offset")
button("CalibrateButton", copy("ButtonCalibrate"), LABELS, 18, {
	Position = UDim2.fromScale(0.4, 0.1),
	Size = UDim2.fromScale(0.58, 0.8),
}, row("CalibrateRow", "SetCalibrate", nil))
toggle(row("BeatClickRow", "SetBeatClick", "beatClick"), "BeatClickToggle", "OptOff")
toggle(row("LineupRow", "SetLineup", nil), "LineupButton", "ButtonLineup")
local inviteRow = row("InviteRow", "SetInvite", nil)
inviteRow.Visible = false
toggle(inviteRow, "InviteButton", "ButtonInvite")

settingsPanel.Parent = dropGui
local names = {}
for _, child in rows:GetChildren() do
	if child:IsA("Frame") then
		table.insert(names, child.LayoutOrder .. ":" .. child.Name)
	end
end
table.sort(names)
return "SettingsPanel=" .. #settingsPanel:GetDescendants() .. " rows=" .. #names .. " " .. table.concat(names, " ")
