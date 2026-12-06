assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-23-halloween.luau (world-builder, giant-pumpkin v2 drop 4, build step 2; Edit via execute_luau; needs d4-10-lib and d4-20-core)
-- Stages FestivalField.Halloween (unit folder): every piece below carries ShowWhen "Halloween" and no tag (it parks in ServerStorage.SeasonParked outside Halloween week).
--   JackPile_1..4     Model {Pile (SmoothPlastic union 4 x 2.5 x 4: three pumpkins, two in front and one behind, stems and a leaf; collides, Box), Faces (all-Neon union #ffd35c: two
--                     round eyes and a smile on each front pumpkin, 0.25 proud; no teeth, nothing angry)}, at (131, 0, -137), (161, 0, -137) facing -Z and (131, 0, -157), (161, 0, -157)
--                     facing +Z, i.e. toward the BedWalk, in the 6-stud gaps between beds
--   LanternGarland_Arch  Model {Garland (orange and purple scallops under the FieldArch's crossbar on its +Z face and a short vine down each post, y 7.5-10.5), Lanterns (Neon lamps hanging from the scallops)}
--   HalloweenPennants  one union: 16 orange / purple stepped pennants hung from LanternString_Path's strand, two per span, lowest point y 7.5 (overhead, non-colliding). The name does not
--                     start with "BuntingLine" (FairLife sways those).
local B = _G.D4B
assert(B, "load d4-10-lib first")
local C = B.C
local out = {}
local ff = B.proxy("FestivalField")
local hal = B.unitFolder(ff, "Halloween")
local I = CFrame.identity
local NEON = Enum.Material.Neon
local PIECE = { showWhen = "Halloween" }

-- ------------------------------------------------------------ JackPile
local function pumpkin(list: { any }, cx: number, cz: number)
	B.box(list, C.RIBS, cx - 0.75, 0, cz - 0.75, cx + 0.75, 0.5, cz + 0.75)
	B.box(list, C.PUMPKIN, cx - 1, 0.5, cz - 1, cx + 1, 1.5, cz + 1)
	B.box(list, C.RIBS, cx - 0.75, 1.5, cz - 0.75, cx + 0.75, 2, cz + 0.75)
	B.box(list, C.STEM, cx - 0.25, 2, cz - 0.25, cx + 0.25, 2.5, cz + 0.25)
	B.box(list, C.LEAF, cx + 0.25, 2, cz - 0.25, cx + 0.75, 2.25, cz + 0.25)
end
local function face(list: { any }, cx: number, cz: number) -- on the front (-Z) face of the middle band, z_front = cz - 1
	local zf = cz - 1
	B.box(list, C.FACE, cx - 0.75, 1.1, zf - 0.25, cx - 0.25, 1.5, zf) -- eyes
	B.box(list, C.FACE, cx + 0.25, 1.1, zf - 0.25, cx + 0.75, 1.5, zf)
	B.box(list, C.FACE, cx - 0.5, 0.5, zf - 0.25, cx + 0.5, 0.75, zf) -- the smile: a bar with upturned ends
	B.box(list, C.FACE, cx - 0.75, 0.75, zf - 0.25, cx - 0.5, 0.95, zf)
	B.box(list, C.FACE, cx + 0.5, 0.75, zf - 0.25, cx + 0.75, 0.95, zf)
end
local PILES = { { 131, -137, 0 }, { 161, -137, 0 }, { 131, -157, 180 }, { 161, -157, 180 } }
for i, p in PILES do
	local t0 = os.clock()
	local frame = CFrame.new(p[1], 0, p[2]) * CFrame.Angles(0, math.rad(p[3]), 0)
	local m = B.model(hal, "JackPile_" .. i, frame, PIECE)
	local pile, faces = {}, {}
	pumpkin(pile, -1, -1)
	pumpkin(pile, 1, -1)
	pumpkin(pile, 0, 1)
	face(faces, -1, -1)
	face(faces, 1, -1)
	local a = B.fuse(m, "Pile", frame, pile, { cc = true })
	local b = B.fuse(m, "Faces", frame, faces, { material = NEON, cc = false, cq = false, shadow = false })
	table.insert(out, string.format("JackPile_%d %.2fs: %s | %s | front looks %s", i, os.clock() - t0, B.describe(a), B.describe(b), tostring(a.CFrame.LookVector)))
end

-- ------------------------------------------------------------ LanternGarland_Arch (on the +Z face of the crossbar, z -58.75, and of the posts, z -59)
do
	local m = B.model(hal, "LanternGarland_Arch", CFrame.new(90, 0, -59.5), PIECE)
	local garland, lanterns = {}, {}
	local DIP = { 0, 0.5, 1, 1, 0.5, 0, 0.5, 1, 1, 0.5 } -- how far each 1-stud cell of the swag hangs below the crossbar (y 11)
	for i, d in DIP do
		local x0 = 85 + (i - 1)
		B.box(garland, if i % 2 == 1 then C.ORANGE else C.PURPLE, x0, 10.5 - d, -58.75, x0 + 1, 11 - d, -58.25)
	end
	for _, x in { 84.75, 94.75 } do -- a vine down the front of each post, alternating blocks; the lowest block starts at y 7.5 so no part of the garland hangs under 7 studs (decision 11's decor clause)
		for j = 3, 8 do
			B.box(garland, if j % 2 == 0 then C.ORANGE else C.PURPLE, x, 6 + 0.5 * j, -59, x + 0.5, 6.5 + 0.5 * j, -58.75)
		end
	end
	for _, x in { 87.75, 92.75 } do -- a lamp under the lowest cells of each scallop
		B.box(lanterns, C.LANTERN, x, 8.9, -58.75, x + 0.5, 9.9, -58.25)
	end
	local a = B.fuse(m, "Garland", I, garland, { cc = false, cq = false })
	local b = B.fuse(m, "Lanterns", I, lanterns, { material = NEON, cc = false, cq = false, shadow = false })
	table.insert(out, "LanternGarland_Arch: " .. B.describe(a) .. " | " .. B.describe(b))
end

-- ------------------------------------------------------------ HalloweenPennants
do
	local boxes = {}
	local n = 0
	for k = 0, 7 do
		local zk = -64.5 - 9 * k
		for _, off in { 2.25, 6.75 } do
			local zc = zk - off
			local col = if n % 2 == 0 then C.ORANGE else C.PURPLE
			B.box(boxes, col, 95.375, 8.5, zc - 1.25, 95.625, 9, zc + 1.25)
			B.box(boxes, col, 95.375, 8, zc - 0.75, 95.625, 8.5, zc + 0.75)
			B.box(boxes, col, 95.375, 7.5, zc - 0.25, 95.625, 8, zc + 0.25)
			n += 1
		end
	end
	local u = B.fuse(hal, "HalloweenPennants", I, boxes, { cc = false, cq = false, showWhen = "Halloween" })
	table.insert(out, string.format("HalloweenPennants (%d pennants, %d boxes): %s", n, #boxes, B.describe(u)))
end
return table.concat(out, "\n")
