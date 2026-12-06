-- VoxelWars UI replay, chunk 09: icon atlas rects (generated from art/icons/icons.json by the experience-designer).
-- Sets ImageRectOffset/ImageRectSize on every ImageLabel with a non-empty IconKey in the four ScreenGuis
-- (templates included). ATLAS_ID stays "" until the Game Master uploads art/icons/atlas.png; when it is set,
-- this chunk also sets Image on all of them (re-run it with the id filled in). Unknown keys are reported.
assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704)
local ATLAS_ID = "130150865611391"
local CELL = 64
local RECTS = {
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
}
local SG = game:GetService("StarterGui")
local set, missing, seen = 0, {}, {}
for _, name in { "HubHud", "HubPanels", "Moments", "MatchHud" } do
	local g = SG:FindFirstChild(name)
	if not g then continue end
	for _, d in g:GetDescendants() do
		if d:IsA("ImageLabel") or d:IsA("ImageButton") then
			local key = d:GetAttribute("IconKey")
			if typeof(key) == "string" and key ~= "" then
				local r = RECTS[key]
				if r then
					d.ImageRectOffset = Vector2.new(r[1], r[2])
					d.ImageRectSize = Vector2.new(CELL, CELL)
					if ATLAS_ID ~= "" then d.Image = "rbxassetid://" .. ATLAS_ID end
					set += 1
				elseif not seen[key] then
					seen[key] = true
					table.insert(missing, key)
				end
			end
		end
	end
end
return string.format("icon rects set=%d missing=%d %s", set, #missing, table.concat(missing, ","))
