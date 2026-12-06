assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- Giant Pumpkin v2 Drop 5, experience-designer build (report 228), replay file 02: StarterGui.GameGui (Enabled false, every child
-- Visible false): the round's Panel (header + Regatta strip + Guess card, laid out per game from the subframe's Panel*
-- attributes), BigButton with the paddle Ring, LeaveButton, Result. Needs v2-d5-00-kit. Not built (scope cut 2026-10-24):
-- Panel.Pull and Panel.Kite (S1, S2) and GameGui.Slider (S2).
local K = _G.XDKit
assert(K, "run v2-d5-00-kit.luau first")
local C, F = K.C, K.F
local SG = game:GetService("StarterGui")
assert(SG:FindFirstChild("GameGui") == nil, "GameGui already exists")
local gui = K.new("ScreenGui", { Name = "GameGui", Enabled = false, DisplayOrder = 25, ResetOnSpawn = false, IgnoreGuiInset = false,
	ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets, ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
gui:SetAttribute("GameId", "")
gui:SetAttribute("RoundPhase", "")
-- Panel (as built: the strip layout in the GoalChip's place beside the purse)
local panel = K.frame("Panel", gui, { AnchorPoint = Vector2.new(0, 0), Position = UDim2.new(0.433, 5, 0.013, 0), Size = UDim2.fromScale(0.455, 0.31), Visible = false, ZIndex = 1 })
K.ar(panel, 3.6, "Fit").Name = "Aspect"
K.sizec(panel, Vector2.new(270, 75), Vector2.new(520, 145)).Name = "Bounds"
K.new("UIScale", { Name = "PopScale", Scale = 1 }, panel)
K.card(panel, 14, 4, C.card, C.brown, 3, 1, 2)
local portrait = K.image("Portrait", panel, K.IDS.Game_regatta, "Items.Game_regatta", { Size = UDim2.fromScale(0, 0.58), Position = UDim2.new(0, -8, 0.03, 0), ZIndex = 4 })
K.ar(portrait, 1, "Height")
K.label("Title", panel, "Pumpkin Regatta", F.LG, 14, 20, { Position = UDim2.fromScale(0.15, 0.07), Size = UDim2.fromScale(0.46, 0.28),
	TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Bottom, ZIndex = 4 })
K.label("Line", panel, "Finish for a punch", F.NH, 14, 15, { Position = UDim2.fromScale(0.15, 0.37), Size = UDim2.fromScale(0.5, 0.22),
	TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextColor3 = C.dim, ZIndex = 4 })
-- Panel.Regatta
local r = K.frame("Regatta", panel, { Size = UDim2.fromScale(1, 1), ZIndex = 3, Visible = false })
r:SetAttribute("PanelAnchor", Vector2.new(0, 0))
r:SetAttribute("PanelPosition", UDim2.new(0.433, 5, 0.013, 0))
r:SetAttribute("PanelSize", UDim2.fromScale(0.455, 0.31))
r:SetAttribute("PanelAspect", 3.6)
r:SetAttribute("PanelMinSize", Vector2.new(270, 75))
r:SetAttribute("PanelMaxSize", Vector2.new(520, 145))
r:SetAttribute("ShowsHeader", true)
K.label("PlaceLabel", r, "2nd", F.LG, 18, 34, { Position = UDim2.fromScale(0.6, 0.06), Size = UDim2.fromScale(0.19, 0.5),
	TextXAlignment = Enum.TextXAlignment.Right, TextYAlignment = Enum.TextYAlignment.Center, ZIndex = 4 })
K.label("TimeLabel", r, "0:31", F.LG, 14, 24, { Position = UDim2.fromScale(0.8, 0.13), Size = UDim2.fromScale(0.17, 0.4),
	TextXAlignment = Enum.TextXAlignment.Right, TextYAlignment = Enum.TextYAlignment.Center, TextColor3 = C.dim, ZIndex = 4 })
local track = K.frame("Standings", r, { Position = UDim2.fromScale(0.05, 0.66), Size = UDim2.fromScale(0.82, 0.16), BackgroundColor3 = C.ink, BackgroundTransparency = 0.82, ZIndex = 4 })
K.corner(track, 0.5, 0)
local SAMPLE = { [1] = { 0.38, "#c8653a" }, [2] = { 0.46, "#6f8f3a" }, [3] = { 0.54, "#f2c230" }, [4] = { 0.58, "#d9b84a" }, [5] = { 0.43, "#e3699b" }, [6] = { 0.30, "#c9a46a" } }
for lane = 1, 6 do
	local s = SAMPLE[lane]
	local own = lane == 3
	local dot = K.frame("Lane" .. lane, track, { Size = UDim2.fromScale(0, if own then 1.55 else 1.15), Position = UDim2.fromScale(s[1], 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.fromHex(s[2]), BackgroundTransparency = 0, ZIndex = if own then 7 else 5 })
	K.ar(dot, 1, "Height")
	K.corner(dot, 0.5, 0)
	K.stroke(dot, 2, C.ink)
	local ring = K.frame("You", dot, { Size = UDim2.fromScale(1.45, 1.45), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 6, Visible = own })
	K.corner(ring, 0.5, 0)
	K.stroke(ring, 3, C.glowEdge)
end
local flag = K.frame("FinishLine", r, { Position = UDim2.fromScale(0.885, 0.74), Size = UDim2.fromScale(0, 0.4), AnchorPoint = Vector2.new(0, 0.5), ZIndex = 5 })
K.ar(flag, 0.75, "Height")
K.frame("Pole", flag, { Size = UDim2.fromScale(0.16, 1), BackgroundColor3 = C.ink, BackgroundTransparency = 0, ZIndex = 5 })
local cloth = K.frame("Cloth", flag, { Position = UDim2.fromScale(0.16, 0), Size = UDim2.fromScale(0.84, 0.58), BackgroundColor3 = C.paper, BackgroundTransparency = 0, ZIndex = 5 })
K.stroke(cloth, 1.5, C.ink)
for i, xy in { { 0, 0 }, { 0.5, 0.5 } } do
	K.frame("Check" .. i, cloth, { Position = UDim2.fromScale(xy[1], xy[2]), Size = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = C.red, BackgroundTransparency = 0, ZIndex = 6 })
end
local steady = K.frame("Steady", r, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(0.97, 1.1), Size = UDim2.fromScale(0.3, 0.36), ZIndex = 6, Visible = false })
K.new("UIScale", { Name = "PopScale", Scale = 1 }, steady)
K.card(steady, 9, 3, C.card, C.ink, 2.5, 6, 7)
K.label("Label", steady, "Steady!", F.LG, 14, 22, { Size = UDim2.fromScale(0.86, 0.72), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
	TextColor3 = Color3.fromHex("#3f7d3a"), ZIndex = 8 })
-- Panel.Guess
local g = K.frame("Guess", panel, { Size = UDim2.fromScale(1, 1), ZIndex = 3, Visible = false })
g:SetAttribute("PanelAnchor", Vector2.new(0, 0))
g:SetAttribute("PanelPosition", UDim2.new(0, 8, 0.185, 0))
g:SetAttribute("PanelSize", UDim2.fromScale(0.53, 0.78))
g:SetAttribute("PanelAspect", 1.62)
g:SetAttribute("PanelMinSize", Vector2.new(300, 185))
g:SetAttribute("PanelMaxSize", Vector2.new(560, 346))
g:SetAttribute("ShowsHeader", false)
K.label("Question", g, "How heavy is this Lumina?", F.LG, 16, 24, { Position = UDim2.fromScale(0.05, 0.045), Size = UDim2.fromScale(0.9, 0.14), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4 })
K.label("HintLabel", g, "Your heaviest: 320 lbs Lumina", F.NH, 14, 16, { Position = UDim2.fromScale(0.05, 0.19), Size = UDim2.fromScale(0.9, 0.09),
	TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = C.dim, ZIndex = 4 })
local yard = K.frame("Steelyard", g, { Position = UDim2.fromScale(0.05, 0.3), Size = UDim2.fromScale(0.9, 0.31), ZIndex = 4 })
yard:SetAttribute("TravelFrom", 0.04)
yard:SetAttribute("TravelTo", 0.96)
local beam = K.frame("Beam", yard, { Position = UDim2.fromScale(0, 0.56), Size = UDim2.fromScale(1, 0.15), BackgroundColor3 = C.wood, BackgroundTransparency = 0, ZIndex = 4 })
K.corner(beam, 0.5, 0)
K.stroke(beam, 3, C.ink)
for i, x in { 0.012, 0.988 } do
	local knob = K.frame("Knob" .. i, beam, { Size = UDim2.fromScale(0, 1.7), Position = UDim2.fromScale(x, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = C.brass, BackgroundTransparency = 0, ZIndex = 5 })
	K.ar(knob, 1, "Height")
	K.corner(knob, 0.5, 0)
	K.stroke(knob, 2, C.ink)
end
local marks = K.frame("Marks", yard, { Size = UDim2.fromScale(1, 1), ZIndex = 5 })
for _, m in { { 0, "0" }, { 500, "500" }, { 1000, "1,000" }, { 1500, "1,500" }, { 2000, "2,000" } } do
	local x = 0.04 + 0.92 * m[1] / 2000
	local holder = K.frame("Mark" .. m[1], marks, { Position = UDim2.fromScale(x, 0), Size = UDim2.fromScale(0.16, 1), AnchorPoint = Vector2.new(0.5, 0), ZIndex = 5 })
	K.frame("Tick", holder, { Position = UDim2.fromScale(0.5, 0.46), Size = UDim2.new(0, 2, 0.34, 0), AnchorPoint = Vector2.new(0.5, 0), BackgroundColor3 = C.ink, BackgroundTransparency = 0, ZIndex = 5 })
	K.label("Label", holder, m[2], F.NH, 14, 15, { Position = UDim2.fromScale(0.5, 0.79), Size = UDim2.fromScale(1, 0.21), AnchorPoint = Vector2.new(0.5, 0), ZIndex = 5 })
end
local weight = K.button("Weight", yard, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.04 + 0.92 * 500 / 2000, 0.66), Size = UDim2.fromScale(0, 0.82), ZIndex = 6 })
weight:SetAttribute("UiSkipAnim", true)
K.ar(weight, 0.9, "Height")
K.sizec(weight, Vector2.new(44, 44))
local body = K.frame("Body", weight, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.04), Size = UDim2.fromScale(0.66, 0.6), BackgroundColor3 = C.brass, BackgroundTransparency = 0, ZIndex = 7 })
K.corner(body, 0.18, 0)
K.stroke(body, 3, C.ink)
K.frame("Cap", body, { Size = UDim2.fromScale(1, 0.24), BackgroundColor3 = Color3.fromHex("#a8852a"), BackgroundTransparency = 0, ZIndex = 8 })
K.frame("Shine", body, { Position = UDim2.fromScale(0.2, 0.34), Size = UDim2.fromScale(0.1, 0.5), BackgroundColor3 = C.white, BackgroundTransparency = 0.45, ZIndex = 8 })
local hook = K.frame("Hook", weight, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.6), Size = UDim2.fromScale(0, 0.3), ZIndex = 6 })
K.ar(hook, 1, "Height")
K.corner(hook, 0.5, 0)
K.stroke(hook, 3, C.ink)
K.pill("MinusButton", g, "-10", C.cream, C.ink, false, { Position = UDim2.fromScale(0.05, 0.64), Size = UDim2.fromScale(0.155, 0.2), ZIndex = 4 })
K.label("LbsLabel", g, "420 lbs", F.LG, 18, 32, { Position = UDim2.fromScale(0.22, 0.635), Size = UDim2.fromScale(0.305, 0.21), ZIndex = 4 })
K.pill("PlusButton", g, "+10", C.cream, C.ink, false, { Position = UDim2.fromScale(0.54, 0.64), Size = UDim2.fromScale(0.155, 0.2), ZIndex = 4 })
K.pill("GuessButton", g, "Guess", C.leaf, C.paper, true, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(0.95, 0.635), Size = UDim2.fromScale(0.22, 0.21), ZIndex = 4 })
K.label("StatusLabel", g, "One guess a day · weighed at the next weigh-off", F.NH, 14, 15, { Position = UDim2.fromScale(0.05, 0.865), Size = UDim2.fromScale(0.9, 0.095),
	TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = C.dim, ZIndex = 4 })
-- BigButton
local big = K.button("BigButton", gui, { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -10, 1, -12), Size = UDim2.fromScale(0, 0.38), Visible = false, ZIndex = 1 })
big:SetAttribute("UiSkipAnim", true)
K.ar(big, 1, "Height")
K.sizec(big, Vector2.new(96, 96), Vector2.new(150, 150))
K.new("UIScale", { Name = "PopScale", Scale = 1 }, big)
local ring = K.frame("Ring", big, { Size = UDim2.fromScale(1.45, 1.45), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 1 })
K.corner(ring, 0.5, 0)
K.stroke(ring, 5, Color3.fromHex("#fff3b0"))
ring:SetAttribute("ClosingColor", Color3.fromHex("#fff3b0"))
ring:SetAttribute("GoodColor", Color3.fromHex("#9be07a"))
ring:SetAttribute("SplashColor", Color3.fromHex("#e56b5d"))
ring:SetAttribute("FromScale", 1.45)
ring:SetAttribute("ToScale", 1)
local shadow = K.frame("Shadow", big, { Size = UDim2.fromScale(1, 1), Position = UDim2.new(0, 0, 0, 5), BackgroundColor3 = C.ink, BackgroundTransparency = 0, ZIndex = 2 })
K.corner(shadow, 0.5, 0)
local face = K.frame("Face", big, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.teal, BackgroundTransparency = 0, ZIndex = 3 })
K.corner(face, 0.5, 0)
K.stroke(face, 4, C.ink)
K.new("UIGradient", { Name = "UIGradient", Rotation = 90, Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(205, 205, 205)) }, face)
local shine = K.frame("Shine", big, { Size = UDim2.fromScale(0.26, 0.16), Position = UDim2.fromScale(0.34, 0.2), AnchorPoint = Vector2.new(0.5, 0.5),
	BackgroundColor3 = C.white, BackgroundTransparency = 0.6, Rotation = -25, ZIndex = 4 })
K.corner(shine, 0.5, 0)
local bl = K.label("Label", big, "Paddle", F.LG, 16, 30, { Size = UDim2.fromScale(0.8, 0.32), Position = UDim2.fromScale(0.5, 0.52), AnchorPoint = Vector2.new(0.5, 0.5), TextColor3 = C.paper, ZIndex = 5 })
K.stroke(bl, 2, C.ink, 0, "Outline", true)
-- LeaveButton
local leave = K.button("LeaveButton", gui, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0.013, 0), Size = UDim2.fromScale(0, 0.17), Visible = false, ZIndex = 10 })
K.ar(leave, 1, "Height")
K.sizec(leave, Vector2.new(44, 44), Vector2.new(60, 60))
K.card(leave, 10, 3, C.red, C.ink, 3, 10, 11)
K.cross(leave, 12)
-- Result
local res = K.frame("Result", gui, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.56), Size = UDim2.fromScale(0.56, 0.8), Visible = false, ZIndex = 20 })
res:SetAttribute("ResultKind", "")
K.ar(res, 1.8, "Fit").Name = "Aspect"
K.sizec(res, Vector2.new(300, 170), Vector2.new(560, 311)).Name = "Bounds"
K.new("UIScale", { Name = "PopScale", Scale = 1 }, res)
K.card(res, 16, 5, C.card, C.brown, 3, 20, 21)
K.label("Title", res, "Pumpkin Regatta", F.LG, 16, 24, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.045), Size = UDim2.fromScale(0.86, 0.12), TextColor3 = C.red, ZIndex = 22 })
local pennant = K.frame("Pennant", res, { Position = UDim2.fromScale(0.07, 0.19), Size = UDim2.fromScale(0, 0.44), ZIndex = 22, Visible = false })
K.ar(pennant, 0.82, "Height")
K.new("UIScale", { Name = "PopScale", Scale = 1 }, pennant)
K.image("Flag", pennant, K.IDS.Pennant, "Items.Pennant", { Size = UDim2.fromScale(1, 1), ImageColor3 = C.teal, ZIndex = 22 })
for i, x in { 0.36, 0.64, 0.5 } do
	local star = K.image("Star" .. i, pennant, K.IDS.PennantStar, "Items.PennantStar", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(x, 0.3), Size = UDim2.fromScale(0.27, 0), ZIndex = 23, Visible = i < 3 })
	K.ar(star, 1, "Width")
	K.new("UIScale", { Name = "PopScale", Scale = 1 }, star)
end
K.label("MarkLabel", res, "41.2 s", F.LG, 24, 44, { Position = UDim2.fromScale(0.36, 0.17), Size = UDim2.fromScale(0.58, 0.24), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 22 })
K.label("BestLabel", res, "Personal best!", F.NH, 14, 18, { Position = UDim2.fromScale(0.36, 0.42), Size = UDim2.fromScale(0.58, 0.09), TextXAlignment = Enum.TextXAlignment.Left,
	TextColor3 = Color3.fromHex("#3f7d3a"), ZIndex = 22 })
K.label("PlaceLabel", res, "2nd of 6", F.NH, 14, 18, { Position = UDim2.fromScale(0.36, 0.52), Size = UDim2.fromScale(0.58, 0.09), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 22 })
K.label("PunchLine", res, "Punched! 2 of 3 on your Fair Card", F.LG, 14, 20, { Position = UDim2.fromScale(0.07, 0.655), Size = UDim2.fromScale(0.86, 0.09), TextColor3 = C.red, ZIndex = 22 })
K.pill("AgainButton", res, "Again", C.cream, C.ink, false, { Position = UDim2.fromScale(0.07, 0.765), Size = UDim2.fromScale(0.4, 0.19), ZIndex = 22 })
K.pill("DoneButton", res, "Done", C.leaf, C.paper, true, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(0.93, 0.765), Size = UDim2.fromScale(0.4, 0.19), ZIndex = 22 })
gui.Parent = SG
return "GameGui " .. #gui:GetDescendants() .. " descendants, Enabled " .. tostring(gui.Enabled)
