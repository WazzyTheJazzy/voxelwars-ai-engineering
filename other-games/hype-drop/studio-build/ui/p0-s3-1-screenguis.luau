assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 0, luau-scripter run 3, UI chunk 1 of 11: the two ScreenGuis and the YouTag.
-- Rebuilds StarterGui.TapGui (TapZone over CameraFade) and StarterGui.YouTag from scratch; creates
-- StarterGui.DropGui and its full-screen DropGui.Hud frame when missing and resets their properties,
-- keeping every child (chunks 2-11 replace their own blocks by name). Sets
-- StarterGui.ScreenOrientation to LandscapeSensor (Main sets the same value at boot, A:267).
-- Rebuild order: chunk 1, then 2..11. Words come from Content.Copy, the glass style from Balance.Ui.
local StarterGui = game:GetService("StarterGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- A fresh require (the Edit VM caches a module required before an edit).
local function fresh(module)
	local copy = module:Clone()
	local ok, result = pcall(require, copy)
	copy:Destroy()
	assert(ok, result)
	return result
end
local Balance = fresh(ReplicatedStorage.Shared.Config.Balance)
local Content = fresh(ReplicatedStorage.Shared.Config.Content)
local Ui = Balance.Ui

local function copy(key)
	local text = Content.Copy[key]
	assert(type(text) == "string", "Content.Copy." .. key .. " is missing")
	return text
end

local function new(className, props, parent)
	local instance = Instance.new(className)
	for key, value in props do
		instance[key] = value
	end
	if parent then
		instance.Parent = parent
	end
	return instance
end

local MIN_TARGET = Vector2.new(Ui.MinTargetPx, Ui.MinTargetPx)

-- TapGui: the whole screen is the tap pad; CameraFade (CameraRig's Reduced Motion cross-fade) sits
-- under the transparent TapZone, so the fade never takes a tap.
local oldTap = StarterGui:FindFirstChild("TapGui")
if oldTap then
	oldTap:Destroy()
end
local tapGui = new("ScreenGui", {
	Name = "TapGui",
	DisplayOrder = 0,
	IgnoreGuiInset = true,
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
new("Frame", {
	Name = "CameraFade",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.fromHex(Content.Palette.NightInk),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Active = false,
	ZIndex = 1,
}, tapGui)
local tapZone = new("TextButton", {
	Name = "TapZone",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Text = "",
	AutoButtonColor = false,
	Selectable = false,
	ZIndex = 2,
}, tapGui)
new("UISizeConstraint", { Name = "MinTarget", MinSize = MIN_TARGET }, tapZone)
tapGui.Parent = StarterGui

-- DropGui: the HUD, cards and panels (chunks 2-11). Kept if present; only its properties reset.
local dropGui = StarterGui:FindFirstChild("DropGui")
if dropGui and not dropGui:IsA("ScreenGui") then
	dropGui:Destroy()
	dropGui = nil
end
if dropGui == nil then
	dropGui = new("ScreenGui", { Name = "DropGui" })
end
dropGui.DisplayOrder = 1
dropGui.ResetOnSpawn = false
dropGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
dropGui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
dropGui.Parent = StarterGui

local hud = dropGui:FindFirstChild("Hud")
if hud and not hud:IsA("Frame") then
	hud:Destroy()
	hud = nil
end
if hud == nil then
	hud = new("Frame", { Name = "Hud" }, dropGui)
end
hud.Size = UDim2.fromScale(1, 1)
hud.Position = UDim2.fromScale(0, 0)
hud.BackgroundTransparency = 1
hud.BorderSizePixel = 0
hud.Active = false
hud.Visible = true
hud.ZIndex = 1

-- YouTag (rev 3 A1 #12): a client-local tag over your DJ, shown only in the wide shot. Hud sets
-- its Adornee to your character's Head and Enabled while CameraRig is on WideShot. Offset-sized on
-- purpose: a world tag keeps one pixel size at every distance.
local oldTag = StarterGui:FindFirstChild("YouTag")
if oldTag then
	oldTag:Destroy()
end
local youTag = new("BillboardGui", {
	Name = "YouTag",
	Enabled = false,
	ResetOnSpawn = false,
	AlwaysOnTop = true,
	LightInfluence = 0,
	Size = UDim2.fromOffset(72, 30),
	StudsOffset = Vector3.new(0, 2.5, 0),
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
local youLabel = new("TextLabel", {
	Name = "YouLabel",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.fromHex(Ui.GlassColor),
	BackgroundTransparency = Ui.GlassTransparency,
	BorderSizePixel = 0,
	Text = copy("YouTag"),
	FontFace = Font.new(Ui.FontLabels, Enum.FontWeight.Bold),
	TextColor3 = Color3.fromHex(Content.Palette.PerfectGold),
	TextScaled = true,
	TextWrapped = true,
}, youTag)
new("UICorner", { Name = "Corner", CornerRadius = UDim.new(0, Ui.CornerPx) }, youLabel)
new("UIStroke", {
	Name = "Stroke",
	Color = Color3.fromHex(Content.Palette.PerfectGold),
	Thickness = Ui.GlassStrokeThickness,
	ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
}, youLabel)
new("UITextSizeConstraint", { Name = "TextSize", MinTextSize = Ui.MinTextPx, MaxTextSize = 22 }, youLabel)
youTag.Parent = StarterGui

StarterGui.ScreenOrientation = Enum.ScreenOrientation.LandscapeSensor

return string.format(
	"TapGui %d descendants, DropGui %d children, Hud %d children, YouTag %d descendants, orientation %s",
	#tapGui:GetDescendants(),
	#dropGui:GetChildren(),
	#hud:GetChildren(),
	#youTag:GetDescendants(),
	tostring(StarterGui.ScreenOrientation)
)
