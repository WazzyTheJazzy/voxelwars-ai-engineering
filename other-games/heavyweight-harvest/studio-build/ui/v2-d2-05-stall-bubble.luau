-- Giant Pumpkin v2 Drop 2, experience-designer build (2026-10-12), replay file 5 of 7: the stall card template's seed
-- packets and StockLeft, and the Water button's GainLabel, exactly as run in Studio (one execute_luau call, Edit). Run after
-- files 1-4; v2-d2-07-fixes.luau sets the final GainLabel width.
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")

do -- chunk 12: the stall card template (Stall clones RowTemplate per crop): six seed packets (Dot1..Dot6) and StockLeft (#19)
	local NH = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Heavy)
	local function make(class, props, parent)
		local i = Instance.new(class)
		for k, v in props do (i :: any)[k] = v end
		i.Parent = parent
		return i
	end
	local function hex(h) return Color3.fromHex(h) end
	local card = game.StarterGui.StallGui.Stall.Cards.RowTemplate
	assert(card:FindFirstChild("StockLeft") == nil, "StockLeft exists")
	card.Portrait.Position = UDim2.new(0.5, 0, 0.04, 0)
	card.Portrait.Size = UDim2.new(0, 0, 0.33, 0)
	card.RarityPill.Position = UDim2.new(0.5, 0, 0.385, 0)
	card.NameLabel.Position = UDim2.new(0.5, 0, 0.447, 0)
	local dots = card.StockDots
	dots.Position = UDim2.new(0.07, 0, 0.672, 0)
	dots.AnchorPoint = Vector2.new(0, 0.5)
	dots.Size = UDim2.new(0.56, 0, 0.06, 0)
	local layout = dots:FindFirstChildOfClass("UIListLayout")
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Left
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.Padding = UDim.new(0.03, 0)
	for n = 1, 6 do
		local dot = dots["Dot" .. n]
		dot.Visible = true
		dot.BackgroundColor3 = hex("#d9b878")
		dot.BackgroundTransparency = 0
		dot:FindFirstChildOfClass("UIAspectRatioConstraint").AspectRatio = 0.64
		make("UIStroke", { Name = "Stroke", Thickness = 1, Color = hex("#6e4527"), Transparency = 0.35, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, dot)
		local band = make("Frame", { Name = "Band", Size = UDim2.new(1, 0, 0.32, 0), Position = UDim2.fromScale(0, 1), AnchorPoint = Vector2.new(0, 1),
			BackgroundColor3 = hex("#c8473a"), BackgroundTransparency = 0, BorderSizePixel = 0, ZIndex = 6 }, dot)
		make("UICorner", { CornerRadius = UDim.new(0, 2) }, band)
	end
	local left = make("TextLabel", { Name = "StockLeft", Text = "", FontFace = NH, TextScaled = true, TextColor3 = hex("#4a2e1a"),
		TextXAlignment = Enum.TextXAlignment.Right, BackgroundTransparency = 1, ZIndex = 6,
		Size = UDim2.new(0.36, 0, 0.0915, 0), Position = UDim2.new(0.93, 0, 0.672, 0), AnchorPoint = Vector2.new(1, 0.5) }, card)
	make("UITextSizeConstraint", { MinTextSize = 14, MaxTextSize = 15 }, left)
end

do -- chunk 13: ActionGui.Bubble.Buttons.WaterButton.GainLabel (#19): what watering gives, in the bubble's price-tag slot
	local LG = Font.new("rbxasset://fonts/families/LuckiestGuy.json", Enum.FontWeight.Regular)
	local function make(class, props, parent)
		local i = Instance.new(class)
		for k, v in props do (i :: any)[k] = v end
		i.Parent = parent
		return i
	end
	local function hex(h) return Color3.fromHex(h) end
	local water = game.StarterGui.ActionGui.Bubble.Buttons.WaterButton
	assert(water:FindFirstChild("GainLabel") == nil, "GainLabel exists")
	local g = make("TextLabel", { Name = "GainLabel", Visible = false, Text = "", FontFace = LG, TextScaled = true, TextColor3 = hex("#2c6aa6"),
		BackgroundColor3 = hex("#fbf3df"), BackgroundTransparency = 0, BorderSizePixel = 0, ZIndex = 5,
		Size = UDim2.new(1.28, 0, 0.2317, 0), Position = UDim2.new(0.5, 0, 0.64, 0), AnchorPoint = Vector2.new(0.5, 0.5) }, water)
	make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, g)
	make("UIStroke", { Name = "Stroke", Thickness = 2, Color = hex("#4a2e1a"), ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, g)
	make("UIPadding", { PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4) }, g)
	make("UITextSizeConstraint", { MinTextSize = 14, MaxTextSize = 18 }, g)
end

return "v2-d2-05-stall-bubble: packets, StockLeft, GainLabel"
