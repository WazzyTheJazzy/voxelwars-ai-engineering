-- v2-08c-route.luau  (world-builder, giant-pumpkin v2 drop 1)  -- rebuilds ONLY FairPaths.CartRoute (v2-08 already carries this route; run this on a world built from the first v2-08)
-- The first route (quarter turn of radius 8, stop (-20.5, 1, -15.5)) swept the pony nose through the v1 hay bale (HayBaleStack_04) and corn (CornStalks_01): the pony leads the cart pivot by 11 studs, so a
-- turn that ends at z -15.5 puts the nose at z -19..-21 mid-turn. This route turns earlier and ends at z -12 (radius 7, four 22.5-degree chords, turn from z -5), stop (-22, 1, -12); the first retry (z -12.5) still grazed the hay with the incoming heading at a vertex.
-- Precise sweep, 88 poses, both headings at every vertex: no overlaps.
assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
local fairPaths = workspace.Map.FairPaths
local ROUTE = {
	{ "Waypoint01", Vector3.new(-30.5, 1, 57.5) },
	{ "Waypoint02", Vector3.new(-30.5, 1, -5) },
	{ "Waypoint03", Vector3.new(-29.97, 1, -7.68) },
	{ "Waypoint04", Vector3.new(-28.45, 1, -9.95) },
	{ "Waypoint05", Vector3.new(-26.18, 1, -11.47) },
	{ "Waypoint06", Vector3.new(-23.5, 1, -12) },
	{ "CartStop", Vector3.new(-22, 1, -12) },
}
local old = fairPaths:FindFirstChild("CartRoute")
if old then
	old:Destroy()
end
local route = Instance.new("Folder")
route.Name = "CartRoute"
for i, w in ipairs(ROUTE) do
	local p = Instance.new("Part")
	p.Name = w[1]
	p.Size = Vector3.new(1, 1, 1)
	p.Position = w[2]
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Transparency = 1
	p:SetAttribute("RouteIndex", i)
	p.Parent = route
end
route.Parent = fairPaths
local len = 0
for i = 2, #ROUTE do
	len += (ROUTE[i][2] - ROUTE[i - 1][2]).Magnitude
end
return string.format("CartRoute: %d points, length %.1f studs (%.2f studs/s over the 60 s approach)", #ROUTE, len, len / 60)
