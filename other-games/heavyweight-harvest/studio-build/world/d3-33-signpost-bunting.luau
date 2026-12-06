assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d3-33-signpost-bunting.luau (world-builder, giant-pumpkin v2 drop 3, stage A; revised in micro-pass C, 2026-10-14; Edit, swapped state, needs d3-20-lib)
-- B2 Hub.Signpost: the Post union from Signpost.json (VoxelBuilder union mode) at base (15, 1, 6) plus four single-colour finger boards
-- Board_Stall, Board_Stage, Board_Patches, Board_Records, each turned to its target's bearing (no SurfaceGuis: the experience-designer adds
-- FrontGui and BackGui with a Picture and a WordLabel each). Built once: a Signpost that exists is left alone.
-- B2 Hub.Decor.BuntingLine_North / _South: one 0.5-grid union each (rope y 17..17.5 along x -66..66 at z -38.5 / 38.5, four poles at x POLES, pennants hanging to
-- y 15), inert, tag SeasonalDecor. Hub.Decor.BuntingPoleColliders: one invisible union of the eight poles at COLLIDER x COLLIDER studs each (decision 11 made the poles solid).
-- MICRO-PASS C (Game Master decision 26, buglist #46; world-builder, 2026-10-14):
--   * the west interior pole moved from B2's x -22 to x -54 on BOTH lines. The north one stood 6.5 studs in front of the Records Board's centre (the board spans x -29..-15) and
--     split it from the green (experience-designer report 83, ISSUES #3). The 43 Trail routes with the colliders switched off (world/d3-56) pass within 2 studs of every
--     spot on z -38.5 between x -44 and x 44 (best 1.7 at x -12), so "4 studs or more from every route" holds only west of x -48 (5.1 at x -48, 8.7 at x -52, 10.5 at x -54).
--     In the arrival frames of Patch1 and Patch4 x -52 draws on top of the gate's outer post (3 px) and x -54 stands 18 px off it. Poles at x -62..-55 also re-tile
--     PathfindingService's navmesh and move Patch4's arrival-to-stage route by 2.9 studs (scratch-union sweeps, 2026-10-14; the route then passes 2.5 studs from Patch4's hay bale,
--     4 needed by B5 zone 3); with RecordsBoardRearFill below, x -54 .. -48 leave all twelve west-gate routes where they were. The south line follows so the two lines stay twins.
--   * Hub.Decor.RecordsBoardRearFill, found while proving the move: the board's rear face stands at z -47 and the NorthWalk's edge at z -48, so a 1-stud strip behind the board is a
--     walkable corridor for PathfindingService (a 2-stud character cannot enter it). Arrival-start routes from Patch1 to the podium and the stage run along it whenever the navmesh
--     is disturbed (9 of 24 sample routes enter the board's footprint by up to 0.7 studs even with no poles at all; 16 of 24 with 2 x 2 colliders at x -58), and then pass 2.26
--     studs from Fairgoer4 (4 needed, B5 zone 3) and 2.7 from Patch1's hay bale. One invisible collider, 16 x 5 x 3 studs (x -30..-14, z -49.5..-46.5), closes the strip; it lies
--     inside the board's rear, the front fence's end and the hedge's end, so no player and no walkable floor is touched.
--   * the colliders are 2 x 2 studs per pole (were 1 x 1). With 1 x 1, PathfindingService routed straight through the pole at (-22, -38.5): Patch1 arrival->podium passed
--     0.19 studs from its centre (baseline run of this pass, report 86). Still one invisible union, PreciseConvexDecomposition, so the floor between the poles stays walkable.
--   * re-running this file REPLACES the bunting pieces: the existing BuntingLine_North, BuntingLine_South, BuntingPoleColliders and RecordsBoardRearFill are parked by D3B.supersede
--     in ServerStorage.Drop3Stage.Superseded (never destroyed) and the current definition is built. A first run builds them. The bounding box of each line (133 x 16.5 x 1) does not
--     change, so FairLife's sway axis and centre are the same. Proofs: world/d3-56 (poles, routes, board sightlines), d3-57 (B5 zones 3 and 4), d3-58 (the strip).
local B, VB = _G.D3B, _G.VoxelBuilder
assert(B and VB and workspace.Map:GetAttribute("Layout") == "Drop3", "load d3-20-lib and apply the swap first")
assert(B.supersede, "d3-20-lib is older than micro-pass C: paste it again (it defines D3B.supersede)")
local V = Vector3.new
local hub = workspace.Map.Hub
local t0 = os.clock()
local made = {}

if not hub:FindFirstChild("Signpost") then
	local POST = [==[{"format":"t-interactive-voxel/1","name":"Signpost","voxelSize":0.5,"origin":[-3,0,-3],"palette":{"W":"#8a5a35","D":"#6e4527","C":"#f3e3c3","R":"#c8473a","F":"#f0841c"},"parts":[{"name":"Post","offset":[0,0,0],"boxes":[["D",4,0,4,4,1,4],["W",5,1,5,2,15,2],["F",4,16,4,4,1,4],["D",5,17,5,1,1,1],["F",6,17,5,1,1,2],["F",5,17,6,1,1,1]]}]}]==]
	local base = V(15, 1, 6)
	local sp = VB.build(VB.decode(POST), { parent = hub, pivot = CFrame.new(base), mode = "union" })
	sp.Name = "Signpost"
	local post = sp.Post :: any
	post.CanCollide = true -- decision 11 (stage B): the post and the four boards are solid, one body each, so a walker and Trail routes bend round them
	post.CanTouch = false
	-- finger boards: 3.6 long (the pointing direction) x 1.4 tall x 0.4 thick, centre 2.3 studs out from the pole axis, stacked 1.5 apart
	local BOARDS = {
		{ "Board_Stall", V(-35, 1, 0), 2.6 }, -- seed bag -> the stall
		{ "Board_Stage", V(35, 1, 0), 4.1 }, -- scale -> the stage
		{ "Board_Patches", V(0, 1, 45), 5.6 }, -- plot -> the patches (the nearest gate front, Patch5's)
		{ "Board_Records", V(-22, 1, -46), 7.1 }, -- rosette -> the records board
	}
	for _, b in BOARDS do
		local d = V(b[2].X - base.X, 0, b[2].Z - base.Z).Unit
		local centre = base + d * 2.3 + V(0, b[3], 0)
		local cf = CFrame.lookAt(centre, centre + d) * CFrame.Angles(0, math.rad(90), 0) -- local +X along the bearing, the broad faces Front and Back
		B.part(sp, b[1], V(3.6, 1.4, 0.4), cf, "#f3e3c3", { cc = true, cq = true, ct = false, d3 = false })
	end
	sp.WorldPivot = CFrame.new(base)
	B.finish(sp, {})
	table.insert(made, string.format("Signpost %d parts", B.parts(sp)))
end

-- bunting (0.5 grid): rope, poles and pennants fused into one union per line
local PEN = { "#c8473a", "#f3e3c3", "#e2b53a", "#f0841c" }
local POLES = { -66, -54, 22, 66 } -- B2 had -66, -22, 22, 66; micro-pass C moved -22 to -54 on both lines
local COLLIDER = 2 -- studs across, per pole collider (stage B built 1)
for _, name in { "BuntingLine_North", "BuntingLine_South", "BuntingPoleColliders", "RecordsBoardRearFill" } do
	local old = hub.Decor:FindFirstChild(name)
	if old then
		B.supersede(old, "micro-pass C (decision 26, buglist #46): west pole x -22 -> -54, colliders 1 x 1 -> 2 x 2, the strip behind the Records Board closed")
		table.insert(made, "parked old " .. name)
	end
end
for name, z in { BuntingLine_North = -38.5, BuntingLine_South = 38.5 } do
	local boxes = { { "#6e4527", -66, 17, -0.25, 132, 0.5, 0.5 } }
	for _, x in POLES do
		table.insert(boxes, { "#8a5a35", x - 0.5, 1, -0.5, 1, 16, 1 })
	end
	local k = 0
	for i = 0, 51 do
		local xc = -63.75 + i * 2.5
		local nearPole = false
		for _, x in POLES do
			if math.abs(xc - x) < 1.6 then
				nearPole = true
			end
		end
		if not nearPole then
			k += 1
			table.insert(boxes, { PEN[k % 4 + 1], xc - 0.5, 15, -0.25, 1, 2, 0.5 })
		end
	end
	local t1 = os.clock()
	local u = B.fuse(hub.Decor, name, CFrame.new(0, 0, z), boxes, { collision = Enum.CollisionFidelity.Box, cc = false, cq = false, ct = false, tags = { "SeasonalDecor" } }) -- cq false: one bounding box would otherwise answer queries across the whole green's edge
	table.insert(made, string.format("%s %d boxes %.2fs size %s", name, #boxes, os.clock() - t1, tostring(u.Size)))
end
-- decision 11 (stage B): the eight bunting poles stand in the green's open floor, so they are solid. One transparent collider union of the eight COLLIDER x 16 x COLLIDER poles
-- (PreciseConvexDecomposition keeps the empty floor between the poles walkable; the BuntingLine unions above stay inert and carry the look)
do
	local poles = {}
	local h = COLLIDER / 2
	for _, z in { -38.5, 38.5 } do
		for _, x in POLES do
			table.insert(poles, { "#8a5a35", x - h, 1, z - h, COLLIDER, 16, COLLIDER })
		end
	end
	local col = B.fuse(hub.Decor, "BuntingPoleColliders", CFrame.identity, poles, { collision = Enum.CollisionFidelity.PreciseConvexDecomposition, cc = true, cq = true, ct = false, shadow = false })
	col.Transparency = 1
	table.insert(made, string.format("BuntingPoleColliders %d poles of %d x %d size %s", #poles, COLLIDER, COLLIDER, tostring(col.Size)))
end
-- the strip behind the Records Board (see MICRO-PASS C): one invisible solid, like the pole colliders (Transparency 1, CanCollide and CanQuery true, no touch, no shadow)
do
	local fill = B.part(hub.Decor, "RecordsBoardRearFill", V(16, 5, 3), CFrame.new(-22, 3.5, -48), "#8a5a35", { transparency = 1, cc = true, cq = true, ct = false, shadow = false })
	table.insert(made, string.format("RecordsBoardRearFill size %s at %s", tostring(fill.Size), tostring(fill.Position)))
end
return string.format("%s; total %.2fs", table.concat(made, "; "), os.clock() - t0)
