assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- Giant Pumpkin v2 Drop 4.1, ui-designer finisher (2026-10-16), write chunk 59: the lead's headline and chip keep every word.
-- Why (found through capture 01b and the short probe that followed it): LoadingGui.Programme.Lead.Headline is a wrapping label with a
-- fixed height of 26 px, and the engine draws only the wrapped lines that fit a label's height. At Medium text the longest real
-- headline, "Grand Weigh-Off results" (306 px, Lead.Headline 24 px LuckiestGuy), fits the 309 px label of the 667 x 375 phone by 3 px,
-- but on a 640 x 360, 600 x 340 or 568 x 320 phone the label is 294, 273 or 256 px wide and the card shows "Grand Weigh-Off"
-- alone (TextBounds 208 x 24, TextFits false); "Thanks for the season!" and "Grand Weigh-Off today" lose their last word from 600 px down;
-- and at the emulated Larger text size (1.3x) the 667 phone loses "results" too. The label is anchored at its bottom edge
-- (AnchorPoint 0,1 at 1,-48), so AutomaticSize Y keeps its bottom edge where it is and lets the extra line grow upward over the
-- scrim, exactly as the line below it (Lead.Line, AutomaticSize Y) already does. A one-line headline is unchanged: the label stays
-- its 26 px minimum (Size Y is the minimum while AutomaticSize is on).
-- The chip (AutomaticSize XY, wrapping, capped by its UISizeConstraint) had the same flaw one step later: capped at 60 px high it
-- holds two lines only up to about 1.7x text, and at 2x it drops the second ("hour"). MaxSize Y 60 -> 120 holds four lines at 2x
-- (chunk 56 already narrowed its width to 230). Medium text is unaffected: one line is 23 px tall.
-- Idempotent: both lines set a value.
local RF = game:GetService("ReplicatedFirst")
local gui = RF:FindFirstChild("LoadingGui")
local programme = gui and gui:FindFirstChild("Programme")
local lead = programme and programme:FindFirstChild("Lead")
local headline = lead and lead:FindFirstChild("Headline")
local chip = lead and lead:FindFirstChild("Chip")
if headline == nil or not headline:IsA("TextLabel") or chip == nil then
	return "MISSING: ReplicatedFirst.LoadingGui.Programme.Lead.Headline or .Chip"
end
local cap = chip:FindFirstChildOfClass("UISizeConstraint")
if cap == nil then
	return "MISSING: the chip's UISizeConstraint"
end
local before = { headline.AutomaticSize, cap.MaxSize }
headline.AutomaticSize = Enum.AutomaticSize.Y
cap.MaxSize = Vector2.new(cap.MaxSize.X, 120)
return string.format("Headline.AutomaticSize %s -> %s (Size %s, AnchorPoint %s, Position %s, TextWrapped %s, TextYAlignment %s unchanged) | Chip UISizeConstraint.MaxSize %s -> %s",
	before[1].Name, headline.AutomaticSize.Name, tostring(headline.Size), tostring(headline.AnchorPoint), tostring(headline.Position), tostring(headline.TextWrapped), headline.TextYAlignment.Name, tostring(before[2]), tostring(cap.MaxSize))
