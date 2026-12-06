-- 03-preview-rig.luau: ui-designer, cycle 1, step 4b. A SCRATCH preview rig, destroyed again by
-- 99-preview-cleanup.luau before the report. It builds StarterGui.ZZ_UiPreview: a ScreenGui with an
-- opaque backdrop and phone-sized "device" Frames that each hold a CLONE of GardenGui's GuiObjects
-- (scripts are not cloned), so Scale sizing resolves against the device size. Rows, cells, gift tiles,
-- toasts and the harvest card are filled the way GardenController does at run time (same STYLE
-- fractions), so the capture shows the clones' look too. Nothing under StarterGui.GardenGui is touched.
-- Run through execute_luau, datamodel_type "Edit". Change SHEET to pick the device set.
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
local SHEET = "desktopIndex"

local StarterGui = game:GetService("StarterGui")
local RS = game:GetService("ReplicatedStorage")
local real = StarterGui:FindFirstChild("GardenGui")
assert(real and real:IsA("ScreenGui"), "no GardenGui")
for _, old in ipairs(StarterGui:GetChildren()) do
	if old.Name == "ZZ_UiPreview" then
		old:Destroy()
	end
end
local Content = require(RS.Shared.Config.Content)
local Balance = require(RS.Shared.Config.Balance)
local Products = require(RS.Shared.Config.Products)
local previewModel = RS.Assets.PumpkinPreview

local SHEETS = {
	phones = {
		{ id = "A", w = 667, h = 339, x = 10, y = 10, show = { "ToastStack", "ShoutBanner", "HarvestCard" }, demo = "hud" },
		{ id = "B", w = 667, h = 339, x = 690, y = 10, show = { "SeedPicker" } },
		{ id = "C", w = 667, h = 339, x = 10, y = 360, show = { "ShopPanel" } },
		{ id = "D", w = 667, h = 339, x = 690, y = 360, show = { "GiftPanel" } },
		{ id = "E", w = 667, h = 339, x = 10, y = 710, show = { "IndexPanel" } },
		{ id = "F", w = 667, h = 339, x = 690, y = 710, show = { "StorePanel" } },
	},
	wide = {
		{ id = "G", w = 844, h = 354, x = 10, y = 10, show = { "ToastStack", "ShoutBanner", "HarvestCard" }, demo = "hud" },
		{ id = "H", w = 844, h = 354, x = 860, y = 10, show = { "IndexPanel" } },
		{ id = "I", w = 844, h = 354, x = 10, y = 380, show = { "StorePanel" } },
		{ id = "J", w = 844, h = 354, x = 860, y = 380, show = { "ShopPanel" } },
	},
	desktopShop = {
		{ id = "K", w = 1650, h = 1153, x = 0, y = 0, show = { "ShopPanel", "ToastStack", "ShoutBanner", "HarvestCard" }, demo = "hud" },
	},
	desktopIndex = {
		{ id = "L", w = 1650, h = 1153, x = 0, y = 0, show = { "IndexPanel" }, demo = "hud" },
	},
	desktopStore = {
		{ id = "M", w = 1650, h = 1153, x = 0, y = 0, show = { "StorePanel" }, demo = "hud" },
	},
	desktopGift = {
		{ id = "N", w = 1650, h = 1153, x = 0, y = 0, show = { "GiftPanel" }, demo = "hud" },
	},
	desktopSeed = {
		{ id = "O", w = 1650, h = 1153, x = 0, y = 0, show = { "SeedPicker" }, demo = "hud" },
	},
}
local devices = SHEETS[SHEET]
assert(devices, "unknown sheet " .. SHEET)

local function fmt(n: number): string
	local r = string.reverse(tostring(math.floor(n)))
	r = string.gsub(r, "(%d%d%d)", "%1,")
	r = string.reverse(r)
	if string.sub(r, 1, 1) == "," then
		r = string.sub(r, 2)
	end
	return r
end
local function cropName(id: string): string
	local i = Content.CropIndex[id]
	return if i then Content.Crops[i].displayName else id
end
local function dim(button: TextButton)
	button.Interactable = false
	button.BackgroundTransparency = button.BackgroundTransparency + (1 - button.BackgroundTransparency) * 0.55
	button.TextTransparency = button.TextTransparency + (1 - button.TextTransparency) * 0.55
end
local function layoutRows(list: ScrollingFrame, layout: UIListLayout, rows: { GuiObject })
	local canvas = math.max(1, #rows * (0.22 + 0.02))
	list.CanvasSize = UDim2.fromScale(0, canvas)
	layout.Padding = UDim.new(0.02 / canvas, 0)
	for order, row in ipairs(rows) do
		row.LayoutOrder = order
		row.Size = UDim2.fromScale(1, 0.22 / canvas)
	end
end

local function paint(model: Model, partName: string, color: Color3, material: Enum.Material)
	local target = model:FindFirstChild(partName)
	if not target then
		return
	end
	local parts = {}
	if target:IsA("BasePart") then
		table.insert(parts, target)
	end
	for _, d in ipairs(target:GetDescendants()) do
		if d:IsA("BasePart") then
			table.insert(parts, d)
		end
	end
	for _, part in ipairs(parts) do
		if part:IsA("UnionOperation") then
			part.UsePartColor = true
		end
		part.Color = color
		part.Material = material
	end
end
local function stagePreview(viewport: ViewportFrame, crop: any, mutation: any)
	local model = previewModel:Clone()
	local bodyHex, ribsHex, ribsMat, faceHex = crop.palette.body, crop.palette.ribs, Enum.Material.SmoothPlastic, nil
	if mutation then
		bodyHex = mutation.body or bodyHex
		ribsHex = mutation.ribs or ribsHex
		if mutation.ribsNeon then
			ribsMat = Enum.Material.Neon
		end
		if mutation.faceNeon then
			faceHex = mutation.faceHex
		end
	end
	paint(model, "Body", Color3.fromHex(bodyHex), Enum.Material.SmoothPlastic)
	paint(model, "Ribs", Color3.fromHex(ribsHex), ribsMat)
	paint(model, "Face", Color3.fromHex(faceHex or bodyHex), if faceHex then Enum.Material.Neon else Enum.Material.SmoothPlastic)
	model.Parent = viewport
	local boxCFrame, size = model:GetBoundingBox()
	local fov = 40
	local distance = (size.Magnitude / 2) / math.tan(math.rad(fov / 2))
	local centre = boxCFrame.Position
	local camera = Instance.new("Camera")
	camera.Name = "PreviewCamera"
	camera.FieldOfView = fov
	camera.CFrame = CFrame.lookAt(centre + Vector3.new(0, size.Y * 0.3, -distance), centre)
	camera.Parent = viewport
	viewport.CurrentCamera = camera
end

local function fillSeedPicker(dev: Frame)
	local p = dev.SeedPicker
	p.Title.Text = "Plant in slot 1 🌱"
	local list = p.List
	local counts = { 3, 2, 1, 1, 1, 1, 1 }
	local rows = {}
	for i, crop in ipairs(Content.Crops) do
		local row = list.RowTemplate:Clone()
		row.Name = "Row_" .. crop.id
		row.Visible = true
		row.NameLabel.Text = crop.displayName
		row.MoonLabel.Text = "🌙"
		row.MoonLabel.Visible = crop.moon
		row.CountLabel.Text = "x" .. tostring(counts[i] or 1)
		row.PlantButton.Text = "Plant"
		row.Parent = list
		table.insert(rows, row)
	end
	layoutRows(list, list.RowLayout, rows)
end

local function fillShop(dev: Frame)
	local p = dev.ShopPanel
	p.RestockLabel.Text = "Next delivery 4:12"
	local list = p.List
	local rows = {}
	for i, crop in ipairs(Content.Crops) do
		local row = list.RowTemplate:Clone()
		row.Name = "Row_" .. crop.id
		row.Visible = true
		row.NameLabel.Text = crop.displayName .. (if crop.moon then " 🌙" else "")
		row.PriceLabel.Text = fmt(crop.seedPrice) .. " 🟡"
		row.LeftLabel.Text = "x" .. tostring(crop.stockMax) .. " left"
		row.BuyButton.Text = "Buy"
		if i >= 4 then
			dim(row.BuyButton)
		end
		row.Parent = list
		table.insert(rows, row)
	end
	layoutRows(list, list.RowLayout, rows)
end

local function fillStore(dev: Frame)
	local p = dev.StorePanel
	local list = p.List
	local rows = {}
	local prices = { Growth2x = 299, ExtraSlot = 249, BrassCan = 149, CoinsS = 49, CoinsM = 149, CoinsL = 399, InstantGrow = 39 }
	local function add(key: string, name: string, blurb: string, owned: boolean)
		local row = list.RowTemplate:Clone()
		row.Name = "Row_" .. key
		row.Visible = true
		row.NameLabel.Text = name
		row.BlurbLabel.Text = blurb
		row.PriceLabel.Text = "R$ " .. tostring(prices[key] or 99)
		row.BuyButton.Text = if owned then "Owned ✅" else "Buy"
		if owned then
			dim(row.BuyButton)
		end
		row.Parent = list
		table.insert(rows, row)
	end
	for i, pass in ipairs(Products.Passes) do
		add(pass.key, pass.displayName, pass.blurb or "", i == 3)
	end
	for _, product in ipairs(Products.DevProducts) do
		add(product.key, product.displayName, product.blurb or "", false)
	end
	layoutRows(list, list.RowLayout, rows)
end

local function fillGift(dev: Frame)
	local tiles = dev.GiftPanel.Tiles
	for number, gift in ipairs(Content.GiftTiles) do
		local tile = tiles:FindFirstChild("Tile" .. number)
		if tile then
			tile.DayLabel.Text = "Day " .. number
			local text
			if gift.coins then
				text = fmt(gift.coins) .. " 🟡"
			else
				local n = gift.seeds or 1
				text = fmt(n) .. " " .. cropName(gift.cropId or "") .. (if n == 1 then " seed" else " seeds")
			end
			tile.GiftLabel.Text = text
			tile.CheckLabel.Text = "✅"
			tile.CheckLabel.Visible = number <= 2
			tile.TodayStroke.Enabled = number == 3
		end
	end
	dev.GiftPanel.ClaimButton.Text = "Collect Day 3 🎁"
end

local function fillIndex(dev: Frame)
	local panel = dev.IndexPanel
	local columns = Balance.Index.Columns
	local festival = Balance.Index.FestivalColumn
	local share = 1 / (#columns + 1)
	local function addHeader(column: string, text: string, order: number)
		local h = panel.Headers.RowTemplate:Clone()
		h.Name = "Header_" .. column
		h.Text = text
		h.Size = UDim2.fromScale(share, 1)
		h.LayoutOrder = order
		h.Visible = true
		h.Parent = panel.Headers
	end
	for order, column in ipairs(columns) do
		local mi = Content.MutationIndex[column]
		addHeader(column, if mi then Content.Mutations[mi].displayName else "Plain", order)
	end
	addHeader(festival, "Harvest Festival 2026", #columns + 1)
	local list = panel.List
	local grid, fcol = list.Grid, list.FestivalColumn
	local rowsN = #Content.Crops
	local canvas = math.max(1, rowsN * 0.45)
	local gapX, gapY = 0.015, 0.015 / canvas
	local cellHeight = (1 - gapY * (rowsN - 1)) / rowsN
	list.CanvasSize = UDim2.fromScale(0, canvas)
	grid.Size = UDim2.fromScale(1 - share, 1)
	fcol.Position = UDim2.fromScale(1 - share, 0)
	fcol.Size = UDim2.fromScale(share, 1)
	grid.CellLayout.FillDirectionMaxCells = #columns
	grid.CellLayout.CellPadding = UDim2.fromScale(gapX, gapY)
	grid.CellLayout.CellSize = UDim2.fromScale((1 - gapX * (#columns - 1)) / #columns, cellHeight)
	fcol.CellLayout.CellPadding = UDim2.fromScale(0, gapY)
	fcol.CellLayout.CellSize = UDim2.fromScale(1 - gapX * (#columns - 1), cellHeight)
	local function addCell(crop: any, column: string, parent: Instance, order: number, filled: boolean)
		local cell = grid.RowTemplate:Clone()
		cell.Name = "Cell_" .. crop.id .. "_" .. column
		cell.LayoutOrder = order
		cell.Visible = true
		cell.NameLabel.Text = crop.displayName
		cell.LbsLabel.Text = if filled then fmt(812 + order * 37) .. " lbs" else "Grow one 🌱"
		local mi = Content.MutationIndex[column]
		stagePreview(cell.Viewport, crop, if mi then Content.Mutations[mi] else nil)
		cell.Parent = parent
	end
	for cropIndex, crop in ipairs(Content.Crops) do
		for columnIndex, column in ipairs(columns) do
			addCell(crop, column, grid, (cropIndex - 1) * #columns + columnIndex, (cropIndex + columnIndex) % 3 == 0)
		end
		addCell(crop, festival, fcol, cropIndex, false)
	end
	panel.CompletionLabel.Text = "Index 25%"
end

local function fillHud(dev: Frame)
	local hud = dev.Hud
	hud.CoinsLabel.Text = "🟡 12,345"
	hud.BagButton.Text = "🌱 7"
	hud.TokensLabel.Text = "⚡ 2"
	hud.TokensLabel.Visible = true
	hud.CueLabel.Text = "Buy a seed at the stall 🌱"
	hud.CueLabel.Visible = true
	hud.ButtonBar.ShopButton.Pulse.Enabled = true
	hud.ButtonBar.ShopButton.Pulse.Transparency = 0.15
end

local function fillOverlays(dev: Frame)
	local card = dev.HarvestCard
	card.WeightLabel.Text = "1,842 lbs!"
	card.MutationLabel.Text = "Golden! ×3 ✨"
	card.CoinsLabel.Text = "+5,526 🟡"
	dev.ShoutBanner.ShoutLabel.Text = "Partydude896 set a fair record: 1,842 lbs! 🏆"
	local stack = dev.ToastStack
	for i, text in ipairs({ "Fresh seeds at the stall 🌱", "Day 3 gift collected 🎁", "Slot 2 is ready 🌱" }) do
		local toast = stack.RowTemplate:Clone()
		toast.Name = "Toast"
		toast.Text = text
		toast.LayoutOrder = i
		toast.Visible = true
		toast.Parent = stack
	end
	dev.WaitingFrame.WaitingLabel.Text = "The fair is full right now 🎪 Your patch opens soon"
end

local rig = Instance.new("ScreenGui")
rig.Name = "ZZ_UiPreview"
rig.ResetOnSpawn = false
rig.IgnoreGuiInset = true
rig.DisplayOrder = 50
rig.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
local backdrop = Instance.new("Frame")
backdrop.Name = "Backdrop"
backdrop.Size = UDim2.fromScale(1, 1)
backdrop.BackgroundColor3 = Color3.fromHex("#262626")
backdrop.BorderSizePixel = 0
backdrop.Parent = rig

for _, spec in ipairs(devices) do
	local dev = Instance.new("Frame")
	dev.Name = "Device_" .. spec.id
	dev.Position = UDim2.fromOffset(spec.x, spec.y)
	dev.Size = UDim2.fromOffset(spec.w, spec.h)
	dev.BackgroundColor3 = Color3.fromHex("#f3d9a4")
	dev.BorderSizePixel = 0
	dev.ClipsDescendants = true
	local grass = Instance.new("Frame")
	grass.Name = "SceneGrass"
	grass.Position = UDim2.fromScale(0, 0.55)
	grass.Size = UDim2.fromScale(1, 0.45)
	grass.BackgroundColor3 = Color3.fromHex("#7da34a")
	grass.BorderSizePixel = 0
	grass.ZIndex = 0
	grass.Parent = dev
	for _, child in ipairs(real:GetChildren()) do
		if child:IsA("GuiObject") then
			child:Clone().Parent = dev
		end
	end
	fillSeedPicker(dev)
	fillShop(dev)
	fillStore(dev)
	fillGift(dev)
	fillIndex(dev)
	fillHud(dev)
	fillOverlays(dev)
	dev.ToastStack.Visible = false
	for _, name in ipairs(spec.show) do
		dev[name].Visible = true
	end
	dev.Parent = rig
end
rig.Parent = StarterGui
return string.format("rig %s built: %d devices, %d descendants", SHEET, #devices, #rig:GetDescendants())
