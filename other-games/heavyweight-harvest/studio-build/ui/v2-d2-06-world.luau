-- Giant Pumpkin v2 Drop 2, experience-designer build (2026-10-12), replay file 6 of 7: the world GUIs on world-builder's
-- parts: Podium.Plate1..3.PlateGui, TitleBoard.TitleGui, and RailFront/RailBack on all six RibbonRail boards, exactly as run
-- in Studio (one execute_luau call, Edit; split at the do-blocks if a call times out). Run after files 1-5;
-- v2-d2-07-fixes.luau centres each plate's medal and gives it its PopScale.
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")

do -- chunk 14: Hub.Podium.Plate1..3.PlateGui (C4: medal, name with an ellipsis, lbs; grower face and sun hat)
	local LG = Font.new("rbxasset://fonts/families/LuckiestGuy.json", Enum.FontWeight.Regular)
	local NH = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Heavy)
	local NXB = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.ExtraBold)
	local function make(class, props, parent)
		local i = Instance.new(class)
		for k, v in props do (i :: any)[k] = v end
		i.Parent = parent
		return i
	end
	local function hex(h) return Color3.fromHex(h) end
	local podium = workspace.Map.Hub.Podium
	assert(podium.Plate1:FindFirstChild("PlateGui") == nil, "PlateGui exists")
	local g = make("SurfaceGui", { Name = "PlateGui", Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 80,
		LightInfluence = 0.2, Brightness = 1.05, AlwaysOnTop = false, ZOffset = 0, ClipsDescendants = true, ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling, MaxDistance = 0 }, nil)
	local face = make("Frame", { Name = "Face", Size = UDim2.new(1, -12, 1, -12), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = hex("#fbf3df"), BackgroundTransparency = 0, BorderSizePixel = 0, ZIndex = 1 }, g)
	make("UICorner", { CornerRadius = UDim.new(0, 10) }, face)
	make("UIStroke", { Name = "Stroke", Thickness = 5, Color = hex("#6e4527"), ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, face)
	local medal = make("Frame", { Name = "Medal", BackgroundTransparency = 1, ZIndex = 2, Size = UDim2.new(0, 0, 0.74, 0),
		Position = UDim2.new(0.035, 0, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5) }, g)
	make("UIAspectRatioConstraint", { AspectRatio = 1, AspectType = Enum.AspectType.ScaleWithParentSize, DominantAxis = Enum.DominantAxis.Height }, medal)
	local disc = make("Frame", { Name = "Disc", Size = UDim2.fromScale(1, 1), BackgroundColor3 = hex("#ef7d22"), BackgroundTransparency = 0, BorderSizePixel = 0, ZIndex = 2 }, medal)
	make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, disc)
	make("UIStroke", { Name = "Stroke", Thickness = 5, Color = hex("#4a2e1a"), ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, disc)
	local centre = make("Frame", { Name = "Centre", Size = UDim2.fromScale(0.64, 0.64), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = hex("#fbf3df"), BackgroundTransparency = 0, BorderSizePixel = 0, ZIndex = 2 }, disc)
	make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, centre)
	make("TextLabel", { Name = "PlaceLabel", Text = "", FontFace = LG, TextSize = 48, TextScaled = false, TextColor3 = hex("#4a2e1a"), BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1), Position = UDim2.new(0.5, 0, 0.5, 3), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 3 }, medal)
	local hat = make("Frame", { Name = "SunHat", Visible = false, BackgroundTransparency = 1, ZIndex = 3, Size = UDim2.fromScale(0.15, 0.42),
		Position = UDim2.new(0.975, 0, 0.08, 0), AnchorPoint = Vector2.new(1, 0) }, g)
	local crown = make("Frame", { Name = "Crown", Size = UDim2.fromScale(0.56, 0.6), Position = UDim2.fromScale(0.5, 0.12), AnchorPoint = Vector2.new(0.5, 0),
		BackgroundColor3 = hex("#e2c25a"), BackgroundTransparency = 0, BorderSizePixel = 0, ZIndex = 3 }, hat)
	make("UICorner", { CornerRadius = UDim.new(0.3, 0) }, crown)
	make("UIStroke", { Name = "Stroke", Thickness = 2, Color = hex("#4a2e1a"), ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, crown)
	make("Frame", { Name = "Band", Size = UDim2.fromScale(0.56, 0.16), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0),
		BackgroundColor3 = hex("#5c9a3c"), BackgroundTransparency = 0, BorderSizePixel = 0, ZIndex = 4 }, hat)
	local brim = make("Frame", { Name = "Brim", Size = UDim2.fromScale(1, 0.24), Position = UDim2.fromScale(0, 0.66),
		BackgroundColor3 = hex("#d9b84a"), BackgroundTransparency = 0, BorderSizePixel = 0, ZIndex = 5 }, hat)
	make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, brim)
	make("UIStroke", { Name = "Stroke", Thickness = 2, Color = hex("#4a2e1a"), ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, brim)
	make("TextLabel", { Name = "NameLabel", Text = "", FontFace = NH, TextSize = 46, TextScaled = false, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd,
		TextColor3 = hex("#4a2e1a"), TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1, ZIndex = 3,
		Size = UDim2.fromScale(0.69, 0.47), Position = UDim2.fromScale(0.285, 0.07) }, g)
	make("TextLabel", { Name = "LbsLabel", Text = "", FontFace = NXB, TextSize = 38, TextScaled = false, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd,
		TextColor3 = hex("#6b5240"), TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1, ZIndex = 3,
		Size = UDim2.fromScale(0.69, 0.38), Position = UDim2.fromScale(0.285, 0.53) }, g)
	make("TextLabel", { Name = "EmptyLabel", Visible = false, Text = "", FontFace = NH, TextSize = 34, TextScaled = false, TextWrapped = true,
		TextColor3 = hex("#8a6f52"), TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1, ZIndex = 3,
		Size = UDim2.fromScale(0.69, 0.84), Position = UDim2.new(0.285, 0, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5) }, g)
	g.Parent = podium.Plate1
	for n, colour in { [2] = "#2aa89c", [3] = "#e3699b" } do
		local c = g:Clone()
		c.Medal.Disc.BackgroundColor3 = hex(colour)
		c.Parent = podium["Plate" .. n]
	end
end

do -- chunk 15: Hub.Podium.TitleBoard.TitleGui.TitleLabel (server writes Text.PodiumTitle once)
	local LG = Font.new("rbxasset://fonts/families/LuckiestGuy.json", Enum.FontWeight.Regular)
	local function make(class, props, parent)
		local i = Instance.new(class)
		for k, v in props do (i :: any)[k] = v end
		i.Parent = parent
		return i
	end
	local function hex(h) return Color3.fromHex(h) end
	local board = workspace.Map.Hub.Podium.TitleBoard
	assert(board:FindFirstChild("TitleGui") == nil, "TitleGui exists")
	local g = make("SurfaceGui", { Name = "TitleGui", Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 60,
		LightInfluence = 0.2, Brightness = 1.05, AlwaysOnTop = false, ZOffset = 0, ClipsDescendants = true, ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling, MaxDistance = 0 }, nil)
	make("Frame", { Name = "Board", Size = UDim2.fromScale(1, 1), BackgroundColor3 = hex("#6e4527"), BackgroundTransparency = 0, BorderSizePixel = 0, ZIndex = 1 }, g)
	local panel = make("Frame", { Name = "Panel", Size = UDim2.new(1, -16, 1, -16), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = hex("#f3e3c3"), BackgroundTransparency = 0, BorderSizePixel = 0, ZIndex = 2 }, g)
	make("UICorner", { CornerRadius = UDim.new(0, 6) }, panel)
	local band = make("Frame", { Name = "PlaceBand", Size = UDim2.new(1, -36, 0, 10), Position = UDim2.new(0.5, 0, 1, -14), AnchorPoint = Vector2.new(0.5, 1),
		BackgroundTransparency = 1, ZIndex = 3 }, g)
	for i, colour in { "#2aa89c", "#ef7d22", "#e3699b" } do
		local s = make("Frame", { Name = "Stripe" .. i, Size = UDim2.fromScale(1 / 3, 1), Position = UDim2.fromScale((i - 1) / 3, 0),
			BackgroundColor3 = hex(colour), BackgroundTransparency = 0, BorderSizePixel = 0, ZIndex = 3 }, band)
		make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, s)
	end
	local t = make("TextLabel", { Name = "TitleLabel", Text = "", FontFace = LG, TextSize = 72, TextScaled = false, TextWrapped = false,
		TextColor3 = hex("#c8473a"), BackgroundTransparency = 1, ZIndex = 4, Size = UDim2.new(1, -40, 0.7, 0), Position = UDim2.new(0.5, 0, 0.43, 0),
		AnchorPoint = Vector2.new(0.5, 0.5) }, g)
	make("UIStroke", { Name = "Outline", Thickness = 2, Color = hex("#4a2e1a"), Transparency = 0.45, ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual }, t)
	g.Parent = board
end

do -- chunk 16: Patch1.Gate.RibbonRail.RailBoard.RailFront (A10, C3/C4; server-written, ships disabled and empty)
	local LG = Font.new("rbxasset://fonts/families/LuckiestGuy.json", Enum.FontWeight.Regular)
	local function make(class, props, parent)
		local i = Instance.new(class)
		for k, v in props do (i :: any)[k] = v end
		i.Parent = parent
		return i
	end
	local function hex(h) return Color3.fromHex(h) end
	local board = workspace.Map.Patches.Patch1.Gate.RibbonRail.RailBoard
	assert(board:FindFirstChild("RailFront") == nil, "RailFront exists")
	local g = make("SurfaceGui", { Name = "RailFront", Enabled = false, Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
		PixelsPerStud = 50, LightInfluence = 0.2, Brightness = 1.05, AlwaysOnTop = false, ZOffset = 0, ClipsDescendants = true, ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling, MaxDistance = 0 }, nil)
	local items = make("Frame", { Name = "Items", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 1 }, g)
	make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Top, SortOrder = Enum.SortOrder.LayoutOrder }, items)
	local item = make("Frame", { Name = "Ribbon", LayoutOrder = 1, Size = UDim2.fromScale(0.22, 1), BackgroundTransparency = 1, ZIndex = 1 }, items)
	make("Frame", { Name = "Hook", Size = UDim2.new(0, 4, 0.14, 0), Position = UDim2.fromScale(0.5, 0), AnchorPoint = Vector2.new(0.5, 0),
		BackgroundColor3 = hex("#4a2e1a"), BackgroundTransparency = 0, BorderSizePixel = 0, ZIndex = 1 }, item)
	local pic = make("ImageLabel", { Name = "Picture", Image = "", ScaleType = Enum.ScaleType.Fit, BackgroundTransparency = 1, ZIndex = 2,
		Size = UDim2.new(0, 0, 0.74, 0), Position = UDim2.fromScale(0.5, 0.1), AnchorPoint = Vector2.new(0.5, 0) }, item)
	make("UIAspectRatioConstraint", { AspectRatio = 1, AspectType = Enum.AspectType.ScaleWithParentSize, DominantAxis = Enum.DominantAxis.Height }, pic)
	local cnt = make("TextLabel", { Name = "CountLabel", Text = "", FontFace = LG, TextSize = 28, TextScaled = false, TextWrapped = false,
		TextColor3 = hex("#fff3dc"), BackgroundColor3 = hex("#4a2e1a"), BackgroundTransparency = 0, BorderSizePixel = 0, ZIndex = 3,
		Size = UDim2.fromScale(0.72, 0.34), Position = UDim2.new(0.5, 0, 1, -2), AnchorPoint = Vector2.new(0.5, 1) }, item)
	make("UICorner", { CornerRadius = UDim.new(0, 8) }, cnt)
	make("UIScale", { Name = "PopScale", Scale = 1 }, item)
	for i, name in { "First", "Second", "Third" } do
		local c = item:Clone()
		c.Name = name
		c.LayoutOrder = i + 1
		c.Visible = false -- the server shows a rosette at a count above 0
		c.Parent = items
	end
	item.CountLabel.Visible = false -- the ladder ribbon has no count
	g.Parent = board
end

do -- chunk 17: RailBack on Patch1 and both faces on Patch2..Patch6 (clones of the verified RailFront)
	local patches = workspace.Map.Patches
	local src = patches.Patch1.Gate.RibbonRail.RailBoard.RailFront
	for n = 1, 6 do
		local board = patches["Patch" .. n].Gate.RibbonRail.RailBoard
		if n > 1 then
			assert(board:FindFirstChild("RailFront") == nil, "RailFront exists on Patch" .. n)
			local f = src:Clone()
			f.Parent = board
		end
		assert(board:FindFirstChild("RailBack") == nil, "RailBack exists on Patch" .. n)
		local b = src:Clone()
		b.Name = "RailBack"
		b.Face = Enum.NormalId.Back
		b.Parent = board
	end
end

return "v2-d2-06-world: plates, title, 12 rail faces"
