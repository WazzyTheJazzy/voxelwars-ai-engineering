assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d51-257-pull-camera-proof.luau (world-builder, giant-pumpkin v2 Drop 5.1 fix round, report 257; Edit via execute_luau; READ ONLY: it changes nothing and creates nothing)
-- The proof of report 257 for whatever the LIVE Workspace.Map.Countryside.Near.PullLanes.ChalkLines.GameCamera is (run it after world/d51-257-pull-camera.luau, MODE "apply"):
--   FIT     the hull of every lane (the tractor and sled from the sled's back end at 0 ft, x 70, to the tractor's nose at 50 ft, x 9.75; y 0..6.1; z laneZ +- 1.75), the bunting's cord and both post tops and the four chalk figures 10..40,
--           projected with the camera's real CFrame and the real FOV (70, vertical: nothing in the game sets FieldOfView) at aspects 1.33, 1.78 and 2.16: 3 percent clear on each side, nothing in the top 12 percent, 3 percent clear at the bottom
--   TABLE   per lane and aspect: the frame's left and right edges in world x at the lane's head-height line, the screen x of the 50-ft nose and of the 0-ft sled's back end, the screen y of the cord at the lane (the full pull's burst)
--   RAYS    120 sight rays (every 5 ft, x 10..70, y 1, 3 and 5, on each lane's centre line, plus the cord's near end, middle and far end) and 36 on the four figures; characters (Hub.People) and parts that are both non-collidable and fully
--           transparent are skipped, visible CanQuery-false parts are tested by hand as boxes; a hit on the target lane's own idle Tractor or Sled is the OWN rule of d5-78 (each client hides a busy lane's idle set), a hit on another lane's is listed apart
--   LANE 1  a dense scan of lane 1's centre line (x 9..70 step 0.25, y 1, 3, 5): what hides it besides its own idle units (the bunting's near post at x 16, z -121 does, near the finish)
--   POINT   nothing within 1.5 studs of the camera (queryable parts by GetPartBoundsInRadius, the unqueryable visible ones by box)
-- It returns the lines; the verdict lines start with FIT, RAYS, LANE1 and POINT.
local pl = workspace.Map.Countryside.Near.PullLanes
local att = pl.ChalkLines:FindFirstChild("GameCamera")
assert(att and att:IsA("Attachment"), "Workspace.Map.Countryside.Near.PullLanes.ChalkLines.GameCamera is missing (B04 is not applied)")
local CF = att.WorldCFrame
local C = CF.Position
local TAN_V = math.tan(math.rad(35)) -- vertical FOV 70
local ASPECTS: { number } = { 4 / 3, 16 / 9, 2.16 }
local LANES: { number } = { -126, -134, -142 }
local HEAD, HALF_Z, X_NOSE, X_SLED = 6.1, 1.75, 9.75, 70
local SIDE, TOP, BOTTOM = 0.03, 0.12, 0.97
local FIGS: { [string]: { number } } = { ["10"] = { 54.25, 57.75 }, ["20"] = { 44.25, 47.75 }, ["30"] = { 34.25, 37.75 }, ["40"] = { 24.25, 27.75 } }
local out: { string } = {}

local function project(p: Vector3, aspect: number): (number, number, number)
	local rel = CF:PointToObjectSpace(p)
	local depth = -rel.Z
	return 0.5 + 0.5 * rel.X / (depth * TAN_V * aspect), 0.5 - 0.5 * rel.Y / (depth * TAN_V), depth
end

-- FIT -------------------------------------------------------------------------------------------------------------------
local pts: { Vector3 } = {}
for _, z in LANES do
	for _, x in { X_NOSE, X_SLED } do
		for _, y in { 0, HEAD } do
			for _, dz in { -HALF_Z, HALF_Z } do
				table.insert(pts, Vector3.new(x, y, z + dz))
			end
		end
	end
end
for _, x in { 15.5, 16.5 } do
	for _, z in { -147.5, -146.5, -121.5, -120.5 } do
		table.insert(pts, Vector3.new(x, 10, z))
	end
end
for _, x in { 16, 16.5 } do
	for _, y in { 8, 9.5 } do
		for _, z in { -146.5, -121.5 } do
			table.insert(pts, Vector3.new(x, y, z))
		end
	end
end
local figPts: { Vector3 } = {}
for _, r in FIGS do
	for _, x in r do
		for _, z in { -121.5, -119 } do
			table.insert(figPts, Vector3.new(x, 0.1, z))
		end
	end
end
local fitOk = true
local worst: { string } = {}
for _, a in ASPECTS do
	local minX, maxX, minY, maxY = math.huge, -math.huge, math.huge, -math.huge
	for _, group in { pts, figPts } do
		for _, p in group do
			local sx, sy, d = project(p, a)
			if d <= 0 then
				fitOk = false
			end
			minX, maxX, minY, maxY = math.min(minX, sx), math.max(maxX, sx), math.min(minY, sy), math.max(maxY, sy)
		end
	end
	if minX < SIDE or maxX > 1 - SIDE or minY < TOP or maxY > BOTTOM then
		fitOk = false
	end
	table.insert(worst, string.format("aspect %.2f: x %.4f..%.4f (clear %.2f%% / %.2f%%), y %.4f..%.4f", a, minX, maxX, 100 * minX, 100 * (1 - maxX), minY, maxY))
end
table.insert(out, string.format("camera (%.2f, %.2f, %.2f) look (%.4f, %.4f, %.4f) pitch %.2f deg; horizon at y %.4f", C.X, C.Y, C.Z, CF.LookVector.X, CF.LookVector.Y, CF.LookVector.Z, math.deg(math.asin(-CF.LookVector.Y)), 0.5 - 0.5 * math.tan(math.asin(-CF.LookVector.Y)) / TAN_V))
table.insert(out, "FIT " .. (if fitOk then "PASS" else "FAIL") .. " (hull, bunting, figures; 3% sides, top 12%, bottom 3%): " .. table.concat(worst, " | "))
table.insert(out, "TABLE lane aspect | depth | frame left..right | 50-ft nose sx | 0-ft sled back sx | cord sy")
for k, z in LANES do
	for _, a in ASPECTS do
		local nose, _, depth = project(Vector3.new(X_NOSE, HEAD, z), a)
		local sled = project(Vector3.new(X_SLED, HEAD, z), a)
		local _, cordY = project(Vector3.new(16.25, 8.75, z), a)
		local half = depth * TAN_V * a
		table.insert(out, string.format("  L%d %.2f | %.2f | %.2f .. %.2f | %.4f | %.4f | %.4f", k, a, depth, C.X - half, C.X + half, nose, sled, cordY))
	end
end

-- RAYS ------------------------------------------------------------------------------------------------------------------
local people = workspace.Map.Hub:FindFirstChild("People")
local function short(inst: Instance): string
	return (inst:GetFullName():gsub("^Workspace%.Map%.", ""):gsub("^Workspace%.", ""))
end
local function idleOf(inst: Instance): number?
	for k = 1, 3 do
		local t, s = pl:FindFirstChild("Tractor" .. k), pl:FindFirstChild("Sled" .. k)
		if (t and (inst == t or inst:IsDescendantOf(t))) or (s and (inst == s or inst:IsDescendantOf(s))) then
			return k
		end
	end
	return nil
end
local unq: { BasePart } = {}
for _, d in workspace:GetDescendants() do
	if d:IsA("BasePart") and not d:IsA("Terrain") and not d.CanQuery and d.Transparency < 1 then
		table.insert(unq, d)
	end
end
local function segBox(p0: Vector3, p1: Vector3, part: BasePart): number?
	local cf = part.CFrame
	local o = cf:PointToObjectSpace(p0)
	local d = cf:VectorToObjectSpace(p1 - p0)
	local h = part.Size / 2
	local tmin, tmax = 0, 1
	for _, ax in { "X", "Y", "Z" } do
		local oo, dd, hh = (o :: any)[ax], (d :: any)[ax], (h :: any)[ax]
		if math.abs(dd) < 1e-9 then
			if oo < -hh or oo > hh then
				return nil
			end
		else
			local t1, t2 = (-hh - oo) / dd, (hh - oo) / dd
			if t1 > t2 then
				t1, t2 = t2, t1
			end
			tmin, tmax = math.max(tmin, t1), math.min(tmax, t2)
			if tmin > tmax then
				return nil
			end
		end
	end
	return tmin
end
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
params.RespectCanCollide = false
-- the first thing that hides the target from the camera, and how far before the target it is; nil when the target is reached (a hit within 0.6 stud of it is the target's own surface)
local function firstBlock(target: Vector3): (Instance?, number)
	local filter: { Instance } = {}
	if people then
		table.insert(filter, people)
	end
	local first: RaycastResult? = nil
	for _ = 1, 20 do
		params.FilterDescendantsInstances = filter
		local r = workspace:Raycast(C, target - C, params)
		if not r then
			break
		end
		local inst = r.Instance
		if inst:IsA("BasePart") and inst.Transparency >= 1 and not inst.CanCollide then
			table.insert(filter, inst)
		elseif inst.Parent and inst.Parent:FindFirstChildOfClass("Humanoid") then
			table.insert(filter, inst.Parent)
		else
			first = r
			break
		end
	end
	local len = (target - C).Magnitude
	local manual: BasePart? = nil
	local manualT = 2
	for _, u in unq do
		local tt = segBox(C, target, u)
		if tt and tt < manualT and len * (1 - tt) > 0.6 then
			manual, manualT = u, tt
		end
	end
	local firstT = if first then (first.Position - C).Magnitude / len else 2
	if manual and manualT < firstT then
		return manual, len * (1 - manualT)
	end
	if first and (first.Position - target).Magnitude > 0.6 then
		return first.Instance, (first.Position - target).Magnitude
	end
	return nil, 0
end
local targets: { { any } } = {}
for k, z in LANES do
	for x = 10, 70, 5 do
		for _, y in { 1, 3, 5 } do
			table.insert(targets, { Vector3.new(x, y, z), string.format("L%d x%d y%d", k, x, y), k })
		end
	end
end
table.insert(targets, { Vector3.new(16.25, 8.75, -121.5), "cord near end", 0 })
table.insert(targets, { Vector3.new(16.25, 8.75, -134), "cord middle", 0 })
table.insert(targets, { Vector3.new(16.25, 8.75, -146.5), "cord far end", 0 })
for name, r in FIGS do
	local xc = (r[1] + r[2]) / 2
	for _, dx in { -1.75, 0, 1.75 } do
		for _, z in { -121.5, -120.25, -119 } do
			table.insert(targets, { Vector3.new(xc + dx, 0.15, z), string.format("fig %s x%.2f z%.2f", name, xc + dx, z), 0 })
		end
	end
end
local reached = 0
local own: { string }, other: { string }, real: { string } = {}, {}, {}
for _, t in targets do
	local blocker, dist = firstBlock(t[1])
	if blocker == nil then
		reached += 1
	else
		local desc = string.format("%s -> %s (%.1f before the target)", t[2], short(blocker), dist)
		local k = idleOf(blocker)
		if k and t[3] == k then
			table.insert(own, desc)
		elseif k then
			table.insert(other, desc)
		else
			table.insert(real, desc)
		end
	end
end
table.insert(out, string.format("RAYS %d (117 lane + 3 cord + 36 figure): %d reached; %d hit the target lane's own idle unit; %d hit another lane's idle unit; %d hit anything else", #targets, reached, #own, #other, #real))
for _, h in real do
	table.insert(out, "  ELSE: " .. h)
end
for _, h in other do
	table.insert(out, "  OTHER LANE IDLE: " .. h)
end
for i, h in own do
	if i <= 12 then
		table.insert(out, "  OWN IDLE: " .. h)
	end
end

-- LANE 1 dense scan -----------------------------------------------------------------------------------------------------
local hidden: { [string]: { number } } = {}
for _, y in { 1, 3, 5 } do
	for xi = 36, 280 do
		local x = xi * 0.25
		local blocker = firstBlock(Vector3.new(x, y, -126))
		if blocker and idleOf(blocker) ~= 1 then
			local key = short(blocker)
			hidden[key] = hidden[key] or {}
			table.insert(hidden[key], x)
		end
	end
end
local lines: { string } = {}
for key, xs in hidden do
	table.sort(xs)
	table.insert(lines, string.format("%s hides lane 1's centre line at x %.2f..%.2f (%d samples of 0.25 stud, 3 heights)", key, xs[1], xs[#xs], #xs))
end
table.sort(lines)
table.insert(out, "LANE1 " .. (if #lines == 0 then "nothing but its own idle units hides it" else "hidden by:"))
for _, l in lines do
	table.insert(out, "  " .. l)
end

-- POINT -----------------------------------------------------------------------------------------------------------------
local op = OverlapParams.new()
op.RespectCanCollide = false
local near = workspace:GetPartBoundsInRadius(C, 1.5, op)
local names: { string } = {}
for _, p in near do
	table.insert(names, short(p))
end
for _, u in unq do
	local rel = u.CFrame:PointToObjectSpace(C)
	local h = u.Size / 2 + Vector3.new(1.5, 1.5, 1.5)
	if math.abs(rel.X) < h.X and math.abs(rel.Y) < h.Y and math.abs(rel.Z) < h.Z then
		table.insert(names, short(u) .. " (unqueryable)")
	end
end
table.insert(out, "POINT " .. (if #names == 0 then "no part within 1.5 studs of the camera" else "PARTS WITHIN 1.5: " .. table.concat(names, ", ")))
return table.concat(out, "\n")
