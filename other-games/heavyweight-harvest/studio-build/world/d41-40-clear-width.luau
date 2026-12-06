assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d41-40-clear-width.luau (world-builder, giant-pumpkin v2 drop 4.1 build step 1; Edit via execute_luau; needs _G.D41 (d41-30); READ ONLY apart from a probe Part in Workspace.WB141Scratch it destroys)
-- Which collidable part stops a 4-wide agent (the Trail's radius 2) where a 2-wide body passes: a 4 x 5 x 4 probe (GetPartsInPart, RespectCanCollide, real shapes, the Hub.People rigs excluded) moved along
-- each leg of PAIRS every 1 stud; prints the first point of every run of hits with the part names. (Found while a leg planned 1.14 times the straight line in one direction only.)
local PAIRS = {
	{ "XV2a>R2", 100, -85, 89, -92 },
	{ "XV2a>R7", 100, -85, 91.5, -92 },
}
local D41: any = (_G :: any).D41
assert(D41, "run d41-30-proof-lib first")
local out = {}
local scratch = workspace:FindFirstChild("WB141Scratch") or Instance.new("Folder")
scratch.Name = "WB141Scratch"
scratch.Parent = workspace
local probe = Instance.new("Part")
probe.Name = "WidthProbe"
probe.Size = Vector3.new(4, 5, 4)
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
for _, p in PAIRS do
	local a = Vector3.new(p[2], 0, p[3])
	local b = Vector3.new(p[4], 0, p[5])
	local len = (b - a).Magnitude
	local hits = {}
	for i = 0, math.ceil(len) do
		local pt = a:Lerp(b, i / math.ceil(len))
		local f = D41.floorAt(pt.X, pt.Z)
		if f then
			probe.CFrame = CFrame.new(pt.X, f.Y + 0.6 + 2.5, pt.Z)
			local names = {}
			for _, part in workspace:GetPartsInPart(probe, op) do
				if not part:IsA("Terrain") then
					table.insert(names, (part:GetFullName():gsub("^Workspace%.Map%.", "")))
				end
			end
			if #names > 0 then
				table.insert(hits, string.format("(%.1f, %.1f) floor %.2f: %s", pt.X, pt.Z, f.Y, table.concat(names, ", ")))
			end
		end
	end
	table.insert(out, string.format("%s (%.1f studs): %d of %d probes hit%s", p[1], len, #hits, math.ceil(len) + 1, if #hits > 0 then " | " .. table.concat(hits, " | ") else ""))
end
probe:Destroy()
return table.concat(out, "\n")
