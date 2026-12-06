assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-45-crowd-candidates.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1; Edit via execute_luau; needs _G.D41 (d41-30, -32, -35) with D41.req from d41-42; READ ONLY apart from a probe Part in Workspace.WB141Scratch it destroys)
-- Half-stud candidates for the crowd spots C5..C10 under the same rules as d41-44 (3-wide body free, >= 2 outside the cone, off the viewing floor, >= 2 from decor, gate >= 4, off lawn and flowers, >= 3.4 from
-- the loops, no subject overlap, hub >= 4.5 AND own-bed >= 4.2), in the windows around the old spots, with the 5 nearest to the old spot printed (distance moved, hub / own-bed / walk-bed, cone margin).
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
local function qualifies(x: number, z: number): any?
	local f = D41.floorAt(x, z)
	if not f then
		return nil
	end
	if x >= 36 and x <= 52 and z >= -28 and z <= -10 then
		return nil
	end
	local q = D41.zone3(x, z)
	if not (q.cone >= 2 and q.lawn > 0 and q.flower >= 1.5 and q.gate >= 4 and q.hub >= 4.5 and q.bed >= 4.2) then
		return nil
	end
	local dd = D41.decorDist(Vector3.new(x, f.Y, z), Vector3.new(x, f.Y, z))
	if dd ~= nil and dd < 2 then
		return nil
	end
	if loopDist(x, z) < 3.4 then
		return nil
	end
	probe.CFrame = CFrame.new(x, f.Y + 0.6 + 2.5, z)
	for _, p in workspace:GetPartsInPart(probe, op) do
		if not p:IsA("Terrain") then
			return nil
		end
	end
	if #D41.subjectAt(x, z, f.Y) > 0 then
		return nil
	end
	return q
end
local WINDOWS = {
	{ "C5", 43, 50, 20, 27 },
	{ "C6", 46, 54, 22, 30 },
	{ "C7", 54, 66, 29, 41 },
	{ "C8", 56, 66, 30, 41 },
	{ "C9", 46, 62, -37, -26 },
	{ "C10", 48, 62, -37, -26 },
}
local t0 = os.clock()
for _, w in WINDOWS do
	local m = M[w[1]]
	local list = {}
	for xi = w[2] * 2, w[3] * 2 do
		for zi = w[4] * 2, w[5] * 2 do
			local x, z = xi / 2, zi / 2
			local q = qualifies(x, z)
			if q then
				table.insert(list, { x = x, z = z, d = math.sqrt((x - m.x) ^ 2 + (z - m.z) ^ 2), q = q })
			end
		end
	end
	table.sort(list, function(a, b)
		return a.d < b.d
	end)
	local t = {}
	for i = 1, math.min(5, #list) do
		local c = list[i]
		table.insert(t, string.format("(%.1f, %.1f) moved %.1f [hub %.1f own %.1f walk %.1f cone %.1f]", c.x, c.z, c.d, c.q.hub, c.q.bed, c.q.walk, c.q.cone))
	end
	table.insert(out, string.format("%s (%.1f, %.1f): %d qualifying half-stud cells in the window; nearest: %s", w[1], m.x, m.z, #list, table.concat(t, " | ")))
	task.wait()
end
probe:Destroy()
table.insert(out, string.format("%.1f s", os.clock() - t0))
return table.concat(out, "\n")
