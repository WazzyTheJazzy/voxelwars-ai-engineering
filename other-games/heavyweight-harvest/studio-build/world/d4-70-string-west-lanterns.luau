assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-70-string-west-lanterns.luau (world-builder, giant-pumpkin v2 drop 4, follow-up 112, item 1; Edit via execute_luau; needs _G.D4B (d4-10-lib) and the field APPLIED, Layout "Drop4")
-- Decor.LanternString_Path stood at x 95.5 between the FieldPath and both race boards (experience-designer report 107 #1, capture 08): its posts hid ranks and first letters (6 of 32 sight lines
-- blocked) and its cream Neon strand crossed both title bands. Patched in place, same Model, same names, tag SeasonalDecor kept, same z span (posts at z -64.5 - 9k, k = 0..8):
--   the whole string moves to x 85.0, the FieldPath's WEST edge (the path is x 86..94). 85.0 rather than the mirror image 84.5: the open GateOpen leaf stands at x 83.5..84.0 for z -68.5..-58.5, so a
--   post at 84.5 (plinth 83.75..85.25) would touch it at z -64.5; at 85.0 the plinth (84.25..85.75) has 0.25 stud to the leaf and 0.25 to the path. It is 3.5 studs from the corn border
--   (CornRing_West's east face, x 80.75) and 3.75 studs in z from the FieldArch's west post (z -60..-59).
--   Posts     (same name, PreciseConvexDecomposition, collide) nine lantern posts, the d4-22 shape (plinth 1.5 x 0.5, shaft 1 x 9, cap 1.5 x 0.5, 10 tall), at x 85.0
--   Lights    (same name, all-Neon union, CanCollide false) now ONLY the eight lantern glasses, 0.75 x 1 x 0.75 at y 8..9, #ffc46b, one at the middle of each span (z -69 - 9k, k = 0..7). One per span
--             keeps the d4-23 Halloween pennants (two per span at 2.25 and 6.75 from a post, each 2.5 long) clear of the lanterns, so the string reads the same with and without them
--   Line      (NEW, SmoothPlastic union, CanCollide false, CanQuery false, CastShadow false, no tag, D4) the thin dark line (0.25 x 0.25 at y 9.25..9.5, z -136.5 to -64.5, through the posts' shafts) and on
--             each lantern a cap (1 x 0.25 x 1 at y 9..9.25, touching the line) and a foot (0.75 x 0.25 x 0.75 at y 7.75..8), #5b3a24. One more union than before: +1 part
--   Halloween.HalloweenPennants (parked in ServerStorage.SeasonParked in the pre-opening dressing; ShowWhen "Halloween", ParkedFrom Map/FestivalField/Halloween) hung from the old strand, so it is
--             rebuilt in place, still one union, 16 stepped pennants on the new line (x 85, top row y 8.75..9.25 so it touches the line, tip y 7.75..8.25, the d4-23 colours and z offsets)
-- The lowest point of any non-colliding piece over a route is the feet and the pennant tips at y 7.75 (7 or more holds). The Model's WorldPivot moves to (85, 0, -64.5).
local B = _G.D4B
assert(B, "load d4-10-lib first")
local C = B.C
local map = workspace.Map
assert(map:GetAttribute("Layout") == "Drop4", "the field must be applied (Layout Drop4)")
local ff = map.FestivalField
local m = ff.Decor.LanternString_Path
local SS = game:GetService("ServerStorage")
local out = {}
local partsBefore = B.parts(map)
for _, c in m:GetChildren() do
	table.insert(out, string.format("before: %s at (%.2f, %.2f, %.2f) size (%.2f, %.2f, %.2f)", c.Name, (c :: BasePart).Position.X, (c :: BasePart).Position.Y, (c :: BasePart).Position.Z, (c :: BasePart).Size.X, (c :: BasePart).Size.Y, (c :: BasePart).Size.Z))
end
local X = 85.0

local function lanternPost(list: { any }, cx: number, cz: number) -- the d4-22 post: plinth, shaft, cap (1-stud grid, 10 tall)
	B.box(list, C.DARK, cx - 0.75, 0, cz - 0.75, cx + 0.75, 0.5, cz + 0.75)
	B.box(list, C.WOOD, cx - 0.5, 0.5, cz - 0.5, cx + 0.5, 9.5, cz + 0.5)
	B.box(list, C.DARK, cx - 0.75, 9.5, cz - 0.75, cx + 0.75, 10, cz + 0.75)
end
local posts, lights, line = {}, {}, {}
for k = 0, 8 do
	lanternPost(posts, X, -64.5 - 9 * k)
end
B.box(line, C.SOIL, X - 0.125, 9.25, -136.5, X + 0.125, 9.5, -64.5)
for k = 0, 7 do
	local lz = -69 - 9 * k
	B.box(line, C.SOIL, X - 0.5, 9, lz - 0.5, X + 0.5, 9.25, lz + 0.5)
	B.box(lights, C.LANTERN, X - 0.375, 8, lz - 0.375, X + 0.375, 9, lz + 0.375)
	B.box(line, C.SOIL, X - 0.375, 7.75, lz - 0.375, X + 0.375, 8, lz + 0.375)
end
local t0 = os.clock()
local p = B.fuse(m, "Posts", CFrame.identity, posts, { collision = Enum.CollisionFidelity.PreciseConvexDecomposition, cc = true })
local l = B.fuse(m, "Lights", CFrame.identity, lights, { material = Enum.Material.Neon, cc = false, cq = false, shadow = false })
local n = B.fuse(m, "Line", CFrame.identity, line, { cc = false, cq = false, shadow = false })
m.WorldPivot = CFrame.new(X, 0, -64.5)
table.insert(out, string.format("Posts (%d boxes), Lights (%d), Line (%d) in %.2fs", #posts, #lights, #line, os.clock() - t0))
for _, u in { p, l, n } do
	table.insert(out, string.format("  %s: %s cq=%s shadow=%s material %s; x %.3f..%.3f, y %.3f..%.3f, z %.3f..%.3f", u.Name, B.describe(u), tostring(u.CanQuery), tostring(u.CastShadow), u.Material.Name, u.Position.X - u.Size.X / 2, u.Position.X + u.Size.X / 2, u.Position.Y - u.Size.Y / 2, u.Position.Y + u.Size.Y / 2, u.Position.Z - u.Size.Z / 2, u.Position.Z + u.Size.Z / 2))
end

-- the Halloween pennants, rebuilt in the parking folder (never dressed: the dressing stays pre-opening)
local pk = SS:FindFirstChild("SeasonParked")
local oldPen = pk and pk:FindFirstChild("HalloweenPennants")
assert(oldPen, "HalloweenPennants is not parked: run this chunk in the pre-opening dressing")
local pen = {}
local count = 0
for k = 0, 7 do
	local zk = -64.5 - 9 * k
	for _, off in { 2.25, 6.75 } do
		local zc = zk - off
		local col = if count % 2 == 0 then C.ORANGE else C.PURPLE
		B.box(pen, col, X - 0.125, 8.75, zc - 1.25, X + 0.125, 9.25, zc + 1.25)
		B.box(pen, col, X - 0.125, 8.25, zc - 0.75, X + 0.125, 8.75, zc + 0.75)
		B.box(pen, col, X - 0.125, 7.75, zc - 0.25, X + 0.125, 8.25, zc + 0.25)
		count += 1
	end
end
local pu = B.fuse(pk, "HalloweenPennants", CFrame.identity, pen, { cc = false, cq = false, showWhen = "Halloween" })
pu:SetAttribute("ParkedFrom", "Map/FestivalField/Halloween")
table.insert(out, string.format("HalloweenPennants (%d pennants, %d boxes), parked: %s; ShowWhen %s, ParkedFrom %s, D4 %s; lowest y %.3f", count, #pen, B.describe(pu), tostring(pu:GetAttribute("ShowWhen")), tostring(pu:GetAttribute("ParkedFrom")), tostring(pu:GetAttribute("D4")), pu.Position.Y - pu.Size.Y / 2))
local kids = {}
for _, c in m:GetChildren() do
	table.insert(kids, c.Name .. ":" .. c.ClassName)
end
table.sort(kids)
local CS = game:GetService("CollectionService")
table.insert(out, string.format("LanternString_Path children: %s; the Model's tags: %s, pivot %s; tags on Posts %d, Lights %d, Line %d; ParkedFrom pieces in SeasonParked: %d", table.concat(kids, ", "), table.concat(CS:GetTags(m), ","), tostring(m:GetPivot().Position), #CS:GetTags(p), #CS:GetTags(l), #CS:GetTags(n), #pk:GetChildren()))
table.insert(out, string.format("BaseParts under Map: %d before, %d after (+%d); Workspace.D4Temp left: %s", partsBefore, B.parts(map), B.parts(map) - partsBefore, tostring(workspace:FindFirstChild("D4Temp") ~= nil)))
return table.concat(out, "\n")
