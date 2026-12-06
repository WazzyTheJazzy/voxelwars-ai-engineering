assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-83-bed-sign-stakes.luau (world-builder, giant-pumpkin v2 drop 4, follow-up 113, item 1; Edit via execute_luau; needs _G.D4B (d4-10-lib) and the field APPLIED, Layout "Drop4")
-- The six BedSigns were raised in follow-up 112 (centre y 2.0, board y 0.5..3.5) and now clear the lawn (terrain top y 0.02) by 0.48 stud. ONE new union, FestivalField.PrizeBeds.BedSignStakes,
-- holds twelve stakes, two under each board's ends: each 0.5 wide (x) and as thick as the board (0.4, z: flush with both faces), inset 0.25 from the board's end, from y 0 (below the terrain
-- surface) up to 0.1 stud INSIDE the board's bottom edge (y 0.6), so there is no seam. SmoothPlastic, the signs' own wood colour (WOOD #8a5a35, which is every BedSign's Color), CanCollide,
-- CanQuery and CanTouch false, no tag, D4 marker (D4B.fuse). The boards are not rebuilt and not moved: their SignGuis are only COUNTED before and after (instances, parent, Face, Enabled).
-- The positions are read from the six signs, so a sign that is not at centre y 2.0 or not axis aligned stops the chunk. Re-running replaces the union (D4B.fuse destroys a same-named child).
-- +1 part: Map 823 -> 824.
local B = _G.D4B
assert(B, "load d4-10-lib first")
local C = B.C
local map = workspace.Map
assert(map:GetAttribute("Layout") == "Drop4", "the field must be applied (Layout Drop4)")
local ff = map.FestivalField
local pb = ff.PrizeBeds
local out = {}
local partsBefore = B.parts(map)
local function guiState(s: BasePart): string
	local g = s:FindFirstChild("SignGui") :: SurfaceGui?
	if not g then
		return "no SignGui"
	end
	return string.format("%d instances, parent %s, Face %s, Enabled %s", #g:GetDescendants(), g.Parent and g.Parent.Name or "nil", g.Face.Name, tostring(g.Enabled))
end
local before = {}
local stakes = {}
local lo, hi = Vector3.new(math.huge, math.huge, math.huge), Vector3.new(-math.huge, -math.huge, -math.huge)
for k = 1, 6 do
	local sign = pb["Bed" .. k].BedSign :: BasePart
	before[k] = guiState(sign)
	assert(math.abs(sign.Position.Y - 2) < 0.001, `Bed{k}.BedSign is at y {sign.Position.Y}, not 2.0: the signs were raised in follow-up 112`)
	assert(math.abs(sign.CFrame.LookVector.Z) > 0.999, `Bed{k}.BedSign is not axis aligned`)
	local cx, cz = sign.Position.X, sign.Position.Z
	local halfX, halfZ = sign.Size.X / 2, sign.Size.Z / 2
	local bottom = sign.Position.Y - sign.Size.Y / 2 -- 0.5
	for _, side in { -1, 1 } do
		local xEnd = cx + side * halfX
		local x0, x1 = xEnd - side * 0.75, xEnd - side * 0.25
		B.box(stakes, C.WOOD, x0, 0, cz - halfZ, x1, bottom + 0.1, cz + halfZ)
		lo = Vector3.new(math.min(lo.X, x0, x1), math.min(lo.Y, 0), math.min(lo.Z, cz - halfZ))
		hi = Vector3.new(math.max(hi.X, x0, x1), math.max(hi.Y, bottom + 0.1), math.max(hi.Z, cz + halfZ))
	end
end
local t0 = os.clock()
local u = B.fuse(pb, "BedSignStakes", CFrame.identity, stakes, { cc = false, cq = false, ct = false })
local tags = game:GetService("CollectionService"):GetTags(u)
table.insert(out, string.format("BedSignStakes (%d stakes) in %.2fs: %s %s %s, Color #%s, UsePartColor %s, cc=%s cq=%s ct=%s CastShadow %s, tags %d, D4 %s, parent %s", #stakes, os.clock() - t0, u.ClassName, u.Material.Name, if u:IsA("UnionOperation") then u.CollisionFidelity.Name else "-", u.Color:ToHex(), tostring(if u:IsA("UnionOperation") then u.UsePartColor else "-"), tostring(u.CanCollide), tostring(u.CanQuery), tostring(u.CanTouch), tostring(u.CastShadow), #tags, tostring(u:GetAttribute("D4")), u.Parent and u.Parent.Name or "nil"))
local bmin, bmax = u.Position - u.Size / 2, u.Position + u.Size / 2
local match = (bmin - lo).Magnitude < 0.01 and (bmax - hi).Magnitude < 0.01
table.insert(out, string.format("   bounding box x %.3f..%.3f, y %.3f..%.3f, z %.3f..%.3f (the boxes' own: x %.3f..%.3f, y %.3f..%.3f, z %.3f..%.3f -> %s); size %.2f x %.2f x %.2f", bmin.X, bmax.X, bmin.Y, bmax.Y, bmin.Z, bmax.Z, lo.X, hi.X, lo.Y, hi.Y, lo.Z, hi.Z, if match then "PASS" else "FAIL", u.Size.X, u.Size.Y, u.Size.Z))
local rows = {}
for i, b in stakes do
	table.insert(rows, string.format("%d: x %.2f..%.2f z %.2f..%.2f y %.2f..%.2f", i, b[2], b[5], b[4], b[7], b[3], b[6]))
end
table.insert(out, "   stakes: " .. table.concat(rows, " | "))
for k = 1, 6 do
	local sign = pb["Bed" .. k].BedSign :: BasePart
	local after = guiState(sign)
	table.insert(out, string.format("   Bed%d.BedSign at (%.2f, %.2f, %.2f) y %.2f..%.2f: SignGui before: %s; after: %s -> %s", k, sign.Position.X, sign.Position.Y, sign.Position.Z, sign.Position.Y - sign.Size.Y / 2, sign.Position.Y + sign.Size.Y / 2, before[k], after, if before[k] == after then "unchanged" else "CHANGED"))
end
table.insert(out, string.format("BaseParts under Map: %d before, %d after (+%d); Workspace.D4Temp left: %s", partsBefore, B.parts(map), B.parts(map) - partsBefore, tostring(workspace:FindFirstChild("D4Temp") ~= nil)))
return table.concat(out, "\n")
