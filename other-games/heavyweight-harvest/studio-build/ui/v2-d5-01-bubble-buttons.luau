assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- Giant Pumpkin v2 Drop 5, experience-designer build (report 228), replay file 01: ActionGui.Bubble.Buttons.GameButton and
-- .PropButton, both Visible false (ActionBubble.render owns Visible once its Drop 5 hunk lists them). Needs v2-d5-00-kit.
-- GameButton: a clone of the shipped TendButton (green disc, portrait, verb, two-line status, E), design width 228 at the 82 px
-- button height. PropButton: a clone of the shipped StallButton (cream disc, label, E) with three drawn glyphs in place of
-- the seed icon (Pat a heart, Splash three drops, Sit a hay bale; all hidden until the provider names one). Not built (scope cut
-- 2026-10-24): LookButton (S2 Kite Hill) and CheerButton (S4 cheer).
local K = _G.XDKit
assert(K, "run v2-d5-00-kit.luau first")
local C = K.C
local buttons = game:GetService("StarterGui").ActionGui.Bubble.Buttons
assert(buttons:FindFirstChild("GameButton") == nil and buttons:FindFirstChild("PropButton") == nil, "already built")
-- GameButton
local b = buttons.TendButton:Clone()
b.Name = "GameButton"
b.Visible = false
b.LayoutOrder = 11
local W = 228
b:FindFirstChildOfClass("UIAspectRatioConstraint").AspectRatio = W / 82
local cx = (0.010 * 208 + 0.732 * 82 / 2) / W
b.Disc.Position = UDim2.new(2.08 / W, 0, 0.5, -2)
b.DiscShadow.Position = UDim2.new(2.08 / W, 0, 0.5, 1)
b.Glow.Position = UDim2.new(cx, 0, 0.5, -2)
b.Portrait.Position = UDim2.new(cx, 0, 0.5, -2)
b.Portrait.Image = "rbxassetid://" .. K.IDS.Game_regatta
b.Portrait:SetAttribute("PortraitKey", "Items.Game_regatta")
b.Label.Text = "Race"
b.Label.Position = UDim2.fromScale(0.315, 0.06)
b.Label.Size = UDim2.fromScale(0.665, 0.36)
b.Label.TextXAlignment = Enum.TextXAlignment.Left
b.Label.TextYAlignment = Enum.TextYAlignment.Bottom
b.StatusLabel.Text = "Today: a punch"
b.StatusLabel.Position = UDim2.fromScale(0.315, 0.44)
b.StatusLabel.Size = UDim2.fromScale(0.665, 0.5)
b.StatusLabel.TextXAlignment = Enum.TextXAlignment.Left
b.StatusLabel.TextYAlignment = Enum.TextYAlignment.Top
b.StatusLabel.TextWrapped = true
b.StatusLabel:FindFirstChildOfClass("UITextSizeConstraint").MaxTextSize = 16
b.KeyHint.Text = "E"
b.Parent = buttons
-- PropButton
local p = buttons.StallButton:Clone()
p.Name = "PropButton"
p.Visible = false
p.LayoutOrder = 12
p.Icon:Destroy()
p.Label.Text = "Sit"
p.Label.Size = UDim2.fromScale(1.34, 0.19) -- 14.3 px at 844x390, so its 14 px word fits (the shipped labels are 13.7)
p.KeyHint.Text = "E"
local glyphs = K.frame("Glyphs", p, { Size = UDim2.fromScale(0, 0.561), Position = UDim2.fromScale(0.5, 0.317), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 3 })
K.ar(glyphs, 1, "Height")
local function dot(name: string, parent: Instance, x: number, y: number, d: number, color: Color3, z: number, rot: number?, round: number?): Frame
	local f = K.frame(name, parent, { Size = UDim2.fromScale(d, d), Position = UDim2.fromScale(x, y), AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = color, BackgroundTransparency = 0, ZIndex = z, Rotation = rot or 0 })
	K.corner(f, round or 0.5, 0)
	return f
end
local pat = K.frame("Pat", glyphs, { Size = UDim2.fromScale(1, 1), ZIndex = 3, Visible = false })
dot("LobeLeft", pat, 0.3, 0.38, 0.5, C.heart, 3)
dot("LobeRight", pat, 0.7, 0.38, 0.5, C.heart, 3)
dot("Point", pat, 0.5, 0.58, 0.5, C.heart, 3, 45, 0.12)
dot("Shine", pat, 0.3, 0.3, 0.13, C.white, 4).BackgroundTransparency = 0.25
local splash = K.frame("Splash", glyphs, { Size = UDim2.fromScale(1, 1), ZIndex = 3, Visible = false })
local function drop(name: string, x: number, y: number, s: number, color: Color3)
	local d = K.frame(name, splash, { Size = UDim2.fromScale(s, s), Position = UDim2.fromScale(x, y), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 3 })
	dot("Ball", d, 0.5, 0.64, 0.6, color, 3)
	dot("Tip", d, 0.5, 0.5, 0.425, color, 3, 45, 0.08)
end
drop("DropMiddle", 0.5, 0.46, 0.72, C.pond)
drop("DropLeft", 0.17, 0.66, 0.42, C.splash)
drop("DropRight", 0.83, 0.66, 0.42, C.splash)
local sit = K.frame("Sit", glyphs, { Size = UDim2.fromScale(1, 1), ZIndex = 3, Visible = false })
local bale = K.frame("Bale", sit, { Size = UDim2.fromScale(0.9, 0.56), Position = UDim2.fromScale(0.5, 0.56), AnchorPoint = Vector2.new(0.5, 0.5),
	BackgroundColor3 = C.hay, BackgroundTransparency = 0, ZIndex = 3 })
K.corner(bale, 0.22, 0)
K.stroke(bale, 2, C.ink)
for i, x in { 0.3, 0.7 } do
	K.frame("Band" .. i, bale, { Size = UDim2.fromScale(0.09, 1), Position = UDim2.fromScale(x, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = C.hayDark, BackgroundTransparency = 0, ZIndex = 4 })
end
K.frame("Straw", bale, { Size = UDim2.fromScale(0.86, 0.16), Position = UDim2.fromScale(0.5, 0.1), AnchorPoint = Vector2.new(0.5, 0),
	BackgroundColor3 = Color3.fromHex("#f0d878"), BackgroundTransparency = 0, ZIndex = 4 })
p.Parent = buttons
return "GameButton " .. #b:GetDescendants() .. " desc, PropButton " .. #p:GetDescendants() .. " desc, both Visible false"
