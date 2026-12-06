assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- Giant Pumpkin v2 Drop 4.1 "The fair comes alive", experience-designer build (2026-10-16), write chunk 01:
-- ReplicatedFirst.LoadingBackdrop (architecture A5, UI Brief "Backdrop"). Frames only, no image: the warm brown curtain
-- (Fill, a #3a2416 -> #5b3a24 gradient that swallows taps, so the hidden thumbstick and jump never fire under it) and the
-- fair's rectangular bunting across the top 58 px band (red, cream, pumpkin and gold, the world's own flag colours).
-- ScreenInsets None, IgnoreGuiInset true, DisplayOrder 100, ResetOnSpawn false. Built in a container, parented once.
-- Refuses to run twice.
local RF = game:GetService("ReplicatedFirst")
if RF:FindFirstChild("LoadingBackdrop") then
	return "ReplicatedFirst.LoadingBackdrop exists: skipped"
end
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

local gui = make("ScreenGui", {
	Name = "LoadingBackdrop",
	ResetOnSpawn = false,
	DisplayOrder = 100,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	Enabled = true,
})
gui.IgnoreGuiInset = true
gui.ScreenInsets = Enum.ScreenInsets.None -- set after IgnoreGuiInset, which can rewrite it

local fill = make("Frame", {
	Name = "Fill",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = hex("#ffffff"),
	BackgroundTransparency = 0,
	BorderSizePixel = 0,
	Active = true,
	ZIndex = 1,
}, gui)
make("UIGradient", {
	Name = "Gradient",
	Color = ColorSequence.new(hex("#3a2416"), hex("#5b3a24")),
	Rotation = 90,
}, fill)

local bunting = make("Frame", {
	Name = "Bunting",
	Size = UDim2.new(1, 0, 0, 58),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ZIndex = 2,
}, gui)
make("Frame", {
	Name = "Cord",
	Position = UDim2.fromOffset(0, 12),
	Size = UDim2.new(1, 0, 0, 2),
	BackgroundColor3 = hex("#8a5a35"),
	BorderSizePixel = 0,
	ZIndex = 2,
}, bunting)
local flags = make("Frame", {
	Name = "Flags",
	Position = UDim2.fromOffset(0, 13),
	Size = UDim2.new(1, 0, 0, 40),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ZIndex = 3,
}, bunting)
local grid = make("UIGridLayout", {
	CellSize = UDim2.new(0.02, 0, 1, 0),
	CellPadding = UDim2.new(0.01125, 0, 0, 0),
	FillDirection = Enum.FillDirection.Horizontal,
	HorizontalAlignment = Enum.HorizontalAlignment.Center,
	VerticalAlignment = Enum.VerticalAlignment.Top,
	SortOrder = Enum.SortOrder.LayoutOrder,
	StartCorner = Enum.StartCorner.TopLeft,
}, flags)
make("UIAspectRatioConstraint", {
	AspectRatio = 0.78,
	AspectType = Enum.AspectType.ScaleWithParentSize,
	DominantAxis = Enum.DominantAxis.Width,
}, grid)
local FLAG_COLOURS = { "#c8473a", "#f3e3c3", "#ef7d22", "#e2c25a" }
for k = 1, 32 do
	make("Frame", {
		Name = string.format("Flag%02d", k),
		LayoutOrder = k,
		BackgroundColor3 = hex(FLAG_COLOURS[(k - 1) % #FLAG_COLOURS + 1]),
		BorderSizePixel = 0,
		Rotation = if k % 2 == 0 then 2 else -2,
		ZIndex = 3,
	}, flags)
end

gui.Parent = RF
return string.format(
	"built %s: %d descendants, IgnoreGuiInset %s, ScreenInsets %s, DisplayOrder %d, ResetOnSpawn %s",
	gui:GetFullName(),
	#gui:GetDescendants(),
	tostring(gui.IgnoreGuiInset),
	gui.ScreenInsets.Name,
	gui.DisplayOrder,
	tostring(gui.ResetOnSpawn)
)
