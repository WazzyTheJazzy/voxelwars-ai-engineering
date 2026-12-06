assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-20-core.luau (world-builder, giant-pumpkin v2 drop 4, build step 2; Edit via execute_luau; needs d4-10-lib)
-- Stages (ServerStorage.Drop4Stage.New/FestivalField, D4 = true, no real tag) the field's skeleton:
--   FieldPath  Part 8 x 1 x 93 at (90, 0.5, -104.5)   x 86..94, z -151..-58 (overlaps FestivalPath z -61..-58)
--   BedWalk    Part 104 x 1 x 8 at (138, 0.5, -147)   x 86..190, z -151..-143
--   Entrance   (unit folder) FieldArch (union, Precise: its doorway is 9 wide), ArchSign (Part 10 x 2.5 x 0.4, face toward +Z), GateOpen (the existing leaf swung 90 degrees,
--              ShowWhen "FieldOpen"). The existing FarmGate model and the closed Gate join Entrance at install (d4-90-install), the old Edge pieces join Border.
--   Border     (unit folder, empty while staged)
-- Walk colour and material are the FestivalPath's own, so the field's paths read as the same sand.
local B = _G.D4B
assert(B, "load d4-10-lib first")
local V3 = Vector3.new
local C = B.C
local out = {}
local ff = B.proxy("FestivalField")
local existingWalk = B.map.FairPaths.FestivalPath
table.insert(out, string.format("FestivalPath: colour #%s material %s size %s", existingWalk.Color:ToHex(), existingWalk.Material.Name, tostring(existingWalk.Size)))
local sandColor, sandMaterial = existingWalk.Color, existingWalk.Material

local path = B.part(ff, "FieldPath", V3(8, 1, 93), CFrame.new(90, 0.5, -104.5), sandColor, { material = sandMaterial, cc = true })
local walk = B.part(ff, "BedWalk", V3(104, 1, 8), CFrame.new(138, 0.5, -147), sandColor, { material = sandMaterial, cc = true })
table.insert(out, B.describe(path))
table.insert(out, B.describe(walk))

local entrance = B.unitFolder(ff, "Entrance")
B.unitFolder(ff, "Border")

-- FieldArch: two posts 1 x 11 x 1 at x 85 and 95 (doorway 9 wide between their inner faces), a crossbar y 11..12.5 overhanging 0.5 each side, a finial on each end, an inner corner brace
-- under the crossbar. 12 wide x 13 tall x 1.5 deep. One union; the posts must collide and the doorway must stay open, so Precise (Box would seal it).
local arch = {}
B.box(arch, C.WOOD, 84.5, 0, -60, 85.5, 11, -59)
B.box(arch, C.WOOD, 94.5, 0, -60, 95.5, 11, -59)
B.box(arch, C.DARK, 84, 11, -60.25, 96, 12.5, -58.75)
B.box(arch, C.WOOD, 84, 12.5, -60, 85, 13, -59)
B.box(arch, C.WOOD, 95, 12.5, -60, 96, 13, -59)
B.box(arch, C.DARK, 85.5, 10, -60, 86.5, 11, -59)
B.box(arch, C.DARK, 93.5, 10, -60, 94.5, 11, -59)
local t0 = os.clock()
local archU = B.fuse(entrance, "FieldArch", CFrame.identity, arch, { collision = Enum.CollisionFidelity.PreciseConvexDecomposition, cc = true })
table.insert(out, string.format("%s (%d boxes, %.2fs)", B.describe(archU), #arch, os.clock() - t0))

-- ArchSign: its Front face (local -Z) looks toward +Z, the north walk; SeasonService writes Text.FieldTitle into SignGui.TitleLabel later (the GUI is the experience-designer's)
local sign = B.part(entrance, "ArchSign", V3(10, 2.5, 0.4), CFrame.new(90, 13.5, -59.2) * CFrame.Angles(0, math.rad(180), 0), C.WOOD, { cc = false })
table.insert(out, B.describe(sign) .. string.format(" front looks %s", tostring(sign.CFrame.LookVector))) -- the Front face looks along the part's LookVector (+Z)

-- GateOpen: a copy of the existing closed leaf (10 x 3.5 x 0.5), swung 90 degrees about the west post and standing open inside the field, just outside the arch's west post
local leaf = B.map.FestivalField.Edge.FarmGate:FindFirstChild("Gate") or B.map.FestivalField:FindFirstChild("Gate", true)
assert(leaf and leaf:IsA("UnionOperation"), "the closed Gate leaf was not found")
local open = leaf:Clone()
open.Name = "GateOpen"
open.CFrame = CFrame.new(83.75, 2.25, -63.5) * CFrame.Angles(0, math.rad(90), 0)
open.Anchored = true
B.finish(open, { showWhen = "FieldOpen" })
open.Parent = entrance
table.insert(out, B.describe(open) .. " (clone of " .. leaf:GetFullName() .. ")")
return table.concat(out, "\n")
