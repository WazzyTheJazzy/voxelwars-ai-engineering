-- VoxelWars UI replay, chunk 08: StarterGui.MatchHud (in-match HUD, build step S13 wires it). Needs 00.
-- Enabled = false: MetaUI enables it while the Player attribute Mode is set (and disables HubHud).
-- Bottom-centre stack at 844x390 (content 844x332): ArmorRow, Hearts, XpBar, Hotbar (9 x 44 px slots, x 216-628,
-- clear of the jump zone). InfoPanel top-right (ends at y 148 < 152, above the jump zone) with LobbyButton to its
-- left; KillFeed top-centre, 300 px wide so it never meets the LobbyButton. Hub gold never shows here.
assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704)
local P = assert(_G.VWUI, "run ui/00-prelude.luau first")
local C = P.C
local RYY = Enum.SizeConstraint.RelativeYY

local gui = P.screen("MatchHud", 4)
gui.Enabled = false

-- Hotbar (Hotbar controller moves into these slots in S13) ---------------------------------------
local hb = P.frame("Hotbar", UDim2.new(0.5, 0, 1, -8), UDim2.fromScale(1.241, 0.1325), nil, nil,
	{ AnchorPoint = Vector2.new(0.5, 1), SizeConstraint = RYY })
P.sizeC(hb, 412, 44, 538, 58)
for i = 1, 9 do
	local s = P.new("TextButton", {
		Name = "Slot" .. i, Text = "", AutoButtonColor = false, BorderSizePixel = 0, LayoutOrder = i,
		Position = UDim2.fromScale((i - 1) * 0.11165, 0), Size = UDim2.fromScale(0.1068, 1),
		BackgroundColor3 = P.hex("#141822"), BackgroundTransparency = 0.15,
	})
	P.border(s, if i == 1 then 3 else 2, if i == 1 then C.white else C.black) -- selected slot: white outline
	P.frame("Swatch", UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0.62, 0.62), if i <= 3 then P.hex(({ "#d8d8d8", "#e8e2d0", "#a8743f" })[i]) else C.slate3, s,
		{ AnchorPoint = Vector2.new(0.5, 0.5), Visible = i <= 3 })
	P.icon("Icon", if i == 1 then "Item_WoodSword" else "", UDim2.fromScale(0.12, 0.12), UDim2.fromScale(0.76, 0.76), s)
	P.label("Count", if i == 2 then "16" else "", UDim2.fromScale(0.36, 0.56), UDim2.fromScale(0.62, 0.44), s,
		{ TextXAlignment = Enum.TextXAlignment.Right, MaxText = 15, ZIndex = 3 })
	P.label("Key", tostring(i), UDim2.fromScale(0.06, 0.02), UDim2.fromScale(0.36, 0.36), s,
		{ MaxText = 14, TextTransparency = 0.45, NoStroke = true })
	s.Parent = hb
end
hb.Parent = gui

-- XP bar ----------------------------------------------------------------------------------------
local xp = P.frame("XpBar", UDim2.new(0.5, 0, 1, -70), UDim2.fromScale(1.241, 0.048), C.bar, nil,
	{ AnchorPoint = Vector2.new(0.5, 1), SizeConstraint = RYY })
P.border(xp, 2)
P.sizeC(xp, 412, 16, 538, 20)
P.frame("Fill", UDim2.fromScale(0, 0), UDim2.fromScale(0.56, 1), C.xp, xp)
P.label("Level", "LV 3", UDim2.fromScale(0.4, 0), UDim2.fromScale(0.2, 1), xp, { TextXAlignment = Enum.TextXAlignment.Center, MaxText = 16, ZIndex = 3 })
P.label("Gain", "+12 XP", UDim2.new(1, 0, 0, -2), UDim2.fromScale(0.22, 1.2), xp,
	{ AnchorPoint = Vector2.new(1, 1), TextXAlignment = Enum.TextXAlignment.Right, MaxText = 16, TextColor3 = C.xp, Visible = false })
xp.Parent = gui

-- Hearts and armour (left half of the stack) ----------------------------------------------------
local function row(name: string, bottom: number, h: number, maxH: number, key: string, filled: number, fillColor: Color3, prefix: string)
	local f = P.frame(name, UDim2.new(0.5, 0, 1, bottom), UDim2.fromScale(1.241, h), nil, nil,
		{ AnchorPoint = Vector2.new(0.5, 1), SizeConstraint = RYY })
	P.sizeC(f, 412, h * 332, 538, maxH)
	for i = 1, 10 do
		local ic = P.icon(prefix .. i, key, UDim2.fromScale((i - 1) * 0.05, 0), UDim2.fromScale(1, 1), f,
			{ SizeConstraint = RYY, BackgroundTransparency = 0, BackgroundColor3 = if i <= filled then fillColor else C.bar })
		P.border(ic, 2)
	end
	return f
end
row("Hearts", -94, 0.0542, 24, "Heart", 8, P.hex("#e0433a"), "Heart").Parent = gui
row("ArmorRow", -120, 0.0482, 20, "Armor", 4, P.hex("#d8d8d8"), "Armor").Parent = gui

-- InfoPanel (top-right) -------------------------------------------------------------------------
local info = P.frame("InfoPanel", UDim2.new(1, -8, 0, 4), UDim2.fromScale(0.59, 0.4337), C.chip, nil,
	{ AnchorPoint = Vector2.new(1, 0), SizeConstraint = RYY, BackgroundTransparency = 0.25 })
P.border(info, 2)
P.sizeC(info, 196, 144, 260, 190)
P.label("ModeTimer", "Bed Wars · 12:41", UDim2.fromScale(0.04, 0.02), UDim2.fromScale(0.92, 0.14), info, { MaxText = 18, TextColor3 = C.gold })
local teams = P.frame("Teams", UDim2.fromScale(0.04, 0.17), UDim2.fromScale(0.92, 0.44), nil, info)
for i, t in { { "Red", "#e0433a", "Bed safe" }, { "Blue", "#4ea3ff", "Bed safe" }, { "Green", "#5fd35a", "No bed · 2" }, { "Yellow", "#f5c033", "Out" } } do
	local r = P.frame("TeamRow" .. i, UDim2.fromScale(0, (i - 1) * 0.25), UDim2.fromScale(1, 0.24), nil, teams)
	P.frame("Swatch", UDim2.fromScale(0, 0.15), UDim2.fromScale(0.7, 0.7), P.hex(t[2]), r, { SizeConstraint = RYY })
	P.label("TeamName", t[1], UDim2.fromScale(0.1, 0), UDim2.fromScale(0.38, 1), r, { MaxText = 15 })
	P.label("BedState", t[3], UDim2.fromScale(0.48, 0), UDim2.fromScale(0.52, 1), r,
		{ MaxText = 15, TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = if t[3] == "Bed safe" then C.text else C.textDim })
end
P.label("Stats", "Kills 2 · Beds 0", UDim2.fromScale(0.04, 0.63), UDim2.fromScale(0.92, 0.14), info, { MaxText = 16 })
local res = P.frame("Resources", UDim2.fromScale(0.04, 0.79), UDim2.fromScale(0.92, 0.17), nil, info)
for i, r in { { "Iron", "14", "#e6e6e6" }, { "Gold", "3", "#ffc828" }, { "Emerald", "0", "#3cdc64" } } do
	local f = P.frame(r[1], UDim2.fromScale((i - 1) * 0.34, 0), UDim2.fromScale(0.32, 1), nil, res)
	P.icon("Icon", "Res_" .. r[1], UDim2.fromScale(0, 0.05), UDim2.fromScale(0.9, 0.9), f, { SizeConstraint = RYY })
	P.label("Count", r[2], UDim2.fromScale(0.42, 0), UDim2.fromScale(0.58, 1), f, { MaxText = 16, TextColor3 = P.hex(r[3]) })
end
P.button("LobbyButton", "Lobby", UDim2.new(0, -6, 0, 0), UDim2.fromOffset(72, 44), C.slate3, info,
	{ AnchorPoint = Vector2.new(1, 0), MaxText = 18 })
info.Parent = gui

-- KillFeed (top-centre, last 3 lines) -----------------------------------------------------------
local kf = P.frame("KillFeed", UDim2.new(0.5, 0, 0, 4), UDim2.fromOffset(300, 66), nil, nil, { AnchorPoint = Vector2.new(0.5, 0) })
for i, txt in { "MapleMauler was raked up by You", "PixelPike got bonked by Ash", "" } do
	local l = P.label("Line" .. i, txt, UDim2.fromOffset(0, (i - 1) * 22), UDim2.new(1, 0, 0, 20), kf,
		{ TextXAlignment = Enum.TextXAlignment.Center, MaxText = 16, BackgroundTransparency = 0.45, BackgroundColor3 = C.chip,
			Visible = txt ~= "" })
	l.TextScaled = false
	l.TextSize = 15
	l.TextWrapped = false
	l.TextTruncate = Enum.TextTruncate.AtEnd
end
kf.Parent = gui

return "MatchHud built, descendants=" .. #gui:GetDescendants()
