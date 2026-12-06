=== WORLD BUILT ===
Cycle: VoxelWars polish round, slice 5 (world), step 5: build the Gate B sample (Plaza and LockerBooth) in ServerStorage.MapV2
Studio: d70fd7fd-0520-4449-a02c-06da21e004b7 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/world-builder-polish-world.md
Task: Build the new art for Plaza and LockerBooth as kit clones in ServerStorage.MapV2, from replayable chunks in world/, then prove it in play.

BUILD TYPE: addition (two zones built in ServerStorage.MapV2; Workspace.Map was only read)
LIGHTING: skipped (not this task; AutumnDusk and HubLighting are the scripter's)

ZONES BUILT:
- MapV2/Plaza: 122 BaseParts (88 kit models, 16 Collision boxes, 4 invisible effect anchors), 8 kit lights (4 brazier coals, 4 lamp panes), openings: none (an open plaza, no walls), CameraPoint: yes (the old CameraPoint_Plaza stays, kept by its tag)
- MapV2/LockerBooth: 81 BaseParts (52 kit models, 19 Collision boxes, 2 effect anchors), 6 kit lights (2 coals, 2 hanging-lantern panes, 2 bay window panes), openings: the courtyard's east side, z 41.5..70.5 between the two gate posts, with the prompt lane z 48..56 and 6.8 studs of clear lane between the lane braziers' boxes, CameraPoint: yes (the old CameraPoint_LockerBooth stays)

TAGGED OBJECTS:
- None in MapV2 (a tag makes HubDress refuse the zone; the kit has none). The old tagged objects stay as saved: CameraPoint_Plaza, CameraPoint_LockerBooth, NpcSpot (HubNpcSpot), PromptAnchor (HubStation, StationPrompt). Verified identical in play (C115).
- Keep attributes set on Workspace.Map: none (see the inventory).

ASSETS INSERTED:
- None. No insert_asset, search_asset or generate_* was used. Kit models used, from ServerStorage.WorldKit (clones, the templates untouched):
  - Plaza (88): Word_PLAY 1, Banner_Red 2, Carpet_Gold 2, Brazier_A 4, Lantern_Post_A 4, Tree_Large_Orange 2, Tree_Large_Red 2, Pumpkin_Large 4, Pumpkin_Small 10, Leaves_Pile 12, Hay_Bale 2, Rock_Medium 2, Rock_Boulder 1, Rock_Small 5, Grass_Tuft 25, Flowers_Asters 10
  - LockerBooth (52): Building_Timber_A 2, Building_Timber_End_R 1, Building_Timber_End_L 1, Awning_Striped 2, Lantern_Hanging_A 2, Word_LOCKER 1, Block_SignBase 2, Building_Timber_Corner 2, Block_CrateStack 1, Carpet_Gold 1, Brazier_A 2, Tree_Small_Yellow 2, Pumpkin_Large 1, Pumpkin_Small 3, Rock_Small 3, Grass_Tuft 13, Flowers_Asters 7, Leaves_Pile 6
  - Not used: Fence_Timber, Stairs_Timber, Block_Crate, Tree_Far (see issues)
  - Plain Parts: 6 invisible effect anchors (4 fog, 2 firefly); everything else is a kit clone, with its kit Collision_<n> boxes.

VERIFICATION:
- Unanchored parts: 0, default-named instances: 0, tags 0, attributes 0, scripts and refused classes 0, kept names 0, empty folders 0, Tools 0 (V2.verify on both zones: issues empty)
- Decorative or thin parts with CanCollide=true: 0 (the only CanCollide parts are the kit's invisible Collision boxes: Plaza 16, LockerBooth 19, none thinner than 1 stud)
- Untagged slabs with CanCollide=false: not applicable (no walkable slab was built; the floors are the old PlazaFloor and LockerFloor, kept)
- Interactive objects inside solid geometry: 0. Nearest solid to the Locker prompt 4.0 studs, to the keeper spot 4.5, to the portal prompt 10.4, to the spawn 20.8 (every one 3 or more).
- Sealed openings: 0. Spawn to portal prompt, to Locker prompt and to the keeper spot: each clear at 6 studs wide (pad 3).
- Tag counts match the tags table: yes (no new tag; C34 passed, below)
- Console errors or warnings after build: 0 (no "[HubDress]" line in two play sessions; the console held only the three ready lines)
- Screenshot: taken (in play, six stills, dusk). PLAY reads as gold capitals on the lintel with the portal's crown behind it; LOCKER reads on the stall ridge at 25 to 55 studs; nothing floats or clips in the views taken. Studio was rendering (slowly); two captures timed out once and were retaken.

TOTAL PART COUNT: 2,010 / 3,000 (Workspace.Map BaseParts after HubDress, measured in play at start: 2,011 saved - 227 removed + 203 new + 23 runtime additions by LeaderboardService and TrainingService; 2,026 later in the same session as statues came in). MapV2 holds 203 BaseParts (Plaza 122, LockerBooth 81) in Edit and none after dressing.
SPAWN: Map/SpawnPad/SpawnLocation at (0, 201.6, 56), unchanged and not touched

REMOVED: None. Nothing in Workspace.Map was changed or deleted; the old decoration is destroyed at run time by HubDress, the saved place keeps it. Temporary preview clones: a Workspace folder "TempKitCheck" (kit orientation test) was created and destroyed in Edit before the build; nothing temporary is left in Workspace or ServerStorage. Workspace attribute DevPlayLock was nil on arrival, set to "slice5-world-builder" for the play sessions and removed. A temporary ServerStorage.VoxelTest attribute WorldBaseline (the checks' baseline) was set and removed.

ROLLBACK:
- Destroy ServerStorage.MapV2 (its two zones, Plaza and LockerBooth; or just the folder of one zone to put that zone back to the old art). With no MapV2, HubDress leaves both zones as saved with one warning each.
- No Workspace.Map change, no Lighting change, no script change. Lighting before this cycle: not touched (skipped).
- Files: T-Interactive/games/voxelwars/world/50_v2_lib.luau, 51_v2_plaza.luau, 52_v2_locker.luau (new), world/README.md ("Slice 5 world (MapV2)" section appended), this report.

--------------------------------------------------------------------------------
THE INVENTORY (what HubDress destroys at run time, and what each piece does)
--------------------------------------------------------------------------------
Method: the saved Map zones dumped part by part (class, position, size, CanCollide, tags, attributes); script_grep for every candidate name and group; every script that reads Map by name read at its use. Result: no piece goes that does something for play.

Plaza (135 parts: 133 go, PlazaFloor and CameraPoint_Plaza stay). Not one of the 133 is CanCollide; the only solid is PlazaFloor.
- (a) Plain decoration, replaced by the new art (nothing needed, nothing kept):
  - Benches 40 (BenchSeat, BenchBack, BenchBackPost, BenchArm, BenchLeg L and R, BenchCenterLeg, BenchTopRail; four benches). Not Seat class, non-colliding: nobody sits on them. New sit-like props: none; hay bales (solid pieces) stand at the north trees.
  - Lamps 36 (4 lamps: Post, Cap, Base, Finial, Lantern with its Glow PointLight, 16 Cage bars). Replaced by 4 kit lantern posts and 4 braziers. The old lamp lights are what C43 trips on (review #2): no Keep was put on any, and none stays.
  - Pumpkin patches 36 (6 x Pumpkin, Stem, LeafA, LeafB, RidgeA, RidgeB). Replaced by kit pumpkins.
  - Floor trim 20 (RingN/S/E/W, FloorBevel x4, FloorCorner x4, CornerTile x4, CornerStep x4) and PortalPath 1 (a 6 x 16 path of cobble, 0.1 thick, non-colliding): replaced by the two carpets, grass and the floor's own edge.
- (b) Does something for play: none. grep for Bench, PlazaLamp, PortalPath, Pumpkin, Ring, Corner: no script reads any of these names. The scripts that name Plaza are the harnesses (zone list, C43's lamp test) and TrainingProbe (a vector, not a part). ArenaPortal (PortalFace, steps, pillars, crown) is not dressed and stays.
- Verdict: all 133 are (a). Nothing needed Keep.

LockerBooth (98 parts: 94 go; LockerFloor, CameraPoint_LockerBooth, NpcSpot and PromptAnchor with its StationPrompt stay).
- (a) Plain decoration, 86 non-colliding parts: the 4 cornices and 4 eaves, plinths, wardrobes (2 bodies, doors, handles, cornices, feet), mirror and its frame and studs, cape racks (6 capes, 6 hooks, rails, posts, bases), hat stands (2), clothes crates and bands, the display plinth and cape, 4 rugs and borders, KeeperMat and its 4 studs, LockerLantern and its Cage and Chain, LockerSign (a SurfaceGui, no script reads SignGui). Replaced by the stall, the carpet and the LOCKER word.
- (a) 8 CanCollide parts that do nothing for play: NorthWall, SouthWall, WestWall, EastWall_North, EastWall_South, EastHeader (a room's walls, 1 thick, 15 tall) and Roof_1, Roof_2 (slabs 15 studs up). They enclosed a room with a door gap z 45..60. No script reads them, no bot walk goes there (the waypoints stop at x -28), nobody stands on them, and with the walls gone the island's own invisible edge walls (HubIsland.EdgeWall_W at x -80.5) still keep players on the island: no fall. The new stall brings its own solid facade boxes and brick walls.
- (b) Does something for play: the four kept parts only (tag HubNpcSpot, tag HubStation, tag CameraPoint, floor rule). The keeper (Facing +X) and the prompt (E at 10 studs, RequiresLineOfSight false, Open Locker) are unchanged.
- Verdict: all 94 are (a). Nothing needed Keep.

Design gap, for the designer: the kit has no cape, hat, wardrobe or mirror, so the Locker now reads as a general stall; the old fitting props go at run time.

--------------------------------------------------------------------------------
KEEP ATTRIBUTES SET ON WORKSPACE.MAP
--------------------------------------------------------------------------------
None. Workspace.Map was not changed in any way.

--------------------------------------------------------------------------------
THE LOCKER WORD
--------------------------------------------------------------------------------
- Placed on the ridge (the designer's still), not on Block_SignBase. Model Word_LOCKER, centre x -57.5, z 56, base y 216.65 (floor 201.45 + 15.2), yaw 90 so its readable face points +X toward the plaza and the spawn. It rests on the ridge of the two bays (the ridge stands at the back of the stall, 4.5 studs west of the bays' origin x -53).
- Sun at the hub's dusk (client Lighting, ClockTime 17, latitude 65): GetSunDirection (-0.723, 0.194, 0.663). LOCKER's +X face: N.L = -0.72, backlit. PLAY's +Z face: N.L = +0.66.
- What I did about it: nothing added. No kit light can reach the ridge (the nearest Glow lights, the window panes and hanging lanterns, are 9 to 12 studs below at range 12 to 14), and I did not angle the word: a 20 degree turn only moves N.L to -0.45. The letters take their light from ambient and sky light (EnvironmentDiffuseScale) and the sky's glow behind them; in the stills the faces read as bright gold against the peach sky from 25 to 55 studs, with the sun disc at their left. That is my read from stills in a Studio session; whether it is enough on a phone is Aiden's.
- The other choice, Block_SignBase at floor + 3, would put the word inside lantern range but in front of the stall's lit windows; the base is used as the courtyard's two brick side walls instead.

--------------------------------------------------------------------------------
TRIANGLES
--------------------------------------------------------------------------------
Manifest triangles x placements, panes and coals included: Plaza 19,726 + LockerBooth 11,894 = 31,620 of 60,000 (the designer's list estimated 40,600; this sample has fewer trees and no Tree_Far).
- Plaza by piece: Word_PLAY 1,382; 4 trees (2 orange 3,642, 2 red 3,666); lamps 4 x 364 = 1,456; braziers 4 x 288 = 1,152; banners 2 x 144 = 288; carpets 2 x 18; pumpkins, hay, rocks, grass, flowers and leaf piles the rest (about 8,100).
- LockerBooth: 2 bays 1,064; cheeks 592; awnings 528; lanterns 540; LOCKER 1,232; 2 yellow trees 2,458; brick walls 740; the rest props.

--------------------------------------------------------------------------------
THE FOUR ADJUSTMENTS FROM THE COORDINATOR
--------------------------------------------------------------------------------
1. No Keep on any old PlazaLamp_* or on any light: none set. Lighting is rebuilt with kit lanterns only (14 Glow lights, Shadows false). C43 passed anyway: lampShadows=0.
2. Every BasePart in MapV2 is Anchored (V2.verify checks it; 0 unanchored), no zone folder and no sub-folder is empty, no Tool anywhere. V2.verify refuses all three from now on.
3. Fire numbers for the later check (positions after nudging; distances from PortalFace (0, 209, 16); the Fire attachments sit about 4 studs up):
   - Braziers: 6 (4 in Plaza, 2 in LockerBooth), all with a Fire attachment under Brazier_A, tagged AudioFire by HubWorldFx in play (untagged 0).
   - Portal to brazier, flat / 3D: PortalBrazier_West (-12.0, 17.5) 12.1 / 12.7; PortalBrazier_East (12.0, 17.5) 12.1 / 12.7; EntranceBrazier_West (-11.5, 36.0) 23.1 / 23.4; EntranceBrazier_East (13.0, 37.0) 24.7 / 25.0; LaneBrazier_North (-41.5, 46.5) 51.5 / 51.7; LaneBrazier_South (-41.5, 57.5) 58.7 / 58.8.
   - Largest number of fire sources (6 braziers + the portal hum) within 60 studs (3D, from a standing spot 3 studs over the floor top) of any spot on the Plaza floor: 7, first at (-24, 1) (the north-west part of the plaza); the fewest anywhere on the floor is 5. All 6 braziers and the portal are within 60 studs of that spot; the south-east and east edges lose the two lane braziers (59 and 52 studs from the portal, farther from there).
   - Heard in play: standing at (0, 24.6, near the portal) the probe counted 4 AmbFire loops sounding from Fire sources.
4. Nothing else changed.

--------------------------------------------------------------------------------
THE CHECKS (play, Polish on in Studio, the Server and Client datamodels; Studio ended in Edit)
--------------------------------------------------------------------------------
1. HubDress dressed both zones: PASS. No "[HubDress]" line (two sessions). Server Workspace.Map.Plaza holds PlazaFloor, CameraPoint_Plaza and my 7 groups (Words, Banners, Ground, Lights, Trees, Props, Fx: 124 BaseParts); Workspace.Map.LockerBooth holds NpcSpot, CameraPoint_LockerBooth, LockerFloor, PromptAnchor and my 8 groups (Stall, Lights, Words, Courtyard, Ground, Trees, Props, Fx: 85 BaseParts). Report: Plaza removed 133 moved 7, kept Floors 1 Tags 1; LockerBooth removed 94 moved 8, kept Floors 1 Tags 3. MapV2.<Zone> empty after. Proves: the real MapV2 passes the refusal rules and the rules kept what they should. Does not prove: that the scripter's tighter rules (empty folder, unanchored, Tool) accept it; V2.verify mirrors them.
2. Contract:
   - C115 PASS: the 5 contract items of the dressed zones identical to the saved place (path, class, CFrame, size, tags, attributes); 13 undressed zones part for part identical; TrainingYard 120 -> 135 and LeaderboardRow 125 -> 133 are the runtime builds of TrainingService and LeaderboardService, as the scripter saw. Proves my zones leave every tag, name and attribute as saved. Not proved: anything about looks.
   - C119 PASS on copies (rules dropped one at a time lose 0 with all on; Tags drop loses 28, Names 11, Floors 15), refusals clean. Proves HubDress's rules; says nothing about my zones beyond the real run above.
   - C34 PASS: map parts 2,010, spawn dot 1.00, failed [].
   - C43 PASS: lampShadows 0, others 45 (every light in Workspace, my 14 included, casts no shadow).
   - C116 PASS: 39 server Lighting values unchanged; client AutumnDusk, 49 properties exact, Glow lights 14 of 14 on. C117 PASS on the hub marks I ran (see 4). The client JSON of both was passed to the server with clientEvidence, as the harness expects.
3. Walking: PASS.
   - Real navigation (character_navigation) from the spawn (-3, 59) to (0, 24.6) by the portal prompt, then to the Locker PromptAnchor (arrived 1.9 studs from it at (-43.2, 51.7)). user_keyboard_input E there: HubPanels.LockerPanel visible (900 x 560); closed by its CloseButton.
   - Bots: HubBots do not run in Studio (InStudio=false), so I started 3 with the harness's hubBots {count 3} (the Studio-only override) and sampled positions each second for 90 s: 986 studs walked in total, waypoints 01 to 10 reached (11 not reached in the window). 11 stalls of 4 s or more away from a waypoint: 4 were at the old ArenaPortal PlinthL/PlinthR (0.1 to 3.8 studs from them, unchanged old geometry), 6 were 8 to 25 studs from any solid, 1 was 4.2 studs from PortalBrazier_East; none beside one of my boxes (within 2.2 studs). Not proved: a minute is a sample; the straight-line walks are what Brains.Hub does, but no capsule-sliding case was forced.
   - Static walk test (V2.verify): of the 66 waypoint walks, 22 are blocked by old geometry already (the portal), 44 open at 2 studs wide. My Plaza blocks 5 of the 44 at 2 studs wide (3 head-on): (-12,24)-(-28,52) by TreeRed_SouthWest; (12,24)-(28,52) by TreeOrange_SouthEast; (0,-20)-(-32,8) by TreeOrange_NorthWest; (0,-20)-(-28,52) by PortalBrazier_West; (0,-20)-(28,52) by PortalBrazier_East. My LockerBooth blocks 0. The 5 are the two portal braziers and three trunks; the plaza is crossed by too many waypoint lines for a layout to clear all 44 (the best I found for each solid was one pair).
   - Boxes taken off: 5 kit Collision boxes (TreeOrange_NorthWest_Pumpkin, TreeRed_NorthEast_Pumpkin, TreeOrange_SouthEast_Pumpkin, Hay_NorthWest, Hay_NorthEast) because they would block a walk; those pieces stay as non-colliding decoration. This is a deviation from "the kit's boxes".
4. Effects and lights find my pieces: PASS (state read from the instances).
   - Fire: 6 fire anchors = my 6 braziers, all tagged AudioFire, 6 BrazierFlame and 6 Embers emitters on; 4 fire loops sounding at the portal.
   - Fog 4 of cap 8 on, fireflies 2 of cap 4 on, banners 2 of cap 12 swaying (moving 2, back to base when stopped), expected live particles 181.2 of 250 (6 x 23.6 + 4 x 6 + 2 x 7.8), Glow lights on 14 of 14 with 0 shadow casters, coals wobble 1.5 peaks a second at most 7.9% of base, falling leaves on (2 emitters on the new canopies).
   - Not run: the "off", "lowEnd" and cutscene marks of C117, C110's fire cap (my 6 braziers make it 6 plus the portal hum, the same as the scripter's test), C118 cost (FrameTime in a background Studio is not true), C83. No phone, no live server, no second player.
5. Counts: Workspace.Map BaseParts dressed 2,010 (2,026 later); MapV2 203; triangles 31,620; lights 14 kit Glow lights in my zones (45 in Workspace, none shadowed); scripts in the place 117 in Edit before and after.

--------------------------------------------------------------------------------
CAMERA POSITIONS FOR YOUR STILLS (world coordinates, taken in play at dusk by me as checks, Studio screen_capture)
--------------------------------------------------------------------------------
1. Spawn side, PLAY and the portal: camera_position (8, 207, 62), look_at_position (0, 215, 16). PLAY, the two banners, the carpet, braziers, lamps, the two south trees framing. (For a player-eye version, camera (0, 206, 62) puts the avatar in front.)
2. Across the plaza: camera_position (-35, 208, 6), look_at_position (8, 207, 26). The west walkway end: portal in profile, a banner, lamps, braziers, pumpkins, a boulder, bots walking. Alternative from the east, PLAY in three-quarter view: camera_position (36, 209, 30), look_at_position (-2, 213, 14).
3. The Locker stall: camera_position (-30, 206, 50), look_at_position (-55, 208, 57). The stall, LOCKER on the ridge, glowing windows, awnings, hanging lanterns, brick walls, carpet, braziers, crates, the keeper to the left. A long view down the lane: camera_position (-22, 207.5, 51), look_at_position (-55, 211, 56), but an old yellow voxel lamp post fills the right foreground there.

--------------------------------------------------------------------------------
ISSUES
--------------------------------------------------------------------------------
- None blocking.
#1 [MEDIUM]: The kit's front is +Z, not -Z as the manifest and contract say
Location: ServerStorage.WorldKit (all 30 models), art/world/manifest.json "front", ui/CONTRACT-polish.md "Slice 5: world"
Expected: front -Z (a word placed with a 180 degree turn to face +Z).   Actual: at an identity pivot every piece's front, and both words' readable face, points +Z (a clone seen from -Z reads mirrored; checked in captures). The filed centres and boxes are consistent with that (a whole-model half turn about the origin), so the manifest's "centre" values are in the pre-turn frame (a bay's wall plane is at z -0.25, its ridge at z -4.5, its eave and awning reach +4).
Impact: anyone placing by the contract faces everything backwards (PLAY and LOCKER mirrored, the stall's back to the player).
Fix: architect (or experience-designer) - state "front +Z at an identity pivot" in the contract and the manifest; the chunks here already use it (50_v2_lib.luau header).
#2 [MEDIUM]: The portal's lintel top is not the portal's top
Location: Workspace.Map.ArenaPortal (KeystoneCrystal, KeystoneFrame*, CrystalL/R and their caps: y up to 225.45, z 14.75..17.3; the pillars and lintel carry front trim to z 20.0 and rune plates to 20.12)
Expected: PLAY above the lintel at z 16, base about 0.5 above its top (the designer's sizing).   Actual: that spot is inside the crown. PLAY is placed on the lintel top (221.5) at z 18.55 (spanning 17.55..19.55, resting on the lintel and its front trim), clear of the crown by 0.25, and the banners hang from the trim's face (z 20.2).
Impact: the crown's crystals show behind and between the letters (it reads as a marquee over the portal's crown); if Aiden wants the crown gone or the word centred on it, that is a change to ArenaPortal, which is not dressed.
Fix: Aiden or architect - decide at the gate; then either dress ArenaPortal (a later slice) or leave it.
#3 [LOW]: Hub bots stall at the portal's plinths today, and Studio runs no hub bots
Location: Workspace.Map.ArenaPortal PlinthL, PlinthR (and 22 of the 66 waypoint walks cross the portal pillars)
Expected: bots reach their waypoints.   Actual: 4 of the 11 stalls in 90 s were at the plinths (old geometry, not mine); with HubBots.InStudio = false nobody sees bots in Studio unless the harness override is used.
Impact: none for this sample; idle bots lose a few seconds at the portal.
Fix: luau-scripter or world-builder - at a later slice give a waypoint at the portal's front or move the pillars' collision; not part of this task.
#4 [LOW]: The kit has no Locker props, and Tree_Far went unused
Location: ServerStorage.WorldKit
Expected: a wardrobe, mirror, capes and hat stands for the Locker; Tree_Far on the rim.   Actual: none in the kit; the old ones go at run time. Tree_Far is for places more than 120 studs from any path, and no spot in the two zones is (the island is 160 studs across).
Impact: the Locker reads as a general stall; the island's rim backdrop is still the old voxel trees.
Fix: experience-designer - add cape, hat and wardrobe pieces if the Locker should say "clothes"; decide the rim trees at the next gate.
#5 [LOW]: Smooth art next to the old voxel lamps
Location: undressed zones around the plaza and lane (SpawnPad, Walkways, Decor: tall yellow-capped timber lamp posts)
Expected: -   Actual: the old posts stand in view beside the new lanterns in several stills.
Impact: a style mix at this gate, which the rest of the hub's dressing resolves.
Fix: none now; it follows the slice's plan.

--------------------------------------------------------------------------------
WAITING ON AIDEN:
- None. The look of dusk, whether LOCKER's backlit face is enough, and PLAY against the portal crown (issue #2) are his at Gate B.

READY FOR REVIEW
