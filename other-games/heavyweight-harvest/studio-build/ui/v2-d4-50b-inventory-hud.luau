-- Giant Pumpkin v2 Drop 4, ui-designer finisher (report 117), read-only chunk 50b (Edit): HudGui.EventChip and the round marker's caption.
local inv = _G.UiInv
local SG = game:GetService("StarterGui")
local out = {}
inv.walk(SG.HudGui.EventChip, 0, 4, out)
table.insert(out, "---- RoundMarker (top level) and Caption")
local marker = SG.HudGui.RoundMarker
table.insert(out, inv.desc(marker))
for _, c in marker:GetChildren() do
	if c.Name ~= "Caption" then table.insert(out, "  " .. inv.desc(c)) end
end
inv.walk(marker.Caption, 1, 5, out)
return table.concat(out, "\n")
