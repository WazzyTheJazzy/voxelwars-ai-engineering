--!strict
--[[
	Blocks
	======
	Every block type in the game. Hardness is seconds to break by hand; the
	matching Tool divides that time by the tool's speed (see Items).
	Hardness = 0 breaks instantly; Unbreakable blocks never break.
]]

local Theme = require(script.Parent:WaitForChild("Theme"))

export type BlockDef = {
	Id: string,
	Name: string,
	Color: Color3,
	Material: Enum.Material,
	Hardness: number,
	Tool: string?, -- "Pickaxe" | "Axe" | "Shears" | "Shovel"
	Transparency: number?,
	Unbreakable: boolean?,
	Drop: string?, -- block id given when broken in modes with drops
	-- Pixel textures (architecture-hub rev 3): MaterialService.<Variant> over Material;
	-- Color stays the untextured fallback, Tint is the Part.Color under a texture.
	Variant: string?,
	TopFace: string?, -- ReplicatedStorage.Assets.BlockFaces.<TopFace> Texture on the top face
	FrontFace: string?, -- the same, on one side face: which one is the SetBlock's to say
	Tint: Color3?,
}

local Blocks: { [string]: BlockDef } = {}

local function def(id: string, d: { [string]: any })
	d.Id = id
	d.Name = d.Name or id
	Blocks[id] = d :: any
end

-- Building blocks (shop / loot)
def("Wool", {
	Color = Color3.fromRGB(235, 235, 235),
	Material = Enum.Material.Fabric,
	Hardness = 0.6,
	Tool = "Shears",
})
def("Clay", {
	Name = "Fired Clay",
	Color = Color3.fromRGB(160, 98, 72),
	Material = Enum.Material.Slate,
	Hardness = 1.6,
	Tool = "Pickaxe",
})
def("Wood", {
	Name = "Oak Planks",
	Color = Color3.fromRGB(176, 136, 82),
	Material = Enum.Material.WoodPlanks,
	Hardness = 2.2,
	Tool = "Axe",
})
def("EndStone", {
	Name = "Bastion Stone",
	Color = Color3.fromRGB(226, 226, 168),
	Material = Enum.Material.Limestone,
	Hardness = 3.0,
	Tool = "Pickaxe",
})
def("Obsidian", {
	Color = Color3.fromRGB(28, 20, 44),
	Material = Enum.Material.Basalt,
	Hardness = 12,
	Tool = "Pickaxe",
})
def("Glass", {
	Color = Color3.fromRGB(200, 230, 255),
	Material = Enum.Material.Glass,
	Hardness = 0.3,
	Transparency = 0.55,
})
def("Cobble", {
	Name = "Cobblestone",
	Color = Color3.fromRGB(120, 120, 120),
	Material = Enum.Material.Cobblestone,
	Hardness = 2.0,
	Tool = "Pickaxe",
})

-- Terrain
def("Grass", {
	Color = Color3.fromRGB(96, 158, 64),
	Material = Enum.Material.Grass,
	Hardness = 0.7,
	Tool = "Shovel",
	Drop = "Dirt",
})
def("Dirt", {
	Color = Color3.fromRGB(122, 88, 58),
	Material = Enum.Material.Ground,
	Hardness = 0.6,
	Tool = "Shovel",
})
def("Stone", {
	Color = Color3.fromRGB(136, 136, 136),
	Material = Enum.Material.Slate,
	Hardness = 2.0,
	Tool = "Pickaxe",
	Drop = "Cobble",
})
def("Sand", {
	Color = Color3.fromRGB(222, 206, 150),
	Material = Enum.Material.Sand,
	Hardness = 0.6,
	Tool = "Shovel",
})
def("Gravel", {
	Color = Color3.fromRGB(130, 124, 120),
	Material = Enum.Material.Pebble,
	Hardness = 0.7,
	Tool = "Shovel",
})
def("Snow", {
	Color = Color3.fromRGB(245, 250, 255),
	Material = Enum.Material.Snow,
	Hardness = 0.4,
	Tool = "Shovel",
})
def("Planks", {
	Name = "Spruce Planks",
	Color = Color3.fromRGB(110, 80, 50),
	Material = Enum.Material.WoodPlanks,
	Hardness = 2.0,
	Tool = "Axe",
})
def("Brick", {
	Color = Color3.fromRGB(150, 74, 60),
	Material = Enum.Material.Brick,
	Hardness = 2.0,
	Tool = "Pickaxe",
})
def("Quartz", {
	Color = Color3.fromRGB(236, 230, 222),
	Material = Enum.Material.Marble,
	Hardness = 1.0,
	Tool = "Pickaxe",
})
def("Leaves", {
	Color = Color3.fromRGB(60, 120, 46),
	Material = Enum.Material.Grass,
	Hardness = 0.2,
	Tool = "Shears",
	Transparency = 0.1,
})
def("Log", {
	Name = "Oak Log",
	Color = Color3.fromRGB(102, 78, 48),
	Material = Enum.Material.Wood,
	Hardness = 2.0,
	Tool = "Axe",
	Drop = "Wood",
})

-- Special
def(
	"Bed",
	{ Color = Color3.fromRGB(200, 40, 40), Material = Enum.Material.Fabric, Hardness = 0.25 }
)
def("Chest", {
	Color = Color3.fromRGB(150, 104, 52),
	Material = Enum.Material.WoodPlanks,
	Hardness = 0,
	Unbreakable = true,
})
def("Bedrock", {
	Color = Color3.fromRGB(46, 46, 50),
	Material = Enum.Material.Slate,
	Hardness = 0,
	Unbreakable = true,
})
-- TNT (pack art; a ready row for the Bomber class, read by no mode yet).
def("TNT", {
	Color = Color3.fromRGB(219, 59, 38),
	Material = Enum.Material.Fabric,
	Hardness = 0,
	Drop = "TNT",
})
def("Barrier", {
	Color = Color3.fromRGB(255, 255, 255),
	Material = Enum.Material.ForceField,
	Hardness = 0,
	Unbreakable = true,
	Transparency = 1,
})

-- Every drawn block gets its VW_<id> MaterialVariant. Glass keeps Roblox Glass
-- (a ColorMap ignores alpha) and Barrier is invisible.
local NO_VARIANT: { [string]: boolean } = { Glass = true, Barrier = true }
local TINTS: { [string]: Color3 } = {
	Leaves = Color3.fromHex("#3C782E"), -- arena green over the pale leaf art
	Bed = Blocks.Bed.Color, -- red over the pale bed art
}
for id, block in Blocks do
	if not NO_VARIANT[id] then
		block.Variant = "VW_" .. id
		block.Tint = TINTS[id]
	end
end
Blocks.Grass.TopFace = "GrassTop"
Blocks.TNT.TopFace = "TNTTop"
if Theme.Polish.Enabled then
	-- One latch: the sides and top are art with none, and it goes on the face the chest is turned to.
	Blocks.Chest.Variant = "VW_ChestSide"
	Blocks.Chest.FrontFace = "ChestFront"
end

return Blocks
