assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 0, ui-designer cycle 1, chunk 9: the baseline proof, then its removal.
-- Rebuilds, for TapGui, DropGui and YouTag, the same text chunk 1 stored (path, ClassName, Visible,
-- Active, Text, attributes per GuiObject, plus the root's own properties) from the live tree and
-- compares it, byte for byte and by hash, with the stored UiDesignerBaseline pieces. Only when every
-- root is equal does it remove every UiDesignerBaseline* attribute (the baseline is scaffolding, not
-- part of the game). Any difference keeps the attributes and is returned.
local StarterGui = game:GetService("StarterGui")

local ROOTS = { "TapGui", "DropGui", "YouTag" }
local ATTRIBUTE = "UiDesignerBaseline"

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

local function liveBody(root: Instance): string
	local lines = {}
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
	table.insert(lines, table.concat(head, "\t"))
	local seen: { [string]: boolean } = {}
	local duplicates = 0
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
			table.insert(lines, table.concat({
				relative,
				descendant.ClassName,
				descendant.Visible and "1" or "0",
				descendant.Active and "1" or "0",
				text,
				attributeText(descendant),
			}, "\t"))
		end
	end
	return table.concat(lines, "\n")
end

local out = {}
local allEqual = true
for _, rootName in ROOTS do
	local root = StarterGui[rootName]
	local header = root:GetAttribute(ATTRIBUTE)
	assert(typeof(header) == "string", rootName .. " has no baseline")
	local pieces = tonumber(string.match(header, "pieces=(%d+)")) or 0
	local parts = {}
	for index = 1, pieces do
		table.insert(parts, root:GetAttribute(ATTRIBUTE .. "_" .. index) :: string)
	end
	local stored = table.concat(parts)
	local live = liveBody(root)
	local equal = stored == live
	allEqual = allEqual and equal
	table.insert(out, string.format("%s: stored hash=%d live hash=%d (%d vs %d chars) equal=%s", rootName, djb2(stored), djb2(live), #stored, #live, tostring(equal)))
end
if allEqual then
	local removed = 0
	for _, rootName in ROOTS do
		local root = StarterGui[rootName]
		for key in root:GetAttributes() do
			if string.find(key, ATTRIBUTE, 1, true) then
				root:SetAttribute(key, nil)
				removed += 1
			end
		end
	end
	table.insert(out, "baseline equal on every root: removed " .. removed .. " UiDesignerBaseline attributes")
else
	table.insert(out, "DIFFERENCE: the baseline attributes were kept")
end
-- Nothing of the scaffolding may remain anywhere under StarterGui.
local left = 0
for _, rootName in ROOTS do
	local root = StarterGui[rootName]
	for key in root:GetAttributes() do
		if string.find(key, ATTRIBUTE, 1, true) then
			left += 1
		end
	end
	for _, descendant in root:GetDescendants() do
		for key in descendant:GetAttributes() do
			if string.find(key, ATTRIBUTE, 1, true) then
				left += 1
			end
		end
	end
end
table.insert(out, "UiDesignerBaseline attributes left under StarterGui: " .. left)
return table.concat(out, "\n")
