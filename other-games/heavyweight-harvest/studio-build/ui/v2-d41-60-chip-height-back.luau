assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- Giant Pumpkin v2 Drop 4.1, ui-designer finisher (2026-10-16), write chunk 60: the chip's height cap goes back to its shipped 60.
-- Why: chunk 59 raised LoadingGui.Programme.Lead.Chip's UISizeConstraint.MaxSize Y from 60 to 120 so that at 2x text the chip's second
-- line would not be dropped. Chunk 53c (the same check on the fixed tree) shows the price: at the 2x stress case on every landscape phone
-- the chip then draws both lines (68 px) and meets the first line of the headline (three lines of 48 px at 2x), which is worse than a
-- clipped word. At 60 px the chip holds two lines up to about 1.7x text (the assumed Largest, 1.5x, is inside that), and past it
-- it clips cleanly instead of overlapping. The headline's AutomaticSize Y (chunk 59) and the chip's 230 px width cap (chunk 56) stay.
-- Idempotent: it sets the value.
local RF = game:GetService("ReplicatedFirst")
local gui = RF:FindFirstChild("LoadingGui")
local programme = gui and gui:FindFirstChild("Programme")
local lead = programme and programme:FindFirstChild("Lead")
local chip = lead and lead:FindFirstChild("Chip")
local cap = chip and chip:FindFirstChildOfClass("UISizeConstraint")
if cap == nil then
	return "MISSING: ReplicatedFirst.LoadingGui.Programme.Lead.Chip.UISizeConstraint"
end
local before = cap.MaxSize
cap.MaxSize = Vector2.new(before.X, 60)
local headline = (lead :: Instance):FindFirstChild("Headline") :: TextLabel
return string.format("Chip UISizeConstraint.MaxSize %s -> %s | Headline.AutomaticSize %s (kept)", tostring(before), tostring(cap.MaxSize), headline.AutomaticSize.Name)
