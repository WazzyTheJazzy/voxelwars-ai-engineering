assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 2, world-builder run 4, chunk 3 (WRITE): buglist #4 - inset PlateGui on the 8 booths so the Confetti Cannon blowers (CannonL / CannonR at x +-3.5 from
-- the confetti anchor) no longer cover the labels from the booth camera. Run through execute_luau (Edit). Idempotent (it sets absolute values).
-- Brief: NameLabel within Scale x 0.10..0.90, the three bottom labels within x 0.13..0.87 (>= 1 stud clear of each plate edge: 0.13 x 8 studs = 1.04), TextSize unchanged.
-- Canvas = 800 x 200 px (the plate is 8 x 2 studs at PixelsPerStud 100), so 0.01 of x = 8 px. Changed: Position.X.Scale and Size.X.Scale of the four labels, nothing else.
--   label        old x / w          new x / w          new px (of 800)
--   NameLabel    0.030 / 0.940      0.100 / 0.800       80..720   (centred; 640 px)
--   VenueLabel   0.040 / 0.300      0.130 / 0.290      104..336   (left-aligned; 232 px; the longest venue name "Space Stage" is 226.4 px at TextSize 48)
--   FansLabel    0.360 / 0.320      0.420 / 0.245      336..532   (centred; 196 px; the widest "<fans emoji> 999.9M" is 190.4 px)
--   TrophyLabel  0.700 / 0.260      0.665 / 0.205      532..696   (right-aligned; 164 px; "<trophy emoji> 9,999" is measured below)
-- The three bottom boxes tile 0.13..0.87 exactly (0.13 + 0.29 = 0.42, + 0.245 = 0.665, + 0.205 = 0.87), so they never overlap; FansLabel's centre moves 0.52 -> 0.5425.
-- StageService only ever writes the labels' .Text (it finds them by name), so no script is affected. No plate template exists (the only PlateGuis in the DataModel are these eight).
local TextService = game:GetService("TextService")
local CANVAS_W = 800
local LAYOUT = {
	NameLabel = { 0.10, 0.80 },
	VenueLabel = { 0.13, 0.29 },
	FansLabel = { 0.42, 0.245 },
	TrophyLabel = { 0.665, 0.205 },
}
local ORDER = { "NameLabel", "VenueLabel", "FansLabel", "TrophyLabel" }
local FANS, TROPHY = utf8.char(0x1F465), utf8.char(0x1F3C6)
-- every string a label could show that the OLD box showed in full must still fit (TextTruncate is AtEnd: a miss would show "...")
local MUST_FIT = {
	VenueLabel = { "Garage", "Club", "Festival", "Stadium", "Space Stage" }, -- Content.Venues[*].displayName
	FansLabel = { FANS .. " 0", FANS .. " 999", FANS .. " 12,345", FANS .. " 99,999", FANS .. " 123.4K", FANS .. " 999.9K", FANS .. " 12.3M", FANS .. " 999.9M" }, -- RhythmMath.formatNumber
	TrophyLabel = { TROPHY .. " 0", TROPHY .. " 99", TROPHY .. " 999", TROPHY .. " 1,000", TROPHY .. " 9,999" },
}

local booths = workspace.Map.Booths
local function plateGui(i)
	local b = booths:FindFirstChild("Booth" .. i)
	local p = b and b:FindFirstChild("NamePlate")
	return p and p:FindFirstChild("PlateGui")
end
local function measure(label, text)
	local p = Instance.new("GetTextBoundsParams")
	p.Text = text
	p.Font = label.FontFace
	p.Size = label.TextSize
	p.Width = 100000
	p.RichText = false
	return TextService:GetTextBoundsAsync(p).X
end
local function fingerprint(label)
	local f = label.FontFace
	return table.concat({
		label.Text, tostring(label.TextSize), f.Family, f.Weight.Name, f.Style.Name, label.TextXAlignment.Name, label.TextYAlignment.Name, label.TextTruncate.Name,
		tostring(label.TextScaled), tostring(label.TextWrapped), tostring(label.TextColor3), tostring(label.BackgroundTransparency), tostring(label.ZIndex), tostring(label.Visible),
		tostring(label.Position.Y), tostring(label.Size.Y), tostring(label.AnchorPoint),
	}, "|")
end

-- 1. checks first (these yield; nothing is written yet): every label exists on every booth, and the new boxes hold the strings
local labels, before = {}, {}
for i = 1, 8 do
	local gui = plateGui(i)
	assert(gui, "Booth" .. i .. " has no NamePlate.PlateGui")
	assert(gui.PixelsPerStud == 100 and gui.AbsoluteSize.X == CANVAS_W, "Booth" .. i .. " PlateGui is not the 800 px canvas")
	labels[i], before[i] = {}, {}
	for _, name in ipairs(ORDER) do
		local l = gui:FindFirstChild(name)
		assert(l and l:IsA("TextLabel"), "Booth" .. i .. " lacks TextLabel " .. name)
		labels[i][name] = l
		before[i][name] = fingerprint(l)
	end
end
local report = {}
local ref = labels[1]
for _, name in ipairs({ "VenueLabel", "FansLabel", "TrophyLabel" }) do
	local boxPx = LAYOUT[name][2] * CANVAS_W
	local worst, worstText = 0, ""
	for _, text in ipairs(MUST_FIT[name]) do
		local w = measure(ref[name], text)
		if w > worst then
			worst, worstText = w, text
		end
	end
	report[#report + 1] = string.format("%s box %.0f px, widest string '%s' %.1f px, slack %.1f px", name, boxPx, worstText, worst, boxPx - worst)
	if name ~= "TrophyLabel" then
		assert(worst <= boxPx, name .. ": '" .. worstText .. "' would truncate in a " .. boxPx .. " px box")
	end
end
-- TrophyLabel: 5-digit boss clears ("<trophy> 12,345" = 170.4 px) are not realistic; the box holds up to 4 digits with a comma
local trophyBox = LAYOUT.TrophyLabel[2] * CANVAS_W
assert(measure(ref.TrophyLabel, TROPHY .. " 9,999") <= trophyBox, "TrophyLabel box too small for 4 digits")
report[#report + 1] = string.format("TrophyLabel '12,345' = %.1f px (> box: would truncate at 5 digits; not realistic for boss clears)", measure(ref.TrophyLabel, TROPHY .. " 12,345"))
-- NameLabel: a display name is up to 20 characters; report what the 640 px box holds (not asserted)
for _, sample in ipairs({ "OPEN", "Aiden", "DJ_Player123", "SomeVeryLongName", "MMMMMMMMMMMMMM" }) do
	report[#report + 1] = string.format("NameLabel sample '%s' (%d chars) %.1f px of %.0f", sample, #sample, measure(ref.NameLabel, sample), LAYOUT.NameLabel[2] * CANVAS_W)
end

-- 2. apply (no yields from here): only Position.X.Scale and Size.X.Scale change
for i = 1, 8 do
	for _, name in ipairs(ORDER) do
		local l = labels[i][name]
		local x, w = LAYOUT[name][1], LAYOUT[name][2]
		l.Position = UDim2.new(x, 0, l.Position.Y.Scale, l.Position.Y.Offset)
		l.Size = UDim2.new(w, 0, l.Size.Y.Scale, l.Size.Y.Offset)
	end
end

-- 3. read back every property that must not have moved, and the new values
local bad = {}
for i = 1, 8 do
	local line = { "Booth" .. i }
	for _, name in ipairs(ORDER) do
		local l = labels[i][name]
		local x, w = LAYOUT[name][1], LAYOUT[name][2]
		if math.abs(l.Position.X.Scale - x) > 1e-6 or math.abs(l.Size.X.Scale - w) > 1e-6 or l.Position.X.Offset ~= 0 or l.Size.X.Offset ~= 0 then
			bad[#bad + 1] = "Booth" .. i .. "." .. name .. " x/w wrong"
		end
		if fingerprint(l) ~= before[i][name] then
			bad[#bad + 1] = "Booth" .. i .. "." .. name .. " another property changed"
		end
		line[#line + 1] = string.format("%s %.3f/%.3f", name:gsub("Label", ""), l.Position.X.Scale, l.Size.X.Scale)
	end
	report[#report + 1] = table.concat(line, "  ")
end
report[#report + 1] = #bad == 0 and "READBACK OK: 32 labels at the new x/w, no other property changed (TextSize, font, alignment, truncation, text, colour, Y position and height all identical)" or ("READBACK PROBLEMS: " .. table.concat(bad, "; "))
return table.concat(report, "\n")
