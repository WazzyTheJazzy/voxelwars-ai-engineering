=== WORLD BUILT ===
Cycle: giant-pumpkin v2 drop 4.1 "The fair comes alive", world step 0: the Drop 4 finalize, and a survey for the architect
Studio: 754e0097-1180-41ce-9fb8-d2eb8a5377c0 (place "Giant Pumpkin Weigh-Off", placeId 94361761899405, GameId 10770294697). The Game Master's line named 73b7c827-a7bd-4eeb-b16d-89d18dce8cca; that id no longer exists (Studio has been reopened since; the first console line of this session was "Partydude896 joined live editing session"). list_roblox_studios shows this one instance only, same place name and placeId, and every write chunk asserted game.GameId == 10770294697 and game.PlaceId == 94361761899405.
Report path: T-Interactive/games/giant-pumpkin/reports/v2/140-world-builder-drop4-1-survey.md (absolute: C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\games\giant-pumpkin\reports\v2\140-world-builder-drop4-1-survey.md). Other files written, all new and uncommitted: world/d4-1-baseline.json (the fresh inventory, 4,190 entries) and the 10 JPEGs in reports/v2/140-world-captures/.
Task: Part 1, finalize Drop 4's install (d4-90 MODE "finalize": dry run, real run, verify, three play sessions at the three dev clocks, fresh inventory and compare). Part 2, a read-only survey for 4.1's people (NPC rigs and movers, the six Prize beds, stroll loops, the stage crowd, headroom, loading-screen captures). Edit only apart from the three play sessions; nothing saved or published.

BUILD TYPE: detail (no geometry built; Part 1 strips bookkeeping attributes and deletes one empty folder, Part 2 is read-only)
LIGHTING: skipped (not this task; untouched: ClockTime 16.5, Brightness 2.2, Ambient 122,106,88, OutdoorAmbient 180,156,128)

ZONES BUILT:
- None built. Touched by Part 1: Map (75 bookkeeping attributes stripped), ServerStorage.SeasonParked (30), ServerStorage.Templates (7), ServerStorage.Drop4Stage (deleted, an empty shell).

TAGGED OBJECTS:
- Unchanged and equal to the tags table: CameraPoint 9, Patch 6, PatchSlot 30, PrizeBed 6, FairNpc 6, GrowerPumpkin 3, FreePatchDecor 6, SeasonalDecor 135, CountryMover 16; 0 tagged instances under ServerStorage. (Three more tag names, data-testid=--studio-foundation--stylesheet-wrapper, gui-object-defaults and size-full, are Studio plugin UI tags, not the place's.)

ASSETS INSERTED:
- None

VERIFICATION:
- Finalize: DRY run said 112 bookkeeping attributes would be stripped and changed nothing (fingerprint and swap-contract hash identical afterwards); the real run stripped 112 and deleted Drop4Stage.
- No D4, D4From, D4Tags, SwapTags or D4P_ attribute remains under Map, SeasonParked or Templates, nor anywhere in Workspace, ServerStorage, ReplicatedStorage, Lighting, StarterGui, StarterPlayer or ServerScriptService (scanned); no Dev* attribute and no SeasonClockOffset remain (DevSeasonClock set and removed three times for the sessions, twice more for the capture sessions).
- ServerStorage.Drop4Stage is gone (ServerStorage now holds Templates 2 children and SeasonParked 14 pieces; no AgentHelpers, no DevHooks).
- The live swap contract is intact: 8 ShowWhen pieces at home + 14 parked pieces (each with ShowWhen and ParkedFrom), 22 lines, hash 4049103556 before, after the finalize, and after every session and every dress walk.
- Map 827 BaseParts, Layout "Drop4", FestivalField Status "Open". FarmGate.Posts is UnionOperation PreciseConvexDecomposition (CanCollide true); the five Border pieces are CanCollide true; Border.Bales is at (102, 1.5, -68).
- Bookkeeping-blind fingerprint of Map + SeasonParked + Templates (4,290 instances: path, class, CFrame, size, Anchored/CanCollide/CanTouch/CanQuery, Transparency, Material, Color, CollisionFidelity, attributes except the bookkeeping ones, tags): 4189678881 before the finalize, after it, after each of the three sessions and at the end of the survey. The finalize changed nothing but the 112 attributes and the stage folder.
- Three play sessions, Memory mode, each stopped (get_studio_state showed Edit after each): clean boots, the console held only "PlayerData: mode Memory (in-memory store, Studio only; nothing persists)" each time; dressing as SeasonService applies it (table below).
- Fresh inventory: 4,190 entries (equal to the released file's count); compared with world/d4-drop4-inventory.json: 70 differences = 69 attribute differences (75 stripped attributes on 69 Map instances) + 1 pivot (Fairgoer4's engine-internal Humanoid.Status object, see Part 1); 0 missing, 0 extra, 0 class, size or tag differences; Terrain cells 1,513,198 equal; Lighting and Atmosphere equal; meta.serverStorage loses Drop4Stage.
- Unanchored parts: 0 added, default-named instances: 0 added, nothing built (no geometry change in this cycle).
- Console errors or warnings after build: 0 (see sessions).
- Screenshot: ten 1:1 client frames taken in two play sessions (Part 2F); lit, nothing floats or clips in them; the camera, the HUD and the Edit world were restored and asserted afterwards.

TOTAL PART COUNT: 827 / 880 (838 / 880 in the Halloween dressing)
SPAWN: Map/Hub/SpawnLocation at (0.00, 1.50, 0.00), unchanged (enabled, Neutral)

REMOVED: ServerStorage.Drop4Stage (created by the Drop 4 build; an empty shell holding an empty "New" folder, 0 D4 units) and 112 bookkeeping attributes (listed in Part 1). Nothing else.

ROLLBACK:
- Destroy Workspace.Map.<ZoneName> folders created this cycle: none created.
- Lighting before this cycle: ClockTime 16.5, Brightness 2.2, Ambient 122,106,88, OutdoorAmbient 180,156,128 (not touched).
- The finalize cannot be undone by the install script now. See "What cannot be undone" in Part 1: never run d4-90 MODE "undo" or "apply" again.

---------------------------------------------------------------------------------------------------
PART 1. THE DROP 4 FINALIZE
---------------------------------------------------------------------------------------------------

1.1 The dry run, then the real run (world/d4-90-install.luau, pasted verbatim with MODE "finalize" and DRY true, then DRY false)
- Before (the file's own status): Layout Drop4; FestivalField Status Open; stage 0 D4 units, 0 parts staged; SeasonParked 14 pieces, 19 parts (ShowWhen FieldOpen 1, Halloween 13); ShowWhen at home FieldNotOpen 1, NotHalloween 7; D4-marked instances under Map 60; D4From 7; D4Tags 1; D4P_ records CFrame 1, CanCollide 5, CollisionFidelity 1; Map 827 parts, Hub 199, FestivalField 55; Templates.LanternFaces 6; 0 tagged instances under ServerStorage.
- DRY RUN: "finalize (DRY RUN, nothing changed): 112 bookkeeping attributes would be stripped ...; Drop4Stage would be deleted". My own census of the same roots before it: Map 75 (D4 60, D4From 7, D4Tags 1, D4P_CanCollide 5, D4P_CFrame 1, D4P_CollisionFidelity 1), SeasonParked 30 (D4 30), Templates 7 (D4 7) = 112, so the dry run's number is exactly what is there.
- REAL RUN: "finalize: 112 bookkeeping attributes stripped ...; Drop4Stage deleted; ParkedFrom and ShowWhen stay (they are the live swap contract)".
- After (the file's status): D4-marked instances under Map 0; D4From 0; D4Tags 0; D4P_ records none; everything else the same as before; attributes left under Map: BedIndex 6, District 6, FieldOfView 9, GrowerIndex 6, Home 6, Layout 1, LookAt 9, Loop 4, MoverKind 16, Note 3, OwnerUserId 12, PartSlice 6, PatchIndex 42, Role 6, Route 5, RouteIndex 30, ShowWhen 8, SlotIndex 30, Status 6, VoxelFormat 35, VoxelVariant 10, ZoneName 9; under SeasonParked: ParkedFrom 14, ShowWhen 14; under Templates: VoxelFormat 1.
- The 22 swap-contract lines (unchanged): Entrance/Gate ShowWhen FieldNotOpen; Hub/Decor/Scarecrow, Hub/People/{Fairgoer1/KnitHat, Fairgoer2/FlatCap, Fairgoer3/Beret, Fairgoer4/Scarf, Host/BoaterHat, Keeper/StrawHat} ShowWhen NotHalloween; parked: 6 x CostumeHat (ParkedFrom Map/Hub/People/{Fairgoer1, Fairgoer2, Fairgoer3, Fairgoer4, Host, Keeper}), GateOpen (Map/FestivalField/Entrance), HalloweenPennants, JackPile_1..4, LanternGarland_Arch (Map/FestivalField/Halloween), ScarecrowCostume (Map/Hub/Decor), all ShowWhen Halloween except GateOpen FieldOpen.

1.2 The three play sessions (ServerStorage attribute DevSeasonClock set in Edit, then removed; the attribute is read at SeasonService.init in Studio only)
| Session | DevSeasonClock | Dev time (UTC) | Season attrs | Dressing seen on the server | Map parts | Console |
|---|---|---|---|---|---|---|
| 1 before the opening | 1792771100 | Fri 23 Oct 15:58:20 | SeasonState Before, Dressing "", FairEvent 0 | Entrance holds Gate (closed leaf), GateOpen parked; Halloween folder empty; everyday hats on all six rigs; Scarecrow at home; SeasonParked 14 | 822 | clean |
| 2 open | 1792772100 | Fri 23 Oct 16:15:00 | SeasonState Open, SeasonWeek 1, Dressing "", FairEvent 1 (ends 16:27:30) | Entrance holds GateOpen, Gate parked (ParkedFrom Map/FestivalField/Entrance); Halloween set parked; everyday hats; SeasonParked 14 | 822 | clean |
| 3 Halloween | 1792973310 | Mon 26 Oct 00:08:30 | SeasonState Open, Dressing "halloween", FairEvent 4 (Lantern Night, client SkyKind "lanternnight", EventGrade on) | GateOpen at home; FestivalField.Halloween holds HalloweenPennants, JackPile_1..4, LanternGarland_Arch; all six rigs wear CostumeHat; Scarecrow parked, ScarecrowCostume at home; SeasonParked 8 (the six everyday hats, Gate, Scarecrow) | 833 | clean |
- The Map count in play is Edit's 827 minus 5: GardenService parks the claimed patch's FreeDecor (5 parts, tag FreePatchDecor) in ServerStorage.FreePatchDecor while the player owns it (so 822 and 833 = 838 - 5; seen in play, GardenService line 1418 says so). Edit's own dressing walk (below) gives 827, 827 and 838.
- The three sessions' boot reads were taken seconds after start; Server and Client both existed, one player (Partydude896) with a character each time.

1.3 Fresh inventory (world/d4-63-inventory-pages.luau, pasted verbatim; 5 pages; assembled with tools/d3-inventory.mjs to world/d4-1-baseline.json)
- 4,190 entries, layout Drop4. Compared with world/d4-drop4-inventory.json (4,190 entries, taken 2026-10-16 08:38:35Z):
  `ROUND TRIP: 70 difference(s) {"attrs":69,"pivot":1}`
- The 69 attribute differences are the stripped attributes only: D4 60, D4From 7, D4Tags 1, D4P_CanCollide 5, D4P_CFrame 1, D4P_CollisionFidelity 1 (75 attributes on 69 instances; Map/Hub/Decor/Scarecrow loses D4Tags, the 7 moved Edge pieces lose D4From and their D4P_ records, 60 D4-marked Drop 4 units lose D4). Every other attribute equal.
- The 1 pivot difference is Map/Hub/People/Fairgoer4/Humanoid/Status (class "Status", an engine-internal object under every Humanoid): its reported pivot was (1.5, 0, -2.5) in the released file and is (0, 0, 0) now, which is what the other five rigs' Status objects read (Fairgoer3: 0,0,0). Fairgoer4's own pivot, HumanoidRootPart and parts are equal. It is the Studio session, not the world.
- meta: terrainCells 1,513,198 both; Lighting and Atmosphere equal; serverStorage was [Drop4Stage, SeasonParked, Templates], now [SeasonParked, Templates] (the compare tool does not diff that list; I did by hand).
- Dressing walk in Edit (d4-90's dress, restored to pre-opening afterwards, asserted): Map 827 pre-opening, 827 open, 838 Halloween.

1.4 What cannot be undone now (the finalize undo note)
- d4-90's "undo" reads the bookkeeping that the finalize deleted: D4 (which units go back to the stage), D4From (where the seven old Edge pieces go home), D4Tags (the Scarecrow's SeasonalDecor tag), D4P_* (FarmGate.Posts' Box fidelity, the five Border pieces' CanCollide false, Border.Bales' old CFrame (98, 1.5, -68)) and ServerStorage.Drop4Stage.New (where the units wait). Gone, so the Drop 3 world cannot be restored by the script any more. Running MODE "undo" now would NOT restore Drop 3 (traced through the file's code, not run): it would unpark all 14 parked pieces (the open and closed gate, both hat sets, both scarecrows and the whole Halloween set would stand in the world at once), destroy ServerStorage.SeasonParked, strip ShowWhen from all 22 swap pieces, set FestivalField Status "Reserved" and Layout "Drop3" over the Drop 4 world, leave an empty ServerStorage.Drop4Stage, and pass its own end asserts, so it would look like success while the world has no swap contract left. MODE "apply" answers "already applied (Layout Drop4)" at Layout Drop4; after such an undo it would re-create the empty Drop4Stage and stop at its first move row (FestivalField/Edge/FarmGate/Gate not found). Treat both modes as retired; "status" and "dress" still work and "finalize" is a no-op (0 attributes). (The _G.D4Install cache of this session was cleared at the end.)
- What a rollback is, if ever wanted: the architecture's own line (Rollback after release: Audience Private plus a roll-forward fix; saves are v3). The records of the two worlds stay in the repo: world/d4-01-baseline.json (Drop 3) and world/d4-drop4-inventory.json (released Drop 4); world/d4-1-baseline.json is the finalized Drop 4 (4,190 entries).
- Nothing else changed in Part 1: no property, geometry, tag or script was touched beyond the 112 attributes and the empty folder, both recorded above.

---------------------------------------------------------------------------------------------------
PART 2. THE SURVEY (read-only). Positions in studs (x east, y up, z south), sizes in studs.
---------------------------------------------------------------------------------------------------
How the numbers were made: everything below was measured in Studio at this cycle's start (Layout Drop4, pre-opening dressing; where the dressing matters I walked all three). Walkability is proven with the Trail's own planner (PathfindingService, AgentRadius 2, AgentHeight 5, AgentCanJump false, WaypointSpacing 4), report 125's crossing test (rays along each leg at 1.5, 3 and 4.5 studs above its higher waypoint, NPC rigs excluded, a chord of 0.5 stud or more inside one collidable part is a crossing) and its 2 x 5 x 2 body Blockcast (RespectCanCollide); "free N-wide" is a probe Part N x 5 x N standing at feet y 1.1 (lifted 0.6) tested with GetPartsInPart against the real collision shapes (never bounding boxes: the Hub's BuntingPoleColliders union is 134 x 16 x 79 and a bounding-box query sees it as one solid block). "Trail routes" are the planner paths the game draws from the d4-98 start sets (below). The probe, every temporary dressing and every camera move were put back; the fingerprint at the end equals the one at the start. No chunk was saved as a file (this agent writes nothing else to disk); the methods are stated so that they can be rerun.

Conventions used in the tables: yaw is the Y angle of CFrame.Angles(0, rad(yaw), 0), whose LookVector is (-sin yaw, 0, -cos yaw): yaw 0 faces -Z, +90 faces -X, -90 faces +X, 180 faces +Z. A walking NPC's feet are at y 1.0 on every built walk, yard and the green (pivot of an R15 rig = feet + 3.19, so 4.19), and at y 0.02 on bare Terrain.

Hub reference (the keep-clear geometry the numbers refer to)
- GreenFloor (0, 0.5, 0) 76 x 1 x 76 (x -38..38, z -38..38, top y 1). StageYard (50.5, 0.5, 0) 31 x 1 x 82 (x 35..66, z -41..41). WestYard (-48.5, 0.5, 3.5) 27 x 1 x 35 (x -62..-35, z -14..21). NorthWalk (-8, 0.5, -41.5) 208 x 1 x 13 (x -112..96, z -48..-35); SouthWalk (-8, 0.5, 41.5) (z 35..48). FestivalPath (90, 0.5, -51.5) 8 x 1 x 13 (x 86..94, z -58..-45); GlasshousePath (90, 0.5, 51.5). Terrain (y about 0) fills the rest; the walks and yards are y 1 slabs, a 1-stud step up from it.
- Patch gate openings (the patch front fences are 1 thick at z -49..-48 north, 48..49 south; opening 12 wide between the posts, x cx-6..cx+6): Patch1/Patch4 cx -44, Patch2/Patch5 cx 0, Patch3/Patch6 cx 44; planes z = -48.5 (Patches 1-3) and 48.5 (Patches 4-6); gate fronts (cx, +-45). The Trail blockers (invisible, report 125) fill x cx+-(6..10), z -49..-45.5 and the south mirror.
- SeedStall: StallBody (-42.5, 6.5, 0) occupies x -46..-39, z -8..8; Counter x -40..-38, z -7..7; CustomerMark (-35, 1.1, 0) 3 x 0.2 x 3 (x -36.5..-33.5, z -1.5..1.5; reserved name); StallMat (-32.5, 1.1, 0) 9 x 0.2 x 12 (x -37..-28, z -6..6, not collidable).
- WeighStage: StageDeck (44, 2, 0) x 36..52, z -10..10, top y 3; ScalePlatform (46, 3.5, 0) 12 x 1 x 12 (x 40..52, z -6..6, top y 4); ScaleBase (56, 3.5, 0) (x 51.75..60.25, z -4.25..4.25); ScaleTower (52.5, 15.5, 0) 16 x 17 x 1; ScaleDisplay (52.5, 20, 0) 14 x 6 x 1 (its face looks -X at the camera); WeighCameraMark (19, 14, 0) looking +X (pitch -2 degrees). The weigh-in camera of the game sits at mark - LookVector x (0.5 x pumpkin diameter) (WeighIn.beginFull), looks at the midpoint of the landing and the display, FieldOfView 70 (vertical).
- Podium: Step1 (47.5, 3, -19) 5 x 4 x 6 (x 45..50, z -22..-16, top y 5), Step2 (x 45..50, z -28..-22, top y 4), Step3 (x 45..50, z -16..-10, top y 3); ViewMark (37, 1.1, -19) 3 x 0.2 x 3; PodiumMark (42.5, 1.1, -12). GrowerTrolleys (61, 1.75, 14 / 20 / 26). RecordsBoard: BoardFace (-22, 6, -45.5) 12 wide x 8 tall (readable side looks +Z, the walk), BoardFrame x -29..-15, z -47..-44.5, 12 tall.
- Collidable Hub decor on the green: HayBaleStack_01..04 at (0, -26), (0, 26), (20, 0), (-20, 0) (4.5 x 3.25 x 3); LanternPost_01..06 at (35, -35), (-35, -35), (35, 35), (-35, 35), (-33, -11), (-33, 11) (1 x 6 x 1); the Signpost post (15, 5.5, 6) 2 x 9 x 2; bunting-pole colliders at x -67, -55, 21, 65 on z = +-38 (reaching z -40..-36 about); Records Board frame. Non-colliding but tall decor: Green_PumpkinCluster_NW (-29, -22), _SE (29, 22.5), _South (-4.5, 26.5), _West (-15, 1.5) (5 x 2.5 x 4), Picnic_North (-3, -12), Picnic_South (9, 19), CornStalks (-49, +-10), Scarecrow (-58, -11); flower borders, leaf piles and the spawn ring are 1 stud tall (top y 2, not counted as decor).
- The cart road (CartRoute): Waypoint05 (-200, 0, 15) -> Waypoint06 (-70, 0, 15) -> Waypoint07 (-62, 1, 15) -> CartStop (-46, 1, 15); at the stop the cart body covers x -52..-40, z 12.5..17.5 and the pony's nose reaches (-35, 15). "The cart road's sweep" below is the rectangle x -200..-33, z 12.5..17.5.
- Keep-clear measures used for the loops: gate opening = the 12-stud segment of each plane; cone = from (19, 0) looking +X, half-angle 35 degrees, margin = perpendicular studs outside its edge z = +-0.7 (x - 19) (positive outside; behind the camera counts as clear); cart sweep = the rectangle above; CustomerMark = its 3 x 3 footprint.

2A. THE PEOPLE

2A.1 The six rigs: Workspace.Map.Hub.People (Folder, no attributes, no tag; 104 of the Hub's 199 parts)
| Rig (name shown by FairLife) | Pivot = HumanoidRootPart (x, y, z) | Feet y | Faces | Parts | Tag | Attributes | Accessories |
|---|---|---|---|---|---|---|---|
| Fairgoer1 ("Fern", FairGrowers[1]) | (58.00, 4.19, 14.00) | 1.0 (the growers' row, StageYard) | -X: LookVector (-1, 0, 0), yaw 90 | 17 | FairNpc | Role "Fairgoer", GrowerIndex 1, Home "GrowerRow" | KnitHat (ShowWhen NotHalloween) |
| Fairgoer2 ("Theo", [2]) | (58.00, 4.19, 20.00) | 1.0 | -X, yaw 90 | 17 | FairNpc | Role "Fairgoer", GrowerIndex 2, Home "GrowerRow" | FlatCap (NotHalloween) |
| Fairgoer3 ("Mabel", [3]) | (58.00, 4.19, 26.00) | 1.0 | -X, yaw 90 | 17 | FairNpc | Role "Fairgoer", GrowerIndex 3, Home "GrowerRow" | Beret (NotHalloween) |
| Fairgoer4 (no name: no GrowerIndex) | (-12.50, 4.19, -45.50) | 1.0 (North Walk, beside the Records Board's east end) | (-0.936, 0, -0.351), yaw 69.4 (toward the board) | 17 | FairNpc | Role "Fairgoer", Home "Board" | Scarf (NotHalloween) |
| Host ("Hattie Marrow") | (42.30, 6.19, 8.00) | 3.0 (on the StageDeck) | -X, yaw 90 | 18 | FairNpc | Role "Host", Home "Stage" | BoaterHat (NotHalloween) + BowTie |
| Keeper ("Pip Furrow") | (-41.50, 4.19, 0.00) | 1.0 (inside the stall, behind the counter) | +X: (1, 0, 0), yaw -90 | 18 | FairNpc | Role "Keeper", Home "Stall" | StrawHat (NotHalloween) + Apron |
- Each of the six has one CostumeHat twin (ServerStorage.SeasonParked) that SeasonService swaps in for Halloween week (architecture-v2-drop4 S2: re-parented, welded to the head, never moved). The "Home" attribute is declared in Content and read by no script (report 125).
- Measured in a play session on the client (all six identical): head top to sole 4.6 studs (head centre y 5.76, soles y 1.16 on a floor at 1.0, the Host's 7.76 and 3.16 on the deck at 3.0), Idle playing (length 3.8 s, weight 1.0), HipHeight 2.19. A pivot of floor + 3.19 therefore leaves the soles 0.16 stud above the floor; floor + 3.03 puts them on it.
- Anatomy of one rig (identical in all six): class Model, R15 Humanoid (RigType R15, HipHeight 2.19, WalkSpeed 16, MaxHealth 100, HealthDisplayType AlwaysOff; DisplayDistanceType None on the fairgoers and Viewer on the Host and Keeper in Edit, FairLife rewrites it at run time), Animator present, NO AnimationController. 15 MeshParts + HumanoidRootPart (Part 2 x 2 x 1, Anchored, CanCollide false) + 1 accessory Handle (UnionOperation) each = 17 parts (18 with two accessories). 16 of the 17 parts are Unanchored (only the root is Anchored): the limbs follow the root through 15 AnimationConstraints (plus 14 BallSocketConstraints, 19 NoCollisionConstraints, 1 RigidConstraint per accessory). About 224 instances per rig (54 Attachments, 70 Vector3Values, 15 WrapTargets, 6 NumberValues, a HumanoidDescription with 6 BodyPartDescriptions, FaceControls, a face Decal).
- UpperTorso and LowerTorso are CanCollide true on all six except Fairgoer4's (report 125 made his false; buglist #64 covers the other five). A client-local clone must switch them off too.
- A tap on the Keeper opens the stall (ActionBubble.onTap puts Hub.People.Keeper in the ray's include list); nothing else taps a rig.

2A.2 Who drives them: Client.FairLife (src-mirror/StarterPlayer/StarterPlayerScripts/Client/FairLife.luau), for all six, by tag
- FairClient starts it (FairLife.init), calls FairLife.onRender every frame and FairLife.onSecond once a second. init() finds every Model tagged FairNpc (Content.Tags.FairNpc), stores home = model:GetPivot() (the Edit pivot IS the run-time place), loads Balance.NpcAnimations onto each Animator (Idle 507766388 looped at its own random phase; emotes Wave 507770239, Cheer 507770677, Point 507770453 play once over Idle), and sets DisplayName: Host "Hattie Marrow", Keeper "Pip Furrow", fairgoers Content.FairGrowers[GrowerIndex].name (Fern, Theo, Mabel), nothing for Fairgoer4 (NameDisplayStuds 50).
- All motion is client-local `model:PivotTo` on that client's own copy; no server script mentions People, Fairgoer or FairNpc (grepped), and other players never see it.
- Host: appears at the player's patch Gate.HostMark and waves with a line (greetAt, from PatchView "HostWelcome", Notify "HostWelcomeBack", Season intro; held Balance.Npc.GreetHoldSeconds 20); strolls 4 studs along the mark's look with Point (comeBackStroll, from GoalPicker); fades to Podium.PodiumMark (42.5, 1.1, -12) for the weigh-off call and winners (toPodium, homeFromPodium, sayPriority, from Podium); says season lines on the stage (stageLine, FairEvents) and ribbon/best lines (WeighIn). Fade 0.3 s.
- Keeper: waves and says KeeperHello or KeeperNewVariety when the player comes within WaveStuds 20 (flat) of her home (onSecond), KeeperCart when the cart arrives (SeedCart), KeeperThanks after a purchase (Stall).
- Fairgoers: turn to watch a landing within WatchRadiusStuds 45 of the platform top for WatchSeconds 4 (WeighIn calls FairLife.watch), then return to home; cheer on a personal best or record (FairLife.cheer from WeighIn and Podium). Fairgoers 1-3 stand 18, 23 and 29 studs from the platform top so they turn; Fairgoer4 is about 74 studs away and never does.
- Speech: only fixed Content lines through TextChatService:DisplayBubble on the Head (LineGapSeconds 6, a head behind the HUD row waits up to 4 s); keys HostWelcome, HostWelcomeBack, HostRibbon, HostBest, HostComeBack, HostCall, HostWinners, HostSeasonOpen, HostSeasonIntro, HostGoldenHour, HostFirstFrost, HostHarvestMoon, HostLanternNight, KeeperHello, KeeperCart, KeeperThanks, KeeperNewVariety. The fairgoers have no line of their own.
- Ambient in the same module: BuntingLine* parts under Hub.Decor sway 1 degree; every PointLight under Map (18) breathes +-0.15 Brightness over 3 s, boosted by Season.LanternNightBrightness at Lantern Night; DriftLeaves emitters on Hub.LeafSource, FairPaths.LeafSourceWest and LeafSourceEast; the fair ambience loop at ScalePlatform.

2A.3 The countryside movers: Client.CountrysideLife (all client-local, pooled, distance-gated: AnimateWithinStuds 300, MaxNearMovers 10; sails and balloon always run)
| MoverKind | Count | Models (parts) and positions (x, y, z) |
|---|---|---|
| Cow | 4 | Cow_01 (-160, 0, -190), Cow_02 (-148, 0, -172), Cow_03 (-130, 0, -186), Cow_04 (-138, 0, -150), 3 parts each: graze, head dip every 6-9 s, turn every 30-60 s |
| Duck | 3 | Duck_1 (9, 0, -157), Duck_2 (-9, 0, -152), Duck_3 (-9, 0, -162), 1 part each, on DuckLoop (a loop of 6 points round (-3, -157), 1 stud/s) |
| Corn | 4 | Corn_E1 (66, 0, -75), Corn_E2 (66, 0, 75), Corn_W1 (-66, 0, -75), Corn_W2 (-66, 0, 75), 1 part each, sway 2 degrees (gusts 5) |
| Scarecrow | 2 | Scarecrow_01 (-150, 0, 130), Scarecrow_02 (40, 0, 160), 3 parts each, hat sway 3 degrees |
| Tractor | 1 | Tractor (12, 0, -116), 5 parts, on TractorRoute (12, -116) <-> (64, -116) at 3 studs/s with 4 s pauses and CartDust |
| Sails | 1 | Windmill (360, 24, 155), 6 parts, one turn per 20 s |
| Balloon | 1 | HotAirBalloon (650, 150, 0), 4 parts, a lap per 480 s |
| (flock, no model) | 7 birds | Bird1..7 clones of Assets.Props.Bird in ClientFx.Country, on BirdLoop (6 points from (-180, -140) to (60, -200)), 12 studs/s, pause 40-60 s |
- 16 CountryMover tags (Cow 4, Corn 4, Duck 3, Scarecrow 2, Tractor 1, Sails 1, Balloon 1). The static Countryside holds 236 parts (Near 177, Middle 42, Far 17). Fx: ChimneySmoke at each ChimneyTop, PondRipple on the ducks, DriftLeaves, CartDust.

2B. THE SIX PRIZE BEDS: Workspace.Map.FestivalField.PrizeBeds.Bed1..Bed6 (Model, tag PrizeBed, BedIndex 1..6, OwnerUserId 0 until a grower claims it; 4 parts each)
| Bed | Soil centre (x, y, z), 24 x 1 x 24, top y 1 (Box fidelity) | Soil extent | TendAnchor 2 x 2 x 1 (transparent, CanCollide false) | BedSign union 6 x 3 x 0.4 | Sign faces |
|---|---|---|---|---|---|
| Bed1 | (116, 0.5, -129) | south row: x 104..128, z -141..-117 | (116, 2.5, -142) | (108, 2, -142) | -Z, toward the BedWalk |
| Bed2 | (146, 0.5, -129) | x 134..158, z -141..-117 | (146, 2.5, -142) | (138, 2, -142) | -Z |
| Bed3 | (176, 0.5, -129) | x 164..188, z -141..-117 | (176, 2.5, -142) | (168, 2, -142) | -Z |
| Bed4 | (116, 0.5, -165) | north row: x 104..128, z -177..-153 | (116, 2.5, -152) | (108, 2, -152) | +Z (rotated 180), toward the BedWalk |
| Bed5 | (146, 0.5, -165) | x 134..158, z -177..-153 | (146, 2.5, -152) | (138, 2, -152) | +Z |
| Bed6 | (176, 0.5, -165) | x 164..188, z -177..-153 | (176, 2.5, -152) | (168, 2, -152) | +Z |
- BedFence: UnionOperation 24 x 1.5 x 24 at (bx, 1.75, bz) (top y 2.5), CollisionFidelity PreciseConvexDecomposition, CanCollide true: a ring about 1 stud thick on the soil's perimeter with corner posts, open on the walk side between x bx-3 and bx+3 (measured: solid x 105..113 and 119..127 plus posts at 104 and 128 on Bed1's walk-side rows, a 6-stud gap centred on bx; the north row mirrors in z).
- TendAnchor holds the ProximityPrompt `TendPrompt` (ActionText "Tend", ObjectText "", Style Custom, KeyboardKeyCode E, MaxActivationDistance 12, HoldDuration 0, Enabled false: the client enables its own).
- BedSign holds SurfaceGui `SignGui` (Face Front, CanvasSize 800 x 600, LightInfluence 0.2, AlwaysOnTop false, MaxDistance 0) with TextLabels `OwnerLabel` (size 0.92 x 0.64 of the canvas, TextSize 76) and `DaysLabel` (0.92 x 0.19, TextSize 44); both empty in Edit, written by SeasonService (the empty bed reads "Prize bed" / "Plant it here" in play). The four parts of a bed are Soil, BedFence, BedSign and TendAnchor.
- Field context: BedWalk (138, 0.5, -147) 104 x 1 x 8 (x 86..190, z -151..-143); FieldPath (90, 0.5, -104.5) 8 x 1 x 93 (x 86..94, z -151..-58); the bare ground round the beds is Terrain at y 0.02. Halloween JackPile_1..4 stand in the gaps at (131, -137), (161, -137), (131, -157), (161, -157) (4 x 2.5 x 4); the PrizeRaceBoard / WeekRaceBoard posts are at (99.5, -116) and (99.5, -96), HayBench_1..2 at (100, -126) and (100, -134).
- THE TRAIL DOES NOT FOLLOW FieldPath. In the open dressing the planner cuts diagonally across the open Terrain from the gate (87, -56) to the gap between Bed1 and Bed2 at x about 130 (P3 gate -> Bed3: ... (101, -76) (115, -95) (129, -114) (130, -124) (130, -136) (130, -145), then east along the BedWalk to (176, -142)), and Bed1's route runs down the strip x 96..103 to (102, -142). So the gaps and the strip west of Bed1 are Trail corridors. (78 routes: for each bed the 7 starts of its own patch and 6 walk starts, all planned Success.)
- Clear standing spots for a tending grower (feet on Terrain y 0.02 unless marked; each looks at the bed centre; "Trail" is the distance to the nearest of the 78 bed routes, must be 4 or more; 3-wide body free; no decor or JackPile footprint within 1.5; all verified):
| Bed | Spot (x, z) | Where | Trail | Yaw to the bed centre |
|---|---|---|---|---|
| Bed1 | (116.0, -115.0) | rear, 2 studs beyond the soil | 10.8 | 0 |
| Bed1 | (98.0, -130.0) | west strip, 6 beyond; marginal | 4.3 | -93 |
| Bed1 | (120.0, -143.0) | walk side, on the BedWalk (y 1.0), 4.1 from the TendAnchor; marginal | 4.1 | 164 |
| Bed2 | (160.0, -129.0) | east gap | 16.3 | 90 |
| Bed2 | (146.0, -115.0) | rear | 15.7 | 0 |
| Bed3 | (162.0, -129.0) | west gap | 16.4 | -90 |
| Bed3 | (190.0, -129.0) | east side | 19.1 | 90 |
| Bed3 | (176.0, -115.0) | rear | 27.0 | 0 |
| Bed3 | (180.0, -143.0) | walk side (y 1.0); marginal | 4.1 | 164 |
| Bed4 | (102.0, -165.0) | west side | 18.2 | -90 |
| Bed4 | (130.0, -165.0) | east gap | 18.6 | 90 |
| Bed4 | (116.0, -179.0) | rear | 27.0 | 180 |
| Bed4 | (120.0, -151.0) | walk side (y 1.0); marginal | 4.1 | 16 |
| Bed5 | (132.0, -165.0) | west gap | 17.7 | -90 |
| Bed5 | (160.0, -165.0) | east gap | 15.3 | 90 |
| Bed5 | (146.0, -179.0) | rear | 27.0 | 180 |
| Bed6 | (162.0, -165.0) | west gap | 15.0 | -90 |
| Bed6 | (190.0, -165.0) | east side | 19.1 | 90 |
| Bed6 | (176.0, -179.0) | rear | 27.0 | 180 |
| Bed6 | (180.0, -151.0) | walk side (y 1.0); marginal | 4.1 | 16 |
  Bed1's east gap (131, -129) and Bed2's west gap are NOT clear: the Trail threads that gap (0.6 from a route). Bed5 has no walk-side spot (the Trail runs along it). The flank and rear spots stand 14 studs from their bed's soil centre, so a 20-stud giant (radius 10) leaves 4 studs between its skin and the spot; flank spots are 18 studs and rear spots 32 studs from the BedWalk's centre line. Facing: the Prize sits at the soil centre.
- Weigh-in cone for the field: every bed is outside it except a sliver: Bed3's nearest corner (188, -117) is inside the cone's edge (z -118.3 at x 188) by 1.3 studs of z; a standing NPC (5.2 studs tall) is under the 8-stud rule anyway.

2C. STROLL LOOPS FOR FAIRGOERS (client-local ghosts walking the walks and the green; five closed loops, every leg proved)
Method per leg: the planner from leg start to leg end must plan Success with a path no longer than 1.03 x the straight leg (it is 1.000 on every leg below), the centre line must cross no collidable part (chord 0.5 or more), the 2 x 5 x 2 body must sweep it without a hit; clear width = the widest of 2..6-stud probes that fits at every sample (every 2 studs). The planner takes a coarse detour on one long straight leg (a 65-stud leg on the south green planned 69 studs, 6.1 percent over, with a 10.5-stud sideways wander; the same line as two 32-stud legs is straight), so every leg below is 30 studs or less. Walk time = length / 16 (WalkSpeed 16); at a stroll pace of 8 studs/s double it. L1 to L4 were run in the pre-opening, open and Halloween dressings (identical results: Success on every leg, worst ratio 1.000, no chord, no body hit); L5 in the open and Halloween dressings (it needs the open gate).
| Loop | Waypoints (x, z), closed (the last joins the first) | Length | Time at 16 (at 8) | Min gate opening | Min CustomerMark | Min cone margin | Min cart sweep | Narrowest clear width | Nearest non-colliding decor |
|---|---|---|---|---|---|---|---|---|---|
| L1 North Walk and Records | (-30, -41.5) (-22, -41.5) (3, -41.5) (28, -41.5) (43, -41.5) (43, -31) (18, -31) (-7, -31) (-30, -31) | 167.0 | 10.4 s (20.9 s) | 7.0 (Patch2 plane) | 29.7 | 11.6 | 43.6 | 4+ | 3.9 (Podium.Plate2) |
| L2 Stall plaza | (-28, -12) (-28, -3.5) (-28, 8) (-10, 8) (-10, -12) | 76.0 | 4.8 s (9.5 s) | 36.7 | 5.5 | behind the camera | 6.7 | 6+ | 2.5 (Green_PumpkinCluster_West) |
| L3 South Walk | (-30, 41.5) (-6, 41.5) (18, 41.5) (43, 41.5) (43, 31) (18, 31) (-7, 31) (-30, 31) | 167.0 | 10.4 s (20.9 s) | 7.0 (Patch5 plane) | 29.7 | 11.6 | 13.8 | 4+ | 2.5 (Green_PumpkinCluster_South) |
| L4 Stage south flank | (34, 20) (44, 27) (54, 34) (47, 39) (40, 33) (34, 27) | 57.7 | 3.6 s (7.2 s) | 9.5 (Patch6 plane) | 70.0 | 7.8 | 67.0 | 6+ | 2.5 (Green_PumpkinCluster_SE) |
| L5 Field path (open dressing only) | (89, -62) (89, -92) (89, -122) (89, -140) (91.5, -140) (91.5, -122) (91.5, -92) (91.5, -62) | 161.0 | 10.1 s (20.1 s) | 41.3 | 136.6 | 9.2 | 142.9 | 5+ | 27.5 |
Stops worth a pause: L1 (-22, -41.5) the Records Board front, facing -Z (yaw 0), 4.25 studs off the board frame; L1 (43, -41.5) the Patch 3 front; L3 (-6, 41.5) and (43, 41.5) the Patch 5 and Patch 6 fronts, facing +Z (yaw 180); L2 (-28, -3.5) the stall front facing -X (yaw 90), 7.8 from the CustomerMark; L4 (44, 27) beside the growers' row, facing the platform; L5 (89, -62) the arch, facing -Z. The stall, the Records Board and the fronts of Patches 2, 3, 5 and 6 are covered. The fronts of Patches 1 and 4 (cx -44, openings x -50..-38) lie west of the loops' x -30 end: a connector between the lanes west of x -34 would pass within a stud of the LanternPosts at (-35, +-35). The lanes z +-41.5 themselves are free end to end (report 125's sweeps: x -98..93), so a there-and-back stroll on the lane reaches them.
Per-leg proof (leg = from -> to; length studs | planner waypoints, path / straight | centre-line chord | 2-wide / 4-wide body | clear width):
L1: 1 (-30,-41.5)->(-22,-41.5) 8.0 | 3, 1.000 | 0.00 | clear/clear | 6+ ; 2 (-22,-41.5)->(3,-41.5) 25.0 | 8, 1.000 | 0.00 | clear/clear | 6+ ; 3 ->(28,-41.5) 25.0 | 8, 1.000 | 0.00 | clear/clear | 4+ ; 4 ->(43,-41.5) 15.0 | 5, 1.000 | 0.00 | clear/clear | 6+ ; 5 ->(43,-31) 10.5 | 4, 1.000 | 0.00 | clear/clear | 6+ ; 6 ->(18,-31) 25.0 | 8, 1.000 | 0.00 | clear/clear | 6+ ; 7 ->(-7,-31) 25.0 | 8, 1.000 | 0.00 | clear/clear | 6+ ; 8 ->(-30,-31) 23.0 | 7, 1.000 | 0.00 | clear/clear | 6+ ; 9 ->(-30,-41.5) 10.5 | 4, 1.000 | 0.00 | clear/clear | 6+. Planner Success 9 of 9, 55 planner waypoints.
L2: 1 (-28,-12)->(-28,-3.5) 8.5 | 4, 1.000 ; 2 ->(-28,8) 11.5 | 4, 1.000 ; 3 ->(-10,8) 18.0 | 6, 1.000 ; 4 ->(-10,-12) 20.0 | 7, 1.000 ; 5 ->(-28,-12) 18.0 | 6, 1.000; every leg chord 0.00, clear/clear, width 6+. Planner Success 5 of 5, 27 waypoints.
L3: 1 (-30,41.5)->(-6,41.5) 24.0 | 7, 1.000 | width 6+ ; 2 ->(18,41.5) 24.0 | 7 | 5+ ; 3 ->(43,41.5) 25.0 | 8 | 4+ ; 4 ->(43,31) 10.5 | 4 | 6+ ; 5 ->(18,31) 25.0 | 8 | 6+ ; 6 ->(-7,31) 25.0 | 8 | 5+ ; 7 ->(-30,31) 23.0 | 7 | 6+ ; 8 ->(-30,41.5) 10.5 | 4 | 6+; every leg ratio 1.000, chord 0.00, clear/clear. Planner Success 8 of 8, 53 waypoints.
L4: 1 (34,20)->(44,27) 12.2 | 5 ; 2 ->(54,34) 12.2 | 5 ; 3 ->(47,39) 8.6 | 4 ; 4 ->(40,33) 9.2 | 4 ; 5 ->(34,27) 8.5 | 4 ; 6 ->(34,20) 7.0 | 3; every leg ratio 1.000, chord 0.00, clear/clear, width 6+. Planner Success 6 of 6, 25 waypoints.
L5 (open dressing, and again in the Halloween dressing: same result): 1 (89,-62)->(89,-92) 30.0 | 9 ; 2 ->(89,-122) 30.0 | 9 ; 3 ->(89,-140) 18.0 | 6 ; 4 ->(91.5,-140) 2.5 | 2 ; 5 ->(91.5,-122) 18.0 | 6 ; 6 ->(91.5,-92) 30.0 | 9 ; 7 ->(91.5,-62) 30.0 | 9 ; 8 ->(89,-62) 2.5 | 2; every leg ratio 1.000, chord 0.00, clear/clear, width 5+ or 6+. Planner Success 8 of 8, 52 waypoints. (Lanes at x 88 and x 88.5 are not as good: one 30-stud leg plans 1.13 to 1.15 times the straight line, because the lantern-string posts at x 85 narrow the path.)
Findings the loops make visible:
- The cone and the walks' east end. The cone's edge crosses the North Walk's lane z -41.5 at x 78.3 (margin 2.4 at x 74) and the South Walk's mirror, so the loops end at x 43 (11.6 clear) and the lanes are clear of the cone to x 74. The FestivalPath mouth (x 86..94, z -45) and the Glasshouse path mouth are INSIDE the cone (at x 90 the cone half-width is 49.7); the field itself (z -58 and beyond) is outside, so L5 starts at z -62 (9.2 clear) and a stroller reaches the arch from inside the field.
- The loops share the player's Trail corridors, which cannot be avoided: every Trail route runs along the walks and across the green. Share of each loop within 4 studs of a gate-front/ArrivalPoint -> CustomerMark/ViewMark route: L1 73 percent, L2 85, L3 65, L4 61; L5 is 43 percent within 4 studs of a bed route (0 of the stall/podium routes). Keep-clear rule 3 (NPCs 4 studs or more from every trail route) can hold only for NPCs that stand still.
- Nearest gate-front points (cx, +-45): L1 and L3 pass 3.5 studs from them (7.0 from the opening planes); L4 6.8; L2 34.6; L5 48.2.

2D. A CROWD AT THE STAGE (watching the weigh-off)
Ten standing spots, feet y 1.0 (GreenFloor or StageYard), each facing the ScalePlatform centre (46, 0). All have a 3-wide body free (nine of ten also 4-wide; C9 is 3-wide only), at least 2 studs outside the cone (perpendicular, margin column), 4.5 studs or more from every route of the REQUIRED family (the d4-98 126-route set's stall and podium halves: each patch's ArrivalPoint, gate front and five Slot PromptAnchors -> CustomerMark and ViewMark, 84 planner routes), 2 studs or more from non-colliding decor, 3.4 or more from every loop, 4.0 or more from each other, off the podium's viewing floor (x 36..52, z -28..-10).
| Spot | (x, z) | Yaw | To platform | Cone margin | Trail (required family) | Trail (walk family, 150 routes) | Decor | Nearest loop | Group |
|---|---|---|---|---|---|---|---|---|---|
| C1 | (23.0, -5.5) | -103 | 23.6 | 2.2 | 5.4 | 4.2 | 15.8 | 25.5 (L1) | green east lawn, north |
| C2 | (26.0, -9.0) | -114 | 21.9 | 3.4 | 4.5 | 3.7 | 15.3 | 22.0 (L1) | green east lawn, north |
| C3 | (29.5, 10.0) | -59 | 19.3 | 2.2 | 4.9 | 1.7 | 10.5 | 11.0 (L4) | green east lawn, south |
| C4 | (30.5, 14.5) | -47 | 21.2 | 5.3 | 4.6 | 0.1 | 6.0 | 6.5 (L4) | green east lawn, south |
| C5 | (46.5, 22.0) | 1 | 22.0 | 2.2 | 7.4 | 0.0 | 12.1 | 5.5 (L4) | south flank |
| C6 | (50.0, 25.5) | 9 | 25.8 | 3.1 | 9.7 | 0.0 | 8.5 | 4.7 (L4) | south flank |
| C7 | (54.0, 29.0) | 15 | 30.1 | 3.7 | 12.5 | 0.3 | 4.5 | 4.1 (L4) | south flank |
| C8 | (58.0, 32.5) | 20 | 34.6 | 4.3 | 15.4 | 0.7 | 4.0 | 4.3 (L4) | south flank |
| C9 | (46.0, -29.5) | 180 | 29.5 | 8.7 | 5.3 | 0.2 | 2.2 | 3.4 (L1) | north flank (north of the podium) |
| C10 | (50.0, -30.0) | 172 | 30.3 | 6.8 | 9.0 | 2.4 | 2.0 | 7.1 (L1) | north flank |
- The "walk family" column is every start on the walks at x -99..93 every 12 (z +-41.5, +-44.5) and the seven points report 122 names (the d4-98 "walk" family, 75 starts to the stall and the podium = 150 routes). That family blankets the stage yard (routes from the far east end of the south walk cross its south half), so no spot near the stage can be 4 or more from all of it; I give the column so that nobody reads the required-family figure as more than it is.
- Why there is little room near the stage. The REQUIRED-family routes to the podium ViewMark (37, 1.1, -19) and to the stall fill x 33..46 for z 12..32 and x 34..44 for z -26..-10; the cone takes the middle; the free cells (3-wide body free, 2 outside the cone, 4.5 from the routes, 2 from decor) lie in four patches: the green's east lawn (x 20..32, z 11..19 and z 20..36 west of the SE pumpkin cluster, x 20..30 z -9..-4), the south-east yard (x 46..62, z 22..35), the north-east yard (x 46..62, z -36..-29) and a strip at x 30..34, z -34..-28. 1,838 half-stud cells qualified; the ten above are a spread of them.
- THE MEASUREMENT (the cone is not the shot). The cone in the architecture is a 35-degree half-angle, which is the camera's VERTICAL half field of view; the real horizontal half field is 51.2 degrees at 16:9 and 56.5 at 844 x 390. And the game's camera is not at the mark: it sits at mark - LookVector x 0.5 x D (D = the pumpkin's diameter), so for D 20 the eye is at (9, 14.3, 0). I projected a 2 x 5.2 x 2 body at every spot through that camera (FieldOfView 70, looking at the midpoint of the landing and the display) for D 4, 8, 14 and 20 at both aspect ratios, and tested its screen rectangle against the pumpkin's, the display's and the platform's:
  - Not one of the ten spots overlaps the pumpkin, the ScaleDisplay or the ScalePlatform in any of the eight shots. BLOCKS: none.
  - They are IN the frame, as small figures along the lower flanks, not out of it: C5..C8 at u +0.44..+0.67 (16:9; +0.36..+0.55 at 844 x 390), v -0.61..-0.21; C9 and C10 at u -0.87..-0.46 (both aspects), v -0.62..-0.28. For D 20 the pumpkin's rectangle spans u -0.30..+0.30 (16:9) and v -0.64..+0.32, so the nearest figure (C5) is 0.14 of the half-width clear of it; at 844 x 390 (pumpkin u -0.25..+0.25) C5 is 0.11 clear.
  - The green-lawn spots sit at the very bottom: their feet are below the frame in every shot and only their heads reach its lower edge (head tops at v -0.6 to -0.9): C3 and C4 at every D (u +0.28..+0.97), C2 at D 8, 14 and 20, C1 at D 20 only (C1 is out of frame at D 4, 8 and 14, C2 at D 4).
  - The capture 02b in 2F is the D 14 shot with ten stand-ins on these spots.

2E. HEADROOM
Map parts by zone against their lines (Edit; pre-opening / open / Halloween dressing). The architecture's cap of 880 for the whole Map (hard limit 1,200) binds before the zone caps do.
| Zone (Workspace.Map.) | Pre-opening | Open | Halloween | Cap | Spare (worst) |
|---|---|---|---|---|---|
| Hub | 199 | 199 | 199 | 200 | 1 |
| Patches | 269 | 269 | 269 | 270 | 1 |
| FairPaths | 34 | 34 | 34 | 35 | 1 |
| Ground | 1 | 1 | 1 | 1 | 0 |
| MorePatches | 15 | 15 | 15 | 16 | 1 |
| MarketLane | 7 | 7 | 7 | 8 | 1 |
| GlasshouseGarden | 11 | 11 | 11 | 12 | 1 |
| FestivalField | 55 | 55 | 66 | 75 | 9 |
| Countryside.Near | 177 | 177 | 177 | 230 | 53 |
| Countryside.Middle | 42 | 42 | 42 | 70 | 28 |
| Countryside.Far | 17 | 17 | 17 | 30 | 13 |
| TOTAL under Map | 827 | 827 | 838 | 880 | 42 (53 outside Halloween) |
- 104 of the Hub's 199 parts are the six NPC rigs (17-18 each); the Hub has one part to spare, so no server-side rig can join Hub.People. Any new server-side person needs a zone with room: FestivalField 9 (20 outside Halloween), the Countryside zones, or the global 42-53. One R15 rig is 17-18 parts and about 224 instances.
- Runtime, server: Drop 4's budget ≤ 222 (not measured here). In play, 5 parts of the Map move to ServerStorage while a patch is claimed (Map 822 in the sessions).
- Client-local parts in a play session (the 100-part line; BaseParts under Workspace.ClientFx, the character not counted):
  - Session 1 (pre-opening, solo, the Trail showing): 26 at the first read, 33 afterwards = Proxies 2, Trail 5, Podium 19, Country 7.
  - Session 2 (open, fair evening 1): 26 (Country 0 at that moment); 23 emitters enabled, combined Rate 32/s; PointLights 19.
  - Session 3 (WORST DRESSING measured: Halloween set + Lantern Night, solo): 49 samples over 25 s, maximum 33 (Proxies 2, Trail 5, Weigh 0, Pool 0, Podium 19, Country 7); emitters enabled at most 20, combined Rate at most 23/s; PointLights 19 (the 18 lamps plus the podium light); EventGrade present, SkyKind "lanternnight".
  - So the place stands at 33 of 100, 67 spare. With the Trail at Balance.Trail.MaxDots 16 instead of 5 it would be 44. A client-local R15 clone costs 17 parts each (three fit in the 67 with 16 over), plus about 224 instances, a Humanoid and an Animator each.

2F. CAPTURES FOR THE LOADING SCREEN'S CARDS
Folder: T-Interactive/games/giant-pumpkin/reports/v2/140-world-captures/ (absolute: C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\games\giant-pumpkin\reports\v2\140-world-captures\). Ten JPEGs, quality 88, each 2556 x 1153 (the whole 3D viewport of a maximised Studio, 1:1 from PrintWindow, nothing resized or retouched).
How they were taken, and why in play mode:
- Tools: world/d4-62-capture-jpg.ps1 with -Crop "10,174,2566,1327" (today's layout has no Toolbox panel; the script's default crop assumes one and would cut 284 px off the left), after world/d4-93-front-studio.ps1 fronted Studio (it had been minimised; without that the viewport does not redraw); the previous foreground window (handle 5114262) was put back at the end. The MCP's screen_capture was not used.
- Two play sessions in Memory mode (Dev clocks below), not Edit frames: the Edit viewport draws StarterGui's HUD over every frame, and hiding it would mean flipping six ScreenGuis in a Team Create place and trusting a restore, while a play frame is the client's own render (EventGrade, lantern boost, sky FX, the animated NPCs, birds, balloon, windmill sails) and changes nothing in Edit. Server side the only additions were temporary objects under Workspace.WB140Demo (six demo Prize pumpkins in the Prize palette #f5a43a / #e08b25 at diameters 8.1, 14.8, 20, 3.5, 12 and 5 in Bed1..Bed6; a D 14 pumpkin on the ScalePlatform; ten Fairgoer clones with Idle playing as the crowd stand-ins; in session 2 the six pumpkins carry Templates.LanternFaces faces smile, wink, stars, kitty, wow, sleepy) and the player's character parked at (0, 600, 0). Client side every PlayerGui ScreenGui, the core GUI and CoreGui.TopBarApp were disabled, ClientFx.Proxies and Trail were emptied, and a RenderStepped binding at Last priority held the camera (Scriptable, FOV 70), because the game's arrival moment sets the camera back to Custom a few seconds after joining.
- Everything ended with the play sessions. After them (asserted): fingerprint 4189678881, swap-contract hash 4049103556, the six StarterGui ScreenGuis Enabled true, Workspace.Camera back at the audit pose (drift 0.00000, Scriptable, FOV 70), Lighting unchanged, DevSeasonClock removed, no WB140 object left, Studio in Edit.
| File | Session and Dev clock | Camera eye -> look-at | What it shows |
|---|---|---|---|
| 01a-prize-field-entrance.jpg | 1: 1792773600 (Fri 23 Oct 16:40 UTC, open, no evening) | (90, 6.5, -43.5) -> (97, 7.5, -125) | THE PRIZE PUMPKIN FIELD FROM ITS ENTRANCE: the open FieldArch and its sign "Prize Pumpkin Field", the FieldPath, the glowing lantern string, both race boards, three demo giants beyond the corn border, the countryside behind. |
| 01b-prize-field-beds.jpg | 1 | (91, 6.5, -147) -> (160, 7, -147) | The BedWalk under the lantern garland with the six demo giants (D 8.1, 14.8, 20 on the right; 3.5, 12, 5 on the left) in their fenced beds, the "Prize bed / Plant it here" signs, the windmill hill at the far right. |
| 02a-stage-weigh-in.jpg | 1 | (12.0, 14.2, 0) -> (49.2, 15.1, 0) | THE STAGE AT A WEIGH-IN: the game's own weigh-in camera for a D 14 pumpkin (WeighIn.beginFull: the mark pulled back 0.5 x D, aimed at the midpoint of the landing and the display), the demo giant on the platform, the Players' record display, the podium with Theo, Mabel and Fern's pumpkins, the Host, the growers, bunting poles at both edges. |
| 02b-stage-weigh-in-crowd-standins.jpg | 1 | same as 02a | The same shot with ten stand-ins on C1..C10 (2D). None touches the pumpkin, the display or the platform. N and S flank figures are small, at the lower left and right; C3 and C4 (the green lawn, 18-20 studs from the camera) are the two large heads at the lower right edge: drop them if the shot should stay clean. |
| 03-green-and-stall.jpg | 1 | (-6, 9, 17) -> (-38, 4.5, -2) | THE GREEN WITH THE STALL: the Seed Stall, the Fair Records board (right), lamp posts, hay and picnic decor, the flower border, bunting, the countryside arches, a hot-air balloon. |
| 04-windmill-hill.jpg | 1 | (312, 30, 128) -> (359, 36, 154) | THE WINDMILL HILL: the windmill on its terraced hill (its sails turn once per 20 s), autumn trees, hills behind. |
| 05a-field-entrance-lantern-night.jpg | 2: 1792973310 (Mon 26 Oct 00:08:30 UTC: Halloween dressing, Lantern Night, EventGrade tint 255, 239, 218, SkyKind "lanternnight") | same as 01a | THE FIELD AT LANTERN NIGHT, entrance: the arch in its orange and purple garland with hanging lanterns, a balloon in the sky. |
| 05b-field-beds-lantern-night.jpg | 2 | (112, 6.5, -147.5) -> (133, 8, -128) | THE FIELD AT LANTERN NIGHT, the best card frame: a smiling Jack-o'-Lantern Prize (Face_smile, Neon) glowing beside the BedWalk, more lantern faces behind, the garland's lanterns, the windmill hill far off. The garland's nearest lantern is large at the top left; an eye further along the walk trims it. |
| 05c-green-and-stall-lantern-night.jpg | 2 | same as 03 | The green at Lantern Night: the warmer grade, drifting motes, a bird flock, the fair's people in their costume hats (the purple hat at the right is Fairgoer4's). |
| 06-people-host-and-growers-halloween-reference.jpg | 2 | (33, 7.5, 21) -> (58, 5.5, 17) | Reference for 4.1's people: the Host (witch hat) on the stage deck and the three growers in costume hats at their trolleys, as the client shows them. |
Suggested pairing (the experience-designer and the Game Master choose): Prize Pumpkin Season 01a and 01b; the weigh-off 02a; the fair, stall and Records 03; Kite Hill or the windmill hill 04 (the windmill also shows in 01b, 02a, 05b); Lantern Nights 05a and 05b. Caveats: the pumpkins are demo objects in the Prize palette with the face tinted out in session 1; the BedSigns show the server's empty-bed text; the weigh-in frames have no overlay, banner or count (those are GUI); the Hub's six rigs are the live ones.

2G. THE NUMBERS AS DATA (Luau literals for the scripter; feet y 1.0 on the walks, yards and the green, y 0.02 on bare Terrain; a rig's pivot y = feet y + 3.03 puts its soles on the floor; yaw as in the conventions: CFrame.Angles(0, math.rad(yaw), 0))
```lua
local Loops = { -- (x, z) waypoints, each loop closed; every leg planned straight by the Trail's agent; walk 16 studs/s
	L1_NorthWalkRecords = { { -30, -41.5 }, { -22, -41.5 }, { 3, -41.5 }, { 28, -41.5 }, { 43, -41.5 }, { 43, -31 }, { 18, -31 }, { -7, -31 }, { -30, -31 } },
	L2_StallPlaza = { { -28, -12 }, { -28, -3.5 }, { -28, 8 }, { -10, 8 }, { -10, -12 } },
	L3_SouthWalk = { { -30, 41.5 }, { -6, 41.5 }, { 18, 41.5 }, { 43, 41.5 }, { 43, 31 }, { 18, 31 }, { -7, 31 }, { -30, 31 } },
	L4_StageSouthFlank = { { 34, 20 }, { 44, 27 }, { 54, 34 }, { 47, 39 }, { 40, 33 }, { 34, 27 } },
	L5_FieldPath = { { 89, -62 }, { 89, -92 }, { 89, -122 }, { 89, -140 }, { 91.5, -140 }, { 91.5, -122 }, { 91.5, -92 }, { 91.5, -62 } }, -- only while the field is open
}
local CrowdSpots = { -- { x, z, yaw }, each looks at the ScalePlatform centre (46, 0)
	{ 23.0, -5.5, -103 }, { 26.0, -9.0, -114 }, { 29.5, 10.0, -59 }, { 30.5, 14.5, -47 }, { 46.5, 22.0, 1 },
	{ 50.0, 25.5, 9 }, { 54.0, 29.0, 15 }, { 58.0, 32.5, 20 }, { 46.0, -29.5, 180 }, { 50.0, -30.0, 172 },
}
local BedSpots = { -- [bed] = { { x, z, yaw }, ... } on Terrain (y 0.02) unless named walk; each looks at the bed's soil centre
	[1] = { { 116, -115, 0 } }, [2] = { { 160, -129, 90 }, { 146, -115, 0 } },
	[3] = { { 162, -129, -90 }, { 190, -129, 90 }, { 176, -115, 0 } },
	[4] = { { 102, -165, -90 }, { 130, -165, 90 }, { 116, -179, 180 } },
	[5] = { { 132, -165, -90 }, { 160, -165, 90 }, { 146, -179, 180 } },
	[6] = { { 162, -165, -90 }, { 190, -165, 90 }, { 176, -179, 180 } },
}
local BedSpotsMarginal = { -- 4.1 to 4.3 studs from a Trail route; walk side on the BedWalk (y 1.0), west strip on Terrain
	[1] = { { 98, -130, -93 }, { 120, -143, 164 } }, [3] = { { 180, -143, 164 } }, [4] = { { 120, -151, 16 } }, [6] = { { 180, -151, 16 } },
}
```

---------------------------------------------------------------------------------------------------
APPENDIX. CORE OCCUPANCY MAP (2-stud cells; x -100..100 across, z -52..52 down; NPC rigs ignored)
'#' a collidable part hits a 2 x 5 x 2 body; '+' only a 4 x 5 x 4 body hits; '.' free floor at y 1.0; '^' a raised surface; 'o' lower ground (Terrain); ' ' none.
---------------------------------------------------------------------------------------------------
      x: -100      -90       -80       -70       -60       -50       -40       -30       -20       -10       0         10        20        30        40        50        60        70        80        90        100       
z  -52: ooooooooooooooooo++#+++++++...+++++++#####+++++++...+++++++#####+++++++...+++++++#++ooooooooo.....ooo
z  -50: ++++++++++++++++++########+...+#################+...+#################+...+########+ooooooooo.....ooo
z  -48: ################++########+...+#################+...+#################+...+########+...............oo
z  -46: .................+###.+###+...+###+#########+###+...+###+.........+###+...+###+.###+...............oo
z  -44: ......................+++++...++++++#######++++++...+++++.........+++++...+++++....................oo
z  -42: ...................................................................................................oo
z  -40: ................+##...###...................................###...................##+..............oo
z  -38: ................+##...###...................................###...................##+..............oo
z  -36: ................+++...+++.......##..........................+++....##.............+++..............oo
z  -34: ooooooooooooooooooooooooooooooo.##.................................##..............+#oooooooooooooooo
z  -32: ooooooooooooooooooooooooooooooo....................................................+#oooooooooooooooo
z  -30: ooooooooooooooooooooooooooooooo....................................................+#oooooooooooooooo
z  -28: ooooooooooooooooooooooooooooooo.................+###+...................+###.......+#oooooooooooooooo
z  -26: ooooooooooooooooooooooooooooooo.................+###+...................+###.......+#oooooooooooooooo
z  -24: ooooooooooooooooooooooooooooooo.................+###+...................+###.......+#oooooooooooooooo
z  -22: ooooooooooooooooooooooooooooooo.........................................+###.......+#oooooooooooooooo
z  -20: ooooooooooooooooooooooooooooooo.........................................+###.......+#oooooooooooooooo
z  -18: ooooooooooooooooooooooooooooooo.........................................+###.......+#oooooooooooooooo
z  -16: ooooooooooooooooooooooooooooooo.........................................+###.......+#oooooooooooooooo
z  -14: ooooooooooooooooooo.....................................................+###.......+#oooooooooooooooo
z  -12: ooooooooooooooooooo..............##.....................................+###.......+#oooooooooooooooo
z  -10: ooooooooooooooooooo..............##.................................+########......+#oooooooooooooooo
z   -8: ooooooooooooooooooo........####+....................................+########......+#oooooooooooooooo
z   -6: ooooooooooooooooooo........#####....................................+########+++++.+#oooooooooooooooo
z   -4: ooooooooooooooooooo........#####.......+++......+++++...............#############+..oooooooooooooo##o
z   -2: ooooooooooooooooooo........#####.......###......+###+.....+###+.....#############+..oooooooooooooo##o
z    0: ooooooooooooooooooo........#####.......###......+###+.....+###+.....#############+..oooooooooooooo##o
z    2: ooooooooooooooooooo........#####.......###......+###+.....+###+.....#############+..oooooooooooooo##o
z    4: ooooooooooooooooooo........#####.......+++......+++++..++++#+.......#############+..oooooooooooooo##o
z    6: ooooooooooooooooooo........#####.......................#####+.......+########+++++.+#oooooooooooooooo
z    8: ooooooooooooooooooo........####+........................+#+.........+########......+#oooooooooooooooo
z   10: ooooooooooooooooooo..............##.....................+#+.........+########......+#oooooooooooooooo
z   12: ooooooooooooooooooo..............##................................................+#oooooooooooooooo
z   14: ooooooooooooooooooo................................................................+#oooooooooooooooo
z   16: ooooooooooooooooooo................................................................+#oooooooooooooooo
z   18: ooooooooooooooooooo................................................................+#oooooooooooooooo
z   20: ooooooooooooooooooo................................................................+#oooooooooooooooo
z   22: ooooooooooooooooooooooooooooooo..................+++...............................+#oooooooooooooooo
z   24: ooooooooooooooooooooooooooooooo..................###...............................+#oooooooooooooooo
z   26: ooooooooooooooooooooooooooooooo..................###...............................+#oooooooooooooooo
z   28: ooooooooooooooooooooooooooooooo..................###...............................+#oooooooooooooooo
z   30: ooooooooooooooooooooooooooooooo..................+++...............................+#oooooooooooooooo
z   32: ooooooooooooooooooooooooooooooo....................................................+#oooooooooooooooo
z   34: ooooooooooooooooooooooooooooooo.##.................................##..............+#oooooooooooooooo
z   36: ................+++...+++.......##..........................+++....##.............+++..............oo
z   38: ................+##...###...................................###...................##+..............oo
z   40: ................+##...###...................................###...................##+..............oo
z   42: ...................................................................................................oo
z   44: ......................+++++...+++++.........+++++...+++++.........+++++...+++++....................oo
z   46: .................+###.+###+...+###+.........+###+...+###+.........+###+...+###+.###+...............oo
z   48: ################++########+...+#################+...+#################+...+########+...............oo
z   50: ++++++++++++++++++########+...+#################+...+#################+...+########+ooooooooo.....ooo
z   52: ooooooooooooooooo++#+++++++...+++++++#####+++++++...+++++++#####+++++++...+++++++#++ooooooooo.....ooo
(In the middle band x -100..-64 and 70..100 at z -34..34 the cells are Terrain; the green is x -38..38, the WestYard x -62..-35, the StageYard x 35..66. The solid blocks at x 40..54, z -10..10 are the StageDeck and scale; the '###' blocks at x 44..52, z -28..-10 the Podium; x 66..68 the countryside fence.)

---------------------------------------------------------------------------------------------------
ISSUES:
#1 [MEDIUM]: The Hub has no part budget left for more people
Location: Workspace.Map.Hub (199 of 200); Workspace.Map.Hub.People (104 parts)
Expected: room for 4.1's population. Actual: the six rigs are 104 of the Hub's 199 parts (17-18 each, about 224 instances each) and the Hub has 1 part spare; every other zone has 1 spare except FestivalField (9 in the Halloween dressing, 20 otherwise) and the Countryside zones; the whole Map has 42 spare in the Halloween dressing (53 otherwise) against the 880 cap.
Impact: a server-side rig added to Hub.People breaks the Hub's cap; more than two or three anywhere on the server breaks the Map's.
Fix: architect: put added people client-local (the place stands at 33 of its 100 client-local parts, so three R15 clones of 17 parts fit with 16 over, or a smaller voxel figure), or raise a zone cap on purpose in the next Part Budget table. Clones must set UpperTorso and LowerTorso CanCollide false (buglist #64), use a pivot of floor + 3.03 for sole contact, and not carry the FairNpc tag (FairLife sets up tagged models once at init).

#2 [LOW]: The weigh-in "cone" is the camera's vertical field of view, not its frame
Location: architecture-v2-drop3 B5 keep-clear zone 1; Client.WeighIn.beginFull
Expected: a crowd "outside the cone" is out of the shot. Actual: the cone is 35 degrees each side (the vertical half field of view), the shot's horizontal half field is 51.2 degrees at 16:9 and 56.5 at 844 x 390, and the eye sits at mark - LookVector x 0.5 x D (x 9 for a D 20 pumpkin). All ten crowd spots (2 or more outside the cone) are in the frame at D 8-20 as small figures on the lower flanks and none overlaps the pumpkin, the display or the platform (8 shots measured, capture 02b).
Impact: anyone placed in the stage yard appears in the weigh-in shot; nothing placed outside the cone blocks it.
Fix: architect: decide whether the rule is "never overlap the subject" (met, measured) or "never in frame" (not possible in the stage yard); say which in the 4.1 blueprint.

#3 [LOW]: Keep-clear rule 3 cannot hold for walking NPCs
Location: architecture-v2-drop3 B5 keep-clear zone 3 (NPCs 4 studs or more from every trail route)
Expected: strollers 4 studs from the Trail. Actual: every Trail route runs along the walks and across the green; the loops are within 4 studs of a gate-front/ArrivalPoint -> CustomerMark/ViewMark route for 73 percent (L1), 85 (L2), 65 (L3) and 61 (L4) of their length; L5 is 43 percent within 4 studs of a bed route.
Impact: none for client-local ghost walkers (no collision with the player), but the rule as written would forbid them.
Fix: architect: restrict rule 3 to NPCs that stand still, and keep the crowd spots and bed spots (which meet it) as its examples.

#4 [LOW]: The Prize Pumpkin Field's path mouth is inside the weigh-in cone
Location: Workspace.Map.FairPaths.FestivalPath (x 86..94, z -58..-45) and the walks' east ends (x 78..96)
Expected: a stroll to the field path. Actual: at x 90 the cone half-width is 49.7, so the path's mouth (z -45) is inside it; the lanes z +-41.5 leave the cone at x 74 and L1/L3 end at x 43; L5 enters the field at z -62 (9.2 outside).
Impact: strollers cannot reach the mouth without entering the cone; they can walk the field itself.
Fix: architect: either accept the field path and walks' east ends as the one place strollers may enter the cone, or have them enter the field from inside it (L5 starts at the arch).

#5 [LOW]: The Trail crosses the open ground and threads the gaps between the beds
Location: Workspace.Map.FestivalField (open dressing)
Expected: the Trail follows FieldPath and the BedWalk. Actual: the planner cuts diagonally from the gate (87, -56) across Terrain to the gap between Bed1 and Bed2 at x about 130 (and down the strip x 96..103 for Bed1), 78 routes measured, all Success.
Impact: standing NPCs near Beds 1 and 2 must avoid that gap and the strip west of Bed1 (Bed1 east and Bed2 west have no clear flank spot); the clear spots are in 2B.
Fix: architect: use 2B's table; world-builder can add a Trail blocker across the Bed1/Bed2 gap if a grower must stand there (report 125's method).

#6 [LOW]: d4-90's undo and apply are retired
Location: T-Interactive/games/giant-pumpkin/world/d4-90-install.luau
Expected: a reversible switch. Actual: after the finalize its undo (traced, not run) would unpark all 14 parked pieces at once, destroy SeasonParked, strip ShowWhen from all 22 swap pieces and relabel the world Drop3 over the Drop 4 geometry while passing its own asserts; apply answers "already applied" at Layout Drop4.
Impact: only if somebody runs them; the live swap would then find nothing to swap.
Fix: world-builder (next cycle that touches the file): add a refusal to MODE "undo" and "apply" when no ServerStorage.Drop4Stage and no D4 attribute exists. Game Master: do not run them.

#7 [LOW]: The Game Master's Studio id is stale
Location: the Studio line of this task (73b7c827-a7bd-4eeb-b16d-89d18dce8cca)
Expected: that instance. Actual: gone (Studio was reopened since); the only instance is 754e0097-1180-41ce-9fb8-d2eb8a5377c0 (same place name and placeId; every write asserted GameId and PlaceId).
Impact: none beyond the id; later prompts should carry the new one.
Fix: Game Master: use 754e0097-1180-41ce-9fb8-d2eb8a5377c0 while this Studio session lives.

#8 [LOW]: The pivot of a rig puts its soles 0.16 stud above the floor
Location: Workspace.Map.Hub.People (all six)
Expected: soles on the floor. Actual: soles at floor + 0.16 (pivot floor + 3.19, head-to-sole 4.6).
Impact: none visible from play distance; matters for a clone placed on the ground in a close shot.
Fix: none for the six; clones use floor + 3.03.

WAITING ON AIDEN:
- None

READY FOR REVIEW
