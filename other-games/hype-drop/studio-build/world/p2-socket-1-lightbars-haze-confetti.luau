-- HYPE DROP Phase 2 socketing, chunk 1: ServerStorage.Templates.Gear lightbars, haze, confetti (+ ReplicatedStorage.Assets.GearPreview copies).
-- Run through execute_luau (Edit). Needs the Meshy imports in Workspace (names contain a literal dot):
--   "lightbars.Mount" (MeshId 72650550301816), "haze.HazeUnit" (138342776730280), "confetti.Cannon" (107963655950972).
-- Idempotent while the imports exist: rebuilds the three templates and their previews. Never touches speakers.
-- Template frame: origin = the gear anchor, +Y up, front = +Z (toward the crowd). Numbers below were measured on the imported
-- meshes with EditableMesh ray scans (AssetService:CreateEditableMeshAsync + RaycastLocal), not guessed:
--   * every import faces -Z natively, so parts are rotated 180 deg about Y (haze: see below)
--   * lightbars: scale 17.232 -> Size 16.500 x 1.361 x 1.387, top at y 0 (hangs y -1.361..0). Three lamp housings (rectangular
--     tunnels, open lens windows ~1.3 wide x 0.3 tall, front plane z +0.69) are centred at x -4.95 / 0 / +4.95, window centre
--     y -1.0 (C1 guessed x -6/0/6). The Neon bars keep C1's 4 x 0.5 x 0.5 and sit in front of the housings at z +0.75.
--   * haze: the black nozzle ports are on the +-X ENDS of the box (long axis), the front face is plain. The unit is turned -90 deg
--     about Y so the native +X port faces +Z, and scaled uniformly so its long axis fits C1's 2 (k 2.0888): Size 2.000 x 1.540 x 1.393.
--     The nozzle tip sits at local +X end, y centre -0.015, and the handle (CableTop) is on top.
--   * confetti: scale 3.154 -> 1.453 x 3.0 x 1.442; the funnel mouth is the top rim (y 3.0)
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

-- an Attachment at a template-space CFrame, stored in the parent's local frame
local function attach(parent, name, worldCF)
	local a = Instance.new("Attachment")
	a.Name = name
	a.CFrame = parent.CFrame:ToObjectSpace(worldCF)
	a.Parent = parent
	return a
end

-- a CFrame at pos whose -Z (NormalId.Front) points along dir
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

-- PrimaryPart = first part, pivot at the template origin through PrimaryPart.PivotOffset, template + identical preview copy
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
}

local homes = {}

-- ===================================================================== lightbars
destroyOld("lightbars")
do
	local src = importMesh("lightbars.Mount")
	local size = src.Size * (16.5 / src.Size.X)
	local model = Instance.new("Model")
	model.Name = "lightbars"

	local mount = meshPart(src, "Mount", size, CFrame.new(0, -size.Y / 2, 0) * FACE_PLUS_Z)
	mount.Parent = model

	for i, x in ipairs({ -4.95, 0, 4.95 }) do
		local bar = plainPart("Bar" .. i, Vector3.new(4, 0.5, 0.5), CFrame.new(x, -1.0, 0.75), COLOR.magenta, Enum.Material.Neon)
		bar.Parent = model
	end

	for i = 1, 5 do
		local a = attach(mount, "Cone" .. i, CFrame.new(-8 + (i - 1) * 4, -1.0, 1.05))
		local beam = Instance.new("Beam") -- Fx.LightCones style: soft wide cone, wired to AnchorRoot.ConeTarget<i> by StageService
		beam.Name = "LightCone" .. i
		beam.Attachment0 = a
		beam.Attachment1 = nil
		beam.Color = ColorSequence.new(COLOR.violet)
		beam.LightEmission = 1
		beam.LightInfluence = 0
		beam.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 0.9) })
		beam.Width0 = 0.5
		beam.Width1 = 6
		beam.FaceCamera = true
		beam.Segments = 1
		beam.Enabled = false
		beam.Parent = mount
	end
	attach(mount, "CableTop", CFrame.new(0, 0, 0))

	for _, h in ipairs(finishGear(model, mount)) do homes[#homes + 1] = h end
end

-- ===================================================================== haze
destroyOld("haze")
do
	local src = importMesh("haze.HazeUnit")
	local ROT = CFrame.Angles(0, -math.pi / 2, 0) -- native +X (the clean nozzle end) -> world +Z
	-- rotated extents: world x = local Z, world y = local Y, world z = local X; fit C1's 2.5 x 2 x 2
	local k = math.min(2.5 / src.Size.Z, 2 / src.Size.Y, 2 / src.Size.X)
	local size = src.Size * k
	local model = Instance.new("Model")
	model.Name = "haze"

	local first
	for _, spec in ipairs({ { "HazeL", -6 }, { "HazeR", 6 } }) do
		local x = spec[2]
		local unit = meshPart(src, spec[1], size, CFrame.new(x, size.Y / 2, 0) * ROT)
		unit.Parent = model
		first = first or unit

		local nozzle = attach(unit, "Nozzle", facing(Vector3.new(x, size.Y / 2 - 0.015, size.X / 2 + 0.02), Vector3.zAxis))
		local e = Instance.new("ParticleEmitter")
		e.Name = "Fx_Haze"
		e.Texture = "rbxasset://textures/particles/smoke_main.dds"
		e.Color = ColorSequence.new(COLOR.violet, COLOR.floor)
		e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.85), NumberSequenceKeypoint.new(0.25, 0.6), NumberSequenceKeypoint.new(1, 1) })
		e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.5), NumberSequenceKeypoint.new(1, 5) })
		e.Lifetime = NumberRange.new(3, 5)
		e.Speed = NumberRange.new(1.5, 3)
		e.SpreadAngle = Vector2.new(25, 15)
		e.Rate = 3 -- StageFx scales by the level tier
		e.Rotation = NumberRange.new(0, 360)
		e.RotSpeed = NumberRange.new(-15, 15)
		e.Acceleration = Vector3.new(0, -0.8, 0)
		e.LightEmission = 0.1
		e.EmissionDirection = Enum.NormalId.Front
		e.Enabled = false
		e.Parent = nozzle

		attach(unit, "CableTop", CFrame.new(x, size.Y, 0))
	end

	local hiss = Instance.new("Sound")
	hiss.Name = "FogHiss"
	hiss.SoundId = ""
	hiss.Volume = 0.5
	hiss.Looped = false
	hiss.RollOffMode = Enum.RollOffMode.InverseTapered
	hiss.RollOffMinDistance = 6
	hiss.RollOffMaxDistance = 40
	hiss.Parent = first

	for _, h in ipairs(finishGear(model, first)) do homes[#homes + 1] = h end
end

-- ===================================================================== confetti
destroyOld("confetti")
do
	local src = importMesh("confetti.Cannon")
	local size = src.Size * (3 / src.Size.Y)
	local model = Instance.new("Model")
	model.Name = "confetti"

	local first
	for _, spec in ipairs({ { "CannonL", -3.5 }, { "CannonR", 3.5 } }) do
		local x = spec[2]
		local can = meshPart(src, spec[1], size, CFrame.new(x, size.Y / 2, 0) * FACE_PLUS_Z)
		can.Parent = model
		first = first or can

		local mouth = attach(can, "Fx_Confetti", facing(Vector3.new(x, size.Y - 0.04, 0), Vector3.yAxis))
		local e = Instance.new("ParticleEmitter")
		e.Name = "Fx_Confetti"
		e.Texture = "rbxasset://textures/particles/SquareParticle.png" -- the built-in square particle (an empty Texture renders nothing: tested)
		e.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, COLOR.magenta), ColorSequenceKeypoint.new(0.25, COLOR.cyan),
			ColorSequenceKeypoint.new(0.5, COLOR.violet), ColorSequenceKeypoint.new(0.75, COLOR.gold),
			ColorSequenceKeypoint.new(1, COLOR.white),
		})
		e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.8, 0), NumberSequenceKeypoint.new(1, 1) })
		e.Size = NumberSequence.new(0.4)
		e.Lifetime = NumberRange.new(1.5, 2.5)
		e.Speed = NumberRange.new(28, 42)
		e.SpreadAngle = Vector2.new(25, 25)
		e.Acceleration = Vector3.new(0, -28, 0)
		e.Drag = 1.2
		e.Rotation = NumberRange.new(0, 360)
		e.RotSpeed = NumberRange.new(-360, 360)
		e.LightEmission = 0.3
		e.Rate = 0 -- fired with :Emit(n) from StageFx
		e.EmissionDirection = Enum.NormalId.Front
		e.Enabled = false
		e.Parent = mouth

		attach(can, "CableTop", CFrame.new(x, size.Y, 0))
	end

	for _, h in ipairs(finishGear(model, first)) do homes[#homes + 1] = h end
end

-- GOTCHA: MeshPart.CollisionFidelity assignments are silently ignored (stays Default) while the part is outside Workspace.
-- Set it with each model temporarily in Workspace, move it back, then re-read it.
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
