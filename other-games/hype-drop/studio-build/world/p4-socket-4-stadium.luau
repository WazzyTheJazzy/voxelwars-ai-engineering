assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 4 socketing, chunk 4: ServerStorage.Templates.Venues.stadium (Shell, LampHousingL, LampHousingR, SpotLampL, SpotLampR + 2 SpotLights).
-- Run through execute_luau (Edit). Needs the Meshy imports "stadium.Shell" (MeshId 103629464654716) and "stadium.LampHousing" (92223726123819) in Workspace.
-- Idempotent while the imports exist: rebuilds only Templates.Venues.stadium. Frame: origin = booth back centre, +Y up from the stage floor, front = +Z.
-- Every import faces -Z natively, so each mesh is turned 180 deg about Y. Measured with EditableMesh ray scans (chunks 0b, 0c):
--   * Shell: truss frame 22 x 15.254 x 3.413 at 22 wide (no squash, < 4); chrome corner cubes (hollow frames) at |x| 8.75..10.9, y 12.75..15.25, the full depth;
--     banner panel x +-8.5, y 2.0..12.85; the two grille "lamp plates" are at |x| 7.05..8.65, y 11.35..12.75 (1.6 x 1.4). Back plane at z -2.45 (0.05 inside the
--     +-2.5 box, so float noise cannot trip the A3 item 6 bounding-box assert) -> front z +0.963.
--   * RB12: SpotLampL/R are lit parts, so they must sit at local y >= 15.6 or within |x| 4.4..7.1 below that, because the flown jumbotron frames
--     (x +-7.25..11.75, y 8..15.32, z +3.3..+4.45) and the fireworks rack hang in front of the facade from this venue on. The grille plates (|x| 7.05..8.65,
--     y 11.35..12.75) would sit behind the frames, so the housings are mounted on TOP of the two corner cubes instead (resting on the cube top y 15.2),
--     lens centre y 16.81 (lens 16.11..17.51).
--   * LampHousing (one mesh, used twice): 3.0 wide -> 3.000 x 2.627 x 1.521. Round front: rim ring (outer dia 2.05, inner opening dia 1.5) at the front
--     plane, circle centre 0.295 above the part centre, cavity 1.39 deep. Lens = Neon cylinder Part dia 1.40 x 0.12 thick, recessed 0.45 behind the rim.
local ServerStorage = game:GetService("ServerStorage")
local FACE_PLUS_Z = CFrame.Angles(0, math.pi, 0)
local LENS_COLOR = Color3.fromHex("F2EEFF")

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
local old = venues:FindFirstChild("stadium")
if old then old:Destroy() end

local model = Instance.new("Model")
model.Name = "stadium"

-- Shell (keeps its MetalnessMap, the table lists one)
local shellSrc = importMesh("stadium.Shell")
local k = 22 / shellSrc.Size.X
local shellH = shellSrc.Size.Y * k
local shellD = shellSrc.Size.Z * k
local BACK_Z = -2.45
local shellZ = BACK_Z + shellD / 2
local shell = meshPart("stadium.Shell", "Shell", Vector3.new(22, shellH, shellD), CFrame.new(0, shellH / 2, shellZ) * FACE_PLUS_Z)
shell.Parent = model

-- the two floodlight housings on the corner cubes (same MeshId and SurfaceAppearance, mirrored placement)
local lampSrc = importMesh("stadium.LampHousing")
local kl = 3.0 / lampSrc.Size.X
local lampSize = lampSrc.Size * kl
local CUBE_X, CUBE_TOP_Y = 9.83, 15.2
local lampY = CUBE_TOP_Y + lampSize.Y / 2
local lampZ = shellZ + 0.5
local LENS_DY, LENS_DZ = 0.295, 0.25 -- measured: circle centre above the part centre, lens recessed 0.45 behind the rim (front face +0.31, centre +0.25)

for _, side in ipairs({ { "L", -1 }, { "R", 1 } }) do
	local suffix, sx = side[1], side[2]
	local housing = meshPart("stadium.LampHousing", "LampHousing" .. suffix, lampSize, CFrame.new(sx * CUBE_X, lampY, lampZ) * FACE_PLUS_Z)
	housing.Parent = model

	-- lens: a Neon cylinder Part whose axis runs along Z (rotated -90 deg about Y so its +X face looks toward +Z)
	local lens = Instance.new("Part")
	lens.Name = "SpotLamp" .. suffix
	lens.Shape = Enum.PartType.Cylinder
	lens.Size = Vector3.new(0.12, 1.40, 1.40)
	lens.CFrame = CFrame.new(sx * CUBE_X, lampY + LENS_DY, lampZ + LENS_DZ) * CFrame.Angles(0, -math.pi / 2, 0)
	lens.Material = Enum.Material.Neon
	lens.Color = LENS_COLOR
	applyA2(lens)
	lens.Parent = model

	local spot = Instance.new("SpotLight")
	spot.Name = "SpotLight" .. suffix
	spot.Face = Enum.NormalId.Right -- +X of the lens = world +Z (toward the crowd)
	spot.Angle = 60
	spot.Range = 40
	spot.Brightness = 1.5
	spot.Color = LENS_COLOR
	spot.Shadows = false
	spot.Parent = lens
end

model.PrimaryPart = shell
shell.PivotOffset = shell.CFrame:Inverse()
model.WorldPivot = CFrame.new()
model:SetAttribute("VenueId", "stadium")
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
