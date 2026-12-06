assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 2 "Showtime", experience-designer build, chunk 6: Workspace.Map.Arena.HeadlineScreen.
-- HeadlineGui.ShowLayer (FD6, spec 4.3), part 1: the layer, its NextPlate and its Glitch. A GUI inside the
-- existing LED-wall SurfaceGui (canvas 1920x240, 10 px per stud); it adds no part. Creates ShowLayer when
-- missing and resets its properties, keeping its other children (chunk 7 replaces its own by name); replaces
-- NextPlate and Glitch by name. The layer is one wall section (0.18 x 1 = 345.6 x 240 px, 34.6 x 24 studs)
-- whose X ShowFx docks per client over your booth: clamp((cx + 96) / 192, 0.09, 0.91), the same X as the
-- docked RivalPanel. ZIndex 6 puts it over RivalPanel (3) and BurstLayer (5); ClipsDescendants keeps the
-- glitch slices inside the section.
-- NAMING: the glitch slices are Slice1..Slice6, not FD6's Bar1..Bar6: Assets.NeonParts lists Bar1, Bar2 and
-- Bar3, and Main's boot check checkNeon walks every Workspace.Map descendant with one of those names and
-- errors ("must be a Part with Material Neon") - Frames called Bar1..Bar3 here would stop the server boot.
-- NextPlate (an addition to FD6): the NightInk plate behind the between-songs line and count, so they read
-- over the wall's own CROWD and track labels and the visualiser under the section. Hidden by default.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local function fresh(module)
	local copy = module:Clone()
	local ok, result = pcall(require, copy)
	copy:Destroy()
	assert(ok, result)
	return result
end
local Content = fresh(ReplicatedStorage.Shared.Config.Content)
local Palette = Content.Palette

local function hex(name)
	local value = Palette[name]
	assert(type(value) == "string", "Content.Palette." .. name .. " is missing")
	return Color3.fromHex(value)
end
local function new(className, props, parent)
	local instance = Instance.new(className)
	for key, value in props do
		instance[key] = value
	end
	if parent then
		instance.Parent = parent
	end
	return instance
end

local LAYER_WIDTH = 0.18 -- FD6
local PLATE_INSET_PX = 6 -- room inside the clipped layer for the plate's 3 px outer stroke
local EDGE_PX = 2 -- each slice's LaserCyan top edge (0.2 stud; the spec's 1 px is under a phone pixel)
-- Six horizontal slices at fixed rows (Scale of the section): y, height, rest x, width, colour.
local SLICES = {
	{ y = 0.06, h = 0.10, x = 0.00, w = 1.00, colour = "StagePurple" },
	{ y = 0.21, h = 0.08, x = 0.12, w = 0.80, colour = "EdgePurple" },
	{ y = 0.33, h = 0.14, x = 0.00, w = 1.00, colour = "StagePurple" },
	{ y = 0.52, h = 0.09, x = 0.20, w = 0.70, colour = "EdgePurple" },
	{ y = 0.66, h = 0.12, x = 0.05, w = 0.90, colour = "StagePurple" },
	{ y = 0.84, h = 0.08, x = 0.00, w = 1.00, colour = "EdgePurple" },
}

local screen = workspace:FindFirstChild("Map")
	and workspace.Map:FindFirstChild("Arena")
	and workspace.Map.Arena:FindFirstChild("HeadlineScreen")
assert(screen and screen:IsA("BasePart"), "Workspace.Map.Arena.HeadlineScreen is missing")
local gui = screen:FindFirstChild("HeadlineGui")
assert(gui and gui:IsA("SurfaceGui"), "HeadlineScreen.HeadlineGui is missing")

local layer = gui:FindFirstChild("ShowLayer")
if layer and not layer:IsA("Frame") then
	layer:Destroy()
	layer = nil
end
if layer == nil then
	layer = new("Frame", { Name = "ShowLayer" })
end
layer.AnchorPoint = Vector2.new(0.5, 0)
layer.Position = UDim2.fromScale(0.5, 0) -- X docked per client by ShowFx
layer.Size = UDim2.fromScale(LAYER_WIDTH, 1)
layer.BackgroundTransparency = 1
layer.BorderSizePixel = 0
layer.Active = false
layer.Visible = false
layer.ClipsDescendants = true
layer.ZIndex = 6
for _, name in { "NextPlate", "Glitch" } do
	local old = layer:FindFirstChild(name)
	if old then
		old:Destroy()
	end
end

local plate = new("Frame", {
	Name = "NextPlate",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.new(1, -2 * PLATE_INSET_PX, 1, -2 * PLATE_INSET_PX),
	BackgroundColor3 = hex("NightInk"),
	BackgroundTransparency = 0.1,
	BorderSizePixel = 0,
	Active = false,
	Visible = false,
	ZIndex = 1,
}, layer)
new("UIStroke", {
	Name = "Edge",
	Color = hex("Ultraviolet"),
	Thickness = 3,
	ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
}, plate)

-- Glitch: NightInk over the section (its BackgroundTransparency tweens 1 -> 0 over Showtime.VoltGlitchSeconds,
-- the slices fade out on the same curve); slices step sideways by at most StepScale of the width, at most
-- StepHz times a second, at steady brightness.
local glitch = new("Frame", {
	Name = "Glitch",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = hex("NightInk"),
	BackgroundTransparency = 0,
	BorderSizePixel = 0,
	Active = false,
	Visible = false,
	ZIndex = 2,
})
glitch:SetAttribute("StepScale", 0.06)
glitch:SetAttribute("StepHz", 2)
for index, look in SLICES do
	local slice = new("Frame", {
		Name = "Slice" .. index,
		Position = UDim2.fromScale(look.x, look.y),
		Size = UDim2.fromScale(look.w, look.h),
		BackgroundColor3 = hex(look.colour),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 2,
	}, glitch)
	slice:SetAttribute("RestX", look.x)
	new("Frame", {
		Name = "Edge",
		Position = UDim2.fromScale(0, 0),
		Size = UDim2.new(1, 0, 0, EDGE_PX),
		BackgroundColor3 = hex("LaserCyan"),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 3,
	}, slice)
end
glitch.Parent = layer
if layer.Parent ~= gui then
	layer.Parent = gui
end

local names = {}
for _, child in glitch:GetChildren() do
	table.insert(names, child.Name)
end
table.sort(names)
return string.format(
	"ShowLayer z=%d size=%s clips=%s visible=%s | NextPlate %s | Glitch: %s (%d descendants)",
	layer.ZIndex,
	tostring(layer.Size),
	tostring(layer.ClipsDescendants),
	tostring(layer.Visible),
	tostring(plate.Size),
	table.concat(names, ", "),
	#glitch:GetDescendants()
)
