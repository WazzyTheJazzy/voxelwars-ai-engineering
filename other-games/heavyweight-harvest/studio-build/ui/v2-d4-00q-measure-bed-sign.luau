-- Giant Pumpkin v2 Drop 4, experience-designer build (2026-10-15), read-only chunk 00q (Edit): text widths for the bed sign's
-- re-lay (replay file 17). The BedSign stands at centre y 1.5 (bottom y 0; the architecture says y 2) one stud behind the
-- BedWalk's edge (top y 1), so from a player's camera on the walk side the walk hides the sign below y 0.40-0.63 (camera 13-20
-- studs out, pitch 10-20 degrees): the bottom 32-50 canvas px of 240. This measures the server's strings (Copy PrizeBedOwner,
-- PrizeBedFree, PrizeBedPlant, PrizeBedDays, PrizeBedFinal) at candidate sizes against the 432 px label width.
local TS = game:GetService("TextService")
local NH = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Heavy, Enum.FontStyle.Normal)
local NXB = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.ExtraBold, Enum.FontStyle.Normal)
local function bounds(text: string, font: Font, size: number, width: number): Vector2
	local p = Instance.new("GetTextBoundsParams")
	p.Text = text
	p.Font = font
	p.Size = size
	p.Width = width
	return TS:GetTextBoundsAsync(p)
end
local out = {}
for _, size in { 66, 70, 72, 76 } do
	for _, text in { "Partydude896's", "Partydude896's Prize Pumpkin", "PumpkinPatchQueen12's Prize Pumpkin", "Prize bed" } do
		local one = bounds(text, NH, size, 10000)
		local wrapped = bounds(text, NH, size, 432)
		out[#out + 1] = string.format("NH %d %q: one line %.0f px, wrapped at 432 -> %.0f x %.0f", size, text, one.X, wrapped.X, wrapped.Y)
	end
end
for _, size in { 40, 42, 44, 46 } do
	for _, text in { "Tended 12 days", "Plant it here", "Final weight: 36,260 lbs", "Final weight: 136,260 lbs" } do
		local one = bounds(text, NXB, size, 10000)
		out[#out + 1] = string.format("NXB %d %q: %.0f x %.0f px", size, text, one.X, one.Y)
	end
end
return table.concat(out, "\n")
