-- 42a_gear_standins.luau (VoxelWars Slice 7, class gear; architecture-gear.md sections 2 and 4). Written by luau-scripter.
-- execute_luau, Edit, before the art exists. Idempotent: re-running refreshes every stand-in to the rows below.
-- One Part per gear row under ServerStorage.ClassGearKit.<ClassId>.<Key>: Size = the row's box, Color = the class's
-- Look.Torso, SmoothPlastic, Anchored, CanCollide/CanQuery/CanTouch off, Massless, CastShadow off,
-- CFrame = CFrame.new(centre) and PivotOffset = CFrame:Inverse(), so the pivot is the seat, plus the attributes
-- GearStandIn = true and GearOffset = the row's Offset (C125 Rows compares it with Meta.ClassGear).
-- A MeshPart already filed under a key (world/42_file_gear.luau, the real mesh) is never touched.
-- Returns "made <n> refreshed <n> meshes kept <n> total <n>"; expected on a fresh place: made 23 ... total 23.
assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704)
local ServerStorage = game:GetService("ServerStorage")

local KIT_FOLDER = "ClassGearKit" -- Meta.ClassGear.KitFolder
local STAND_IN_ATTRIBUTE = "GearStandIn" -- Meta.ClassGear.StandInAttribute
local OFFSET_ATTRIBUTE = "GearOffset" -- Meta.ClassGear.OffsetAttribute
-- Meta.Classes.Rows.<Id>.Look.Torso
local CLASS_COLOURS = {
	Brawler = "#C9462C",
	Builder = "#E8B13A",
	Miner = "#7D7D86",
	Scout = "#5AB0F0",
	Knight = "#D8D8D8",
	Forager = "#5E7A2E",
	Medic = "#F2F2F2",
	Tank = "#5E5E66",
}
-- Section 2: key, class, seat offset in the attach part's frame, box W x H x D, box centre from the seat.
local ROWS = {
	{ "Gear_Brawler_Sash", "Brawler", { 0, -0.97, 0 }, { 1.62, 0.54, 1.00 }, { 0, -0.10, -0.12 } },
	{ "Gear_Brawler_WrapL", "Brawler", { 0, -0.82, 0 }, { 0.87, 0.72, 0.87 }, { 0, 0, 0 } },
	{ "Gear_Brawler_Headband", "Brawler", { 0, 0.37, 0 }, { 1.62, 0.56, 1.74 }, { 0, -0.09, 0.06 } },
	{ "Gear_Builder_ToolBelt", "Builder", { 0, -0.97, 0 }, { 1.79, 1.02, 1.00 }, { 0.085, -0.38, -0.12 } },
	{ "Gear_Builder_GloveL", "Builder", { 0, -0.80, 0 }, { 0.93, 0.78, 1.00 }, { -0.035, 0, 0 } },
	{ "Gear_Builder_Cap", "Builder", { 0, 0.75, 0 }, { 1.68, 0.66, 1.98 }, { 0.04, -0.22, -0.19 } },
	{ "Gear_Miner_OreSack", "Miner", { 0, -0.97, 0 }, { 2.03, 0.94, 0.81 }, { 0.205, -0.34, -0.03 } },
	{ "Gear_Miner_Lantern", "Miner", { 0, -1.125, 0 }, { 0.46, 0.77, 0.46 }, { 0, -0.38, 0 } },
	{ "Gear_Miner_HardHat", "Miner", { 0, 0.75, 0 }, { 1.84, 0.72, 2.00 }, { 0, -0.11, -0.08 } },
	{ "Gear_Scout_Neckerchief", "Scout", { 0, 1.125, 0 }, { 1.60, 0.52, 1.00 }, { 0, -0.265, -0.12 } },
	{ "Gear_Scout_CompassBracer", "Scout", { 0, -0.70, 0 }, { 0.95, 0.60, 0.85 }, { -0.05, 0, 0 } },
	{ "Gear_Scout_Goggles", "Scout", { 0, 0.40, 0 }, { 1.60, 0.38, 1.72 }, { 0, 0, -0.06 } },
	{ "Gear_Knight_Shield", "Knight", { -0.375, -0.45, 0 }, { 0.58, 1.55, 1.24 }, { -0.215, 0, -0.03 } },
	{ "Gear_Knight_Pauldron", "Knight", { 0, 1.125, 0 }, { 0.91, 0.84, 0.94 }, { 0.095, -0.205, 0 } },
	{ "Gear_Forager_ForageBasket", "Forager", { 0, 0, 0 }, { 2.01, 2.82, 0.78 }, { 0.255, -0.29, -0.03 } },
	{ "Gear_Forager_LeafMantle", "Forager", { 0, 1.125, 0 }, { 0.91, 0.88, 0.96 }, { -0.095, -0.285, 0 } },
	{ "Gear_Forager_Bandana", "Forager", { 0, 0.75, 0 }, { 1.66, 0.82, 1.72 }, { 0.03, -0.34, 0.06 } },
	{ "Gear_Medic_MedBelt", "Medic", { 0, -0.97, 0 }, { 1.62, 0.42, 1.03 }, { 0, 0.02, -0.14 } },
	{ "Gear_Medic_ArmBand", "Medic", { 0, 0.66, 0 }, { 0.85, 0.32, 0.85 }, { 0, 0, 0 } },
	{ "Gear_Medic_HeadMirror", "Medic", { 0, 0.35, 0 }, { 1.60, 0.49, 1.75 }, { 0, 0.135, -0.075 } },
	{ "Gear_Tank_PauldronR", "Tank", { 0, 1.125, 0 }, { 1.01, 0.86, 1.06 }, { 0.145, -0.195, 0 } },
	{ "Gear_Tank_PauldronL", "Tank", { 0, 1.125, 0 }, { 1.01, 0.86, 1.06 }, { -0.145, -0.195, 0 } },
	{ "Gear_Tank_GauntletL", "Tank", { 0, -0.75, 0 }, { 0.95, 0.90, 1.04 }, { -0.045, 0, 0 } },
}

local function folderUnder(parent: Instance, name: string): Instance
	local existing = parent:FindFirstChild(name)
	if existing then
		return existing
	end
	local folder = Instance.new("Folder")
	folder.Name = name
	folder.Parent = parent
	return folder
end

local kit = folderUnder(ServerStorage, KIT_FOLDER)
local made, refreshed, meshes = 0, 0, 0
for _, row in ROWS do
	local key, classId, offset, box, centre = row[1], row[2], row[3], row[4], row[5]
	local folder = folderUnder(kit, classId)
	local existing = folder:FindFirstChild(key)
	if existing and existing:IsA("MeshPart") then
		meshes += 1
		continue
	end
	local part: Part
	if existing and existing:IsA("Part") then
		part = existing
		refreshed += 1
	else
		if existing then
			existing:Destroy()
		end
		part = Instance.new("Part")
		part.Name = key
		made += 1
	end
	part.Size = Vector3.new(box[1], box[2], box[3])
	part.Color = Color3.fromHex(CLASS_COLOURS[classId])
	part.Material = Enum.Material.SmoothPlastic
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Massless = true
	part.CastShadow = false
	part.CFrame = CFrame.new(centre[1], centre[2], centre[3])
	part.PivotOffset = part.CFrame:Inverse()
	part:SetAttribute(STAND_IN_ATTRIBUTE, true)
	part:SetAttribute(OFFSET_ATTRIBUTE, Vector3.new(offset[1], offset[2], offset[3]))
	part.Parent = folder
end
local total = 0
for _, inst in kit:GetDescendants() do
	if inst:IsA("BasePart") then
		total += 1
	end
end
return string.format("made %d refreshed %d meshes kept %d total %d", made, refreshed, meshes, total)
