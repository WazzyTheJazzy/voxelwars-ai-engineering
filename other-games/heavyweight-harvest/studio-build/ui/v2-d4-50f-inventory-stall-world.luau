-- Giant Pumpkin v2 Drop 4, ui-designer finisher (report 117), read-only chunk 50f (Edit): the stall card (RowTemplate: top level,
-- NameLabel, NewBadge, RarityPill, UntilLabel, MoonBadge) and the field's world GUIs (ArchSign, Bed1's sign in full with Beds 2-6
-- compared line by line, both race boards compared with each other, the parts the GUIs ride on).
local inv = _G.UiInv
local SG = game:GetService("StarterGui")
local out = {}
local card = SG.StallGui.Stall.Cards.RowTemplate
table.insert(out, "---- Stall card")
table.insert(out, inv.desc(card))
for _, c in card:GetChildren() do
	if c.Name == "NewBadge" or c.Name == "UntilLabel" or c.Name == "NameLabel" or c.Name == "RarityPill" or c.Name == "MoonBadge" then
		inv.walk(c, 1, 4, out)
	elseif c:IsA("UIBase") and not c:IsA("GuiObject") then
		table.insert(out, "  " .. inv.desc(c))
	else
		table.insert(out, "  " .. c.ClassName .. " " .. c.Name)
	end
end
table.insert(out, "---- Stall.Cards (the scroller)")
table.insert(out, inv.desc(SG.StallGui.Stall.Cards))
for _, c in SG.StallGui.Stall.Cards:GetChildren() do
	if not c:IsA("GuiObject") then table.insert(out, "  " .. inv.desc(c)) end
end
local ff = workspace.Map.FestivalField
table.insert(out, "---- Entrance.ArchSign")
table.insert(out, string.format("part %s size %s pos %s", ff.Entrance.ArchSign.ClassName, tostring(ff.Entrance.ArchSign.Size), tostring(ff.Entrance.ArchSign.Position)))
inv.walk(ff.Entrance.ArchSign.SignGui, 0, 4, out)
-- Bed1 in full
local function surfaceLine(g: SurfaceGui): string
	return string.format("SurfaceGui %s Face=%s PPS=%g Sizing=%s LightInf=%g Bright=%g AlwaysOnTop=%s ZOffset=%g Clips=%s Enabled=%s MaxDist=%g Active=%s", g.Name, g.Face.Name, g.PixelsPerStud, g.SizingMode.Name, g.LightInfluence, g.Brightness, tostring(g.AlwaysOnTop), g.ZOffset, tostring(g.ClipsDescendants), tostring(g.Enabled), g.MaxDistance, tostring(g.Active))
end
table.insert(out, "---- Bed1.BedSign")
local sign1 = ff.PrizeBeds.Bed1.BedSign
table.insert(out, string.format("part %s size %s pos %s look %s", sign1.ClassName, tostring(sign1.Size), tostring(sign1.Position), tostring(sign1.CFrame.LookVector)))
table.insert(out, surfaceLine(sign1.SignGui))
for _, c in sign1.SignGui:GetChildren() do inv.walk(c, 1, 4, out) end
-- Beds 2-6 against Bed1
local function lines(g: Instance): { string }
	local t = {}
	for _, c in g:GetChildren() do inv.walk(c, 0, 5, t) end
	return t
end
local ref = lines(sign1.SignGui)
for k = 2, 6 do
	local sign = ff.PrizeBeds["Bed" .. k].BedSign
	local mine = lines(sign.SignGui)
	local same = #mine == #ref
	local firstDiff = ""
	if same then
		for i = 1, #ref do
			if mine[i] ~= ref[i] then same = false firstDiff = mine[i] .. "  vs  " .. ref[i] break end
		end
	end
	table.insert(out, string.format("Bed%d.BedSign.SignGui %s Bed1's (%d lines)%s; part size %s pos %s look %s; %s", k, if same then "identical to" else "DIFFERS from", #mine, if same then "" else " first diff: " .. firstDiff, tostring(sign.Size), tostring(sign.Position), tostring(sign.CFrame.LookVector), surfaceLine(sign.SignGui) == surfaceLine(sign1.SignGui) and "surface same" or "SURFACE DIFFERS"))
end
-- the race boards
table.insert(out, "---- WeekRaceBoard.RaceFace")
local face = ff.WeekRaceBoard.RaceFace
table.insert(out, string.format("part %s size %s pos %s look %s", face.ClassName, tostring(face.Size), tostring(face.Position), tostring(face.CFrame.LookVector)))
table.insert(out, surfaceLine(face.RaceGui))
for _, c in face.RaceGui:GetChildren() do
	if c.Name ~= "Board" then inv.walk(c, 1, 4, out) else table.insert(out, "  " .. inv.desc(c) .. string.format(" (%d descendants)", #c:GetDescendants())) end
end
local a = lines(ff.WeekRaceBoard.RaceFace.RaceGui)
local b = lines(ff.PrizeRaceBoard.RaceFace.RaceGui)
local same = #a == #b
local firstDiff = ""
if same then for i = 1, #a do if a[i] ~= b[i] then same = false firstDiff = b[i] .. "  vs  " .. a[i] break end end end
table.insert(out, string.format("PrizeRaceBoard.RaceFace.RaceGui %s the week board's (%d lines)%s; part size %s pos %s look %s", if same then "is identical to" else "DIFFERS from", #b, if same then "" else " first diff: " .. firstDiff, tostring(ff.PrizeRaceBoard.RaceFace.Size), tostring(ff.PrizeRaceBoard.RaceFace.Position), tostring(ff.PrizeRaceBoard.RaceFace.CFrame.LookVector)))
return table.concat(out, "\n")
