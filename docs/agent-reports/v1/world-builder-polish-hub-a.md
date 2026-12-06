=== WORLD BUILT ===
Cycle: VoxelWars polish round, slice 5 (world), phase two: the rest of the hub, part A of two
Studio: d70fd7fd-0520-4449-a02c-06da21e004b7 (place "VoxelWars", placeId 102398406188704; universe 10773531246), Edit on arrival and on leaving
Report path: T-Interactive/games/voxelwars/reports/v1/world-builder-polish-hub-a.md
Task: Dress the west and centre of the hub in the approved kit style (ClassesHall, IndexLibrary, Garden, Spine, Walkways, SpawnPad, LeaderboardRow) and place the six mode statues; re-run LockerBooth for the T40 canopy.

BUILD TYPE: addition (seven new zones and the statues in ServerStorage.MapV2, two Gate B zones rebuilt; Workspace.Map was only read)
LIGHTING: skipped (not this task; AutumnDusk and HubLighting are the scripter's)

READ THIS FIRST (what is and is not proven)
- Studio was not rendering in either play session (client RenderStepped 0 a second, viewport 1 x 1, Heartbeat 60: the window is minimised or covered), and screen_capture timed out twice. So NO human or screenshot eye has seen any of the new art, and "a real walk with keys, E opens its panel" was only half done: I walked with real character_navigation from the spawn to the ClassesHall entrance prompt and to the IndexLibrary prompt (1.9 studs from each anchor, prompt Enabled, range 10), but a keypress E and a client InputHoldBegin/InputHoldEnd both left ClassesPanel closed, because the engine only shows a prompt on a rendered frame. What stands in for it: the anchors, their prompts, tags and attributes are identical to the saved place (contract check below), and MetaUI wires them by tag and attribute, which I did not touch. Orientation and placement were proven by numbers (PromptPoint offsets, pivots, boxes), not by looking. Every frame and every "looks right" is Aiden's or the Game Master's once the window is restored (WAITING ON AIDEN).
- The Studio MCP's HTTP allowlist refused a local file server (127.0.0.1), so no chunk was fetched; each was pasted into execute_luau (Edit). The loaded copy of 50_v2_lib had its comments and fireStats left out (fireStats was not run); the files on disk are complete.

ZONES BUILT (all in ServerStorage.MapV2.<Zone>; HubDress moves them into Workspace.Map at server start)
Counts are V2.verify of the final build: Models are kit clones, Parts are BaseParts (kit meshes, their Collision boxes, effect anchors), Tris are manifest triangles x placements (panes and coals included), Glow is the number of kit Glow lights (all filed Enabled false), Keep is the attribute on Workspace.Map. HubDress removed/moved/kept is my copy of its rules run on the saved zone (V2.plan; it gave 133 and 94 for Plaza and LockerBooth, the same as HubDress's own Gate B report).
- Plaza (rebuilt): 93 Models (6 statues), 128 Parts, 19 solid boxes, 23,836 tris, Glow 6, banners 2, fires 2, fog 3, fireflies 1. Removed 133, moved 8 groups, kept Floors 1 + Tags 1. Keep set: none.
  - Changes since Gate B: the two entrance braziers are gone (the gallery stands there); a third gold carpet (z 47.5) so the processional runs from the portal steps to the spawn tile; avenue lamps now at (+-16, 38); the two south corner trees moved to the corners (+-22.5, 35.5) so their canopies stay off the statue labels; the six statues. PLAY, banners, braziers, back lamps, north trees, props, fog and fireflies as at Gate B.
- LockerBooth (re-run): 52 Models, 81 Parts, 11,894 tris, Glow 6: exactly Gate B's numbers. T40: the clone's Tree_Small_Yellow_CanopyLow MeshId equals the kit's re-imported canopy (checked true). Keep set: none.
- ClassesHall: 67 Models, 115 Parts, 34 solid boxes, 12,814 tris, Glow 6 (2 bay panes, 2 lantern panes, 2 coals), banners 8, fires 2. Removed 164, moved 9 groups, kept Names 1 (Bays) + Tags 2 (EntrancePromptAnchor, CameraPoint) + Floors 1 (HallFloor). Keep set: none.
- IndexLibrary: 40 Models, 74 Parts, 28 solid boxes, 8,637 tris, Glow 6 (2 hanging lanterns, 2 lantern posts, 2 candle panes). Removed 197, moved 5 groups, kept Tags 2 + Floors 1. Keep set: none.
- Garden: 71 Models, 104 Parts, 27 solid boxes, 15,870 tris, Glow 2, fog 1, fireflies 1. Removed 108, moved 7 groups, kept Tags 1 (CameraPoint). Keep set: none (see the inventory: its ground is HubIsland.GrassTop and not one old part collided).
- Spine: 43 Models, 51 Parts, 5 boxes, 5,744 tris, Glow 2, fog 1. Removed 28, moved 5 groups, kept Floors 1 + Tags 1. Keep set: none.
- Walkways: 46 Models, 64 Parts, 11 boxes, 7,528 tris, Glow 7. Removed 74, moved 3 groups, kept Floors 4 (West, East, SouthWest, SouthEast) + Tags 1. Keep set: none.
- SpawnPad: 41 Models, 57 Parts, 7 boxes, 8,309 tris, Glow 4, banners 2, fires 2, fog 1. Removed 56, moved 7 groups, kept Floors 1 + Names 1 (SpawnLocation) + Tags 1. Keep set: none.
- LeaderboardRow: 37 Models, 60 Parts, 14 boxes, 8,173 tris, Glow 4, banners 2, fires 2, fog 1. Removed 84, moved 5 groups, kept Floors 1 + Tags 4 (three Board_* models by name and tag, CameraPoint). Keep set: none.
- Totals (nine zones): 490 Models, 734 Parts, 164 solid boxes, 102,805 tris, 43 Glow-bearing pieces. Gate B's two zones are 35,730 of that (Plaza grew from 19,726 to 23,836 with the statues).

Keep attributes set on Workspace.Map: NONE. Nothing in Workspace.Map was written this run. Why none was needed is in the inventory.

THE SIX MODE STATUES (MapV2.Plaza.ModeStatues, clones named exactly ModeStatue_<ModeId>, ModelStreamingMode Atomic)
Three pairs flank the gold carpet between the spawn (z 56) and the portal prompt (0, 20). West ones are yaw 90 (plinth front and PromptPoint toward +X), east ones yaw 270 (toward -X): every PromptPoint faces the lane. Read from V2.verifyStatues:
- BedWars   at (-9.0, 49.0) faces +X, PromptPoint (-6.2, 204.0, 49.0), LabelPoint (-9.0, 212.5, 49.0), nearest *PromptAnchor 29.7 studs (the portal's)
- SkyWars   at ( 9.0, 48.0) faces -X, PromptPoint ( 6.2, 204.0, 48.0), LabelPoint ( 9.0, 214.1, 48.0), 28.7
- Duels     at (-10.0, 41.0) faces +X, PromptPoint (-7.2, 203.9, 41.0), LabelPoint (-10.0, 212.2, 41.0), 22.2
- TNTRun    at ( 10.0, 41.0) faces -X, PromptPoint ( 7.2, 204.0, 41.0), LabelPoint ( 10.0, 212.0, 41.0), 22.2
- Spleef    at (-11.5, 33.5) faces +X, PromptPoint (-8.7, 203.9, 33.5), LabelPoint (-11.5, 214.3, 33.5), 16.1
- MurderMystery at (11.0, 33.0) faces -X, PromptPoint (8.2, 203.9, 33.0), LabelPoint (11.0, 212.6, 33.0), 15.4
- Every PromptPoint is 15.4 or more studs from all 15 *PromptAnchor parts in the map (the contract wants more than 10). The two nearest statue prompts are 7.1 studs apart (OnePerButton shows the nearer).
- Visible from the spawn and on the walk to the portal; the plinth boxes (the kit's, 5.2 x 3.9 x 5.2) are 6.4 or more studs off the lane's centre line, so the 6-stud-wide spawn-to-portal walk is clear. Each statue is nudged up to 2 studs to where it blocks the fewest of the bots' straight waypoint walks; the best any layout I tried reached for three pairs was 10 summed blocks, this one is 8 (see issue #3).
- In play, the ModeStatues controller put on all six: ModeStatueLabel (SKY WARS, MURDER MYSTERY, TNT RUN, BED WARS, SPLEEF, DUELS; "Bots fill in" and the players line) and ModeStatuePrompt "Join queue", E, range 10. I did not press one. Standing on the lane: at z 44.8 four statue prompts in range (7.0 to 8.2 studs), at z 33.8 two (8.3, 8.7), at z 26.9 only the portal's "Open Arena Portal" (7.1); there is no spot where a statue prompt and a station prompt are in range together. (Prompt ranges measured from the player's root to each prompt's point.)

TAGGED OBJECTS:
- None new, none in MapV2 (a tag makes HubDress refuse the zone). Verified in play: of the 70 contract items (tags, names, attributes, CFrames, sizes) of the nine dressed zones, 70 are identical to the saved place once LeaderboardService's run-time attribute is ignored (see issue #2); the 7 undressed saved zones are part for part identical; TrainingYard 120 -> 135 is TrainingService's run-time build, as the scripter saw.

ASSETS INSERTED:
- None. No insert_asset, search_asset or generate_* was used. Kit clones only, from ServerStorage.WorldKit (templates untouched). Plain Parts: the invisible effect anchors (8 fog and 3 firefly anchors in this run's zones). Kit pieces used beyond Gate B's: Word_CLASSES, Word_INDEX, ModeStatue_x6, Arch_Timber, Pillar_Stone, Banner_Blue/Green/Gold, Bookshelf_Tall, Lectern_Open, Candle_Cluster, Book_Stack, Weapon_Rack, Fence_Timber, Barrel, Bench_Wood, Planter_Box, Hedge_Block, Bush_Round, Well_Stone, Path_Stones, Signpost. Not used: Stairs_Timber, Block_Crate, Tree_Far, Word_SHOP/UPGRADES/CHESTS/TRAINING and the shop/yard/stage/forge/cliff pieces (part B).

CHUNK FILES (T-Interactive/games/voxelwars/world/)
- 50_v2_lib.luau (extended: whole kit triangle table, V2.plan, V2.WALK_DRESSED, V2.verify(zone, walks) with a dynamic clearance check of every *PromptAnchor / NpcSpot / the spawn, V2.verifyStatues, put(..., { thicken, atomic }), V2.nudge spacing boxed pieces as squares, `_G.VW_V2 = V2` as its last line)
- 51_v2_plaza.luau (extended with the statues), 52_v2_locker.luau (preamble only, re-run), and new 53_v2_classes, 54_v2_library, 55_v2_garden, 56_v2_spine, 57_v2_walkways, 58_v2_spawnpad (reads MapV2.Plaza.ModeStatues, so run after 51), 59_v2_leaderboard. Each rebuilds only its own MapV2.<Zone>, is re-runnable, place-guarded, Edit only; a chunk starts `local V2 = V2 or _G.VW_V2`, so it runs with the lib concatenated in front or loaded once. selene finds no syntax error in any of the ten files (only the expected "V2 is not defined" for the concatenation line). world/README.md has the run order and what each builds.
- File vs Studio: the Garden's last two cosmetic fixes (one hay bale dropped, one bush moved 0.5 stud) were applied in Studio by a small patch and in 55_v2_garden.luau by editing it; a re-run of 55 gives the same zone except the scatter near those two spots may differ by a tuft. Everything else was run from the file text as it stands.

VERIFICATION
- Unanchored parts: 0, default-named instances: 0, tags 0, attributes 0, scripts and refused classes 0, kept names 0, empty folders 0 (V2.verify on all nine zones: issues empty, final run). Child names of every MapV2 zone checked against what the zone keeps (V2.plan staying names, e.g. Walkways may not hold East/West/SouthEast/SouthWest): none collide.
- Decorative or thin parts with CanCollide=true: 0. The only CanCollide parts are the kit's invisible Collision boxes (164 in the nine zones); the Fence_Timber boxes in ClassesHall (8) and IndexLibrary (2) were thickened from 0.75 to 1.0 in the clones so none is under the thin-solid rule (a deviation from "the kit's boxes").
- Boxes taken off (the piece stays as non-colliding decoration because it would still block a bot walk or is a thin post): Plaza 6 (4 harvest pumpkins, 2 hay bales); Spine 4 (east bench, signpost, 2 bushes); SpawnPad 3 (west lamp, 2 planters); Walkways 2 (east benches). Kept as solid boxes everywhere else.
- Untagged slabs with CanCollide=false: none built (no walkable slab was made; floors are the kept old slabs).
- Interactive objects inside solid geometry: 0. Nearest solid to each prompt anchor/keeper: ClassesHall entrance 4.1, Bay_Brawler 3.4 and Bay_Tank 3.5 (the fences), the other six bays 6.3, IndexLibrary 3.7, Locker/portal/spawn as at Gate B (10.4 to the portal). Every one is 3.0 or more.
- Sealed openings: 0. Walks (6 studs wide, pad 3) clear: spawn to portal, Locker prompt and keeper; spawn down the carpet to the portal steps; walkway to the hall door; hall entrance to all eight bay prompts; row to the library door; East strip end to end; South strips end to end; Spine end to end; spawn west and east along the south strips; Spine mouth to the leaderboard middle plate and its two viewing spots.
- Tag counts match the tags table: yes (no new tag; contract items identical, above).
- Console errors or warnings after build: 0. In two play sessions the console held only the six expected "[HubDress] ServerStorage.MapV2.<Zone> is missing" lines for ShopStall, UpgradesStall, CrateStage, TrainingYard, HubIsland, Decor (part B), then the three ready lines. No "[HubDress]" line for any of the nine zones I built. MapV2 was empty after dressing (every zone moved).
- Screenshot: NOT taken (timeout twice; Studio not rendering). No eye saw the art.
- Walking (real character_navigation): spawn to ClassesHall.EntrancePromptAnchor (arrived 1.9 studs away, through the plaza, the gallery side, the walkway and the arch), then to IndexLibrary.PromptAnchor (1.9 studs), then down the lane to z 52, 44, 33, 26: never stuck, at each stop the prompts in range read as above.
- Bots: hub bots do not run in Studio; the static walk test (V2.verify botWalks) of the final build, 66 straight waypoint walks, 44 open before any new zone: Plaza blocks 14 at 2 studs wide (13 head-on), every other zone blocks 0. See issue #3.
- Effects and lights find my pieces (state read in play, client): Glow lights in the map 52, on 50 (the 2 off are Candle_Cluster_Pane, which HubLighting's list does not name yet); Brazier_A_Coals 10 of my braziers; fire attachments 10, tagged AudioFire 11 (10 plus the portal's); BrazierFlame and Embers on 8 of the 10 (the other two not on at that moment; I did not look into why), GroundFog emitters on 6, Fireflies on 3; banner cloths 14 (HubWorldFx sways at most 12, nearest first); canopies 24.
- Overlaps: V2.verify's check of every visible piece and box against the kept solids of Workspace.Map: 0 except ClassesHall's colonnade pillars standing against the kept class backdrops (intended, 8 pairs) and one canopy against the old TrainingYard.GatePostN (part B removes it). A cross-check of all 205 solids of MapV2 plus the kept solids of the dressed zones: 16 overlapping pairs, 14 of them abutments (colonnade pillars and backdrops, door pillars and fences, Locker bays and cheeks, and Gate B's crate stack against its pumpkin); the last two (a Garden hedge against a bush and a hay bale against the orange tree) were fixed afterwards by the patch above.
- Counts: Workspace.Map BaseParts after dressing in play (second session, a few seconds in) 1,840; after the last Garden patch 1,838. Saved Map 2,011. MapV2 now holds 734 BaseParts in nine zones. Scripts in the place 118 before and after (no script added or touched by me; Gate B's note said 117). Triangles placed (nine zones) 102,805. Studio ended in Edit, no DevPlayLock of mine (set for the two play sessions, removed), nothing temporary left (a ServerStorage.VoxelTest attribute WBBaseline and `_G.VW_V2` were set and removed; a Workspace folder WB_TempStatueCheck was made and destroyed in Edit; the helper file server I started on this machine and stopped, outside the project, was refused by the MCP's HTTP allowlist anyway; HttpService.HttpEnabled was never changed).

TOTAL PART COUNT: 1,838 / 5,000 (Workspace.Map BaseParts after dressing, in play; the aim under 3,000 holds with 1,160 to spare for part B, whose six old zones hold 846 parts that go when dressed)
SPAWN: Map/SpawnPad/SpawnLocation at (0, 201.6, 56), neutral, enabled, orientation (0, 0, 0): untouched

REMOVED: None. Nothing in Workspace.Map was changed or deleted (the old decoration of the nine zones is destroyed at run time by HubDress; the saved place keeps it).

ROLLBACK:
- Destroy ServerStorage.MapV2.<Zone> for any of ClassesHall, IndexLibrary, Garden, Spine, Walkways, SpawnPad, LeaderboardRow: that zone is then old art again (HubDress leaves it as saved with one warning). To go back to the Gate B Plaza (no statues, entrance braziers) re-run the Gate B text of 51 from git (git show on 51_v2_plaza.luau before this commit; it needs the old lib's functions, which the new lib keeps). LockerBooth re-run changes nothing but the canopy.
- No Workspace.Map change, no Lighting change, no script change. Lighting before this cycle: not touched (skipped).
- Files: world/50_v2_lib.luau, 51_v2_plaza.luau, 52_v2_locker.luau (changed); 53..59 (new); world/README.md ("Phase two, part A" added); this report.

--------------------------------------------------------------------------------
THE INVENTORY (method as at Gate B: every saved zone dumped part by part; V2.plan run for what HubDress keeps and removes; script_grep and a full read of every non-harness line naming a zone or a child; ClassService, LeaderboardService, MetaUI, HubFx, BotService/Brains.Hub/BotNav read at their use)
--------------------------------------------------------------------------------
Result: no piece that goes does anything for play. No Keep was set. What scripts read by name, and what runs at run time:
- ClassesHall (207 parts, 164 top-most removals). Kept by rule: Bays (40 parts: eight bays each with Pedestal, Plate, Backdrop, PromptAnchor; CanCollide ones are the pedestals, plates and 1-thick backdrops), EntrancePromptAnchor (tag HubStation), CameraPoint_ClassesHall, HallFloor (floor rule). Goes: six CanCollide barriers (NorthWall, SouthWall, WestWall, EastWall_North, EastWall_South, EastWall_Header, all 18 tall) and five stacked roof slabs (Roof_1..5, y 219.5 to 223.5), plinths, cornices, corbels, 8 ClassBanners, 4 hall lanterns (4 PointLights) with cages, the flat HallSign (a SurfaceGui). Readers: ClassService reads ClassesHall.Bays.Bay_<ClassId> (.Pedestal for the mannequin's feet, .Plate for the PlateGui); the mannequins live in the HubActors folder, not in the map. Nothing else names a hall part. With the walls gone the island's own invisible EdgeWall_W at x -80.5 still keeps players on the island; the colonnade, fences and frontage give the new barriers.
- IndexLibrary (200 parts). Kept: PromptAnchor (-44, 203, -56), CameraPoint_IndexLibrary, LibraryFloor. Goes: West/South/North walls, EastWall_South, EastHeader, Roof_1..3 (CanCollide), six shelf frames (CanCollide, 8 x 9 x 1.5), the old Lectern (a 2-stud solid at (-52, -56), no prompt, no script), chandelier (1 PointLight), tables, stools, rug, LibrarySign. No script names any of it.
- Garden (109 parts). Check you asked for: its ground is HubIsland.GrassTop (y 200, 2 thick, top 201.0); the zone itself holds NOT ONE CanCollide part (flower beds, planter trims, step stones, bench, sign, 6 pumpkin patches, 36 blooms are all decoration), so nothing in it is walkable or a barrier. Only CameraPoint_Garden stays. No Keep.
- Spine (30 parts). Kept: SpineFloor (8 x 40), CameraPoint_Spine. Goes: curbs, curb posts, edge strips, end caps, two voxel lamps (2 PointLights); all non-colliding.
- Walkways (79 parts). Kept: West, East, SouthWest, SouthEast slabs, CameraPoint_Walkways. Goes: 26 curb posts, edge strips, 8 lamp bases and 8 voxel lamps (8 PointLights); all non-colliding.
- SpawnPad (59 parts). Kept: SpawnLocation (by class and name), PadFloor, CameraPoint_SpawnPad. Goes: tile ring, bevels, trims, corner pieces, arrows, four voxel lamps with cages (4 PointLights); all non-colliding.
- LeaderboardRow (125 parts, 3 Models). Kept: the three Board_* Models whole (screen, frame, title band with its SignGui, posts, 8 x 3 x 8 podium, plate, the tagged StatueSlot; 34 colliding parts), RowFloor, CameraPoint_LeaderboardRow. Goes: four banner sets (bar, cloth, finial, tip), three board lamps, floor trim, row corners. Readers: MetaUI.renderBoards and spinStatues, HubFx (slot tag), LeaderboardService.Init and the run-time #1 statue it builds under each Board_*: all kept.
- ArenaPortal and HubWaypoints are not in my zones and were not touched.

--------------------------------------------------------------------------------
WHAT PART B SHOULD KNOW
--------------------------------------------------------------------------------
- Budgets left for the whole hub: triangles 150,000 - 102,805 = about 47,200 (the big levers are trees: a large tree is 1,821, a small one 1,229; the Garden and Plaza are the heaviest zones, 15.9k and 23.8k); Glow-bearing pieces about 17 of 60 (43 used); parts under the 3,000 aim: 1,838 now.
- Fx caps: ground-fog anchors 8 of the 8 emitters HubWorldFx allows (Plaza 3, Locker 1, SpawnPad 1, Spine 1, Garden 1, LeaderboardRow 1): a new one only matters if it is nearer the camera than one of these. Firefly anchors 3 of 4. Banner cloths 14 against the sway cap of 12 (nearest first). Braziers 10 (Plaza 2, Locker 2, ClassesHall 2, SpawnPad 2, LeaderboardRow 2) plus the portal hum; the forge adds one.
- Extend V2.WALK_DRESSED in 50_v2_lib.luau with each part B zone as you build it: the bots' walk test then stops counting that zone's old solids (ShopStall, UpgradesStall, CrateStage, TrainingYard, HubIsland (its EdgeWall_N/E/S/W invisible walls and GrassTop are NOT kept by any rule: they need Keep = true, or the island loses its edge), Decor). Keep needs a decision per zone from the inventory, as here.
- The East walkway strip (x 24..40) meets the stalls' fronts at x 43: I put nothing on its east edge. The East lamps stand on its west edge (x about 24.8) and one was nudged to (21.3, 15.0). The stalls' own lanterns and Word_SHOP/UPGRADES/CHESTS are yours.
- Old Decor trees still stand until Decor is dressed: AutumnTree_7 (-32, -3), _8 (-32, -21), _4 (-34, -40), _1 (-77, -38), _2 (-67, -38), _3 (-76, 36), _9 (-76, 68), _10 (76, 68), _5 (76, 4), _6 (76, -32), each with a 2 x 6 x 2 solid trunk. My ClassesHall planting avoids AutumnTree_7's trunk; nothing else of mine is near the others.
- Word_UPGRADES has no back face: mount it on a wall or roof. Fence_Timber's kit box is 0.75 thick: thicken it with put(..., { thicken = 1 }) or the thin-solid rule fires. Signpost's box is 0.6 and was dropped (decoration).
- Floors: slab tops are 201.5, V2.FLOOR_TOP is 201.45 (a piece is 0.05 into the slab, as at Gate B); the island's grass is 201.0, so a piece outside a slab stands on V2.GRASS_TOP.
- The loaded-lib route: paste the library once (or concatenate it), `_G.VW_V2`, chunks start `local V2 = V2 or _G.VW_V2`.

--------------------------------------------------------------------------------
CAMERA POSITIONS FOR STILLS (world coordinates; none taken: Studio was not rendering). Dusk, in play, from the Game Master's session or Aiden's:
--------------------------------------------------------------------------------
1. Arrival: camera (0, 207.5, 66), look_at (0, 209, 30): spawn tile, the carpet, the statue gallery both sides, the portal with PLAY.
2. Gallery from the lane: camera (0, 206, 46), look_at (-10, 208, 38) for the west row; (0, 206, 46) to (10, 208, 38) for the east.
3. ClassesHall front: camera (-24, 208, 8), look_at (-41, 209, 8): CLASSES over the arch, banners, pillars. Inside: camera (-46, 206, 8), look_at (-75, 207, 8).
4. IndexLibrary front: camera (-22, 208, -56), look_at (-42, 210, -56): INDEX over the arch. Inside: camera (-46, 206, -56), look_at (-75, 207, -56).
5. Garden: camera (-44, 212, -14), look_at (-60, 203, -28).
6. Leaderboard row: camera (0, 207, -42), look_at (0, 212, -68).
7. The walkways at dusk: camera (-30, 207, 20), look_at (-36, 205, 8) (west strip to the hall); camera (22, 207, 40), look_at (25, 204, -20) (East strip).

--------------------------------------------------------------------------------
ISSUES
--------------------------------------------------------------------------------
- None blocking.
#1 [MEDIUM]: Studio is not rendering, so no stills and no key E test
Location: the Studio window of place 102398406188704 (client RenderStepped 0 a second, viewport 1 x 1)
Expected: screenshots of the new art and an E press that opens ClassesPanel / IndexPanel.   Actual: screen_capture timed out twice; E (keypress and InputHold) did not open a panel, because ProximityPrompts are shown only on rendered frames.
Impact: nothing about how the hub looks, or that E opens the two panels, was seen by anyone this run; the wiring is unchanged (contract identical) but the claim is unproven.
Fix: Aiden or the Game Master - restore the Studio window (the computer-use route is not mine: Aiden declined it before), then rerun two short checks: the stills in the camera list, and E at the two anchors.
#2 [MEDIUM]: C115 will read LeaderboardService's run-time attribute as a change
Location: ServerStorage.VoxelTest.MapPrint (Contract) / WorldHarness C115; Workspace.Map.LeaderboardRow.Board_*.StatueSlot
Expected: the three StatueSlot lines identical to the saved place.   Actual: with LeaderboardRow dressed they carry `StatueChanged=<time>` (set at run time by LeaderboardService, read by HubFx), so C115 compares them as changed. Ignoring that one attribute, 70 of 70 contract items match.
Impact: a false C115 failure now that LeaderboardRow is in the dressed list.
Fix: luau-scripter - make MapPrint.Contract (or C115) skip the attribute StatueChanged.
#3 [LOW]: the statues add bot stalls; Plaza blocks 14 of 44 open straight walks (Gate B: 5)
Location: ServerStorage.MapV2.Plaza (the six plinth boxes, the two south trees, the portal braziers)
Expected: no solid on a HubWaypoint line.   Actual: Brains.Hub walks straight to a waypoint with Humanoid:MoveTo. Of the 44 straight walks the rest of the map leaves open, 14 now cross a Plaza solid (13 head-on). The statue boxes account for 8 crossings (walks 01-09, 01-10, 01-11, 02-11 and 03-10 are among them), the two south corner trees for 3 each (moved to the corners so their canopies stay off the statue labels; waypoints 10 and 11 end there), the north-west tree 1 and the portal braziers 1 each (as at Gate B); one walk can be crossed twice. The best three-pair gallery I found (a search over every column and row spacing, then a 2-stud nudge) sums to 8 crossings for the statues alone; the stretch between the portal and the spawn is crossed by too many lines to clear them.
Impact: a bot that walks into a plinth stalls until BotNav's stuck jump (the plinth is 3.9 tall, so it may hop on) or MoveTimeoutSeconds, then Brains.Hub pauses and picks again; nothing is stranded. Hub bots do not run in Studio, so it was not watched.
Fix: luau-scripter or world-builder - at a later pass give bots two waypoints on the gallery's outer sides (or path with PathfindingService in Brains.Hub); not this task.
#4 [LOW]: Candle_Cluster_Pane is not in HubLighting's Glow list; Forge_Hearth not in HubWorldFx
Location: Controllers/HubLighting, Controllers/HubWorldFx
Expected: the library's two candle lights come on at dusk.   Actual: 50 of 52 Glow lights are on; the two off are the candle panes (known; the scripter's next pass). The forge is part B.
Impact: the library's lecterns have no candle glow until the list names Candle_Cluster_Pane.
Fix: luau-scripter - as already noted by the designer.
#5 [LOW]: an old Training gate post still overlaps one of my canopies
Location: LeaderboardRow/Ends/EndTree_East (canopy) against Workspace.Map.TrainingYard.GatePostN (old; my ClassesHall planting already avoids Decor's AutumnTree_7 trunk)
Expected: -   Actual: a canopy overlaps an old gate post that part B removes.
Impact: none after part B.
Fix: none now.
#6 [LOW]: Gate B's crate stack and pumpkin overlap at a corner (unchanged)
Location: MapV2.LockerBooth.Courtyard.CrateStack_North, Props.PumpkinStallNorth
Expected: -   Actual: boxes overlap by a few tenths; this is the Gate B arrangement Aiden saw, re-run unchanged for T40.
Impact: none visible.
Fix: none.

--------------------------------------------------------------------------------
WAITING ON AIDEN:
- { "gate": "studio_ui", "ask": "Studio's window is not rendering (minimised or covered), so no still and no E-press test of the new hub could be taken. Please bring the VoxelWars Studio window to the front (or tell the Game Master to), then the stills in this report's camera list and E at the ClassesHall and IndexLibrary prompts can be run. The look of dusk over the new zones, the statue gallery, the words over the two arches and the garden are your call at the next gate.", "since": "2026-11-05" }

READY FOR REVIEW
