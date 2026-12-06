assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- Giant Pumpkin v2 Drop 4, experience-designer build (2026-10-15), replay file 13: the client templates (architecture-v2-drop4 A3, A7,
-- Clarity fix 4, S3, S4). No parts: BillboardGuis the client parents to an Attachment on Workspace.Terrain, and an Fx Attachment.
--   Assets.Ui.RipeBeacon (S3): an 84 x 104 px pin that floats over an own ripe pumpkin while its owner is away (AlwaysOnTop,
--     MaxDistance 600, LightInfluence 0, SizeOffset (0, 0.5) so its tail tip sits on the attachment): a soft gold Glow ring, a
--     paper Disc with the crop's Portrait (empty; the client sets the look), a green Tag with RipeLabel (Luckiest Guy 18, empty:
--     Text.TagRipe) and a Tail. Non-interactive: no button, Active false.
--   Assets.Ui.MoonBillboard (S4): an 80 x 80 stud billboard (Scale size) with a lavender Halo and the Moon picture (Items.Moon,
--     PortraitKey), AlwaysOnTop false so the windmill's blades cross it, LightInfluence 0, Brightness 1.15.
--   Assets.Fx.TendBurst (A7): an Attachment with two disabled emitters for Fx.burst (BurstDefault 24, at most 40): Leaves (green
--     squares thrown up and falling, BurstShare 0.5) and Glints (warm sparkles rising slowly, BurstShare 0.5). Engine textures only.
-- JackGlow exists already (Drop 1); nothing to add for A7's "JackGlow on the giant". One execute_luau call, Edit. Refuses to run twice.
local RS = game:GetService("ReplicatedStorage")
local ui = RS.Assets.Ui
local fx = RS.Assets.Fx
assert(ui:FindFirstChild("RipeBeacon") == nil and ui:FindFirstChild("MoonBillboard") == nil and fx:FindFirstChild("TendBurst") == nil, "templates already built")
assert(fx:FindFirstChild("JackGlow") ~= nil, "Assets.Fx.JackGlow is missing")
local portraitsSource = RS.Shared.Config.Portraits.Source
local moonId = string.match(portraitsSource, "\n%s*Moon = (%d+)")
assert(moonId, "Portraits.Items.Moon not found")

local LG = Font.new("rbxasset://fonts/families/LuckiestGuy.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
local function hex(h: string): Color3 return Color3.fromHex(h) end
local function make(class: string, props: { [string]: any }, parent: Instance?): any
	local i = Instance.new(class)
	for k, v in props do (i :: any)[k] = v end
	if parent then i.Parent = parent end
	return i
end
local function round(parent: Instance)
	make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, parent)
end
local function stroke(parent: Instance, color: string, thickness: number)
	make("UIStroke", { Name = "Stroke", Color = hex(color), Thickness = thickness, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, parent)
end
local function circle(name: string, color: string, transparency: number, w: number, h: number, cy: number, z: number, parent: Instance): Frame
	return make("Frame", { Name = name, BackgroundColor3 = hex(color), BackgroundTransparency = transparency, BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, cy, 0), Size = UDim2.new(w, 0, h, 0), ZIndex = z }, parent)
end

-- RipeBeacon (84 x 104 px; Scale of that canvas) -----------------------------------------------------------------------
local beacon = make("BillboardGui", {
	Name = "RipeBeacon", Size = UDim2.fromOffset(84, 104), SizeOffset = Vector2.new(0, 0.5), StudsOffsetWorldSpace = Vector3.zero,
	AlwaysOnTop = true, LightInfluence = 0, MaxDistance = 600, ClipsDescendants = false, Active = false, ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Enabled = true,
}, nil)
local glow = circle("Glow", "#ffd65a", 0.35, 80 / 84, 80 / 104, 40 / 104, 1, beacon)
round(glow)
stroke(glow, "#fff4b0", 3)
local disc = circle("Disc", "#fbf3df", 0, 64 / 84, 64 / 104, 40 / 104, 2, beacon)
round(disc)
stroke(disc, "#4a2e1a", 3)
local portrait = make("ImageLabel", {
	Name = "Portrait", BackgroundTransparency = 1, BorderSizePixel = 0, Image = "", ScaleType = Enum.ScaleType.Fit,
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 40 / 104, 0), Size = UDim2.new(54 / 84, 0, 54 / 104, 0), ZIndex = 3,
}, beacon)
portrait:SetAttribute("PortraitKey", "Crops.patch.plain") -- default; the client writes the ripe pumpkin's crop and look
local tail = make("Frame", { Name = "Tail", BackgroundColor3 = hex("#5c9a3c"), BorderSizePixel = 0, Rotation = 45,
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 92 / 104, 0), Size = UDim2.new(14 / 84, 0, 14 / 104, 0), ZIndex = 3 }, beacon)
stroke(tail, "#4a2e1a", 2)
local tag = make("Frame", { Name = "Tag", BackgroundColor3 = hex("#5c9a3c"), BorderSizePixel = 0,
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 78 / 104, 0), Size = UDim2.new(60 / 84, 0, 24 / 104, 0), ZIndex = 4 }, beacon)
round(tag)
stroke(tag, "#4a2e1a", 2)
make("TextLabel", {
	Name = "RipeLabel", Text = "", FontFace = LG, TextScaled = false, TextSize = 18, TextWrapped = false, TextColor3 = hex("#fff3dc"),
	BackgroundTransparency = 1, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 1),
	Size = UDim2.fromScale(1, 1), ZIndex = 5,
}, tag)
beacon.Parent = ui

-- MoonBillboard (80 x 80 studs) ----------------------------------------------------------------------------------------------
local moon = make("BillboardGui", {
	Name = "MoonBillboard", Size = UDim2.fromScale(80, 80), AlwaysOnTop = false, LightInfluence = 0, Brightness = 1.15,
	ClipsDescendants = false, Active = false, ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Enabled = true,
}, nil)
local halo = circle("Halo", "#c9b6f2", 0.8, 1.3, 1.3, 0.5, 1, moon)
round(halo)
local moonPicture = make("ImageLabel", {
	Name = "Moon", BackgroundTransparency = 1, BorderSizePixel = 0, Image = "rbxassetid://" .. moonId, ScaleType = Enum.ScaleType.Fit,
	Size = UDim2.fromScale(1, 1), ZIndex = 2,
}, moon)
moonPicture:SetAttribute("PortraitKey", "Items.Moon")
moon.Parent = ui

-- TendBurst ------------------------------------------------------------------------------------------------------------------
local burst = make("Attachment", { Name = "TendBurst" }, nil)
burst:SetAttribute("BurstDefault", 24)
burst:SetAttribute("Emission", "Point")
burst:SetAttribute("Use", "Prize tend (A7): at the giant's top, a burst of fresh leaves and warm glints")
local leaves = make("ParticleEmitter", {
	Name = "Leaves", Enabled = false, Rate = 4, Lifetime = NumberRange.new(0.9, 1.3), Speed = NumberRange.new(9, 14),
	SpreadAngle = Vector2.new(40, 40), EmissionDirection = Enum.NormalId.Top, Acceleration = Vector3.new(0, -24, 0), Drag = 0.6,
	Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 0.32) }),
	Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.8, 0), NumberSequenceKeypoint.new(1, 1) }),
	Color = ColorSequence.new(hex("#93d36c"), hex("#5c9a3c")), LightEmission = 0.1, LightInfluence = 0.6,
	Texture = "rbxasset://textures/particles/SquareParticle.png", ZOffset = 1, Rotation = NumberRange.new(0, 360),
	RotSpeed = NumberRange.new(-240, 240), Orientation = Enum.ParticleOrientation.FacingCamera,
}, burst)
leaves:SetAttribute("BurstShare", 0.5)
local glints = make("ParticleEmitter", {
	Name = "Glints", Enabled = false, Rate = 4, Lifetime = NumberRange.new(0.8, 1.3), Speed = NumberRange.new(2, 5),
	SpreadAngle = Vector2.new(180, 180), EmissionDirection = Enum.NormalId.Top, Acceleration = Vector3.new(0, 3, 0), Drag = 1.5,
	Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.15), NumberSequenceKeypoint.new(0.3, 0.6), NumberSequenceKeypoint.new(1, 0) }),
	Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0.3) }),
	Color = ColorSequence.new(hex("#ffd35c"), hex("#fff4b0")), LightEmission = 0.8, LightInfluence = 0.5,
	Texture = "rbxasset://textures/particles/sparkles_main.dds", ZOffset = 3, Rotation = NumberRange.new(0, 360),
	RotSpeed = NumberRange.new(-90, 90), Orientation = Enum.ParticleOrientation.FacingCamera,
}, burst)
glints:SetAttribute("BurstShare", 0.5)
burst.Parent = fx
return string.format("built %s (%d), %s (%d), %s (%d)", beacon:GetFullName(), #beacon:GetDescendants(), moon:GetFullName(), #moon:GetDescendants(), burst:GetFullName(), #burst:GetDescendants())
