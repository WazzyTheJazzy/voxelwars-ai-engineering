assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-46-check-points.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1; Edit via execute_luau; needs _G.D41 (d41-30, -32, -35) with D41.req from d41-42; READ ONLY apart from a probe Part in Workspace.WB141Scratch it destroys)
-- Every rule a still-standing mark must meet, for a list of { id, x, z } points: hub / own-bed / walk-bed distance to the required routes, lawn, flower borders, cone margin, gate opening, 3-wide body free
-- (GetPartsInPart 3 x 5 x 3), nearest non-colliding decor taller than 1 stud, distance to the stroll loops L1..L4, the subject rule, and the distance to the other standing marks. Used to choose the crowd spots.
local POINTS = {
	{ "C9a", 53.5, -27.5 },
	{ "C9b", 54, -28 },
	{ "C9c", 53, -28 },
	{ "C10a", 57, -32 },
	{ "C10b", 58, -32 },
	{ "C10c", 57.5, -31.5 },
	{ "C10d", 58, -31 },
}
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
for _, p in POINTS do
	local x, z = p[2], p[3]
	local f = D41.floorAt(x, z)
	if not f then
		table.insert(out, p[1] .. ": no floor")
	else
		local q = D41.zone3(x, z)
		local dd, dn = D41.decorDist(Vector3.new(x, f.Y, z), Vector3.new(x, f.Y, z))
		probe.CFrame = CFrame.new(x, f.Y + 0.6 + 2.5, z)
		local blockers = {}
		for _, part in workspace:GetPartsInPart(probe, op) do
			if not part:IsA("Terrain") then
				table.insert(blockers, part.Name)
			end
		end
		local sub = D41.subjectAt(x, z, f.Y)
		local others = {}
		for _, id in D41.markOrder do
			local m = M[id]
			if (m.kind == "Gather" or m.kind == "Tend" or m.kind == "Home") and m.x ~= x then
				local d = math.sqrt((m.x - x) ^ 2 + (m.z - z) ^ 2)
				if d < 6 then
					table.insert(others, string.format("%s %.1f", id, d))
				end
			end
		end
		table.insert(out, string.format("%-5s (%5.1f, %6.1f) y %.2f | hub %.1f own %.1f walk %.1f | lawn %.1f flower %.1f cone %.1f gate %.1f | free3 %s | decor %s | loops %.1f | subject [%s] | near standing: %s", p[1], x, z, f.Y, q.hub, q.bed, q.walk, q.lawn, q.flower, q.cone, q.gate, if #blockers == 0 then "yes" else table.concat(blockers, ","), if dd then string.format("%.1f", dd) else "none", loopDist(x, z), table.concat(sub, ","), table.concat(others, ", ")))
	end
end
probe:Destroy()
return table.concat(out, "\n")
