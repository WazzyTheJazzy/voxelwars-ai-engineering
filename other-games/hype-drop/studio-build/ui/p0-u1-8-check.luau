assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 0, ui-designer cycle 1, chunk 8: the mobile-safety and baseline check (read only).
-- For TapGui, DropGui and YouTag: (1) compares the live tree with the baseline stored by chunk 1
-- (ClassName, Visible, Active, Text, the attributes on every GuiObject, and the ScreenGui's Enabled,
-- DisplayOrder, ResetOnSpawn, ZIndexBehavior, IgnoreGuiInset, ScreenInsets); (2) runs the step 8 rules:
-- offset sizes, duplicate modifiers, default fonts, text under 14, invisible text, text with no backdrop
-- or outline, low contrast, buttons under 44; (3) counts the modifiers; (4) re-hashes every game
-- script against chunk 1's value. Edit-mode AbsoluteSize follows the Studio viewport, so the 44 px test
-- reads each button's UISizeConstraint MinSize first (the real phone layout was measured in a client
-- sandbox at 844x390).
local StarterGui = game:GetService("StarterGui")

local ROOTS = { "TapGui", "DropGui", "YouTag" }
local ATTRIBUTE = "UiDesignerBaseline"
local BASELINE_SCRIPTS = 3313838311
local BASELINE_SCRIPT_COUNT = 30
local MIN_TEXT = 14
local MIN_TARGET = 44
local KNOWN_UISCALE_NAMES = { PopScale = true, PulseScale = true, Scale = true, PressScale = true }

local function djb2(text: string): number
	local hash = 5381
	for i = 1, #text do
		hash = (hash * 33 + string.byte(text, i)) % 4294967296
	end
	return hash
end

local function clean(text: string): string
	return (text:gsub("[\t\r\n]", " "))
end

local function attributeText(instance: Instance): string
	local attributes = instance:GetAttributes()
	local keys = {}
	for key in attributes do
		if not string.find(key, ATTRIBUTE, 1, true) then
			table.insert(keys, key)
		end
	end
	table.sort(keys)
	local parts = {}
	for _, key in keys do
		table.insert(parts, key .. "=" .. tostring(attributes[key]))
	end
	return table.concat(parts, ";")
end

-- The same lines chunk 1 stored.
local function describe(root: Instance): (string, { string }, { [string]: string })
	local head = { "ROOT", root.ClassName, "Enabled=" .. tostring((root :: any).Enabled), attributeText(root) }
	if root:IsA("ScreenGui") then
		table.insert(head, "DisplayOrder=" .. root.DisplayOrder)
		table.insert(head, "ResetOnSpawn=" .. tostring(root.ResetOnSpawn))
		table.insert(head, "ZIndexBehavior=" .. root.ZIndexBehavior.Name)
		table.insert(head, "IgnoreGuiInset=" .. tostring(root.IgnoreGuiInset))
		table.insert(head, "ScreenInsets=" .. root.ScreenInsets.Name)
	elseif root:IsA("BillboardGui") then
		table.insert(head, "ResetOnSpawn=" .. tostring(root.ResetOnSpawn))
		table.insert(head, "AlwaysOnTop=" .. tostring(root.AlwaysOnTop))
		table.insert(head, "Size=" .. tostring(root.Size))
	end
	local order, rows, seen, duplicates = {}, {}, {}, 0
	for _, descendant in root:GetDescendants() do
		if descendant:IsA("GuiObject") then
			local relative = descendant:GetFullName():sub(#root:GetFullName() + 2)
			if seen[relative] then
				duplicates += 1
				relative = relative .. "#" .. duplicates
			end
			seen[relative] = true
			local text = "-"
			if descendant:IsA("TextLabel") or descendant:IsA("TextButton") or descendant:IsA("TextBox") then
				text = clean(descendant.Text)
			end
			rows[relative] = table.concat({
				descendant.ClassName,
				descendant.Visible and "1" or "0",
				descendant.Active and "1" or "0",
				text,
				attributeText(descendant),
			}, "\t")
			table.insert(order, relative)
		end
	end
	return table.concat(head, "\t"), order, rows
end

local function lum(color: Color3): number
	return 0.2126 * color.R + 0.7152 * color.G + 0.0722 * color.B
end

local out = {}
local totalIssues = 0
local totals: { [string]: number } = {}
for _, rootName in ROOTS do
	local root = StarterGui:FindFirstChild(rootName)
	if not root then
		table.insert(out, "MISSING: StarterGui." .. rootName)
		totalIssues += 1
		continue
	end
	local issues: { string } = {}
	local function flag(tag: string, instance: Instance)
		table.insert(issues, tag .. ": " .. instance:GetFullName())
	end

	-- 1. The baseline.
	local header = root:GetAttribute(ATTRIBUTE)
	local baselineNote = "no baseline attribute"
	if typeof(header) == "string" then
		local pieces = tonumber(string.match(header, "pieces=(%d+)")) or 0
		local parts = {}
		for index = 1, pieces do
			table.insert(parts, (root:GetAttribute(ATTRIBUTE .. "_" .. index) :: string) or "")
		end
		local body = table.concat(parts)
		local storedHash = tonumber(string.match(header, "hash=(%d+)"))
		local lines = string.split(body, "\n")
		local baseHead = lines[1]
		local baseRows: { [string]: string } = {}
		local baseOrder = {}
		for index = 2, #lines do
			local relative, rest = string.match(lines[index], "^([^\t]*)\t(.*)$")
			if relative then
				baseRows[relative] = rest
				table.insert(baseOrder, relative)
			end
		end
		local liveHead, liveOrder, liveRows = describe(root)
		baselineNote = string.format("baseline %d GuiObjects (hash ok=%s)", #baseOrder, tostring(storedHash == djb2(body)))
		if liveHead ~= baseHead then
			table.insert(issues, "BASELINE CHANGED (root): " .. baseHead .. " -> " .. liveHead)
		end
		for _, relative in baseOrder do
			if liveRows[relative] == nil then
				table.insert(issues, "BASELINE MISSING: " .. relative)
			elseif liveRows[relative] ~= baseRows[relative] then
				table.insert(issues, "BASELINE CHANGED: " .. relative .. " | " .. baseRows[relative] .. " -> " .. liveRows[relative])
			end
		end
		for _, relative in liveOrder do
			if baseRows[relative] == nil then
				table.insert(issues, "BASELINE EXTRA: " .. relative)
			end
		end
		-- Same order too (a reparent inside the tree shows as a different sequence).
		if #liveOrder == #baseOrder then
			for index, relative in liveOrder do
				if baseOrder[index] ~= relative then
					table.insert(issues, "BASELINE ORDER: " .. relative .. " is not where it was")
					break
				end
			end
		end
	end

	-- 2. The rules and 3. the counts.
	local guiObjects, buttons = 0, 0
	for _, descendant in root:GetDescendants() do
		totals[descendant.ClassName] = (totals[descendant.ClassName] or 0) + 1
		if descendant:IsA("TextBox") then
			flag("TEXTBOX", descendant)
		end
		if descendant:IsA("GuiObject") then
			local o = descendant
			guiObjects += 1
			local isText = o:IsA("TextLabel") or o:IsA("TextButton")
			if (o:IsA("Frame") or o:IsA("GuiButton") or isText) and o.Size.X.Scale < 0.01 and o.Size.X.Offset > 32 then
				flag("OFFSET SIZE", o)
			end
			local counts: { [string]: number } = {}
			for _, child in o:GetChildren() do
				if child:IsA("UIBase") then
					counts[child.ClassName] = (counts[child.ClassName] or 0) + 1
				end
			end
			for class, n in counts do
				if n > 1 then
					local allKnown = class == "UIScale"
					if allKnown then
						for _, child in o:GetChildren() do
							if child:IsA("UIScale") and not KNOWN_UISCALE_NAMES[child.Name] then
								allKnown = false
							end
						end
					end
					flag((allKnown and "NOTE two UIScales " or "DUPLICATE ") .. class, o)
				end
			end
			if isText then
				local t = o :: TextLabel
				if t.Font == Enum.Font.SourceSans or t.Font == Enum.Font.Legacy then
					flag("DEFAULT FONT", o)
				end
				local constraint = o:FindFirstChildOfClass("UITextSizeConstraint")
				local effective = if t.TextScaled then (constraint and constraint.MinTextSize or 0) else t.TextSize
				if effective < MIN_TEXT then
					flag("SMALL TEXT " .. effective, o)
				end
				if t.TextTransparency >= 1 then
					flag("INVISIBLE TEXT", o)
				end
				local backdrop: Instance? = o
				while backdrop and backdrop:IsA("GuiObject") and backdrop.BackgroundTransparency >= 0.5 do
					backdrop = backdrop.Parent
				end
				local bgLum = if backdrop and backdrop:IsA("GuiObject") then lum(backdrop.BackgroundColor3) else nil
				-- A TextButton whose Text is permanently empty (TapZone, the beat pad) has nothing to read; a
				-- TextLabel is checked even when empty, because a presenter fills it at run time.
				local mustRead = t.Text ~= "" or o:IsA("TextLabel")
				if mustRead and t.TextStrokeTransparency > 0.5 and not bgLum then
					flag("NO BACKDROP OR STROKE", o)
				end
				if mustRead and t.TextStrokeTransparency > 0.5 and bgLum and math.abs(bgLum - lum(t.TextColor3)) < 0.4 then
					flag("LOW CONTRAST", o)
				end
			end
			if o:IsA("GuiButton") then
				buttons += 1
				local constraint = o:FindFirstChildOfClass("UISizeConstraint")
				if not (constraint and constraint.MinSize.X >= MIN_TARGET and constraint.MinSize.Y >= MIN_TARGET) then
					flag("SMALL TARGET (no 44x44 MinSize)", o)
				end
			end
		end
	end
	totalIssues += #issues
	table.insert(out, string.format("== %s: GuiObjects=%d buttons=%d issues=%d | %s", rootName, guiObjects, buttons, #issues, baselineNote))
	for _, line in issues do
		table.insert(out, "  " .. line)
	end
end

-- 4. The scripts.
local scriptLines = {}
for _, serviceName in { "Workspace", "ReplicatedStorage", "ReplicatedFirst", "ServerScriptService", "ServerStorage", "StarterGui", "StarterPack", "StarterPlayer", "Lighting", "SoundService" } do
	for _, instance in game:GetService(serviceName):GetDescendants() do
		if instance:IsA("LuaSourceContainer") then
			table.insert(scriptLines, instance:GetFullName() .. "|" .. #instance.Source .. "|" .. djb2(instance.Source))
		end
	end
end
table.sort(scriptLines)
local scriptHash = djb2(table.concat(scriptLines, "\n"))
table.insert(out, string.format("== scripts=%d (baseline %d) combinedHash=%d (baseline %d) equal=%s | UIAnimations scripts in StarterGui=%d", #scriptLines, BASELINE_SCRIPT_COUNT, scriptHash, BASELINE_SCRIPTS, tostring(scriptHash == BASELINE_SCRIPTS and #scriptLines == BASELINE_SCRIPT_COUNT), (function()
	local n = 0
	for _, d in StarterGui:GetDescendants() do
		if d:IsA("LuaSourceContainer") then n += 1 end
	end
	return n
end)()))
local keys = {}
for class in totals do
	table.insert(keys, class)
end
table.sort(keys)
local counts = {}
for _, class in keys do
	table.insert(counts, class .. "=" .. totals[class])
end
table.insert(out, "== descendant classes (all three roots): " .. table.concat(counts, " "))

-- 5. This cycle's own changes, read back.
local you = StarterGui.YouTag.YouLabel
local halo = StarterGui.DropGui.Hud.BeatRing:FindFirstChild("Halo") :: UIStroke?
local sheens, paddings, strokes = 0, 0, 0
for _, d in StarterGui:GetDescendants() do
	if d:IsA("UIGradient") and d.Name == "Sheen" then
		sheens += 1
	elseif d:IsA("UIPadding") then
		paddings += 1
	elseif d:IsA("TextLabel") and d.TextStrokeTransparency < 1 then
		strokes += 1
	end
end
table.insert(out, string.format("== YouLabel TextScaled=%s TextWrapped=%s TextSize=%d | YouTag size=%s | TapZone font=%s size=%d", tostring(you.TextScaled), tostring(you.TextWrapped), you.TextSize, tostring(StarterGui.YouTag.Size), tostring(StarterGui.TapGui.TapZone.FontFace.Family):match("[^/]+$") or "?", StarterGui.TapGui.TapZone.TextSize))
table.insert(out, string.format("== Halo=%s | Sheen gradients=%d | UIPadding=%d | TextLabels with an outline=%d", halo and string.format("%g px %s a=%g", halo.Thickness, halo.BorderStrokePosition.Name, 1 - halo.Transparency) or "MISSING", sheens, paddings, strokes))
table.insert(out, "TOTAL ISSUES: " .. totalIssues)
return table.concat(out, "\n")
