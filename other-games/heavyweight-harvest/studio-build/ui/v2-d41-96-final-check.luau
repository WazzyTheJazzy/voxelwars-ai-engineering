assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- Giant Pumpkin v2 Drop 4.1, ui-designer finisher (2026-10-16), chunk 96: the last check, and the baseline's removal.
-- 1. BASELINE DIFF: each of the five roots' UiDesignerBaseline (chunk 51) against the live tree. A rename, a reparent, a new or
--    deleted GuiObject, or a changed ClassName, Visible, Active, Text, ZIndex, LayoutOrder, AnchorPoint, ClipsDescendants, Image or
--    Selectable, or a changed root property (Enabled, ResetOnSpawn, DisplayOrder, ScreenInsets, IgnoreGuiInset, MaxDistance,
--    AlwaysOnTop, PixelsPerStud, ZOffset, Face, ...), is a line.
-- 2. THE RULES: one modifier per type per element, no default font, no TextBox, no TextScaled in the ReplicatedFirst guis and the
--    world templates (A6), fixed text 14 px or more, no invisible text, no CollectionService tag, no script of any kind under the
--    roots (the one LocalScript in ReplicatedFirst is the scripter's LoadingScreen), no preview copy in StarterGui or CoreGui.
-- 3. Only if sections 1 and 2 are clean: the UiDesignerBaseline attribute is removed from the five roots (REMOVE below).
local REMOVE = true
local HttpService = game:GetService("HttpService")
local CollectionService = game:GetService("CollectionService")
local CoreGui = game:GetService("CoreGui")
local StarterGui = game:GetService("StarterGui")
local RF = game:GetService("ReplicatedFirst")
local RS = game:GetService("ReplicatedStorage")
local ui = RS:FindFirstChild("Assets") and RS.Assets:FindFirstChild("Ui")
if ui == nil then
	return "MISSING: ReplicatedStorage.Assets.Ui"
end
local TARGETS: { { any } } = { { RF, "LoadingBackdrop" }, { RF, "LoadingGui" }, { ui, "FolkBadge" }, { ui, "FolkSay" }, { ui, "GrowerSign" } }
local function rootProps(root: Instance): string
	if root:IsA("ScreenGui") then
		return string.format("ScreenGui Enabled=%s ResetOnSpawn=%s DisplayOrder=%d ScreenInsets=%s IgnoreGuiInset=%s ZIndexBehavior=%s", tostring(root.Enabled), tostring(root.ResetOnSpawn), root.DisplayOrder, root.ScreenInsets.Name, tostring(root.IgnoreGuiInset), root.ZIndexBehavior.Name)
	elseif root:IsA("BillboardGui") then
		return string.format("BillboardGui Enabled=%s Size=%s SizeOffset=%s StudsOffset=%s MaxDistance=%g AlwaysOnTop=%s LightInfluence=%g Active=%s ResetOnSpawn=%s", tostring(root.Enabled), tostring(root.Size), tostring(root.SizeOffset), tostring(root.StudsOffset), root.MaxDistance, tostring(root.AlwaysOnTop), root.LightInfluence, tostring(root.Active), tostring(root.ResetOnSpawn))
	elseif root:IsA("SurfaceGui") then
		return string.format("SurfaceGui Enabled=%s Face=%s SizingMode=%s PixelsPerStud=%g CanvasSize=%s ZOffset=%d LightInfluence=%g Brightness=%g AlwaysOnTop=%s MaxDistance=%g ClipsDescendants=%s ResetOnSpawn=%s", tostring(root.Enabled), root.Face.Name, root.SizingMode.Name, root.PixelsPerStud, tostring(root.CanvasSize), root.ZOffset, root.LightInfluence, root.Brightness, tostring(root.AlwaysOnTop), root.MaxDistance, tostring(root.ClipsDescendants), tostring(root.ResetOnSpawn))
	end
	return root.ClassName
end
local FIELDS = { "ClassName", "Visible", "Active", "Text", "ZIndex", "LayoutOrder", "AnchorPoint", "ClipsDescendants", "Image", "Selectable" }
local out: { string } = {}
local diffs, ruleProblems = 0, 0
local guiObjects, textLabels, modifiers = 0, 0, 0
local function diff(text: string)
	diffs += 1
	table.insert(out, "  DIFF " .. text)
end
local function rule(ok: boolean, text: string)
	if not ok then
		ruleProblems += 1
		table.insert(out, "  RULE " .. text)
	end
end
local roots: { Instance } = {}
for _, target in TARGETS do
	local parent, name = target[1], target[2]
	local root = parent:FindFirstChild(name)
	if root == nil then
		diff("MISSING root " .. name)
		continue
	end
	table.insert(roots, root)
	local json = root:GetAttribute("UiDesignerBaseline")
	if typeof(json) ~= "string" then
		diff(root:GetFullName() .. " has no UiDesignerBaseline (already removed?)")
		continue
	end
	local base = HttpService:JSONDecode(json)
	local seen: { [string]: boolean } = {}
	local count = 0
	for _, d in root:GetDescendants() do
		if d:IsA("GuiObject") then
			count += 1
			guiObjects += 1
			local key = d:GetFullName()
			seen[key] = true
			local b = base[key]
			if b == nil then
				diff("NEW GuiObject " .. key)
			else
				local isText = d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox")
				local isImage = d:IsA("ImageLabel") or d:IsA("ImageButton")
				local now = {
					d.ClassName,
					d.Visible,
					d.Active,
					if isText then (d :: TextLabel).Text else "",
					d.ZIndex,
					d.LayoutOrder,
					string.format("%g,%g", d.AnchorPoint.X, d.AnchorPoint.Y),
					d.ClipsDescendants,
					if isImage then (d :: ImageLabel).Image else "",
					d.Selectable,
				}
				for i, field in FIELDS do
					if b[i] ~= now[i] then
						diff(string.format("%s %s: %s -> %s", key, field, tostring(b[i]), tostring(now[i])))
					end
				end
			end
		end
	end
	for key in base do
		if string.sub(key, 1, 2) ~= "__" and not seen[key] then
			diff("MISSING GuiObject " .. key)
		end
	end
	if base.__count ~= count then
		diff(string.format("%s GuiObject count %s -> %d", root.Name, tostring(base.__count), count))
	end
	if base.__props ~= rootProps(root) then
		diff(string.format("%s root properties: %s -> %s", root.Name, tostring(base.__props), rootProps(root)))
	end
	if base.__enabled ~= (root :: any).Enabled then
		diff(root.Name .. " Enabled changed")
	end
end
-- the rules
for _, root in roots do
	local a6 = true -- the ReplicatedFirst guis and the world templates: fixed TextSize (A6)
	for _, d in root:GetDescendants() do
		if d:IsA("TextBox") then
			rule(false, "TextBox " .. d:GetFullName())
		end
		if d:IsA("LuaSourceContainer") then
			rule(false, "script under a UI root: " .. d:GetFullName())
		end
		if d:IsA("GuiObject") or d:IsA("UIBase") then
			if #CollectionService:GetTags(d) > 0 then
				rule(false, "tag on " .. d:GetFullName())
			end
		end
		if d:IsA("UIComponent") then
			modifiers += 1
		end
		if d:IsA("TextLabel") or d:IsA("TextButton") then
			textLabels += 1
			local t = d :: TextLabel
			rule(t.Font ~= Enum.Font.SourceSans and t.Font ~= Enum.Font.Legacy, "default font " .. d:GetFullName())
			if a6 then
				rule(not t.TextScaled, "TextScaled " .. d:GetFullName())
				rule(t.TextSize >= 14, string.format("text under 14 px: %s (%d)", d:GetFullName(), t.TextSize))
			end
			rule(t.TextTransparency < 1, "invisible text " .. d:GetFullName())
		end
		if d:IsA("GuiObject") or d:IsA("LayerCollector") then
			local counts: { [string]: number } = {}
			for _, c in d:GetChildren() do
				if c:IsA("UIComponent") and not c:IsA("GuiObject") then
					counts[c.ClassName] = (counts[c.ClassName] or 0) + 1
				end
			end
			for cls, n in counts do
				rule(n <= 1, string.format("%d x %s on %s", n, cls, d:GetFullName()))
			end
		end
	end
end
rule(#RF:GetDescendants() > 0 and #(function()
	local scripts = {}
	for _, d in RF:GetDescendants() do
		if d:IsA("LuaSourceContainer") then
			table.insert(scripts, d.Name)
		end
	end
	return scripts
end)() == 1, "ReplicatedFirst holds exactly one script (LoadingScreen)")
rule(RF:FindFirstChild("LoadingScreen") ~= nil and RF.LoadingScreen:IsA("LocalScript"), "ReplicatedFirst.LoadingScreen is still the one LocalScript")
for _, c in StarterGui:GetChildren() do
	rule(not string.find(c.Name, "^ZZ_") and c.Name ~= "LoadingGui" and c.Name ~= "LoadingBackdrop", "StarterGui holds a preview copy: " .. c.Name)
end
for _, c in CoreGui:GetChildren() do
	rule(not string.find(c.Name, "^ZZ_D41"), "CoreGui holds a rig: " .. c.Name)
end
local removed = 0
if diffs == 0 and ruleProblems == 0 and REMOVE then
	for _, root in roots do
		root:SetAttribute("UiDesignerBaseline", nil)
		if root:GetAttribute("UiDesignerBaseline") == nil then
			removed += 1
		end
	end
end
table.insert(out, 1, string.format("v2-d41-96-final-check: %d GuiObjects compared in %d roots, %d diff(s), %d rule problem(s); %d text labels, %d modifiers; baseline attributes removed: %d of %d", guiObjects, #roots, diffs, ruleProblems, textLabels, modifiers, removed, #roots))
return table.concat(out, "\n")
