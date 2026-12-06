assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- Giant Pumpkin v2 Drop 4.1, ui-designer finisher (2026-10-16), write chunk 56: LoadingGui.Programme.Lead.Chip wraps earlier.
-- Why: chunk 53b, the Larger-text emulation (F 1.30) on the 667 x 375 phone: the longest chip ("Lantern Night every other hour") grows
-- to 251 px, one line, and meets the dots' capsule (chip x 28-279, dots x 276-341). The chip's UISizeConstraint caps its width at
-- 260 px, and the dots begin 246 px from the picture's left edge at 667 x 375 (less than 12 + 260 + gap), so any text size between
-- about 1.2x and 1.4x touches them. Capped at 230 the chip can never reach them: at the cap its right edge is 12 + 230 = 242 px, 4 px
-- clear of the dots on the narrowest picture (337 px wide) and further clear on every other screen; past the cap the text wraps to a
-- second line (the chip's height cap of 60 px holds two lines up to about 1.7x text). At Medium text nothing changes: the widest real chip is
-- 195 px ("Lantern Night every other hour", chunk 52), 208 px in Russian ("Next: Lantern Night, 6:07 вечера"). Only MaxSize X changes.
-- Idempotent: it sets the value.
local CHIP_MAX_WIDTH = 230
local RF = game:GetService("ReplicatedFirst")
local gui = RF:FindFirstChild("LoadingGui")
local programme = gui and gui:FindFirstChild("Programme")
local lead = programme and programme:FindFirstChild("Lead")
local chip = lead and lead:FindFirstChild("Chip")
if chip == nil then
	return "MISSING: ReplicatedFirst.LoadingGui.Programme.Lead.Chip"
end
local cap = chip:FindFirstChildOfClass("UISizeConstraint")
if cap == nil then
	return "MISSING: the chip's UISizeConstraint"
end
local before = cap.MaxSize
cap.MaxSize = Vector2.new(CHIP_MAX_WIDTH, before.Y)
return string.format("Chip UISizeConstraint.MaxSize %s -> %s (MinSize %s, AutomaticSize %s, TextWrapped %s)", tostring(before), tostring(cap.MaxSize), tostring(cap.MinSize), chip.AutomaticSize.Name, tostring((chip :: TextLabel).TextWrapped))
