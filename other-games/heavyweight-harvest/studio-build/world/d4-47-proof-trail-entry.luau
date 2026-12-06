assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-47-proof-trail-entry.luau (world-builder, giant-pumpkin v2 drop 4, build step 2; Edit, READ ONLY apart from the dressing it switches; needs _G.D4Install)
-- Where does each Trail route (each patch's gate front to its own bed's TendAnchor, the Trail agent) enter the field? The Bounds are x 78..208, z -186..-58, the gate opening is x 85..95 at
-- z -58.5. Finding of 2026-10-15 (open dressing): Patch2, 3, 5 and 6 enter between (97.6, -56.1) and (99.5, -59.6) (through the south CornRing, 3.6 studs east of the gate's east post),
-- Patch1 and 4 through the west CornRing at x 78: the border corn is non-colliding decor, so the shortest navmesh path cuts through it and none of the 6 routes uses the gate or the arch.
local D = _G.D4Install
assert(D, "run d4-90-install first")
local PFS = game:GetService("PathfindingService")
local map = workspace.Map
local ff = map.FestivalField
local AGENT = { AgentRadius = 2, AgentHeight = 5, AgentCanJump = false, WaypointSpacing = 4 }
local feetY = 1.1
local GF = { Vector3.new(-44, feetY, -45), Vector3.new(0, feetY, -45), Vector3.new(44, feetY, -45), Vector3.new(-44, feetY, 45), Vector3.new(0, feetY, 45), Vector3.new(44, feetY, 45) }
local out = { D.dress("open"):split("\n")[1] }
local function goalOf(anchor: BasePart): Vector3
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { anchor }
	local hit = workspace:Raycast(anchor.Position + Vector3.new(0, 6, 0), Vector3.new(0, -12, 0), params)
	return if hit then hit.Position else anchor.Position
end
for n = 1, 6 do
	local goal = goalOf(ff.PrizeBeds["Bed" .. n].TendAnchor)
	local path = PFS:CreatePath(AGENT)
	path:ComputeAsync(GF[n], goal)
	local wps = path:GetWaypoints()
	local entry = "none"
	for i = 2, #wps do
		local a, b = wps[i - 1].Position, wps[i].Position
		local function inField(p: Vector3): boolean
			return p.X >= 78 and p.X <= 208 and p.Z <= -58 and p.Z >= -186
		end
		if not inField(a) and inField(b) then
			entry = string.format("enters the Bounds between (%.1f, %.1f) and (%.1f, %.1f)", a.X, a.Z, b.X, b.Z)
			break
		end
	end
	local onPath = 0
	for _, w in wps do
		local p = w.Position
		if (p.X >= 86 and p.X <= 94 and p.Z <= -58 and p.Z >= -151) or (p.Z <= -143 and p.Z >= -151 and p.X >= 86 and p.X <= 190) then
			onPath += 1
		end
	end
	table.insert(out, string.format("Patch%d gate front: %d waypoints, %d on FieldPath/BedWalk; %s", n, #wps, onPath, entry))
end
table.insert(out, D.dress("preopen"):split("\n")[1])
return table.concat(out, "\n")
