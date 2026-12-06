assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- v2-d3-03-arch.luau (experience-designer, giant-pumpkin v2 drop 3, build; execute_luau, Edit, in the Drop 3 layout; refuses to run twice)
-- Workspace.Map.FairPaths.FairArch.SignBoard.SignGui: the fair's name over the arch, on the board's Front face (model -Z, looking west down the
-- country road, the way the seed cart comes in). FairArch is a Drop 3 piece, so this GUI rides with it through undo and apply (no D3 mark).
-- StageService writes Text.ArchTitle ("Giant Pumpkin Weigh-Off") to SignGui.TitleLabel at boot; the label holds the same words as a sample.
-- Canvas: the 14 x 3 stud board at 50 px a stud = 700 x 150. Two lines of Luckiest Guy 70 (1.4 studs): "Giant Pumpkin" / "Weigh-Off", fair red with
-- the podium title's soft ink outline, inside a painted ink rule. The red SignFrame behind the board is the sign's border.
local board = workspace.Map.FairPaths.FairArch.SignBoard
assert(board:FindFirstChild("SignGui") == nil, "SignGui exists")
local LG = Font.new("rbxasset://fonts/families/LuckiestGuy.json", Enum.FontWeight.Regular)
local function make(class: string, props: { [string]: any }, parent: Instance?): any
	local i = Instance.new(class)
	for k, v in props do
		(i :: any)[k] = v
	end
	i.Parent = parent
	return i
end
local function hex(h: string): Color3
	return Color3.fromHex(h)
end
local g = make("SurfaceGui", { Name = "SignGui", Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 50,
	LightInfluence = 0.2, Brightness = 1.05, AlwaysOnTop = false, ZOffset = 0, ClipsDescendants = true, ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling, MaxDistance = 0 }, nil)
local rule = make("Frame", { Name = "Rule", Size = UDim2.new(1, -16, 1, -16), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
	BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 1 }, g)
make("UICorner", { CornerRadius = UDim.new(0, 8) }, rule)
make("UIStroke", { Name = "Stroke", Thickness = 4, Color = hex("#6e4527"), Transparency = 0.15, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, rule)
local title = make("TextLabel", { Name = "TitleLabel", Text = "Giant Pumpkin Weigh-Off", FontFace = LG, TextSize = 70, TextScaled = false, TextWrapped = true,
	LineHeight = 0.92, TextColor3 = hex("#c8473a"), TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Center,
	BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 3, Size = UDim2.new(1, -36, 1, -12), Position = UDim2.fromScale(0.5, 0.5),
	AnchorPoint = Vector2.new(0.5, 0.5) }, g)
make("UIStroke", { Name = "Outline", Thickness = 3, Color = hex("#4a2e1a"), Transparency = 0.45, ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual }, title)
g.Parent = board
task.wait()
return string.format("v2-d3-03-arch: %s canvas %dx%d, TitleLabel %dx%d, text %dx%d fits %s", g:GetFullName(), g.AbsoluteSize.X, g.AbsoluteSize.Y,
	title.AbsoluteSize.X, title.AbsoluteSize.Y, title.TextBounds.X, title.TextBounds.Y, tostring(title.TextFits))
