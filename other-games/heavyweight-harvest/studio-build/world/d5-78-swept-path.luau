assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d5-78-swept-path.luau (world-builder, giant-pumpkin v2 Drop 5.1, report 241 follow-up; Edit via execute_luau; READ ONLY, one scratch probe part that it destroys)
-- The swept-path proof of report 239 section 5.1 for the Tractor Pull: a moving copy's nose reaches x 9.75 at the 50-ft line (1 ft = 1 stud, 0 ft is the sled's front at x 66), so each lane's box, x 9..70,
-- y 0..6, z laneZ +- 2.5, must be free of collidable or VISIBLE parts. Lanes at z -126, -134, -142 (Workspace.Map.Countryside.Near.PullLanes).
--   OWN     the lane's own idle Tractor<k> and Sled<k> are not obstacles: each client hides a busy lane's idle set and draws the moving copy from the same start
--   FLAT    a part whose top is 0.3 or less over the ground is a ground marking (the chalk lines and the distance chalk), not an obstacle
--   TEST    (1) every BasePart of the workspace that is collidable or visible and whose bounding box meets the box is listed; (2) the ones that can be queried are judged by their own geometry (a Precise union
--           such as the bunting's posts, which has an empty gap between its two posts, by that geometry; a Box union by its box) with GetPartsInPart on a probe; (3) the ones that cannot be queried stay
--           judged by their bounding box (the conservative answer)
--   GROUND  the terrain under the box, a ray down at every 3 studs of x and five z offsets: its least and greatest height (the wheels follow the ground, so a bump above 0.25 would show)
--   WEST    the first collidable, queryable part met by a ray from (9, 1.5, laneZ) toward -X (how far the field goes beyond the nose)
-- It prints the verdict SWEPT PATH: PASS or the failing lanes. Needs nothing else; changes nothing.
local MAP = workspace:WaitForChild("Map")
local LANES: { { number } } = { { 1, -126 }, { 2, -134 }, { 3, -142 } }
local X0, X1, Y0, Y1, HALF = 9, 70, 0, 6, 2.5
local FLAT_TOP = 0.3
local GROUND_BUMP = 0.25

local pull = MAP.Countryside.Near:FindFirstChild("PullLanes")
assert(pull, "Workspace.Map.Countryside.Near.PullLanes is missing: apply B04 first")

local function extents(p: BasePart): (number, number, number, number, number, number)
	local cf, s = p.CFrame, p.Size
	local r, u, l = cf.RightVector, cf.UpVector, cf.LookVector
	local hx = (math.abs(r.X) * s.X + math.abs(u.X) * s.Y + math.abs(l.X) * s.Z) / 2
	local hy = (math.abs(r.Y) * s.X + math.abs(u.Y) * s.Y + math.abs(l.Y) * s.Z) / 2
	local hz = (math.abs(r.Z) * s.X + math.abs(u.Z) * s.Y + math.abs(l.Z) * s.Z) / 2
	return cf.X - hx, cf.X + hx, cf.Y - hy, cf.Y + hy, cf.Z - hz, cf.Z + hz
end
local function short(inst: Instance): string
	return (string.gsub(inst:GetFullName(), "^Workspace%.Map%.", ""))
end

local terrainOnly = RaycastParams.new()
terrainOnly.FilterType = Enum.RaycastFilterType.Include
terrainOnly.FilterDescendantsInstances = { workspace.Terrain }
terrainOnly.IgnoreWater = true
local people = MAP.Hub:FindFirstChild("People")
local solids = RaycastParams.new()
solids.FilterType = Enum.RaycastFilterType.Exclude
solids.FilterDescendantsInstances = if people then { people } else {}
solids.RespectCanCollide = true

local out: { string } = { "d5-78 swept path (read only): each pull lane's box x 9..70, y 0..6, z laneZ +- 2.5 against every collidable or visible part" }
local failing: { string } = {}
for _, lane in LANES do
	local k, z = lane[1], lane[2]
	local own = { pull:FindFirstChild("Tractor" .. k), pull:FindFirstChild("Sled" .. k) }
	assert(own[1] and own[2], `Tractor{k} or Sled{k} is missing`)
	local function isOwn(inst: Instance): boolean
		for _, o in own do
			if inst == o or inst:IsDescendantOf(o) then
				return true
			end
		end
		return false
	end
	local bz0, bz1 = z - HALF, z + HALF
	-- (1) the bounding-box candidates
	local meets: { BasePart } = {}
	local ignoredOwn, ignoredFlat = 0, {}
	for _, d in workspace:GetDescendants() do
		if d:IsA("BasePart") and not d:IsA("Terrain") and (d.CanCollide or d.Transparency < 1) then
			local x0, x1, y0, y1, z0, z1 = extents(d)
			if x1 > X0 and x0 < X1 and y1 > Y0 and y0 < Y1 and z1 > bz0 and z0 < bz1 then
				if isOwn(d) then
					ignoredOwn += 1
				elseif y1 <= FLAT_TOP then
					table.insert(ignoredFlat, short(d))
				else
					table.insert(meets, d)
				end
			end
		end
	end
	-- (2) the queryable ones by their geometry
	local probe = Instance.new("Part")
	probe.Name = "D5SweptPathProbe"
	probe.Anchored = true
	probe.CanCollide = false
	probe.CanQuery = false
	probe.CanTouch = false
	probe.Transparency = 1
	probe.Size = Vector3.new(X1 - X0, Y1 - Y0, 2 * HALF)
	probe.CFrame = CFrame.new((X0 + X1) / 2, (Y0 + Y1) / 2, z)
	probe.Parent = workspace
	local op = OverlapParams.new()
	op.FilterType = Enum.RaycastFilterType.Exclude
	op.FilterDescendantsInstances = { probe, own[1], own[2] }
	op.RespectCanCollide = false
	local hitSet: { [Instance]: boolean } = {}
	for _, p in workspace:GetPartsInPart(probe, op) do
		hitSet[p] = true
	end
	probe:Destroy()
	local real: { string } = {}
	local boxOnly: { string } = {}
	for _, d in meets do
		if d.CanQuery then
			if hitSet[d] then
				table.insert(real, short(d))
			else
				table.insert(boxOnly, short(d) .. " (its box meets the lane, its geometry does not)")
			end
		else
			table.insert(real, short(d) .. " (not queryable: judged by its bounding box)")
		end
	end
	-- the ground
	local lo, hi, n = math.huge, -math.huge, 0
	for x = X0, X1, 3 do
		for _, dz in { -2.5, -1.25, 0, 1.25, 2.5 } do
			local r = workspace:Raycast(Vector3.new(x, 20, z + dz), Vector3.new(0, -40, 0), terrainOnly)
			if r then
				lo, hi, n = math.min(lo, r.Position.Y), math.max(hi, r.Position.Y), n + 1
			end
		end
	end
	local bump = if n > 0 then hi - lo else 0
	-- the west
	local west = workspace:Raycast(Vector3.new(X0, 1.5, z), Vector3.new(-80, 0, 0), solids)
	local verdict = if #real == 0 and bump <= GROUND_BUMP then "free" else "BLOCKED"
	if verdict ~= "free" then
		table.insert(failing, "lane " .. k)
	end
	table.insert(out, string.format("Lane %d (z %.1f..%.1f): %s | obstacles: %s | ground markings ignored: %s | own idle units ignored: %d parts | box-only (ignored): %s | terrain %d samples, y %.2f..%.2f (bump %.2f, limit %.2f) | west of x 9: %s", k, bz0, bz1, verdict, if #real == 0 then "none" else table.concat(real, "; "), if #ignoredFlat == 0 then "none" else table.concat(ignoredFlat, ", "), ignoredOwn, if #boxOnly == 0 then "none" else table.concat(boxOnly, "; "), n, lo, hi, bump, GROUND_BUMP, if west then string.format("%s at x %.1f (%.1f past the nose's 9.75)", short(west.Instance), west.Position.X, 9.75 - west.Position.X) else "nothing within 80 studs"))
end
table.insert(out, if #failing == 0 then "SWEPT PATH: PASS (three lanes)" else "SWEPT PATH: FAIL " .. table.concat(failing, ", "))
return table.concat(out, "\n")
