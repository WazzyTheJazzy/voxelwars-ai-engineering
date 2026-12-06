assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d4-77-proof-collision-rays.luau (world-builder, giant-pumpkin v2 drop 4, follow-up 112; Edit, READ ONLY apart from the dressing it switches, put back to "preopen" at the end; needs _G.D4Install)
-- d4-45-proof-collision.luau with ONE row changed: the LanternString_Path.Posts rays. d4-45 aimed them across x 92..99, where the string stood until this run; the string now stands at x 85.0, so
-- they cross x 82..88 (the posts' shafts are x 84.5..85.5). Every other row is d4-45's, unchanged, and is re-run here because the six BedSigns moved up 0.5 stud and the string moved.
-- The collision of the field pieces as a raycast sees it (an include-list of ONE piece at a time, so only that piece's own collision answers): an opening must be open, a post must hit.
--   FieldArch      a ray across the doorway (x 90, y 3) misses; a ray through each post (x 85, 95) hits
--   BedFence       per bed, a ray across the 6-stud gap (x = bx, y 1.75) misses; one through a post (x = bx + 7.5) and one through a rail (x = bx + 9.5, y 1.75) hit
--   LanternString_Path.Posts   between two posts (z -69, -78, -87) misses; through a post (z -64.5, -73.5, -136.5) hits
--   LanternGarland_Walk.Posts  across the walk's middle (z -147) misses at each gantry; through a post (z -142.5) hits
--   Gate           the closed leaf hits across the opening (pre-opening); the open dressing leaves the opening clear (no hit from Gate or GateOpen over x 85..95)
-- And, read-only, the one pre-existing Box union of this kind next to the fair (Near.FieldFences.Field_GatePosts_EastStubble).
local D = _G.D4Install
assert(D, "run d4-90-install first")
local map = workspace.Map
local ff = map.FestivalField
local out = {}
local function ray(piece: BasePart, from: Vector3, to: Vector3): boolean
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Include
	rp.FilterDescendantsInstances = { piece }
	return workspace:Raycast(from, to - from, rp) ~= nil
end
local function line(label: string, piece: BasePart, openRays: { { Vector3 } }, hitRays: { { Vector3 } })
	local bad = {}
	for _, r in openRays do
		if ray(piece, r[1], r[2]) then
			table.insert(bad, "open ray HIT " .. tostring(r[1]))
		end
	end
	for _, r in hitRays do
		if not ray(piece, r[1], r[2]) then
			table.insert(bad, "post ray MISSED " .. tostring(r[1]))
		end
	end
	table.insert(out, string.format("%s: %d open rays, %d solid rays -> %s %s", label, #openRays, #hitRays, if #bad == 0 then "PASS" else "FAIL", table.concat(bad, "; ")))
end
local V = Vector3.new
-- FarmGate.Posts (the Drop 3 gate posts, moved here from Edge): a Box union was the whole 12-stud gate line and sealed the opening even with the gate open (found 2026-10-15 by d4-48's
-- overlap scan; every ray at x 84.5..95.5 hit at z -58.25); d4-90 apply now sets PreciseConvexDecomposition (the old value is recorded and restored by undo)
line("FarmGate.Posts (" .. (ff.Entrance.FarmGate.Posts :: any).CollisionFidelity.Name .. " since the d4-90 fix): the 10-stud opening open, the two posts solid", ff.Entrance.FarmGate.Posts, { { V(86, 2, -56), V(86, 2, -61) }, { V(88, 2, -56), V(88, 2, -61) }, { V(90, 2, -56), V(90, 2, -61) }, { V(92, 2, -56), V(92, 2, -61) }, { V(94, 2, -56), V(94, 2, -61) } }, { { V(84.5, 2, -56), V(84.5, 2, -61) }, { V(95.5, 2, -56), V(95.5, 2, -61) } })
local arch = ff.Entrance.FieldArch
line("FieldArch (Precise): doorway open, posts solid", arch, { { V(90, 3, -62), V(90, 3, -57) }, { V(88, 3, -62), V(88, 3, -57) }, { V(92, 5, -62), V(92, 5, -57) } }, { { V(85, 3, -62), V(85, 3, -57) }, { V(95, 3, -62), V(95, 3, -57) } })
for k = 1, 6 do
	local bed = ff.PrizeBeds["Bed" .. k]
	local fence = bed.BedFence
	local bx, bz = bed.Soil.Position.X, bed.Soil.Position.Z
	local w = if k <= 3 then -1 else 1
	local wz = bz + w * 11.5 -- the walk-side post line
	local from, to = wz + w * 3, wz - w * 3
	line(string.format("Bed%d BedFence (Precise): the 6-stud gap open, a post and a rail solid", k), fence,
		{ { V(bx, 1.75, from), V(bx, 1.75, to) }, { V(bx + 2, 1.75, from), V(bx + 2, 1.75, to) }, { V(bx - 2.5, 1.75, from), V(bx - 2.5, 1.75, to) } },
		{ { V(bx + 7.5, 1.75, from), V(bx + 7.5, 1.75, to) }, { V(bx - 7.5, 1.75, from), V(bx - 7.5, 1.75, to) }, { V(bx + 9.5, 1.75, from), V(bx + 9.5, 1.75, to) } })
end
local ls = ff.Decor.LanternString_Path.Posts
line("LanternString_Path.Posts (Precise, now at x 85): between posts open, through a post solid", ls, { { V(82, 3, -69), V(88, 3, -69) }, { V(82, 3, -78), V(88, 3, -78) }, { V(82, 3, -87), V(88, 3, -87) } }, { { V(82, 3, -64.5), V(88, 3, -64.5) }, { V(82, 3, -73.5), V(88, 3, -73.5) }, { V(82, 3, -136.5), V(88, 3, -136.5) } })
local lg = ff.Decor.LanternGarland_Walk.Posts
local openG, hitG = {}, {}
for _, gx in { 100, 131, 161, 190 } do
	table.insert(openG, { V(gx, 3, -149), V(gx, 3, -145) })
	table.insert(hitG, { V(gx, 3, -146), V(gx, 3, -142.5) })
	table.insert(hitG, { V(gx, 3, -148), V(gx, 3, -151.5) })
end
line("LanternGarland_Walk.Posts (Precise): the walk between each gantry's posts open, both posts solid", lg, openG, hitG)

-- the gate in the two dressings
local function gateRays(dressing: string)
	D.dress(dressing)
	local closed, openLeaf = ff.Entrance:FindFirstChild("Gate"), ff.Entrance:FindFirstChild("GateOpen")
	local hitsClosed, hitsOpen = 0, 0
	for _, x in { 85.5, 87, 88.5, 90, 91.5, 93, 94.5 } do
		if closed and ray(closed, V(x, 2, -56), V(x, 2, -61)) then
			hitsClosed += 1
		end
		if openLeaf and ray(openLeaf, V(x, 2, -56), V(x, 2, -61)) then
			hitsOpen += 1
		end
	end
	table.insert(out, string.format("Gate in %s: closed leaf %s, open leaf %s; rays across the opening (7 across x 85.5..94.5): closed leaf hits %d, open leaf hits %d -> %s", dressing, if closed then "present" else "parked", if openLeaf then "present" else "parked", hitsClosed, hitsOpen, if (dressing == "preopen" and hitsClosed == 7 and hitsOpen == 0) or (dressing == "open" and hitsClosed == 0 and hitsOpen == 0) then "PASS" else "FAIL"))
end
gateRays("preopen")
gateRays("open")
D.dress("preopen")

-- a pre-existing union of the same kind, read only
local ep = map.Countryside.Near.FieldFences:FindFirstChild("Field_GatePosts_EastStubble")
if ep then
	table.insert(out, string.format("Near.FieldFences.Field_GatePosts_EastStubble (Drop 3, not mine): %s %s, size %s; a ray between its two posts at (97, 1.5, +-1.5) %s", ep.ClassName, ep.CollisionFidelity.Name, tostring(ep.Size), if ray(ep, V(97, 1.5, -5), V(97, 1.5, 5)) then "HITS: the 4-stud opening is sealed by the Box" else "misses"))
end
return table.concat(out, "\n")
