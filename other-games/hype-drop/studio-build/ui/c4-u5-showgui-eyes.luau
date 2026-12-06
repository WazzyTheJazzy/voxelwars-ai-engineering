assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 4 (story build), ui-designer N6, chunk u5: the deferred cycle 2 ShowGui and wall pass.
--  1. ShowGui.ShowCard.Title: a NightInk text outline (TextStrokeTransparency 0.15). The Venue style has no glass
--     (Showtime sets BackgroundTransparency 1), so THE GARAGE / THE CLUB sits as white 44 px text with a gold
--     UIStroke glow straight over the cream booth backdrops: weak on the brightest frames (capture
--     U_ShowCard_venue_static, taken live in play during VenueUnlock). Showtime writes the Title's FontFace, TextSize,
--     TextColor3 and its UIStroke "Glow", never its TextStroke*, so the outline survives every style
--     (Result and Loss sit on glass, where it is harmless). Subtitle already carries a NightInk UIStroke.
--  2. Workspace.Map.Arena.HeadlineScreen.HeadlineGui.ShowLayer.Eyes (experience-designer ISSUES #7): VOLT's
--     pixel shades fitted over his real ones. Measured in play with RivalView cloned into a sandbox at 800 px
--     (guides every 0.1): his glasses fill x 0.340..0.650, y 0.345..0.433 of the RivalPanel; the Eyes box was
--     x 0.319..0.680, y 0.375..0.458 (4 canvas px too low, 16 percent too wide). Eyes is anchored at its centre:
--     Position (0.5, 0.289999) -> (0.5, 0.273) and Size (0.150463, 0.05) -> (0.12905, 0.052), the box x 0.345..0.655,
--     y 0.345..0.432 of the panel (ShowLayer is 345.6 x 240 canvas px and RivalPanel is 144 x 144 at its x 100.8,
--     y 9.6). Nothing writes Eyes.Position or Size; ShowFx reads Eyes.Position only as the Sparks' drift origin.
local StarterGui = game:GetService("StarterGui")

local NIGHT_INK = Color3.fromHex("0B0716")
local EYES_POSITION = UDim2.fromScale(0.5, 0.273)
local EYES_SIZE = UDim2.fromScale(44.6 / 345.6, 0.052)

local out = {}
local function u(v: UDim2): string
	return string.format("(%.5f, %d | %.5f, %d)", v.X.Scale, v.X.Offset, v.Y.Scale, v.Y.Offset)
end

local title = StarterGui.ShowGui.ShowCard:FindFirstChild("Title")
assert(title and title:IsA("TextLabel"), "ShowCard.Title missing")
table.insert(out, string.format("Title stroke before: %s at %.2f", title.TextStrokeColor3:ToHex(), title.TextStrokeTransparency))
title.TextStrokeColor3 = NIGHT_INK
title.TextStrokeTransparency = 0.15
table.insert(out, string.format("Title stroke after: %s at %.2f", title.TextStrokeColor3:ToHex(), title.TextStrokeTransparency))

local headline = workspace.Map.Arena.HeadlineScreen:FindFirstChild("HeadlineGui")
assert(headline, "HeadlineGui missing")
local eyes = headline.ShowLayer:FindFirstChild("Eyes")
assert(eyes and eyes:IsA("GuiObject"), "ShowLayer.Eyes missing")
table.insert(out, string.format("Eyes before: pos %s size %s visible %s anchor %s", u(eyes.Position), u(eyes.Size), tostring(eyes.Visible), tostring(eyes.AnchorPoint)))
eyes.Position = EYES_POSITION
eyes.Size = EYES_SIZE
table.insert(out, string.format("Eyes after: pos %s size %s visible %s anchor %s", u(eyes.Position), u(eyes.Size), tostring(eyes.Visible), tostring(eyes.AnchorPoint)))
return table.concat(out, "\n")
