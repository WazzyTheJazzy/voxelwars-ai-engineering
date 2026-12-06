-- VoxelWars UI replay, chunk 04: HubPanels.LockerPanel, HubPanels.ShopPanel and HubPanels.Templates.ItemCard.
-- Needs 00 and 02. Sample cards carry attribute Sample = true; MetaUI destroys them on its first fill.
assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704)
local P = assert(_G.VWUI, "run ui/00-prelude.luau first")
local C = P.C
local gui = game:GetService("StarterGui"):FindFirstChild("HubPanels")
assert(gui and P.panel, "run ui/02 first")

-- Templates folder (hidden GuiObjects that MetaUI clones) ---------------------------------------
local templates = gui:FindFirstChild("Templates")
if not templates then
	templates = P.new("Folder", { Name = "Templates", Parent = gui })
end
local old = templates:FindFirstChild("ItemCard")
if old then old:Destroy() end

-- ItemCard: a cosmetic in the Locker grid (also reused by the Index grid's found cells).
function P.itemCard(name: string, iconKey: string, itemName: string, rarity: string, rarityColor: Color3, state: string, equipped: boolean)
	local card = P.new("TextButton", {
		Name = name, Text = "", AutoButtonColor = true, BorderSizePixel = 0, BackgroundColor3 = C.slate2,
		Size = UDim2.fromOffset(140, 100),
	})
	P.border(card, if equipped then 3 else 2, if equipped then C.gold else C.edge)
	local ic = P.icon("Icon", iconKey, UDim2.fromOffset(6, 6), UDim2.fromOffset(40, 40), card,
		{ BackgroundTransparency = 0, BackgroundColor3 = C.edge })
	P.icon("Lock", "Lock", UDim2.fromScale(0.55, 0.55), UDim2.fromScale(0.5, 0.5), ic, { Visible = state == "Locked", ZIndex = 3 })
	P.label("ItemName", itemName, UDim2.fromOffset(52, 4), UDim2.new(1, -56, 0, 40), card, { MaxText = 16 })
	P.label("Rarity", rarity, UDim2.fromOffset(52, 46), UDim2.new(1, -56, 0, 18), card, { MaxText = 15, TextColor3 = rarityColor })
	P.label("State", if state == "Locked" then "Wood Crate" else state, UDim2.fromOffset(6, 70), UDim2.new(1, -12, 0, 24), card,
		{ MaxText = 15, TextColor3 = if equipped then C.gold else C.textDim })
	return card
end
local tplCard = P.itemCard("ItemCard", "", "Item name", "Common", C.rCommon, "Tap to wear", false)
tplCard.Visible = false
tplCard.Parent = templates

-- Locker ----------------------------------------------------------------------------------------
local SLOTS = {
	{ "Head", "Head" }, { "NameColor", "Name Color" }, { "Title", "Title" }, { "Frame", "Frame" },
	{ "KillMessage", "Kill Message" }, { "DropTrail", "Drop Trail" }, { "Cape", "Cape" },
}
local lp, lb = P.panel("LockerPanel", "LOCKER", C.tLocker, "Locker")
local tabs = P.new("ScrollingFrame", {
	Name = "Tabs", Position = UDim2.fromScale(0, 0), Size = UDim2.fromScale(0.2, 1), BackgroundTransparency = 1,
	BorderSizePixel = 0, ScrollBarThickness = 4, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollingDirection = Enum.ScrollingDirection.Y,
})
P.new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder, Parent = tabs })
for i, s in SLOTS do
	local selected = i == 1
	local t = P.new("TextButton", {
		Name = s[1] .. "Tab", Text = "", LayoutOrder = i, Size = UDim2.new(1, -8, 0, 44), BorderSizePixel = 0,
		BackgroundColor3 = if selected then C.gold else C.slate3, AutoButtonColor = true,
	})
	P.border(t, 2)
	P.icon("Icon", "Slot_" .. s[1], UDim2.new(0, 6, 0.5, 0), UDim2.fromOffset(24, 24), t, { AnchorPoint = Vector2.new(0, 0.5) })
	P.label("Label", s[2], UDim2.fromOffset(34, 6), UDim2.new(1, -38, 1, -12), t, { MaxText = 16 })
	t.Parent = tabs
end
tabs.Parent = lb

local grid = P.new("ScrollingFrame", {
	Name = "ItemGrid", Position = UDim2.fromScale(0.21, 0), Size = UDim2.fromScale(0.43, 1), BackgroundTransparency = 1,
	BorderSizePixel = 0, ScrollBarThickness = 4, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollingDirection = Enum.ScrollingDirection.Y,
})
P.new("UIGridLayout", {
	CellSize = UDim2.new(0.5, -6, 0, 100), CellPadding = UDim2.fromOffset(4, 4), SortOrder = Enum.SortOrder.LayoutOrder,
	Parent = grid,
})
local SAMPLES = {
	{ "Head_PumpkinHat", "Pumpkin Hat", "Common", C.rCommon, "Equipped", true },
	{ "Head_Beanie", "Beanie", "Common", C.rCommon, "Tap to wear", false },
	{ "Head_KnightHelm", "Knight Helm", "Rare", C.rRare, "Locked", false },
	{ "Head_Crown", "Crown", "Legendary", C.rLegendary, "Locked", false },
}
for i, s in SAMPLES do
	local card = P.itemCard("ItemCard_" .. s[1], "Cos_" .. s[1], s[2], s[3], s[4], s[5], s[6])
	if s[1] == "Head_Crown" then (card:FindFirstChild("State") :: TextLabel).Text = "Gem Crate" end
	card.LayoutOrder = i
	card:SetAttribute("Sample", true)
	card.Parent = grid
end
grid.Parent = lb

local seen = P.new("ViewportFrame", {
	Name = "SeenByOthers", Position = UDim2.fromScale(0.65, 0), Size = UDim2.fromScale(0.35, 0.7),
	BackgroundColor3 = P.hex("#9ccbf3"), BorderSizePixel = 0, Ambient = Color3.fromRGB(200, 200, 200),
	LightColor = Color3.fromRGB(255, 240, 220), LightDirection = Vector3.new(-1, -1, -1),
})
P.border(seen, 2)
P.label("Caption", "Seen by others", UDim2.fromOffset(6, 4), UDim2.new(1, -12, 0, 20), seen, { MaxText = 16 })
seen.Parent = lb
local foot = P.frame("Footer", UDim2.fromScale(0.65, 0.73), UDim2.fromScale(0.35, 0.27), nil, lb)
P.label("Hint", "Hats and masks on your head", UDim2.fromScale(0, 0), UDim2.fromScale(1, 0.55), foot, { MaxText = 16, TextColor3 = C.textDim })
P.label("AccountLevel", "Account LV 3", UDim2.fromScale(0, 0.55), UDim2.fromScale(1, 0.45), foot, { MaxText = 18 })
lp.Parent = gui

-- Shop ------------------------------------------------------------------------------------------
local sp, sb = P.panel("ShopPanel", "SHOP", C.tShop, "Shop")
local feat = P.frame("FeaturedCard", UDim2.fromScale(0, 0), UDim2.fromScale(0.4, 0.86), C.slate2, nil)
P.border(feat, 2, C.edge)
P.label("Header", "THIS WEEK", UDim2.fromScale(0.05, 0.03), UDim2.fromScale(0.9, 0.12), feat, { MaxText = 18, TextColor3 = C.gold })
P.icon("Icon", "Cos_Cape_Autumn", UDim2.fromScale(0.05, 0.17), UDim2.fromScale(0.4, 0.4), feat,
	{ SizeConstraint = Enum.SizeConstraint.RelativeYY, BackgroundTransparency = 0, BackgroundColor3 = C.edge })
P.label("ItemName", "Autumn Cape", UDim2.fromScale(0.5, 0.17), UDim2.fromScale(0.47, 0.14), feat, { MaxText = 20 })
P.label("Rarity", "Uncommon", UDim2.fromScale(0.5, 0.32), UDim2.fromScale(0.47, 0.1), feat, { MaxText = 16, TextColor3 = C.rUncommon })
P.label("Slot", "Cape", UDim2.fromScale(0.5, 0.43), UDim2.fromScale(0.47, 0.1), feat, { MaxText = 16, TextColor3 = C.textDim })
P.label("EndsIn", "New item in 3d", UDim2.fromScale(0.05, 0.6), UDim2.fromScale(0.9, 0.11), feat, { MaxText = 16, TextColor3 = C.textDim })
P.button("BuyButton", "900g", UDim2.fromScale(0.05, 0.74), UDim2.fromScale(0.9, 0.22), C.gold, feat, { MaxText = 22, Max = Vector2.new(4096, 56) })
feat.Parent = sb
local PACKS = { { "GemPouch", "80 Gems" }, { "GemSack", "250 Gems" }, { "GemChest", "550 Gems" }, { "GemVault", "1,200 Gems" } }
for i, pk in PACKS do
	local col, r = (i - 1) % 2, (i - 1) // 2
	local card = P.frame("PackCard_" .. pk[1], UDim2.fromScale(0.42 + col * 0.295, r * 0.44), UDim2.fromScale(0.285, 0.42), C.slate2, nil)
	P.border(card, 2, C.edge)
	card:SetAttribute("PackKey", pk[1])
	P.icon("Icon", "Pack_" .. pk[1], UDim2.fromScale(0.04, 0.06), UDim2.fromScale(0.44, 0.44), card,
		{ SizeConstraint = Enum.SizeConstraint.RelativeYY })
	P.label("Amount", pk[2], UDim2.fromScale(0.3, 0.08), UDim2.fromScale(0.66, 0.38), card, { MaxText = 20, TextColor3 = C.gem })
	P.button("BuyButton", "Coming soon", UDim2.fromScale(0.04, 0.54), UDim2.fromScale(0.92, 0.42), C.slate3, card,
		{ MaxText = 18, Max = Vector2.new(4096, 52) })
	card.Parent = sb
end
P.label("Footer", "Gems never expire", UDim2.fromScale(0, 0.89), UDim2.fromScale(1, 0.11), sb,
	{ MaxText = 16, TextColor3 = C.textDim, TextXAlignment = Enum.TextXAlignment.Center })
sp.Parent = gui

return "LockerPanel + ShopPanel, HubPanels descendants=" .. #gui:GetDescendants()
