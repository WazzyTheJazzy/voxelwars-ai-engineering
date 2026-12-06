assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405)
-- Giant Pumpkin v2 Drop 5.1, experience-designer build (report 243), replay file 01 (built FIRST, architecture 239 section 2.4
-- rule 4: ActionBubble.init needs every LABEL_COPY button): ActionGui.Bubble.Buttons.LookButton and .CheerButton, both
-- Visible false (ActionBubble.render owns Visible once its 5.1 hunk lists them), and PropButton.Glyphs.Ride (Visible false;
-- render shows the one glyph the view names). Needs v2-d51-00-kit. Idempotent: each piece is built only if it is missing
-- (the first run left the CheerButton unparented; this file, run again, built it).
--   LookButton (S2): a clone of the shipped FaceButton (84 px at the 82 px button height: disc, Portrait, Label, KeyHint "F"),
--     the disc a pale sky blue, the Portrait the plain kite; PopScale sits on the Portrait (the button already carries the
--     PressScale ButtonFeel presses; a second UIScale on one GuiObject is ignored by the engine).
--   CheerButton (S4): a clone of the shipped StallButton (58 px: cream disc, Label, KeyHint "E") with a drawn Glyph, two
--     mittens clapping under three gold sparks.
--   PropButton.Glyphs.Ride (S3): a drawn hay trailer (wood bed, hay load, two wheels, the hitch).
local K = _G.XDKit
assert(K, "run v2-d51-00-kit.luau first")
local C = K.C
local buttons = game:GetService("StarterGui").ActionGui.Bubble.Buttons
local built = {}

-- LookButton
if buttons:FindFirstChild("LookButton") == nil then
	local look = buttons.FaceButton:Clone()
	look.Name = "LookButton"
	look.Visible = false
	look.LayoutOrder = 13 -- after GameButton (11): mode Kite shows GameButton, LookButton
	look.Disc.BackgroundColor3 = C.sky
	-- the FaceButton's disc gradient is orange (the face picker's pumpkin), which turned the sky disc orange: a pale sky one
	look.Disc.UIGradient.Color = ColorSequence.new(Color3.fromHex("#f4fbff"), Color3.fromHex("#bfe0f2"))
	look.Portrait.Image = "rbxassetid://" .. K.IDS.Kite_plain
	look.Portrait:SetAttribute("PortraitKey", "Items.Kite_plain")
	K.new("UIScale", { Name = "PopScale", Scale = 1 }, look.Portrait)
	look.Label.Text = "Look"
	look.Label.Size = UDim2.fromScale(1.25, 0.19) -- 14.4 px at 844x390 (the FaceButton's 0.1829 is 13.9: its 14 px word does not fit)
	look.KeyHint.Text = "F"
	look.Parent = buttons
	table.insert(built, "LookButton")
end

-- CheerButton
if buttons:FindFirstChild("CheerButton") == nil then
	local cheer = buttons.StallButton:Clone()
	cheer.Name = "CheerButton"
	cheer.Visible = false
	cheer.LayoutOrder = 14
	cheer.Icon:Destroy()
	cheer.Label.Text = "Cheer"
	cheer.Label.Size = UDim2.fromScale(1.34, 0.19) -- 14.3 px at 844x390, as PropButton's
	cheer.KeyHint.Text = "E"
	local glyph = K.frame("Glyph", cheer, { Size = UDim2.fromScale(0, 0.561), Position = UDim2.fromScale(0.5, 0.317), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 3 })
	K.ar(glyph, 1, "Height")
	local function mitten(name: string, x: number, rot: number, thumbSide: number)
		local hand = K.rect(name, glyph, x, 0.6, 0.27, 0.52, C.paper, 4, rot, 0.45)
		K.stroke(hand, 2, C.ink)
		local thumb = K.rect("Thumb", hand, 0.5 + 0.62 * thumbSide, 0.62, 0.42, 0.22, C.paper, 4, -40 * thumbSide, 0.5)
		K.stroke(thumb, 2, C.ink)
		K.rect("Cuff", hand, 0.5, 0.93, 1.06, 0.18, C.red, 5, 0, 0.3)
	end
	mitten("HandLeft", 0.37, 22, -1)
	mitten("HandRight", 0.63, -22, 1)
	for i, s in { { 0.5, 0.09, 0 }, { 0.24, 0.17, -38 }, { 0.76, 0.17, 38 } } do
		local spark = K.rect("Spark" .. i, glyph, s[1], s[2], 0.07, 0.17, C.gold, 6, s[3], 0.5)
		K.stroke(spark, 1.5, C.ink)
	end
	cheer.Parent = buttons
	table.insert(built, "CheerButton")
end

-- PropButton.Glyphs.Ride
local glyphs = buttons.PropButton.Glyphs
if glyphs:FindFirstChild("Ride") == nil then
	local ride = K.frame("Ride", glyphs, { Size = UDim2.fromScale(1, 1), ZIndex = 3, Visible = false })
	K.rect("Hitch", ride, 0.09, 0.66, 0.2, 0.07, C.ink, 3, 0, 0.5)
	local hay = K.rect("Hay", ride, 0.56, 0.42, 0.74, 0.34, C.hay, 3, 0, 0.42)
	K.stroke(hay, 2, C.ink)
	for i, x in { 0.32, 0.52, 0.72 } do
		K.rect("Straw" .. i, hay, x, 0.3, 0.16, 0.12, Color3.fromHex("#f0d878"), 4, -20 + 20 * i, 0.5)
	end
	local bed = K.rect("Bed", ride, 0.55, 0.64, 0.86, 0.24, C.wood, 4, 0, 0.18)
	K.stroke(bed, 2, C.ink)
	K.rect("Plank", bed, 0.5, 0.5, 0.92, 0.12, C.brown, 5, 0, 0.5)
	for i, x in { 0.33, 0.77 } do
		local wheel = K.dot("Wheel" .. i, ride, x, 0.82, 0.27, C.tyre, 6)
		K.stroke(wheel, 2, C.ink)
		K.dot("Hub", wheel, 0.5, 0.5, 0.38, C.brass, 7)
	end
	table.insert(built, "PropButton.Glyphs.Ride")
end
local look, cheer, ride = buttons:FindFirstChild("LookButton"), buttons:FindFirstChild("CheerButton"), glyphs:FindFirstChild("Ride")
return string.format("built now: %s | LookButton %d desc V%s, CheerButton %d desc V%s, Ride %d desc V%s",
	if #built > 0 then table.concat(built, ", ") else "nothing", #look:GetDescendants(), tostring(look.Visible),
	#cheer:GetDescendants(), tostring(cheer.Visible), #ride:GetDescendants(), tostring(ride.Visible))
