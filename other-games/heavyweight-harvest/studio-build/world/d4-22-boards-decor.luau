assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-22-boards-decor.luau (world-builder, giant-pumpkin v2 drop 4, build step 2; Edit via execute_luau; needs d4-10-lib and d4-20-core)
-- Stages the two race boards and the field's Decor unit (ServerStorage.Drop4Stage.New/FestivalField).
--   WeekRaceBoard (base (99, 0, -96)) and PrizeRaceBoard (base (99, 0, -116)): a Model each, RaceFace (Part 10 x 7 x 0.5, y 3..10, Front face toward -X, the path) + Posts
--     (union 1.5 x 11 x 11: two legs behind the face, a frame round it); both collide. "BoardFace" is a reserved name, so the face is RaceFace; RaceGui is the designer's.
--   Decor (unit folder, every piece tagged SeasonalDecor as SwapTags):
--     LanternString_Path   Model: Posts (9 lantern posts every 9 studs along x 95.5, z -64.5..-136.5, 10 tall, Precise, collide) + Lights (all-Neon union: a strand at y 9..9.5 and
--                          8 lamps hanging at y 8..9; lowest point y 8, so it is overhead and non-colliding)
--     LanternGarland_Walk  Model: Posts (four gantries at x 100, 131, 161, 190, a post either side of the BedWalk at z -142.5 / -151.5, 10 tall, Precise, collide) + Lights (all-Neon
--                          union: a beam across the walk at each gantry, a strand along its centre at y 9..9.5, 13 lamps at y 8..9; walkers pass under it)
--     HayBench_1..2        the Hub's HayBaleStack bales as a bench (two bales, 4 x 1.5 x 3 with twine), long side along z, at (100, 0, -126) and (100, 0, -134); collide, Box
--     PumpkinPile_1..2     copies of the fair's PumpkinPile (4 x 2 x 4) at (104, 0, -110) and (197, 0, -139); collide. The plan's (188, -139) is Bed3's own corner (its soil ends at x 188),
--                          so the second pile stands 9 studs east of it.
local B = _G.D4B
assert(B, "load d4-10-lib first")
local CS = game:GetService("CollectionService")
local C = B.C
local V3 = Vector3.new
local out = {}
local ff = B.proxy("FestivalField")
local I = CFrame.identity

-- ------------------------------------------------------------ race boards
local function raceBoard(name: string, cz: number)
	local m = B.model(ff, name, CFrame.new(99, 0, cz))
	B.part(m, "RaceFace", V3(10, 7, 0.5), CFrame.new(99, 6.5, cz) * CFrame.Angles(0, math.rad(90), 0), C.CREAM, { cc = true })
	local posts = {}
	B.box(posts, C.DARK, 99.25, 0, cz - 5.5, 100.25, 11, cz - 4.5)
	B.box(posts, C.DARK, 99.25, 0, cz + 4.5, 100.25, 11, cz + 5.5)
	B.box(posts, C.WOOD, 98.75, 10, cz - 5.5, 100.25, 11, cz + 5.5)
	B.box(posts, C.WOOD, 98.75, 2.5, cz - 5.5, 100.25, 3, cz + 5.5)
	B.box(posts, C.WOOD, 98.75, 3, cz - 5.5, 99.25, 10, cz - 5)
	B.box(posts, C.WOOD, 98.75, 3, cz + 5, 99.25, 10, cz + 5.5)
	local u = B.fuse(m, "Posts", I, posts, { cc = true })
	local face = m.RaceFace :: BasePart
	table.insert(out, string.format("%s: %s | %s | RaceFace front looks %s", name, B.describe(face), B.describe(u), tostring(face.CFrame.LookVector)))
end
raceBoard("WeekRaceBoard", -96)
raceBoard("PrizeRaceBoard", -116)

-- ------------------------------------------------------------ decor
local decor = B.unitFolder(ff, "Decor")
local SC = { "SeasonalDecor" }

-- a lantern post: plinth, shaft, cap (1-stud grid, 10 tall); the shaft is wood, plinth and cap dark wood
local function lanternPost(list: { any }, cx: number, cz: number)
	B.box(list, C.DARK, cx - 0.75, 0, cz - 0.75, cx + 0.75, 0.5, cz + 0.75)
	B.box(list, C.WOOD, cx - 0.5, 0.5, cz - 0.5, cx + 0.5, 9.5, cz + 0.5)
	B.box(list, C.DARK, cx - 0.75, 9.5, cz - 0.75, cx + 0.75, 10, cz + 0.75)
end

-- LanternString_Path
do
	local m = B.model(decor, "LanternString_Path", CFrame.new(95.5, 0, -64.5), { tags = SC })
	local posts, lights = {}, {}
	for k = 0, 8 do
		lanternPost(posts, 95.5, -64.5 - 9 * k)
	end
	B.box(lights, C.LANTERN, 95.25, 9, -137, 95.75, 9.5, -64)
	for k = 0, 7 do
		local zm = -69 - 9 * k
		B.box(lights, C.LANTERN, 95.25, 8, zm - 0.25, 95.75, 9, zm + 0.25)
	end
	local p = B.fuse(m, "Posts", I, posts, { collision = Enum.CollisionFidelity.PreciseConvexDecomposition, cc = true })
	local l = B.fuse(m, "Lights", I, lights, { material = Enum.Material.Neon, cc = false, cq = false, shadow = false })
	table.insert(out, "LanternString_Path: " .. B.describe(p) .. " | " .. B.describe(l))
end

-- LanternGarland_Walk
do
	local m = B.model(decor, "LanternGarland_Walk", CFrame.new(138, 0, -147), { tags = SC })
	local posts, lights = {}, {}
	local GX = { 100, 131, 161, 190 }
	for _, gx in GX do
		lanternPost(posts, gx, -142.5)
		lanternPost(posts, gx, -151.5)
		B.box(lights, C.LANTERN, gx - 0.25, 9, -152, gx + 0.25, 9.5, -142)
		B.box(lights, C.LANTERN, gx - 0.25, 8, -147.25, gx + 0.25, 9, -146.75)
	end
	B.box(lights, C.LANTERN, 99.75, 9, -147.25, 190.25, 9.5, -146.75)
	for _, lx in { 108, 116, 124, 139, 146, 154, 168, 176, 183 } do
		B.box(lights, C.LANTERN, lx - 0.25, 8, -147.25, lx + 0.25, 9, -146.75)
	end
	local p = B.fuse(m, "Posts", I, posts, { collision = Enum.CollisionFidelity.PreciseConvexDecomposition, cc = true })
	local l = B.fuse(m, "Lights", I, lights, { material = Enum.Material.Neon, cc = false, cq = false, shadow = false })
	table.insert(out, "LanternGarland_Walk: " .. B.describe(p) .. " | " .. B.describe(l))
end

-- HayBench: the Hub's bale (03c-hub-decor) twice side by side, the top bale left off; local x is the bench's long side, turned to run along z
for i, z in { -126, -134 } do
	local hay = {}
	B.box(hay, C.HAY, -2, 0, -1.5, 0, 1.5, 1.5)
	B.box(hay, C.HAY, 0, 0, -1.5, 2, 1.5, 1.5)
	for _, zz in { { -1, -0.5 }, { 0.5, 1 } } do
		B.box(hay, C.HAYD, -2.25, 0, zz[1], -2, 1.5, zz[2])
		B.box(hay, C.HAYD, 2, 0, zz[1], 2.25, 1.5, zz[2])
		B.box(hay, C.HAYD, -2, 1.5, zz[1], 2, 1.75, zz[2])
	end
	-- the 03c box list is {x0, y0, z0, x1, y1, z1}: the B.box order is x0, y0, z0 then x1, y1, z1 with the colour first, so the lines above read the same way
	local u = B.fuse(decor, "HayBench_" .. i, CFrame.new(100, 0, z) * CFrame.Angles(0, math.rad(90), 0), hay, { cc = true, tags = SC })
	table.insert(out, "HayBench_" .. i .. ": " .. B.describe(u))
end

-- PumpkinPile: copies of the fair's v1 pile
local src = B.map.Countryside.Near.PumpkinPile_01
for i, pos in { V3(104, 1, -110), V3(197, 1, -139) } do
	local c = src:Clone()
	for _, t in CS:GetTags(c) do
		CS:RemoveTag(c, t)
	end
	c.Name = "PumpkinPile_" .. i
	c.CFrame = CFrame.new(pos)
	c.Anchored = true
	c.CanCollide = true
	B.finish(c, { tags = SC })
	c.Parent = decor
	table.insert(out, "PumpkinPile_" .. i .. ": " .. B.describe(c))
end
return table.concat(out, "\n")
