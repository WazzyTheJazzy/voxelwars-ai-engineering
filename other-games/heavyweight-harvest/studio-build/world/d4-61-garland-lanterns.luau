assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-61-garland-lanterns.luau (world-builder, giant-pumpkin v2 drop 4, follow-up 109, item 3; Edit via execute_luau; needs _G.D4B (d4-10-lib) and the field APPLIED, Layout "Drop4")
-- From the walk at player height (the open-3 and halloween-4 captures of report 104) LanternGarland_Walk's all-Neon Lights union read as one continuous cream bar down the middle of
-- the walk with a cream crossbar at each gantry: a glowing cross, not a string of lanterns. Rebuilt in place inside the same Model (name, tag SeasonalDecor and Posts unchanged):
--   Lights  (same name, all-Neon union, CanCollide false, CanQuery false) now ONLY the 15 lantern glasses: 0.75 x 1 x 0.75 Neon #ffc46b at y 8..9, on the centre line z -147, spaced about
--           5 studs, five in each span between the gantries at x 100, 131, 161, 190 (none under a beam)
--   Beams   (NEW, SmoothPlastic union, CanCollide false, CanQuery false, CastShadow false): a dark wood beam across the walk at each gantry (1 wide x 0.5 tall, y 9..9.5, z -152..-142, under the
--           posts' caps), a thin dark line (0.25 x 0.25 at y 9.25..9.5, z -147) from the first gantry to the last, and on each lantern a cap (1 x 0.25 x 1 at y 9..9.25, touching the line)
--           and a foot (0.75 x 0.25 x 0.75 at y 7.75..8). Dark brown #6e4527 beams, #5b3a24 line, caps and feet.
-- The dark line and beams cannot join the Posts union (it collides and they must not) nor the Neon one (one material per union), so Beams is +1 part. The lowest point of any non-colliding
-- piece over the walk is the feet at y 7.75 (the old lamps hung to y 8): 7 studs or more holds (decision 11's clause: no non-colliding decor under 7 studs within 4 studs of a route).
local B = _G.D4B
assert(B, "load d4-10-lib first")
local C = B.C
local map = workspace.Map
assert(map:GetAttribute("Layout") == "Drop4", "the field must be applied (Layout Drop4)")
local m = map.FestivalField.Decor.LanternGarland_Walk
local out = {}
local partsBefore = B.parts(map)
local oldLights = m:FindFirstChild("Lights")
if oldLights then
	table.insert(out, string.format("old Lights: %s at (%.2f, %.2f, %.2f) size (%.2f, %.2f, %.2f)", oldLights.ClassName, oldLights.Position.X, oldLights.Position.Y, oldLights.Position.Z, oldLights.Size.X, oldLights.Size.Y, oldLights.Size.Z))
end

local GX = { 100, 131, 161, 190 }
local LX = { 105, 110.5, 115.5, 120.5, 126, 136, 141, 146, 151, 156, 166, 171, 175.5, 180.5, 185 } -- five lanterns in each of the three spans
local beams, lights = {}, {}
for _, gx in GX do
	B.box(beams, C.DARK, gx - 0.5, 9, -152, gx + 0.5, 9.5, -142)
end
B.box(beams, C.SOIL, 100, 9.25, -147.125, 190, 9.5, -146.875)
for _, lx in LX do
	B.box(beams, C.SOIL, lx - 0.5, 9, -147.5, lx + 0.5, 9.25, -146.5)
	B.box(lights, C.LANTERN, lx - 0.375, 8, -147.375, lx + 0.375, 9, -146.625)
	B.box(beams, C.SOIL, lx - 0.375, 7.75, -147.375, lx + 0.375, 8, -146.625)
end
local t0 = os.clock()
local l = B.fuse(m, "Lights", CFrame.identity, lights, { material = Enum.Material.Neon, cc = false, cq = false, shadow = false })
local b = B.fuse(m, "Beams", CFrame.identity, beams, { cc = false, cq = false, shadow = false })
table.insert(out, string.format("Lights (%d boxes) and Beams (%d boxes) %.2fs", #lights, #beams, os.clock() - t0))
for _, u in { l, b } do
	table.insert(out, string.format("  %s: %s cq=%s shadow=%s material %s; lowest y %.3f, highest y %.3f", u.Name, B.describe(u), tostring(u.CanQuery), tostring(u.CastShadow), u.Material.Name, u.Position.Y - u.Size.Y / 2, u.Position.Y + u.Size.Y / 2))
end
local kids = {}
for _, c in m:GetChildren() do
	table.insert(kids, c.Name .. ":" .. c.ClassName)
end
table.sort(kids)
local CS = game:GetService("CollectionService")
table.insert(out, string.format("LanternGarland_Walk children: %s; the Model's tags: %s; tags on Lights %d, Beams %d; D4: %s, %s", table.concat(kids, ", "), table.concat(CS:GetTags(m), ","), #CS:GetTags(l), #CS:GetTags(b), tostring(l:GetAttribute("D4")), tostring(b:GetAttribute("D4"))))
table.insert(out, string.format("BaseParts under Map: %d before, %d after (+%d)", partsBefore, B.parts(map), B.parts(map) - partsBefore))
table.insert(out, "Workspace.D4Temp left: " .. tostring(workspace:FindFirstChild("D4Temp") ~= nil))
return table.concat(out, "\n")
