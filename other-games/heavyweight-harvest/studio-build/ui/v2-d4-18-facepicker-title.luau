assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- Giant Pumpkin v2 Drop 4, experience-designer build (2026-10-15), replay file 18: corrects file 17 (b). Setting TextWrapped false
-- on the TextScaled FacePicker.Title also turned TextScaled off (measured: TextScaled false afterwards, the label drew at its
-- TextSize 8 clamped up to the constraint's 14 at every screen size). The house pattern comes back (TextScaled, wrapping) and the
-- cap drops to 15 instead: "Pick a lantern face" in Luckiest Guy is 151 px at 15 and 160 px at 16, and the Title box is 161 x 35
-- at 844 x 390 and 667 x 375 (the picker's minimum size), so at most 15 px keeps one line there (at 16 TextScaled could choose two
-- lines of 16 in the 35 px height, which is what 20 did). 217 x 47 at 1920 x 1080: one line of 15.
-- One execute_luau call, Edit. Refuses to run twice.
local title = game:GetService("StarterGui").SeasonGui.FacePicker.Title
local limit = title:FindFirstChildOfClass("UITextSizeConstraint")
assert(limit and limit.MaxTextSize == 20 and title.TextScaled == false, "FacePicker.Title already corrected")
title.TextWrapped = true
title.TextScaled = true
limit.MaxTextSize = 15
return string.format("FacePicker.Title TextScaled %s, TextWrapped %s, limits %d-%d", tostring(title.TextScaled), tostring(title.TextWrapped), limit.MinTextSize, limit.MaxTextSize)
