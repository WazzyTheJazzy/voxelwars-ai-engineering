--!strict
--[[
	Items
	=====
	Everything that can sit in a hotbar slot.

	Kind:
	  Block  - placeable; Block = block id
	  Sword  - melee weapon; Damage in HP (Humanoid has 100)
	  Tool   - Tool = "Pickaxe" | "Axe" | "Shears" | "Shovel"; Speed divides break time
	  Food   - right-click to eat; Heal HP
	  Knife  - Murder Mystery melee (damage decided by the mode)
	  Gun    - hitscan ranged weapon; Cooldown seconds between shots

	Model names a held mesh in ServerStorage.ItemModels (Aiden's one-time import);
	GripOffset turns it in the hand. Without the model the held item is a box.
]]

local Blocks = require(script.Parent.Blocks)

export type ItemDef = {
	Id: string,
	Name: string,
	Kind: string,
	Color: Color3,
	Damage: number?,
	Block: string?,
	Tool: string?,
	Speed: number?,
	Heal: number?,
	Cooldown: number?,
	MaxStack: number,
	Model: string?,
	GripOffset: CFrame?,
}

-- Item rows by id, plus the BreakTime helper below.
local Items = {}

local function def(id: string, d: { [string]: any })
	d.Id = id
	d.Name = d.Name or id
	d.MaxStack = d.MaxStack or 1
	local item: ItemDef = d :: any
	Items[id] = item
end

-- Every block is also an item with the same id.
for id, block in Blocks do
	def(id, { Name = block.Name, Kind = "Block", Block = id, Color = block.Color, MaxStack = 64 })
end

-- Swords (Minecraft damage x5)
def("WoodSword", {
	Name = "Wooden Sword",
	Kind = "Sword",
	Damage = 20,
	Color = Color3.fromRGB(176, 136, 82),
	Model = "Sword",
})
def("StoneSword", {
	Name = "Stone Sword",
	Kind = "Sword",
	Damage = 25,
	Color = Color3.fromRGB(140, 140, 140),
	Model = "Sword",
})
def("IronSword", {
	Name = "Iron Sword",
	Kind = "Sword",
	Damage = 30,
	Color = Color3.fromRGB(220, 220, 220),
	Model = "Sword",
})
def("DiamondSword", {
	Name = "Diamond Sword",
	Kind = "Sword",
	Damage = 35,
	Color = Color3.fromRGB(90, 230, 230),
	Model = "Sword",
})

-- Tools
def(
	"Shears",
	{ Kind = "Tool", Tool = "Shears", Speed = 5, Color = Color3.fromRGB(200, 200, 200), Damage = 5 }
)
def("WoodPickaxe", {
	Name = "Wooden Pickaxe",
	Kind = "Tool",
	Tool = "Pickaxe",
	Speed = 2,
	Color = Color3.fromRGB(176, 136, 82),
	Damage = 10,
	Model = "Pickaxe",
})
def("IronPickaxe", {
	Name = "Iron Pickaxe",
	Kind = "Tool",
	Tool = "Pickaxe",
	Speed = 4,
	Color = Color3.fromRGB(220, 220, 220),
	Damage = 15,
	Model = "Pickaxe",
})
def("DiamondPickaxe", {
	Name = "Diamond Pickaxe",
	Kind = "Tool",
	Tool = "Pickaxe",
	Speed = 6,
	Color = Color3.fromRGB(90, 230, 230),
	Damage = 20,
	Model = "Pickaxe",
})
def("IronAxe", {
	Name = "Iron Axe",
	Kind = "Tool",
	Tool = "Axe",
	Speed = 4,
	Color = Color3.fromRGB(220, 220, 220),
	Damage = 25,
})
def("DiamondShovel", {
	Name = "Diamond Shovel",
	Kind = "Tool",
	Tool = "Shovel",
	Speed = 100,
	Color = Color3.fromRGB(90, 230, 230),
	Damage = 0,
})

-- Food
def("GoldenApple", {
	Name = "Glow Apple",
	Kind = "Food",
	Heal = 40,
	Color = Color3.fromRGB(255, 210, 60),
	MaxStack = 64,
})
def("Steak", { Kind = "Food", Heal = 20, Color = Color3.fromRGB(150, 70, 50), MaxStack = 64 })

-- Murder Mystery
def("Knife", { Kind = "Knife", Color = Color3.fromRGB(180, 30, 30) })
def("Gun", {
	Name = "Detective Bow",
	Kind = "Gun",
	Cooldown = 3,
	Color = Color3.fromRGB(70, 120, 255),
	Model = "Bow",
})

-- Seconds needed to break `blockId` while holding `heldItemId` (nil = hand).
-- Returns math.huge for unbreakable blocks. Shared so client and server agree.
function Items.BreakTime(blockId: string, heldItemId: string?): number
	local block = Blocks[blockId]
	if not block or block.Unbreakable then
		return math.huge
	end
	local time = block.Hardness
	local held: ItemDef? = if heldItemId then Items[heldItemId] else nil
	if held and held.Kind == "Tool" and block.Tool and held.Tool == block.Tool then
		time /= held.Speed or 1
	end
	if time < 0.05 then
		return 0
	end
	return time
end

return Items
