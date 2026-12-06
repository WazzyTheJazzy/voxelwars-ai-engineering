assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- what is under the raised BedSigns (rays straight down from just inside each sign's bottom edge; read only)
local ff = workspace.Map.FestivalField
local out = {}
local ownBand = {}
for k = 1, 6 do
	local s = ff.PrizeBeds["Bed" .. k].BedSign :: BasePart
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { s }
	local row = {}
	for _, dx in { -2.9, 0, 2.9 } do
		local origin = Vector3.new(s.Position.X + dx, s.Position.Y - 1.45, s.Position.Z) -- 0.05 above the sign's bottom face
		local hit = workspace:Raycast(origin, Vector3.new(0, -3, 0), params)
		table.insert(row, string.format("x%+.1f: %s", dx, if hit then string.format("%s top y %.2f (gap under the board %.2f)", (hit.Instance:GetFullName():gsub("^Workspace%.Map%.", "")), hit.Position.Y, (s.Position.Y - 1.5) - hit.Position.Y) else "nothing within 3"))
	end
	table.insert(out, string.format("Bed%d sign bottom y %.2f: %s", k, s.Position.Y - s.Size.Y / 2, table.concat(row, " | ")))
end
local walk: any = ff.BedWalk
table.insert(out, string.format("BedWalk %s at (%.1f, %.1f, %.1f) size (%.1f, %.1f, %.1f)", walk.ClassName, walk.Position.X, walk.Position.Y, walk.Position.Z, walk.Size.X, walk.Size.Y, walk.Size.Z))
return table.concat(out, "\n")
