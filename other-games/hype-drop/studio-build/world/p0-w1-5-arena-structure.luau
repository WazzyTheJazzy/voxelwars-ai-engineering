assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 0, world-builder run 1, chunk 5: Arena structure that carries the lattice (A:957-958, A:965; rev 3 C3).
--   Trusses.Truss0..Truss8   Part 2x32x2 at (-96 + 24j, 20, -45), y 4..36, Transparency 1, four Lattice Textures (Front/Back/Left/Right, StudsPerTile 2x2)
--   TopBeam.TopBeam1..4      Part 49x2x2 at (-73.5 / -24.5 / 24.5 / 73.5, 37, -45), together 196x2x2 at (0, 37, -45), Transparency 1, Lattice on Front/Back/Top/Bottom (+ the two outer ends)
--   SkyRigBody               Part 192x1x2 at (0, 38.5, -45), Transparency 1, Lattice on all six faces (V tile 1 on the 1-stud-high faces so a whole bay shows)
--   SkyRigBody.SkyLampL/R    Attachments at (-48 / +48, 35, -44) aimed at the crowd, each with a SpotLight SkySpot (Brightness 2, Range 60, #8A5CFF left, #FF3DA8 right), Face Front
-- The Lattice Textures are clones of ServerStorage.Templates.Arena.Lattice (rbxassetid://92324961338027). Run through execute_luau (Edit). Idempotent.
local ServerStorage = game:GetService("ServerStorage")
local arena = workspace.Map.Arena
local latticeTemplate = ServerStorage.Templates.Arena.Lattice

local function folder(parent, name)
	local f = parent:FindFirstChild(name)
	if not f then
		f = Instance.new("Folder")
		f.Name = name
		f.Parent = parent
	end
	return f
end

-- an invisible structural part: nothing a character can touch, drawn only by its Lattice Textures
local function ghostPart(parent, name, size, cf)
	local old = parent:FindFirstChild(name)
	if old then
		old:Destroy()
	end
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Material = Enum.Material.SmoothPlastic
	p.Color = Color3.fromHex("4A4066")
	p.Transparency = 1
	p.Parent = parent
	return p
end

local function lattice(p, face, studsV)
	local t = latticeTemplate:Clone()
	t.Name = "Lattice" .. face.Name
	t.Face = face
	if studsV then
		t.StudsPerTileV = studsV
	end
	t.Parent = p
end

local FRONT, BACK, LEFT, RIGHT, TOP, BOTTOM = Enum.NormalId.Front, Enum.NormalId.Back, Enum.NormalId.Left, Enum.NormalId.Right, Enum.NormalId.Top, Enum.NormalId.Bottom

-- Trusses
local trusses = folder(arena, "Trusses")
for j = 0, 8 do
	local truss = ghostPart(trusses, "Truss" .. j, Vector3.new(2, 32, 2), CFrame.new(-96 + 24 * j, 20, -45))
	for _, face in ipairs({ FRONT, BACK, LEFT, RIGHT }) do
		lattice(truss, face)
	end
end

-- TopBeam
local topBeam = folder(arena, "TopBeam")
local beamX = { -73.5, -24.5, 24.5, 73.5 }
for i, x in ipairs(beamX) do
	local beam = ghostPart(topBeam, "TopBeam" .. i, Vector3.new(49, 2, 2), CFrame.new(x, 37, -45))
	for _, face in ipairs({ FRONT, BACK, TOP, BOTTOM }) do
		lattice(beam, face)
	end
	if i == 1 then
		lattice(beam, LEFT)
	elseif i == 4 then
		lattice(beam, RIGHT)
	end
end

-- SkyRigBody
local body = ghostPart(arena, "SkyRigBody", Vector3.new(192, 1, 2), CFrame.new(0, 38.5, -45))
lattice(body, FRONT, 1)
lattice(body, BACK, 1)
lattice(body, TOP)
lattice(body, BOTTOM)
lattice(body, LEFT, 1)
lattice(body, RIGHT, 1)

-- the two SkyRig SpotLights (A:943): attachments aimed at the crowd, lights Face Front (the lookAt direction), as the booth FillAtt / HushAtt specs do
for _, name in ipairs({ "SkyLampL", "SkyLampR" }) do
	local old = body:FindFirstChild(name)
	if old then
		old:Destroy()
	end
end
local function lamp(name, x, color)
	local att = Instance.new("Attachment")
	att.Name = name
	att.Parent = body
	local origin = Vector3.new(x, 35, -44)
	local target = Vector3.new(x / 2, 0, -10) -- half way in toward the centre line of the crowd, on the floor
	att.WorldCFrame = CFrame.lookAt(origin, target)
	local light = Instance.new("SpotLight")
	light.Name = "SkySpot"
	light.Face = Enum.NormalId.Front
	light.Brightness = 2
	light.Range = 60
	light.Color = color
	light.Shadows = false
	light.Enabled = true
	light.Parent = att
	return att
end
lamp("SkyLampL", -48, Color3.fromHex("8A5CFF"))
lamp("SkyLampR", 48, Color3.fromHex("FF3DA8"))

local textures = 0
for _, d in ipairs(arena:GetDescendants()) do
	if d:IsA("Texture") then
		textures += 1
	end
end
return string.format("Trusses %d, TopBeam %d, SkyRigBody parts 1, Lattice textures in Arena %d, lamps %d", #trusses:GetChildren(), #topBeam:GetChildren(), textures, 2)
