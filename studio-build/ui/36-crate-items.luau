--!strict
-- 36-crate-items.luau (VoxelWars Release 2 "Wardrobe", Slice 12 Loot, build step 3 item 16; luau-scripter, 2026-11-16).
-- Replay chunk for execute_luau (datamodel_type "Edit"), run once in Edit. Contract: reports/v1/roblox-architect-
-- slice12-loot.md, UI and ui/36. Builds the saved GUI of the chests' every-item sheet, all of it hidden:
--   StarterGui.HubPanels.CratesPanel.Body.CrateCard_<Id>.SeeItemsButton   (one per card; over its OddsTable)
--   StarterGui.HubPanels.CratesPanel.ItemsSheet.{Title, CloseButton, PityLine, Note, List}
--   StarterGui.HubPanels.Templates.ItemOddsRow.{Icon, ItemName, Rarity, Chance, Owned, BuyButton}
-- Needs ui/00-ui/05 replayed first (HubPanels, CratesPanel with its CrateCard_<Id> and OddsTable, Templates), and ui/20
-- for the look; it uses UIKit in Edit for the Theme tokens (as ui/32 and ui/33 do), not _G.VWUI.
-- Idempotent: it destroys and rebuilds only these names. Instances only: no script, no TextBox, no IconKey, no Sample
-- attribute, so nothing collects text and MetaUI's sample sweep finds nothing. Every top element is saved
-- Visible = false and no live reader shows one: Controllers.MetaUI shows SeeItemsButton and opens ItemsSheet only with
-- Shared.KitAssets on and the Slice 12 rows loaded (Studio until K3b), and fills ItemOddsRow_<Id> clones from
-- Shared.LootRules at run time, so a published place with the switches off looks and plays as today.
-- Sizes: Scale everywhere but the row's fixed 52 px height and 44 px icon; the CloseButton and every BuyButton carry a
-- UISizeConstraint MinSize of Theme.Kit.TouchMin (44) both ways; text is fixed-size FredokaOne (UIKit.SetText upper-cases
-- only the Title face), at least Theme.Text.MinSize. The look is plain on purpose: ui-designer polishes it in step 4b.
-- Returns what it made and the HubPanels descendant count. Rollback: destroy the three names (both SeeItemsButtons).
assert(
	game.GameId == 10773531246 and game.PlaceId == 102398406188704,
	"36-crate-items: wrong place"
)
assert(
	game:GetService("RunService"):IsStudio() and not game:GetService("RunService"):IsRunning(),
	"36-crate-items: run in Studio, in Edit mode"
)
local UIKit = require(game.StarterPlayer.StarterPlayerScripts.Controllers.UIKit)
local Theme = UIKit.ReloadTheme()
local SG = game:GetService("StarterGui")

local hp = SG:FindFirstChild("HubPanels")
assert(hp, "36-crate-items: StarterGui.HubPanels missing (ui/02)")
local cratesPanel = hp:FindFirstChild("CratesPanel")
local body = cratesPanel and cratesPanel:FindFirstChild("Body")
assert(cratesPanel and body, "36-crate-items: HubPanels.CratesPanel.Body missing (ui/05)")
local templates = hp:FindFirstChild("Templates")
assert(templates, "36-crate-items: HubPanels.Templates missing (ui/04)")
local CARDS = { "Wood", "Gem" } -- Crates.Order's two chests, each with a saved card
local cardOf: { [string]: Instance } = {}
for _, id in CARDS do
	local card = body:FindFirstChild("CrateCard_" .. id)
	assert(
		card and card:FindFirstChild("OddsTable"),
		"36-crate-items: CratesPanel.Body.CrateCard_" .. id .. ".OddsTable missing (ui/05)"
	)
	cardOf[id] = card
end

local SHEET = "ItemsSheet"
local SEE_ITEMS = "SeeItemsButton"
local ROW = "ItemOddsRow"
local hubBefore = #hp:GetDescendants()

-- Our names only.
local function destroyChild(parent: Instance, name: string)
	local old = parent:FindFirstChild(name)
	if old then
		old:Destroy()
	end
end
for _, id in CARDS do
	destroyChild(cardOf[id], SEE_ITEMS)
end
destroyChild(cratesPanel, SHEET)
destroyChild(templates, ROW)
local hubBase = #hp:GetDescendants()

-- Look tokens ---------------------------------------------------------------------------------------------------------
local BODY = Theme.Fonts.Body.Face
local WHITE = Theme.Colors.TextWhite
local PILL = Theme.Colors.Pill
local BORDER = Theme.Colors.Border
local GOLD = Theme.Colors.SelectedSlot -- the pity line's gold, as the cards' PityLine
local DIM = Color3.fromHex("#C6D7DF") -- secondary text (ui/33's "dim")
local OWNED = Color3.fromHex("#7FDC6A") -- an owned mark (Meta.Rarities Uncommon's green)
local TOUCH = Theme.Kit.TouchMin
local TEXT_MIN = Theme.Text.MinSize
local ROW_PX = 52
local ICON_PX = 44
local PAD_PX = 4

local function make(class: string, props: { [string]: any }, parent: Instance?): any
	local inst = Instance.new(class)
	for k, v in props do
		(inst :: any)[k] = v
	end
	if parent then
		inst.Parent = parent
	end
	return inst
end

local function corner(inst: Instance, px: number)
	make("UICorner", { CornerRadius = UDim.new(0, px) }, inst)
end

local function touchMin(inst: Instance)
	make("UISizeConstraint", { MinSize = Vector2.new(TOUCH, TOUCH) }, inst)
end

local function text(name: string, parent: Instance, props: { [string]: any }): TextLabel
	local p: { [string]: any } = {
		Name = name,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		FontFace = BODY,
		TextColor3 = WHITE,
		TextSize = 18,
		TextScaled = false,
		TextWrapped = false,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextStrokeTransparency = 0.4,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "",
	}
	for k, v in props do
		p[k] = v
	end
	assert((p.TextSize :: number) >= TEXT_MIN, "36-crate-items: text under " .. TEXT_MIN .. " px")
	return make("TextLabel", p, parent)
end

local function button(name: string, parent: Instance, props: { [string]: any }): TextButton
	local p: { [string]: any } = {
		Name = name,
		BorderSizePixel = 0,
		FontFace = BODY,
		TextColor3 = WHITE,
		TextSize = 18,
		TextScaled = false,
		TextStrokeTransparency = 0.4,
		AutoButtonColor = true,
		Text = "",
	}
	for k, v in props do
		p[k] = v
	end
	local b: TextButton = make("TextButton", p, parent)
	b:SetAttribute("KitPress", true) -- UIKit.BindTree's press feedback, on the saved copy and every clone
	return b
end

-- The highest ZIndex among a parent's direct GuiObjects.
local function topZ(parent: Instance): number
	local z = 1
	for _, child in parent:GetChildren() do
		if child:IsA("GuiObject") then
			z = math.max(z, child.ZIndex)
		end
	end
	return z
end

local made: { string } = {}

-- SeeItemsButton: an invisible tap target over each card's odds table (its largest area) ------------------------------
for _, id in CARDS do
	local card = cardOf[id]
	-- The OddsTable's own box (ui/10 made it 0.55 high), so the tap target ends above the card's PityLine.
	local odds = card:FindFirstChild("OddsTable") :: GuiObject
	make("TextButton", {
		Name = SEE_ITEMS,
		Text = "",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Position = odds.Position,
		Size = odds.Size,
		ZIndex = topZ(card) + 1,
		Visible = false,
	}, card)
	table.insert(made, "CrateCard_" .. id .. "." .. SEE_ITEMS)
end

-- ItemsSheet: over the whole panel, above Body --------------------------------------------------------------------------
local sheet = make("Frame", {
	Name = SHEET,
	Active = true, -- a tap on the sheet never reaches the cards under it
	BackgroundColor3 = PILL,
	BackgroundTransparency = 0,
	BorderSizePixel = 0,
	Position = UDim2.fromScale(0.02, 0.02),
	Size = UDim2.fromScale(0.96, 0.96),
	ZIndex = topZ(cratesPanel) + 1,
	Visible = false,
}, nil)
corner(sheet, Theme.Corners.Card)
make("UIStroke", {
	Name = "Border",
	ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	Color = BORDER,
	LineJoinMode = Enum.LineJoinMode.Round,
	Thickness = Theme.Strokes.Border.Card,
}, sheet)
make("UIPadding", {
	PaddingLeft = UDim.new(0, 8),
	PaddingRight = UDim.new(0, 8),
	PaddingTop = UDim.new(0, 6),
	PaddingBottom = UDim.new(0, 6),
}, sheet)
text("Title", sheet, {
	Text = "Gem Chest: every item's chance per open", -- a sample; MetaUI writes Crates.Copy at run time
	Position = UDim2.fromScale(0, 0),
	Size = UDim2.fromScale(0.86, 0.1),
	TextSize = 22,
})
local close = button("CloseButton", sheet, {
	Text = "X",
	BackgroundColor3 = BORDER,
	Position = UDim2.fromScale(0.88, 0),
	Size = UDim2.fromScale(0.12, 0.1),
	TextSize = 22,
})
corner(close, Theme.Corners.Close)
touchMin(close)
text("PityLine", sheet, {
	Position = UDim2.fromScale(0, 0.1),
	Size = UDim2.fromScale(1, 0.07),
	TextColor3 = GOLD,
	TextSize = 16,
})
text("Note", sheet, {
	Position = UDim2.fromScale(0, 0.17),
	Size = UDim2.fromScale(1, 0.06),
	TextColor3 = DIM,
	TextSize = 14,
})
local list = make("ScrollingFrame", {
	Name = "List",
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Position = UDim2.fromScale(0, 0.24),
	Size = UDim2.fromScale(1, 0.76),
	CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollingDirection = Enum.ScrollingDirection.Y,
	ScrollBarThickness = 6,
}, sheet)
make(
	"UIListLayout",
	{ Padding = UDim.new(0, PAD_PX), SortOrder = Enum.SortOrder.LayoutOrder },
	list
)
sheet.Parent = cratesPanel
table.insert(made, "CratesPanel." .. SHEET)

-- Templates.ItemOddsRow: one item's line; MetaUI clones it as ItemOddsRow_<Id> --------------------------------------------
local row = make("Frame", {
	Name = ROW,
	BackgroundColor3 = BORDER,
	BackgroundTransparency = 0.6,
	BorderSizePixel = 0,
	Size = UDim2.new(1, -8, 0, ROW_PX),
	Visible = false,
}, nil)
corner(row, Theme.Corners.Well)
make("ImageLabel", {
	Name = "Icon",
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Image = "",
	ScaleType = Enum.ScaleType.Fit,
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(0, PAD_PX, 0.5, 0),
	Size = UDim2.fromOffset(ICON_PX, ICON_PX),
}, row)
text("ItemName", row, {
	Text = "Item name",
	Position = UDim2.fromOffset(ICON_PX + PAD_PX * 3, 0),
	Size = UDim2.new(0.42, -(ICON_PX + PAD_PX * 3), 1, 0),
})
text("Rarity", row, {
	Text = "Rarity",
	Position = UDim2.fromScale(0.43, 0),
	Size = UDim2.fromScale(0.17, 1),
	TextSize = 16,
})
text("Chance", row, {
	Text = "0.00%",
	Position = UDim2.fromScale(0.6, 0),
	Size = UDim2.fromScale(0.17, 1),
	TextXAlignment = Enum.TextXAlignment.Right,
})
text("Owned", row, {
	Text = "Owned",
	Position = UDim2.fromScale(0.78, 0),
	Size = UDim2.new(0.22, -PAD_PX, 1, 0),
	TextColor3 = OWNED,
	TextSize = 16,
	TextXAlignment = Enum.TextXAlignment.Center,
	Visible = false,
})
local buy = button("BuyButton", row, {
	Text = "Buy",
	BackgroundColor3 = Theme.Colors.GradientBase, -- UIKit.SetButtonState paints its gradient over white
	Position = UDim2.fromScale(0.78, 0),
	Size = UDim2.fromScale(0.22, 1),
	TextSize = 16,
	Visible = false,
})
corner(buy, Theme.Corners.Button)
touchMin(buy)
row.Parent = templates
table.insert(made, "Templates." .. ROW)

-- Read back --------------------------------------------------------------------------------------------------------------
local problems: { string } = {}
local function hiddenGui(inst: Instance?): boolean
	return inst ~= nil and inst:IsA("GuiObject") and not inst.Visible
end
for _, id in CARDS do
	if not hiddenGui(cardOf[id]:FindFirstChild(SEE_ITEMS)) then
		table.insert(problems, id .. ": SeeItemsButton missing or visible")
	end
end
local savedSheet = cratesPanel:FindFirstChild(SHEET)
if not hiddenGui(savedSheet) then
	table.insert(problems, "ItemsSheet missing or visible")
end
for _, name in { "Title", "CloseButton", "PityLine", "Note", "List" } do
	if not (savedSheet and savedSheet:FindFirstChild(name)) then
		table.insert(problems, "ItemsSheet." .. name .. " missing")
	end
end
local savedRow = templates:FindFirstChild(ROW)
if not hiddenGui(savedRow) then
	table.insert(problems, "ItemOddsRow missing or visible")
end
for _, name in { "Icon", "ItemName", "Rarity", "Chance", "Owned", "BuyButton" } do
	if not (savedRow and savedRow:FindFirstChild(name)) then
		table.insert(problems, "ItemOddsRow." .. name .. " missing")
	end
end
local ours: { Instance } = { sheet, row }
for _, id in CARDS do
	local see = cardOf[id]:FindFirstChild(SEE_ITEMS)
	if see then
		table.insert(ours, see)
	end
end
for _, root in ours do
	local inside = root:GetDescendants()
	table.insert(inside, root)
	for _, d in inside do
		if
			d:IsA("TextBox")
			or d:IsA("LuaSourceContainer")
			or d:GetAttribute("IconKey") ~= nil
			or d:GetAttribute("Sample") ~= nil
		then
			table.insert(
				problems,
				d:GetFullName() .. " is a TextBox, a script or carries IconKey or Sample"
			)
		end
	end
end

return string.format(
	"made %d: %s\nHubPanels descendants %d before, %d without ours, %d after (+%d)\nproblems: %s",
	#made,
	table.concat(made, ", "),
	hubBefore,
	hubBase,
	#hp:GetDescendants(),
	#hp:GetDescendants() - hubBase,
	if #problems == 0 then "none" else table.concat(problems, "; ")
)
