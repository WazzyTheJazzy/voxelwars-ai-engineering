assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d3-31-patches.luau (world-builder, giant-pumpkin v2 drop 3, stage A; revised in micro-pass C, 2026-10-14; Edit, swapped state, needs d3-20-lib)
-- B3: per patch Gate.GatePosts and Gate.GateLintel, and the five straight fence runs FenceRun_Back / _Left / _Right / _FrontLeft / _FrontRight
-- (they replace the parked GateArch and FenceRun); Patches.HedgeStrip_12 / _23 / _45 / _56. Each piece is fused once in patch 1's frame
-- (local +X right when looking out, local +Z = z_b into the patch) and cloned to the other five by the rigid frame change.
-- Deviation from B3, reported: GatePosts is one union of two posts 12 apart, so CollisionFidelity Box (the bounding box of both) would
-- seal the opening; it is PreciseConvexDecomposition (two boxes). The fence runs and hedges are solid slabs, Box, as B3 says (#23).
-- MICRO-PASS C (Game Master decision 26, buglist #45; world-builder, 2026-10-14): the hedge strips are HEDGE_H = 5 studs tall (B3 had 3). A character walking into the open end of the
--   3-stud solid stepped up and walked along its top for 32 studs (stage A, Test 4 f, HedgeStrip_23, _45, _56); it never did that on the 4.25-stud fence runs, and 5 is above both.
--   All four strips are rebuilt (_12's open end is behind the Records Board, but the two patch rows must match). Re-running this file REPLACES the hedge strips: the existing ones are
--   parked by D3B.supersede in ServerStorage.Drop3Stage.Superseded (never destroyed). The gates and fence runs are built once: a patch that has its GatePosts is left alone.
local B = _G.D3B
assert(B and workspace.Map:GetAttribute("Layout") == "Drop3", "load d3-20-lib and apply the swap first")
assert(B.supersede, "d3-20-lib is older than micro-pass C: paste it again (it defines D3B.supersede)")
local V = Vector3.new
local t0 = os.clock()
local patches = workspace.Map.Patches
local tmp = B.folder(workspace, "D3Temp")
local BOX = Enum.CollisionFidelity.Box
local made, tFuse = 0, 0
local gatesBuilt = patches.Patch1.Gate:FindFirstChild("GatePosts") ~= nil

if not gatesBuilt then
	local F1 = B.patchFrame(1)
	local D, W, CAP, RAIL1, RAIL2, R = "#6e4527", "#8a5a35", "#a67c52", "#936a41", "#a67c52", "#c8473a"
	local fence = { collision = BOX, cc = true, cq = true, ct = true }

	local function fencePost(list, x, z)
		table.insert(list, { D, x, 0, z, 1, 4, 1 })
		table.insert(list, { CAP, x, 4, z, 1, 0.25, 1 })
	end
	local tpl = {}
	-- gate (B3): two posts 1 x 16 x 1 at local x +-6.5, z_b 0..1, wood; the lintel x -7..7, y 15..16, dark wood with a fair-red band on the outer face (z_b 0)
	tpl.GatePosts = B.fuse(tmp, "GatePosts", F1, {
		{ D, -7, 0, 0, 1, 1, 1 }, { W, -7, 1, 0, 1, 14, 1 }, { D, -7, 15, 0, 1, 1, 1 },
		{ D, 6, 0, 0, 1, 1, 1 }, { W, 6, 1, 0, 1, 14, 1 }, { D, 6, 15, 0, 1, 1, 1 },
	}, { collision = Enum.CollisionFidelity.PreciseConvexDecomposition, cc = true, cq = true, ct = true })
	tpl.GateLintel = B.fuse(tmp, "GateLintel", F1, {
		{ D, -7, 15, 0.2, 14, 1, 0.8 }, { D, -7, 15, 0, 14, 0.25, 0.2 }, { D, -7, 15.75, 0, 14, 0.25, 0.2 }, { R, -7, 15.25, 0, 14, 0.5, 0.2 },
	}, { collision = BOX, cc = false, cq = false, ct = false })
	-- fence runs (B3): posts every 6-7 studs, rails at y 1..2 and 3..4, 4.25 tall
	local back, left, right, fl, fr = {}, {}, {}, {}, {}
	for _, x in { -19, -13, -7, -1, 5, 11, 18 } do
		fencePost(back, x, 49)
	end
	table.insert(back, { RAIL1, -19, 1, 49.25, 38, 1, 0.5 })
	table.insert(back, { RAIL2, -19, 3, 49.25, 38, 1, 0.5 })
	for _, z in { 0, 7, 14, 21, 28, 35, 42, 49 } do
		fencePost(left, -19, z)
		fencePost(right, 18, z)
	end
	table.insert(left, { RAIL1, -18.75, 1, 0, 0.5, 1, 50 })
	table.insert(left, { RAIL2, -18.75, 3, 0, 0.5, 1, 50 })
	table.insert(right, { RAIL1, 18.25, 1, 0, 0.5, 1, 50 })
	table.insert(right, { RAIL2, 18.25, 3, 0, 0.5, 1, 50 })
	for _, x in { -18, -13, -8 } do
		fencePost(fl, x, 0)
	end
	for _, x in { 7, 12, 17 } do
		fencePost(fr, x, 0)
	end
	table.insert(fl, { RAIL1, -18, 1, 0.25, 11, 1, 0.5 })
	table.insert(fl, { RAIL2, -18, 3, 0.25, 11, 1, 0.5 })
	table.insert(fr, { RAIL1, 7, 1, 0.25, 11, 1, 0.5 })
	table.insert(fr, { RAIL2, 7, 3, 0.25, 11, 1, 0.5 })
	tpl.FenceRun_Back = B.fuse(tmp, "FenceRun_Back", F1, back, fence)
	tpl.FenceRun_Left = B.fuse(tmp, "FenceRun_Left", F1, left, fence)
	tpl.FenceRun_Right = B.fuse(tmp, "FenceRun_Right", F1, right, fence)
	tpl.FenceRun_FrontLeft = B.fuse(tmp, "FenceRun_FrontLeft", F1, fl, fence)
	tpl.FenceRun_FrontRight = B.fuse(tmp, "FenceRun_FrontRight", F1, fr, fence)
	tFuse = os.clock() - t0

	for n = 1, 6 do
		local patch = patches["Patch" .. n]
		local delta = B.patchFrame(n) * F1:Inverse()
		for name, src in tpl do
			local c = src:Clone()
			c:PivotTo(delta * src:GetPivot())
			c.Parent = if name == "GatePosts" or name == "GateLintel" then patch.Gate else patch
			made += 1
		end
	end
	for _, src in tpl do
		src:Destroy()
	end
end

-- hedge strips (B3; micro-pass C: HEDGE_H studs): Hedgerow-style unions 3 wide x HEDGE_H tall x 50 long (X across, Z along), centred in each 6-stud gap, solid, Box.
-- Two plain layers (dark base, mid green) under HEDGE_H - 2 dappled leaf layers (light 3 long, mid 2 long), each dappled two studs further along than the one below.
local HEDGE_H = 5
local parked = 0
for _, name in { "HedgeStrip_12", "HedgeStrip_23", "HedgeStrip_45", "HedgeStrip_56" } do
	local old = patches:FindFirstChild(name)
	if old then
		B.supersede(old, "micro-pass C (decision 26, buglist #45): 3 -> 5 studs tall")
		parked += 1
	end
end
local hedge = { { "#4a8728", -1.5, 0, -25, 3, 1, 50 }, { "#5c9a3c", -1.5, 1, -25, 3, 1, 50 } }
for y = 2, HEDGE_H - 1 do
	local shift = (y - 2) * 2
	for i = -1, 10 do
		local a = -25 + i * 5 - shift
		for _, seg in { { a, a + 3, "#6ead4f" }, { a + 3, a + 5, "#5c9a3c" } } do
			local lo, hi = math.max(seg[1], -25), math.min(seg[2], 25)
			if hi - lo > 0.01 then
				table.insert(hedge, { seg[3], -1.5, y, lo, 3, 1, hi - lo })
			end
		end
	end
end
local t1 = os.clock()
local hedgeTpl = B.fuse(tmp, "HedgeStrip_12", CFrame.new(-22, 0, -73), hedge, { collision = BOX, cc = true, cq = true, ct = true })
local tHedge = os.clock() - t1
local hedges = 0
for name, pos in { HedgeStrip_12 = V(-22, 0, -73), HedgeStrip_23 = V(22, 0, -73), HedgeStrip_45 = V(-22, 0, 73), HedgeStrip_56 = V(22, 0, 73) } do
	local c = hedgeTpl:Clone()
	c.Name = name
	c:PivotTo(hedgeTpl:GetPivot() + (pos - V(-22, 0, -73)))
	c.Parent = patches
	hedges += 1
end
hedgeTpl:Destroy()
return string.format("%d gate/fence pieces built (%s); %d hedge strips parked, %d built (%d boxes each, union %.2fs, %d studs tall); fuse %.2fs, total %.2fs; D3Temp children left: %d", made, if gatesBuilt then "left alone, 42 expected on a first build" else "first build, 42 expected", parked, hedges, #hedge, tHedge, HEDGE_H, tFuse, os.clock() - t0, #tmp:GetChildren())
