-- v2-22-lanes-search.luau  (world-builder, giant-pumpkin v2 drop 2, step 3b, C2)  READ ONLY (PathfindingService and arithmetic only)
-- Finds where the three growers (Fairgoer1..3, moved at most 6 studs) and their hay trolleys (4 x 1.5 x 3, centre within 3 studs of the grower) can stand at least 4 studs from every walk line, with the podium built.
-- Walk lines = the Drop 1 set (PathfindingService routes, AgentRadius 2, from the spawn to CustomerMark, the stage steps, the board front, the six arrival points, plus the two z = 0 mouth lines, the stall front,
-- the steps and the steps rectangle) and the new ones: the spawn to ViewMark and Patch1's ArrivalPoint to ViewMark. NPCs ignore other NPCs for pathfinding, so each grower pair also keeps clear of the others.
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
local PFS = game:GetService("PathfindingService")
local map = workspace.Map
local hub = map.Hub
local people = hub.People
local function xz(v) return Vector2.new(v.X, v.Z) end

-- ===== walk lines =====
local lanes = {}
local function route(label, from, to)
	local path = PFS:CreatePath({ AgentRadius = 2, AgentHeight = 5, AgentCanJump = true })
	local ok = pcall(function() path:ComputeAsync(from, to) end)
	if ok and path.Status == Enum.PathStatus.Success then
		local pts = {}
		for _, w in ipairs(path:GetWaypoints()) do pts[#pts + 1] = xz(w.Position) end
		lanes[#lanes + 1] = { label = label, pts = pts }
	else
		lanes[#lanes + 1] = { label = label .. " (FAILED)", pts = {} }
	end
end
local start = Vector3.new(0, 3.2, 0)
route("CustomerMark", start, hub.SeedStall.CustomerMark.Position + Vector3.new(0, 2.2, 0))
route("stageSteps", start, Vector3.new(0, 3.2, 12))
route("boardFront", start, Vector3.new(19, 3.2, 0))
local view = hub.Podium.ViewMark.Position + Vector3.new(0, 2.2, 0)
route("ViewMark", start, view)
for i = 1, 6 do route("Arrival" .. i, start, map.Patches["Patch" .. i].Gate.ArrivalPoint.Position - Vector3.new(0, 0.8, 0)) end
route("Patch1->ViewMark", map.Patches.Patch1.Gate.ArrivalPoint.Position - Vector3.new(0, 0.8, 0), view)
local function straight(ax, az, bx, bz) lanes[#lanes + 1] = { label = "straight", pts = { Vector2.new(ax, az), Vector2.new(bx, bz) } } end
straight(0, 0, -28, 0); straight(0, 0, 28, 0); straight(0, 0, 0, -11); straight(0, 0, 0, 9)
straight(-4, 9, 4, 9); straight(4, 9, 4, 11); straight(4, 11, -4, 11); straight(-4, 11, -4, 9) -- the steps rectangle

local segs = {}
for _, l in ipairs(lanes) do
	for i = 1, #l.pts - 1 do segs[#segs + 1] = { l.pts[i], l.pts[i + 1] } end
end
local function segDist(p, a, b)
	local ab = b - a
	local t = math.clamp((p - a):Dot(ab) / math.max(ab:Dot(ab), 1e-6), 0, 1)
	return (p - (a + ab * t)).Magnitude
end
local function lineClear(p)
	local m = math.huge
	for _, s in ipairs(segs) do
		local d = segDist(p, s[1], s[2])
		if d < m then m = d end
	end
	return m
end
local HX, HZ = 2, 1.5 -- trolley half extents (4 x 3)
local function rectPoints(c, yaw)
	local cs, sn = math.cos(yaw), math.sin(yaw)
	local pts = {}
	for _, u in ipairs({ -HX, 0, HX }) do
		for _, v in ipairs({ -HZ, 0, HZ }) do
			pts[#pts + 1] = Vector2.new(c.X + u * cs - v * sn, c.Y + u * sn + v * cs)
		end
	end
	return pts
end
local function rectClear(c, yaw)
	local m = math.huge
	for _, p in ipairs(rectPoints(c, yaw)) do
		local d = lineClear(p)
		if d < m then m = d end
	end
	return m
end
local function toRect(p, c, yaw) -- distance from p to the trolley rectangle
	local cs, sn = math.cos(yaw), math.sin(yaw)
	local d = p - c
	local lx, lz = d.X * cs + d.Y * sn, -d.X * sn + d.Y * cs
	return Vector2.new(math.max(math.abs(lx) - HX, 0), math.max(math.abs(lz) - HZ, 0)).Magnitude
end

-- ===== coarse obstacles (xz boxes: x0, x1, z0, z1) the NPCs and trolleys must stay out of =====
local boxes = {
	{ -10.8, 10.8, 8.2, 25.8 }, -- stage deck, steps
	{ -3.5, 3.5, -3.5, 3.5 }, -- spawn pad
	{ 20.8, 24.8, -7.8, 7.8 }, -- records board
	{ -9, 9, -23, -9.5 }, -- stall, counter front, customer mark
	{ 9, 29, 8, 25 }, -- podium and its viewing floor
	{ -12.6, -9.4, -21.6, -18.4 }, { 9.4, 12.6, -21.6, -18.4 }, -- corn
	{ -21.5, -18.5, -2, 2 }, -- scarecrow
	{ 19, 25, -25, -19 }, { -25, -19, -25, -19 }, { -25, -19, 19, 25 }, -- hay
	{ 25, 27.2, -1, 1 }, { -27.2, -25, -1, 1 }, { 25, 27.2, 25, 27.2 }, { 25, 27.2, -27.2, -25 }, { -27.2, -25, 25, 27.2 }, { -27.2, -25, -27.2, -25 }, -- lantern posts
	{ 9.2, 10.8, -15, -13 }, { -10.8, -9.2, -15, -13 }, { 9.2, 10.8, 9, 11 }, { -10.8, -9.2, 9, 11 }, -- bunting poles
}
local function inBox(p, pad)
	for _, b in ipairs(boxes) do
		if p.X > b[1] - pad and p.X < b[2] + pad and p.Y > b[3] - pad and p.Y < b[4] + pad then return true end
	end
	return false
end
local function onPlaza(p) return math.abs(p.X) <= 24 and math.abs(p.Y) <= 26.5 end
local others = {}
for _, name in ipairs({ "Host", "Keeper", "Fairgoer4" }) do
	local r = people:FindFirstChild(name)
	if r then others[#others + 1] = xz(r.HumanoidRootPart.Position) end
end

-- ===== search =====
-- Objective: the smallest move of each grower (they were placed by Drop 1's own walk-lane analysis) that leaves the grower and the trolley rectangle at least CLEAR studs from every walk line.
local CLEAR = 4.5
local homes = {}
for i = 1, 3 do
	local r = people["Fairgoer" .. i]
	homes[i] = xz(r.HumanoidRootPart.Position)
end
local out = {}
out[#out + 1] = "walk lanes: " .. #lanes .. " polylines, " .. #segs .. " segments"
for _, l in ipairs(lanes) do if l.label:find("FAILED") then out[#out + 1] = "lane failed: " .. l.label end end
for i = 1, 3 do out[#out + 1] = string.format("Fairgoer%d home (%.1f, %.1f) lane clearance now %.2f", i, homes[i].X, homes[i].Y, lineClear(homes[i])) end
local chosen = {}
local order = { 2, 3, 1 }
for _, gi in ipairs(order) do
	local home = homes[gi]
	local cands = {}
	for dx = -6, 6, 0.5 do
		for dz = -6, 6, 0.5 do
			if dx * dx + dz * dz <= 5.9 * 5.9 then
				local p = Vector2.new(home.X + dx, home.Y + dz)
				if onPlaza(p) and not inBox(p, 1.2) then
					local ok = true
					for _, o in ipairs(others) do if (p - o).Magnitude < 3.5 then ok = false end end
					for _, c in ipairs(chosen) do
						if (p - c.p).Magnitude < 3.5 or toRect(p, c.t, c.yaw) < 1.5 then ok = false end
					end
					if ok then
						local c = lineClear(p)
						if c >= CLEAR then cands[#cands + 1] = { p = p, c = c, move = (p - home).Magnitude } end
					end
				end
			end
		end
	end
	table.sort(cands, function(a, b) return a.move < b.move end)
	local best
	for _, cand in ipairs(cands) do
		local found
		for tx = -2.9, 2.9, 0.25 do
			for tz = -2.9, 2.9, 0.25 do
				if tx * tx + tz * tz <= 2.9 * 2.9 then
					local tc = Vector2.new(cand.p.X + tx, cand.p.Y + tz)
					for _, yaw in ipairs({ 0, math.pi / 2 }) do
						if toRect(cand.p, tc, yaw) >= 1.15 and onPlaza(tc) then
							local bad = false
							for _, q in ipairs(rectPoints(tc, yaw)) do if inBox(q, 0.4) then bad = true break end end
							if not bad then
								for _, o in ipairs(others) do if toRect(o, tc, yaw) < 1.6 then bad = true end end
								for _, c in ipairs(chosen) do
									if toRect(c.p, tc, yaw) < 1.6 then bad = true end
									if (c.t - tc).Magnitude < 4.2 then bad = true end
								end
							end
							if not bad then
								local rc = rectClear(tc, yaw)
								if rc >= CLEAR and (not found or rc > found.rc) then found = { t = tc, yaw = yaw, rc = rc } end
							end
						end
					end
				end
			end
		end
		if found then
			best = { p = cand.p, t = found.t, yaw = found.yaw, c = cand.c, rc = found.rc, move = cand.move }
			break
		end
	end
	if best then
		chosen[#chosen + 1] = best
		best.gi = gi
		out[#out + 1] = string.format("Fairgoer%d -> root (%.2f, %.2f) moved %.2f, lane clearance %.2f | trolley centre (%.2f, %.2f) yaw %d, centre distance %.2f, lane clearance %.2f", gi, best.p.X, best.p.Y, best.move, best.c, best.t.X, best.t.Y, math.deg(best.yaw), (best.t - best.p).Magnitude, best.rc)
	else
		out[#out + 1] = string.format("Fairgoer%d: NO CANDIDATE within 6 studs (%d grower spots at >= %.1f)", gi, #cands, CLEAR)
	end
end
return table.concat(out, "\n")
