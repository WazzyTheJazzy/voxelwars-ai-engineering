-- W1 props: ClassesHall, IndexLibrary, Garden (needs 00_lib + 30_detail_lib).
assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704)
local VW = _G.VW
local D = VW.D

do -- ClassesHall
	local z = VW.begin("ClassesHall")
	local bays = { -12, -6, 0, 6, 12, 18, 24, 30 }
	local cols = { "#C9462C", "#E07A2E", "#E8B13A", "#7FA34A", "#3CCB6A", "#4A90D9", "#B26CFF", "#D96BA5" }
	for i, bz in ipairs(bays) do
		D(z, "BayFrameBeam_" .. i, -77, 213.8, bz, 1.5, 0.6, 5.6, "dwood")
		D(z, "PedestalCap_" .. i, -74, 203.7, bz, 4.4, 0.4, 4.4, "trim")
		D(z, "ClassBanner_" .. i, -76.7, 212.3, bz, 0.3, 2.4, 3.2, cols[i])
		D(z, "ClassBannerTip_" .. i, -76.7, 210.85, bz, 0.3, 0.5, 1.6, cols[i])
		D(z, "BayMatEdge_" .. i, -69.4, 201.65, bz, 0.3, 0.1, 5, "#B8923A")
	end
	for i = 1, 7 do
		local bz = -9 + 6 * (i - 1)
		D(z, "DividerBase_" .. i, -77.5, 201.8, bz, 1.6, 0.5, 1.6, "dstone")
		D(z, "DividerCap_" .. i, -77.5, 213.75, bz, 1.6, 0.5, 1.6, "dstone")
	end
	for i, p in ipairs({ { -65, -12.5 }, { -55, -12.5 }, { -65, 28.5 }, { -55, 28.5 } }) do
		D(z, "PillarBase_" .. i, p[1], 202.05, p[2], 3, 1, 3, "stone")
		D(z, "PillarShaft_" .. i, p[1], 209.05, p[2], 2, 13, 2, "cobble")
		D(z, "PillarCapRing_" .. i, p[1], 216.05, p[2], 3, 1, 3, "stone")
		D(z, "PillarCapTop_" .. i, p[1], 216.8, p[2], 3.6, 0.5, 3.6, "dwood")
	end
	for i, zc in ipairs({ -9, -1, 7, 15, 23 }) do D(z, "CrossBeam_" .. i, -60, 217.9, zc, 38, 0.8, 1, "dwood") end
	for i = 0, 4 do
		D(z, "CorbelN_" .. i, -76 + 8 * i, 217.4, -13.5, 1, 1, 1, "dwood")
		D(z, "CorbelS_" .. i, -76 + 8 * i, 217.4, 29.5, 1, 1, 1, "dwood")
	end
	D(z, "PlinthN", -60, 202, -13.75, 38, 1, 0.5, "trim")
	D(z, "PlinthS", -60, 202, 29.75, 38, 1, 0.5, "trim")
	D(z, "CorniceN", -60, 215.75, -13.75, 38, 0.5, 0.5, "dwood")
	D(z, "CorniceS", -60, 215.75, 29.75, 38, 0.5, 0.5, "dwood")
	D(z, "CorniceW", -77.75, 215.75, 8, 0.5, 0.5, 42, "dwood")
	for _, p in ipairs({ { "N", -0.5 }, { "S", 16.5 } }) do
		D(z, "DoorJambBase" .. p[1], -39.5, 201.75, p[2], 1.6, 0.5, 1.6, "dstone")
		D(z, "DoorJambCap" .. p[1], -39.5, 213.25, p[2], 1.6, 0.5, 1.6, "dstone")
	end
	D(z, "DoorHeaderTrim", -39.4, 213.25, 8, 0.4, 0.5, 14.4, "dwood")
	D(z, "DoorStep", -38.5, 201.45, 8, 2, 0.9, 14, "cobble")
	D(z, "RoofEaveN", -60, 219.1, -18.25, 44, 0.5, 0.5, "dwood")
	D(z, "RoofEaveS", -60, 219.1, 34.25, 44, 0.5, 0.5, "dwood")
	D(z, "RoofEaveW", -82.25, 219.1, 8, 0.5, 0.5, 52, "dwood")
	D(z, "RoofEaveE", -37.75, 219.1, 8, 0.5, 0.5, 52, "dwood")
	D(z, "RoofRidgeCap", -60, 224.25, 8, 12.5, 0.5, 20.5, "dwood")
	for i, p in ipairs({ { -70, -4 }, { -52, -4 }, { -52, 20 }, { -70, 20 } }) do
		for c, o in ipairs({ { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } }) do
			D(z, "HallLanternCage_" .. i .. "_" .. c, p[1] + o[1] * 1.05, 214, p[2] + o[2] * 1.05, 0.3, 2, 0.3, "#3A2A22")
		end
	end
end

do -- IndexLibrary (windows and furniture first, book spines fill what the cap leaves)
	local z = VW.begin("IndexLibrary")
	for wi, x in ipairs({ -72, -60, -48 }) do
		local zc = -43.15
		D(z, "WindowFrameTop_" .. wi, x, 211.1, zc, 5, 0.5, 0.4, "dwood")
		D(z, "WindowFrameBottom_" .. wi, x, 205.9, zc, 5, 0.5, 0.4, "dwood")
		D(z, "WindowFrameL_" .. wi, x - 2.25, 208.5, zc, 0.5, 5, 0.4, "dwood")
		D(z, "WindowFrameR_" .. wi, x + 2.25, 208.5, zc, 0.5, 5, 0.4, "dwood")
		D(z, "WindowPane_" .. wi, x, 208.5, -43.1, 4, 5, 0.2, "#FFE9B0")
		D(z, "WindowMullionV_" .. wi, x, 208.5, zc, 0.3, 5, 0.25, "dwood")
		D(z, "WindowMullionH_" .. wi, x, 208.5, zc, 4, 0.3, 0.25, "dwood")
	end
	D(z, "PlinthS", -60, 202, -43.25, 34, 1, 0.5, "trim")
	D(z, "CorniceS", -60, 215.75, -43.25, 34, 0.5, 0.5, "dwood")
	D(z, "CorniceE", -43.25, 215.75, -57, 0.5, 0.5, 30, "dwood")
	for ti, tz in ipairs({ -64, -48 }) do
		for si, sx in ipairs({ -71.5, -60.5 }) do
			D(z, "StoolSeat_" .. ti .. "_" .. si, sx, 202.3, tz, 1.2, 0.5, 1.2, "plank")
			D(z, "StoolLeg_" .. ti .. "_" .. si, sx, 201.75, tz, 0.5, 0.8, 0.5, "dwood")
		end
		D(z, "TableRunner_" .. ti, -66, 203.3, tz, 5.2, 0.1, 1, "leafR")
	end
	D(z, "RugFringeW", -67.2, 201.65, -56, 0.4, 0.1, 10, "#E8B13A")
	D(z, "RugFringeE", -52.8, 201.65, -56, 0.4, 0.1, 10, "#E8B13A")
	D(z, "LecternStand", -52, 203.7, -56, 2.4, 0.3, 2.4, "dwood")
	D(z, "LecternBookmark", -51.5, 203.8, -55.6, 0.2, 0.1, 0.8, "#C9462C")
	D(z, "ChandelierArmX", -60, 211.1, -56, 4, 0.2, 0.3, "#3A2A22")
	D(z, "ChandelierArmZ", -60, 211.1, -56, 0.3, 0.2, 4, "#3A2A22")
	for i, o in ipairs({ { -2, 0 }, { 2, 0 }, { 0, -2 }, { 0, 2 } }) do D(z, "ChandelierCandle_" .. i, -60 + o[1], 211.5, -56 + o[2], 0.3, 0.6, 0.3, "cream") end
	D(z, "RoofEaveN", -60, 215.6, -73.75, 39, 0.5, 0.5, "dwood")
	D(z, "RoofEaveS", -60, 215.6, -40.25, 39, 0.5, 0.5, "dwood")
	D(z, "RoofEaveW", -79.75, 215.6, -57, 0.5, 0.5, 33, "dwood")
	D(z, "RoofEaveE", -40.25, 215.6, -57, 0.5, 0.5, 33, "dwood")
	D(z, "RoofRidgeCap", -60, 219.25, -57, 27.5, 0.5, 21.5, "dwood")
	D(z, "RoofLip2N", -60, 217.1, -70.25, 33, 0.4, 0.5, "dwood")
	D(z, "RoofLip2S", -60, 217.1, -43.75, 33, 0.4, 0.5, "dwood")
	D(z, "RoofLip2W", -76.75, 217.1, -57, 0.5, 0.4, 27, "dwood")
	D(z, "RoofLip2E", -43.25, 217.1, -57, 0.5, 0.4, 27, "dwood")
	local spine = { "#C9462C", "#3E6FB0", "#E8B13A", "#3CCB6A", "#8A5AB0" }
	local n = 0
	for si, sx in ipairs({ -74, -66, -58, -50 }) do
		for row, y in ipairs({ 203.9, 206.7, 209.5 }) do
			for b, bx in ipairs({ sx - 2, sx + 2 }) do
				n += 1
				D(z, "SpineA_" .. n, bx - 0.85, y, -68.0, 1.5, 1.2, 0.3, spine[(n % 5) + 1])
				D(z, "SpineB_" .. n, bx + 0.85, y, -68.0, 1.5, 1.2, 0.3, spine[((n + 2) % 5) + 1])
			end
		end
	end
	for wi, wz in ipairs({ -64, -48 }) do
		for row, y in ipairs({ 203.9, 206.7, 209.5 }) do
			for b, bz in ipairs({ wz - 2, wz + 2 }) do
				n += 1
				D(z, "SpineWA_" .. n, -74.75, y, bz - 0.85, 0.3, 1.2, 1.5, spine[(n % 5) + 1])
				D(z, "SpineWB_" .. n, -74.75, y, bz + 0.85, 0.3, 1.2, 1.5, spine[((n + 2) % 5) + 1])
			end
		end
	end
end

do -- Garden
	local z = VW.begin("Garden")
	local beds = { { -74, -34 }, { -60, -34 }, { -46, -34 }, { -74, -22 }, { -60, -22 }, { -46, -22 } }
	for i, b in ipairs(beds) do
		D(z, "PlanterTrimN_" .. i, b[1], 201.55, b[2] + 2.0, 10.4, 0.9, 0.4, "plank")
		D(z, "PlanterTrimS_" .. i, b[1], 201.55, b[2] - 2.0, 10.4, 0.9, 0.4, "plank")
		D(z, "PlanterTrimW_" .. i, b[1] - 5.0, 201.55, b[2], 0.4, 0.9, 3.6, "plank")
		D(z, "PlanterTrimE_" .. i, b[1] + 5.0, 201.55, b[2], 0.4, 0.9, 3.6, "plank")
	end
	for i, p in ipairs({ { -77.5, -26 }, { -74.5, -28 }, { -71.5, -26.5 }, { -46, -27 }, { -43.5, -29 }, { -44, -25 } }) do
		D(z, "PatchPumpkin_" .. i, p[1], 201.85, p[2], 2, 1.7, 2, "#E07A2E")
		D(z, "PatchStem_" .. i, p[1], 203, p[2], 0.5, 0.5, 0.5, "#4A6B2A")
		D(z, "PatchLeaf_" .. i, p[1] + 0.6, 202.85, p[2], 0.8, 0.2, 0.5, "#4A6B2A")
	end
	for i = 0, 5 do
		D(z, "StepStoneA_" .. i, -68 + 3 * i, 201.1, -25, 1.5, 0.2, 1.5, (i % 2 == 0) and "dstone" or "cobble")
		D(z, "StepStoneB_" .. i, -66.5 + 3 * i, 201.1, -30.5, 1.5, 0.2, 1.5, (i % 2 == 0) and "cobble" or "dstone")
	end
	for _, s in ipairs({ -1, 1 }) do
		D(z, "BenchLeg_" .. s, -60 + s * 1.5, 201.8, -28, 0.5, 0.8, 1.2, "dwood")
		D(z, "BenchArm_" .. s, -60 + s * 2.2, 202.95, -28, 0.4, 0.8, 1.5, "dwood")
	end
	D(z, "SignFrameTop", -50, 205.65, -28, 4.4, 0.3, 0.6, "dwood")
	D(z, "SignFrameBottom", -50, 203.35, -28, 4.4, 0.3, 0.6, "dwood")
	D(z, "SignFrameL", -52.1, 204.5, -28, 0.3, 2, 0.6, "dwood")
	D(z, "SignFrameR", -47.9, 204.5, -28, 0.3, 2, 0.6, "dwood")
end
return VW.done()
