assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 0, ui-designer cycle 1, chunk 1: the baseline of what the polish must not change.
-- For StarterGui.TapGui, DropGui and YouTag it records, per GuiObject: the path inside its root,
-- ClassName, Visible, Active, Text and the attributes. It stores that text on each root as the string
-- attributes UiDesignerBaseline (a header: lines, hash, pieces) and UiDesignerBaseline_1..n (the
-- lines, cut in pieces so no attribute is large). The check chunk (p0-u1-9) compares the live tree to
-- it, then removes every UiDesignerBaseline* attribute. Also returns a hash of every script's
-- Source, so the end of the cycle can prove no script changed.
local StarterGui = game:GetService("StarterGui")

local ROOTS = { "TapGui", "DropGui", "YouTag" }
local ATTRIBUTE = "UiDesignerBaseline"
local PIECE_CHARS = 8000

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

local out = {}
for _, rootName in ROOTS do
	local root = StarterGui:FindFirstChild(rootName)
	assert(root, "StarterGui." .. rootName .. " is missing")
	for key in root:GetAttributes() do
		if string.find(key, ATTRIBUTE, 1, true) then
			root:SetAttribute(key, nil)
		end
	end
	local lines = {}
	local seen: { [string]: boolean } = {}
	local duplicates = 0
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
	local count = 0
	for _, descendant in root:GetDescendants() do
		if descendant:IsA("GuiObject") then
			count += 1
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
	local body = table.concat(lines, "\n")
	local pieces = {}
	for start = 1, #body, PIECE_CHARS do
		table.insert(pieces, body:sub(start, start + PIECE_CHARS - 1))
	end
	for index, piece in pieces do
		root:SetAttribute(ATTRIBUTE .. "_" .. index, piece)
	end
	root:SetAttribute(ATTRIBUTE, string.format("pieces=%d;chars=%d;hash=%d;guiobjects=%d", #pieces, #body, djb2(body), count))
	-- Read it back whole and compare.
	local back = {}
	for index = 1, #pieces do
		table.insert(back, root:GetAttribute(ATTRIBUTE .. "_" .. index) :: string)
	end
	local joined = table.concat(back)
	table.insert(out, string.format("%s: guiobjects=%d duplicates=%d pieces=%d chars=%d hash=%d readBackEqual=%s", rootName, count, duplicates, #pieces, #body, djb2(body), tostring(joined == body)))
end

-- Every game script's Source: path, bytes and hash, folded into one number (the game's own services
-- only, not Studio's plugin scripts).
local scriptLines = {}
for _, serviceName in { "Workspace", "ReplicatedStorage", "ReplicatedFirst", "ServerScriptService", "ServerStorage", "StarterGui", "StarterPack", "StarterPlayer", "Lighting", "SoundService" } do
	for _, instance in game:GetService(serviceName):GetDescendants() do
		if instance:IsA("LuaSourceContainer") then
			table.insert(scriptLines, instance:GetFullName() .. "|" .. #instance.Source .. "|" .. djb2(instance.Source))
		end
	end
end
table.sort(scriptLines)
table.insert(out, string.format("scripts=%d combinedHash=%d", #scriptLines, djb2(table.concat(scriptLines, "\n"))))
return table.concat(out, "\n")
