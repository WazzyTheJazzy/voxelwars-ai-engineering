assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 4 (story build), ui-designer N6, chunk u9 (read-only): the before/after proof. It diffs the
-- baseline chunk u1 stored in shared.UiBaselineC4 (name, class, parent path, Visible, Active, ZIndex,
-- LayoutOrder, ClipsDescendants, Selectable, BackgroundTransparency, Text, RichText, Image, Enabled, the
-- ScreenGui flags and every attribute, for every Instance under StarterGui and under HeadlineScreen)
-- against the tree now. Expected differences: only ADDED UISizeConstraint instances.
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

local baseline = shared.UiBaselineC4
assert(baseline, "run c4-u1-baseline first (the Edit VM's shared table is empty)")

local roots = { StarterGui }
local screen = workspace.Map.Arena:FindFirstChild("HeadlineScreen")
if screen then
	table.insert(roots, screen)
end
local now: { [string]: string } = {}
local count = 0
for _, root in roots do
	local nodes = root:GetDescendants()
	table.insert(nodes, 1, root)
	local seen: { [string]: number } = {}
	for _, inst in nodes do
		local base = inst:GetFullName()
		seen[base] = (seen[base] or 0) + 1
		local key = if seen[base] > 1 then base .. "#" .. seen[base] else base
		now[key] = sig(inst)
		count += 1
	end
end

local added, removed, changed = {}, {}, {}
for key, s in now do
	if baseline[key] == nil then
		table.insert(added, key .. "  [" .. (s:match("^[^|]+") or "?") .. "]")
	elseif baseline[key] ~= s then
		table.insert(changed, key .. "\n    before " .. baseline[key] .. "\n    after  " .. s)
	end
end
for key in baseline do
	if now[key] == nil then
		table.insert(removed, key)
	end
end
table.sort(added)
table.sort(removed)
table.sort(changed)
return string.format(
	"instances before %d, now %d | ADDED %d | REMOVED %d | CHANGED %d\nADDED:\n%s\nREMOVED:\n%s\nCHANGED:\n%s",
	#shared.UiBaselineC4Order,
	count,
	#added,
	#removed,
	#changed,
	table.concat(added, "\n"),
	table.concat(removed, "\n"),
	table.concat(changed, "\n")
)
