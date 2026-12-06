-- 32-class-kits.luau (VoxelWars Release 2 "Wardrobe", build step K2, luau-scripter, 2026-11-12).
-- Replay chunk for execute_luau (datamodel_type "Edit"). Run after 22-shop.luau (which rebuilds ShopPanel) and after the
-- Classes chunk; replay this one whenever either is replayed. Idempotent: destroys and rebuilds only its own names
-- (ShopPanel...Scroll.ChampionBundleRow, KitsTitle, KitGrid and every ClassCard_<Id>.ClassKitButton) and renumbers the Shop
-- list's LayoutOrders x10 (reports/v1/roblox-architect-class-kits.md section 8). Instances only, no scripts, no TextBox.
-- Everything is saved hidden: MetaUI shows a surface only while its Kit or the bundle is on offer to that player
-- (Shared.ClassKits.OfferAvailable, amendments A1/A2), owned, or in a Studio ShopPreview.
-- Amendment A4: a Class Kit sells for Gems only, so a KitCard has TryButton and one GemButton ("220 Gems"), no Robux button.
-- The Champion Bundle row is built like StarterPackRow (Robux only).
-- Name contract (MetaUI, KitProbe, ui/99):
--   ShopPanel.Body.Scroll.ChampionBundleRow.{Well1..3, Icon, Icon2, Icon3, Title, Description, BuyButton}
--   ShopPanel.Body.Scroll.KitsTitle, ShopPanel.Body.Scroll.KitGrid.{UIGridLayout(.UIAspectRatioConstraint), KitCard_<ClassId>}
--   KitCard_<ClassId> (attribute KitKey "ClassKit_<ClassId>").{Icon, Title, Contents, ClassLine, TryButton, GemButton}
--   ClassesPanel...ClassCard_<ClassId>.ClassKitButton
-- The grid's saved cells are Theme.ClassKits.Grid.Desk; MetaUI applies Grid.Phone and Theme.Phone.ShopPanel on a phone.
-- Card text here is a sample; MetaUI writes the real rows (MetaConfig Products.Packs, Meta.ClassKits.Copy) at run time.
assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704, "not the VoxelWars place")
local UIKit = require(game.StarterPlayer.StarterPlayerScripts.Controllers.UIKit)
local Theme = UIKit.ReloadTheme()
assert(type(Theme.ClassKits) == "table", "Theme.ClassKits is missing: write the K2 Theme rows first")

local gui = game:GetService("StarterGui"):FindFirstChild("HubPanels")
assert(gui, "missing HubPanels")
local shop = gui:FindFirstChild("ShopPanel")
local scroll = shop and shop:FindFirstChild("Body") and shop.Body:FindFirstChild("Scroll")
assert(scroll and scroll:IsA("ScrollingFrame"), "missing ShopPanel.Body.Scroll: run 22-shop.luau first")
local classes = gui:FindFirstChild("ClassesPanel")
assert(classes, "missing ClassesPanel")

local KIT = Theme.ClassKits
local BUTTON_PX = Theme.Kit.TouchMin
local BUTTON_MAX_PX = 52 -- the Classes BuyButton's own cap
local RYY = Enum.SizeConstraint.RelativeYY
local CARD_MAX_PX = 500 -- 22-shop's: height follows width under the aspect constraint
local PRICE_LABEL_CENTRE = (Theme.Kit.Price.LabelInsetWithIcon + 1 - Theme.Kit.Price.LabelInset) / 2
local PRICE_FACE_MIDDLE = (1 - Theme.Kit.Price.LipLight) / 2
local PRICE_ICON_GAP_PX = 28
local PRICE_TEXT_MAX = 22
-- Classes.Order, with the sample text a fresh build shows (MetaUI replaces it from the rows).
local KITS = {
	{ "Brawler", "Scrapper's Gi", "Scrapper" },
	{ "Builder", "Site Overalls", "Site Boss" },
	{ "Miner", "Lamplight Coveralls", "Lamplighter" },
	{ "Scout", "Trail Ranger", "Trailblazer" },
	{ "Knight", "Squire's Gambeson", "Squire" },
	{ "Forager", "Hedgerow Smock", "Hedgewalker" },
	{ "Medic", "Field Medic", "Lifeline" },
	{ "Tank", "Bulwark Brigandine", "Bulwark" },
}
-- The Shop list's order (section 8): StarterPackRow 10, ChampionBundleRow 11, then x10, the Kits at 80 and 90, Footer 100.
local ORDER = {
	StarterPackRow = 10,
	ChampionBundleRow = 11,
	PassesTitle = 20,
	PassRow = 30,
	GemsTitle = 40,
	GemRow = 50,
	FeaturedTitle = 60,
	FeaturedCard = 70,
	KitsTitle = 80,
	KitGrid = 90,
	Footer = 100,
}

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

local function priceButton(parent: Instance, name: string, amount: string, iconKey: string, props: { [string]: any })
	local merged: { [string]: any } = { Name = name, Amount = amount, IconKey = iconKey }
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

-- Idempotent: only this chunk's names go.
for _, name in { "ChampionBundleRow", "KitsTitle", "KitGrid" } do
	local old = scroll:FindFirstChild(name)
	if old then
		old:Destroy()
	end
end
for _, row in KITS do
	local card = classes:FindFirstChild("ClassCard_" .. row[1], true)
	assert(card, "missing ClassesPanel ClassCard_" .. row[1])
	local old = card:FindFirstChild("ClassKitButton")
	if old then
		old:Destroy()
	end
end

-- Champion Bundle (Robux only; built like StarterPackRow) ----------------------------------------------------------
local champion = UIKit.Card(nil, {
	Name = "ChampionBundleRow",
	GradientKey = "CardBlue",
	LayoutOrder = ORDER.ChampionBundleRow,
	Size = UDim2.new(1, 0, 0, CARD_MAX_PX),
	Surface = "CardHalftone",
	Visible = false,
})
aspect(champion, 8)
for index, row in { { "Icon", "Gems" }, { "Icon2", "Cos_Head_ChampionHat" }, { "Icon3", "Cos_Cape_Champion" } } do
	local x = 0.012 + (index - 1) * 0.098
	well(champion, "Well" .. index, {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(x, 0.5),
		Size = UDim2.fromScale(0.72, 0.72),
	})
	icon(champion, row[1], row[2], {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(x + 0.36 / 8, 0.5), -- the well's centre (aspect 8)
		Size = UDim2.fromScale(0.58, 0.58),
		SizeConstraint = RYY,
		ZIndex = 2,
	})
end
text(champion, "Title", "Champion Bundle", {
	FontKey = "Title",
	Position = UDim2.fromScale(0.31, 0.1),
	Size = UDim2.fromScale(0.42, 0.38),
	SizeTier = "Title",
	TextXAlignment = Enum.TextXAlignment.Left,
})
text(champion, "Description", "250 Gems, the Champion Hat and the Champion Cape. One per account.", {
	Position = UDim2.fromScale(0.31, 0.5),
	Size = UDim2.fromScale(0.42, 0.42),
	SizeTier = "Small",
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
})
priceButton(champion, "BuyButton", "199", "Robux", {
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.fromScale(0.985, 0.5),
	Size = UDim2.fromScale(0.235, 0.6),
	ZIndex = 3,
})

-- Class Kits: the section title and the grid (Gems only, A4) -----------------------------------------------------------
local kitsTitle = sectionTitle("KitsTitle", "Class Kits", ORDER.KitsTitle, false)
kitsTitle.Parent = nil
local grid = make("Frame", {
	Name = "KitGrid",
	AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundTransparency = 1,
	LayoutOrder = ORDER.KitGrid,
	Size = UDim2.fromScale(1, 0),
	Visible = false,
})
local layout = make("UIGridLayout", {
	CellPadding = KIT.Grid.Padding,
	CellSize = KIT.Grid.Desk.CellSize,
	SortOrder = Enum.SortOrder.LayoutOrder,
}, grid)
-- A UIAspectRatioConstraint under a UIGridLayout shapes its cells: each cell's height is its width over Ratio.
make("UIAspectRatioConstraint", {
	AspectRatio = KIT.Grid.Desk.Ratio,
	AspectType = Enum.AspectType.FitWithinMaxSize,
	DominantAxis = Enum.DominantAxis.Width,
}, layout)
for index, row in KITS do
	local classId = row[1]
	local card = UIKit.Card(grid, {
		Name = "KitCard_" .. classId,
		GradientKey = "CardGems",
		LayoutOrder = index,
		Surface = "CardStudded",
		Visible = false,
	})
	card:SetAttribute("KitKey", "ClassKit_" .. classId)
	icon(card, "Icon", "Class_" .. classId, {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0.025, 0.5),
		Size = UDim2.fromScale(0.78, 0.78),
		SizeConstraint = RYY,
		ZIndex = 2,
	})
	text(card, "Title", classId .. " Kit", {
		FontKey = "Title",
		Position = UDim2.fromScale(0.34, 0.05),
		Size = UDim2.fromScale(0.63, 0.23),
		SizeTier = "Title",
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	text(card, "Contents", row[2] .. " · " .. row[3] .. " title", {
		Position = UDim2.fromScale(0.34, 0.29),
		Size = UDim2.fromScale(0.63, 0.16),
		SizeTier = "Small",
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	text(card, "ClassLine", "", {
		Position = UDim2.fromScale(0.34, 0.46),
		Size = UDim2.fromScale(0.63, 0.12),
		SizeTier = "Small",
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	priceButton(card, "TryButton", "Try on", "", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0.34, 0.95),
		Size = UDim2.fromScale(0.3, 0.3),
		ZIndex = 3,
	})
	priceButton(card, "GemButton", "220 Gems", "", {
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.fromScale(0.97, 0.95),
		Size = UDim2.fromScale(0.31, 0.3),
		ZIndex = 3,
	})
end

-- The Classes panel: a Kit button on each class card, in the start-item chips' place beside the BuyButton (MetaUI moves
-- the chips up under the portrait while it shows, Theme.ClassKits.StartItemsWithKit) ----------------------------------
local classButtons = 0
for _, row in KITS do
	local card = classes:FindFirstChild("ClassCard_" .. row[1], true)
	local button = UIKit.PriceButton(card, {
		Name = "ClassKitButton",
		Amount = "Kit",
		IconKey = "",
		AnchorPoint = Vector2.zero,
		Position = UDim2.fromScale(0.03, 0.635),
		Size = UDim2.fromScale(0.38, 0.36),
		Visible = false,
		ZIndex = 2,
	})
	local touch = button:FindFirstChildOfClass("UISizeConstraint")
	if touch then
		touch.MaxSize = Vector2.new(math.huge, BUTTON_MAX_PX)
		touch.MinSize = Vector2.new(BUTTON_PX, BUTTON_PX)
	end
	classButtons += 1
end

-- The Shop list's order, then the new rows into it.
for name, order in ORDER do
	local child = scroll:FindFirstChild(name)
	if child and child:IsA("GuiObject") then
		child.LayoutOrder = order
	end
end
champion.Parent = scroll
kitsTitle.Parent = scroll
grid.Parent = scroll

local cards, buttons = 0, 0
for _, child in grid:GetChildren() do
	if string.sub(child.Name, 1, 8) == "KitCard_" then
		cards += 1
		for _, name in { "TryButton", "GemButton" } do
			if child:FindFirstChild(name) then
				buttons += 1
			end
		end
	end
end
local boxes = 0
for _, root in { shop, classes } do
	for _, inst in root:GetDescendants() do
		if inst:IsA("TextBox") then
			boxes += 1
		end
	end
end
local orders = {}
for _, child in scroll:GetChildren() do
	if child:IsA("GuiObject") then
		table.insert(orders, { child.LayoutOrder, child.Name })
	end
end
table.sort(orders, function(a, b)
	return a[1] < b[1]
end)
local orderText = {}
for _, pair in orders do
	table.insert(orderText, pair[2] .. "=" .. pair[1])
end
return string.format(
	"ui/32: ChampionBundleRow %d descendants; KitsTitle; KitGrid %d descendants, %d KitCards, %d card buttons; %d ClassKitButtons; TextBoxes %d; order %s",
	#champion:GetDescendants(),
	#grid:GetDescendants(),
	cards,
	buttons,
	classButtons,
	boxes,
	table.concat(orderText, " ")
)
