assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d3-45-proof-e-cart.luau (world-builder, giant-pumpkin v2 drop 3, stage A; Edit, READ ONLY)
-- F Test 4 e: the route length is 301 +- 2; the swept cart and pony (the SeedCart's own footprint, 5 x 15) at 0.5-stud steps along FairPaths.CartRoute, with BOTH headings at each
-- vertex, overlap nothing but floors and Terrain; at CartStop the pony's nose is 10 or more from CustomerMark and 1 or more from the stall.
-- The box: the SeedCart's extents in its own frame (pivot at the ground contact, -Z ahead where the pony is), from 0.4 above the ground to the canopy top; the cart's own parts,
-- the floors (Hub floors and yards, the walks) and Terrain are ignored, every other part that answers spatial queries (CanQuery) counts, collidable or not.
local map = workspace.Map
local route = map.FairPaths.CartRoute
local cart = map.FairPaths.SeedCart
local marks = {}
for _, m in route:GetChildren() do
	marks[m:GetAttribute("RouteIndex") :: number] = m :: BasePart
end
local pts = {}
for i = 1, #marks do
	pts[i] = marks[i].Position
end
local len = 0
for i = 2, #pts do
	len += (pts[i] - pts[i - 1]).Magnitude
end
local out = { string.format("route: %d marks, length %.2f (301 +- 2: %s)", #pts, len, tostring(math.abs(len - 301) <= 2)) }
-- the cart's extents in its pivot frame
local pivot = cart:GetPivot()
local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
for _, p in cart:GetDescendants() do
	if p:IsA("BasePart") then
		local cf, h = p.CFrame, p.Size / 2
		for _, sx in { -1, 1 } do
			for _, sy in { -1, 1 } do
				for _, sz in { -1, 1 } do
					local c = pivot:PointToObjectSpace(cf:PointToWorldSpace(Vector3.new(h.X * sx, h.Y * sy, h.Z * sz)))
					lo = Vector3.new(math.min(lo.X, c.X), math.min(lo.Y, c.Y), math.min(lo.Z, c.Z))
					hi = Vector3.new(math.max(hi.X, c.X), math.max(hi.Y, c.Y), math.max(hi.Z, c.Z))
				end
			end
		end
	end
end
table.insert(out, string.format("cart extents in its frame: x %.2f..%.2f, y %.2f..%.2f, z %.2f..%.2f (width %.1f, length %.1f, ahead %.1f, behind %.1f)", lo.X, hi.X, lo.Y, hi.Y, lo.Z, hi.Z, hi.X - lo.X, hi.Z - lo.Z, -lo.Z, hi.Z))
local yLo = 0.4
local size = Vector3.new(hi.X - lo.X, hi.Y - yLo, hi.Z - lo.Z)
local localCentre = Vector3.new((hi.X + lo.X) / 2, yLo + size.Y / 2, (hi.Z + lo.Z) / 2)
local params = OverlapParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
-- GetPartsInPart answers with the parts' collision geometry (GetPartBoundsInBox answers with bounding boxes, which a union of two posts makes a wall); the probe is a
-- temporary invisible block the size of the cart's box, removed at the end
local probe = Instance.new("Part")
probe.Name = "ZZ_CartProbe"
probe.Anchored = true
probe.CanCollide = false
probe.CanQuery = false
probe.CanTouch = false
probe.Transparency = 1
probe.Size = size
probe.Parent = workspace
local ignore = { cart, workspace.Terrain, route, probe }
for _, n in { "GreenFloor", "WestYard", "StageYard", "Lawn_1", "Lawn_2", "Lawn_3", "Lawn_4" } do
	table.insert(ignore, map.Hub[n])
end
for _, n in { "NorthWalk", "SouthWalk", "FestivalPath", "GlasshousePath" } do
	table.insert(ignore, map.FairPaths[n])
end
params.FilterDescendantsInstances = ignore
local hits, samples = {}, 0
local function sample(pos: Vector3, heading: Vector3)
	local cf = CFrame.lookAt(pos, pos + heading) * CFrame.new(localCentre)
	samples += 1
	probe.CFrame = cf
	for _, p in workspace:GetPartsInPart(probe, params) do
		local key = (p:GetFullName():gsub("^Workspace%.Map%.", "")) .. string.format(" at (%.1f, %.1f, %.1f)", pos.X, pos.Y, pos.Z)
		if #hits < 12 then
			table.insert(hits, key)
		end
	end
end
for i = 2, #pts do
	local a, b = pts[i - 1], pts[i]
	local d = b - a
	local heading = Vector3.new(d.X, 0, d.Z).Unit
	local n = math.max(1, math.ceil(d.Magnitude / 0.5))
	for k = 0, n do
		sample(a:Lerp(b, k / n), heading)
	end
	-- the vertex b with the next segment's heading as well
	if pts[i + 1] then
		local d2 = pts[i + 1] - b
		sample(b, Vector3.new(d2.X, 0, d2.Z).Unit)
	end
end
probe:Destroy()
table.insert(out, string.format("sweep: %d samples at 0.5-stud steps with both headings at the vertices, %d overlaps: %s", samples, #hits, table.concat(hits, " | ")))
-- at CartStop heading +X
local stop = marks[#marks]
local heading = Vector3.xAxis
local base = CFrame.lookAt(stop.Position, stop.Position + heading)
local nose = base:PointToWorldSpace(Vector3.new(0, 0, lo.Z))
local rear = base:PointToWorldSpace(Vector3.new(0, 0, hi.Z))
local customer = map.Hub.SeedStall.CustomerMark.Position
local toCustomer = (Vector3.new(nose.X, 0, nose.Z) - Vector3.new(customer.X, 0, customer.Z)).Magnitude
-- plan distance from the cart's footprint rectangle to the stall's footprint (x -46..-38, z -8..8 from its structural parts)
local sLo, sHi = Vector3.one * math.huge, -Vector3.one * math.huge
for _, n in { "StallBody", "Counter", "StallSign" } do
	local p = map.Hub.SeedStall[n]
	local cf, h = p.CFrame, p.Size / 2
	for _, sx in { -1, 1 } do
		for _, sy in { -1, 1 } do
			for _, sz in { -1, 1 } do
				local c = cf:PointToWorldSpace(Vector3.new(h.X * sx, h.Y * sy, h.Z * sz))
				sLo = Vector3.new(math.min(sLo.X, c.X), 0, math.min(sLo.Z, c.Z))
				sHi = Vector3.new(math.max(sHi.X, c.X), 0, math.max(sHi.Z, c.Z))
			end
		end
	end
end
local cLo = Vector3.new(math.min(nose.X, rear.X), 0, stop.Position.Z + lo.X)
local cHi = Vector3.new(math.max(nose.X, rear.X), 0, stop.Position.Z + hi.X)
local gapX = math.max(cLo.X - sHi.X, sLo.X - cHi.X, 0)
local gapZ = math.max(cLo.Z - sHi.Z, sLo.Z - cHi.Z, 0)
local toStall = Vector3.new(gapX, 0, gapZ).Magnitude
table.insert(out, string.format("CartStop %s heading +X: nose (%.1f, %.1f), rear (%.1f, %.1f), body z %.1f..%.1f; nose to CustomerMark %.1f (>= 10: %s); cart to the stall's footprint (x %.1f..%.1f, z %.1f..%.1f) %.1f (>= 1: %s)", tostring(stop.Position), nose.X, nose.Z, rear.X, rear.Z, cLo.Z, cHi.Z, toCustomer, tostring(toCustomer >= 10), sLo.X, sHi.X, sLo.Z, sHi.Z, toStall, tostring(toStall >= 1)))
table.insert(out, "RESULT: " .. (if #hits == 0 and math.abs(len - 301) <= 2 and toCustomer >= 10 and toStall >= 1 then "PASS" else "FAIL"))
return table.concat(out, "\n")
