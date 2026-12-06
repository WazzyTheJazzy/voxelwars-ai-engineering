-- Giant Pumpkin v2 Drop 4, experience-designer build (2026-10-15), read-only chunk 00w (Edit): after replay file 19 the stall card is
-- 6 px shorter, so 104 x 177 at 667x375 and its UntilLabel box (0.94 of the card) is 97.8 px: "Until Fri 12:00 PM" (101 px at 14)
-- no longer fits there (v2-d4-98 pass 4). This measures the sale-end strings a player can see (the sale ends Fri 16:00 UTC, so
-- the local day is Fri or Sat) in the label's own font at 14 px, with and without ":00". Writes nothing.
local TS = game:GetService("TextService")
local label = game:GetService("StarterGui").StallGui.Stall.Cards.RowTemplate.UntilLabel
local out = { "font " .. label.FontFace.Family .. " weight " .. label.FontFace.Weight.Name .. ", box Size X " .. label.Size.X.Scale }
for _, text in { "Until Fri 12:00 PM", "Until Sat 12:00 AM", "Until Fri 11:00 AM", "Until Sat 10:00 AM", "Until Fri 9:30 PM", "Until Sat 12:30 AM",
	"Until Fri 12 PM", "Until Sat 12 AM", "Until Fri 11 AM", "Until Sat 10 AM", "Until Fri 4 PM", "Until Sat 1 AM" } do
	local p = Instance.new("GetTextBoundsParams")
	p.Text = text
	p.Font = label.FontFace
	p.Size = 14
	p.Width = 10000
	local b = TS:GetTextBoundsAsync(p)
	table.insert(out, string.format("%-22s %5.1f px", text, b.X))
end
return table.concat(out, "\n")
