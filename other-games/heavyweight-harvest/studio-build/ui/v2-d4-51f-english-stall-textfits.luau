-- Giant Pumpkin v2 Drop 4, ui-designer finisher (report 117), read-only chunk 51f (Edit): the engine's own TextFits for the English "Until ..." strings that chunk 51e found 1-5 px
-- wider than the stall card's UntilLabel (101 px by integer bounds), on the real label in device frames of 667x375, 812x375 and 844x390 (CoreGui, destroyed at the end). The box
-- width is printed with decimals, since the integer bounds hide how close a 1 px case is.
local CoreGui = game:GetService("CoreGui")
local SG = game:GetService("StarterGui")
local root = Instance.new("ScreenGui")
root.Name = "ZZ_UiDesigner117Probe"
root.IgnoreGuiInset = true
root.Parent = CoreGui
local out = {}
local texts = { "Until Fri 12:00 PM", "Until Fri 12:30 PM", "Until Sat 10:30 PM", "Until Sat 11:30 PM", "Until Sat 11:45 PM", "Until Sat 12:45 AM", "Until Sun 12:30 AM", "Until Fri 9:30 PM", "Until Sat 12 AM" }
for _, d in { { 667, 375 }, { 812, 375 }, { 844, 390 } } do
	local dev = Instance.new("Frame")
	dev.BackgroundTransparency = 1
	dev.Size = UDim2.fromOffset(d[1], d[2])
	dev.Parent = root
	local safe = Instance.new("Frame")
	safe.BackgroundTransparency = 1
	safe.Position = UDim2.fromOffset(0, 58)
	safe.Size = UDim2.fromOffset(d[1], d[2] - 58)
	safe.Parent = dev
	local stall = SG.StallGui.Stall:Clone()
	stall.Visible = true
	local card = stall.Cards.RowTemplate
	card.Visible = true
	card.UntilLabel.Visible = true
	stall.Parent = safe
	task.wait()
	task.wait()
	local label = card.UntilLabel
	local parts = {}
	for _, text in texts do
		label.Text = text
		task.wait()
		table.insert(parts, string.format("%s %s(%d)", string.sub(text, 7), if label.TextFits then "ok" else "CLIPPED", label.TextBounds.X))
	end
	table.insert(out, string.format("%dx%d: UntilLabel %.2f x %.2f px (card %.2f px wide): %s", d[1], d[2], label.AbsoluteSize.X, label.AbsoluteSize.Y, card.AbsoluteSize.X, table.concat(parts, " | ")))
end
root:Destroy()
return table.concat(out, "\n")
