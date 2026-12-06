assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-131-yard-props-read.luau (world-builder, giant-pumpkin v2 drop 4.1 ad-capture run, report 155; Edit via execute_luau, READ ONLY)
-- What stands in the stage yard around the growers' row and the podium (so a camera is not placed inside it): the grower trolleys, every Hub/Decor child, the podium's children, with positions and sizes. Writes nothing.
-- (Saved after the run, in the closing pass of this report: the code below is the call exactly as it was sent; the file was not written when the chunk ran.)
local out = {}
local function p(v: Vector3): string
	return string.format("(%.1f, %.1f, %.1f)", v.X, v.Y, v.Z)
end
local function describe(i: Instance, prefix: string)
	if i:IsA("Model") then
		local cf, size = i:GetBoundingBox()
		table.insert(out, string.format("%s%s [Model] centre %s size %s", prefix, i.Name, p(cf.Position), p(size)))
	elseif i:IsA("BasePart") then
		table.insert(out, string.format("%s%s [%s] at %s size %s", prefix, i.Name, i.ClassName, p(i.Position), p(i.Size)))
	end
end
for _, c in workspace.Map.Hub.GrowerTrolleys:GetChildren() do
	describe(c, "Trolleys/")
end
for _, c in workspace.Map.Hub.Decor:GetChildren() do
	describe(c, "Decor/")
end
for _, c in workspace.Map.Hub.Podium:GetChildren() do
	describe(c, "Podium/")
end
return table.concat(out, "\n")
