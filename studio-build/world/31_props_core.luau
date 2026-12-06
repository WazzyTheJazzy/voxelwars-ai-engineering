-- W1 props: HubIsland, SpawnPad, Spine, Walkways, Plaza, ArenaPortal, LeaderboardRow (needs 00_lib + 30_detail_lib).
assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704)
local VW = _G.VW
local D = VW.D

do -- HubIsland: hanging roots, stepped dirt skirts under the grass lip, 2-layer grass tufts on the rim
	local z = VW.begin("HubIsland")
	local k = 0
	for _, sz in ipairs({ -1, 1 }) do
		for i = 0, 12 do
			k += 1
			local h = 2 + (k % 3)
			D(z, "RootVoxel_" .. k, -72 + 12 * i + (k % 2) * 2, 193 - h / 2, sz * 67.5, 1, h, 1, "dirt")
		end
	end
	for _, sx in ipairs({ -1, 1 }) do
		D(z, "SkirtStepA_" .. sx, sx * 77.25, 198.75, 0, 1.5, 0.5, 144, "dirt")
		D(z, "SkirtStepB_" .. sx, sx * 76.5, 198.25, 0, 1.0, 0.5, 136, "dirt")
	end
	for _, sz in ipairs({ -1, 1 }) do
		D(z, "SkirtStepA_Z" .. sz, 0, 198.75, sz * 71.25, 160, 0.5, 1.5, "dirt")
		D(z, "SkirtStepB_Z" .. sz, 0, 198.25, sz * 69.5, 152, 0.5, 1.0, "dirt")
	end
	local t = 0
	local function tuft(x, zz)
		t += 1
		D(z, "TuftBase_" .. t, x, 201.25, zz, 1, 0.5, 1, "grass")
		D(z, "TuftTop_" .. t, x + 0.25, 201.75, zz - 0.25, 0.5, 0.5, 0.5, "grass")
	end
	for _, zz in ipairs({ -60, -36, -12, 12, 36, 60 }) do tuft(-79.5, zz); tuft(79.5, zz) end
	for _, xx in ipairs({ -60, -36, -12, 12, 36, 60 }) do tuft(xx, -71.5); tuft(xx, 71.5) end
end

do -- SpawnPad: trim ring, corner caps, lantern cages, gold tile bevel
	local z = VW.begin("SpawnPad")
	D(z, "PadTrimN", 0, 201.7, 40.25, 32, 0.5, 0.5, "trim")
	D(z, "PadTrimS", 0, 201.7, 63.75, 32, 0.5, 0.5, "trim")
	D(z, "PadTrimW", -15.75, 201.7, 52, 0.5, 0.5, 23, "trim")
	D(z, "PadTrimE", 15.75, 201.7, 52, 0.5, 0.5, 23, "trim")
	for _, sx in ipairs({ -1, 1 }) do
		for _, zz in ipairs({ 40.5, 63.5 }) do D(z, "PadCorner_" .. sx .. "_" .. zz, sx * 15.5, 201.85, zz, 1, 0.8, 1, "dstone") end
	end
	for i, p in ipairs({ { -14, 43 }, { 14, 43 }, { -14, 61 }, { 14, 61 } }) do
		D(z, "LampBase_" .. i, p[1], 201.75, p[2], 1.6, 0.6, 1.6, "dstone")
		for c, o in ipairs({ { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } }) do
			D(z, "LanternCage_" .. i .. "_" .. c, p[1] + o[1] * 0.85, 206.2, p[2] + o[2] * 0.85, 0.3, 1.5, 0.3, "#3A2A22")
		end
	end
	D(z, "GoldBevelN", 0, 201.6, 52.75, 6.5, 0.2, 0.5, "#B8923A")
	D(z, "GoldBevelS", 0, 201.6, 59.25, 6.5, 0.2, 0.5, "#B8923A")
	D(z, "GoldBevelW", -3.25, 201.6, 56, 0.5, 0.2, 6, "#B8923A")
	D(z, "GoldBevelE", 3.25, 201.6, 56, 0.5, 0.2, 6, "#B8923A")
end

do -- Spine: curbs, curb posts, lamp bases, end blocks
	local z = VW.begin("Spine")
	D(z, "SpineCurbW", -3.75, 201.7, -28, 0.5, 0.5, 40, "trim")
	D(z, "SpineCurbE", 3.75, 201.7, -28, 0.5, 0.5, 40, "trim")
	for i = 0, 5 do
		D(z, "SpineCurbPostW_" .. i, -3.5, 201.85, -48 + 8 * i + 0.5, 1, 0.8, 1, "cobble")
		D(z, "SpineCurbPostE_" .. i, 3.5, 201.85, -48 + 8 * i + 0.5, 1, 0.8, 1, "cobble")
	end
	D(z, "SpineLampBaseW", -6, 201.75, -28, 1.6, 0.6, 1.6, "dstone")
	D(z, "SpineLampBaseE", 6, 201.75, -28, 1.6, 0.6, 1.6, "dstone")
	for _, sx in ipairs({ -1, 1 }) do
		D(z, "SpineEndN_" .. sx, sx * 3.25, 201.95, -47.75, 1.5, 1, 1.5, "stone")
		D(z, "SpineEndS_" .. sx, sx * 3.25, 201.95, -8.25, 1.5, 1, 1.5, "stone")
	end
end

do -- Walkways: edge curbs, curb posts, lamp bases
	local z = VW.begin("Walkways")
	local n = 0
	local function run(name, alongX, c, lo, hi, step, offA, offB)
		-- two edge strips and posts along a rectangle whose long axis is X (alongX) or Z
		for si, off in ipairs({ offA, offB }) do
			local len = hi - lo
			local mid = (lo + hi) / 2
			if alongX then D(z, name .. "_Curb" .. si, mid, 201.7, off, len, 0.5, 0.5, "trim")
			else D(z, name .. "_Curb" .. si, off, 201.7, mid, 0.5, 0.5, len, "trim") end
			local p = lo + 0.5
			while p <= hi - 0.4 do
				n += 1
				if alongX then D(z, "CurbPost_" .. n, p, 201.85, off, 1, 0.8, 1, "cobble")
				else D(z, "CurbPost_" .. n, off, 201.85, p, 1, 0.8, 1, "cobble") end
				p += step
			end
		end
	end
	run("East", false, 32, -48, 36, 12, 24.25, 39.75)
	run("West", true, -32, -40, -24, 8, 4.25, 11.75)
	run("SouthWest", true, -28, -40, -16, 12, 48.25, 55.75)
	run("SouthEast", true, 28, 16, 40, 12, 48.25, 55.75)
	for i, p in ipairs({ { 26, 28 }, { 26, 12 }, { 26, -4 }, { 26, -20 }, { 26, -36 }, { -32, 3 }, { 28, 47 }, { -28, 47 } }) do
		D(z, "WalkLampBase_" .. i, p[1], 201.75, p[2], 1.6, 0.6, 1.6, "dstone")
	end
end

do -- Plaza: benches (arms, rails, posts), lamp cages, pumpkin leaves and ridges, floor bevel
	local z = VW.begin("Plaza")
	for i, b in ipairs({ { -12, 30, 1 }, { 12, 30, 1 }, { -12, 6, -1 }, { 12, 6, -1 } }) do
		local bx, bz, d = b[1], b[2], b[3]
		for _, s in ipairs({ -1, 1 }) do
			D(z, "BenchArm_" .. i .. "_" .. s, bx + s * 2.2, 202.95, bz, 0.4, 0.8, 1.5, "dwood")
			D(z, "BenchBackPost_" .. i .. "_" .. s, bx + s * 1.8, 203.3, bz + d * 0.8, 0.4, 1.5, 0.4, "dwood")
		end
		D(z, "BenchTopRail_" .. i, bx, 204.2, bz + d * 0.8, 4.4, 0.3, 0.5, "dwood")
		D(z, "BenchCenterLeg_" .. i, bx, 201.8, bz, 0.5, 0.8, 1.2, "dwood")
	end
	for i, p in ipairs({ { -20, -4 }, { 20, -4 }, { -20, 36 }, { 20, 36 } }) do
		D(z, "PlazaLampBase_" .. i, p[1], 201.75, p[2], 1.6, 0.6, 1.6, "dstone")
		for c, o in ipairs({ { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } }) do
			D(z, "PlazaLanternCage_" .. i .. "_" .. c, p[1] + o[1] * 0.85, 206.3, p[2] + o[2] * 0.85, 0.3, 1.5, 0.3, "#3A2A22")
		end
		D(z, "PlazaLampFinial_" .. i, p[1], 207.8, p[2], 0.5, 0.5, 0.5, "#9E3B2C")
	end
	for i, p in ipairs({ { -18, 36 }, { 18, 36 }, { -18, -4 }, { 18, -4 }, { -6, 4 }, { 6, 4 } }) do
		D(z, "PumpkinLeafA_" .. i, p[1] + 0.55, 203.35, p[2], 0.8, 0.2, 0.5, "#4A6B2A")
		D(z, "PumpkinLeafB_" .. i, p[1] - 0.55, 203.35, p[2] + 0.2, 0.8, 0.2, 0.5, "#4A6B2A")
		D(z, "PumpkinRidgeA_" .. i, p[1] - 0.6, 202.3, p[2] - 1.05, 0.5, 1.4, 0.2, "#C9621F")
		D(z, "PumpkinRidgeB_" .. i, p[1] + 0.6, 202.3, p[2] - 1.05, 0.5, 1.4, 0.2, "#C9621F")
	end
	D(z, "FloorBevelN", 0, 201.8, -7.75, 48, 0.5, 0.5, "trim")
	D(z, "FloorBevelS", 0, 201.8, 39.75, 48, 0.5, 0.5, "trim")
	D(z, "FloorBevelW", -23.75, 201.8, 16, 0.5, 0.5, 47, "trim")
	D(z, "FloorBevelE", 23.75, 201.8, 16, 0.5, 0.5, 47, "trim")
	for _, sx in ipairs({ -1, 1 }) do
		D(z, "FloorCornerN_" .. sx, sx * 23.5, 201.95, -7.5, 1, 0.8, 1, "dstone")
		D(z, "FloorCornerS_" .. sx, sx * 23.5, 201.95, 39.5, 1, 0.8, 1, "dstone")
		D(z, "CornerStepN_" .. sx, sx * 17, 201.75, -1, 3, 0.2, 3, "cobble")
		D(z, "CornerStepS_" .. sx, sx * 17, 201.75, 33, 3, 0.2, 3, "cobble")
	end
end

do -- ArenaPortal: 3 stepped depth layers (rear, front A, front B), neon rune trim, bevelled base steps
	local z = VW.begin("ArenaPortal")
	local function layer(tag, zc, colW, colC, lintelW, lintelAlt)
		for _, s in ipairs({ -1, 1 }) do
			for i = 1, 7 do
				local alt = (i % 2 == 0) and 0.25 or -0.25
				D(z, tag .. "Col_" .. s .. "_" .. i, s * (colC + alt), 202.5 + 2 * (i - 1), zc, colW, 2, 1, "cobble")
			end
		end
		for j = 1, 3 do D(z, tag .. "Lintel_" .. j, 0, 214.5 + 2 * j, zc, lintelW - 2 * (j - 1), 2, 1, (j == 2) and "stone" or "cobble") end
	end
	layer("FrontA", 18.5, 3, 6.75, 17)
	layer("FrontB", 19.5, 2, 6.25, 13)
	layer("Rear", 13.5, 3, 6.75, 17)
	D(z, "RuneStripL", -4.85, 209, 18.2, 0.3, 13.6, 0.3, "#B26CFF", { mat = Enum.Material.Neon })
	D(z, "RuneStripR", 4.85, 209, 18.2, 0.3, 13.6, 0.3, "#B26CFF", { mat = Enum.Material.Neon })
	D(z, "RuneStripTop", 0, 215.85, 18.2, 9.7, 0.3, 0.3, "#B26CFF", { mat = Enum.Material.Neon })
	for i, x in ipairs({ -4, -2, 0, 2, 4 }) do D(z, "LintelRune_" .. i, x, 218.5, 20.05, 0.5, 0.5, 0.15, "#B26CFF", { mat = Enum.Material.Neon }) end
	for _, s in ipairs({ -1, 1 }) do
		for i, y in ipairs({ 205, 209, 213 }) do D(z, "ColRune_" .. s .. "_" .. i, s * 6.25, y, 20.05, 0.5, 0.5, 0.15, "#B26CFF", { mat = Enum.Material.Neon }) end
	end
	D(z, "BaseStep3", 0, 201.6, 23, 26, 0.3, 2, "trim")
	D(z, "BaseStep3CapL", -13.25, 201.8, 23, 1.5, 0.6, 2.5, "dstone")
	D(z, "BaseStep3CapR", 13.25, 201.8, 23, 1.5, 0.6, 2.5, "dstone")
	D(z, "UpperStepLip", 0, 202.6, 20.1, 20.4, 0.2, 0.4, "trim")
	D(z, "KeystoneFrameTop", 0, 225.2, 16, 5, 0.5, 2.5, "dstone")
	D(z, "KeystoneFrameL", -2.75, 223.5, 16, 0.5, 3, 2.5, "dstone")
	D(z, "KeystoneFrameR", 2.75, 223.5, 16, 0.5, 3, 2.5, "dstone")
	D(z, "CrystalCapL", -6.5, 221.3, 16, 2.6, 0.4, 2.6, "dstone")
	D(z, "CrystalCapR", 6.5, 221.3, 16, 2.6, 0.4, 2.6, "dstone")
	for _, s in ipairs({ -1, 1 }) do
		D(z, "PlinthCap_" .. s, s * 7.2, 202.6, 16, 4.9, 0.3, 6.4, "trim")
		D(z, "PillarSidePlate_" .. s, s * 8.4, 209, 16, 0.3, 14, 3.4, "dstone")
	end
end

do -- LeaderboardRow: frame corner blocks and inner bevel, side podium steps, caps, banners, floor trim
	local z = VW.begin("LeaderboardRow")
	local board = { { -24, "TopKills" }, { 0, "BestStreak" }, { 24, "FastestWin" } }
	for _, b in ipairs(board) do
		local x, id = b[1], b[2]
		for _, sx in ipairs({ -1, 1 }) do
			D(z, "FrameCornerLow_" .. id .. sx, x + sx * 10, 204.5, -67.4, 1.5, 1.5, 1.5, "trim")
			D(z, "FrameCornerHigh_" .. id .. sx, x + sx * 10, 221.5, -67.4, 1.5, 1.5, 1.5, "trim")
			D(z, "ScreenBevelSide_" .. id .. sx, x + sx * 8.8, 213, -67.4, 0.4, 15.2, 0.4, "#4A3A2A")
			for t, dx in ipairs({ 4.75, 6.25, 7.75 }) do
				local h = 2 - 0.5 * t
				D(z, "PodiumStep" .. t .. "_" .. id .. sx, x + sx * dx, 201.55 + h / 2, -56, 1.5, h, 6, (t == 2) and "cobble" or "trim")
			end
		end
		D(z, "ScreenBevelTop_" .. id, x, 220.7, -67.4, 18, 0.4, 0.4, "#4A3A2A")
		D(z, "ScreenBevelBottom_" .. id, x, 205.3, -67.4, 18, 0.4, 0.4, "#4A3A2A")
		D(z, "PodiumCap_" .. id, x, 204.65, -56, 8.6, 0.3, 8.6, "trim")
		D(z, "TitleCap_" .. id, x, 225.2, -68, 20.5, 0.4, 1.4, "dwood")
	end
	local banners = { { -36, "#C9462C" }, { -12, "#E07A2E" }, { 12, "#E8B13A" }, { 36, "#C9462C" } }
	for i, b in ipairs(banners) do
		D(z, "BannerBar_" .. i, b[1], 219.7, -67.5, 3, 0.4, 0.4, "dwood")
		D(z, "BannerCloth_" .. i, b[1], 216.2, -67.5, 2, 7, 0.3, b[2])
		D(z, "BannerTip_" .. i, b[1], 212.4, -67.5, 1.2, 0.8, 0.3, b[2])
		D(z, "BannerFinial_" .. i, b[1], 220.2, -67.5, 0.5, 0.5, 0.5, "#FFC83D")
	end
	D(z, "RowTrimS", 0, 201.8, -48.25, 80, 0.5, 0.5, "trim")
	D(z, "RowTrimN", 0, 201.8, -71.75, 80, 0.5, 0.5, "trim")
	D(z, "RowTrimW", -39.75, 201.8, -60, 0.5, 0.5, 23, "trim")
	D(z, "RowTrimE", 39.75, 201.8, -60, 0.5, 0.5, 23, "trim")
	for _, sx in ipairs({ -1, 1 }) do
		D(z, "RowCornerS_" .. sx, sx * 39.5, 201.95, -48.5, 1, 0.8, 1, "dstone")
		D(z, "RowCornerN_" .. sx, sx * 39.5, 201.95, -71.5, 1, 0.8, 1, "dstone")
	end
	for i, x in ipairs({ -12, 12, 36 }) do D(z, "BoardLampBase_" .. i, x, 201.75, -52, 1.6, 0.6, 1.6, "dstone") end
end
return VW.done()
