assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- Giant Pumpkin v2 Drop 5, experience-designer build (report 228), replay file 08: the world GUIs as templates under
-- ReplicatedStorage.Assets.Ui (the Map is the world-builder's area this run, so nothing here touches Workspace). Each ships
-- Enabled = false; the code clones it onto its piece at boot and enables it while FairOpen:
--   SignGui_guess, SignGui_regatta (SurfaceGuis, 6 x 4 stud boards, 100 px a stud) -> <GameSign>.SignGui (FairCardService);
--   SignGui_ducks (BillboardGui over the nest box: the box is 2.5 x 1 stud with its door, too small for a painted sign)
--     -> Countryside.Near.DuckPond.NestBox.Box.SignGui (FairCardService);
--   DockBoard (BillboardGui) -> MillPond.Dock.Planks.DockBoardAnchor.DockBoard (Client.Regatta);
--   StakeGui (SurfaceGui, 50 px a stud, over the voxel "?" card) -> FestivalField.GuessStand.Stake.StakeGui (Client.GuessStand).
-- Every text is 0.30 studs or taller (14 px from 6 studs on a 390-px phone), measured with TextService (report 228).
-- Needs v2-d5-00-kit.
local K = _G.XDKit
assert(K, "run v2-d5-00-kit.luau first")
local C, F = K.C, K.F
local ui = game:GetService("ReplicatedStorage").Assets.Ui
for _, n in { "SignGui_guess", "SignGui_regatta", "SignGui_ducks", "DockBoard", "StakeGui" } do
	assert(ui:FindFirstChild(n) == nil, n .. " already exists")
end
local GRAD = ColorSequence.new(Color3.fromHex("#94613b"), Color3.fromHex("#7c5030"))
-- a fixed-size label for the SurfaceGuis (canvas px = studs x PixelsPerStud)
local function sl(name: string, parent: Instance, text: string, font: Font, size: number, props: { [string]: any }?): TextLabel
	local l = K.new("TextLabel", { Name = name, BackgroundTransparency = 1, BorderSizePixel = 0, Text = text, FontFace = font, TextSize = size,
		TextScaled = false, TextWrapped = true, TextColor3 = C.ink, RichText = false, ZIndex = 5 })
	for k, v in props or {} do (l :: any)[k] = v end
	l.Parent = parent
	return l
end
-- a scaled label for the stud-sized BillboardGuis (the text grows and shrinks with the board)
local function bl(name: string, parent: Instance, text: string, font: Font, props: { [string]: any }?): TextLabel
	local l = K.new("TextLabel", { Name = name, BackgroundTransparency = 1, BorderSizePixel = 0, Text = text, FontFace = font, TextSize = 14,
		TextScaled = true, TextWrapped = true, TextColor3 = C.ink, RichText = false, ZIndex = 5 })
	for k, v in props or {} do (l :: any)[k] = v end
	l.Parent = parent
	return l
end
-- the house board: wood with the brass nails, a cream panel and its shadow (as the PriceSign and OwnerSign faces)
local function board(gui: Instance, nails: { Vector2 }, nailSize: Vector2, panelPos: UDim2, panelSize: UDim2, shadowDrop: number, cornerPx: number)
	local b = K.frame("Board", gui, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.white, BackgroundTransparency = 0, ZIndex = 1 })
	K.new("UIGradient", { Name = "Gradient", Color = GRAD, Rotation = 90 }, b)
	K.corner(b, 0, cornerPx)
	for i, p in nails do
		local n = K.frame("Nail" .. i, gui, { Position = UDim2.fromScale(p.X, p.Y), Size = UDim2.fromScale(nailSize.X, nailSize.Y), BackgroundColor3 = C.brass,
			BackgroundTransparency = 0, ZIndex = 3 })
		K.corner(n, 0.5, 0)
		K.stroke(n, 1.5, C.ink)
	end
	local sh = K.frame("PanelShadow", gui, { Position = panelPos + UDim2.fromScale(0, shadowDrop), Size = panelSize, BackgroundColor3 = C.ink, BackgroundTransparency = 0.45, ZIndex = 3 })
	K.corner(sh, 0, cornerPx)
	local p = K.frame("Panel", gui, { Position = panelPos, Size = panelSize, BackgroundColor3 = C.cream, BackgroundTransparency = 0, ZIndex = 4 })
	K.corner(p, 0, cornerPx)
	K.stroke(p, 3, C.ink)
end
-- the red "x2" badge on the game's picture (the Fair Card tile's symbol); the server shows it in the featured week
local function featured(gui: Instance, center: UDim2, size: UDim2, scaled: boolean)
	local f = K.frame("Featured", gui, { AnchorPoint = Vector2.new(0.5, 0.5), Position = center, Size = size, BackgroundColor3 = C.red,
		BackgroundTransparency = 0, ZIndex = 7, Visible = false })
	K.ar(f, 1, "Height")
	K.corner(f, 0.5, 0)
	K.stroke(f, 2.5, C.ink)
	local props = { Size = UDim2.fromScale(1, 0.8), Position = UDim2.fromScale(0.5, 0.52), AnchorPoint = Vector2.new(0.5, 0.5), TextColor3 = C.paper, ZIndex = 8 }
	if scaled then bl("Label", f, "×2", F.LG, props) else sl("Label", f, "×2", F.LG, 30, props) end
end
-- the three pennant tiers with their marks; tint = the game's colour
local STAR_X = { { 0.5 }, { 0.36, 0.64 }, { 0.24, 0.5, 0.76 } }
local function marks(gui: Instance, pos: UDim2, size: UDim2, tint: Color3, starH: number, markY: number, markH: number, texts: { string })
	local m = K.frame("Marks", gui, { Position = pos, Size = size, ZIndex = 5 })
	for i = 1, 3 do
		local cx = (2 * i - 1) / 6
		local s = K.frame("Star" .. i, m, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(cx, 0), Size = UDim2.fromScale(0, starH), ZIndex = 5 })
		K.ar(s, 0.82, "Height")
		K.image("Flag", s, K.IDS.Pennant, "Items.Pennant", { Size = UDim2.fromScale(1, 1), ImageColor3 = tint, ZIndex = 6 })
		for j, x in STAR_X[i] do
			local st = K.image("S" .. j, s, K.IDS.PennantStar, "Items.PennantStar", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(x, 0.3),
				Size = UDim2.fromScale(0.27, 0), ZIndex = 7 })
			K.ar(st, 1, "Width")
		end
		sl("Mark" .. i, m, texts[i], F.NH, 30, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(cx, markY), Size = UDim2.fromScale(0.32, markH), ZIndex = 5 })
	end
end
local function surface(name: string, pps: number): SurfaceGui
	local g = Instance.new("SurfaceGui")
	g.Name = name
	g.Enabled = false
	g.Face = Enum.NormalId.Front
	g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	g.PixelsPerStud = pps
	g.LightInfluence = 0.2
	g.Brightness = 1.05
	g.AlwaysOnTop = false
	g.MaxDistance = 120
	g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	g.ClipsDescendants = true
	return g
end
local function billboard(name: string, w: number, h: number, maxDistance: number): BillboardGui
	local g = Instance.new("BillboardGui")
	g.Name = name
	g.Enabled = false
	g.Size = UDim2.fromScale(w, h)
	g.LightInfluence = 0.2
	g.Brightness = 1.05
	g.AlwaysOnTop = false
	g.MaxDistance = maxDistance
	g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	g.ClipsDescendants = false
	g.ResetOnSpawn = false
	return g
end
local function tag(g: Instance, cloneAs: string, target: string, writer: string)
	g:SetAttribute("CloneAs", cloneAs)
	g:SetAttribute("Target", target)
	g:SetAttribute("Writer", writer)
end
local NAILS4 = { Vector2.new(0.005, 0.0075), Vector2.new(0.975, 0.0075), Vector2.new(0.005, 0.9625), Vector2.new(0.975, 0.9625) }

-- 1. Guess the Weight's sign (600 x 400 px): picture and name, the clear, the three pennant marks, today's best here
local guess = surface("SignGui_guess", 100)
tag(guess, "SignGui", "Workspace.Map.FestivalField.GuessStand.GuessSign (GameSign, GameId guess)", "FairCardService")
board(guess, NAILS4, Vector2.new(0.02, 0.03), UDim2.fromScale(0.03, 0.045), UDim2.fromScale(0.94, 0.91), 0.015, 10)
K.image("Picture", guess, K.IDS.Game_guess, "Items.Game_guess", { Position = UDim2.fromScale(0.0567, 0.075), Size = UDim2.fromScale(0.1533, 0.23), ZIndex = 5 })
featured(guess, UDim2.fromScale(0.19, 0.085), UDim2.fromScale(0, 0.125), false)
sl("TitleLabel", guess, "Guess the Weight", F.LG, 46, { Position = UDim2.fromScale(0.2333, 0.07), Size = UDim2.fromScale(0.7167, 0.13), TextColor3 = C.red,
	TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = false })
sl("ClearLabel", guess, "Within 20% for a punch", F.NH, 30, { Position = UDim2.fromScale(0.2333, 0.205), Size = UDim2.fromScale(0.7167, 0.1),
	TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = false })
marks(guess, UDim2.fromScale(0.0567, 0.35), UDim2.fromScale(0.8867, 0.33), C.guess, 0.55, 0.6, 0.34, { "within 10%", "within 5%", "within 2%" })
sl("TodayLabel", guess, "Today's best here: Sunny · 4 lbs off", F.NH, 30, { Position = UDim2.fromScale(0.0567, 0.715), Size = UDim2.fromScale(0.8867, 0.205) })
guess.Parent = ui

-- 2. The regatta's sign: the same, tighter, plus the racers' published paces
local reg = surface("SignGui_regatta", 100)
tag(reg, "SignGui", "Workspace.Map.GlasshouseGarden.MillPond.RegattaSign (GameSign, GameId regatta)", "FairCardService")
board(reg, NAILS4, Vector2.new(0.02, 0.03), UDim2.fromScale(0.03, 0.045), UDim2.fromScale(0.94, 0.91), 0.015, 10)
K.image("Picture", reg, K.IDS.Game_regatta, "Items.Game_regatta", { Position = UDim2.fromScale(0.0567, 0.07), Size = UDim2.fromScale(0.14, 0.21), ZIndex = 5 })
featured(reg, UDim2.fromScale(0.177, 0.085), UDim2.fromScale(0, 0.12), false)
sl("TitleLabel", reg, "Pumpkin Regatta", F.LG, 44, { Position = UDim2.fromScale(0.22, 0.065), Size = UDim2.fromScale(0.7333, 0.125), TextColor3 = C.red,
	TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = false })
sl("ClearLabel", reg, "Finish for a punch", F.NH, 30, { Position = UDim2.fromScale(0.22, 0.19), Size = UDim2.fromScale(0.7333, 0.095),
	TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = false })
marks(reg, UDim2.fromScale(0.0567, 0.3), UDim2.fromScale(0.8867, 0.28), C.teal, 0.54, 0.6, 0.38, { "under 50 s", "under 44 s", "under 40 s" })
sl("TodayLabel", reg, "Today's best here: Sunny · 41.2 s", F.NH, 30, { Position = UDim2.fromScale(0.0567, 0.59), Size = UDim2.fromScale(0.8867, 0.165) })
sl("RacersLabel", reg, "Mabel 39 s · Theo 43.5 s · Rosie 46 s · Fern 49 s · Bert 53 s", F.NX, 30, { Position = UDim2.fromScale(0.0567, 0.765),
	Size = UDim2.fromScale(0.8867, 0.17), TextColor3 = C.brown })
reg.Parent = ui

-- 3. The nest's sign: a small board floating just above the duck house's roof (bottom 0.1 stud over the roof top)
local nest = billboard("SignGui_ducks", 4.6, 2.3, 70)
nest.StudsOffsetWorldSpace = Vector3.new(0, 3.75, 0)
tag(nest, "SignGui", "Workspace.Map.Countryside.Near.DuckPond.NestBox.Box (GameSign, GameId ducks)", "FairCardService")
board(nest, { Vector2.new(0.03, 0.035), Vector2.new(0.94, 0.035) }, Vector2.new(0.03, 0.06), UDim2.fromScale(0.035, 0.1), UDim2.fromScale(0.93, 0.83), 0.03, 8)
local np = K.image("Picture", nest, K.IDS.Game_ducks, "Items.Game_ducks", { Position = UDim2.fromScale(0.055, 0.16), Size = UDim2.fromScale(0, 0.55), ZIndex = 5 })
K.ar(np, 1, "Height")
featured(nest, UDim2.fromScale(0.29, 0.2), UDim2.fromScale(0, 0.24), true)
bl("TitleLabel", nest, "Lost Ducklings", F.LG, { Position = UDim2.fromScale(0.35, 0.13), Size = UDim2.fromScale(0.6, 0.3), TextColor3 = C.red,
	TextXAlignment = Enum.TextXAlignment.Left })
bl("CountLabel", nest, "3 of 5 home today", F.NH, { Position = UDim2.fromScale(0.35, 0.45), Size = UDim2.fromScale(0.6, 0.24),
	TextXAlignment = Enum.TextXAlignment.Left })
bl("ClearLabel", nest, "Bring all five home for a punch", F.NH, { Position = UDim2.fromScale(0.06, 0.74), Size = UDim2.fromScale(0.88, 0.16),
	TextColor3 = C.brown })
nest.Parent = ui

-- 4. The dock board: the next race and the boats ready, over the dock's start (the client writes it)
local dock = billboard("DockBoard", 5.6, 1.9, 90)
tag(dock, "DockBoard", "Workspace.Map.GlasshouseGarden.MillPond.Dock.Planks.DockBoardAnchor (Attachment)", "Client.Regatta")
board(dock, { Vector2.new(0.025, 0.04), Vector2.new(0.95, 0.04) }, Vector2.new(0.025, 0.075), UDim2.fromScale(0.03, 0.1), UDim2.fromScale(0.94, 0.82), 0.03, 8)
bl("TitleLabel", dock, "Next race in 0:05", F.LG, { Position = UDim2.fromScale(0.07, 0.15), Size = UDim2.fromScale(0.86, 0.42), TextColor3 = C.red })
bl("CountLabel", dock, "3 boats ready", F.NH, { Position = UDim2.fromScale(0.07, 0.58), Size = UDim2.fromScale(0.86, 0.27) })
dock.Parent = ui

-- 5. The guess stake: a crisp "?" card over the voxel "?" (the client turns it to the true weight for the guesser only)
local stake = surface("StakeGui", 50)
tag(stake, "StakeGui", "Workspace.Map.FestivalField.GuessStand.Stake (the GuessTag union, its Front face)", "Client.GuessStand")
local q = sl("Question", stake, "?", F.LG, 100, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.0171), Size = UDim2.fromScale(0.952, 0.68),
	BackgroundTransparency = 0, BackgroundColor3 = C.cream, TextColor3 = C.red, TextWrapped = false })
K.corner(q, 0, 8)
K.stroke(q, 2.5, C.brown)
local r = sl("RevealLabel", stake, "412 lbs", F.LG, 36, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.0171), Size = UDim2.fromScale(0.952, 0.68),
	BackgroundTransparency = 0, BackgroundColor3 = C.cream, Visible = false })
K.corner(r, 0, 8)
K.stroke(r, 2.5, C.brown)
stake.Parent = ui

local counts = {}
for _, g in { guess, reg, nest, dock, stake } do counts[#counts + 1] = g.Name .. " " .. #g:GetDescendants() end
return "world GUI templates built (all Enabled false): " .. table.concat(counts, ", ")
