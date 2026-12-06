-- Giant Pumpkin v2 Drop 2, experience-designer build (2026-10-12), replay file 1 of 7: HudGui.RoundMarker and
-- GoalChip.Progress.Ghost/Flag. These are the exact chunks run in Studio, in order (one execute_luau call, Edit). They
-- refuse to run twice (asserts). After files 1-6, run v2-d2-07-fixes.luau (the measured fix passes), then
-- v2-d2-99-verify.luau (read-only). GUI properties are not in the script mirror: this is the rebuild path.
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")

do -- chunk 1: HudGui.RoundMarker shell (board B1 strip; architecture-v2-drop2 A2, C4)
	local function make(class, props, parent)
		local i = Instance.new(class)
		for k, v in props do (i :: any)[k] = v end
		i.Parent = parent
		return i
	end
	local function hex(h) return Color3.fromHex(h) end
	local hud = game.StarterGui.HudGui
	assert(hud:FindFirstChild("RoundMarker") == nil, "RoundMarker exists")
	local m = make("ImageButton", {
		Name = "RoundMarker", Image = "", BackgroundTransparency = 1, AutoButtonColor = false, Visible = false,
		Size = UDim2.new(0.1303, 0, 0.1506, 0), Position = UDim2.new(0.7524, 15, 0.0181, 0), AnchorPoint = Vector2.new(0, 0),
		ZIndex = 1, BorderSizePixel = 0,
	}, nil)
	m:SetAttribute("LanternsLit", 0)
	m:SetAttribute("MarkerPlace", 0)
	m:SetAttribute("UiSkipAnim", true) -- one UIScale (PopScale): the Hud plays UiTap and the pop itself
	make("UIAspectRatioConstraint", { AspectRatio = 2.2 }, m)
	make("UISizeConstraint", { MinSize = Vector2.new(96.8, 44), MaxSize = Vector2.new(148.5, 67.5) }, m)
	make("UIScale", { Name = "PopScale", Scale = 1 }, m)
	local glow = make("Frame", { Name = "Glow", Size = UDim2.new(1, 14, 1, 14), Position = UDim2.new(0.5, 0, 0.5, 1), AnchorPoint = Vector2.new(0.5, 0.5),
		ZIndex = 0, Visible = false, BackgroundColor3 = hex("#ffd65a"), BackgroundTransparency = 0.45, BorderSizePixel = 0 }, m)
	make("UICorner", { CornerRadius = UDim.new(0, 16) }, glow)
	make("UIStroke", { Name = "Stroke", Thickness = 3, Color = hex("#fff4b0"), ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, glow)
	local shadow = make("Frame", { Name = "Shadow", Size = UDim2.fromScale(1, 1), Position = UDim2.new(0, 0, 0, 3), ZIndex = 1,
		BackgroundColor3 = hex("#4a2e1a"), BackgroundTransparency = 0, BorderSizePixel = 0 }, m)
	make("UICorner", { CornerRadius = UDim.new(0, 12) }, shadow)
	make("UIStroke", { Name = "Stroke", Thickness = 3, Color = hex("#4a2e1a"), ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, shadow)
	local face = make("Frame", { Name = "Face", Size = UDim2.fromScale(1, 1), ZIndex = 2, BackgroundColor3 = hex("#ffffff"), BackgroundTransparency = 0, BorderSizePixel = 0 }, m)
	make("UICorner", { CornerRadius = UDim.new(0, 12) }, face)
	make("UIStroke", { Name = "Stroke", Thickness = 3, Color = hex("#4a2e1a"), ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, face)
	make("UIGradient", { Rotation = 90, Color = ColorSequence.new(hex("#94613b"), hex("#7c5030")) }, face)
	local bell = make("ImageLabel", { Name = "Bell", Image = "rbxassetid://109597020717522", ScaleType = Enum.ScaleType.Fit, BackgroundTransparency = 1,
		Size = UDim2.new(0, 0, 0.68, 0), Position = UDim2.new(0.06, 0, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), ZIndex = 3 }, m)
	make("UIAspectRatioConstraint", { AspectRatio = 1, AspectType = Enum.AspectType.ScaleWithParentSize, DominantAxis = Enum.DominantAxis.Height }, bell)
	m.Parent = hud
end

do -- chunk 2: RoundMarker.Medal, EntryIcon, Lanterns.Lantern1..5
	local LG = Font.new("rbxasset://fonts/families/LuckiestGuy.json", Enum.FontWeight.Regular)
	local function make(class, props, parent)
		local i = Instance.new(class)
		for k, v in props do (i :: any)[k] = v end
		i.Parent = parent
		return i
	end
	local function hex(h) return Color3.fromHex(h) end
	local function heightAspect(parent, ratio)
		make("UIAspectRatioConstraint", { AspectRatio = ratio, AspectType = Enum.AspectType.ScaleWithParentSize, DominantAxis = Enum.DominantAxis.Height }, parent)
	end
	local m = game.StarterGui.HudGui.RoundMarker
	local medal = make("Frame", { Name = "Medal", Visible = false, BackgroundTransparency = 1, Size = UDim2.new(0, 0, 0.62, 0),
		Position = UDim2.new(0.075, 0, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), ZIndex = 3 }, m)
	heightAspect(medal, 1)
	local disc = make("Frame", { Name = "Disc", Size = UDim2.fromScale(1, 1), BackgroundColor3 = hex("#ef7d22"), BackgroundTransparency = 0, BorderSizePixel = 0, ZIndex = 3 }, medal)
	make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, disc)
	make("UIStroke", { Name = "Stroke", Thickness = 2, Color = hex("#4a2e1a"), ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, disc)
	local centre = make("Frame", { Name = "Centre", Size = UDim2.fromScale(0.64, 0.64), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = hex("#fbf3df"), BackgroundTransparency = 0, BorderSizePixel = 0, ZIndex = 3 }, disc)
	make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, centre)
	local pl = make("TextLabel", { Name = "PlaceLabel", Text = "", FontFace = LG, TextScaled = true, TextColor3 = hex("#4a2e1a"), BackgroundTransparency = 1,
		Size = UDim2.fromScale(0.62, 0.62), Position = UDim2.new(0.5, 0, 0.5, 1), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 4 }, medal)
	make("UITextSizeConstraint", { MinTextSize = 14, MaxTextSize = 24 }, pl)
	local entry = make("ImageLabel", { Name = "EntryIcon", Visible = false, Image = "rbxassetid://111271483259202", ScaleType = Enum.ScaleType.Fit,
		BackgroundTransparency = 1, Size = UDim2.new(0, 0, 0.74, 0), Position = UDim2.new(0.05, 0, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), ZIndex = 3 }, m)
	heightAspect(entry, 1)
	local lanterns = make("Frame", { Name = "Lanterns", BackgroundTransparency = 1, Size = UDim2.new(0.545, 0, 0.3, 0),
		Position = UDim2.new(0.4, 0, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), ZIndex = 3 }, m)
	make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0.04, 0), HorizontalAlignment = Enum.HorizontalAlignment.Left,
		VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, lanterns)
	make("UIScale", { Name = "PulseScale", Scale = 1 }, lanterns)
	local l1 = make("Frame", { Name = "Lantern1", LayoutOrder = 1, Size = UDim2.new(0.168, 0, 1, 0), BackgroundColor3 = hex("#6e5a46"),
		BackgroundTransparency = 0, BorderSizePixel = 0, ZIndex = 3 }, lanterns)
	make("UICorner", { CornerRadius = UDim.new(0.25, 0) }, l1)
	make("Frame", { Name = "CapTop", Size = UDim2.new(1.2, 0, 0.16, 0), Position = UDim2.fromScale(0.5, 0), AnchorPoint = Vector2.new(0.5, 0),
		BackgroundColor3 = hex("#4a2e1a"), BackgroundTransparency = 0, BorderSizePixel = 0, ZIndex = 4 }, l1)
	make("Frame", { Name = "CapBottom", Size = UDim2.new(1.2, 0, 0.16, 0), Position = UDim2.fromScale(0.5, 1), AnchorPoint = Vector2.new(0.5, 1),
		BackgroundColor3 = hex("#4a2e1a"), BackgroundTransparency = 0, BorderSizePixel = 0, ZIndex = 4 }, l1)
	local flame = make("Frame", { Name = "Flame", Visible = false, Size = UDim2.fromScale(1, 0.7), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = hex("#ffc46b"), BackgroundTransparency = 0, BorderSizePixel = 0, ZIndex = 3 }, l1)
	make("UICorner", { CornerRadius = UDim.new(0.25, 0) }, flame)
	local core = make("Frame", { Name = "Core", Size = UDim2.fromScale(0.5, 0.58), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = hex("#fff0b8"), BackgroundTransparency = 0, BorderSizePixel = 0, ZIndex = 3 }, flame)
	make("UICorner", { CornerRadius = UDim.new(0.3, 0) }, core)
	for n = 2, 5 do
		local c = l1:Clone()
		c.Name = "Lantern" .. n
		c.LayoutOrder = n
		c.Parent = lanterns
	end
end

do -- chunk 3: HudGui.GoalChip.Progress.Ghost and Flag (buglist #20, A9)
	local function make(class, props, parent)
		local i = Instance.new(class)
		for k, v in props do (i :: any)[k] = v end
		i.Parent = parent
		return i
	end
	local function hex(h) return Color3.fromHex(h) end
	local progress = game.StarterGui.HudGui.GoalChip.Progress
	assert(progress:FindFirstChild("Ghost") == nil, "Ghost exists")
	local ghost = make("Frame", { Name = "Ghost", Visible = false, Size = UDim2.new(0, 0, 1, 0), Position = UDim2.fromScale(0, 0),
		BackgroundColor3 = hex("#d0453a"), BackgroundTransparency = 0.62, BorderSizePixel = 0, ZIndex = 2 }, progress)
	make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, ghost)
	local flag = make("Frame", { Name = "Flag", Visible = false, BackgroundTransparency = 1, Size = UDim2.new(0, 0, 2.3, 0),
		Position = UDim2.new(0, 0, 0.5, 0), AnchorPoint = Vector2.new(0.12, 0.6), ZIndex = 4 }, progress)
	make("UIAspectRatioConstraint", { AspectRatio = 0.62, AspectType = Enum.AspectType.ScaleWithParentSize, DominantAxis = Enum.DominantAxis.Height }, flag)
	make("Frame", { Name = "Pole", Size = UDim2.fromScale(0.25, 1), Position = UDim2.fromScale(0, 0), BackgroundColor3 = hex("#4a2e1a"),
		BackgroundTransparency = 0, BorderSizePixel = 0, ZIndex = 4 }, flag)
	make("Frame", { Name = "Pennant", Size = UDim2.fromScale(0.75, 0.42), Position = UDim2.fromScale(0.25, 0), BackgroundColor3 = hex("#4a2e1a"),
		BackgroundTransparency = 0, BorderSizePixel = 0, ZIndex = 4 }, flag)
end

return "v2-d2-01-hud: RoundMarker " .. #game.StarterGui.HudGui.RoundMarker:GetDescendants() .. " descendants; Ghost and Flag added"
