assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-88-probe-bales-shifts.luau (world-builder, giant-pumpkin v2 drop 4, follow-up 113, item 2; Edit; needs _G.D4Install; READ ONLY in effect: it moves Border.Bales to each test centre x for the length
-- of the call and puts it back on its own CFrame at the end (asserted), and it leaves the dressing in "preopen")
-- The pile moved 4 studs east (x 100..104) clears every route segment (0 crossings) but d4-85 and d4-86 found the planner's long legs graze its north-west corner at 0.99 studs, and d4-65 found
-- the PRE-OPENING field passable for the radius-2 agent again (the leg cuts the west end of CornRing_South). Would a larger shift do better? For the pile centred at x = 102 (as it stands: the control,
-- it must reproduce d4-65), 104 and 106 (footprints x 102..106 and 104..108; z and y unchanged):
--   overlap   collidable and non-collidable parts inside the new footprint (0.1 inside) and within 2 studs of it, open and Halloween dressings
--   preopen   Patch1's and Patch6's gate-front routes: Success or not, and where they enter
--   open      the 12 routes (the Trail agent, as d4-65): segments crossing the footprint, the closest approach of any segment, segments an actual 2 x 3 x 2 swept block says touch the pile
local SHIFTS = { 102, 104, 106 }
local D = _G.D4Install
assert(D, "run d4-90-install first")
local PFS = game:GetService("PathfindingService")
local map = workspace.Map
local ff = map.FestivalField
local bales = ff.Border.Bales :: BasePart
local saved = bales.CFrame
local AGENT = { AgentRadius = 2, AgentHeight = 5, AgentCanJump = false, WaypointSpacing = 4 }
local feetY = 1.1
local GF = { Vector3.new(-44, feetY, -45), Vector3.new(0, feetY, -45), Vector3.new(44, feetY, -45), Vector3.new(-44, feetY, 45), Vector3.new(0, feetY, 45), Vector3.new(44, feetY, 45) }
local out = {}
local function xz(v: Vector3): Vector2
	return Vector2.new(v.X, v.Z)
end
local function corners2(p: BasePart): { Vector2 }
	local cf, h = p.CFrame, p.Size / 2
	local c = {}
	for _, s in { { -1, -1 }, { 1, -1 }, { 1, 1 }, { -1, 1 } } do
		c[#c + 1] = xz(cf:PointToWorldSpace(Vector3.new(h.X * s[1], 0, h.Z * s[2])))
	end
	return c
end
local function inRect(p: Vector2, r: { Vector2 }): boolean
	local sign = 0
	for i = 1, 4 do
		local a, b = r[i], r[i % 4 + 1]
		local cross = (b - a).X * (p - a).Y - (b - a).Y * (p - a).X
		if cross ~= 0 then
			if sign == 0 then
				sign = if cross > 0 then 1 else -1
			elseif (cross > 0) ~= (sign > 0) then
				return false
			end
		end
	end
	return true
end
local function segSeg(a: Vector2, b: Vector2, c: Vector2, d: Vector2): number
	local function pt(p: Vector2, s: Vector2, e: Vector2): number
		local se = e - s
		local t = math.clamp((p - s):Dot(se) / math.max(se:Dot(se), 1e-9), 0, 1)
		return (p - (s + se * t)).Magnitude
	end
	local function orient(p: Vector2, q: Vector2, r: Vector2): number
		return (q.X - p.X) * (r.Y - p.Y) - (q.Y - p.Y) * (r.X - p.X)
	end
	local o1, o2, o3, o4 = orient(a, b, c), orient(a, b, d), orient(c, d, a), orient(c, d, b)
	if o1 * o2 < 0 and o3 * o4 < 0 then
		return 0
	end
	return math.min(pt(a, c, d), pt(b, c, d), pt(c, a, b), pt(d, a, b))
end
local function rectToSeg(r: { Vector2 }, a: Vector2, b: Vector2): number
	if inRect(a, r) or inRect(b, r) then
		return 0
	end
	local m = math.huge
	for i = 1, 4 do
		m = math.min(m, segSeg(a, b, r[i], r[i % 4 + 1]))
	end
	return m
end
local function goalOf(anchor: BasePart): Vector3
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { anchor }
	local hit = workspace:Raycast(anchor.Position + Vector3.new(0, 6, 0), Vector3.new(0, -12, 0), params)
	return if hit then hit.Position else anchor.Position
end
local op = OverlapParams.new()
local probe = Instance.new("Part")
probe.Name = "D4ShiftProbe"
probe.Anchored = true
probe.CanCollide = false
probe.CanQuery = false
probe.Transparency = 1
probe.Parent = workspace
local function partsIn(x0: number, z0: number, x1: number, z1: number): { string }
	probe.Size = Vector3.new(x1 - x0, 6, z1 - z0)
	probe.CFrame = CFrame.new((x0 + x1) / 2, 3.05, (z0 + z1) / 2)
	local names = {}
	for _, p in workspace:GetPartsInPart(probe, op) do
		if p ~= probe and p ~= bales and p:IsDescendantOf(map) then
			table.insert(names, string.format("%s (cc %s)", (p:GetFullName():gsub("^Workspace%.Map%.", "")), tostring(p.CanCollide)))
		end
	end
	table.sort(names)
	return names
end
local ok, err = pcall(function()
	for _, cx in SHIFTS do
		bales.CFrame = CFrame.new(cx, saved.Position.Y, saved.Position.Z) * saved.Rotation
		local x0, x1 = cx - 2, cx + 2
		local rect = corners2(bales)
		local ov = {}
		for _, state in { "open", "halloween" } do
			D.dress(state)
			local inside = partsIn(x0 + 0.1, -72.6, x1 - 0.1, -63.4)
			local near = partsIn(x0 - 2, -74.7, x1 + 2, -61.3)
			table.insert(ov, string.format("%s: inside %d %s, within 2 studs %d %s", state, #inside, table.concat(inside, " | "), #near, table.concat(near, " | ")))
		end
		-- preopen sentinel routes
		D.dress("preopen")
		local pre = {}
		for _, n in { 1, 6 } do
			local path = PFS:CreatePath(AGENT)
			path:ComputeAsync(GF[n], goalOf(ff.PrizeBeds["Bed" .. n].TendAnchor))
			table.insert(pre, `Patch{n} gateFront {(tostring(path.Status):gsub("^Enum%.PathStatus%.", ""))}`)
		end
		-- open, 12 routes
		D.dress("open")
		local crossings, closest, grazes, routes = 0, math.huge, 0, 0
		local rp = RaycastParams.new()
		rp.FilterType = Enum.RaycastFilterType.Include
		rp.FilterDescendantsInstances = { bales }
		for n = 1, 6 do
			local goal = goalOf(ff.PrizeBeds["Bed" .. n].TendAnchor)
			local arrival = map.Patches["Patch" .. n].Gate.ArrivalPoint.Position
			for _, s in { GF[n], Vector3.new(arrival.X, feetY, arrival.Z) } do
				local path = PFS:CreatePath(AGENT)
				path:ComputeAsync(s, goal)
				if path.Status == Enum.PathStatus.Success then
					routes += 1
					local pts = path:GetWaypoints()
					for i = 1, #pts - 1 do
						local a, b = pts[i].Position, pts[i + 1].Position
						local d = rectToSeg(rect, xz(a), xz(b))
						closest = math.min(closest, d)
						if d == 0 then
							crossings += 1
						end
						if d < 3 and workspace:Blockcast(CFrame.new(a + Vector3.new(0, 2.1, 0)), Vector3.new(2, 3, 2), b - a, rp) then
							grazes += 1
						end
					end
				end
			end
		end
		table.insert(out, string.format("pile centre x %.0f (footprint x %.0f..%.0f)%s: preopen sentinels %s; open dressing %d routes: segments crossing the footprint %d, closest approach %.2f, segments a 2-wide swept block touches the pile %d", cx, x0, x1, if cx == saved.Position.X then " [as it stands: the control]" else "", table.concat(pre, ", "), routes, crossings, closest, grazes))
		table.insert(out, "   overlap " .. table.concat(ov, "; "))
	end
end)
probe:Destroy()
bales.CFrame = saved
if not ok then
	table.insert(out, "ERROR: " .. tostring(err))
end
assert((bales.CFrame.Position - saved.Position).Magnitude < 1e-6, "the Bales did not go back")
table.insert(out, string.format("Border.Bales back at (%.3f, %.3f, %.3f); probe removed: %s; %s", bales.Position.X, bales.Position.Y, bales.Position.Z, tostring(workspace:FindFirstChild("D4ShiftProbe") == nil), D.dress("preopen"):split("\n")[1]))
return table.concat(out, "\n")
