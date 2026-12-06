assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 4 (story build), ui-designer N6, chunk u1 (read-only apart from the Edit VM's `shared`):
-- the invariant baseline. For every Instance under StarterGui and under Workspace.Map.Arena.HeadlineScreen
-- it records name, class, parent path and every property this pass must not change (Visible, Active, Text,
-- ZIndex, LayoutOrder, ClipsDescendants, Selectable, RichText, ScreenGui flags, every attribute).
-- The lines go to shared.UiBaselineC4 (a table name -> signature) and a 32 bit hash is returned, so the
-- verify chunk (c4-u9-verify) can diff by name. Position, Size and AnchorPoint are NOT in the signature:
-- they are the properties this pass changes on purpose.
local StarterGui = game:GetService("StarterGui")

local function attrString(inst: Instance): string
	local keys = {}
	for k in inst:GetAttributes() do
		table.insert(keys, k)
	end
	table.sort(keys)
	local parts = {}
	for _, k in keys do
		local v = inst:GetAttribute(k)
		table.insert(parts, k .. "=" .. typeof(v) .. ":" .. tostring(v))
	end
	return table.concat(parts, ";")
end

local function sig(inst: Instance): string
	local t = { inst.ClassName }
	if inst:IsA("GuiObject") then
		table.insert(t, "vis=" .. tostring(inst.Visible))
		table.insert(t, "act=" .. tostring(inst.Active))
		table.insert(t, "z=" .. inst.ZIndex)
		table.insert(t, "lo=" .. inst.LayoutOrder)
		table.insert(t, "clip=" .. tostring(inst.ClipsDescendants))
		table.insert(t, "sel=" .. tostring(inst.Selectable))
		table.insert(t, "bgT=" .. string.format("%.3f", inst.BackgroundTransparency))
	end
	if inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox") then
		table.insert(t, "text=" .. inst.Text)
		table.insert(t, "rich=" .. tostring(inst.RichText))
	end
	if inst:IsA("ImageLabel") or inst:IsA("ImageButton") then
		table.insert(t, "img=" .. inst.Image)
	end
	if inst:IsA("LayerCollector") then
		table.insert(t, "en=" .. tostring((inst :: any).Enabled))
	end
	if inst:IsA("ScreenGui") then
		table.insert(t, "do=" .. inst.DisplayOrder)
		table.insert(t, "reset=" .. tostring(inst.ResetOnSpawn))
		table.insert(t, "zb=" .. tostring(inst.ZIndexBehavior))
		table.insert(t, "ign=" .. tostring(inst.IgnoreGuiInset))
		table.insert(t, "ins=" .. tostring(inst.ScreenInsets))
	end
	if inst:IsA("LuaSourceContainer") then
		table.insert(t, "srcbytes=" .. #(inst :: any).Source)
	end
	table.insert(t, "attrs{" .. attrString(inst) .. "}")
	return table.concat(t, "|")
end

local roots = { StarterGui }
local screen = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Arena") and workspace.Map.Arena:FindFirstChild("HeadlineScreen")
if screen then
	table.insert(roots, screen)
end

local baseline: { [string]: string } = {}
local order = {}
local count = 0
for _, root in roots do
	local nodes = root:GetDescendants()
	table.insert(nodes, 1, root)
	local seen: { [string]: number } = {}
	for _, inst in nodes do
		local base = inst:GetFullName()
		seen[base] = (seen[base] or 0) + 1
		local key = if seen[base] > 1 then base .. "#" .. seen[base] else base
		baseline[key] = sig(inst)
		table.insert(order, key)
		count += 1
	end
end

local h = 5381
for _, key in order do
	local line = key .. "\t" .. baseline[key]
	for i = 1, #line do
		h = (h * 33 + string.byte(line, i)) % 4294967296
	end
end
shared.UiBaselineC4 = baseline
shared.UiBaselineC4Order = order

-- the modifier census (changes by design: this pass adds or edits only these)
local classes = { "UICorner", "UIStroke", "UIGradient", "UIPadding", "UIScale", "UISizeConstraint", "UITextSizeConstraint", "UIAspectRatioConstraint", "UIListLayout", "UIGridLayout" }
local census = {}
for _, c in classes do
	census[c] = 0
end
local guiObjects, texts, buttons, textBoxes, scripts = 0, 0, 0, 0, 0
for _, root in roots do
	for _, d in root:GetDescendants() do
		if census[d.ClassName] ~= nil then
			census[d.ClassName] += 1
		end
		if d:IsA("GuiObject") then
			guiObjects += 1
		end
		if d:IsA("TextLabel") or d:IsA("TextButton") then
			texts += 1
		end
		if d:IsA("GuiButton") then
			buttons += 1
		end
		if d:IsA("TextBox") then
			textBoxes += 1
		end
		if d:IsA("LuaSourceContainer") then
			scripts += 1
		end
	end
end
local cs = {}
for _, c in classes do
	table.insert(cs, c .. "=" .. census[c])
end
return string.format(
	"baseline stored: %d instances, hash %d (under StarterGui and HeadlineScreen); GuiObjects %d, text %d, buttons %d, TextBox %d, scripts %d; %s",
	count,
	h,
	guiObjects,
	texts,
	buttons,
	textBoxes,
	scripts,
	table.concat(cs, " ")
)
