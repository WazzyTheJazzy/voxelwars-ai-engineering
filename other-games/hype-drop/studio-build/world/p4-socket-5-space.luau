assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 4 socketing, chunk 5: ServerStorage.Templates.Venues.space (ChromeArch, Planet, Stars + ParticleEmitter Fx_Stars).
-- Run through execute_luau (Edit). Needs the Meshy imports "space.ChromeArch" (MeshId 87449725093459) and "space.Planet" (91760968924484) in Workspace.
-- Idempotent while the imports exist: rebuilds only Templates.Venues.space. Frame: origin = booth back centre, +Y up from the stage floor, front = +Z.
-- Every import faces -Z natively, so each mesh is turned 180 deg about Y. Measured with EditableMesh ray scans (chunk 0b and the arch scans):
--   * ChromeArch: 22 x 17.684 x 6.127 at 22 wide. The ring band is 2.7 deep (native z -1.3..+1.3) and 3.3 thick at the crown (y 14.4..17.68), the opening is
--     13.3 wide (|x| <= 6.67) up to y about 8.4 and closes in to a crown at y 14.4; the feet flare to the full depth. Depth squashed to 4.0 (x 0.653), back plane at
--     z -2.45 (0.05 inside the +-2.5 box, so float noise cannot trip the A3 item 6 bounding-box assert): band z -1.30..+0.40, feet z -2.45..+1.55.
--   * Planet: ringed, native 0.949 x 0.565 x 0.949. RB12: its body must sit at local y >= 15.6 (or within |x| 4.4..7.1 below that), because the flown
--     jumbotron frames and the fireworks rack hang in front of the facade. The bounding box caps y at 18.5, so it is scaled to 4.6 wide x 2.737 tall (centre y 17.0,
--     y 15.63..18.37) and, like the shells, depth-squashed to 2.0 and put in front of the crown band (band front z +0.40; planet z 0.42..2.42, inside the +-2.5 box).
--   * Stars: Part 12.6 x 13.2 x 0.5, Transparency 1, inside the opening and the band's depth; its ParticleEmitter Fx_Stars: sparkles texture, #2EF2FF,
--     Speed 0, Lifetime 10, Rate 2 (about 20 live), LightEmission 1.
local ServerStorage = game:GetService("ServerStorage")
local FACE_PLUS_Z = CFrame.Angles(0, math.pi, 0)
local CYAN = Color3.fromHex("2EF2FF")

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

local function meshPart(importName, name, size, cf)
	local src = importMesh(importName)
	local p = src:Clone()
	p.Name = name
	p.Size = size
	p.CFrame = cf
	applyA2(p)
	return p, src
end

local venues = folder(folder(ServerStorage, "Templates"), "Venues")
local old = venues:FindFirstChild("space")
if old then old:Destroy() end

local model = Instance.new("Model")
model.Name = "space"

-- ChromeArch (keeps its MetalnessMap, the table lists one)
local archSrc = importMesh("space.ChromeArch")
local k = 22 / archSrc.Size.X
local archH = archSrc.Size.Y * k
local DEPTH = 4.0
local BACK_Z = -2.45
local arch = meshPart("space.ChromeArch", "ChromeArch", Vector3.new(22, archH, DEPTH), CFrame.new(0, archH / 2, BACK_Z + DEPTH / 2) * FACE_PLUS_Z)
arch.Parent = model

-- Planet (keeps its MetalnessMap, the table lists one)
local planetSrc = importMesh("space.Planet")
local kp = 4.6 / planetSrc.Size.X
local planetSize = Vector3.new(4.6, planetSrc.Size.Y * kp, 2.0)
local planet = meshPart("space.Planet", "Planet", planetSize, CFrame.new(0, 17.0, 1.42) * FACE_PLUS_Z)
planet.Parent = model

-- Stars: an invisible emission volume holding the twinkling sparkles
local stars = Instance.new("Part")
stars.Name = "Stars"
stars.Size = Vector3.new(12.6, 13.2, 0.5)
stars.CFrame = CFrame.new(0, 7.4, -1.0)
stars.Transparency = 1
stars.Material = Enum.Material.SmoothPlastic
stars.Color = CYAN
applyA2(stars)
stars.Parent = model

local emitter = Instance.new("ParticleEmitter")
emitter.Name = "Fx_Stars"
emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
emitter.Color = ColorSequence.new(CYAN)
emitter.LightEmission = 1
emitter.Lifetime = NumberRange.new(10)
emitter.Speed = NumberRange.new(0)
emitter.Rate = 2
emitter.Rotation = NumberRange.new(0, 360)
emitter.RotSpeed = NumberRange.new(-15, 15)
emitter.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(0.5, 0.6), NumberSequenceKeypoint.new(1, 0.2) })
emitter.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.15, 0.1), NumberSequenceKeypoint.new(0.85, 0.1), NumberSequenceKeypoint.new(1, 1) })
emitter.Shape = Enum.ParticleEmitterShape.Box
emitter.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
emitter.ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward
emitter.Parent = stars

model.PrimaryPart = arch
arch.PivotOffset = arch.CFrame:Inverse()
model.WorldPivot = CFrame.new()
model:SetAttribute("VenueId", "space")
model.Parent = workspace
for _, d in ipairs(model:GetDescendants()) do
	if d:IsA("MeshPart") then d.CollisionFidelity = Enum.CollisionFidelity.Box end
end
task.wait(0.3)
model.Parent = venues

local lines = {}
for _, d in ipairs(model:GetChildren()) do
	if d:IsA("BasePart") then
		lines[#lines + 1] = string.format("%s size (%.3f, %.3f, %.3f) pos (%.3f, %.3f, %.3f)", d.Name, d.Size.X, d.Size.Y, d.Size.Z, d.Position.X, d.Position.Y, d.Position.Z)
	end
end
return model:GetFullName() .. "\n" .. table.concat(lines, "\n")
