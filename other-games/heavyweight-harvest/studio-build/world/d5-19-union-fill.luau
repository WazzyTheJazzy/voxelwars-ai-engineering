assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d5-19-union-fill.luau (world-builder, giant-pumpkin v2 drop 5 step 0: the world audit, report 120). READ-ONLY (Edit). Writes nothing.
-- How much of its bounding box each collidable UnionOperation under Map really fills: fill = Mass / (Size.X * Size.Y * Size.Z * Density). A union with CollisionFidelity Box collides as
-- its whole bounding box, so a low fill means an invisible solid that is much bigger than what is drawn (an opening sealed, a corner that blocks, a roof that is a wall).
-- (If Mass came from the box instead, every fill would read 1.00; the control rows say which.)
local map = workspace.Map
local rows = {}
for _, d in ipairs(map:GetDescendants()) do
	if d:IsA("UnionOperation") and d.CanCollide then
		local p = d :: UnionOperation
		local density = p.CurrentPhysicalProperties.Density
		local boxVolume = p.Size.X * p.Size.Y * p.Size.Z
		local fill = p.Mass / (boxVolume * density)
		table.insert(rows, { path = string.sub(p:GetFullName(), 15), fill = fill, fid = p.CollisionFidelity.Name, size = p.Size, density = density })
	end
end
table.sort(rows, function(a, b) return a.fill < b.fill end)
local out = { "collidable unions: " .. #rows }
for _, r in ipairs(rows) do
	table.insert(out, string.format("fill %.2f | %s | %s | size (%.1f, %.1f, %.1f) | density %.2f", r.fill, r.fid, r.path, r.size.X, r.size.Y, r.size.Z, r.density))
end
return table.concat(out, "\n")
