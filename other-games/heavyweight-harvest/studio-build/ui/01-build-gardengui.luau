-- 01-build-gardengui.luau — builds StarterGui.GardenGui's UI tree for Giant Pumpkin (luau-scripter,
-- cycle 1, Build Order step 3, the client half). Run it through the Studio MCP: execute_luau,
-- datamodel_type "Edit". The names below are GardenController's contract (architecture UI Brief).
-- Idempotent: each top-level section is destroyed by name and rebuilt; the two LocalScripts
-- (GardenController, UIAnimations) are never touched. Re-running it also replaces any visual polish
-- ui-designer applied later, so after polish rebuild only what is missing.
-- Styling is programmer-default (palette colours, GothamBold, TextScaled); ui-designer polishes it.
-- All sizes are Scale; every GuiButton gets a UISizeConstraint MinSize 44x44; clone prototypes are
-- named RowTemplate (Visible false); there is no TextBox anywhere.
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")

local StarterGui = game:GetService("StarterGui")

local CREAM = Color3.fromHex("#f3e3c3")
local ROW = Color3.fromHex("#ead5ad")
local WOOD = Color3.fromHex("#8a5a35")
local DARK_WOOD = Color3.fromHex("#6e4527")
local RED = Color3.fromHex("#c8473a")
local HAY = Color3.fromHex("#e2c25a")
local FONT = Enum.Font.GothamBold
local TOUCH_MIN = Vector2.new(44, 44)
local PANEL_MIN = Vector2.new(300, 260)
local GIFT_TILE_COUNT = 7 -- #Content.GiftTiles; GardenController clones Tile1 for any extra row

local function make(className, props, parent)
	local inst = Instance.new(className)
	for key, value in props do
		inst[key] = value
	end
	if parent then
		inst.Parent = parent
	end
	return inst
end

local function label(name, text, position, size, parent, extra)
	local textLabel = make("TextLabel", {
		Name = name,
		Text = text,
		Position = position,
		Size = size,
		BackgroundTransparency = 1,
		BackgroundColor3 = CREAM,
		BorderSizePixel = 0,
		Font = FONT,
		TextScaled = true,
		TextWrapped = true,
		TextColor3 = DARK_WOOD,
	}, nil)
	if extra then
		for key, value in extra do
			textLabel[key] = value
		end
	end
	textLabel.Parent = parent
	return textLabel
end

local function button(name, text, position, size, parent)
	local textButton = make("TextButton", {
		Name = name,
		Text = text,
		Position = position,
		Size = size,
		BackgroundColor3 = RED,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Font = FONT,
		TextScaled = true,
		TextWrapped = true,
		TextColor3 = CREAM,
	}, nil)
	make("UISizeConstraint", { Name = "TouchMinSize", MinSize = TOUCH_MIN }, textButton)
	textButton.Parent = parent
	return textButton
end

local function panel(name, title)
	local frame = make("Frame", {
		Name = name,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.6, 0.7),
		BackgroundColor3 = CREAM,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 3,
	}, nil)
	make("UISizeConstraint", { Name = "PanelMinSize", MinSize = PANEL_MIN }, frame)
	label("Title", title, UDim2.fromScale(0.03, 0.02), UDim2.fromScale(0.8, 0.1), frame, {
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	local close = button("CloseButton", "X", UDim2.fromScale(0.98, 0.02), UDim2.fromScale(0.1, 0.1), frame)
	close.AnchorPoint = Vector2.new(1, 0)
	make("UIAspectRatioConstraint", { Name = "Square", AspectRatio = 1 }, close)
	return frame
end

local function list(parent, position, size)
	return make("ScrollingFrame", {
		Name = "List",
		Position = position,
		Size = size,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.fromScale(0, 1),
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarImageColor3 = WOOD,
	}, parent)
end

local function rowLayout(parent)
	return make("UIListLayout", {
		Name = "RowLayout",
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0.02, 0),
	}, parent)
end

local function rowTemplate(parent)
	return make("Frame", {
		Name = "RowTemplate",
		Size = UDim2.fromScale(1, 0.2),
		BackgroundColor3 = ROW,
		BorderSizePixel = 0,
		Visible = false,
	}, parent)
end

local LEFT = { TextXAlignment = Enum.TextXAlignment.Left }

local function buildHud(gui)
	local hud = make("Frame", {
		Name = "Hud",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 1,
	}, nil)
	label("CoinsLabel", "🟡 0", UDim2.fromScale(0.02, 0.02), UDim2.fromScale(0.2, 0.07), hud, {
		BackgroundTransparency = 0.15,
	})
	button("BagButton", "🌱 0", UDim2.fromScale(0.02, 0.1), UDim2.fromScale(0.2, 0.06), hud)
	label("TokensLabel", "⚡ 0", UDim2.fromScale(0.02, 0.17), UDim2.fromScale(0.12, 0.05), hud, {
		BackgroundTransparency = 0.15,
		Visible = false,
	})
	local bar = make("Frame", {
		Name = "ButtonBar",
		Position = UDim2.fromScale(0.89, 0.3),
		Size = UDim2.fromScale(0.09, 0.44),
		BackgroundTransparency = 1,
	}, hud)
	make("UIListLayout", {
		Name = "BarLayout",
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0.02, 0),
	}, bar)
	local specs = {
		{ "ShopButton", "🌱 Shop" },
		{ "IndexButton", "📖 Index" },
		{ "GiftButton", "🎁 Gift" },
		{ "StoreButton", "✨ Store" },
	}
	for order, spec in specs do
		local barButton = button(spec[1], spec[2], UDim2.fromScale(0, 0), UDim2.fromScale(1, 0.23), bar)
		barButton.LayoutOrder = order
		make("UIAspectRatioConstraint", { Name = "Square", AspectRatio = 1 }, barButton)
		make("UIStroke", {
			Name = "Pulse",
			Color = HAY,
			Thickness = 3,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Enabled = false,
		}, barButton)
	end
	label("CueLabel", "", UDim2.fromScale(0.5, 0.85), UDim2.fromScale(0.5, 0.07), hud, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 0.15,
		Visible = false,
	})
	hud.Parent = gui
end

local function buildSeedPicker(gui)
	local frame = panel("SeedPicker", "Seed bag 🌱")
	local rows = list(frame, UDim2.fromScale(0, 0.23), UDim2.fromScale(1, 0.75))
	rowLayout(rows)
	local row = rowTemplate(rows)
	label("NameLabel", "Patch Pumpkin", UDim2.fromScale(0.03, 0.1), UDim2.fromScale(0.44, 0.8), row, LEFT)
	label("MoonLabel", "🌙", UDim2.fromScale(0.48, 0.1), UDim2.fromScale(0.08, 0.8), row)
	label("CountLabel", "x1", UDim2.fromScale(0.57, 0.1), UDim2.fromScale(0.15, 0.8), row)
	button("PlantButton", "Plant", UDim2.fromScale(0.74, 0.12), UDim2.fromScale(0.23, 0.76), row)
	label("EmptyLabel", "", UDim2.fromScale(0.05, 0.3), UDim2.fromScale(0.9, 0.2), frame, {
		Visible = false,
	})
	local link = button("ShopLinkButton", "", UDim2.fromScale(0.3, 0.55), UDim2.fromScale(0.4, 0.12), frame)
	link.Visible = false
	frame.Parent = gui
end

local function buildShopPanel(gui)
	local frame = panel("ShopPanel", "Seed Stall 🌱")
	label("RestockLabel", "Next delivery 5:00", UDim2.fromScale(0.03, 0.12), UDim2.fromScale(0.6, 0.08), frame, LEFT)
	local rows = list(frame, UDim2.fromScale(0, 0.23), UDim2.fromScale(1, 0.75))
	rowLayout(rows)
	local row = rowTemplate(rows)
	label("NameLabel", "Patch Pumpkin", UDim2.fromScale(0.03, 0.1), UDim2.fromScale(0.39, 0.8), row, LEFT)
	label("PriceLabel", "20 🟡", UDim2.fromScale(0.43, 0.1), UDim2.fromScale(0.2, 0.8), row)
	label("LeftLabel", "x6 left", UDim2.fromScale(0.64, 0.1), UDim2.fromScale(0.13, 0.8), row)
	button("BuyButton", "Buy", UDim2.fromScale(0.79, 0.12), UDim2.fromScale(0.18, 0.76), row)
	frame.Parent = gui
end

local function buildGiftPanel(gui)
	local frame = panel("GiftPanel", "Daily Gift 🎁")
	local tiles = make("Frame", {
		Name = "Tiles",
		Position = UDim2.fromScale(0.03, 0.14),
		Size = UDim2.fromScale(0.94, 0.62),
		BackgroundTransparency = 1,
	}, frame)
	make("UIGridLayout", {
		Name = "TileLayout",
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		CellSize = UDim2.fromScale(0.23, 0.46),
		CellPadding = UDim2.fromScale(0.02, 0.04),
	}, tiles)
	for number = 1, GIFT_TILE_COUNT do
		local tile = make("Frame", {
			Name = "Tile" .. number,
			BackgroundColor3 = ROW,
			BorderSizePixel = 0,
			LayoutOrder = number,
		}, tiles)
		label("DayLabel", "Day " .. number, UDim2.fromScale(0.05, 0.04), UDim2.fromScale(0.9, 0.26), tile)
		label("GiftLabel", "", UDim2.fromScale(0.05, 0.32), UDim2.fromScale(0.9, 0.42), tile)
		label("CheckLabel", "✅", UDim2.fromScale(0.05, 0.76), UDim2.fromScale(0.9, 0.2), tile, {
			Visible = false,
		})
		make("UIStroke", {
			Name = "TodayStroke",
			Color = HAY,
			Thickness = 4,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Enabled = false,
		}, tile)
	end
	local claim = button("ClaimButton", "Collect 🎁", UDim2.fromScale(0.5, 0.8), UDim2.fromScale(0.5, 0.14), frame)
	claim.AnchorPoint = Vector2.new(0.5, 0)
	frame.Parent = gui
end

local function buildIndexPanel(gui)
	local frame = panel("IndexPanel", "Pumpkin Index 📖")
	label("CompletionLabel", "Index 0%", UDim2.fromScale(0.03, 0.11), UDim2.fromScale(0.5, 0.06), frame, LEFT)
	local headers = make("Frame", {
		Name = "Headers",
		Position = UDim2.fromScale(0, 0.18),
		Size = UDim2.fromScale(1, 0.05),
		BackgroundTransparency = 1,
	}, frame)
	make("UIListLayout", {
		Name = "HeaderLayout",
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, headers)
	label("RowTemplate", "Plain", UDim2.fromScale(0, 0), UDim2.fromScale(0.2, 1), headers, {
		Visible = false,
	})
	local rows = list(frame, UDim2.fromScale(0, 0.24), UDim2.fromScale(1, 0.75))
	local grid = make("Frame", {
		Name = "Grid",
		Size = UDim2.fromScale(0.8, 1),
		BackgroundTransparency = 1,
	}, rows)
	make("UIGridLayout", {
		Name = "CellLayout",
		FillDirection = Enum.FillDirection.Horizontal,
		FillDirectionMaxCells = 4,
		SortOrder = Enum.SortOrder.LayoutOrder,
		CellSize = UDim2.fromScale(0.235, 0.13),
		CellPadding = UDim2.fromScale(0.02, 0.01),
	}, grid)
	local cell = make("Frame", {
		Name = "RowTemplate",
		BackgroundColor3 = ROW,
		BorderSizePixel = 0,
		Visible = false,
	}, grid)
	local viewport = make("ViewportFrame", {
		Name = "Viewport",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0.03),
		Size = UDim2.fromScale(0.94, 0.6),
		BackgroundTransparency = 1,
	}, cell)
	make("UIAspectRatioConstraint", { Name = "Square", AspectRatio = 1 }, viewport)
	label("NameLabel", "Patch Pumpkin", UDim2.fromScale(0.03, 0.64), UDim2.fromScale(0.94, 0.16), cell)
	label("LbsLabel", "Grow one 🌱", UDim2.fromScale(0.03, 0.81), UDim2.fromScale(0.94, 0.17), cell)
	local festival = make("Frame", {
		Name = "FestivalColumn",
		Position = UDim2.fromScale(0.8, 0),
		Size = UDim2.fromScale(0.2, 1),
		BackgroundTransparency = 1,
	}, rows)
	make("UIGridLayout", {
		Name = "CellLayout",
		FillDirection = Enum.FillDirection.Horizontal,
		FillDirectionMaxCells = 1,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		CellSize = UDim2.fromScale(0.94, 0.13),
		CellPadding = UDim2.fromScale(0, 0.01),
	}, festival)
	frame.Parent = gui
end

local function buildStorePanel(gui)
	local frame = panel("StorePanel", "Store ✨")
	label("EmptyLabel", "", UDim2.fromScale(0.05, 0.4), UDim2.fromScale(0.9, 0.15), frame, {
		Visible = false,
	})
	local rows = list(frame, UDim2.fromScale(0, 0.23), UDim2.fromScale(1, 0.75))
	rowLayout(rows)
	local row = rowTemplate(rows)
	label("NameLabel", "2x Growth", UDim2.fromScale(0.03, 0.05), UDim2.fromScale(0.52, 0.5), row, LEFT)
	label("BlurbLabel", "", UDim2.fromScale(0.03, 0.55), UDim2.fromScale(0.55, 0.4), row, LEFT)
	label("PriceLabel", "R$ 0", UDim2.fromScale(0.6, 0.1), UDim2.fromScale(0.17, 0.8), row)
	button("BuyButton", "Buy", UDim2.fromScale(0.79, 0.12), UDim2.fromScale(0.18, 0.76), row)
	frame.Parent = gui
end

local function buildOverlays(gui)
	local card = make("Frame", {
		Name = "HarvestCard",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0.12),
		Size = UDim2.fromScale(0.36, 0.2),
		BackgroundColor3 = CREAM,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 4,
	}, nil)
	label("WeightLabel", "49 lbs!", UDim2.fromScale(0.05, 0.03), UDim2.fromScale(0.9, 0.42), card)
	label("MutationLabel", "", UDim2.fromScale(0.05, 0.45), UDim2.fromScale(0.9, 0.22), card)
	label("CoinsLabel", "+49 🟡", UDim2.fromScale(0.05, 0.68), UDim2.fromScale(0.9, 0.29), card)
	make("Frame", {
		Name = "Confetti",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ClipsDescendants = false,
	}, card)
	card.Parent = gui

	local stack = make("Frame", {
		Name = "ToastStack",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0.02),
		Size = UDim2.fromScale(0.5, 0.18),
		BackgroundTransparency = 1,
		ZIndex = 6,
	}, nil)
	make("UIListLayout", {
		Name = "ToastLayout",
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0.04, 0),
	}, stack)
	label("RowTemplate", "", UDim2.fromScale(0, 0), UDim2.fromScale(1, 0.3), stack, {
		BackgroundTransparency = 0.1,
		Visible = false,
	})
	stack.Parent = gui

	local banner = make("Frame", {
		Name = "ShoutBanner",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0.22),
		Size = UDim2.fromScale(0.7, 0.07),
		BackgroundColor3 = RED,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 5,
	}, nil)
	label("ShoutLabel", "", UDim2.fromScale(0.02, 0.05), UDim2.fromScale(0.96, 0.9), banner, {
		TextColor3 = CREAM,
	})
	banner.Parent = gui

	local waiting = make("Frame", {
		Name = "WaitingFrame",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.4),
		Size = UDim2.fromScale(0.5, 0.16),
		BackgroundColor3 = CREAM,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 7,
	}, nil)
	label("WaitingLabel", "", UDim2.fromScale(0.04, 0.08), UDim2.fromScale(0.92, 0.84), waiting)
	waiting.Parent = gui
end

local gui = StarterGui:FindFirstChild("GardenGui")
if gui and not gui:IsA("ScreenGui") then
	error("StarterGui.GardenGui exists but is not a ScreenGui")
end
if gui == nil then
	gui = make("ScreenGui", { Name = "GardenGui" }, nil)
end
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Enabled = true
gui.Parent = StarterGui

local SECTIONS = {
	"Hud",
	"SeedPicker",
	"ShopPanel",
	"GiftPanel",
	"IndexPanel",
	"StorePanel",
	"HarvestCard",
	"ToastStack",
	"ShoutBanner",
	"WaitingFrame",
}
for _, sectionName in SECTIONS do
	local old = gui:FindFirstChild(sectionName)
	if old and not old:IsA("LuaSourceContainer") then
		old:Destroy()
	end
end

for _, build in { buildHud, buildSeedPicker, buildShopPanel, buildGiftPanel, buildIndexPanel, buildStorePanel, buildOverlays } do
	build(gui)
	task.wait()
end

local buttons, touchSafe, textBoxes = 0, 0, 0
for _, descendant in gui:GetDescendants() do
	if descendant:IsA("GuiButton") then
		buttons += 1
		local constraint = descendant:FindFirstChildOfClass("UISizeConstraint")
		if constraint and constraint.MinSize.X >= 44 and constraint.MinSize.Y >= 44 then
			touchSafe += 1
		end
	elseif descendant:IsA("TextBox") then
		textBoxes += 1
	end
end
local missing = {}
for _, sectionName in SECTIONS do
	if gui:FindFirstChild(sectionName) == nil then
		table.insert(missing, sectionName)
	end
end
return string.format(
	"GardenGui: %d descendants, %d buttons, %d with MinSize 44x44, %d TextBox, missing sections: %s",
	#gui:GetDescendants(),
	buttons,
	touchSafe,
	textBoxes,
	if #missing == 0 then "none" else table.concat(missing, ",")
)
