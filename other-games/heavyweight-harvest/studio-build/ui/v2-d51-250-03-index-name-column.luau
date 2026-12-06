assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405)
-- Giant Pumpkin v2 Drop 5.1, ui-designer finisher (report 250), chunk 03: buglist #26 (59b ISSUES #1-#2), the Index's name column.
-- "Peanut Pumpkin" is 88 px wide at 14 px and the name column was 83.4 px at 844x390 and 84.8 px at 667x375, so it ended "Peanut Pump...".
-- 59b's option (b), re-measured on clones first: the five cards go 0.146 -> 0.143 of the row wide and 0.0144 of the row right, the Header
-- (its Col_* labels sit inside it) follows by the same distance in page units, the name and bonus labels grow by the same 0.0144
-- (0.1972 -> 0.2116: 89.5 px at 844x390, 91.0 at 667x375), and each card's "lbs" and "Not yet" labels widen 0.96 -> 0.98 of the card
-- so a five-digit weight ("12,345 lbs", 57 px) still fits: label 59.2 px at 844x390, 57.5 at 640x360.
-- The template is Rows.RowTemplate (hidden; Satchel.buildIndex clones it per crop). Visual properties only; idempotent: it sets
-- values from the shipped ones (cards at 0.2212 + k * 0.1549 are written as absolute numbers).
local SHIFT, CARD_W, NAME_W, LBS_W = 0.0144, 0.143, 0.2116, 0.98
local page = game:GetService("StarterGui").SatchelGui.Satchel.Pages.IndexPage
local rows = page.Rows
local tpl = rows.RowTemplate
local OLD_X = { plain = 0.2212, frosted = 0.3761, golden = 0.5310, moonlit = 0.6858, jack = 0.8407 }
local done = {}
tpl.NameLabel.Size = UDim2.new(NAME_W, 0, tpl.NameLabel.Size.Y.Scale, 0)
tpl.BonusLabel.Size = UDim2.new(NAME_W, 0, tpl.BonusLabel.Size.Y.Scale, 0)
for col, oldX in OLD_X do
	local card = tpl["Card_" .. col]
	card.Position = UDim2.new(oldX + SHIFT, 0, card.Position.Y.Scale, 0)
	card.Size = UDim2.new(CARD_W, 0, card.Size.Y.Scale, 0)
	card.LbsLabel.Size = UDim2.new(LBS_W, 0, card.LbsLabel.Size.Y.Scale, 0)
	card.NotYet.Size = UDim2.new(LBS_W, 0, card.NotYet.Size.Y.Scale, 0)
	table.insert(done, string.format("Card_%s pos X %.4f size X %.4f", col, card.Position.X.Scale, card.Size.X.Scale))
end
local header = page.Header
header.Position = UDim2.new(0.2278 + SHIFT * rows.Size.X.Scale, 0, header.Position.Y.Scale, 0)
table.insert(done, string.format("NameLabel X %.4f BonusLabel X %.4f Header pos X %.5f (right edge %.4f)", tpl.NameLabel.Size.X.Scale, tpl.BonusLabel.Size.X.Scale, header.Position.X.Scale, header.Position.X.Scale + header.Size.X.Scale))
return table.concat(done, "\n")
