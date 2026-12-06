assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- Giant Pumpkin v2 Drop 4.1 "The fair comes alive", experience-designer build (2026-10-16), write chunk 04:
-- LoadingGui.Programme.List (architecture A1, A5, A6; UI Brief "Programme"): Heading (Luckiest Guy 18) and Row1..Row5,
-- each at least 44 px tall (AutomaticSize Y grows it), with a 32 px Icon, Name (Nunito ExtraBold 17), When (Nunito Bold
-- 15), Highlight (hidden: a pumpkin outline, a faint pumpkin wash and a small Arrow pointing at the picture, so the lead's
-- row is marked by shape and outline, not colour alone) and a decorative Divider. Rows stack in a UIListLayout. Every
-- label ships empty; icons ship Image "" with a PortraitKey. Refuses to run twice.
local RF = game:GetService("ReplicatedFirst")
local gui = RF:FindFirstChild("LoadingGui")
local programme = if gui then gui:FindFirstChild("Programme") else nil
if programme == nil then
	return "MISSING: ReplicatedFirst.LoadingGui.Programme (run chunk 03 first)"
end
if programme:FindFirstChild("List") then
	return "LoadingGui.Programme.List exists: skipped"
end
local NUNITO = "rbxasset://fonts/families/Nunito.json"
local LUCKIEST = Font.fromEnum(Enum.Font.LuckiestGuy)
local EXTRABOLD = Font.new(NUNITO, Enum.FontWeight.ExtraBold)
local BOLD = Font.new(NUNITO, Enum.FontWeight.Bold)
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

local list = make("Frame", {
	Name = "List",
	Position = UDim2.fromScale(0.55, 0),
	Size = UDim2.new(0.45, 0, 1, -50),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ZIndex = 1,
})
list:SetAttribute("WidePosition", UDim2.fromScale(0.55, 0))
list:SetAttribute("WideSize", UDim2.new(0.45, 0, 1, -50))
list:SetAttribute("TallPosition", UDim2.new(0, 0, 0.38, 56))
list:SetAttribute("TallSize", UDim2.new(1, 0, 0.62, -112))
make("UIListLayout", {
	FillDirection = Enum.FillDirection.Vertical,
	HorizontalAlignment = Enum.HorizontalAlignment.Left,
	VerticalAlignment = Enum.VerticalAlignment.Top,
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, 0),
}, list)
make("TextLabel", {
	Name = "Heading",
	LayoutOrder = 0,
	Size = UDim2.new(1, 0, 0, 26),
	AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundTransparency = 1,
	FontFace = LUCKIEST,
	TextSize = 18,
	TextColor3 = hex("#fff3dc"),
	TextWrapped = true,
	TextScaled = false,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Center,
	Text = "",
	ZIndex = 2,
}, list)
for k = 1, 5 do
	local row = make("Frame", {
		Name = "Row" .. k,
		LayoutOrder = k,
		Size = UDim2.new(1, 0, 0, 44),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 1,
	}, list)
	local highlight = make("Frame", {
		Name = "Highlight",
		Position = UDim2.fromOffset(-6, 1),
		Size = UDim2.new(1, 6, 1, -2),
		BackgroundColor3 = hex("#ef7d22"),
		BackgroundTransparency = 0.86,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 1,
	}, row)
	make("UICorner", { CornerRadius = UDim.new(0, 8) }, highlight)
	make("UIStroke", {
		Color = hex("#ef7d22"),
		Thickness = 2,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		LineJoinMode = Enum.LineJoinMode.Round,
	}, highlight)
	make("Frame", {
		Name = "Arrow",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.fromOffset(10, 10),
		Rotation = 45,
		BackgroundColor3 = hex("#ef7d22"),
		BorderSizePixel = 0,
		ZIndex = 1,
	}, highlight)
	local icon = make("ImageLabel", {
		Name = "Icon",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 2, 0.5, 0),
		Size = UDim2.fromOffset(32, 32),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Image = "",
		ScaleType = Enum.ScaleType.Fit,
		ZIndex = 2,
	}, row)
	icon:SetAttribute("PortraitKey", "Items.Prize")
	make("TextLabel", {
		Name = "Name",
		Position = UDim2.fromOffset(44, 5),
		Size = UDim2.new(1, -48, 0, 19),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		FontFace = EXTRABOLD,
		TextSize = 17,
		TextColor3 = hex("#fff3dc"),
		TextWrapped = true,
		TextScaled = false,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		Text = "",
		ZIndex = 2,
	}, row)
	make("TextLabel", {
		Name = "When",
		Position = UDim2.fromOffset(44, 25),
		Size = UDim2.new(1, -48, 0, 16),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		FontFace = BOLD,
		TextSize = 15,
		TextColor3 = hex("#e9d3a7"),
		TextWrapped = true,
		TextScaled = false,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		Text = "",
		ZIndex = 2,
	}, row)
	make("Frame", {
		Name = "Divider",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 44, 1, 0),
		Size = UDim2.new(1, -44, 0, 1),
		BackgroundColor3 = hex("#fff3dc"),
		BackgroundTransparency = 0.86,
		BorderSizePixel = 0,
		ZIndex = 1,
	}, row)
end

list.Parent = programme
return string.format("built %s: %d descendants", list:GetFullName(), #list:GetDescendants())
