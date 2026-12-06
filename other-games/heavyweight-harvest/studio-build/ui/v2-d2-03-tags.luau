-- Giant Pumpkin v2 Drop 2, experience-designer build (2026-10-12), replay file 3 of 7: banner widths (#7/#8),
-- Assets.Ui.PlaceTag, WeighStamp.Medal and the WeightTag's Paper.Details.PlaceMedal, exactly as run in Studio
-- (one execute_luau call, Edit). Run after files 1-2.
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")

do -- chunk 6: banner widths (#7/#8) and ReplicatedStorage.Assets.Ui.PlaceTag (A3)
	local LG = Font.new("rbxasset://fonts/families/LuckiestGuy.json", Enum.FontWeight.Regular)
	local function make(class, props, parent)
		local i = Instance.new(class)
		for k, v in props do (i :: any)[k] = v end
		i.Parent = parent
		return i
	end
	local function hex(h) return Color3.fromHex(h) end
	local w = game.StarterGui.MomentGui.WeighIn
	for _, name in { "RibbonBanner", "CardBanner" } do
		local b = w[name]
		b.Size = UDim2.new(0.45, 0, b.Size.Y.Scale, b.Size.Y.Offset)
	end
	local ui = game.ReplicatedStorage.Assets.Ui
	assert(ui:FindFirstChild("PlaceTag") == nil, "PlaceTag exists")
	local tag = make("BillboardGui", { Name = "PlaceTag", Size = UDim2.fromOffset(184, 48), AlwaysOnTop = true, LightInfluence = 0, MaxDistance = 200,
		StudsOffsetWorldSpace = Vector3.new(-2, -3, -1.2), SizeOffset = Vector2.new(0, -0.5), Active = false, ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, nil)
	make("UIScale", { Name = "PopScale", Scale = 1 }, tag)
	make("Frame", { Name = "Cord", Size = UDim2.new(0.0163, 0, 0.229, 0), Position = UDim2.fromScale(0.5, 0), AnchorPoint = Vector2.new(0.5, 0),
		BackgroundColor3 = hex("#4a2e1a"), BackgroundTransparency = 0, BorderSizePixel = 0, ZIndex = 1 }, tag)
	local sh = make("Frame", { Name = "Shadow", Size = UDim2.fromScale(0.967, 0.729), Position = UDim2.fromScale(0.5, 0.271), AnchorPoint = Vector2.new(0.5, 0),
		BackgroundColor3 = hex("#4a2e1a"), BackgroundTransparency = 0, BorderSizePixel = 0, ZIndex = 1 }, tag)
	make("UICorner", { CornerRadius = UDim.new(0, 10) }, sh)
	local face = make("Frame", { Name = "Face", Size = UDim2.fromScale(0.967, 0.729), Position = UDim2.fromScale(0.5, 0.208), AnchorPoint = Vector2.new(0.5, 0),
		BackgroundColor3 = hex("#fbf3df"), BackgroundTransparency = 0, BorderSizePixel = 0, ZIndex = 2 }, tag)
	make("UICorner", { CornerRadius = UDim.new(0, 10) }, face)
	make("UIStroke", { Name = "Stroke", Thickness = 2.5, Color = hex("#6e4527"), ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, face)
	local medal = make("Frame", { Name = "Medal", Visible = false, BackgroundTransparency = 1, ZIndex = 3, Size = UDim2.new(0, 0, 0.5625, 0),
		Position = UDim2.new(0.049, 0, 0.5625, 0), AnchorPoint = Vector2.new(0, 0.5) }, tag)
	make("UIAspectRatioConstraint", { AspectRatio = 1, AspectType = Enum.AspectType.ScaleWithParentSize, DominantAxis = Enum.DominantAxis.Height }, medal)
	local disc = make("Frame", { Name = "Disc", Size = UDim2.fromScale(1, 1), BackgroundColor3 = hex("#ef7d22"), BackgroundTransparency = 0, BorderSizePixel = 0, ZIndex = 3 }, medal)
	make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, disc)
	make("UIStroke", { Name = "Stroke", Thickness = 2, Color = hex("#4a2e1a"), ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, disc)
	local centre = make("Frame", { Name = "Centre", Size = UDim2.fromScale(0.66, 0.66), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = hex("#fbf3df"), BackgroundTransparency = 0, BorderSizePixel = 0, ZIndex = 3 }, disc)
	make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, centre)
	make("TextLabel", { Name = "PlaceLabel", Text = "", FontFace = LG, TextSize = 16, TextScaled = false, TextColor3 = hex("#4a2e1a"), BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1), Position = UDim2.new(0.5, 0, 0.5, 1), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 4 }, medal)
	local entry = make("ImageLabel", { Name = "EntryIcon", Visible = false, Image = "rbxassetid://111271483259202", ScaleType = Enum.ScaleType.Fit,
		BackgroundTransparency = 1, ZIndex = 3, Size = UDim2.new(0, 0, 0.667, 0), Position = UDim2.new(0.038, 0, 0.5625, 0), AnchorPoint = Vector2.new(0, 0.5) }, tag)
	make("UIAspectRatioConstraint", { AspectRatio = 1, AspectType = Enum.AspectType.ScaleWithParentSize, DominantAxis = Enum.DominantAxis.Height }, entry)
	make("TextLabel", { Name = "TagLabel", Text = "", FontFace = LG, TextSize = 16, TextScaled = false, TextWrapped = false, TextColor3 = hex("#4a2e1a"),
		BackgroundTransparency = 1, ZIndex = 3, Size = UDim2.fromScale(0.761, 0.5), Position = UDim2.new(0.217, 0, 0.5625, 0), AnchorPoint = Vector2.new(0, 0.5) }, tag)
	tag.Parent = ui
end

do -- chunk 7: Assets.Ui.WeighStamp.Medal (A3 quick weigh-in) and the WeightTag's Paper.Details.PlaceMedal (A4)
	local LG = Font.new("rbxasset://fonts/families/LuckiestGuy.json", Enum.FontWeight.Regular)
	local function make(class, props, parent)
		local i = Instance.new(class)
		for k, v in props do (i :: any)[k] = v end
		i.Parent = parent
		return i
	end
	local function hex(h) return Color3.fromHex(h) end
	local function buildMedal(parent, name, props, labelSize, z)
		local medal = make("Frame", { Name = name, Visible = false, BackgroundTransparency = 1, ZIndex = z }, parent)
		for k, v in props do (medal :: any)[k] = v end
		make("UIAspectRatioConstraint", { AspectRatio = 1, AspectType = Enum.AspectType.ScaleWithParentSize, DominantAxis = Enum.DominantAxis.Height }, medal)
		local disc = make("Frame", { Name = "Disc", Size = UDim2.fromScale(1, 1), BackgroundColor3 = hex("#ef7d22"), BackgroundTransparency = 0, BorderSizePixel = 0, ZIndex = z }, medal)
		make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, disc)
		make("UIStroke", { Name = "Stroke", Thickness = 2, Color = hex("#4a2e1a"), ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, disc)
		local centre = make("Frame", { Name = "Centre", Size = UDim2.fromScale(0.66, 0.66), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = hex("#fbf3df"), BackgroundTransparency = 0, BorderSizePixel = 0, ZIndex = z }, disc)
		make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, centre)
		make("TextLabel", { Name = "PlaceLabel", Text = "", FontFace = LG, TextSize = labelSize, TextScaled = false, TextColor3 = hex("#4a2e1a"), BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1), Position = UDim2.new(0.5, 0, 0.5, 1), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = z + 1 }, medal)
		return medal
	end
	local stamp = game.ReplicatedStorage.Assets.Ui.WeighStamp
	assert(stamp:FindFirstChild("Medal") == nil, "stamp Medal exists")
	local wl = stamp.WeightLabel
	wl.Size = UDim2.new(0, 94, 0.6, 0)
	wl.Position = UDim2.new(0, 50, 0.5, 1)
	buildMedal(stamp, "Medal", { Size = UDim2.new(0, 0, 0.6, 0), Position = UDim2.new(1, -7, 0.5, 0), AnchorPoint = Vector2.new(1, 0.5) }, 16, 4)
	local details = game.ServerStorage.Templates.Pumpkin.Body.WeightTag.Paper.Details
	assert(details:FindFirstChild("PlaceMedal") == nil, "PlaceMedal exists")
	buildMedal(details, "PlaceMedal", { Size = UDim2.new(0, 0, 1.08, 0), Position = UDim2.new(1, 9, 0.5, 0), AnchorPoint = Vector2.new(0.5, 0.5) }, 14, 5)
end

return "v2-d2-03-tags: banners 0.45, PlaceTag, stamp Medal, PlaceMedal"
