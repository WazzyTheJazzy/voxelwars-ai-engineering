-- Giant Pumpkin v2 Drop 4.1, experience-designer build (2026-10-16): read-only. Reads the capture rig's FolkSay clone (in
-- CoreGui, mode "badge") to see why its card wraps narrow: the Card's and Label's AbsoluteSize, TextBounds and TextFits.
local rig = game:GetService("CoreGui"):FindFirstChild("ZZ_D41Capture")
if rig == nil then
	return "no rig"
end
local out = {}
for _, g in rig:GetChildren() do
	if g.Name == "FolkSay" then
		local card = g:FindFirstChild("Card") :: Frame
		local label = card:FindFirstChild("Label") :: TextLabel
		table.insert(out, string.format("billboard %s abs %s", tostring(g.Size), tostring(g.AbsoluteSize)))
		table.insert(out, string.format("card abs %s pos %s", tostring(card.AbsoluteSize), tostring(card.AbsolutePosition)))
		table.insert(out, string.format("label abs %s bounds %s fits %s text %q", tostring(label.AbsoluteSize), tostring(label.TextBounds), tostring(label.TextFits), label.Text))
	end
end
return table.concat(out, "\n")
