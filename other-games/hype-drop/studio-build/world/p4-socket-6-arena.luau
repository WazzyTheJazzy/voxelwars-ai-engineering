assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 4 socketing, chunk 6: ServerStorage.Templates.Arena = Barricade, SkyHead, WingTower (Models) + Lattice, CrowdStrip1, CrowdStrip2 (Textures).
-- Run through execute_luau (Edit). Needs the Meshy imports "arena.Barricade" (MeshId 129043945139014), "arena.SkyHead" (133543386615991) and
-- "arena.WingTower" (81748787389214) in Workspace. Idempotent while the imports exist: rebuilds only Templates.Arena. Every model is stored at the origin with its
-- pivot at the MeshPart centre (so PivotTo(CFrame.new(x, y, z)) puts the part centre at the C3 position); front = +Z (every import faces -Z natively, turned 180 deg about Y).
-- Measured with EditableMesh ray scans (chunk 0b and the lens/tower scans):
--   * Barricade.Segment: native 1.222 x 0.459 x 0.153 -> exactly 8 x 3 x 1 (the glTF ratio is 8 : 3.006 : 1.0005).
--   * SkyHead.Head: native 0.718 x 0.955 x 0.696 -> 1.5 x 2 x 1.5 (per-axis factors 2.088 / 2.094 / 2.156). The lens glass is a disc of radius 0.44-0.46 centred
--     0.421 BELOW the part centre on its front face (depth 0.037 behind the front plane): Attachment Sky at (0, -0.421, +0.713) (front +Z).
--   * WingTower.Tower: native 0.263 x 0.952 x 0.267 -> uniform 25.2185 to 24 tall: 6.637 x 24 x 6.736 (it does not fill 8 x 8, as the task allows). The two front frame
--     tubes (diameter 0.4) are at x +-2.52 with their front surface at z +2.32 (native -2.32); the chrome tube runs y -7.6..+11.55 from the tower centre. The imported
--     texture already carries a magenta light line on the tube at the viewer's LEFT; WingLights is the cyan Neon strip on the RIGHT tube (x +2.52), a 0.22 x 17.5 x 0.22 Part
--     (y -7.0..+10.5 from the tower centre) in front of the tube, with PointLight WingLight (Range 20, #2EF2FF).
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

local templates = folder(ServerStorage, "Templates")
local arenaFolder = folder(templates, "Arena")
for _, n in ipairs({ "Barricade", "SkyHead", "WingTower", "Lattice", "CrowdStrip1", "CrowdStrip2" }) do
	local o = arenaFolder:FindFirstChild(n)
	if o then o:Destroy() end
end

local models = {}
local function finish(model, primary)
	model.PrimaryPart = primary
	-- the pivot must be the identity (position AND rotation): the parts carry the 180 deg turn, so PivotOffset undoes it and
	-- model:PivotTo(CFrame.new(x, y, z)) leaves the front facing +Z (the first run set CFrame.new() here and PivotTo then un-turned the models; fixed by chunk 11)
	primary.PivotOffset = primary.CFrame:Inverse()
	model.WorldPivot = CFrame.new()
	model.Parent = workspace
	table.insert(models, model)
end

-- Barricade
do
	local model = Instance.new("Model")
	model.Name = "Barricade"
	local segment = meshPart("arena.Barricade", "Segment", Vector3.new(8, 3, 1), FACE_PLUS_Z)
	segment.Parent = model
	finish(model, segment)
end

-- SkyHead
do
	local model = Instance.new("Model")
	model.Name = "SkyHead"
	local head = meshPart("arena.SkyHead", "Head", Vector3.new(1.5, 2, 1.5), FACE_PLUS_Z)
	head.Parent = model
	local sky = Instance.new("Attachment")
	sky.Name = "Sky"
	sky.CFrame = head.CFrame:ToObjectSpace(CFrame.new(0, -0.421, 0.713))
	sky.Parent = head
	finish(model, head)
end

-- WingTower
do
	local model = Instance.new("Model")
	model.Name = "WingTower"
	local src = importMesh("arena.WingTower")
	local k = 24 / src.Size.Y
	local tower = meshPart("arena.WingTower", "Tower", src.Size * k, FACE_PLUS_Z)
	tower.Parent = model

	local lights = Instance.new("Part")
	lights.Name = "WingLights"
	lights.Size = Vector3.new(0.22, 17.5, 0.22)
	lights.CFrame = CFrame.new(2.52, 1.75, 2.44)
	lights.Material = Enum.Material.Neon
	lights.Color = CYAN
	applyA2(lights)
	lights.Parent = model

	local wingLight = Instance.new("PointLight")
	wingLight.Name = "WingLight"
	wingLight.Range = 20
	wingLight.Brightness = 1
	wingLight.Color = CYAN
	wingLight.Shadows = false
	wingLight.Parent = lights
	finish(model, tower)
end

-- MeshPart.CollisionFidelity is ignored outside Workspace: set it with the models in Workspace, then move them home
for _, m in ipairs(models) do
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("MeshPart") then d.CollisionFidelity = Enum.CollisionFidelity.Box end
	end
end
task.wait(0.3)
for _, m in ipairs(models) do m.Parent = arenaFolder end

-- Texture templates (images uploaded minutes ago, may still be in moderation; set anyway)
local function textureTemplate(name, assetId, studsU, studsV)
	local t = Instance.new("Texture")
	t.Name = name
	t.Texture = "rbxassetid://" .. assetId
	t.StudsPerTileU = studsU
	t.StudsPerTileV = studsV
	t.Parent = arenaFolder
	return t
end
textureTemplate("Lattice", "92324961338027", 2, 2)
textureTemplate("CrowdStrip1", "77098755812735", 8, 5)
textureTemplate("CrowdStrip2", "137370241017497", 8, 5)

local lines = {}
for _, c in ipairs(arenaFolder:GetChildren()) do
	if c:IsA("Model") then
		for _, d in ipairs(c:GetChildren()) do
			if d:IsA("BasePart") then
				lines[#lines + 1] = string.format("%s.%s size (%.3f, %.3f, %.3f) pos (%.3f, %.3f, %.3f)", c.Name, d.Name, d.Size.X, d.Size.Y, d.Size.Z, d.Position.X, d.Position.Y, d.Position.Z)
			end
		end
	else
		lines[#lines + 1] = c.ClassName .. " " .. c.Name .. " " .. (c:IsA("Texture") and (c.Texture .. " " .. c.StudsPerTileU .. "x" .. c.StudsPerTileV) or "")
	end
end
return table.concat(lines, "\n")
