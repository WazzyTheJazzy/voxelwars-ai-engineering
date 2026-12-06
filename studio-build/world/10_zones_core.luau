-- VoxelWars hub replay chunk A (execute_luau, Edit; run 00_lib.luau first). Idempotent: VW.box returns existing names.
-- Zones: HubIsland, SpawnPad, Spine, Walkways, HubWaypoints, Plaza, ArenaPortal, LeaderboardRow. Run each block as its own call.
assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704)
local VW = _G.VW
local ns = { s = false }

-- ===== HubIsland =====
do
	local z = VW.zone("HubIsland")
	local g = VW.box(z, "GrassTop", 0, 200, 0, 160, 2, 144, "grass")
	VW.box(z, "Dirt", 0, 196, 0, 152, 6, 136, "dirt")
	VW.box(z, "Stone1", 0, 189, 0, 128, 8, 112, "stone")
	VW.box(z, "Stone2", 0, 181, 0, 88, 8, 80, "dstone")
	VW.box(z, "Stone3", 0, 173, 0, 48, 8, 40, "stone")
	local inv = { s = true, q = false, t = 1 }
	VW.box(z, "EdgeWall_N", 0, 221, -72.5, 162, 40, 1, "#FFFFFF", inv)
	VW.box(z, "EdgeWall_S", 0, 221, 72.5, 162, 40, 1, "#FFFFFF", inv)
	VW.box(z, "EdgeWall_E", 80.5, 221, 0, 1, 40, 146, "#FFFFFF", inv)
	VW.box(z, "EdgeWall_W", -80.5, 221, 0, 1, 40, 146, "#FFFFFF", inv)
	local knobs = { {-84,194,-40,8,6,12}, {-84,190,10,8,6,14}, {-84,194,50,8,6,12}, {84,194,-50,8,6,12}, {84,190,0,8,6,14}, {84,194,45,8,6,12},
		{-40,194,-76,12,6,8}, {30,190,-76,14,6,8}, {-20,194,76,12,6,8}, {40,190,76,14,6,8}, {-60,186,-76,10,8,8}, {60,186,76,10,8,8} }
	for i, k in ipairs(knobs) do VW.box(z, "EdgeKnob_" .. i, k[1], k[2], k[3], k[4], k[5], k[6], (i % 3 == 0) and "stone" or "dirt") end
	local rocks = { {-30,163,-20,10,10,10}, {20,160,15,12,16,12}, {0,156,0,14,22,14}, {-12,164,14,8,10,8}, {14,164,-18,8,10,8}, {30,166,-8,6,8,6}, {-26,166,12,6,8,6}, {0,150,-6,6,10,6} }
	for i, k in ipairs(rocks) do VW.box(z, "HangingRock_" .. i, k[1], k[2], k[3], k[4], k[5], k[6], (i % 2 == 0) and "dstone" or "stone") end
	if not g:FindFirstChild("GrassTopTexture") then
		local bf = game.ReplicatedStorage:FindFirstChild("Assets") and game.ReplicatedStorage.Assets:FindFirstChild("BlockFaces")
		local tpl = bf and bf:FindFirstChild("GrassTop")
		local tex = tpl and tpl:Clone() or Instance.new("Texture")
		tex.Name = "GrassTopTexture"
		if not tpl then tex.Texture = "rbxassetid://106285225281708"; tex.StudsPerTileU = 3; tex.StudsPerTileV = 3 end
		tex.Face = Enum.NormalId.Top
		tex.Color3 = Color3.fromHex("#B8D27A")
		tex.Parent = g
	end
	VW.cam(z, "HubIsland", 0, 260, 150, 0, 201, 0, 70)
end

-- ===== SpawnPad + Spine + Walkways + HubWaypoints =====
do
	local z = VW.zone("SpawnPad")
	VW.box(z, "PadFloor", 0, 201.25, 52, 32, 0.5, 24, "stone")
	VW.box(z, "GoldTile", 0, 201.6, 56, 6, 0.2, 6, "#FFC83D", ns)
	for i, v in ipairs({ { 0, 52.5, 8, 1 }, { 0, 59.5, 8, 1 } }) do VW.box(z, "TileRingNS_" .. i, v[1], 201.55, v[2], v[3], 0.1, v[4], "trim", ns) end
	for i, sx in ipairs({ -3.5, 3.5 }) do VW.box(z, "TileRingEW_" .. i, sx, 201.55, 56, 1, 0.1, 6, "trim", ns) end
	VW.box(z, "EdgeInlayN", 0, 201.55, 41.5, 30, 0.1, 1, "trim", ns)
	VW.box(z, "EdgeInlayS", 0, 201.55, 62.5, 30, 0.1, 1, "trim", ns)
	VW.box(z, "EdgeInlayW", -14.5, 201.55, 52, 1, 0.1, 20, "trim", ns)
	VW.box(z, "EdgeInlayE", 14.5, 201.55, 52, 1, 0.1, 20, "trim", ns)
	for i, dz in ipairs({ 50, 46.5, 43 }) do VW.box(z, "ArrowDash_" .. i, 0, 201.55, dz, 1.5, 0.1, 2, "#FFC83D", ns) end
	for i, p in ipairs({ { -14, 43 }, { 14, 43 }, { -14, 61 }, { 14, 61 } }) do VW.lamp(z, "PadLamp_" .. i, p[1], p[2]) end
	if not z:FindFirstChild("SpawnLocation") then
		local s = Instance.new("SpawnLocation")
		s.Name = "SpawnLocation"; s.Size = Vector3.new(6, 0.2, 6); s.CFrame = CFrame.new(0, 201.6, 56)
		s.Anchored = true; s.CanCollide = false; s.Transparency = 1; s.Neutral = true; s.Duration = 0
		s.AllowTeamChangeOnTouch = false
		s.TopSurface = Enum.SurfaceType.Smooth; s.BottomSurface = Enum.SurfaceType.Smooth
		s.Parent = z
	end
	VW.cam(z, "SpawnPad", 0, 214, 71, 0, 203, 30, 70)
	local sp = VW.zone("Spine")
	VW.box(sp, "SpineFloor", 0, 201.25, -28, 8, 0.5, 40, "cobble")
	VW.box(sp, "SpineEdgeW", -3.5, 201.55, -28, 1, 0.1, 40, "trim", ns)
	VW.box(sp, "SpineEdgeE", 3.5, 201.55, -28, 1, 0.1, 40, "trim", ns)
	VW.lamp(sp, "SpineLamp_W", -6, -28)
	VW.lamp(sp, "SpineLamp_E", 6, -28)
	VW.cam(sp, "Spine", 0, 214, -2, 0, 203, -50, 70)
	local w = VW.zone("Walkways")
	VW.box(w, "West", -32, 201.25, 8, 16, 0.5, 8, "cobble")
	VW.box(w, "East", 32, 201.25, -6, 16, 0.5, 84, "cobble")
	VW.box(w, "SouthWest", -28, 201.25, 52, 24, 0.5, 8, "cobble")
	VW.box(w, "SouthEast", 28, 201.25, 52, 24, 0.5, 8, "cobble")
	VW.box(w, "WestEdgeN", -32, 201.55, 4.5, 16, 0.1, 1, "trim", ns)
	VW.box(w, "WestEdgeS", -32, 201.55, 11.5, 16, 0.1, 1, "trim", ns)
	VW.box(w, "EastEdgeW", 24.5, 201.55, -6, 1, 0.1, 84, "trim", ns)
	VW.box(w, "EastEdgeE", 39.5, 201.55, -6, 1, 0.1, 84, "trim", ns)
	VW.box(w, "SWEdgeN", -28, 201.55, 48.5, 24, 0.1, 1, "trim", ns)
	VW.box(w, "SWEdgeS", -28, 201.55, 55.5, 24, 0.1, 1, "trim", ns)
	VW.box(w, "SEEdgeN", 28, 201.55, 48.5, 24, 0.1, 1, "trim", ns)
	VW.box(w, "SEEdgeS", 28, 201.55, 55.5, 24, 0.1, 1, "trim", ns)
	for i, zz in ipairs({ 28, 12, -4, -20, -36 }) do VW.lamp(w, "EastLamp_" .. i, 26, zz) end
	VW.lamp(w, "WestLamp", -32, 3)
	VW.lamp(w, "SouthWestLamp", -28, 47)
	VW.lamp(w, "SouthEastLamp", 28, 47)
	VW.cam(w, "Walkways", 56, 218, -6, 32, 203, -6, 70)
	local wp = VW.zone("HubWaypoints")
	local pts = { {0,36}, {-12,24}, {12,24}, {-12,0}, {12,0}, {0,-20}, {-32,8}, {32,-20}, {32,24}, {-28,52}, {28,52}, {0,-40} }
	for i, p in ipairs(pts) do
		VW.box(wp, string.format("Waypoint_%02d", i), p[1], 202, p[2], 1, 1, 1, "#FFFFFF", { s = false, q = false, t = 1, tags = { "HubWaypoint" } })
	end
end

-- ===== Plaza + ArenaPortal =====
do
	local z = VW.zone("Plaza")
	VW.box(z, "PlazaFloor", 0, 201.25, 16, 48, 0.5, 48, "cobble")
	VW.box(z, "RingW", -22.5, 201.55, 16, 1, 0.1, 45, "trim", ns)
	VW.box(z, "RingE", 22.5, 201.55, 16, 1, 0.1, 45, "trim", ns)
	VW.box(z, "RingN", 0, 201.55, -6.5, 44, 0.1, 1, "trim", ns)
	VW.box(z, "RingS", 0, 201.55, 38.5, 44, 0.1, 1, "trim", ns)
	VW.box(z, "PortalPath", 0, 201.55, 31, 6, 0.1, 16, "dstone", ns)
	for i, p in ipairs({ { -17, -1 }, { 17, -1 }, { -17, 33 }, { 17, 33 } }) do VW.box(z, "CornerTile_" .. i, p[1], 201.55, p[2], 6, 0.1, 6, "dstone", ns) end
	for i, p in ipairs({ { -12, 30 }, { 12, 30 }, { -12, 6 }, { 12, 6 } }) do
		local x, zz = p[1], p[2]
		local back = (i <= 2) and 0.75 or -0.75
		VW.box(z, "BenchSeat_" .. i, x, 202.25, zz, 4, 0.5, 1.5, "dwood", ns)
		VW.box(z, "BenchBack_" .. i, x, 203.25, zz + back, 4, 1.5, 0.4, "dwood", ns)
		VW.box(z, "BenchLegL_" .. i, x - 1.5, 201.75, zz, 0.5, 0.75, 1.2, "#3A3029", ns)
		VW.box(z, "BenchLegR_" .. i, x + 1.5, 201.75, zz, 0.5, 0.75, 1.2, "#3A3029", ns)
	end
	for i, p in ipairs({ { -18, 36 }, { 18, 36 }, { -18, -4 }, { 18, -4 }, { -6, 4 }, { 6, 4 } }) do
		VW.box(z, "Pumpkin_" .. i, p[1], 202.3, p[2], 2, 1.6, 2, "#E07A2E", ns)
		VW.box(z, "PumpkinStem_" .. i, p[1], 203.3, p[2], 0.5, 0.5, 0.5, "#4A6B2A", ns)
	end
	for i, p in ipairs({ { -20, -4 }, { 20, -4 }, { -20, 36 }, { 20, 36 } }) do VW.lamp(z, "PlazaLamp_" .. i, p[1], p[2]) end
	VW.cam(z, "Plaza", 0, 232, 58, 0, 204, 14, 70)
	local a = VW.zone("ArenaPortal")
	local arch, dk = "#7A4FD0", "#5E3AA8"
	for _, side in ipairs({ { "L", -6.5 }, { "R", 6.5 } }) do
		for c = 1, 7 do
			VW.box(a, "Pillar" .. side[1] .. "_Course" .. c, side[2], 201.5 + 2 * (c - 1) + 1, 16, 3, 2, 4, "#FFFFFF", { color = (c % 2 == 0) and dk or arch })
		end
		VW.box(a, "Plinth" .. side[1], side[2] * 1.115, 202, 16, 4.5, 1, 6, "dstone")
		for r = 1, 3 do VW.box(a, "Rune" .. side[1] .. r, side[2], 203.5 + 3.5 * r, 18.1, 1, 1, 0.2, "#B26CFF", { s = false, mat = Enum.Material.Neon }) end
		VW.box(a, "Crystal" .. side[1], side[2], 222.5, 16, 2, 2, 2, "#B26CFF", { s = false, mat = Enum.Material.Neon })
	end
	for c = 1, 3 do VW.box(a, "Lintel_Course" .. c, 0, 215.5 + 2 * (c - 1) + 1, 16, 16, 2, 4, "#FFFFFF", { color = (c % 2 == 1) and arch or dk }) end
	VW.box(a, "KeystoneCrystal", 0, 223.5, 16, 4, 3, 2, "#B26CFF", { s = false, mat = Enum.Material.Neon })
	VW.box(a, "StepUpper", 0, 202, 19, 20, 1, 2, "dstone")
	VW.box(a, "StepLower", 0, 201.75, 21, 24, 0.5, 2, "dstone")
	local face = VW.box(a, "PortalFace", 0, 209, 16, 10, 14, 0.5, "#B26CFF", { s = false, mat = Enum.Material.Neon, q = false })
	VW.light(face, "#B26CFF", 18, 2)
	VW.anchor(a, "PromptAnchor", 0, 203, 20, "Portal", "Open Arena Portal")
	VW.cam(a, "ArenaPortal", 0, 214, 48, 0, 209, 16, 65)
end
-- ===== LeaderboardRow ===== (see 11_zones_buildings.luau for the rest; the row is below)
do
	local CS = game:GetService("CollectionService")
	local z = VW.zone("LeaderboardRow")
	VW.box(z, "RowFloor", 0, 201.25, -60, 80, 0.5, 24, "dstone")
	local boards = { { "TopKills", -24, "TOP KILLS" }, { "BestStreak", 0, "BEST STREAK" }, { "FastestWin", 24, "FASTEST DUELS WIN" } }
	for _, b in ipairs(boards) do
		local id, x, title = b[1], b[2], b[3]
		local m = z:FindFirstChild("Board_" .. id)
		if not m then
			m = Instance.new("Model"); m.Name = "Board_" .. id; m:SetAttribute("Board", id); m.Parent = z
			CS:AddTag(m, "LeaderboardBoard")
		end
		local o = function(extra) extra = extra or {}; extra.parent = m; return extra end
		VW.box(z, "Screen", x, 213, -68, 18, 16, 1, "#2A2A33", o())
		VW.box(z, "Backing", x, 213, -69, 20, 18, 1, "dwood", o())
		VW.box(z, "FrameTop", x, 221.5, -68, 20, 1, 1, "dwood", o())
		VW.box(z, "FrameBottom", x, 204.5, -68, 20, 1, 1, "dwood", o())
		VW.box(z, "FrameLeft", x - 9.5, 213, -68, 1, 16, 1, "dwood", o())
		VW.box(z, "FrameRight", x + 9.5, 213, -68, 1, 16, 1, "dwood", o())
		local band = VW.box(z, "TitleBand", x, 223.5, -68, 20, 3, 1, "#D8483A", o())
		VW.sign(band, Enum.NormalId.Front, title, 90)
		VW.box(z, "PostL", x - 7, 203.25, -68, 1.5, 3.5, 1.5, "dwood", o())
		VW.box(z, "PostR", x + 7, 203.25, -68, 1.5, 3.5, 1.5, "dwood", o())
		VW.box(z, "Podium_" .. id, x, 203, -56, 8, 3, 8, "#FFC83D", o())
		VW.box(z, "PodiumBase", x, 201.55, -56.5, 10, 0.1, 9, "stone", o(ns))
		VW.box(z, "Plate", x, 202.5, -51.9, 6, 1.5, 0.5, "#2A2A33", o())
		VW.box(z, "StatueSlot", x, 205, -56, 1, 1, 1, "#FFFFFF", o({ s = false, t = 1, q = false, tags = { "LeaderboardStatueSlot" }, attrs = { Board = id } }))
	end
	for i, x in ipairs({ -12, 12, 36 }) do VW.lamp(z, "BoardLamp_" .. i, x, -52) end
	VW.cam(z, "LeaderboardRow", 0, 222, -14, 0, 208, -66, 70)
end
return "chunk A done"
