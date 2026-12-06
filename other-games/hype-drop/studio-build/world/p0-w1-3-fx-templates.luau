assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 0, world-builder run 1, chunk 3: ReplicatedStorage.Assets.Fx, the 12 effect templates (A:925-926; rev 3 A1 #25).
-- Run through execute_luau (Edit). Idempotent: only the 12 named templates are destroyed and rebuilt; the other Assets folders (GearPreview, Crowd, Accessories, Rigs) are never touched.
-- Shape of every template (so StageFx finds things by name and by class):
--   * particle templates: an Attachment named like the effect, holding one or two ParticleEmitters named by role (Sparks, Glow, Pieces, ...). Built-in rbxasset textures only
--     (sparkles_main.dds, smoke_main.dds, SquareParticle.png). Every emitter ships Enabled false. Burst emitters have Rate 0 and are fired with :Emit(n); the intended
--     default n is the number attribute BurstCount (always <= 40 = Balance.Fx.MaxBurstParticles). Steady emitters (AuraWisp, PyroGlow) keep their base Rate and Enabled false.
--   * LaserBeams and LightCones: a Beam each (style templates, Attachment0/1 nil, Enabled false), the same values as the Phase 2 gear beams LaserBeam1..6 / LightCone1..5.
--   * AuraWisp also holds the PointLight AuraLight (#FF3DA8, Enabled false).
--   * HeadlineBurst: rev 3 Q19 makes it a SurfaceGui ring, so it is a Frame (UICorner + UIStroke) = the ring as it starts; HeadlineGui.BurstLayer is the live copy in the LED wall.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SPARKLES = "rbxasset://textures/particles/sparkles_main.dds"
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
local SQUARE = "rbxasset://textures/particles/SquareParticle.png"

local MAGENTA = Color3.fromHex("FF3DA8")
local CYAN = Color3.fromHex("2EF2FF")
local VIOLET = Color3.fromHex("8A5CFF")
local GOLD = Color3.fromHex("FFD34D")
local WHITE = Color3.fromHex("F2EEFF")
local FLOOR = Color3.fromHex("1E1236")
local DUST = Color3.fromHex("C9C2E6")
local GREY = Color3.fromHex("9A96B0")

local assets = ReplicatedStorage:FindFirstChild("Assets")
assert(assets, "ReplicatedStorage.Assets is missing")
local fx = assets:FindFirstChild("Fx")
if not fx then
	fx = Instance.new("Folder")
	fx.Name = "Fx"
	fx.Parent = assets
end

local NAMES = { "TapSpark", "FizzleSpark", "AuraWisp", "Confetti", "PyroBurst", "PyroGlow", "FogPuff", "LaserBeams", "LightCones", "HologramShimmer", "GearLand", "HeadlineBurst" }
for _, n in ipairs(NAMES) do
	local old = fx:FindFirstChild(n)
	if old then
		old:Destroy()
	end
end

-- NumberSequence from t, v pairs
local function ns(...)
	local a = { ... }
	local pts = {}
	for i = 1, #a, 2 do
		pts[#pts + 1] = NumberSequenceKeypoint.new(a[i], a[i + 1])
	end
	return NumberSequence.new(pts)
end

local function attachment(name)
	local a = Instance.new("Attachment")
	a.Name = name
	return a
end

local function emitter(parent, name, p)
	assert(p.burst == nil or p.burst <= 40, name .. ": burst above 40")
	local e = Instance.new("ParticleEmitter")
	e.Name = name
	e.Texture = p.texture
	e.Color = p.color
	e.LightEmission = p.lightEmission or 0
	e.Lifetime = p.lifetime
	e.Speed = p.speed
	e.SpreadAngle = p.spread or Vector2.new(0, 0)
	e.Acceleration = p.accel or Vector3.zero
	e.Drag = p.drag or 0
	e.Size = p.size
	e.Transparency = p.transparency
	e.Rotation = p.rotation or NumberRange.new(0, 360)
	e.RotSpeed = p.rotSpeed or NumberRange.new(0, 0)
	e.EmissionDirection = p.direction or Enum.NormalId.Top
	e.Rate = p.rate or 0
	e.Enabled = false
	if p.burst then
		e:SetAttribute("BurstCount", p.burst)
	end
	e.Parent = parent
	return e
end

-- 1 TapSpark: small gold sparks at the cue (perfect hit)
do
	local a = attachment("TapSpark")
	emitter(a, "Sparks", {
		texture = SPARKLES, color = ColorSequence.new(GOLD), lightEmission = 1,
		lifetime = NumberRange.new(0.25, 0.45), speed = NumberRange.new(6, 14), spread = Vector2.new(180, 180),
		accel = Vector3.new(0, -12, 0), drag = 2, size = ns(0, 0.45, 1, 0), transparency = ns(0, 0, 1, 1),
		rotSpeed = NumberRange.new(-180, 180), rate = 0, burst = 10,
	})
	a.Parent = fx
end

-- 2 FizzleSpark: grey, dull, falling (off-beat tap)
do
	local a = attachment("FizzleSpark")
	emitter(a, "Sparks", {
		texture = SPARKLES, color = ColorSequence.new(GREY), lightEmission = 0.2,
		lifetime = NumberRange.new(0.2, 0.35), speed = NumberRange.new(3, 7), spread = Vector2.new(70, 70),
		accel = Vector3.new(0, -25, 0), drag = 1, size = ns(0, 0.3, 1, 0), transparency = ns(0, 0.2, 1, 1),
		rotSpeed = NumberRange.new(-90, 90), rate = 0, burst = 6,
	})
	a.Parent = fx
end

-- 3 AuraWisp: Attachment with a steady ParticleEmitter (sparkles, #FF3DA8 -> #8A5CFF, LightEmission 1) plus a PointLight #FF3DA8
do
	local a = attachment("AuraWisp")
	emitter(a, "Wisps", {
		texture = SPARKLES, color = ColorSequence.new(MAGENTA, VIOLET), lightEmission = 1,
		lifetime = NumberRange.new(1.2, 2.2), speed = NumberRange.new(0.5, 1.5), spread = Vector2.new(180, 180),
		accel = Vector3.new(0, 2, 0), size = ns(0, 0, 0.2, 0.7, 1, 0), transparency = ns(0, 1, 0.2, 0.2, 1, 1),
		rotSpeed = NumberRange.new(-60, 60), rate = 8,
	})
	local light = Instance.new("PointLight")
	light.Name = "AuraLight"
	light.Color = MAGENTA
	light.Range = 14
	light.Brightness = 1.2
	light.Shadows = false
	light.Enabled = false
	light.Parent = a
	a.Parent = fx
end

-- 4 Confetti: five neon swatches, the same flight as the gear's Fx_Confetti
do
	local a = attachment("Confetti")
	emitter(a, "Pieces", {
		texture = SQUARE,
		color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, MAGENTA), ColorSequenceKeypoint.new(0.25, CYAN), ColorSequenceKeypoint.new(0.5, VIOLET),
			ColorSequenceKeypoint.new(0.75, GOLD), ColorSequenceKeypoint.new(1, WHITE),
		}),
		lightEmission = 0.3, lifetime = NumberRange.new(1.5, 2.5), speed = NumberRange.new(28, 42), spread = Vector2.new(35, 35),
		accel = Vector3.new(0, -28, 0), drag = 1.2, size = ns(0, 0.4, 1, 0.4), transparency = ns(0, 0, 0.8, 0, 1, 1),
		rotSpeed = NumberRange.new(-360, 360), rate = 0, burst = 40,
	})
	a.Parent = fx
end

-- 5 PyroBurst: spark column + warm glow (two emitters: Sparks, Glow)
do
	local a = attachment("PyroBurst")
	emitter(a, "Sparks", {
		texture = SPARKLES, color = ColorSequence.new(GOLD, MAGENTA), lightEmission = 1,
		lifetime = NumberRange.new(0.5, 1.0), speed = NumberRange.new(22, 38), spread = Vector2.new(8, 8),
		accel = Vector3.new(0, -30, 0), size = ns(0, 0.7, 1, 0.1), transparency = ns(0, 0, 1, 1), rate = 0, burst = 30,
	})
	emitter(a, "Glow", {
		texture = SMOKE, color = ColorSequence.new(GOLD, MAGENTA), lightEmission = 1,
		lifetime = NumberRange.new(0.4, 0.7), speed = NumberRange.new(2, 5), spread = Vector2.new(10, 10),
		size = ns(0, 2.5, 1, 5), transparency = ns(0, 0.6, 1, 1), rotSpeed = NumberRange.new(-30, 30), rate = 0, burst = 4,
	})
	a.Parent = fx
end

-- 6 PyroGlow: steady glow column (Reduced Motion version of PyroBurst)
do
	local a = attachment("PyroGlow")
	emitter(a, "GlowColumn", {
		texture = SMOKE, color = ColorSequence.new(GOLD, MAGENTA), lightEmission = 1,
		lifetime = NumberRange.new(0.8, 1.2), speed = NumberRange.new(6, 9), spread = Vector2.new(4, 4),
		accel = Vector3.new(0, 2, 0), size = ns(0, 1.5, 1, 3), transparency = ns(0, 0.5, 1, 1),
		rotSpeed = NumberRange.new(-20, 20), rate = 10,
	})
	a.Parent = fx
end

-- 7 FogPuff: a soft violet puff, same look as the gear's Fx_Haze but a one-off burst
do
	local a = attachment("FogPuff")
	emitter(a, "Puff", {
		texture = SMOKE, color = ColorSequence.new(VIOLET, FLOOR), lightEmission = 0.1,
		lifetime = NumberRange.new(2, 3.5), speed = NumberRange.new(3, 6), spread = Vector2.new(40, 40),
		accel = Vector3.new(0, 0.5, 0), drag = 1, size = ns(0, 1.5, 1, 6), transparency = ns(0, 0.7, 0.3, 0.6, 1, 1),
		rotSpeed = NumberRange.new(-15, 15), rate = 0, burst = 8,
	})
	a.Parent = fx
end

-- 8 LaserBeams: Beam style template = the Phase 2 gear LaserBeam1..6 (StageFx alternates cyan / magenta by index)
do
	local beam = Instance.new("Beam")
	beam.Name = "LaserBeams"
	beam.Color = ColorSequence.new(CYAN)
	beam.LightEmission = 1
	beam.LightInfluence = 0
	beam.Width0 = 0.3
	beam.Width1 = 0.3
	beam.FaceCamera = true
	beam.Segments = 1
	beam.Enabled = false
	beam.Parent = fx
end

-- 9 LightCones: Beam style template = the Phase 2 gear LightCone1..5 (soft wide cone)
do
	local beam = Instance.new("Beam")
	beam.Name = "LightCones"
	beam.Color = ColorSequence.new(VIOLET)
	beam.LightEmission = 1
	beam.LightInfluence = 0
	beam.Transparency = ns(0, 0.55, 1, 0.9)
	beam.Width0 = 0.5
	beam.Width1 = 6
	beam.FaceCamera = true
	beam.Segments = 1
	beam.Enabled = false
	beam.Parent = fx
end

-- 10 HologramShimmer: cyan-violet glints around the hologram, one burst when it appears
do
	local a = attachment("HologramShimmer")
	emitter(a, "Shimmer", {
		texture = SPARKLES, color = ColorSequence.new(CYAN, VIOLET), lightEmission = 1,
		lifetime = NumberRange.new(0.8, 1.4), speed = NumberRange.new(0.5, 2.5), spread = Vector2.new(180, 180),
		accel = Vector3.new(0, 1.5, 0), size = ns(0, 0.3, 0.5, 0.5, 1, 0), transparency = ns(0, 1, 0.2, 0.1, 1, 1),
		rotSpeed = NumberRange.new(-90, 90), rate = 0, burst = 24,
	})
	a.Parent = fx
end

-- 11 GearLand: dust ring #C9C2E6, 28 puffs. EmissionDirection Front with SpreadAngle (0, 180) sweeps the direction round the vertical axis: a flat ring
-- (checked in the viewport: from above a disc of sparks, from the side one thin horizontal line; SpreadAngle (180, 0) gave a VERTICAL ring in the YZ plane instead)
do
	local a = attachment("GearLand")
	emitter(a, "DustRing", {
		texture = SMOKE, color = ColorSequence.new(DUST), lightEmission = 0,
		lifetime = NumberRange.new(0.6, 1.0), speed = NumberRange.new(8, 11), spread = Vector2.new(0, 180), direction = Enum.NormalId.Front,
		drag = 3, size = ns(0, 1.2, 1, 3.2), transparency = ns(0, 0.35, 1, 1), rotSpeed = NumberRange.new(-30, 30), rate = 0, burst = 28,
	})
	a.Parent = fx
end

-- 12 HeadlineBurst: the LED-wall centre burst is a SurfaceGui ring (rev 3 Q19): a Frame with a circular UICorner and a UIStroke, as it starts (small, opaque ring)
do
	local ring = Instance.new("Frame")
	ring.Name = "HeadlineBurst"
	ring.AnchorPoint = Vector2.new(0.5, 0.5)
	ring.Position = UDim2.fromScale(0.5, 0.5)
	ring.Size = UDim2.fromScale(0.02, 0.2)
	ring.BackgroundTransparency = 1
	ring.BorderSizePixel = 0
	local corner = Instance.new("UICorner")
	corner.Name = "RingCorner"
	corner.CornerRadius = UDim.new(0.5, 0)
	corner.Parent = ring
	local stroke = Instance.new("UIStroke")
	stroke.Name = "RingStroke"
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Thickness = 10
	stroke.Color = GOLD
	stroke.Transparency = 0
	stroke.Parent = ring
	ring.Parent = fx
end

-- read-back
local lines = {}
for _, c in ipairs(fx:GetChildren()) do
	local line = c.Name .. " [" .. c.ClassName .. "]"
	for _, d in ipairs(c:GetDescendants()) do
		if d:IsA("ParticleEmitter") then
			line ..= string.format(" | emitter %s tex=%s Enabled=%s Rate=%g burst=%s", d.Name, d.Texture:match("[^/]+$"), tostring(d.Enabled), d.Rate, tostring(d:GetAttribute("BurstCount")))
		elseif d:IsA("PointLight") then
			line ..= string.format(" | light %s Enabled=%s", d.Name, tostring(d.Enabled))
		elseif d:IsA("UIStroke") or d:IsA("UICorner") then
			line ..= " | " .. d.ClassName
		end
	end
	if c:IsA("Beam") then
		line ..= string.format(" Enabled=%s Width0=%.2f Width1=%.2f", tostring(c.Enabled), c.Width0, c.Width1)
	end
	lines[#lines + 1] = line
end
return #fx:GetChildren() .. " templates in ReplicatedStorage.Assets.Fx\n" .. table.concat(lines, "\n")
