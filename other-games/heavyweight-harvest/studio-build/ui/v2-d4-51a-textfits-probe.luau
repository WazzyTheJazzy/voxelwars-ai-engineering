-- Giant Pumpkin v2 Drop 4, ui-designer finisher (report 117), read-only chunk 51a (Edit): why does TextFits read false for text whose bounds are inside the
-- box (chunk 51: StallCard.UntilLabel "Until Sat 12:00 AM", 82 x 14 in 101 x 15; PrizeBanner.DetailLabel, 245 x 14 in 265 x 15, both at 667 x 375)?
-- Device frame 667 x 375 in CoreGui (destroyed at the end). Each string is set, then TextFits / TextBounds are read after 0, 1, 2 and 4 frames,
-- once with the label as shipped (TextScaled, min 14) and once on a clone whose box is made 4 px taller, to separate a layout lag from a real overflow.
local CoreGui = game:GetService("CoreGui")
local SG = game:GetService("StarterGui")
local root = Instance.new("ScreenGui")
root.Name = "ZZ_UiDesigner117Probe"
root.IgnoreGuiInset = true
root.Parent = CoreGui
local dev = Instance.new("Frame")
dev.BackgroundTransparency = 1
dev.Size = UDim2.fromOffset(667, 375)
dev.Parent = root
local safe = Instance.new("Frame")
safe.BackgroundTransparency = 1
safe.Position = UDim2.fromOffset(0, 58)
safe.Size = UDim2.fromOffset(667, 317)
safe.Parent = dev
local moment = Instance.new("Frame")
moment.BackgroundTransparency = 1
moment.Size = UDim2.fromOffset(667, 375)
moment.Parent = dev
local banner = SG.MomentGui.PrizeBanner:Clone()
banner.Visible = true
banner.Parent = moment
local stall = SG.StallGui.Stall:Clone()
stall.Visible = true
local card = stall.Cards.RowTemplate
card.Visible = true
card.UntilLabel.Visible = true
stall.Parent = safe
task.wait()
task.wait()
local out = {}
local function read(label: TextLabel, text: string, tag: string)
	label.Text = text
	local row = {}
	local total = 0
	for _, waits in { 0, 1, 1, 2 } do
		for _ = 1, waits do task.wait() end
		total += waits
		table.insert(row, string.format("+%d: fits=%s %dx%d", total, tostring(label.TextFits), label.TextBounds.X, label.TextBounds.Y))
	end
	table.insert(out, string.format("%-28s %-52q in %dx%d  %s", tag, text, label.AbsoluteSize.X, label.AbsoluteSize.Y, table.concat(row, " | ")))
end
local detail, until_ = banner.DetailLabel, card.UntilLabel
for _, text in { "Tend it once a day · Grand Weigh-Off Sat 28 Nov", "Tend it once a day · Grand Weigh-Off dom. 15 nov.", "Grand Weigh-Off · Sat 28 Nov, 1:00 PM", "x" } do
	read(detail, text, "banner detail (shipped)")
end
for _, text in { "Until Fri 12:00 PM", "Until Sat 12:00 AM", "Until Fri 4 PM", "x" } do
	read(until_, text, "stall UntilLabel (shipped)")
end
-- the same labels with a box 4 px taller
local taller = detail:Clone()
taller.Size = UDim2.new(detail.Size.X.Scale, detail.Size.X.Offset, detail.Size.Y.Scale, detail.Size.Y.Offset + 4)
taller.Parent = detail.Parent
task.wait()
task.wait()
for _, text in { "Tend it once a day · Grand Weigh-Off Sat 28 Nov", "Tend it once a day · Grand Weigh-Off dom. 15 nov." } do
	read(taller, text, "banner detail (+4 px tall)")
end
local info = {}
for _, l in { detail, until_ } do
	local c = l:FindFirstChildOfClass("UITextSizeConstraint")
	table.insert(info, string.format("%s: TextScaled=%s TextWrapped=%s min=%d max=%d LineHeight=%g", l.Name, tostring(l.TextScaled), tostring(l.TextWrapped), c and c.MinTextSize or -1, c and c.MaxTextSize or -1, l.LineHeight))
end
root:Destroy()
table.insert(out, 1, table.concat(info, " ; "))
return table.concat(out, "\n")
