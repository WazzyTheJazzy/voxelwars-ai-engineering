-- VoxelWars UI replay, chunk 06: StarterGui.Moments (CrateReveal, LevelUp, RewardToast, QueueFound, Notice,
-- Countdown, Victory, Defeated). Needs 00. Every moment starts hidden; MetaUI (and the S13 match wiring) shows
-- them on the board's timelines. RewardToast, QueueFound and Notice share the top-centre banner slot
-- (y 56, clear of the wallet, the station grid and the right column): MetaUI queues them, one at a time.
assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704)
local P = assert(_G.VWUI, "run ui/00-prelude.luau first")
local C = P.C
local RYY = Enum.SizeConstraint.RelativeYY

local gui = P.screen("Moments", 20)

-- CrateReveal (board timeline 2.0 s) ------------------------------------------------------------
local cr = P.frame("CrateReveal", UDim2.fromScale(0, 0), UDim2.fromScale(1, 1), nil, nil, { Visible = false })
P.frame("Dim", UDim2.fromScale(0, 0), UDim2.fromScale(1, 1), C.black, cr, { BackgroundTransparency = 0.35 })
P.icon("Glow", "Glow", UDim2.fromScale(0.5, 0.4), UDim2.fromScale(0.75, 0.75), cr,
	{ AnchorPoint = Vector2.new(0.5, 0.5), SizeConstraint = RYY, ImageColor3 = C.rLegendary })
P.icon("Crate", "Crate_Wood", UDim2.fromScale(0.5, 0.4), UDim2.fromScale(0.42, 0.42), cr,
	{ AnchorPoint = Vector2.new(0.5, 0.5), SizeConstraint = RYY })
P.icon("Item", "Cos_Head_Crown", UDim2.fromScale(0.5, 0.36), UDim2.fromScale(0.34, 0.34), cr,
	{ AnchorPoint = Vector2.new(0.5, 0.5), SizeConstraint = RYY, Visible = false })
P.label("ItemName", "Crown", UDim2.fromScale(0.5, 0.62), UDim2.fromScale(0.5, 0.1), cr,
	{ AnchorPoint = Vector2.new(0.5, 0), TextXAlignment = Enum.TextXAlignment.Center, MaxText = 34 })
P.label("Rarity", "LEGENDARY", UDim2.fromScale(0.5, 0.72), UDim2.fromScale(0.5, 0.07), cr,
	{ AnchorPoint = Vector2.new(0.5, 0), TextXAlignment = Enum.TextXAlignment.Center, MaxText = 24, TextColor3 = C.rLegendary })
P.label("Refund", "Duplicate: +160g", UDim2.fromScale(0.5, 0.79), UDim2.fromScale(0.5, 0.06), cr,
	{ AnchorPoint = Vector2.new(0.5, 0), TextXAlignment = Enum.TextXAlignment.Center, MaxText = 18, TextColor3 = C.gold, Visible = false })
P.button("WearButton", "WEAR IT", UDim2.new(0.5, -6, 1, -8), UDim2.fromScale(0.2, 0.15), C.play, cr,
	{ AnchorPoint = Vector2.new(1, 1), MaxText = 24, Max = Vector2.new(220, 56) })
P.button("NiceButton", "NICE", UDim2.new(0.5, 6, 1, -8), UDim2.fromScale(0.2, 0.15), C.slate3, cr,
	{ AnchorPoint = Vector2.new(0, 1), MaxText = 24, Max = Vector2.new(220, 56) })
cr.Parent = gui

-- LevelUp (banner 2 s, Confetti 24) -------------------------------------------------------------
local lu = P.frame("LevelUp", UDim2.fromScale(0.5, 0.36), UDim2.fromScale(0.46, 0.3), C.slate, nil,
	{ AnchorPoint = Vector2.new(0.5, 0.5), Visible = false })
P.border(lu, 3, C.gold)
P.sizeC(lu, 300, 90, 560, 170)
P.label("Title", "LEVEL 4", UDim2.fromScale(0.05, 0.06), UDim2.fromScale(0.9, 0.5), lu,
	{ TextXAlignment = Enum.TextXAlignment.Center, MaxText = 56, TextColor3 = C.gold })
P.label("RewardLine", "+50g   +5 Gems", UDim2.fromScale(0.05, 0.6), UDim2.fromScale(0.9, 0.32), lu,
	{ TextXAlignment = Enum.TextXAlignment.Center, MaxText = 26 })
lu.Parent = gui

-- Banner slot helper (top centre, y 56) ---------------------------------------------------------
local function banner(name: string, h: number)
	local b = P.frame(name, UDim2.new(0.5, 0, 0, 56), UDim2.fromScale(0.36, h), C.chip, nil,
		{ AnchorPoint = Vector2.new(0.5, 0), BackgroundTransparency = 0.15, Visible = false })
	P.border(b, 2)
	P.sizeC(b, 300, 30, 460, 140)
	return b
end

local rt = banner("RewardToast", 0.27)
P.label("Title", "Match rewards", UDim2.fromScale(0.05, 0.02), UDim2.fromScale(0.9, 0.24), rt,
	{ TextXAlignment = Enum.TextXAlignment.Center, MaxText = 18, TextColor3 = C.textDim })
local function line(name: string, y: number, key: string, text: string, color: Color3, visible: boolean)
	local f = P.frame(name, UDim2.fromScale(0.05, y), UDim2.fromScale(0.9, 0.24), nil, rt, { Visible = visible })
	P.icon("Icon", key, UDim2.fromScale(0, 0.05), UDim2.fromScale(0.9, 0.9), f, { SizeConstraint = RYY })
	P.label("Text", text, UDim2.fromScale(0.12, 0), UDim2.fromScale(0.88, 1), f, { MaxText = 22, TextColor3 = color })
end
line("GoldLine", 0.27, "Gold", "+120g", C.gold, true)
line("XpLine", 0.51, "Xp", "+80 XP", C.xp, true)
line("BonusLine", 0.75, "Gold", "First win today +150g", C.gold, false)
rt.Parent = gui

local qf = banner("QueueFound", 0.13)
P.label("Text", "Match found!", UDim2.fromScale(0.05, 0.1), UDim2.fromScale(0.9, 0.8), qf,
	{ TextXAlignment = Enum.TextXAlignment.Center, MaxText = 26, TextColor3 = C.xp })
qf.Parent = gui

local nt = banner("Notice", 0.13)
P.label("Text", "PixelPike unboxed Crown (Legendary)!", UDim2.fromScale(0.04, 0.1), UDim2.fromScale(0.92, 0.8), nt,
	{ TextXAlignment = Enum.TextXAlignment.Center, MaxText = 20, TextColor3 = C.rLegendary })
nt.Parent = gui

-- Match moments (wired with MatchHud, step S13) -------------------------------------------------
local cd = P.frame("Countdown", UDim2.fromScale(0.5, 0.4), UDim2.fromScale(0.4, 0.4), nil, nil,
	{ AnchorPoint = Vector2.new(0.5, 0.5), SizeConstraint = RYY, Visible = false })
P.label("Number", "3", UDim2.fromScale(0, 0), UDim2.fromScale(1, 1), cd,
	{ TextXAlignment = Enum.TextXAlignment.Center, MaxText = 120, TextColor3 = C.gold })
cd.Parent = gui

local function result(name: string, title: string, color: Color3)
	local f = P.frame(name, UDim2.fromScale(0.5, 0.4), UDim2.fromScale(0.5, 0.42), C.slate, nil,
		{ AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 0.1, Visible = false })
	P.border(f, 3, color)
	P.sizeC(f, 320, 130, 600, 260)
	P.label("Title", title, UDim2.fromScale(0.05, 0.04), UDim2.fromScale(0.9, 0.4), f,
		{ TextXAlignment = Enum.TextXAlignment.Center, MaxText = 64, TextColor3 = color })
	P.label("GoldLine", "+120g", UDim2.fromScale(0.05, 0.48), UDim2.fromScale(0.9, 0.22), f,
		{ TextXAlignment = Enum.TextXAlignment.Center, MaxText = 26, TextColor3 = C.gold })
	P.label("XpLine", "+80 XP", UDim2.fromScale(0.05, 0.72), UDim2.fromScale(0.9, 0.22), f,
		{ TextXAlignment = Enum.TextXAlignment.Center, MaxText = 26, TextColor3 = C.xp })
	f.Parent = gui
end
result("Victory", "VICTORY", C.gold)
result("Defeated", "Good fight", C.textDim)

return "Moments built, descendants=" .. #gui:GetDescendants()
