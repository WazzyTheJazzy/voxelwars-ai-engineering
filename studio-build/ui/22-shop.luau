-- 22-shop.luau (VoxelWars cartoon UI round, look slice, experience-designer, 2026-11-02).
-- Replay chunk for execute_luau (datamodel_type "Edit"). Idempotent: destroys and rebuilds HubPanels.ShopPanel.
-- Spec: reports/v1/experience-designer-ui-art.md section 4. Instances only, no scripts.
-- Name contract (MetaUI): TitleBar.CloseButton, TitleBar.WalletPills.{Gold,Gems}.Amount, PackCard_<key>.{Amount,BuyButton,Icon},
-- FeaturedCard.{Icon,ItemName,Rarity,Slot,EndsIn,BuyButton}, Footer. Cards' fields are direct children; button text is in Label.
-- StarterPackRow, PassesTitle, PassRow and both PassCards stay hidden until a real id and live price exist.
assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704)
local UIKit = require(game.StarterPlayer.StarterPlayerScripts.Controllers.UIKit)
local Theme = UIKit.ReloadTheme()

local gui = game:GetService("StarterGui"):FindFirstChild("HubPanels")
assert(gui, "missing HubPanels")
assert(game:GetService("ServerStorage"):FindFirstChild("UIBackup_Pixel"), "run ui/21-backup.luau first")

local TITLE_BAR_PX = 56
local LINE_PX = Theme.Strokes.Border.Header
local BODY_TOP_PX = TITLE_BAR_PX + LINE_PX
local BUTTON_PX = Theme.Kit.TouchMin
local RYY = Enum.SizeConstraint.RelativeYY
local RXX = Enum.SizeConstraint.RelativeXX

-- The kit keeps a button's Label centred at this share of its width while it has an icon (SetPrice owns
-- the Label). Moving the Icon up beside that centre makes the pair read as one centred price.
local PRICE_LABEL_CENTRE = (Theme.Kit.Price.LabelInsetWithIcon + 1 - Theme.Kit.Price.LabelInset) / 2
local PRICE_FACE_MIDDLE = (1 - Theme.Kit.Price.LipLight) / 2
local PRICE_ICON_GAP_PX = 28 -- half of "1,000" at 22 px plus a sliver
local PRICE_TEXT_MAX = 22

local function make(class: string, props: { [string]: any }, parent: Instance?): any
	local inst = Instance.new(class)
	for key, value in props do
		(inst :: any)[key] = value
	end
	if parent then
		inst.Parent = parent
	end
	return inst
end

local function corner(parent: Instance, radius: number)
	make("UICorner", { CornerRadius = UDim.new(0, radius) }, parent)
end

local function border(parent: Instance, thickness: number)
	make("UIStroke", {
		Name = "Border",
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Color = Theme.Colors.Border,
		LineJoinMode = Enum.LineJoinMode.Round,
		Thickness = thickness,
	}, parent)
end

local function paint(parent: GuiObject, key: string)
	parent.BackgroundColor3 = Theme.Colors.GradientBase
	make("UIGradient", { Color = Theme.Gradients[key], Rotation = Theme.GradientRotation.Default }, parent)
end

-- Height follows width inside the scroller. ScaleWithParentSize collapses under an AutomaticSize row;
-- FitWithinMaxSize with a tall declared height does not.
local CARD_MAX_PX = 500
local function aspect(card: GuiObject, ratio: number)
	make("UIAspectRatioConstraint", {
		AspectRatio = ratio,
		AspectType = Enum.AspectType.FitWithinMaxSize,
		DominantAxis = Enum.DominantAxis.Width,
	}, card)
end

local function icon(parent: Instance, name: string, key: string, props: { [string]: any })
	local image = make("ImageLabel", { Name = name, BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit })
	for k, v in props do
		image[k] = v
	end
	image.Parent = parent
	UIKit.SetIcon(image, key)
	return image
end

local function priceButton(parent: Instance, amount: string, iconKey: string, props: { [string]: any })
	local merged: { [string]: any } = { Name = "BuyButton", Amount = amount, IconKey = iconKey }
	for k, v in props do
		merged[k] = v
	end
	local button = UIKit.PriceButton(parent, merged)
	button.Label.UITextSizeConstraint.MaxTextSize = PRICE_TEXT_MAX
	local image = button.Icon
	image.AnchorPoint = Vector2.new(1, 0.5)
	image.Position = UDim2.new(PRICE_LABEL_CENTRE, -PRICE_ICON_GAP_PX, PRICE_FACE_MIDDLE, 0)
	return button
end

local function text(parent: Instance, name: string, value: string, props: { [string]: any })
	local merged: { [string]: any } = { Name = name, Text = value, ZIndex = 2 }
	for k, v in props do
		merged[k] = v
	end
	return UIKit.ThickText(parent, merged)
end

local function well(parent: Instance, name: string, props: { [string]: any })
	local frame = make("Frame", { Name = name, BorderSizePixel = 0, SizeConstraint = RYY, ZIndex = 1 })
	for k, v in props do
		frame[k] = v
	end
	paint(frame, "Well")
	corner(frame, Theme.Corners.Well)
	border(frame, Theme.Strokes.Border.Well)
	frame.Parent = parent
	return frame
end

local old = gui:FindFirstChild("ShopPanel")
if old then
	old:Destroy()
end

local panel = make("Frame", {
	Name = "ShopPanel",
	AnchorPoint = Vector2.new(0.5, 0.5),
	BorderSizePixel = 0,
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(0.9005, 0.958),
	Visible = false,
	ZIndex = 2,
})
paint(panel, "Body")
corner(panel, Theme.Corners.Panel)
border(panel, Theme.Strokes.Border.Panel)
make("UISizeConstraint", { MinSize = Vector2.new(600, 300), MaxSize = Vector2.new(900, 560) }, panel)
UIKit.Overlays(panel, "PanelBody", Theme.Corners.Panel)

-- Title bar ------------------------------------------------------------------------------------------
-- UICorner does not clip children, so the bar carries the panel's radius itself. That also rounds its
-- lower corners; TitleBarFill sits behind them and repeats the bar's bottom bands to square them off.
local rows = Theme.GradientRows.HeaderBlue
local face = 1 - Theme.Kit.Header.LipLight - Theme.Kit.Header.LipDark
local radius = Theme.Corners.Panel
local fillTop = (TITLE_BAR_PX - radius) / TITLE_BAR_PX
local toBottom = (fillTop - face / 2) / (face / 2)
local lightStart = (face * TITLE_BAR_PX - (TITLE_BAR_PX - radius)) / radius
local darkStart = ((face + Theme.Kit.Header.LipLight) * TITLE_BAR_PX - (TITLE_BAR_PX - radius)) / radius
local edge = Theme.Kit.LipEdge
local fill = make("Frame", {
	Name = "TitleBarFill",
	BackgroundColor3 = Theme.Colors.GradientBase,
	BorderSizePixel = 0,
	Position = UDim2.fromOffset(0, TITLE_BAR_PX - radius),
	Size = UDim2.new(1, 0, 0, radius),
	ZIndex = 2,
}, panel)
make("UIGradient", {
	Rotation = Theme.GradientRotation.Default,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, rows.Mid:Lerp(rows.Bottom, toBottom)),
		ColorSequenceKeypoint.new(lightStart - edge, rows.Bottom),
		ColorSequenceKeypoint.new(lightStart, rows.LipLight),
		ColorSequenceKeypoint.new(darkStart - edge, rows.LipLight),
		ColorSequenceKeypoint.new(darkStart, rows.LipDark),
		ColorSequenceKeypoint.new(1, rows.LipDark),
	}),
}, fill)

local bar = UIKit.StudHeader(nil, {
	IconKey = "Shop",
	Title = "Shop",
	TitleProps = { Size = UDim2.fromScale(0.28, Theme.Kit.Header.TitleHeight) },
	ZIndex = 3,
})
bar:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(0, radius)
bar.Border:Destroy() -- a stroke would follow the rounded lower corners; HeaderLine draws the line instead
for _, name in { "StudOverlay", "GlossStripe" } do
	local overlay = bar:FindFirstChild(name)
	if overlay then
		local round = overlay:FindFirstChildOfClass("UICorner")
		if round then
			round.CornerRadius = UDim.new(0, radius)
		else
			corner(overlay, radius)
		end
	end
end
make("Frame", {
	Name = "HeaderLine",
	BackgroundColor3 = Theme.Colors.Border,
	BorderSizePixel = 0,
	Position = UDim2.fromOffset(0, TITLE_BAR_PX),
	Size = UDim2.new(1, 0, 0, LINE_PX),
	ZIndex = 3,
}, panel)

local pills = make("Frame", {
	Name = "WalletPills",
	AnchorPoint = Vector2.new(1, 0.5),
	BackgroundTransparency = 1,
	Position = UDim2.new(1, -60, 0, 24),
	Size = UDim2.fromOffset(230, 34),
	ZIndex = 2,
}, bar)
for index, row in { { "Gold", "Gold", "187" }, { "Gems", "Gems", "20" } } do
	local pill = make("Frame", {
		Name = row[1],
		BackgroundColor3 = Theme.Colors.Pill,
		BorderSizePixel = 0,
		Position = UDim2.fromScale((index - 1) * 0.52, 0),
		Size = UDim2.fromScale(0.48, 1),
	}, pills)
	make("UICorner", { CornerRadius = UDim.new(Theme.Corners.PillScale, 0) }, pill)
	border(pill, Theme.Strokes.Border.Pill)
	icon(pill, "Icon", row[2], { Position = UDim2.fromOffset(2, 1), Size = UDim2.fromOffset(32, 32), ZIndex = 2 })
	text(pill, "Amount", row[3], {
		Position = UDim2.fromOffset(34, 3),
		Size = UDim2.new(1, -42, 1, -6),
		SizeTier = "Small",
		TextXAlignment = Enum.TextXAlignment.Right,
	})
end
UIKit.CloseX(bar, { ZIndex = 3 })
bar.Parent = panel

-- Body and scroller ----------------------------------------------------------------------------------
local body = make("Frame", {
	Name = "Body",
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(0, BODY_TOP_PX),
	Size = UDim2.new(1, 0, 1, -BODY_TOP_PX),
	ZIndex = 1,
}, panel)
local scroll = make("ScrollingFrame", {
	Name = "Scroll",
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	CanvasSize = UDim2.new(),
	ScrollBarImageColor3 = Theme.Colors.TextWhite,
	ScrollBarImageTransparency = 0.4,
	ScrollBarThickness = 6,
	ScrollingDirection = Enum.ScrollingDirection.Y,
	-- Pulled in from the panel's rounded lower corners, so a scrolled card or the bar cannot poke past them.
	Size = UDim2.new(1, -2, 1, -6),
}, body)
make("UIPadding", {
	PaddingBottom = UDim.new(0, 10),
	PaddingLeft = UDim.new(0, 10),
	PaddingRight = UDim.new(0, 14),
	PaddingTop = UDim.new(0, 8),
}, scroll)
make("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, scroll)

local function sectionTitle(name: string, value: string, order: number, visible: boolean)
	return text(scroll, name, value, {
		FontKey = "Title",
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, 24),
		SizeTier = "Body",
		TextXAlignment = Enum.TextXAlignment.Left,
		Visible = visible,
		ZIndex = 1,
	})
end

local function cardRow(name: string, order: number, visible: boolean)
	local row = make("Frame", {
		Name = name,
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, 0),
		Visible = visible,
	}, scroll)
	make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, row)
	return row
end

-- Starter Pack (hidden until Aiden's OK) ---------------------------------------------------------------
local starter = UIKit.Card(scroll, {
	Name = "StarterPackRow",
	GradientKey = "CardStarter",
	LayoutOrder = 1,
	Size = UDim2.new(1, 0, 0, CARD_MAX_PX),
	Surface = "CardHalftone",
	Visible = false,
})
aspect(starter, 8)
for index, row in { { "Icon", "Gems" }, { "Icon2", "Slot_Cape" }, { "Icon3", "Slot_Title" } } do
	local x = 0.012 + (index - 1) * 0.098
	well(starter, "Well" .. index, {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(x, 0.5),
		Size = UDim2.fromScale(0.72, 0.72),
	})
	icon(starter, row[1], row[2], {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(x + 0.36 / 8, 0.5), -- the well's centre: half its height, as a share of the width (aspect 8)
		Size = UDim2.fromScale(0.58, 0.58),
		SizeConstraint = RYY,
		ZIndex = 2,
	})
end
text(starter, "Title", "Starter Pack", {
	FontKey = "Title",
	Position = UDim2.fromScale(0.31, 0.1),
	Size = UDim2.fromScale(0.42, 0.38),
	SizeTier = "Title",
	TextXAlignment = Enum.TextXAlignment.Left,
})
text(starter, "Description", "150 Gems, a cape and a title. One per account.", {
	Position = UDim2.fromScale(0.31, 0.5),
	Size = UDim2.fromScale(0.42, 0.42),
	SizeTier = "Small",
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
})
priceButton(starter, "99", "Robux", {
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.fromScale(0.985, 0.5),
	Size = UDim2.fromScale(0.235, 0.6),
	ZIndex = 3,
})

-- Gamepasses (hidden until Aiden's OK) -----------------------------------------------------------------
sectionTitle("PassesTitle", "Gamepasses", 2, false)
local passes = cardRow("PassRow", 3, false)
for index, row in {
	{ "PassCard_VIP", "CardVIP", "VIP", "VIP", "VIP tag and +10% match XP", "199" },
	{ "PassCard_Gold2x", "CardGold2x", "Gold", "2x Gold", "Doubles the gold you earn in matches", "299" },
} do
	local card = UIKit.Card(passes, {
		Name = row[1],
		GhostIconKey = row[3],
		GradientKey = row[2],
		LayoutOrder = index,
		RayProps = {
			Position = UDim2.fromScale(0.18, 0.5),
			Size = UDim2.fromScale(1.2, 1.2),
			SizeConstraint = RYY,
		},
		Rays = true,
		Size = UDim2.new(0.5, -4, 0, CARD_MAX_PX),
		Surface = false,
		Visible = false,
	})
	aspect(card, 2.75)
	icon(card, "Icon", row[3], {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0.03, 0.5),
		Size = UDim2.fromScale(0.72, 0.72),
		SizeConstraint = RYY,
		ZIndex = 2,
	})
	text(card, "Title", row[4], {
		FontKey = "Title",
		Position = UDim2.fromScale(0.33, 0.05),
		Size = UDim2.fromScale(0.64, 0.27),
		SizeTier = "Title",
	})
	text(card, "Description", row[5], {
		Position = UDim2.fromScale(0.33, 0.33),
		Size = UDim2.fromScale(0.64, 0.28),
		SizeTier = "Small",
	})
	priceButton(card, row[6], "Robux", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromScale(0.65, 0.95),
		Size = UDim2.new(0.42, 0, 0, BUTTON_PX),
		ZIndex = 3,
	})
end

-- Gems -------------------------------------------------------------------------------------------------
sectionTitle("GemsTitle", "Gems", 4, true)
local gems = cardRow("GemRow", 5, true)
for index, row in {
	{ "GemPouch", "Gem Handful\n55 Gems", "49" },
	{ "GemSack", "Gem Pouch\n115 Gems", "99" },
	{ "GemChest", "Gem Sack\n240 Gems", "199" },
	{ "GemVault", "Gem Vault\n500 Gems", "399" },
} do
	local card = UIKit.Card(gems, {
		Name = "PackCard_" .. row[1],
		GradientKey = "CardGems",
		LayoutOrder = index,
		RayProps = { Position = UDim2.fromScale(0.5, 0.51), SizeConstraint = RXX },
		Rays = true,
		Size = UDim2.new(0.25, -6, 0, CARD_MAX_PX),
		Surface = "CardStudded",
	})
	card:SetAttribute("PackKey", row[1])
	aspect(card, 0.98)
	text(card, "Amount", row[2], {
		Position = UDim2.fromScale(0.02, 0.015),
		Size = UDim2.fromScale(0.96, 0.27),
		SizeTier = "Small",
	})
	icon(card, "Icon", "Pack_" .. row[1], {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.51),
		Size = UDim2.fromScale(0.4, 0.4),
		SizeConstraint = RXX,
		ZIndex = 2,
	})
	priceButton(card, row[3], "Robux", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromScale(0.5, 0.97),
		Size = UDim2.new(0.92, 0, 0, BUTTON_PX),
		ZIndex = 3,
	})
end

-- Item of the week -------------------------------------------------------------------------------------
sectionTitle("FeaturedTitle", "Item of the week", 6, true)
local featured = UIKit.Card(scroll, {
	Name = "FeaturedCard",
	GradientKey = "CardFeatured",
	LayoutOrder = 7,
	Size = UDim2.new(1, 0, 0, CARD_MAX_PX),
	Surface = "CardHalftone",
})
aspect(featured, 6.6)
well(featured, "IconWell", {
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.fromScale(0.015, 0.5),
	Size = UDim2.fromScale(0.8, 0.8),
})
-- Icon stays a direct child (MetaUI: feat:FindFirstChild("Icon")), so it sits on the well, not in it.
icon(featured, "Icon", "Cos_Cape_Autumn", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.015 + 0.4 / 6.6, 0.5), -- the well's centre (aspect 6.6)
	Size = UDim2.fromScale(0.64, 0.64),
	SizeConstraint = RYY,
	ZIndex = 2,
})
text(featured, "ItemName", "Autumn Cape", {
	FontKey = "Title",
	Position = UDim2.fromScale(0.17, 0.1),
	Size = UDim2.fromScale(0.46, 0.34),
	SizeTier = "Title",
	TextXAlignment = Enum.TextXAlignment.Left,
})
text(featured, "Rarity", "Uncommon", {
	GradientKey = "Uncommon",
	Position = UDim2.fromScale(0.17, 0.52),
	Size = UDim2.fromScale(0.15, 0.3),
	SizeTier = "Small",
	TextXAlignment = Enum.TextXAlignment.Left,
})
text(featured, "Slot", "Cape", {
	Position = UDim2.fromScale(0.34, 0.52),
	Size = UDim2.fromScale(0.2, 0.3),
	SizeTier = "Small",
	TextXAlignment = Enum.TextXAlignment.Left,
})
text(featured, "EndsIn", "New item in 3d", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.fromScale(0.985, 0.08),
	Size = UDim2.fromScale(0.26, 0.26),
	SizeTier = "Small",
})
priceButton(featured, "900", "Gold", {
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.fromScale(0.985, 0.93),
	Size = UDim2.new(0.26, 0, 0, BUTTON_PX),
	ZIndex = 3,
})

text(scroll, "Footer", "Gems never expire", {
	LayoutOrder = 8,
	Size = UDim2.new(1, 0, 0, 20),
	SizeTier = "Small",
	ZIndex = 1,
})

panel.Parent = gui
return "ShopPanel rebuilt, " .. #panel:GetDescendants() .. " descendants"
