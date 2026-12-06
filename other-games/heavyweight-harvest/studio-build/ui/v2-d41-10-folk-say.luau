assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- Giant Pumpkin v2 Drop 4.1 "The fair comes alive", experience-designer build (2026-10-16), write chunk 10:
-- ReplicatedStorage.Assets.Ui.FolkSay (architecture B5, UI Brief "Speech card"): the one pooled speech card for the fair's
-- people. Styled unlike player chat on purpose (an honesty marker): the fair's paper card with a brown border and brown
-- Nunito Heavy 16, never white with black text, and never in the chat window. A pixel-sized BillboardGui (260 x 170) on
-- the same anchor as FolkBadge (SizeOffset (0, 0.5), StudsOffset (0, 2.3, 0) from the Head's centre); the Card sits 66 px
-- up, above the badge, and grows from its bottom edge (AutomaticSize XY) to at most 236 px wide, so a 50-character line
-- takes two lines. Tail (a turned square) and TailCover (paper, hides the card's border where the tail joins) hang under
-- it. MaxDistance 40, AlwaysOnTop false (walls hide it), LightInfluence 0. Ships Enabled false with an empty Label.
-- Refuses to run twice.
local RS = game:GetService("ReplicatedStorage")
local ui = RS:FindFirstChild("Assets") and RS.Assets:FindFirstChild("Ui")
if ui == nil then
	return "MISSING: ReplicatedStorage.Assets.Ui"
end
if ui:FindFirstChild("FolkSay") then
	return "Assets.Ui.FolkSay exists: skipped"
end
local HEAVY = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Heavy)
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
local function stroke(parent: Instance)
	make("UIStroke", {
		Color = hex("#6e4527"),
		Thickness = 2.5,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		LineJoinMode = Enum.LineJoinMode.Round,
	}, parent)
end

local say = make("BillboardGui", {
	Name = "FolkSay",
	Size = UDim2.fromOffset(260, 170),
	SizeOffset = Vector2.new(0, 0.5),
	StudsOffset = Vector3.new(0, 2.3, 0),
	MaxDistance = 40,
	AlwaysOnTop = false,
	LightInfluence = 0,
	Brightness = 1,
	Active = false,
	ClipsDescendants = false,
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	Enabled = false,
})
local tail = make("Frame", {
	Name = "Tail",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 1, -66),
	Size = UDim2.fromOffset(14, 14),
	Rotation = 45,
	BackgroundColor3 = hex("#fbf3df"),
	BorderSizePixel = 0,
	ZIndex = 1,
}, say)
stroke(tail)
local card = make("Frame", {
	Name = "Card",
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -66),
	Size = UDim2.fromOffset(0, 0),
	AutomaticSize = Enum.AutomaticSize.XY,
	BackgroundColor3 = hex("#fbf3df"),
	BackgroundTransparency = 0,
	BorderSizePixel = 0,
	ZIndex = 2,
}, say)
make("UICorner", { CornerRadius = UDim.new(0, 10) }, card)
stroke(card)
local label = make("TextLabel", {
	Name = "Label",
	Size = UDim2.fromOffset(0, 0),
	AutomaticSize = Enum.AutomaticSize.XY,
	BackgroundTransparency = 1,
	FontFace = HEAVY,
	TextSize = 16,
	TextColor3 = hex("#4a2e1a"),
	TextScaled = false,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Center,
	TextYAlignment = Enum.TextYAlignment.Center,
	Text = "",
	ZIndex = 3,
}, card)
make("UIPadding", {
	PaddingTop = UDim.new(0, 6),
	PaddingBottom = UDim.new(0, 7),
	PaddingLeft = UDim.new(0, 12),
	PaddingRight = UDim.new(0, 12),
}, label)
make("UISizeConstraint", { MinSize = Vector2.new(0, 0), MaxSize = Vector2.new(236, 60) }, label)
make("Frame", {
	Name = "TailCover",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 1, -66),
	Size = UDim2.fromOffset(13, 7),
	BackgroundColor3 = hex("#fbf3df"),
	BorderSizePixel = 0,
	ZIndex = 3,
}, say)

say.Parent = ui
return string.format("built %s: %d descendants, Enabled %s", say:GetFullName(), #say:GetDescendants(), tostring(say.Enabled))
