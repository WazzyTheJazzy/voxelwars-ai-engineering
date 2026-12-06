assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- Giant Pumpkin v2 Drop 4 "Prize Pumpkin Season", experience-designer build (2026-10-15), replay file 1: the HUD.
-- (a) HudGui.EventChip: the fair-evening chip (architecture-v2-drop4 A3, UI Brief). An ImageButton holder in the painted
--     kit (Shadow + Face, paper, ink), a tint disc (Accent, the evening's tintHex) behind the evening's portrait (Icon), the
--     evening's name (NameLabel, Luckiest Guy) over its time (TimeLabel, Nunito Heavy). 44 px tall on phones, left of the
--     HUD under the top row (Hud places it: handoff 1). Ships hidden, empty and with no picture; UiSkipAnim = true (it has
--     its own PopScale, so ButtonFeel must not add a PressScale: FairEvents plays UiTap and the pop itself, like the round
--     marker). Hooks EventKind "" and LeftSeconds 0.
-- (b) HudGui.RoundMarker.Caption: Clarity fix 1. Width 1.4 x marker + 16 px, so "Weigh-off in 10:00" (133 px at 14 px
--     Luckiest Guy) holds one line at 14 px on 667x375 (label 139.5 px) and at 16 px on 844x390 (label 158 px).
-- One execute_luau call, Edit. Refuses to run twice.
local SG = game:GetService("StarterGui")
local hud = SG.HudGui
assert(hud:FindFirstChild("EventChip") == nil, "EventChip already built")
local caption = hud.RoundMarker.Caption
assert(caption.Size == UDim2.new(1.4, 0, 0.66, 0), "Caption size is not Drop 3's {1.4, 0, 0.66, 0}")

local LG = Font.new("rbxasset://fonts/families/LuckiestGuy.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
local NH = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Heavy, Enum.FontStyle.Normal)
local function hex(h: string): Color3 return Color3.fromHex(h) end
local function make(class: string, props: { [string]: any }, parent: Instance?): any
	local i = Instance.new(class)
	for k, v in props do (i :: any)[k] = v end
	if parent then i.Parent = parent end
	return i
end
local function corner(parent: Instance, scale: number, offset: number)
	make("UICorner", { CornerRadius = UDim.new(scale, offset) }, parent)
end
local function stroke(parent: Instance, color: string, thickness: number, name: string?)
	make("UIStroke", { Name = name or "Stroke", Color = hex(color), Thickness = thickness, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, parent)
end
local function square(parent: Instance)
	make("UIAspectRatioConstraint", { AspectRatio = 1, AspectType = Enum.AspectType.ScaleWithParentSize, DominantAxis = Enum.DominantAxis.Height }, parent)
end

-- (a) the chip -------------------------------------------------------------------------------------------------------
local chip = make("ImageButton", {
	Name = "EventChip", BackgroundTransparency = 1, BorderSizePixel = 0, Image = "", AutoButtonColor = false,
	Visible = false, ZIndex = 1, AnchorPoint = Vector2.new(0, 0),
	Position = UDim2.new(0.019, 0, 0.1867, 0), -- 16 px from the left, 6 px under the 50 px top row at 844x390 (Hud re-places Y)
	Size = UDim2.new(0.5, 0, 0.1325, 0), -- 44 px tall at 844x390 (332 px HUD area)
}, nil)
chip:SetAttribute("UiSkipAnim", true)
chip:SetAttribute("EventKind", "")
chip:SetAttribute("LeftSeconds", 0)
make("UIAspectRatioConstraint", { AspectRatio = 3.9, AspectType = Enum.AspectType.FitWithinMaxSize, DominantAxis = Enum.DominantAxis.Width }, chip)
make("UISizeConstraint", { MinSize = Vector2.new(171.6, 44), MaxSize = Vector2.new(234, 60) }, chip)
make("UIScale", { Name = "PopScale", Scale = 1 }, chip)
local shadow = make("Frame", { Name = "Shadow", BackgroundColor3 = hex("#4a2e1a"), BorderSizePixel = 0, Position = UDim2.new(0, 0, 0, 3), Size = UDim2.fromScale(1, 1), ZIndex = 1 }, chip)
corner(shadow, 0, 10)
stroke(shadow, "#4a2e1a", 3)
local face = make("Frame", { Name = "Face", BackgroundColor3 = hex("#fbf3df"), BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 2 }, chip)
corner(face, 0, 10)
stroke(face, "#6e4527", 3)
local accent = make("Frame", {
	Name = "Accent", BackgroundColor3 = hex("#ffd27a"), BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(0, 4, 0.5, 0), Size = UDim2.new(0, 0, 0.84, 0), ZIndex = 3,
}, chip)
square(accent)
corner(accent, 0.5, 0)
stroke(accent, "#4a2e1a", 2)
local icon = make("ImageLabel", {
	Name = "Icon", BackgroundTransparency = 1, BorderSizePixel = 0, Image = "", ScaleType = Enum.ScaleType.Fit,
	AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 1, 0.5, 0), Size = UDim2.new(0, 0, 1.06, 0), ZIndex = 4,
}, chip)
icon:SetAttribute("PortraitKey", "Items.Event_GoldenHour") -- default; FairEvents writes the evening's own key
square(icon)
local name = make("TextLabel", {
	Name = "NameLabel", BackgroundTransparency = 1, BorderSizePixel = 0, Text = "", FontFace = LG, TextScaled = true, TextWrapped = true,
	TextColor3 = hex("#4a2e1a"), TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center,
	Position = UDim2.new(0.3, 0, 0.07, 0), Size = UDim2.new(0.66, 0, 0.47, 0), ZIndex = 3,
}, chip)
make("UITextSizeConstraint", { MinTextSize = 14, MaxTextSize = 18 }, name)
local timeLabel = make("TextLabel", {
	Name = "TimeLabel", BackgroundTransparency = 1, BorderSizePixel = 0, Text = "", FontFace = NH, TextScaled = true, TextWrapped = true,
	TextColor3 = hex("#6b5240"), TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center,
	Position = UDim2.new(0.3, 0, 0.54, 0), Size = UDim2.new(0.66, 0, 0.38, 0), ZIndex = 3,
}, chip)
make("UITextSizeConstraint", { MinTextSize = 14, MaxTextSize = 16 }, timeLabel)
chip.Parent = hud

-- (b) the caption ----------------------------------------------------------------------------------------------------
caption.Size = UDim2.new(1.4, 16, 0.66, 0)

return string.format("built %s (%d descendants); Caption.Size %s", chip:GetFullName(), #chip:GetDescendants(), tostring(caption.Size))
