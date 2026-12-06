<!-- Drop 2 build step 3b (2026-10-12): world-builder (C1 podium, C2 growers and trolleys, C3 gate rails), run in parallel
     with the StageService split (GM decision 4). Filed verbatim by the Game Master from its handback. GM verification and
     decisions on issues #1-#6 follow in architecture-v2-drop2.md (decisions 7-9) and the commit message. -->
=== WORLD BUILT ===
Cycle: giant-pumpkin v2 drop 2 (one-shot folder mode), build step 3b
Studio: 03036d08-6b45-4588-920b-ff86d4e10f7a (place "Giant Pumpkin Weigh-Off", placeId 94361761899405, universe 10770294697)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/45-world-builder-drop2.md
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop2.md
Task: build the world part of Drop 2: C1 Hub.Podium, C2 GrowerIndex on three Fairgoers plus Hub.GrowerTrolleys, C3 RibbonRail on all six gates; ray report, D-12 capture, pathfinding and clearance proofs (no report file written; the Game Master files this text)

BUILD TYPE: addition
LIGHTING: skipped (not this step's; Lighting untouched, no light object added anywhere. Values read at the end, unchanged: ClockTime 16.5, Brightness 2.2, Ambient 122,106,88, OutdoorAmbient 180,156,128)

ZONES BUILT:
- Map/Hub: 170 parts (Drop 1 148, +22: Podium 16, GrowerTrolleys 6), 0 lights, openings: none (the podium stands on open plaza floor, no passage cut), CameraPoint: unchanged from Drop 1
- Map/Patches: 235 parts (Drop 1 223, +12: one RibbonRail of Rope + RailBoard on each of the six gates), 0 lights, openings: the six gate openings untouched (each rail hangs on the arch lintel above the sign), CameraPoint: unchanged
- Map/Ground 2, Map/FairPaths 22, Map/Perimeter 55: unchanged

TAGGED OBJECTS:
- GrowerPumpkin: 3 (Hub.GrowerTrolleys.Trolley1..3, Models; GrowerIndex 1-3, number)
- FairNpc: 6 (unchanged; Hub.People.Fairgoer1..3 gain GrowerIndex 1, 2, 3 as a number; Role stays "Fairgoer")
- CameraPoint: 5 (unchanged). Also unchanged: Patch 6, PatchSlot 30, SeasonalDecor 75, FreePatchDecor 6. The 34 new parts carry no tag (the tags table has none for them).

ASSETS INSERTED:
- None inserted, no generate_* call, no Creator Store. Everything authored with VoxelBuilder union mode (pasted into each chunk): five new models in T-Interactive/shared-assets/voxel/models/giant-pumpkin/ (PodiumSteps.json, PodiumBeam.json, PodiumBell.json, TrolleyCart.json, GateRope.json; generator sources in .../voxel/src/giant-pumpkin/*.mjs) and the existing Pumpkin.json (three ShowPumpkins in the crop palettes Sugar Pie / Cinderella / Jarrahdale, native union scaled).
- 17 unions (3 steps, beam, bell, 3 carts, 3 ShowPumpkins, 6 ropes), each fused to ONE UnionOperation (CollisionFidelity Box, RenderFidelity Precise); no fallback to loose parts; 0 scripts, 0 media ids.

VERIFICATION:
- Unanchored parts: 0 outside the six NPC rigs (104 rig parts unchanged from Drop 1, six anchored roots), default-named instances: 0
- Decorative or thin parts with CanCollide=true: 0 (only Step1-3 are solid, by design). All 34 new parts checked: 0 flag violations (32 are Anchored with CanCollide, CanQuery, CanTouch all false; the three steps are Anchored, CanCollide true, CanQuery and CanTouch true like the deck)
- Untagged slabs with CanCollide=false: 1, Hub.Podium.Beam (decoration by the task's inert rule; an 18 x 17 x 1 frame of posts, crossbeam and gallows, open between the posts, not a wall)
- Interactive objects inside solid geometry: 0 (PodiumMark, ViewMark and the three trolleys overlap no solid but the floor; steps overlap nothing but the floor)
- Sealed openings: 0 (no passage cut or closed; the gate openings are untouched)
- Tag counts match the tags table: yes (GrowerPumpkin 3 new; FairNpc 6, Patch 6, PatchSlot 30, SeasonalDecor 75, CameraPoint 5, FreePatchDecor 6 as before; every required attribute present)
- Lights in the new pieces: 0. GUI objects in the new pieces: 0 (no SurfaceGui on any Plate, TitleBoard or RailBoard). Scripts under Map: 0. No script, GUI, Lighting, ServerScriptService, Shared, Remotes or Templates touched.
- Pathfinding (Edit, AgentRadius 2, AgentHeight 5, AgentCanJump): Success from Hub.SpawnLocation to Podium.ViewMark (21.5 studs) and to PodiumMark (21.3); from Patch1's ArrivalPoint to ViewMark (83.9) and PodiumMark (84.3); all six arrivals to ViewMark Success (P1 83.9, P2 63.8, P3 79.4, P4 60.4, P5 26.9, P6 43.0). Drop 1 routes unchanged: CustomerMark 11.0, stage steps 12.1, board front 19.0, Arrival1 61.0, Arrival2 44.0, Arrival3 61.0, Arrival4 61.0, Arrival5 53.5; Arrival6 61.0 -> 64.9 (+3.9, the podium sits across its old diagonal; still Success).
- Podium clearances: to the stage deck 0.00 (see ISSUES #1); to RecordsBoard.BoardFace 11.80 and BoardFrame 10.80 (rule 6); to the pre-podium walk lines (rule 4): east-mouth z=0 line 17.80, board-front line 17.80, Patch5 route round the board's north end 8.30, stage steps 11.66, stage-steps rectangle 9.22. ViewMark is 8.00 studs in front of the podium centre line, on floor.
- NPCs and trolleys against 20 walk-line polylines of the final world (routes recomputed with everything built, plus the straight mouth, stall and steps lines): Host 4.36, Keeper 6.50, Fairgoer1 4.68, Fairgoer2 5.25, Fairgoer3 6.97, Fairgoer4 5.50; Trolley1 cart 4.83 / pumpkin 4.87, Trolley2 4.65 / 4.28, Trolley3 6.36 / 5.28 (minimum 4.28, rule 4). Each trolley centre is 2.89 / 2.85 / 2.88 studs from its grower (rule 3).
- Rails: lowest point y 10.00 = 9.00 above the aisle floor (y 1.00) on all six gates (rule 6.5).
- Console errors or warnings after build: 0 (the only line is the scripter's info "PlayerData: mode Memory"). Two Edit calls were refused earlier while the scripter's play session ran; I waited and retried. I never started or stopped a play session; get_studio_state reads Edit.
- Leftover temp objects (V2Build_Temp, V2Capture_*, V2Probe*, PumpkinPreview clones): none. ReplicatedStorage.Assets.PumpkinPreview untouched. Background static server stopped.
- Screenshot: screen_capture drew a white 3D viewport in this session, so Drop 1's one-ray-per-pixel render is the capture (see CAPTURE); it is an approximation, not a Studio screenshot.

RAY REPORT (v2-26-rays.luau, final scene; distance from each segment to the nearest oriented bounding box of 91 subject parts: Podium 16, GrowerTrolleys 6, the Host and the three growers' rigs; a union's box is bigger than the union, so it is conservative; margin 2.00):
- D-12 pose (0.00, 14.20, -14.00): platformTop 6.03 (Host.RightLowerArm), displayCentre 10.13 (Podium.Beam), cornerTL 5.64 (Beam), cornerTR 11.20 (Host hat), cornerBL 3.13 (Beam), cornerBR 7.20 (Host hat). Closest 3.13: CLEAR
- D-4 pose = the mark itself (0.00, 14.00, -8.00): 6.03 / 10.12 / 5.60 / 10.68 / 3.14 / 7.07. Closest 3.14 (cornerBL vs Beam): CLEAR
- D-4b (mark pulled back 2, 0.5 x a 4-stud pumpkin) (0.00, 14.07, -10.00): 6.03 / 10.12 / 5.61 / 10.87 / 3.14 / 7.12. Closest 3.14: CLEAR
- Targets: ScalePlatform top centre (0, 4.00, 19), ScaleDisplay centre (0, 20, 25.5) and its four front-face corners (x +-7, y 17 and 23, z 25); the mark look is (0, -0.033, 0.999).
- Frame positions at D-12 (844 x 390, FOV 70, aimed by WeighIn.beginFull's rule at (0, 14.14, 22.25)); px: horizon y 194.6; ScalePlatform x 360-484, y 267-310; ScaleDisplay x 372-472, y 132-175; TowerFrame x 365-479, y 125-182; TowerLegs x 393-451, y 182-246; podium (all visible parts) x 178-349, y 166-309 (Step2 178-257, Step1 231-302, Step3 283-347; plates y 294-308; beam 211-349; TitleBoard 239-317, y 196-211; bell 272-289, y 173-189), i.e. wholly in the left of the frame, 11 px clear of the platform.

CAPTURE:
- T-Interactive/games/giant-pumpkin/reports/v2/45-world-captures/weigh-in-d12-844x390.png: 844 x 390 at the D-12 pose with a temporary 12-stud pumpkin (a ScaleTo 12/7 clone of ReplicatedStorage.Assets.PumpkinPreview, deleted afterwards; drawn through exact voxel stand-ins because a union answers a ray as its bounding box). Built by world/v2-28-capture-strip.luau (one ray per pixel), v2-28-compose.mjs and v2-28-png.mjs; rows 39-116 (empty sky above the tower) come from the same sky gradient function (it matches the cast rows 0-38 to 22 of 98,748 hex digits), not cast one by one.
- It shows: the platform with the 12-stud pumpkin centred, the whole display and tower legs unobstructed, the podium (steps with their place bands, plates, beam with the bell on its gallows, lanterns) on the left, the Records Board's edge at the far left, the Host right of the pumpkin at x 481-517 px with grass and the far path behind her head (not the tower or display), Fern and her trolley at the lower right (x 570-680, outside every ray).
- Limits: flat part colours, no SurfaceGui text, lanterns unlit, bunting, fence runs and the plaza border left out (their unions would draw as solid boxes). Supporting views from the same renderer: support-podium-front-870x330.png (from (19, 6.2, 3)), support-trolleys-east-870x330.png (from (8, 7.5, -1)), support-gate-rail-870x330.png (Patch4's gate from the fair path).

MOVED (allowed moves; old -> new; pivots only, looks unchanged):
- Hub.Decor.HayBaleStack_01 (22.00, 2.62, 22.00) -> (19.00, 2.62, 26.40), 5.33 studs (limit 6; it stood where Step1 now is)
- Hub.People.Fairgoer1 (-12.50, 4.19, 6.00) -> (-14.50, 4.19, 9.00), 3.61 studs
- Hub.People.Fairgoer2 (12.50, 4.19, -4.50) -> (13.00, 4.19, -6.50), 2.06 studs
- Hub.People.Fairgoer3 (17.50, 4.19, -5.00) -> (18.50, 4.19, -10.00), 5.10 studs
- Hub.People.Host (-8.00, 6.19, 13.40) -> (-8.00, 6.19, 15.30), 1.90 studs along the deck (limit 2; still on the deck, Home stays "Stage"). A first nudge west to x -9.5 was reverted: it put her 1.98 studs from the Patch3 lane. Her home is whatever the rig's pivot is: FairLife.luau sets npc.home = the pivot.
- Nothing else moved.

MEASURED VALUES (for luau-scripter and experience-designer; "Front face" = NormalId Front, which looks along the part's LookVector; a SurfaceGui on Face Front shows toward that normal):
- Podium (Model; 16 children; WorldPivot (19.000, 1.000, 18.000) = front-centre of Step1 at floor level, look (0, 0, -1)): front = -Z = the plaza; +X = plaza-left (Records Board side, Step2); -X = the stage side (Step3). Footprint x 10..28, z 18..23 (beam z 23..24).
  - Step1 pos (19, 3, 20.5) size 6 x 4 x 5, TOP y 5.000 (orange band); Step2 pos (25, 2.5, 20.5) 6 x 3 x 5, TOP y 4.000 (teal band); Step3 pos (13, 2, 20.5) 6 x 2 x 5, TOP y 3.000 (rose band, level with the stage deck top 3.000, touching its east face x 10). Solid unions, cream caps.
  - Plate1 (19.0, 2.0, 17.9), Plate2 (25.0, 2.0, 17.9), Plate3 (13.0, 2.0, 17.9), each 5.0 x 1.5 x 0.2, cream #f3e3c3: Front face normal (0, 0, -1) toward the plaza, face plane z 17.800 (0.2 proud of the step front z 18.000), face centre (x, 2.0, 17.8), face 5.0 wide x 1.5 high.
  - TitleBoard (19.0, 13.0, 22.75) 10 x 2 x 0.5: Front face normal (0, 0, -1), plane z 22.500, centre (19, 13, 22.5), face 10 x 2; it overlays the crossbeam front (z 23.0).
  - Beam union pos (19, 9.5, 23.5) size 18 x 17 x 1 (y 1..18): posts at x 10..11 and 27..28, crossbeam underside y 12.0 (2.0 above Step1 top + 5), a gallows on top.
  - Bell union pos (19, 16, 23.5) size 1.5 x 2 x 1.5 (y 15..17); pivot (the hinge, top of the bell) (19.000, 17.000, 23.500) (PivotOffset (0, 1, 0)), so :PivotTo or a swing about it works.
  - Lantern1..5 (1 x 1.5 x 1) at (26.0, 11.25, 23.5), (22.5, 11.25, 23.5), (19.0, 11.25, 23.5), (15.5, 11.25, 23.5), (12.0, 11.25, 23.5): Lantern1 is the plaza-left end, Lantern5 the stage-side end; tops hang from the crossbeam underside y 12.0; base colour #5b4a3a SmoothPlastic (the approved board's unlit lantern); no light object.
  - PodiumMark (12.0, 1.1, 15.5) 2 x 0.2 x 2, look (0, 0, -1), Transparency 1; ViewMark (19.0, 1.1, 10.0) 3 x 0.2 x 3, look (0, 0, -1), Transparency 1.
- Growers: Fairgoer1 = GrowerIndex 1 (Fern) root (-14.5, 4.19, 9.0), Fairgoer2 = 2 (Theo) root (13.0, 4.19, -6.5), Fairgoer3 = 3 (Mabel) root (18.5, 4.19, -10.0); number attribute, Role "Fairgoer", Home StageFront / StageFront / Board. Distance to PodiumMark 27.3 / 22.0 / 26.3 studs; to ViewMark 33.5 / 17.6 / 20.0.
- Hub.GrowerTrolleys (Folder) / TrolleyN (Model, tag GrowerPumpkin, GrowerIndex N, pivot at floor level under the cart):
  - Trolley1 (Fern, 120 lbs, Sugar Pie orange): pivot (-15.65, 1.0, 6.35), yaw 0; Cart (-15.65, 1.75, 6.35) 4 x 1.5 x 3; ShowPumpkin pos (-15.65, 3.874, 6.35) size (2.959, 2.748, 2.959), diameter 2.959, base y 2.500, top y 5.248.
  - Trolley2 (Theo, 350 lbs, Cinderella red): pivot (15.85, 1.0, -6.65), yaw 90 (cart look (-1, 0, 0)); Cart (15.85, 1.75, -6.65); ShowPumpkin pos (15.85, 4.463, -6.65) size (4.228, 3.926, 4.228), diameter 4.228, top y 6.426.
  - Trolley3 (Mabel, 900 lbs, Jarrahdale blue-grey): pivot (21.35, 1.0, -10.4), yaw 90; Cart (21.35, 1.75, -10.4); ShowPumpkin pos (21.35, 4.821, -10.4) size (5.000, 4.643, 5.000), diameter 5.000, top y 7.143.
  - ShowPumpkin and Cart are inert (Anchored, CanCollide, CanQuery, CanTouch false); cart top y 2.5 = pumpkin base.
- RibbonRail (Model in each Gate; RailBoard 8 x 2 x 0.2 Transparency 1, pos (+-36.375, 11.0, z); Rope union (+-36.375, 11.25, z) size 8 x 2.5 x 0.5, rope #c9a46a): lowest point y 10.0.
  - Patch1, 2, 3 (west gates, x -36.375, z -40, 0, 40): RailBoard Front (RailFront, toward the fair path) normal (+1, 0, 0), face centre (-36.275, 11, z); Back (RailBack, into the patch) normal (-1, 0, 0), face centre (-36.475, 11, z).
  - Patch4, 5, 6 (east gates, x +36.375, z -40, 0, 40): Front (toward the fair path) normal (-1, 0, 0), face centre (36.275, 11, z); Back (into the patch) normal (+1, 0, 0), face centre (36.475, 11, z).
- Stage parts named in the frame: ScaleBase, ScaleDial, ScalePlatform (top y 4.0), ScaleDisplay (14 x 6 x 1 at (0, 20, 25.5)), TowerFrame, TowerLegs, StageDeck (x -10..10, z 9..25, top y 3.0), WeighCameraMark (0, 14, -8).

TOTAL PART COUNT: 484 / 520 (Drop 1 actual 450, +34; whole Workspace equals Map: 484; rows Ground 2, FairPaths 22, Hub 170, Patches 235, Perimeter 55 match the Part Budget exactly; reserve 36)
SPAWN: Map/Hub/SpawnLocation at (0, 1.5, 0), the only SpawnLocation, enabled (unchanged)

REMOVED: None (only my own temporary objects were created and destroyed in the same chunks)

ROLLBACK:
- Destroy Workspace.Map.Hub.Podium, Workspace.Map.Hub.GrowerTrolleys, and Workspace.Map.Patches.Patch1..Patch6.Gate.RibbonRail (six).
- Remove attribute GrowerIndex from Hub.People.Fairgoer1, Fairgoer2, Fairgoer3.
- Move back by pivot: Hub.Decor.HayBaleStack_01 to (22.00, 2.62, 22.00); Fairgoer1 to (-12.50, 4.19, 6.00); Fairgoer2 to (12.50, 4.19, -4.50); Fairgoer3 to (17.50, 4.19, -5.00); Host to (-8.00, 6.19, 13.40).
- Lighting before and after this cycle (never written): ClockTime 16.5, Brightness 2.2, Ambient 122,106,88, OutdoorAmbient 180,156,128.
- Nothing is saved or published: closing Studio without saving, or restoring the published version from Version History, undoes all of it.
- Repo files created (untracked, for the Game Master to commit): T-Interactive/games/giant-pumpkin/world/v2-20 to v2-33 (podium, lanes search, growers and trolleys, gate rails, host nudge, rays, capture strip, compose, png, sky, verify-structure, verify-paths, verify-d12-screen, report-values, verify-classes), the five model JSONs and their .mjs sources under T-Interactive/shared-assets/voxel/, and the four PNGs in T-Interactive/games/giant-pumpkin/reports/v2/45-world-captures/.

ISSUES:
#1 [MEDIUM]: Podium touches the stage deck instead of keeping 3 studs
Location: Workspace.Map.Hub.Podium.Step3 and Workspace.Map.Hub.WeighStage.StageDeck
Expected: C1: at least 3 studs from the deck's side. Actual: 0.00 (Step3's west face is x 10, the deck's east face is x 10).
Impact: none for the shot or the walk lines (all rays clear at 3.13, nearest lane 8.30, Records Board 10.80). Cause: three 6-stud steps are 18 studs and the plaza gives exactly x 10..28 between the deck and its east edge; the 3-stud gap would move the row to x 13..31, taking 6 studs of EastPath (x 25..36) at z 18..23 and leaving 5 studs against the 8-stud walkway rule (as built the path keeps exactly 8, x 28..36).
Fix: architect: accept the flush podium, or narrow the steps (a 15-stud row at x 13..28 keeps both rules) and restate the plate width.

#2 [LOW]: "The Host's head against the sky" (#22) cannot be met literally
Location: Workspace.Map.Hub.People.Host seen from the D-12 pose
Expected: head against the sky, not over the ScaleTower or display. Actual: the camera is at y 14.2 and her head at y 7.87, so head and hat (x 481-517 px, y 240-262) sit 45.6 px below the horizon (y 194.6) with Ground.Grass 63-85 studs behind every ray through them. Measured clear: right of the display (x 372-472) and of the tower frame (x 365-479, y 125-182), 58 px below the frame, 30 px right of the tower legs (x 393-451); hat 7 px from the pumpkin's silhouette (the 12-stud pumpkin's bounding box overlaps the hat by 3 px).
Impact: the intent (clear of tower and display) holds in the geometry; her chat bubble is drawn by the client above her head and is wider than her head, so its left part may cover the pumpkin's right side or the tower legs. One stud of her allowed 2-stud move is about 9.5 px; the lane clearance (4.36) already limits it.
Fix: architect: decide whether "clear of the tower and display" meets #22, or change the camera/Host placement beyond the 2-stud allowance; luau-scripter: keep the bubble short.

#3 [LOW]: Rails hang on the arch lintel above the sign, not under it
Location: Workspace.Map.Patches.Patch1..6.Gate.RibbonRail
Expected: C3: the rope under the sign, lowest point at least 6.5 above the aisle, else on the gate posts' faces. Actual: the OwnerSign's lower edge is y 7.0 (6.0 over the aisle, Drop 1 geometry) and the posts are only 1.5 wide for an 8-wide board, so the rail sits on the lintel: RailBoard 8 x 2 x 0.2 at y 11.0, Rope 8 x 2.5 x 0.5 at y 11.25, lowest point 9.0 over the aisle.
Impact: none functional; RailFront and RailBack end up above the OwnerSign, facing as listed under MEASURED VALUES.
Fix: architect: confirm the lintel placement; experience-designer: build RailFront (Face Front) and RailBack (Face Back) on the listed faces.

#4 [LOW]: The three growers and their trolleys are far from the podium
Location: Workspace.Map.Hub.People.Fairgoer1..3, Workspace.Map.Hub.GrowerTrolleys
Expected: C2 "the three nearest the podium". Actual: 27.3 / 22.0 / 26.3 studs from PodiumMark; the trolleys' show pumpkins are 37.4 / 27.2 / 31.0 studs from Step1's centre. The 6-stud move limit and the 4-stud walk-line rule keep them there (all other Fairgoers and the Keeper are farther).
Impact: the hop of a show pumpkin onto the podium is a 27-37 stud arc; Fern's trolley appears at the lower right of the D-12 frame but clear of every ray.
Fix: luau-scripter: size hop arcs and timings for 27-37 studs.

#5 [LOW]: Patch6's route is 3.9 studs longer
Location: Workspace.Map.Hub.Podium vs the spawn-to-Arrival6 diagonal
Expected: Drop 1 length 61.0. Actual: 64.9, still Success.
Impact: a walkthrough that times Patch6's walk runs about 4 studs longer.
Fix: none (informational for the playtester).

#6 [LOW]: The D-12 capture is a raycast render
Location: T-Interactive/games/giant-pumpkin/reports/v2/45-world-captures/weigh-in-d12-844x390.png
Expected: screen_capture. Actual: the viewport drew white, so the Drop 1 render (flat colours, no text on the display, plates or board) was used.
Impact: the geometry proof is exact (rays and projections above); colour and text are not.
Fix: none (a real capture needs the client after the experience-designer's guis).

WAITING ON AIDEN:
- { "gate": "studio_ui", "ask": "The Drop 2 world (Podium, GrowerTrolleys, six RibbonRails, five moved positions) exists only in the open Studio session of the live game's place; saving and publishing are Studio UI actions neither the MCP nor I can do. Nothing was saved or published; publish only after the gates pass.", "since": "2026-10-12" }

READY FOR REVIEW