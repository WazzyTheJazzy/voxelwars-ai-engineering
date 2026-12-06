assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405)
-- Giant Pumpkin v2 Drop 5.1, experience-designer build (report 243), replay file 03: GameGui.Dial, the Tractor Pull's rev gauge
-- (Visible false; Client.TractorPull shows it for its round). Needs v2-d51-00-kit. Idempotent.
-- Board B (art/review-drop5, the pull frame): the gauge sits beside the Pedal button, left of it, its foot level with the
-- button's middle, so the eye that watches the needle is right over the thumb that holds. A Panel child cannot anchor to the
-- screen's corner, so the gauge is GameGui's own child (as the kite's Slider is), not Panel.Pull.Dial (handoff 243b 2.3).
-- A tractor's rev counter, never a reel or a chase bar: a cream half-dial on a wooden foot, 40 segments round the arc from the
-- left (needle 0) to the right (needle 1), each 0.025 of the travel (Pull.DialTicks), the ink needle pivoting on a brass hub.
-- Geometry, in the Dial's own scale (aspect 1.45, W = 1.45 H): the hub at (0.5, 0.9); the face a disc of 0.96 W round the hub,
-- clipped to its upper half by Arc; tick i's centre at radius 0.375 W and angle -90 + 180 (i - 0.5) / 40 degrees from straight
-- up (clockwise positive), 0.022 W wide and 0.1 W long, turned by that angle; the needle a square of 0.84 W centred on the hub
-- (GuiObject.Rotation turns about an element's centre), its Bar 0.4 W from the hub up: Rotation -90 + 180 * needle.
local K = _G.XDKit
assert(K, "run v2-d51-00-kit.luau first")
local C = K.C
local gui = game:GetService("StarterGui").GameGui
if gui:FindFirstChild("Dial") then
	return "Dial already built: " .. #gui.Dial:GetDescendants() .. " desc"
end
local ASPECT = 1.45
local HUB_X, HUB_Y = 0.5, 0.9
local TICKS = 40
local R_TICK, TICK_W, TICK_L = 0.375, 0.022, 0.1
local dial = K.frame("Dial", nil, { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -164, 1, -70), Size = UDim2.fromScale(0, 0.3), Visible = false, ZIndex = 2 })
dial:SetAttribute("GreenColor", C.leaf)
dial:SetAttribute("RedColor", C.red)
dial:SetAttribute("OffColor", C.tan)
dial:SetAttribute("UnlitTransparency", 0.55) -- a tick past the needle (the arc fills as the revs climb); lit ticks are 0
K.ar(dial, ASPECT, "Height")
K.sizec(dial, Vector2.new(116, 80), Vector2.new(203, 140))
-- the face: a disc round the hub, its upper half shown (Arc clips at the hub line), with an inner bezel ring
local arc = K.shape("Arc", dial, { Size = UDim2.fromScale(1, HUB_Y), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 2 })
local face = K.frame("Face", arc, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 1), Size = UDim2.fromScale(0.96, 0),
	BackgroundColor3 = C.card, BackgroundTransparency = 0, ZIndex = 3 })
K.ar(face, 1, "Width")
K.corner(face, 0.5, 0)
K.stroke(face, 3, C.ink)
local rim = K.frame("Rim", arc, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 1), Size = UDim2.fromScale(0.9, 0), ZIndex = 3 })
K.ar(rim, 1, "Width")
K.corner(rim, 0.5, 0)
K.stroke(rim, 1.5, C.tan, 0.2)
-- the foot: a wooden bar across the dial's bottom, the hub on it
local foot = K.frame("Foot", dial, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, HUB_Y), Size = UDim2.fromScale(0.97, 0.16),
	BackgroundColor3 = C.wood, BackgroundTransparency = 0, ZIndex = 4 })
K.corner(foot, 0.5, 0)
K.stroke(foot, 2.5, C.ink)
-- the 40 segments (ImageLabels without an image: the code sets BackgroundColor3 and BackgroundTransparency)
local ticks = K.frame("Ticks", dial, { Size = UDim2.fromScale(1, 1), ZIndex = 5 })
for i = 1, TICKS do
	local value = (i - 0.5) / TICKS
	local theta = math.rad(-90 + 180 * value)
	local color = if value >= 0.85 then C.red elseif value >= 0.40 and value <= 0.78 then C.leaf else C.tan -- the sample: load 1 at 0 ft
	local tick = K.shape(string.format("Tick%02d", i), ticks, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(HUB_X + R_TICK * math.sin(theta), HUB_Y - R_TICK * ASPECT * math.cos(theta)),
		Size = UDim2.fromScale(TICK_W, TICK_L * ASPECT),
		Rotation = math.deg(theta),
		BackgroundColor3 = color,
		BackgroundTransparency = if value <= 0.62 then 0 else 0.55, -- the sample needle at 0.62
		ZIndex = 5,
		LayoutOrder = i,
	})
	tick:SetAttribute("Value", value) -- the needle value at the segment's centre
	K.corner(tick, 0.5, 0)
end
-- the needle: a square centred on the hub (it turns about its centre), the visible Bar from the hub up and a short Tail
local needle = K.shape("Needle", dial, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(HUB_X, HUB_Y), Size = UDim2.fromScale(0.84, 0),
	BackgroundTransparency = 1, Rotation = -90 + 180 * 0.62, ZIndex = 7 })
K.ar(needle, 1, "Width")
local bar = K.frame("Bar", needle, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.042, 0.476),
	BackgroundColor3 = C.ink, BackgroundTransparency = 0, ZIndex = 7 })
K.corner(bar, 0.5, 0)
K.stroke(bar, 1, C.paper, 0.15)
local tail = K.frame("Tail", needle, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.075, 0.09),
	BackgroundColor3 = C.ink, BackgroundTransparency = 0, ZIndex = 7 })
K.corner(tail, 0.4, 0)
local hub = K.frame("Hub", dial, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(HUB_X, HUB_Y), Size = UDim2.fromScale(0.11, 0),
	BackgroundColor3 = C.brass, BackgroundTransparency = 0, ZIndex = 8 })
K.ar(hub, 1, "Width")
K.corner(hub, 0.5, 0)
K.stroke(hub, 2.5, C.ink)
-- the wheel-spin swirl (a stall): a tyre spinning in its dust over the dial's middle; Visible false, the code sways it
local stall = K.shape("Stall", dial, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(HUB_X, 0.5), Size = UDim2.fromScale(0, 0.46),
	BackgroundTransparency = 1, ZIndex = 9, Visible = false })
K.ar(stall, 1, "Height")
for i, p in { { 0.16, 0.8, 0.32 }, { 0.84, 0.8, 0.3 }, { 0.5, 0.92, 0.26 } } do
	local puff = K.dot("Puff" .. i, stall, p[1], p[2], p[3], C.paper, 9)
	K.stroke(puff, 2, C.tan)
end
local tyre = K.dot("Tyre", stall, 0.5, 0.5, 0.62, C.tyre, 10)
K.stroke(tyre, 2.5, C.ink)
for i, rot in { 0, 60, 120 } do
	K.rect("Spoke" .. i, tyre, 0.5, 0.5, 0.86, 0.11, C.hub, 11, rot, 0.5)
end
K.dot("HubCap", tyre, 0.5, 0.5, 0.36, C.brass, 12)
for i, s in { { 0.1, 0.28, -45 }, { 0.9, 0.28, 45 }, { 0.5, 0.06, 90 } } do
	local mark = K.rect("Spin" .. i, stall, s[1], s[2], 0.26, 0.09, C.paper, 12, s[3], 0.5)
	K.stroke(mark, 1.5, C.ink)
end
dial.Parent = gui
return string.format("GameGui.Dial built: %d desc, %d ticks, Visible %s", #dial:GetDescendants(), #ticks:GetChildren(), tostring(dial.Visible))
