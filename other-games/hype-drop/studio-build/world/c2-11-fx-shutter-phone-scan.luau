assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 2 "Showtime", experience-designer build, chunk 11: ReplicatedStorage.Assets.Fx VenueShutter,
-- PhoneLight and ScanPlane (FD6, spec 4.5). Destroys and rebuilds only these three. Built-in looks only (no
-- image upload), no Light instance, every part Anchored with CanCollide, CanQuery, CanTouch and CastShadow false.
-- Venue build: Aiden's call 1 defaults to B (hologram print: ScanPlane) and may still change to A (door and
-- crane: VenueShutter); both are built so either answer needs no new build.
-- VenueShutter (A): one Door 22 x 18 x 0.2, EdgePurple, with the SurfaceGui Ribs on its Back face (+Z, toward
-- the camera; 20 px per stud): Rib01..Rib18 (TrussViolet, 0.25 stud tall, 1 stud apart, laid in px from the
-- top) and BottomGlow (AuraMagenta, 0.3 stud, anchored to the bottom edge). The model's pivot is the top edge's
-- centre, so a roll is Door.Size.Y between RolledStuds and 18 with the top fixed: the ribs unroll from the top
-- and the glow strip rides the moving bottom edge. LightInfluence 0 keeps the ribs and the glow strip readable
-- in the dark stage.
-- PhoneLight: a Neon phone screen 0.25 x 0.45 x 0.05, ChromeWhite; every AltEvery-th light is AltPalette.
-- ScanPlane (B): a LaserCyan Neon plane 24 x 0.15 x 8 at Transparency 0.35 that sweeps down the old backdrop
-- and up through the new one; the hologram look it leaves is HoloShop's (no new value: Balance.Fx.
-- HologramMaterial ForceField, Content.Palette.Ultraviolet, Balance.Fx.HologramTransparency 0.55, falling back
-- to Neon at Balance.Fx.HologramFallbackTransparency 0.7).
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
local function flatPart(name, size, cframe, colour, material, transparency, parent)
	return new("Part", {
		Name = name,
		Size = size,
		CFrame = cframe,
		Color = colour,
		Material = material,
		Transparency = transparency,
		Anchored = true,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		CastShadow = false,
		TopSurface = Enum.SurfaceType.Smooth,
		BottomSurface = Enum.SurfaceType.Smooth,
	}, parent)
end

local DOOR = Vector3.new(22, 18, 0.2)
local RIB_PPS = 20 -- SurfaceGui pixels per stud
local RIB_COUNT = 18
local RIB_PX = 5 -- 0.25 stud
local RIB_PITCH_PX = 20 -- 1 stud apart
local RIB_TOP_PX = 8
local GLOW_PX = 6 -- 0.3 stud

local fx = ReplicatedStorage:FindFirstChild("Assets") and ReplicatedStorage.Assets:FindFirstChild("Fx")
assert(fx, "ReplicatedStorage.Assets.Fx is missing")
for _, name in { "VenueShutter", "PhoneLight", "ScanPlane" } do
	local old = fx:FindFirstChild(name)
	if old then
		old:Destroy()
	end
end

-- VenueShutter (option A)
local shutter = new("Model", { Name = "VenueShutter" })
shutter:SetAttribute("RolledStuds", 0.4) -- the door's height when rolled up
local door = flatPart(
	"Door",
	DOOR,
	CFrame.new(0, DOOR.Y / 2, 0),
	hex("EdgePurple"),
	Enum.Material.SmoothPlastic,
	0,
	shutter
)
local ribs = new("SurfaceGui", {
	Name = "Ribs",
	Face = Enum.NormalId.Back,
	SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
	PixelsPerStud = RIB_PPS,
	LightInfluence = 0,
	Brightness = 1,
	AlwaysOnTop = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
for index = 1, RIB_COUNT do
	new("Frame", {
		Name = string.format("Rib%02d", index),
		Position = UDim2.new(0, 0, 0, RIB_TOP_PX + (index - 1) * RIB_PITCH_PX),
		Size = UDim2.new(1, 0, 0, RIB_PX),
		BackgroundColor3 = hex("TrussViolet"),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		Active = false,
		ZIndex = 1,
	}, ribs)
end
new("Frame", {
	Name = "BottomGlow",
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.fromScale(0, 1),
	Size = UDim2.new(1, 0, 0, GLOW_PX),
	BackgroundColor3 = hex("AuraMagenta"),
	BackgroundTransparency = 0,
	BorderSizePixel = 0,
	Active = false,
	ZIndex = 2,
}, ribs)
ribs.Parent = door
shutter.PrimaryPart = door
shutter.WorldPivot = CFrame.new(0, DOOR.Y, 0) -- the top edge's centre
shutter.Parent = fx

-- PhoneLight
local phone = flatPart(
	"PhoneLight",
	Vector3.new(0.25, 0.45, 0.05),
	CFrame.new(),
	hex("ChromeWhite"),
	Enum.Material.Neon,
	0,
	nil
)
phone:SetAttribute("AltPalette", "LaserCyan")
phone:SetAttribute("AltEvery", 3)
phone.Parent = fx

-- ScanPlane (option B)
local scan = flatPart(
	"ScanPlane",
	Vector3.new(24, 0.15, 8),
	CFrame.new(),
	hex("LaserCyan"),
	Enum.Material.Neon,
	0.35,
	nil
)
scan.Parent = fx

local lines = {}
for _, name in { "VenueShutter", "PhoneLight", "ScanPlane" } do
	local item = fx:FindFirstChild(name)
	local text = name .. " [" .. (item and item.ClassName or "MISSING") .. "]"
	if item then
		local parts = if item:IsA("BasePart") then { item } else {}
		for _, d in item:GetDescendants() do
			if d:IsA("BasePart") then
				table.insert(parts, d)
			end
		end
		for _, p in parts do
			text ..= string.format(" | %s %s %s %s tr=%g anch=%s col=%s q=%s t=%s sh=%s", p.Name, tostring(p.Size), p.Material.Name, p.Color:ToHex(), p.Transparency, tostring(p.Anchored), tostring(p.CanCollide), tostring(p.CanQuery), tostring(p.CanTouch), tostring(p.CastShadow))
		end
	end
	table.insert(lines, text)
end
table.insert(lines, string.format("Ribs: %d frames, face %s, %d px/stud | shutter pivot %s | Fx children %d", #ribs:GetChildren(), ribs.Face.Name, ribs.PixelsPerStud, tostring(shutter.WorldPivot.Position), #fx:GetChildren()))
return table.concat(lines, "\n")
