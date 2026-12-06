assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- Giant Pumpkin v2 Drop 4, ui-designer finisher (step 4b, report 117), read-only chunk 55 (Edit): the proof for decision 16 #4 on the sign as it now ships. A frame of the
-- sign's canvas (480 x 240 px, in CoreGui, destroyed at the end) holds CLONES of Bed1's SignGui children exactly as they are in the place now (the six signs are
-- identical: checked below). Sample words go on the clones only. Reports: (a) the days line, every string the server can write: widest width against the 440 px
-- label and TextFits; (b) the owner line at 76 px in its 440 x 153.6 px box: how many of 26 names show whole, show the name and its 's with the suffix cut, or lose
-- part of the name, and what "Sophisticated_Gardener's Prize Pumpkin" (the brief's longest) shows; (c) the vertical layout: panel, boxes and the ink of the
-- longest text against the rows every player can see (0-220, chunk 50k); (d) all six signs identical.
local CoreGui = game:GetService("CoreGui")
local ff = workspace.Map.FestivalField
local out = {}
-- (d) the six signs are one layout
local function layoutKey(g: SurfaceGui): string
	local parts = {}
	for _, n in { "Panel", "PanelShadow", "OwnerLabel", "DaysLabel" } do
		local o = g[n] :: GuiObject
		table.insert(parts, string.format("%s %.5f,%.5f,%.5f,%.5f", n, o.Position.X.Scale, o.Position.Y.Scale, o.Size.X.Scale, o.Size.Y.Scale))
		if o:IsA("TextLabel") then table.insert(parts, "size " .. o.TextSize) end
	end
	return table.concat(parts, " | ")
end
local ref = layoutKey(ff.PrizeBeds.Bed1.BedSign.SignGui)
local identical = true
for k = 2, 6 do if layoutKey(ff.PrizeBeds["Bed" .. k].BedSign.SignGui) ~= ref then identical = false end end
table.insert(out, "(d) the six bed signs share one layout: " .. tostring(identical))
local gui = Instance.new("ScreenGui")
gui.Name = "ZZ_UiDesigner117Verify"
gui.IgnoreGuiInset = true
gui.Parent = CoreGui
local canvas = Instance.new("Frame")
canvas.BackgroundTransparency = 1
canvas.Size = UDim2.fromOffset(480, 240)
canvas.Parent = gui
for _, child in ff.PrizeBeds.Bed1.BedSign.SignGui:GetChildren() do child:Clone().Parent = canvas end
local owner, days, panel, shadow = canvas.OwnerLabel, canvas.DaysLabel, canvas.Panel, canvas.PanelShadow
task.wait()
task.wait()
-- (a) the days line
local dayStrings = { "Tended 1 day", "Tended 2 days", "Tended 12 days", "Tended 9 days · Bronze", "Tended 21 days · Silver", "Tended 33 days · Gold", "Tended 34 days · Champion", "Tended 37 days · Champion", "Plant it here", "Final weight: 36,260 lbs", "Final weight: 136,260 lbs", "Prize bed" }
local widest, widestText, allFit = 0, "", true
for _, text in dayStrings do
	days.Text = text
	task.wait()
	if days.TextBounds.X > widest then widest, widestText = days.TextBounds.X, text end
	if not days.TextFits then allFit = false table.insert(out, string.format("  FAIL days line does not fit: %q (%d in %d px)", text, days.TextBounds.X, days.AbsoluteSize.X)) end
end
table.insert(out, string.format("(a) days line, %d strings at %d px in a %d x %d px label: all fit = %s; widest %q = %d px (%d px to spare)", #dayStrings, days.TextSize, days.AbsoluteSize.X, days.AbsoluteSize.Y, tostring(allFit), widestText, widest, days.AbsoluteSize.X - widest))
-- (b) the owner line
owner.TextTruncate = Enum.TextTruncate.None
local names = {
	"Ann", "Bob_21", "MaxPower", "PumpkinFan", "SunnyGrower", "Partydude896", "xX_CoolKid_Xx", "MrPumpkinHead", "GardenGuru2012", "CozyFarmerGirl",
	"PumpkinPatchKing", "xXPumpkinSlayerXx", "LittleLeafyGreens", "AutumnHarvest2026", "gardenerwithnoname", "PumpkinPatchQueen12", "pumpkinpatchqueen12",
	"Awesome_Pumpkin_Fan", "Giant_Pumpkin_King_1", "The Pumpkin Lady", "Mr. Big Pumpkin 2012", "Sophisticated_Garden", "Sophisticated_Gardener",
	"iiiiiiiiiiiiiiiiiiii", "MMMMMMMMMMMM", "WWWWWWWWWWWWWWWWWWWW",
}
local function visible(full: string): number
	owner.Text = full
	if owner.TextFits then return #full end
	local lo, hi = 1, #full
	while lo < hi do
		local mid = (lo + hi + 1) // 2
		owner.Text = string.sub(full, 1, mid)
		if owner.TextFits then lo = mid else hi = mid - 1 end
	end
	return lo
end
local whole, suffix, cut, cutNames = 0, 0, 0, {}
local detail = {}
for _, name in names do
	local full = name .. "'s Prize Pumpkin"
	local n = visible(full)
	if n == #full then whole += 1 elseif n >= #name + 2 then suffix += 1 else cut += 1 table.insert(cutNames, name) end
	if name == "Partydude896" or name == "Sophisticated_Gardener" or name == "PumpkinPatchQueen12" or name == "Sophisticated_Garden" then
		table.insert(detail, string.format("%s shows %d of %d characters (%q)", name, n, #full, string.sub(full, 1, n)))
	end
end
table.insert(out, string.format("(b) owner line at %d px in a %d x %.1f px box (%d lines of %d): of %d names, %d show whole, %d show the name and its 's with the suffix cut, %d lose part of the name%s",
	owner.TextSize, owner.AbsoluteSize.X, owner.AbsoluteSize.Y, math.floor(owner.AbsoluteSize.Y / owner.TextSize + 0.001), owner.TextSize, #names, whole, suffix, cut, if cut > 0 then " (" .. table.concat(cutNames, ", ") .. ")" else ""))
table.insert(out, "    " .. table.concat(detail, "; "))
-- the free bed, and Partydude896's with the medal
owner.Text = "Prize bed"
task.wait()
local freeFits, freeWidth = owner.TextFits, owner.TextBounds.X
owner.Text = "Partydude896's Prize Pumpkin"
task.wait()
local ownFits, ownWidth = owner.TextFits, owner.TextBounds.X
table.insert(out, string.format("    \"Prize bed\" fits = %s (%d px); \"Partydude896's Prize Pumpkin\" fits whole in two lines = %s (widest line %d of %d px)", tostring(freeFits), freeWidth, tostring(ownFits), ownWidth, owner.AbsoluteSize.X))
-- (c) the vertical layout, in canvas rows
local function rows(o: GuiObject): string return string.format("%.1f-%.1f", o.AbsolutePosition.Y - canvas.AbsolutePosition.Y, o.AbsolutePosition.Y - canvas.AbsolutePosition.Y + o.AbsoluteSize.Y) end
owner.Text = "Partydude896's Prize Pumpkin"
days.Text = "Tended 34 days · Champion"
task.wait()
table.insert(out, string.format("(c) canvas rows: Panel %s, PanelShadow %s, Owner box %s (text %d px tall), Days box %s (text %d px tall); every player sees rows 0-220 (chunk 50k); the walk can hide rows 221-240 from the farthest pose",
	rows(panel), rows(shadow), rows(owner), owner.TextBounds.Y, rows(days), days.TextBounds.Y))
local ownerBottom = owner.AbsolutePosition.Y - canvas.AbsolutePosition.Y + owner.TextBounds.Y
local daysBottom = days.AbsolutePosition.Y - canvas.AbsolutePosition.Y + days.AbsoluteSize.Y
local panelBottom = panel.AbsolutePosition.Y - canvas.AbsolutePosition.Y + panel.AbsoluteSize.Y
table.insert(out, string.format("    owner text block ends at row %.1f, days box ends at row %.1f, panel ends at row %.1f (inside the visible 220: %s)", ownerBottom, daysBottom, panelBottom, tostring(panelBottom <= 220.01 and daysBottom <= 220.01)))
gui:Destroy()
return table.concat(out, "\n")
