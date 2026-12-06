-- HYPE DROP Phase 2 socketing, chunk 3: ServerStorage.Templates.Gear mirrorball, sparks, fireworks, hologram (+ GearPreview copies).
-- Run through execute_luau (Edit). Needs the Meshy imports in Workspace (names contain a literal dot):
--   "mirrorball.Ball" (MeshId 97989768667689), "sparks.SparkBase" (98412571611442), "fireworks.Rack" (119992859088245),
--   "hologram.Figure" (102221686363651, untextured), "hologram.Projector" (104684936613940).
-- Idempotent while the imports exist. Template frame: origin = the gear anchor, +Y up, front = +Z. Measured with EditableMesh scans:
--   * mirrorball: scale 3.1509 (Y-limited) -> Ball 2.663 x 3.000 x 2.680. The sphere (radius 0.426 mesh units) is NOT at the bbox
--     centre: its equator is at mesh y -0.050 and the top 0.1 is the hanging eyelet, so the part centre is lifted 0.158 and the SPHERE
--     centre is the pivot (Anchor_mirrorball = ball centre). Eyelet spans y +1.34..+1.66; Chain (Cylinder 0.4 x 6.5, y +1.5..+8) passes through it.
--   * sparks: scale 1.5859 -> 1.4225 x 1.5 x 1.4435 each (a purple cube in a chrome cage). The round grille (diameter ~1.0) is the top face,
--     flush with the cage top (y 1.5): Fx_Spark and CableTop sit there.
--   * fireworks: scale 8.877 -> Rack 8.500 x 2.111 x 2.288. Six shell tubes along the top at x -3.4 / -2.05 / -0.7 / +0.7 / +2.05 / +3.4
--     (tops at y 2.11). C1 asks for 3 Fx_Shell: placed at x -2.05, 0, +2.05 (the middle one sits between the two centre tubes).
--   * hologram: Projector scale 4.1797 -> 3.969 x 0.479 x 4.0 (flat top at y 0.467); Figure scale 9.7 -> 6.001 x 9.231 x 2.254 (about
--     6 x 10 x 2), feet toward +Z after the 180 deg turn (checked on the side silhouette), standing on the disc.
assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351)

local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local FACE_PLUS_Z = CFrame.Angles(0, math.pi, 0)

local function folder(parent, name)
	local f = parent:FindFirstChild(name)
	if not f then
		f = Instance.new("Folder")
		f.Name = name
		f.Parent = parent
	end
	return f
end

local function applyA2(p)
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	if p:IsA("MeshPart") then
		p.CollisionFidelity = Enum.CollisionFidelity.Box
		p.RenderFidelity = Enum.RenderFidelity.Automatic
		p.DoubleSided = false
	end
end

local function importMesh(importName)
	local imp = workspace:FindFirstChild(importName)
	assert(imp, "missing import " .. importName)
	for _, d in ipairs(imp:GetDescendants()) do
		if d:IsA("MeshPart") then return d end
	end
	error("no MeshPart inside " .. importName)
end

local function meshPart(src, name, size, cf)
	local p = src:Clone()
	p.Name = name
	p.Size = size
	p.CFrame = cf
	applyA2(p)
	return p
end

local function plainPart(name, size, cf, color, material)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	applyA2(p)
	return p
end

local function attach(parent, name, worldCF)
	local a = Instance.new("Attachment")
	a.Name = name
	a.CFrame = parent.CFrame:ToObjectSpace(worldCF)
	a.Parent = parent
	return a
end

local function facing(pos, dir)
	if math.abs(dir.Unit.Y) > 0.99 then return CFrame.lookAt(pos, pos + dir, Vector3.zAxis) end
	return CFrame.lookAt(pos, pos + dir)
end

local function destroyOld(id)
	local gear = folder(folder(ServerStorage, "Templates"), "Gear")
	local preview = folder(folder(ReplicatedStorage, "Assets"), "GearPreview")
	local a = gear:FindFirstChild(id)
	if a then a:Destroy() end
	local b = preview:FindFirstChild(id)
	if b then b:Destroy() end
end

local function finishGear(model, primary)
	model.PrimaryPart = primary
	primary.PivotOffset = primary.CFrame:Inverse() * CFrame.new()
	model.WorldPivot = CFrame.new()
	local gear = folder(folder(ServerStorage, "Templates"), "Gear")
	local preview = folder(folder(ReplicatedStorage, "Assets"), "GearPreview")
	model.Parent = gear
	local copy = model:Clone()
	copy.Parent = preview
	return { { model, gear }, { copy, preview } }
end

local COLOR = {
	magenta = Color3.fromHex("FF3DA8"), cyan = Color3.fromHex("2EF2FF"), violet = Color3.fromHex("8A5CFF"),
	gold = Color3.fromHex("FFD34D"), white = Color3.fromHex("F2EEFF"), floor = Color3.fromHex("1E1236"),
	ink = Color3.fromHex("0B0716"), truss = Color3.fromHex("4A4066"),
}
local SPARKLES = "rbxasset://textures/particles/sparkles_main.dds"

local homes = {}

-- ===================================================================== mirrorball
destroyOld("mirrorball")
do
	local src = importMesh("mirrorball.Ball")
	local k = math.min(3 / src.Size.X, 3 / src.Size.Y, 3 / src.Size.Z)
	local size = src.Size * k
	local SPHERE_MY = -0.050 -- measured: sphere centre in mesh units from the bbox centre
	local centreY = -SPHERE_MY * k
	local model = Instance.new("Model")
	model.Name = "mirrorball"

	local ball = meshPart(src, "Ball", size, CFrame.new(0, centreY, 0) * FACE_PLUS_Z)
	ball.Parent = model

	local chain = plainPart("Chain", Vector3.new(6.5, 0.4, 0.4), CFrame.new(0, 1.5 + 3.25, 0) * CFrame.Angles(0, 0, math.pi / 2), COLOR.truss, Enum.Material.Metal)
	chain.Shape = Enum.PartType.Cylinder -- axis along the part's X, turned upright by the Z rotation
	chain.Parent = model

	local light = Instance.new("PointLight")
	light.Name = "BallLight"
	light.Range = 16
	light.Brightness = 1.5
	light.Color = COLOR.white
	light.Shadows = false
	light.Enabled = false
	light.Parent = ball

	local sparkle = attach(ball, "Fx_Sparkle", CFrame.new(0, 0, 0))
	local e = Instance.new("ParticleEmitter")
	e.Name = "Fx_Sparkle"
	e.Texture = SPARKLES
	e.Color = ColorSequence.new(COLOR.white)
	e.LightEmission = 1
	e.Lifetime = NumberRange.new(0.8, 1.6)
	e.Speed = NumberRange.new(2, 5)
	e.SpreadAngle = Vector2.new(180, 180)
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 0) })
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) })
	e.Shape = Enum.ParticleEmitterShape.Sphere
	e.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
	e.ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward
	e.Rate = 6 -- StageFx scales by the level tier
	e.EmissionDirection = Enum.NormalId.Front
	e.Enabled = false
	e.Parent = sparkle

	attach(chain, "CableTop", CFrame.new(0, 8, 0))

	for _, h in ipairs(finishGear(model, ball)) do homes[#homes + 1] = h end
end

-- ===================================================================== sparks
destroyOld("sparks")
do
	local src = importMesh("sparks.SparkBase")
	local k = math.min(1.5 / src.Size.X, 1.5 / src.Size.Y, 1.5 / src.Size.Z)
	local size = src.Size * k
	local model = Instance.new("Model")
	model.Name = "sparks"

	local first
	for i, x in ipairs({ -9, -1.5, 1.5, 9 }) do
		local base = meshPart(src, "Base" .. i, size, CFrame.new(x, size.Y / 2, 0) * FACE_PLUS_Z)
		base.Parent = model
		first = first or base

		local a = attach(base, "Fx_Spark", facing(Vector3.new(x, size.Y - 0.02, 0), Vector3.yAxis))
		local e = Instance.new("ParticleEmitter")
		e.Name = "Fx_Spark"
		e.Texture = SPARKLES
		e.Color = ColorSequence.new(COLOR.gold, COLOR.magenta)
		e.LightEmission = 1
		e.Lifetime = NumberRange.new(0.5, 1.0)
		e.Speed = NumberRange.new(22, 38)
		e.SpreadAngle = Vector2.new(8, 8)
		e.Acceleration = Vector3.new(0, -30, 0)
		e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.7), NumberSequenceKeypoint.new(1, 0.1) })
		e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) })
		e.Rate = 0 -- fired with :Emit(n) from StageFx
		e.EmissionDirection = Enum.NormalId.Front
		e.Enabled = false
		e.Parent = a

		attach(base, "CableTop", CFrame.new(x, size.Y, 0))
	end

	for _, h in ipairs(finishGear(model, first)) do homes[#homes + 1] = h end
end

-- ===================================================================== fireworks
destroyOld("fireworks")
do
	local src = importMesh("fireworks.Rack")
	local k = math.min(8.5 / src.Size.X, 2.5 / src.Size.Y, 2.5 / src.Size.Z)
	local size = src.Size * k
	local model = Instance.new("Model")
	model.Name = "fireworks"

	local rack = meshPart(src, "Rack", size, CFrame.new(0, size.Y / 2, 0) * FACE_PLUS_Z)
	rack.Parent = model

	for _, x in ipairs({ -2.05, 0, 2.05 }) do
		local a = attach(rack, "Fx_Shell", facing(Vector3.new(x, size.Y, 0), Vector3.yAxis))
		local e = Instance.new("ParticleEmitter")
		e.Name = "Fx_Shell"
		e.Texture = SPARKLES
		e.Color = ColorSequence.new(COLOR.gold, COLOR.magenta)
		e.LightEmission = 1
		e.Lifetime = NumberRange.new(0.9, 1.1)
		e.Speed = NumberRange.new(38, 42)
		e.SpreadAngle = Vector2.new(6, 6)
		e.Acceleration = Vector3.new(0, -8, 0)
		e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.9), NumberSequenceKeypoint.new(1, 0.2) })
		e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) })
		e.Rate = 0 -- fired with :Emit(n) from StageFx
		e.EmissionDirection = Enum.NormalId.Front
		e.Enabled = false
		e.Parent = a
	end
	attach(rack, "CableTop", CFrame.new(0, size.Y, 0))

	for _, h in ipairs(finishGear(model, rack)) do homes[#homes + 1] = h end
end

-- ===================================================================== hologram
destroyOld("hologram")
do
	local srcP = importMesh("hologram.Projector")
	local kp = math.min(4 / srcP.Size.X, 4 / srcP.Size.Z, 0.5 / srcP.Size.Y)
	local sizeP = srcP.Size * kp
	local srcF = importMesh("hologram.Figure")
	local sizeF = srcF.Size * 9.7
	local surfaceY = sizeP.Y - 0.012 -- measured: the disc top is flat, the small central dot is the bbox top
	local figCentreY = surfaceY - 0.007 + sizeF.Y / 2
	local model = Instance.new("Model")
	model.Name = "hologram"

	local figure = meshPart(srcF, "Figure", sizeF, CFrame.new(0, figCentreY, 0) * FACE_PLUS_Z)
	figure.Material = Enum.Material.Neon
	figure.Color = COLOR.cyan
	figure.Transparency = 0.35
	figure.TextureID = ""
	figure.Parent = model

	local projector = meshPart(srcP, "Projector", sizeP, CFrame.new(0, sizeP.Y / 2, 0) * FACE_PLUS_Z)
	projector.Parent = model

	attach(figure, "CableTop", CFrame.new(0, figCentreY + sizeF.Y / 2, 0))

	for _, h in ipairs(finishGear(model, figure)) do homes[#homes + 1] = h end
end

-- GOTCHA: MeshPart.CollisionFidelity is silently ignored outside Workspace: set it with each model in Workspace, then move back.
for _, pair in ipairs(homes) do
	local m = pair[1]
	m.Parent = workspace
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("MeshPart") then d.CollisionFidelity = Enum.CollisionFidelity.Box end
	end
end
task.wait(0.3)
for _, pair in ipairs(homes) do pair[1].Parent = pair[2] end

local out = {}
for _, pair in ipairs(homes) do
	local m = pair[1]
	local n, box = 0, 0
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") then n += 1 end
		if d:IsA("MeshPart") and d.CollisionFidelity == Enum.CollisionFidelity.Box then box += 1 end
	end
	local pv = m:GetPivot().Position
	out[#out + 1] = string.format("%s parts=%d meshBox=%d pivot=(%.3f,%.3f,%.3f) primary=%s", m:GetFullName(), n, box, pv.X, pv.Y, pv.Z, m.PrimaryPart.Name)
end
return table.concat(out, "\n")
