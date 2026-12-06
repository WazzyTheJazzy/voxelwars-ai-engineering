assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 4 (the story), luau-scripter run S6, UI chunk 3 of 3: StarterGui.DropGui.Hud.LoopBar
-- exactly per the story spec's UI Brief (reports/c4/roblox-architect-story.md): the CrowdMeter's slot
-- (anchor (0.5, 0), position (0.5, 0.251), size (0.237, 0.044), max 300 x 24; a solo story server
-- never shows the CrowdMeter), LaserCyan at 0.6 transparency for the looped remainder, the glass
-- stroke; Fill (PerfectGold, X size = 1 - LoopHold, Hud tweens it) and LoopLabel (Sarpanch Bold 14,
-- LOOP, or FREE! in gold). Ships hidden (Hud shows it in an active chapter between scenes outside
-- boss rows). Replaces Hud.LoopBar by name. Idempotent.
local StarterGui = game:GetService("StarterGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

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

local function hex(name)
	local value = Content.Palette[name]
	assert(type(value) == "string", "Content.Palette." .. name .. " is missing")
	return Color3.fromHex(value)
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

local LABEL_SIZE = 14 -- the UI Brief: Sarpanch Bold 14
local LOOPED_TRANSPARENCY = 0.6
local BAR_CORNER = 6
assert(LABEL_SIZE >= Ui.MinTextPx, "LoopLabel below Ui.MinTextPx")
local text = Content.Copy.LoopLabel
assert(type(text) == "string", "Content.Copy.LoopLabel is missing")

local hud = StarterGui.DropGui.Hud
local old = hud:FindFirstChild("LoopBar")
if old then
	old:Destroy()
end
local bar = new("Frame", {
	Name = "LoopBar",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.fromScale(0.5, 0.251),
	Size = UDim2.fromScale(0.237, 0.044),
	BackgroundColor3 = hex("LaserCyan"),
	BackgroundTransparency = LOOPED_TRANSPARENCY,
	BorderSizePixel = 0,
	Active = false,
	Visible = false,
	ZIndex = 2,
})
new("UISizeConstraint", { Name = "SizeLimit", MaxSize = Vector2.new(300, 24) }, bar)
new("UICorner", { Name = "Corner", CornerRadius = UDim.new(0, BAR_CORNER) }, bar)
new("UIStroke", {
	Name = "Stroke",
	Color = Color3.fromHex(Ui.GlassStroke),
	Thickness = Ui.GlassStrokeThickness,
	ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
}, bar)
local fill = new("Frame", {
	Name = "Fill",
	Size = UDim2.fromScale(0, 1),
	BackgroundColor3 = hex("PerfectGold"),
	BackgroundTransparency = 0,
	BorderSizePixel = 0,
	Active = false,
	ZIndex = 3,
}, bar)
new("UICorner", { Name = "Corner", CornerRadius = UDim.new(0, BAR_CORNER) }, fill)
new("TextLabel", {
	Name = "LoopLabel",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Active = false,
	Text = text,
	FontFace = Font.new(Ui.FontLabels, Enum.FontWeight.Bold),
	TextSize = LABEL_SIZE,
	TextScaled = false,
	TextWrapped = false,
	TextColor3 = Color3.fromHex(Ui.TextColor),
	ZIndex = 4,
}, bar)
bar.Parent = hud

local b = hud:FindFirstChild("LoopBar")
return string.format(
	"DropGui.Hud.LoopBar built: Fill=%s LoopLabel=%s Visible=%s pos=%s size=%s",
	tostring(b:FindFirstChild("Fill") ~= nil),
	tostring(b:FindFirstChild("LoopLabel") ~= nil),
	tostring(b.Visible),
	tostring(b.Position),
	tostring(b.Size)
)
