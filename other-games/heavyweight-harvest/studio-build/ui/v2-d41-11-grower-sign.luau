assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- Giant Pumpkin v2 Drop 4.1 "The fair comes alive", experience-designer build (2026-10-16), write chunk 11:
-- ReplicatedStorage.Assets.Ui.GrowerSign (architecture B3, UI Brief "Grower sign"): the overlay a free Prize bed's sign
-- wears while a fair grower's giant stands in it. It copies the bed's SignGui (report 140 2B, read in Studio by
-- v2-d41-00d): Face Front, PixelsPerStud 80 on the 6 x 3 BedSign (a 480 x 240 canvas; CanvasSize 800 x 600 as SignGui
-- stores it), LightInfluence 0.2, Brightness 1.05, the same wooden Board, brass nails, PanelShadow and cream Panel, and
-- the same DaysLabel (Nunito ExtraBold 44, ink). ZOffset 1, one above SignGui's 0, and every layer opaque, so the
-- server's "Prize bed" never shows through. Inside Panel: OwnerLabel ("Rosie's Prize Pumpkin", Nunito Heavy, fair red),
-- the GrowerMark row (the podium plates' SunHat beside "Fair grower", Nunito ExtraBold 32, fair red) and DaysLabel.
-- The one size that departs from SignGui: OwnerLabel is one line at 52 px, not two at 76, because a third line (the
-- honesty mark) does not fit under a two-line owner at 76 and the days line at 44 on a 208 px panel (measured by
-- v2-d41-00f and 00g: "Mabel's Prize Pumpkin" is 425 px of 440 at 52). Ships with every label empty. Refuses to run twice.
local RS = game:GetService("ReplicatedStorage")
local ui = RS:FindFirstChild("Assets") and RS.Assets:FindFirstChild("Ui")
if ui == nil then
	return "MISSING: ReplicatedStorage.Assets.Ui"
end
if ui:FindFirstChild("GrowerSign") then
	return "Assets.Ui.GrowerSign exists: skipped"
end
local NUNITO = "rbxasset://fonts/families/Nunito.json"
local HEAVY = Font.new(NUNITO, Enum.FontWeight.Heavy)
local EXTRABOLD = Font.new(NUNITO, Enum.FontWeight.ExtraBold)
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
local function stroke(parent: Instance, thickness: number)
	make("UIStroke", {
		Color = hex("#4a2e1a"),
		Thickness = thickness,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		LineJoinMode = Enum.LineJoinMode.Round,
	}, parent)
end

local sign = make("SurfaceGui", {
	Name = "GrowerSign",
	Face = Enum.NormalId.Front,
	SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
	PixelsPerStud = 80,
	CanvasSize = Vector2.new(800, 600),
	LightInfluence = 0.2,
	Brightness = 1.05,
	AlwaysOnTop = false,
	ZOffset = 1,
	MaxDistance = 0,
	ClipsDescendants = true,
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	Enabled = true,
})
local board = make("Frame", {
	Name = "Board",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = hex("#ffffff"),
	BackgroundTransparency = 0,
	BorderSizePixel = 0,
	ZIndex = 1,
}, sign)
make("UIGradient", { Name = "Gradient", Color = ColorSequence.new(hex("#94613b"), hex("#7c5030")), Rotation = 90 }, board)
for k, at in { { 0.0125, 0.025 }, { 0.9667, 0.025 }, { 0.0125, 0.9333 }, { 0.9667, 0.9333 } } do
	local nail = make("Frame", {
		Name = "Nail" .. k,
		Position = UDim2.fromScale(at[1], at[2]),
		Size = UDim2.fromScale(0.0208, 0.0417),
		BackgroundColor3 = hex("#c9a13b"),
		BorderSizePixel = 0,
		ZIndex = 3,
	}, sign)
	corner(nail, UDim.new(0.5, 0))
	stroke(nail, 1.5)
end
local panelShadow = make("Frame", {
	Name = "PanelShadow",
	Position = UDim2.fromScale(0.0333, 0.0667),
	Size = UDim2.fromScale(0.9333, 0.8667),
	BackgroundColor3 = hex("#4a2e1a"),
	BackgroundTransparency = 0.45,
	BorderSizePixel = 0,
	ZIndex = 3,
}, sign)
corner(panelShadow, UDim.new(0, 10))
local panel = make("Frame", {
	Name = "Panel",
	Position = UDim2.fromScale(0.0333, 0.05),
	Size = UDim2.fromScale(0.9333, 0.8667),
	BackgroundColor3 = hex("#f3e3c3"),
	BackgroundTransparency = 0,
	BorderSizePixel = 0,
	ZIndex = 4,
}, sign)
corner(panel, UDim.new(0, 10))
stroke(panel, 3)
make("TextLabel", {
	Name = "OwnerLabel",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.fromScale(0.5, 0.106),
	Size = UDim2.fromScale(0.982, 0.288),
	BackgroundTransparency = 1,
	FontFace = HEAVY,
	TextSize = 52,
	TextColor3 = hex("#c8473a"),
	TextScaled = false,
	TextWrapped = false,
	TextTruncate = Enum.TextTruncate.AtEnd,
	TextXAlignment = Enum.TextXAlignment.Center,
	TextYAlignment = Enum.TextYAlignment.Center,
	Text = "",
	ZIndex = 5,
}, panel)
local hat = make("Frame", {
	Name = "SunHat",
	Position = UDim2.fromScale(0.299, 0.4615),
	Size = UDim2.fromScale(0.0893, 0.1346),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ZIndex = 5,
}, panel)
local crown = make("Frame", {
	Name = "Crown",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.fromScale(0.5, 0.06),
	Size = UDim2.fromScale(0.56, 0.62),
	BackgroundColor3 = hex("#e2c25a"),
	BorderSizePixel = 0,
	ZIndex = 5,
}, hat)
corner(crown, UDim.new(0.3, 0))
stroke(crown, 2)
make("Frame", {
	Name = "Band",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.fromScale(0.5, 0.44),
	Size = UDim2.fromScale(0.56, 0.16),
	BackgroundColor3 = hex("#5c9a3c"),
	BorderSizePixel = 0,
	ZIndex = 6,
}, hat)
local brim = make("Frame", {
	Name = "Brim",
	Position = UDim2.fromScale(0, 0.62),
	Size = UDim2.fromScale(1, 0.28),
	BackgroundColor3 = hex("#d9b84a"),
	BorderSizePixel = 0,
	ZIndex = 7,
}, hat)
corner(brim, UDim.new(0.5, 0))
stroke(brim, 2)
make("TextLabel", {
	Name = "GrowerMark",
	Position = UDim2.fromScale(0.406, 0.442),
	Size = UDim2.fromScale(0.3, 0.173),
	BackgroundTransparency = 1,
	FontFace = EXTRABOLD,
	TextSize = 32,
	TextColor3 = hex("#c8473a"),
	TextScaled = false,
	TextWrapped = false,
	TextTruncate = Enum.TextTruncate.AtEnd,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Center,
	Text = "",
	ZIndex = 5,
}, panel)
make("TextLabel", {
	Name = "DaysLabel",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.fromScale(0.5, 0.673),
	Size = UDim2.fromScale(0.982, 0.221),
	BackgroundTransparency = 1,
	FontFace = EXTRABOLD,
	TextSize = 44,
	TextColor3 = hex("#4a2e1a"),
	TextScaled = false,
	TextWrapped = false,
	TextTruncate = Enum.TextTruncate.AtEnd,
	TextXAlignment = Enum.TextXAlignment.Center,
	TextYAlignment = Enum.TextYAlignment.Center,
	Text = "",
	ZIndex = 5,
}, panel)

sign.Parent = ui
return string.format("built %s: %d descendants", sign:GetFullName(), #sign:GetDescendants())
