-- VoxelWars UI replay, chunk 01: StarterGui.HubHud (lobby HUD). Needs chunk 00 first.
-- Layout from the board at 844x390 (content area 844x332 under the 58 px top bar, CoreUISafeInsets):
-- wallet top-left, 2x2 station grid under it, Shop/Crates column top-right (ends above the jump zone),
-- goal chip, class strip and PLAY stacked bottom-centre. Scale sizes, UISizeConstraint caps for desktop.
-- Sample text is realistic so captures read true; MetaUI overwrites it from attributes.
assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704)
local P = assert(_G.VWUI, "run ui/00-prelude.luau first")
local C = P.C
local RYY = Enum.SizeConstraint.RelativeYY

local gui = P.screen("HubHud", 5)

-- Wallet ---------------------------------------------------------------------------------------
local wallet = P.frame("Wallet", UDim2.fromOffset(14, 4), UDim2.fromScale(1.024, 0.1325), C.chip, nil,
	{ SizeConstraint = RYY, BackgroundTransparency = 0.22 })
P.border(wallet, 2)
P.sizeC(wallet, 300, 44, 440, 56)
local gold = P.frame("Gold", UDim2.fromScale(0, 0), UDim2.fromScale(0.29, 1), nil, wallet)
P.icon("Icon", "Gold", UDim2.fromScale(0.04, 0.16), UDim2.fromScale(0.3, 0.68), gold)
P.label("Amount", "187g", UDim2.fromScale(0.38, 0.12), UDim2.fromScale(0.6, 0.76), gold, { MaxText = 22, TextColor3 = C.gold })
local gems = P.frame("Gems", UDim2.fromScale(0.3, 0), UDim2.fromScale(0.36, 1), nil, wallet)
P.icon("Icon", "Gems", UDim2.fromScale(0.02, 0.16), UDim2.fromScale(0.25, 0.68), gems)
P.label("Amount", "20", UDim2.fromScale(0.28, 0.12), UDim2.fromScale(0.36, 0.76), gems, { MaxText = 22, TextColor3 = C.gem })
P.button("AddButton", "+", UDim2.fromScale(1, 0), UDim2.fromScale(0.36, 1), C.gem, gems,
	{ AnchorPoint = Vector2.new(1, 0), MaxText = 24, Max = Vector2.new(56, 56) })
local level = P.frame("Level", UDim2.fromScale(0.66, 0), UDim2.fromScale(0.34, 1), nil, wallet)
P.label("Text", "LV 3", UDim2.fromScale(0.05, 0.12), UDim2.fromScale(0.36, 0.76), level, { MaxText = 22 })
P.bar("XpBar", UDim2.fromScale(0.43, 0.32), UDim2.fromScale(0.52, 0.36), C.xp, 0.56, level)
wallet.Parent = gui

-- Station buttons ------------------------------------------------------------------------------
local function hudButton(name: string, label: string, key: string, color: Color3, pos: UDim2, size: UDim2, badge: string)
	local b = P.new("TextButton", {
		Name = name, Text = "", Position = pos, Size = size, BackgroundColor3 = color, BorderSizePixel = 0,
		AutoButtonColor = true,
	})
	P.border(b, 3)
	P.aspect(b, 1)
	P.icon("Icon", key, UDim2.fromScale(0.14, 0.12), UDim2.fromScale(0.72, 0.72), b)
	P.label("Label", label, UDim2.new(0.5, 0, 1, 1), UDim2.fromScale(1.4, 0.3), b,
		{ AnchorPoint = Vector2.new(0.5, 0), TextXAlignment = Enum.TextXAlignment.Center, MaxText = 15 })
	P.badge(b, badge)
	return b
end

local grid = P.frame("LeftGrid", UDim2.fromOffset(14, 56), UDim2.fromScale(0.3554, 0.4458), nil, nil, { SizeConstraint = RYY })
P.sizeC(grid, 118, 148, 148, 186)
local bw, bh = 0.4407, 0.3514
hudButton("ClassesButton", "Classes", "Classes", C.tClasses, UDim2.fromScale(0, 0), UDim2.fromScale(bw, bh), "1").Parent = grid
hudButton("LockerButton", "Locker", "Locker", C.tLocker, UDim2.fromScale(0.5593, 0), UDim2.fromScale(bw, bh), "").Parent = grid
hudButton("UpgradesButton", "Upgrades", "Upgrades", C.tUpgrades, UDim2.fromScale(0, 0.5405), UDim2.fromScale(bw, bh), "").Parent = grid
hudButton("IndexButton", "Index", "Index", C.tIndex, UDim2.fromScale(0.5593, 0.5405), UDim2.fromScale(bw, bh), "2").Parent = grid
local slot5 = P.frame("ReservedSlot", UDim2.fromScale(0, 1.04), UDim2.fromScale(bw, bh), nil, grid)
slot5:SetAttribute("Note", "Held for Quests later; leave empty in v1")
grid.Parent = gui

local col = P.frame("RightColumn", UDim2.new(1, -14, 0, 4), UDim2.fromScale(0.1566, 0.4398), nil, nil,
	{ SizeConstraint = RYY, AnchorPoint = Vector2.new(1, 0) })
P.sizeC(col, 52, 146, 66, 185)
hudButton("ShopButton", "Shop", "Shop", C.tShop, UDim2.fromScale(0, 0), UDim2.fromScale(1, 0.3562), "").Parent = col
hudButton("CratesButton", "Crates", "Crates", C.tCrates, UDim2.fromScale(0, 0.5342), UDim2.fromScale(1, 0.3562), "1").Parent = col
col.Parent = gui

-- Goal chip ------------------------------------------------------------------------------------
local chip = P.frame("GoalChip", UDim2.new(0.5, 0, 1, -148), UDim2.fromScale(0.5, 0.0843), C.chip, nil,
	{ AnchorPoint = Vector2.new(0.5, 1), BackgroundTransparency = 0.22 })
P.border(chip, 2)
P.sizeC(chip, 300, 28, 480, 36)
P.icon("Icon", "Goal", UDim2.fromScale(0.015, 0.1), UDim2.fromScale(0.07, 0.8), chip)
P.label("Text", "Next: Builder class · 187 / 1,000g", UDim2.fromScale(0.095, 0.08), UDim2.fromScale(0.68, 0.84), chip, { MaxText = 18 })
P.bar("Bar", UDim2.fromScale(0.79, 0.34), UDim2.fromScale(0.19, 0.32), C.gold, 0.19, chip)
chip.Parent = gui

-- Class strip ----------------------------------------------------------------------------------
local strip = P.frame("ClassStrip", UDim2.new(0.5, 0, 1, -84), UDim2.fromScale(0.3555, 0.1386), C.slate, nil,
	{ AnchorPoint = Vector2.new(0.5, 1) })
P.border(strip, 3)
P.sizeC(strip, 280, 46, 360, 56)
local ci = P.icon("ClassIcon", "Class_Brawler", UDim2.fromScale(0.015, 0.09), UDim2.fromScale(0.127, 0.82), strip,
	{ BackgroundTransparency = 0, BackgroundColor3 = C.slate3, BorderSizePixel = 0 })
P.border(ci, 2)
P.label("Caption", "CLASS", UDim2.fromScale(0.16, 0.06), UDim2.fromScale(0.35, 0.4), strip, { MaxText = 14, TextColor3 = C.textDim })
P.label("ClassName", "Brawler", UDim2.fromScale(0.16, 0.44), UDim2.fromScale(0.36, 0.5), strip, { MaxText = 20 })
for i = 1, 3 do
	local s = P.frame("KitSlot" .. i, UDim2.fromScale(0.53 + (i - 1) * 0.15, 0.09), UDim2.fromScale(0.127, 0.82), C.slate3, strip)
	P.border(s, 2)
	P.icon("Icon", if i == 1 then "Item_Steak" else "", UDim2.fromScale(0.1, 0.1), UDim2.fromScale(0.8, 0.8), s)
	P.label("Count", if i == 1 then "2" else "", UDim2.fromScale(0.45, 0.5), UDim2.fromScale(0.55, 0.5), s,
		{ TextXAlignment = Enum.TextXAlignment.Right, MaxText = 14, ZIndex = 3 })
end
strip.Parent = gui

-- PLAY -----------------------------------------------------------------------------------------
local play = P.button("PlayButton", "PLAY", UDim2.new(0.5, 0, 1, -8), UDim2.fromScale(0.2607, 0.1687), C.play, nil,
	{ AnchorPoint = Vector2.new(0.5, 1), MaxText = 34, Min = Vector2.new(200, 56), Max = Vector2.new(300, 68) })
local playBorder = play:FindFirstChild("Border") :: UIStroke
playBorder.Thickness = 3
play.Parent = gui

local n = #gui:GetDescendants()
return "HubHud built, descendants=" .. n
