assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- Giant Pumpkin v2 Drop 4, experience-designer build (2026-10-15), replay file 19: the scrollbar-inset fix (Game Master's request
-- after Aiden's play session: the satchel's Seeds cards flicker between two sizes about 8% apart with 4 seed kinds).
-- Cause: a list that scrolls on X with HorizontalScrollBarInset = ScrollBar loses 6 px of height while its bar shows; its cards are
-- Scale height 1 with an aspect ratio from Height, so they shrink, the row fits, the bar hides, they grow, it overflows again.
-- v2-d4-98b reproduced it in Edit: SeedsPage.List with 4 cards showed 105.8 x 180.1 and 109.3 x 186.1 at 844x390 (100.4 x 170.9 /
-- 104.0 x 176.9 at 667x375, 145.6 x 247.8 / 149.1 x 253.8 at 1920x1080) within 30 frames.
-- Fix, on all five ScrollingFrames under StarterGui: the scrolling axis's inset becomes None (the bar draws over the frame and
-- the window never changes size), and the frame's own UIPadding reserves the bar's 6 px strip instead, so every card and row keeps
-- one size whether or not the bar shows, and the bar never covers a PLANT or BUY button or a line of text:
--   StallGui.Stall.Cards, SatchelGui.Satchel.Pages.SeedsPage.List, .TreatsPage.List (X): HorizontalScrollBarInset None,
--     UIPadding.PaddingBottom 5 -> 11 px;
--   SatchelGui.Satchel.Pages.IndexPage.Rows (Y): VerticalScrollBarInset None, UIPadding.PaddingRight 2 -> 8 px;
--   SatchelGui.Satchel.Pages.SeasonPage (Y): VerticalScrollBarInset None, UIPadding.PaddingRight 4 -> 10 px.
-- The cards come out at today's bar-showing size (about 6 px shorter than today's no-bar size); the rows and the Season page keep
-- today's widths while they scroll. No script sets an inset, padding or bar thickness (Game Master's grep of the mirror).
-- One execute_luau call, Edit. Refuses to run twice.
local SG = game:GetService("StarterGui")
local pages = SG.SatchelGui.Satchel.Pages
local LISTS = {
	{ frame = SG.StallGui.Stall.Cards, sideways = true, from = 5 },
	{ frame = pages.SeedsPage.List, sideways = true, from = 5 },
	{ frame = pages.TreatsPage.List, sideways = true, from = 5 },
	{ frame = pages.IndexPage.Rows, sideways = false, from = 2 },
	{ frame = pages.SeasonPage, sideways = false, from = 4 },
}
local BAR = 6
for _, l in LISTS do
	local s = l.frame :: ScrollingFrame
	local pad = s:FindFirstChildOfClass("UIPadding")
	assert(pad, s:GetFullName() .. " has no UIPadding")
	assert(s.ScrollBarThickness == BAR, s:GetFullName() .. " bar is not 6 px")
	if l.sideways then
		assert(s.HorizontalScrollBarInset == Enum.ScrollBarInset.ScrollBar and pad.PaddingBottom == UDim.new(0, l.from), s:GetFullName() .. " already fixed")
	else
		assert(s.VerticalScrollBarInset == Enum.ScrollBarInset.ScrollBar and pad.PaddingRight == UDim.new(0, l.from), s:GetFullName() .. " already fixed")
	end
end
local done = {}
for _, l in LISTS do
	local s = l.frame :: ScrollingFrame
	local pad = s:FindFirstChildOfClass("UIPadding") :: UIPadding
	if l.sideways then
		s.HorizontalScrollBarInset = Enum.ScrollBarInset.None
		pad.PaddingBottom = UDim.new(0, l.from + BAR)
		table.insert(done, string.format("%s: X inset %s, PaddingBottom %d", s:GetFullName(), s.HorizontalScrollBarInset.Name, pad.PaddingBottom.Offset))
	else
		s.VerticalScrollBarInset = Enum.ScrollBarInset.None
		pad.PaddingRight = UDim.new(0, l.from + BAR)
		table.insert(done, string.format("%s: Y inset %s, PaddingRight %d", s:GetFullName(), s.VerticalScrollBarInset.Name, pad.PaddingRight.Offset))
	end
end
return table.concat(done, "\n")
