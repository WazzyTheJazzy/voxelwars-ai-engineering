assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- Giant Pumpkin v2 Drop 4, experience-designer build (2026-10-15), replay file 4: StarterGui.SeasonGui (new ScreenGui,
-- DisplayOrder 30, ResetOnSpawn false, CoreUISafeInsets, like the stall and the satchel) holding FacePicker (architecture-v2-drop4
-- A5 S1, UI Brief). A small panel in the satchel's kit (its Shadow, Face and CloseButton cloned) that opens as a drawer on the
-- LEFT under the HUD row (x 16, y 120 at 844x390), so the player's giant in the middle of the screen stays in view while its
-- face changes: 244 x 220 on phones (MinSize), Title "Pick a lantern face" (static Copy.FaceTitle), a cream Inner with a 3 x 2
-- grid of Face1..Face6 (ImageButtons 65 x 67 px, in the world-builder's order smile, wink, stars, kitty, wow, sleepy; attribute
-- FaceIndex), each with its portrait (Items.Face_<id>, PortraitKey) and a hidden Selected ring, and the CloseButton (44 px)
-- inside the top-right corner. FacePicker ships hidden. One execute_luau call, Edit. Refuses to run twice.
local SG = game:GetService("StarterGui")
assert(SG:FindFirstChild("SeasonGui") == nil, "SeasonGui already built")
local satchel = SG.SatchelGui.Satchel

local LG = Font.new("rbxasset://fonts/families/LuckiestGuy.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
local function hex(h: string): Color3 return Color3.fromHex(h) end
local function make(class: string, props: { [string]: any }, parent: Instance?): any
	local i = Instance.new(class)
	for k, v in props do (i :: any)[k] = v end
	if parent then i.Parent = parent end
	return i
end
local portraitsSource = game:GetService("ReplicatedStorage").Shared.Config.Portraits.Source
local function itemImage(key: string): string
	local id = string.match(portraitsSource, "\n%s*" .. key .. " = (%d+)")
	assert(id, "Portraits.Items." .. key .. " not found")
	return "rbxassetid://" .. id
end
local FACES = { "smile", "wink", "stars", "kitty", "wow", "sleepy" } -- Content.LanternFaces order = face index

local gui = make("ScreenGui", {
	Name = "SeasonGui", DisplayOrder = 30, ResetOnSpawn = false, IgnoreGuiInset = false,
	ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Enabled = true,
}, nil)
local picker = make("Frame", {
	Name = "FacePicker", BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false, ZIndex = 1,
	AnchorPoint = Vector2.new(0, 0), Position = UDim2.new(0.019, 0, 0.1867, 0), Size = UDim2.new(0.45, 0, 0.6627, 0),
}, gui)
make("UIAspectRatioConstraint", { AspectRatio = 244 / 220, AspectType = Enum.AspectType.FitWithinMaxSize, DominantAxis = Enum.DominantAxis.Width }, picker)
make("UISizeConstraint", { MinSize = Vector2.new(244, 220), MaxSize = Vector2.new(329, 297) }, picker)
make("UIScale", { Name = "PopScale", Scale = 1 }, picker)
satchel.Shadow:Clone().Parent = picker
satchel.Face:Clone().Parent = picker
local title = make("TextLabel", {
	Name = "Title", Text = "Pick a lantern face", FontFace = LG, TextScaled = true, TextWrapped = true, TextColor3 = hex("#fff3dc"),
	TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1, BorderSizePixel = 0,
	Position = UDim2.new(0.06, 0, 0.04, 0), Size = UDim2.new(0.66, 0, 0.16, 0), ZIndex = 4,
}, picker)
make("UIStroke", { Name = "Outline", Color = hex("#4a2e1a"), Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual }, title)
make("UITextSizeConstraint", { MinTextSize = 14, MaxTextSize = 20 }, title)
local inner = make("Frame", {
	Name = "Inner", BackgroundColor3 = hex("#f3e3c3"), BorderSizePixel = 0, ZIndex = 3,
	Position = UDim2.new(0.04, 0, 0.245, 0), Size = UDim2.new(0.92, 0, 0.715, 0),
}, picker)
make("UICorner", { CornerRadius = UDim.new(0, 8) }, inner)
local faces = make("Frame", {
	Name = "Faces", BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 4,
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(0.94, 0, 0.92, 0),
}, inner)
make("UIGridLayout", {
	CellSize = UDim2.new(0.31, 0, 0.46, 0), CellPadding = UDim2.new(0.035, 0, 0.08, 0), FillDirection = Enum.FillDirection.Horizontal,
	FillDirectionMaxCells = 3, HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center,
	SortOrder = Enum.SortOrder.LayoutOrder,
}, faces)
for index, id in FACES do
	local button = make("ImageButton", {
		Name = "Face" .. index, BackgroundTransparency = 1, BorderSizePixel = 0, Image = "", AutoButtonColor = false,
		LayoutOrder = index, ZIndex = 4,
	}, faces)
	button:SetAttribute("FaceIndex", index)
	make("UIScale", { Name = "PressScale", Scale = 1 }, button)
	local shadow = make("Frame", { Name = "Shadow", BackgroundColor3 = hex("#4a2e1a"), BorderSizePixel = 0, Position = UDim2.new(0, 0, 0, 3), Size = UDim2.fromScale(1, 1), ZIndex = 4 }, button)
	make("UICorner", { CornerRadius = UDim.new(0, 12) }, shadow)
	local plate = make("Frame", { Name = "Face", BackgroundColor3 = hex("#fbf3df"), BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 5 }, button)
	make("UICorner", { CornerRadius = UDim.new(0, 12) }, plate)
	make("UIStroke", { Name = "Stroke", Color = hex("#6e4527"), Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, plate)
	local portrait = make("ImageLabel", {
		Name = "Portrait", BackgroundTransparency = 1, BorderSizePixel = 0, Image = itemImage("Face_" .. id), ScaleType = Enum.ScaleType.Fit,
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.86, 0.86), ZIndex = 6,
	}, button)
	portrait:SetAttribute("PortraitKey", "Items.Face_" .. id)
	local selected = make("Frame", {
		Name = "Selected", BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false, ZIndex = 7,
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 8, 1, 8),
	}, button)
	make("UICorner", { CornerRadius = UDim.new(0, 14) }, selected)
	make("UIStroke", { Name = "Stroke", Color = hex("#c8473a"), Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, selected)
end
local close = satchel.CloseButton:Clone()
close.AnchorPoint = Vector2.new(1, 0)
close.Position = UDim2.new(0.98, 0, 0.025, 0)
close.Size = UDim2.new(0, 0, 0.2, 0)
close.Parent = picker
gui.Parent = SG
return string.format("built %s (%d descendants; FacePicker %d)", gui:GetFullName(), #gui:GetDescendants(), #picker:GetDescendants())
