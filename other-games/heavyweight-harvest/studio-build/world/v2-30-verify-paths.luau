-- v2-30-verify-paths.luau  (world-builder, giant-pumpkin v2 drop 2, step 3b)  READ ONLY (PathfindingService and arithmetic)
-- 1. PathfindingService (AgentRadius 2, AgentHeight 5, AgentCanJump) with the podium, trolleys and moved NPCs built: from the Hub SpawnLocation and from every patch's ArrivalPoint to Podium.ViewMark and PodiumMark,
--    and the Drop 1 routes (CustomerMark, stage steps, board front, the six arrivals) with their lengths against the pre-podium lengths measured before the build.
-- 2. The podium's clearances: to the stage deck, the Records Board, and the pre-podium walk lines (spawn to the east path mouth, spawn to the board front, the stage steps; Patch5's and Patch6's routes for information).
-- 3. NPC and trolley clearance from every walk line of the final world (routes recomputed with everything built, plus the straight mouth, stall and steps lines).
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
local PFS = game:GetService("PathfindingService")
local map = workspace.Map
local hub = map.Hub
local podium = hub.Podium
local people = hub.People
local out = {}
local function add(s) out[#out + 1] = s end
local function xz(v) return Vector2.new(v.X, v.Z) end
local function segDist(p, a, b)
	local ab = b - a
	local t = math.clamp((p - a):Dot(ab) / math.max(ab:Dot(ab), 1e-6), 0, 1)
	return (p - (a + ab * t)).Magnitude
end
local function polyDist(p, pts)
	local m = math.huge
	for i = 1, #pts - 1 do m = math.min(m, segDist(p, pts[i], pts[i + 1])) end
	return m
end

-- ===== 1. routes =====
local function compute(from, to)
	local path = PFS:CreatePath({ AgentRadius = 2, AgentHeight = 5, AgentCanJump = true })
	local ok = pcall(function() path:ComputeAsync(from, to) end)
	if not ok or path.Status ~= Enum.PathStatus.Success then return nil end
	local pts, len, prev = {}, 0, nil
	for _, w in ipairs(path:GetWaypoints()) do
		local v = xz(w.Position)
		pts[#pts + 1] = v
		if prev then len += (v - prev).Magnitude end
		prev = v
	end
	return pts, len
end
local spawn = Vector3.new(0, 3.2, 0)
local view = podium.ViewMark.Position + Vector3.new(0, 2.2, 0)
local pmark = podium.PodiumMark.Position + Vector3.new(0, 2.2, 0)
local BEFORE = { CustomerMark = 11.0, stageSteps = 12.1, boardFront = 19.0, Arrival1 = 61.0, Arrival2 = 44.0, Arrival3 = 61.0, Arrival4 = 61.0, Arrival5 = 53.5, Arrival6 = 61.0 }
local lanes = {}
local function route(label, from, to, keep)
	local pts, len = compute(from, to)
	if pts then
		if keep then lanes[#lanes + 1] = pts end
		local b = BEFORE[label]
		add(string.format("route %-26s Success length %5.1f%s", label, len, b and string.format(" (before the podium %.1f, %+.1f)", b, len - b) or ""))
	else
		add(string.format("route %-26s FAILED", label))
	end
end
route("spawn->ViewMark", spawn, view, true)
route("spawn->PodiumMark", spawn, pmark, true)
route("CustomerMark", spawn, hub.SeedStall.CustomerMark.Position + Vector3.new(0, 2.2, 0), true)
route("stageSteps", spawn, Vector3.new(0, 3.2, 12), true)
route("boardFront", spawn, Vector3.new(19, 3.2, 0), true)
local arr = {}
for i = 1, 6 do arr[i] = map.Patches["Patch" .. i].Gate.ArrivalPoint.Position - Vector3.new(0, 0.8, 0) end
for i = 1, 6 do route("Arrival" .. i, spawn, arr[i], true) end
for i = 1, 6 do route("Patch" .. i .. " arrival->ViewMark", arr[i], view, i == 1) end
route("Patch1 arrival->PodiumMark", arr[1], pmark, false)

-- ===== 2. the podium's clearances =====
local function boxDist3(part, other)
	-- distance between two parts' oriented boxes (both axis-aligned here): gap per axis
	local a0, a1 = part.Position - part.Size / 2, part.Position + part.Size / 2
	local b0, b1 = other.Position - other.Size / 2, other.Position + other.Size / 2
	local gx = math.max(a0.X - b1.X, b0.X - a1.X, 0)
	local gy = math.max(a0.Y - b1.Y, b0.Y - a1.Y, 0)
	local gz = math.max(a0.Z - b1.Z, b0.Z - a1.Z, 0)
	return Vector3.new(gx, gy, gz).Magnitude
end
local function nearest(parts, other)
	local best, who = math.huge, ""
	for _, p in ipairs(parts) do
		local d = boxDist3(p, other)
		if d < best then best, who = d, p.Name end
	end
	return best, who
end
local pparts = {}
for _, p in ipairs(podium:GetChildren()) do
	if p:IsA("BasePart") and p.Transparency < 1 then pparts[#pparts + 1] = p end
end
local deck = hub.WeighStage.StageDeck
local dist, who = nearest(pparts, deck)
add(string.format("podium to the stage deck's side: %.2f studs (%s; the deck's east face is x 10, Step3's west face x 10)", dist, who))
local board = hub.RecordsBoard
for _, n in ipairs({ "BoardFace", "BoardFrame" }) do
	local d, w = nearest(pparts, board[n])
	add(string.format("podium to RecordsBoard.%s: %.2f studs (%s)", n, d, w))
end
local function footprintDist(lane)
	local best = math.huge
	for _, p in ipairs(pparts) do
		local x0, x1 = p.Position.X - p.Size.X / 2, p.Position.X + p.Size.X / 2
		local z0, z1 = p.Position.Z - p.Size.Z / 2, p.Position.Z + p.Size.Z / 2
		for sx = x0, x1, math.max((x1 - x0) / 8, 0.25) do
			for sz = z0, z1, math.max((z1 - z0) / 4, 0.25) do
				best = math.min(best, polyDist(Vector2.new(sx, sz), lane))
			end
		end
	end
	return best
end
local pre = {
	{ "spawn->east path mouth (the z = 0 line to x 28)", { Vector2.new(0, 0), Vector2.new(28, 0) } },
	{ "spawn->east path mouth (Patch5 route, round the board's north end)", { Vector2.new(0, 0), Vector2.new(3.7, 1.6), Vector2.new(7.3, 3.2), Vector2.new(11, 4.8), Vector2.new(14.6, 6.4), Vector2.new(18.3, 8), Vector2.new(21.6, 9.5), Vector2.new(25.6, 8.8), Vector2.new(29.5, 8.1), Vector2.new(33.4, 7.4), Vector2.new(36, 7) } },
	{ "spawn->board front", { Vector2.new(0, 0), Vector2.new(19, 0) } },
	{ "stage steps", { Vector2.new(0, 0), Vector2.new(-0.3, 4), Vector2.new(-0.5, 6), Vector2.new(-0.5, 10), Vector2.new(0, 12) } },
	{ "stage steps rectangle", { Vector2.new(-4, 9), Vector2.new(4, 9), Vector2.new(4, 11), Vector2.new(-4, 11), Vector2.new(-4, 9) } },
	{ "spawn->Patch6 arrival (pre-podium diagonal, information)", { Vector2.new(0, 0), Vector2.new(34.5, 38), Vector2.new(44, 40) } },
}
for _, l in ipairs(pre) do
	add(string.format("podium footprint to pre-podium lane '%s': %.2f studs", l[1], footprintDist(l[2])))
end
local vm, pm = podium.ViewMark.Position, podium.PodiumMark.Position
add(string.format("ViewMark (%.1f, %.1f, %.1f) is %.2f studs from the pivot (19, 1, 18) along -Z; PodiumMark (%.1f, %.1f, %.1f) look %s", vm.X, vm.Y, vm.Z, math.abs(vm.Z - 18), pm.X, pm.Y, pm.Z, tostring(podium.PodiumMark.CFrame.LookVector)))

-- ===== 3. NPCs and trolleys against every walk line of the final world =====
local segsLanes = {}
for _, l in ipairs(lanes) do segsLanes[#segsLanes + 1] = l end
local function straight(ax, az, bx, bz) segsLanes[#segsLanes + 1] = { Vector2.new(ax, az), Vector2.new(bx, bz) } end
straight(0, 0, -28, 0); straight(0, 0, 28, 0); straight(0, 0, 0, -11); straight(0, 0, 0, 9)
straight(-4, 9, 4, 9); straight(4, 9, 4, 11); straight(4, 11, -4, 11); straight(-4, 11, -4, 9)
local function laneDist(p)
	local m = math.huge
	for _, l in ipairs(segsLanes) do m = math.min(m, polyDist(p, l)) end
	return m
end
add(string.format("walk lanes used: %d polylines (routes with everything built + the straight mouth, stall and steps lines)", #segsLanes))
for _, rig in ipairs(people:GetChildren()) do
	local r = rig.HumanoidRootPart.Position
	add(string.format("NPC %-9s root (%.2f, %.2f) lane clearance %.2f%s", rig.Name, r.X, r.Z, laneDist(xz(r)), rig:GetAttribute("GrowerIndex") and ("  grower " .. tostring(rig:GetAttribute("GrowerIndex"))) or ""))
end
for _, t in ipairs(hub.GrowerTrolleys:GetChildren()) do
	local cart = t.Cart
	local best = math.huge
	-- the cart's rectangle: dense boundary and interior samples in its own frame
	for u = -cart.Size.X / 2, cart.Size.X / 2, 0.25 do
		for v = -cart.Size.Z / 2, cart.Size.Z / 2, 0.25 do
			best = math.min(best, laneDist(xz(cart.CFrame:PointToWorldSpace(Vector3.new(u, 0, v)))))
		end
	end
	local pump = t.ShowPumpkin
	local pbest = math.huge
	for u = -pump.Size.X / 2, pump.Size.X / 2, 0.25 do
		for v = -pump.Size.Z / 2, pump.Size.Z / 2, 0.25 do
			pbest = math.min(pbest, laneDist(xz(pump.CFrame:PointToWorldSpace(Vector3.new(u, 0, v)))))
		end
	end
	local g = people["Fairgoer" .. t:GetAttribute("GrowerIndex")].HumanoidRootPart.Position
	local c = cart.Position
	add(string.format("%s: cart centre (%.2f, %.2f) lane clearance %.2f, pumpkin %.2f; %.2f studs (xz) from its grower", t.Name, c.X, c.Z, best, pbest, (xz(c) - xz(g)).Magnitude))
end
return table.concat(out, "\n")
