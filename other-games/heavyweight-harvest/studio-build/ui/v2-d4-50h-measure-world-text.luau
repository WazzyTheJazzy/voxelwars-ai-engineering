-- Giant Pumpkin v2 Drop 4, ui-designer finisher (report 117), read-only chunk 50h (Edit): engine text bounds (TextService.GetTextBoundsAsync,
-- the fonts, sizes and widths the world labels really have) for the field's server-written strings. Per label: one-line width, wrapped
-- bounds at the label's width, the line count (wrapped height / one line's height) and whether the lines fit the box's height.
-- Sources of the strings: Content.Text (PrizeBedOwner, PrizeBedDaysMedal, PrizeBedFinal, RaceBoardRow, RaceEmpty, PrizeRaceNote,
-- WeekRaceNote, FieldTitle) and the medal names (Bronze, Silver, Gold, Champion).
local TS = game:GetService("TextService")
local ff = workspace.Map.FestivalField
local function bounds(text: string, font: Font, size: number, width: number, lineHeight: number?): Vector2
	local p = Instance.new("GetTextBoundsParams")
	p.Text = text
	p.Font = font
	p.Size = size
	p.Width = width
	if lineHeight then p.LineHeight = lineHeight end
	return TS:GetTextBoundsAsync(p)
end
local out = {}
local function line(s: string) table.insert(out, s) end

-- one label's report: box in canvas px, size, strings
local function probe(title: string, label: TextLabel, canvas: Vector2, sizes: { number }, strings: { string })
	local font = label.FontFace
	local boxW, boxH = label.Size.X.Scale * canvas.X, label.Size.Y.Scale * canvas.Y
	line(string.format("== %s: box %.1f x %.1f px, %s %s wrap=%s trunc=%s", title, boxW, boxH, label.FontFace.Family:match("([%w]+)%.json"), label.FontFace.Weight.Name, tostring(label.TextWrapped), label.TextTruncate.Name))
	for _, size in sizes do
		local oneH = bounds("Ag", font, size, 100000).Y
		line(string.format("  size %d: one line is %.0f px tall; the box holds %d line(s)", size, oneH, math.floor(boxH / oneH + 0.001)))
		for _, text in strings do
			local one = bounds(text, font, size, 100000)
			local wrapped = if label.TextWrapped then bounds(text, font, size, boxW) else one
			local lines = math.floor(wrapped.Y / oneH + 0.5)
			local fits = if label.TextWrapped then (lines * oneH <= boxH + 0.5 and wrapped.X <= boxW + 0.5) else one.X <= boxW + 0.5
			line(string.format("    %-4s %-44q one line %4.0f px; wrapped %4.0f x %3.0f = %d line(s)", if fits then "fits" else "CUT", text, one.X, wrapped.X, wrapped.Y, lines))
		end
	end
end

local bed = ff.PrizeBeds.Bed1.BedSign.SignGui
local ownerNames = { "Ann", "SunnyGrower", "Partydude896", "PumpkinPatchQueen12", "Sophisticated_Garden", "Sophisticated_Gardener", "WWWWWWWWWWWWWWWWWWWW" }
local owners = {}
for _, name in ownerNames do table.insert(owners, name .. "'s Prize Pumpkin") end
table.insert(owners, "Prize bed")
probe("Bed sign OwnerLabel (as shipped: box 0.6 of 240)", bed.OwnerLabel, Vector2.new(480, 240), { 72, 76 }, owners)
-- the box the original file 11 had (0.64 of 240) at 76, and the smaller sizes a name of up to 20 characters would need
local taller = bed.OwnerLabel:Clone()
taller.Size = UDim2.new(0.9, 0, 0.64, 0)
probe("Bed sign OwnerLabel (file 11's box 0.64 of 240)", taller, Vector2.new(480, 240), { 76, 64, 56, 52, 50 }, owners)
taller:Destroy()

local days = { "Tended 1 day", "Tended 2 days", "Tended 12 days", "Tended 21 days · Silver", "Tended 33 days · Gold", "Tended 34 days · Champion", "Tended 37 days · Champion", "Plant it here", "Final weight: 36,260 lbs", "Final weight: 136,260 lbs" }
probe("Bed sign DaysLabel", bed.DaysLabel, Vector2.new(480, 240), { 46, 44, 42, 40 }, days)

local week = ff.WeekRaceBoard.RaceFace.RaceGui
local prize = ff.PrizeRaceBoard.RaceFace.RaceGui
probe("Week board Sub", week.Sub, Vector2.new(600, 420), { 28 }, { "Boosts and passes count in the weekly race" })
probe("Prize board Sub", prize.Sub, Vector2.new(600, 420), { 28 }, { "Boosts and passes never count here" })
probe("Board Title", prize.Title, Vector2.new(600, 420), { 30 }, { "Top Prize Pumpkins", "This week's heaviest Porcelain Doll", "This week's heaviest Black Futsu", "This week's heaviest fall pumpkin" })
local rows = {
	"1. 36,260 lbs · Partydude896", "1. 36,260 lbs · Sophisticated_Garden", "2. 123,456 lbs · Sophisticated_Garden", "5. 999,999 lbs · WWWWWWWWWWWWWWWWWWWW",
	"5. 36,260 lbs · PumpkinPatchQueen12", "Your pumpkin could be here",
}
probe("Week board Row1", week.Row1, Vector2.new(600, 420), { 54 }, rows)
probe("Prize board Row1", prize.Row1, Vector2.new(600, 420), { 54 }, rows)

local arch = ff.Entrance.ArchSign.SignGui
probe("Arch TitleLabel", arch.TitleLabel, Vector2.new(500, 125), { 50 }, { "Prize Pumpkin Field" })
return table.concat(out, "\n")
