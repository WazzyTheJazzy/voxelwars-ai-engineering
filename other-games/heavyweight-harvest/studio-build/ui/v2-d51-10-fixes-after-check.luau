assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405)
-- Giant Pumpkin v2 Drop 5.1, experience-designer build (report 243), replay file 10: the first mobile check's fixes (v2-d51-98,
-- 10 problems) on the pieces this build made. Files 01 and 04 now build these values directly, so on a fresh replay this file
-- changes nothing. Idempotent.
--   LookButton.Label 0.1829 -> 0.19 tall: "Look" at 14 px did not fit the 13.9 px label (844x390).
--   Slider 28 -> 32 px inside the top and bottom (Track 56 -> 64 px taller than the travel): the 60 px desktop knob left the
--     safe area at the travel's top end.
--   Slider.Cue: a box the aspect fits inside ({0, 104},{0.26, 0}, FitWithinMaxSize), at 0.62 of the travel: the height-driven
--     ScaleWithParentSize aspect was capped by the 64 px column (the bubble drew 64 x 41), and at 0.5 it met the GustCue at
--     844x390 (they never show together: the Cue leaves 1 s after GO, the first gust warning is 4 s after it).
-- And two from the first look at the GUIs drawn in a play client (report 243's captures):
--   LookButton.Disc.UIGradient: the FaceButton's orange gradient turned the sky disc orange; a pale sky one.
--   The measure cards' short lines: MaxTextSize 15-20 -> 20-26 (GoalLabel 20, PullLabel 22, TimeLabel 26), so they read on
--     desktop's 420 x 156 card; the phones' sizes do not change (the boxes hold 14-16 px there).
local SG = game:GetService("StarterGui")
local changed = {}
local function set(inst: Instance, prop: string, value: any)
	if (inst :: any)[prop] ~= value then
		(inst :: any)[prop] = value
		table.insert(changed, inst.Name .. "." .. prop)
	end
end
set(SG.ActionGui.Bubble.Buttons.LookButton.Label, "Size", UDim2.fromScale(1.25, 0.19))
local slider = SG.GameGui.Slider
set(slider, "Position", UDim2.new(1, -77, 0, 32))
set(slider, "Size", UDim2.new(0, 64, 1, -64))
set(slider.Track, "Size", UDim2.new(1, 0, 1, 64))
local cue = slider.Cue
set(cue, "Position", UDim2.new(0, -14, 0.62, 0))
set(cue, "Size", UDim2.new(0, 104, 0.26, 0))
local ar = cue:FindFirstChildOfClass("UIAspectRatioConstraint") :: UIAspectRatioConstraint
set(ar, "AspectType", Enum.AspectType.FitWithinMaxSize)
set(ar, "DominantAxis", Enum.DominantAxis.Width)
local grad = SG.ActionGui.Bubble.Buttons.LookButton.Disc:FindFirstChildOfClass("UIGradient") :: UIGradient
local sky = ColorSequence.new(Color3.fromHex("#f4fbff"), Color3.fromHex("#bfe0f2"))
if grad.Color ~= sky then
	grad.Color = sky
	table.insert(changed, "LookButton.Disc.UIGradient.Color")
end
local panel = SG.GameGui.Panel
for _, spec in { { panel.Pull.GoalLabel, 20 }, { panel.Kite.GoalLabel, 20 }, { panel.Pull.PullLabel, 22 }, { panel.Kite.TimeLabel, 26 } } do
	local tsc = (spec[1] :: Instance):FindFirstChildOfClass("UITextSizeConstraint") :: UITextSizeConstraint
	set(tsc, "MaxTextSize", spec[2])
end
return "changed: " .. (if #changed > 0 then table.concat(changed, ", ") else "nothing")
