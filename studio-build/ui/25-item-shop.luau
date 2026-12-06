-- 25-item-shop.luau (VoxelWars cartoon UI round, rollout, experience-designer, 2026-11-02).
-- Replay chunk for execute_luau (datamodel_type "Edit"). Idempotent: destroys and rebuilds StarterGui.ItemShop.
-- Contract: ui/CONTRACT-rollout.md. Instances only, no scripts. Needs ui/22-shop.luau (the TitleBar is a clone of the Shop's).
-- Saved empty and disabled: the client opens it with Enabled, and clones Templates.TabTemplate and Templates.ItemCell.
-- A GuiObject under a Folder still renders, so both templates are saved Visible = false; clones must set Visible = true.
assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704)
local UIKit = require(game.StarterPlayer.StarterPlayerScripts.Controllers.UIKit)
local Theme = UIKit.ReloadTheme()

local SG = game:GetService("StarterGui")
local shop = SG.HubPanels:FindFirstChild("ShopPanel")
assert(shop and shop:FindFirstChild("TitleBarFill"), "run ui/22-shop.luau first")

local BODY_TOP_PX = shop.Body.Position.Y.Offset
local TAB_ROW_PX = Theme.Kit.TouchMin
local GAP_PX = 6
local EDGE_PX = 10
local CELL_PX = 92
local CELL_WELL_PX = 74 -- 0.8 of the cell
local RYY = Enum.SizeConstraint.RelativeYY
local LEFT_MIDDLE = Vector2.new(0, 0.5)

-- x = 0.5836 * width - 160.6: dead centre at 1920, and centred on 332 at 844 so the panel's right edge (653) clears the
-- jump zone, which starts at 664. In between it slides smoothly.
local PANEL_POSITION = UDim2.new(0.5836, -160.6, 0.5, 0)

-- As in ui/22-shop.luau: the Icon sits beside the Label's centre, because SetPrice owns the Label.
local PRICE_LABEL_CENTRE = (Theme.Kit.Price.LabelInsetWithIcon + 1 - Theme.Kit.Price.LabelInset) / 2
local PRICE_FACE_MIDDLE = (1 - Theme.Kit.Price.LipLight) / 2
local PRICE_ICON_GAP_PX = 24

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

local function border(parent: Instance, thickness: number)
	make("UIStroke", {
		Name = "Border",
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Color = Theme.Colors.Border,
		LineJoinMode = Enum.LineJoinMode.Round,
		Thickness = thickness,
	}, parent)
end

local old = SG:FindFirstChild("ItemShop")
if old then
	old:Destroy()
end

local gui = make("ScreenGui", {
	Name = "ItemShop",
	DisplayOrder = 12,
	Enabled = false,
	ResetOnSpawn = false,
	ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})

local panel = make("Frame", {
	Name = "Panel",
	AnchorPoint = Vector2.new(0.5, 0.5),
	BackgroundColor3 = Theme.Colors.GradientBase,
	BorderSizePixel = 0,
	Position = PANEL_POSITION,
	Size = UDim2.fromScale(0.76, 0.958),
}, gui)
make("UIGradient", { Color = Theme.Gradients.Body, Rotation = Theme.GradientRotation.Default }, panel)
make("UICorner", { CornerRadius = UDim.new(0, Theme.Corners.Panel) }, panel)
border(panel, Theme.Strokes.Border.Panel)
make("UISizeConstraint", { MinSize = Vector2.new(600, 300), MaxSize = Vector2.new(760, 350) }, panel) -- every tab fits two rows of cells
UIKit.Overlays(panel, "PanelBody", Theme.Corners.Panel)

-- Title bar: the Shop's, with Balance in place of the wallet pills.
shop.TitleBarFill:Clone().Parent = panel
shop.HeaderLine:Clone().Parent = panel
local bar = shop.TitleBar:Clone()
UIKit.SetIcon(bar.Icon, "Shop")
UIKit.SetText(bar.Title, "Item Shop")
bar.Title.Position = UDim2.new(0, 56, bar.Title.Position.Y.Scale, 0) -- this panel is narrower than the Shop's: keeps it off the icon
bar.WalletPills:Destroy()
local balance = make("Frame", {
	Name = "Balance",
	AnchorPoint = Vector2.new(1, 0.5),
	BackgroundTransparency = 1,
	Position = UDim2.new(1, -60, 0, 24),
	Size = UDim2.fromOffset(300, 34),
	ZIndex = 2,
}, bar)
for index, currency in { "Iron", "Gold", "Diamond", "Emerald" } do
	local pill = make("Frame", {
		Name = currency,
		BackgroundColor3 = Theme.Colors.Pill,
		BorderSizePixel = 0,
		Position = UDim2.fromScale((index - 1) * 0.25 + 0.005, 0),
		Size = UDim2.fromScale(0.24, 1),
	}, balance)
	make("UICorner", { CornerRadius = UDim.new(Theme.Corners.PillScale, 0) }, pill)
	border(pill, Theme.Strokes.Border.Pill)
	local icon = make("ImageLabel", {
		Name = "Icon",
		AnchorPoint = LEFT_MIDDLE,
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 5, 0.5, 0),
		ScaleType = Enum.ScaleType.Fit,
		Size = UDim2.fromOffset(24, 24),
		ZIndex = 2,
	}, pill)
	UIKit.SetIcon(icon, "Res_" .. currency)
	UIKit.ThickText(pill, {
		Name = "Count",
		Position = UDim2.fromOffset(30, 4),
		Size = UDim2.new(1, -38, 1, -8),
		SizeTier = "Small",
		Text = "0",
		TextXAlignment = Enum.TextXAlignment.Right,
		ZIndex = 2,
	})
end
bar.Parent = panel

local tabs = make("Frame", {
	Name = "Tabs",
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(EDGE_PX, BODY_TOP_PX + GAP_PX),
	Size = UDim2.new(1, -2 * EDGE_PX, 0, TAB_ROW_PX),
}, panel)
make("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	Padding = UDim.new(0, GAP_PX),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, tabs)

local GRID_TOP_PX = BODY_TOP_PX + GAP_PX + TAB_ROW_PX + GAP_PX
local grid = make("ScrollingFrame", {
	Name = "Grid",
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	CanvasSize = UDim2.new(),
	Position = UDim2.fromOffset(EDGE_PX, GRID_TOP_PX),
	ScrollBarImageColor3 = Theme.Colors.TextWhite,
	ScrollBarImageTransparency = 0.4,
	ScrollBarThickness = 6,
	ScrollingDirection = Enum.ScrollingDirection.Y,
	Size = UDim2.new(1, -EDGE_PX - 4, 1, -GRID_TOP_PX - EDGE_PX),
}, panel)
make("UIPadding", { PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 2) }, grid)
make("UIGridLayout", {
	CellPadding = UDim2.fromOffset(GAP_PX, GAP_PX),
	CellSize = UDim2.new(1 / 3, -GAP_PX, 0, CELL_PX),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, grid)

-- Templates ----------------------------------------------------------------------------------------------
local templates = make("Folder", { Name = "Templates" }, gui)

local tab = UIKit.PriceButton(nil, {
	Name = "TabTemplate",
	Amount = "Blocks",
	AnchorPoint = Vector2.zero,
	IconKey = "",
	Position = UDim2.new(),
	Size = UDim2.new(0.2, -GAP_PX, 1, 0),
	State = "Owned",
	Visible = false,
})
tab.Label.UITextSizeConstraint.MaxTextSize = 18
tab.Parent = templates

local cell = UIKit.Card(nil, {
	Name = "ItemCell",
	GradientKey = "Well",
	Size = UDim2.new(1 / 3, -GAP_PX, 0, CELL_PX),
	Surface = false,
	Visible = false,
})
local CELL_INSET = 0.025
local wellFrame = make("Frame", {
	Name = "Well",
	AnchorPoint = LEFT_MIDDLE,
	BackgroundColor3 = Theme.Colors.Pill,
	BorderSizePixel = 0,
	Position = UDim2.fromScale(CELL_INSET, 0.5),
	Size = UDim2.fromScale(0.8, 0.8),
	SizeConstraint = RYY,
	ZIndex = 1,
}, cell)
make("UICorner", { CornerRadius = UDim.new(0, Theme.Corners.Well) }, wellFrame)
border(wellFrame, Theme.Strokes.Border.Well)
local swatch = make("Frame", {
	Name = "Swatch",
	AnchorPoint = LEFT_MIDDLE,
	BackgroundColor3 = Color3.fromHex("#E8E8E8"),
	BorderSizePixel = 0,
	Position = UDim2.new(CELL_INSET, 13, 0.5, 0),
	Size = UDim2.fromScale(0.52, 0.52),
	SizeConstraint = RYY,
	Visible = false,
	ZIndex = 2,
}, cell)
make("UICorner", { CornerRadius = UDim.new(0, 6) }, swatch)
border(swatch, 2)
local image = make("ImageLabel", {
	Name = "Icon",
	AnchorPoint = LEFT_MIDDLE,
	BackgroundTransparency = 1,
	Position = UDim2.new(CELL_INSET, 7, 0.5, 0),
	ScaleType = Enum.ScaleType.Fit,
	Size = UDim2.fromScale(0.65, 0.65),
	SizeConstraint = RYY,
	ZIndex = 2,
}, cell)
UIKit.SetIcon(image, "Item_Wool")
UIKit.ThickText(cell, {
	Name = "Amount",
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.new(CELL_INSET, CELL_WELL_PX - 3, 0.9, -2),
	Size = UDim2.fromOffset(40, 20),
	SizeTier = "Small",
	Text = "x16",
	TextXAlignment = Enum.TextXAlignment.Right,
	Visible = false,
	ZIndex = 3,
})
UIKit.ThickText(cell, {
	Name = "ItemName",
	Position = UDim2.new(CELL_INSET, CELL_WELL_PX + 6, 0.05, 0),
	Size = UDim2.new(1 - CELL_INSET, -CELL_WELL_PX - 10, 0.38, 0),
	SizeTier = "Small",
	Text = "Wool",
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 2,
})
local cost = UIKit.PriceButton(cell, {
	Name = "CostButton",
	Amount = "4",
	AnchorPoint = Vector2.new(1, 1),
	IconKey = "Res_Iron",
	Position = UDim2.new(1, -5, 1, -5),
	Size = UDim2.new(1 - CELL_INSET, -CELL_WELL_PX - 10, 0, Theme.Kit.TouchMin),
	ZIndex = 3,
})
cost.Label.UITextSizeConstraint.MaxTextSize = 20
cost.Icon.AnchorPoint = Vector2.new(1, 0.5)
cost.Icon.Position = UDim2.new(PRICE_LABEL_CENTRE, -PRICE_ICON_GAP_PX, PRICE_FACE_MIDDLE, 0)
cell.Parent = templates

gui.Parent = SG
return "ItemShop built, " .. #gui:GetDescendants() .. " descendants"
