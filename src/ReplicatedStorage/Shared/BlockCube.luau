--!strict
--[[
	BlockCube
	=========
	A block's cube, for both sides: the held item on the server and the icons on the client.
	  Build(blockId, size, withTop)   a Part with the block's MaterialVariant or colour, as the world draws it
	  BuildTextured(blockId, size)    the same block with its whole art on every face. A MaterialVariant tiles
	                                  every 3 studs, so on a small icon cube it shows only a crop of the art
	                                  (seen in a viewport 2026-11-03), and these are Texture faces instead
	Neither is parented, named or anchored. An unknown id returns nil.
]]

local MaterialService = game:GetService("MaterialService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Blocks = require(script.Parent:WaitForChild("Blocks"))
local Theme = require(script.Parent:WaitForChild("Theme"))

local WHITE = Color3.new(1, 1, 1)
local GHOST_TRANSPARENCY = 0.5 -- an icon of an invisible block still has to show

local BlockCube = {}

local function variantOf(def: Blocks.BlockDef): MaterialVariant?
	local variant = def.Variant and MaterialService:FindFirstChild(def.Variant)
	return if variant and variant:IsA("MaterialVariant") then variant else nil
end

local function faceNamed(name: string?): Texture?
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local faces = assets and assets:FindFirstChild("BlockFaces")
	local template = name and faces and faces:FindFirstChild(name)
	return if template and template:IsA("Texture") then template:Clone() else nil
end

function BlockCube.Build(blockId: string, size: number, withTop: boolean): BasePart?
	local def = Blocks[blockId]
	if not def then
		return nil
	end
	local part = Instance.new("Part")
	part.Size = Vector3.one * size
	part.Material = def.Material
	part.Transparency = def.Transparency or 0
	local variant = variantOf(def)
	if variant then
		part.MaterialVariant = variant.Name
		part.Color = def.Tint or WHITE
		local face = if withTop then faceNamed(def.TopFace) else nil
		if face then
			face.Name = "TopFace"
			face.Face = Enum.NormalId.Top
			face.Parent = part
		end
		local front = if withTop then faceNamed(def.FrontFace) else nil
		if front then
			front.Name = "FrontFace"
			front.Face = Enum.NormalId.Front
			front.Parent = part
		end
	else
		part.Color = def.Color
	end
	return part
end

function BlockCube.BuildTextured(blockId: string, size: number): BasePart?
	local def = Blocks[blockId]
	if not def then
		return nil
	end
	local part = Instance.new("Part")
	part.Size = Vector3.one * size
	part.Material = Enum.Material.SmoothPlastic
	part.Transparency = math.min(def.Transparency or 0, GHOST_TRANSPARENCY)
	local colorMap = Theme.Voxel3D.BlockColorMaps[blockId]
	if not colorMap then
		part.Color = def.Color
		return part
	end
	part.Color = def.Color -- what shows until the art arrives, or if it never does
	local top = faceNamed(def.TopFace)
	local frontMap = if def.FrontFace then Theme.Voxel3D.BlockFrontMaps[blockId] else nil
	for _, normal in Enum.NormalId:GetEnumItems() do
		local face: Texture
		if top and normal == Enum.NormalId.Top then
			face = top
		else
			face = Instance.new("Texture")
			face.Texture = if frontMap and normal == Enum.NormalId.Front then frontMap else colorMap
			face.Color3 = def.Tint or WHITE
		end
		face.Name = "Face" .. normal.Name
		face.Face = normal
		face.StudsPerTileU = size
		face.StudsPerTileV = size
		face.Parent = part
	end
	return part
end

return BlockCube
