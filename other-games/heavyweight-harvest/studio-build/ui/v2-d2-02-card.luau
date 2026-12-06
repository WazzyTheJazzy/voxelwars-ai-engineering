-- Giant Pumpkin v2 Drop 2, experience-designer build (2026-10-12), replay file 2 of 7: MomentGui.ContestCard and its
-- MiniPodium, exactly as run in Studio (one execute_luau call, Edit). Run after file 1; v2-d2-07-fixes.luau sets the final
-- card shape (aspect 7.4), the rosette box and the mini podium layout.
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")

do -- chunk 4: MomentGui.ContestCard shell (A6; the ribbon banner's slot and width, clear of the move zone)
	local LG = Font.new("rbxasset://fonts/families/LuckiestGuy.json", Enum.FontWeight.Regular)
	local NH = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Heavy)
	local function make(class, props, parent)
		local i = Instance.new(class)
		for k, v in props do (i :: any)[k] = v end
		i.Parent = parent
		return i
	end
	local function hex(h) return Color3.fromHex(h) end
	local moment = game.StarterGui.MomentGui
	assert(moment:FindFirstChild("ContestCard") == nil, "ContestCard exists")
	local card = make("Frame", { Name = "ContestCard", Visible = false, BackgroundTransparency = 1, ZIndex = 5,
		Size = UDim2.new(0.45, 0, 0.11148, 0), Position = UDim2.new(0.065, 0, 0.305, 0), AnchorPoint = Vector2.new(0, 0) }, nil)
	card:SetAttribute("CardKind", "")
	card:SetAttribute("CardCount", 0)
	make("UIAspectRatioConstraint", { AspectRatio = 6.9 }, card)
	make("UISizeConstraint", { MaxSize = Vector2.new(405, 58.7) }, card)
	make("UIScale", { Name = "PopScale", Scale = 1 }, card)
	local shadow = make("Frame", { Name = "Shadow", Size = UDim2.fromScale(1, 1), Position = UDim2.new(0, 0, 0, 3), ZIndex = 1,
		BackgroundColor3 = hex("#4a2e1a"), BackgroundTransparency = 0, BorderSizePixel = 0 }, card)
	make("UICorner", { CornerRadius = UDim.new(0, 10) }, shadow)
	make("UIStroke", { Name = "Stroke", Thickness = 3, Color = hex("#4a2e1a"), ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, shadow)
	local face = make("Frame", { Name = "Face", Size = UDim2.fromScale(1, 1), ZIndex = 2, BackgroundColor3 = hex("#fbf3df"), BackgroundTransparency = 0, BorderSizePixel = 0 }, card)
	make("UICorner", { CornerRadius = UDim.new(0, 10) }, face)
	make("UIStroke", { Name = "Stroke", Thickness = 3, Color = hex("#6e4527"), ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, face)
	local ros = make("ImageLabel", { Name = "Rosette", Image = "", ScaleType = Enum.ScaleType.Fit, BackgroundTransparency = 1, ZIndex = 4,
		Size = UDim2.new(0, 0, 1.36, 0), Position = UDim2.new(0, -10, 1, 0), AnchorPoint = Vector2.new(0, 1) }, card)
	make("UIAspectRatioConstraint", { AspectRatio = 1, AspectType = Enum.AspectType.ScaleWithParentSize, DominantAxis = Enum.DominantAxis.Height }, ros)
	local title = make("TextLabel", { Name = "TitleLabel", Text = "", FontFace = LG, TextScaled = true, TextColor3 = hex("#c8473a"),
		TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1, ZIndex = 3,
		Size = UDim2.new(0.78, 0, 0.48, 0), Position = UDim2.new(0.2, 0, 0.07, 0) }, card)
	make("UITextSizeConstraint", { MinTextSize = 14, MaxTextSize = 24 }, title)
	make("UIStroke", { Name = "Outline", Thickness = 2, Color = hex("#4a2e1a"), ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual }, title)
	local detail = make("TextLabel", { Name = "DetailLabel", Text = "", FontFace = NH, TextScaled = true, TextColor3 = hex("#4a2e1a"),
		TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1, ZIndex = 3,
		Size = UDim2.new(0.78, 0, 0.36, 0), Position = UDim2.new(0.2, 0, 0.57, 0) }, card)
	make("UITextSizeConstraint", { MinTextSize = 14, MaxTextSize = 17 }, detail)
	card.Parent = moment
end

do -- chunk 5: ContestCard.MiniPodium.Place1..3 (beside the card: below it is the move zone)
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
	local function heightAspect(parent, ratio)
		make("UIAspectRatioConstraint", { AspectRatio = ratio, AspectType = Enum.AspectType.ScaleWithParentSize, DominantAxis = Enum.DominantAxis.Height }, parent)
	end
	local card = game.StarterGui.MomentGui.ContestCard
	local mini = make("Frame", { Name = "MiniPodium", Visible = false, BackgroundTransparency = 1, ZIndex = 4,
		Size = UDim2.new(0.887, 0, 1.7, 0), Position = UDim2.new(1, 8, 0, 0), AnchorPoint = Vector2.new(0, 0) }, card)
	local sh = make("Frame", { Name = "Shadow", Size = UDim2.fromScale(1, 1), Position = UDim2.new(0, 0, 0, 3), ZIndex = 1,
		BackgroundColor3 = hex("#4a2e1a"), BackgroundTransparency = 0, BorderSizePixel = 0 }, mini)
	make("UICorner", { CornerRadius = UDim.new(0, 10) }, sh)
	make("UIStroke", { Name = "Stroke", Thickness = 3, Color = hex("#4a2e1a"), ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, sh)
	local fc = make("Frame", { Name = "Face", Size = UDim2.fromScale(1, 1), ZIndex = 2, BackgroundColor3 = hex("#fff8e6"), BackgroundTransparency = 0, BorderSizePixel = 0 }, mini)
	make("UICorner", { CornerRadius = UDim.new(0, 10) }, fc)
	make("UIStroke", { Name = "Stroke", Thickness = 3, Color = hex("#6e4527"), ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, fc)
	local p1 = make("Frame", { Name = "Place1", BackgroundTransparency = 1, ZIndex = 3, Size = UDim2.fromScale(0.3333, 1), Position = UDim2.fromScale(0, 0) }, mini)
	local por = make("ImageLabel", { Name = "Portrait", Image = "", ScaleType = Enum.ScaleType.Fit, BackgroundTransparency = 1, ZIndex = 3,
		Size = UDim2.new(0, 0, 0.44, 0), Position = UDim2.new(0.5, 0, 0.05, 0), AnchorPoint = Vector2.new(0.5, 0) }, p1)
	heightAspect(por, 1)
	local medal = make("Frame", { Name = "Medal", BackgroundTransparency = 1, ZIndex = 4, Size = UDim2.new(0, 0, 0.32, 0),
		Position = UDim2.new(0.18, 0, 0.02, 0), AnchorPoint = Vector2.new(0, 0) }, p1)
	heightAspect(medal, 1)
	local disc = make("Frame", { Name = "Disc", Size = UDim2.fromScale(1, 1), BackgroundColor3 = hex("#ef7d22"), BackgroundTransparency = 0, BorderSizePixel = 0, ZIndex = 4 }, medal)
	make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, disc)
	make("UIStroke", { Name = "Stroke", Thickness = 2, Color = hex("#4a2e1a"), ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, disc)
	local centre = make("Frame", { Name = "Centre", Size = UDim2.fromScale(0.66, 0.66), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = hex("#fbf3df"), BackgroundTransparency = 0, BorderSizePixel = 0, ZIndex = 4 }, disc)
	make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, centre)
	local pl = make("TextLabel", { Name = "PlaceLabel", Text = "", FontFace = LG, TextScaled = true, TextColor3 = hex("#4a2e1a"), BackgroundTransparency = 1,
		Size = UDim2.fromScale(0.66, 0.66), Position = UDim2.new(0.5, 0, 0.5, 1), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 5 }, medal)
	make("UITextSizeConstraint", { MinTextSize = 14, MaxTextSize = 20 }, pl)
	make("TextLabel", { Name = "NameLabel", Text = "", FontFace = NH, TextSize = 14, TextScaled = false, TextWrapped = false,
		TextTruncate = Enum.TextTruncate.AtEnd, TextColor3 = hex("#4a2e1a"), BackgroundTransparency = 1, ZIndex = 3,
		Size = UDim2.new(0.94, 0, 0.22, 0), Position = UDim2.new(0.5, 0, 0.52, 0), AnchorPoint = Vector2.new(0.5, 0) }, p1)
	make("TextLabel", { Name = "LbsLabel", Text = "", FontFace = NXB, TextSize = 14, TextScaled = false, TextWrapped = false,
		TextTruncate = Enum.TextTruncate.AtEnd, TextColor3 = hex("#6b5240"), BackgroundTransparency = 1, ZIndex = 3,
		Size = UDim2.new(0.94, 0, 0.22, 0), Position = UDim2.new(0.5, 0, 0.75, 0), AnchorPoint = Vector2.new(0.5, 0) }, p1)
	local colours = { "#ef7d22", "#2aa89c", "#e3699b" }
	for n = 2, 3 do
		local c = p1:Clone()
		c.Name = "Place" .. n
		c.Position = UDim2.fromScale((n - 1) * 0.3333, 0)
		c.Medal.Disc.BackgroundColor3 = hex(colours[n])
		c.Parent = mini
	end
end

return "v2-d2-02-card: ContestCard " .. #game.StarterGui.MomentGui.ContestCard:GetDescendants() .. " descendants"
