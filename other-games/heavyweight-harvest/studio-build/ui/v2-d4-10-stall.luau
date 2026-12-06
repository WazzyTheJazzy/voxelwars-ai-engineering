assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- Giant Pumpkin v2 Drop 4, experience-designer build (2026-10-15), replay file 10: the stall card (architecture-v2-drop4 Clarity
-- fix 2, UI Brief). On StallGui.Stall.Cards.RowTemplate, which Stall clones into Card_<cropId>:
--   NewBadge (+ Label): a red pill with cream Nunito Heavy "New this week" (Copy.StallNew, 77 px at 14 px; room 99 px at 844x390,
--     95 px at 667x375) laid exactly over the RarityPill (the rarity still shows in the card's top band colour), so a fall card
--     in its sale week stands out without covering the portrait or the moon badge.
--   UntilLabel: "Until Fri 4:00 PM" (Copy.StallUntil) on the name's second line, muted brown, calm; the card shows it with
--     NameLabel.TextYAlignment = Top (handoff section 7).
-- Both ship hidden and empty. One execute_luau call, Edit. Refuses to run twice.
local template = game:GetService("StarterGui").StallGui.Stall.Cards.RowTemplate
assert(template:FindFirstChild("NewBadge") == nil and template:FindFirstChild("UntilLabel") == nil, "stall card additions already built")

local NH = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Heavy, Enum.FontStyle.Normal)
local function hex(h: string): Color3 return Color3.fromHex(h) end
local function make(class: string, props: { [string]: any }, parent: Instance?): any
	local i = Instance.new(class)
	for k, v in props do (i :: any)[k] = v end
	if parent then i.Parent = parent end
	return i
end

local badge = make("Frame", {
	Name = "NewBadge", BackgroundColor3 = hex("#c8473a"), BorderSizePixel = 0, Visible = false, ZIndex = 8,
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.385, 0), Size = UDim2.new(0.9, 0, 0.1073, 0),
}, nil)
make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, badge)
make("UIStroke", { Name = "Stroke", Color = hex("#4a2e1a"), Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, badge)
local badgeLabel = make("TextLabel", {
	Name = "Label", Text = "", FontFace = NH, TextScaled = true, TextWrapped = true, TextColor3 = hex("#fff3dc"),
	BackgroundTransparency = 1, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 1),
	Size = UDim2.new(0.94, 0, 0.8, 0), ZIndex = 8,
}, badge)
make("UITextSizeConstraint", { MinTextSize = 14, MaxTextSize = 15 }, badgeLabel)
local untilLabel = make("TextLabel", {
	Name = "UntilLabel", Text = "", FontFace = NH, TextScaled = true, TextWrapped = true, TextColor3 = hex("#6b5240"),
	BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false, AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0.5355, 0), Size = UDim2.new(0.94, 0, 0.085, 0), ZIndex = 7,
}, nil)
make("UITextSizeConstraint", { MinTextSize = 14, MaxTextSize = 15 }, untilLabel)
badge.Parent = template
untilLabel.Parent = template
return string.format("RowTemplate + NewBadge (%d) + UntilLabel (%d)", #badge:GetDescendants(), #untilLabel:GetDescendants())
