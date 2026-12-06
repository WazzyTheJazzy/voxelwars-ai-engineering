-- 24-hotbar-hearts.luau (VoxelWars cartoon UI round, look slice, experience-designer, 2026-11-02).
-- Replay chunk for execute_luau (datamodel_type "Edit"). Idempotent, in place, names unchanged.
-- Spec: reports/v1/experience-designer-ui-art.md section 6. Instances only, no scripts.
-- MatchHud.Hotbar.Slot1-9: Well gradient, Sheen, SelectScale (UIScale, the script drives it). Border stays a UIStroke.
-- MatchHud.Hearts.Heart1-10 and ArmorRow.Armor1-10: glossy icons; their Border stays but is off, because a stroke on
-- an ImageLabel draws a square. The script's fillRow must write ImageColor3 and ImageTransparency, not BackgroundColor3.
assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704)
local UIKit = require(game.StarterPlayer.StarterPlayerScripts.Controllers.UIKit)
local Theme = UIKit.ReloadTheme()

local hud = game:GetService("StarterGui"):FindFirstChild("MatchHud")
assert(hud, "missing MatchHud")
assert(game:GetService("ServerStorage"):FindFirstChild("UIBackup_Pixel"), "run ui/21-backup.luau first")

local SLOT_COUNT = 9
local HEART_COUNT = 10
local HEART_STEP = 0.056
local SHEEN_TRANSPARENCY = 0.88

local function ensure(parent: Instance, class: string, name: string): any
	local found = parent:FindFirstChild(name)
	if found then
		assert(found:IsA(class), name .. " is not a " .. class)
		return found
	end
	local inst = Instance.new(class)
	inst.Name = name
	inst.Parent = parent
	return inst
end

local function ensureOfClass(parent: Instance, class: string): any
	local found = parent:FindFirstChildOfClass(class)
	if found then
		return found
	end
	local inst = Instance.new(class)
	inst.Parent = parent
	return inst
end

local function outline(label: TextLabel, thickness: number)
	local stroke = ensure(label, "UIStroke", "TextOutline")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	stroke.Color = Theme.Colors.TextStroke
	stroke.LineJoinMode = Enum.LineJoinMode.Round
	stroke.Thickness = thickness
end

local bar = hud.Hotbar
for index = 1, SLOT_COUNT do
	local slot = bar["Slot" .. index]
	slot.BackgroundColor3 = Theme.Colors.GradientBase
	slot.BackgroundTransparency = 0
	local gradient = ensureOfClass(slot, "UIGradient")
	gradient.Color = Theme.Gradients.Well
	gradient.Rotation = Theme.GradientRotation.Default
	ensureOfClass(slot, "UICorner").CornerRadius = UDim.new(0, Theme.Corners.Well)

	local border = slot.Border
	assert(border:IsA("UIStroke"), "Border must stay a UIStroke")
	border.Color = Theme.Colors.Border
	border.LineJoinMode = Enum.LineJoinMode.Round
	border.Thickness = Theme.Strokes.Border.Well

	local sheen = ensure(slot, "Frame", "Sheen")
	sheen.BackgroundColor3 = Theme.Colors.GradientBase
	sheen.BackgroundTransparency = SHEEN_TRANSPARENCY
	sheen.BorderSizePixel = 0
	sheen.Position = UDim2.fromOffset(3, 3)
	sheen.Size = UDim2.new(1, -6, 0.42, 0)
	sheen.ZIndex = 1
	ensureOfClass(sheen, "UICorner").CornerRadius = UDim.new(0, 6)

	ensure(slot, "UIScale", "SelectScale").Scale = 1

	slot.Swatch.ZIndex = 2
	slot.Icon.ZIndex = 2
	local key, count = slot.Key, slot.Count
	key.FontFace = Theme.Fonts.Body.Face
	key.TextColor3 = Theme.Colors.TextWhite
	key.ZIndex = 3
	outline(key, Theme.Strokes.Text.Small)
	count.FontFace = Theme.Fonts.Body.Face
	count.TextColor3 = Theme.Colors.TextWhite
	count.ZIndex = 3
	count.UITextSizeConstraint.MaxTextSize = 18
	outline(count, 2)
end

local function iconRow(row: any, prefix: string, key: string, height: number, maxHeight: number, y: number)
	row.Size = UDim2.new(row.Size.X.Scale, 0, height, 0)
	row.Position = UDim2.new(0.5, 0, 1, y)
	row.UISizeConstraint.MaxSize = Vector2.new(row.UISizeConstraint.MaxSize.X, maxHeight)
	for index = 1, HEART_COUNT do
		local image = row[prefix .. index]
		image.BackgroundTransparency = 1
		image.ImageColor3 = Theme.Colors.TextWhite
		image.ImageTransparency = 0
		image.Position = UDim2.fromScale((index - 1) * HEART_STEP, 0)
		image.ScaleType = Enum.ScaleType.Fit
		image.Border.Enabled = false
		UIKit.SetIcon(image, key)
	end
end
iconRow(hud.Hearts, "Heart", "Heart", 0.068, 30, -98)
iconRow(hud.ArmorRow, "Armor", "Armor", 0.06, 26, -130)
-- The selected slot scales up by 1.08: 4 px more room below keeps its stroke on screen. The rows above move with it.
hud.Hotbar.Position = UDim2.new(0.5, 0, 1, -12)
hud.XpBar.Position = UDim2.new(0.5, 0, 1, -74)

return "Hotbar, Hearts and ArmorRow restyled"
