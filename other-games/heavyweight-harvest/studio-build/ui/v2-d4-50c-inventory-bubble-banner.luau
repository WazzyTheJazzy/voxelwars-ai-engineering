-- Giant Pumpkin v2 Drop 4, ui-designer finisher (report 117), read-only chunk 50c (Edit): the Prize bubble buttons and the PrizeBanner.
local inv = _G.UiInv
local SG = game:GetService("StarterGui")
local out = {}
local bubble = SG.ActionGui.Bubble
table.insert(out, "---- Bubble (top level)")
table.insert(out, inv.desc(bubble))
for _, c in bubble:GetChildren() do
	if c.Name ~= "Buttons" then table.insert(out, "  " .. inv.desc(c)) end
end
table.insert(out, "---- Bubble.Buttons")
table.insert(out, "  " .. inv.desc(bubble.Buttons))
for _, c in bubble.Buttons:GetChildren() do
	if not c:IsA("GuiButton") then table.insert(out, "    " .. inv.desc(c)) end
end
table.insert(out, "---- TendButton")
inv.walk(bubble.Buttons.TendButton, 0, 4, out)
table.insert(out, "---- FaceButton")
inv.walk(bubble.Buttons.FaceButton, 0, 4, out)
table.insert(out, "---- PlantButton (a shipped neighbour, for the style)")
inv.walk(bubble.Buttons.PlantButton, 0, 2, out)
table.insert(out, "---- PrizeBanner")
inv.walk(SG.MomentGui.PrizeBanner, 0, 4, out)
return table.concat(out, "\n")
