assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d3-58-proof-c-strip.luau (world-builder, giant-pumpkin v2 drop 3, micro-pass C, 2026-10-14; Edit, swapped state)
-- Read-only, except that BuntingPoleColliders and RecordsBoardRearFill have CanCollide switched off for 2.5 s each and put back (the chunk checks both).
-- The 1-stud strip behind the Records Board (the board's rear face z -47, the NorthWalk's edge z -48):
--   probe  a path from (-22, 1.1, -40) to (-22, 1.1, -47.5): Success means PathfindingService treats the strip as a walkable corridor, NoPath means it is closed
--   sweep  24 routes from a grid round Patch1's gate exit (x -48, -44, -40 by z -64, -56, -50, -46) to Podium.ViewMark and the stage's foot (35, 1, 0): how many run into the board's
--          footprint (x -29..-15, z -47..-44.5) and how deep (the Trail agent: radius 2, height 5, AgentCanJump false)
--   under three conditions: as built; RecordsBoardRearFill off; the pole colliders and the fill both off (the unobstructed baseline)
local PFS = game:GetService("PathfindingService")
local hub = workspace.Map.Hub
local AGENT = { AgentRadius = 2, AgentHeight = 5, AgentCanJump = false, WaypointSpacing = 4 }
local col = hub.Decor.BuntingPoleColliders
local fill = hub.Decor.RecordsBoardRearFill
local wasCol, wasFill = col.CanCollide, fill.CanCollide
local function xz(v: Vector3): Vector2
	return Vector2.new(v.X, v.Z)
end
local function depth(pts: { Vector2 }): number -- deepest penetration into the footprint, measured from its rear face z -47 toward +z (0 = none)
	local best = 0
	for i = 1, #pts - 1 do
		local a, b = pts[i], pts[i + 1]
		local n = math.max(1, math.ceil((b - a).Magnitude / 0.25))
		for k = 0, n do
			local p = a:Lerp(b, k / n)
			if p.X > -29 and p.X < -15 and p.Y > -47 and p.Y < -44.5 then
				best = math.max(best, p.Y + 47)
			end
		end
	end
	return best
end
local function sweep(tag: string): string
	local probe = PFS:CreatePath(AGENT)
	probe:ComputeAsync(Vector3.new(-22, 1.1, -40), Vector3.new(-22, 1.1, -47.5))
	local n, hits, worst = 0, 0, 0
	local detail = {}
	for _, sx in { -48, -44, -40 } do
		for _, sz in { -64, -56, -50, -46 } do
			for _, t in { { "podium", hub.Podium.ViewMark.Position }, { "stage", Vector3.new(35, 1, 0) } } do
				local path = PFS:CreatePath(AGENT)
				path:ComputeAsync(Vector3.new(sx, 1.1, sz), t[2])
				if path.Status == Enum.PathStatus.Success then
					local pts = {}
					for _, w in path:GetWaypoints() do
						pts[#pts + 1] = xz(w.Position)
					end
					n += 1
					local d = depth(pts)
					if d > 0 then
						hits += 1
						worst = math.max(worst, d)
						table.insert(detail, string.format("(%d,%d)>%s %.1f", sx, sz, t[1], d))
					end
				end
			end
		end
	end
	return string.format("%s: strip probe %s; %d routes, %d run into the board's footprint (deepest %.2f studs) %s", tag, tostring(probe.Status):gsub("Enum.PathStatus.", ""), n, hits, worst, table.concat(detail, ", "))
end
local out = {}
table.insert(out, sweep("as built"))
fill.CanCollide = false
task.wait(2.5)
table.insert(out, sweep("RecordsBoardRearFill off"))
col.CanCollide = false
task.wait(2.5)
table.insert(out, sweep("pole colliders and fill off (the unobstructed baseline)"))
col.CanCollide, fill.CanCollide = wasCol, wasFill
assert(col.CanCollide == wasCol and fill.CanCollide == wasFill, "CanCollide not restored")
return table.concat(out, "\n") .. string.format("\nrestored: colliders %s, fill %s", tostring(col.CanCollide), tostring(fill.CanCollide))
