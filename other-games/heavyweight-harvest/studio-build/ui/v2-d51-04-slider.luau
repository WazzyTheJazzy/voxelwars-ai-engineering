assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405)
-- Giant Pumpkin v2 Drop 5.1, experience-designer build (report 243), replay file 04: GameGui.Slider, Kite Hill's line control
-- (Visible false; FairPlay shows it for a Slider game, whose BigButton hides). Needs v2-d51-00-kit. Idempotent.
-- Board B (the kite frame): a dark rounded track up the right side, the green lift band riding it, a cream knob with a gold kite
-- under the thumb. Placed clear of what stays on screen in a round (measured 2026-10-25 in the safe area): Leave (top right) and
-- the bag button below it, so the column's centre is 109 px in from the right edge (the knob's right edge 85 px in, the touch
-- column's 77), and it runs the whole height: the Slider frame IS the knob's travel, 32 px inside the top and bottom (247 px
-- at 844x390, 253 at 667x375, at most 400 on desktop so it stays above the bag button there; 32 keeps the 60 px desktop knob
-- inside the safe area at the travel's ends).
-- Every Y below is a share of that travel, so the code needs no pixels:
--   Thumb.Position.Y.Scale = 1 - notch / Kite.Notches (20 at the top);
--   Band: AnchorPoint (0.5, 0), Position.Y.Scale = 1 - hi, Size.Y.Scale = hi - lo (lo, hi in 0..1, the wind's band);
--   Marks.Mark5/10/15 sit at notches 5, 10 and 15.
-- Track is the touch column (Active): a tap there sets the notch under the finger; the Thumb drags. Cue is the countdown and
-- GO bubble left of the column's middle ("3", "2", "1", "Fly!"), where the BigButton shows them for the other games.
local K = _G.XDKit
assert(K, "run v2-d51-00-kit.luau first")
local C, F = K.C, K.F
local gui = game:GetService("StarterGui").GameGui
if gui:FindFirstChild("Slider") then
	return "Slider already built: " .. #gui.Slider:GetDescendants() .. " desc"
end
local slider = K.frame("Slider", nil, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -77, 0, 32), Size = UDim2.new(0, 64, 1, -64), Visible = false, ZIndex = 30 })
K.sizec(slider, Vector2.new(64, 150), Vector2.new(64, 400))
local track = K.frame("Track", slider, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 0, 1, 64), Active = true, ZIndex = 30 })
local rail = K.frame("Rail", track, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(0, 26, 1, -28),
	BackgroundColor3 = C.ink, BackgroundTransparency = 0.42, ZIndex = 31 })
K.corner(rail, 0.5, 0)
K.stroke(rail, 3, C.ink)
local marks = K.frame("Marks", slider, { Size = UDim2.fromScale(1, 1), ZIndex = 32 })
for _, n in { 5, 10, 15 } do
	K.rect("Mark" .. n, marks, 0.5, 1 - n / 20, 0.16, 0.012, C.paper, 32, 0, 0.5).BackgroundTransparency = 0.45
end
local band = K.frame("Band", slider, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.38), Size = UDim2.new(0, 22, 0.24, 0),
	BackgroundColor3 = C.leaf, BackgroundTransparency = 0.12, ZIndex = 33 })
K.corner(band, 0, 10)
K.stroke(band, 2, C.paper, 0.25)
for i, y in { 0.34, 0.66 } do
	K.rect("Lift" .. i, band, 0.5, y, 0.5, 0.05, C.paper, 33, 0, 0.5).BackgroundTransparency = 0.35
end
local thumb = K.button("Thumb", slider, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0, 0.19), ZIndex = 34 }, false)
thumb:SetAttribute("UiSkipAnim", true) -- FairPlay owns its feel (drag); ButtonFeel would add a PressScale that hides PopScale
K.ar(thumb, 1, "Height")
K.sizec(thumb, Vector2.new(44, 44), Vector2.new(60, 60))
K.new("UIScale", { Name = "PopScale", Scale = 1 }, thumb)
local shadow = K.dot("Shadow", thumb, 0.5, 0.5, 1, C.ink, 34)
shadow.Position = UDim2.new(0.5, 0, 0.5, 3)
local disc = K.dot("Disc", thumb, 0.5, 0.5, 1, C.cream, 35)
K.stroke(disc, 3.5, C.ink)
local kite = K.rect("Kite", thumb, 0.5, 0.5, 0.42, 0.42, C.gold, 36, 45, 0.08)
K.stroke(kite, 2, C.ink)
K.rect("SparUp", thumb, 0.5, 0.5, 0.05, 0.5, C.ink, 37, 0, 0.5)
K.rect("SparAcross", thumb, 0.5, 0.46, 0.36, 0.05, C.ink, 37, 0, 0.5)
-- the countdown and GO bubble, left of the column (its tail points at it)
-- (sized as a box the aspect fits inside: a height-driven ScaleWithParentSize aspect is capped by the 64 px column's width; it
-- sits at 0.62 of the travel, below the kite card's GustCue: the check, v2-d51-98)
local cue = K.frame("Cue", slider, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(0, -14, 0.62, 0), Size = UDim2.new(0, 104, 0.26, 0), ZIndex = 36, Visible = false })
K.ar(cue, 1.55, "Fit")
K.sizec(cue, Vector2.new(84, 54), Vector2.new(130, 84))
K.new("UIScale", { Name = "PopScale", Scale = 1 }, cue)
local tail = K.frame("Tail", cue, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -1, 0.5, 0), Size = UDim2.fromScale(0, 0.3),
	Rotation = 45, BackgroundColor3 = C.card, BackgroundTransparency = 0, ZIndex = 36 })
K.ar(tail, 1, "Height")
K.stroke(tail, 2.5, C.ink)
K.card(cue, 14, 4, C.card, C.ink, 3, 36, 37)
K.frame("TailCover", cue, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -2, 0.5, 0), Size = UDim2.fromScale(0.12, 0.36),
	BackgroundColor3 = C.card, BackgroundTransparency = 0, ZIndex = 38 })
local words = K.label("Label", cue, "3", F.LG, 22, 44, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.53), Size = UDim2.fromScale(0.84, 0.7),
	TextColor3 = C.kite, ZIndex = 39 })
K.stroke(words, 2, C.ink, 0, "Outline", true)
slider.Parent = gui
local scales = 0
for _, c in thumb:GetChildren() do
	if c:IsA("UIScale") then
		scales += 1
	end
end
return string.format("GameGui.Slider built: %d desc, Visible %s; Thumb UiSkipAnim %s, UIScales on Thumb: %d", #slider:GetDescendants(), tostring(slider.Visible),
	tostring(thumb:GetAttribute("UiSkipAnim")), scales)
