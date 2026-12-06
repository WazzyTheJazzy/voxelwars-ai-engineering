assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 2 "Showtime", experience-designer build, chunk 5: the Hud-owned hooks of FD6 and spec 4.2:
-- DropGui.Hud.BeatRing.CountLabel, DropGui.Hud.BeatRing.ZoneTrail (Trail1..Trail3) and DropGui.Hud.CountHint
-- (the accepted 7.2 addition). Replaces only these three by name; nothing else in DropGui moves or changes
-- (fix round 3 owns DesktopHint, TapHint, CrowdMeter and SettingsButton). All three ship hidden and Active
-- false (BeatInput only counts Active DropGui objects as tap blockers). Text sizes are fixed px at 844x390.
-- The ghost count-in rings need no new instance: Hud restyles its pooled ApproachRing.Ring1/Ring2 for the
-- count beats (ChromeShade stroke at 0.5, the hollow style of spec 4.2). Run after ui/p0-s3-4-beatring.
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
local Palette = Content.Palette

local function hex(name)
	local value = Palette[name]
	assert(type(value) == "string", "Content.Palette." .. name .. " is missing")
	return Color3.fromHex(value)
end
local function copy(key, fallback)
	local text = Content.Copy[key]
	return if type(text) == "string" then text else fallback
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

local NUMBERS = Font.new(Ui.FontNumbers)
local LABELS = Font.new(Ui.FontLabels, Enum.FontWeight.Bold)
local COUNT_SIZE = 34 -- Michroma 34 ChromeWhite for 3, 2, 1
local GO_SIZE = 28 -- "GO" PerfectGold 28
local HINT_SIZE = 14 -- Sarpanch Bold 14
local HINT_HEIGHT_PX = 26
-- ZoneTrail: three PerfectGold afterglow rings trailing the approach ring by LagBeats each.
local TRAILS = {
	{ thickness = 3, transparency = 0.15, lag = 0.08 },
	{ thickness = 2, transparency = 0.45, lag = 0.16 },
	{ thickness = 1.5, transparency = 0.7, lag = 0.24 },
}
local TRAIL_RM_SCALE = 1.06 -- Reduced Motion: Trail1 only, still, at this scale
assert(COUNT_SIZE >= Ui.MinTextPx and GO_SIZE >= Ui.MinTextPx and HINT_SIZE >= Ui.MinTextPx, "text below Ui.MinTextPx")

local hud = StarterGui.DropGui.Hud
local ring = hud:FindFirstChild("BeatRing")
assert(ring and ring:IsA("Frame"), "DropGui.Hud.BeatRing is missing")
for _, pair in { { ring, "CountLabel" }, { ring, "ZoneTrail" }, { hud, "CountHint" } } do
	local old = pair[1]:FindFirstChild(pair[2])
	if old then
		old:Destroy()
	end
end

-- CountLabel: centred in the ring, above TapHint (5); each number pops from Ui.PopFromScale on its heard beat.
local count = new("TextLabel", {
	Name = "CountLabel",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(0.9, 0.6),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Active = false,
	Visible = false,
	Text = "3",
	FontFace = NUMBERS,
	TextSize = COUNT_SIZE,
	TextScaled = false,
	TextWrapped = false,
	TextColor3 = hex("ChromeWhite"),
	ZIndex = 6,
})
count:SetAttribute("CountSize", COUNT_SIZE)
count:SetAttribute("CountPalette", "ChromeWhite")
count:SetAttribute("GoSize", GO_SIZE)
count:SetAttribute("GoPalette", "PerfectGold")
new("UIStroke", {
	Name = "Stroke",
	Color = hex("NightInk"),
	Thickness = 2,
	ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
}, count)
new("UIScale", { Name = "PopScale", Scale = 1 }, count)
count.Parent = ring

-- ZoneTrail: under the target ring (3), level with the approach rings (2).
local trail = new("Frame", {
	Name = "ZoneTrail",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Active = false,
	Visible = false,
	ZIndex = 2,
})
trail:SetAttribute("RmScale", TRAIL_RM_SCALE)
for index, look in TRAILS do
	local ringFrame = new("Frame", {
		Name = "Trail" .. index,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 2,
	}, trail)
	ringFrame:SetAttribute("LagBeats", look.lag)
	new("UICorner", { Name = "Corner", CornerRadius = UDim.new(0.5, 0) }, ringFrame)
	new("UIStroke", {
		Name = "Stroke",
		Color = hex("PerfectGold"),
		Thickness = look.thickness,
		Transparency = look.transparency,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, ringFrame)
	new("UIScale", { Name = "Scale", Scale = 1 }, ringFrame)
end
trail.Parent = ring

-- CountHint: a glass pill under the ring while TutorialStep < Tutorial.DoneStep; Hud places it like the old
-- DesktopHint (x = the ring's x, top = the ring's bottom + Ui.TagRingGapPx). Default spot: under the ring's
-- default position (0.5, 0.6).
local hint = new("TextLabel", {
	Name = "CountHint",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.fromScale(0.5, 0.755),
	Size = UDim2.fromOffset(0, HINT_HEIGHT_PX),
	AutomaticSize = Enum.AutomaticSize.X,
	BackgroundColor3 = Color3.fromHex(Ui.GlassColor),
	BackgroundTransparency = Ui.GlassTransparency,
	BorderSizePixel = 0,
	Active = false,
	Visible = false,
	Text = copy("ShowCountHint", "Tap with the count"),
	FontFace = LABELS,
	TextSize = HINT_SIZE,
	TextScaled = false,
	TextWrapped = false,
	TextColor3 = Color3.fromHex(Ui.TextColor),
	ZIndex = 3,
})
new("UICorner", { Name = "Corner", CornerRadius = UDim.new(0.5, 0) }, hint)
new("UIStroke", {
	Name = "Stroke",
	Color = Color3.fromHex(Ui.GlassStroke),
	Thickness = Ui.GlassStrokeThickness,
	ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
}, hint)
new("UIPadding", {
	Name = "Padding",
	PaddingLeft = UDim.new(0, 12),
	PaddingRight = UDim.new(0, 12),
}, hint)
hint.Parent = hud

local ringNames = {}
for _, child in ring:GetChildren() do
	table.insert(ringNames, child.Name)
end
table.sort(ringNames)
return string.format(
	"BeatRing children: %s | ZoneTrail %d descendants | CountHint %q | Hud children %d",
	table.concat(ringNames, ", "),
	#trail:GetDescendants(),
	hint.Text,
	#hud:GetChildren()
)
