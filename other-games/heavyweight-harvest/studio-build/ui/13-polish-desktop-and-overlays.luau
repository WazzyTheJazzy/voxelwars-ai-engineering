-- 13-polish-desktop-and-overlays.luau: ui-designer, cycle 1, step 4b. Round two of fixes from the preview
-- rig (667x339 phone, 1650x1153 desktop):
--  1. The bag button was centred on its 0.085 height, but the 60 px cap on a big screen shortened it, so
--     it sat lower than the coin and tokens pills. It is now anchored (0.5, 0): top edge aligned with the
--     pills at every size (a press then shrinks it toward its top-centre).
--  2. Overlay stack, no overlap and no cut-off coin pill: shout banner (0.62 wide, starts right of the
--     coin pill) at the top 0.02, harvest card 0.14, toasts under the card 0.44.
--  3. Bigger text ceilings for big screens (rows are 0.22 of the panel height = about 140 px on a
--     desktop, so 24 px text looked lost): names 30, prices 28, buttons 30 and larger button caps; the
--     phone sizes do not change (they are set by the 14 px floor and the row height, not the ceiling).
--  4. Index cell proportions (art 0.52, caption below), headers up to 22.
-- Text-size ceilings, size caps, anchors, positions and sizes in Scale only; nothing behavioural.
-- Run through execute_luau, datamodel_type "Edit".
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
local gui = game:GetService("StarterGui"):FindFirstChild("GardenGui")
assert(gui and gui:IsA("ScreenGui"), "no StarterGui.GardenGui")

local function find(root: Instance, path: string): any
	local cur = root
	for part in string.gmatch(path, "[^%.]+") do
		local nxt = cur:FindFirstChild(part)
		assert(nxt, "missing " .. path .. " at " .. part)
		cur = nxt
	end
	return cur
end
local function textMax(o: Instance, maxSize: number)
	local t = o:FindFirstChildOfClass("UITextSizeConstraint")
	assert(t, o:GetFullName() .. " has no UITextSizeConstraint")
	t.MaxTextSize = maxSize
end
local function sizeMax(o: Instance, maxSize: Vector2)
	local s = o:FindFirstChildOfClass("UISizeConstraint")
	assert(s, o:GetFullName() .. " has no UISizeConstraint")
	s.MaxSize = maxSize
end
local BUTTON_MAX = Vector2.new(190, 76)

-- 1. HUD
local bag = find(gui, "Hud.BagButton")
bag.AnchorPoint = Vector2.new(0.5, 0)
bag.Position = UDim2.fromScale(0.2 + 0.11 / 2, 0.02)
textMax(find(gui, "Hud.CoinsLabel"), 34)
textMax(bag, 32)
textMax(find(gui, "Hud.TokensLabel"), 32)
textMax(find(gui, "Hud.CueLabel"), 32)

-- 2. Overlay stack
local banner = find(gui, "ShoutBanner")
banner.Position = UDim2.fromScale(0.5, 0.02)
banner.Size = UDim2.fromScale(0.62, 0.09)
local bannerLimit = banner:FindFirstChildOfClass("UISizeConstraint")
bannerLimit.MinSize = Vector2.new(0, 40)
gui.HarvestCard.Position = UDim2.fromScale(0.5, 0.14)
gui.ToastStack.Position = UDim2.fromScale(0.5, 0.44)

-- 3. Panels: title, rows
for _, name in ipairs({ "SeedPicker", "ShopPanel", "GiftPanel", "IndexPanel", "StorePanel" }) do
	textMax(find(gui, name .. ".Title"), 40)
end

local seedRow = find(gui, "SeedPicker.List.RowTemplate")
textMax(find(seedRow, "NameLabel"), 30)
textMax(find(seedRow, "MoonLabel"), 30)
textMax(find(seedRow, "CountLabel"), 24)
sizeMax(find(seedRow, "CountLabel"), Vector2.new(math.huge, 52))
textMax(find(seedRow, "PlantButton"), 30)
sizeMax(find(seedRow, "PlantButton"), BUTTON_MAX)
textMax(find(gui, "SeedPicker.ShopLinkButton"), 30)
sizeMax(find(gui, "SeedPicker.ShopLinkButton"), Vector2.new(360, 76))

local shopRow = find(gui, "ShopPanel.List.RowTemplate")
textMax(find(shopRow, "NameLabel"), 30)
textMax(find(shopRow, "PriceLabel"), 28)
textMax(find(shopRow, "LeftLabel"), 22)
sizeMax(find(shopRow, "LeftLabel"), Vector2.new(math.huge, 52))
textMax(find(shopRow, "BuyButton"), 30)
sizeMax(find(shopRow, "BuyButton"), BUTTON_MAX)
textMax(find(gui, "ShopPanel.RestockLabel"), 26)

local storeRow = find(gui, "StorePanel.List.RowTemplate")
textMax(find(storeRow, "NameLabel"), 30)
textMax(find(storeRow, "PriceLabel"), 28)
textMax(find(storeRow, "BlurbLabel"), 22)
textMax(find(storeRow, "BuyButton"), 30)
sizeMax(find(storeRow, "BuyButton"), BUTTON_MAX)

for number = 1, 7 do
	local tile = find(gui, "GiftPanel.Tiles.Tile" .. number)
	textMax(find(tile, "DayLabel"), 22)
	textMax(find(tile, "GiftLabel"), 28)
	textMax(find(tile, "CheckLabel"), 24)
end
textMax(find(gui, "GiftPanel.ClaimButton"), 30)
sizeMax(find(gui, "GiftPanel.ClaimButton"), Vector2.new(400, 76))

-- 4. Index cell and headers
textMax(find(gui, "IndexPanel.Headers.RowTemplate"), 22)
local cell = find(gui, "IndexPanel.List.Grid.RowTemplate")
cell.Viewport.Size = UDim2.fromScale(0.9, 0.52)
cell.NameLabel.Position = UDim2.fromScale(0.03, 0.56)
cell.NameLabel.Size = UDim2.fromScale(0.94, 0.22)
cell.LbsLabel.Position = UDim2.fromScale(0.03, 0.78)
cell.LbsLabel.Size = UDim2.fromScale(0.94, 0.2)

return "round two applied"
