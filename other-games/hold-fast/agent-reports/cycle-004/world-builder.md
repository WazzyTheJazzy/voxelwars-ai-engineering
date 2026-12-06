=== WORLD BUILT ===
Cycle: 4
Studio: be87d6ba-5fed-4ac1-bb26-b39699f84a8d (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-004/world-builder.md
Task: Build Hold Fast M1 "Sail" — Build Order world-builder steps 1, 2, 3 and 4 (4.1-4.8): Lighting/Terrain/collision groups, Shore, HarborCove + BuoyCourse, and the Sloop template. Nothing tagged M2-M6 was built.

BUILD TYPE: fresh
LIGHTING: configured (ClockTime 14.5, Brightness 2.5, Ambient 110,122,135 [#6E7A87], OutdoorAmbient 154,175,194 [#9AAFC2])

ZONES BUILT:
- Map/Shore: 30 parts, 0 lights, openings: none, CameraPoint: yes
- Map/HarborCove: 99 parts, 5 lights (4x LampLight on LampPost1-4, 1x BeamLight on Lighthouse), openings: none, CameraPoint: yes
- Map/BuoyCourse: 27 parts, 0 lights, openings: none, CameraPoint: yes

Terrain (not counted in parts): one Water FillBlock at CFrame.new(0,-24,-350), size (1600,48,1500) — volume 115,200,000 cu studs, covering x -800..800, y -48..0, z -1100..400. No other Terrain.

Collision groups: `Ships` and `Gangplanks` registered; Ships-Gangplanks and Ships-Ships set non-colliding. Ships-Ships also applies to the single Sloop template currently in ServerStorage (no runtime ships yet).

Ship template (ServerStorage, ships-count budget, not in the Workspace total):
- ServerStorage/ShipTemplates/Sloop: 158 BaseParts (153 voxel + 5 functional), 157 RootWelds, 7 selective unions (Quarterdeck, Capstan, Bowsprit, Figurehead, HelmWheel, AnchorRaised, AnchorDropped) — all succeeded, 0 fallbacks. Built at Workspace.TemplateBuild (pivot 300,0,0), verified, then moved to ServerStorage.ShipTemplates.Sloop; Workspace.TemplateBuild destroyed.

Voxel union fallbacks (Workspace.Map + ServerStorage.ShipTemplates): None. Every union (12 PierSections x3, 4 Berth Bollards, 4 Berth Gangplanks, 4 LampPosts, HarbormasterHut, Lighthouse, 8 Decor items, 8 Buoys, 6 Shore Boulders, 7 Sloop selective unions) built as a real union on the first attempt.

TAGGED OBJECTS:
- Berth: 4 (BerthIndex 1-4, on the flattened Bollard core, CanCollide false)
- Gangplank: 4 (BerthIndex 1-4, on the flattened Gangplank core, CanCollide true)
- CourseGate: 4 (GateIndex 1-4; IsFinish true on FinishGate only)
- Checkpoint: 3 (Gate1-3 GateTriggers)
- Goal: 1 (FinishGate GateTrigger)
- Buoy: 8 (GateIndex 1-4, BuoyLeft/BuoyRight per gate; BuoyRight built with variant "White")
- Interactable: 7 (4 HarborCove Bollards InteractKind "Board" + ServerStorage Sloop: HelmPedestal InteractKind "Helm", LadderPort/LadderStarboard InteractKind "Climb")
- CameraPoint: 3 (ShoreCamera, HarborCamera, CourseCamera; ZoneName/FieldOfView/LookAt set per zone)

ASSETS INSERTED:
- None. Everything is voxel-built from ServerStorage.VoxelKit (installed by the Game Master at step 0c) via VoxelBuilder.build, plus hand-placed functional parts (ShipPivots, GateTriggers, colliders, SpawnLocation, CameraPoints, HullRoot/AboardVolume/HelmSeat/ladders on the Sloop). No generate_mesh/generate_procedural_model/generate_material/search_asset/insert_asset calls were made or needed within the M1 scope.

VERIFICATION:
- Unanchored parts: 0, default-named instances: 0 (checked across Workspace.Map and ServerStorage.ShipTemplates)
- Decorative or thin parts with CanCollide=true: 0 (thinSolid list empty; the 6 Boulder unions collide at their real 6x4x6 box, which the architecture accepts — not a "thin" false positive)
- Untagged slabs with CanCollide=false: 0 (phantomSlab list empty)
- Interactive objects inside solid geometry: 4 — Berth1.Bollard inside BollardTrim, Berth2.Bollard inside BollardTrim, Berth3.Bollard inside BollardTrim, Berth4.Bollard inside BollardTrim. By design per the architecture (BoardPrompt has RequiresLineOfSight false); not moved.
- Sealed openings: 0 (M1's Shore/HarborCove/BuoyCourse are open-air; no doorway/passage gaps apply at this milestone, so no point tests were run)
- Tag counts match the tags table: yes — Berth 4, Gangplank 4, CourseGate 4, Checkpoint 3, Goal 1, Buoy 8, Interactable 7, CameraPoint 3, all exact
- Console errors or warnings after build: 1, self-caused and corrected in the same step — an early execute_luau attempt set `SpawnLocation.Decal` (not a valid property; "no decal" only means no Decal child, nothing to set) and errored atomically before creating anything; the very next chunk built HarborSpawn correctly with no residual state. No other errors or warnings appeared in get_console_output after that.
- Screenshot: taken (camera at HarborCove's CameraPoint, 0,30,262, looking at 0,4,180) — the pier, lamp posts, bollards, gangplanks, barrels/crates and two buoys read clearly in daylight; cove arms visible left/right; nothing floats or clips; the harbor looks like the intended sunny voxel toy harbor.

Check chunks run verbatim (outputs pasted below):

Step-2 Shore tops check (own chunk, since the architecture describes the check in prose without a literal snippet for step 2):
```
Seabed top=-48.00 expect=-48.00 ok
BeachMain top=4.00 expect=4.00 ok
BeachUnderPier top=3.00 expect=3.00 ok
BeachWest top=4.00 expect=4.00 ok
BeachEast top=4.00 expect=4.00 ok
ShoreStepWest1 top=3.00 expect=3.00 ok
ShoreStepEast1 top=3.00 expect=3.00 ok
ShoreStepWest2 top=2.00 expect=2.00 ok
ShoreStepEast2 top=2.00 expect=2.00 ok
ShoreStepWest3 top=1.00 expect=1.00 ok
ShoreStepEast3 top=1.00 expect=1.00 ok
WestArmRock top=16.00 expect=16.00 ok
EastArmRock top=16.00 expect=16.00 ok
WestArmGrass top=20.00 expect=20.00 ok
EastArmGrass top=20.00 expect=20.00 ok
WestArmTip top=8.00 expect=8.00 ok
EastArmTip top=8.00 expect=8.00 ok
WestArmLedge top=2.00 expect=2.00 ok
EastArmLedge top=2.00 expect=2.00 ok
TOTAL children=30 (expect 30)
```

Step-3 floor box check (verbatim from the architecture, Pier decks/pilings x12 + hut floor):
```
S01 deck ok port ok stbd ok
S02 deck ok port ok stbd ok
S03 deck ok port ok stbd ok
S04 deck ok port ok stbd ok
S05 deck ok port ok stbd ok
S06 deck ok port ok stbd ok
S07 deck ok port ok stbd ok
S08 deck ok port ok stbd ok
S09 deck ok port ok stbd ok
S10 deck ok port ok stbd ok
S11 deck ok port ok stbd ok
S12 deck ok port ok stbd ok
hut floor ok
HarborCove total BaseParts=99 (expect 99)
```

Step-4.7 Sloop template check (verbatim from the architecture):
```
parts=158 rootWelds=157 badWeld=0 noPrimary=0 badShape=0 wheel=false qd ok
```

Step-7 parent check (verbatim from the architecture; run once before the Sloop move with Workspace.TemplateBuild still a root, and again after the move):
```
0 misparented
```

Zone audit (own chunk, step-8 style, across all of Workspace.Map, REQUIRED = the M1 tags table):
```
{"lights":5,"unanchored":[],"buried":["Workspace.Map.HarborCove.Berth1.Bollard inside BollardTrim","Workspace.Map.HarborCove.Berth2.Bollard inside BollardTrim","Workspace.Map.HarborCove.Berth3.Bollard inside BollardTrim","Workspace.Map.HarborCove.Berth4.Bollard inside BollardTrim"],"thinSolid":[],"missingAttr":[],"phantomSlab":[],"cameraPoints":["Workspace.Map.Shore.ShoreCamera","Workspace.Map.HarborCove.HarborCamera","Workspace.Map.BuoyCourse.CourseCamera"],"parts":156}
```

Gangplank raycast + hull-clearance check (own chunk, per the architecture's step-7 instruction: two downward raycasts per berth, RespectCanCollide true):
```
Berth1: centre hit=Gangplank Y=5.00 | edge(-14.25) hit=Gangplank Y=5.00 | hullLine|x|=15.0 clearance=0.50 (expect 0.5)
Berth2: centre hit=Gangplank Y=5.00 | edge(14.25) hit=Gangplank Y=5.00 | hullLine|x|=15.0 clearance=0.50 (expect 0.5)
Berth3: centre hit=Gangplank Y=5.00 | edge(-14.25) hit=Gangplank Y=5.00 | hullLine|x|=15.0 clearance=0.50 (expect 0.5)
Berth4: centre hit=Gangplank Y=5.00 | edge(14.25) hit=Gangplank Y=5.00 | hullLine|x|=15.0 clearance=0.50 (expect 0.5)
```

HarborSpawn orientation check (own chunk, per the architecture's `HarborSpawn` section):
```
HarborSpawn pos=0, 4.5, 232 LookVector=-0, -0, -1 dot(Berth1)=0.783 (expect ~0.78)
```

ServerStorage count check (from the M2 Build Order block, run early as a Sloop sanity check):
```
Sloop parts=158 unions=7 joints=157
```

Workspace-wide sanity (own chunk):
```
raw Workspace BasePart count=157 (Terrain IsA BasePart=true; 156 Map + Terrain itself = 157, matching the architecture's note)
SpawnLocations: Workspace.Map.HarborCove.HarborSpawn (enabled) — the only one
VoxelKit present=true (left in place; step 4.9 destroy is the Game Master's)
Baseplate present=false, VoxelShowcase present=false
```

TOTAL PART COUNT: 156 / 250 (M1 world-builder Workspace budget; Sloop template reported separately at 158 in ServerStorage, per the architecture's M1 slice)

SPAWN: Map/HarborCove/HarborSpawn at (0, 4.5, 232)

REMOVED: none present (per the Game Master's step 0b, the stock Baseplate and SpawnLocation were already gone before this cycle started; nothing else was removed this cycle)

ROLLBACK:
- Destroy Workspace.Map (removes Shore, HarborCove, BuoyCourse and everything under them) and ServerStorage.ShipTemplates.Sloop, created this cycle.
- Clear the Terrain water fill: `workspace.Terrain:FillBlock(CFrame.new(0,-24,-350), Vector3.new(1600,48,1500), Enum.Material.Air)`.
- Collision groups `Ships`/`Gangplanks` can be left registered (harmless with no parts referencing them) or unregistered with `PhysicsService:UnregisterCollisionGroup(name)`.
- Lighting before this cycle: ClockTime 14.5, Brightness 3.0, Ambient 70,70,70, OutdoorAmbient 70,70,70 (EnvironmentDiffuseScale/EnvironmentSpecularScale/GlobalShadows were already set by the Game Master's step 1b and are unchanged by this rollback).

ISSUES:
- None

WAITING ON AIDEN:
- None

READY FOR REVIEW
