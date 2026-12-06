assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-74-marks-body-overlap.luau (world-builder, giant-pumpkin v2 drop 4.1 follow-up, report 145 item 3; Edit via execute_luau; READ ONLY; needs _G.D41 (d41-30, d41-35))
-- The BODY test of a leg is a Blockcast, which does not report a part the 2 x 5 x 2 body starts inside: a leg that STARTS in a collider passes in that direction and fails only in the reverse one (found with
-- the new C2 on a bunting pole). Every mark of the working table is checked here with a real-shape overlap (workspace:GetPartsInPart, a 2 x 5 x 2 probe lifted 0.6 over the floor, the Hub.People rigs left out):
-- which collidable parts touch the body standing on the mark. A mark whose body overlaps a part is a defect of that mark.
local D41: any = (_G :: any).D41
assert(D41 and D41.marks and D41.markOrder, "load d41-30 and d41-35 first")
local params = OverlapParams.new()
params.RespectCanCollide = true
params.FilterType = Enum.RaycastFilterType.Exclude
local probe = Instance.new("Part")
probe.Name = "WB145Probe"
probe.Anchored = true
probe.CanCollide = false
probe.CanQuery = false
probe.CanTouch = false
probe.Transparency = 1
probe.Size = Vector3.new(2, 5, 2)
probe.Parent = workspace
params.FilterDescendantsInstances = { workspace.Map.Hub.People, probe }
local out = {}
local bad = 0
for _, id in D41.markOrder do
	local m = D41.marks[id]
	probe.CFrame = CFrame.new(m.x, m.y + 0.6 + 2.5, m.z)
	local hits = workspace:GetPartsInPart(probe, params)
	if #hits > 0 then
		bad += 1
		local names = {}
		for _, h in hits do
			table.insert(names, (h:GetFullName():gsub("^Workspace%.Map%.", "")))
		end
		table.insert(out, string.format("%-8s (%6.1f, %6.1f) y %.2f: %s", id, m.x, m.z, m.y, table.concat(names, ", ")))
	end
end
probe:Destroy()
table.insert(out, string.format("%d marks checked, %d with a collidable part touching a 2 x 5 x 2 body standing on them", #D41.markOrder, bad))
return table.concat(out, "\n")
