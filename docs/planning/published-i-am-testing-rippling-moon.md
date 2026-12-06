# VoxelWars Release 4: 50-player servers, no one left waiting, maps fitted to the new movement

## Context

Release 3 is live:
- Wave 1, v771: knockback about 9 studs on a walk hit and 17.5 on a sprint hit, gravity 115 with jump height 4.3, fall damage.
- Wave 2, v782: Bed Wars loop.
- Wave 3, v783: TNT.

Aiden (24 Nov):
> my next concern is scalability. If we want to support 50 players per server, what about edge players? How do we load balance this issue. On top of that I'd like to scale the maps better to the character sizes and movement now that we have that in place.

His answers:
- **Edge players** means overflow and waiting: the players left over when matches or arenas are full.
- **50 players** means more matches at once, with today's match sizes.
- **Maps:** fit island spacing, island and arena size, and build space and height to the movement.

**Today** (from two code surveys; file:line in the survey reports):
- **Server size:** Max Players is already 60 (state.json:197).
- **No cross-server code:** no teleports, no MemoryStore, no MessagingService. The decision recorded 2026-10-29 is "all modes stay in one place".
- **Queues** (QueueService): one per mode, and each tick launches at most one match per mode. Leftover players start a fresh 10 s countdown. Bot seats show after 8 s.
- **Bots:** at most 16 per server, and the 2 hub bots count against that (open bug Q1-2). When the bots run out, a leftover group under the minimum is put back to wait.
- **Arenas:** MatchService runs any number of matches at once, with slots 900 studs apart on X. Arenas are built block by block, one Part per block. The build pauses every 400 blocks, but that counter restarts on each fill call.
- **Arena part counts:**

  | Arena | Parts |
  |---|---|
  | Bed Wars, 4 teams | 2,333 |
  | Sky Wars, 8 players | 1,273 |
  | TNT Run | 2,499 |
  | Murder Mystery | 1,883 |
  | Hub | about 2,300 |

  At 50 players spread over 7-9 arenas, that is about 15-20k parts before any placed blocks.
- **Streaming:** StreamingEnabled is on with a target radius of 1024, which is more than the 900-stud slot spacing, so clients stream the neighbouring arena.
- **Hot paths:**
  - FallService samples every participant at 20 Hz with up to 9 rays each: about 12k rays/s at 66 characters.
  - Lobby_Snapshot goes to every player, including those in matches, at 1 Hz or more, and walks every match each time.
  - ArenaDecor counts every workspace part on each decorated start (4-10 ms).
- **Never measured:** a full server.
- **Maps** (built in each Mode.Build; decor is separate and non-solid): every playable map dates from the old gravity and the 1-stud knockback.

  | Island | Size | Problem |
  |---|---|---|
  | Bed Wars team | 39 studs (radius 6) | from spawn, a sprint hit leaves 2.5 studs; the Iron/Gold pads are 4.5 studs from the edge, so one walk hit throws you in |
  | Bed Wars diamond | 21 studs | |
  | Sky Wars | 21 studs (radius 3) | one sprint hit off from the centre |
  | Sky Wars ring | fixed at 66 studs | neighbour gaps run from 9 blocks (8 players) to 37-55 blocks (2 players) |

  - Training's void isle is a 6-stud gap, jumpable although its Config comment says "a block to bridge". Its outer dummies sit past the backstop.
  - Only a few sizes are Config rows (IslandDistance, IslandRing, Size); the rest are literals in Build.
  - Every map change drags along the decor copies:
    - MetaConfig KeepOutCells and its zone boxes;
    - the arena JSON keep-out, reach and top rules (make_town_art.py regenerates world/91-97);
    - the ArenaDecor set rebuilds (the fix3 I/U calls are the pattern);
    - C124;
    - the harness coordinates in GameplayHarness, LoopHarness and TrainingHarness.

## Step 0: the beanie corner fix (BEANIE-CORNER, from Aiden's clip)

**Cause** (the experience-designer proved it from kitlib/geom.py): the crown's built 45-degree faces (1.08868) and the cuff's chamfer faces (1.08869) are 0.00001 apart between y 0.435 and 0.64. They are coplanar, so the red crown z-fights through the white cuff's four corners.

**Fix:** tools/kit/make_wear.py:841 `r_side=0.34` -> `0.38`. That puts the crown 0.0166 inside the cuff, and check 16 cover still clears the head corner by 0.026. Its run plan is in plans/...-agent-a2e809f4c519aec0d.md:
1. A reproducibility `--merge`.
2. A before measure and stills, with the in-memory wrapper because `--stills` is broken by `Cos_Title_*`.
3. The edit.
4. A dry `--merge` and the measure: PASS needs >= 0.01 inside.
5. The real `--merge`, with a G2 retire if the frozen image moves.
6. The after stills.

**Then Studio:**
1. **Aiden's OK** to upload the new item image.
2. **Upload** with upload_image, and record the id in uploaded-wear.json.
3. **Regenerate the filing chunk:** `make_filing.py --family wear --file`.
4. **Aiden imports the FBX:** File > Import 3D of hats/items/W0B_Hat_Beanie.fbx (Stud, factor 1, Merge Meshes off, No Rig). The MCP cannot import.
5. **Run 46_file_wear.luau.**
6. **Verify:** KitDigest, a Locker close-up from the clip's angle, C130/C133, then the mirror and the gate.
7. **Publish:** board, clean-up, preflight, Aiden's Alt+P, then the version proof.

## Wave A: 50 players, no one left waiting (measure first, then fix what the numbers show)

**A1. Load harness** (new Studio-only `ServerStorage.VoxelTest.LoadHarness`, loaded like LoopHarness):
- A Studio-only bot ceiling: a Config row read only under Config.IsStudio, so live keeps 16.
- `tLoad {mix}` starts a realistic 50-participant mix at once: 4 Bed Wars of 8, 2 Sky Wars of 8, 2 Duels and 1 TNT Run, filled with bots.
- It records over 120 s:
  - server Heartbeat: mean, p95 and worst frame;
  - Stats memory;
  - workspace part count;
  - each arena's build and teardown time, and its worst single frame;
  - FallService and Lobby_Snapshot time per tick (os.clock around each loop).
- It gives a baseline before any change, and the same reading after each fix.
- Bots are server-simulated, so this measures server CPU, parts and memory, not 50 clients' bandwidth.

**A2. Queue: no one waits** (QueueService, BotService, Config rows):
- Each tick, launch every match a queue can fill. Today it launches one per mode per tick.
- **Leftover rule:** players left under the minimum after a launch get a short countdown (a LeftoverSeconds row, about 4 s), then bot fill at once. No fresh 10 s plus the 8 s wait.
- **Bots:**
  - The hub bots are released before a match needs them, and the fill stops counting them (fixes Q1-2).
  - A BotReserve row keeps seats for leftover fills, so busy servers never strand the last few players.
- **Waiting from Training:** a queued player can stay in Training, or enter it while waiting, and is pulled into their match when it launches. The queue panel says so ("Next Bed Wars in 0:06 — practise while you wait").
- **New check C172 Queue** (the harness injects queued players and bots):
  - 9, 17 and 23 players queued for Bed Wars all launch within 15 s;
  - an odd Duels player gets a bot within 12 s.
  - Each control (today's one-launch rule) must fail.

**A3. Streaming and spacing:**
- ArenaSpacing 900 -> 1,400 (a Config row). That is above the 1024 target radius plus the largest arena radius of about 150, so a player streams only their own arena and the hub stays out of range.
- The alternative is to lower Workspace.StreamingTargetRadius. The harness reading decides.

**A4. Hot paths**, each only if A1 shows it matters and each behind its own switch row:
- Lobby_Snapshot goes only to players in the hub. In-match players get it when they return.
- FallService:
  - an early exit for grounded, still bodies;
  - the character list and ray params built once per tick, not per sample.
- Arena build: a per-frame block budget shared across every arena being built, which fixes the per-call counter, so several arenas starting at once never spike a frame.
- ArenaDecor: keep a running part count from the DescendantAdded and DescendantRemoving signals it already watches, instead of a full count per start.
- A per-server arena cap, Config rows MaxArenas and ServerPartBudget: launches past the budget wait, and their queue panel shows it.

**A5. Server size:** Aiden's choice in Game Settings (his studio_ui gate):
- Keep 60, which is what the place has now; Wave A is tested at 50 and 60.
- Or set 50.
- Cross-server balancing stays Roblox's own server fill. The recorded teleport seam stays for later.

## Wave B: maps fitted to the movement (Config rows first, then the decor follows)

**Targets** (walk hit 9 studs = 3 blocks; sprint hit 17.5 = 6 blocks; the longest jump 13.1 studs = 4.4 blocks):

| Mode | Change |
|---|---|
| **Bed Wars** | Team islands radius 6 -> 8 (51 studs). Generators, bed and shop at least one sprint hit (6 blocks) in from the outer edge. IslandDistance 30 -> 33 cells, so the bridge to the centre stays about 17 blocks. Centre radius 6 -> 8. Diamond islands radius 3 -> 4. Build bounds +4 cells; build height unchanged (24 blocks, so a fall from the top is lethal by design). |
| **Sky Wars** | Islands radius 3 -> 4 (27 studs), with chest and tree inside. The ring radius scales with the players launched (a RingGapBlocks row of about 11), so neighbour gaps stay about 9-13 blocks from 2 to 8 players. Centre radius 6 -> 7. Bounds follow the ring. |
| **Training** | The void isle gap becomes 5 blocks (15 studs, more than the 13.1-stud jump, so you must bridge, as the Config comment intends). The backstop is widened to cover the outer dummies (x ±7). |
| **Duels, TNT Run, Spleef, Murder Mystery** | No change. Duels is walled with no void; the other three have no knockback. |

**How:**
- New Config rows for every hard-coded size touched: Bed Wars TeamRadius, CentreRadius, DiamondRadius, DiamondCell; Sky Wars IslandRadius and RingGapBlocks; Training VoidGap.
- Build reads the rows, and every position inside (bed, generators, shop, chest, tree) is derived from the radius, not literal.
- **Decor follows:**
  - KeepOutCells and the zone boxes are derived from the same rows. MetaConfig reads Config where it can; otherwise a generator writes both.
  - The arena JSON rules are updated, `make_town_art.py --arenas` is rerun, and world/91-97 regenerated.
  - The ArenaDecor sets are rebuilt with checked I/U calls, the fix3 pattern.
  - C124 is rerun at gravity 115.
- **Harness coordinates update:** LoopHarness's Bed Wars layout vectors, GameplayHarness SKY_ISLAND_TOP and the Fall drop stands, TrainingHarness STAND_OFF and TEST_CELL, and bot routes and targets (Bed Wars wool target, BridgeMinBlocks).
- **New check C173 MapFit**, per mode:
  - every gap between playable islands is longer than the sprint-jump reach plus 1 block (bridging required);
  - each island's centre-to-edge is at least one walk hit plus 1 block;
  - generators, bed, shop and chest are at least one sprint hit from the void edge;
  - build bounds contain every island;
  - the decor keep-out equals the build bounds;
  - the arena's part count is under its budget.

  Each control is today's literal map, which must fail.
- **Part counts:** bigger islands add parts (Bed Wars about 2,333 -> about 3,400). If A1 shows the part budget binds, Wave C below comes before the Wave B publish.

**Wave C (only if A1 or B shows the part budget binds): merge unbreakable map geometry.**
- Where the map's own blocks cannot be broken (check VoxelService's rule per mode; for example Bed Wars map blocks), build island cores as greedy-merged boxes. The decor isles already do this.
- Keep single blocks only where they can be broken or placed against. Expect an arena's parts cut by half or more.

## How it runs (the Release 3 method)

- Offline prep for each wave by the luau-scripter (contract and builders), review by the luau-reviewer in three lenses (correctness, security, publish safety), and an integrator for the digest chain, every-prefix gates, checked apply calls and rollback.
- Ultracode workflows only if Aiden opts in again.
- Studio is applied one step at a time under DevPlayLock. Each wave's switch is off until its checks pass:
  - **Wave A:** C172, the LoadHarness readings and the C170/C171 reruns.
  - **Wave B:** C173, C124, C170, C171, and the Training and Bot reruns.
- A computer-player test play by real input follows.
- Then the board, clean-up, preflight, Aiden's Alt+P, and the version proof (published-versions plus the .rbxl script-chunk sizes) with the schema snapshot.
- Each wave is its own publish:
  1. Step 0, the beanie.
  2. Wave A.
  3. Wave B (with C if needed).
- Rule carried from Release 3: two failed checks after a fix and the feature ships switched off.

## Critical files (src-mirror)

- **Services:** ServerScriptService/Server/Services/QueueService.luau, BotService.luau, MatchService.luau (slots, ArenaSpacing), FallService.luau, LobbyService.luau (Lobby_Snapshot), ArenaDecor.luau, VoxelService.luau (build pacing, the breakable rule).
- **Modes:** ServerScriptService/Server/Modes/BedWars.luau, SkyWars.luau, Training.luau.
- **Config:** ReplicatedStorage/Shared/Config.luau (new rows), MetaConfig.luau (KeepOutCells, zones).
- **Tests:** ServerStorage/VoxelTest/ new LoadHarness; C172/C173 in it or a MapHarness; updates in GameplayHarness, LoopHarness, TrainingHarness, ArenaHarness.
- **Art:** art/world/arena-*-placement.json and arena-isle-shapes.json; tools/world/make_town_art.py; world/91-97_arena_*.luau.
- **Beanie:** tools/kit/make_wear.py; art/kit/wear/hats/*; art/kit/wear/uploaded-wear.json; world/46_file_wear.luau.

## Verification

- **Step 0:**
  - The measure script proves the crown is 0.0166 inside the cuff.
  - A Locker close-up still from the clip's angle shows no red at the cuff corners.
  - KitDigest equals the manifest.
  - The published .rbxl holds the new mesh and texture ids.
- **Wave A:**
  - LoadHarness at 50 participants: server Heartbeat p95 at or above 55 Hz, and no frame over 50 ms while several arenas build.
  - Memory and part count under the new budget.
  - C172: nobody waits more than 15 s at 9, 17 and 23 queued.
  - The reruns pass.
  - A live first-hour reading of server memory and heartbeat in the Developer Console by Aiden (closes GC-3).
- **Wave B:**
  - C173 passes with its controls failing first.
  - C124 decor reach is at or above 1.5 studs.
  - Test play by real input: a Bed Wars bridge to the centre, a sprint hit at the island edge, Sky Wars with 2 and 8 players, and the Training bridge.
  - Aiden plays and gives feel notes, which become Config retunes.
