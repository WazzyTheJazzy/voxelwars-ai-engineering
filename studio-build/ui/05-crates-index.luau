-- VoxelWars UI replay, chunk 05: HubPanels.CratesPanel, HubPanels.IndexPanel, HubPanels.Templates.IndexCell.
-- Needs 00, 02 and 04. Odds rows show all six rarities before the button ("not in this crate" where 0);
-- Gem Crate shows BlockedNote and hides OpenButton when PaidRandomAllowed == false (MetaUI).
assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704)
local P = assert(_G.VWUI, "run ui/00-prelude.luau first")
local C = P.C
local gui = game:GetService("StarterGui"):FindFirstChild("HubPanels")
assert(gui and P.panel and gui:FindFirstChild("Templates"), "run ui/02 and ui/04 first")

-- Crates ----------------------------------------------------------------------------------------
local RARITIES = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic" }
local CRATES = {
	{ "Wood", "Wood Crate", "Open 250g", C.gold, { "62%", "26%", "9%", "3%", "", "" }, "Epic or better in 40 opens", "Duplicates refund 40-400g" },
	{ "Gem", "Gem Crate", "Open 100 Gems", C.gem, { "", "35%", "38%", "19%", "6.5%", "1.5%" }, "Legendary or better in 50 opens", "Duplicates refund 10-250 Gems" },
}
local kp, kb = P.panel("CratesPanel", "CRATES", C.tCrates, "Crates")
for i, c in CRATES do
	local card = P.frame("CrateCard_" .. c[1], UDim2.fromScale((i - 1) * 0.51, 0), UDim2.fromScale(0.49, 1), C.slate2, nil)
	P.border(card, 2, C.edge)
	card:SetAttribute("CrateId", c[1])
	P.icon("Picture", "Crate_" .. c[1], UDim2.fromScale(0.02, 0.03), UDim2.fromScale(0.42, 0.42), card,
		{ SizeConstraint = Enum.SizeConstraint.RelativeYY })
	P.label("CrateName", c[2], UDim2.fromScale(0.02, 0.47), UDim2.fromScale(0.32, 0.11), card, { MaxText = 20 })
	P.button("OpenButton", c[3], UDim2.fromScale(0.02, 0.62), UDim2.fromScale(0.32, 0.35), c[4], card,
		{ MaxText = 20, Max = Vector2.new(4096, 64) })
	P.label("BlockedNote", "Not available in your region", UDim2.fromScale(0.02, 0.62), UDim2.fromScale(0.32, 0.35), card,
		{ MaxText = 15, TextColor3 = C.textDim, Visible = false })
	local odds = P.frame("OddsTable", UDim2.fromScale(0.36, 0.03), UDim2.fromScale(0.62, 0.64), nil, card)
	P.label("Header", "Chance per open", UDim2.fromScale(0, 0), UDim2.fromScale(1, 0.14), odds, { MaxText = 15, TextColor3 = C.textDim })
	for r, rar in RARITIES do
		local row = P.frame("Row_" .. rar, UDim2.fromScale(0, 0.15 + (r - 1) * 0.142), UDim2.fromScale(1, 0.13), C.slate3, odds)
		local chance = c[5][r]
		P.label("Rarity", rar, UDim2.fromScale(0.03, 0), UDim2.fromScale(0.32, 1), row,
			{ MaxText = 15, TextColor3 = (C :: any)["r" .. rar] })
		P.label("Chance", if chance == "" then "not in this crate" else chance, UDim2.fromScale(0.36, 0), UDim2.fromScale(0.62, 1), row,
			{ MaxText = 15, TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = if chance == "" then C.textDim else C.text })
	end
	P.label("PityLine", c[6], UDim2.fromScale(0.36, 0.69), UDim2.fromScale(0.62, 0.13), card, { MaxText = 15, TextColor3 = C.gold })
	P.label("RefundLine", c[7], UDim2.fromScale(0.36, 0.84), UDim2.fromScale(0.62, 0.13), card, { MaxText = 15, TextColor3 = C.textDim })
	card.Parent = kb
end
kp.Parent = gui

-- Index cells -----------------------------------------------------------------------------------
local templates = gui:FindFirstChild("Templates")
local oldCell = templates:FindFirstChild("IndexCell")
if oldCell then oldCell:Destroy() end
function P.indexCell(name: string, iconKey: string, itemName: string, where: string, found: boolean)
	local cell = P.frame(name, UDim2.new(), UDim2.fromOffset(140, 80), if found then C.slate2 else C.edge, nil)
	P.border(cell, 2, if found then C.edge else C.slate3)
	P.icon("Icon", iconKey, UDim2.fromOffset(6, 6), UDim2.fromOffset(32, 32), cell,
		{ ImageColor3 = if found then Color3.new(1, 1, 1) else Color3.fromRGB(20, 22, 30) })
	P.label("ItemName", itemName, UDim2.fromOffset(44, 4), UDim2.new(1, -48, 0, 36), cell,
		{ MaxText = 15, TextColor3 = if found then C.text else C.textDim })
	P.label("Where", where, UDim2.fromOffset(6, 44), UDim2.new(1, -12, 0, 30), cell, { MaxText = 15, TextColor3 = C.textDim })
	return cell
end
local tplCell = P.indexCell("IndexCell", "", "Item name", "Wood Crate", true)
tplCell.Visible = false
tplCell.Parent = templates

-- Index -----------------------------------------------------------------------------------------
local PAGES = {
	{ "Classes", "Classes", "1/8" }, { "Head", "Head", "2/5" }, { "NameColor", "Name Color", "0/5" },
	{ "Title", "Title", "1/6" }, { "Frame", "Frame", "0/4" }, { "KillMessage", "Kill Message", "0/5" },
	{ "DropTrail", "Drop Trail", "0/5" }, { "Cape", "Cape", "1/6" }, { "All", "All", "5/44" },
}
local ip, ib = P.panel("IndexPanel", "INDEX", C.tIndex, "Index")
local pages = P.new("ScrollingFrame", {
	Name = "Pages", Position = UDim2.fromScale(0, 0), Size = UDim2.fromScale(0.22, 1), BackgroundTransparency = 1,
	BorderSizePixel = 0, ScrollBarThickness = 4, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollingDirection = Enum.ScrollingDirection.Y,
})
P.new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder, Parent = pages })
for i, pg in PAGES do
	local t = P.new("TextButton", {
		Name = pg[1] .. "Tab", Text = "", LayoutOrder = i, Size = UDim2.new(1, -8, 0, 44), BorderSizePixel = 0,
		BackgroundColor3 = if i == 2 then C.gold else C.slate3, AutoButtonColor = true,
	})
	P.border(t, 2)
	P.label("Label", pg[2], UDim2.fromOffset(6, 6), UDim2.new(0.72, -6, 1, -12), t, { MaxText = 16 })
	P.label("Count", pg[3], UDim2.new(0.72, 0, 0, 6), UDim2.new(0.28, -6, 1, -12), t,
		{ MaxText = 15, TextXAlignment = Enum.TextXAlignment.Right })
	t.Parent = pages
end
pages.Parent = ib

local prog = P.frame("Progress", UDim2.fromScale(0.23, 0), UDim2.fromScale(0.77, 0.13), nil, ib)
P.label("Text", "Head: 2 / 5 found", UDim2.fromScale(0, 0), UDim2.fromScale(0.45, 1), prog, { MaxText = 18 })
P.bar("Bar", UDim2.fromScale(0.47, 0.3), UDim2.fromScale(0.53, 0.4), C.tIndex, 0.4, prog)
local reward = P.frame("PageReward", UDim2.fromScale(0.23, 0.15), UDim2.fromScale(0.77, 0.2), C.slate2, ib)
P.border(reward, 2, C.edge)
P.icon("Icon", "Gems", UDim2.new(0, 6, 0.5, 0), UDim2.fromOffset(28, 28), reward, { AnchorPoint = Vector2.new(0, 0.5) })
P.label("Text", "Find 3 of 5: +10 Gems", UDim2.fromOffset(40, 4), UDim2.new(0.68, -40, 1, -8), reward, { MaxText = 18 })
P.button("ClaimButton", "Claim", UDim2.new(1, -4, 0.5, 0), UDim2.fromScale(0.28, 1), C.gem, reward,
	{ AnchorPoint = Vector2.new(1, 0.5), MaxText = 20, Max = Vector2.new(200, 52) })
local igrid = P.new("ScrollingFrame", {
	Name = "IndexGrid", Position = UDim2.fromScale(0.23, 0.38), Size = UDim2.fromScale(0.77, 0.62), BackgroundTransparency = 1,
	BorderSizePixel = 0, ScrollBarThickness = 4, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollingDirection = Enum.ScrollingDirection.Y,
})
P.new("UIGridLayout", {
	CellSize = UDim2.new(0.25, -6, 0, 80), CellPadding = UDim2.fromOffset(4, 4), SortOrder = Enum.SortOrder.LayoutOrder,
	Parent = igrid,
})
local CELLS = {
	{ "Head_PumpkinHat", "Pumpkin Hat", "Wood Crate", true }, { "Head_Beanie", "Beanie", "Wood Crate", true },
	{ "Head_KnightHelm", "Knight Helm", "Wood or Gem Crate", false }, { "Head_Crown", "Crown", "Gem Crate", false },
	{ "Head_FlameHalo", "Flame Halo", "Gem Crate", false },
}
for i, c in CELLS do
	local cell = P.indexCell("IndexCell_" .. c[1], "Cos_" .. c[1], c[2], c[3], c[4])
	cell.LayoutOrder = i
	cell:SetAttribute("Sample", true)
	cell.Parent = igrid
end
igrid.Parent = ib
ip.Parent = gui

return "CratesPanel + IndexPanel, HubPanels descendants=" .. #gui:GetDescendants()
