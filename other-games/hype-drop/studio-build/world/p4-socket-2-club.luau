assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 4 socketing, chunk 2: ServerStorage.Templates.Venues.club (Shell, NeonArch, BackGlow, FloorTiles).
-- Run through execute_luau (Edit). Needs the Meshy imports "club.Shell" (MeshId 77611656363840) and "club.NeonArch" (132573994382821, untextured Neon)
-- in Workspace, and the MaterialVariant ClubDanceTiles (generate_material "glossy black-violet dance tiles", CeramicTiles) in MaterialService.
-- Idempotent while the imports exist: rebuilds only Templates.Venues.club. Frame: origin = booth back centre, +Y up from the stage floor, front = +Z.
-- Measured on the shell with EditableMesh ray scans (chunk 0b/0c and the arch scans): natural 22 x 15.204 x 4.454 at 22 wide, front-most plane = the
-- speaker stacks (x +-8.7..11), the wall plane 0.5 of the depth behind it, the chrome trim lip 0.48; the alcove is 10.1 wide (half-width 5.05..5.10 up to
-- y 9.2), 3.2/4.454 deep behind the front plane, crown y 12.55, rounded shoulders (half-width 4.85 at y 10, 4.35 at y 11, 3.15 at y 12).
--   * Shell: depth squashed to 4.0, back plane at z -2.45 (0.05 inside the +-2.5 box, so float noise cannot trip the A3 item 6 bounding-box assert) -> front plane
--     (stacks) at z +1.55, trim lip front at about z -0.38, wall front at -0.65.
--   * NeonArch: native 9.44 x 13.12 x 0.4185 (an inverted-U tube, legs on y 0, centreline 9.0 wide, 12.9 tall). Scaled x 1.1556 / y 1.0078 so the
--     centreline (10.4 wide, 13.0 tall) follows the chrome trim (|x| 4.7..5.6 at the legs, crown band y 12.55..13.5); the mesh top is a semicircle and the
--     alcove top is flatter, so the shoulders sit up to about 0.5 inside the trim. In front of the trim at z -0.1 (front face z +0.11).
--   * BackGlow: Neon Part 20 x 0.5 x 0.5 #8A5CFF along the top of the wall (the coping top is y 15.204), sunk 0.05 into it.
--   * FloorTiles: Part 22 x 0.2 x 4 on the stage floor (y 0..0.2) with MaterialVariant ClubDanceTiles.
local ServerStorage = game:GetService("ServerStorage")
local FACE_PLUS_Z = CFrame.Angles(0, math.pi, 0)
local MAGENTA = Color3.fromHex("FF3DA8")
local VIOLET = Color3.fromHex("8A5CFF")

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

local venues = folder(folder(ServerStorage, "Templates"), "Venues")
local old = venues:FindFirstChild("club")
if old then old:Destroy() end

local model = Instance.new("Model")
model.Name = "club"

-- Shell
local shellSrc = importMesh("club.Shell")
local k = 22 / shellSrc.Size.X
local shellH = shellSrc.Size.Y * k
local DEPTH = 4.0
local BACK_Z = -2.45
local shell = meshPart("club.Shell", "Shell", Vector3.new(22, shellH, DEPTH), CFrame.new(0, shellH / 2, BACK_Z + DEPTH / 2) * FACE_PLUS_Z)
shell.SurfaceAppearance.MetalnessMap = "" -- the row has no metal (task table)
shell.Parent = model

-- NeonArch (Neon pulse part, untextured)
local archSrc = importMesh("club.NeonArch")
local archSize = Vector3.new(archSrc.Size.X * 1.1556, archSrc.Size.Y * 1.0078, archSrc.Size.Z)
local arch = meshPart("club.NeonArch", "NeonArch", archSize, CFrame.new(0, archSize.Y / 2, -0.1) * FACE_PLUS_Z)
arch.Material = Enum.Material.Neon
arch.Color = MAGENTA
arch.TextureID = ""
arch.Parent = model

-- BackGlow (Neon Part along the top of the wall)
local backGlow = plainPart("BackGlow", Vector3.new(20, 0.5, 0.5), CFrame.new(0, shellH + 0.25 - 0.05, BACK_Z + DEPTH / 2), VIOLET, Enum.Material.Neon)
backGlow.Parent = model

-- FloorTiles
local tiles = plainPart("FloorTiles", Vector3.new(22, 0.2, 4), CFrame.new(0, 0.1, 0), Color3.new(1, 1, 1), Enum.Material.CeramicTiles)
tiles.MaterialVariant = "ClubDanceTiles"
tiles.Parent = model

model.PrimaryPart = shell
shell.PivotOffset = shell.CFrame:Inverse()
model.WorldPivot = CFrame.new()
model:SetAttribute("VenueId", "club")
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
