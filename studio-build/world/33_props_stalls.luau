-- W1 props: ShopStall, UpgradesStall, LockerBooth, CrateStage (needs 00_lib + 30_detail_lib).
assert(game.GameId == 10773531246 and game.PlaceId == 102398406188704)
local VW = _G.VW
local D = VW.D
local RED, CREAM = "#C9462C", "#EFE3C8"

local function cage(z, name, cx, cy, cz, half, h)
	for c, o in ipairs({ { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } }) do
		D(z, name .. "_" .. c, cx + o[1] * half, cy, cz + o[2] * half, 0.3, h, 0.3, "#3A2A22")
	end
end
local function mat(z, name, cx, cz, hex)
	D(z, name, cx, 201.58, cz, 4, 0.1, 4, hex)
	for c, o in ipairs({ { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } }) do D(z, name .. "Stud_" .. c, cx + o[1] * 1.85, 201.7, cz + o[2] * 1.85, 0.5, 0.3, 0.5, "#B8923A") end
end

do -- ShopStall
	local z = VW.begin("ShopStall")
	for i = 1, 14 do D(z, "ValanceFlap_" .. i, 34.8, 208.4, -29 + 2 * i, 0.4, 1, 1.8, (i % 2 == 0) and RED or CREAM) end
	for i = 1, 7 do D(z, "AwningRowC_" .. i, 33.5, 208.3, -30 + 4 * i, 3, 0.5, 4, (i % 2 == 0) and CREAM or RED) end
	D(z, "AwningPoleN", 34, 205.3, -27.5, 0.8, 8.6, 0.8, "dwood")
	D(z, "AwningPoleS", 34, 205.3, -0.5, 0.8, 8.6, 0.8, "dwood")
	for i, p in ipairs({ { 70, -26 }, { 66, -26 }, { 72, -2 } }) do
		D(z, "StackCrateLow_" .. i, p[1], 202.55, p[2], 2, 2, 2, "plank")
		D(z, "StackCrateHigh_" .. i, p[1] + 0.3, 204.55, p[2], 2, 2, 2, "plank")
		D(z, "StackBandLow_" .. i, p[1], 202.55, p[2], 2.1, 0.3, 2.1, "dwood")
		D(z, "StackBandHigh_" .. i, p[1] + 0.3, 204.55, p[2], 2.1, 0.3, 2.1, "dwood")
		D(z, "StackCornerA_" .. i, p[1] - 1, 203.55, p[2] - 1, 0.3, 4, 0.3, "dwood")
		D(z, "StackCornerB_" .. i, p[1] + 1.3, 203.55, p[2] - 1, 0.3, 4, 0.3, "dwood")
	end
	for i, p in ipairs({ { 58, -26.2 }, { 60.5, -26.2 }, { 63, -26.2 }, { 59.2, -24.6 }, { 61.7, -24.6 }, { 62, -22.8 } }) do
		D(z, "Sack_" .. i, p[1], 202.15, p[2], 1.4, 1.2, 1.2, "#C8A878")
		D(z, "SackTie_" .. i, p[1], 202.95, p[2], 0.5, 0.4, 0.5, "#8A5A3B")
	end
	mat(z, "KeeperMat", 50, -14, "plank")
	for i, y in ipairs({ 202.3, 203.5, 204.7 }) do D(z, "CounterBand_" .. i, 44.3, y, -15, 0.3, 0.5, 17.6, "dwood") end
	D(z, "CounterCornerN", 44.4, 203.5, -24.2, 0.5, 4, 0.5, "dwood")
	D(z, "CounterCornerS", 44.4, 203.5, -5.8, 0.5, 4, 0.5, "dwood")
	for i, zz in ipairs({ -22, -18, -12, -8 }) do
		D(z, "ShelfBracketHigh_" .. i, 75.1, 206.9, zz, 0.4, 1, 0.4, "dwood")
		D(z, "ShelfBracketLow_" .. i, 75.1, 203.9, zz, 0.4, 1, 0.4, "dwood")
	end
	D(z, "BackPlinth", 75.8, 202, -15, 0.5, 1, 24, "trim")
	D(z, "PlinthN", 60, 202, -26.75, 36, 1, 0.5, "trim")
	D(z, "PlinthS", 60, 202, -1.25, 36, 1, 0.5, "trim")
	D(z, "RoofEaveN", 60, 215.9, -28.75, 39, 0.5, 0.5, "dwood")
	D(z, "RoofEaveS", 60, 215.9, -1.25, 39, 0.5, 0.5, "dwood")
	D(z, "RoofEaveF", 40.25, 215.9, -15, 0.5, 0.5, 27, "dwood")
	cage(z, "ShopLanternCage", 52, 210, -14, 1.05, 2)
end

do -- UpgradesStall
	local z = VW.begin("UpgradesStall")
	D(z, "AnvilStump", 60, 202.25, 24, 3, 1.4, 3, "log")
	D(z, "AnvilFoot", 60, 203.25, 24, 2.4, 0.6, 3.2, "#3A3A42")
	D(z, "AnvilWaist", 60, 204.05, 24, 1.4, 1, 2, "#3A3A42")
	D(z, "AnvilFace", 60, 204.95, 24, 2.4, 0.8, 4.2, "#4A4A55")
	D(z, "AnvilHornTip", 60, 204.95, 27, 1, 0.6, 1.8, "#4A4A55")
	D(z, "ToolRackBacking", 75.7, 207.5, 24, 0.5, 3.5, 14, "dwood")
	D(z, "ToolRackBarTop", 75.3, 209.1, 24, 0.4, 0.4, 14.4, "plank")
	D(z, "ToolRackBarBottom", 75.3, 205.9, 24, 0.4, 0.4, 14.4, "plank")
	for i, zz in ipairs({ 19, 22, 25 }) do
		D(z, "RackHammerHandle_" .. i, 75.2, 207.5, zz, 0.4, 2.6, 0.4, "log")
		D(z, "RackHammerHead_" .. i, 75.2, 209, zz, 0.6, 0.8, 1.4, "#4A4A55")
	end
	for i, zz in ipairs({ 28, 30.5 }) do
		D(z, "RackBlade_" .. i, 75.2, 207.4, zz, 0.3, 3, 0.3, "#C8CCD4")
		D(z, "RackGuard_" .. i, 75.2, 205.9 + 0.3, zz, 0.3, 0.3, 1.2, "#B8923A")
	end
	for _, o in ipairs({ { "NW", 66.5, 20.5 }, { "NE", 73.5, 20.5 }, { "SW", 66.5, 27.5 }, { "SE", 73.5, 27.5 } }) do
		D(z, "ForgeCorner" .. o[1], o[2], 204.8, o[3], 1.4, 1.7, 1.4, "dstone")
	end
	for i, p in ipairs({ { 68.5, 22.5 }, { 70.5, 25.5 }, { 72, 23 }, { 69, 25 }, { 71.5, 21.8 }, { 67.8, 24 } }) do
		D(z, "Ember_" .. i, p[1], 204.65, p[2], 0.5, 0.5, 0.5, "#FF7A2E", { mat = Enum.Material.Neon })
	end
	D(z, "HoodStep1", 73.5, 208, 24, 5, 1, 6, "dstone")
	D(z, "HoodStep2", 74.5, 209.5, 24, 4, 1, 5.2, "dstone")
	D(z, "HoodStep3", 75.5, 211, 24, 3, 1, 4.4, "dstone")
	D(z, "ChimneyBand", 76, 213, 24, 3.6, 0.6, 3.6, "trim")
	D(z, "ChimneyCap", 76, 218.8, 24, 4, 0.6, 4, "trim")
	D(z, "BellowsBody", 64, 202.2, 24, 2, 1, 1.6, "plank")
	D(z, "BellowsNozzle", 65.5, 202.2, 24, 1, 0.4, 0.4, "#4A4A55")
	D(z, "BellowsHandle", 62.6, 202.7, 24, 0.4, 0.4, 1.8, "dwood")
	for i, x in ipairs({ 74, 71.5 }) do
		D(z, "Barrel_" .. i, x, 202.75, 35, 2, 2.4, 2, "dwood")
		D(z, "BarrelBand_" .. i, x, 202.75, 35, 2.1, 0.3, 2.1, "#4A4A55")
	end
	for i, l in ipairs({ { 60, 202.0 }, { 62, 202.0 }, { 64, 202.0 }, { 61, 202.8 }, { 63, 202.8 }, { 62, 203.6 } }) do
		D(z, "LogStack_" .. i, l[1], l[2], 11.5, 1.8, 0.8, 0.8, "log")
	end
	for i = 1, 12 do D(z, "ValanceFlap_" .. i, 36.9, 208.6, 11 + 2 * i, 0.4, 1, 1.8, (i % 2 == 0) and "#C9462C" or "#EFE3C8") end
	D(z, "AwningPoleN", 37.2, 205.3, 12, 0.8, 8.6, 0.8, "dwood")
	D(z, "AwningPoleS", 37.2, 205.3, 36, 0.8, 8.6, 0.8, "dwood")
	mat(z, "KeeperMat", 50, 24, "plank")
	for i, zz in ipairs({ 15, 17.5, 20 }) do D(z, "CounterIngot_" .. i, 46, 206.0, zz, 1.2, 0.5, 0.8, (i == 2) and "#FFC83D" or "#C8CCD4") end
	D(z, "PlinthN", 60, 202, 11.25, 36, 1, 0.5, "trim")
	D(z, "PlinthS", 60, 202, 36.75, 36, 1, 0.5, "trim")
	D(z, "BackPlinth", 75.8, 202, 24, 0.5, 1, 26, "trim")
	D(z, "RoofEaveN", 60, 215.9, 7.25, 39, 0.5, 0.5, "dwood")
	D(z, "RoofEaveS", 60, 215.9, 40.75, 39, 0.5, 0.5, "dwood")
	D(z, "RoofEaveF", 40.25, 215.9, 24, 0.5, 0.5, 33, "dwood")
end

do -- LockerBooth
	local z = VW.begin("LockerBooth")
	for wi, wx in ipairs({ -62, -52 }) do
		D(z, "WardrobeBody_" .. wi, wx, 206.55, 68.8, 6, 10, 4.4, "plank")
		for s = -1, 1, 2 do
			D(z, "WardrobeDoor_" .. wi .. s, wx + s * 1.4, 206.55, 66.45, 2.6, 8.4, 0.3, "dwood")
			D(z, "WardrobeHandle_" .. wi .. s, wx + s * 0.4, 206.55, 66.2, 0.3, 1.2, 0.3, "#B8923A")
		end
		D(z, "WardrobeCornice_" .. wi, wx, 211.85, 68.8, 6.6, 0.6, 4.8, "dwood")
		D(z, "WardrobeFoot_" .. wi, wx, 201.75, 66.8, 6, 0.4, 0.6, "dwood")
	end
	for _, o in ipairs({ { "A", 52.8 }, { "B", 59.2 } }) do
		for _, y in ipairs({ 201.8, 210.3 }) do D(z, "MirrorStud" .. o[1] .. (y > 205 and "Hi" or "Lo"), -70.4, y, o[2], 0.8, 0.8, 0.8, "#B8923A") end
	end
	D(z, "MirrorFinial", -70.4, 211, 56, 1.4, 0.8, 1.4, "#B8923A")
	for i, x in ipairs({ -64, -61, -58, -55, -52, -49 }) do D(z, "CapeHook_" .. i, x, 208.3, 44.7, 0.3, 0.6, 0.3, "#B8923A") end
	D(z, "RackEndW", -67.7, 208.5, 44, 0.4, 1.4, 1.4, "#B8923A")
	D(z, "RackEndE", -48.3, 208.5, 44, 0.4, 1.4, 1.4, "#B8923A")
	D(z, "RackBaseW", -67, 201.8, 44, 1.6, 0.5, 1.6, "dstone")
	D(z, "RackBaseE", -49, 201.8, 44, 1.6, 0.5, 1.6, "dstone")
	D(z, "RackTopRail", -58, 209.3, 44, 19, 0.3, 0.6, "dwood")
	mat(z, "KeeperMat", -48, 64, "plank")
	D(z, "ClothesCrateA", -69.5, 202.55, 65.5, 2, 2, 2, "plank")
	D(z, "ClothesCrateB", -69.5, 202.55, 68, 2, 2, 2, "plank")
	D(z, "ClothesCrateC", -69.5, 204.55, 65.8, 2, 2, 2, "plank")
	for _, n in ipairs({ "A", "B", "C" }) do
		local c = z:FindFirstChild("ClothesCrate" .. n)
		if c then D(z, "ClothesBand" .. n, c.Position.X, c.Position.Y, c.Position.Z, 2.1, 0.3, 2.1, "dwood") end
	end
	for i, p in ipairs({ { -60, 48 }, { -60, 64 } }) do
		D(z, "HatStandBase_" .. i, p[1], 201.7, p[2], 1.4, 0.3, 1.4, "dwood")
		D(z, "HatStandPole_" .. i, p[1], 203.2, p[2], 0.4, 3, 0.4, "dwood")
		D(z, "HatStandHead_" .. i, p[1], 205.1, p[2], 1.2, 1.2, 1.2, "cream")
	end
	D(z, "RugBorderN", -66, 201.65, 52.8, 6.4, 0.1, 0.4, "#E8B13A")
	D(z, "RugBorderS", -66, 201.65, 59.2, 6.4, 0.1, 0.4, "#E8B13A")
	D(z, "RugBorderW", -69.2, 201.65, 56, 0.4, 0.1, 6, "#E8B13A")
	D(z, "RugBorderE", -62.8, 201.65, 56, 0.4, 0.1, 6, "#E8B13A")
	D(z, "PlinthW", -71.25, 202, 56, 0.5, 1, 28, "trim")
	D(z, "PlinthN", -57, 202, 43.25, 28, 1, 0.5, "trim")
	D(z, "PlinthS", -57, 202, 70.75, 28, 1, 0.5, "trim")
	D(z, "CorniceW", -71.25, 215.75, 57, 0.5, 0.5, 28, "dwood")
	D(z, "CorniceN", -57, 215.75, 43.25, 28, 0.5, 0.5, "dwood")
	D(z, "CorniceS", -57, 215.75, 70.75, 28, 0.5, 0.5, "dwood")
	D(z, "RoofEaveN", -56, 215.9, 38.75, 36, 0.5, 0.5, "dwood")
	D(z, "RoofEaveS", -56, 215.9, 75.25, 36, 0.5, 0.5, "dwood")
	D(z, "RoofEaveW", -74.25, 215.9, 57, 0.5, 0.5, 36, "dwood")
	D(z, "RoofEaveE", -37.75, 215.9, 57, 0.5, 0.5, 36, "dwood")
	cage(z, "LockerLanternCage", -56, 211, 56, 1.05, 2)
	D(z, "DisplayPlinth", -52, 202.2, 56, 2.4, 1.3, 2.4, "dstone")
	D(z, "DisplayCapeBack", -52, 205, 56.9, 1.9, 3.5, 0.2, "#C9462C")
	D(z, "DisplayPlinthCap", -52, 202.95, 56, 2.8, 0.2, 2.8, "trim")
end

do -- CrateStage
	local z = VW.begin("CrateStage")
	for i = 1, 12 do
		D(z, "CurtainFold_" .. i, 46 + 2 * i - 1, 208.5, (i % 2 == 0) and 66 or 65.5, 2, 14, 0.5, (i % 2 == 0) and "#A23A28" or "#8A2E1C")
	end
	D(z, "CurtainValance", 58, 216.2, 65.75, 25, 1.5, 1.2, RED)
	D(z, "CurtainValanceTrim", 58, 215.2, 65.75, 25, 0.4, 1.3, "#E8B13A")
	D(z, "CurtainPole", 58, 217.2, 65.75, 26, 0.5, 0.5, "dwood")
	D(z, "CurtainTieW", 48, 206, 65, 0.6, 0.6, 1.4, "#E8B13A")
	D(z, "CurtainTieE", 68, 206, 65, 0.6, 0.6, 1.4, "#E8B13A")
	for i, cx in ipairs({ 54, 62 }) do
		for _, o in ipairs({ { 1, -3.5, -3.5 }, { 2, 3.5, -3.5 }, { 3, -3.5, 3.5 }, { 4, 3.5, 3.5 } }) do
			D(z, "CrateCorner" .. i .. "_" .. o[1], cx + o[2], 207.8, 60.2 + o[3], 0.8, 5.6, 0.8, "dwood")
			D(z, "CrateLidStud" .. i .. "_" .. o[1], cx + o[2], 212.2, 60.2 + o[3], 0.8, 0.6, 0.8, "#B8923A")
		end
		D(z, "ClaspTop" .. i, cx, 209.7, 56.1, 2.4, 0.4, 0.4, "#B8923A")
		D(z, "ClaspBottom" .. i, cx, 207.7, 56.1, 2.4, 0.4, 0.4, "#B8923A")
		D(z, "ClaspL" .. i, cx - 1.0, 208.7, 56.1, 0.4, 1.6, 0.4, "#B8923A")
		D(z, "ClaspR" .. i, cx + 1.0, 208.7, 56.1, 0.4, 1.6, 0.4, "#B8923A")
		D(z, "PedestalTrimLow" .. i, cx, 203.8, 60, 8.4, 0.4, 8.4, "trim")
		D(z, "PedestalTrimCap" .. i, cx, 205.2, 60, 8.4, 0.3, 8.4, "trim")
	end
	D(z, "GemShardC", 62, 214.4, 61.4, 0.9, 1.2, 0.9, "#B26CFF", { mat = Enum.Material.Neon })
	D(z, "GemShardD", 65.2, 213.6, 58.9, 0.9, 1.0, 0.9, "#B26CFF", { mat = Enum.Material.Neon })
	D(z, "GemShardE", 59.4, 213.5, 58.6, 0.8, 1.0, 0.8, "#B26CFF", { mat = Enum.Material.Neon })
	D(z, "SignFrameTop", 41.7, 214.7, 52, 0.5, 0.4, 16.6, "dwood")
	D(z, "SignFrameBottom", 41.7, 211.3, 52, 0.5, 0.4, 16.6, "dwood")
	D(z, "SignFrameN", 41.7, 213, 43.8, 0.5, 3.4, 0.4, "dwood")
	D(z, "SignFrameS", 41.7, 213, 60.2, 0.5, 3.4, 0.4, "dwood")
	for _, zz in ipairs({ 44, 60 }) do
		D(z, "SignPostBase_" .. zz, 42, 201.8, zz, 2.4, 0.6, 2.4, "dstone")
		D(z, "SignPostCap_" .. zz, 42, 213.7, zz, 2.4, 0.6, 2.4, "dstone")
	end
	D(z, "StageStepLow", 43.5, 201.8, 58, 1.5, 0.5, 8, "trim")
	D(z, "StageTrimS", 58, 203.7, 63.8, 24, 0.4, 0.4, "trim")
	D(z, "StageTrimW", 46.2, 203.7, 58, 0.4, 0.4, 11.6, "trim")
	D(z, "StageTrimE", 69.8, 203.7, 58, 0.4, 0.4, 11.6, "trim")
	for _, o in ipairs({ { "NW", 46, 52 }, { "NE", 70, 52 }, { "SW", 46, 64 }, { "SE", 70, 64 } }) do D(z, "StageCorner" .. o[1], o[2], 202.7, o[3], 1.2, 2.4, 1.2, "dstone") end
	for _, o in ipairs({ { "NW", 41.5, 41.5 }, { "NE", 70.5, 41.5 }, { "SW", 41.5, 70.5 }, { "SE", 70.5, 70.5 } }) do D(z, "InlayCorner" .. o[1], o[2], 201.6, o[3], 1.5, 0.2, 1.5, "#B8923A") end
end
return VW.done()
