assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- Giant Pumpkin v2 Drop 4.1, ui-designer finisher (2026-10-16), write chunk 51: the baseline of everything the ui-designer must
-- NOT change. On each of the five roots it stores the attribute UiDesignerBaseline (JSON): per GuiObject, keyed by its full
-- name, [ClassName, Visible, Active, Text, ZIndex, LayoutOrder, AnchorPoint, ClipsDescendants, Image, Selectable], plus
-- __enabled, __class and __props (the root's own forbidden properties). The ui-designer's last check compares the live tree
-- to it (so a rename, a reparent, a new or deleted GuiObject, or a changed Visible, Active, Text, Enabled, ZIndex,
-- LayoutOrder, AnchorPoint, ClipsDescendants or Image shows up) and then removes the attribute (chunk 96).
local HttpService = game:GetService("HttpService")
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
local out: { string } = {}
for _, target in TARGETS do
	local parent, name = target[1], target[2]
	local root = parent:FindFirstChild(name)
	if root == nil then
		table.insert(out, "MISSING " .. name)
		continue
	end
	local items: { [string]: any } = {}
	local count = 0
	for _, d in root:GetDescendants() do
		if d:IsA("GuiObject") then
			local isText = d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox")
			local isImage = d:IsA("ImageLabel") or d:IsA("ImageButton")
			items[d:GetFullName()] = {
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
			count += 1
		end
	end
	items.__enabled = (root :: any).Enabled
	items.__class = root.ClassName
	items.__props = rootProps(root)
	items.__count = count
	local json = HttpService:JSONEncode(items)
	root:SetAttribute("UiDesignerBaseline", json)
	local back = root:GetAttribute("UiDesignerBaseline")
	table.insert(out, string.format("%s: %d GuiObjects, baseline %d chars, read back %s", root:GetFullName(), count, #json, tostring(back == json)))
end
return table.concat(out, "\n")
