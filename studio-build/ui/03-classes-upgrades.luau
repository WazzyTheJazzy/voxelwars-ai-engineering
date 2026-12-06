-- VoxelWars UI replay, chunk 03: HubPanels.ClassesPanel (4x2) and HubPanels.UpgradesPanel (3x2). Needs 00 and 02.
-- Sample rows mirror Config.Meta (architecture-hub rev 2); MetaUI rewrites every card from the snapshot.
-- Card buttons are >= 44 px tall at 844x390. Price text is white with a black outline on every colour.
assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704)
local P = assert(_G.VWUI, "run ui/00-prelude.luau first")
local C = P.C
local gui = game:GetService("StarterGui"):FindFirstChild("HubPanels")
assert(gui and P.panel, "run ui/02 first")

-- Classes ---------------------------------------------------------------------------------------
-- { id, name, perk line, button text, button colour key, owned, kit icon keys }
local CLASSES = {
	{ "Brawler", "Brawler", "Steak x2", "EQUIPPED", "slate3", true, { "Item_Steak", "Item_WoodSword", "Item_Wool" } },
	{ "Builder", "Builder", "Extra blocks", "1,000g", "gold", false, { "Item_Wool", "Item_Wood", "Item_Shears" } },
	{ "Miner", "Miner", "Pickaxe", "2,000g", "gold", false, { "Item_WoodPickaxe", "Item_Steak", "Item_Wool" } },
	{ "Scout", "Scout", "Fast, fragile", "3,000g", "gold", false, { "Item_Boots", "Item_Steak", "Item_Wool" } },
	{ "Knight", "Knight", "Chain armour", "4,500g", "gold", false, { "Item_ChainArmor", "Item_WoodSword", "Item_Wool" } },
	{ "Forager", "Forager", "Axe + steak", "Reach LV 10", "slate3", false, { "Item_IronAxe", "Item_Steak", "Item_Wool" } },
	{ "Medic", "Medic", "Golden apple", "6,000g", "gold", false, { "Item_GoldenApple", "Item_Steak", "Item_Wool" } },
	{ "Tank", "Tank", "Tough, slow", "500 Gems", "gem", false, { "Item_IronArmor", "Item_Steak", "Item_Wool" } },
}
local cp, cb = P.panel("ClassesPanel", "CLASSES", C.tClasses, "Classes")
for i, row in CLASSES do
	local col, r = (i - 1) % 4, (i - 1) // 4
	local card = P.frame("ClassCard_" .. row[1], UDim2.fromScale(col * 0.2525, r * 0.51), UDim2.fromScale(0.2425, 0.49), C.slate2, nil)
	P.border(card, if row[6] then 3 else 2, if row[6] then C.gold else C.edge)
	card:SetAttribute("ClassId", row[1])
	local ic = P.icon("Icon", "Class_" .. row[1], UDim2.fromScale(0.04, 0.04), UDim2.fromScale(0.36, 0.36), card,
		{ SizeConstraint = Enum.SizeConstraint.RelativeYY, BackgroundTransparency = 0, BackgroundColor3 = C.edge })
	P.icon("Lock", "Lock", UDim2.fromScale(0.62, 0.62), UDim2.fromScale(0.42, 0.42), ic, { Visible = not row[6], ZIndex = 3 })
	P.label("ClassName", row[2], UDim2.fromScale(0.36, 0.03), UDim2.fromScale(0.62, 0.19), card, { MaxText = 20 })
	P.label("Perk", row[3], UDim2.fromScale(0.36, 0.22), UDim2.fromScale(0.62, 0.17), card, { MaxText = 15, TextColor3 = C.textDim })
	local kit = P.frame("Kit", UDim2.fromScale(0.04, 0.43), UDim2.fromScale(0.92, 0.16), nil, card)
	for k = 1, 3 do
		P.icon("Kit" .. k, row[7][k], UDim2.fromScale((k - 1) * 0.2, 0), UDim2.fromScale(1, 1), kit,
			{ SizeConstraint = Enum.SizeConstraint.RelativeYY, BackgroundTransparency = 0, BackgroundColor3 = C.slate3 })
	end
	P.button("BuyButton", row[4], UDim2.fromScale(0.04, 0.62), UDim2.fromScale(0.92, 0.36), (C :: any)[row[5]], card,
		{ MaxText = 20, Max = Vector2.new(4096, 52) })
	card.Parent = cb
end
cp.Parent = gui

-- Upgrades --------------------------------------------------------------------------------------
-- { id, name, max level, current level, next effect, button text, colour key }
local UPGRADES = {
	{ "StartBlocks", "Block Pouch", 3, 1, "Next: 16 blocks at start", "1,500g", "gold" },
	{ "StartIron", "Iron Purse", 3, 0, "Next: +4 iron (Bed Wars)", "500g", "gold" },
	{ "SharpStart", "Sharp Start", 1, 0, "Stone sword every life", "3,500g", "gold" },
	{ "ToughSkin", "Tough Skin", 2, 0, "Next: +5 health", "1,500g", "gold" },
	{ "ApplePouch", "Apple Pouch", 1, 1, "Golden apple at start", "MAX", "slate3" },
	{ "GoldRush", "Gold Rush", 5, 0, "Next: +5% gold from matches", "800g", "gold" },
}
local up, ub = P.panel("UpgradesPanel", "UPGRADES", C.tUpgrades, "Upgrades")
for i, row in UPGRADES do
	local col, r = (i - 1) % 3, (i - 1) // 3
	local card = P.frame("UpgradeCard_" .. row[1], UDim2.fromScale(col * 0.338, r * 0.515), UDim2.fromScale(0.324, 0.485), C.slate2, nil)
	P.border(card, 2, C.edge)
	card:SetAttribute("UpgradeId", row[1])
	P.icon("Icon", "Upgrade_" .. row[1], UDim2.fromScale(0.03, 0.05), UDim2.fromScale(0.36, 0.36), card,
		{ SizeConstraint = Enum.SizeConstraint.RelativeYY, BackgroundTransparency = 0, BackgroundColor3 = C.edge })
	P.label("UpgradeName", row[2], UDim2.fromScale(0.25, 0.04), UDim2.fromScale(0.72, 0.2), card, { MaxText = 20 })
	local pips = P.frame("Pips", UDim2.fromScale(0.25, 0.27), UDim2.fromScale(0.6, 0.12), nil, card)
	for k = 1, 5 do
		local pip = P.frame("Pip" .. k, UDim2.fromScale((k - 1) * 0.16, 0), UDim2.fromScale(1, 1),
			if k <= row[4] then C.gold else C.bar, pips, { SizeConstraint = Enum.SizeConstraint.RelativeYY, Visible = k <= row[3] })
		P.border(pip, 2)
	end
	P.label("Effect", row[5], UDim2.fromScale(0.03, 0.43), UDim2.fromScale(0.94, 0.17), card, { MaxText = 15, TextColor3 = C.textDim })
	P.button("BuyButton", row[6], UDim2.fromScale(0.03, 0.62), UDim2.fromScale(0.94, 0.36), (C :: any)[row[7]], card,
		{ MaxText = 20, Max = Vector2.new(4096, 52) })
	card.Parent = ub
end
up.Parent = gui

return "ClassesPanel + UpgradesPanel, HubPanels descendants=" .. #gui:GetDescendants()
