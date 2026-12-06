assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- Giant Pumpkin v2 Drop 5, experience-designer build (report 228), replay file 03: StarterGui.CardGui (Enabled false, Panel and
-- Punch Visible false). The Fair Card for three holes (Aiden's "core games first", 2026-10-24): the card itself on the left
-- (title, new-card line, Hole1..Hole3, the printed prize and tomorrow's), the three game tiles on the right in a sideways list
-- that scrolls only when the follow-up adds two more, the close button; and the 1.6 s punch card under the HUD row's left end.
-- Panel stays under the HUD row, left of the bag button, and clear of the touch jump button at 844x390 and 667x375.
local K = _G.XDKit
assert(K, "run v2-d5-00-kit.luau first")
local C, F = K.C, K.F
local SG = game:GetService("StarterGui")
assert(SG:FindFirstChild("CardGui") == nil, "CardGui already exists")
local gui = K.new("ScreenGui", { Name = "CardGui", Enabled = false, DisplayOrder = 35, ResetOnSpawn = false, IgnoreGuiInset = false,
	ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets, ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
local panel = K.frame("Panel", gui, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.42, 0.58), Size = UDim2.fromScale(0.82, 0.8), Visible = false, ZIndex = 1 })
panel:SetAttribute("CardOpen", false)
K.ar(panel, 2.5, "Fit").Name = "Aspect"
K.sizec(panel, Vector2.new(520, 208), Vector2.new(860, 344)).Name = "Bounds"
K.new("UIScale", { Name = "PopScale", Scale = 1 }, panel)
K.card(panel, 16, 5, Color3.fromHex("#fbf3e2"), C.red, 4, 1, 2)
local inner = K.frame("InnerLine", panel, { Size = UDim2.new(1, -16, 1, -16), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 3 })
K.corner(inner, 0, 11)
K.stroke(inner, 2, C.red, 0.55)
local close = K.button("CloseButton", panel, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 8), Size = UDim2.fromScale(0, 0.18), ZIndex = 20 })
K.ar(close, 1, "Height")
K.sizec(close, Vector2.new(44, 44), Vector2.new(56, 56))
K.card(close, 10, 3, C.red, C.ink, 3, 20, 21)
K.cross(close, 22)
K.label("Title", panel, "Fair Card", F.LG, 18, 30, { Position = UDim2.fromScale(0.035, 0.05), Size = UDim2.fromScale(0.28, 0.13), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = C.red, ZIndex = 4 })
K.label("NewCard", panel, "New card in 9 h", F.NH, 14, 16, { Position = UDim2.fromScale(0.035, 0.185), Size = UDim2.fromScale(0.28, 0.08), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4 })
local holes = K.frame("Holes", panel, { Position = UDim2.fromScale(0.035, 0.29), Size = UDim2.fromScale(0.28, 0.25), ZIndex = 4 })
K.list(holes, "Horizontal", UDim.new(0.035, 0), "Left", "Center")
for i, key in { "Game_guess", "Game_regatta", "Game_ducks" } do
	local h = K.hole("Hole" .. i, holes, key, 4)
	h.LayoutOrder = i
	h.Picture.Visible = i <= 2
	h.Empty.Visible = i > 2
end
local prize = K.frame("Prize", panel, { Position = UDim2.fromScale(0.035, 0.56), Size = UDim2.fromScale(0.28, 0.41), ZIndex = 4 })
local inset = K.frame("Inset", prize, { Size = UDim2.fromScale(1, 0.6), BackgroundColor3 = C.cream, BackgroundTransparency = 0, ZIndex = 4 })
K.corner(inset, 0, 10)
K.stroke(inset, 2, C.tan)
local pp = K.image("Portrait", prize, K.IDS.Lumina, "Crops.lumina.plain", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 6, 0.3, 0), Size = UDim2.fromScale(0, 0.5), ZIndex = 5 })
K.ar(pp, 1, "Height")
K.label("Label", prize, "Full card: 3 Lumina seeds", F.NH, 14, 16, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0.31, 0.3), Size = UDim2.fromScale(0.66, 0.52),
	TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5 })
K.label("Tomorrow", prize, "Tomorrow: 2,000 coins", F.NB, 14, 15, { Position = UDim2.new(0, 4, 0.64, 0), Size = UDim2.new(1, -4, 0.36, 0),
	TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextColor3 = C.dim, ZIndex = 4 })
local games = K.new("ScrollingFrame", { Name = "Games", Position = UDim2.fromScale(0.345, 0.05), Size = UDim2.fromScale(0.555, 0.9), BackgroundTransparency = 1, BorderSizePixel = 0,
	ScrollingDirection = Enum.ScrollingDirection.X, AutomaticCanvasSize = Enum.AutomaticSize.X, CanvasSize = UDim2.fromScale(0, 1), ScrollBarThickness = 6,
	HorizontalScrollBarInset = Enum.ScrollBarInset.None, VerticalScrollBarInset = Enum.ScrollBarInset.None, ScrollBarImageColor3 = C.brown,
	ElasticBehavior = Enum.ElasticBehavior.WhenScrollable, ZIndex = 4 }, panel)
K.pad(games, 0, 0, 0, 8)
K.list(games, "Horizontal", UDim.new(0, 6), "Left", "Top")
local COLOR = { guess = C.guess, ducks = C.ducks, regatta = C.teal }
local function tile(id: string, order: number, name: string, status: string, punched: boolean, featured: boolean, earned: number)
	local t = K.frame("Tile_" .. id, games, { Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.cream, BackgroundTransparency = 0, LayoutOrder = order, ZIndex = 4 })
	K.ar(t, 0.49, "Height")
	K.corner(t, 0, 10)
	K.stroke(t, 2, C.tan)
	local pic = K.image("Picture", t, K.IDS["Game_" .. id], "Items.Game_" .. id, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.03), Size = UDim2.fromScale(0, 0.24), ZIndex = 5 })
	K.ar(pic, 1, "Height")
	local tick = K.frame("Tick", t, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.76, 0.06), Size = UDim2.fromScale(0, 0.11), BackgroundColor3 = C.leaf, BackgroundTransparency = 0, ZIndex = 6, Visible = punched })
	K.ar(tick, 1, "Height")
	K.corner(tick, 0.5, 0)
	K.stroke(tick, 2, C.ink)
	local short = K.frame("Short", tick, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.36, 0.58), Size = UDim2.fromScale(0.34, 0.14), Rotation = 45, BackgroundColor3 = C.paper, BackgroundTransparency = 0, ZIndex = 7 })
	K.corner(short, 0.5, 0)
	local long = K.frame("Long", tick, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.58, 0.47), Size = UDim2.fromScale(0.56, 0.14), Rotation = -50, BackgroundColor3 = C.paper, BackgroundTransparency = 0, ZIndex = 7 })
	K.corner(long, 0.5, 0)
	local feat = K.frame("Featured", t, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.25, 0.24), Size = UDim2.fromScale(0, 0.1), BackgroundColor3 = C.red, BackgroundTransparency = 0, ZIndex = 6, Visible = featured })
	K.ar(feat, 1.5, "Height")
	K.corner(feat, 0.4, 0)
	K.stroke(feat, 1.5, C.ink)
	K.label("Label", feat, "×2", F.LG, 14, 18, { Size = UDim2.fromScale(0.86, 0.8), Position = UDim2.fromScale(0.5, 0.52), AnchorPoint = Vector2.new(0.5, 0.5), TextColor3 = C.paper, ZIndex = 7 })
	K.label("NameLabel", t, name, F.LG, 14, 16, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.285), Size = UDim2.fromScale(0.92, 0.145), ZIndex = 5 })
	local statusH = if id == "ducks" then 0.075 else 0.17
	K.label("StatusLabel", t, status, F.NH, 14, 15, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.44), Size = UDim2.fromScale(0.92, statusH), TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 5 })
	if id == "ducks" then
		local areas = K.frame("Areas", t, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.52), Size = UDim2.fromScale(0.92, 0.1), ZIndex = 5 })
		K.list(areas, "Horizontal", UDim.new(0, 3), "Center", "Center")
		for i, a in { "fair", "farm", "fields", "hill" } do
			local img = K.image("Area_" .. a, areas, K.IDS["Area_" .. a], "Items.Area_" .. a, { Size = UDim2.fromScale(0, 1), LayoutOrder = i, ZIndex = 5, ImageTransparency = if a == "fair" then 0.65 else 0 })
			K.ar(img, 1, "Height")
		end
	end
	local pens = K.frame("Pennants", t, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.635), Size = UDim2.fromScale(0.92, 0.1), ZIndex = 5 })
	K.list(pens, "Horizontal", UDim.new(0, 3), "Center", "Center")
	for i = 1, 3 do
		local p = K.image("P" .. i, pens, K.IDS.Pennant, "Items.Pennant", { Size = UDim2.fromScale(0, 1), LayoutOrder = i, ZIndex = 5, ImageColor3 = COLOR[id], ImageTransparency = if i <= earned then 0 else 0.7 })
		K.ar(p, 0.8, "Height")
	end
	K.pill("ShowMe", t, "Show me", C.gold, C.ink, false, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 0.97), Size = UDim2.fromScale(0.88, 0.22), ZIndex = 5 })
end
tile("guess", 1, "Guess the Weight", "Punched · 18 lbs off", true, false, 2)
tile("ducks", 2, "Lost Ducklings", "1 of 5 found", false, false, 0)
tile("regatta", 3, "Pumpkin Regatta", "Punched · 41.2 s", true, true, 1)
-- Punch
local home = UDim2.fromScale(0.019, 0.187)
local punch = K.frame("Punch", gui, { AnchorPoint = Vector2.new(0, 0), Position = home, Size = UDim2.fromScale(0.4, 0.27), Visible = false, ZIndex = 1 })
punch:SetAttribute("PunchKind", "")
punch:SetAttribute("HomePosition", home)
punch:SetAttribute("FromPosition", UDim2.fromScale(-0.45, 0.187))
K.ar(punch, 3.4, "Fit").Name = "Aspect"
K.sizec(punch, Vector2.new(230, 68), Vector2.new(360, 106)).Name = "Bounds"
K.new("UIScale", { Name = "PopScale", Scale = 1 }, punch)
local glow = K.frame("Glow", punch, { Size = UDim2.new(1, 14, 1, 14), Position = UDim2.new(0.5, 0, 0.5, 1), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = C.glow, BackgroundTransparency = 0.45, ZIndex = 0, Visible = false })
K.corner(glow, 0, 18)
K.stroke(glow, 3, C.glowEdge)
K.card(punch, 14, 4, Color3.fromHex("#fbf3e2"), C.red, 4, 1, 2)
local pholes = K.frame("Holes", punch, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0.035, 0.5), Size = UDim2.fromScale(0.45, 0.78), ZIndex = 3 })
K.list(pholes, "Horizontal", UDim.new(0.035, 0), "Left", "Center")
for i, key in { "Game_guess", "Game_regatta", "Game_ducks" } do
	local h = K.hole("Hole" .. i, pholes, key, 3)
	h.LayoutOrder = i
	h.Picture.Visible = i <= 2
	h.Empty.Visible = i > 2
end
K.label("Title", punch, "Punch! 2 of 3", F.LG, 14, 24, { Position = UDim2.fromScale(0.51, 0.1), Size = UDim2.fromScale(0.46, 0.44), TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Bottom, TextColor3 = C.red, ZIndex = 4 })
K.label("Line", punch, "Pumpkin Regatta", F.NH, 14, 16, { Position = UDim2.fromScale(0.51, 0.57), Size = UDim2.fromScale(0.46, 0.3), TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 4 })
local crumbs = K.frame("Crumbs", punch, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.25, 0.5), Size = UDim2.fromScale(0, 0.5), ZIndex = 6, Visible = false })
K.ar(crumbs, 1, "Height")
for i, b in { { -0.35, 0.1, C.paper, 20 }, { 0.15, -0.4, C.red, -30 }, { 0.85, -0.35, C.paper, 45 }, { 1.35, 0.2, C.red, 10 }, { 1.1, 1.05, C.paper, -55 }, { -0.1, 1.1, C.red, 70 } } do
	local bit = K.frame("Bit" .. i, crumbs, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.16, 0.11), BackgroundColor3 = b[3], BackgroundTransparency = 0, Rotation = b[4], ZIndex = 6 })
	K.stroke(bit, 1, C.ink, 0.3)
	bit:SetAttribute("ToPosition", UDim2.fromScale(b[1], b[2]))
end
gui.Parent = SG
return "CardGui " .. #gui:GetDescendants() .. " descendants, Enabled " .. tostring(gui.Enabled)
