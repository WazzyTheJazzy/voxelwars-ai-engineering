assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- Giant Pumpkin v2 Drop 4.1 "The fair comes alive", experience-designer build (2026-10-16), write chunk 12: the two hidden
-- SHOULD pieces (Game Master decision 6), both listed in ROLLBACK, so a cut on Mon 19 Oct removes them and nothing is left
-- half-wired.
-- S1: ReplicatedStorage.Assets.Ui.TrolleyCard (SurfaceGui, Enabled false): the card the grower who walks to the field hangs
--     on its trolley, "Back for the bell" (Copy.TrolleyAway, ships empty) beside the weigh-off bell (Items.Bell, a static
--     picture). Face Left = the Cart's 3 x 1.5 face toward the green (Hub.GrowerTrolleys.TrolleyN.Cart, unrotated at
--     (61, 1.75, 14/20/26), read by v2-d41-00e); the world-builder names the part and face, and the script sets Face from
--     that report. PixelsPerStud 80 (a 240 x 120 canvas), LightInfluence 0.2, ZOffset 1.
-- S2: StarterGui.ActionGui.Bubble.Buttons.TalkButton (Visible false): a copy of FindSeedsButton's kit (66-wide cream disc,
--     PressScale, KeyHint "E" hidden) whose Icon is a TextLabel holding the waving hand (Emoji 1.0) and whose Label ships
--     empty (Copy.ButtonTalk "Say hello"); LayoutOrder 11, after FaceButton. ActionBubble does not know it yet, so it stays
--     hidden until S2's code adds it to WIDTH (66) and LABEL_COPY.
-- Refuses to run twice (each piece separately).
local RS = game:GetService("ReplicatedStorage")
local SG = game:GetService("StarterGui")
local out = {}
local function hex(h: string): Color3
	return Color3.fromHex(h)
end
local function make(class: string, props: { [string]: any }, parent: Instance?): any
	local inst = Instance.new(class)
	for key, value in props do
		(inst :: any)[key] = value
	end
	if parent then
		inst.Parent = parent
	end
	return inst
end

-- S1
local ui = RS:FindFirstChild("Assets") and RS.Assets:FindFirstChild("Ui")
if ui == nil then
	table.insert(out, "MISSING: ReplicatedStorage.Assets.Ui")
elseif ui:FindFirstChild("TrolleyCard") then
	table.insert(out, "Assets.Ui.TrolleyCard exists: skipped")
else
	local trolley = make("SurfaceGui", {
		Name = "TrolleyCard",
		Face = Enum.NormalId.Left,
		SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
		PixelsPerStud = 80,
		LightInfluence = 0.2,
		Brightness = 1.05,
		AlwaysOnTop = false,
		ZOffset = 1,
		MaxDistance = 0,
		ClipsDescendants = true,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Enabled = false,
	})
	local card = make("Frame", {
		Name = "Card",
		Position = UDim2.fromScale(0.04, 0.1),
		Size = UDim2.fromScale(0.92, 0.8),
		BackgroundColor3 = hex("#fbf3df"),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ZIndex = 1,
	}, trolley)
	make("UICorner", { CornerRadius = UDim.new(0, 10) }, card)
	make("UIStroke", {
		Color = hex("#6e4527"),
		Thickness = 3,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		LineJoinMode = Enum.LineJoinMode.Round,
	}, card)
	local bell = make("ImageLabel", {
		Name = "Bell",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0.05, 0.5),
		Size = UDim2.fromScale(0, 0.72),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Image = "rbxassetid://109597020717522",
		ScaleType = Enum.ScaleType.Fit,
		ZIndex = 2,
	}, card)
	bell:SetAttribute("PortraitKey", "Items.Bell")
	make("UIAspectRatioConstraint", {
		AspectRatio = 1,
		AspectType = Enum.AspectType.ScaleWithParentSize,
		DominantAxis = Enum.DominantAxis.Height,
	}, bell)
	make("TextLabel", {
		Name = "Label",
		Position = UDim2.fromScale(0.416, 0.08),
		Size = UDim2.fromScale(0.5, 0.84),
		BackgroundTransparency = 1,
		FontFace = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Heavy),
		TextSize = 26,
		TextColor3 = hex("#4a2e1a"),
		TextScaled = false,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		Text = "",
		ZIndex = 2,
	}, card)
	trolley.Parent = ui
	table.insert(out, string.format("built %s: %d descendants, Enabled %s", trolley:GetFullName(), #trolley:GetDescendants(), tostring(trolley.Enabled)))
end

-- S2
local buttons = SG:FindFirstChild("ActionGui")
buttons = buttons and buttons:FindFirstChild("Bubble")
buttons = buttons and buttons:FindFirstChild("Buttons")
local source = buttons and buttons:FindFirstChild("FindSeedsButton")
if buttons == nil or source == nil then
	table.insert(out, "MISSING: StarterGui.ActionGui.Bubble.Buttons.FindSeedsButton")
elseif buttons:FindFirstChild("TalkButton") then
	table.insert(out, "ActionGui.Bubble.Buttons.TalkButton exists: skipped")
else
	local talk = source:Clone()
	talk.Name = "TalkButton"
	talk.LayoutOrder = 11
	talk.Visible = false
	local label = talk:FindFirstChild("Label")
	if label and label:IsA("TextLabel") then
		label.Text = ""
	end
	local oldIcon = talk:FindFirstChild("Icon")
	local iconPos = UDim2.fromScale(0.5, 0.3659)
	local iconSize = UDim2.fromScale(0, 0.6585)
	if oldIcon and oldIcon:IsA("GuiObject") then
		iconPos, iconSize = oldIcon.Position, oldIcon.Size
		oldIcon:Destroy()
	end
	local icon = make("TextLabel", {
		Name = "Icon",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = iconPos,
		Size = iconSize,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Font = Enum.Font.GothamBold,
		TextScaled = true,
		TextWrapped = true,
		TextColor3 = hex("#4a2e1a"),
		Text = utf8.char(0x1F44B),
		ZIndex = 3,
	}, talk)
	make("UIAspectRatioConstraint", {
		AspectRatio = 1,
		AspectType = Enum.AspectType.ScaleWithParentSize,
		DominantAxis = Enum.DominantAxis.Height,
	}, icon)
	make("UITextSizeConstraint", { MinTextSize = 14, MaxTextSize = 44 }, icon)
	talk.Parent = buttons
	table.insert(out, string.format("built %s: %d descendants, Visible %s, LayoutOrder %d", talk:GetFullName(), #talk:GetDescendants(), tostring(talk.Visible), talk.LayoutOrder))
end
return table.concat(out, "\n")
