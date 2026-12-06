assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 2 "Showtime", experience-designer build, chunk 1: StarterGui.ShowGui (FD6) and its
-- Letterbox (spec 4.1). Creates ShowGui when missing and resets its properties and its ten FD6 test-hook
-- attributes, keeping every other child (chunks 2-4 replace their own blocks by name); replaces
-- ShowGui.Letterbox by name. Everything ships hidden: Showtime (luau-scripter S4) shows it. Every
-- GuiObject is Active false, so taps fall through to TapGui.TapZone (DisplayOrder 0). Text sizes are fixed
-- px at the 844x390 reference (TextScaled false), never below Ui.MinTextPx. Idempotent.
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

local LABELS = Font.new(Ui.FontLabels, Enum.FontWeight.Bold)
local BAR_HEIGHT = 0.08 -- FD6: TopBar and BottomBar are each (1, 0.08)
local SKIP_TEXT_SIZE = 14 -- spec 4.1: Sarpanch Bold 14
local SKIP_TRANSPARENCY = 0.3 -- ChromeShade at TextTransparency 0.3
local SKIP_AFTER_SECONDS = 0.8 -- the hint appears this long after the bars (the song's last taps never read as a skip)
assert(SKIP_TEXT_SIZE >= Ui.MinTextPx, "SkipHint below Ui.MinTextPx")

-- FD6 test hooks (ClientState.hookAttribute); Showtime is their only writer at run time.
local HOOKS = {
	ShowtimeLast = "",
	ShowtimePlayed = 0,
	ShowtimeState = "Idle",
	CountInShown = 0,
	TickerShown = 0,
	ZoneOn = false,
	DjLoop = "",
	TrophiesRisen = 0,
	CameraShots = 0,
	CameraFades = 0,
}

local showGui = StarterGui:FindFirstChild("ShowGui")
if showGui and not showGui:IsA("ScreenGui") then
	showGui:Destroy()
	showGui = nil
end
if showGui == nil then
	showGui = new("ScreenGui", { Name = "ShowGui" })
end
showGui.DisplayOrder = 2
showGui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
showGui.ResetOnSpawn = false
showGui.Enabled = true
showGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
for name, value in HOOKS do
	showGui:SetAttribute(name, value)
end

local old = showGui:FindFirstChild("Letterbox")
if old then
	old:Destroy()
end
local letterbox = new("Frame", {
	Name = "Letterbox",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Active = false,
	Visible = false,
	ZIndex = 1,
})
-- Solid NightInk bars, no stroke or corner. In: slide from off-screen (TopBar from Y -BAR_HEIGHT, BottomBar
-- from Y 1 + BAR_HEIGHT) with Motion.Settle; out: Motion.Leave; Reduced Motion: fade BackgroundTransparency.
new("Frame", {
	Name = "TopBar",
	AnchorPoint = Vector2.new(0, 0),
	Position = UDim2.fromScale(0, 0),
	Size = UDim2.fromScale(1, BAR_HEIGHT),
	BackgroundColor3 = hex("NightInk"),
	BackgroundTransparency = 0,
	BorderSizePixel = 0,
	Active = false,
	ZIndex = 1,
}, letterbox)
local bottomBar = new("Frame", {
	Name = "BottomBar",
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.fromScale(0, 1),
	Size = UDim2.fromScale(1, BAR_HEIGHT),
	BackgroundColor3 = hex("NightInk"),
	BackgroundTransparency = 0,
	BorderSizePixel = 0,
	Active = false,
	ZIndex = 1,
}, letterbox)
local skip = new("TextLabel", {
	Name = "SkipHint",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(0.5, 1),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Active = false,
	Visible = false, -- long versions only, ShowAfterSeconds after the bars
	Text = copy("ShowSkip", "TAP TO SKIP"),
	FontFace = LABELS,
	TextSize = SKIP_TEXT_SIZE,
	TextScaled = false,
	TextWrapped = false,
	TextColor3 = hex("ChromeShade"),
	TextTransparency = SKIP_TRANSPARENCY,
	ZIndex = 2,
}, bottomBar)
skip:SetAttribute("ShowAfterSeconds", SKIP_AFTER_SECONDS)

letterbox.Parent = showGui
if showGui.Parent ~= StarterGui then
	showGui.Parent = StarterGui
end

local attrs = {}
for name, value in showGui:GetAttributes() do
	table.insert(attrs, name .. "=" .. tostring(value))
end
table.sort(attrs)
return string.format(
	"ShowGui DO=%d insets=%s reset=%s enabled=%s children=%d | Letterbox %d descendants | attrs %s",
	showGui.DisplayOrder,
	tostring(showGui.ScreenInsets),
	tostring(showGui.ResetOnSpawn),
	tostring(showGui.Enabled),
	#showGui:GetChildren(),
	#letterbox:GetDescendants(),
	table.concat(attrs, " ")
)
