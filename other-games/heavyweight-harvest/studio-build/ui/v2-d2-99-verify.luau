-- Giant Pumpkin v2 Drop 2: read-only check of the experience-designer build (execute_luau, Edit). Every architecture-v2-drop2
-- C4/C5 Name by its exact direct-child path, its class, its ship state (hidden or disabled where it must be, runtime text
-- empty, dynamic pictures empty), sibling-name uniqueness, then the ui-designer step 8 static rules (duplicate modifiers,
-- 14 px floor, TextBox, U+2715) over every touched tree. Expected on 2026-10-12: "checked 282 | missing 0 | wrong 0 |
-- not empty 0 | dupes 0" and "static issues 0"; since the clarity pass (2026-10-13, replay file 10, the marker's Caption)
-- "checked 288" with the rest unchanged. Writes nothing.
local missing, wrong, notEmpty, dupes, checked = {}, {}, {}, {}, 0
local function at(path)
	local cur: Instance? = game
	for part in string.gmatch(path, "[^%.]+") do
		if cur == game then
			cur = game:GetService(part)
		else
			cur = cur and cur:FindFirstChild(part)
		end
	end
	return cur
end
local function need(path, class, rule)
	checked += 1
	local inst = at(path)
	if not inst then table.insert(missing, path) return nil end
	if class and not inst:IsA(class) then table.insert(wrong, path .. " is " .. inst.ClassName) end
	if rule == "hidden" and inst:IsA("GuiObject") and inst.Visible then table.insert(wrong, path .. " should ship hidden") end
	if rule == "disabled" and (inst :: any).Enabled then table.insert(wrong, path .. " should ship disabled") end
	if (inst:IsA("TextLabel") or inst:IsA("TextButton")) and rule ~= "static" and (inst :: any).Text ~= "" then table.insert(notEmpty, path .. " = " .. (inst :: any).Text) end
	if inst:IsA("ImageLabel") and rule == "dynamic" and (inst :: any).Image ~= "" then table.insert(notEmpty, path .. " image " .. (inst :: any).Image) end
	local same = 0
	for _, c in (inst.Parent :: Instance):GetChildren() do
		if c.Name == inst.Name then same += 1 end
	end
	if same > 1 then table.insert(dupes, path) end
	return inst
end
local function medal(base, hidden)
	need(base, "Frame", if hidden then "hidden" else nil)
	need(base .. ".Disc", "Frame")
	need(base .. ".PlaceLabel", "TextLabel")
end
local H = "StarterGui.HudGui."
local m = need(H .. "RoundMarker", "ImageButton", "hidden")
if m then
	for _, a in { "LanternsLit", "MarkerPlace" } do if m:GetAttribute(a) == nil then table.insert(wrong, "RoundMarker attr " .. a .. " missing") end end
end
need(H .. "RoundMarker.Bell", "ImageLabel", "static")
medal(H .. "RoundMarker.Medal", true)
need(H .. "RoundMarker.EntryIcon", "ImageLabel", "hidden")
for n = 1, 5 do need(H .. "RoundMarker.Lanterns.Lantern" .. n, "Frame") end
need(H .. "RoundMarker.Glow", "Frame", "hidden")
need(H .. "RoundMarker.PopScale", "UIScale")
need(H .. "GoalChip.Progress.Ghost", "Frame", "hidden")
need(H .. "GoalChip.Progress.Flag", "Frame", "hidden")
local M = "StarterGui.MomentGui.ContestCard"
local c = need(M, "Frame", "hidden")
if c then for _, a in { "CardKind", "CardCount" } do if c:GetAttribute(a) == nil then table.insert(wrong, "ContestCard attr " .. a .. " missing") end end end
need(M .. ".Rosette", "ImageLabel", "dynamic")
need(M .. ".TitleLabel", "TextLabel")
need(M .. ".DetailLabel", "TextLabel")
need(M .. ".PopScale", "UIScale")
need(M .. ".MiniPodium", "Frame", "hidden")
for n = 1, 3 do
	local p = M .. ".MiniPodium.Place" .. n
	need(p .. ".Portrait", "ImageLabel", "dynamic"); medal(p .. ".Medal"); need(p .. ".NameLabel", "TextLabel"); need(p .. ".LbsLabel", "TextLabel")
end
local U = "ReplicatedStorage.Assets.Ui."
need(U .. "PlaceTag", "BillboardGui")
medal(U .. "PlaceTag.Medal", true)
need(U .. "PlaceTag.EntryIcon", "ImageLabel", "hidden")
need(U .. "PlaceTag.TagLabel", "TextLabel")
need(U .. "PlaceTag.PopScale", "UIScale")
medal(U .. "WeighStamp.Medal", true)
medal("ServerStorage.Templates.Pumpkin.Body.WeightTag.Paper.Details.PlaceMedal", true)
local S = "StarterGui.SatchelGui.Satchel."
need(S .. "Tabs.RibbonsTab", "GuiButton")
need(S .. "Tabs.RibbonsTab.Dot", "Frame", "hidden")
need(S .. "Tabs.RibbonsTab.Label", "TextLabel", "static")
local R = S .. "Pages.RibbonsPage"
need(R, "Frame", "hidden")
need(R .. ".BestTitle", "TextLabel", "static"); need(R .. ".ContestTitle", "TextLabel", "static")
for _, id in { "white", "green", "red", "blue", "purple", "gold" } do
	local b = R .. ".Ladder.Ribbon_" .. id
	need(b .. ".Picture", "ImageLabel"); need(b .. ".LbsLabel", "TextLabel"); need(b .. ".CountLabel", "TextLabel"); need(b .. ".NextOutline", "Frame", "hidden")
end
for _, n in { "First", "Second", "Third", "Entry" } do need(R .. ".Rosettes." .. n .. ".Picture", "ImageLabel"); need(R .. ".Rosettes." .. n .. ".CountLabel", "TextLabel") end
need(R .. ".Heaviest.Portrait", "ImageLabel", "dynamic"); need(R .. ".Heaviest.HeaviestLabel", "TextLabel")
need(S .. "Pages.IndexPage.LooksNote", "TextLabel")
local T = "StarterGui.StallGui.Stall.Cards.RowTemplate."
for n = 1, 6 do need(T .. "StockDots.Dot" .. n, "Frame") end
need(T .. "StockLeft", "TextLabel")
need("StarterGui.ActionGui.Bubble.Buttons.WaterButton.GainLabel", "TextLabel", "hidden")
local P = "Workspace.Map.Hub.Podium."
for n = 1, 3 do
	local g = P .. "Plate" .. n .. ".PlateGui"
	need(g, "SurfaceGui"); need(g .. ".Face", "Frame"); medal(g .. ".Medal"); need(g .. ".SunHat", "Frame", "hidden"); need(g .. ".NameLabel", "TextLabel"); need(g .. ".LbsLabel", "TextLabel")
end
need(P .. "TitleBoard.TitleGui.TitleLabel", "TextLabel")
for n = 1, 6 do
	for _, face in { "RailFront", "RailBack" } do
		local g = "Workspace.Map.Patches.Patch" .. n .. ".Gate.RibbonRail.RailBoard." .. face
		need(g, "SurfaceGui", "disabled")
		for _, it in { "Ribbon", "First", "Second", "Third" } do
			need(g .. ".Items." .. it .. ".Picture", "ImageLabel", "dynamic"); need(g .. ".Items." .. it .. ".CountLabel", "TextLabel"); need(g .. ".Items." .. it .. ".PopScale", "UIScale")
		end
	end
end
-- clarity pass (reports/v2/66): the marker's first-time caption
local cap = need(H .. "RoundMarker.Caption", "Frame", "hidden")
if cap and cap:GetAttribute("CaptionKind") ~= "" then table.insert(wrong, "Caption attr CaptionKind should ship empty") end
need(H .. "RoundMarker.Caption.PopScale", "UIScale")
need(H .. "RoundMarker.Caption.Cord", "Frame")
need(H .. "RoundMarker.Caption.Shadow", "Frame")
need(H .. "RoundMarker.Caption.Face", "Frame")
need(H .. "RoundMarker.Caption.Face.CaptionLabel", "TextLabel")
-- static rules over every touched tree
local roots = {}
for _, g in game.StarterGui:GetChildren() do table.insert(roots, g) end
table.insert(roots, game.ReplicatedStorage.Assets.Ui)
table.insert(roots, game.ServerStorage.Templates.Pumpkin.Body.WeightTag)
for n = 1, 3 do table.insert(roots, workspace.Map.Hub.Podium["Plate" .. n].PlateGui) end
table.insert(roots, workspace.Map.Hub.Podium.TitleBoard.TitleGui)
for n = 1, 6 do
	local b = workspace.Map.Patches["Patch" .. n].Gate.RibbonRail.RailBoard
	table.insert(roots, b.RailFront); table.insert(roots, b.RailBack)
end
local issues = {}
for _, root in roots do
	for _, o in root:GetDescendants() do
		if o:IsA("TextBox") then table.insert(issues, "TEXTBOX " .. o:GetFullName()) end
		if o:IsA("GuiObject") then
			local counts = {}
			for _, ch in o:GetChildren() do if ch:IsA("UIBase") then counts[ch.ClassName] = (counts[ch.ClassName] or 0) + 1 end end
			for cls, n in counts do if n > 1 then table.insert(issues, "DUPLICATE " .. cls .. " " .. o:GetFullName()) end end
			if o:IsA("TextLabel") or o:IsA("TextButton") then
				local mt = o:FindFirstChildOfClass("UITextSizeConstraint")
				local eff = if o.TextScaled then (mt and mt.MinTextSize or 0) else o.TextSize
				if eff < 14 and not (o:IsA("TextButton") and o.Text == "") then table.insert(issues, "SMALL " .. eff .. " " .. o:GetFullName()) end
				if string.find(o.Text, "\u{2715}", 1, true) then table.insert(issues, "U+2715 " .. o:GetFullName()) end
			end
			if o:IsA("GuiButton") then
				local ms = o:FindFirstChildOfClass("UISizeConstraint")
				if not (ms and ms.MinSize.Y >= 44 and ms.MinSize.X >= 44) then table.insert(issues, "NO 44 MIN " .. o:GetFullName()) end
			end
		end
	end
end
local w = game.StarterGui.MomentGui.WeighIn
return string.format("checked %d | missing %d %s | wrong %d %s | not empty %d %s | dupes %d %s | banners X %.3f/%.3f | static issues %d %s",
	checked, #missing, table.concat(missing, ", "), #wrong, table.concat(wrong, ", "), #notEmpty, table.concat(notEmpty, ", "), #dupes, table.concat(dupes, ", "),
	w.RibbonBanner.Size.X.Scale, w.CardBanner.Size.X.Scale, #issues, table.concat(issues, "; "))
