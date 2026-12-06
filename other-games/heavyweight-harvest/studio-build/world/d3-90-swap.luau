assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place")
-- d3-90-swap.luau (world-builder, giant-pumpkin v2 drop 3, architecture-v2-drop3 D; Edit via execute_luau)
-- The Drop 3 swap: ONE reversible switch between the Drop 2 world (Workspace.Map as live v173) and the Drop 3 world.
--   MODE "status"   Layout value; counts of staged, parked and D2Pivot-carrying instances; the tag census; leftovers.
--   MODE "apply"    Layout "Swapping" -> 1 record D2Pivot/D2Size/D2A_* where absent -> 2 move: the B3 patch rigid
--                   transforms and the B2 unit rigid transforms (BEFORE the park: a Model's implicit pivot freezes at the
--                   first PivotTo on an ancestor, and parking GateArch first would freeze the Gate with the wrong centre)
--                   -> 3 park the old-only pieces into ServerStorage.Drop2Parked (ParkedFrom, ParkedTags; tags stripped),
--                   then every re-placed child and the per-row placements -> 4 install ServerStorage.Drop3Stage.New
--                   (SwapTags become tags) -> 5 the Perimeter trees and piles move into Countryside.Near and Perimeter is
--                   parked -> 6 Terrain (d3-12-terrain.luau, _G.D3Terrain) -> 7 Atmosphere (B7) and Layout "Drop3".
--   MODE "undo"     Layout "Swapping" -> 1 trees and piles go home -> 2 every top-most D3 instance goes back to
--                   Drop3Stage.New at its path (tags -> SwapTags) -> 3 patches, units, re-placed children and rows go back
--                   (rigid inverse, then D2Pivot, D2Size, D2A_*) -> 4 parked pieces return to ParkedFrom with their tags
--                   -> 5 Terrain clear -> 6 Drop 2 Atmosphere -> 7 Layout "Drop2", every bookkeeping attribute stripped.
--   MODE "finalize" (after the release is verified live, never before) strips D2Pivot, D3 and SwapTags and deletes
--                   Drop2Parked and the empty stage.
-- STEP 0 runs every step in one call (all of it is well under 8 s); STEP n runs just step n of apply or undo.
-- Idempotent: D2* records are written only where absent, rigid moves are guarded by D3Moved, re-placements are absolute.
-- Invariant: while Layout is "Drop2" no instance under Map carries D2Pivot, D2Size, D2A_*, D2Parent, D3Moved, D3, SwapTags,
-- ParkedFrom or ParkedTags and nothing under ServerStorage carries a tag, so d3-01-inventory compares EQUAL to the baseline.
-- Cache: running this file leaves _G.D3Swap; later calls in the same Studio session use `return _G.D3Swap.run("undo", 0)`.
-- Session rule: poses of Drop 2 pieces change only in the tables below, never by hand. A new piece made while swapped gets
-- the attribute D3 = true at birth (its tags are real tags there; undo turns them into the attribute SwapTags).
-- Stage B additions (2026-10-14): PROPS (decision 11: property edits to Drop 2 pieces, kept in D2P_<Property> and put back at undo),
-- the slot 3-5 sign poses (decision 12) and the growers' row (decision 13).
-- Micro-pass C (2026-10-14): no swap table changed (the bunting poles, their colliders, RecordsBoardRearFill and the hedge strips are Drop 3 pieces, staged and installed by
-- their D3 mark). Drop 3 pieces a later pass replaces are parked by D3B.supersede (world/d3-20-lib.luau) in ServerStorage.Drop3Stage.Superseded: apply and undo never read the
-- folder, MODE "status" counts it, MODE "finalize" deletes it with the rest of Drop3Stage.
local MODE = "status" -- "status" | "apply" | "undo" | "finalize"
local STEP = 0

local CS = game:GetService("CollectionService")
local SS = game:GetService("ServerStorage")
local Lighting = game:GetService("Lighting")
local MAP = workspace:WaitForChild("Map")
local V3 = Vector3.new

-- B3: the six patches. Old gate (point on the ground, look) -> new gate; s1 = -1 where plot 1 is on the left (patches 1-3).
local GATES = {
	{ V3(-36, 0, -40), V3(1, 0, 0), V3(-44, 0, -48), V3(0, 0, 1), -1 },
	{ V3(-36, 0, 0), V3(1, 0, 0), V3(0, 0, -48), V3(0, 0, 1), -1 },
	{ V3(-36, 0, 40), V3(1, 0, 0), V3(44, 0, -48), V3(0, 0, 1), -1 },
	{ V3(36, 0, -40), V3(-1, 0, 0), V3(-44, 0, 48), V3(0, 0, -1), 1 },
	{ V3(36, 0, 0), V3(-1, 0, 0), V3(0, 0, 48), V3(0, 0, -1), 1 },
	{ V3(36, 0, 40), V3(-1, 0, 0), V3(44, 0, 48), V3(0, 0, -1), 1 },
}
-- M = lookAt(new, new + newLook) * lookAt(old, old + oldLook):Inverse()   (B2)
local function rigid(oldP: Vector3, oldL: Vector3, newP: Vector3, newL: Vector3): CFrame
	return CFrame.lookAt(newP, newP + newL) * CFrame.lookAt(oldP, oldP + oldL):Inverse()
end
-- B2: three rigid units
local UNITS = {
	{ rigid(V3(0, 0, 11), V3(0, 0, -1), V3(38, 0, 0), V3(-1, 0, 0)), { "Hub/WeighStage", "Hub/Podium", "Hub/People/Host" } },
	{ rigid(V3(0, 0, -14), V3(0, 0, 1), V3(-38, 0, 0), V3(1, 0, 0)), { "Hub/SeedStall", "Hub/People/Keeper" } },
	{ rigid(V3(22, 0, 0), V3(-1, 0, 0), V3(-22, 0, -45), V3(0, 0, 1)), { "Hub/RecordsBoard" } },
}
-- B2/B3/B4: per-row placements. Fields: xz {x, z} (y kept) | pos | yaw (absolute degrees) | aim (lookAt point) | aimxz | inherit
-- (the piece sits inside a piece that moved already: keep its current position and rotation) | size | y (absolute, inherit only)
-- | attrs (documentation or aim attributes; the old value is kept in D2A_<name>).
local ROWS = {
	{ "Hub/SpawnLocation", yaw = -90 },
	-- Decision 11 made the four lawn benches collidable. At B2's (+-6, +-15) they sit in the middle of the green and the Trail's navmesh then stretches six of the 24
	-- gate-front and spawn routes to 1.14-1.73 of the straight line (A6 allows 1.10; world/d3-43, measured 2026-10-14). At the lawn's compass points the worst ratio is 1.034
	-- (also 1.038 at (0, +-24), (+-22, 0) and 1.035 at (0, +-28), (+-18, 0)), so the benches stand there: north and south of the spawn, west and east of it.
	{ "Hub/Decor/HayBaleStack_01", xz = { 0, -26 } },
	{ "Hub/Decor/HayBaleStack_02", xz = { 0, 26 } },
	{ "Hub/Decor/HayBaleStack_03", xz = { 20, 0 } },
	{ "Hub/Decor/HayBaleStack_04", xz = { -20, 0 } },
	{ "Hub/Decor/LanternPost_01", xz = { 35, -35 } },
	{ "Hub/Decor/LanternPost_02", xz = { -35, -35 } },
	{ "Hub/Decor/LanternPost_03", xz = { 35, 35 } },
	{ "Hub/Decor/LanternPost_04", xz = { -35, 35 } },
	{ "Hub/Decor/LanternPost_05", xz = { -33, -11 } },
	{ "Hub/Decor/LanternPost_06", xz = { -33, 11 } },
	{ "Hub/Decor/Scarecrow", xz = { -58, -11 }, yaw = 0 },
	{ "Hub/Decor/CornStalks_01", xz = { -49, -10 } },
	{ "Hub/Decor/CornStalks_02", xz = { -49, 10 } },
	{ "Hub/LeafSource", pos = V3(0, 30, 0), yaw = 0, size = V3(70, 0.5, 70) },
	-- Game Master decision 13 (stage A #5): the growers' row is spread ACROSS the weigh-in shot, not along it: x 58 at z 14, 20, 26, facing -X,
	-- each trolley 3 studs behind its grower (x 61). The Home values stay.
	{ "Hub/People/Fairgoer1", xz = { 58, 14 }, yaw = 90, attrs = { Home = "GrowerRow" } },
	{ "Hub/People/Fairgoer2", xz = { 58, 20 }, yaw = 90, attrs = { Home = "GrowerRow" } },
	{ "Hub/People/Fairgoer3", xz = { 58, 26 }, yaw = 90, attrs = { Home = "GrowerRow" } },
	-- B2 stands Fairgoer4 at (-14, -40); with decision 11's colliders the Trail's Patch1 arrival-to-podium route passes 3.8 studs from him (4 needed, world/d3-49 zone 3),
	-- so he stands 3 studs nearer the board (-14, -43), still facing it.
	{ "Hub/People/Fairgoer4", xz = { -14, -43 }, aimxz = { -22, -46 }, attrs = { Home = "Board" } },
	{ "Hub/GrowerTrolleys/Trolley1", xz = { 61, 14 }, yaw = 0 },
	{ "Hub/GrowerTrolleys/Trolley2", xz = { 61, 20 }, yaw = 0 },
	{ "Hub/GrowerTrolleys/Trolley3", xz = { 61, 26 }, yaw = 0 },
	{ "Hub/GrowerTrolleys/Trolley1/ShowPumpkin", inherit = true, yaw = 90 },
	{ "Hub/GrowerTrolleys/Trolley2/ShowPumpkin", inherit = true, yaw = 90 },
	{ "Hub/GrowerTrolleys/Trolley3/ShowPumpkin", inherit = true, yaw = 90 },
	{ "Hub/Podium/Plate1", inherit = true, size = V3(5, 2.5, 0.2), y = 2.5 }, -- #44 (the plate resize)
	{ "Hub/Podium/Plate2", inherit = true, size = V3(5, 2.5, 0.2), y = 2.5 },
	{ "Hub/Podium/Plate3", inherit = true, size = V3(5, 1.9, 0.2), y = 2 },
	{ "Hub/CameraPoint", pos = V3(-60, 40, -70), aim = V3(0, 4, 0), attrs = { LookAt = V3(0, 4, 0) } },
	-- B2 (-150, 30, 60) lies inside the Market Lane Bounds (x -190..-124, z -30..60, y 0..60; B5 zone 5): 12 studs south of that edge it frames the same view
	{ "FairPaths/CameraPoint", pos = V3(-150, 30, 72), aim = V3(-100, 2, 15), attrs = { LookAt = V3(-100, 2, 15) } },
	{ "Patches/CameraPoint", pos = V3(0, 120, 160), aim = V3(0, 2, -20), attrs = { LookAt = V3(0, 2, -20) } },
	{ "FairPaths/LeafSourceWest", pos = V3(0, 28, -42), yaw = 0, size = V3(120, 0.5, 12) },
	{ "FairPaths/LeafSourceEast", pos = V3(0, 28, 42), yaw = 0, size = V3(120, 0.5, 12) },
	{ "FairPaths/SeedCart", pos = V3(-344, 0, 38), aim = V3(-320, 0, 40) }, -- B6: parked at Waypoint01, facing Waypoint02
}
-- Game Master decision 11 (stage A #3): decor a player could walk into becomes collidable, so the Trail bends round it (agent radius 2).
-- One body each (the hay bales are single unions; a lantern post's Post union), CollisionFidelity Box as built. Property edits to Drop 2 pieces are
-- recorded in D2P_<Property> (step 1) and put back at undo (step 3). The Signpost post and the bunting poles are Drop 3 pieces, collidable at birth.
local PROPS = {}
for i = 1, 4 do
	table.insert(PROPS, { `Hub/Decor/HayBaleStack_0{i}`, { CanCollide = true } })
end
for i = 1, 6 do
	table.insert(PROPS, { `Hub/Decor/LanternPost_0{i}/Post`, { CanCollide = true } })
end
for n = 1, 6 do
	for k = 1, 2 do
		table.insert(PROPS, { `Patches/Patch{n}/Decor/LanternPost_0{k}/Post`, { CanCollide = true } })
	end
end
-- Old-only pieces (D.3 / 3): parked, never deleted. Perimeter goes last, after its trees and piles moved out (step 5).
local PARK = { "Ground/Grass", "FairPaths/WestPath", "FairPaths/EastPath", "FairPaths/CartRoute", "Hub/PlazaFloor", "Hub/PlazaBorder", "Hub/Decor/BuntingLine_West", "Hub/Decor/BuntingLine_East" }
for n = 1, 6 do
	table.insert(PARK, `Patches/Patch{n}/Gate/GateArch`)
	table.insert(PARK, `Patches/Patch{n}/FenceRun`)
end
-- B4: the 24 v1 AutumnTrees (by name) and 6 PumpkinPiles go to Countryside.Near
local TREE_SLOTS = {}
for pass = 1, 2 do
	for i = 0, 9 do
		local z = (if i % 2 == 0 then 104 else 108) * (if pass == 1 then -1 else 1)
		table.insert(TREE_SLOTS, { -60 + i * 122 / 9, z })
	end
end
for _, p in { { -72, -6 }, { -84, 2 }, { -76, 30 }, { -90, 36 } } do
	table.insert(TREE_SLOTS, p)
end
-- B4 puts the district-gate piles at z +-62, which is 4 studs inside the Festival Field and Glasshouse Garden Bounds (B5 zone 5: scenery keeps out). Stage B moves them
-- to z +-54, the same 4 studs on the walk's side of each gate line, beside the district paths.
local PILE_SLOTS = { { 80, -54 }, { 100, -54 }, { 80, 54 }, { 100, 54 }, { -192, 0 }, { -192, 30 } }
-- B7: Atmosphere
local ATM_D2 = { Density = 0.28, Offset = 0.1, Haze = 1.2, Glare = 0.15 }
local ATM_D3 = { Density = 0.35, Offset = 0.25, Haze = 1.8, Glare = 0.2 }

-- ---------------------------------------------------------------- helpers
local function rel(inst: Instance): string
	local names, cur = {}, inst
	while cur ~= MAP do
		table.insert(names, 1, cur.Name)
		cur = cur.Parent :: Instance
	end
	return table.concat(names, "/")
end
local function at(root: Instance, path: string): Instance?
	local cur: Instance? = root
	for seg in string.gmatch(path, "[^/]+") do
		cur = (cur :: Instance):FindFirstChild(seg)
		if not cur then
			return nil
		end
	end
	return cur
end
local function depth(inst: Instance): number
	local n, cur = 0, inst
	while cur ~= MAP do
		n += 1
		cur = cur.Parent :: Instance
	end
	return n
end
local function folderIn(parent: Instance, name: string): Folder
	local f = parent:FindFirstChild(name)
	if not f then
		f = Instance.new("Folder")
		f.Name = name
		f.Parent = parent
	end
	return f :: Folder
end
local function proxy(root: Instance, path: string): Instance -- plain Folders mirroring a Map path
	local cur = root
	for seg in string.gmatch(path, "[^/]+") do
		cur = folderIn(cur, seg)
	end
	return cur
end
local function stageRoot(): Folder
	return folderIn(folderIn(SS, "Drop3Stage"), "New")
end
local function selfAndDesc(root: Instance): { Instance }
	local t = root:GetDescendants()
	table.insert(t, 1, root)
	return t
end
local function stripTags(root: Instance, attr: string)
	for _, inst in selfAndDesc(root) do
		local tags = CS:GetTags(inst)
		if #tags > 0 then
			inst:SetAttribute(attr, table.concat(tags, ","))
			for _, tag in tags do
				CS:RemoveTag(inst, tag)
			end
		end
	end
end
local function restoreTags(root: Instance, attr: string)
	for _, inst in selfAndDesc(root) do
		local s = inst:GetAttribute(attr)
		if s then
			for tag in string.gmatch(s :: string, "[^,]+") do
				CS:AddTag(inst, tag)
			end
			inst:SetAttribute(attr, nil)
		end
	end
end
local function topD3(root: Instance, out: { Instance }): { Instance } -- top-most D3-marked instances below root
	for _, c in root:GetChildren() do
		if c:GetAttribute("D3") then
			table.insert(out, c)
		else
			topD3(c, out)
		end
	end
	return out
end
local function pruneEmpty(root: Instance) -- drop empty proxy folders (never a D3-marked one)
	for _, c in root:GetChildren() do
		if c:IsA("Folder") and not c:GetAttribute("D3") then
			pruneEmpty(c)
			if #c:GetChildren() == 0 then
				c:Destroy()
			end
		end
	end
end
local function layout(): string
	return (MAP:GetAttribute("Layout") :: string?) or "none"
end
local function patchFrame(n: number): (CFrame, number, CFrame)
	local g = GATES[n]
	return CFrame.lookAt(g[3], g[3] + g[4]), g[5], rigid(g[1], g[2], g[3], g[4])
end
-- the rigid-moved pose of an instance whose D2Pivot is recorded: M * D2Pivot
local function d2(inst: Instance): CFrame
	return (inst:GetAttribute("D2Pivot") or (inst :: any):GetPivot()) :: CFrame
end

-- B3 re-placed children of one patch: { path, kind, target CFrame } from the patch frame F (absolute, from D2Pivot)
local function patchPlacements(n: number): { any }
	local F, s1, M = patchFrame(n)
	local P = `Patches/Patch{n}`
	local out = {}
	local function add(path: string, pos: Vector3, look: Vector3?)
		local inst = at(MAP, path)
		if not inst then
			return
		end
		local cf: CFrame
		if look then
			cf = CFrame.lookAt(pos, pos + look)
		else -- orientation = the rigid-moved one
			local rot = M * d2(inst)
			cf = CFrame.new(pos) * (rot - rot.Position)
		end
		table.insert(out, { inst, cf })
	end
	local s12, c12, s16, c16 = math.sin(math.rad(12)), math.cos(math.rad(12)), math.sin(math.rad(16)), math.cos(math.rad(16))
	local arrival = F:PointToWorldSpace(V3(0, 4, 24))
	local aLook = F:VectorToWorldSpace(V3(s1 * s12, 0, -c12))
	add(`{P}/Gate/ArrivalPoint`, arrival, aLook)
	local head = F:PointToWorldSpace(V3(0, 5.69, 24))
	local cLook = F:VectorToWorldSpace(V3(s1 * s12 * c16, -s16, -c12 * c16))
	add(`{P}/Gate/SpawnCameraMark`, head - cLook * 12.5, cLook)
	local host = F:PointToWorldSpace(V3(-4.5 * s1, 1.1, 3))
	add(`{P}/Gate/HostMark`, host, V3(arrival.X - host.X, 0, arrival.Z - host.Z).Unit)
	add(`{P}/Gate/OwnerSign`, F:PointToWorldSpace(V3(0, 17, 0.5)))
	add(`{P}/Gate/RibbonRail`, F:PointToWorldSpace(V3(0, 19, 0.5)))
	add(`{P}/Decor/LanternPost_01`, F:PointToWorldSpace(V3(-8.5, 1, -1.5)))
	add(`{P}/Decor/LanternPost_02`, F:PointToWorldSpace(V3(8.5, 1, -1.5)))
	-- the corn stalks and the hay bale stand against the back of the patch; the new FenceRun_Back (z_b 49..50) would cut them by up to 0.5 studs
	-- (found by the overlap check of 2026-10-14), so they move 0.75 studs toward the gate along the patch frame
	for _, nm in { "CornStalks_01", "CornStalks_02", "HayBaleStack" } do
		local inst = at(MAP, `{P}/Decor/{nm}`)
		if inst then
			add(`{P}/Decor/{nm}`, (M * d2(inst)).Position + F:VectorToWorldSpace(V3(0, 0, -0.75)))
		end
	end
	-- B3 puts slot 2's sign at (-7 * s1, 12); from the arrival camera (-2.5 * s1, 9.14, 35.75) the sign's box then sits on the ray to the HostMark
	-- (clearance 0.00, found by d3-42 on 2026-10-14), so F Test 4 c fails. (-9 * s1, 12) clears it by 1.43 studs and stays 5.7 from the PromptAnchor.
	-- Game Master decision 12 (stage A #4): B3's slot 3-5 signs covered 10.7%, 7.1% and a corner of the 844 x 390 arrival frame. They move to the far side of
	-- their beds (slot 3 toward the gate, away from the camera's line to plot 1; slot 4 to the back corner outside the camera's yaw; slot 5 level with the
	-- camera, off to the side): screen-space bounding rectangle 2.5%, 0.0%, 1.1% (world/d3-42), each still facing the ArrivalPoint.
	-- Stage B zone 3 scan (world/d3-49): the slot 2 sign at (-9 * s1, 12) stood 3.19 studs from the arrival-to-stall routes (non-colliding decor needs 4); (-10.5 * s1, 12) clears it.
	local SIGNS = { [2] = { -10.5 * s1, 12 }, [3] = { 12.5 * s1, 18.5 }, [4] = { -13.5 * s1, 29.5 }, [5] = { 10 * s1, 34 } }
	for k, lz in SIGNS do
		for _, nm in { "PriceSign", "PriceSignStakes" } do
			local p = F:PointToWorldSpace(V3(lz[1], if nm == "PriceSign" then 3.5 else 1.5, lz[2]))
			add(`{P}/Slot{k}/{nm}`, p, V3(arrival.X - p.X, 0, arrival.Z - p.Z).Unit)
		end
	end
	return out
end

-- ---------------------------------------------------------------- the pieces that need a D2Pivot record (step 1)
local function recordList(): { Instance }
	local list = {}
	local function push(path: string)
		local inst = at(MAP, path)
		if inst and inst:IsA("PVInstance") then
			table.insert(list, inst)
		end
	end
	for n = 1, 6 do
		push(`Patches/Patch{n}`)
		for _, e in patchPlacements(n) do
			table.insert(list, e[1])
		end
	end
	for _, u in UNITS do
		for _, p in u[2] do
			push(p)
		end
	end
	for _, r in ROWS do
		push(r[1])
	end
	for _, path in PARK do
		push(path) -- a parked piece that sat inside a moved Patch is put back at its Drop 2 pose when it returns
	end
	local per = at(MAP, "Perimeter")
	if per then
		for _, c in per:GetChildren() do
			if string.match(c.Name, "^AutumnTree_%d+$") or string.match(c.Name, "^PumpkinPile_%d+$") then
				table.insert(list, c)
			end
		end
	end
	return list
end

-- ---------------------------------------------------------------- APPLY
local APPLY = {}

APPLY[1] = function(): string
	MAP:SetAttribute("Layout", "Swapping")
	local n = 0
	for _, inst in recordList() do
		if inst:GetAttribute("D2Pivot") == nil then
			inst:SetAttribute("D2Pivot", (inst :: any):GetPivot())
			n += 1
		end
	end
	for _, r in ROWS do
		local inst = at(MAP, r[1])
		if inst then
			if r.size and inst:GetAttribute("D2Size") == nil then
				inst:SetAttribute("D2Size", (inst :: BasePart).Size)
			end
			for k in r.attrs or {} do
				if inst:GetAttribute("D2A_" .. k) == nil then
					inst:SetAttribute("D2A_" .. k, assert(inst:GetAttribute(k), "no attribute " .. k .. " on " .. r[1]))
				end
			end
		end
	end
	local nProps = 0
	for _, pr in PROPS do
		local inst = at(MAP, pr[1])
		if inst then
			for k in pr[2] do
				if inst:GetAttribute("D2P_" .. k) == nil then
					inst:SetAttribute("D2P_" .. k, (inst :: any)[k])
					nProps += 1
				end
			end
		end
	end
	return `1 record: {n} new D2Pivot records, {nProps} property records`
end

-- Step 2 comes before the park on purpose: a Model nobody gave a pivot has an implicit one (its bounding-box centre), and the first PivotTo
-- on an ancestor freezes it where it is at that moment. The Gate models lose GateArch in the park, so freezing after it would bake a
-- different centre into them and undo would hand back a Gate with a moved pivot (round trip 1, 2026-10-14). Rigid moves first.
APPLY[2] = function(): string
	local moved = 0
	local function moveRigid(inst: Instance, M: CFrame)
		if inst:GetAttribute("D3Moved") then
			return
		end
		;(inst :: any):PivotTo(M * (inst :: any):GetPivot())
		inst:SetAttribute("D3Moved", true)
		moved += 1
	end
	for n = 1, 6 do
		local _, _, M = patchFrame(n)
		local patch = at(MAP, `Patches/Patch{n}`)
		if patch then
			moveRigid(patch, M)
		end
	end
	for _, u in UNITS do
		for _, p in u[2] do
			local inst = at(MAP, p)
			if inst then
				moveRigid(inst, u[1])
			end
		end
	end
	return `2 rigid: {moved} pieces moved (6 patches, 3 units' members)`
end

APPLY[3] = function(): string
	local parked = folderIn(SS, "Drop2Parked")
	local nPark, placed = 0, 0
	for _, path in PARK do
		local inst = at(MAP, path)
		if inst then
			local ParentPath = rel(inst.Parent :: Instance)
			inst:SetAttribute("ParkedFrom", "Map" .. (if ParentPath == "" then "" else "/" .. ParentPath))
			stripTags(inst, "ParkedTags")
			inst.Parent = proxy(parked, ParentPath)
			nPark += 1
		end
	end
	-- placements, shallow first (a trolley before its pumpkin); inherit rows read the pose their parent has by then
	local jobs = {} -- { depth, inst, cf or false, row or false }
	for n = 1, 6 do
		for _, e in patchPlacements(n) do
			table.insert(jobs, { depth(e[1]), e[1], e[2], false })
		end
	end
	for _, r in ROWS do
		local inst = at(MAP, r[1])
		if inst then
			local cf: any = false
			if not r.inherit then
				local old = d2(inst)
				local pos = r.pos or (r.xz and V3(r.xz[1], old.Y, r.xz[2])) or old.Position
				if r.aim then
					cf = CFrame.lookAt(pos, r.aim)
				elseif r.aimxz then
					cf = CFrame.lookAt(pos, V3(r.aimxz[1], pos.Y, r.aimxz[2]))
				elseif r.yaw then
					cf = CFrame.new(pos) * CFrame.Angles(0, math.rad(r.yaw), 0)
				else
					cf = CFrame.new(pos) * (old - old.Position)
				end
			end
			table.insert(jobs, { depth(inst), inst, cf, r })
		end
	end
	table.sort(jobs, function(a, b)
		return a[1] < b[1]
	end)
	for _, j in jobs do
		local inst, cf, r = j[2] :: any, j[3], j[4]
		if r and r.inherit then
			local cur = inst:GetPivot()
			local rot = if r.yaw then CFrame.Angles(0, math.rad(r.yaw), 0) else cur - cur.Position
			cf = CFrame.new(cur.X, r.y or cur.Y, cur.Z) * rot
		end
		inst:PivotTo(cf)
		if r then
			if r.size then
				inst.Size = r.size
			end
			for k, v in r.attrs or {} do
				inst:SetAttribute(k, v)
			end
		end
		placed += 1
	end
	local nProps = 0
	for _, pr in PROPS do
		local inst = at(MAP, pr[1])
		if inst then
			for k, v in pr[2] do
				(inst :: any)[k] = v
			end
			nProps += 1
		end
	end
	return `3 park and place: {nPark} pieces parked, {placed} placements, {nProps} property rows`
end

APPLY[4] = function(): string
	local n, parts = 0, 0
	local New = stageRoot()
	for _, piece in topD3(New, {}) do
		local ParentPath = ""
		local cur = piece.Parent :: Instance
		while cur ~= New do
			ParentPath = cur.Name .. (if ParentPath == "" then "" else "/" .. ParentPath)
			cur = cur.Parent :: Instance
		end
		local dest = at(MAP, ParentPath)
		assert(dest, "install: no destination Map/" .. ParentPath .. " for " .. piece.Name)
		assert(not dest:FindFirstChild(piece.Name), "install: " .. ParentPath .. "/" .. piece.Name .. " already exists")
		piece.Parent = dest
		restoreTags(piece, "SwapTags")
		n += 1
	end
	pruneEmpty(New)
	return `4 install: {n} staged pieces installed`
end

APPLY[5] = function(): string
	local per = at(MAP, "Perimeter")
	local c = MAP:FindFirstChild("Countryside")
	if not c then
		c = Instance.new("Folder")
		c.Name = "Countryside"
		c:SetAttribute("D3", true)
		c.Parent = MAP
	end
	local near = folderIn(c, "Near")
	local trees, piles = {}, {}
	if per then
		for _, ch in per:GetChildren() do
			if string.match(ch.Name, "^AutumnTree_%d+$") then
				table.insert(trees, ch)
			elseif string.match(ch.Name, "^PumpkinPile_%d+$") then
				table.insert(piles, ch)
			end
		end
	end
	local function byName(a: Instance, b: Instance)
		return a.Name < b.Name
	end
	table.sort(trees, byName)
	table.sort(piles, byName)
	local function put(list: { Instance }, slots: { { number } })
		for i, inst in list do
			local slot = slots[i]
			local old = d2(inst)
			inst:SetAttribute("D2Parent", "Map/Perimeter")
			;(inst :: any):PivotTo(CFrame.new(slot[1], old.Y, slot[2]) * (old - old.Position))
			inst.Parent = near
		end
	end
	put(trees, TREE_SLOTS)
	put(piles, PILE_SLOTS)
	local parkedN = 0
	if per then
		local parked = folderIn(SS, "Drop2Parked")
		per:SetAttribute("ParkedFrom", "Map")
		stripTags(per, "ParkedTags")
		per.Parent = parked
		parkedN = 1
	end
	return `5 trees/piles: {#trees} trees, {#piles} piles into Countryside.Near, Perimeter parked {parkedN}`
end

APPLY[6] = function(): string
	local t = (_G :: any).D3Terrain
	assert(t, "terrain tool not loaded: run d3-12-terrain.luau first (it leaves _G.D3Terrain)")
	return "6 " .. t.build()
end

APPLY[7] = function(): string
	local atm = Lighting:FindFirstChildOfClass("Atmosphere")
	assert(atm, "no Lighting.Atmosphere")
	for k, v in ATM_D3 do
		(atm :: any)[k] = v
	end
	MAP:SetAttribute("Layout", "Drop3")
	return "7 atmosphere written, Layout Drop3"
end

-- ---------------------------------------------------------------- UNDO
local UNDO = {}

local function resolveHome(path: string): Instance?
	local rest = string.gsub(path, "^Map/?", "")
	local real = at(MAP, rest)
	if real then
		return real
	end
	local parked = SS:FindFirstChild("Drop2Parked")
	return parked and at(parked, rest) or nil
end

UNDO[1] = function(): string
	local list = {}
	for _, inst in MAP:GetDescendants() do
		if inst:GetAttribute("D2Parent") then
			table.insert(list, inst)
		end
	end
	for _, inst in list do
		local home = assert(resolveHome(inst:GetAttribute("D2Parent") :: string), "undo: no home for " .. inst.Name)
		inst.Parent = home
		;(inst :: any):PivotTo(d2(inst))
		inst:SetAttribute("D2Parent", nil)
		inst:SetAttribute("D2Pivot", nil)
	end
	return `1 home: {#list} trees and piles back in Perimeter`
end

UNDO[2] = function(): string
	local New = stageRoot()
	local list = topD3(MAP, {})
	for _, piece in list do
		local ParentPath = rel(piece.Parent :: Instance)
		stripTags(piece, "SwapTags")
		piece.Parent = proxy(New, ParentPath)
	end
	return `2 stage: {#list} D3 pieces back in Drop3Stage.New`
end

UNDO[3] = function(): string
	local list, bad = {}, {}
	for _, inst in MAP:GetDescendants() do
		if inst:GetAttribute("D2Pivot") ~= nil then
			table.insert(list, inst)
		end
	end
	table.sort(list, function(a, b)
		return depth(a) < depth(b)
	end)
	local rigidInv = {} -- inst -> M:Inverse()
	for n = 1, 6 do
		local _, _, M = patchFrame(n)
		local patch = at(MAP, `Patches/Patch{n}`)
		if patch then
			rigidInv[patch] = M:Inverse()
		end
	end
	for _, u in UNITS do
		for _, p in u[2] do
			local inst = at(MAP, p)
			if inst then
				rigidInv[inst] = u[1]:Inverse()
			end
		end
	end
	for _, inst in list do
		local inst2 = inst :: any
		local target = d2(inst)
		local inv = rigidInv[inst]
		if inv and inst:GetAttribute("D3Moved") then
			inst2:PivotTo(inv * inst2:GetPivot())
		else
			inst2:PivotTo(target)
		end
		local size = inst:GetAttribute("D2Size")
		if size then
			inst2.Size = size
		end
		for name, v in inst:GetAttributes() do
			if string.sub(name, 1, 4) == "D2A_" then
				inst:SetAttribute(string.sub(name, 5), v)
				inst:SetAttribute(name, nil)
			end
		end
		table.insert(bad, { inst, target })
	end
	local worst, who = 0, ""
	for _, e in bad do
		local d = ((e[1] :: any):GetPivot().Position - (e[2] :: CFrame).Position).Magnitude
		if d > worst then
			worst, who = d, rel(e[1])
		end
	end
	for _, inst in list do
		inst:SetAttribute("D2Pivot", nil)
		inst:SetAttribute("D2Size", nil)
		inst:SetAttribute("D3Moved", nil)
	end
	-- property rows (decision 11): put each recorded Drop 2 value back, then drop the record
	local nProps = 0
	for _, pr in PROPS do
		local inst = at(MAP, pr[1])
		if inst then
			for k in pr[2] do
				local old = inst:GetAttribute("D2P_" .. k)
				if old ~= nil then
					(inst :: any)[k] = old
					inst:SetAttribute("D2P_" .. k, nil)
					nProps += 1
				end
			end
		end
	end
	return string.format("3 restore: %d pieces back; worst pivot error %.4f studs (%s); %d property records restored", #list, worst, who, nProps)
end

UNDO[4] = function(): string
	local parked = SS:FindFirstChild("Drop2Parked")
	if not parked then
		return "4 unpark: no Drop2Parked"
	end
	local list = {}
	local function walk(root: Instance)
		for _, c in root:GetChildren() do
			if c:GetAttribute("ParkedFrom") then
				table.insert(list, c)
			else
				walk(c)
			end
		end
	end
	walk(parked)
	for _, piece in list do
		local dest = assert(resolveHome(piece:GetAttribute("ParkedFrom") :: string), "unpark: no home for " .. piece.Name)
		assert(not dest:FindFirstChild(piece.Name) or dest:FindFirstChild(piece.Name) == piece, "unpark: " .. rel(dest) .. "/" .. piece.Name .. " is taken")
		piece.Parent = dest
		local rec = piece:GetAttribute("D2Pivot")
		if rec then
			local pv: any = piece
			pv:PivotTo(rec)
			piece:SetAttribute("D2Pivot", nil)
		end
		restoreTags(piece, "ParkedTags")
		piece:SetAttribute("ParkedFrom", nil)
	end
	pruneEmpty(parked)
	return `4 unpark: {#list} parked pieces back`
end

UNDO[5] = function(): string
	local t = (_G :: any).D3Terrain
	assert(t, "terrain tool not loaded: run d3-12-terrain.luau first (it leaves _G.D3Terrain)")
	return "5 " .. t.clear()
end

UNDO[6] = function(): string
	local atm = Lighting:FindFirstChildOfClass("Atmosphere")
	assert(atm, "no Lighting.Atmosphere")
	for k, v in ATM_D2 do
		(atm :: any)[k] = v
	end
	return "6 atmosphere back to Drop 2"
end

local BOOK = { "D2Pivot", "D2Size", "D2Parent", "D3Moved", "D3", "SwapTags", "ParkedFrom", "ParkedTags" }
local function leftovers(): { string }
	local out = {}
	for _, inst in MAP:GetDescendants() do
		for name in inst:GetAttributes() do
			if table.find(BOOK, name) or string.sub(name, 1, 4) == "D2A_" or string.sub(name, 1, 4) == "D2P_" then
				table.insert(out, rel(inst) .. "." .. name)
			end
		end
	end
	return out
end
local function taggedInStorage(): { string }
	local out = {}
	for _, inst in SS:GetDescendants() do
		if #CS:GetTags(inst) > 0 then
			table.insert(out, inst:GetFullName())
		end
	end
	return out
end

UNDO[7] = function(): string
	MAP:SetAttribute("Layout", "Drop2")
	local left, tagged = leftovers(), taggedInStorage()
	assert(#left == 0, "undo left bookkeeping attributes: " .. table.concat(left, ", "):sub(1, 400))
	assert(#tagged == 0, "tags under ServerStorage: " .. table.concat(tagged, ", "):sub(1, 400))
	assert(workspace.Terrain:CountCells() == 0, "terrain not empty")
	return "7 Layout Drop2; no bookkeeping attribute left under Map; no tag under ServerStorage; Terrain empty"
end

-- ---------------------------------------------------------------- status, finalize, dispatch
local function status(): string
	local stageParts, stagePieces, parkedPieces, parkedParts, d2n, d3n = 0, 0, 0, 0, 0, 0
	local st = SS:FindFirstChild("Drop3Stage")
	local New = st and st:FindFirstChild("New")
	if New then
		local pieces = topD3(New, {})
		stagePieces = #pieces
		for _, p in pieces do
			for _, d in selfAndDesc(p) do
				if d:IsA("BasePart") then
					stageParts += 1
				end
			end
		end
	end
	local supN, supParts = 0, 0
	local sup = st and st:FindFirstChild("Superseded")
	if sup then
		for _, c in sup:GetChildren() do
			supN += 1
			for _, d in selfAndDesc(c) do
				if d:IsA("BasePart") then
					supParts += 1
				end
			end
		end
	end
	local parked = SS:FindFirstChild("Drop2Parked")
	if parked then
		local function walk(root: Instance)
			for _, c in root:GetChildren() do
				if c:GetAttribute("ParkedFrom") then
					parkedPieces += 1
					for _, d in selfAndDesc(c) do
						if d:IsA("BasePart") then
							parkedParts += 1
						end
					end
				else
					walk(c)
				end
			end
		end
		walk(parked)
	end
	for _, inst in MAP:GetDescendants() do
		if inst:GetAttribute("D2Pivot") ~= nil then
			d2n += 1
		end
	end
	d3n = #topD3(MAP, {})
	local mapParts = 0
	for _, inst in MAP:GetDescendants() do
		if inst:IsA("BasePart") then
			mapParts += 1
		end
	end
	local atm = Lighting:FindFirstChildOfClass("Atmosphere")
	local left, tagged = leftovers(), taggedInStorage()
	return table.concat({
		`Layout: {layout()}`,
		`stage: {stagePieces} D3 pieces, {stageParts} parts staged`,
		`superseded: {supN} Drop 3 pieces, {supParts} parts parked in Drop3Stage.Superseded (never read by apply or undo; finalize deletes it)`,
		`parked: {parkedPieces} pieces, {parkedParts} parts`,
		`D2Pivot carriers under Map: {d2n}; top-most D3 pieces under Map: {d3n}; BaseParts under Map: {mapParts}`,
		`tag census: {#tagged} tagged instances under ServerStorage (must be 0) {table.concat(tagged, ", "):sub(1, 200)}`,
		`bookkeeping attributes under Map: {#left} (Drop2 must be 0)`,
		`terrain cells: {workspace.Terrain:CountCells()}; atmosphere density {atm and atm.Density or "none"}`,
	}, "\n")
end

local function finalize(): string
	assert(layout() == "Drop3", "finalize needs Layout Drop3")
	local n = 0
	for _, inst in MAP:GetDescendants() do
		for name in inst:GetAttributes() do
			if table.find(BOOK, name) or string.sub(name, 1, 4) == "D2A_" or string.sub(name, 1, 4) == "D2P_" then
				inst:SetAttribute(name, nil)
				n += 1
			end
		end
	end
	local st = SS:FindFirstChild("Drop3Stage")
	local New = st and st:FindFirstChild("New")
	assert(not New or #topD3(New, {}) == 0, "the stage still holds D3 pieces")
	if st then
		st:Destroy()
	end
	local parked = SS:FindFirstChild("Drop2Parked")
	if parked then
		parked:Destroy()
	end
	return `finalize: {n} bookkeeping attributes stripped; Drop2Parked and Drop3Stage deleted`
end

local D3Swap = {}
function D3Swap.run(mode: string, step: number): string
	if mode == "status" then
		return status()
	elseif mode == "finalize" then
		return finalize()
	elseif mode == "apply" then
		local cur = layout()
		if cur == "Drop3" then
			return "already applied (Layout Drop3)\n" .. status()
		end
		assert(cur == "none" or cur == "Drop2" or cur == "Swapping", "unknown Layout " .. cur)
		local out = {}
		for i = 1, 7 do
			if step == 0 or step == i then
				table.insert(out, APPLY[i]())
			end
		end
		return table.concat(out, "\n")
	elseif mode == "undo" then
		local cur = layout()
		if cur == "Drop2" and #leftovers() == 0 then
			return "already Drop2\n" .. status()
		end
		local out = {}
		for i = 1, 7 do
			if step == 0 or step == i then
				table.insert(out, UNDO[i]())
			end
		end
		return table.concat(out, "\n")
	end
	error("MODE must be status, apply, undo or finalize")
end
D3Swap.status = status
;(_G :: any).D3Swap = D3Swap
return D3Swap.run(MODE, STEP)
