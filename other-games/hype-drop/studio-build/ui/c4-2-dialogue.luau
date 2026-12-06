assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 4 (the story), luau-scripter run S6, UI chunk 2 of 3: StarterGui.ShowGui.Dialogue
-- exactly per the story spec's UI Brief (reports/c4/roblox-architect-story.md): the glass panel at
-- (0.03, 0.70) size (0.74, 0.205), max 920 x 190, its Stroke taking the speaker's accent; the
-- Portrait (RelativeYY, aspect 1, StagePurple, its Ring stroke, an empty Grid CanvasGroup Showtime
-- fills with each speaker's pixel face); the NameTag (accent fill) with NameLabel; LineLabel (typed
-- by MaxVisibleGraphemes); TapHint; SkipButton (44 px minimum, Active). Everything ships hidden
-- (Showtime shows it). Also sets ShowGui's story test hooks (StoryScene, StoryLine, LoopedFans,
-- FreedFans, StoryCameraInPlay, and the Studio-only VoltPlan) to their resting values. Replaces
-- ShowGui.Dialogue by name and keeps every other ShowGui child. Idempotent.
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
local Attr = Content.Attributes

local function hex(name)
	local value = Palette[name]
	assert(type(value) == "string", "Content.Palette." .. name .. " is missing")
	return Color3.fromHex(value)
end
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

local BOLD = Font.new(Ui.FontLabels, Enum.FontWeight.Bold)
local REGULAR = Font.new(Ui.FontLabels, Enum.FontWeight.Regular)
local TEXT = Color3.fromHex(Ui.TextColor)
local NAME_SIZE = 18 -- the UI Brief's sizes (px at 844x390)
local LINE_SIZE = 18
local HINT_SIZE = 16
local PORTRAIT_CORNER = 8
local NAME_CORNER = 6
local RING_PX = 2
local GRID_FILL = 0.86
assert(math.min(NAME_SIZE, LINE_SIZE, HINT_SIZE) >= Ui.MinTextPx, "a Dialogue text size is below Ui.MinTextPx")

local showGui = StarterGui:FindFirstChild("ShowGui")
assert(showGui and showGui:IsA("ScreenGui"), "StarterGui.ShowGui is missing")
for name, value in {
	[Attr.StoryScene] = "",
	[Attr.StoryLine] = "",
	[Attr.LoopedFans] = 0,
	[Attr.FreedFans] = 0,
	[Attr.StoryCameraInPlay] = 0,
	VoltPlan = "",
} do
	showGui:SetAttribute(name, value)
end
local old = showGui:FindFirstChild("Dialogue")
if old then
	old:Destroy()
end

local dialogue = new("Frame", {
	Name = "Dialogue",
	AnchorPoint = Vector2.new(0, 0),
	Position = UDim2.fromScale(0.03, 0.7),
	Size = UDim2.fromScale(0.74, 0.205),
	BackgroundColor3 = Color3.fromHex(Ui.GlassColor),
	BackgroundTransparency = Ui.GlassTransparency,
	BorderSizePixel = 0,
	Active = false,
	Visible = false,
	ZIndex = 8,
})
new("UISizeConstraint", { Name = "SizeLimit", MaxSize = Vector2.new(920, 190) }, dialogue)
new("UICorner", { Name = "Corner", CornerRadius = UDim.new(0, Ui.CornerPx) }, dialogue)
new("UIStroke", {
	Name = "Stroke",
	Color = Color3.fromHex(Ui.GlassStroke),
	Thickness = Ui.GlassStrokeThickness,
	ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
}, dialogue)

local portrait = new("Frame", {
	Name = "Portrait",
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.fromScale(0.012, 0.5),
	Size = UDim2.fromScale(0.84, 0.84),
	SizeConstraint = Enum.SizeConstraint.RelativeYY,
	BackgroundColor3 = hex("StagePurple"),
	BackgroundTransparency = 0,
	BorderSizePixel = 0,
	Active = false,
	ZIndex = 9,
}, dialogue)
new("UIAspectRatioConstraint", { Name = "Square", AspectRatio = 1 }, portrait)
new("UICorner", { Name = "Corner", CornerRadius = UDim.new(0, PORTRAIT_CORNER) }, portrait)
new("UIStroke", {
	Name = "Ring",
	Color = hex("PerfectGold"),
	Thickness = RING_PX,
	ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
}, portrait)
new("CanvasGroup", {
	Name = "Grid",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(GRID_FILL, GRID_FILL),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Active = false,
	ZIndex = 10,
}, portrait)

local nameTag = new("Frame", {
	Name = "NameTag",
	Position = UDim2.fromScale(0.19, 0.08),
	Size = UDim2.fromScale(0.36, 0.26),
	BackgroundColor3 = hex("PerfectGold"),
	BackgroundTransparency = 0,
	BorderSizePixel = 0,
	Active = false,
	ZIndex = 9,
}, dialogue)
new("UICorner", { Name = "Corner", CornerRadius = UDim.new(0, NAME_CORNER) }, nameTag)
new("TextLabel", {
	Name = "NameLabel",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Active = false,
	Text = "",
	FontFace = BOLD,
	TextSize = NAME_SIZE,
	TextScaled = false,
	TextWrapped = false,
	TextColor3 = hex("NightInk"),
	ZIndex = 10,
}, nameTag)
new("TextLabel", {
	Name = "LineLabel",
	Position = UDim2.fromScale(0.19, 0.38),
	Size = UDim2.fromScale(0.6, 0.56),
	BackgroundTransparency = 1,
	Active = false,
	Text = "",
	FontFace = REGULAR,
	TextSize = LINE_SIZE,
	TextScaled = false,
	TextWrapped = true,
	RichText = false,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	TextColor3 = hex("ChromeWhite"),
	MaxVisibleGraphemes = -1,
	ZIndex = 9,
}, dialogue)
new("TextLabel", {
	Name = "TapHint",
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.fromScale(0.985, 0.92),
	Size = UDim2.fromScale(0.12, 0.26),
	BackgroundTransparency = 1,
	Active = false,
	Text = copy("DialogueTap"),
	FontFace = BOLD,
	TextSize = HINT_SIZE,
	TextScaled = false,
	TextWrapped = false,
	TextColor3 = hex("PerfectGold"),
	Visible = false,
	ZIndex = 9,
}, dialogue)
local skip = new("TextButton", {
	Name = "SkipButton",
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.fromScale(0.985, 0.08),
	Size = UDim2.fromScale(0.13, 0.34),
	BackgroundColor3 = hex("StagePurple"),
	BackgroundTransparency = 0,
	BorderSizePixel = 0,
	AutoButtonColor = false,
	Active = true,
	Text = copy("DialogueSkip"),
	FontFace = BOLD,
	TextSize = HINT_SIZE,
	TextScaled = false,
	TextWrapped = false,
	TextColor3 = TEXT,
	Visible = false,
	ZIndex = 10,
}, dialogue)
new("UISizeConstraint", { Name = "SizeLimit", MinSize = Vector2.new(Ui.MinTargetPx, Ui.MinTargetPx) }, skip)
new("UICorner", { Name = "Corner", CornerRadius = UDim.new(0, NAME_CORNER) }, skip)
new("UIStroke", {
	Name = "Stroke",
	Color = hex("ChromeShade"),
	Thickness = Ui.GlassStrokeThickness,
	ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
}, skip)
dialogue.Parent = showGui

local d = showGui:FindFirstChild("Dialogue")
local parts = {}
for _, name in { "Portrait", "NameTag", "LineLabel", "TapHint", "SkipButton", "Stroke" } do
	table.insert(parts, name .. "=" .. tostring(d:FindFirstChild(name) ~= nil))
end
table.insert(parts, "Grid=" .. tostring(d.Portrait:FindFirstChild("Grid") ~= nil))
table.insert(parts, "NameLabel=" .. tostring(d.NameTag:FindFirstChild("NameLabel") ~= nil))
return string.format(
	"ShowGui.Dialogue built (%d descendants, Visible=%s): %s; hooks StoryScene=%q LoopedFans=%s",
	#d:GetDescendants(),
	tostring(d.Visible),
	table.concat(parts, " "),
	tostring(showGui:GetAttribute(Attr.StoryScene)),
	tostring(showGui:GetAttribute(Attr.LoopedFans))
)
