assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- Giant Pumpkin v2 Drop 4.1 "The fair comes alive", experience-designer build (2026-10-16), write chunk 09:
-- ReplicatedStorage.Assets.Ui.FolkBadge (architecture B6, UI Brief "Role badge"): the wooden name tag the fair's named
-- people wear instead of a name tag (the Humanoid's own display goes off). A pixel-sized BillboardGui (150 x 62), so its
-- 16 px name and 14 px role read the same at any distance up to MaxDistance 50; SizeOffset (0, 0.5) puts its bottom edge
-- on the anchor, StudsOffset (0, 2.3, 0) from the Head's centre clears the everyday hats (+1.7 at most) by default, and
-- FairFolk fits it per person (handoff). AlwaysOnTop false, so walls hide it; LightInfluence 0, so it reads at night.
-- Plate.{NameLabel, Role, SunHat}: NameLabel, not Name (a child named Name is shadowed by the Name property, chunk 06);
-- SunHat (hidden) is the podium plates' sun hat, tipped onto the tag's corner for the fair growers. Ships empty.
-- Refuses to run twice.
local RS = game:GetService("ReplicatedStorage")
local ui = RS:FindFirstChild("Assets") and RS.Assets:FindFirstChild("Ui")
if ui == nil then
	return "MISSING: ReplicatedStorage.Assets.Ui"
end
if ui:FindFirstChild("FolkBadge") then
	return "Assets.Ui.FolkBadge exists: skipped"
end
local NUNITO = "rbxasset://fonts/families/Nunito.json"
local HEAVY = Font.new(NUNITO, Enum.FontWeight.Heavy)
local BOLD = Font.new(NUNITO, Enum.FontWeight.Bold)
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
local function stroke(parent: Instance, colour: string, thickness: number)
	make("UIStroke", {
		Color = hex(colour),
		Thickness = thickness,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		LineJoinMode = Enum.LineJoinMode.Round,
	}, parent)
end

local badge = make("BillboardGui", {
	Name = "FolkBadge",
	Size = UDim2.fromOffset(150, 62),
	SizeOffset = Vector2.new(0, 0.5),
	StudsOffset = Vector3.new(0, 2.3, 0),
	MaxDistance = 50,
	AlwaysOnTop = false,
	LightInfluence = 0,
	Brightness = 1,
	Active = false,
	ClipsDescendants = false,
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	Enabled = true,
})
local shadow = make("Frame", {
	Name = "PlateShadow",
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -1),
	Size = UDim2.new(0.88, 0, 0, 40),
	BackgroundColor3 = hex("#4a2e1a"),
	BorderSizePixel = 0,
	ZIndex = 1,
}, badge)
make("UICorner", { CornerRadius = UDim.new(0, 8) }, shadow)
local plate = make("Frame", {
	Name = "Plate",
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -4),
	Size = UDim2.new(0.88, 0, 0, 40),
	BackgroundColor3 = hex("#ffffff"),
	BorderSizePixel = 0,
	ZIndex = 2,
}, badge)
make("UIGradient", { Name = "Grain", Color = ColorSequence.new(hex("#94613b"), hex("#7c5030")), Rotation = 90 }, plate)
make("UICorner", { CornerRadius = UDim.new(0, 8) }, plate)
stroke(plate, "#4a2e1a", 2)
for _, side in { { "NailLeft", UDim2.new(0, 7, 0.5, 0) }, { "NailRight", UDim2.new(1, -7, 0.5, 0) } } do
	local nail = make("Frame", {
		Name = side[1],
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = side[2],
		Size = UDim2.fromOffset(5, 5),
		BackgroundColor3 = hex("#c9a13b"),
		BorderSizePixel = 0,
		ZIndex = 3,
	}, plate)
	make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, nail)
end
make("TextLabel", {
	Name = "NameLabel",
	Position = UDim2.fromOffset(12, 4),
	Size = UDim2.new(1, -24, 0, 18),
	BackgroundTransparency = 1,
	FontFace = HEAVY,
	TextSize = 16,
	TextColor3 = hex("#fff3dc"),
	TextScaled = false,
	TextWrapped = false,
	TextTruncate = Enum.TextTruncate.AtEnd,
	TextXAlignment = Enum.TextXAlignment.Center,
	TextYAlignment = Enum.TextYAlignment.Center,
	Text = "",
	ZIndex = 3,
}, plate)
make("TextLabel", {
	Name = "Role",
	Position = UDim2.fromOffset(12, 22),
	Size = UDim2.new(1, -24, 0, 15),
	BackgroundTransparency = 1,
	FontFace = BOLD,
	TextSize = 14,
	TextColor3 = hex("#ffe7b5"),
	TextScaled = false,
	TextWrapped = false,
	TextTruncate = Enum.TextTruncate.AtEnd,
	TextXAlignment = Enum.TextXAlignment.Center,
	TextYAlignment = Enum.TextYAlignment.Center,
	Text = "",
	ZIndex = 3,
}, plate)
local hat = make("Frame", {
	Name = "SunHat",
	Position = UDim2.fromOffset(-8, -16),
	Size = UDim2.fromOffset(34, 24),
	Rotation = -14,
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Visible = false,
	ZIndex = 4,
}, plate)
local crown = make("Frame", {
	Name = "Crown",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.fromScale(0.5, 0.08),
	Size = UDim2.fromScale(0.56, 0.62),
	BackgroundColor3 = hex("#e2c25a"),
	BorderSizePixel = 0,
	ZIndex = 4,
}, hat)
make("UICorner", { CornerRadius = UDim.new(0.3, 0) }, crown)
stroke(crown, "#4a2e1a", 1.5)
make("Frame", {
	Name = "Band",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.fromScale(0.5, 0.46),
	Size = UDim2.fromScale(0.56, 0.16),
	BackgroundColor3 = hex("#5c9a3c"),
	BorderSizePixel = 0,
	ZIndex = 5,
}, hat)
local brim = make("Frame", {
	Name = "Brim",
	Position = UDim2.fromScale(0, 0.62),
	Size = UDim2.fromScale(1, 0.26),
	BackgroundColor3 = hex("#d9b84a"),
	BorderSizePixel = 0,
	ZIndex = 6,
}, hat)
make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, brim)
stroke(brim, "#4a2e1a", 1.5)

badge.Parent = ui
return string.format("built %s: %d descendants", badge:GetFullName(), #badge:GetDescendants())
