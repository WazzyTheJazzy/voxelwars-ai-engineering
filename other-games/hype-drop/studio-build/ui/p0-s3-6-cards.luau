assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 0, luau-scripter run 3, UI chunk 6 of 11: the cards (UI Brief A:1090-1096).
-- Replaces DropGui.Hud.PayoutCard, DropBanner, HeadlineBanner, MovingDayCard, BossResultCard,
-- FanMailCard, ToastStack and ShoutBanner by name; all start hidden. Every card carries a UIScale
-- "PopScale" (Motion.Pop in from Ui.PopFromScale). Cards are Active false, so a tap beside their
-- buttons still lands on TapZone. ToastStack holds a RowTemplate (Visible false) that Notify clones.
-- Owners: Notify (PayoutCard, BossResultCard, FanMailCard, ToastStack, ShoutBanner: every Ui_Notify
-- message); Hud (DropBanner, HeadlineBanner, MovingDayCard: the beat-driven moments).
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
local function pop(object)
	new("UIScale", { Name = "PopScale", Scale = 1 }, object)
	return object
end
-- A hidden glass card frame with its PopScale.
local function card(name, props)
	return pop(glass(frame(name, apply({ Visible = false, ZIndex = 10 }, props))))
end

local hud = StarterGui.DropGui.Hud
local OWNED = {
	"PayoutCard",
	"DropBanner",
	"HeadlineBanner",
	"MovingDayCard",
	"BossResultCard",
	"FanMailCard",
	"ToastStack",
	"ShoutBanner",
}
for _, name in OWNED do
	local old = hud:FindFirstChild(name)
	if old then
		old:Destroy()
	end
end
local built = {}

-- PayoutCard: near the Counters (A:1091): "+2,400 👏" then "+36 👥", "PERFECT DROP" on c = 1.
local payout = card("PayoutCard", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.fromScale(0.9, 0.3),
	Size = UDim2.fromScale(0.213, 0.17),
})
new("UISizeConstraint", { Name = "SizeLimit", MaxSize = Vector2.new(250, 90) }, payout)
label("CheersLine", "", NUMBERS, 24, {
	Position = UDim2.fromScale(0.06, 0.05),
	Size = UDim2.fromScale(0.88, 0.36),
	TextXAlignment = Enum.TextXAlignment.Right,
}, payout)
label("FansLine", "", NUMBERS, 20, {
	Position = UDim2.fromScale(0.06, 0.42),
	Size = UDim2.fromScale(0.88, 0.3),
	TextXAlignment = Enum.TextXAlignment.Right,
}, payout)
label("PerfectLine", copy("PerfectDrop"), LABELS, 16, {
	Position = UDim2.fromScale(0.06, 0.74),
	Size = UDim2.fromScale(0.88, 0.22),
	TextXAlignment = Enum.TextXAlignment.Right,
	TextColor3 = Color3.fromHex(Palette.PerfectGold),
	Visible = false,
}, payout)
table.insert(built, payout)

-- DropBanner: "DROP! x3" above the ring (Hud keeps it there).
local dropBanner = pop(glass(label("DropBanner", "", LABELS, 36, {
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.fromScale(0.5, 0.42),
	Size = UDim2.fromScale(0.3, 0.09),
	Visible = false,
	ZIndex = 10,
})))
table.insert(built, dropBanner)

-- HeadlineBanner: "HEADLINE DROP · 6 DJs on beat · everyone x2".
local headlineBanner = pop(glass(label("HeadlineBanner", "", LABELS, 30, {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.fromScale(0.5, 0.33),
	Size = UDim2.fromScale(0.62, 0.08),
	Visible = false,
	ZIndex = 10,
})))
table.insert(built, headlineBanner)

-- MovingDayCard: "CLUB · ×2 👏 · gear up to LV 10 · 3 new gear".
local movingDay = card("MovingDayCard", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.45),
	Size = UDim2.fromScale(0.6, 0.12),
})
label("CardLabel", "", LABELS, 26, {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(0.94, 0.8),
}, movingDay)
table.insert(built, movingDay)

-- BossResultCard: a win shows Copy.BossWinTitle over Copy.BossWin; a loss the BossLost message.
local bossResult = card("BossResultCard", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.45),
	Size = UDim2.fromScale(0.5, 0.24),
	ZIndex = 11,
})
new("UISizeConstraint", { Name = "SizeLimit", MaxSize = Vector2.new(520, 200) }, bossResult)
label("TitleLabel", "", LABELS, 28, {
	Position = UDim2.fromScale(0.05, 0.08),
	Size = UDim2.fromScale(0.9, 0.4),
}, bossResult)
label("DetailLabel", "", NUMBERS, 22, {
	Position = UDim2.fromScale(0.05, 0.52),
	Size = UDim2.fromScale(0.6, 0.38),
	TextXAlignment = Enum.TextXAlignment.Left,
}, bossResult)
button("CloseButton", copy("ButtonOk"), LABELS, 20, {
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.fromScale(0.96, 0.92),
	Size = UDim2.fromScale(0.28, 0.36),
}, bossResult)
table.insert(built, bossResult)

-- FanMailCard: the FanMail message on join.
local fanMail = card("FanMailCard", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.45),
	Size = UDim2.fromScale(0.5, 0.24),
	ZIndex = 11,
})
new("UISizeConstraint", { Name = "SizeLimit", MaxSize = Vector2.new(520, 200) }, fanMail)
label("MailLabel", "", LABELS, 24, {
	Position = UDim2.fromScale(0.05, 0.08),
	Size = UDim2.fromScale(0.9, 0.5),
}, fanMail)
button("CloseButton", copy("ButtonOk"), LABELS, 20, {
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.fromScale(0.5, 0.92),
	Size = UDim2.fromScale(0.3, 0.32),
}, fanMail)
table.insert(built, fanMail)

-- ToastStack: bottom centre, newest at the bottom, at most Ui.ToastMax at once; Notify shows the
-- stack only while it holds a toast.
local toasts = frame("ToastStack", {
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.fromScale(0.5, 0.97),
	Size = UDim2.fromScale(0.46, 0.22),
	Visible = false,
	ZIndex = 12,
})
new("UIListLayout", {
	Name = "Layout",
	FillDirection = Enum.FillDirection.Vertical,
	HorizontalAlignment = Enum.HorizontalAlignment.Center,
	VerticalAlignment = Enum.VerticalAlignment.Bottom,
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0.04, 0),
}, toasts)
local toastTemplate = pop(glass(frame("RowTemplate", {
	Size = UDim2.fromScale(1, 0.3),
	Visible = false,
})))
label("ToastLabel", "", LABELS, 18, {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(0.94, 0.8),
}, toastTemplate)
toastTemplate.Parent = toasts
table.insert(built, toasts)

-- ShoutBanner: another player's moment (ShoutVenue, ShoutBoss).
local shout = card("ShoutBanner", {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.fromScale(0.5, 0.33),
	Size = UDim2.fromScale(0.6, 0.075),
})
label("ShoutLabel", "", LABELS, 24, {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(0.94, 0.8),
}, shout)
table.insert(built, shout)

for _, object in built do
	object.Parent = hud
end

local out = {}
for _, name in OWNED do
	local object = hud:FindFirstChild(name)
	table.insert(out, name .. "=" .. (if object then tostring(#object:GetDescendants()) else "MISSING"))
end
return table.concat(out, " ")
