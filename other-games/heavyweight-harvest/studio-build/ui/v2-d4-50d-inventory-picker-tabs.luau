-- Giant Pumpkin v2 Drop 4, ui-designer finisher (report 117), read-only chunk 50d (Edit): SeasonGui.FacePicker (Face1 in full, the
-- other five by one line each) and SatchelGui.Satchel's top level and Tabs (every tab).
local inv = _G.UiInv
local SG = game:GetService("StarterGui")
local out = {}
local picker = SG.SeasonGui.FacePicker
table.insert(out, "---- SeasonGui (the ScreenGui's own children)")
for _, c in SG.SeasonGui:GetChildren() do table.insert(out, "  " .. inv.desc(c)) end
table.insert(out, "---- FacePicker")
table.insert(out, inv.desc(picker))
for _, c in picker:GetChildren() do
	if c.Name == "Faces" then
		table.insert(out, "  " .. inv.desc(c))
		for _, f in c:GetChildren() do
			if f.Name == "Face1" then
				inv.walk(f, 2, 6, out)
			else
				table.insert(out, "    " .. inv.desc(f))
			end
		end
	elseif c.Name == "CloseButton" or c.Name == "Title" or c.Name == "Inner" then
		inv.walk(c, 1, 4, out)
	else
		table.insert(out, "  " .. inv.desc(c))
	end
end
table.insert(out, "---- Satchel (top level, not the pages)")
local satchel = SG.SatchelGui.Satchel
table.insert(out, inv.desc(satchel))
for _, c in satchel:GetChildren() do
	if c.Name ~= "Pages" and c.Name ~= "Tabs" then table.insert(out, "  " .. inv.desc(c)) end
end
table.insert(out, "---- Satchel.Tabs")
inv.walk(satchel.Tabs, 0, 1, out)
inv.walk(satchel.Tabs.SeasonTab, 1, 5, out)
inv.walk(satchel.Tabs.GiftTab, 1, 5, out)
return table.concat(out, "\n")
