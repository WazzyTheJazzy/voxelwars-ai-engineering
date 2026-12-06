assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-60-arch-crossbar.luau (world-builder, giant-pumpkin v2 drop 4, follow-up 109, item 2; Edit via execute_luau; needs _G.D4B (d4-10-lib) and the field APPLIED, Layout "Drop4")
-- Deviation 9 of report 104: the FieldArch's crossbar collided like its posts, so a jump straight up through the doorway could touch it at the apex. The arch is now two pieces in
-- Workspace.Map.FestivalField.Entrance, patched in place (the staged build of d4-20 is superseded; undo carries both pieces with the Entrance unit folder):
--   FieldArch          same name, class (UnionOperation) and parent: the two posts only (x 84.5..85.5 and 94.5..95.5, y 0..11, z -60..-59), one PreciseConvexDecomposition union that
--                      collides; the doorway is 9 wide (x 85.5..94.5) and open
--   FieldArchCrossbar  new sibling: the crossbar (y 11..12.5, x 84..96, z -60.25..-58.75), its two finials (to y 13) and the two inner corner braces (y 10..11): one SmoothPlastic union,
--                      CanCollide false, CanQuery false, no tag, no ShowWhen; everything above y 10 is now inert, so nothing in the doorway can be bumped
-- B.fuse destroys a child of the same name before it builds, so the old FieldArch is replaced; both new unions carry D4 = true like the rest of the unit. +1 part.
local B = _G.D4B
assert(B, "load d4-10-lib first")
local C = B.C
local map = workspace.Map
assert(map:GetAttribute("Layout") == "Drop4", "the field must be applied (Layout Drop4)")
local entrance = map.FestivalField.Entrance
local out = {}
local old = entrance:FindFirstChild("FieldArch")
if old then
	table.insert(out, string.format("old FieldArch: %s %s at (%.2f, %.2f, %.2f) size (%.2f, %.2f, %.2f)", old.ClassName, (old :: any).CollisionFidelity.Name, old.Position.X, old.Position.Y, old.Position.Z, old.Size.X, old.Size.Y, old.Size.Z))
end
local partsBefore = B.parts(map)

local posts, top = {}, {}
B.box(posts, C.WOOD, 84.5, 0, -60, 85.5, 11, -59)
B.box(posts, C.WOOD, 94.5, 0, -60, 95.5, 11, -59)
B.box(top, C.DARK, 84, 11, -60.25, 96, 12.5, -58.75) -- the crossbar, overhanging 0.5 each side
B.box(top, C.WOOD, 84, 12.5, -60, 85, 13, -59) -- a finial on each end
B.box(top, C.WOOD, 95, 12.5, -60, 96, 13, -59)
B.box(top, C.DARK, 85.5, 10, -60, 86.5, 11, -59) -- the inner corner braces under the crossbar
B.box(top, C.DARK, 93.5, 10, -60, 94.5, 11, -59)
local t0 = os.clock()
local archU = B.fuse(entrance, "FieldArch", CFrame.identity, posts, { collision = Enum.CollisionFidelity.PreciseConvexDecomposition, cc = true })
local crossU = B.fuse(entrance, "FieldArchCrossbar", CFrame.identity, top, { cc = false, cq = false })
table.insert(out, string.format("FieldArch (%d boxes): %s", #posts, B.describe(archU)))
table.insert(out, string.format("FieldArchCrossbar (%d boxes, %.2fs): %s cq=%s", #top, os.clock() - t0, B.describe(crossU), tostring(crossU.CanQuery)))
local names = {}
for _, c in entrance:GetChildren() do
	table.insert(names, c.Name .. ":" .. c.ClassName)
end
table.sort(names)
table.insert(out, "Entrance children: " .. table.concat(names, ", "))
table.insert(out, string.format("tags on the two pieces: %d and %d; ShowWhen: %s and %s; D4: %s and %s", #game:GetService("CollectionService"):GetTags(archU), #game:GetService("CollectionService"):GetTags(crossU), tostring(archU:GetAttribute("ShowWhen")), tostring(crossU:GetAttribute("ShowWhen")), tostring(archU:GetAttribute("D4")), tostring(crossU:GetAttribute("D4"))))
table.insert(out, string.format("BaseParts under Map: %d before, %d after (+%d)", partsBefore, B.parts(map), B.parts(map) - partsBefore))
table.insert(out, "Workspace.D4Temp left: " .. tostring(workspace:FindFirstChild("D4Temp") ~= nil))
return table.concat(out, "\n")
