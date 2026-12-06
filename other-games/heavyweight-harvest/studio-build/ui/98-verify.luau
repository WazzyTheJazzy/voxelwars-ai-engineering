-- 98-verify.luau: ui-designer, cycle 1, step 4b, step 8 of the work cycle. READ-ONLY check of
-- StarterGui.GardenGui against the UiDesignerBaseline attribute stored by 02-baseline-snapshot.luau, plus
-- the mobile / readability audit (the agent spec's check chunk, extended with the ZIndex, Interactable,
-- LayoutOrder, Selectable, ClipsDescendants and AnchorPoint columns of this run's baseline).
-- Run through execute_luau, datamodel_type "Edit".
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
local HttpService = game:GetService("HttpService")
local gui = game:GetService("StarterGui"):FindFirstChild("GardenGui")
assert(gui and gui:IsA("ScreenGui"), "no StarterGui.GardenGui")
local base = HttpService:JSONDecode(gui:GetAttribute("UiDesignerBaseline") or "{}")
local out, issues = {}, {}
local function flag(tag: string, o: Instance, extra: string?)
	table.insert(issues, tag .. ": " .. o:GetFullName() .. (if extra then " " .. extra else ""))
end
local function lum(c: Color3): number
	return 0.2126 * c.R + 0.7152 * c.G + 0.0722 * c.B
end
local function djb2(s: string): number
	local h = 5381
	for i = 1, #s do
		h = (h * 33 + string.byte(s, i)) % 4294967296
	end
	return h
end

-- ScreenGui level
if base.__enabled ~= gui.Enabled then flag("ENABLED CHANGED", gui) end
if base.__displayOrder ~= gui.DisplayOrder then flag("DISPLAYORDER CHANGED", gui) end
if base.__resetOnSpawn ~= gui.ResetOnSpawn then flag("RESETONSPAWN CHANGED", gui) end
if base.__ignoreInset ~= gui.IgnoreGuiInset then flag("IGNOREINSET CHANGED", gui) end
if base.__zib ~= gui.ZIndexBehavior.Name then flag("ZINDEXBEHAVIOR CHANGED", gui) end
local anim = gui:FindFirstChild("UIAnimations")
local animCount, animHash = 0, 0
for _, o in ipairs(gui:GetDescendants()) do
	if o:IsA("LocalScript") and o.Name == "UIAnimations" then
		animCount += 1
		animHash = djb2(o.Source)
	end
end
if animCount ~= 1 then flag("UIANIMATIONS COUNT " .. animCount, gui) end
if base.__uiAnimHash ~= animHash then flag("UIANIMATIONS SOURCE CHANGED", gui) end

-- baseline diff
local seen, textBoxes, buttons, textObjects, guiObjects = {}, 0, 0, 0, 0
local anchorChanges = {}
local minTextFloor, minTouch = math.huge, math.huge
local modCounts: { [string]: number } = {}
for _, o in ipairs(gui:GetDescendants()) do
	if o:IsA("UIBase") then
		modCounts[o.ClassName] = (modCounts[o.ClassName] or 0) + 1
	end
	if o:IsA("GuiObject") then
		guiObjects += 1
		local name = o:GetFullName()
		seen[name] = true
		local b = base[name]
		local isText = o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox")
		if o:IsA("TextBox") then textBoxes += 1 end
		if not b then
			flag("NEW OBJECT", o)
		else
			if b[1] ~= o.ClassName then flag("CLASS CHANGED", o) end
			if b[2] ~= o.Visible then flag("VISIBLE CHANGED", o) end
			if b[3] ~= o.Active then flag("ACTIVE CHANGED", o) end
			if isText and b[4] ~= o.Text then flag("TEXT CHANGED", o) end
			if b[5] ~= o.ZIndex then flag("ZINDEX CHANGED", o) end
			if b[6] ~= o.Interactable then flag("INTERACTABLE CHANGED", o) end
			if b[7] ~= o.LayoutOrder then flag("LAYOUTORDER CHANGED", o) end
			if b[8] ~= o.Selectable then flag("SELECTABLE CHANGED", o) end
			if b[9] ~= o.ClipsDescendants then flag("CLIPS CHANGED", o) end
			if b[10] ~= o.AnchorPoint.X or b[11] ~= o.AnchorPoint.Y then
				table.insert(anchorChanges, o.Name)
			end
		end
		-- size units
		if (o:IsA("Frame") or o:IsA("GuiButton") or isText or o:IsA("ScrollingFrame") or o:IsA("ViewportFrame")) and (o.Size.X.Offset ~= 0 or o.Size.Y.Offset ~= 0) then
			flag("OFFSET SIZE", o, tostring(o.Size))
		end
		if o.Position.X.Offset ~= 0 or o.Position.Y.Offset ~= 0 then flag("OFFSET POSITION", o, tostring(o.Position)) end
		-- per-class duplicates
		local counts = {}
		for _, c in ipairs(o:GetChildren()) do
			if c:IsA("UIBase") then counts[c.ClassName] = (counts[c.ClassName] or 0) + 1 end
		end
		for cls, n in pairs(counts) do
			if n > 1 and cls ~= "UIListLayout" and cls ~= "UIGridLayout" then flag("DUPLICATE " .. cls, o) end
		end
		if isText then
			textObjects += 1
			if o.Font == Enum.Font.SourceSans or o.Font == Enum.Font.Legacy then flag("DEFAULT FONT", o) end
			local limit = o:FindFirstChildOfClass("UITextSizeConstraint")
			local effective = if o.TextScaled then (limit and limit.MinTextSize or 0) else o.TextSize
			minTextFloor = math.min(minTextFloor, effective)
			if effective < 14 then flag("SMALL TEXT " .. effective, o) end
			if o.TextScaled and not limit then flag("TEXTSCALED WITHOUT CONSTRAINT", o) end
			if o.TextTransparency >= 1 then flag("INVISIBLE TEXT", o) end
			local backdrop: Instance? = o
			while backdrop and backdrop:IsA("GuiObject") and backdrop.BackgroundTransparency >= 0.5 do
				backdrop = backdrop.Parent
			end
			local bgLum = if backdrop and backdrop:IsA("GuiObject") then lum(backdrop.BackgroundColor3) else nil
			if o.TextStrokeTransparency > 0.5 and not bgLum then flag("NO BACKDROP OR STROKE", o) end
			if o.TextStrokeTransparency > 0.5 and bgLum and math.abs(bgLum - lum(o.TextColor3)) < 0.4 then
				flag("LOW CONTRAST", o, string.format("(%.2f)", math.abs(bgLum - lum(o.TextColor3))))
			end
		end
		if o:IsA("GuiButton") then
			buttons += 1
			local touch = o:FindFirstChildOfClass("UISizeConstraint")
			if not (touch and touch.MinSize.X >= 44 and touch.MinSize.Y >= 44) then
				flag("SMALL TARGET", o)
			else
				minTouch = math.min(minTouch, touch.MinSize.X, touch.MinSize.Y)
			end
			-- dim math needs an opaque rest state
			if o.BackgroundTransparency ~= 0 or o.TextTransparency ~= 0 then flag("BUTTON REST TRANSPARENCY", o) end
		end
	end
end
for name in pairs(base) do
	if string.sub(name, 1, 2) ~= "__" and not seen[name] then
		table.insert(issues, "MISSING OBJECT: " .. name)
	end
end

table.insert(out, string.format("GuiObjects=%d (baseline %d) TextObjects=%d Buttons=%d TextBox=%d UIAnimations=%d", guiObjects, (function() local n = 0 for k in pairs(base) do if string.sub(k, 1, 2) ~= "__" then n += 1 end end return n end)(), textObjects, buttons, textBoxes, animCount))
local classes = {}
for cls in pairs(modCounts) do table.insert(classes, cls) end
table.sort(classes)
local parts = {}
for _, cls in ipairs(classes) do table.insert(parts, cls .. "=" .. modCounts[cls]) end
table.insert(out, "modifiers: " .. table.concat(parts, " "))
table.insert(out, string.format("min text floor=%s min touch constraint=%s", tostring(minTextFloor), tostring(minTouch)))
table.insert(out, "anchor changes: " .. (#anchorChanges > 0 and table.concat(anchorChanges, ",") or "none"))
table.insert(out, string.format("issues=%d", #issues))
for _, i in ipairs(issues) do table.insert(out, i) end
return table.concat(out, "\n")
