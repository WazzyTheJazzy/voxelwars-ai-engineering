assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-37-field-obstacles.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1; Edit via execute_luau; READ ONLY apart from a probe Part in Workspace.WB141Scratch it destroys; needs _G.D41 from d41-30)
-- What blocks a 2 x 5 x 2 body, as a 1-stud occupancy map ('#' a collidable part's REAL shape meets the body standing at that cell with its feet at the local floor + 0.6, '.' free, ' ' no floor).
-- GetPartsInPart with a probe Part, never GetPartBoundsInBox (that sees a union's bounding box: the lantern garland's Posts union is 91.5 x 10 x 10.5 and a bounding-box query sees one solid block;
-- report 140 made the same point about BuntingPoleColliders). The Hub.People rigs are excluded.
--   window (a): the BedWalk's west end and the strip west of Bed4: x 86..134, z -158..-140
--   window (b): the race boards: x 92..110, z -126..-92
-- Also lists the BaseParts of the lantern garland and the race boards (centre, size, fidelity).
local D41: any = (_G :: any).D41
assert(D41, "run d41-30-proof-lib first")
local out = {}
local scratch = workspace:FindFirstChild("WB141Scratch") or Instance.new("Folder")
scratch.Name = "WB141Scratch"
scratch.Parent = workspace
local probe = Instance.new("Part")
probe.Name = "OccupancyProbe"
probe.Size = Vector3.new(2, 5, 2)
probe.Anchored = true
probe.CanCollide = false
probe.CanQuery = false
probe.CanTouch = false
probe.Transparency = 1
probe.Parent = scratch
local op = OverlapParams.new()
op.FilterType = Enum.RaycastFilterType.Exclude
local ex: { Instance } = { scratch }
local people = workspace.Map.Hub:FindFirstChild("People")
if people then
	table.insert(ex, people)
end
op.FilterDescendantsInstances = ex
op.RespectCanCollide = true
local function window(title: string, x0: number, x1: number, z0: number, z1: number)
	table.insert(out, `== {title}: x {x0}..{x1} (columns, one per stud), z {z0}..{z1} (rows, north first)`)
	local names: { [string]: boolean } = {}
	for z = z0, z1 do
		local row = {}
		for x = x0, x1 do
			local f = D41.floorAt(x, z)
			if not f then
				table.insert(row, " ")
			else
				probe.CFrame = CFrame.new(x, f.Y + 0.6 + 2.5, z)
				local blocked = false
				for _, p in workspace:GetPartsInPart(probe, op) do
					if not p:IsA("Terrain") then
						blocked = true
						names[p:GetFullName():gsub("^Workspace%.Map%.", "")] = true
					end
				end
				table.insert(row, if blocked then "#" else ".")
			end
		end
		table.insert(out, string.format("z %4d %s", z, table.concat(row)))
	end
	local list = {}
	for n in names do
		table.insert(list, n)
	end
	table.sort(list)
	table.insert(out, "parts met: " .. table.concat(list, ", "))
end
window("BedWalk west end, strip west of Bed4 (column 1 = x 86)", 86, 134, -158, -140)
window("race boards (column 1 = x 92)", 92, 110, -126, -92)
probe:Destroy()
for _, path in { "FestivalField.Decor.LanternGarland_Walk", "FestivalField.PrizeRaceBoard", "FestivalField.WeekRaceBoard" } do
	local inst = workspace.Map
	for seg in string.gmatch(path, "[^.]+") do
		inst = inst:FindFirstChild(seg)
	end
	table.insert(out, path .. ":")
	for _, d in inst:GetDescendants() do
		if d:IsA("BasePart") then
			table.insert(out, string.format("   %s pos (%.2f, %.2f, %.2f) size (%.2f, %.2f, %.2f) cc=%s fid=%s", d.Name, d.Position.X, d.Position.Y, d.Position.Z, d.Size.X, d.Size.Y, d.Size.Z, tostring(d.CanCollide), if d:IsA("UnionOperation") then d.CollisionFidelity.Name else "-"))
		end
	end
end
return table.concat(out, "\n")
