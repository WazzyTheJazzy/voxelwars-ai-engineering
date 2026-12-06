assert(game.GameId == 10770294697 and game.PlaceId == 94361761899405, "wrong place: Giant Pumpkin Weigh-Off only")
-- d5-76-layout-routes.luau (world-builder, giant-pumpkin v2, the layout pass, report 187e; run in Studio in reports 194 and 194b; Edit via execute_luau, MODE "routes"; READ ONLY on the world apart from the dressing,
-- which it restores; writes ONLY the attributes of ServerStorage.LayoutProof, which d5-75 makes (it makes the folder itself when missing))
-- The proofs of reports/v2/192 (section 5 and the Play-Test Walkthrough) that the 19 main routes are SMOOTH: no jump, no squeeze, nothing walk-through, within their time, and that the five game frames are clear.
--   ROUTES   PathfindingService, AgentHeight 5, AgentCanJump false, WaypointSpacing 4; AgentRadius 3.5 for the 19 main routes (they need 7 clear; they are 8 or more), 2.5 for the side paths, 2 for the trail
--            agent. Every route runs from the spawn pad (0, 0) to its arrival mark ALONG THE PLAN'S NAMED PATH (plan 192 section 5, the Path column): the legs spawn > via-point > ... > mark of the VIA table below,
--            so that the proof follows the walks, gates and tracks the plan names and not the free planner's shortcuts through thin parts it cannot see (which a player cannot take either: GM decision 32, 1a).
--            The free route (spawn > mark) is printed as an information line under each named route and counts for nothing. The time is the planned length over 16 studs/s against the plan's target. Written:
--              RoutesOk         main routes whose every target plans Success with radius 3.5 (19 expected)
--              RouteSqueezes    main routes that plan with radius 2 but not 3.5: a path that is 7 studs wide nowhere (0)
--              RouteCrossings   leg crossings of a collidable part by the main routes' planned centre lines (d4-98's CROSSING test: rays at 1.5, 3 and 4.5 above the leg, chord 0.5 or more; 0). A crossing
--                               is a part the planner does not see (PathfindingService ignores obstacles under about 5 studs across: a 3 x 3 guard is not seen, a 5 x 5 one is; report 194b): the list is the candidates for guards
--              RouteWalkThrough walk-through parts (CanCollide false, visible) taller than 1.25 studs and below head height within 4 studs of a main route (3 of a side path) and in sight of it (0), after
--                               the classes the plan lets stay: flat pieces and beds (the lawn's four flower borders), signs, the patch FreeDecor, the minis, the leaf piles, the blankets, the spawn ring, overhead decor
--                               (canopies), the seed cart and the people, and (GM decision 32, 1b) FairArch.Pumpkins and the growers' trolley ShowPumpkins. PLANTS (trunks, corn, pumpkin rows, reeds) are NOT exempt
--                               on a main route (GM decision 33, playtest 195 #2: the plan's "no walk-through piece taller than 1 stud in a main-path corridor"); the side paths keep them exempt. Fused plantings (the
--                               Orchard's trunk unions, the poplar rows) are judged tree by tree, since a query sees a union only as its box (COMPOSITE below)
--              SlowestRouteRatio the largest time / target over the main routes (1.0 or less)
--              RoutesDressing   "open": the dressing the run was made in (the gate reads it)
--   KITE     the trail agent (radius 2) from the stubble gate front (97, 0) to the KiteSign foot (272, 143) and to the StartPromptAnchor (337, 146): KiteTrail "Success" and KiteJumps 0 (no Jump waypoint)
--            Kite Hill's top (the steps, the stand, the sign) is stage B (B05: the hill is bare terrain in the live v586, where the top plans NoPath). Until KiteHill/KiteStand stands the proof asks for the
--            hill's FOOT only: R17 is proved to the KiteSign foot (counted in RoutesOk, left out of SlowestRouteRatio), the trail agent to the foot alone, the side path S3 (the windmill door) is not asked
--            and KiteTopTested is false; once B05 is applied
--            the same run proves the top and writes KiteTopTested true. The stage A layout gate can PASS on the foot; the final proof (after stage B) must show KiteTopTested true (the gate prints it).
--   FRAMES   the five game frames (Regatta, Guess, Pull, Ducklings, Kite): rays from each camera to a lattice of points on its subject; a blocked ray (a collidable part between, the subject's own parts
--            excluded) fails the frame. FramesClear = the frames with no blocked ray (5 expected; written as a number once stage B's subjects stand, "-" before)
-- DRESSING (GM decision 32, 2): the routes are the season's, so the proof runs in the OPEN dressing and puts the world back in "preopen" afterwards, as d41-36 does: before the Prize Field opens its
-- Entrance.Gate leaf is shut across the 10-wide opening (ShowWhen "FieldNotOpen"; GateOpen is parked), and R06 and R07, which end inside the field, plan 550 to 690 studs round the East stubble instead of 141 and 219
-- (a 3.5-stud gate the planner, which does not jump, cannot pass). It needs _G.D4Install (world/d4-90-install.luau, MODE status) and refuses to run without it; the dressing is restored even when the proof errors,
-- so the gate can never read a preopen run (LayoutProof.RoutesDressing is cleared when a run starts and written "open" only when it ends).
-- MODE "hook" (a play session, datamodel Server): a Humanoid.StateChanged counter for LayoutProof.JumpsSeen (reset to 0), so the computer-player's walks can prove "no jump": it stays 0 over the walked routes.
-- MODE "read": the current JumpsSeen (RESET = true sets it to 0 again).
-- TARGET_OVERRIDE holds the targets the Game Master approves over the plan's table (GM decision 32, 1c: R11 12.5, R12 15.5, R13 14.5, the plan's times being string-pulled estimates and the measured ones the baseline;
-- report 227b: R10 15.5, the navmesh artifact of the NestPath paint, see the table below).
-- Cache: running this file leaves _G.D5Routes and _G.D5RoutesTables (VIA, KITE_VIA, MAIN, SIDE, TARGET_OVERRIDE, EXEMPT, PLANTS, COMPOSITE: change a via-point there and call again, no paste); later calls in the same
-- Studio session use `return _G.D5Routes()`. Report 194c (playtest 195, GM decision 33): R04's Patch 6 mark moved to (44, 43); R15 and R16 re-routed; the lane via moved onto the walk; plants not exempt on main routes.
local MODE = "routes" -- "routes" | "hook" | "read"
local RESET = false

local SS = game:GetService("ServerStorage")
local PFS = game:GetService("PathfindingService")
local MAP = workspace:WaitForChild("Map")
local TERRAIN = workspace.Terrain
local V3 = Vector3.new
local SPEED = 16

local proof = SS:FindFirstChild("LayoutProof")
if not proof then
	proof = Instance.new("Folder")
	proof.Name = "LayoutProof"
	proof.Parent = SS
end
local function write(name: string, value: any)
	(proof :: Instance):SetAttribute(name, value)
end

-- ---------------------------------------------------------------- MODE hook and read (a play session)
if MODE == "hook" then
	local RunService = game:GetService("RunService")
	assert(RunService:IsRunning(), 'MODE "hook" needs a play session (datamodel Server): start_stop_play first')
	local Players = game:GetService("Players")
	local old: any = (_G :: any).D5JumpHook
	if old then
		for _, c in old do
			c:Disconnect()
		end
	end
	local conns: { RBXScriptConnection } = {}
	write("JumpsSeen", 0)
	local function watch(character: Model)
		local hum = character:WaitForChild("Humanoid", 10) :: Humanoid?
		if hum then
			table.insert(
				conns,
				hum.StateChanged:Connect(function(_, new)
					if new == Enum.HumanoidStateType.Jumping then
						write("JumpsSeen", ((proof :: Instance):GetAttribute("JumpsSeen") or 0) + 1)
					end
				end)
			)
		end
	end
	local function hookPlayer(player: Player)
		table.insert(conns, player.CharacterAdded:Connect(watch))
		if player.Character then
			task.spawn(watch, player.Character)
		end
	end
	for _, pl in Players:GetPlayers() do
		hookPlayer(pl)
	end
	table.insert(conns, Players.PlayerAdded:Connect(hookPlayer))
	;(_G :: any).D5JumpHook = conns
	return "JumpsSeen hook installed on the Server: LayoutProof.JumpsSeen = 0; read it with MODE \"read\" after each walk"
elseif MODE == "read" then
	local v = (proof :: Instance):GetAttribute("JumpsSeen")
	if RESET then
		write("JumpsSeen", 0)
	end
	return `JumpsSeen = {tostring(v)}{if RESET then " (reset to 0)" else ""}`
end

-- ---------------------------------------------------------------- the routes (plan section 5: the arrival marks, and the target seconds of the table)
-- { id, label, targets { { x, z } }, target seconds }
local MAIN: { { any } } = {
	{ "R01", "Seed stall", { { -35, 0 } }, 3 },
	{ "R02", "Weigh stage steps", { { 35, 0 } }, 3 },
	{ "R03", "Records Board", { { -22, -41.5 } }, 4 },
	-- Patch 6's gate-front mark (44, 45) is a navmesh pocket the radius 3.5 agent cannot enter (NoPath for the exact mark; Success 2 studs short of it, or at (44, 43); the same pocket stands in the 4.1.1 baseline; playtest
	-- 195 #4, GM decision 33): the proof asks for (44, 43), 2 studs in front of the mark, on the same walk
	{ "R04", "Patch gates 1-6", { { -44, -45 }, { 0, -45 }, { 44, -45 }, { -44, 45 }, { 0, 45 }, { 44, 43 } }, 4.5 },
	{ "R05", "Prize Field gate", { { 90, -55 } }, 7.5 },
	{ "R06", "Guess the Weight (GuessAnchor)", { { 110.5, -84 } }, 11 },
	{ "R07", "Prize bed 1 (TendAnchor)", { { 116, -142 } }, 14 },
	{ "R08", "Mill Pond dock", { { 93, 70 } }, 9 },
	{ "R09", "Tractor Pull (Lane2Start)", { { 70, -134 } }, 12 },
	{ "R10", "Ducklings nest bank", { { -5, -137 } }, 14 },
	{ "R11", "Farm yard south gap", { { -65, -142 } }, 12 },
	{ "R12", "Farmhouse door", { { -36, -159 } }, 14 },
	{ "R13", "Barn front", { { -80, -166 } }, 14 },
	{ "R14", "Paddock yard-side gap", { { -112, -169.5 } }, 15.5 },
	{ "R15", "Orchard (Picnic_North)", { { -150, -15 } }, 12 },
	{ "R16", "Plots 7 and 8 gate fronts", { { -94, -45 }, { -94, 45 } }, 7.5 },
	{ "R17", "Kite Hill (StartPromptAnchor)", { { 337, 146 } }, 27 },
	{ "R18", "The lane's end (gate front)", { { -360, 42 } }, 24 },
	{ "R19", "East stubble gate", { { 97, 0 } }, 7 },
}
local SIDE: { { any } } = {
	{ "S1", "South stubble scarecrow", { { -150, 128 } }, 15 },
	{ "S2", "South corn scarecrow", { { 40, 158 } }, 15 },
	{ "S3", "Summit windmill door", { { 353, 153 } }, 28 },
}
-- The named path of each single-target main route: the points it passes on the way (plan 192 section 5, the Path column). A route without an entry is one the column names as "the green" or "the walks"
-- (R01-R04, R16, R19): its free plan is the named path. Each via is a point ON the named feature, so that the proof asks for a path along it:
--   R05 NorthWalk, FestivalPath       the walk's east end (X_E3)           R06 + gate (9), FieldPath, GuessSpur   the gate front, then inside the arch (the open leaf lies west, the opening is x 85.5..94.5)
--   R07 FieldPath, BedWalk            the same two                          R08 SouthWalk, GlasshousePath, gate    the walk's east pinch, the GlasshousePath, the Garden gate's centre
--   R09 NorthWalk, PullTrack, gap     the track's foot (73, -48), the gap in the Tractor field's south fence (x 68..78)
--   R10 NorthWalk, FarmLane, NestPath the lane's mouth (NestPath is stage B)   R11 FarmLane     the lane's mouth. The via is (-69, -44), ON the walk 4 studs inside its edge, not (-69, -48) on the edge
--                                     itself: after report 194c's terrain edit the edge point snapped to a navmesh sliver and the first leg looped 16 studs west round the mouth (99.8 studs against 83.6 to z -46)
--   R12 + farm track, R13             the lane's mouth, the yard's south gap, a point inside the yard (kept off Fence_YardSouthEast's end)
--   R14 + the yard                    the same two, then the yard side of the paddock gap
--   R15 WestYard, road, A10 gap       the plan's line cannot be asked of the planner. The A10 gap (x -154..-146, 8.0 clear) is NOT a via: the planner will not plan straight through it. Measured in
--                                     report 194b: lane (-150, 15) to Picnic_North (-150, -15) winds 44 to 53 studs for a 30-stud line at radius 3.5, 3, 2.5, 2 and 1.5 and crosses the 0.5-thick FenceRun_NorthPlot at
--                                     x -162..-160 (the planner does not carve a part that thin, so it cannot tell the gap from the fence); the gap itself is open to a 7.8 x 5 x 2 Blockcast. Nor can the road: a line
--                                     from the WestYard's north part across the band of poplar row 1 (z 4, x -112..-70) winds 186 to 199 studs and meets two trunks (report 194c). R15 therefore reaches Picnic_North
--                                     round the plot's open east end from the SOUTH, as the free plan does: via (-40, -26), west of the green past the NW pumpkin cluster (x -31.5..-26.5, z -24..-20), and
--                                     (-120, -15), the mouth of the tree rows. Report 194c, playtest 195 #2: that line (159.8 studs, 10.0 s) is 26.7 studs from CornStalks_02, 13.7 from AutumnTree_21's trunk, 6.4 from
--                                     PumpkinRow_01 (the free line runs through it; a via at (-38, -23) leaves 4.1, one at (-52, -23) meets it), and 6.0 from every Orchard trunk (it runs along z -15, the middle of the rows)
--   R16 (two targets)                 the second one, Plot 8's gate front (-94, 45), goes by the South Walk: VIA["R16#2"] = (-44, 41.5), Patch 4's gate front; the free diagonal runs through PumpkinRow_02 (h 1.5)
--   R17 opening, stubble gate, KiteTrack, steps   the stubble gate front, then the points of the painted KiteTrack: the stubble's south gap (155, 50), the middle of the lane between the stubble's south fence and
--                                     the garden's front fence (170, 54) and its east end (182, 54) (KITE_VIA below; report 197: the drafted track had run straight through the garden's two north-east fences and nothing here
--                                     knew, since R17's only via was the gate and the planner takes the lane by itself; with the track's own points a track that runs into a fence is a long detour or no path in this table)
--   R18 WestYard, road, lane   the road's mouth (the Market Lane connection), the FairArch opening
local VIA: { [string]: { { number } } } = {
	R05 = { { 90, -45 } },
	R06 = { { 90, -55 }, { 90, -63 } },
	R07 = { { 90, -55 }, { 90, -63 } },
	R08 = { { 66, 43 }, { 90, 50 }, { 90, 59.5 } },
	R09 = { { 73, -48 }, { 73, -110 } },
	R10 = { { -69, -44 } },
	R11 = { { -69, -44 } },
	R12 = { { -69, -44 }, { -65, -142 }, { -62, -150 } },
	R13 = { { -69, -44 }, { -65, -142 }, { -66, -150 } },
	R14 = { { -69, -44 }, { -65, -142 }, { -100, -169.5 } },
	R15 = { { -40, -26 }, { -120, -15 } },
	["R16#2"] = { { -44, 41.5 } },
	R17 = { { 97, 0 } }, -- and the points of KITE_VIA, appended below
	R18 = { { -124, 15 }, { -200.5, 15 } },
}
-- Report 197: points ON the painted KiteTrack beyond the stubble gate (d5-12-terrain.luau KITE_PATH): the south gap in the stubble's fence, the middle of the 8-wide lane between that fence and the garden's front
-- fence, and the lane's east end at the garden's corner. R17 and the Kite trail agent are planned through them, in this order.
local KITE_VIA: { { number } } = { { 155, 50 }, { 170, 54 }, { 182, 54 } }
for _, v in KITE_VIA do
	table.insert(VIA.R17, v)
end
-- R10 = 15.5 (report 227b, GM ruling 2, decision 32 1c's precedent): R10 (the nest bank, mark (-5, -137)) reads 14.9 s against the plan's 14.0 once B03's NestPath paint is on. Measured in report 227: with
-- D5Terrain.clear("NestPath") the route's last leg plans 76.8 studs, with the paint built 97.1; every terrain surface over the strip reads 0.016 (flat), and removing the DuckPond and DuckSpots units changes nothing,
-- so it is an Edit-mode navmesh artifact of the cosmetic diagonal Ground strip (the same kind of thing the header records after report 194c's terrain edit), not a part or a step: the planned last leg is
-- 20.3 studs (1.3 s) longer than the same leg without the paint. The override is the measured time rounded up to the half second.
local TARGET_OVERRIDE: { [string]: number } = { R10 = 15.5, R11 = 12.5, R12 = 15.5, R13 = 14.5 } -- GM decision 32, 1c; R10 report 227b
local KITE_FROM = V3(97, 0, 0)
local KITE_TO: { { any } } = { { "KiteSign foot", 272, 143 }, { "StartPromptAnchor", 337, 146 } }
-- classes the plan lets stay walk-through on EVERY route (plan 192, Decor ghosts: flat pieces, signs, FreeDecor, minis, leaf piles, blankets, the spawn ring), overhead decor (canopies), buildings' attached parts,
-- the seed cart and the people
local EXEMPT = {
	"Canopy", "Canopies", "Bunting", "Lantern", "Lamp", "Garland", "Cart", "SpawnRing", "Picnic", "Blanket", "LeafPile", "Minis", "FreeDecor",
	"Scarecrow", "Door", "Windows", "Trim", "Cupola", "Pony", "Wheel", "People", "Sign", "Board", "Plate", "Beam", "Bell",
	-- the four flower beds that frame the lawn (Hub.Decor.Green_FlowerBorder_*, 2 studs tall, closed round the green): a bed, not a plant standing in a walk, and every route that leaves the lawn crosses one;
	-- left exempt as in the playtest's scan (195 found no other route with a walk-through piece). A gap in each bed at the walks would be a world change for the Game Master to rule on.
	-- Report 241 (buglist #97), measured with this entry removed and the beds counted (Drop 5.1 world): RouteWalkThrough 28, every one of the 19 main routes reads at least one bed, and R01 and R02 too although they
	-- pass through the beds' existing 8-stud middle gaps (d3-59 built each bed as two runs with a gap, but the proof takes a union's bounding box). The planned centre lines come within 4 studs of the beds at x -25..-7, 2.5..11 and
	-- 21.6..32 on the north bed, z -25..-2, 12..20 and 22..30 on the east bed, x -32..-18 and 2..25 on the south bed and z -30..-21, -16..-6 and 0.6..29 on the west bed: cutting those leaves about a quarter of the flowers.
	-- Kept exempt; the held option is in the report.
	"FlowerBorder",
	-- report 194: four more of the plan's own classes that this list lacked: A15's flat spawn mark on the pad ("flat pieces", 0.5 thick, 0.2 above the pad), PumpkinPile_05 and _06 at the arch
	-- (layout plan section 3: "stay walk-through"), and the Orchard's apples (overhead, like its canopies)
	"SpawnPumpkinMark", "PumpkinPile_05", "PumpkinPile_06", "Apples",
	-- GM decision 32, 1b: FairArch.Pumpkins is the same class as PumpkinPile_05/_06; the growers' trolley ShowPumpkins are GrowerPumpkin displays that grow at runtime (solid, they would change 4.1.1's behaviour)
	"FairArch.Pumpkins", "GrowerTrolleys.Trolley1.ShowPumpkin", "GrowerTrolleys.Trolley2.ShowPumpkin", "GrowerTrolleys.Trolley3.ShowPumpkin",
}
-- PLANTS (GM decision 33, playtest 195 #2): the plan's rule is that no walk-through piece taller than 1 stud stands in a MAIN-path corridor, and plants are not exempt from it there (only the display props above are).
-- They stay exempt on the SIDE paths (where a player is led, 6 wide). Until report 194b this list sat in EXEMPT, so CornStalks_02 and AutumnTree_21's trunk, which R15 passed, read 0.
local PLANTS = { "Trunk", "CornStalks", "Corn", "Reeds", "PumpkinRow" }
-- Fused plantings are judged tree by tree. A query sees a union only as its Box (CollisionFidelity Box), so the box of a union of trunks spread over a plot is far larger than what stands in it: a route that ends
-- between the Orchard's tree rows, or runs along the road between the poplar rows, would read every trunk of the row because it is inside or near that box. The tree grids are the pieces' own: the Orchard's two
-- trunk unions (A10, world/d5-21: 6 trees by 2 rows, 10 studs apart along x; the piece taller than 1 stud is the 2 x 2 column, the 4 x 2 foot is 1 tall) and the six poplar rows (A03 / d3-53: 4 trunks of 2 x 2,
-- rows 1 and 2 at z 4 and 26, rows 3 to 6 11.5 studs either side of the road's centre line).
local function roadZ(x: number): number -- the road's centre line between (-200, 15) and (-344, 38) (d3-53, as in world/d5-21)
	local pts = { { -200, 15 }, { -240, 22 }, { -280, 34 }, { -320, 40 }, { -344, 38 } }
	for k = 1, #pts - 1 do
		local a, b = pts[k], pts[k + 1]
		if x <= a[1] and x >= b[1] then
			return a[2] + (b[2] - a[2]) * (x - a[1]) / (b[1] - a[1])
		end
	end
	return 15
end
local COMPOSITE: { [string]: { pts: { { number } }, hx: number, hz: number } } = {}
for name, zs in { Trunks_North = { -8, -22 }, Trunks_South = { 36, 50 } } do
	local pts: { { number } } = {}
	for _, z in zs do
		for _, x in { -182, -172, -162, -152, -142, -132 } do
			table.insert(pts, { x, z })
		end
	end
	COMPOSITE["MarketLane.Orchard." .. name] = { pts = pts, hx = 1, hz = 1 }
end
for i, row in { { 4, { -112, -98, -84, -70 } }, { 26, { -112, -98, -84, -70 } }, { -11.5, { -210, -222, -234, -246 } }, { 11.5, { -240, -252, -264, -276 } }, { -11.5, { -270, -282, -294, -306 } }, { 11.5, { -294, -306, -318, -330 } } } do
	local pts: { { number } } = {}
	for _, x in row[2] do
		table.insert(pts, { x, if i <= 2 then row[1] else roadZ(x) + row[1] })
	end
	COMPOSITE[string.format("Countryside.Near.PoplarRows.PoplarRow_%02d.Trunks", i)] = { pts = pts, hx = 1, hz = 1 }
end

-- ---------------------------------------------------------------- the proof, run in the open dressing by `run` below
local function prove(): string
	-- helpers
	local people = MAP.Hub:FindFirstChild("People")
	local solids = RaycastParams.new()
	solids.FilterType = Enum.RaycastFilterType.Exclude
	solids.FilterDescendantsInstances = if people then { people } else {}
	solids.RespectCanCollide = true
	local terrainParams = RaycastParams.new()
	terrainParams.FilterType = Enum.RaycastFilterType.Include
	terrainParams.FilterDescendantsInstances = { TERRAIN }
	terrainParams.IgnoreWater = true
	local function groundAt(x: number, z: number): number
		local r = workspace:Raycast(V3(x, 80, z), V3(0, -160, 0), terrainParams)
		return if r then r.Position.Y else 0
	end
	-- the floor under (x, z) as a player stands on it: a ray down against what collides (the walks are parts, 1 high)
	local function floorAt(x: number, z: number): Vector3
		local r = workspace:Raycast(V3(x, 40, z), V3(0, -80, 0), solids)
		return if r then r.Position else V3(x, 0, z)
	end
	local function short(inst: Instance): string
		return (string.gsub(inst:GetFullName(), "^Workspace%.Map%.", ""))
	end
	local function find(path: string): Instance?
		local cur: Instance? = MAP
		for seg in string.gmatch(path, "[^/]+") do
			cur = if cur then cur:FindFirstChild(seg) else nil
		end
		return cur
	end
	-- stage B's Kite Hill (B05) stands once its KiteStand does; until then the top is not asked of anything (see KITE above)
	local kiteTop = find("Countryside/Middle/KiteHill/KiteStand") ~= nil
	local function extents(p: BasePart): (number, number, number, number, number, number)
		local cf, s = p.CFrame, p.Size
		local r, u, l = cf.RightVector, cf.UpVector, cf.LookVector
		local hx = (math.abs(r.X) * s.X + math.abs(u.X) * s.Y + math.abs(l.X) * s.Z) / 2
		local hy = (math.abs(r.Y) * s.X + math.abs(u.Y) * s.Y + math.abs(l.Y) * s.Z) / 2
		local hz = (math.abs(r.Z) * s.X + math.abs(u.Z) * s.Y + math.abs(l.Z) * s.Z) / 2
		return cf.X - hx, cf.X + hx, cf.Y - hy, cf.Y + hy, cf.Z - hz, cf.Z + hz
	end
	local function plan(radius: number, from: Vector3, to: Vector3): (boolean, number, { PathWaypoint }, string)
		local path = PFS:CreatePath({ AgentRadius = radius, AgentHeight = 5, AgentCanJump = false, WaypointSpacing = 4 })
		local ok = pcall(function()
			path:ComputeAsync(from, to)
		end)
		if not ok or path.Status ~= Enum.PathStatus.Success then
			return false, 0, {}, if ok then tostring(path.Status):gsub("^Enum%.PathStatus%.", "") else "error"
		end
		local pts = path:GetWaypoints()
		local len = 0
		for i = 2, #pts do
			len += (pts[i].Position - pts[i - 1].Position).Magnitude
		end
		return true, len, pts, "Success"
	end
	-- the arrival mark itself, then 2 and 4 studs toward the spawn: a mark can sit in a pocket of the navmesh (in today's world the Patch 6 gate front (44, 45) plans with radius 3.0 but not 3.5, the other five
	-- gate fronts plan at 3.5) that no route needs to enter. A shift is reported and its distance added to the length, so the time stays honest
	local function planArrival(radius: number, from: Vector3, x: number, z: number): (boolean, number, { PathWaypoint }, string, number)
		local d = math.sqrt(x * x + z * z)
		local why = "NoPath"
		for _, shift in { 0, 2, 4 } do
			local k = if d > 0 then shift / d else 0
			local ok, len, pts, w = plan(radius, from, floorAt(x * (1 - k), z * (1 - k)) + V3(0, 0.1, 0))
			why = w
			if ok then
				return true, len + shift, pts, w, shift
			end
		end
		return false, 0, {}, why, 0
	end
	-- the named path: spawn > via > ... > the mark, the legs' waypoints one after the other (a via that does not plan names itself in the reason)
	local function planNamed(radius: number, from: Vector3, vias: { { number } }, x: number, z: number): (boolean, number, { PathWaypoint }, string, number)
		local pts: { PathWaypoint } = {}
		local total = 0
		local cur = from
		for _, v in vias do
			local to = floorAt(v[1], v[2]) + V3(0, 0.1, 0)
			local ok, len, leg, why = plan(radius, cur, to)
			if not ok then
				return false, 0, {}, string.format("the via (%.1f, %.1f) %s", v[1], v[2], why), 0
			end
			total += len
			for _, w in leg do
				table.insert(pts, w)
			end
			cur = to
		end
		local ok, len, leg, why, shift = planArrival(radius, cur, x, z)
		if not ok then
			return false, 0, {}, why, 0
		end
		total += len
		for _, w in leg do
			table.insert(pts, w)
		end
		return true, total, pts, "Success", shift
	end
	-- d4-98's chord: how long a leg's centre line runs inside one collidable part (the biggest of three rays), and the part
	local RAY_H = { 1.5, 3, 4.5 }
	local function chordOf(a: Vector3, b: Vector3): (number, Instance?, Vector3?)
		local d = V3(b.X - a.X, 0, b.Z - a.Z)
		local len = d.Magnitude
		if len < 0.01 then
			return 0, nil, nil
		end
		local best, who, at = 0, nil, nil
		for _, h in RAY_H do
			local y = math.max(a.Y, b.Y) + h
			local r1 = workspace:Raycast(V3(a.X, y, a.Z), d, solids)
			if r1 then
				local only = RaycastParams.new()
				only.FilterType = Enum.RaycastFilterType.Include
				only.FilterDescendantsInstances = { r1.Instance }
				only.RespectCanCollide = true
				local r2 = workspace:Raycast(V3(b.X, y, b.Z), -d, only)
				local exitAt = if r2 then len - r2.Distance else len
				local chord = math.max(exitAt - r1.Distance, 0)
				if chord > best then
					best, who, at = chord, r1.Instance, r1.Position
				end
			end
		end
		return best, who, at
	end
	local function crossingsOf(pts: { PathWaypoint }): { string }
		local list: { string } = {}
		for i = 1, #pts - 1 do
			local chord, part, at = chordOf(pts[i].Position, pts[i + 1].Position)
			if part and chord >= 0.5 then
				table.insert(list, string.format("%s at (%.1f, %.1f) chord %.2f", short(part), (at :: Vector3).X, (at :: Vector3).Z, chord))
			end
		end
		return list
	end

	-- the walk-through candidates: CanCollide false, visible, taller than 1.25 above the ground and below head height, not in an exempt class. ghostsMain is what a MAIN route counts (plants included, GM
	-- decision 33); ghostsSide is what a side path counts (plants exempt)
	local function listed(name: string, patterns: { string }): boolean
		for _, pat in patterns do
			if string.find(name, pat, 1, true) then
				return true
			end
		end
		return false
	end
	local ghostsMain: { any } = {}
	local ghostsSide: { any } = {}
	for _, d in MAP:GetDescendants() do
		if d:IsA("BasePart") and not d.CanCollide and d.Transparency < 0.99 then
			local x0, x1, y0, y1, z0, z1 = extents(d)
			local ground = groundAt((x0 + x1) / 2, (z0 + z1) / 2)
			local name = short(d)
			if not listed(name, EXEMPT) and y1 - ground > 1.25 and y0 - ground < 4.5 then
				local tree = COMPOSITE[name]
				if tree then
					for _, p in tree.pts do
						table.insert(ghostsMain, { part = d, x0 = p[1] - tree.hx, x1 = p[1] + tree.hx, z0 = p[2] - tree.hz, z1 = p[2] + tree.hz, name = string.format("%s tree (%.1f, %.1f)", name, p[1], p[2]), h = y1 - ground })
					end
				else
					local g = { part = d, x0 = x0, x1 = x1, z0 = z0, z1 = z1, name = name, h = y1 - ground }
					table.insert(ghostsMain, g)
					if not listed(name, PLANTS) then
						table.insert(ghostsSide, g)
					end
				end
			end
		end
	end
	local function ghostsNear(ghosts: { any }, pts: { PathWaypoint }, half: number): { string }
		local found: { [string]: boolean } = {}
		local ordered: { string } = {}
		for i = 1, #pts - 1 do
			local a, b = pts[i].Position, pts[i + 1].Position
			local n = math.max(1, math.ceil((a - b).Magnitude))
			for s = 0, n do
				local p = a:Lerp(b, s / n)
				for _, g in ghosts do
					if not found[g.name] then
						local dx, dz = math.max(g.x0 - p.X, 0, p.X - g.x1), math.max(g.z0 - p.Z, 0, p.Z - g.z1)
						if math.sqrt(dx * dx + dz * dz) <= half then
							-- in sight: nothing solid between the route and the part's middle
							local mid = V3((g.x0 + g.x1) / 2, p.Y + 2, (g.z0 + g.z1) / 2)
							local o = V3(p.X, p.Y + 2, p.Z)
							solids.FilterDescendantsInstances = if people then { people, g.part } else { g.part }
							local blocked = workspace:Raycast(o, mid - o, solids)
							solids.FilterDescendantsInstances = if people then { people } else {}
							if not blocked or dx == 0 and dz == 0 then
								found[g.name] = true
								table.insert(ordered, string.format("%s (h %.1f)", g.name, g.h))
							end
						end
					end
				end
			end
		end
		return ordered
	end

	-- ---------------------------------------------------------------- the main routes
	write("RoutesDressing", nil)
	local spawnAt = floorAt(0, 0) + V3(0, 0.1, 0)
	local lines: { string } = {}
	local roOk, squeezes, crossings, walkThrough, slowest = 0, 0, 0, 0, 0
	local guards: { string } = {}
	for _, r in MAIN do
		local id, label, targets, target = r[1], r[2], r[3], TARGET_OVERRIDE[r[1]] or r[4]
		-- R17 before B05: the top does not exist yet, so the route is proved to the hill's foot (the part of it that is stage A) and its time is not held to the top's target
		local footOnly = id == "R17" and not kiteTop
		if footOnly then
			label, targets = "Kite Hill, to the foot (B05 builds the top)", { { KITE_TO[1][2], KITE_TO[1][3] } }
		end
		local vias: { { number } } = if #targets == 1 then VIA[id] or {} else {}
		local viaCount = #vias
		local allOk, worstTime, worstLen, noteAll = true, 0, 0, {}
		local routeCross: { string } = {}
		local routeGhosts: { string } = {}
		local freeNote = ""
		for ti, t in targets do
			-- a route with several targets takes its via-points per target, VIA["R16#2"] = the second one's
			local tv: { { number } } = if #targets == 1 then vias else VIA[id .. "#" .. ti] or {}
			viaCount = math.max(viaCount, #tv)
			local ok, len, pts, why, shift = planNamed(3.5, spawnAt, tv, t[1], t[2])
			if shift > 0 then
				table.insert(noteAll, string.format("(%.1f, %.1f): the mark plans only %d studs short of itself (a navmesh pocket round it)", t[1], t[2], shift))
			end
			if not ok then
				allOk = false
				local ok2 = plan(2, spawnAt, floorAt(t[1], t[2]) + V3(0, 0.1, 0))
				if ok2 then
					squeezes += 1
				end
				table.insert(noteAll, string.format("(%.1f, %.1f): %s with radius 3.5%s", t[1], t[2], why, if ok2 then ", plans with radius 2: a squeeze" else ", and with radius 2 too"))
			else
				if len / SPEED > worstTime then
					worstTime, worstLen = len / SPEED, len
				end
				for _, c in crossingsOf(pts) do
					table.insert(routeCross, c)
				end
				for _, g in ghostsNear(ghostsMain, pts, 4) do
					if not table.find(routeGhosts, g) then
						table.insert(routeGhosts, g)
					end
				end
			end
			-- the free route, for information (a named route that has via-points only)
			if #tv > 0 then
				local okf, lenf, ptsf = planArrival(3.5, spawnAt, t[1], t[2])
				if okf then
					local cf = crossingsOf(ptsf)
					freeNote = string.format("     free plan, for information: %.1f s (%.0f studs), %d crossing(s)%s", lenf / SPEED, lenf, #cf, if #cf > 0 then ": " .. table.concat(cf, "; ") else "")
				else
					freeNote = "     free plan, for information: no path"
				end
			end
			task.wait()
		end
		if allOk then
			roOk += 1
		end
		local ratio = worstTime / target
		if not footOnly then
			slowest = math.max(slowest, ratio)
		end
		crossings += #routeCross
		walkThrough += #routeGhosts
		for _, c in routeCross do
			table.insert(guards, id .. ": " .. c)
		end
		table.insert(lines, string.format("%-4s %-34s %s time %5.1f s (%.0f studs) target %4.1f ratio %.2f%s%s%s%s", id, label, if allOk then "plans" else "NO PATH", worstTime, worstLen, target, ratio, if viaCount > 0 then string.format(" | via %d", viaCount) else "", if #routeCross > 0 then " | CROSSES " .. table.concat(routeCross, "; ") else "", if #routeGhosts > 0 then " | WALK-THROUGH " .. table.concat(routeGhosts, "; ") else "", if #noteAll > 0 then " | " .. table.concat(noteAll, "; ") else ""))
		if freeNote ~= "" then
			table.insert(lines, freeNote)
		end
	end
	write("RoutesOk", roOk)
	write("RouteSqueezes", squeezes)
	write("RouteCrossings", crossings)
	write("RouteWalkThrough", walkThrough)
	write("SlowestRouteRatio", math.floor(slowest * 1000 + 0.5) / 1000)

	-- ---------------------------------------------------------------- the side paths (radius 2.5) and the trail agent (radius 2, from the stubble gate front)
	for _, r in SIDE do
		if r[1] == "S3" and not kiteTop then
			-- the windmill door stands on the hill's top, which only B05's steps reach
			table.insert(lines, string.format("%-4s %-34s not asked yet (the hill's top is stage B, B05)", r[1], r[2]))
			continue
		end
		local to = floorAt(r[3][1][1], r[3][1][2]) + V3(0, 0.1, 0)
		local ok, len, pts, why = plan(2.5, spawnAt, to)
		local extra = ""
		if ok then
			local g = ghostsNear(ghostsSide, pts, 3)
			extra = if #g > 0 then " | WALK-THROUGH " .. table.concat(g, "; ") else ""
		end
		table.insert(lines, string.format("%-4s %-34s %s time %5.1f s (%.0f studs) target %4.1f (radius 2.5)%s", r[1], r[2], if ok then "plans" else "NO PATH (" .. why .. ")", len / SPEED, len, TARGET_OVERRIDE[r[1]] or r[4], extra))
	end
	local kiteOk, kiteJumps = true, 0
	for i, k in KITE_TO do
		if i == 2 and not kiteTop then
			table.insert(lines, "KITE trail agent (radius 2) the stubble gate front (97, 0) -> StartPromptAnchor: not asked yet (the steps and the stand are stage B, B05)")
		else
			-- report 197: from the gate front through the track's points (KITE_VIA), then to the target; the jump waypoints of every leg are counted
			local ok, len, pts, why = planNamed(2, floorAt(KITE_FROM.X, KITE_FROM.Z) + V3(0, 0.1, 0), KITE_VIA, k[2], k[3])
			if ok then
				for _, w in pts do
					if w.Action == Enum.PathWaypointAction.Jump then
						kiteJumps += 1
					end
				end
			else
				kiteOk = false
			end
			table.insert(lines, string.format("KITE trail agent (radius 2) %s -> %s: %s, %.0f studs", "the stubble gate front (97, 0), through the track's points (155, 50), (170, 54), (182, 54)", k[1], if ok then "Success" else why, len))
		end
	end
	write("KiteTrail", if kiteOk then "Success" else "Failed")
	write("KiteJumps", kiteJumps)
	write("KiteTopTested", kiteTop)

	-- ---------------------------------------------------------------- the five game frames
	-- { name, camera position, the subject's own folder (its parts do not count), subject points }
	local function lattice(cx: number, cy: number, cz: number, r: number): { Vector3 }
		local pts = {}
		for _, dx in { -r, 0, r } do
			for _, dy in { -r, 0, r } do
				for _, dz in { -r, 0, r } do
					table.insert(pts, V3(cx + dx, cy + dy, cz + dz))
				end
			end
		end
		return pts
	end
	local function cameraOf(path: string, fallback: Vector3): Vector3
		local cur = find(path)
		return if cur and cur:IsA("Attachment") then cur.WorldPosition else fallback
	end
	local FRAMES: { { any } } = {
		{ "Regatta", cameraOf("GlasshouseGarden/MillPond/Dock/Planks/GameCamera", V3(80, 14, 102)), "GlasshouseGarden/MillPond", { V3(102, 1, 77), V3(102, 1, 87), V3(102, 1, 97), V3(102, 1, 107), V3(102, 1, 117), V3(102, 1, 127), V3(166.5, 4, 102) } },
		{ "Guess", cameraOf("FestivalField/GuessStand/StandCart/CartNorthWest/GameCamera", V3(103, 9, -72)), "FestivalField/GuessStand", (function()
			local p = lattice(118, 7.2, -84, 5.4)
			table.insert(p, V3(111.25, 2.25, -81)) -- the Stake's card
			return p
		end)() },
		{ "Pull", cameraOf("Countryside/Near/PullLanes/ChalkLines/GameCamera", V3(40, 28, -95.5)), "Countryside/Near/PullLanes", { V3(66, 2, -126), V3(66, 2, -134), V3(66, 2, -142), V3(70, 1, -126), V3(70, 1, -134), V3(70, 1, -142) } },
		{ "Ducklings", V3(-5, 9, -124.5), "Countryside/Near/DuckPond", { V3(-3, 2, -143), V3(-1, 1, -148), V3(-3, 0.5, -149), V3(-12, 1, -150), V3(6, 1, -146) } },
		{ "Kite", cameraOf("Countryside/Middle/KiteHill/KiteStand/GameCamera", V3(326, 30, 166)), "Countryside/Middle/KiteHill", { V3(338, 26, 156), V3(338, 26, 160), V3(338, 26, 164), V3(338, 26, 168), V3(338, 26, 172), V3(338, 26, 176), V3(338, 27, 144) } },
	}
	local framesClear, framesBuilt = 0, 0
	for _, f in FRAMES do
		local own = find(f[3])
		if own then
			framesBuilt += 1
		end
		local skipList: { Instance } = {}
		if own then
			table.insert(skipList, own)
		end
		if people then
			table.insert(skipList, people)
		end
		solids.FilterDescendantsInstances = skipList
		local blocked, total = 0, 0
		for _, pt in f[4] do
			total += 1
			local hit = workspace:Raycast(f[2], pt - f[2], solids)
			if hit and (hit.Position - pt).Magnitude > 0.6 then
				blocked += 1
				table.insert(guards, string.format("frame %s: the ray from the camera to (%.1f, %.1f, %.1f) meets %s at (%.1f, %.1f, %.1f)", f[1], pt.X, pt.Y, pt.Z, short(hit.Instance), hit.Position.X, hit.Position.Y, hit.Position.Z))
			end
		end
		solids.FilterDescendantsInstances = if people then { people } else {}
		if blocked == 0 then
			framesClear += 1
		end
		table.insert(lines, string.format("FRAME %-10s camera (%.0f, %.0f, %.0f): %d of %d sample rays blocked%s", f[1], f[2].X, f[2].Y, f[2].Z, blocked, total, if own then "" else " (the subject's folder is not built yet: stage B)"))
	end
	write("FramesClear", if framesBuilt == #FRAMES then framesClear else "-")
	write("RoutesDressing", "open")
	write("RanAtRoutes", os.date("%Y-%m-%d %H:%M:%S"))

	local out = { "d5-76 layout routes (read only; LayoutProof written; the open dressing, along the plan's named paths)" }
	for _, l in lines do
		table.insert(out, l)
	end
	if #guards > 0 then
		table.insert(out, "CROSSINGS and BLOCKED FRAME RAYS, the planner-guard candidates (a 5 x 10 x 5 invisible guard where a main route meets a thin part; at most 6 in the reserve): ")
		for _, g in guards do
			table.insert(out, "  " .. g)
		end
	end
	for _, k in { "RoutesOk", "RouteSqueezes", "RouteCrossings", "RouteWalkThrough", "SlowestRouteRatio", "KiteTrail", "KiteJumps", "KiteTopTested", "FramesClear", "RoutesDressing" } do
		table.insert(out, `LayoutProof.{k} = {tostring((proof :: Instance):GetAttribute(k))}`)
	end
	return table.concat(out, "\n")
end

-- ---------------------------------------------------------------- the open dressing (GM decision 32, 2), as d41-36 does it: dress, prove, put the world back in "preopen" whatever happens
local function run(): string
	assert(not game:GetService("RunService"):IsRunning(), 'MODE "routes" runs in Edit (the world is read as it stands); stop the play session first')
	local D4: any = (_G :: any).D4Install
	assert(D4 and D4.dress, "load world/d4-90-install.luau (MODE status) first: the routes are proved in the open dressing")
	write("RoutesDressing", nil)
	local text = ""
	local ok, err = pcall(function()
		D4.dress("open")
		task.wait()
		text = prove()
	end)
	D4.dress("preopen")
	task.wait()
	local entrance = MAP:FindFirstChild("FestivalField") and MAP.FestivalField:FindFirstChild("Entrance")
	assert(entrance and entrance:FindFirstChild("Gate") and not entrance:FindFirstChild("GateOpen"), "the world is not back in the preopen dressing: run _G.D4Install.dress('preopen')")
	if not ok then
		write("RoutesDressing", nil)
		error(err, 0)
	end
	return text .. "\ndressing restored: preopen (Entrance.Gate at home, GateOpen parked)"
end
;(_G :: any).D5Routes = run
;(_G :: any).D5RoutesTables = { VIA = VIA, KITE_VIA = KITE_VIA, MAIN = MAIN, SIDE = SIDE, TARGET_OVERRIDE = TARGET_OVERRIDE, EXEMPT = EXEMPT, PLANTS = PLANTS, COMPOSITE = COMPOSITE }
return run()
