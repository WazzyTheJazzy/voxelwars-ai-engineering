assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d5-36-probe-clearance-at-posts.luau (world-builder, giant-pumpkin v2 drop 4 follow-up 125, trail fences; Edit, READ ONLY): how close does the Trail agent's path come to the REAL lantern posts and fences on the North Walk?
-- Paths along the walk's north strip past Patch3's front fence and its LanternPost_01 at (52.5, -46.5): from (40, 1.1, -45.6) to (60, 1.1, -45.6), from (40, 1.1, -44) to (62, 1.1, -44), from (40, 1.1, -41.5) to (62, 1.1, -41.5);
-- the waypoints are printed with their plan distance to the post's box and to the front fence's box. Also the same at the SOUTH row (Patch6's post at (52.5, 46.5)) and a path in the open at the east end of the walk.
local PFS = game:GetService("PathfindingService")
local AGENT = { AgentRadius = 2, AgentHeight = 5, AgentCanJump = false, WaypointSpacing = 4 }
local map = workspace.Map
local out = {}
local function distToBox(p: Vector3, w: BasePart): number
	local lo, hi = w.Position - w.Size / 2, w.Position + w.Size / 2
	local dx = math.max(lo.X - p.X, 0, p.X - hi.X)
	local dz = math.max(lo.Z - p.Z, 0, p.Z - hi.Z)
	return math.sqrt(dx * dx + dz * dz)
end
local function route(label: string, from: Vector3, to: Vector3, boxes: { { any } })
	local path = PFS:CreatePath(AGENT)
	local ok = pcall(function()
		path:ComputeAsync(from, to)
	end)
	if not (ok and path.Status == Enum.PathStatus.Success) then
		table.insert(out, `{label}: {if ok then tostring(path.Status) else "error"}`)
		return
	end
	local parts = {}
	for _, wp in path:GetWaypoints() do
		local d = {}
		for _, b in boxes do
			table.insert(d, string.format("%s %.2f", b[1], distToBox(wp.Position, b[2])))
		end
		table.insert(parts, string.format("(%.1f, %.1f, %.1f) %s", wp.Position.X, wp.Position.Y, wp.Position.Z, table.concat(d, " ")))
	end
	table.insert(out, `{label}: {#parts} waypoints | {table.concat(parts, " | ")}`)
end
local p3 = map.Patches.Patch3
local post = p3.Decor.LanternPost_01.Post :: BasePart
local fence = p3.FenceRun_FrontLeft :: BasePart
local gate = p3.Gate.GatePosts :: BasePart
local boxes = { { "post", post }, { "fence", fence }, { "gate", gate } }
table.insert(out, string.format("post %s size %.1f x %.1f x %.1f at (%.1f, %.1f, %.1f); fence at (%.1f, %.1f, %.1f) size %.1f x %.1f x %.1f", post.ClassName, post.Size.X, post.Size.Y, post.Size.Z, post.Position.X, post.Position.Y, post.Position.Z, fence.Position.X, fence.Position.Y, fence.Position.Z, fence.Size.X, fence.Size.Y, fence.Size.Z))
route("z -45.6 along the walk's north strip", Vector3.new(40, 1.1, -45.6), Vector3.new(60, 1.1, -45.6), boxes)
route("z -44 ", Vector3.new(40, 1.1, -44), Vector3.new(62, 1.1, -44), boxes)
route("z -41.5 (the centre line)", Vector3.new(40, 1.1, -41.5), Vector3.new(62, 1.1, -41.5), boxes)
route("gate front to the east end (88, -45)", Vector3.new(44, 1.1, -45), Vector3.new(88, 1.1, -45), boxes)
local post6 = map.Patches.Patch6.Decor.LanternPost_02.Post :: BasePart
route("south row z 45.6", Vector3.new(40, 1.1, 45.6), Vector3.new(60, 1.1, 45.6), { { "post6", post6 } })
return table.concat(out, "\n")
