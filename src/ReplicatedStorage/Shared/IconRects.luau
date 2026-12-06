--!strict
--[[
	IconRects
	=========
	The UI icon atlas (art/icons/atlas-v3.png, uploaded as one image) and each IconKey's
	64 x 64 cell, mirrored from art/icons/icons-v3.json (v3 adds the look icons) so
	MetaUI can dress cards it clones at runtime. Display only.
	While Theme.Voxel3D.Enabled, Atlas is art/icons/atlas-v4.png (1024 x 1024): the same cells, rendered from
	the voxel models, and the V4Only cells below. Saved labels hold AtlasV3, and UIKit.BindTree moves them.
	With Theme.Polish on and ATLAS_V5 set, Atlas is art/icons/atlas-v5.png: v4 byte for byte, except the eight
	Class_ cells, which wear their class gear (architecture-gear.md section 7). ATLAS_V5 = "" is the rollback:
	v4 stays. AtlasV3, AtlasV4 and AtlasV5 name the three for the checks.
	With Theme.KitArt on and ATLAS_V6 set, Atlas is art/icons/atlas-v6.png (Slice 10 decision 17): v5 byte for byte,
	except the 12 live hat and cape cells re-rendered from the kit models at their v5 places, and the KIT_CELLS
	below. With the switch off, or ATLAS_V6 = "", today's chain stands. AtlasV6 names it for the checks.
	V6Only names its KIT_CELLS for UIKit's failure test (empty unless v6 is the atlas).
	With Theme.KitArt on and ATLAS_V7 set, Atlas is art/icons/atlas-v7.png (Slice 12 decision 10): v6 byte for byte,
	plus the 21 Slice 11 effect cells FX_CELLS below. With the switch off (every live client) today's chain stands.
	ATLAS_V7 = "" is the rollback: the v6 chain stands, and UIKit.SetIcon shows such a key's Shared.CosFx.CardImage
	instead. AtlasV7 names it for the checks, and V7Only names FX_CELLS for UIKit's failure test (empty unless v7 is
	the atlas).
]]

local Theme = require(script.Parent:WaitForChild("Theme"))

local ATLAS_V3 = "rbxassetid://77323326422392"
local ATLAS_V4 = "rbxassetid://130037767510864"
local ATLAS_V5 = "rbxassetid://131432723560294" -- art/icons/atlas-v5.png (uploaded-gear.json)
-- art/icons/atlas-v6.png (uploaded-wear.json IconAtlasV6): uploaded at Slice 10 step E3, after
-- Aiden's W yes, and read back equal to the file. ATLAS_V6 = "" is the rollback (today's chain).
local ATLAS_V6 = "rbxassetid://111383700155179"
-- art/icons/atlas-v7.png (art/kit/fx/uploaded-fx.json IconAtlasV7): uploaded at Slice 12 build step 2, after Aiden's
-- ask 72 yes, and read back equal to the file. ATLAS_V7 = "" is the rollback (the v6 chain).
local ATLAS_V7 = "rbxassetid://74498086087950"

-- Cells only atlas v4 has: v3 has no pixels for these keys. They exist only with the switch on, so with it
-- off the keys keep today's pixel row or swatch. UIKit also drops to those if the v4 image fails to load.
local V4_ONLY: { [string]: { number } } = {
	Item_Clay = { 704, 448 },
	Item_Glass = { 768, 448 },
	Item_EndStone = { 832, 448 },
	Item_Obsidian = { 896, 448 },
	Item_Cobble = { 960, 448 },
	Item_IronSword = { 0, 512 },
	Item_DiamondSword = { 64, 512 },
	Item_IronPickaxe = { 128, 512 },
	Item_DiamondPickaxe = { 192, 512 },
	Item_DiamondShovel = { 256, 512 },
	Item_DiamondArmor = { 320, 512 },
	Item_Knife = { 384, 512 },
	Item_Gun = { 448, 512 },
	Cos_Cape_Starter = { 512, 512 },
	Cos_Title_Starter = { 576, 512 },
	Item_Grass = { 640, 512 },
	Item_Dirt = { 704, 512 },
	Item_Stone = { 768, 512 },
	Item_Sand = { 832, 512 },
	Item_Gravel = { 896, 512 },
	Item_Snow = { 960, 512 },
	Item_Planks = { 0, 576 },
	Item_Brick = { 64, 576 },
	Item_Quartz = { 128, 576 },
	Item_Leaves = { 192, 576 },
	Item_Log = { 256, 576 },
	Item_Bed = { 320, 576 },
	Item_Chest = { 384, 576 },
	Item_Bedrock = { 448, 576 },
	Item_TNT = { 512, 576 },
	Item_Barrier = { 576, 576 },
}

-- Cells only atlas v6 has: the 26 new wear cells and the 8 Kit title cells (34 keys). Like V4_ONLY they
-- exist only while v6 is the atlas; the 12 live hat and cape keys keep their Rects places. Their
-- places are art/icons/icons-v6.json's (make_atlas.py's VW_ATLAS_WEAR mode, Slice 10 E3). v3 has
-- no pixels there, so UIKit drops such a key to its mark or its caller's swatch if v6 fails.
local KIT_CELLS: { [string]: { number } } = {
	Cos_Head_PrismHalo = { 640, 576 },
	Cos_Head_AcornCap = { 704, 576 },
	Cos_Head_StrawSunHat = { 768, 576 },
	Cos_Head_Nightcap = { 832, 576 },
	Cos_Head_BoleteCap = { 896, 576 },
	Cos_Head_TrapperHat = { 960, 576 },
	Cos_Head_CaptainsTricorn = { 0, 640 },
	Cos_Head_StargazerHat = { 64, 640 },
	Cos_Head_AntlerCrown = { 128, 640 },
	Cos_Head_EmberLanternCrown = { 192, 640 },
	Cos_Head_ChampionHat = { 256, 640 },
	Cos_Cape_PlaidCloak = { 320, 640 },
	Cos_Cape_Thunder = { 384, 640 },
	Cos_Cape_Void = { 448, 640 },
	Cos_Cape_Patchwork = { 512, 640 },
	Cos_Cape_Banner = { 576, 640 },
	Cos_Cape_Frost = { 640, 640 },
	Cos_Cape_Champion = { 704, 640 },
	Cos_Outfit_Brawler_ScrappersGi = { 768, 640 },
	Cos_Outfit_Builder_SiteOveralls = { 832, 640 },
	Cos_Outfit_Miner_LamplightCoveralls = { 896, 640 },
	Cos_Outfit_Scout_TrailRanger = { 960, 640 },
	Cos_Outfit_Knight_SquiresGambeson = { 0, 704 },
	Cos_Outfit_Forager_HedgerowSmock = { 64, 704 },
	Cos_Outfit_Medic_FieldMedic = { 128, 704 },
	Cos_Outfit_Tank_BulwarkBrigandine = { 192, 704 },
	Cos_Title_Scrapper = { 256, 704 },
	Cos_Title_SiteBoss = { 320, 704 },
	Cos_Title_Lamplighter = { 384, 704 },
	Cos_Title_Trailblazer = { 448, 704 },
	Cos_Title_Squire = { 512, 704 },
	Cos_Title_Hedgewalker = { 576, 704 },
	Cos_Title_Lifeline = { 640, 704 },
	Cos_Title_Bulwark = { 704, 704 },
}
-- Cells only atlas v7 has: the 21 Slice 11 effect keys (MetaConfig's SLICE11_FX block) in Cosmetics.List order, after
-- v6's last cell: keys 1-4 at the end of row 704, keys 5-20 across row 768 and key 21 at the start of row 832. Their
-- places are experience-designer's atlas-v7 layout (make_atlas.py's FX mode, icons-v7.json). Like KIT_CELLS they
-- exist only while v7 is the atlas, and v3 has no pixels there.
local FX_CELLS: { [string]: { number } } = {
	Cos_Trail_Bubbles = { 768, 704 },
	Cos_Trail_Snow = { 832, 704 },
	Cos_Trail_Petals = { 896, 704 },
	Cos_Trail_Starlight = { 960, 704 },
	Cos_Trail_Storm = { 0, 768 },
	Cos_KillFx_Poof = { 64, 768 },
	Cos_KillFx_Confetti = { 128, 768 },
	Cos_KillFx_Leaves = { 192, 768 },
	Cos_KillFx_Pumpkin = { 256, 768 },
	Cos_KillFx_Thunder = { 320, 768 },
	Cos_KillFx_Star = { 384, 768 },
	Cos_Aura_Fireflies = { 448, 768 },
	Cos_Aura_Leaves = { 512, 768 },
	Cos_Aura_Frost = { 576, 768 },
	Cos_Aura_Ember = { 640, 768 },
	Cos_Aura_Void = { 704, 768 },
	Cos_WinFx_Confetti = { 768, 768 },
	Cos_WinFx_Fireworks = { 832, 768 },
	Cos_WinFx_Gold = { 896, 768 },
	Cos_WinFx_Beam = { 960, 768 },
	Cos_WinFx_Starfall = { 0, 832 },
}
local KIT_ATLAS_ON = Theme.KitArt.Enabled and ATLAS_V6 ~= ""
-- atlas-v7 is v6 plus FX_CELLS, so it stands only where v6 would (Slice 12 Gating: KitArt on and ATLAS_V7 set).
local FX_ATLAS_ON = KIT_ATLAS_ON and ATLAS_V7 ~= ""

local IconRects = {
	Atlas = if FX_ATLAS_ON
		then ATLAS_V7
		elseif KIT_ATLAS_ON then ATLAS_V6
		elseif Theme.Polish.Enabled and ATLAS_V5 ~= "" then ATLAS_V5
		elseif Theme.Voxel3D.Enabled then ATLAS_V4
		else ATLAS_V3,
	AtlasV3 = ATLAS_V3,
	AtlasV4 = ATLAS_V4,
	AtlasV5 = ATLAS_V5,
	AtlasV6 = ATLAS_V6,
	AtlasV7 = ATLAS_V7,
	Cell = 64,
	V4Only = if Theme.Voxel3D.Enabled then V4_ONLY else {},
	-- Cells only atlas v6 has, while v6 is the atlas (empty otherwise). Like V4Only, UIKit drops
	-- such a key to its mark or its caller's swatch when the v6 image fails: v3 has none there.
	-- atlas-v7 keeps every v6 cell, so these stand while v7 is the atlas too.
	V6Only = if KIT_ATLAS_ON then KIT_CELLS else {},
	-- Cells only atlas v7 has, while v7 is the atlas (empty otherwise): the same failure rule as V6Only.
	V7Only = if FX_ATLAS_ON then FX_CELLS else {},
	Rects = {
		Gold = { 0, 0 },
		Gems = { 64, 0 },
		Xp = { 128, 0 },
		Goal = { 192, 0 },
		Classes = { 256, 0 },
		Locker = { 320, 0 },
		Upgrades = { 384, 0 },
		Index = { 448, 0 },
		Shop = { 512, 0 },
		Crates = { 576, 0 },
		Play = { 640, 0 },
		Lock = { 704, 0 },
		Glow = { 768, 0 },
		Heart = { 832, 0 },
		Armor = { 896, 0 },
		Res_Iron = { 960, 0 },
		Res_Gold = { 0, 64 },
		Res_Emerald = { 64, 64 },
		Res_Diamond = { 384, 384 },
		Fx_Leaf = { 128, 64 },
		Fx_Confetti = { 192, 64 },
		Class_Brawler = { 256, 64 },
		Class_Builder = { 320, 64 },
		Class_Miner = { 384, 64 },
		Class_Scout = { 448, 64 },
		Class_Knight = { 512, 64 },
		Class_Forager = { 576, 64 },
		Class_Medic = { 640, 64 },
		Class_Tank = { 704, 64 },
		Item_Steak = { 768, 64 },
		Item_WoodSword = { 832, 64 },
		Item_StoneSword = { 896, 64 },
		Item_Wool = { 960, 64 },
		Item_Wood = { 0, 128 },
		Item_Shears = { 64, 128 },
		Item_WoodPickaxe = { 128, 128 },
		Item_Boots = { 192, 128 },
		Item_ChainArmor = { 256, 128 },
		Item_IronArmor = { 320, 128 },
		Item_IronAxe = { 384, 128 },
		Item_GoldenApple = { 448, 128 },
		Mode_BedWars = { 512, 128 },
		Mode_SkyWars = { 576, 128 },
		Mode_Duels = { 640, 128 },
		Mode_TNTRun = { 704, 128 },
		Mode_Spleef = { 768, 128 },
		Mode_MurderMystery = { 832, 128 },
		Upgrade_StartBlocks = { 896, 128 },
		Upgrade_StartIron = { 960, 128 },
		Upgrade_SharpStart = { 0, 192 },
		Upgrade_ToughSkin = { 64, 192 },
		Upgrade_ApplePouch = { 128, 192 },
		Upgrade_GoldRush = { 192, 192 },
		Slot_Head = { 256, 192 },
		Slot_NameColor = { 320, 192 },
		Slot_Title = { 384, 192 },
		Slot_Frame = { 448, 192 },
		Slot_KillMessage = { 512, 192 },
		Slot_DropTrail = { 576, 192 },
		Slot_Cape = { 640, 192 },
		Crate_Wood = { 704, 192 },
		Crate_Gem = { 768, 192 },
		Pack_GemPouch = { 832, 192 },
		Pack_GemSack = { 896, 192 },
		Pack_GemChest = { 960, 192 },
		Pack_GemVault = { 0, 256 },
		Cos_Head_PumpkinHat = { 64, 256 },
		Cos_Head_Beanie = { 128, 256 },
		Cos_Head_KnightHelm = { 192, 256 },
		Cos_Head_Crown = { 256, 256 },
		Cos_Head_FlameHalo = { 320, 256 },
		Cos_Name_Leaf = { 384, 256 },
		Cos_Name_Sky = { 448, 256 },
		Cos_Name_Ruby = { 512, 256 },
		Cos_Name_Emerald = { 576, 256 },
		Cos_Name_Gold = { 640, 256 },
		Cos_Title_Rookie = { 704, 256 },
		Cos_Title_Bridger = { 768, 256 },
		Cos_Title_BedBreaker = { 832, 256 },
		Cos_Title_Untouchable = { 896, 256 },
		Cos_Title_Legend = { 960, 256 },
		Cos_Title_Mythic = { 0, 320 },
		Cos_Title_Completionist = { 64, 320 },
		Cos_Frame_Oak = { 128, 320 },
		Cos_Frame_Iron = { 192, 320 },
		Cos_Frame_Diamond = { 256, 320 },
		Cos_Frame_Ember = { 320, 320 },
		Cos_Kill_Bonk = { 384, 320 },
		Cos_Kill_Yeet = { 448, 320 },
		Cos_Kill_Leaves = { 512, 320 },
		Cos_Kill_Pie = { 576, 320 },
		Cos_Kill_Thunder = { 640, 320 },
		Cos_Trail_Leaves = { 704, 320 },
		Cos_Trail_Sparks = { 768, 320 },
		Cos_Trail_Emerald = { 832, 320 },
		Cos_Trail_Ember = { 896, 320 },
		Cos_Trail_Void = { 960, 320 },
		Cos_Cape_Red = { 0, 384 },
		Cos_Cape_Autumn = { 64, 384 },
		Cos_Cape_Knight = { 128, 384 },
		Cos_Cape_Emerald = { 192, 384 },
		Cos_Cape_Phoenix = { 256, 384 },
		Cos_Cape_Starfall = { 320, 384 },
		Cos_Skin_Default = { 448, 384 },
		Cos_Skin_Peach = { 512, 384 },
		Cos_Skin_Tan = { 576, 384 },
		Cos_Skin_Brown = { 640, 384 },
		Cos_Skin_Deep = { 704, 384 },
		Cos_Skin_Fair = { 768, 384 },
		Cos_Hair_Default = { 832, 384 },
		Cos_Hair_ShortBlack = { 896, 384 },
		Cos_Hair_Ginger = { 960, 384 },
		Cos_Hair_Blonde = { 0, 448 },
		Cos_Hair_BuzzDark = { 64, 448 },
		Cos_Hair_LongBrown = { 128, 448 },
		Cos_Hair_CurlyBlack = { 192, 448 },
		Cos_Hair_Auburn = { 256, 448 },
		Cos_Eyes_Default = { 320, 448 },
		Cos_Eyes_Brown = { 384, 448 },
		Cos_Eyes_Green = { 448, 448 },
		Cos_Eyes_Grey = { 512, 448 },
		Cos_Eyes_Hazel = { 576, 448 },
		Cos_Eyes_Amber = { 640, 448 },
	} :: { [string]: { number } },
}

for key, rect in IconRects.V4Only do
	IconRects.Rects[key] = rect
end
for key, rect in IconRects.V6Only do
	IconRects.Rects[key] = rect
end
for key, rect in IconRects.V7Only do
	IconRects.Rects[key] = rect
end

return IconRects
