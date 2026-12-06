=== WORLD BUILT ===
Cycle: giant-pumpkin v2 drop 3 "room to breathe", stage A (the swap tooling and the core re-layout)
Studio: 03036d08-6b45-4588-920b-ff86d4e10f7a (place "Giant Pumpkin Weigh-Off", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/79-world-builder-drop3-a.md
Task: build stage A of Drop 3 (architecture E.2) in the open Studio place: the swap tooling, the round trip, the core re-layout in the swapped state, the proofs (Test 4 a-j, A3), the captures, then undo and the round trip again.

BUILD TYPE: addition (stage A of a staged re-layout; the place ends in the Drop 2 layout with every Drop 3 piece staged)
LIGHTING: skipped (base Lighting is unchanged: ClockTime 16.5, Brightness 2.2, Ambient #7a6a58, OutdoorAmbient #b49c80. The swap writes only the B7 Atmosphere: Density 0.35, Offset 0.25, Haze 1.8, Glare 0.2; undo restores 0.28, 0.1, 1.2, 0.15)

RESULT AT A GLANCE
- Round trip: EQUAL (exit 0), twice (see ROUND TRIPS). Both runs are against world/d3-drop2-inventory.json, 3,327 instances.
- Swap and Terrain tooling work: apply 0.1 s, undo 0.03 s, Terrain build 0.04-0.19 s. Layout "Drop3" in the applied state, "Drop2" now.
- Built: 65 staged top-level Drop 3 pieces (80 parts) plus the swap-driven moves of 154 Drop 2 pieces. Applied-state static parts 537; Hub 181/185, Patches 269/270, FairPaths 32/35, Ground 1/1 (all at B8's plan).
- Test 4: a PASS, c PASS (needed one change), d PASS, e PASS, f PASS, g PASS, h PASS, i PASS, j PASS; b PASS for the weigh-in cone, NPCs, trolleys, landmarks and the lawn, but its decor clause cannot be met on the green (measured, Issue 3).
- Three findings change later stages: the Terrain surface sits 2 studs above a FillBlock's top (Issue 2), Terrain.Decoration cannot be set from the MCP (Issue 1), and two B2/B3 spec points did not survive measurement (Issues 4, 5).
- Nothing was saved or published. The Studio window was sized and the five StarterGui ScreenGuis were disabled only while capturing (see CAPTURES).

ZONES BUILT:
- Map/Hub: 181 parts, 6 lights (hub lanterns), openings: none, CameraPoint: yes (re-aimed to (-60, 40, -70) looking at (0, 4, 0)). New: GreenFloor, Lawn_1..4, WestYard, StageYard, Signpost (5 parts), Decor.BuntingLine_North/South, SeedStall.StallMat. Moved: stage unit, stall, Records Board, People, trolleys, decor, LeafSource, SpawnLocation.
- Map/Patches: 269 parts, 12 lights (2 lanterns per gate), openings: six gates, 12 wide between the post faces and clear to y 15, CameraPoint: yes (new position (0, 120, 160) looking at (0, 2, -20), my choice, B2/B4 give none). New: per patch GatePosts, GateLintel, FenceRun_Back/_Left/_Right/_FrontLeft/_FrontRight (42), plus HedgeStrip_12/_23/_45/_56. Re-placed: ArrivalPoint, SpawnCameraMark, HostMark, OwnerSign, RibbonRail, both gate lanterns, the price signs and stakes of slots 2-5.
- Map/FairPaths: 32 parts, 0 lights, openings: FairArch 16 x 12 (the road), CameraPoint: yes ((-150, 30, 60) looking at (-100, 2, 15)). New: NorthWalk, SouthWalk, FestivalPath, GlasshousePath, FairArch (7 parts), CartRoute (8 marks, RouteIndex 1-8). Moved: SeedCart (at Waypoint01, facing Waypoint02), LeafSourceWest/East (resized to 120 x 0.5 x 12).
- Map/Ground: 1 part, 0 lights, openings: none, CameraPoint: yes (unchanged); Grass is parked.
- Map/Countryside/Near: 54 parts (the 24 AutumnTrees x 2 parts and 6 PumpkinPiles moved from Perimeter by the swap), 0 lights, no CameraPoint yet (stage B). The folders Countryside and Near are created by the swap and carry D3 = true.
- Map/Perimeter: parked (its CameraPoint with it).

TAGGED OBJECTS:
- Patch: 6 (PatchIndex 1-6), PatchSlot: 30 (PatchIndex, SlotIndex), FreePatchDecor: 6 (PatchIndex), GrowerPumpkin: 3 (GrowerIndex 1-3), FairNpc: 6 (Home: Stage, Stall, GrowerRow x3, Board; GrowerIndex on 3)
- SeasonalDecor: 76 in the applied state (Hub 15 = 6 lanterns + 4 hay + scarecrow + 2 corn + 2 bunting; Patches 30; Countryside.Near 30; FairArch 1). The playtester's number after stage A is 76; stage B adds its own.
- CameraPoint: 4 (Ground, FairPaths, Hub, Patches; attributes ZoneName, FieldOfView, LookAt present on all). Perimeter's is parked with its tag stripped. 9 after stage B.
- CountryMover: 0 (stage B)
- Tag census: no tag on anything under ServerStorage, in the applied state and now. The staged pieces keep their tags in a string attribute SwapTags (3 carriers: FairArch, BuntingLine_North, BuntingLine_South).

ASSETS INSERTED:
- None. No generate_* or insert_asset. FairArch (all 7 parts) and the Signpost Post come from the concept models through VoxelBuilder union mode (world/d3-20-lib.luau carries the module unchanged except its comments). The gate posts, lintels, fence runs, hedges, mat and bunting are fused with the same union settings (UsePartColor false, RenderFidelity Precise).

VERIFICATION:
- Unanchored parts: 0 (the six NPC rigs' welded limbs are excluded), default-named instances: 0 among the 164 instances of the Drop 3 pieces. The 130 class-named instances left are Drop 2's SurfaceGui modifiers and the existing Hub.SpawnLocation.
- Decorative or thin parts with CanCollide=true: 0
- Untagged slabs with CanCollide=false: 11, none a floor or wall: Lawn_1..4 (my overlays, CanCollide false by design, as v1's PlazaBorder), FairArch.SignFrame and Hub.SeedStall.StallMat (decoration), and Drop 2's SeedCart.Canopy, ScaleDisplay, ScaleTower.TowerLegs/TowerFrame, Podium.Beam.
- Interactive objects inside solid geometry: 0
- Sealed openings: 0 (a character walked 32 studs through a gate opening and into the arch; the paths of Test 4 d pass every gate)
- Tag counts match the tags table: yes (stage A rows above; CameraPoint 4 of 9, CountryMover 0 of 15 until stage B)
- Console errors or warnings after build: 0 from game scripts (a play session ran: PlayerData reported "mode Memory (in-memory store, Studio only; nothing persists)"). The only warning was my own test chunk waiting for a PlayerModule that this game does not have.
- Screenshot: taken, five real Studio captures, one 844x390 per proof (see CAPTURES). The viewport on this 1024x768 screen is only 296x533, so they are taken with the camera rolled 90 degrees at FieldOfView 113.1 and upscaled 1.58x: real renders at about 0.63x of the phone's pixel density, not drawings.
- Other checks: no new overlap between the fences, hedges, posts, arch, signpost and any existing visible part (precise geometry, 0 of 46 unions after the decor nudge, Issue 8). The stage holds 80 BaseParts, no script, prompt or ClickDetector.

TOTAL PART COUNT: 537 / 880 (static BaseParts under Workspace.Map in the applied state; B8 plan 756, hard limit 1,200)
Per folder against B8's caps (applied state):
| Folder | Built | B8 plan | Cap |
| Hub | 181 | 181 | 185 |
| Patches | 269 | 269 | 270 |
| FairPaths | 32 | 32 | 35 |
| Ground | 1 | 1 | 1 |
| Perimeter | 0 (parked) | 0 | 0 |
| Countryside.Near | 54 (stage B adds the hero set) | 173 | 230 |
| Middle, Far, MorePatches, MarketLane, FestivalField, GlasshouseGarden | not built (stage B) | 42, 17, 16, 6, 9, 10 | 70, 30, 16, 8, 12, 12 |
In the Drop 2 layout the place now holds 484 parts under Map (as v173) and 80 staged in ServerStorage.Drop3Stage.New (ServerStorage does not replicate).
SPAWN: Map/Hub/SpawnLocation at (0, 1.5, 0), yaw -90 (LookVector +X, toward the stage). It is the only SpawnLocation in the place (there is no template spawn), enabled, Neutral. In play the avatar was placed at Patch1's ArrivalPoint (-44, 4.6, -72) by GardenService, PatchIndex 1, as before.

ROUND TRIPS (task step 2 and step 5)
- Tooling: world/d3-90-swap.luau (MODE status | apply | undo | finalize; STEP 0 runs every step in one call) and world/d3-12-terrain.luau (MODE build | clear; registers _G.D3Terrain). Order of apply: 1 record D2Pivot/D2Size/D2A_* where absent, 2 rigid moves, 3 park and place, 4 install the stage, 5 trees and piles into Countryside.Near, 6 Terrain, 7 Atmosphere and Layout "Drop3". Undo reverses it and strips every bookkeeping attribute.
- Round trip before building anything (apply then undo, inventory pages 1-4 through tools/d3-inventory.mjs): the first two runs were not EQUAL and each taught a fix.
  - Run 1: 6 differences, the six Gate Models' pivots (-40.391, 6.25, -36.904) -> (-40.391, 6.75, -36.609). A Model nobody gave a pivot has an implicit one (its bounding-box centre), and the first PivotTo on an ancestor freezes it where it is. The park had removed GateArch from the Gate first, so the frozen centre was wrong. Fix: the rigid moves now come before the park (D's order was park first), and the six WorldPivots were set back to the baseline values.
  - Run 2: 12 differences, the parked GateArch and FenceRun of each patch came back at their rigid-moved poses. Fix: the pose of every parked piece is recorded and restored when it returns.
  - Run 3: ROUND TRIP: EQUAL (exit 0). 3,327 entries; layout Drop2; the stage empty (nothing built yet).
- With the stage full: after my first full session, ROUND TRIP: EQUAL (3,327; stage 65 pieces, 80 parts).
- FINAL, after all building, the proofs, the play session and the last tool changes (undo 0.03 s, 154 pieces restored with worst pivot error 0.0000 studs, 21 parked pieces back, Terrain 1,261,568 cells -> 0, Drop 2 water and colours restored, Atmosphere 0.28/0.1/1.2/0.15): ROUND TRIP: EQUAL (exit 0). Layout "Drop2", Drop3Stage.New holds all 65 top-level D3 pieces (80 parts), Drop2Parked is empty, no tag on anything under ServerStorage (Test 4 j), Workspace holds only Map, Terrain, Camera.
- Invariant the tools keep: while Layout is "Drop2" no instance under Map carries D2Pivot, D2Size, D2A_*, D2Parent, D3Moved, D3, SwapTags, ParkedFrom or ParkedTags, so the inventory compares EQUAL.

TEST 4 RESULTS (applied state; the chunks are world/d3-41 to d3-47)
- a Landmarks. Centre bearings of SeedStall, the stage unit (WeighStage + Podium) and RecordsBoard from the spawn and the six gate fronts (eye y 6.5): pairwise 11.1 degrees or more (worst: stall-board from Patch4's gate front). FairArch to SeedStall from every gate front: 13.8 degrees or more (worst Patch3). From the spawn the arch sits behind the stall: azimuth 172.6-178.9 inside the stall's 168.4-191.6, top elevation 3.58 degrees under the stall's 8.14. PASS.
- b Keep-clear (core zones). Zone 1, the weigh-in cone (from WeighCameraMark, +X, +-35 degrees, 300 studs): 62 visible parts above 8 studs checked outside the stage unit and the growers' row, 0 in the cone. PASS. Zone 3: nearest NPC 5.59 studs from any of the 43 PathfindingService routes (Host; Keeper 6.28, Fairgoer4 5.98, Fairgoer1-3 15.10, 19.51, 23.93), nearest trolley 14.51 (Trolley1; 18.93, 23.34), nearest landmark 6.99 from the gate lines to the other landmark (Records Board vs Patch1 gate front -> stage), all against the 4 and 6 required. PASS. Zone 3's decor clause FAILS and cannot be met: 26 of 68 things are within 4 studs (hay x4 at 0.00, hub lanterns 0.00-3.53, bunting poles at x +-22 1.98-2.76, the Signpost post 3.32 and boards 1.07-3.57, seven gate lanterns 0.00-3.01). A clearance map of the green and walks (x -66..66, z -48..48, 2 x 3 stud grid) puts every point between x -46 and +44 within 4 studs of at least one of the 43 routes (Issue 3). Zone 4: smallest gap between landmark footprints 37.6 studs (stall-board) against 20; the lawn (x, z within 22) holds nothing over 3.5 studs but the Signpost. PASS. Zone 6 (partly): the four road-copse trees are 13-21 studs from the road centre line (9 needed). Zones 2 and 5 (arrival views, districts) have nothing in them yet; stage B proves them.
- c Arrivals. All six, SpawnCameraMark projected into 844x390 at vertical FOV 70: plot 1's soil centre at (0.421, 0.501) for Patches 1-3 (needs x 0.30-0.47) and (0.579, 0.501) for 4-6 (0.53-0.70; y 0.40-0.62; its top face (0.421/0.579, 0.490)). Rays to the soil centre, the PromptAnchor and the HostMark (feet, mid body, head) clear. The gate opening's centre at (0.547, 0.331) / (0.453, 0.331), in frame. Nearest post 35.5 studs from the camera (8 needed). PASS 6 of 6, after moving slot 2's price sign (Issue 7): B3's position blocked the HostMark ray with 0.00 studs of clearance in all six patches. Captures of Patch1 and Patch4 below.
- d Trail. PathfindingService with the Trail's agent (radius 2, height 5, AgentCanJump false): Success on all 36 routes (every ArrivalPoint and gate front to CustomerMark, the steps' foot (35, 1, 0) and ViewMark) and all 6 spawn-to-gate routes. Gate-front lengths against A6: Patch1 48.2/90.9/88.6 (A6 46/91/85), Patch2 57.0/57.0/45.2 (57/57/47), Patch3 90.9/45.9/26.9 (91/46/27), Patch4 45.9/90.9/103.3 (46/91/103), Patch5 57.0/57.0/73.9 (57/57/71), Patch6 90.9/45.9/65.7 (91/46/65), as stall/stage/ViewMark. Worst ratio to the straight line 1.051 (limit 1.10). Spawn to the gate fronts 62.9/45.0/63.0/62.9/45.0/63.0, stall to stage 70.0. The routes from the ArrivalPoints are longer only by the detour through the gate. PASS.
- e Cart. The route is 8 marks, 300.96 studs (301 +- 2). The swept cart and pony (the SeedCart's own extents 5 wide, 11 ahead, 4 behind, from 0.4 above the ground to its canopy at 5): 618 samples at 0.5-stud steps with both headings at each vertex, 0 overlaps with anything but floors and Terrain (collision geometry, GetPartsInPart). At CartStop (-46, 1, 15) heading +X: nose (-35, 15) is 15.0 from CustomerMark (10 needed), the body (z 12.5-17.5) is 4.5 from the stall (1 needed). PASS. A first sweep with bounding boxes reported the arch's Posts and Pumpkins: a union of two bodies answers a box query with one box across the opening (Issue 6 note, and CanQuery false on the arch's separated decor, below).
- f No climbing (#23). In a play session, a character pushed for 2 s into each patch's FenceRun_Left and FenceRun_Right (12 pushes), the front runs (2), a hedge strip (4), the gate posts (2) and the arch post (1), plus one walk through a gate opening (22 pushes): states seen in every push Running only, Climbing never reported. Every FenceRun_* (30) and HedgeStrip (4) is a UnionOperation with CollisionFidelity Box, CanCollide true, anchored. The play session was stopped; get_studio_state reads Edit. PASS. Notes: the HedgeStrip_12 push was blocked by the Records Board standing at its end; the other three hedges let the character walk up their 3-stud-high open ends and along the top for 32 studs (Issue 9).
- g Weigh-in rays (rewritten in the display's local frame, world/d3-44, replaces v2-26). From D-12 (13.0, 14.2, 0), D-4 (19, 14, 0) and D-4b (17, 14.1, 0) to the platform top, the display centre and its four front-face corners: subjects Podium, trolleys, Host, growers, Signpost, lanterns, bunting and every other visible part within 400 studs inside the cone (92, 90, 90 parts): closest approach 3.13, 3.14, 3.14 studs (Podium.Beam, ray to the bottom-right corner), margin 2. PASS.
- h Gate (#21). Posts' inner faces 12.00 apart; lintel underside 15.00 = aisle top 1 + 14; GateLintel CanCollide, CanQuery and CanTouch all false; OwnerSign bottom 16.00; RibbonRail lowest 18.00; bunting pennant tips 15.0 = walk top + 14. All six gates. PASS.
- i Sun. Lighting:GetSunDirection() = (-0.905, 0.375, 0.199) at ClockTime 16.5; X < 0. PASS.
- j State. Layout "Drop3" while applied and "Drop2" now; CollectionService tags under ServerStorage 0 in both states. PASS.
- A3 (the shot). The 844x390 weigh-in capture with a 12-stud pumpkin template (ReplicatedStorage.Assets.PumpkinPreview, ScaleTo 12/7, on ScalePlatform) shows the whole display unobstructed (x 372-472 px), the podium at left (Step1 centre x 270) and the growers at right. The windmill is stage B. The growers overlap (Issue 5).
- A6 walk times. Gate front to stall within 5.7 s, to stage within 5.7 s, spawn to the farthest gate 3.9 s, stall to stage 4.4 s, at 16 studs/s.

CAPTURES (T-Interactive/games/giant-pumpkin/reports/v2/79-world-a-captures/, absolute root C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment)
- arrival-patch1-from-SpawnCameraMark-844x390.png and arrival-patch4-from-SpawnCameraMark-844x390.png (B7's arrival proofs; the gate frames the green, signs 3-5 crowd the lower corners, Issue 4)
- green-from-spawn-looking-east-844x390.png (spawn eye y 6.5, the stage ahead, the Signpost at right, bunting poles at both edges)
- weigh-in-D-12-12stud-pumpkin-844x390.png (A3)
- gate-opening-from-inside-patch1-844x390.png (#21: 14 studs inside the gate, eye 6.5; the lintel is above the view, the opening frames the walk and the green)
- raw-<same names>.jpg: the saved screen_capture files, 296x533, before rotating and cropping with tools/d3-phone-crop.py.
- How they were taken: front.ps1 first; the Studio window sized to the screen's limit (1044x788) with a window-management-only PowerShell call (no key or click), restored to maximized at the end; the five StarterGui ScreenGuis (HudGui, ActionGui, MomentGui, StallGui, SatchelGui, all Enabled true) set Enabled false only while capturing and restored to true (checked); camera rolled 90 degrees at FieldOfView 113.1; screen_capture of the current viewport (timed out twice until the window was fronted; one retry worked); then the script. No capture was a drawing.
- The captures use the LeafyGrass base (Issue 1); an earlier set with the Grass base showed tall blades through every floor, bed and sign base.

DECISIONS where the architecture was silent or could not hold (each reversible, each in the tools)
1. Terrain base is LeafyGrass tinted #7da34a, not Grass (Issue 1). One constant, BASE, in d3-12-terrain.luau.
2. Terrain heights: every FillBlock is topped 2 studs below the surface it should make (Issue 2). The base block is y -20..-2; cells 1,261,568.
3. GatePosts, FairArch.Posts: CollisionFidelity PreciseConvexDecomposition, not Box (Issue 6).
4. Slot 2's price sign at (-9 * s1, 12) instead of (-7 * s1, 12) (Issue 7); the corn stalks and hay bale of each patch 0.75 toward the gate (Issue 8).
5. The rigid moves run before the park (round trip 1 above); the trees and piles reparent into Countryside.Near after the install (the folder must exist first).
6. Patches CameraPoint (0, 120, 160) looking at (0, 2, -20), FOV 70, my choice.
7. CanQuery false on FairArch.Pumpkins/Lanterns/Bunting and on BuntingLine_North/South: they are pure decor made of separate bodies, and a Box union answers a ray or a box query with one bounding box (a 22-stud wall across the arch, a 133-stud wall across the green's edge). Posts, SignFrame, Beam and SignBoard stay queryable.
8. #27: the saved sample text is blanked on ScaleDisplay.DisplayGui (NameLabel "PumpkinPal", KindLabel "Golden Lumina", WeightLabel "1,980 lbs") and BoardGui Row1 "1. PumpkinPal: 3,120 lbs Golden Lumina", Row2 "2. HayRide42: 1,980 lbs Atlantic Giant". Row3 and Assets.Ui.ScaleCount and the HUD labels are the designer's. This is a permanent edit that undo does not revert; boot and clone overwrite all of it, so a Drop 2 hotfix is unaffected. Restore text is in ROLLBACK.
9. Decor that moved (hay x4, hub lanterns x6, scarecrow, corn x2) keeps its y and rotation; the scarecrow turns to yaw 0; Fairgoer4 faces the Records Board (look (-0.80, 0, -0.60)).

NAMES FOR THE SCRIPTER, THE EXPERIENCE-DESIGNER AND STAGE B
- Arch: Workspace.Map.FairPaths.FairArch (Model; Posts, Beam, SignFrame, SignBoard, Bunting, Lanterns, Pumpkins). SignBoard is a Part 14 x 3 x 1 whose Front face (-Z) looks world west along the road: add SignGui.TitleLabel there; StageService writes Text.ArchTitle to Map.FairPaths.FairArch.SignBoard.SignGui.TitleLabel.
- Signpost: Workspace.Map.Hub.Signpost (Model; Post union; Board_Stall, Board_Stage, Board_Patches, Board_Records, Parts 3.6 x 1.4 x 0.4 whose long axis points at the target: Stall (-0.99, 0, -0.12), Stage (0.96, 0, -0.29), Patches (-0.36, 0, 0.93), Records (-0.58, 0, -0.81); put FrontGui on Face Front and BackGui on Face Back with a Picture and a WordLabel). Board_Patches points at the nearest gate front (Patch5's).
- Records: Workspace.Map.Hub.RecordsBoard.BoardFace.BoardGui.SubLabel (TextLabel, Text "", position (0.1806, 0.236), size (0.639, 0.045), GothamBold 26, ZIndex 8; the band between the title and Row1 is only 0.047 of the canvas tall, so the designer will need to re-lay it out).
- Plates: Hub.Podium.Plate1 and Plate2 5 x 2.5 x 0.2 (centre y 2.5), Plate3 5 x 1.9 x 0.2 (centre y 2.0), 0.2 proud of the steps' front faces and inside them (checked). PlateGui re-layout and GrowerMark are the designer's.
- Gate: Workspace.Map.Patches.PatchN.Gate.GatePosts, GateLintel, and Patches.PatchN.FenceRun_Back/_Left/_Right/_FrontLeft/_FrontRight, Patches.HedgeStrip_12/_23/_45/_56. Patch frame: origin at the gate centre on the ground, -Z out through the gate, +X right when looking out, z_b into the patch, s1 = -1 for Patches 1-3 (plot 1 on the left), +1 for 4-6.
- Route: Workspace.Map.FairPaths.CartRoute.Waypoint01..07 and CartStop with number attribute RouteIndex 1-8 at (-344, 0, 38), (-320, 0, 40), (-280, 0, 34), (-240, 0, 22), (-200, 0, 15), (-70, 0, 15), (-62, 1, 15), (-46, 1, 15). SeedCart sits at Waypoint01.
- Mat: Workspace.Map.Hub.SeedStall.StallMat (union, 9 x 0.2 x 12 at (-32.5, 1.1, 0), CanCollide and CanQuery false). Bunting: Workspace.Map.Hub.Decor.BuntingLine_North/South (union 133 x 16.5 x 1; FairLife's sway axis is the longest, X, which is the rope).
- Layout attribute: Workspace.Map attribute Layout "Drop2" | "Swapping" | "Drop3". Marks that moved: WeighCameraMark (19, 14, 0) looking +X, ViewMark (37, 1.1, -19), PodiumMark (42.5, 1.1, -12), CustomerMark (-35, 1.1, 0), ScalePlatform (46, 3.5, 0), ScaleDisplay (52.5, 20, 0), Host root (42.3, 6.19, 8), Keeper root (-41.5, 4.19, 0), Fairgoer1-3 (54, 58.5, 63; z 18) facing -X, Trolley1-3 at z 21, Fairgoer4 (-14, -40). The swap writes Home "GrowerRow" on Fairgoer1-3 and "Board" on Fairgoer4.
- For the designer's additions (swap safety): a new piece made while the world is applied needs the attribute D3 = true at birth. That includes a GUI instance added to a Drop 2 piece, such as PlateGui.GrowerMark or anything under BoardGui: staged and installed by that mark exactly as SubLabel is. A SurfaceGui on a Drop 3 piece (arch, signpost) needs nothing: it rides with the piece. Property edits to a Drop 2 piece (text, colour, size) are not reverted by undo, and a child added to a Drop 2 piece without D3 appears as an extra in the round trip.
- For stage B: Countryside and Countryside.Near already exist after apply (created by the swap, D3 = true), the Terrain base and colours are in d3-12-terrain.luau (the surface rule above), Perimeter is parked, and the swap's tree and pile slots are TREE_SLOTS and PILE_SLOTS in d3-90-swap.luau.

HOW TO RUN (a fresh Studio session; _G caches die with Studio)
1. Paste world/d3-12-terrain.luau with MODE "clear" (registers _G.D3Terrain), then world/d3-90-swap.luau with MODE "status" (registers _G.D3Swap and prints the state; it must say Layout Drop2 and tag census 0). Then execute_luau `return _G.D3Swap.run("apply", 0)`; later `return _G.D3Swap.run("undo", 0)`. world/d3-20-lib.luau registers _G.VoxelBuilder and _G.D3B for build chunks. Every chunk asserts GameId and PlaceId.
2. To check the round trip: run d3-01-inventory.luau PAGE 1..4 (each result is padded so it lands in a saved file), `node T-Interactive/games/giant-pumpkin/tools/d3-inventory.mjs assemble <out.json> <files...>`, then `compare world/d3-drop2-inventory.json <out.json>`.
3. A raycast right after a Terrain edit reads the old terrain: wait about 1 s. The Studio viewport on this machine is 296x533; world captures use the rolled-camera method and tools/d3-phone-crop.py (py -3, Pillow).

FILES (all new, uncommitted, under T-Interactive/games/giant-pumpkin/)
- world/d3-90-swap.luau, world/d3-12-terrain.luau, world/d3-20-lib.luau
- world/d3-30-floors.luau, d3-31-patches.luau, d3-32-arch-route.luau, d3-33-signpost-bunting.luau (the build chunks)
- world/d3-40-verify-structure.luau, d3-41-proof-a-h-i.luau, d3-42-proof-c-arrivals.luau, d3-43-proof-d-trail.luau, d3-44-proof-g-rays.luau, d3-45-proof-e-cart.luau, d3-46-proof-b-keepclear.luau, d3-47-proof-f-climb.luau
- tools/d3-phone-crop.py
- reports/v2/79-world-a-captures/ (5 PNGs of 844x390 and 5 raw JPGs)

REMOVED: None (the old-only pieces are parked in ServerStorage.Drop2Parked while applied and come back at undo; Workspace.D3Temp, my empty build scratch folder, was destroyed; the Studio camera was put back to its starting pose at FOV 70)

ROLLBACK:
- The place is in the Drop 2 layout, Layout "Drop2": nothing under Workspace.Map needs undoing. To remove all trace: destroy ServerStorage.Drop3Stage (65 staged pieces, 80 parts) and ServerStorage.Drop2Parked (empty). If a session ever ends applied or "Swapping", run `_G.D3Swap.run("undo", 0)` first.
- Permanent edits to restore if wanted: ScaleDisplay.DisplayGui NameLabel.Text "PumpkinPal", KindLabel.Text "Golden Lumina", WeightLabel.Text "1,980 lbs"; BoardGui Row1.Text "1. PumpkinPal: 3,120 lbs Golden Lumina", Row2.Text "2. HayRide42: 1,980 lbs Atlantic Giant". The six Patches.PatchN.Gate Models now carry an explicit WorldPivot (the same values as the baseline: (+-40.391, 6.25, -36.904 / 3.096 / 43.096)); an engine side effect of the first PivotTo, harmless, and the inventory is equal.
- Lighting before this cycle and after: ClockTime 16.5, Brightness 2.2, Ambient #7a6a58, OutdoorAmbient #b49c80, Atmosphere Density 0.28, Offset 0.1, Haze 1.2, Glare 0.15 (unchanged). Terrain: 0 cells, water WaterColor #0c545c, WaveSize 0.15, WaveSpeed 10, Reflectance 1, Transparency 0.3 and the five material colours back to their Drop 2 values.

ISSUES:
#1 [MEDIUM]: Terrain.Decoration cannot be set from the MCP, so B1's Grass base draws blades; the base is LeafyGrass for now
Location: Workspace.Terrain (Decoration, GrassLength), world/d3-12-terrain.luau BASE
Expected: B1 step 2 sets Terrain.Decoration = false. Actual: the property is not a member of Terrain at the MCP's security level (read and write both error: "Decoration is not a valid member of Terrain"; GrassLength likewise), so its value is unknown. Switched on, Grass cells draw 3D blades up to about 3 studs tall that stand through the 1-stud floors, plot beds, signs and fences (captures 2026-10-14). LeafyGrass, Ground, Mud and Sand cells draw none (a LeafyGrass fill beside Grass shows the blades stop at its edge).
Impact: with a Grass base the green, the patches and the arrival view are unreadable, and Grass is costly on phones. With the LeafyGrass base (tinted with B1's Grass colour #7da34a) nothing draws blades, but B1's mown plots (LeafyGrass #6f9a42), hills (Grass with LeafyGrass caps) and pasture (Grass) lose their intended contrast, and any Grass cell stage B adds will have blades until the property is cleared.
Fix: architect — decide the stage B materials (keep LeafyGrass as the base and give the mown plots another shade, or ask for the toggle). Aiden (studio_ui) — a human unchecks Properties > Terrain > Decoration; then set BASE to Enum.Material.Grass in d3-12 and rebuild if Grass is wanted.
#2 [MEDIUM]: B1's FillBlock heights are 2 studs low
Location: architecture-v2-drop3.md B1 steps 1-8 (the base block, the road, the plots, the pond, the hills)
Expected: Terrain's top surface at y 0 from FillBlock(CFrame.new(0, -8, 0), Vector3.new(2048, 16, 2048)). Actual: a FillBlock makes a surface 2 studs above its top (measured by raycast after a 2 s wait: tops -4, 0, 4 give surfaces -2, 2, 6; the cell grid has boundaries at multiples of 4 and the top cell takes occupancy (top - cellBottom) / 4; a top of -2 gives 0.016). With B1's numbers the surface is at y 2 and buries every 1-stud floor.
Impact: stage B built to the letter of B1 puts roads, plots, pond and hills 2 studs high (the Farmstead, the road and the hills would stand 2 studs too low or float).
Fix: architect — amend B1: base block y -20..-2 (size 18, centre -11, cells 1,261,568); every other top and depth moves down 2. Stage B follows this rule (written in d3-12-terrain.luau).
#3 [MEDIUM]: B5 zone 3's decor clause (decor 4 studs or more from every trail route) cannot be met on the green
Location: Workspace.Map.Hub.Decor (HayBaleStack_01-04, LanternPost_01-06, BuntingLine poles), Hub.Signpost, Patches.PatchN.Decor.LanternPost_01/02; architecture B5 zone 3
Expected: every NPC, trolley and decor piece taller than 1 stud 4 studs or more from every trail route. Actual: NPCs 5.59+, trolleys 14.51+ and landmarks 6.99+ pass. The routes (6 gate fronts and 6 ArrivalPoints to 3 targets, the spawn to 6 gates, stall to stage: 43 PathfindingService routes) cover the whole green and both walks: every grid point from x -46 to +44 is within 4 studs of one. 26 of 68 decor things are within 4: hay x4 0.00 (B2's positions (+-6, +-15) lie on the Patch3/4 arrival-to-stall/stage/podium lines), lanterns (+-35, +-35) 0.00 (on the spawn-to-gate diagonals), (-33, +-11) 1.65 and 3.53, bunting poles at x +-22 1.98-2.76, Signpost post 3.32 and boards 1.07-3.57, seven gate lanterns 0.00-3.01.
Impact: the Trail's dots run through the lawn benches, lanterns and signpost boards (all CanCollide false, so pathfinding ignores them). The placements are B2's and B3's own, so no builder move can pass the clause.
Fix: architect — restate the clause for NPCs, trolleys and landmarks (which pass) and for decor either allow non-colliding decor under the trail or name a decor-free route set; or make the benches and lantern posts CanCollide true so the Trail bends round them. The clearance map is reproducible with d3-46.
#4 [MEDIUM]: A1's "the only sign in view is the next plot's" does not hold from the arrival camera
Location: Workspace.Map.Patches.PatchN.Slot3/Slot4/Slot5.PriceSign; architecture A1, B3 sign table
Expected: only the next plot's sign in view. Actual: from SpawnCameraMark the slot 3 sign (local (8 * s1, 29)) is 13.7 studs from the camera and covers up to 10.7% of the 844x390 frame, the slot 4 sign (-8 * s1, 29) 10.4 studs and up to 7.1%, the slot 5 sign (7 * s1, 36) 11.0 studs with one corner behind the camera plane; the next plot's (slot 2) sign is 25.3 studs away and covers 2.0%.
Impact: the first frame of every session is crowded in its lower corners by three price signs while plot 1 and the gate are the intended subjects (see both arrival captures).
Fix: architect — re-place the slot 3-5 signs (for example on the far side of their beds, or beyond the camera's cone) and re-run Test 4 c; the numbers come from d3-42 plus a projection of the sign boxes.
#5 [MEDIUM]: the growers' row lies along the weigh-in camera's line of sight
Location: Workspace.Map.Hub.People.Fairgoer1-3 and GrowerTrolleys (B2 rows (54, 18), (58.5, 18), (63, 18) and trolleys at z 21); architecture A3
Expected: the growers at the right of the weigh-in shot as a row. Actual: from D-12 their bearings are 23.7, 21.6 and 19.8 degrees, their heads at x 544, 532, 522 px (11-12 px apart, 27-33 px tall, about 13 px wide) and the carts at 563, 549, 538 px: they stack into one figure and one cart (the capture shows one).
Impact: "the growers at right" reads as one person; the fair's own growers are the point of #44.
Fix: architect (and the experience-designer) — spread the row across the view instead of along it, for example x 58 for all three at z 14, 20, 26 (screen x about 509, 546, 583, 37 px apart; each still 15 studs or more from every trail route) with the carts 3 studs behind each; I did not move them because B2 fixes the coordinates.
#6 [LOW]: B3's CollisionFidelity Box on GatePosts (and Box on the arch's Posts) would seal the openings
Location: Patches.PatchN.Gate.GatePosts (UnionOperation, two posts 12 apart), FairPaths.FairArch.Posts (two posts 16 apart)
Expected: Box. Actual: Box on a union of two separated posts is the bounding box of both, a solid slab across the 12 and 16 stud openings. Built PreciseConvexDecomposition (two boxes), CanCollide true; verified by walking through all six gates and the arch in play, by a push into each post (blocked, never Climbing), and by the cart sweep.
Impact: none now; the Box words in B3 and B2 must not be copied for any other union of separated parts (hedge and fence runs are one body each and stay Box).
Fix: architect — amend B2 and B3 and Test 4 f's "Every FenceRun_* is Box" (still true).
#7 [LOW]: B3's slot 2 price sign position blocks the host from the arrival camera
Location: Workspace.Map.Patches.PatchN.Slot2.PriceSign and PriceSignStakes; architecture B3 (-7 * s1, 12)
Expected: Test 4 c rays to the HostMark clear. Actual: the sign's box sat on the ray with 0.00 studs of clearance in all six patches. Placed at (-9 * s1, 12): clearance 1.43 to the HostMark, 1.96 to the head, 5.7 studs from its PromptAnchor, still facing the ArrivalPoint.
Impact: none now. The B3 row needs the new number.
Fix: architect — update B3.
#8 [LOW]: the back fence cut the decor
Location: Patches.PatchN.Decor.CornStalks_01/02 and HayBaleStack, FenceRun_Back
Expected: no intersection. Actual: B3's FenceRun_Back (z_b 49-50) overlapped those three pieces of every patch by up to 0.5 studs (18 overlaps by precise geometry). Moved 0.75 toward the gate along the patch frame; 0 overlaps of the 46 new unions with any existing visible part now.
Impact: none now.
Fix: architect — note it in B3.
#9 [LOW]: a hedge strip's open end can be walked onto
Location: Workspace.Map.Patches.HedgeStrip_23, _45, _56 (the open end faces the walk; the end of _12 is covered by the Records Board)
Expected: a 3-stud-high solid between patches. Actual: a character walking into the end stepped up onto the top (3 studs high) and walked 32 studs along it with only the Running state.
Impact: a shortcut along the hedges and a way onto the fences' side; no other effect (fences are 4.25 and jumpable anyway).
Fix: architect — accept, or specify an end cap or a height (5 studs or more stops the step-up).
#10 [LOW]: the Studio viewport on this machine caps world captures
Location: tools/d3-phone-crop.py; this machine's 1024x768 screen (viewport 296x533 at most)
Expected: 844x390 native captures. Actual: rolled 90-degree captures at about 0.63x density, upscaled.
Impact: the experience-designer's judgement of plate text and sign words from these frames (#44) is limited; use the play-mode device view for text sizes.
Fix: experience-designer / Game Master — take text-size judgements from play-mode frames; the composition judgements are fine from these.
(Notes for the GM, not defects: the swap's apply order differs from D.3 (moves before the park) for a reason found in round trip 1; adding children to a Drop 2 piece without D3 breaks the round trip; the six Gate Models carry explicit pivots now.)

WAITING ON AIDEN:
- { "gate": "studio_ui", "ask": "Uncheck Properties > Terrain > Decoration in the Giant Pumpkin Weigh-Off Studio session (the MCP cannot read or write it). Not blocking stage A: the base layer is LeafyGrass, which draws no grass blades. It matters before stage B uses Grass cells (hills, pasture) and before release: with it on, every Grass cell draws 3D blades up to 3 studs tall through floors and beds, and costs phones. After it is off the base can go back to Grass by changing BASE in world/d3-12-terrain.luau.", "since": "2026-10-14" }

READY FOR REVIEW