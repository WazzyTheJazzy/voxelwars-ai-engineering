-- Giant Pumpkin v2 Drop 4, ui-designer finisher (report 117), read-only chunk 50l (Edit): how much of "<name>'s Prize Pumpkin" the bed sign's owner
-- line shows at 76 px in a 440 x 152 px box (two lines of 76), per the engine's own line breaking. A CLONE of Bed1's OwnerLabel sits in a
-- CoreGui frame (not saved, not replicated, removed at the end) with TextTruncate None; the longest prefix whose TextFits is true is what two
-- lines hold (the shipped label ends it with "..."). Names: typical, CamelCase, lowercase, spaced, and 20-letter stress cases.
local CoreGui = game:GetService("CoreGui")
local source = workspace.Map.FestivalField.PrizeBeds.Bed1.BedSign.SignGui.OwnerLabel
local gui = Instance.new("ScreenGui")
gui.Name = "ZZ_UiDesigner117Prefix"
gui.IgnoreGuiInset = true
gui.Parent = CoreGui
local host = Instance.new("Frame")
host.BackgroundTransparency = 1
host.Size = UDim2.fromOffset(600, 400)
host.Parent = gui
local label = source:Clone()
label.AnchorPoint = Vector2.zero
label.Position = UDim2.fromOffset(0, 0)
label.Size = UDim2.fromOffset(440, 152)
label.TextSize = 76
label.TextTruncate = Enum.TextTruncate.None
label.Parent = host
task.wait()
local names = {
	"Ann", "Bob_21", "MaxPower", "PumpkinFan", "SunnyGrower", "Partydude896", "xX_CoolKid_Xx", "MrPumpkinHead", "GardenGuru2012", "CozyFarmerGirl",
	"PumpkinPatchKing", "xXPumpkinSlayerXx", "LittleLeafyGreens", "AutumnHarvest2026", "gardenerwithnoname", "PumpkinPatchQueen12", "pumpkinpatchqueen12",
	"Awesome_Pumpkin_Fan", "Giant_Pumpkin_King_1", "The Pumpkin Lady", "Mr. Big Pumpkin 2012", "Sophisticated_Garden", "Sophisticated_Gardener",
	"iiiiiiiiiiiiiiiiiiii", "MMMMMMMMMMMM", "WWWWWWWWWWWWWWWWWWWW",
}
local out = {}
local counts = { whole = 0, suffix = 0, name = 0 }
for _, name in names do
	local full = name .. "'s Prize Pumpkin"
	label.Text = full
	local n = #full
	if label.TextFits then
		counts.whole += 1
		table.insert(out, string.format("%-24s whole: %q", name, full))
	else
		local lo, hi = 1, n -- the longest prefix that fits
		while lo < hi do
			local mid = (lo + hi + 1) // 2
			label.Text = string.sub(full, 1, mid)
			if label.TextFits then lo = mid else hi = mid - 1 end
		end
		local shown = string.sub(full, 1, lo)
		local nameEnd = #name + 2 -- the name and its 's
		local kind = if lo >= nameEnd then "suffix cut" else "NAME CUT"
		counts[if lo >= nameEnd then "suffix" else "name"] += 1
		table.insert(out, string.format("%-24s %s: %q + ...  (%d of %d characters)", name, kind, shown, lo, n))
	end
end
table.insert(out, 1, string.format("owner line at 76 px, 440 x 152 box: %d whole, %d name whole with the suffix cut, %d name cut (of %d names)", counts.whole, counts.suffix, counts.name, #names))
gui:Destroy()
return table.concat(out, "\n")
