-- 02-ground-paths.luau  (world-builder, cycle 1)
-- Workspace.Map zone folders; Ground.Grass (the template Baseplate, moved + renamed, 512x16x512 at (0,-8,0), top Y=0, #7da34a);
-- FairPaths.WestPath / EastPath (11x1x122 slabs, top Y=1, #c9a46a); a CameraPoint for Ground and FairPaths.
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
local CS = game:GetService("CollectionService")
local out = {}

local function hex(h: string): Color3
	return Color3.fromRGB(tonumber(h:sub(2, 3), 16) :: number, tonumber(h:sub(4, 5), 16) :: number, tonumber(h:sub(6, 7), 16) :: number)
end

local map = workspace:FindFirstChild("Map") or Instance.new("Folder")
map.Name = "Map"
map.Parent = workspace
local function zoneFolder(name: string): Folder
	local f = map:FindFirstChild(name) or Instance.new("Folder")
	f.Name = name
	f.Parent = map
	return f :: Folder
end
local ground = zoneFolder("Ground")
local paths = zoneFolder("FairPaths")
zoneFolder("Hub")
zoneFolder("Patches")
zoneFolder("Perimeter")

local function slab(parent: Instance, name: string, size: Vector3, pos: Vector3, color: string): BasePart
	local existing = parent:FindFirstChild(name)
	if existing then
		return existing :: BasePart
	end
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = CFrame.new(pos)
	p.Anchored = true
	p.CanCollide = true
	p.Material = Enum.Material.SmoothPlastic
	p.Color = hex(color)
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function cameraPoint(zone: Instance, zoneName: string, pos: Vector3, lookAt: Vector3, fov: number): BasePart
	local existing = zone:FindFirstChild("CameraPoint")
	if existing then
		return existing :: BasePart
	end
	local cp = Instance.new("Part")
	cp.Name = "CameraPoint"
	cp.Size = Vector3.new(1, 1, 1)
	cp.CFrame = CFrame.lookAt(pos, lookAt)
	cp.Anchored = true
	cp.CanCollide = false
	cp.CanQuery = false
	cp.CanTouch = false
	cp.CastShadow = false
	cp.Transparency = 1
	cp.Parent = zone
	CS:AddTag(cp, "CameraPoint")
	cp:SetAttribute("ZoneName", zoneName)
	cp:SetAttribute("FieldOfView", fov)
	cp:SetAttribute("LookAt", lookAt)
	return cp
end

-- ===== Ground =====
local grass = ground:FindFirstChild("Grass") or workspace:FindFirstChild("Baseplate")
assert(grass and grass:IsA("BasePart"), "Baseplate / Ground.Grass missing")
grass.Name = "Grass"
grass.Size = Vector3.new(512, 16, 512)
grass.CFrame = CFrame.new(0, -8, 0)
grass.Anchored = true
grass.CanCollide = true
grass.Material = Enum.Material.SmoothPlastic
grass.Color = hex("#7da34a")
grass.Parent = ground
local studGrid = grass:FindFirstChildOfClass("Texture")
if studGrid then
	studGrid.Name = "StudGrid" -- the template's stud-grid overlay: renamed and hidden, not deleted (flat voxel grass)
	studGrid.Transparency = 1
end
cameraPoint(ground, "Ground", Vector3.new(0, 170, 200), Vector3.new(0, 0, 0), 70)

-- ===== FairPaths =====
slab(paths, "WestPath", Vector3.new(11, 1, 122), Vector3.new(-30.5, 0.5, 0), "#c9a46a")
slab(paths, "EastPath", Vector3.new(11, 1, 122), Vector3.new(30.5, 0.5, 0), "#c9a46a")
cameraPoint(paths, "FairPaths", Vector3.new(-12, 42, -92), Vector3.new(-30, 1, -5), 70)

-- ===== report =====
for _, zname in ipairs({ "Ground", "FairPaths", "Hub", "Patches", "Perimeter" }) do
	local z = map:FindFirstChild(zname)
	local n = 0
	if z then
		for _, d in ipairs(z:GetDescendants()) do
			if d:IsA("BasePart") then
				n += 1
			end
		end
	end
	out[#out + 1] = "Map." .. zname .. ": " .. tostring(z ~= nil) .. " parts=" .. n
end
out[#out + 1] = "Grass: size=" .. tostring(grass.Size) .. " pos=" .. tostring(grass.Position) .. " top=" .. (grass.Position.Y + grass.Size.Y / 2)
out[#out + 1] = "Workspace.Baseplate exists: " .. tostring(workspace:FindFirstChild("Baseplate") ~= nil)
return table.concat(out, "\n")
