assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-44-crowd-cells.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1; Edit via execute_luau; needs _G.D41 (d41-30, -32, -35) with D41.req from d41-42; READ ONLY apart from a probe Part in Workspace.WB141Scratch it destroys)
-- Where in the stage yard a person may stand still if zone 3 is read against ALL the required routes (the 84 stall and podium routes AND the 42 own-bed routes of the d4-98 set; report 140 measured
-- the crowd spots against the first 84 only): 1-stud cells x 30..66, z -41..41; a cell qualifies when its 3-wide body is free (GetPartsInPart, 3 x 5 x 3 at the floor + 0.6), it is 2 or more studs outside
-- the weigh-in cone, off the podium's viewing floor (x 36..52, z -28..-10), 2 or more from non-colliding decor taller than 1 stud, 4 or more from a gate opening, off the lawn and 1.5 from the flower
-- borders, 3.4 or more from the stroll loops L1..L4 (report 140's loop lines) and clear of the subject in the real weigh-in shot. Map: 'o' = qualifies against all 126 routes (hub >= 4.5, own-bed >= 4),
-- '+' = qualifies on report 140's basis only (hub >= 4.5, own-bed < 4), '.' = fails another rule, ' ' = no floor. Also lists the qualifying cells nearest each crowd spot.
local D41: any = (_G :: any).D41
assert(D41 and D41.req and D41.marks and D41.subjectAt, "load d41-30, d41-32, d41-35 and run d41-42 first")
local M = D41.marks
local out = {}
local LOOPS = {
	{ "N1", "N2", "N3", "N4", "N5", "N6", "N7", "N8", "N9", "N1" },
	{ "P1", "P2", "P3", "P4", "P5", "P1" },
	{ "S1", "S2", "S3", "S4", "S5", "S6", "S7", "S8", "S1" },
	{ "F1", "F2", "F3", "F4", "F5", "F6", "F1" },
}
local function loopDist(x: number, z: number): number
	local best = math.huge
	for _, loop in LOOPS do
		for i = 1, #loop - 1 do
			local a, b = M[loop[i]], M[loop[i + 1]]
			best = math.min(best, D41.pointSegDist(x, z, a.x, a.z, b.x, b.z))
		end
	end
	return best
end
local scratch = workspace:FindFirstChild("WB141Scratch") or Instance.new("Folder")
scratch.Name = "WB141Scratch"
scratch.Parent = workspace
local probe = Instance.new("Part")
probe.Name = "CellProbe"
probe.Size = Vector3.new(3, 5, 3)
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
local cells: { [string]: any } = {}
local t0 = os.clock()
for z = -41, 41 do
	for x = 30, 66 do
		local key = x .. "," .. z
		local f = D41.floorAt(x, z)
		local c = { ch = " " }
		cells[key] = c
		if f then
			c.ch = "."
			local viewing = x >= 36 and x <= 52 and z >= -28 and z <= -10
			if not viewing then
				local q = D41.zone3(x, z)
				if q.cone >= 2 and q.lawn > 0 and q.flower >= 1.5 and q.gate >= 4 and q.hub >= 4.5 then
					local dd = D41.decorDist(Vector3.new(x, f.Y, z), Vector3.new(x, f.Y, z))
					if (dd == nil or dd >= 2) and loopDist(x, z) >= 3.4 then
						probe.CFrame = CFrame.new(x, f.Y + 0.6 + 2.5, z)
						local blocked = false
						for _, p in workspace:GetPartsInPart(probe, op) do
							if not p:IsA("Terrain") then
								blocked = true
								break
							end
						end
						if not blocked and #D41.subjectAt(x, z, f.Y) == 0 then
							c.ch = if q.bed >= 4 then "o" else "+"
							c.bed, c.hub, c.walk = q.bed, q.hub, q.walk
						end
					end
				end
			end
		end
	end
	if z % 10 == 0 then
		task.wait()
	end
end
probe:Destroy()
table.insert(out, string.format("cells scanned in %.1f s. Map: columns x 30..66 (one per stud), rows z -41..41 (north first), every 2nd row", os.clock() - t0))
for z = -41, 41, 2 do
	local row = {}
	for x = 30, 66 do
		table.insert(row, cells[x .. "," .. z].ch)
	end
	table.insert(out, string.format("z %4d %s", z, table.concat(row)))
end
local function nearest(id: string, wantAll: boolean)
	local m = M[id]
	local best, bd = nil, math.huge
	for key, c in cells do
		if c.ch == "o" or (not wantAll and c.ch == "+") then
			local x, z = string.match(key, "^(-?%d+),(-?%d+)$")
			local d = math.sqrt((tonumber(x) - m.x) ^ 2 + (tonumber(z) - m.z) ^ 2)
			if d < bd then
				best, bd = key, d
			end
		end
	end
	return best, bd
end
for _, id in { "C2", "C5", "C6", "C7", "C8", "C9", "C10" } do
	local kAll, dAll = nearest(id, true)
	local c = kAll and cells[kAll]
	table.insert(out, string.format("%s (%.1f, %.1f): nearest cell qualifying on all 126: %s at %.1f studs%s", id, M[id].x, M[id].z, tostring(kAll), dAll, if c then string.format(" (hub %.1f own-bed %.1f walk %.1f)", c.hub, c.bed, c.walk) else ""))
end
return table.concat(out, "\n")
