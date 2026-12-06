assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- Giant Pumpkin v2 Drop 4, experience-designer build (2026-10-15), replay file 3: MomentGui.PrizeBanner (architecture-v2-drop4
-- A2, UI Brief). The CardBanner's style (paper face, ink shadow 4 px down, #6e4527 stroke, corner 10, the picture overhanging
-- at the left, Luckiest Guy title over a Nunito Heavy detail) in the moment slot of the RibbonBanner and the ContestCard
-- (X 0.065, Y 0.305), slim enough to end above the thumbstick zone: 360 x 44 at 844x390 (bottom 162.9, shadow 166.9, zone top
-- 167.6) and 333.5 x 40.8 at 667x375 (bottom 155.2, zone top 162.6). The detail line holds "Tend it once a day · Grand
-- Weigh-Off Sat 28 Nov" (259 px at 14 px) at both sizes (box 286 px and 265 px). Ships hidden, empty, no picture; hook
-- BannerKind "". One execute_luau call, Edit. Refuses to run twice.
local moment = game:GetService("StarterGui").MomentGui
assert(moment:FindFirstChild("PrizeBanner") == nil, "PrizeBanner already built")

local LG = Font.new("rbxasset://fonts/families/LuckiestGuy.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
local NH = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Heavy, Enum.FontStyle.Normal)
local function hex(h: string): Color3 return Color3.fromHex(h) end
local function make(class: string, props: { [string]: any }, parent: Instance?): any
	local i = Instance.new(class)
	for k, v in props do (i :: any)[k] = v end
	if parent then i.Parent = parent end
	return i
end

local banner = make("Frame", {
	Name = "PrizeBanner", BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false, ZIndex = 5,
	Position = UDim2.new(0.065, 0, 0.305, 0), Size = UDim2.new(0.5, 0, 0.1128, 0),
}, nil)
banner:SetAttribute("BannerKind", "")
make("UIAspectRatioConstraint", { AspectRatio = 8.18, AspectType = Enum.AspectType.FitWithinMaxSize, DominantAxis = Enum.DominantAxis.Width }, banner)
make("UISizeConstraint", { MinSize = Vector2.new(0, 0), MaxSize = Vector2.new(491, 60) }, banner)
make("UIScale", { Name = "PopScale", Scale = 1 }, banner)
local shadow = make("Frame", { Name = "Shadow", BackgroundColor3 = hex("#4a2e1a"), BorderSizePixel = 0, Position = UDim2.new(0, 0, 0, 4), Size = UDim2.fromScale(1, 1), ZIndex = 1 }, banner)
make("UICorner", { CornerRadius = UDim.new(0, 10) }, shadow)
make("UIStroke", { Name = "Stroke", Color = hex("#4a2e1a"), Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, shadow)
local face = make("Frame", { Name = "Face", BackgroundColor3 = hex("#fbf3df"), BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 2 }, banner)
make("UICorner", { CornerRadius = UDim.new(0, 10) }, face)
make("UIStroke", { Name = "Stroke", Color = hex("#6e4527"), Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, face)
local portrait = make("ImageLabel", {
	Name = "Portrait", BackgroundTransparency = 1, BorderSizePixel = 0, Image = "", ScaleType = Enum.ScaleType.Fit,
	AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, -12, 1, 0), Size = UDim2.new(0.195, 0, 1.6, 0), ZIndex = 4,
}, banner)
portrait:SetAttribute("PortraitKey", "Items.Prize") -- default; a medal banner shows Items.Medal_<tier>
local title = make("TextLabel", {
	Name = "TitleLabel", Text = "", FontFace = LG, TextScaled = true, TextWrapped = true, TextColor3 = hex("#4a2e1a"),
	TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1, BorderSizePixel = 0,
	Position = UDim2.new(0.19, 0, 0.06, 0), Size = UDim2.new(0.795, 0, 0.5, 0), ZIndex = 3,
}, banner)
make("UITextSizeConstraint", { MinTextSize = 14, MaxTextSize = 22 }, title)
local detail = make("TextLabel", {
	Name = "DetailLabel", Text = "", FontFace = NH, TextScaled = true, TextWrapped = true, TextColor3 = hex("#6b5240"),
	TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1, BorderSizePixel = 0,
	Position = UDim2.new(0.19, 0, 0.57, 0), Size = UDim2.new(0.795, 0, 0.37, 0), ZIndex = 3,
}, banner)
make("UITextSizeConstraint", { MinTextSize = 14, MaxTextSize = 16 }, detail)
banner.Parent = moment
return string.format("built %s (%d descendants)", banner:GetFullName(), #banner:GetDescendants())
