-- 98b-verify-bindings.luau: ui-designer, cycle 1, step 4b. READ-ONLY. Proves that every GuiObject name
-- and class GardenController's findScreen() binds (53 Screen fields) and every child its row / cell / tile
-- cloning code reads still resolves in the polished tree, with the same class. Mirrors the controller's
-- need(parent, name, className) calls (mirror: src-mirror/StarterGui/GardenGui/GardenController.client.luau).
-- Run through execute_luau, datamodel_type "Edit".
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
local gui = game:GetService("StarterGui"):FindFirstChild("GardenGui")
assert(gui and gui:IsA("ScreenGui"), "no StarterGui.GardenGui")
local checks = {
	{ "Hud", "Frame" }, { "Hud.ButtonBar", "Frame" },
	{ "Hud.ButtonBar.ShopButton", "TextButton" }, { "Hud.ButtonBar.IndexButton", "TextButton" },
	{ "Hud.ButtonBar.GiftButton", "TextButton" }, { "Hud.ButtonBar.StoreButton", "TextButton" },
	{ "Hud.ButtonBar.ShopButton.Pulse", "UIStroke" }, { "Hud.ButtonBar.IndexButton.Pulse", "UIStroke" },
	{ "Hud.ButtonBar.GiftButton.Pulse", "UIStroke" }, { "Hud.ButtonBar.StoreButton.Pulse", "UIStroke" },
	{ "Hud.CoinsLabel", "TextLabel" }, { "Hud.BagButton", "TextButton" }, { "Hud.TokensLabel", "TextLabel" }, { "Hud.CueLabel", "TextLabel" },
	{ "SeedPicker", "Frame" }, { "SeedPicker.Title", "TextLabel" }, { "SeedPicker.CloseButton", "TextButton" },
	{ "SeedPicker.List", "ScrollingFrame" }, { "SeedPicker.List.RowLayout", "UIListLayout" }, { "SeedPicker.List.RowTemplate", "Frame" },
	{ "SeedPicker.List.RowTemplate.NameLabel", "TextLabel" }, { "SeedPicker.List.RowTemplate.MoonLabel", "TextLabel" },
	{ "SeedPicker.List.RowTemplate.CountLabel", "TextLabel" }, { "SeedPicker.List.RowTemplate.PlantButton", "TextButton" },
	{ "SeedPicker.EmptyLabel", "TextLabel" }, { "SeedPicker.ShopLinkButton", "TextButton" },
	{ "ShopPanel", "Frame" }, { "ShopPanel.Title", "TextLabel" }, { "ShopPanel.CloseButton", "TextButton" }, { "ShopPanel.RestockLabel", "TextLabel" },
	{ "ShopPanel.List", "ScrollingFrame" }, { "ShopPanel.List.RowLayout", "UIListLayout" }, { "ShopPanel.List.RowTemplate", "Frame" },
	{ "ShopPanel.List.RowTemplate.NameLabel", "TextLabel" }, { "ShopPanel.List.RowTemplate.PriceLabel", "TextLabel" },
	{ "ShopPanel.List.RowTemplate.LeftLabel", "TextLabel" }, { "ShopPanel.List.RowTemplate.BuyButton", "TextButton" },
	{ "GiftPanel", "Frame" }, { "GiftPanel.Title", "TextLabel" }, { "GiftPanel.CloseButton", "TextButton" },
	{ "GiftPanel.Tiles", "Frame" }, { "GiftPanel.ClaimButton", "TextButton" },
	{ "IndexPanel", "Frame" }, { "IndexPanel.Title", "TextLabel" }, { "IndexPanel.CloseButton", "TextButton" }, { "IndexPanel.CompletionLabel", "TextLabel" },
	{ "IndexPanel.Headers", "Frame" }, { "IndexPanel.Headers.RowTemplate", "TextLabel" },
	{ "IndexPanel.List", "ScrollingFrame" }, { "IndexPanel.List.Grid", "Frame" }, { "IndexPanel.List.Grid.CellLayout", "UIGridLayout" },
	{ "IndexPanel.List.Grid.RowTemplate", "Frame" }, { "IndexPanel.List.Grid.RowTemplate.Viewport", "ViewportFrame" },
	{ "IndexPanel.List.Grid.RowTemplate.NameLabel", "TextLabel" }, { "IndexPanel.List.Grid.RowTemplate.LbsLabel", "TextLabel" },
	{ "IndexPanel.List.FestivalColumn", "Frame" }, { "IndexPanel.List.FestivalColumn.CellLayout", "UIGridLayout" },
	{ "StorePanel", "Frame" }, { "StorePanel.Title", "TextLabel" }, { "StorePanel.CloseButton", "TextButton" }, { "StorePanel.EmptyLabel", "TextLabel" },
	{ "StorePanel.List", "ScrollingFrame" }, { "StorePanel.List.RowLayout", "UIListLayout" }, { "StorePanel.List.RowTemplate", "Frame" },
	{ "StorePanel.List.RowTemplate.NameLabel", "TextLabel" }, { "StorePanel.List.RowTemplate.BlurbLabel", "TextLabel" },
	{ "StorePanel.List.RowTemplate.PriceLabel", "TextLabel" }, { "StorePanel.List.RowTemplate.BuyButton", "TextButton" },
	{ "HarvestCard", "Frame" }, { "HarvestCard.WeightLabel", "TextLabel" }, { "HarvestCard.MutationLabel", "TextLabel" },
	{ "HarvestCard.CoinsLabel", "TextLabel" }, { "HarvestCard.Confetti", "Frame" },
	{ "ToastStack", "Frame" }, { "ToastStack.ToastLayout", "UIListLayout" }, { "ToastStack.RowTemplate", "TextLabel" },
	{ "ShoutBanner", "Frame" }, { "ShoutBanner.ShoutLabel", "TextLabel" },
	{ "WaitingFrame", "Frame" }, { "WaitingFrame.WaitingLabel", "TextLabel" },
}
for number = 1, 7 do
	local tile = "GiftPanel.Tiles.Tile" .. number
	table.insert(checks, { tile, "Frame" })
	table.insert(checks, { tile .. ".DayLabel", "TextLabel" })
	table.insert(checks, { tile .. ".GiftLabel", "TextLabel" })
	table.insert(checks, { tile .. ".CheckLabel", "TextLabel" })
	table.insert(checks, { tile .. ".TodayStroke", "UIStroke" })
end
local missing, wrong = {}, {}
for _, c in ipairs(checks) do
	local cur: Instance? = gui
	for part in string.gmatch(c[1], "[^%.]+") do
		cur = if cur then cur:FindFirstChild(part) else nil
	end
	if not cur then
		table.insert(missing, c[1])
	elseif not cur:IsA(c[2]) then
		table.insert(wrong, c[1] .. " is " .. cur.ClassName .. " not " .. c[2])
	end
end
local templates = 0
for _, o in ipairs(gui:GetDescendants()) do
	if o.Name == "RowTemplate" then
		templates += 1
	end
end
return string.format("%d bindings checked; missing=%d (%s); wrong class=%d (%s); RowTemplate prototypes=%d", #checks, #missing, table.concat(missing, ","), #wrong, table.concat(wrong, ","), templates)
