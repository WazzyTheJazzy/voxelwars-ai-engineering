-- Giant Pumpkin v2 Drop 4: read-only check of the experience-designer build, version b (after files 14-16: Faces moved up, the polish,
-- the face ring renamed PickedRing), adding a Name-collision check: in every new or changed tree, parent[child.Name] must return
-- the child itself, never a property or method of the parent (the "Selected" lesson). Every UI Brief Name (and each
-- added Name the handoff names) at its exact direct-child path, its class, its ship state (hidden where it must be, runtime text
-- empty, static words as shipped, dynamic pictures empty with a PortraitKey, static pictures equal to Config.Portraits by their
-- PortraitKey), sibling-name uniqueness, the hooks' first values, then the ui-designer step 8 static rules (duplicate modifiers,
-- 14 px floor on screen text, fixed TextSize on world text, no default font, no TextBox anywhere in StarterGui, no U+2715) over
-- every new or changed tree, and that no new world GUI carries a bookkeeping attribute. Writes nothing.
local SG = game:GetService("StarterGui")
local RS = game:GetService("ReplicatedStorage")
local missing, wrong, notEmpty, dupes, static = {}, {}, {}, {}, {}
local checked = 0
local src = RS.Shared.Config.Portraits.Source
local function idOf(key: string): string?
	local family, a, b = string.match(key, "^(%a+)%.([%w_]+)%.?([%w_]*)$")
	if family == "Items" then
		return string.match(src, "\n%s*" .. a .. " = (%d+)")
	end
	local s = string.find(src, "\n%s*" .. a .. " = {")
	return if s then string.match(src, b .. " = (%d+)", s) else nil
end
local function at(path: string): Instance?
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
local function need(path: string, class: string, rule: string?): Instance?
	checked += 1
	local inst = at(path)
	if not inst then
		table.insert(missing, path)
		return nil
	end
	if not inst:IsA(class) then table.insert(wrong, path .. " is " .. inst.ClassName) end
	local r = rule or ""
	if string.find(r, "hidden", 1, true) and inst:IsA("GuiObject") and inst.Visible then table.insert(wrong, path .. " should ship hidden") end
	if string.find(r, "shown", 1, true) and inst:IsA("GuiObject") and not inst.Visible then table.insert(wrong, path .. " should ship shown") end
	local staticText = string.match(r, "static:(.+)$")
	if inst:IsA("TextLabel") then
		if staticText then
			if (inst :: TextLabel).Text ~= staticText then table.insert(wrong, path .. " text " .. (inst :: TextLabel).Text .. " should be " .. staticText) end
		elseif (inst :: TextLabel).Text ~= "" then
			table.insert(notEmpty, path .. " = " .. (inst :: TextLabel).Text)
		end
	end
	if inst:IsA("ImageLabel") then
		local key = inst:GetAttribute("PortraitKey")
		if typeof(key) ~= "string" or key == "" then
			table.insert(wrong, path .. " has no PortraitKey")
		elseif string.find(r, "dynamic", 1, true) then
			if (inst :: ImageLabel).Image ~= "" then table.insert(notEmpty, path .. " image " .. (inst :: ImageLabel).Image) end
			if not idOf(key) then table.insert(wrong, path .. " PortraitKey " .. key .. " is not in Config.Portraits") end
		else
			local id = idOf(key)
			if not id or (inst :: ImageLabel).Image ~= "rbxassetid://" .. id then
				table.insert(wrong, path .. " image " .. (inst :: ImageLabel).Image .. " is not Portraits " .. key .. " (" .. tostring(id) .. ")")
			end
		end
	end
	local same = 0
	for _, c in (inst.Parent :: Instance):GetChildren() do
		if c.Name == inst.Name then same += 1 end
	end
	if same > 1 then table.insert(dupes, path) end
	return inst
end
local function attr(inst: Instance?, name: string, value: any)
	if inst and inst:GetAttribute(name) ~= value then
		table.insert(wrong, inst:GetFullName() .. " attribute " .. name .. " = " .. tostring(inst:GetAttribute(name)) .. ", expected " .. tostring(value))
	end
end

-- HudGui
local H = "StarterGui.HudGui."
local chip = need(H .. "EventChip", "ImageButton", "hidden")
attr(chip, "UiSkipAnim", true)
attr(chip, "EventKind", "")
attr(chip, "LeftSeconds", 0)
need(H .. "EventChip.Icon", "ImageLabel", "dynamic")
need(H .. "EventChip.NameLabel", "TextLabel")
need(H .. "EventChip.TimeLabel", "TextLabel")
need(H .. "EventChip.PopScale", "UIScale")
need(H .. "EventChip.Accent", "Frame")
local caption = need(H .. "RoundMarker.Caption", "Frame", "hidden")
if caption and (caption :: Frame).Size ~= UDim2.new(1.4, 16, 0.66, 0) then table.insert(wrong, "Caption size " .. tostring((caption :: Frame).Size)) end
need(H .. "RoundMarker.Caption.Face.CaptionLabel", "TextLabel")
-- ActionGui
local B = "StarterGui.ActionGui.Bubble.Buttons."
need(B .. "TendButton", "ImageButton", "hidden")
need(B .. "TendButton.Portrait", "ImageLabel")
need(B .. "TendButton.Glow", "Frame", "hidden")
need(B .. "TendButton.StatusLabel", "TextLabel")
need(B .. "TendButton.KeyHint", "TextLabel", "hidden static:E")
need(B .. "TendButton.Label", "TextLabel")
need(B .. "TendButton.Disc", "Frame")
need(B .. "FaceButton", "ImageButton", "hidden")
need(B .. "FaceButton.Portrait", "ImageLabel", "dynamic")
need(B .. "FaceButton.KeyHint", "TextLabel", "hidden static:F")
need(B .. "FaceButton.Label", "TextLabel")
-- MomentGui
local M = "StarterGui.MomentGui.PrizeBanner"
local banner = need(M, "Frame", "hidden")
attr(banner, "BannerKind", "")
need(M .. ".Portrait", "ImageLabel", "dynamic")
need(M .. ".TitleLabel", "TextLabel")
need(M .. ".DetailLabel", "TextLabel")
need(M .. ".PopScale", "UIScale")
-- SeasonGui
local seasonGui = need("StarterGui.SeasonGui", "ScreenGui")
if seasonGui then
	local g = seasonGui :: ScreenGui
	if g.DisplayOrder ~= 30 or g.ResetOnSpawn ~= false or g.IgnoreGuiInset ~= false or g.ScreenInsets ~= Enum.ScreenInsets.CoreUISafeInsets then
		table.insert(wrong, "SeasonGui properties (DisplayOrder 30, ResetOnSpawn false, IgnoreGuiInset false, CoreUISafeInsets)")
	end
end
local F = "StarterGui.SeasonGui.FacePicker"
need(F, "Frame", "hidden")
need(F .. ".Title", "TextLabel", "static:Pick a lantern face")
need(F .. ".CloseButton", "ImageButton")
need(F .. ".PopScale", "UIScale")
need(F .. ".Faces", "Frame")
for k, id in { "smile", "wink", "stars", "kitty", "wow", "sleepy" } do
	local face = need(F .. ".Faces.Face" .. k, "ImageButton")
	attr(face, "FaceIndex", k)
	local p = need(F .. ".Faces.Face" .. k .. ".Portrait", "ImageLabel")
	attr(p, "PortraitKey", "Items.Face_" .. id)
	need(F .. ".Faces.Face" .. k .. ".PickedRing", "Frame", "hidden")
end
-- SatchelGui: the six tabs and the Season page
local T = "StarterGui.SatchelGui.Satchel.Tabs."
for order, name in { "SeedsTab", "IndexTab", "SeasonTab", "TreatsTab", "GiftTab", "RibbonsTab" } do
	local tab = need(T .. name, "TextButton")
	if tab and (tab :: TextButton).LayoutOrder ~= order then table.insert(wrong, name .. " LayoutOrder " .. (tab :: TextButton).LayoutOrder .. ", expected " .. order) end
end
need(T .. "SeasonTab.Dot", "Frame", "hidden")
need(T .. "SeasonTab.Icon", "ImageLabel")
need(T .. "SeasonTab.Label", "TextLabel", "shown static:Season")
need(T .. "GiftTab.Label", "TextLabel", "hidden static:Gift")
need(T .. "RibbonsTab.Label", "TextLabel", "hidden static:Ribbons")
local P = "StarterGui.SatchelGui.Satchel.Pages.SeasonPage"
need(P, "ScrollingFrame", "hidden")
need(P .. ".Header.TitleLabel", "TextLabel")
need(P .. ".Header.FinaleLabel", "TextLabel")
need(P .. ".Header.DaysLeftLabel", "TextLabel", "hidden")
need(P .. ".ResultCard", "Frame", "hidden")
need(P .. ".ResultCard.Picture", "ImageLabel", "dynamic")
need(P .. ".ResultCard.ResultLabel", "TextLabel")
need(P .. ".PrizeCard.Portrait", "ImageLabel")
for _, n in { "WeightLabel", "DaysLabel", "NextMedalLabel", "StatusLabel" } do need(P .. ".PrizeCard." .. n, "TextLabel") end
need(P .. ".PrizeCard.ShowMeButton", "ImageButton", "hidden")
need(P .. ".PrizeCard.ShowMeButton.Label", "TextLabel", "static:Show me")
for _, tier in { "Bronze", "Silver", "Gold", "Champion" } do
	need(P .. ".Medals." .. tier .. ".Picture", "ImageLabel")
	need(P .. ".Medals." .. tier .. ".LbsLabel", "TextLabel")
	need(P .. ".Medals." .. tier .. ".Check", "Frame", "hidden")
	need(P .. ".Medals." .. tier .. ".NextOutline", "Frame", "hidden")
end
need(P .. ".Evenings.Title", "TextLabel", "static:Fair evenings")
for k = 1, 3 do
	local e = P .. ".Evenings.Evening" .. k
	need(e .. ".Icon", "ImageLabel", "dynamic")
	need(e .. ".NameLabel", "TextLabel")
	need(e .. ".LookLabel", "TextLabel")
	need(e .. ".TimeLabel", "TextLabel")
	need(e .. ".NowGlow", "Frame", "hidden")
end
need(P .. ".WeekCard.Portrait", "ImageLabel", "dynamic")
need(P .. ".WeekCard.TitleLabel", "TextLabel", "static:This week")
for _, n in { "NameLabel", "UntilLabel", "NextLabel" } do need(P .. ".WeekCard." .. n, "TextLabel") end
for _, race in { "WeekRace", "PrizeRace" } do
	need(P .. "." .. race .. ".Title", "TextLabel")
	need(P .. "." .. race .. ".YouLabel", "TextLabel")
	for k = 1, 10 do
		need(P .. "." .. race .. ".Row" .. k .. ".PopScale", "UIScale")
		for _, n in { "RankLabel", "NameLabel", "LbsLabel" } do need(P .. "." .. race .. ".Row" .. k .. "." .. n, "TextLabel") end
	end
end
need(P .. ".WeekRace.EndsLabel", "TextLabel")
need(P .. ".WeekRace.NoteLabel", "TextLabel")
-- StallGui card template
local C = "StarterGui.StallGui.Stall.Cards.RowTemplate"
need(C .. ".NewBadge", "Frame", "hidden")
need(C .. ".NewBadge.Label", "TextLabel")
need(C .. ".UntilLabel", "TextLabel", "hidden")
-- World GUIs (server-written, empty)
local W = "Workspace.Map.FestivalField."
local worldGuis = {}
local arch = need(W .. "Entrance.ArchSign.SignGui", "SurfaceGui")
need(W .. "Entrance.ArchSign.SignGui.TitleLabel", "TextLabel")
table.insert(worldGuis, arch)
for k = 1, 6 do
	local g = need(W .. "PrizeBeds.Bed" .. k .. ".BedSign.SignGui", "SurfaceGui")
	need(W .. "PrizeBeds.Bed" .. k .. ".BedSign.SignGui.OwnerLabel", "TextLabel")
	need(W .. "PrizeBeds.Bed" .. k .. ".BedSign.SignGui.DaysLabel", "TextLabel")
	table.insert(worldGuis, g)
end
for _, board in { "WeekRaceBoard", "PrizeRaceBoard" } do
	local g = need(W .. board .. ".RaceFace.RaceGui", "SurfaceGui")
	for _, n in { "Title", "Sub", "Row1", "Row2", "Row3", "Row4", "Row5" } do need(W .. board .. ".RaceFace.RaceGui." .. n, "TextLabel") end
	table.insert(worldGuis, g)
end
for _, g in worldGuis do
	if g then
		local s = g :: SurfaceGui
		if s.Face ~= Enum.NormalId.Front or s.SizingMode ~= Enum.SurfaceGuiSizingMode.PixelsPerStud then table.insert(wrong, s:GetFullName() .. " face or sizing") end
		for _, d in s:GetDescendants() do
			if next(d:GetAttributes()) ~= nil then table.insert(wrong, d:GetFullName() .. " carries an attribute") end
		end
		if next(s:GetAttributes()) ~= nil then table.insert(wrong, s:GetFullName() .. " carries an attribute") end
	end
end
-- Templates
need("ReplicatedStorage.Assets.Ui.RipeBeacon", "BillboardGui")
need("ReplicatedStorage.Assets.Ui.RipeBeacon.Portrait", "ImageLabel", "dynamic")
need("ReplicatedStorage.Assets.Ui.RipeBeacon.Tag.RipeLabel", "TextLabel")
need("ReplicatedStorage.Assets.Ui.MoonBillboard", "BillboardGui")
need("ReplicatedStorage.Assets.Ui.MoonBillboard.Moon", "ImageLabel")
local burst = need("ReplicatedStorage.Assets.Fx.TendBurst", "Attachment")
attr(burst, "BurstDefault", 24)
for _, e in { "Leaves", "Glints" } do
	local em = need("ReplicatedStorage.Assets.Fx.TendBurst." .. e, "ParticleEmitter")
	if em and (em :: ParticleEmitter).Enabled then table.insert(wrong, e .. " should ship disabled") end
	attr(em, "BurstShare", 0.5)
end
need("ReplicatedStorage.Assets.Fx.JackGlow", "Attachment")

-- Static rules ------------------------------------------------------------------------------------------------------------
local trees = {
	at("StarterGui.HudGui.EventChip"), at("StarterGui.HudGui.RoundMarker.Caption"), at(B .. "TendButton"), at(B .. "FaceButton"),
	at(M), at("StarterGui.SeasonGui"), at("StarterGui.SatchelGui.Satchel.Tabs"), at(P),
	at(C .. ".NewBadge"), at(C .. ".UntilLabel"), at("ReplicatedStorage.Assets.Ui.RipeBeacon"), at("ReplicatedStorage.Assets.Ui.MoonBillboard"),
}
local world = {}
for _, g in worldGuis do if g then table.insert(trees, g) world[g] = true end end
local texts = 0
for _, tree in trees do
	if tree then
		local isWorld = world[tree] == true or tree:IsA("BillboardGui")
		local list = tree:GetDescendants()
		table.insert(list, tree)
		for _, o in list do
			local parent = o.Parent
			if parent then
				local ok, found = pcall(function() return (parent :: any)[o.Name] end)
				if not ok or found ~= o then table.insert(static, "NAME COLLISION (parent." .. o.Name .. " is not this child): " .. o:GetFullName()) end
			end
			local counts = {}
			for _, c in o:GetChildren() do
				if c:IsA("UIBase") then counts[c.ClassName] = (counts[c.ClassName] or 0) + 1 end
			end
			for cls, n in counts do
				if n > 1 then table.insert(static, "DUPLICATE " .. cls .. ": " .. o:GetFullName()) end
			end
			if o:IsA("TextLabel") or o:IsA("TextButton") then
				texts += 1
				local t = o :: TextLabel
				local family = t.FontFace.Family
				if string.find(family, "SourceSans", 1, true) or string.find(family, "Legacy", 1, true) then
					if t.Text ~= "" or o:IsA("TextLabel") then table.insert(static, "DEFAULT FONT: " .. o:GetFullName()) end
				end
				if isWorld then
					if t.TextScaled then table.insert(static, "WORLD TEXT SCALED: " .. o:GetFullName()) end
				else
					local minText = o:FindFirstChildOfClass("UITextSizeConstraint")
					local effective = if t.TextScaled then (if minText then minText.MinTextSize else 0) else t.TextSize
					if effective < 14 and not (o:IsA("TextButton") and t.Text == "") then table.insert(static, "SMALL TEXT " .. effective .. ": " .. o:GetFullName()) end
				end
				if t.TextTransparency >= 1 then table.insert(static, "INVISIBLE TEXT: " .. o:GetFullName()) end
				if string.find(t.Text, utf8.char(0x2715), 1, true) then table.insert(static, "U+2715: " .. o:GetFullName()) end
			end
			if o:IsA("GuiObject") and not isWorld and (o:IsA("Frame") or o:IsA("GuiButton") or o:IsA("TextLabel")) and o.Size.X.Scale < 0.01 and o.Size.X.Offset > 32 then
				table.insert(static, "OFFSET SIZE: " .. o:GetFullName())
			end
		end
	end
end
local boxes = 0
for _, d in SG:GetDescendants() do
	if d:IsA("TextBox") then boxes += 1 table.insert(static, "TEXTBOX: " .. d:GetFullName()) end
end
local function list(t: { string }): string
	return if #t == 0 then "none" else table.concat(t, "; ")
end
return string.format("v2-d4-99-verify: checked %d | missing %d | wrong %d | not empty %d | dupes %d | static issues %d (texts %d, TextBoxes %d)\nmissing: %s\nwrong: %s\nnot empty: %s\ndupes: %s\nstatic: %s",
	checked, #missing, #wrong, #notEmpty, #dupes, #static, texts, boxes, list(missing), list(wrong), list(notEmpty), list(dupes), list(static))
