assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405)
-- Giant Pumpkin v2 Drop 5.1, ui-designer finisher (report 250), chunk 06: report 243 ISSUES #10, the Cheer glyph.
-- At 53 px (the button at 844x390) the clapping mittens read as two white shapes with red cuffs. Redrawn as two raised hands in the
-- fair's glove style: yellow #ffd65a (the glow colour, so they stand out of the cream disc) with 1.5 px ink outlines, a palm, three
-- fingers of three lengths and an outer thumb on each, a red cuff, and the three gold sparks above. Seen in a play client's rig at
-- 53 x 75 px and at 4x beside the Ride and Look buttons: the fingers read at 53 px; the thumbs-in and the roof-shaped variants tried
-- first read as praying hands (thumbs in) and as a tent (roof), so the hands tilt outward with the thumbs outside.
-- Only the children of CheerButton.Glyph change (the Glyph frame, the disc, the label and the key hint are untouched; the code reads
-- only the Disc, for the press cooldown's dim). Names kept: HandLeft, HandRight (each with Thumb and Cuff), Spark1..3. New inside a
-- hand: Palm, Finger1..3. Everything is a transparent-holder Frame with a UICorner and UIStroke, no image.
-- Idempotent: it clears the Glyph's GuiObject children and rebuilds them. Undo: ui/v2-d51-250-97-rollback.luau.
local glyph = game:GetService("StarterGui").ActionGui.Bubble.Buttons.CheerButton.Glyph :: Frame
local INK, RED, GOLD, YELLOW = Color3.fromHex("#4a2e1a"), Color3.fromHex("#c8473a"), Color3.fromHex("#f2c230"), Color3.fromHex("#ffd65a")
local STROKE = 1.5
local SEP, TILT, THUMB_REACH, THUMB_W, THUMB_H, HAND_W, FINGER_W = 0.25, 12, 0.46, 0.2, 0.32, 0.42, 0.25
local function frame(name: string, parent: Instance, props: { [string]: any }): Frame
	local f = Instance.new("Frame")
	f.Name = name
	f.BackgroundTransparency = 1
	f.BorderSizePixel = 0
	for k, v in props do
		(f :: any)[k] = v
	end
	f.Parent = parent
	return f
end
local function pill(name: string, parent: Instance, x: number, y: number, w: number, h: number, color: Color3, z: number, rot: number, th: number, round: number): Frame
	local f = frame(name, parent, { Size = UDim2.fromScale(w, h), Position = UDim2.fromScale(x, y), AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = color, BackgroundTransparency = 0, ZIndex = z, Rotation = rot })
	local corner = Instance.new("UICorner")
	corner.Name = "UICorner"
	corner.CornerRadius = UDim.new(round, 0)
	corner.Parent = f
	local stroke = Instance.new("UIStroke")
	stroke.Name = "Stroke"
	stroke.Thickness = th
	stroke.Color = INK
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border -- the house style (the kit's K.stroke)
	stroke.LineJoinMode = Enum.LineJoinMode.Round
	stroke.Parent = f
	return f
end
-- a glove: palm, three fingers (index, middle, ring), an outer thumb and a red cuff; side -1 is the left hand, +1 the right
local function hand(name: string, cx: number, side: number, rot: number)
	local h = frame(name, glyph, { Size = UDim2.fromScale(HAND_W, 0.74), Position = UDim2.fromScale(cx, 0.96), AnchorPoint = Vector2.new(0.5, 1),
		Rotation = rot, ZIndex = 4 })
	pill("Palm", h, 0.5, 0.70, 0.84, 0.46, YELLOW, 4, 0, STROKE, 0.30)
	local xs = { 0.5 - 0.27, 0.5, 0.5 + 0.27 }
	local hs = { 0.50, 0.58, 0.48 }
	for i = 1, 3 do
		pill("Finger" .. i, h, xs[i], 0.62 - hs[i] / 2, FINGER_W, hs[i], YELLOW, 5, 0, STROKE, 0.5)
	end
	pill("Thumb", h, 0.5 + side * THUMB_REACH, 0.68, THUMB_W, THUMB_H, YELLOW, 5, side * 38, STROKE, 0.5)
	pill("Cuff", h, 0.5, 0.94, 0.90, 0.17, RED, 6, 0, STROKE, 0.30)
end
for _, child in glyph:GetChildren() do
	if child:IsA("GuiObject") then
		child:Destroy()
	end
end
hand("HandLeft", 0.5 - SEP, -1, -TILT)
hand("HandRight", 0.5 + SEP, 1, TILT)
pill("Spark1", glyph, 0.5, 0.09, 0.07, 0.17, GOLD, 6, 0, STROKE, 0.5)
pill("Spark2", glyph, 0.28, 0.13, 0.07, 0.15, GOLD, 6, -38, STROKE, 0.5)
pill("Spark3", glyph, 0.72, 0.13, 0.07, 0.15, GOLD, 6, 38, STROKE, 0.5)
local names = {}
for _, d in glyph:GetDescendants() do
	if d:IsA("GuiObject") then
		table.insert(names, d.Name)
	end
end
return string.format("Glyph rebuilt: %d GuiObjects (%s)", #names, table.concat(names, " "))
