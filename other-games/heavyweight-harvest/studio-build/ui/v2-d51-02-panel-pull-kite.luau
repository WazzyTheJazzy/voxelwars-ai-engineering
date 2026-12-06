assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405)
-- Giant Pumpkin v2 Drop 5.1, experience-designer build (report 243), replay file 02: GameGui.Panel.Pull and GameGui.Panel.Kite
-- (both Visible false; FairPlay.applyLayout shows the round's one subframe and applies its Panel* attributes), and 234 #3's
-- GameGui.Result.PunchLine.PopScale. Needs v2-d51-00-kit. Idempotent.
-- The two measure games share one card at the top centre (board B: the game panel under the band; architecture 239 6.2): the
-- big number on the left (FeetLabel "38 ft" / HeightLabel "312 ft"), two short lines on the right (PullLabel / TimeLabel, then
-- GoalLabel). ShowsHeader false: the shipped header's Portrait, Title and Line are placed for the 3.6 strip only, so each
-- card carries its own GoalLabel (the round module writes it; FairPlay.setLine's Line stays hidden for these two).
-- The card sits between the purse and the kite's slider column on both phones (measured 2026-10-25: purse right edge 319 px at
-- 844x390 and 283 px at 667x375 in the safe area; the slider column starts at W-141).
-- Panel.Kite.GustCue hangs under the card's right end, as the regatta's Steady does, beside the top of the slider.
-- The two short lines grow to 20-26 px on desktop (a 420 x 156 card; the phones stay at 14-16 px).
local K = _G.XDKit
assert(K, "run v2-d51-00-kit.luau first")
local C, F = K.C, K.F
local gui = game:GetService("StarterGui").GameGui
local panel = gui.Panel
local built = {}
local function layout(sub: Frame)
	sub:SetAttribute("PanelAnchor", Vector2.new(0, 0))
	sub:SetAttribute("PanelPosition", UDim2.new(0.436, 0, 0.013, 0))
	sub:SetAttribute("PanelSize", UDim2.fromScale(0.343, 0.31))
	sub:SetAttribute("PanelAspect", 2.7)
	sub:SetAttribute("PanelMinSize", Vector2.new(210, 78))
	sub:SetAttribute("PanelMaxSize", Vector2.new(420, 156))
	sub:SetAttribute("ShowsHeader", false)
end
local function numberLabel(name: string, sub: Frame, text: string)
	K.label(name, sub, text, F.LG, 22, 44, { Position = UDim2.fromScale(0.04, 0.1), Size = UDim2.fromScale(0.44, 0.8), TextColor3 = C.ink, ZIndex = 4 })
	local rule = K.frame("Divider", sub, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.505, 0.5), Size = UDim2.fromScale(0.012, 0.66),
		BackgroundColor3 = C.tan, BackgroundTransparency = 0, ZIndex = 4 })
	K.corner(rule, 0.5, 0)
end
local function goalLabel(sub: Frame, text: string)
	K.label("GoalLabel", sub, text, F.NH, 14, 20, { Position = UDim2.fromScale(0.535, 0.53), Size = UDim2.fromScale(0.44, 0.37),
		TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextColor3 = C.dim, ZIndex = 4 })
end

if panel:FindFirstChild("Pull") == nil then
	local pull = K.frame("Pull", panel, { Size = UDim2.fromScale(1, 1), ZIndex = 3, Visible = false })
	layout(pull)
	numberLabel("FeetLabel", pull, "38 ft")
	K.label("PullLabel", pull, "Pull 2 of 3 · 2 pumpkins", F.NH, 14, 22, { Position = UDim2.fromScale(0.535, 0.1), Size = UDim2.fromScale(0.44, 0.4),
		TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Bottom, TextColor3 = C.ink, ZIndex = 4 })
	goalLabel(pull, "A full pull for a punch")
	table.insert(built, "Panel.Pull")
end

if panel:FindFirstChild("Kite") == nil then
	local kite = K.frame("Kite", panel, { Size = UDim2.fromScale(1, 1), ZIndex = 3, Visible = false })
	layout(kite)
	numberLabel("HeightLabel", kite, "312 ft")
	K.label("TimeLabel", kite, "0:31 left", F.LG, 14, 26, { Position = UDim2.fromScale(0.535, 0.1), Size = UDim2.fromScale(0.44, 0.38),
		TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Bottom, TextColor3 = C.dim, ZIndex = 4 })
	goalLabel(kite, "100 ft for a punch")
	-- the gust's warning, 2 s ahead (Kite.GustWarnSeconds): a sky-blue tag with an up-arrow, popped in and out (pop / leave)
	local cue = K.frame("GustCue", kite, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 1.12), Size = UDim2.fromScale(0.7, 0.4), ZIndex = 6, Visible = false })
	K.new("UIScale", { Name = "PopScale", Scale = 1 }, cue)
	K.card(cue, 10, 3, C.kite, C.ink, 2.5, 6, 7)
	local arrow = K.frame("Arrow", cue, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.11, 0.5), Size = UDim2.fromScale(0, 0.62), ZIndex = 8 })
	K.ar(arrow, 1, "Height")
	local head = K.rect("Head", arrow, 0.5, 0.36, 0.5, 0.5, C.paper, 8, 45, 0.12)
	K.stroke(head, 1.5, C.ink)
	local shaft = K.rect("Shaft", arrow, 0.5, 0.66, 0.24, 0.56, C.paper, 9, 0, 0.3)
	K.stroke(shaft, 1.5, C.ink)
	local words = K.label("Label", cue, "Gust coming!", F.LG, 14, 20, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0.21, 0.52), Size = UDim2.fromScale(0.76, 0.72),
		TextColor3 = C.paper, ZIndex = 8 })
	K.stroke(words, 1.5, C.ink, 0, "Outline", true)
	table.insert(built, "Panel.Kite")
end

-- 234 #3: the punch line's pop (FairPlay pops Result.PunchLine.PopScale with PunchClack; the label has no other UIScale)
local punchLine = gui.Result.PunchLine
if punchLine:FindFirstChild("PopScale") == nil then
	K.new("UIScale", { Name = "PopScale", Scale = 1 }, punchLine)
	table.insert(built, "Result.PunchLine.PopScale")
end
return string.format("built now: %s | Panel.Pull %d desc V%s, Panel.Kite %d desc V%s, PunchLine.PopScale %s", if #built > 0 then table.concat(built, ", ") else "nothing",
	#panel.Pull:GetDescendants(), tostring(panel.Pull.Visible), #panel.Kite:GetDescendants(), tostring(panel.Kite.Visible), tostring(punchLine:FindFirstChild("PopScale") ~= nil))
