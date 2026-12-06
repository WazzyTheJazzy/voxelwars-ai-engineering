assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 2 "Showtime", experience-designer build, chunk 9: the screen close-up frames (FD6 "Screen
-- close-ups", spec 4.4) in the four ReplicatedStorage.Assets.GearPreview copies: ledpanels and jumbotrons
-- ScreenL/ScreenR.PanelGui and ScreenL/ScreenR.JumboGui each get Show (Frame, Visible false, Size (1, 1),
-- ZIndex 10) with ShowBack, ShowView and ShowCaption, identical to chunk 8's template frames (template =
-- preview; this file differs from chunk 8 only in ROOT and this header). HoloShop disables SurfaceGuis in its
-- hologram clones, so these never show on a hologram.
-- Replaces each Show by name; nothing else in the screens changes (StageFx reads Eq/Safe by name only).
-- ShowView is square (SizeConstraint RelativeXX, 0.88 of the screen width) so the Hud icon framing rule
-- (Ui.IconFov, IconFill, IconPitchDegrees) frames the piece without cropping; the view and the caption are
-- centred as one block on each portrait screen (PanelGui 340x644 px, JumboGui 338x578 px). Lit like VOLT's
-- RivalView (Balance.Boss.View*). No parts are added.
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ROOT = ReplicatedStorage:FindFirstChild("Assets") and ReplicatedStorage.Assets:FindFirstChild("GearPreview")
assert(ROOT, "ReplicatedStorage.Assets.GearPreview is missing")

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
local Boss = Balance.Boss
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
local VIEW_WIDTH = 0.88 -- the same side margins as Eq and Safe
local direction = Boss.ViewLightDirection
-- Per screen GUI: the view's centre Y, the caption's centre Y and height (Scale), the caption text size.
local LAYOUT = {
	PanelGui = { viewY = 0.441, captionY = 0.745, captionH = 0.106, textSize = 60 },
	JumboGui = { viewY = 0.438, captionY = 0.771, captionH = 0.111, textSize = 56 },
}
local SCREENS = {
	{ gear = "ledpanels", gui = "PanelGui" },
	{ gear = "jumbotrons", gui = "JumboGui" },
}

local function buildShow(surface, layout)
	local old = surface:FindFirstChild("Show")
	if old then
		old:Destroy()
	end
	local show = new("Frame", {
		Name = "Show",
		Position = UDim2.fromScale(0, 0),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = false,
		Visible = false,
		ZIndex = 10,
	})
	new("Frame", {
		Name = "ShowBack",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = hex("NightInk"),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 1,
	}, show)
	local view = new("ViewportFrame", {
		Name = "ShowView",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, layout.viewY),
		Size = UDim2.fromScale(VIEW_WIDTH, VIEW_WIDTH),
		SizeConstraint = Enum.SizeConstraint.RelativeXX,
		BackgroundColor3 = hex("StagePurple"),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Active = false,
		Ambient = Color3.fromHex(Boss.ViewAmbient),
		LightColor = Color3.fromHex(Boss.ViewLightColor),
		LightDirection = Vector3.new(direction[1], direction[2], direction[3]),
		ZIndex = 2,
	}, show)
	view:SetAttribute("TurnRevPerSecond", 0.15)
	new("UICorner", { Name = "Corner", CornerRadius = UDim.new(0, 24) }, view)
	new("TextLabel", {
		Name = "ShowCaption",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, layout.captionY),
		Size = UDim2.fromScale(VIEW_WIDTH, layout.captionH),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = false,
		Text = copy("ShowScreenNew", "NEW"),
		FontFace = LABELS,
		TextSize = layout.textSize,
		TextScaled = false,
		TextWrapped = false,
		TextColor3 = hex("PerfectGold"),
		ZIndex = 3,
	}, show)
	show.Parent = surface
	return show
end

local built = {}
for _, entry in SCREENS do
	local model = ROOT:FindFirstChild(entry.gear)
	assert(model, ROOT:GetFullName() .. "." .. entry.gear .. " is missing")
	for _, screenName in { "ScreenL", "ScreenR" } do
		local screen = model:FindFirstChild(screenName)
		local surface = screen and screen:FindFirstChild(entry.gui)
		assert(surface and surface:IsA("SurfaceGui"), model:GetFullName() .. "." .. screenName .. "." .. entry.gui .. " is missing")
		local show = buildShow(surface, LAYOUT[entry.gui])
		table.insert(built, surface:GetFullName() .. ".Show (" .. #show:GetDescendants() .. ")")
	end
end
return table.concat(built, "\n")
