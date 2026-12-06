assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- Giant Pumpkin v2 Drop 4, experience-designer build (2026-10-15), replay file 11: the field's server-written signs
-- (architecture-v2-drop4 UI Brief "World GUIs"; SeasonService.writeArchSign and writeBed find these exact Names). Only SurfaceGuis
-- are added, under the world-builder's existing parts; no part is created, moved, renamed or re-parented. They carry no D4 mark
-- and ride with their D4 unit (Entrance, PrizeBeds) through world/d4-90-install.luau's undo and apply.
--   Entrance.ArchSign.SignGui (Front, toward the north walk; 50 px/stud = 500 x 125): a cream panel on the wood board and
--     TitleLabel, Luckiest Guy 50 fair red with an ink outline, wrapping Text.FieldTitle to "Prize Pumpkin" / "Field" (1.0 stud
--     letters: 17-21 px on a phone at the FestivalPath gate front, 13-16 px 11 studs out on the walk).
--   PrizeBeds.Bed1..6.BedSign.SignGui (Front, toward the BedWalk; 80 px/stud = 480 x 240): the patch OwnerSign's wood board
--     (its Board cloned) with brass nails, a cream panel, OwnerLabel (Nunito Heavy 76, fair red, two lines at most, ends in
--     "..." past that: "Partydude896's" / "Prize Pumpkin") and DaysLabel (Nunito ExtraBold 46, ink: "Tended 12 days",
--     "Plant it here", "Final weight: 36,260 lbs"). 0.95-stud owner letters: 13-14 px on a phone from the BedWalk centre,
--     15-17 px two studs in front.
-- World labels use a fixed TextSize (a TextScaled world label can stay blank, cycle 12 #40). Texts ship empty (the server
-- writes them). One execute_luau call, Edit. Refuses to run twice.
local ff = workspace.Map.FestivalField
local arch = ff.Entrance.ArchSign
assert(arch:IsA("BasePart") and arch:FindFirstChild("SignGui") == nil, "ArchSign.SignGui already built")
for k = 1, 6 do
	local sign = ff.PrizeBeds["Bed" .. k].BedSign
	assert(sign:IsA("BasePart") and sign:FindFirstChild("SignGui") == nil, "Bed" .. k .. ".BedSign.SignGui already built")
end
local woodBoard = workspace.Map.Patches:FindFirstChild("OwnerSign", true).SignGui.Board -- the patch signs' wood (Frame + Gradient)

local LG = Font.new("rbxasset://fonts/families/LuckiestGuy.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
local NH = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Heavy, Enum.FontStyle.Normal)
local NXB = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.ExtraBold, Enum.FontStyle.Normal)
local function hex(h: string): Color3 return Color3.fromHex(h) end
local function make(class: string, props: { [string]: any }, parent: Instance?): any
	local i = Instance.new(class)
	for k, v in props do (i :: any)[k] = v end
	if parent then i.Parent = parent end
	return i
end
local function surface(pps: number): SurfaceGui
	return make("SurfaceGui", {
		Name = "SignGui", Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = pps,
		LightInfluence = 0.2, Brightness = 1.05, AlwaysOnTop = false, ZOffset = 0, ClipsDescendants = true, Active = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, nil)
end

-- The arch --------------------------------------------------------------------------------------------------------------
local archGui = surface(50)
local archPanel = make("Frame", { Name = "Panel", BackgroundColor3 = hex("#f3e3c3"), BorderSizePixel = 0, ZIndex = 1,
	Position = UDim2.new(0.008, 0, 0.032, 0), Size = UDim2.new(0.984, 0, 0.936, 0) }, archGui)
make("UICorner", { CornerRadius = UDim.new(0, 8) }, archPanel)
make("UIStroke", { Name = "Stroke", Color = hex("#4a2e1a"), Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, archPanel)
local archTitle = make("TextLabel", {
	Name = "TitleLabel", Text = "", FontFace = LG, TextScaled = false, TextSize = 50, TextWrapped = true, TextColor3 = hex("#c8473a"),
	BackgroundTransparency = 1, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 2),
	Size = UDim2.new(0.944, 0, 0.92, 0), ZIndex = 3,
}, archGui)
make("UIStroke", { Name = "Outline", Color = hex("#4a2e1a"), Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual }, archTitle)
archGui.Parent = arch

-- The bed signs ---------------------------------------------------------------------------------------------------------
local bedGui = surface(80)
local board = woodBoard:Clone()
board.Parent = bedGui
for n, at in { Vector2.new(0.0125, 0.025), Vector2.new(0.9667, 0.025), Vector2.new(0.0125, 0.9333), Vector2.new(0.9667, 0.9333) } do
	local nail = make("Frame", { Name = "Nail" .. n, BackgroundColor3 = hex("#c9a13b"), BorderSizePixel = 0, ZIndex = 3,
		Position = UDim2.new(at.X, 0, at.Y, 0), Size = UDim2.new(0.0208, 0, 0.0417, 0) }, bedGui)
	make("UICorner", { Name = "Corner", CornerRadius = UDim.new(0.5, 0) }, nail)
	make("UIStroke", { Name = "Stroke", Color = hex("#4a2e1a"), Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, nail)
end
local panelShadow = make("Frame", { Name = "PanelShadow", BackgroundColor3 = hex("#4a2e1a"), BackgroundTransparency = 0.45, BorderSizePixel = 0,
	ZIndex = 3, Position = UDim2.new(0.0333, 0, 0.0833, 0), Size = UDim2.new(0.9333, 0, 0.85, 0) }, bedGui)
make("UICorner", { Name = "Corner", CornerRadius = UDim.new(0, 10) }, panelShadow)
local panel = make("Frame", { Name = "Panel", BackgroundColor3 = hex("#f3e3c3"), BorderSizePixel = 0, ZIndex = 4,
	Position = UDim2.new(0.0333, 0, 0.0667, 0), Size = UDim2.new(0.9333, 0, 0.85, 0) }, bedGui)
make("UICorner", { Name = "Corner", CornerRadius = UDim.new(0, 10) }, panel)
make("UIStroke", { Name = "Stroke", Color = hex("#4a2e1a"), Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, panel)
make("TextLabel", {
	Name = "OwnerLabel", Text = "", FontFace = NH, TextScaled = false, TextSize = 76, TextWrapped = true,
	TextTruncate = Enum.TextTruncate.AtEnd, TextColor3 = hex("#c8473a"), BackgroundTransparency = 1, BorderSizePixel = 0,
	AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.07, 0), Size = UDim2.new(0.9, 0, 0.64, 0), ZIndex = 6,
}, bedGui)
make("TextLabel", {
	Name = "DaysLabel", Text = "", FontFace = NXB, TextScaled = false, TextSize = 46, TextWrapped = false,
	TextTruncate = Enum.TextTruncate.AtEnd, TextColor3 = hex("#4a2e1a"), BackgroundTransparency = 1, BorderSizePixel = 0,
	AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.715, 0), Size = UDim2.new(0.9, 0, 0.195, 0), ZIndex = 6,
}, bedGui)
for k = 1, 6 do
	bedGui:Clone().Parent = ff.PrizeBeds["Bed" .. k].BedSign
end
local count = #archGui:GetDescendants() + 1
for k = 1, 6 do count += #ff.PrizeBeds["Bed" .. k].BedSign.SignGui:GetDescendants() + 1 end
bedGui:Destroy()
return string.format("ArchSign.SignGui + 6 BedSign.SignGui built: %d instances under Workspace.Map", count)
