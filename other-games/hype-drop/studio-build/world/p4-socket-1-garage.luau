assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 4 socketing, chunk 1: ServerStorage.Templates.Venues.garage (Shell, Props, StringBulbs + PointLight BulbLight).
-- Run through execute_luau (Edit). Needs the Meshy imports in Workspace (names contain a literal dot):
--   "garage.Shell" (MeshId 120526636686901), "garage.Props" (75913019868707), "garage.StringBulbs" (126770565305528, untextured Neon).
-- Idempotent while the imports exist: rebuilds only Templates.Venues.garage. Template frame: origin = the booth back centre (world (cx, 4, -42)),
-- +Y up from the stage floor, front = +Z (the crowd). Every import faces -Z natively, so each mesh is turned 180 deg about Y.
-- Measured on the imports with EditableMesh ray scans (chunk 0b): the shell's wall plane lies 0.43 of its depth behind its front-most plane (the
-- shelf crates at the right), the toolboard 0.30 and the roof slab 0.33; the toolboard is at native x +5.2..+8.8 (world x -8.8..-5.2 after the turn).
--   * Shell: scale 23.153 to 22 wide (14.596 tall), depth squashed 4.873 -> 2.6 and the back plane put at z -2.45 (0.05 inside the +-2.5 box, so float noise
--     cannot trip the A3 item 6 bounding-box assert), so the front-most plane (the shelf crates) is at z +0.15, the toolboard front at about -0.65 and the wall
--     front at about -0.97: the table (z -0.36..2.36) stands clear of the toolboard.
--   * Props: 4 wide (scale 4.190): 4.000 x 3.724 x 2.715, feet on y 0 at (-6, 0, +1) as C2 says.
--   * StringBulbs: native 20.028 x 2.035 x 0.442, y 11.0..13.03 (C2 "y 11..13"), under the roof slab (its underside is at y 13.06),
--     in front of the wall (wall front z about -1.0) at z -0.5. Neon #FFD34D, no SurfaceAppearance, TextureID "".
local ServerStorage = game:GetService("ServerStorage")
local FACE_PLUS_Z = CFrame.Angles(0, math.pi, 0)
local GOLD = Color3.fromHex("FFD34D")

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
local old = venues:FindFirstChild("garage")
if old then old:Destroy() end

local model = Instance.new("Model")
model.Name = "garage"

-- Shell
local shellSrc = importMesh("garage.Shell")
local k = 22 / shellSrc.Size.X
local shellH = shellSrc.Size.Y * k
local DEPTH = 2.6
local BACK_Z = -2.45
local shell = meshPart("garage.Shell", "Shell", Vector3.new(22, shellH, DEPTH), CFrame.new(0, shellH / 2, BACK_Z + DEPTH / 2) * FACE_PLUS_Z)
shell.SurfaceAppearance.MetalnessMap = "" -- the row has no metal (task table)
shell.Parent = model

-- Props: the folding table with two small speakers
local propsSrc = importMesh("garage.Props")
local kp = 4 / propsSrc.Size.X
local propsSize = propsSrc.Size * kp
local props = meshPart("garage.Props", "Props", propsSize, CFrame.new(-6, propsSize.Y / 2, 1) * FACE_PLUS_Z)
props.Parent = model

-- StringBulbs (Neon pulse part)
local bulbsSrc = importMesh("garage.StringBulbs")
local bulbs = meshPart("garage.StringBulbs", "StringBulbs", bulbsSrc.Size, CFrame.new(0, 11.0 + bulbsSrc.Size.Y / 2, -0.5) * FACE_PLUS_Z)
bulbs.Material = Enum.Material.Neon
bulbs.Color = GOLD
bulbs.TextureID = ""
bulbs.Parent = model

local light = Instance.new("PointLight")
light.Name = "BulbLight"
light.Range = 18
light.Brightness = 2
light.Color = GOLD
light.Shadows = false
light.Parent = bulbs

-- pivot at the template origin (= the booth back centre), attribute, fidelity while in Workspace, then home
model.PrimaryPart = shell
shell.PivotOffset = shell.CFrame:Inverse()
model.WorldPivot = CFrame.new()
model:SetAttribute("VenueId", "garage")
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
