=== WORLD BUILT ===
Cycle: giant-pumpkin v2, Drop 4.1.2 "The fair grounds": the Studio build of the layout (report 194)
Studio: 10cb55cd-2935-4e9d-b161-040d05c6c578 (place "Giant Pumpkin Weigh-Off", placeId 94361761899405, universe 10770294697)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/194-world-builder-fair-grounds-build.md (the GM files it; I wrote no report file)
Task: build the layout in Studio as its own world-only update (stage A minus A04, A05, A16), prove it with the stage A layout gate, leave Studio in Edit with it applied; no commit

SUMMARY (read first)
- BUILT: the 25 stage A pieces are applied (A04, A05, A16 held). Map 842/900, Boundary 42/45 (20/20 hedge runs, 20/20 caps, LaneGate standing), terrain 1,513,198 -> 1,513,404 cells. The round trip is EQUAL (second run; the first was not, see issue #4). 53 scripts, djb2 sum 108987993995: the GM's start value, unchanged. Lighting untouched.
- LAYOUT GATE = FAIL, three lines, all in the ROUTES proof (the edge is shut): RouteCrossings 12 (10 places, more than the 6-guard reserve: I placed no guard, it goes to the architect), RouteWalkThrough 4, SlowestRouteRatio 1.10. Edge proof d5-75 is all 0 (FaceGaps only after a proof fix, issue #3). RoutesOk 19, RouteSqueezes 0, KiteTrail Success, KiteJumps 0.
- The routes proof is only valid in the OPEN dressing (issue #2). Before the season the Prize Field gate leaf is shut: R06/R07 plan 613/690 studs there.
- d41-36: 130 legs in each of 3 dressings, 2 fail per dressing (H_FERN <> X_Y1, subject rule), identical in the 4.1.1 baseline. Not caused by the layout; Drop 5's held A04 moves Fern.
- Against the 4.1.1 baseline stage A is better on every axis but one: routes R10-R14 are 1.2 to 4.1 s faster, RouteWalkThrough 22 -> 4, the Kite trail agent goes from NoPath to Success; only the crossing COUNT rose (2 -> 12) because the planner now chooses other lines through thin parts it cannot see.
- I did not stop at the guard rule: no guard placed, but I ran the checks that do not depend on guards (d41-36, round trips, final census) so the architect decides with all numbers. After guards, d5-76 (open), d41-36 and d5-91 have to run again.

BUILD TYPE: addition (stage A of the layout onto the finalized 4.1.1 world)
LIGHTING: skipped (forbidden this run; read back in the inventory meta: ClockTime 16.5, Brightness 2.2, fog 300/900, Atmosphere 0.35/0.25/1.8/0.2, unchanged)

ZONES BUILT: (parts before -> after; the line)
- Map/Boundary: 0 -> 42 parts of 45, 0 lights, openings: none (closed ring; WaysOut 0; the LaneGate at (-364, 4.5, 42) is shut by design), CameraPoint: no (the plan adds none; CameraPoint stays 9). 21 hedge unions (North in two, 396 studs at MAX_UNION_STUDS 240) + 20 invisible Caps (y 6..40) + the LaneGate; all anchored, CanCollide true, Box collision, no tag.
- Map/Countryside/Near: 177 -> 131 of 230 (-46): 15 trees parked (A01 12, A02 3), hedges/fences parked or rebuilt, A08 East stubble gate (FarmGate model at (97,0), 10-wide opening z -5..5, leaf open inside, +1), A19 four fence runs rebuilt with gaps (TractorField_S x 68..78, EastStubble_S x 150..160, SouthCorn_N x -58..-50 and 36..44, YardWest z -173.5..-165.5), A21/A25 move AutumnTreeNew_09 to (120,0,-200) and _03 to (76,0,172), A29 clutter -4.
- Map/MorePatches: 15 -> 25 of 30 (+10): Plots 7 and 8, 6 studs west, fenced, gate leaves open inside (PLOT_GATE "open"), hay wagon each.
- Map/MarketLane: 7 -> 17 of 20 (+10): the Orchard (apple rows either side of the road, two picnics); Canopies and Apples tagged SeasonalDecor (+4).
- Map/GlasshouseGarden: 11 -> 9 of 25 (-2): opens (A06 Hedge_InnerEast parked, open leaf at x 82.75), A24 FenceRun_Back parked (GardenBack replaces it), FenceRun_East rebuilt.
- Map/Hub: 199 -> 200 of 205 (+1): SpawnPumpkinMark (4 x 0.5 x 4 at (0, 1.95, 0), non-colliding); A11 solid clusters/piles.
- Unchanged counts, content changed: Patches 269/270 (A14 four strips 8.5 tall 6 wide), FairPaths 34/35 (A03 FairArch.Posts, pony), FestivalField 55/75 (A07 race board posts), Countryside/Middle 42/70 (HedgeSector_03/04/05 rebuilt, FurnitureSector_02/03/04 swapped), Far 17/30, Ground 1/1.
- Terrain (A20): KiteTrack 133 cells, PullTrack 59, FarmLane 27, FieldEdgeTidy 174 changed cells; cells 1,513,198 -> 1,513,404.

TAGGED OBJECTS: (stage A adds no tag)
- PatchSlot 30, PrizeBed 6, FreePatchDecor 6, Patch 6, CountryMover 16, FairNpc 6, GrowerPumpkin 3, FolkMark 83: unchanged from the baseline
- SeasonalDecor: 135 -> 123 (-15 trees via A01/A02, -1 on A25's parked Rows/Bales_05 or a hedge, +4 Orchard unions); the playtester manifest must expect 123
- CameraPoint: 9 (unchanged); tagged instances under Boundary 0; under ServerStorage 0
- Stage B tags (GameStart, DuckSpot, ...): 0 of their final counts, as expected before stage B

ASSETS INSERTED:
- None. The 35 voxel models are decoded by the installer from the packed registry world/d5-22-models.luau (35 of 35, none MISSING). No insert_asset, no generate_*, no script inserted.

VERIFICATION:
- Unanchored parts: 0, default-named instances: 0 (all 158 added or rebuilt parts, the 104 D5 units, the 42 Boundary parts)
- Collidable thin parts among the added: 22, all fences and gate leaves/posts that block by design (Plot fences, Orchard fences, Garden FenceRun_East, the two FarmGate Posts, Entrance.Gate); the 20 Caps are invisible solids by design
- Non-colliding untagged slabs: 3, flat pieces the plan lets stay (SpawnPumpkinMark, the two Picnic blankets)
- Tagged objects inside an added solid: 0 (272 tagged objects checked against 121 added collidable parts)
- Sealed openings: 0 (RoutesOk 19; d41-36 planner Success on every leg through the changed openings; KiteTrail Success)
- Tag counts: no tag added; all equal the baseline except SeasonalDecor (above)
- Part census d5-74 (STAGE "A1"): PASS, final world after round trip 2 (table below)
- Console errors after build: none from the installs; the log holds my earlier read-only probe typos and one preflight message (issue #5)
- Screenshot: none taken (the brief forbids screen_capture)
- Studio: Edit, no play session. Dressing back to "preopen" (Entrance.Gate at home, GateOpen parked with ParkedFrom "Map/FestivalField/Entrance", SeasonParked 14 pieces), D5Temp absent, ServerStorage = Drop5Stage (New 0, Superseded 154 instances, TerrainOld 4), LayoutProof, SeasonParked, Templates. Map attributes: Layout Drop4, D41Install final, D5Install nil (not finalized). _G cleared (no D5*, D41, D4Install, D4Inv left).

TOTAL PART COUNT: 842 / 900 (Boundary 42 / 45)
SPAWN: Map/Hub/SpawnLocation at (0.0, 1.5, 0.0) (the only SpawnLocation, enabled, Neutral; unchanged)

REMOVED: None destroyed. Stage A parks or swaps 84 originals (99 parts) in ServerStorage.Drop5Stage.Superseded (rebuilt ones return on undo), by source folder:
- Countryside/Near: AutumnTree_01,02,04,06,08,10,11,12,14,16,18,20 (A01), _22,_23,_24 (A02); Hedges (16): EastPlough_E/N/S/W, EastStubble_W_N/W_S, SouthCorn_E/S, SouthStubble_E/N/S/W, TractorField_E/N_E/N_W/W; FieldFences (7): EastStubble_E/N/S, SouthCorn_N/W, TractorField_S, Field_GatePosts_EastStubble; Farmstead: Fence_PaddockNorth/South/West, Fence_YardEast/North/West, Barn.Walls, Farmhouse.Roof; AutumnTreeNew_01..10.Canopy; PoplarRow_01..06.Trunks; Scarecrow_01/02.Post; Tractor.Body; Rows.Bales_05
- Countryside/Middle: HedgeSector_03/04/05, FurnitureSector_02/03/04
- GlasshouseGarden/Border: FenceRun_Back, FenceRun_East, Hedge_InnerEast, Hedge_West; MarketLane/Border: FenceRun_NorthPlot, FenceRun_SouthPlot; Patches: HedgeStrip_12/23/45/56; FairPaths: FairArch.Posts, SeedCart.Pony.PonyBody
- Terrain: 4 records in Drop5Stage.TerrainOld
- Workspace.SpawnLocation (template): not present in this place; the spawn is Hub.SpawnLocation, untouched

ROLLBACK:
- Studio: load the chain (d5-22-models, d5-12-terrain, d5-20-lib, d5-21-pieces-a, d5-24-pieces-layout, d5-23-pieces-b, d5-90-install; d4-63 for the inventory) and run D5Install.run("undo", "A"): 25 pieces in 4.5 s, Map 842 -> 827, terrain back to 1,513,198. Proven EQUAL to world/d5-01-baseline.json (round trip 2). The Studio session's globals are cleared, so the chain loads fresh from the repo files, which now carry the fixes.
- Keep ServerStorage.Drop5Stage until Drop 5's pieces are applied: MODE finalize (Map attribute D5Install = final) would retire the installer before A04, A05, A16 and stage B can go in. Do not run it for 4.1.2.
- Repo: nothing committed. Revert = git checkout -- the six modified files and delete the two new JSON files (list below).
- Lighting before this cycle: untouched (ClockTime 16.5, Brightness 2.2, Ambient/OutdoorAmbient as found)

ISSUES:
#1 [HIGH]: Layout gate FAIL on the routes proof (open dressing, final world)
Location: ServerStorage.LayoutProof (RouteCrossings, RouteWalkThrough, SlowestRouteRatio); instances below
Expected: RouteCrossings 0, RouteWalkThrough 0, SlowestRouteRatio <= 1.0   Actual: 12, 4, 1.10. d5-90's line: "LAYOUT GATE: FAIL: RouteCrossings 12 (want 0); RouteWalkThrough 4 (want 0); SlowestRouteRatio 1.10 (want <= 1.0)"
- Crossings (12 events, 10 places, the planned centre line passes a thin or corner part by chord studs): R06 Podium.Step2 (45.0,-27.3) 1.32; R07 Podium.Step2 (45.0,-26.1) 3.75 and BuntingPoleColliders (65.0,-37.7) 2.31; R08 BuntingPoleColliders (65.4,37.5) 1.95; R14 Farmstead.Fence_YardWest (-111.8,-136.1) 0.67; R17 BuntingPoleColliders (65.4,37.5) 1.95, Garden FenceRun_FrontLeft (83.3,58.2) 0.77, FieldFence_EastStubble_S at (110.2,50.2) 1.33, (116.4,49.8) 0.54, (134.3,50.2) 1.42, (142.5,49.8) 0.80; R18 LanternPost_06.Post (-32.5,11.1) 1.01. Baseline had 2 (R06 Border.Bales 2.56, R08 TrailFence_South 5.44).
- Walk-through (4): Hub.GrowerTrolleys.Trolley3.ShowPumpkin (R08, R17), Trolley1.ShowPumpkin (R19), FairPaths.FairArch.Pumpkins (R18): all 4.1.1 display props (cc false; the carts under the pumpkins are non-colliding too). Baseline had 22.
- Ratio: R12 15.4 s vs 14.0 (1.10), R11 12.2 vs 12.0 (1.02), R13 14.2 vs 14.0 (1.02). Baseline was 17.7/15.2/16.7 s (1.26/1.27/1.19). The plan calls its times string-pulled estimates.
Impact: the gate may not be called green; the smooth-path proof is not established for R06, R07, R08, R14, R17, R18.
WHAT-IF (read-only, gate leaf swapped by hand and put back): proving R06 and R07 via the plan's gate front (90,-55) and R17 via the stubble gate front (97,0), as the plan's Path column names them, gives 0 crossings each: R06 144 studs 9.0 s (0.82), R07 220 studs 13.8 s (0.98), R17 353 studs 22.1 s (0.82; r2.5 346, r2 342). The free plan took a shortcut through the Garden entrance along the unseen fence z 50. That leaves 3 events at 3 places (R08 pole (65.4,37.5), R14 Fence_YardWest end, R18 LanternPost_06), inside the reserve of 6.
Fix: architect - rule on (a) via-point routes in d5-76 (about 6 lines, a table of via-points per route; I did not change what the proof asks), (b) exempt or make solid the 4 display props, (c) R11-R13 targets against the measured times; then world-builder places up to 6 guards and re-runs d5-76 (open), d41-36, d5-91. Guards cannot fix a 136-stud thin fence by themselves (the planner steps round a guard and through the fence beside it).

#2 [MEDIUM]: The routes proof is only valid in the open dressing
Location: Workspace.Map.FestivalField.Entrance.Gate (10 x 3.5 x 0.5, Box, ShowWhen FieldNotOpen) and ServerStorage.SeasonParked.GateOpen
Expected: R06 (GuessAnchor) and R07 (Bed 1) at about 9 s and 14 s   Actual in the saved "preopen" state: R06 613 studs 38.3 s (3.48), R07 690 studs 43.1 s (3.08): the radius 3.5 agent cannot pass the shut leaf, goes 552 studs round the East stubble (gate front to GuessAnchor: 552 at r3.5, 49 at r2.5, 47 at r2). With GateOpen shown: 141 and 219 studs.
Impact: d5-90's LAYOUT GATE reads whichever d5-76 ran last. Run d5-76 under D4Install dress("open") and restore "preopen" (d41-36 already does this). The d5-76 header now says so. First preopen run: RouteCrossings 24, RouteWalkThrough 29, ratio 3.483.
Fix: architect - write the open dressing into the gate's spec.

#3 [MEDIUM]: d5-75 FACE read 144 gaps on a closed edge; the PROOF was changed, not the geometry
Location: world/d5-75-layout-reach.luau faceAndCap
Expected: 0   Actual as written: 144 = 12 corners x 4 studs x 3 heights (y 0.5, 2.5, 4.5); all 144 ray origins lie INSIDE the neighbouring run's Box union (North_2 covers x 218..222, z -216..-212; PrizeEast starts at z -212; likewise PloughEast, HillEast, HillSouth, HillWest, GardenCorner, South, StubbleWest, LaneGate, LaneNorth, OrchardNorth, PaddockWest). A ray does not hit the part it starts in. I listed every gap: 0 of 144 start in the open.
Change: a ray whose origin is inside a collidable boundary part counts closed (startsInside), and the count is printed ("144 rays start inside a boundary part"). Result now FaceGaps 0, CapGaps 0. 144 is the figure of a sound edge; any other number is a hole or a changed corner.
Fix: architect - accept or reject the rule (geometry unchanged).

#4 [LOW, resolved]: round trip 1 was not EQUAL: 2 differences
Location: Map/Countryside/Near/FieldTrees/AutumnTreeNew_09/Canopy ([120,8,-210] -> [120,8,-200]) and AutumnTreeNew_03/Canopy ([66,8,172] -> [76,8,172])
Cause: the task order applied A21 and A25 (which move those trees) before A03 (which swaps the canopies), so A03 parked the originals at the moved places and the registry-order undo returned them 10 studs off their trunks. The applied world was right (trunk and canopy aligned at -200 and 76).
Done: parked originals put back to the baseline pivots; d5-24 A21 and A25 now declare after = "A03", so that order cannot be applied. Round trip 2 (one call, 9.0 s, undone about 4.5 s): "ROUND TRIP: EQUAL", 4,257 entries. The inventory records neither CanCollide nor CollisionFidelity.
Fix: world-builder - done. Apply stage A in registry order or by whole stage.

#5 [LOW, resolved in the repo]: d5-90 whole-stage apply preflight blocked A24 on A06
Location: world/d5-90-install.luau applyStage
Actual: "preflight, nothing changed. BLOCKED: A24 ... waits for A06" although A06 comes earlier in the same selection; d5-91 as written would have failed at its apply. Fixed (a dependency earlier in the selection is not blocked). The loaded Studio closure was the old one, so the re-applies ran as two ONLY lists in registry order (identical result).
Fix: world-builder - done.

#6 [LOW]: d41-36 cannot read 0 failures in 4.1.2
Expected: 0   Actual: 2 per dressing (preopen 88 run/42 skipped, open 130, halloween 130): H_FERN>X_Y1 and X_Y1>H_FERN, subject rule at (55.8, 18.5) vs the D20 pumpkin. Identical in the baseline (2 of 130 in each dressing; nearest decor 2.32 baseline, 2.42 now). Known since 4.1; A04 (held) moves Fern to (58,12). d41-36's own table has 130 distinct legs; Content has 132 live legs (the e/t edge marks' legs were proved by d41-169).
Fix: architect - accept as pre-existing, or ship A04's mark move.

#7 [LOW]: d5-73 has nothing to measure in 4.1.2
Actual: 0 points of all 7 classes (all stage B objects); its one FAIL is the planned, unbuilt StandCart footprint (x 114..122, z -87..-81) against leg X_V2b>X_V2c at the unmoved 4.1.1 z -85: stage B plus A05. d5-70 prints PROBLEMS for the 7 marks A04/A05 would move (held). Run both after stage B.
Fix: architect - none now.

#8 [LOW]: SeasonalDecor is 123, not 135 (see TAGGED OBJECTS)
Fix: luau-scripter / GM - the playtester's tag manifest (Test 6) and any SeasonalDecor reader must expect 123.

#9 [LOW]: report 193's Studio-stage notes #5 and #6 not done
#5 (frame time at the summit in a phone viewport; CastShadow off on HillEast/HillSouth first) and #6 (North meadow and South stubble in the A3 captures) need a play session or screen_capture, which the brief forbids; the summit exists only with B05. Nothing changed on the hedges' CastShadow.
Fix: GM - give the capture step to whoever may take captures.

#10 [LOW]: decision 31's "about 845" is 842
Actual: 842 = Boundary 42, Near -46, MorePatches +10, MarketLane +10, Glasshouse -2, Hub +1; A16's +3 boards are held (845 with A16, 883 with stage B).
Fix: none.

#11 [INFO]: the 4.1.1 state stood for 2 min 18 s during round trip 1 (02:28:55 to 02:31:13 UTC) while the baseline routes and legs were measured; the console shows "Partydude896 joined live editing session" (time unknown).

WAITING ON AIDEN:
- { "gate": "studio_ui", "ask": "Alt+P (Publish) in the open Studio session is the only way Drop 4.1.2 reaches the stage or live place (the MCP cannot save or publish); not before the GM has ruled on the layout gate (issue #1); target Thu 22 Oct per decision 31", "since": "2026-10-20" }

RUN DETAIL (the file 194 carries it)
Task 1, loaded the chain, MODE status on live v586: every stage A piece absent except A04, A05, A16 HELD and A24 "WAITS A06"; B06 "WAITS A10"; no piece BLOCKED; A15 "absent cost Hub +1" (its conditional decal row correct); BaseParts Map 827/900; Hub 199/205; Patches 269/270; FairPaths 34/35; Ground 1/1; MorePatches 15/30; MarketLane 7/20; GlasshouseGarden 11/25; FestivalField 55/75; Near 177/230; Middle 42/70; Far 17/30; Boundary 0/45; "stage target (STAGE A minus HELD A04, A05, A16; 25 pieces): Map 842/900 (now 827)"; BOUNDARY 0/20; LAYOUT GATE: NOT RUN; SeasonalDecor 135; models 35 of 35; terrain cells 1513198.
Task 2, finalize41 DRY: 83 FolkMarks, Assets.People 8, Assets.LanternFaces 6, D41Install nil before. The loaded closure's DRY constant could not be flipped, so the real run was a one-off chunk with the same asserts and writes: "finalize41: 83 FolkMarks, Assets.People 8, Assets.LanternFaces 6; Map attribute D41Install = final, _G.D41Install = nil; torsos as found, all true/true". The #64 torso rows are dropped. d5-90 now takes a dry argument for finalize41/finalize.
Task 3, baseline: d5-01-baseline.luau output saved as world/d5-01-baseline-census.json (827 parts, 530 unions, 90 meshparts; spawn Hub.SpawnLocation enabled; tags as above). The round-trip reference is an INVENTORY, which that chunk does not produce, so world/d5-01-baseline.json is the D4Inv snapshot of the same instant: 4,257 entries, 5 pages, terrain 1,513,198. Against d4-1-baseline.json it differs only by 67 FolkMark attachments (Drop 4.1.1).
Task 4, terrain scan (P1 confirmed): HillNorth drafts z 83..93 ground 0.02..0.51 (the 0.51 row is the tenth stud, max at (334,93)), plan as written z 84..94 reaches 1.01 (48 cells above 1.0); HillEast drafts x 435..445 0.02..0.51, plan as written x 434..444 1.01 (54 above 1.0); HillSouth z 216..226 flat 0.02; all six bands flat 0.02. Proof: TerrainOff 0 on 6,358 lattice points.
Task 5, boundary, one call each, status after each (Map count, Boundary parts, D5Temp absent every time): A28 2.8 s Map 832 B 6; A21 1.3 s 833 B 9; A22 1.5 s 835 B 15; A23 1.4 s 843 B 23; A06 0.2 s 842; A24 1.6 s 847 B 29; A25 0.9 s 847 B 33; A26 0.9 s 849 B 37; A27 0.6 s 854 B 42, "BOUNDARY 20/20, caps 20/20, LaneGate standing"; A29 0.0 s 850.
Task 6, fixes and places: A01 826, A02 820, A03 820 (23 swaps, 0.8 s), A07 820, A11 820, A13 820, A14 820, A15 821, A17 821, A18 821, A08 822, A09 832, A10 842 ("stage target ... 842/900 REACHED"), A19 842, A20 842 (4.1 s, 4 terrain records). Intermediate counts pass through 854 (the Near -46 comes later).
Task 7, census (d5-74, STAGE "A1", PASS): Hub 200/205, Patches 269/270, FairPaths 34/35, Ground 1/1, MorePatches 25/30, MarketLane 17/20, GlasshouseGarden 9/25, FestivalField 55/75, Near 131/230, Middle 42/70, Far 17/30, Boundary 42/45, Map 842 of 900 (827 before). d5-73: see issue #7.
Task 8, d5-75 (final world, MODE all, 8.0 s): FACE 13,460 rays, 0 gaps (144 rays start inside a boundary part); CAP 12,150 rays, 0; REACH 188 obstacle parts on an 840 x 480 grid (34 non-Box unions sampled), 209,427 cells inside the edge, 0 OUTSIDE; KEEP-CLEAR 239 collidable parts, 0 taller than 1 stud within 10 of an inner face, terrain 0 of 6,358 lattice points off y 0 +- 0.5 (worst 0.00); SLITS 154 parts, 22 candidate pairs, 0 dead slits. d5-76 (open, final world): table below. Guards placed: none.
LayoutProof now: FaceGaps 0, CapGaps 0, WaysOut 0, ReachCells 209427, KeepClearHits 0, TerrainOff 0, Slits 0, RoutesOk 19, RouteSqueezes 0, RouteCrossings 12, RouteWalkThrough 4, SlowestRouteRatio 1.1, KiteTrail Success, KiteJumps 0, KiteTopTested false, FramesClear "-" (stage B subjects not built; 0 of 53 frame sample rays blocked), RanAt 2026-10-20 22:37:49, RanAtRoutes 22:37:58.
Routes, baseline (stage A undone) -> stage A, open dressing, radius 3.5, from the spawn (seconds, studs) vs target:
R01 2.4/38 -> 2.5/39 (3.0) | R02 2.3/37 -> 2.3/37 (3.0) | R03 2.9/47 -> 2.9/47 (4.0) | R04 4.0/65 -> 4.0/65 (4.5) | R05 6.6/106 -> 6.6/106 (7.5) | R06 8.8/140 -> 8.8/141 (11) | R07 13.7/220 -> 13.7/219 (14) | R08 7.5/121 -> 8.0/128 (9) | R09 10.8/172 -> 10.7/171 (12) | R10 15.0/239 -> 13.8/220 (14) | R11 15.2/243 -> 12.2/195 (12) | R12 17.7/283 -> 15.4/246 (14) | R13 16.7/267 -> 14.2/228 (14) | R14 18.3/293 -> 14.8/238 (15.5) | R15 9.5/152 -> 9.6/154 (12) | R16 7.2/116 -> 7.1/113 (7.5) | R17 to the foot 24.4/390 -> 23.0/368 (27) | R18 24.5/392 -> 24.0/383 (24) | R19 6.6/105 -> 6.6/105 (7) | S1 14.6 -> 14.5, S2 12.7 -> 12.8 (15, radius 2.5) | Kite trail agent (radius 2) gate front -> KiteSign foot: baseline NoPath, stage A Success 240 studs, 0 jumps. R04's Patch 6 gate front plans 2 studs short of itself (navmesh pocket) in both. Baseline ratio 1.266, stage A 1.10. Baseline crossings 2, walk-through 22.
Instrument changes this run (not geometry): d5-75 FACE/CAP origin rule (issue #3); d5-76 EXEMPT gained SpawnPumpkinMark (A15's flat mark, flagged on 19 routes), PumpkinPile_05/_06 (the plan: "stay walk-through"), Apples (the Orchard's plants) and its header names the open dressing; nothing else was exempted.
d41-36 (unchanged file, final world): see issue #6. Also: no CROSSING, BODY, INSIDE, DECOR or ratio failure on any leg in any dressing (worst ratio 1.000, longest 30.0).
d5-91 as three calls: round trip 1 EQUAL? no, 2 differences (issue #4); round trip 2 one call: UNDO 25 pieces (Map 827), snapshot "undone2" 4,257 entries, APPLY 25 pieces (Map 842, terrain 1,513,404), compare "ROUND TRIP: EQUAL". The undone world also measured the baseline numbers above (routes and d41-36) in the same window.
Held pieces: A04, A05, A16 untouched. The loaded switch skips them in every STAGE selection (ONLY lists can still name them).

REPO FILES WRITTEN OR CHANGED (all uncommitted, under C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\games\giant-pumpkin\world\):
- d5-90-install.luau (52,018 bytes): HOLD = A04, A05, A16 (STAGE selections skip them, status label HELD), the "stage target" status line (842), dry argument for finalize41/finalize, preflight dependency fix (issue #5)
- d5-74-part-census.luau (7,244): STAGE "A1" = stage A minus A04, A05, A16 (842), STAGE_A_HELD
- d5-91-roundtrip.luau (2,623): STAGE "A", report 194 note
- d5-75-layout-reach.luau (25,888): startsInside rule (issue #3)
- d5-76-layout-routes.luau (23,948): EXEMPT additions, open-dressing note, crossings print their chord
- d5-24-pieces-layout.luau (29,732): A21 and A25 after = "A03" (issue #4)
- d5-01-baseline.json (400,292, new): the round-trip inventory reference
- d5-01-baseline-census.json (3,903, new): the d5-01-baseline.luau census output
All six Luau files parse (StyLua) and pass Selene except the intended _G warnings. Scratch only (not repo): the page copies and assembled inventories in ...\scratchpad\a194.

READY FOR REVIEW
