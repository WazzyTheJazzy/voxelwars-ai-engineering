-- Giant Pumpkin v2 Drop 4, ui-designer finisher (step 4b, report 117): the short inline execute_luau calls (Edit) that are not files of their own, each block verbatim, in the
-- order they ran, with what it returned (cut to one line where long). Every chunk of any size is in the 50a-57 files; these are the one-liners between them. None of them
-- writes to the place: they read, or they build and move things in CoreGui and the Studio camera, which chunk 57's cleanup call removed and put back (camera 108, 5.5, -145.4,
-- FOV 70). The two writes to the place are v2-d4-53 and v2-d4-54.

-- ==== 01 (first call): the ScreenGui overview ====
-- returned: GameId 10770294697 PlaceId 94361761899405; HudGui 180 descendants 4 buttons, ActionGui 290 / 10, MomentGui 190 / 2, StallGui 186 / 2, SatchelGui 922 / 12, SeasonGui 101 / 7; no TextBox, no script
local SG = game:GetService("StarterGui")
local out = {}
table.insert(out, string.format("GameId %d PlaceId %d", game.GameId, game.PlaceId))
for _, g in SG:GetChildren() do
	if g:IsA("ScreenGui") then
		local n, btn, txt, tb, mods = 0, 0, 0, 0, 0
		for _, d in g:GetDescendants() do
			n += 1
			if d:IsA("GuiButton") then btn += 1 end
			if d:IsA("TextLabel") or d:IsA("TextButton") then txt += 1 end
			if d:IsA("TextBox") then tb += 1 end
			if d:IsA("UIBase") and not d:IsA("GuiObject") then mods += 1 end
		end
		local scripts = {}
		for _, d in g:GetDescendants() do if d:IsA("LuaSourceContainer") then table.insert(scripts, d:GetFullName()) end end
		table.insert(out, string.format("%s: Enabled=%s DisplayOrder=%d ResetOnSpawn=%s IgnoreInset=%s Insets=%s desc=%d buttons=%d texts=%d textboxes=%d modifiers=%d scripts=%s attrs=%d",
			g.Name, tostring(g.Enabled), g.DisplayOrder, tostring(g.ResetOnSpawn), tostring(g.IgnoreGuiInset), g.ScreenInsets.Name, n, btn, txt, tb, mods, #scripts == 0 and "none" or table.concat(scripts, ","), #(function() local a = {} for k in g:GetAttributes() do table.insert(a, k) end return a end)()))
	else
		table.insert(out, "NON-SCREENGUI child: " .. g.ClassName .. " " .. g.Name)
	end
end
return table.concat(out, "\n")

-- ==== 02: the display names and caption keys of Content (read from the Source text) ====
-- returned: the four evenings, the four looks, the four race crops, the four medals; MarkerCaptionNext "Next weigh-off", MarkerCaptionCall "Weigh-off soon!", PlaceSoFar "{place} so far", Place1-3, PlaceEntered "In the weigh-off"
local src = game:GetService("ReplicatedStorage").Shared.Config.Content.Source
local lines = string.split(src, "\n")
local out = {}
for i, line in lines do
	if string.find(line, "displayName", 1, true) and (i < 700 or i > 1200) then
		table.insert(out, i .. ": " .. string.gsub(line, "^%s+", ""))
	end
end
-- also the caption keys
for _, key in { "MarkerCaptionNext", "MarkerCaptionCall", "PlaceSoFar", "Place1", "Place2", "Place3", "PlaceEntered", "StallMoonHint" } do
	for i, line in lines do
		if string.match(line, "^%s*" .. key .. "%s*=") then table.insert(out, i .. ": " .. string.gsub(line, "^%s+", "")) break end
	end
end
return table.concat(out, "\n")

-- ==== 03: why does the capture show a filled HUD? ====
-- returned: StarterGui.HudGui.GoalChip.GoalLabel text="Next ribbon: 250 lbs" (older than Drop 4, outside this run's scope; GoalPicker overwrites it); LocalPlayer Partydude896; CoreGui children incl. my two ZZ_ frames
local SG = game:GetService("StarterGui")
local out = {}
local chip = SG.HudGui.GoalChip
for _, d in chip:GetDescendants() do
	if d:IsA("TextLabel") then table.insert(out, d:GetFullName() .. " text=" .. string.format("%q", d.Text)) end
end
local pg = game:GetService("Players").LocalPlayer
table.insert(out, "LocalPlayer = " .. tostring(pg))
local cg = game:GetService("CoreGui")
local names = {}
for _, c in cg:GetChildren() do table.insert(names, c.ClassName .. ":" .. c.Name) end
table.insert(out, "CoreGui children: " .. table.concat(names, ", "))
table.insert(out, "Enabled ScreenGuis in StarterGui: " .. #SG:GetChildren())
return table.concat(out, "\n")

-- ==== 04-10: the capture rig of v2-d4-50i, candidate layouts on Bed1's sign (a clone in CoreGui; the shipped sign untouched) ====
-- returned: variant shipped on Bed1 ...; camera close at 108, 5.2, -150.5
local a = _G.UiCap("shipped", "Partydude896's Prize Pumpkin", "Tended 2 days", 1)
local b = _G.UiCamera("close", 1)
return a .. " | " .. b
-- returned: variant A on Bed1: "Partydude896's Prize Pumpkin" / "Tended 34 days · Champion"
return _G.UiCap("A", "Partydude896's Prize Pumpkin", "Tended 34 days · Champion", 1)
-- returned: variant B on Bed1: "Partydude896's Prize Pumpkin" / "Tended 34 days · Champion"
return _G.UiCap("B", "Partydude896's Prize Pumpkin", "Tended 34 days · Champion", 1)
-- returned: variant B on Bed1: "Sophisticated_Gardener's Prize Pumpkin" / "Tended 34 days · Champion"
return _G.UiCap("B", "Sophisticated_Gardener's Prize Pumpkin", "Tended 34 days · Champion", 1)
-- returned: variant B on Bed1: "PumpkinPatchQueen12's Prize Pumpkin" / "Tended 12 days"
return _G.UiCap("B", "PumpkinPatchQueen12's Prize Pumpkin", "Tended 12 days", 1)

-- ==== 11-15: a flat contact sheet (v2-d4-50j) that the MCP's screen_capture cannot show (it draws the 3D viewport, SurfaceGuis and StarterGui, not CoreGui overlays); removed after ====
-- returned: sheet of 12 tiles built
return _G.UiSheet({
	{ "B", "Ann's Prize Pumpkin", "Tended 1 day" },
	{ "B", "Partydude896's Prize Pumpkin", "Tended 2 days" },
	{ "B", "SunnyGrower's Prize Pumpkin", "Tended 9 days · Bronze" },
	{ "B", "xX_CoolKid_Xx's Prize Pumpkin", "Tended 21 days · Silver" },
	{ "B", "PumpkinPatchQueen12's Prize Pumpkin", "Tended 33 days · Gold" },
	{ "B", "Sophisticated_Gardener's Prize Pumpkin", "Tended 34 days · Champion" },
	{ "B", "Sophisticated_Garden's Prize Pumpkin", "Tended 37 days · Champion" },
	{ "B", "WWWWWWWWWWWWWWWWWWWW's Prize Pumpkin", "Tended 5 days" },
	{ "B", "Prize bed", "Plant it here" },
	{ "B", "Partydude896's Prize Pumpkin", "Final weight: 36,260 lbs" },
	{ "B", "Partydude896's Prize Pumpkin", "Final weight: 136,260 lbs" },
	{ "B", "Prize bed", "" },
})
-- returned: sheet exists=true enabled=true back size=2554, 1153 tile1 abs=456, 228
task.wait(1)
local g = game:GetService("CoreGui"):FindFirstChild("ZZ_UiDesigner117Sheet")
local back = g and g:FindFirstChild("Back")
return string.format("sheet exists=%s enabled=%s back size=%s tile1 abs=%s", tostring(g ~= nil), tostring(g and g.Enabled), tostring(back and back.AbsoluteSize), tostring(back and back.Tile1.Canvas.AbsoluteSize))
-- returned: camera nudged (twice, 0.001 stud, then FOV 70.5 and 0.2 stud; the overlay still did not draw)
local cam = workspace.CurrentCamera
cam.CFrame = cam.CFrame * CFrame.new(0, 0, 0.001)
task.wait(0.5)
return "camera nudged"
-- returned: FOV 70.5, sheet.Enabled true, DisplayOrder 1000
local cam = workspace.CurrentCamera
cam.FieldOfView = 70.5
cam.CFrame = cam.CFrame * CFrame.new(0.2, 0, 0)
task.wait(1)
local g = game:GetService("CoreGui").ZZ_UiDesigner117Sheet
return string.format("FOV %.1f, sheet.Enabled %s, DisplayOrder %d", cam.FieldOfView, tostring(g.Enabled), g.DisplayOrder)
-- returned: removed: ZZ_UiDesigner117, ZZ_UiDesigner117Sheet | UiCap still installed: true
local cg = game:GetService("CoreGui")
local removed = {}
for _, c in cg:GetChildren() do
	if string.sub(c.Name, 1, 16) == "ZZ_UiDesigner117" then
		table.insert(removed, c.Name)
		c:Destroy()
	end
end
if _G.UiSheetClear then _G.UiSheetClear() end
return "removed: " .. table.concat(removed, ", ") .. " | UiCap still installed: " .. tostring(_G.UiCap ~= nil)

-- ==== 16: the border census (rule 8 of chunk 52b): none of the 70 BorderSizePixel ~= 0 elements is in this run's scope, none has a visible background ====
-- returned: BorderSizePixel ~= 0: 0 in scope; 70 outside it; by ScreenGui: HudGui 6, MomentGui 23, SatchelGui 40, StallGui 1; with a visible background (so the border can draw): 0
local SG = game:GetService("StarterGui")
local scope = { "HudGui.EventChip", "HudGui.RoundMarker.Caption", "ActionGui.Bubble.Buttons.TendButton", "ActionGui.Bubble.Buttons.FaceButton", "MomentGui.PrizeBanner", "SeasonGui", "SatchelGui.Satchel.Tabs", "SatchelGui.Satchel.Pages.SeasonPage", "StallGui.Stall.Cards.RowTemplate.NewBadge", "StallGui.Stall.Cards.RowTemplate.UntilLabel" }
local inScope, outScope, byGui = {}, 0, {}
for _, gui in SG:GetChildren() do
	for _, d in gui:GetDescendants() do
		if d:IsA("GuiObject") and d.BorderSizePixel ~= 0 then
			local path = string.gsub(d:GetFullName(), "^StarterGui%.", "")
			local hit = false
			for _, s in scope do
				if path == s or string.sub(path, 1, #s + 1) == s .. "." then hit = true break end
			end
			if hit then table.insert(inScope, path .. " (" .. d.ClassName .. " bg " .. d.BackgroundTransparency .. ")") else outScope += 1 end
			byGui[gui.Name] = (byGui[gui.Name] or 0) + 1
		end
	end
end
local parts = {}
for k, v in byGui do table.insert(parts, k .. " " .. v) end
table.sort(parts)
-- of the 70, how many draw a visible background (a border only draws with one)?
local visibleBg = 0
for _, gui in SG:GetChildren() do
	for _, d in gui:GetDescendants() do
		if d:IsA("GuiObject") and d.BorderSizePixel ~= 0 and d.BackgroundTransparency < 1 then visibleBg += 1 end
	end
end
return string.format("BorderSizePixel ~= 0: %d in scope%s; %d outside it; by ScreenGui: %s; with a visible background (so the border can draw): %d", #inScope, if #inScope > 0 then " (" .. table.concat(inScope, "; ") .. ")" else "", outScope, table.concat(parts, ", "), visibleBg)

-- ==== 17-18: is Studio drawing? (the capture timed out three times) ====
-- returned: in 1.5 s: RenderStepped 0, Heartbeat 90; ViewportSize 2554, 1153   (Studio was covered: the known case; fronted with world/d4-93-front-studio.ps1, which printed "previous foreground window handle: 5114262")
local RunService = game:GetService("RunService")
local frames, beats = 0, 0
local c1 = RunService.RenderStepped:Connect(function() frames += 1 end)
local c2 = RunService.Heartbeat:Connect(function() beats += 1 end)
task.wait(1.5)
c1:Disconnect()
c2:Disconnect()
return string.format("in 1.5 s: RenderStepped %d, Heartbeat %d; ViewportSize %s", frames, beats, tostring(workspace.CurrentCamera.ViewportSize))
-- returned: RenderStepped in 1.5 s: 68   (after the fronting; the window that was in front was put back with -BackTo 5114262 at the end)
local RunService = game:GetService("RunService")
local frames = 0
local c1 = RunService.RenderStepped:Connect(function() frames += 1 end)
task.wait(1.5)
c1:Disconnect()
return string.format("RenderStepped in 1.5 s: %d", frames)

-- ==== 19-27: the capture helpers of v2-d4-56 (clones of the REAL SurfaceGuis, sample words on the clones only) ====
-- returned: sabuiltin_Assistant...: ZZ_UiDesigner117 is not a valid member of CoreGui   (harmless: the root had been removed; nothing else ran)
game:GetService("CoreGui").ZZ_UiDesigner117:ClearAllChildren()
local a = _G.UiShowSign(1, "Partydude896's Prize Pumpkin", "Tended 34 days · Champion")
local b = _G.UiCamera("close", 1)
return a .. " | " .. b
-- returned: Bed1 sign: "Partydude896's Prize Pumpkin" / "Tended 34 days · Champion" | camera close at 108, 5.2, -150.5
local a = _G.UiShowSign(1, "Partydude896's Prize Pumpkin", "Tended 34 days · Champion")
local b = _G.UiCamera("close", 1)
return a .. " | " .. b
-- returned: Bed1 sign: "Sophisticated_Gardener's Prize Pumpkin" / "Tended 37 days · Champion" | camera walk at 108, 8.74, -159.07
local a = _G.UiShowSign(1, "Sophisticated_Gardener's Prize Pumpkin", "Tended 37 days · Champion")
local b = _G.UiCamera("walk", 1)
return a .. " | " .. b
-- returned: camera 108, 8.74, -159.07 FOV 70.0; Heartbeat alive; ZZ clone count 1
task.wait(3)
local cam = workspace.CurrentCamera
return string.format("camera %s FOV %.1f; Heartbeat alive; ZZ clone count %d", tostring(cam.CFrame.Position), cam.FieldOfView, #game:GetService("CoreGui").ZZ_UiDesigner117:GetChildren())
-- returned: both boards filled | camera at 77.7, 7.67, -106   (the camera stood behind the lantern string's posts: not a real view)
_G.UiClearShow()
local a = _G.UiShowBoards(
	{ "1. 1,284 lbs · SunnyGrower", "2. 1,102 lbs · Fernleaf", "3. 980 lbs · OakAndAcorn", "4. 776 lbs · HarvestHal", "5. 731 lbs · Sophisticated_Garden" },
	{ "1. 36,260 lbs · SunnyGrower", "2. 31,880 lbs · MossyBoots", "3. 1,520 lbs · Fernleaf", "4. 470 lbs · Partydude896", "Your pumpkin could be here" })
local cam = workspace.CurrentCamera
cam.CFrame = CFrame.lookAt(Vector3.new(77.7, 7.67, -106), Vector3.new(99, 6.5, -106))
cam.FieldOfView = 70
return a .. " | camera at " .. tostring(cam.CFrame.Position)
-- returned: camera at 86.8, 7.4, -106
local cam = workspace.CurrentCamera
cam.CFrame = CFrame.lookAt(Vector3.new(86.8, 7.4, -106), Vector3.new(99, 6.3, -106))
cam.FieldOfView = 70
return "camera at " .. tostring(cam.CFrame.Position)
-- returned: arch sign filled | camera at 90, 8.6, -41
_G.UiClearShow()
local a = _G.UiShowArch()
local cam = workspace.CurrentCamera
cam.CFrame = CFrame.lookAt(Vector3.new(90, 8.6, -41), Vector3.new(90, 11, -59))
cam.FieldOfView = 70
return a .. " | camera at " .. tostring(cam.CFrame.Position)

-- ==== 28 (last): cleanup ====
-- returned: cleaned up: rig removed, camera restored | extra CoreGui frames removed: none | CoreGui ZZ_ left: none | _G Ui* left: none | camera 108, 5.5, -145.4 FOV 70 | stray instances named UiDesigner / ZZ_ in Workspace or StarterGui: none
local CoreGui = game:GetService("CoreGui")
local out = {}
-- restore the camera (the rig kept the pose it found), then remove every clone and helper
if _G.UiClearShow then _G.UiClearShow() end
local msg = if _G.UiCapCleanup then _G.UiCapCleanup() else "no capture rig installed"
table.insert(out, msg)
local removed = {}
for _, c in CoreGui:GetChildren() do
	if string.sub(c.Name, 1, 16) == "ZZ_UiDesigner117" then
		table.insert(removed, c.Name)
		c:Destroy()
	end
end
for _, key in { "UiInv", "UiBaseline", "UiShowSign", "UiShowBoards", "UiShowArch", "UiClearShow", "UiSheet", "UiSheetClear", "UiCap", "UiCamera", "UiCapCleanup", "UiDesignerView" } do
	_G[key] = nil
end
local leftoverG = {}
for k in _G do
	if type(k) == "string" and string.sub(k, 1, 2) == "Ui" then table.insert(leftoverG, k) end
end
local leftoverZ = {}
for _, c in CoreGui:GetChildren() do
	if string.sub(c.Name, 1, 3) == "ZZ_" then table.insert(leftoverZ, c.Name) end
end
local cam = workspace.CurrentCamera
table.insert(out, "extra CoreGui frames removed: " .. (if #removed == 0 then "none" else table.concat(removed, ", ")))
table.insert(out, string.format("CoreGui ZZ_ left: %s | _G Ui* left: %s | camera %s FOV %.0f", if #leftoverZ == 0 then "none" else table.concat(leftoverZ, ", "), if #leftoverG == 0 then "none" else table.concat(leftoverG, ", "), tostring(cam.CFrame.Position), cam.FieldOfView))
-- nothing of mine should remain in the place: no Dev/clone/probe instances under Workspace or StarterGui from this run
local stray = {}
for _, root in { workspace, game:GetService("StarterGui") } do
	for _, d in root:GetDescendants() do
		if string.find(d.Name, "UiDesigner", 1, true) or string.find(d.Name, "ZZ_", 1, true) then table.insert(stray, d:GetFullName()) end
	end
end
table.insert(out, "stray instances named UiDesigner / ZZ_ in Workspace or StarterGui: " .. (if #stray == 0 then "none" else table.concat(stray, ", ")))
return table.concat(out, "\n")
