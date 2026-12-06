assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- Giant Pumpkin v2 Drop 4.1 "The fair comes alive", experience-designer build (2026-10-16), write chunk 05:
-- LoadingGui.Programme.Footer (architecture A3, A5; UI Brief "Programme"): the strip under the picture, level with the
-- SkipButton. Progress.Track (6 px), Progress.Fill (pumpkin, Size X scale = n of N, starts at 0), Progress.Shimmer
-- (hidden: the soft light that slides along the track before Loaded, never a fake fill) and Status (Nunito Heavy 14,
-- ships empty). Refuses to run twice.
local RF = game:GetService("ReplicatedFirst")
local gui = RF:FindFirstChild("LoadingGui")
local programme = if gui then gui:FindFirstChild("Programme") else nil
if programme == nil then
	return "MISSING: ReplicatedFirst.LoadingGui.Programme (run chunk 03 first)"
end
if programme:FindFirstChild("Footer") then
	return "LoadingGui.Programme.Footer exists: skipped"
end
local HEAVY = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Heavy)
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

local footer = make("Frame", {
	Name = "Footer",
	Position = UDim2.new(0, 0, 1, -44),
	Size = UDim2.new(0.53, 0, 0, 44),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ZIndex = 1,
})
footer:SetAttribute("WidePosition", UDim2.new(0, 0, 1, -44))
footer:SetAttribute("WideSize", UDim2.new(0.53, 0, 0, 44))
footer:SetAttribute("TallPosition", UDim2.new(0, 0, 0.38, 6))
footer:SetAttribute("TallSize", UDim2.new(1, 0, 0, 44))
local progress = make("Frame", {
	Name = "Progress",
	Position = UDim2.fromOffset(2, 10),
	Size = UDim2.new(1, -4, 0, 6),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ZIndex = 1,
}, footer)
local track = make("Frame", {
	Name = "Track",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = hex("#1f130a"),
	BorderSizePixel = 0,
	ZIndex = 1,
}, progress)
make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, track)
make("UIStroke", {
	Color = hex("#8a5a35"),
	Thickness = 1,
	ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	LineJoinMode = Enum.LineJoinMode.Round,
}, track)
local fill = make("Frame", {
	Name = "Fill",
	Size = UDim2.fromScale(0, 1),
	BackgroundColor3 = hex("#ef7d22"),
	BorderSizePixel = 0,
	ZIndex = 2,
}, progress)
make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, fill)
local shimmer = make("Frame", {
	Name = "Shimmer",
	Size = UDim2.fromScale(0.22, 1),
	BackgroundColor3 = hex("#ffe7b5"),
	BorderSizePixel = 0,
	Visible = false,
	ZIndex = 3,
}, progress)
make("UIGradient", {
	Name = "Glow",
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.5, 0.25),
		NumberSequenceKeypoint.new(1, 1),
	}),
}, shimmer)
make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, shimmer)
make("TextLabel", {
	Name = "Status",
	Position = UDim2.fromOffset(2, 22),
	Size = UDim2.new(1, -4, 0, 16),
	AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundTransparency = 1,
	FontFace = HEAVY,
	TextSize = 14,
	TextColor3 = hex("#ffe7b5"),
	TextWrapped = true,
	TextScaled = false,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Center,
	Text = "",
	ZIndex = 2,
}, footer)

footer.Parent = programme
return string.format("built %s: %d descendants; Programme now %d", footer:GetFullName(), #footer:GetDescendants(), #programme:GetDescendants())
