assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-104-c2-clearance-read.luau (world-builder, giant-pumpkin v2 drop 4.1 follow-up run, report 145; Edit via execute_luau; READ ONLY: one transparent probe Part, destroyed in the same call)
-- How much room the person at the moved mark C2 (19, 1.0, -38) has: the real-shape overlap (workspace:GetPartsInPart, collidable parts only, the Hub.People rigs left out) of a square probe 5 studs tall
-- (from 0.6 to 5.6 above the floor, the body of the proofs) with sides 3, 3.5, 4 ... 8, centred on the mark; the first side that touches a collidable part, and which part. The first pick, (20, -38), is read
-- the same way for comparison. Side 3 is the proofs' body (3 x 5 x 3, a 2-stud person plus 0.5 each side); a side of 2 x clearance + 2 says how far the nearest collidable shape stands from the person's edge.
local map = workspace.Map
local probe = Instance.new("Part")
probe.Name = "WB145ClearProbe"
probe.Anchored = true
probe.CanCollide = false
probe.CanQuery = false
probe.CanTouch = false
probe.Transparency = 1
probe.Parent = workspace
local params = OverlapParams.new()
params.RespectCanCollide = true
params.FilterType = Enum.RaycastFilterType.Exclude
params.FilterDescendantsInstances = { map.Hub.People, probe }
local out = {}
local ok, err = pcall(function()
	for _, spot in { { 19, -38, "C2 as placed" }, { 20, -38, "the first pick" } } do
		local x, z, label = spot[1], spot[2], spot[3]
		local first = "none up to side 8"
		for side = 3, 8, 0.5 do
			probe.Size = Vector3.new(side, 5, side)
			probe.CFrame = CFrame.new(x, 1.0 + 0.6 + 2.5, z)
			local hits = workspace:GetPartsInPart(probe, params)
			if #hits > 0 then
				local names = {}
				for _, h in hits do
					table.insert(names, (h:GetFullName():gsub("^Workspace%.Map%.", "")))
				end
				table.sort(names)
				first = string.format("side %.1f touches %s", side, table.concat(names, ", "):sub(1, 140))
				break
			end
		end
		table.insert(out, string.format("(%d, %d) %s: %s", x, z, label, first))
	end
end)
probe:Destroy()
if not ok then
	table.insert(out, "ERROR: " .. tostring(err))
end
table.insert(out, "probe left behind: " .. tostring(workspace:FindFirstChild("WB145ClearProbe") ~= nil))
return table.concat(out, "\n")
