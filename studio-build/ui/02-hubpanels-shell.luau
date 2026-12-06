-- VoxelWars UI replay, chunk 02: StarterGui.HubPanels shell (Scrim, PanelTemplate, panel factory) and ModePicker.
-- Needs chunk 00. Panel box: phone 760x318 (centred in the 844x332 content area), desktop max 900x560.
-- One panel open at a time (MetaUI). Everything here starts hidden (Visible = false); MetaUI shows it.
assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704)
local P = assert(_G.VWUI, "run ui/00-prelude.luau first")
local C = P.C

local gui = P.screen("HubPanels", 10)

-- Scrim: dims the world to 55%; a tap on it closes the open panel (MetaUI wires Activated).
P.new("TextButton", {
	Name = "Scrim", Text = "", AutoButtonColor = false, Size = UDim2.fromScale(1, 1), BorderSizePixel = 0,
	BackgroundColor3 = C.black, BackgroundTransparency = 0.45, Visible = false, ZIndex = 1, Parent = gui,
})

-- Studio-only note under the panel while Meta.PricingPlaceholder is true (MetaUI shows it in Studio).
P.label("TestPricesNote", "Test prices", UDim2.new(0.5, 0, 1, 0), UDim2.fromOffset(160, 16), gui,
	{ AnchorPoint = Vector2.new(0.5, 1), TextXAlignment = Enum.TextXAlignment.Center, MaxText = 14,
		TextColor3 = C.gold, Visible = false, ZIndex = 30 })

-- PanelTemplate ---------------------------------------------------------------------------------
local tpl = P.frame("PanelTemplate", UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0.9005, 0.958), C.slate, nil,
	{ AnchorPoint = Vector2.new(0.5, 0.5), Visible = false, ZIndex = 2 })
P.border(tpl, 3)
P.sizeC(tpl, 600, 300, 900, 560)
local bar = P.frame("TitleBar", UDim2.fromScale(0, 0), UDim2.new(1, 0, 0, 48), C.tLocker, tpl, { ZIndex = 2 })
P.new("UIGradient", {
	Rotation = 90,
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
		ColorSequenceKeypoint.new(0.85, Color3.fromRGB(225, 225, 225)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(170, 170, 170)),
	}),
	Parent = bar,
})
P.icon("Icon", "Locker", UDim2.new(0, 10, 0.5, 0), UDim2.fromOffset(32, 32), bar, { AnchorPoint = Vector2.new(0, 0.5), ZIndex = 3 })
P.label("Title", "LOCKER", UDim2.fromOffset(50, 4), UDim2.new(0.42, 0, 1, -8), bar, { MaxText = 28, ZIndex = 3 })
local pills = P.frame("WalletPills", UDim2.new(1, -64, 0.5, 0), UDim2.fromOffset(230, 34), nil, bar,
	{ AnchorPoint = Vector2.new(1, 0.5), ZIndex = 3 })
for i, row in { { "Gold", "187g", C.gold }, { "Gems", "20", C.gem } } do
	local pill = P.frame(row[1], UDim2.fromScale((i - 1) * 0.52, 0), UDim2.fromScale(0.48, 1), C.black, pills,
		{ BackgroundTransparency = 0.45, ZIndex = 3 })
	P.icon("Icon", row[1], UDim2.new(0, 4, 0.5, 0), UDim2.fromOffset(24, 24), pill, { AnchorPoint = Vector2.new(0, 0.5), ZIndex = 4 })
	P.label("Amount", row[2], UDim2.fromOffset(32, 2), UDim2.new(1, -36, 1, -4), pill, { MaxText = 20, TextColor3 = row[3], ZIndex = 4 })
end
P.button("CloseButton", "X", UDim2.new(1, -6, 0.5, 0), UDim2.fromOffset(52, 44), C.edge, bar,
	{ AnchorPoint = Vector2.new(1, 0.5), MaxText = 22, ZIndex = 3 })
local body = P.frame("Body", UDim2.fromOffset(0, 48), UDim2.new(1, 0, 1, -48), nil, tpl, { ZIndex = 2 })
P.new("UIPadding", {
	PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8),
	Parent = body,
})
tpl.Parent = gui

-- Factory: a fresh panel from the template (title, colour, icon); returns panel, body.
function P.panel(name: string, title: string, color: Color3, iconKey: string)
	local hp = game:GetService("StarterGui"):FindFirstChild("HubPanels")
	assert(hp, "HubPanels missing")
	local old = hp:FindFirstChild(name)
	if old then old:Destroy() end
	local t = hp:FindFirstChild("PanelTemplate") :: Frame
	local p = t:Clone()
	p.Name = name
	local tb = p:FindFirstChild("TitleBar") :: Frame
	tb.BackgroundColor3 = color;
	(tb:FindFirstChild("Title") :: TextLabel).Text = title;
	(tb:FindFirstChild("Icon") :: ImageLabel):SetAttribute("IconKey", iconKey)
	return p, p:FindFirstChild("Body") :: Frame
end

-- ModePicker ------------------------------------------------------------------------------------
local MODES = {
	{ "BedWars", "Bed Wars", "2-8 players · teams", "3 in queue", "" },
	{ "SkyWars", "Sky Wars", "2-8 players · solo", "Bots fill in", "" },
	{ "Duels", "Duels", "1 v 1", "Bots fill in", "Quick · good first match" },
	{ "TNTRun", "TNT Run", "2-12 players", "Bots fill in", "" },
	{ "Spleef", "Spleef", "2-12 players", "Bots fill in", "" },
	{ "MurderMystery", "Murder Mystery", "3-12 players", "Bots fill in", "" },
}
local mp, mb = P.panel("ModePicker", "PLAY", C.tPlay, "Play")
for i, m in MODES do
	local col, row = (i - 1) % 3, (i - 1) // 3
	local card = P.new("TextButton", {
		Name = "ModeCard_" .. m[1], Text = "", AutoButtonColor = true, BorderSizePixel = 0,
		Position = UDim2.fromScale(col * 0.338, row * 0.515), Size = UDim2.fromScale(0.324, 0.485),
		BackgroundColor3 = C.slate2, ZIndex = 3,
	})
	P.border(card, 2, C.edge)
	P.icon("Icon", "Mode_" .. m[1], UDim2.fromScale(0.04, 0.08), UDim2.fromScale(0.2, 0.42), card, { ZIndex = 4 })
	P.label("ModeName", m[2], UDim2.fromScale(0.28, 0.06), UDim2.fromScale(0.7, 0.28), card, { MaxText = 22, ZIndex = 4 })
	P.label("Players", m[3], UDim2.fromScale(0.28, 0.34), UDim2.fromScale(0.7, 0.18), card, { MaxText = 16, TextColor3 = C.textDim, ZIndex = 4 })
	P.label("Status", m[4], UDim2.fromScale(0.04, 0.56), UDim2.fromScale(0.92, 0.2), card, { MaxText = 16, TextColor3 = C.gold, ZIndex = 4 })
	P.label("Tag", m[5], UDim2.fromScale(0.04, 0.78), UDim2.fromScale(0.92, 0.18), card,
		{ MaxText = 15, TextColor3 = C.xp, Visible = m[5] ~= "", ZIndex = 4 })
	card.Parent = mb
end
-- Shown while queued (MetaUI), in the title bar beside "PLAY"; the queued card's Status reads "Finding players 0:12".
P.button("LeaveQueueButton", "Leave queue", UDim2.new(0, 150, 0.5, 0), UDim2.fromOffset(160, 44), C.tUpgrades,
	mp:FindFirstChild("TitleBar"), { AnchorPoint = Vector2.new(0, 0.5), Visible = false, ZIndex = 6, MaxText = 18 })
mp.Parent = gui

return "HubPanels shell + ModePicker, descendants=" .. #gui:GetDescendants()
