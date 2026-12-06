-- Giant Pumpkin v2 Drop 4, ui-designer finisher (report 117), read-only chunk 50m (Edit): the 50l probe at other owner sizes, to give the
-- trade-off in numbers. Same CoreGui clone of Bed1's OwnerLabel (TextTruncate None, 440 px wide, 152 px tall = two lines at 76), the same 26
-- names; per size: how many names show whole, how many show the name and its 's with the suffix cut, how many lose part of the name, and the
-- number of characters of "Sophisticated_Gardener's Prize Pumpkin" that show. 72 uses the shipped 432 x 144 box.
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
label.TextTruncate = Enum.TextTruncate.None
label.Parent = host
task.wait()
local names = {
	"Ann", "Bob_21", "MaxPower", "PumpkinFan", "SunnyGrower", "Partydude896", "xX_CoolKid_Xx", "MrPumpkinHead", "GardenGuru2012", "CozyFarmerGirl",
	"PumpkinPatchKing", "xXPumpkinSlayerXx", "LittleLeafyGreens", "AutumnHarvest2026", "gardenerwithnoname", "PumpkinPatchQueen12", "pumpkinpatchqueen12",
	"Awesome_Pumpkin_Fan", "Giant_Pumpkin_King_1", "The Pumpkin Lady", "Mr. Big Pumpkin 2012", "Sophisticated_Garden", "Sophisticated_Gardener",
	"iiiiiiiiiiiiiiiiiiii", "MMMMMMMMMMMM", "WWWWWWWWWWWWWWWWWWWW",
}
local function visible(full: string): number
	label.Text = full
	if label.TextFits then return #full end
	local lo, hi = 1, #full
	while lo < hi do
		local mid = (lo + hi + 1) // 2
		label.Text = string.sub(full, 1, mid)
		if label.TextFits then lo = mid else hi = mid - 1 end
	end
	return lo
end
local out = {}
for _, spec in { { 76, 440, 152 }, { 72, 432, 144 }, { 64, 440, 152 }, { 60, 440, 152 }, { 56, 440, 152 }, { 52, 440, 152 } } do
	label.TextSize = spec[1]
	label.Size = UDim2.fromOffset(spec[2], spec[3])
	local whole, suffix, cut = 0, 0, 0
	local cutNames = {}
	for _, name in names do
		local full = name .. "'s Prize Pumpkin"
		local n = visible(full)
		if n == #full then
			whole += 1
		elseif n >= #name + 2 then
			suffix += 1
		else
			cut += 1
			table.insert(cutNames, name)
		end
	end
	local g = visible("Sophisticated_Gardener's Prize Pumpkin")
	table.insert(out, string.format("size %d (box %d x %d, holds %d lines): %2d whole, %2d name whole + suffix cut, %d name cut%s; Sophisticated_Gardener's...: %d of 38 characters",
		spec[1], spec[2], spec[3], math.floor(spec[3] / spec[1]), whole, suffix, cut, if cut > 0 then " (" .. table.concat(cutNames, ", ") .. ")" else "", g))
end
gui:Destroy()
return table.concat(out, "\n")
