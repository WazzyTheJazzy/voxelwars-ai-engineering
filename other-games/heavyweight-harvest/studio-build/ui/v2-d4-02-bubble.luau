assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- Giant Pumpkin v2 Drop 4, experience-designer build (2026-10-15), replay file 2: the Prize bubble (bubble Mode "Prize";
-- architecture-v2-drop4 A2, A5, UI Brief). Two buttons in ActionGui.Bubble.Buttons, after FindSeedsButton (LayoutOrder 9, 10):
-- TendButton: a wide button (208 x 82 at design size; ActionBubble's WIDTH 208): the "go" disc with the Prize Pumpkin portrait
--   (Items.Prize) on the left, and beside it Label (Luckiest Guy: "Plant" / "Tend" / "Tended today") over StatusLabel
--   (Nunito Heavy: "2 of 4 today" / "Next tend in 23h 59m", 117 px at 14 px, room 133 px at design and 126 px at 667x375).
--   Glow (hidden) circles the disc while a tend is ready; KeyHint "E" (hidden) shows on keyboard.
-- FaceButton (Halloween, S1): an 84 x 82 button: the orange disc with the chosen lantern face (Portrait, empty: the
--   presenter sets it), Label "Lantern face" under it (97 px at 14 px; label 105 px at design, 99.5 px at 667x375), KeyHint "F".
-- Both ship hidden with empty labels (ActionBubble writes them; the bubble's code today never shows them). One execute_luau
-- call, Edit. Refuses to run twice.
local buttons = game:GetService("StarterGui").ActionGui.Bubble.Buttons
assert(buttons:FindFirstChild("TendButton") == nil and buttons:FindFirstChild("FaceButton") == nil, "Prize buttons already built")

local LG = Font.new("rbxasset://fonts/families/LuckiestGuy.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
local NH = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Heavy, Enum.FontStyle.Normal)
local function hex(h: string): Color3 return Color3.fromHex(h) end
local function make(class: string, props: { [string]: any }, parent: Instance?): any
	local i = Instance.new(class)
	for k, v in props do (i :: any)[k] = v end
	if parent then i.Parent = parent end
	return i
end
local function square(parent: Instance)
	make("UIAspectRatioConstraint", { AspectRatio = 1, AspectType = Enum.AspectType.ScaleWithParentSize, DominantAxis = Enum.DominantAxis.Height }, parent)
end
local function round(parent: Instance)
	make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, parent)
end
local function stroke(parent: Instance, color: string, thickness: number)
	make("UIStroke", { Name = "Stroke", Color = hex(color), Thickness = thickness, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, parent)
end
-- Portraits.Items.<key> as it stands in Studio now (read from the Source, so an Edit-cached require cannot serve an old table)
local portraitsSource = game:GetService("ReplicatedStorage").Shared.Config.Portraits.Source
local function itemImage(key: string): string
	local id = string.match(portraitsSource, "\n%s*" .. key .. " = (%d+)")
	assert(id, "Portraits.Items." .. key .. " not found")
	return "rbxassetid://" .. id
end
local function holder(name: string, order: number, aspect: number): ImageButton
	local b = make("ImageButton", {
		Name = name, BackgroundTransparency = 1, BorderSizePixel = 0, Image = "", AutoButtonColor = false, Visible = false,
		LayoutOrder = order, Size = UDim2.new(0, 0, 1, 0), ZIndex = 1,
	}, nil)
	make("UIAspectRatioConstraint", { AspectRatio = aspect, AspectType = Enum.AspectType.ScaleWithParentSize, DominantAxis = Enum.DominantAxis.Height }, b)
	make("UISizeConstraint", { MinSize = Vector2.new(44, 44), MaxSize = Vector2.new(math.huge, math.huge) }, b)
	make("UIScale", { Name = "PressScale", Scale = 1 }, b)
	return b
end
local function disc(parent: Instance, position: UDim2, anchor: Vector2, top: string, bottom: string)
	local s = make("Frame", { Name = "DiscShadow", BackgroundColor3 = hex("#4a2e1a"), BorderSizePixel = 0, AnchorPoint = anchor,
		Position = position + UDim2.fromOffset(0, 3), Size = UDim2.new(0, 0, 0.7317, 0), ZIndex = 1 }, parent)
	square(s) round(s) stroke(s, "#4a2e1a", 2.5)
	local d = make("Frame", { Name = "Disc", BackgroundColor3 = hex("#ffffff"), BorderSizePixel = 0, AnchorPoint = anchor,
		Position = position, Size = UDim2.new(0, 0, 0.7317, 0), ZIndex = 2 }, parent)
	square(d) round(d) stroke(d, "#4a2e1a", 2.5)
	make("UIGradient", { Rotation = 90, Color = ColorSequence.new(hex(top), hex(bottom)) }, d)
end
local function keyHint(parent: Instance, key: string, position: UDim2)
	local k = make("TextLabel", {
		Name = "KeyHint", Text = key, FontFace = LG, TextScaled = true, TextWrapped = true, TextColor3 = hex("#4a2e1a"),
		BackgroundColor3 = hex("#fbf3df"), BackgroundTransparency = 0, BorderSizePixel = 0, Visible = false,
		Position = position, Size = UDim2.new(0, 0, 0.2439, 0), ZIndex = 6,
	}, parent)
	square(k)
	make("UICorner", { CornerRadius = UDim.new(0, 5) }, k)
	stroke(k, "#4a2e1a", 2)
	make("UITextSizeConstraint", { MinTextSize = 14, MaxTextSize = 20 }, k)
end

-- TendButton (208 x 82 design: disc 60 px at x 2, centre x 32 = 0.1542 of the width) -----------------------------------
local tend = holder("TendButton", 9, 208 / 82)
local DISC_AT = UDim2.new(0.01, 0, 0.5, -2)
local glow = make("Frame", {
	Name = "Glow", BackgroundColor3 = hex("#ffd65a"), BackgroundTransparency = 0.4, BorderSizePixel = 0, Visible = false,
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.1542, 0, 0.5, -2), Size = UDim2.new(0, 0, 1.024, 0), ZIndex = 0,
}, tend)
square(glow) round(glow)
make("UIStroke", { Name = "Stroke", Color = hex("#fff4b0"), Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, glow)
disc(tend, DISC_AT, Vector2.new(0, 0.5), "#93d36c", "#5c9a3c")
local tendPortrait = make("ImageLabel", {
	Name = "Portrait", BackgroundTransparency = 1, BorderSizePixel = 0, Image = itemImage("Prize"), ScaleType = Enum.ScaleType.Fit,
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.1542, 0, 0.5, -2), Size = UDim2.new(0, 0, 0.6098, 0), ZIndex = 3,
}, tend)
tendPortrait:SetAttribute("PortraitKey", "Items.Prize")
square(tendPortrait)
local label = make("TextLabel", {
	Name = "Label", Text = "", FontFace = LG, TextScaled = true, TextWrapped = true, TextColor3 = hex("#4a2e1a"),
	TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Bottom, BackgroundTransparency = 1, BorderSizePixel = 0,
	Position = UDim2.new(0.345, 0, 0.1, 0), Size = UDim2.new(0.64, 0, 0.42, 0), ZIndex = 3,
}, tend)
make("UITextSizeConstraint", { MinTextSize = 14, MaxTextSize = 20 }, label)
local status = make("TextLabel", {
	Name = "StatusLabel", Text = "", FontFace = NH, TextScaled = true, TextWrapped = true, TextColor3 = hex("#4a2e1a"),
	TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, BackgroundTransparency = 1, BorderSizePixel = 0,
	Position = UDim2.new(0.345, 0, 0.55, 0), Size = UDim2.new(0.64, 0, 0.35, 0), ZIndex = 3,
}, tend)
make("UITextSizeConstraint", { MinTextSize = 14, MaxTextSize = 16 }, status)
keyHint(tend, "E", UDim2.new(0, -7, 0.329, 0))

-- FaceButton (84 x 82 design: the disc at the top centre, the label under it) ------------------------------------------
local faceButton = holder("FaceButton", 10, 84 / 82)
disc(faceButton, UDim2.new(0.5, 0, 0, 0), Vector2.new(0.5, 0), "#f7a04a", "#ef7d22")
local facePortrait = make("ImageLabel", {
	Name = "Portrait", BackgroundTransparency = 1, BorderSizePixel = 0, Image = "", ScaleType = Enum.ScaleType.Fit,
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.3659, 0), Size = UDim2.new(0, 0, 0.6098, 0), ZIndex = 3,
}, faceButton)
facePortrait:SetAttribute("PortraitKey", "Items.Face_smile") -- default; the presenter shows the chosen face's key
square(facePortrait)
local faceLabel = make("TextLabel", {
	Name = "Label", Text = "", FontFace = LG, TextScaled = true, TextWrapped = true, TextColor3 = hex("#4a2e1a"),
	BackgroundTransparency = 1, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, 0), Size = UDim2.new(1.25, 0, 0.1829, 0), ZIndex = 3,
}, faceButton)
make("UITextSizeConstraint", { MinTextSize = 14, MaxTextSize = 20 }, faceLabel)
keyHint(faceButton, "F", UDim2.new(0, 3, 0.2195, 0))

tend.Parent = buttons
faceButton.Parent = buttons
return string.format("built %s (%d) and %s (%d)", tend:GetFullName(), #tend:GetDescendants(), faceButton:GetFullName(), #faceButton:GetDescendants())
