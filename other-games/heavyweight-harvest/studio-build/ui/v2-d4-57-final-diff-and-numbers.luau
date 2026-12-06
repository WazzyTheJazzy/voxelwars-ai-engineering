assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- Giant Pumpkin v2 Drop 4, ui-designer finisher (step 4b, report 117), read-only chunk 57 (Edit): the closing checks.
--  (1) the baseline diff: every GuiObject line under StarterGui (path, ClassName, Visible, Active, Text) and each ScreenGui's Enabled / DisplayOrder / ResetOnSpawn
--      against chunk 52a (kept in _G.UiBaseline), which must be identical; and the eight world SurfaceGuis' lines, whose differences must be exactly the intended edits
--      (the six bed signs' Panel and PanelShadow height, OwnerLabel and DaysLabel size, position and TextSize; the arch panel's renamed corner);
--  (2) no script, no TextBox, no UIAnimations anywhere under StarterGui;
--  (3) the smallest touch targets at 844x390, 812x375, 667x375 and 1920x1080 (device frames in CoreGui, destroyed at the end);
--  (4) the race boards' rows: how many characters of a long name show next to the weight when the label cuts it with "..." (the weight is never cut).
local CoreGui = game:GetService("CoreGui")
local SG = game:GetService("StarterGui")
local TS = game:GetService("TextService")
local ff = workspace.Map.FestivalField
local out = {}
local function djb2(lines: { string }): number
	local h = 5381
	for _, line in lines do
		for i = 1, #line do h = (h * 33 + string.byte(line, i)) % 4294967296 end
		h = (h * 33 + 10) % 4294967296
	end
	return h
end
-- (1) StarterGui diff
local base = _G.UiBaseline
assert(base, "no baseline kept (run chunk 52a first)")
local starterDiffs = 0
for _, gui in SG:GetChildren() do
	local lines = {}
	table.insert(lines, string.format("%s|ScreenGui|Enabled=%s|DisplayOrder=%d|ResetOnSpawn=%s", gui.Name, tostring((gui :: ScreenGui).Enabled), (gui :: ScreenGui).DisplayOrder, tostring((gui :: ScreenGui).ResetOnSpawn)))
	for _, d in gui:GetDescendants() do
		if d:IsA("GuiObject") then
			local text = if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then (d :: any).Text else "-"
			table.insert(lines, string.format("%s|%s|%s|%s|%s", d:GetFullName(), d.ClassName, tostring(d.Visible), tostring(d.Active), text))
		end
	end
	local before = base.starter[gui.Name]
	local same = before ~= nil and #before == #lines
	if same then
		for i = 1, #lines do if lines[i] ~= before[i] then same = false table.insert(out, "  STARTERGUI DIFF " .. lines[i] .. "  was  " .. before[i]) starterDiffs += 1 break end end
	else
		starterDiffs += 1
	end
	table.insert(out, string.format("  %s: %d lines, djb2 %d (baseline %d) %s", gui.Name, #lines, djb2(lines), if before then djb2(before) else -1, if same then "identical" else "DIFFERENT"))
end
table.insert(out, 1, string.format("(1) StarterGui against the baseline: %d ScreenGui(s) differ", starterDiffs))
-- world diff: which lines changed
local function u2(u: UDim2): string return string.format("{%.4f,%g,%.4f,%g}", u.X.Scale, u.X.Offset, u.Y.Scale, u.Y.Offset) end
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
local worldNow: { [string]: { string } } = {}
worldNow["ArchSign.SignGui"] = surfaceLines(ff.Entrance.ArchSign.SignGui, "ArchSign")
for k = 1, 6 do worldNow["Bed" .. k .. ".SignGui"] = surfaceLines(ff.PrizeBeds["Bed" .. k].BedSign.SignGui, "Bed" .. k) end
worldNow["WeekRaceBoard.RaceGui"] = surfaceLines(ff.WeekRaceBoard.RaceFace.RaceGui, "WeekRaceBoard")
worldNow["PrizeRaceBoard.RaceGui"] = surfaceLines(ff.PrizeRaceBoard.RaceFace.RaceGui, "PrizeRaceBoard")
local names = {}
for name in worldNow do table.insert(names, name) end
table.sort(names)
local changedLines, byName = 0, {}
for _, name in names do
	local before, now = base.world[name], worldNow[name]
	local n = 0
	for i = 1, math.max(#before, #now) do
		if before[i] ~= now[i] then
			n += 1
			changedLines += 1
		end
	end
	byName[name] = n
	table.insert(out, string.format("  world %s: %d lines, %d changed, djb2 %d (baseline %d)", name, #now, n, djb2(now), djb2(before)))
end
-- the changed lines of Bed1, as before / after (the other beds are identical)
do
	local before, now = base.world["Bed1.SignGui"], worldNow["Bed1.SignGui"]
	for i = 1, #now do
		if before[i] ~= now[i] then table.insert(out, "    Bed1 line " .. i .. ":\n      was " .. before[i] .. "\n      now " .. now[i]) end
	end
	local a, b = base.world["ArchSign.SignGui"], worldNow["ArchSign.SignGui"]
	for i = 1, #b do
		if a[i] ~= b[i] then table.insert(out, "    ArchSign line " .. i .. ":\n      was " .. a[i] .. "\n      now " .. b[i]) end
	end
end
table.insert(out, 2, string.format("    world GUIs: %d changed line(s) in all (expected 6 beds x 4 lines + the arch corner = 25); untouched: both race boards (%d, %d changed)", changedLines, byName["WeekRaceBoard.RaceGui"], byName["PrizeRaceBoard.RaceGui"]))
-- (2) scripts, TextBoxes, UIAnimations
local scripts, textboxes = 0, 0
for _, d in SG:GetDescendants() do
	if d:IsA("LuaSourceContainer") then scripts += 1 end
	if d:IsA("TextBox") then textboxes += 1 end
end
local anywhereTextBoxes = 0
for _, d in game:GetDescendants() do
	if d:IsA("TextBox") then anywhereTextBoxes += 1 end
end
local uiAnimations = 0
for _, d in game:GetDescendants() do
	if d:IsA("LuaSourceContainer") and d.Name == "UIAnimations" then uiAnimations += 1 end
end
table.insert(out, string.format("(2) scripts under StarterGui: %d; TextBoxes under StarterGui: %d (in the whole DataModel: %d); scripts named UIAnimations anywhere: %d", scripts, textboxes, anywhereTextBoxes, uiAnimations))
-- (3) touch targets in device frames
local root = Instance.new("ScreenGui")
root.Name = "ZZ_UiDesigner117Final"
root.IgnoreGuiInset = true
root.DisplayOrder = 1000
root.Parent = CoreGui
local INSET = 58
local lines3 = {}
for _, d in { { 844, 390 }, { 812, 375 }, { 667, 375 }, { 1920, 1080 } } do
	local W, H = d[1], d[2]
	local dev = Instance.new("Frame")
	dev.BackgroundTransparency = 1
	dev.Size = UDim2.fromOffset(W, H)
	dev.Parent = root
	local safe = Instance.new("Frame")
	safe.BackgroundTransparency = 1
	safe.Position = UDim2.fromOffset(0, INSET)
	safe.Size = UDim2.fromOffset(W, H - INSET)
	safe.Parent = dev
	local chip = SG.HudGui.EventChip:Clone()
	chip.Visible = true
	chip.Parent = safe
	local bubble = SG.ActionGui.Bubble:Clone()
	bubble.Visible = true
	bubble.AnchorPoint = Vector2.new(0.5, 0.5)
	bubble.Position = UDim2.fromScale(0.5, 0.6)
	bubble:FindFirstChildOfClass("UIAspectRatioConstraint").AspectRatio = (208 + 6 + 84 + 20) / 96
	for _, b in bubble.Buttons:GetChildren() do
		if b:IsA("GuiButton") then b.Visible = b.Name == "TendButton" or b.Name == "FaceButton" end
	end
	bubble.Parent = safe
	local picker = SG.SeasonGui.FacePicker:Clone()
	picker.Visible = true
	picker.Parent = safe
	local satchel = SG.SatchelGui.Satchel:Clone()
	satchel.Visible = true
	for _, p in satchel.Pages:GetChildren() do
		if p:IsA("GuiObject") then p.Visible = p.Name == "SeasonPage" end
	end
	satchel.Pages.SeasonPage.PrizeCard.ShowMeButton.Visible = true
	satchel.Parent = safe
	task.wait()
	task.wait()
	local sizes: { { any } } = {
		{ "EventChip", chip }, { "TendButton", bubble.Buttons.TendButton }, { "FaceButton", bubble.Buttons.FaceButton }, { "FacePicker.CloseButton", picker.CloseButton },
		{ "Satchel.CloseButton", satchel.CloseButton }, { "ShowMeButton", satchel.Pages.SeasonPage.PrizeCard.ShowMeButton },
	}
	for _, name in { "SeedsTab", "IndexTab", "SeasonTab", "TreatsTab", "GiftTab", "RibbonsTab" } do table.insert(sizes, { name, satchel.Tabs[name] }) end
	local minH, minHName, minW, minWName = math.huge, "", math.huge, ""
	for _, s in sizes do
		local g = s[2] :: GuiObject
		if g.AbsoluteSize.Y < minH then minH, minHName = g.AbsoluteSize.Y, s[1] end
		if g.AbsoluteSize.X < minW then minW, minWName = g.AbsoluteSize.X, s[1] end
	end
	local faceMin = math.huge
	for k = 1, 6 do
		local f = picker.Faces["Face" .. k]
		faceMin = math.min(faceMin, f.AbsoluteSize.X, f.AbsoluteSize.Y)
	end
	table.insert(lines3, string.format("  %dx%d: %d Drop 4 buttons; shortest %.1f px (%s), narrowest %.1f px (%s); the six face buttons at least %.1f px; EventChip %.1f x %.1f, TendButton %.1f x %.1f, FaceButton %.1f x %.1f",
		W, H, #sizes + 6, minH, minHName, minW, minWName, faceMin, chip.AbsoluteSize.X, chip.AbsoluteSize.Y, bubble.Buttons.TendButton.AbsoluteSize.X, bubble.Buttons.TendButton.AbsoluteSize.Y, bubble.Buttons.FaceButton.AbsoluteSize.X, bubble.Buttons.FaceButton.AbsoluteSize.Y))
end
root:Destroy()
table.insert(out, "(3) touch targets (44 px floor; the faces 64):")
for _, l in lines3 do table.insert(out, l) end
-- (4) board rows: how much of a long name shows beside the weight
local NH = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Heavy, Enum.FontStyle.Normal)
local function width(text: string): number
	local p = Instance.new("GetTextBoundsParams")
	p.Text = text
	p.Font = NH
	p.Size = 54
	p.Width = 100000
	return TS:GetTextBoundsAsync(p).X
end
local BOX = 568
local ELLIPSIS = width("...")
local rowResults = {}
for _, weight in { "36,260", "123,456", "999,999" } do
	for _, name in { "Partydude896", "Sophisticated_Garden", "PumpkinPatchQueen12", "WWWWWWWWWWWWWWWWWWWW" } do
		local full = string.format("%d. %s lbs · %s", 5, weight, name)
		if width(full) <= BOX then
			table.insert(rowResults, string.format("5. %s lbs · %s: whole (%d of %d px)", weight, name, width(full), BOX))
		else
			local prefixOnly = string.format("%d. %s lbs · ", 5, weight)
			local shown = 0
			for n = 1, #name do
				if width(prefixOnly .. string.sub(name, 1, n)) + ELLIPSIS <= BOX then shown = n else break end
			end
			table.insert(rowResults, string.format("5. %s lbs · %s: the weight is whole (%d px) and %d of %d name characters show", weight, name, width(string.format("%d. %s lbs", 5, weight)), shown, #name))
		end
	end
end
table.insert(out, "(4) race board rows (Nunito Heavy 54 in a 568 px label, cut with \"...\"):")
for _, l in rowResults do table.insert(out, "  " .. l) end
return table.concat(out, "\n")
