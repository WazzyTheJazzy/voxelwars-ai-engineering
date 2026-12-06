-- 30-icon3d.luau (VoxelWars voxel 3D round, slice 1, luau-scripter, 2026-11-03).
-- Replay chunk for execute_luau (datamodel_type "Edit"). Idempotent. Contract: ui/CONTRACT-voxel3d.md sections 4 and 7.
-- 1. IconKey on the saved icons of this slice's surfaces, by name. Upgrades and class portraits already hold theirs, and a
--    chest card keeps Crate_<Id>: Theme.Voxel3D.ModelKeys sends that key to the Chest_<Id> model, and UIKit's load check on
--    the flat image still works if the model is missing.
-- 2. The saved hats and capes copied from ServerStorage.Cosmetics to ReplicatedStorage.Assets.Models under their row ids, so
--    the cutscene can lift the real item until the voxel Head_<Id> and Cape_Voxel meshes exist. An existing name is kept, so
--    a real mesh filed there later is never overwritten. Parts only; nothing here is read while the switches are off.
assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704)

local RS = game:GetService("ReplicatedStorage")
local panels = game:GetService("StarterGui"):FindFirstChild("HubPanels")
assert(panels, "missing HubPanels")

local keysSet = 0
local function key(card: Instance?, childName: string, iconKey: string)
	local icon = card and card:FindFirstChild(childName)
	if icon and icon:IsA("ImageLabel") and icon:GetAttribute("IconKey") ~= iconKey then
		icon:SetAttribute("IconKey", iconKey)
		keysSet += 1
	end
end

for _, id in { "StartBlocks", "StartIron", "SharpStart", "ToughSkin", "ApplePouch", "GoldRush" } do
	key(panels:FindFirstChild("UpgradeCard_" .. id, true), "Icon", "Upgrade_" .. id)
end
for _, id in { "Brawler", "Builder", "Miner", "Scout", "Knight", "Forager", "Medic", "Tank" } do
	key(panels:FindFirstChild("ClassCard_" .. id, true), "Icon", "Class_" .. id)
end
for _, id in { "Wood", "Gem" } do
	key(panels:FindFirstChild("CrateCard_" .. id, true), "Picture", "Crate_" .. id)
end
-- Slice 2 (contract section 8): the saved icons of the Mode cards, Locker tabs, Starter Pack row and Resources.
-- Item Shop cells, the hotbar, Locker and Index cards and the Medium banner get theirs from UIKit.SetIcon at run time.
for _, id in { "BedWars", "SkyWars", "Duels", "TNTRun", "Spleef", "MurderMystery" } do
	key(panels:FindFirstChild("ModeCard_" .. id, true), "Icon", "Mode_" .. id)
end
for _, id in { "Head", "NameColor", "Title", "Frame", "KillMessage", "DropTrail", "Cape" } do
	key(panels:FindFirstChild(id .. "Tab", true), "Icon", "Slot_" .. id)
end
local starter = panels:FindFirstChild("StarterPackRow", true)
key(starter, "Icon2", "Slot_Cape")
key(starter, "Icon3", "Slot_Title")
local matchHud = game:GetService("StarterGui"):FindFirstChild("MatchHud")
local resources = matchHud and matchHud:FindFirstChild("Resources", true)
for _, id in { "Iron", "Gold", "Diamond", "Emerald" } do
	key(resources and resources:FindFirstChild(id), "Icon", "Res_" .. id)
end

local assets = RS:WaitForChild("Assets")
local models = assets:FindFirstChild("Models")
if not models then
	models = Instance.new("Folder")
	models.Name = "Models"
	models.Parent = assets
end

local copied, kept = 0, 0
local cosmetics = game:GetService("ServerStorage"):FindFirstChild("Cosmetics")
for _, slot in { "Head", "Cape" } do
	local folder = cosmetics and cosmetics:FindFirstChild(slot)
	for _, template in if folder then folder:GetChildren() else {} do
		if models:FindFirstChild(template.Name) then
			kept += 1
		else
			template:Clone().Parent = models
			copied += 1
		end
	end
end

return string.format("IconKeys set=%d; models copied=%d kept=%d; Assets.Models children=%d", keysSet, copied, kept, #models:GetChildren())
