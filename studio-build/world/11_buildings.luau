-- VoxelWars hub replay chunk B: ClassesHall, IndexLibrary, Garden, ShopStall, UpgradesStall, LockerBooth, CrateStage.
-- First-build geometry (cycle v1 hub build 1). Run 00_lib.luau, 10_zones_core.luau, then this, then 20_fix_round1.luau (snaps walls, moves trees, crates).
assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704)
local VW = _G.VW
local CS = game:GetService("CollectionService")
local ns = { s = false }
local N = Enum.Material.Neon

-- ===== ClassesHall =====
do
	local z = VW.zone("ClassesHall")
	VW.box(z, "HallFloor", -60, 201.25, 8, 40, 0.5, 48, "cobble")
	VW.box(z, "NorthWall", -60, 210, -15, 40, 18, 2, "stone")
	VW.box(z, "SouthWall", -60, 210, 31, 40, 18, 2, "stone")
	VW.box(z, "WestWall", -79, 210, 8, 2, 18, 44, "stone")
	VW.box(z, "EastWall_North", -41, 210, -7, 2, 18, 14, "stone")
	VW.box(z, "EastWall_South", -41, 210, 23, 2, 18, 14, "stone")
	VW.box(z, "EastWall_Header", -41, 216, 8, 2, 6, 16, "stone")
	local roof = { { 44, 52, 219.5 }, { 36, 44, 220.5 }, { 28, 36, 221.5 }, { 20, 28, 222.5 }, { 12, 20, 223.5 } }
	for i, r in ipairs(roof) do VW.box(z, "Roof_" .. i, -60, r[3], 8, r[1], 1, r[2], "#9E3B2C") end
	for i, p in ipairs({ { -79, -14 }, { -41, -14 }, { -79, 30 }, { -41, 30 } }) do VW.box(z, "CornerPost_" .. i, p[1] + ((i % 2 == 1) and 1.5 or -1.5), 210, p[2] + ((i <= 2) and 1.5 or -1.5), 1, 18, 1, "dwood", ns) end
	VW.box(z, "DoorJambN", -39.5, 207, -0.5, 1, 12, 1, "dwood", ns)
	VW.box(z, "DoorJambS", -39.5, 207, 16.5, 1, 12, 1, "dwood", ns)
	for i, x in ipairs({ -72, -66, -60, -54, -48 }) do VW.box(z, "CeilingBeam_" .. i, x, 218.5, 8, 1, 1, 44, "dwood", ns) end
	VW.box(z, "Carpet", -58, 201.55, 8, 22, 0.1, 6, "#C9462C", ns)
	VW.box(z, "CarpetTrimN", -58, 201.58, 4.7, 22, 0.1, 0.6, "#E8B13A", ns)
	VW.box(z, "CarpetTrimS", -58, 201.58, 11.3, 22, 0.1, 0.6, "#E8B13A", ns)
	local cols = { "#C9462C", "#E8B13A", "#7D7D86", "#5AB0F0", "#D8D8D8", "#5E7A2E", "#F2F2F2", "#5E5E66" }
	local order = { "Brawler", "Builder", "Miner", "Scout", "Knight", "Forager", "Medic", "Tank" }
	local bays = z:FindFirstChild("Bays") or Instance.new("Folder")
	bays.Name = "Bays"; bays.Parent = z
	for i, id in ipairs(order) do
		local zz = -12 + 6 * (i - 1)
		local bay = bays:FindFirstChild("Bay_" .. id)
		if not bay then bay = Instance.new("Folder"); bay.Name = "Bay_" .. id; bay.Parent = bays end
		VW.box(z, "Pedestal", -74, 202.5, zz, 4, 2, 4, "stone", { parent = bay, tags = { "ClassPedestal" }, attrs = { ClassId = id } })
		VW.box(z, "Plate", -71.9, 202.5, zz, 0.5, 1.5, 4, "#2A2A33", { parent = bay })
		VW.anchor(bay, "PromptAnchor", -70, 203, zz, "Classes", "Open Classes", { ClassId = id })
		VW.box(z, "Backdrop", -77.5, 206.5, zz, 1, 9, 4.4, "#FFFFFF", { parent = bay, color = cols[i] })
		VW.box(z, "FloorMat", -73, 201.55, zz, 7, 0.1, 5, "#FFFFFF", { parent = bay, color = cols[i], s = false })
	end
	for i = 1, 7 do VW.box(z, "BayDivider_" .. i, -77.5, 207.5, -9 + 6 * (i - 1), 1, 12, 1, "dwood", ns) end
	VW.anchor(z, "EntrancePromptAnchor", -44, 203, 8, "Classes", "Open Classes")
	for i, p in ipairs({ { -52, -4 }, { -70, -4 }, { -52, 20 }, { -70, 20 } }) do
		VW.box(z, "LanternChain_" .. i, p[1], 217, p[2], 0.5, 4, 0.5, "#3A3029", ns)
		local l = VW.box(z, "HallLantern_" .. i, p[1], 214, p[2], 2, 2, 2, "#FFC56B", { s = false, mat = N })
		VW.light(l, "#FFC56B", 16, 1.5)
	end
	for i, x in ipairs({ -70, -60, -50 }) do
		VW.box(z, "BannerN_" .. i, x, 210, -13.8, 3, 8, 0.3, "#FFFFFF", { color = cols[(i * 2) % 8 + 1], s = false })
		VW.box(z, "BannerS_" .. i, x, 210, 29.8, 3, 8, 0.3, "#FFFFFF", { color = cols[(i * 3) % 8 + 1], s = false })
	end
	local sg = VW.box(z, "HallSign", -39.5, 216, 8, 1, 3, 14, "#2F7FD6", ns)
	VW.sign(sg, Enum.NormalId.Right, "CLASSES", 90)
	VW.cam(z, "ClassesHall", -20, 214, 8, -60, 205, 8, 70)
end

-- ===== IndexLibrary + Garden =====
do
	local z = VW.zone("IndexLibrary")
	VW.box(z, "LibraryFloor", -60, 201.25, -56, 40, 0.5, 32, "dwood")
	VW.box(z, "NorthWall", -60, 208, -71, 40, 14, 2, "cream")
	VW.box(z, "WestWall", -79, 208, -56, 2, 14, 28, "cream")
	VW.box(z, "SouthWall", -60, 208, -41, 40, 14, 2, "cream")
	VW.box(z, "EastWall_South", -41, 208, -45, 2, 14, 6, "cream")
	VW.box(z, "EastHeader", -41, 212.5, -60, 2, 5, 24, "cream")
	for i, r in ipairs({ { 44, 36, 215.5 }, { 36, 28, 216.5 }, { 28, 20, 217.5 } }) do VW.box(z, "Roof_" .. i, -60, r[3], -56, r[1], 1, r[2], "#9E3B2C") end
	local bookCols = { "#C9462C", "#4EA3FF", "#E8B13A", "#3CCB6A" }
	local function shelf(name, x, zz, alongX)
		VW.box(z, name .. "_Frame", x, 206, zz, alongX and 8 or 1.5, 9, alongX and 1.5 or 8, "dwood")
		for lv = 1, 3 do
			local y = 203 + (lv - 1) * 2.8
			VW.box(z, name .. "_Board" .. lv, x + (alongX and 0 or 0.4), y, zz + (alongX and 0.4 or 0), alongX and 7.6 or 0.8, 0.4, alongX and 0.8 or 7.6, "plank", ns)
			for b = 1, 2 do
				local off = (b == 1) and -2 or 2
				VW.box(z, name .. "_Books" .. lv .. b, x + (alongX and off or 0.5), y + 0.9, zz + (alongX and 0.5 or off), alongX and 3.4 or 0.9, 1.5, alongX and 0.9 or 3.4, "#FFFFFF", { color = bookCols[(lv + b) % 4 + 1], s = false })
			end
		end
	end
	for i, x in ipairs({ -74, -66, -58, -50 }) do shelf("ShelfN" .. i, x, -69.2, true) end
	for i, zz in ipairs({ -64, -48 }) do shelf("ShelfW" .. i, -77.3, zz, false) end
	VW.box(z, "Lectern", -52, 202.5, -56, 2, 2, 2, "plank")
	VW.box(z, "LecternBook", -52, 203.65, -56, 1.4, 0.3, 1, "cream", ns)
	VW.anchor(z, "PromptAnchor", -44, 203, -56, "Index", "Open Index")
	VW.box(z, "ChandelierChain", -60, 213.5, -56, 0.5, 4, 0.5, "#3A3029", ns)
	VW.light(VW.box(z, "Chandelier", -60, 211, -56, 2, 1, 2, "#FFC56B", { s = false, mat = N }), "#FFE0A0", 14, 1.2)
	VW.box(z, "Rug", -60, 201.55, -56, 14, 0.1, 10, "#D9479A", ns)
	VW.box(z, "RugBorder", -60, 201.58, -56, 11, 0.1, 7, "#E8B13A", ns)
	for i, zz in ipairs({ -64, -48 }) do
		VW.box(z, "TableTop_" .. i, -66, 203, zz, 5, 0.5, 3, "plank", ns)
		for j, o in ipairs({ { -2, -1 }, { 2, -1 }, { -2, 1 }, { 2, 1 } }) do VW.box(z, "TableLeg_" .. i .. j, -66 + o[1], 202.2, zz + o[2], 0.5, 1.5, 0.5, "dwood", ns) end
	end
	VW.sign(VW.box(z, "LibrarySign", -39.5, 213, -60, 1, 3, 16, "#D9479A", ns), Enum.NormalId.Right, "INDEX", 90)
	VW.cam(z, "IndexLibrary", -20, 216, -50, -60, 205, -58, 70)
	local g = VW.zone("Garden")
	local fcols = { "#E8B13A", "#C9462C", "#E8B13A", "#E07A2E" }
	local n = 0
	for bi, p in ipairs({ { -74, -34 }, { -60, -34 }, { -46, -34 }, { -74, -22 }, { -60, -22 }, { -46, -22 } }) do
		VW.box(g, "FlowerBed_" .. bi, p[1], 201.3, p[2], 10, 0.6, 4, "dirt", ns)
		for f = 1, 6 do
			n += 1
			VW.box(g, "Bloom_" .. n, p[1] - 4 + (f - 1) * 1.6, 202, p[2] + ((f % 2 == 0) and 0.9 or -0.9), 0.8, 0.8, 0.8, "#FFFFFF", { color = fcols[(n % 4) + 1], s = false })
		end
	end
	VW.box(g, "GardenBenchSeat", -60, 202.25, -28, 4, 0.5, 1.5, "dwood", ns)
	VW.box(g, "GardenBenchBack", -60, 203.25, -28.75, 4, 1.5, 0.4, "dwood", ns)
	VW.box(g, "SignPost", -50, 203, -28, 0.5, 4, 0.5, "dwood", ns)
	VW.box(g, "SignBoard", -50, 204.5, -28, 4, 2, 0.4, "plank", ns)
	VW.cam(g, "Garden", -60, 214, -4, -60, 202, -28, 65)
end

-- ===== ShopStall + UpgradesStall =====
do
	local function npc(zone, name, x, zz, nm, role, torso, legs)
		VW.box(zone, name, x, 201.6, zz, 2, 0.2, 2, "#FFFFFF", { s = false, t = 1, q = false, tags = { "HubNpcSpot" },
			attrs = { NpcName = nm, Role = role, TorsoColor = Color3.fromHex(torso), LegsColor = Color3.fromHex(legs), Facing = Vector3.new(-1, 0, 0) } })
	end
	local z = VW.zone("ShopStall")
	VW.box(z, "ShopFloor", 60, 201.25, -14, 40, 0.5, 28, "plank")
	VW.box(z, "BackWall", 79, 208, -14, 2, 14, 28, "dwood")
	VW.box(z, "NorthWall", 60, 208, -27, 40, 14, 2, "dwood")
	VW.box(z, "SouthWall", 60, 208, -1, 40, 14, 2, "dwood")
	VW.box(z, "FrontPost_N", 41, 208, -26, 2, 14, 4, "dwood")
	VW.box(z, "FrontPost_S", 41, 208, -2, 2, 14, 4, "dwood")
	VW.box(z, "FrontHeader", 41, 212.5, -14, 2, 5, 20, "dwood")
	VW.box(z, "Roof_1", 60, 215.5, -14, 44, 1, 32, "#9E3B2C")
	VW.box(z, "Roof_2", 60, 216.5, -14, 36, 1, 24, "#9E3B2C")
	for i = 1, 14 do
		local c = (i % 2 == 1) and "#D8483A" or "#EFE3C8"
		local zc = -29 + 2 * i
		VW.box(z, "AwningA_" .. i, 40, 209.7, zc, 4, 0.5, 2, "#FFFFFF", { color = c, s = false })
		VW.box(z, "AwningB_" .. i, 36.5, 209, zc, 3, 0.5, 2, "#FFFFFF", { color = c, s = false })
	end
	VW.box(z, "Counter", 46, 203.5, -14, 3, 4, 20, "dwood")
	VW.box(z, "CounterTrim", 46, 205.7, -14, 3.4, 0.4, 20.4, "plank", ns)
	local gc = { "#C9462C", "#E8B13A", "#4EA3FF", "#3CCB6A" }
	for i = 1, 6 do VW.box(z, "CounterGoods_" .. i, 46, 206.4, -22 + (i - 1) * 3.2, 1.2, 1.2, 1.2, "#FFFFFF", { color = gc[i % 4 + 1], s = false }) end
	VW.box(z, "ShelfLow", 77.5, 204.5, -14, 1.5, 0.5, 20, "plank", ns)
	VW.box(z, "ShelfHigh", 77.5, 207.5, -14, 1.5, 0.5, 20, "plank", ns)
	for i = 1, 8 do
		VW.box(z, "ShelfGoodsLow_" .. i, 77.5, 205.5, -22 + (i - 1) * 2.4, 1.2, 1.4, 1.2, "#FFFFFF", { color = gc[i % 4 + 1], s = false })
		VW.box(z, "ShelfGoodsHigh_" .. i, 77.5, 208.5, -22 + (i - 1) * 2.4, 1.2, 1.4, 1.2, "#FFFFFF", { color = gc[(i + 2) % 4 + 1], s = false })
	end
	for i, zz in ipairs({ -22, -18, -6 }) do
		VW.box(z, "GoodsCrate_" .. i, 73, 202.5, zz, 2, 2, 2, "plank")
		VW.box(z, "GoodsCrateLid_" .. i, 73, 203.65, zz, 2.2, 0.3, 2.2, "dwood", ns)
	end
	npc(z, "NpcSpot", 50, -14, "Maple", "Shop", "#C8642D", "#6E4527")
	VW.anchor(z, "PromptAnchor", 44, 203, -14, "Shop", "Open Shop")
	VW.box(z, "LanternChain", 52, 213, -14, 0.5, 4, 0.5, "#3A3029", ns)
	VW.light(VW.box(z, "ShopLantern", 52, 210, -14, 2, 2, 2, "#FFC56B", { s = false, mat = N }), "#FFC56B", 16, 1.2)
	VW.sign(VW.box(z, "ShopSign", 39.5, 212.5, -14, 1, 3, 14, "#7A4FD0", ns), Enum.NormalId.Left, "SHOP", 90)
	VW.cam(z, "ShopStall", 20, 214, -14, 58, 204, -14, 70)
	local u = VW.zone("UpgradesStall")
	VW.box(u, "UpgradesFloor", 60, 201.25, 24, 40, 0.5, 32, "dstone")
	VW.box(u, "BackWall", 79, 208, 24, 2, 14, 32, "dstone")
	VW.box(u, "NorthWall", 60, 208, 9, 40, 14, 2, "dstone")
	VW.box(u, "SouthWall", 60, 208, 39, 40, 14, 2, "dstone")
	VW.box(u, "FrontPost_N", 41, 208, 11, 2, 14, 2, "dstone")
	VW.box(u, "FrontPost_S", 41, 208, 37, 2, 14, 2, "dstone")
	VW.box(u, "FrontHeader", 41, 212.5, 24, 2, 5, 24, "dstone")
	VW.box(u, "Roof_1", 60, 215.5, 24, 44, 1, 36, "#9E3B2C")
	VW.box(u, "Roof_2", 60, 216.5, 24, 36, 1, 28, "#9E3B2C")
	for i = 1, 12 do VW.box(u, "Awning_" .. i, 38.5, 209.5, 11 + 2 * i, 5, 0.5, 2, "#FFFFFF", { color = (i % 2 == 1) and "#D8483A" or "#EFE3C8", s = false }) end
	VW.box(u, "Counter", 46, 203.5, 24, 3, 4, 24, "dwood")
	VW.box(u, "CounterTrim", 46, 205.7, 24, 3.4, 0.4, 24.4, "dstone", ns)
	local an = Instance.new("Model"); an.Name = "Anvil"; an.Parent = u
	VW.box(u, "AnvilBase", 46, 206.3, 28, 1.2, 1, 1.5, "#3A3A42", { parent = an, s = false })
	VW.box(u, "AnvilTop", 46, 207.1, 28, 1.6, 0.7, 3, "#5E5E66", { parent = an, s = false })
	VW.box(u, "AnvilHorn", 46, 207.1, 30, 0.8, 0.5, 1.2, "#5E5E66", { parent = an, s = false })
	local fg = Instance.new("Model"); fg.Name = "Forge"; fg.Parent = u
	VW.box(u, "ForgeBase", 70, 202.5, 24, 8, 2, 8, "dstone", { parent = fg })
	local coals = VW.box(u, "Coals", 70, 204, 24, 5, 1, 5, "#FF7A2E", { parent = fg, s = false, mat = N })
	VW.light(coals, "#FF7A2E", 14, 2)
	VW.box(u, "RimN", 70, 204.75, 20.5, 8, 1.5, 1, "dstone", { parent = fg })
	VW.box(u, "RimS", 70, 204.75, 27.5, 8, 1.5, 1, "dstone", { parent = fg })
	VW.box(u, "RimW", 66.5, 204.75, 24, 1, 1.5, 6, "dstone", { parent = fg })
	VW.box(u, "RimE", 73.5, 204.75, 24, 1, 1.5, 6, "dstone", { parent = fg })
	VW.box(u, "Chimney", 76, 210, 24, 3, 17, 3, "dstone", { parent = fg })
	VW.sign(VW.box(u, "UpgradesSign", 39.5, 212.5, 24, 1, 3, 14, "#D8483A", ns), Enum.NormalId.Left, "UPGRADES", 90)
	VW.box(u, "IngotA", 38.9, 215.2, 24, 0.4, 1.2, 3, "#FFC83D", ns)
	VW.box(u, "IngotB", 38.9, 216.2, 24, 0.4, 1, 2, "#FFE08A", ns)
	npc(u, "NpcSpot", 50, 24, "Bram", "Upgrades", "#5E5E66", "#3A3029")
	VW.anchor(u, "PromptAnchor", 44, 203, 24, "Upgrades", "Open Upgrades")
	VW.cam(u, "UpgradesStall", 20, 214, 24, 58, 204, 24, 70)
end

-- ===== LockerBooth + CrateStage =====
do
	local z = VW.zone("LockerBooth")
	VW.box(z, "LockerFloor", -56, 201.25, 56, 32, 0.5, 32, "dwood")
	VW.box(z, "WestWall", -71.5, 208, 56, 1, 14, 32, "cream")
	VW.box(z, "NorthWall", -56, 208, 40.5, 32, 14, 1, "cream")
	VW.box(z, "SouthWall", -56, 208, 71.5, 32, 14, 1, "cream")
	VW.box(z, "EastWall_North", -40.5, 208, 42, 1, 14, 4, "cream")
	VW.box(z, "EastWall_South", -40.5, 208, 66, 1, 14, 12, "cream")
	VW.box(z, "EastHeader", -40.5, 212.5, 52, 1, 5, 16, "cream")
	VW.box(z, "Roof_1", -56, 215.5, 56, 36, 1, 36, "#9E3B2C")
	VW.box(z, "Roof_2", -56, 216.5, 56, 28, 1, 28, "#9E3B2C")
	VW.box(z, "Mirror", -70.75, 206, 56, 0.5, 8, 6, "#BFE3F0", { s = false, mat = Enum.Material.Glass, color = "#BFE3F0" })
	VW.box(z, "MirrorFrameTop", -70.75, 210.25, 56, 0.6, 0.5, 7, "plank", ns)
	VW.box(z, "MirrorFrameBottom", -70.75, 201.75, 56, 0.6, 0.5, 7, "plank", ns)
	VW.box(z, "MirrorFrameN", -70.75, 206, 52.75, 0.6, 8, 0.5, "plank", ns)
	VW.box(z, "MirrorFrameS", -70.75, 206, 59.25, 0.6, 8, 0.5, "plank", ns)
	VW.box(z, "FittingRug", -66, 201.55, 56, 6, 0.1, 6, "#F0A020", ns)
	VW.box(z, "RackPostW", -67, 205.5, 41.5, 1, 8, 1, "dwood", ns)
	VW.box(z, "RackPostE", -49, 205.5, 41.5, 1, 8, 1, "dwood", ns)
	VW.box(z, "RackBar", -58, 208.5, 41.5, 19, 1, 1, "plank", ns)
	local cc = { "#C9462C", "#E07A2E", "#5E5E66", "#3CCB6A", "#FF7A2E", "#B26CFF" }
	for i = 1, 6 do VW.box(z, "RackCape_" .. i, -64 + (i - 1) * 3, 206, 42.2, 2, 4, 0.3, "#FFFFFF", { color = cc[i], s = false }) end
	VW.box(z, "NpcSpot", -48, 201.6, 64, 2, 0.2, 2, "#FFFFFF", { s = false, t = 1, q = false, tags = { "HubNpcSpot" },
		attrs = { NpcName = "Juniper", Role = "Locker", TorsoColor = Color3.fromHex("#F0A020"), LegsColor = Color3.fromHex("#3A3A52"), Facing = Vector3.new(1, 0, 0) } })
	VW.anchor(z, "PromptAnchor", -44, 203, 52, "Locker", "Open Locker")
	VW.box(z, "LanternChain", -56, 213.5, 56, 0.5, 4, 0.5, "#3A3029", ns)
	VW.light(VW.box(z, "LockerLantern", -56, 211, 56, 2, 2, 2, "#FFC56B", { s = false, mat = N }), "#FFC56B", 14, 1.2)
	VW.sign(VW.box(z, "LockerSign", -39.5, 212.5, 52, 1, 3, 14, "#F0A020", ns), Enum.NormalId.Right, "LOCKER", 90)
	VW.cam(z, "LockerBooth", -20, 214, 56, -58, 205, 56, 70)
	local c = VW.zone("CrateStage")
	VW.box(c, "CrateFloor", 56, 201.25, 56, 32, 0.5, 32, "dstone")
	VW.box(c, "Stage", 58, 202.5, 58, 24, 2, 12, "plank")
	VW.box(c, "StageStep", 45, 202, 58, 2, 1, 8, "plank")
	VW.box(c, "StageTrimFront", 58, 203.7, 52.2, 24, 0.4, 0.4, "dwood", ns)
	VW.box(c, "FloorInlayN", 56, 201.55, 41.5, 30, 0.1, 1, "#1F9E8F", ns)
	VW.box(c, "FloorInlayS", 56, 201.55, 70.5, 30, 0.1, 1, "#1F9E8F", ns)
	VW.box(c, "FloorInlayW", 41.5, 201.55, 56, 1, 0.1, 28, "#1F9E8F", ns)
	VW.box(c, "FloorInlayE", 70.5, 201.55, 56, 1, 0.1, 28, "#1F9E8F", ns)
	local function crate(id, x, body, lid, glowHex, range)
		local m = Instance.new("Model"); m.Name = "CrateDisplay_" .. id; m:SetAttribute("CrateId", id); m.Parent = c
		CS:AddTag(m, "CrateDisplay")
		VW.box(c, "Body", x, 205.1, 60, 4, 3.2, 4, "#FFFFFF", { parent = m, s = false, color = body })
		VW.box(c, "Lid", x, 207.1, 60, 4.2, 0.8, 4.2, "#FFFFFF", { parent = m, s = false, color = lid })
		VW.box(c, "BandL", x - 1.2, 205.3, 60, 0.6, 3.4, 4.2, "#FFFFFF", { parent = m, s = false, color = lid })
		VW.box(c, "BandR", x + 1.2, 205.3, 60, 0.6, 3.4, 4.2, "#FFFFFF", { parent = m, s = false, color = lid })
		VW.box(c, "Lock", x, 205.6, 57.85, 0.9, 0.9, 0.3, "#FFC83D", { parent = m, s = false })
		local g = VW.box(c, "Glow", x, 207.8, 60, 1.2, 0.5, 1.2, "#FFFFFF", { parent = m, s = false, mat = N, color = glowHex })
		VW.light(g, glowHex, range, 1.2)
		return m
	end
	crate("Wood", 54, "#A8743F", "#6E4527", "#FFC56B", 10)
	local gem = crate("Gem", 62, "#3CCB6A", "#1E7A44", "#3CCB6A", 12)
	VW.box(c, "GemCrystalA", 61, 208.6, 60, 0.8, 1.2, 0.8, "#FFFFFF", { parent = gem, s = false, mat = N, color = "#7CF0A8" })
	VW.box(c, "GemCrystalB", 63, 208.4, 60, 0.8, 0.9, 0.8, "#FFFFFF", { parent = gem, s = false, mat = N, color = "#7CF0A8" })
	VW.box(c, "Beam", 58, 219, 60, 2, 30, 2, "#FFE08A", { s = false, t = 1, q = false, mat = N })
	VW.anchor(c, "PromptAnchor", 44, 203, 52, "Crates", "Open Crates")
	VW.box(c, "SignPostW", 49, 207.5, 67.5, 1.5, 12, 1.5, "dwood")
	VW.box(c, "SignPostE", 67, 207.5, 67.5, 1.5, 12, 1.5, "dwood")
	VW.sign(VW.box(c, "CrateSign", 58, 212.5, 67.5, 20, 3, 1, "#1F9E8F", ns), Enum.NormalId.Front, "CRATES", 90)
	for i, p in ipairs({ { 42, 70 }, { 70, 70 }, { 70, 42 }, { 42, 42 } }) do VW.lamp(c, "CrateLamp_" .. i, p[1], p[2]) end
	VW.cam(c, "CrateStage", 30, 218, 36, 58, 205, 60, 70)
end
return "chunk B done"
