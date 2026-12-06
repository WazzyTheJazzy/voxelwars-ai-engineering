assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-89-proof-stakes.luau (world-builder, giant-pumpkin v2 drop 4, follow-up 113, item 1; Edit, READ ONLY apart from the dressing it switches, put back to "preopen" at the end; needs _G.D4Install)
-- The twelve stakes of FestivalField.PrizeBeds.BedSignStakes against decision 11's decor clause (d4-46): "no NON-COLLIDING visible FestivalField part taller than 1 stud with its lowest point under 7
-- studs within 4 studs of any of the 12 routes". The clause is a height test: a part is a candidate only if it is TALLER THAN 1 STUD; the union is 0.6 tall and every stake 0.5 x 0.6 x 0.4, so none
-- is a candidate and d4-65's scan (which applies the same test) cannot list it. This chunk shows that instead of assuming it:
--  1 the union's flags and size, and that it is none of d4-65's candidates (height against the 1.0001 line), and no stake dimension reaches 1 stud
--  2 for each of the 12 stakes (rebuilt from the signs exactly as d4-83 does) the closest approach, in plan, of any of the 12 routes of the open and of the Halloween dressing (a segment further
--    than 6 studs from a stake is not measured: ">6")
--  3 what the Game Master's alternative would cost, "make them CanCollide true": with the routes already computed (so with the stakes as they are, non-colliding), a temporary copy of the union that
--    DOES answer queries and collides (CanQuery and CanCollide true, a clone parked in Workspace for the length of that measurement and destroyed after it) is swept by a body 2 wide and 3 tall along
--    every route segment within 3 studs of a stake, and by a ray 0.3 above the lawn: how many segments would touch a solid stake
local D = _G.D4Install
assert(D, "run d4-90-install first")
local PFS = game:GetService("PathfindingService")
local map = workspace.Map
local ff = map.FestivalField
local pb = ff.PrizeBeds
local u = pb.BedSignStakes :: BasePart
local out = {}
local CS = game:GetService("CollectionService")
table.insert(out, string.format("1 BedSignStakes: %s %s, size %.2f x %.2f x %.2f at (%.2f, %.2f, %.2f), CanCollide %s CanQuery %s CanTouch %s CastShadow %s, tags %d, D4 %s; height %.2f against the clause's 1 stud: %s", u.ClassName, u.Material.Name, u.Size.X, u.Size.Y, u.Size.Z, u.Position.X, u.Position.Y, u.Position.Z, tostring(u.CanCollide), tostring(u.CanQuery), tostring(u.CanTouch), tostring(u.CastShadow), #CS:GetTags(u), tostring(u:GetAttribute("D4")), u.Size.Y, if u.Size.Y > 1.0001 then "TALLER, a candidate" else "not taller than 1 stud, not a candidate"))
-- the twelve stakes, from the signs
local stakes: { { any } } = {}
for k = 1, 6 do
	local s = pb["Bed" .. k].BedSign :: BasePart
	for _, side in { -1, 1 } do
		local xEnd = s.Position.X + side * s.Size.X / 2
		local xa, xb = math.min(xEnd - side * 0.75, xEnd - side * 0.25), math.max(xEnd - side * 0.75, xEnd - side * 0.25)
		table.insert(stakes, { string.format("Bed%d %s", k, if side < 0 then "west" else "east"), xa, xb, s.Position.Z - s.Size.Z / 2, s.Position.Z + s.Size.Z / 2 })
	end
end
local widest = 0
for _, st in stakes do
	widest = math.max(widest, st[3] - st[2], st[5] - st[4])
end
table.insert(out, string.format("   %d stakes, each %.2f (x) by %.2f (z) by 0.6 (y, from 0 to 0.6); the widest dimension of any stake is %.2f stud (under 1)", #stakes, stakes[1][3] - stakes[1][2], stakes[1][5] - stakes[1][4], widest))
local function xz(v: Vector3): Vector2
	return Vector2.new(v.X, v.Z)
end
local LIMIT = 6
local function segToRect(a: Vector2, b: Vector2, x0: number, x1: number, z0: number, z1: number): number
	if math.max(a.X, b.X) < x0 - LIMIT or math.min(a.X, b.X) > x1 + LIMIT or math.max(a.Y, b.Y) < z0 - LIMIT or math.min(a.Y, b.Y) > z1 + LIMIT then
		return math.huge
	end
	local best = math.huge
	local n = math.max(2, math.ceil((b - a).Magnitude / 0.25))
	for i = 0, n do
		local p = a:Lerp(b, i / n)
		local dx = math.max(x0 - p.X, 0, p.X - x1)
		local dz = math.max(z0 - p.Y, 0, p.Y - z1)
		best = math.min(best, math.sqrt(dx * dx + dz * dz))
	end
	return best
end
local feetY = 1.1
local GF = { Vector3.new(-44, feetY, -45), Vector3.new(0, feetY, -45), Vector3.new(44, feetY, -45), Vector3.new(-44, feetY, 45), Vector3.new(0, feetY, 45), Vector3.new(44, feetY, 45) }
local AGENT = { AgentRadius = 2, AgentHeight = 5, AgentCanJump = false, WaypointSpacing = 4 }
local function goalOf(anchor: BasePart): Vector3
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { anchor }
	local hit = workspace:Raycast(anchor.Position + Vector3.new(0, 6, 0), Vector3.new(0, -12, 0), params)
	return if hit then hit.Position else anchor.Position
end
local copy: BasePart? = nil
local ok, err = pcall(function()
	for _, state in { "open", "halloween" } do
		D.dress(state)
		local routes = {}
		for n = 1, 6 do
			local goal = goalOf(pb["Bed" .. n].TendAnchor)
			local arrival = map.Patches["Patch" .. n].Gate.ArrivalPoint.Position
			for _, s in { GF[n], Vector3.new(arrival.X, feetY, arrival.Z) } do
				local path = PFS:CreatePath(AGENT)
				path:ComputeAsync(s, goal)
				if path.Status == Enum.PathStatus.Success then
					local pts = {}
					for _, w in path:GetWaypoints() do
						pts[#pts + 1] = w.Position
					end
					table.insert(routes, pts)
				end
			end
		end
		-- 2 closest approach per stake
		local rows, within4, closestAll = {}, 0, math.huge
		for _, st in stakes do
			local best = math.huge
			for _, pts in routes do
				for i = 1, #pts - 1 do
					best = math.min(best, segToRect(xz(pts[i]), xz(pts[i + 1]), st[2], st[3], st[4], st[5]))
				end
			end
			closestAll = math.min(closestAll, best)
			if best < 4 then
				within4 += 1
			end
			table.insert(rows, string.format("%s %s", st[1], if best == math.huge then ">6" else string.format("%.2f", best)))
		end
		table.insert(out, string.format("2 %s dressing, %d routes: stakes within 4 studs of a route segment (in plan): %d of 12; the closest of all %s; per stake: %s", state, #routes, within4, if closestAll == math.huge then ">6" else string.format("%.2f", closestAll), table.concat(rows, ", ")))
		-- 3 if the stakes were solid (the routes above were planned with the stakes as they are: non-colliding)
		local c = u:Clone()
		c.Name = "D4StakesQueryCopy"
		c.CanQuery = true
		c.CanCollide = true
		c.Parent = workspace
		copy = c
		local rp = RaycastParams.new()
		rp.FilterType = Enum.RaycastFilterType.Include
		rp.FilterDescendantsInstances = { c }
		local touch, lowTouch, near = 0, 0, 0
		for _, pts in routes do
			for i = 1, #pts - 1 do
				local a, b = pts[i], pts[i + 1]
				local close = false
				for _, st in stakes do
					if segToRect(xz(a), xz(b), st[2], st[3], st[4], st[5]) < 3 then
						close = true
						break
					end
				end
				if close then
					near += 1
					if workspace:Blockcast(CFrame.new(a + Vector3.new(0, 2.1, 0)), Vector3.new(2, 3, 2), b - a, rp) then
						touch += 1
					end
					if workspace:Raycast(a + Vector3.new(0, 0.3, 0), b - a, rp) then
						lowTouch += 1
					end
				end
			end
		end
		c:Destroy()
		copy = nil
		table.insert(out, string.format("3 %s dressing, if the stakes were solid: of %d route segments within 3 studs of a stake, %d touch it by a 2 x 3 x 2 swept body and %d by a ray 0.3 above the lawn", state, near, touch, lowTouch))
	end
end)
if copy then
	copy:Destroy()
end
if not ok then
	table.insert(out, "ERROR: " .. tostring(err))
end
table.insert(out, D.dress("preopen"):split("\n")[1] .. "; query copy removed: " .. tostring(workspace:FindFirstChild("D4StakesQueryCopy") == nil))
return table.concat(out, "\n")
