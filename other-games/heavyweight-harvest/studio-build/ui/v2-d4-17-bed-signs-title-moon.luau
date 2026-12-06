assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- Giant Pumpkin v2 Drop 4, experience-designer build (2026-10-15), replay file 17: three fixes after the world captures.
--   (a) Bed1..Bed6.BedSign.SignGui re-laid (the six SurfaceGuis of file 11; no part touched). The BedSign stands at centre y 1.5
--       (bottom y 0; the architecture's table says y 2) one stud behind the BedWalk's edge (top y 1), so the walk hides the
--       sign below world y 0.40-0.63 from a player's camera on the walk side (13-20 studs out, pitch 10-20 degrees): the bottom
--       32-50 of 240 canvas px. Capture 09 showed "Plant it here" cut by the walk. Every glyph now sits above y 0.59:
--         Panel 12-200 px (Position Y 0.05, Size Y 0.7833), PanelShadow 16-204 px (0.0667, 0.7833): the wood band below is
--         what the walk hides;
--         OwnerLabel Nunito Heavy 76 -> 72, box 18-162 px (Y 0.075, Size Y 0.6): two lines ("Partydude896's" 406 px, "Prize
--         Pumpkin") of the 432 px width, 0.9-stud letters: 12.5-13.4 px on a phone from the walk centre, 14.3-15.8 px two
--         studs in front;
--         DaysLabel Nunito ExtraBold 46 kept, box 150-196 px (Y 0.625): its box overlaps the owner box by 12 px but no glyph
--         does (the owner's descenders end at 157, the days capitals start at 160); its baseline is at world y 0.70.
--         "Final weight: 136,260 lbs" is 417 px of 432 at 46.
--   (b) SeasonGui.FacePicker.Title: TextWrapped false, so TextScaled keeps "Pick a lantern face" on one line (it wrapped to two
--       at 844 x 390); limits stay 14-20 (about 17 px in the 161 px box at 844 x 390, 20 px at 1920 x 1080).
--   (c) ReplicatedStorage.Assets.Ui.MoonBillboard.Brightness 1.15 -> 2: 700 studs out, the Atmosphere (density 0.35, haze 1.8)
--       washed the moon to grey at 1.15 (centre 176,176,173 on a 130,173,185 sky); at 2 it reads as a lit moon (203,197,186)
--       and the windmill's blade still crosses it (AlwaysOnTop stays false).
-- One execute_luau call, Edit. Refuses to run twice.
local SG = game:GetService("StarterGui")
local RS = game:GetService("ReplicatedStorage")
local beds = workspace.Map.FestivalField.PrizeBeds
local title = SG.SeasonGui.FacePicker.Title
local moon = RS.Assets.Ui.MoonBillboard
for k = 1, 6 do
	local g = beds["Bed" .. k].BedSign.SignGui
	assert(g.OwnerLabel.TextSize == 76 and g.Panel.Size.Y.Scale > 0.84, "Bed" .. k .. " sign already re-laid")
end
assert(title.TextWrapped == true, "FacePicker.Title already one line")
assert(math.abs(moon.Brightness - 1.15) < 0.001, "MoonBillboard.Brightness already changed")

for k = 1, 6 do
	local g = beds["Bed" .. k].BedSign.SignGui
	g.Panel.Position = UDim2.new(0.0333, 0, 0.05, 0)
	g.Panel.Size = UDim2.new(0.9333, 0, 0.7833, 0)
	g.PanelShadow.Position = UDim2.new(0.0333, 0, 0.0667, 0)
	g.PanelShadow.Size = UDim2.new(0.9333, 0, 0.7833, 0)
	g.OwnerLabel.TextSize = 72
	g.OwnerLabel.Position = UDim2.new(0.5, 0, 0.075, 0)
	g.OwnerLabel.Size = UDim2.new(0.9, 0, 0.6, 0)
	g.DaysLabel.Position = UDim2.new(0.5, 0, 0.625, 0)
	g.DaysLabel.Size = UDim2.new(0.9, 0, 46 / 240, 0)
end
title.TextWrapped = false
moon.Brightness = 2

local g = beds.Bed1.BedSign.SignGui
return string.format("6 bed signs re-laid (Owner %d at %s, Days %d at %s, Panel %s); Title wrapped=%s; moon Brightness %.2f",
	g.OwnerLabel.TextSize, tostring(g.OwnerLabel.Position), g.DaysLabel.TextSize, tostring(g.DaysLabel.Position), tostring(g.Panel.Size),
	tostring(title.TextWrapped), moon.Brightness)
