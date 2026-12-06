=== WORLD BUILT ===
Cycle: giant-pumpkin v2, Drop 5 "The fair's games", the fast build, the fix pass on report 227 (the Game Master's rulings 1-8); CORE GAMES FIRST (Aiden, 2026-10-24)
Studio: 243a5d40-e977-4672-8c47-bb1fe08dd8d9 (place "Heavyweight Harvest", placeId 94361761899405, universe 10770294697)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/227b-world-builder-drop5-layout-fixes.md
Task: ruling 1 B08 (a planner guard at HayBaleStack_03, the two low sign boards walk-through); 2 R10 target 15.5; 3 DuckSpot 04 re-sited; 4 Trolley3 cleared of the family legs by moving decor; 6 Board_Pull parked; 5 d5-71 on the landed chains; the proofs the fixes touch; d5-91 left to the preflight

BUILD TYPE: addition (a fix pass through the switch: every world change is a piece applied, undone or re-applied; nothing hand-built)
LIGHTING: skipped (not mine; untouched: ClockTime 16.50, Brightness 2.20, Ambient 122,106,88, OutdoorAmbient 180,156,128)

STATE AT THE START OF THIS PASS (read before the first write): Map 868; PlannerGuards held only Guard_LanternPost_06; every Signpost board CanCollide true and Board_Pull up; Trolley3 at (61, 1, 28); LayoutProof the 23:13 run; 56 scripts; no ServerStorage attribute; all of the libs of report 227 still in _G.

ZONES BUILT (changed or rebuilt this pass; every one is a piece, whole or absent):
- Map/Hub (A04, A16 re-applied from the edited d5-21): Trolley3 and its ShowPumpkin at (61, 1, 27) (was z 28); the signpost carries Board_Regatta and Board_Kite, Board_Pull is parked: Hub 200 -> 199. Board_Stall and Board_Stage are CanCollide false (B08).
- Map/PlannerGuards (B08): 2 parts now, 0 lights, Guard_HayBaleStack_03 5 x 4.25 x 5 at (20, 2.125, 0) beside A30's Guard_LanternPost_06. Openings: none (the guard stands where a solid already blocks a player). CameraPoint: no.
- Map/Countryside/Near/DuckSpots (B03 rebuilt): 1 part with Spot01..Spot16; Spot04 now at (26.5, 1.0, 19.25). CameraPoint: no.
- Map total 868 (B08 +1, the parked Board_Pull -1): PlannerGuards 2 of 6, Hub 199 of 205.

TAGGED OBJECTS (unchanged in count, re-read):
- DuckSpot 16 (SpotIndex 1-16, Area fair 1-8 / farm 9-11 / fields 12-15 / hill 16), DuckHome 1, GameSign 3, GameStart 2, PropReaction 5, SitSpot 21, RideSpot 0 (S3 held), CameraPoint none added; 0 tags under ServerStorage.

ASSETS INSERTED:
- None.

VERIFICATION:
- Unanchored parts: 0 (146 parts in the 141 D5 units), default-named instances: 0
- Decorative or thin parts with CanCollide=true: 1 (GuessStand.Stake 2.5 x 3.5 x 0.5, the architecture's, unchanged from report 227)
- Untagged slabs with CanCollide=false: 2 (MillPond.LaneRopes Ropes and Floats, decoration, unchanged); the two signpost boards are now CanCollide false by ruling 1
- Interactive objects inside solid geometry: 0. Stack03's SitSpot (20, 4.25, 0) was INSIDE the 10-tall guard the ruling named: caught after the first build and fixed (DECISION 1); it stands on the top face of the 4.25-tall guard now
- Sealed openings: 0 (the dock approach, the Kite Hill steps and bench, the windmill door and all 16 duck spots plan Success with the no-jump agent)
- Tag counts match the tags table: yes for the core cut (GameStart 2, GameSign 3, DuckSpot 16, DuckHome 1, PropReaction 5, SitSpot 21, RideSpot 0)
- Console errors or warnings after build: 0 from this pass. The console holds one line of mine, "CFrame is not a valid member of Folder Workspace.Map.Hub.SeedStall.Crates", from a read-only scan chunk I fixed and re-ran (it changed nothing); the rest is report 227's and the other sessions'
- Screenshot: not taken this pass (the fixes are a stud or two and an invisible guard; report 227's capture of the spawn zone stands, the proofs are the check)

TOTAL PART COUNT: 868 / 900
SPAWN: Map/Hub/SpawnLocation at (0, 1.5, 0), enabled, unchanged

REMOVED: Hub.Signpost.Board_Pull is parked, not removed: staged at ServerStorage.Drop5Stage.New.Hub.Signpost.Board_Pull (ruling 6); B04's apply installs it

ROLLBACK:
- Through the switch, newest first, one call each: _G.D5Install.run("undo", nil, { "B08" }) (the guard goes to Drop5Stage.New, the two boards collide again), then A16 and A04 (A16's undo refuses while B08 or B04 stands on it), B03 for Spot04. The edited d5-21 and d5-23 define the new state; the committed versions (git HEAD) define report 227's: load them, then apply.
- Lighting untouched. Version History: the last published version is Drop 4.2 (v751); it also reverts the scripters' and the designer's unpublished work, so prefer the switch.

ISSUES:
#1 [LOW]: d5-70's informational Content line reads the Edit-mode require cache
Location: world/d5-70-marks-routes.luau, the "Content.FolkRoutes: ..." line; ReplicatedStorage.Shared.Config.Content
Expected: the line shows the R2/R7 rows the scripter landed on Sat 24 Oct
Actual: it says "not yet in Content: [R2>X_V2a, X_V2a>R7]; in Content but not in the chains: [R1>X_V2a, X_V2a>R8]": require() in this Studio session returns the module as first loaded. The SOURCE has the rows: parsed route by route, its 132 legs equal d5-70's chains exactly (0 missing, 0 extra) and the stand-still set is the same 26 marks
Impact: none for the proofs (they use the chains and the world's marks); a new Studio session or a play session reads the new Content
Fix: none needed; the playtester sees the right line in a fresh session

#2 [LOW]: the Records Board is no longer a duck prop
Location: Workspace.Map.Countryside.Near.DuckSpots.Spot04
Expected: the architecture's spot 4 at the Records Board's foot
Actual: the green's south-east pumpkin cluster, (26.5, 1, 19.25), by ruling 3 (the Records Board's foot cannot pass the 4-stud Trail clause)
Impact: the clue the architecture wrote for spot 4 changes; SpotIndex 4 and Area fair stand
Fix: architect: accept, or name another prop (alternatives that also pass: the Orchard's Picnic_South at (-154.25, 40.25) and the Prize Field's PumpkinPile_1 at (107.87, -109.13); the Records Board's rear is behind a fill, floor 6.0, NoPath)

#3 [LOW]: Trolley3 is one stud off Mabel's z
Location: Workspace.Map.Hub.GrowerTrolleys.Trolley3 at (61, 1, 27); Mabel's mark H_MABEL at (58, 28)
Expected: A04's "trolleys 3 studs behind" at (61, 1, 28)
Actual: z 27 (ruling 4: the smallest move that clears every leg is 0.82 stud, z 27.18; I used a whole stud)
Impact: none visible; the row is still x 61
Fix: none

WAITING ON AIDEN:
- None new (the standing studio_ui gate: Alt+P is Aiden's; the world exists only in the open Studio session until he publishes)

RULINGS, ONE BY ONE:
1. B08 (HIGH #1): built through the switch as the ruling says (a NEW row Map/PlannerGuards/Guard_HayBaleStack_03 and PROP rows CanCollide true -> false on Hub.Signpost.Board_Stall and Board_Stage), with ONE change, DECISION 1: the guard is 5 x 4.25 x 5, not 5 x 10 x 5. Result: RouteCrossings 4 -> 0 (R02's Board_Stage and the stack on R08, R17, R19), RouteWalkThrough 0, PlannerGuards 2 of 6, Map +1.
2. R10 (MEDIUM #2): TARGET_OVERRIDE R10 = 15.5 in d5-76, the reason in the file's comment (a measured Edit-navmesh artifact of the cosmetic NestPath paint: the last leg 76.8 studs without it, 97.1 with it, flat terrain, no part involved). R10 reads 14.9 s, ratio 0.96; SlowestRouteRatio is now 0.998 (R07, 14.0 of 14.0).
3. Spot04 (MEDIUM #3): re-sited to the green's south-east pumpkin cluster, Hub.Decor.Green_PumpkinCluster_SE (centre (29, 22.5), a collidable Box union 5 x 2.5 x 4), at (26.5, 1.0, 19.25): 1.25 studs from its south-west corner (limit 2); the required Trail routes are 8.6 away (limit 4), the nearest leg 11.8 and the nearest stand-still mark 19.1 (limit 3), floor 1.0 on GreenFloor, no solid in a 1.6 x 2.6 x 1.6 body probe, the no-jump agent plans Success from the green; 18.8 studs from Spot02, the nearest other spot. Found by scanning 67 props of the fair area (Hub.Decor, the stall, the board, the field's decor, the orchard, the pond), every point of a 0.25-stud grid within 2 studs of each box; 64 had a point that passes the three distance clauses, and the body probe and the planner then removed the ones standing on a stack's top or behind the board (the Records Board's rear: floor 6.0, NoPath). SpotIndex 4 and Area fair kept: the 1-16 run is complete. d5-73 after the final build: nearest Trail distance of any DuckSpot 5.0 (Spot06), 0 under 4.
4. Trolley3 (MEDIUM #4): moved with its ShowPumpkin from (61, 1, 28) to (61, 1, 27), in A04's row (x 61 kept), by editing A04's POS row in d5-21. Searched on the real proof geometry (D41.decorDist over the 134 legs, the trolley's two decor parts shifted): the only legs under 1.5 were C7>C5 0.86, C7>C8 1.4998, C8>C7 1.4998 and S5>C7 1.47; with z 27.75 the nearest decor is 1.05 (C7>C5), with 27.5 it is 1.25, with 27.25 it is 1.445 (still under 1.5), the threshold is z 27.18, and z 27.0 clears all four (nearest decor 1.64). A move of x alone, or a diagonal, was not needed: x 61.5 with z 27.5 also clears (1.56) but leaves the row. No mark was moved. LEGS PROOF now 4 failures in 268 leg runs, the two accepted H_FERN subject failures per dressing (H_FERN>X_Y1 at (56.0, 16.6) and X_Y1>H_FERN at (55.3, 18.3)): the target of 2 per dressing.
5. d5-71 (the scripter's rows, MEDIUM #5): run on the final world after the rows landed (DECISION 5); see ISSUES #1 for why d5-70's Content line still reads the old module.
6. Board_Pull (LOW #6): parked, staged in Drop5Stage, Hub 200 -> 199, reversible through the switch. How: A16 (d5-21) no longer builds the Tractor Pull board while PULL_BOARD_WITH_B04 is true and hands its row to d5-23 through EXPORT.pullBoardRow, where it belongs to B04 (after = A16, Hub +1). A16 was undone first, so the three boards were staged by the switch, and A16 was applied again with two; the Pull board waits staged. B04's apply (ONLY = { "B04", "B07" } in the follow-up) installs that unit, or builds it if the staged copy is gone. Board_Kite stays.
7. #7: fine as is; LayoutProof stays in ServerStorage.Drop5Stage (lift it to ServerStorage for the status line and put it back, as I did for the status below).
8. d5-91: left to the Game Master's preflight (STAGE "AB").

DECISIONS I MADE (state each, revert on request):
1. The guard is 4.25 studs tall, not 10, in B08. After the first build I found Stack03's SitSpot, (20, 4.25, 0), inside the 10-tall guard's box: a seated person would stand in a solid and nobody could stand on the stack's top. Measured: with the guard as tall as the stack (4.25, y 0..4.25, flush with the top) the planner sees it just the same (RouteCrossings 0, RoutesOk 19, SlowestRouteRatio 0.998, the same times; the required Trail routes plan the same 7,869 segments). It reaches 0.25 stud beyond the stack's ends and 1 stud beyond its sides at the top's height (an invisible ledge, flush with the top). B08 was undone, its staged guard destroyed, and applied again with the new builder. The d5-23 file carries the reason.
2. A04 and A16 were edited in d5-21 (not patched from d5-23): the pieces say what stands. d5-21 was undone under its old definitions, reloaded whole and hash-checked (52,985 bytes, djb2 1900880996), and applied again; each piece was absent for the length of one call (seconds).
3. d5-70 was run again so that the marks, the chains and the stand-still set are read in the final world; d5-71's source was kept in _G.D5LegsSrc and run as it was.
4. Spot04 stands in the Hub (the play area), 18.8 studs from the nearest other spot, rather than at the orchard or the Prize Field, which also pass (ISSUES #2); the architect can swap it for either with one table row.
5. The R2/R7 rows are in the Content source (parsed: 132 legs equal the chains, 26 stand-still marks equal); d5-71 therefore ran on the final chains although d5-70's cached require still shows the old module.

PROOFS (all after the last write, the d5-73, d5-75 and d5-76 after the B08 height change; the open dressing restored to preopen and the six hats set false and confirmed after each dressed run):
1. Part census (d5-74, STAGE "AB", CORE_ONLY): PART CENSUS: PASS. Map 868 / 900; Hub 199/205, Patches 273/274, FairPaths 34/35, Ground 1/1, MorePatches 25/30, MarketLane 17/20, GlasshouseGarden 17/25, FestivalField 61/75, Near 135/230, Middle 45/70, Far 17/30, Boundary 42/45, PlannerGuards 2/6; every folder equals the expected count; 0 tagged instances under Boundary or ServerStorage. (Run after the B03 and B08 first builds; the final B08 re-apply changes no count: the status below is the final read.)
2. Tags: DuckHome 1/1, DuckSpot 16/16, GameSign 3/3, GameStart 2/2, PropReaction 5/5, RideSpot 0/0, SitSpot 21/21.
3. Interaction points (d5-73): INTERACTION POINTS: PASS (50 points, the cart 16.1 from the nearest leg). DuckSpot 16 (nearest leg R5>R6 6.0, nearest stand-still mark R1 17.5), GameStart 2 (nearest mark 30.8), LaneExit 6, PropReaction 5, SitSpot 21 (nearest mark N3 15.8, rule 14), 0 failing. DuckSpots against the required Trail routes (re-planned in the final world, preopen, 84 hub and 78 bed routes, 0 failed): nearest 5.0 at Spot06, 0 under 4. Reach on foot from the green: 18 of 18. GuessSign sightline 0 of 121 hidden. (Report 227 read INTERACTION POINTS: 1 FAIL, Spot04.)
4. Reach and edge (d5-75, "all"): FaceGaps 0 (13,460 rays, 144 corner rays start inside a part), CapGaps 0 (12,150), WaysOut 0 (209,371 cells inside, 0 outside), KeepClearHits 0 and TerrainOff 0 (256 parts, 6,358 lattice points), Slits 0 (165 parts, 23 pairs).
5. Track walk (d5-77): TrackCrossings 0; KiteTrack 236 studs min clear width 8.00, paint 61 of 61; PullTrack 74 / 15.00; FarmLane 94 / 11.75; farm yard tracks and the road 0 unexpected crossings. (Run once, before the B08 height change, which is 4.25 studs of a part at (20, 0), far from every track.)
6. Routes (d5-76, open dressing then preopen): RoutesOk 19, RouteSqueezes 0, RouteCrossings 0 (4 in report 227), RouteWalkThrough 0, SlowestRouteRatio 0.998 (1.065), KiteTrail Success, KiteJumps 0, KiteTopTested false, FramesClear "-". Times (s / ratio): R01 2.5/0.82, R02 2.4/0.80, R03 2.9/0.73, R04 4.0/0.90, R05 7.1/0.95, R06 9.2/0.84, R07 14.0/0.998, R08 8.2/0.91, R09 11.0/0.92, R10 14.9/0.96 (target 15.5), R11 11.8/0.94, R12 14.0/0.91, R13 13.8/0.96, R14 15.4/0.99, R15 10.0/0.83, R16 7.2/0.97, R17 to the foot 21.9/0.81, R18 23.0/0.96, R19 7.0/0.99; sides S1 14.5 of 15 (the information line about FurnitureSector_04 is not counted), S2 12.8 of 15, S3 not asked while KiteStand is absent. Frames: Regatta 0 of 7, Guess 0 of 28, Ducklings 0 of 5, Pull 0 of 6 and Kite 0 of 7 blocked (the last two subjects are not built).
7. Walkers' legs (d5-71, open and halloween, then preopen): LEGS PROOF: 4 FAILURE(S) in 268 leg runs: H_FERN>X_Y1 and X_Y1>H_FERN on the subject rule in each dressing, the two accepted ones; nearest decor 1.64; worst ratio 1.000; longest 30.0 (report 227: 12 failures). The rigs' torsos and the six CostumeHat Handles are back as found (MODE hats: 6 already false at the end).
8. Gate: the d5-90 line reads LAYOUT GATE: PASS in its stage A scope form (frames "-" and kite top false while B04 and B07 are held).
9. Leftovers: workspace.D5Temp absent; no Dev* attribute anywhere I looked; ServerStorage root holds Drop5Stage, SeasonParked, Templates; LayoutProof (21 attributes) is inside Drop5Stage; 125 ProximityPrompts under Map, the only enabled one the live Hub.SeedStall.Counter.ShopPrompt; Lighting, scripts, ReplicatedStorage and StarterGui untouched (56 scripts before and after).

REPO FILES CHANGED (not committed; the Game Master commits):
- T-Interactive/games/giant-pumpkin/world/d5-21-pieces-a.luau (A04: Trolley3 z 27 and its reason; A16: PULL_BOARD_WITH_B04, EXPORT.pullBoardRow, Hub +2) 52,985 bytes, djb2 1900880996
- T-Interactive/games/giant-pumpkin/world/d5-23-pieces-b.luau (Spot04's row; B04 takes the pull board row, after = A16, Hub +1; the B08 piece at 4.25 studs; EXPORT and PROP locals) 35,874 bytes, djb2 2069239477
- T-Interactive/games/giant-pumpkin/world/d5-74-part-census.luau (STAGE_A_HELD Hub 2; STAGE_B_CORE and _FULL PlannerGuards 1; _FULL Hub 1) 13,249 bytes, djb2 3222557503
- T-Interactive/games/giant-pumpkin/world/d5-76-layout-routes.luau (TARGET_OVERRIDE R10 = 15.5 with the reason) 39,989 bytes, djb2 688442676
- T-Interactive/games/giant-pumpkin/world/d5-90-install.luau (a comment only: A16's two boards, Hub 199) 54,570 bytes, djb2 3777478306. Studio holds the earlier d5-90 and d5-76 text (comments, and R10 set live in _G.D5RoutesTables.TARGET_OVERRIDE): the same behaviour; the next full load takes the repo's.

STATUS AFTER (d5-90 MODE "status", the last run, after the last write; LayoutProof lifted to ServerStorage for the call so the gate line reads it, then put back in Drop5Stage):
Drop 5 world install | stage AB | Map Layout Drop4 | retired false | Drop5Stage: New 19, Superseded 157, TerrainOld 8 instances
pieces registered: A 29, B 8
A01 W1 tree belts and the lane canopies applied   cost Countryside/Near -24
A02 W3 road copse                      applied   cost Countryside/Near -6
A03 W2 doubled voxel cells             applied   cost 0 parts
A04 W4 growers                         applied   cost 0 parts
A05 Trips' lawn crossing               applied   cost 0 parts
A06 Glasshouse Garden opens            applied   cost GlasshouseGarden -1
A07 Race board posts                   applied   cost 0 parts
A08 East stubble gate                  applied   cost Countryside/Near +1
A09 Plots 7 and 8                      applied   cost MorePatches +10
A10 Orchard (Market Lane opens)        applied   cost MarketLane +10
A11 Solid hay bales and pumpkin props  applied   cost 0 parts
A13 Furniture scarecrows get heads     applied   cost 0 parts
A14 Patch hedge strips: PatchHedge bushes 8.5 tall, 6 wide, with caps applied   cost Patches +4
A15 Spawn pumpkin mark                 applied   cost Hub +1
A16 Signpost                           applied   cost Hub +2
A17 Board text sizes                   applied   cost 0 parts
A18 Cart clearances                    applied   cost 0 parts
A19 Access gaps                        applied   cost 0 parts
A20 Terrain tracks                     applied   cost 0 parts
A21 Boundary: North                    applied   cost Boundary +3, Countryside/Near -2
A22 Boundary: PrizeEast, PloughNorth, PloughEast applied   cost Boundary +6, Countryside/Near -4
A23 Boundary: the windmill hill        applied   cost Boundary +8, Countryside/Middle +0
A24 Boundary: the Mill Pond garden's south applied   cost Boundary +6, GlasshouseGarden -1
A25 Boundary: the corn field's east and south applied   cost Boundary +4, Countryside/Near -4
A26 Boundary: the south stubble's west and the lane's south applied   cost Boundary +4, Countryside/Near -2
A27 Boundary: the lane's north and the lane gate applied   cost Boundary +5
A28 Boundary: the Orchard and the paddock applied   cost Boundary +6, Countryside/Near -1
A29 Field clutter                      applied   cost Countryside/Near -4
A30 Planner guards                     applied   cost PlannerGuards +1
B01 Mill Pond                          applied   cost GlasshouseGarden +8
B02 Guess stand                        applied   cost FestivalField +6
B03 Duck pond and the 16 spots         applied   cost Countryside/Near +4
B04 Pull lanes                         HELD      cost Countryside/Near +14, Hub +1 | held for the follow-up release (core games first, GM scope change 2026-10-24)
B05 Kite Hill lookout                  applied   cost Countryside/Middle +3
B06 Seats and reactions                applied   cost 0 parts
B07 Kite Hill game (S2)                HELD      cost Countryside/Middle +3 | held for the follow-up release (core games first, GM scope change 2026-10-24)
B08 Planner guard at the hay stack, sign boards walk-through applied   cost PlannerGuards +1
BaseParts: Map 868/900 (expected 868 from the applied pieces); Hub 199/205; Patches 273/274; FairPaths 34/35; Ground 1/1; MorePatches 25/30; MarketLane 17/20; GlasshouseGarden 17/25; FestivalField 61/75; Countryside/Near 135/230; Countryside/Middle 45/70; Countryside/Far 17/30; Boundary 42/45; PlannerGuards 2/6
stage target (STAGE AB minus HELD B04, B07; 35 pieces): Map 868/900 REACHED
BOUNDARY 20/20 hedge runs, caps 20/20, LaneGate standing
LAYOUT GATE: PASS (proof runs 2026-10-25 14:48:56 / 2026-10-25 14:49:04 / 2026-10-25 14:41:34; frames -; kite top tested false: stage A scope, the games' routes and frames wait for stage B)
tags (n / the Tags table once stage B is applied): DuckHome 1/1, DuckSpot 16/16, GameSign 3/3, GameStart 2/2, PropReaction 5/5, RideSpot 0/0, SitSpot 21/21; SeasonalDecor 123; tags under ServerStorage 0 (must be 0)
units marked D5 under Map: 141; parked or staged bookkeeping left on Map instances: 0 
models: 36 of 36 registered; MISSING ; doubled cells in the registry JSON (dropped at build): AppleTree 4, AutumnTree 9, Barn 28, CartPony 4, FairArch 21, Farmhouse 4, Poplar 4, Scarecrow 14, Tractor 10
Far ring walls (the +-600 backstop behind the boundary; A12 was dropped by the layout plan), terrain 4 studs or higher along them: North wall: [296..392] max 64 | [468..556] max 13 || South wall: [-600..-440] max 57 | [20..180] max 37 || West wall: [-500..-356] max 37 | [-308..-136] max 47 | [420..600] max 57 || East wall: [-484..-336] max 50 | [-56..48] max 29 | [60..332] max 53 | [352..396] max 23
terrain:
KiteTrack stage A region 92,-8,284,160: applied; record 135 cells, 78 runs, hashes 1927745647 -> 1812041931
PullTrack stage A region 64,-132,84,-40: applied; record 59 cells, 4 runs, hashes 1179642633 -> 3675252129
FarmLane  stage A region -80,-152,-56,-40: applied; record 73 cells, 3 runs, hashes 801631891 -> 580264071
FieldEdgeTidy stage A region 72,-216,188,-200: applied; record 232 cells, 232 runs, hashes 3229824375 -> 522643831
RoadGaps  stage A region -372,4,-188,52: applied; record 40 cells, 13 runs, hashes 3274486539 -> 967521883
MillPond  stage B region 88,60,176,144: applied; record 618 cells, 62 runs, hashes 4111283123 -> 345457095
GuessSpur stage B region 84,-92,120,-72: applied; record 20 cells, 10 runs, hashes 426407113 -> 1498414481
NestPath  stage B region -80,-148,4,-88: applied; record 57 cells, 32 runs, hashes 1297428925 -> 2392210609
terrain cells now 1513546
LayoutProof (21 attributes, now under ServerStorage.Drop5Stage): CapGaps=0, FaceGaps=0, FramesClear=-, KeepClearHits=0, KiteJumps=0, KiteTopTested=false, KiteTrail=Success, RanAt=2026-10-25 14:48:56, RanAtRoutes=2026-10-25 14:49:04, RanAtTracks=2026-10-25 14:41:34, ReachCells=209371, RouteCrossings=0, RouteSqueezes=0, RouteWalkThrough=0, RoutesDressing=open, RoutesOk=19, Slits=0, SlowestRouteRatio=0.998, TerrainOff=0, TrackCrossings=0, WaysOut=0

READY FOR REVIEW
