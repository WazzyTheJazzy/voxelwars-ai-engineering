assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- Giant Pumpkin v2 Drop 4.1 "The fair comes alive", experience-designer build (2026-10-16), write chunk 02:
-- ReplicatedFirst.LoadingGui, its shell (architecture A2, A5, A6; UI Brief "Splash", "Skip", "Plain", Preload):
-- - the ScreenGui: ScreenInsets CoreUISafeInsets, DisplayOrder 101, ResetOnSpawn false; attribute Phase "Splash" (the
--   script writes "Done" before destroying it; FairClient's handshake reads it);
-- - Splash (visible at start): a drawn pumpkin (frames only), Title "Giant Pumpkin Weigh-Off" and Status "Loading the
--   fair", authored because they show before Content arrives;
-- - Plain (hidden): Label "Almost there…" (authored for the same reason);
-- - SkipButton (hidden until 1 s): the painted kit, pumpkin face, Label "Skip" (authored), at least 112 x 46;
-- - Preload (hidden): Slot01..Slot10, empty ImageLabels the script fills and hands to ContentProvider:PreloadAsync.
-- Text is fixed TextSize, wrapped, AutomaticSize Y where it can grow, never TextScaled (A6). Programme is chunks 03-05.
-- Refuses to run twice.
local RF = game:GetService("ReplicatedFirst")
if RF:FindFirstChild("LoadingGui") then
	return "ReplicatedFirst.LoadingGui exists: skipped"
end
local NUNITO = "rbxasset://fonts/families/Nunito.json"
local LUCKIEST = Font.fromEnum(Enum.Font.LuckiestGuy)
local HEAVY = Font.new(NUNITO, Enum.FontWeight.Heavy)
local function hex(h: string): Color3
	return Color3.fromHex(h)
end
local function make(class: string, props: { [string]: any }, parent: Instance?): any
	local inst = Instance.new(class)
	for key, value in props do
		(inst :: any)[key] = value
	end
	if parent then
		inst.Parent = parent
	end
	return inst
end
local function corner(parent: Instance, radius: UDim)
	make("UICorner", { CornerRadius = radius }, parent)
end
local function stroke(parent: Instance, colour: string, thickness: number, mode: Enum.ApplyStrokeMode?): UIStroke
	return make("UIStroke", {
		Color = hex(colour),
		Thickness = thickness,
		ApplyStrokeMode = mode or Enum.ApplyStrokeMode.Border,
		LineJoinMode = Enum.LineJoinMode.Round,
	}, parent)
end
local function outline(label: Instance, thickness: number)
	local s = stroke(label, "#4a2e1a", thickness, Enum.ApplyStrokeMode.Contextual)
	s.Name = "Outline"
end

local gui = make("ScreenGui", {
	Name = "LoadingGui",
	ResetOnSpawn = false,
	DisplayOrder = 101,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	Enabled = true,
})
gui.IgnoreGuiInset = false
gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets -- set after IgnoreGuiInset, which can rewrite it
gui:SetAttribute("Phase", "Splash")

-- Splash: the first frame, text and colour only.
local splash = make("Frame", {
	Name = "Splash",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Visible = true,
	ZIndex = 1,
}, gui)
local emblem = make("Frame", {
	Name = "Emblem",
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 0.5, -30),
	Size = UDim2.fromScale(0.3, 0.2),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ZIndex = 1,
}, splash)
make("UIAspectRatioConstraint", {
	AspectRatio = 1.25,
	AspectType = Enum.AspectType.FitWithinMaxSize,
	DominantAxis = Enum.DominantAxis.Width,
}, emblem)
make("UISizeConstraint", { MinSize = Vector2.new(60, 48), MaxSize = Vector2.new(100, 80) }, emblem)
local stem = make("Frame", {
	Name = "Stem",
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.fromScale(0.5, 0.22),
	Size = UDim2.fromScale(0.12, 0.26),
	BackgroundColor3 = hex("#5c9a3c"),
	BorderSizePixel = 0,
	ZIndex = 1,
}, emblem)
corner(stem, UDim.new(0.3, 0))
stroke(stem, "#4a2e1a", 2)
local leaf = make("Frame", {
	Name = "Leaf",
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.fromScale(0.54, 0.2),
	Size = UDim2.fromScale(0.22, 0.13),
	Rotation = -20,
	BackgroundColor3 = hex("#74b24f"),
	BorderSizePixel = 0,
	ZIndex = 1,
}, emblem)
corner(leaf, UDim.new(0.5, 0))
stroke(leaf, "#4a2e1a", 2)
for _, rib in { { "RibLeft", 0.33 }, { "RibRight", 0.67 } } do
	local f = make("Frame", {
		Name = rib[1],
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromScale(rib[2], 1),
		Size = UDim2.fromScale(0.46, 0.8),
		BackgroundColor3 = hex("#e08b25"),
		BorderSizePixel = 0,
		ZIndex = 2,
	}, emblem)
	corner(f, UDim.new(0.5, 0))
	stroke(f, "#4a2e1a", 2.5)
end
local middle = make("Frame", {
	Name = "Middle",
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.fromScale(0.5, 1),
	Size = UDim2.fromScale(0.5, 0.84),
	BackgroundColor3 = hex("#ef7d22"),
	BorderSizePixel = 0,
	ZIndex = 3,
}, emblem)
corner(middle, UDim.new(0.5, 0))
stroke(middle, "#4a2e1a", 2.5)
local title = make("TextLabel", {
	Name = "Title",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.new(0.96, 0, 0, 44),
	AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundTransparency = 1,
	FontFace = LUCKIEST,
	TextSize = 40,
	TextColor3 = hex("#fff3dc"),
	TextWrapped = true,
	TextScaled = false,
	TextXAlignment = Enum.TextXAlignment.Center,
	TextYAlignment = Enum.TextYAlignment.Center,
	Text = "Giant Pumpkin Weigh-Off",
	ZIndex = 2,
}, splash)
outline(title, 3)
make("TextLabel", {
	Name = "Status",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0.5, 30),
	Size = UDim2.new(0.9, 0, 0, 20),
	AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundTransparency = 1,
	FontFace = HEAVY,
	TextSize = 16,
	TextColor3 = hex("#ffe7b5"),
	TextWrapped = true,
	TextScaled = false,
	TextXAlignment = Enum.TextXAlignment.Center,
	TextYAlignment = Enum.TextYAlignment.Center,
	Text = "Loading the fair",
	ZIndex = 2,
}, splash)

-- Plain: what an early Skip shows until the world can be shown.
local plain = make("Frame", {
	Name = "Plain",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Visible = false,
	ZIndex = 1,
}, gui)
local plainLabel = make("TextLabel", {
	Name = "Label",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.new(0.9, 0, 0, 28),
	AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundTransparency = 1,
	FontFace = LUCKIEST,
	TextSize = 22,
	TextColor3 = hex("#fff3dc"),
	TextWrapped = true,
	TextScaled = false,
	Text = "Almost there…",
	ZIndex = 2,
}, plain)
outline(plainLabel, 2)

-- SkipButton: the painted kit (Shadow + Face), a transparent holder, PressScale for the script's press.
local skip = make("ImageButton", {
	Name = "SkipButton",
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.new(1, -16, 1, -6),
	Size = UDim2.fromScale(0.12, 0.12),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	AutoButtonColor = false,
	Image = "",
	Selectable = true,
	Visible = false,
	ZIndex = 10,
}, gui)
make("UIAspectRatioConstraint", {
	AspectRatio = 2.45,
	AspectType = Enum.AspectType.FitWithinMaxSize,
	DominantAxis = Enum.DominantAxis.Width,
}, skip)
make("UISizeConstraint", { MinSize = Vector2.new(112, 46), MaxSize = Vector2.new(124, 50) }, skip)
make("UIScale", { Name = "PressScale", Scale = 1 }, skip)
local skipShadow = make("Frame", {
	Name = "Shadow",
	Position = UDim2.fromOffset(0, 3),
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = hex("#4a2e1a"),
	BorderSizePixel = 0,
	ZIndex = 10,
}, skip)
corner(skipShadow, UDim.new(0, 10))
stroke(skipShadow, "#4a2e1a", 3)
local skipFace = make("Frame", {
	Name = "Face",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = hex("#ffffff"),
	BorderSizePixel = 0,
	ZIndex = 11,
}, skip)
make("UIGradient", {
	Name = "Gradient",
	Color = ColorSequence.new(hex("#f7a04a"), hex("#ef7d22")),
	Rotation = 90,
}, skipFace)
corner(skipFace, UDim.new(0, 10))
stroke(skipFace, "#4a2e1a", 3)
make("TextLabel", {
	Name = "Label",
	Position = UDim2.fromOffset(0, 1),
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	FontFace = LUCKIEST,
	TextSize = 20,
	TextColor3 = hex("#4a2e1a"),
	TextWrapped = true,
	TextScaled = false,
	Text = "Skip",
	ZIndex = 12,
}, skip)

-- Preload: ImageLabels the script fills with each row's picture and icon, then preloads (never strings).
local preload = make("Frame", {
	Name = "Preload",
	Size = UDim2.fromOffset(1, 1),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Visible = false,
	ZIndex = 1,
}, gui)
for k = 1, 10 do
	make("ImageLabel", {
		Name = string.format("Slot%02d", k),
		Size = UDim2.fromOffset(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Image = "",
		ZIndex = 1,
	}, preload)
end

gui.Parent = RF
return string.format(
	"built %s: %d descendants, IgnoreGuiInset %s, ScreenInsets %s, DisplayOrder %d, ResetOnSpawn %s, Phase %s",
	gui:GetFullName(),
	#gui:GetDescendants(),
	tostring(gui.IgnoreGuiInset),
	gui.ScreenInsets.Name,
	gui.DisplayOrder,
	tostring(gui.ResetOnSpawn),
	tostring(gui:GetAttribute("Phase"))
)
