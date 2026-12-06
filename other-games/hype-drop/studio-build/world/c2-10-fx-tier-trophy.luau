assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 2 "Showtime", experience-designer build, chunk 10: ReplicatedStorage.Assets.Fx TierRing,
-- TierGlint and TrophyRise (FD6, spec 4.5). Destroys and rebuilds only these three; the 12 Phase 0 templates
-- and the other Assets folders are never touched. Same conventions as world/p0-w1-3-fx-templates.luau:
-- built-in textures only, every emitter Enabled false, burst emitters Rate 0 with a BurstCount attribute
-- (<= Balance.Fx.MaxBurstParticles 40) fired with :Emit, no Light instance, every part Anchored with
-- CanCollide, CanQuery, CanTouch and CastShadow false.
-- TierRing: a BillboardGui (studs) StageFx sizes to WidthFactor x the piece's bounding-box width and centres
-- on the box; its Ring grows by UIScale "Scale" 1 -> Showtime.TierRingGrow while the stroke fades over
-- Showtime.TierRingSeconds (ClipsDescendants false so the grown ring is never cut). Enabled false until it
-- plays. TierGlint: a steady twinkle at the piece centre, Rate set per tier at run time; ZOffset pulls the
-- glints toward the camera so the piece's own mesh does not hide them. TrophyRise: three parts, 1.1 studs
-- tall, pivot at the base's bottom centre (PivotTo the plate top lands it standing).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local function fresh(module)
	local copy = module:Clone()
	local ok, result = pcall(require, copy)
	copy:Destroy()
	assert(ok, result)
	return result
end
local Balance = fresh(ReplicatedStorage.Shared.Config.Balance)
local Content = fresh(ReplicatedStorage.Shared.Config.Content)
local Palette = Content.Palette
local MAX_BURST = Balance.Fx.MaxBurstParticles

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
local function ns(...)
	local values = { ... }
	local points = {}
	for index = 1, #values, 2 do
		table.insert(points, NumberSequenceKeypoint.new(values[index], values[index + 1]))
	end
	return NumberSequence.new(points)
end
local function part(name, shape, size, cframe, colour, reflectance, parent)
	return new("Part", {
		Name = name,
		Shape = shape,
		Size = size,
		CFrame = cframe,
		Color = colour,
		Material = Enum.Material.SmoothPlastic,
		Reflectance = reflectance,
		Anchored = true,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		CastShadow = false,
		TopSurface = Enum.SurfaceType.Smooth,
		BottomSurface = Enum.SurfaceType.Smooth,
	}, parent)
end

local SPARKLES = "rbxasset://textures/particles/sparkles_main.dds"
local GOLD = hex("PerfectGold")
local WHITE = hex("ChromeWhite")
local TROPHY_BURST = 16
assert(TROPHY_BURST <= MAX_BURST, "TrophyRise burst above Fx.MaxBurstParticles")

local fx = ReplicatedStorage:FindFirstChild("Assets") and ReplicatedStorage.Assets:FindFirstChild("Fx")
assert(fx, "ReplicatedStorage.Assets.Fx is missing")
for _, name in { "TierRing", "TierGlint", "TrophyRise" } do
	local old = fx:FindFirstChild(name)
	if old then
		old:Destroy()
	end
end

-- TierRing
local ringGui = new("BillboardGui", {
	Name = "TierRing",
	Size = UDim2.fromScale(4, 4), -- studs; StageFx sets WidthFactor x the piece width
	LightInfluence = 0,
	Brightness = 1,
	AlwaysOnTop = false,
	ClipsDescendants = false,
	Enabled = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
ringGui:SetAttribute("WidthFactor", 1.2)
local ring = new("Frame", {
	Name = "Ring",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Active = false,
}, ringGui)
new("UICorner", { Name = "Corner", CornerRadius = UDim.new(0.5, 0) }, ring)
new("UIStroke", {
	Name = "Stroke",
	Color = GOLD,
	Thickness = 6,
	Transparency = 0,
	ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
}, ring)
new("UIScale", { Name = "Scale", Scale = 1 }, ring)
ringGui.Parent = fx

-- TierGlint
local glint = new("Attachment", { Name = "TierGlint" })
new("ParticleEmitter", {
	Name = "Glint",
	Texture = SPARKLES,
	Color = ColorSequence.new(GOLD, WHITE),
	LightEmission = 1,
	Lifetime = NumberRange.new(0.8, 1.2),
	Speed = NumberRange.new(0.5, 1.2),
	SpreadAngle = Vector2.new(180, 180),
	Drag = 0.5,
	Size = ns(0, 0.1, 0.3, 0.35, 1, 0), -- a twinkle: grows, then shrinks to nothing
	Transparency = ns(0, 0.2, 0.7, 0.2, 1, 1),
	Rotation = NumberRange.new(0, 360),
	RotSpeed = NumberRange.new(-90, 90),
	ZOffset = 1.5,
	Rate = 0, -- Showtime.TierGlintRate x (tier - 1) x the quality scale, set by StageFx
	Enabled = false,
}, glint)
glint.Parent = fx

-- TrophyRise: Base (TrussViolet), Cup (a gold cylinder standing up), Handles (a gold bar through its top half).
local trophy = new("Model", { Name = "TrophyRise" })
local base = part("Base", Enum.PartType.Block, Vector3.new(0.7, 0.3, 0.7), CFrame.new(0, 0.15, 0), hex("TrussViolet"), 0, trophy)
part(
	"Cup",
	Enum.PartType.Cylinder,
	Vector3.new(0.8, 0.9, 0.9), -- the cylinder axis is X: 0.8 tall once turned upright, 0.9 wide
	CFrame.new(0, 0.7, 0) * CFrame.Angles(0, 0, math.rad(90)),
	GOLD,
	0.15,
	trophy
)
part("Handles", Enum.PartType.Block, Vector3.new(1.3, 0.15, 0.15), CFrame.new(0, 0.85, 0), GOLD, 0.15, trophy)
local burst = new("Attachment", { Name = "Burst", Position = Vector3.new(0, 0.95, 0) }, base) -- the cup's rim
local sparkles = new("ParticleEmitter", {
	Name = "Sparkles",
	Texture = SPARKLES,
	Color = ColorSequence.new(GOLD, WHITE),
	LightEmission = 1,
	Lifetime = NumberRange.new(0.5, 0.9),
	Speed = NumberRange.new(3, 6),
	SpreadAngle = Vector2.new(60, 60),
	EmissionDirection = Enum.NormalId.Top,
	Acceleration = Vector3.new(0, -8, 0),
	Drag = 1,
	Size = ns(0, 0.35, 1, 0),
	Transparency = ns(0, 0, 0.8, 0.2, 1, 1),
	Rotation = NumberRange.new(0, 360),
	RotSpeed = NumberRange.new(-180, 180),
	ZOffset = 0.5,
	Rate = 0,
	Enabled = false,
}, burst)
sparkles:SetAttribute("BurstCount", TROPHY_BURST)
trophy.PrimaryPart = base
trophy.WorldPivot = CFrame.new(0, 0, 0)
trophy.Parent = fx

local lines = {}
for _, name in { "TierRing", "TierGlint", "TrophyRise" } do
	local item = fx:FindFirstChild(name)
	local text = name .. " [" .. (item and item.ClassName or "MISSING") .. "]"
	if item then
		for _, d in item:GetDescendants() do
			if d:IsA("BasePart") then
				text ..= string.format(" | %s %s anch=%s col=%s q=%s t=%s sh=%s", d.Name, tostring(d.Size), tostring(d.Anchored), tostring(d.CanCollide), tostring(d.CanQuery), tostring(d.CanTouch), tostring(d.CastShadow))
			elseif d:IsA("ParticleEmitter") then
				text ..= string.format(" | emitter %s enabled=%s rate=%g burst=%s", d.Name, tostring(d.Enabled), d.Rate, tostring(d:GetAttribute("BurstCount")))
			end
		end
	end
	table.insert(lines, text)
end
local _, size = trophy:GetBoundingBox()
table.insert(lines, "TrophyRise box " .. tostring(size) .. " pivot " .. tostring(trophy.WorldPivot.Position) .. " | Fx children " .. #fx:GetChildren())
return table.concat(lines, "\n")
