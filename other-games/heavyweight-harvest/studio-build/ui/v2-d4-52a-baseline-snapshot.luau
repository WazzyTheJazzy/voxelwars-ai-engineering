assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- Giant Pumpkin v2 Drop 4, ui-designer finisher (report 117), chunk 52a (Edit): the baseline of everything this finisher must not change, taken BEFORE any write.
-- It writes nothing to the place (the agent file's UiDesignerBaseline attribute would itself be a write to StarterGui): the lines are kept in _G.UiBaseline and
-- hashed (djb2) per ScreenGui for the report. One line per GuiObject under StarterGui: path | ClassName | Visible | Active | Text, plus each ScreenGui's Enabled,
-- DisplayOrder and ResetOnSpawn (read, never set), plus a census of UI modifiers; and one line per GuiObject of the eight field SurfaceGuis (the arch sign, the six
-- bed signs, the two race boards) with every property the finisher may touch, so the diff after the writes shows exactly the intended changes and nothing else.
local SG = game:GetService("StarterGui")
local ff = workspace.Map.FestivalField
local function djb2(lines: { string }): number
	local h = 5381
	for _, line in lines do
		for i = 1, #line do h = (h * 33 + string.byte(line, i)) % 4294967296 end
		h = (h * 33 + 10) % 4294967296
	end
	return h
end
local function u2(u: UDim2): string return string.format("{%.4f,%g,%.4f,%g}", u.X.Scale, u.X.Offset, u.Y.Scale, u.Y.Offset) end
local baseline: { [string]: { string } } = {}
local out = {}
local modifiers = 0
for _, gui in SG:GetChildren() do
	local lines = {}
	table.insert(lines, string.format("%s|ScreenGui|Enabled=%s|DisplayOrder=%d|ResetOnSpawn=%s", gui.Name, tostring((gui :: ScreenGui).Enabled), (gui :: ScreenGui).DisplayOrder, tostring((gui :: ScreenGui).ResetOnSpawn)))
	for _, d in gui:GetDescendants() do
		if d:IsA("GuiObject") then
			local text = if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then (d :: any).Text else "-"
			table.insert(lines, string.format("%s|%s|%s|%s|%s", d:GetFullName(), d.ClassName, tostring(d.Visible), tostring(d.Active), text))
		elseif d:IsA("UIBase") then
			modifiers += 1
		end
	end
	baseline[gui.Name] = lines
	table.insert(out, string.format("%s: %d lines, djb2 %d", gui.Name, #lines, djb2(lines)))
end
-- the field's SurfaceGuis, every property the finisher may touch
local function surfaceLines(sg: SurfaceGui, label: string): { string }
	local lines = {}
	table.insert(lines, string.format("%s|%s|Face=%s PPS=%g Enabled=%s", label, sg.ClassName, sg.Face.Name, sg.PixelsPerStud, tostring(sg.Enabled)))
	for _, d in sg:GetDescendants() do
		local s = string.format("%s|%s|%s|P%s|S%s|vis=%s|z=%d|bg=%s@%.3f", label .. "/" .. d:GetFullName():gsub("^.-" .. sg.Name .. "%.", ""), d.ClassName, d.Name, if d:IsA("GuiObject") then u2(d.Position) else "-", if d:IsA("GuiObject") then u2(d.Size) else "-", if d:IsA("GuiObject") then tostring(d.Visible) else "-", if d:IsA("GuiObject") then d.ZIndex else 0, if d:IsA("GuiObject") then d.BackgroundColor3:ToHex() else "-", if d:IsA("GuiObject") then d.BackgroundTransparency else 0)
		if d:IsA("TextLabel") then
			s ..= string.format("|font=%s/%s|size=%d|scaled=%s|wrap=%s|trunc=%s|lh=%g|color=%s|text=%q", d.FontFace.Family, d.FontFace.Weight.Name, d.TextSize, tostring(d.TextScaled), tostring(d.TextWrapped), d.TextTruncate.Name, d.LineHeight, d.TextColor3:ToHex(), d.Text)
		elseif d:IsA("UICorner") then
			s ..= "|r=" .. tostring(d.CornerRadius)
		elseif d:IsA("UIStroke") then
			s ..= string.format("|%s t%g %s", d.Color:ToHex(), d.Thickness, d.ApplyStrokeMode.Name)
		end
		table.insert(lines, s)
	end
	return lines
end
local world: { [string]: { string } } = {}
world["ArchSign.SignGui"] = surfaceLines(ff.Entrance.ArchSign.SignGui, "ArchSign")
for k = 1, 6 do world["Bed" .. k .. ".SignGui"] = surfaceLines(ff.PrizeBeds["Bed" .. k].BedSign.SignGui, "Bed" .. k) end
world["WeekRaceBoard.RaceGui"] = surfaceLines(ff.WeekRaceBoard.RaceFace.RaceGui, "WeekRaceBoard")
world["PrizeRaceBoard.RaceGui"] = surfaceLines(ff.PrizeRaceBoard.RaceFace.RaceGui, "PrizeRaceBoard")
local names = {}
for name in world do table.insert(names, name) end
table.sort(names)
for _, name in names do table.insert(out, string.format("%s: %d lines, djb2 %d", name, #world[name], djb2(world[name]))) end
_G.UiBaseline = { starter = baseline, world = world }
table.insert(out, 1, string.format("baseline kept in _G.UiBaseline; %d modifiers under StarterGui", modifiers))
return table.concat(out, "\n")
