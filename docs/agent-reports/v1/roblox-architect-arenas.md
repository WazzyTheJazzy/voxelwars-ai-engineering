# VOXELWARS ARENAS — Architecture Document
Cycle: voxelwars polish round, Slice 6 (match-map decor), ultracode wave 1 | Studio: not provided (place "VoxelWars", universe 10773531246, placeId 102398406188704). I made no Studio calls. | Report path: T-Interactive/games/voxelwars/reports/v1/roblox-architect-arenas.md (I have no Write tool. The Game Master files this message verbatim there and as T-Interactive/games/voxelwars/architecture-arenas.md)
Architecture: T-Interactive/games/voxelwars/architecture.md (modes, bots, harness), architecture-town.md (MapTown/HubDress/WorldKit pattern) and architecture-vault.md (house style). I read all three from disk. | Task: TYPE B. Specify the decor pass on the 6 match maps and the Training arena, all behind Theme.Polish. Cover the decor zones per mode in arena-local studs, the new pieces, the Config rows, the module API, the call site, the checks, the walkthrough, the budgets, the risks and the rollback. Kits: T-Interactive/kits/README.md. No monetization, paid random items, free text, trading or pricing change.
Task type: B | Genre: Hypixel-style voxel minigame network with a walk-in town hub (Aiden's choice, unchanged)
HOOK: Six voxel minigames that always start (honest [BOT]s fill the empty seats), and every match pays Gold and XP into a sunlit, river-ringed island town where you walk into the Forge, the Vault and the Classes hall to spend it, then fight for a statue in the Hall of Fame across the bridge.
ORIGINALITY CHECK: PASS
Originality source: online (apis.roblox.com omni-search "bedwars skywars", 2026-11-07). This verdict covers the arena decor only. The game-level RISK against Easy.gg BedWars (architecture.md, architecture-hub.md) still stands, and keeping it is Aiden's call.
CONTENT LABEL TARGET: Mild, as declared (Violence Repeated/Mild; paid random items with the policy API respected); audience 16+
KITS USED: none
PART BUDGET: 5000 (hard limit 5000; actual before this cycle: Workspace.Map 1,828 in play, about 2,300 in the whole Workspace with one player and no arena). Each decor set is capped at 160 parts; Bed Wars is the largest at 150. At most 3 competitive matches and 4 Training arenas are dressed at once. A set is admitted only when live parts + set + the mode's growth headroom ≤ 5,000, and decor is shed newest-first whenever the live count passes 5,000, so decor never holds the count above 5,000. With one player in Studio every mode is admitted Full at its start. The tightest case is Bed Wars with 4 teams (6 bots): 2,300 + 96 + 2,333 + 150 + 100 = 4,979. TNT Run is 2,300 + 2,499 + 54 = 4,853.

## REVISION NOTES
I checked each finding against the source before deciding.

1. **ACCEPTED.** Roots_Hanging's box top sits 0.36 above its pivot (manifest.json:3381-3396, centre y −3.962, height 8.643).
   - Underside rows now give the **top centre of the box** (anchor `boxTop`), not the pivot.
   - The generator and `90_arena_art_lib` compute the pivot from the manifest box of whichever piece they place, the real one or its stand-in, and they check both.
   - Every Roots row is re-set. Bed Wars Roots use k0.8 (half 1.34). The Training row moves to (0,−6,−22.5).
2. **ACCEPTED.** Flowers_Asters is 1.68 × 2.221 (manifest.json:1361-1376), so at yaw 120 its half-width is 1.38.
   - CellSkin yaws must now be multiples of 90 (`CellSkin.YawStep = 90`, checked by ValidateSet and the generator).
   - The rows are now (−9,0,−78) yaw 90 and (15,0,−96) yaw 180.
   - MaxHalf stays 1.25 (flowers reach 1.11 + 0.04).
3. **ACCEPTED.** The table Logs sit at y 1 (MurderMystery.luau:107-118).
   - The Inlay rule now reads: each covered cell holds a non-Placed, non-Bed block at y 0, **and y 1 is empty or holds a non-Placed block inside a BlockSkin zone of the same set**.
4. **ACCEPTED for Bed Wars, REJECTED for Training.**
   - Bed Wars:
     - Underside pieces must hang from a map block and fit inside their hang cell (half ≤ 1.4, `UndersideHang`).
     - The centre `Cliff_Hanging_A k0.6` is removed, and Shrine_Drip shrinks to 2.8 wide.
     - Decision 4 now names CellSkin and Underside as the two allowed exceptions.
     - C124 Clear reports every Underside volume inside BuildMin..BuildMax.
   - Training keeps its k1.55 cliff. Training is private (one real player per arena; Task, Config.luau:533-537), and bot sight ignores decor (BotNav includes only BlockFolder), so nobody is there to hide from. Kit.luau:50-60 with depth 1 gives a flat bottom at −6, so the cliff never clips the island.
5. **ACCEPTED.** By Kit.luau:50-60, the r6/d4 cones reach −15 and the r3/d3 diamond cones reach −12. Section 1 now says so.
   - Section 4 places each drip in its own column under that column's lowest block, with the arithmetic shown.
   - Clear checks Underside boxes against every non-Placed block.
6. **ACCEPTED.** The Shrine_Ring chamfer is now 1.25, so |x|+|z| ≤ 2.95 and the ring never enters a corner cell (the Gold pad's corner (3,−36) is air: 9 + 36 = 45 > 40.96).
   - `Footprints` gives the octagon to the checks.
   - The Inlay check tests every cell the footprint covers: the pad cell and its 4 edge neighbours. All four are present at every pad.
7. **ACCEPTED.**
   - `WallSkin.LowDepth` is now 0.25, leaving a 0.05 gap to the floor-cell boxes.
   - "Meets" and "overlaps" are now strict with `OverlapEpsilon = 0.01` in both make_town_art.py and ArenaDecor.
   - The runners move to (0,·,±19.25) and (20.75,·,0), so they leave 0.25 gaps to the centre rug.
8. **ACCEPTED.** The 5 table zones and 2 bookcase BlockSkin zones carry `Groups = { "Core", "Extra" }`. They are written out literally in the Config block.
9. **ACCEPTED (HIGH).** I verified the finding: Start has no admission check (MatchService.luau:624-677), outside Training there is no placement cap (BedWars.luau:256-266), and Fill yields every 400 blocks (VoxelService.luau:34).
   - Two mechanisms now work together:
     - (a) a per-mode `GrowthHeadroom` at admission;
     - (b) a **live shed**: when the Workspace counter passes PartCeiling, a deferred step removes decor groups. Training goes first, then the newest arena; Extra groups go before Core.
   - The "never adds to a breach" and "peaks at 4,853" sentences, and the Mobile checklist, now say exactly what is guaranteed.
   - A new C124 mark, Shed, proves it.
10. **ACCEPTED (HIGH).** Harness matches never end on their own (MatchService.luau:557-561), and start never closes the previous match (BotHarness.luau:451-454, 512).
    - Every start is followed by `H("stop")`.
    - Starts go through `t124Start`, which refuses (`busy:<arenas>`) while another arena is alive unless `allowOthers`.
    - `H("reset")` runs before Budget and Close.
11. **ACCEPTED.** The Build Order now has two tracks. Track A (code, sets on stand-ins, review, mirror-gate, playtester, C124, walkthrough, save and commit) finishes before Gate M; only Track B (art) waits on Aiden.
    - The four pieces without a WorldKit stand-in get box stand-ins (one Part of the target size).
    - A new Sets control (d) moves a `Skin_*` 0.5 off its furniture.
    - The Gate M ask no longer bundles the save.
12. **PARTLY ACCEPTED.**
    - Step 0 records StreamingTargetRadius.
    - The per-client bound is derived from the server ceiling, since a client can stream only what is in the server's Workspace. Under 5,000 the heaviest coexisting decor is Sky Wars + two Training sets, about 57k triangles before LOD.
    - The walkthrough measures the worst coexisting competitive pair (Sky Wars + Spleef in slots 0 and 1).
    - **REJECTED:** non-adjacent slots. That would change `allocateSlot` (MatchService.luau:574-580) for every match under Polish and move arenas that the harness checks, all outside a decor slice. Three competitive dressed arenas cannot coexist under 5,000 anyway (section 2).
13. **ACCEPTED.**
    - Training has its own cap (`MaxDressedTraining 4`). It is shed first, and a competitive match may reclaim its decor.
    - Retention and Risk now state the realistic outcome.
    - **REJECTED:** tying the budget to the per-client view. 5,000 is the place budget the server can prove (Task), and the server's Workspace bounds every client's stream.
14. **ACCEPTED.**
    - A pure `ArenaDecor.Admit` is unit-tested with synthetic numbers.
    - Real starts are used only with deterministic settings (ceiling 0 → budget; max 0 → count).
    - Dressed compares each tier with `Admit` applied to the recorded `DecorLiveAtDress` and `DecorReclaim`.
15. **ACCEPTED.**
    - Dress refuses unless `match.State == "Loading"` and the folder is in Workspace (`none:state`).
    - Prune drops entries whose Decor is not in Workspace or whose match is Closed.
    - PathSame no longer un-parents anything: it compares a dressed Murder Mystery with a bare one.
    - I am logging the existing behaviour it exposed: Start keeps going after a Close during Build (MatchService.luau:696-710). LOW, existing, `Fix: luau-scripter`, not this slice.
16. **ACCEPTED.**
    - Section 2 now lists harness arenas, Ended arenas (6 s, MatchService.luau:548-550), Training's dummies and its 500 placed blocks.
    - The base is a function: base0 + 16 per extra character.
    - 4,853 is stated as the one-player Studio case only.

## Read this first: decisions I made, with reasons
This document goes with architecture.md, architecture-town.md and architecture-vault.md. Everything in them that is not named here still stands. Each mode's map stays exactly as its Build function makes it. Decor is a cloned, non-solid set around and on that map.

1. **The decor frame is the top centre of the arena's local cell (0,0,0), not `Arena.Origin`.**
   - Frame = `Grid.Center(match.Arena.OriginCell) + (0, BLOCK/2, 0)` (Grid.luau:15-21). For slot s that is world (900s + 1.5, 102, 1501.5).
   - In this frame, local cell (x,y,z) fills x 3x−1.5..3x+1.5, y 3y−3..3y and z 3z−1.5..3z+1.5. Every floor top is at y 0.
   - A turn by a multiple of 90° maps cell centres onto cell centres, so one Bed Wars team's rows serve all four teams.
2. **The container is a Model named `Decor`, a direct child of `Workspace.Arenas.Arena<slot>_<Mode>`.** It is never inside `Blocks` or `Props`. It goes away with the arena folder on Close (MatchService.luau:811).
3. **The placement rule is six provable classes.** **Backdrop** sits wholly outside the mode's keep-out box. Five in-volume classes are allowed only inside the zones each mode declares: **Underside**, **Inlay**, **CellSkin**, **WallSkin** and **BlockSkin**.
4. **No decor surface looks like footing within reach, and nothing stands in a playable cell, with two named exceptions:**
   - **CellSkin** is ground cover a player walks through, as in the town: flowers and tufts ≤ 2.6 tall inside one cell. A block placed there hides it.
   - **Underside** (Bed Wars) is a thin piece hanging from a map block and inside that block's column, at most 2.8 wide. A player can be inside one only after bridging under an island, and then only partly hidden.

   Generator shrines are flat rings (Inlay) plus drips hanging under the pad's own column (Underside).
5. **Margins.** Backdrop clears the keep-out box by 6 studs (3 in Duels and Murder Mystery, whose outsides cannot be reached).
6. **Sky Wars, TNT Run and Spleef get Backdrop only.** Their map blocks break, and Sky Wars islands sit at a random angle (SkyWars.luau:178). Bed Wars, Duels, Murder Mystery and Training map blocks never break, so in-volume skins are safe there.
7. **The budget is guarded twice.**
   - Admission: count caps, plus live + set + `GrowthHeadroom` ≤ 5,000, with a Core fallback and a reclaim of Training decor for competitive matches.
   - A live shed: past 5,000, decor goes first.
   - Code does not bound concurrent matches, and the bare arenas can pass 5,000 on their own (T13). Decor cannot fix that, but it never holds the count above the ceiling.
8. **Validation runs once, at boot.** It fails closed per set (one warning). Each match costs one clone and one PivotTo.
9. **No lights, emitters or sounds in decor.** Neon panes only. Matches are BrightNoon, and HubLighting, HubWorldFx and HubFx bind only to Workspace.Map.
10. **One thing reacts: a broken Bed Wars bed drops that team's banners and darkens its lantern.** All other decor is inert.
11. **One writer per file.** The world-builder writes `art/world/arena-<mode>-placement.json`. The designer owns batches 21-22 and sheet 5; it proposes moves in its report and never writes the JSON.
12. **Stand-ins make Track A complete before Gate M.**
    - The new isles, rings, drips, arch and pine use WorldKit stand-ins.
    - The stands, shelf and two furniture skins use **box stand-ins**: one SmoothPlastic Part of the target size with `StandInFor`.
    - C124 reports the stand-ins left. Gate C needs 0.

## Core Concept
Today every match map is a bare voxel construction in an empty sky. With Polish on, each mode gets its own dressed setting from the town kit and 15 new pieces:
- **Bed Wars:** team-colour home isles behind each base, stone rings around every generator, and crystals of the resource's colour hanging under each pad.
- **Sky Wars:** ruined arches on floating isles.
- **Duels:** a duelling floor between a red and a blue turret, with timber stands on both sides.
- **TNT Run:** a sandstone quarry in the sky.
- **Spleef:** snowy peaks.
- **Murder Mystery:** a manor with paintings, sconces, rugs, dressed tables and bookcases, with turrets and trees beyond the walls.
- **Training:** a practice-yard isle behind the dummies.

The decor is never solid, queryable or touchable. It is never in `Blocks` or `Props`, and it never changes a block rule, a bot path or a raycast.

## Originality Check
| Similar game | Its loop | Ours differs: loop | Ours differs: metadata | Ours differs: place structure |
|---|---|---|---|---|
| [🔥2X XP] BedWars, Easy.gg (universe 2619619496; 30,412 playing) | Bed defence, generators, kits, many themed maps | Weak (the carried game-level RISK) | Unchanged by this document | Theirs: many hand-built themed maps per mode. Ours: one code-built voxel map per mode, dressed from outside by a fixed set |
| SkyWars [SEASON 3!] (universe 3258873704; 1,230 playing) | Chest loot on ring islands | Weak (same genre loop) | Different title | Not inspected beyond the hit. Ours: a random-angle ring with four ruined-arch isles outside the build volume |
| BedFight (universe 7534782259; 512 playing) | Bed fight | Weak | Different | Not inspected |
| Underground War 2.0 (universe 3624423521; 2,946 playing) | Team war | Different | Different | Not inspected |
| OG Craft (universe 10770234667; 1,446 playing) | Minecraft-like survival | Different | Different | Not inspected |

Verdict: PASS for the decor. It adds no loop or metadata, and its layouts and pieces are our own. The game-level RISK stands.

Source: [Roblox omni-search "bedwars skywars"](https://apis.roblox.com/search-api/omni-search?searchQuery=bedwars%20skywars&sessionId=1&pageType=all)

## Content Label
The label stays Mild as declared, and this work adds no descriptor:
- no gore, blood or crime-scene props in Murder Mystery;
- no words or signs;
- no remote, text, product, price or odds.

`Weapon_Rack` appears only on Training's yard isle.

## Kit Composition
Base: none (no petsim tree fits; kits/README.md is unchanged). The hazards in kit-hazards.md (a second ProcessReceipt, custom trade chat, Permissions.UsePermissions, PROFILE_KEY, unauthorized audio) do not apply, because this work adds none of them. The pieces come from our own `ServerStorage.WorldKit` (240 models), and the new ones are Blender batches 21-22.

Art direction exception: the dressing uses the hand-modelled Gate S kit style (chunky, bevelled, painted atlas), as the town does. The match maps stay voxel blocks.

## Retention Design
- **First 60 s:** in a dressed match, the first view from a spawn shows a dressed horizon. In Bed Wars, the team-colour banners behind your generators tell you your team without reading.
  - On a quiet server the first competitive match is dressed in full.
  - A second concurrent match is dressed only where the ceiling allows (for example Sky Wars next to Spleef). Otherwise it gets its Core set or nothing.
  - A growing match can shed decor.
- **Visible progress every 30 s:** unchanged. A broken bed now also shows on its team's home isle.
- **D1 return reason:** unchanged.
- **Weekly live-ops slot:** none added. A later seasonal swap is a key change in a placement JSON, owned by liveops-designer (Phase 3).

## 1. Frame, classes, keep-out boxes
**Rows** give `pos` in local studs and `yaw` in degrees about +Y:
- Yaw 0 faces +Z, 90 faces +X, 180 faces −Z and 270 faces −X. This is `CFrame.Angles(0, rad θ, 0)`.
- A turn θ maps (x, z) to (z, −x) at 90, (−x, −z) at 180 and (−z, x) at 270. A turned row's yaw is its yaw + θ.

**Anchor:** for Underside rows, `pos` is the top centre of the placed piece's bounding box. For every other class, `pos` is the piece's pivot, its manifest origin.

**Classes** (attribute `DecorClass` on each placed model; all boxes are the AABB of `GetBoundingBox` corners in the set's frame; "overlap" and "meets" are strict by `OverlapEpsilon` 0.01):

| Class | Allowed where | Shape rule (numbers are Config rows) |
|---|---|---|
| Backdrop | Wholly outside the keep-out box (keep-out cells in studs, + Margin) | Horizontal distance ≤ 420. Y within −200..200. CastShadow false |
| Underside | Inside an Underside zone | Box top ≤ the zone top. In modes with `UndersideHang` (Bed Wars), half-width ≤ 1.4, x/z inside one hang cell inset 0.1, and the top within 0.1 of the bottom face of that column's lowest non-Placed block. The box overlaps no non-Placed block |
| Inlay | Inside an Inlay zone | Height ≤ 0.15. Covered cells (footprint overlap > 0.05 a side; the octagon per `Footprints`) each hold a non-Placed, non-Bed block at y 0, with y 1 empty or holding a non-Placed block inside a BlockSkin zone of the set. No two Inlays overlap |
| CellSkin | Inside a CellSkin zone | Yaw a multiple of 90. Half-width ≤ 1.25, height ≤ 2.6, centred within 0.25 of a cell centre, bottom 0 ± 0.1 |
| WallSkin | On a listed wall face | On the room side. Depth ≤ 0.25 below y 6.2 and ≤ 1.6 from 6.2 up. Outside door gaps. Top ≤ the face top |
| BlockSkin | Inside a BlockSkin zone | A `Skin_*` encloses its furniture blocks within +0.15 a side. Top items sit within the zone top |

**Island undersides** (from Kit.luau:50-60): an island of radius r and depth d has its lowest block in a column at dist² from its centre. For r6/d4 (Bed Wars teams and centre):

| Column dist² | Lowest layer | Bottom y |
|---|---|---|
| ≤ 3.61 | 4 | −15 |
| ≤ 11.56 | 3 | −12 |
| ≤ 24.01 | 2 | −9 |
| ≤ 40.96 | 1 | −6 |

For r3/d3 (diamond isles), the centre and its 4 edge neighbours bottom out at −12. Training's islands (depth 1) are flat at −6.

**Keep-out boxes** (cells from the Build functions; studs in the frame):

| Mode | Keep-out cells (min..max) | Source | Studs X / Y / Z | Margin | Backdrop must clear |
|---|---|---|---|---|---|
| BedWars | (−48,−12,−48)..(48,24,48) | BedWars.luau:198 | ±145.5 / −39..72 / ±145.5 | 6 | ±151.5 / −45..78 |
| SkyWars | (−40,−12,−40)..(40,30,40) | SkyWars.luau:212 | ±121.5 / −39..90 | 6 | ±127.5 / −45..96 |
| Duels | (−13,−1,−8)..(13,5,8) | Duels.luau:37-56 | ±40.5 / −6..15 / ±25.5 | 3 | ±43.5 / −9..18 / ±28.5 |
| TNTRun | (−13,−12,−13)..(13,2,13) | TNTRun.luau:51-83 | ±40.5 / −39..6 | 6 | ±46.5 / −45..12 |
| Spleef | (−11,−6,−11)..(11,3,11) | Spleef.luau:37-45 | ±34.5 / −21..9 | 6 | ±40.5 / −27..15 |
| MurderMystery | (−16,0,−16)..(16,4,16) | MurderMystery.luau:69-130 | ±49.5 / −3..12 | 3 | ±52.5 / −6..15 |
| Training | (−24,−6,−24)..(24,16,24) | Config.luau:603-604 | ±73.5 / −21..48 | 6 | ±79.5 / −27..54 |

For the three modes with build bounds, Dress compares the real `BuildMin` and `BuildMax` with the row and refuses on any difference (`none:bounds`). C124 also fails if any block lies outside a mode's keep-out box.

## 2. How many arenas at once, and the part budget
**What the code allows:**
- `allocateSlot` (MatchService.luau:574-580) takes the lowest free slot, with no cap.
- A queue match ends once no real player is left (MatchService.luau:557-572), so live queue matches ≤ real players.
- **Harness matches (Studio only) never end on their own** (line 560).
- **An Ended match keeps its arena and its Decor for EndScreenTime, 6 s** (548-550; Config.luau:69).
- Training: up to 4 arenas (Config.luau:537). Each grows by up to 500 placed blocks (547) and holds 5 dummies from its own pool (MaxDummies 20).
- Bots ≤ 16 (Config.luau:956), and they do not cap matches. A 20-player server could run about 18 Duels (about 21k parts). That is the T13 family, which exists without decor.

**Base:** base(n) ≈ base0 + 16·(n − 1).
- base0 ≈ 2,300: Workspace with one player in the hub, in Studio. C72 measured 3,261 − 1,067 = 2,194 with Training's dummies present, and I rounded up for the town's later growth.
- n is the number of characters (players and bots).
- 16 parts per character is derived (R6: 7 parts, plus accessories and a held tool). C124 measures base0 and the per-character figure.

**Arena sizes** (every block is one Part):

| Arena | Blocks + props, derived from Build | With full decor |
|---|---|---|
| BedWars 1 / 2 / 3 / 4 teams | 1,523 (2 teams) + 36; 2,273 + 60 (4 teams) | 2 teams 1,657; 4 teams 2,483 |
| SkyWars 4 / 8 players | 853 / 1,273 (+136 / +272 glass for 5 s) | 917 / 1,337 |
| Duels | 1,182 | 1,232 |
| TNTRun | 2,499 | 2,553 |
| Spleef | 1,234 | 1,280 |
| MurderMystery | 1,883 (+ gold ≤ 12) | 1,973 |
| Training | 576 + 5 dummies (≈ 80) + up to 500 placed | 616 + 80 + placed |

**Guard:**
1. **State.** Dress refuses unless `match.State == "Loading"` and the folder is in Workspace (`none:state`).
2. **Count.** Competitive (queue or harness) matches: fewer than `MaxDressedArenas` 3 dressed. Training: fewer than `MaxDressedTraining` 4. Otherwise `none:count`.
3. **Admission** (`ArenaDecor.Admit`), with `H` = the mode's `GrowthHeadroom` and `R` = the reclaimable Training decor parts (competitive only), takes the first that fits:
   - Full: live + full + H ≤ ceiling;
   - Full with reclaim: live + full + H − R ≤ ceiling;
   - Core (if `CoreFallback`): live + core + H ≤ ceiling;
   - Core with reclaim: live + core + H − R ≤ ceiling;
   - otherwise `none:budget`.

   A reclaim sheds whole Training sets, newest first, before dressing.
4. **Shed.** Whenever the live counter rises past PartCeiling, one deferred step removes decor groups until the count is ≤ PartCeiling or no decor is left.
   - Order: Training sets first; then the most recently dressed arena.
   - Within an arena: Extra groups in row order, then Core groups in reverse row order.
   - A shed group never comes back in that match. `DecorShed` on the Decor lists what went.

**Guarantee:** decor never holds the Workspace above PartCeiling for longer than one deferred step. It cannot keep the bare arenas under 5,000 (T13, open); it gives way first.

**One player in Studio:** every mode is admitted Full at its start. The heaviest cases are TNT Run (3 bots: 2,348 + 2,499 + 54 = 4,901) and Bed Wars with 4 teams (6 bots: 2,396 + 2,333 + 150 + 100 = 4,979).
- A 4-team Bed Wars then reaches 5,000 after about 21 placed blocks, and its decor sheds from AlwaysExtra onward. That is intended, and the Shed mark proves it.

**What coexists:** three competitive dressed arenas cannot fit under 5,000. The arenas with decor are ≥ 917 each, and at base0 the cheapest three already come to 2,300 + 917 + 1,232 + 1,280 = 5,729. The heaviest decor that can coexist is:
- Sky Wars 4 + two Training arenas: 2,300 + 917 + 2 × 696 = 4,609 parts, 31,008 + 2 × 13,088 = 57,184 triangles;
- Sky Wars 4 + Spleef: 4,497 parts, 56,304 triangles.

**Per client:** the place streams (HubFx.luau:12). A client in slot s can hold slots s−1..s+1 within StreamingTargetRadius (read in step 0; the engine default is 1,024). A client can only hold what is in the server's Workspace, so with decor present he holds ≤ 5,000 parts and ≤ about 57k decor triangles before LOD. The voxel maps add about 12 triangles per block.

## 3. Runtime: `ServerScriptService.Server.Services.ArenaDecor` (new ModuleScript, `--!strict`, Polish only)
API:
- `ArenaDecor.Init(): ()` runs once, before `MatchService.Init`.
  - Validates every set under `ServerStorage.ArenaDecor` and caches each set's `Info`: group part counts, tier, MinTeams, and the shed order.
  - Seeds `liveParts` from one count of Workspace BaseParts and keeps it current with `workspace.DescendantAdded` / `DescendantRemoving` (`IsA("BasePart")` ±1). The Added handler queues the shed (`task.defer`, once) when `liveParts > ceiling` and something is dressed.
  - Connects `MatchEvents.Connect("BedDestroyed", onBedDestroyed)`.
  - If the store is missing, warns once: `[ArenaDecor] ServerStorage.ArenaDecor is missing; no match is dressed`.
- `ArenaDecor.Dress(match): string` returns `"Full"`, `"Core"` or `"none:<mode|set|state|bounds|count|budget>"`. It never yields.
- `ArenaDecor.Admit(live: number, info: any, teams: number, ceiling: number, headroom: number, coreFallback: boolean, reclaimable: number): (string, { string }, number)` is pure. It returns the tier, the group names and the reclaim needed.
- `ArenaDecor.Frame(match): CFrame` returns `CFrame.new(Grid.Center(match.Arena.OriginCell) + Vector3.new(0, Config.BLOCK / 2, 0))`.
- `ArenaDecor.ValidateSet(set: Instance, modeId: string): (boolean, { string })`.
- `ArenaDecor.Report()` returns `{ enabled, store, sets = { [mode] = { ok, issues, parts, coreParts, groups, tris, version, standIns, undersideInBuild = { count, maxHalf } } }, dressed = { [matchId] = { mode, tier, parts, groups, shed, liveAtDress, reclaim } }, skipped = { [reason] = n }, shedTotal, liveParts, ceiling, maxDressed, maxTraining, costs = { lastMs, maxMs } }`.
- Studio only, each `assert(Config.IsStudio)`: `_SetCeiling(n?)` (also queues a shed check), `_SetMaxDressed(n?)`, `_SetReact(on?)`, `_SetShed(on?)`. A nil argument restores the row.

Dress (the one writer of everything under each Decor):
```lua
function ArenaDecor.Dress(match: any): string
	local t0 = os.clock()
	local modeId = match.Mode.Id
	local rows, set = ROWS.Modes[modeId], sets[modeId]
	if not rows then return skip(match, "mode") end
	if not set or not set.Ok then return skip(match, "set") end
	local folder = match.Arena.Folder
	if match.State ~= "Loading" or not folder:IsDescendantOf(workspace) then return skip(match, "state") end
	if rows.BoundsFromBuild and not boundsMatch(match, rows.KeepOutCells) then return skip(match, "bounds") end -- warns once per mode
	prune() -- drops entries whose Decor is not in workspace or whose match is Closed
	local training = modeId == "Training"
	if countDressed(training) >= (if training then maxTraining else maxDressed) then return skip(match, "count") end
	local live = liveParts
	local reclaim = if training then 0 else trainingDecorParts()
	local tier, chosen, need = ArenaDecor.Admit(live, set.Info, #match.TeamOrder, ceiling, rows.GrowthHeadroom or 0, ROWS.CoreFallback, reclaim)
	if tier == "none" then return skip(match, "budget") end
	if need > 0 then shedTraining(need) end -- whole Training sets, newest first
	local decor = Instance.new("Model")
	decor.Name = ROWS.FolderName
	decor.WorldPivot = CFrame.identity
	for _, name in chosen do set.Template[name]:Clone().Parent = decor end
	decor:PivotTo(ArenaDecor.Frame(match)) -- before parenting: one replication
	decor:SetAttribute("DecorMode", modeId) -- also DecorTier, DecorParts, DecorGroups (comma list), DecorVersion, DecorLiveAtDress (live), DecorReclaim (reclaim)
	decor.Parent = folder
	dressed[match.Id] = { Decor = decor, Match = match, Mode = modeId, Training = training, Tier = tier, Groups = chosen,
		Left = shedOrder(set.Info, chosen), Shed = {}, DressedAt = os.clock(), Parts = partsOf(set, chosen) }
	decor.Destroying:Connect(function() dressed[match.Id] = nil end)
	recordCost(os.clock() - t0)
	return tier
end
```
`skip` counts the reason and sets `folder:SetAttribute("DecorSkipped", reason)`.

Shed (deferred; `_SetShed(false)` disables it):
```lua
local function shed()
	shedQueued = false
	if not shedOn then return end
	while liveParts > ceiling do
		local entry = pickVictim() -- Training entries first, then the largest DressedAt; only entries with Left groups
		if not entry then return end
		local name = table.remove(entry.Left, 1)
		local group = entry.Decor:FindFirstChild(name)
		if group then group:Destroy() end -- DescendantRemoving lowers liveParts synchronously
		table.insert(entry.Shed, name)
		entry.Decor:SetAttribute("DecorShed", table.concat(entry.Shed, ","))
		shedTotal += 1
	end
end
```

ValidateSet (fails closed; each failure is one issue string that names the path):
1. The set is a Model with WorldPivot identity, and its children are only Folders named as the mode's Groups rows.
2. Each Folder's children are Models carrying `KitArt` and `DecorClass`. `StandInFor` is allowed.
3. No descendant is of a RefuseClasses class, and none carries a tag.
4. Every BasePart is Anchored, with CanCollide, CanQuery and CanTouch false.
5. Each model's box passes its class rule against KeepOut, its group's zones and faces, `Footprints`, `CellSkin.YawStep` and `UndersideHang.MaxHalf`.
6. Total BaseParts ≤ 160, and `DecorTris` ≤ 60,000.

onBedDestroyed (`Meta.ArenaDecor.BedOut`) acts only for Mode "BedWars", only on a dressed match, and only while react is on:
- `team = match.Teams[payload.team]` (the payload's team is the Name: BedWars.luau:334, MatchService.luau:226-227).
- In `Decor["Team" .. team.Index]` and `Decor["Team" .. team.Index .. "Extra"]`, if present (they may have been shed):
  - BaseParts matching `^Banner_%a+_Cloth$` → Transparency 1;
  - parts matching `^Lantern_Post_A_Pane$` → SmoothPlastic, #3A3A44.
- Then set `BedOut_<TeamName>` = true.

**Call site** (MatchService.luau):
- Add `local dressArena: ((Match) -> any)? = nil` after line 142. `MatchService.Init` (876-883) gains `Dress: ((Match) -> any)?` and stores it.
- In `Start`, right after `match.StartTeamCount = #match.TeamOrder` (708) and before `match.State = "Spawning"` (710):
```lua
local dress = dressArena
if dress then
	local dressOk, dressErr = pcall(dress, match)
	if not dressOk then
		warn("[ArenaDecor] dress failed", mode.Id, dressErr)
	end
end
```
A failed Build closes the match first, so it is never dressed. Training (TrainingService.StartArena → MatchService.Start) and harness starts use the same path. With Polish off the hook is nil.

**Main.server.luau:** add the following after `CosmeticService.Init()` (line 101) and before `MatchService.OnStat` (103):
```lua
local arenaDecor: any = nil
if Theme.Polish.Enabled then
	local module = Services:FindFirstChild("ArenaDecor") -- never WaitForChild: an infinite yield would stall the boot
	if module and module:IsA("ModuleScript") then
		local ok, result = pcall(function()
			local m = require(module) :: any
			m.Init()
			return m
		end)
		if ok then arenaDecor = result else warn("[Main] ArenaDecor failed; matches start undressed:", result) end
	end
end
```
Then `MatchService.Init({ ..., Dress = if arenaDecor then arenaDecor.Dress else nil })` (line 104). The boot-order comment gains "ArenaDecor (Polish) → Match". HubDress (141-150) adds its zones after Init, and the counter tracks them.

Cost: no yields. One clone of ≤ 160 parts per Dress, target ≤ 5 ms (`Report().costs`). One IsA per instance added to Workspace.

## 4. World layout per mode (`ServerStorage.ArenaDecor.<ModeId>`, rows in local studs)
Kit pieces used (parts once the `Collision_*` boxes are stripped / triangles from V2.TRIS; boxes from manifest.json, unioning every part of the piece):

| Piece | Parts / tris | Piece | Parts / tris |
|---|---|---|---|
| Tree_Large_Green | 2 / 1,756 | Tree_Small_Green | 2 / 1,239 |
| Tree_Far_Green | 1 / 344 | Rock_Boulder, Rock_Medium | 1 / 180 each |
| Lantern_Post_A | 2 / 364 | Banner_Red/_Blue/_Green/_Gold | 2 / 144 |
| Pillar_Stone | 1 / 150 | Flagpole_Pennant | 2 / 94 |
| Flowers_Asters | 1 / 180 | Grass_Tuft | 1 / 66 |
| Bush_Green | 1 / 194 | Roots_Hanging (k0.8: 2.67 × 6.91 × 2.72) | 1 / 176 |
| Cliff_Hanging_A / B / C | 1 / 569, 420, 378 | Turret_Lower/Upper/Spire_10 | 1 / 398, 568, 652 |
| Target_Archery, Hay_Bale, Weapon_Rack, Training_Post, Fence_Timber_4 | 1 / 170, 28, 258, 188, 136 | Block_Crate, Barrel | 1 / 50, 204 |
| Painting_Hills/Peaks/Ship/Portrait (depth 0.24) | 1 / 98 | Sconce_Candle (y 8.35-10.26, depth 1.57) | 2 / 138 |
| Rug_Woven_10, Carpet_Runner_28 | 1 / 18 | Candle_Cluster | 2 / 342 |

Row notation: `Key [stand-in] @ pos yaw — Class`. Underside rows read `boxTop (x,y,z)`. A `×turns` row is emitted at θ 0, 90, 180 and 270. `kN` means ScaleTo(N). `c#HEX` is the colour of the piece's `*_Pane`, which stand-ins without a pane ignore. Counts are for the real pieces, with drips counted at 440 triangles including the pane.

### BedWars (Workspace.Arenas.Arena<n>_BedWars.Decor)
- **Map facts** (BedWars.luau:150-199):
  - Team islands centred at cells d·30 (r6/d4): Team1 Red −Z (0,0,−90), Team2 Blue +Z, Team3 Green +X, Team4 Yellow −X.
  - Team1 reserved cells: Iron pad (0,−35) → (0,·,−105); Gold (2,−35) → (6,·,−105); bed (0,−33) and (1,−33); spawn (0,−30); kiosk (−4,−31).
  - Diamond isles at cells (±19,±19) (r3/d3); centre island (r6/d4, Stone) with emerald pads at cells (±2,0).
- **Groups:**

  | Group | Tier | MinTeams |
  |---|---|---|
  | Always | Core | – |
  | AlwaysExtra | Extra | – |
  | Team1..Team4 | Core | 1..4 |
  | Team1Extra..Team4Extra | Extra | 1..4 |

  Shed order: AlwaysExtra, Team1Extra..Team4Extra, then Team4..Team1, Always.
- **Team1** (Core, 15 parts; Team2/3/4 turned θ 180/270/90; `{B}` = Banner_Red/_Blue/_Green/_Gold):
  - SkyIsle_Grass_L [Cliff_Hanging_A k1.28] @ (0,−6,−190) 0 — Backdrop
  - Pillar_Stone @ (−8,−6,−186) 0 and (8,−6,−186) 0 — Backdrop
  - {B} @ (−8,−6,−184.5) 0 and (8,−6,−184.5) 0, on each pillar's front face — Backdrop
  - Tree_Large_Green @ (15,−6,−197) 30 — Backdrop
  - Shrine_Ring [Rug_Woven_10 k0.3] @ (0,0.02,−105) 0 and (6,0.02,−105) 0 — Inlay
  - Shrine_Drip [Roots_Hanging k0.8] c#E6E6E6 boxTop (0,−6,−105) and c#FFC828 boxTop (6,−6,−105) — Underside. The hang cells are (0,−35) (dist² 25) and (2,−35) (dist² 29), both with bottom −6. Their neighbours (0,−34) and (2,−34) bottom at −9 and start at z −103.5. The drips reach −103.6, so they do not clip.
- **Team1Extra** (11 parts):
  - Lantern_Post_A @ (0,−6,−178) 0 — Backdrop
  - Rock_Medium @ (−16,−6,−178) 40 and (18,−6,−181) 200 — Backdrop
  - Flowers_Asters @ (12,0,−81) 0, (−9,0,−78) 90, (15,0,−96) 180 — CellSkin
  - Grass_Tuft @ (9,0,−75) 0 and (−15,0,−84) 90 — CellSkin
  - The CellSkin cells are (4,−27), (−3,−26), (5,−32), (3,−25) and (−5,−28): rim cells with dist² ≤ 34, none of them reserved.
  - Roots_Hanging k0.8 boxTop (−3,−15,−87) and (3,−15,−93) — Underside. The hang cells are (−1,−29) and (1,−31), dist² 2, bottom −15.
- **Always** (Core, 28 parts):
  - Shrine_Ring [Rug k0.3] @ (57,0.02,57) 0 ×turns — Inlay (diamond)
  - Shrine_Drip [Roots k0.8] c#5AE6E6 boxTop (57,−12,57) ×turns — Underside. The diamond centre bottoms at −12; its edge neighbours also end at −12.
  - Shrine_Ring [Rug k0.3] @ (−6,0.02,0) 0 and (6,0.02,0) 0 — Inlay (emerald)
  - Shrine_Drip c#3CDC64 boxTop (−6,−12,0) and (6,−12,0) — Underside. Cells (∓2,0) have dist² 4 and bottom −12. Neighbour (±1,0) ends at −15 and stops at x ±4.5; the drips start at ±4.6.
  - Roots_Hanging k0.8 boxTop (0,−15,0) and (3,−15,−3) — Underside, under centre tip cells (0,0) and (1,−1).
  - SkyIsle_Grass_M [Cliff_Hanging_C k0.9] @ (175,−20,175) 45 ×turns — Backdrop
  - Tree_Far_Green @ (175,−20,175) 0 ×turns — Backdrop
- **AlwaysExtra** (18 parts):
  - 6 × (SkyIsle_Grass_S [Cliff_Hanging_B k0.6] + Tree_Far_Green) at (328.5,10,88), (93,−30,347.5), (−233.5,25,233.5), (−357.5,−15,−96), (−89.5,35,−333) and (251,−35,−251), with isle yaws 15, 75, 135, 195, 255 and 315 — Backdrop
  - Rock_Medium @ (181,−20,169) 0 ×turns — Backdrop
  - Roots_Hanging k0.8 boxTop (12,−6,9) and (−9,−6,−12) — Underside. Cells (4,3) and (−3,−4) have dist² 25 and bottom −6. Their neighbours, which bottom out at −9, stop 0.17 studs or more away.
- **Zones** (written out in Config):
  - Team1: Inlay X −2.4..8.4, Y 0..0.15, Z −107.4..−102.6. CellSkin X ±19.5, Y −0.1..2.6, Z −109.5..−70.5. Underside X ±19.5, Y −60..−6, Z −109.5..−70.5. Team2-4 are turned.
  - Diamond: Inlay ±54.6..±59.4. Underside ±46.5..±67.5, Y −60..−6.
  - Centre: Inlay X ±8.4, Z ±2.4. Underside X/Z ±19.5, Y −60..−6.
- **Counts:**

  | Groups | Parts | Triangles |
  |---|---|---|
  | Always | 28 | 8,688 |
  | AlwaysExtra | 18 | 6,016 |
  | Each team | 15 + 11 = 26 | 5,064 + 1,748 = 6,812 |
  | Full, 4 / 3 / 2 / 1 teams | 150 / 124 / 98 / 72 | 41,952 / 35,140 / 28,328 / 21,516 |
  | Core, 4 / 2 teams | 88 / 58 | 28,944 / 18,816 |

- Character: four home isles fly their colours behind each base. Every generator sits in a stone ring, with crystals of its colour hanging under its column.
- Life: on its own, the clouds drift. Reacting, a broken bed drops that team's banners and darkens its lantern.

### SkyWars
- Groups: Core, Extra.
- Core (all Backdrop):
  - SkyIsle_Grass_L [Cliff_Hanging_A k1.28] @ (175,−12,0) 90 ×turns
  - Ruin_Arch [Arch_Timber] @ (165,−12,0) 270 ×turns
  - Tree_Large_Green @ (183,−12,12) 0 ×turns
  - SkyIsle_Grass_M [Cliff_Hanging_C k0.9] @ (150,15,150) 45 ×turns
  - Pillar_Stone @ (146,15,146) 0 ×turns; Pillar_Stone k0.7 @ (154,15,152) 30 ×turns
- Extra (all Backdrop):
  - 8 × (SkyIsle_Grass_S + Tree_Far_Green) at (286.5,30,118.5), (138,−25,332.5), (−118.5,30,286.5), (−332.5,−25,138), (−286.5,30,−118.5), (−138,−25,−332.5), (118.5,30,−286.5) and (332.5,−25,−138)
  - Rock_Boulder @ (178,−12,−14) 60 ×turns; Rock_Medium @ (190,−12,6) 130 ×turns
  - Flagpole_Pennant @ (168,−12,10) 0 ×turns; Bush_Green @ (172,−12,−10) 0 ×turns
- Counts: Core 28 / 21,824; Extra 36 / 9,184; full 64 / 31,008.
- Character: four ruined arches face the fight across the void. Life: clouds; nothing reacts.

### Duels
- Groups: Core, Extra. No building (Duels.luau:32).
- Core:
  - SkyIsle_Grass_M [Cliff_Hanging_C k0.9] @ (−58,−6,0) 0 and (58,−6,0) 0 — Backdrop
  - Turret_Lower_10 @ (∓58,−6,0) (yaw 0 / 180), Turret_Upper_10 @ (∓58,8,0), Turret_Spire_10 @ (∓58,21.5,0) — Backdrop
  - Banner_Red @ (−50.5,0,0) 90 and Banner_Blue @ (50.5,0,0) 270 — Backdrop. The world-builder may move them ≤ 2 studs in x to sit flush, and reports any move.
  - Stand_Tiers_24 [box stand-in] @ (−24,0,29.5), (0,0,29.5), (24,0,29.5) yaw 180 and (−24,0,−29.5), (0,0,−29.5), (24,0,−29.5) yaw 0 — Backdrop. The bodies span z ±29.5..±38.5, outside 28.5, beyond the barrier at 22.5..25.5 (15 tall).
  - Cliff_Hanging_A k1.1 boxTop (−18,−6,0) and boxTop (18,−6,0) yaw 180 — Underside, flush under the bedrock bottom at −6.
- Extra:
  - Flagpole_Pennant @ (±36,0,±36)
  - Lantern_Post_A @ (±50,−6,±9)
  - Tree_Small_Green @ (−64,−6,−7) 0 and (64,−6,7) 180
  - Roots_Hanging boxTop (−20,−39,0) and (20,−39,0) — Underside
  - 4 × (SkyIsle_Grass_S + Tree_Far_Green) at (0,−20,−260), (0,15,280), (−300,5,90) and (300,−10,−90)
- Zones: Underside X ±40.5, Y −60..−6, Z ±25.5.
- Counts: Core 20 / 14,862; Extra 30 / 7,958; full 50 / 22,820.

### TNTRun
- Groups: Core, Extra. All Backdrop.
- Core:
  - SkyIsle_Sand_L [Cliff_Hanging_A k1.28] @ (80,−20,80) 30 ×turns
  - Rock_Boulder @ (70,−20,88) 20 and (92,−20,72) 140 ×turns
  - SkyIsle_Sand_S [Cliff_Hanging_B k0.6] @ (115,10,0) 0 ×turns
- Extra:
  - Block_Crate @ (84,−20,84), (87.5,−20,84), (85.5,−17,84) ×turns
  - Barrel @ (78,−20,90) ×turns; Lantern_Post_A @ (90,−20,90) ×turns
  - Rock_Medium @ (66,−20,76) and (96,−20,84) ×turns
  - 6 × SkyIsle_Sand_S at (280,−30,0), (165,25,286), (−140,−30,242.5), (−330,25,0), (−140,−30,−242.5) and (165,25,−286)
- Counts: Core 16 / 9,760; Extra 38 / 7,192; full 54 / 16,952.
- Nothing stands below the play area: a falling player dies at y −47 and must not see ground he never reaches.

### Spleef
- Groups: Core, Extra. All Backdrop.
- Core:
  - SkyIsle_Snow_L [Cliff_Hanging_A k1.28] @ (72,−16,72) 30 ×turns. Its AABB starts at x and z ≥ 42.7, outside 40.5.
  - Pine_Snow [Tree_Small_Green] @ (66,−16,80) 0 and (80,−16,64) 70 ×turns
  - SkyIsle_Snow_S [Cliff_Hanging_B k0.6] @ (110,14,0) 0 ×turns; Pine_Snow @ (110,14,0) 0 ×turns
- Extra:
  - Rock_Medium @ (60,−16,70) and (84,−16,76) ×turns
  - Pine_Snow @ (78,−16,82) ×turns; Lantern_Post_A @ (64,−16,66) ×turns
  - 6 × SkyIsle_Snow_S at (280,25,0), (165,−30,286), (−140,25,242.5), (−330,−30,0), (−140,25,−242.5) and (165,−30,−286)
- Counts: Core 20 / 16,720; Extra 26 / 8,576; full 46 / 25,296.

### MurderMystery
- **Map facts** (MurderMystery.luau:69-130, Size 15):
  - The floor top is at y 0 over ±46.5. The outer brick walls' inner faces are at ±46.5, with tops at 12.
  - Quartz room walls at cells ±5 have faces at ±13.5 and ±16.5, with tops at 9. The door gaps (with 0.5 margin) are −35..−25, −5..5 and 25..35.
  - Tables are 2 Logs at y 1, centred at (−28.5,·,−30), (31.5,·,30), (−28.5,·,30), (31.5,·,−30) and (1.5,·,0).
  - Bookcases (Planks) sit at x ±42, z −7.5..7.5, y 0..6.
  - Floor cells are x and z −14..14 with y 1 and y 2 empty.
- Groups: Core, Extra.
- Core:
  - Turret_Lower_10 @ (61,−3,61) 0, Upper @ (61,11,61), Spire @ (61,24.5,61), all ×turns — Backdrop
  - Tree_Large_Green @ (0,−3,66) 0 ×turns and Tree_Far_Green @ (30,−3,64) 0 ×turns — Backdrop
  - Skin_Table_2x1 [box stand-in] @ the 5 table centres, y 0, yaw 0 — BlockSkin
  - Skin_Bookcase_5x2 [box stand-in] @ (42,0,0) 270 and (−42,0,0) 90 — BlockSkin
- Extra:
  - **Paintings** (WallSkin; middle of the painting on the face; depth 0.24):
    - Hills (−31.5,4.5,−46.5) 0; Peaks (0,4.5,−46.5) 0; Ship (31.5,4.5,−46.5) 0
    - Ship (−31.5,4.5,46.5) 180; Hills (0,4.5,46.5) 180; Peaks (31.5,4.5,46.5) 180
    - Peaks (−46.5,4.5,−31.5) 90; Portrait (−46.5,8.5,0) 90; Hills (−46.5,4.5,31.5) 90
    - Hills (46.5,4.5,−31.5) 270; Portrait (46.5,8.5,0) 270; Ship (46.5,4.5,31.5) 270
    - Portrait (−13.5,4.5,9.25) 90; (13.5,4.5,−9.25) 270; (−9.25,4.5,−13.5) 0; (9.25,4.5,13.5) 180
  - **Sconce_Candle** (WallSkin, origin at floor height on the face): (±7,0,−46.5) 0; (±7,0,46.5) 180; (−46.5,0,±7) 90; (46.5,0,±7) 270
  - **Shelf_Wall_MM** [box stand-in] (WallSkin, middle at y 7.4): (−46.5,7.4,±39) 90; (46.5,7.4,±39) 270; (±9.25,7.4,−16.5) 180; (±9.25,7.4,16.5) 0
  - **Rug_Woven_10** @ the 5 table centres, y 0.02, yaw 0 — Inlay. The table cells pass the Inlay rule through the BlockSkin exception.
  - **Carpet_Runner_28** @ (0,0.02,−19.25) 0, (0,0.02,19.25) 0, (−19,0.02,0) 90 and (20.75,0.02,0) 90 — Inlay. They run through the centre room's doorways and leave ≥ 0.25 studs to the centre rug (x −3.5..6.5, z −5..5).
  - **Candle_Cluster** @ each table centre, y 3.15 — BlockSkin (top, y 3.15..4.4)
- Zones (Config, literal):
  - Inlay X/Z ±46.5, Y 0..0.15 (Extra).
  - BlockSkin (Core and Extra), each table's log box + 0.15 a side, Y −0.05..4.5:
    - NW X −31.65..−25.35, Z −31.65..−28.35
    - NE X 28.35..34.65, Z −31.65..−28.35
    - SW X −31.65..−25.35, Z 28.35..31.65
    - SE X 28.35..34.65, Z 28.35..31.65
    - Centre X −1.65..4.65, Z −1.65..1.65
  - Bookcases X ±40.35..±43.65, Z ±7.65, Y −0.05..6.15.
  - 12 WallSkin faces:
    - 4 outer faces (top 12, no gaps).
    - 8 room-wall faces at X and Z −16.5 (into −), −13.5 (into +), 13.5 (into −) and 16.5 (into +). Top 9, gaps DOORS.
- Floor-cell rule: for every `match.Data.FloorCells` cell, the box (centre ± 1.2, y 0.15..6.2) meets no decor. WallSkin reaches ±13.25 and ±16.75; the boxes start at ±13.2 and ±16.8.
- Counts: Core 31 / 17,572; Extra 59 / 6,944; full 90 / 24,516.
- Life: inert (the candle panes are Neon, with no light).

### Training
- Map facts: island r8/d1 (flat bottom at −6); void isle at cell (14,0,0) r3/d1; dummies at z −12 facing the spawn. The arena is private: one real player.
- Groups: Core, Extra.
- Core:
  - Cliff_Hanging_C k1.55 boxTop (0,−6,0) — Underside (box X ±22.35, Z ±18.29)
  - Cliff_Hanging_B k0.5 boxTop (42,−6,0) — Underside
  - SkyIsle_Grass_L [Cliff_Hanging_A k1.28] @ (0,−4,−115) 0 — Backdrop
  - Tree_Large_Green @ (−16,−4,−124) 0 — Backdrop
  - SkyIsle_Grass_M [Cliff_Hanging_C k0.9] @ (105,−10,70) 20 and (−105,−10,70) 340, each with Tree_Far_Green on its centre — Backdrop
- Extra (on the yard isle, top at y −4, Backdrop):
  - Target_Archery @ (−12,·,−102), (−4,·,−102), (4,·,−102), (12,·,−102) 0
  - Hay_Bale @ (−8,·,−106), (0,·,−106), (8,·,−106)
  - Weapon_Rack @ (16,·,−118) 270; Training_Post @ (6,·,−122) and (−4,·,−126)
  - Fence_Timber_4 @ (±20,·,−98); Lantern_Post_A @ (0,·,−97)
  - Pillar_Stone @ (±10,·,−132); Banner_Red @ (±10,·,−130.5) 0
  - Roots_Hanging boxTop (39,−6,6), (45,−6,−6) and (0,−6,−22.5) — Underside
  - 4 × (SkyIsle_Grass_S + Tree_Far_Green) at (230,20,−60), (−240,−15,−40), (60,25,260) and (−80,−25,−260)
- Zones: Underside X/Z ±25.5, Y −60..−6 (main island); Underside X 31.5..52.5, Z ±10.5, Y −60..−6 (void isle).
- Counts: Core 9 / 6,642; Extra 31 / 6,446; full 40 / 13,088.

## 5. New pieces (experience-designer, `tools/world/make_world_kit.py`; Blender headless only)
These follow the Gate S kit style: hand-modelled, chunky and bevelled, with support loops and painted shading on a new sheet. All are decor-only. They have no Collision boxes and are filed with `CollisionFidelity = Box`. Panes are `*_Pane`, Neon, with no texture.

| Key | Batch | Kind (cap) | Target tris | Size W × H × D | Origin | Sheet 5 cells | Stand-in |
|---|---|---|---|---|---|---|---|
| SkyIsle_Grass_L | 21 | island (3,000) | ≤ 1,600 | 48 × 26 × 40 | top centre; flat top at y 0, 0.6 lip | isle_grass, isle_rock | Cliff_Hanging_A k1.28 |
| SkyIsle_Grass_M | 21 | island | ≤ 900 | 26 × 16 × 22 | same | same | Cliff_Hanging_C k0.9 |
| SkyIsle_Grass_S | 21 | island | ≤ 480 | 12 × 9 × 11 | same | same | Cliff_Hanging_B k0.6 |
| SkyIsle_Snow_L / _S | 21 | island | ≤ 1,600 / 480 | as Grass_L / _S | same | isle_snow, isle_rock | as Grass |
| SkyIsle_Sand_L / _S | 21 | island | ≤ 1,600 / 480 | as Grass_L / _S | same | isle_sand, isle_sandstone | as Grass |
| Shrine_Ring | 22 | prop (320) | ≤ 120 | 4.2 × 0.1 × 4.2 octagon, chamfers 1.25 (\|x\|+\|z\| ≤ 2.95), opening 3.0 × 3.0 | bottom centre | shrine_stone | Rug_Woven_10 k0.3 |
| Shrine_Drip (+ _Pane) | 22 | cliff (700) | ≤ 400 + pane ≤ 40 | 2.8 × 7 × 2.8, hangs | top centre | shrine_stone | Roots_Hanging k0.8 |
| Ruin_Arch | 22 | landmark (2,000) | ≤ 900 | 14 × 16 × 5 | ground centre, front +Z | ruin_stone | Arch_Timber |
| Stand_Tiers_24 | 22 | landmark | ≤ 1,400 | 24 × 21 × 9 (y −9..12), 3 tiers, canopy, legs, rock foot | front edge centre at the first tier's floor; extends 9 to −Z | stand_timber | box #8B5A2B |
| Pine_Snow | 22 | tree_small (1,500) | ≤ 700 | 7 × 14 × 7 | ground centre | pine_snow | Tree_Small_Green |
| Shelf_Wall_MM | 22 | furniture (400) | ≤ 300 | 6 × 2.2 × 1.4 | wall face, middle, front +Z | mm_shelf | box #6B4A2E |
| Skin_Table_2x1 | 22 | furniture | ≤ 300 | 6.3 × 3.15 × 3.3, closed shell around x ±3, y 0..3, z ±1.5 | floor centre | mm_table | box #E8E0D0 |
| Skin_Bookcase_5x2 | 22 | room (800) | ≤ 600 | 15.3 × 6.15 × 3.3, book face +Z | floor centre | mm_bookcase | box #5A3A22 |

A box stand-in is one SmoothPlastic Part of the stated size, placed at the stated origin. It is built by `90_arena_art_lib` with `StandInFor` and is replaced at the rerun after filing.

Sheet 5 is `art/world/world_atlas_5.png` (1024 px, 4 px gutters). CELLS5, in px from the top left:

| Cell | x, y, w, h | Cell | x, y, w, h |
|---|---|---|---|
| isle_grass | 4,4,248,248 | shrine_stone | 260,260,120,120 |
| isle_snow | 260,4,248,248 | ruin_stone | 388,260,248,120 |
| isle_sand | 516,4,248,248 | stand_timber | 644,260,248,184 |
| isle_rock | 772,4,248,248 | pine_snow | 900,260,120,184 |
| isle_sandstone | 4,260,248,120 | mm_shelf | 4,388,120,120 |
| mm_table | 132,388,248,120 | mm_bookcase | 388,388,248,184 |

About 44% of the sheet stays free. The cells freeze at upload as UPLOADED_CELLS5. Sheets 1-4 stay byte-identical.

Designer deliverables:
- `art/world/batch-21.fbx` and `batch-22.fbx`, manifest rows (atlas 5, sizes, centres, points), and a `TARGET5` dict enforcing the targets above as hard stops.
- Stills (`VW_WORLD_ONLY=arenas`): each mode's map rebuilt from its Build formulas as cubes, plus the decor at these rows:
  - `art/world/arena-look-bedwars.png`: camera (−8,9,−78) → (3,−2,−150)
  - `-skywars.png`: (66,9,0) → (175,−5,0)
  - `-duels.png`: (−27,8,0) → (58,10,0)
  - `-tntrun.png`: (0,8,30) → (80,−15,80)
  - `-spleef.png`: (0,8,−20) → (72,−10,72)
  - `-murdermystery.png`: (0,6,10) → (0,4,−40)
  - `-training.png`: (0,8,6) → (0,0,−115)
  - `arena-pieces-contact.png`
- Checks: check_town_frozen; atlas 1-4 sha1 unchanged; budgets; weld simulation (flat faces ≤ 10% bent, the rings above all); sizes within 2% of this table; origins as stated.

## 6. Authoring pipeline (world-builder; Edit only; `ServerStorage.ArenaDecor`)
1. **Placement files:** `art/world/arena-<mode>-placement.json` × 7, written by the world-builder from section 4.
   - Fields: `{ "mode", "version", "groups": [{ "name", "tier", "minTeams"? }], "rows": [{ "key", "standIn"?, "standInScale"?, "standInBox"? : { "size": [w,h,d], "colour": "#RRGGBB" }, "pos": [x,y,z], "anchor": "pivot"|"boxTop", "yaw", "group", "class", "scale"?, "pane"?, "turns"? }], "team"?: { "rows": [...Team1 frame...], "teams": [{ "index": 1, "turn": 0, "banner": "Banner_Red" }, { "index": 2, "turn": 180, "banner": "Banner_Blue" }, { "index": 3, "turn": 270, "banner": "Banner_Green" }, { "index": 4, "turn": 90, "banner": "Banner_Gold" }] }, "rules": { keepOut, margin, zones, faces, footprints, undersideHang } }`.
2. **Generator:** `python -I tools/world/make_town_art.py --arenas` writes `world/91_arena_bedwars.luau` … `97_arena_training.luau`.
   - It expands turns and teams.
   - For every row it computes the box (unioning every manifest part of the piece; TARGET5 for unfiled new pieces) **for both the real piece and its stand-in**. It writes both pivots (`pivot`, `standInPivot`) derived from `pos` and `anchor`, and validates both.
   - It refuses the run on any class or zone breach, an Inlay overlap (strict, epsilon 0.01), any set over 160 parts or 60,000 triangles, or a CellSkin yaw that is not a multiple of 90.
   - It writes `DecorVersion` = `"<version>-<sha1 8>"` and refreshes V2.TRIS.
3. **Library:** `world/90_arena_art_lib.luau` (asserts the place ids and Edit mode; loads after 50 and 80). `R.build(modeId, spec)` builds a detached Model `<ModeId>`:
   - WorldPivot identity, one Folder per group.
   - Each row is placed as the filed key at `pivot` if it exists, else the stand-in at `standInPivot` with `StandInFor`, else the box stand-in, else it is counted as missing.
   - It destroys `Collision_*` boxes and every Light, emitter and Sound.
   - It sets Anchored true; CanCollide, CanQuery and CanTouch false; CastShadow false for Backdrop, Underside and Inlay.
   - It applies ScaleTo and pane colours, and stamps `KitArt`, `DecorClass`, `DecorTris` and `DecorVersion`.
   - It replaces `ServerStorage.ArenaDecor.<ModeId>` in one parenting step.

   `R.verify(modeId)` runs the static rules and returns an ISSUES list. `R.stats(modeId)` returns parts, tris, standIns, boxStandIns and missing.
4. **Run order** (one Studio writer at a time under the DevPlayLock): 50 → 80 → 90 → 91..97. Nothing in Workspace is touched. The Game Master saves by computer use, never Publish.

## 7. Checks: C124 (new, `ServerStorage.VoxelTest.ArenaHarness`, server-side, Studio only)
- The `ServerStorage.VoxelTest` attribute `ArenaMarks` counts the marks passed; 9 is a full pass. Each mark's control must fail first.
- While `t124` is active, a `MatchStarted` listener records evidence for every start: harness, queue or Training.
- `t124Start(args)`:
  - refuses with `busy:<arena names>` while an arena folder exists, after waiting ≤ EndScreenTime + 2 s, unless `allowOthers`;
  - then calls BotHarness `start`;
  - returns the Dressed evidence line.

| Mark | Passes when | Control (must fail) |
|---|---|---|
| Sets | `Report().sets` holds exactly the 7 modes, each ok with 0 issues. Parts ≤ 160, `DecorTris` ≤ 60,000, and the group sum equals the set. Every BasePart is Anchored and not collide, query or touch. 0 refused classes, 0 tags. Stand-ins and box stand-ins are reported | `ValidateSet` on a copy in `VoxelTest.C124Scratch` gives exactly one issue for each of: (a) one part CanQuery true; (b) a Backdrop moved 40 studs into the keep-out box; (c) a PointLight added; (d) a `Skin_Table_2x1` moved 0.5 in x; (e) a Bed Wars drip scaled to half-width 2 |
| Dressed | Every start made without a `_Set*` override has a `Decor` Model as a direct child of its arena folder. Its DecorTier equals `Admit(DecorLiveAtDress, info, teams, 5000, headroom, true, DecorReclaim)` and is not none. DecorGroups match that answer, DecorParts equal the group sum, `GetPivot()` = `Frame(match)` ± 0.001, 5 sampled model pivots = Frame × template ± 0.01, and nothing sits under Blocks or Props. The 10 required starts are among them: Bed Wars at 1, 2, 3 and 4 teams, Sky Wars, Duels, TNT Run, Spleef, Murder Mystery and Training | One start with `_SetCeiling(0)` leaves no Decor, with `DecorSkipped = "budget"` |
| Clear | On each real map, against non-Placed blocks:<br>- Backdrop boxes miss the keep-out box and every block, and no block lies outside the keep-out box.<br>- Underside boxes overlap no block. In Bed Wars each sits inside its hang cell (inset 0.1), half ≤ 1.4, with its top within 0.1 of the column's lowest block. The Underside count and maximum half-width inside BuildMin..BuildMax are reported.<br>- Every cell covered by an Inlay (octagon per `Footprints`) holds a non-Bed block at y 0, with y 1 empty or a BlockSkin-enclosed block.<br>- CellSkin cells have a block below, are empty above and are not reserved.<br>- A Brick or Quartz block sits behind each WallSkin.<br>- Each `Skin_*` encloses its furniture cells within +0.15.<br>- No decor meets a Murder Mystery floor-cell box | Plant `C124_Probe` (1 × 1 × 1) in the Decor at the first Murder Mystery floor cell, y 2: fails. Plant a Backdrop-class probe inside the Bed Wars keep-out box: fails. Remove both |
| Inert | Bed Wars (2 teams) and Murder Mystery:<br>- 12 rays per arena aimed at sampled decor parts from 20 studs, with the game's params, hit no Decor part.<br>- `GetPartBoundsInBox` on a decor part returns no Decor part.<br>- In Bed Wars, a Wool block placed through `VoxelService.Request` on a flower cell succeeds, its box contains the flower's, and the flower is unchanged after the block breaks | One sampled part set CanQuery true: the ray finds it |
| PathSame | Path A is computed on the dressed Murder Mystery (Playing) with BotNav's agent settings, from floor cell (−12,0,−12) to (12,0,12). The command then stops that match and starts a bare Murder Mystery (`_SetMaxDressed(0)`, 2 idle bots, `player=false`), computes path B in its frame, stops it and restores the setting. A and B both give Success, the same waypoint count and frame-relative positions within 0.5 | Before the stop, a solid 3 × 9 × 3 `C124_Door` in the first doorway A crosses gives a path A′ that differs from B. Remove it |
| BedOut | Bed Wars, 2 teams: a bot breaks the other team's bed through the real path (as C09). Within 1 s that team's `Banner_*_Cloth` parts are Transparency 1, its `Lantern_Post_A_Pane` is SmoothPlastic #3A3A44, `BedOut_<Team>` is true, and the other team is unchanged | `_SetReact(false)`, then the first bed breaks: no change |
| Budget | Pure `Admit` cases (Bed Wars 2 teams: full 98, core 58, H 100, ceiling 5,000):<br>- live 4,000 → Full<br>- live 4,803 → Core<br>- live 4,842 → Core (the boundary, ≤)<br>- live 4,803 with CoreFallback false → none<br>- live 4,820 with reclaimable 40 → Full, needing 18<br>- Training at count 4 → none:count from Dress<br>Real starts: `_SetCeiling(0)` → none:budget; `_SetMaxDressed(0)` → none:count; after restoring, the tier matches Admit | live 4,843 must give none: "Core" there fails the mark |
| Shed | Bed Wars 2 teams, dressed Full. `_SetCeiling(liveParts − 1)`: within 1 s, `DecorShed` starts with "AlwaysExtra", no Core group is shed, and liveParts ≤ ceiling. Then `_SetCeiling(0)`: every group is shed, the Decor holds 0 BaseParts, and liveParts equals a fresh count. Restore | First, `_SetShed(false)` with `_SetCeiling(liveParts − 1)`: nothing is shed in 1 s, so the mark's assertion fails. Restore `_SetShed(nil)` |
| Close | After `H("reset")` and every C124 arena closed (≤ EndScreenTime + 2 s): no `Decor` under `Workspace.Arenas`; `Report().dressed` empty; liveParts equals a fresh count; each ServerStorage set keeps the part count and hash it had at t124Begin | A stray Model named `Decor` planted under `Workspace.Arenas`: fails. Destroy it |

Measured and reported, not asserted:
- base0, and parts per character ((live − base0) / characters on the 6-bot Bed Wars start);
- dress cost (ms);
- live parts for each start;
- client `GraphicsTexture` (≤ 160 MB), `Stats.FrameTime` and `Stats.SceneTriangleCount` (read in a pcall; "unreadable" if absent);
- DecorTris against R.stats.

Polish off (C114, in its switch-off session if Aiden allows the Theme flip): a harness Bed Wars start shows no `Decor`, and `Config.Meta.ArenaDecor` is nil. Without that session, the proof is the code review.

Regression with decor present:
- BotHarness C07, C08, C09, C10 (≥ 20 placements in 240 s), C12, C13-C15 and C19;
- MetaHarness C34 and C38;
- TrainingHarness C69 and C72;
- the town suite C115-C123;
- optionally AudioHarness C104-C113.

## Script Modifications
| Script | CURRENTLY | CHANGE | READS | EDGE CASES / INTERACTION |
|---|---|---|---|---|
| SSS/Server/Services/MatchService | Start: Build and Setup in one pcall (696-707), then Spawning | `dressArena` local after 142; Init gains `Dress`; Start calls it in its own pcall between 708 and 710; the header documents the hook | – | Polish off: nil, same path. A failed Build is never dressed, and a dress fault warns while the match goes on. Existing LOW, not fixed here: Start keeps going after a Close during Build; Dress refuses with `state` |
| SSS/Server/Main.server | MatchService.Init with 3 hooks (104-108) | Under Polish: FindFirstChild → require + Init in a pcall after line 101, then pass `Dress`. Boot comment changes | Theme | A missing module or an Init error means undressed matches and one warning |
| SSS/Server/Services/ArenaDecor (NEW) | – | Section 3 | Meta.ArenaDecor, ServerStorage.ArenaDecor, MatchEvents, Grid, Config.BLOCK | The one writer under each Decor. No yields in Dress; shed is deferred. Never touches Blocks, Props, characters or prompts |
| SH/MetaConfig | The Polish block (1534-2444) ends with `Meta.Hub.World` (closes at 2443) | A `do … end` block holding `Meta.ArenaDecor`, inserted before `end` (2444) under `-- Slice 6: match-map decor (architecture-arenas.md)` | – | Polish off: absent. Slice 7 adds its own block. Re-read before each exact-string edit |
| VoxelTest/ArenaHarness (NEW) | – | C124 and commands `t124Begin`, `t124Start`, `t124Report`, `t124Inert`, `t124PathSame`, `t124BedOut`, `t124Shed`, `t124Budget`, `t124Close`, `t124End`. CHECK_IDS { "C124" }. Attribute `ArenaMarks` | ArenaDecor, BotHarness handlers (start/stop/reset), TrainingService.Enter, VoxelService.Request, PathfindingService | Studio only. Restores every override and probe; t124End resets all `_Set*` |
| VoxelTest/MetaHarness | Inits the Training, Audio and World harnesses under Polish | One Init line for ArenaHarness after WorldHarness's | – | Slice 7 adds its own line; read before writing |
| VoxelTest/TrainingHarness | `trainingParts` (509-537) | Adds `out.decor` (parts under the arena's Decor). Report only | – | C72's arena figure grows by 40 in report text only |
| Unchanged | VoxelService, BotNav, Brains/*, Modes/*, CombatService, BowService, Interact, MatchCamera, AnimationPlayer, Stance, Audio*, HubLighting, HubWorldFx, HubDress, TrainingService, LobbyService | – | – | Rays, overlaps and footstep rays skip non-queryable parts. PathSame proves pathfinding ignores non-colliding parts. Block rules read records only |

World and tools:
- `make_world_kit.py`: batches 21-22, CELLS5, stills (designer).
- `make_town_art.py`: arena target (world-builder).
- `world/90_arena_art_lib.luau` and `91..97`: new (world-builder).
- `world/49_file_worldkit.luau`: atlas-5 rows after upload (Game Master).

## Data Flow
| Remote | Kind | Direction | Client payload (index or intent only) | Server validation | Effect |
|---|---|---|---|---|---|
| none | – | – | – | – | – |

None are needed:
- The server builds the decor at match start from server-owned rows and sets.
- No client asks for anything.
- BedOut runs on the server's own `BedDestroyed` event, and the shed on its own counter.

Server → client: the Decor replicates with the arena through streaming. BedOut and shed changes replicate once. Client code: none.

## Config (Balance) (new rows only; `ReplicatedStorage.Shared.MetaConfig`, inside `if Theme.Polish.Enabled then`)
```lua
	do -- Slice 6: match-map decor (architecture-arenas.md). Readers: Services.ArenaDecor, VoxelTest.ArenaHarness. Local studs:
		-- the frame is the top centre of the arena's local cell (0, 0, 0); cell (x, y, z) fills 3x-1.5..3x+1.5, 3y-3..3y, 3z-1.5..3z+1.5.
		local function box(x0: number, y0: number, z0: number, x1: number, y1: number, z1: number)
			return { Min = Vector3.new(x0, y0, z0), Max = Vector3.new(x1, y1, z1) }
		end
		local DOORS = { { -35, -25 }, { -5, 5 }, { 25, 35 } }
		local function coreExtra() return { { Name = "Core", Tier = "Core" }, { Name = "Extra", Tier = "Extra" } } end
		local function face(axis: string, at: number, into: number, top: number, gaps: any)
			return { Axis = axis, At = at, Into = into, Span = { -46.5, 46.5 }, Top = top, Gaps = gaps }
		end
		Meta.ArenaDecor = {
			StoreName = "ArenaDecor", FolderName = "Decor",
			MaxDressedArenas = 3, MaxDressedTraining = 4, PartCeiling = 5000, CoreFallback = true,
			Shed = { Enabled = true, TrainingFirst = true },
			PartsPerArena = 160, TrisPerArena = 60000, Margin = 6,
			BackdropMaxRadius = 420, BackdropY = { Min = -200, Max = 200 },
			InlayMaxHeight = 0.15, InlayCover = 0.05, ZoneSlack = 0.05, OverlapEpsilon = 0.01,
			CellSkin = { MaxHalf = 1.25, MaxHeight = 2.6, CentreSlack = 0.25, BottomSlack = 0.1, YawStep = 90 },
			WallSkin = { LowDepth = 0.25, HighDepth = 1.6, HighFrom = 6.2 },
			UndersideHang = { MaxHalf = 1.4, CellInset = 0.1, TopSlack = 0.1 },
			Footprints = { Shrine_Ring = { Kind = "Octagon", Half = 2.1, Chamfer = 1.25 } },
			Classes = { "Backdrop", "Underside", "Inlay", "CellSkin", "WallSkin", "BlockSkin" },
			ClassAttribute = "DecorClass", KitAttribute = "KitArt", StandInAttribute = "StandInFor",
			TrisAttribute = "DecorTris", VersionAttribute = "DecorVersion", SkippedAttribute = "DecorSkipped",
			ShedAttribute = "DecorShed", LiveAttribute = "DecorLiveAtDress", ReclaimAttribute = "DecorReclaim",
			RefuseClasses = { "LuaSourceContainer", "Light", "ParticleEmitter", "Beam", "Trail", "Fire", "Smoke", "Sparkles", "Sound",
				"ProximityPrompt", "ClickDetector", "Seat", "VehicleSeat", "SpawnLocation", "BackpackItem", "Humanoid",
				"SurfaceGui", "BillboardGui", "Constraint", "JointInstance" },
			BedOut = { Enabled = true, Mode = "BedWars", HideNames = { "^Banner_%a+_Cloth$" }, DimNames = { "^Lantern_Post_A_Pane$" },
				DimColor = hex("#3A3A44"), DimMaterial = Enum.Material.SmoothPlastic, Attribute = "BedOut_%s" },
			Modes = {
				BedWars = { KeepOutCells = box(-48, -12, -48, 48, 24, 48), BoundsFromBuild = true, GrowthHeadroom = 100, UndersideHang = true,
					Groups = { { Name = "Always", Tier = "Core" }, { Name = "AlwaysExtra", Tier = "Extra" },
						{ Name = "Team1", Tier = "Core", MinTeams = 1 }, { Name = "Team1Extra", Tier = "Extra", MinTeams = 1 },
						{ Name = "Team2", Tier = "Core", MinTeams = 2 }, { Name = "Team2Extra", Tier = "Extra", MinTeams = 2 },
						{ Name = "Team3", Tier = "Core", MinTeams = 3 }, { Name = "Team3Extra", Tier = "Extra", MinTeams = 3 },
						{ Name = "Team4", Tier = "Core", MinTeams = 4 }, { Name = "Team4Extra", Tier = "Extra", MinTeams = 4 } },
					Zones = {
						{ Class = "Inlay", Groups = { "Team1" }, Box = box(-2.4, 0, -107.4, 8.4, 0.15, -102.6) },
						{ Class = "CellSkin", Groups = { "Team1Extra" }, Box = box(-19.5, -0.1, -109.5, 19.5, 2.6, -70.5) },
						{ Class = "Underside", Groups = { "Team1", "Team1Extra" }, Box = box(-19.5, -60, -109.5, 19.5, -6, -70.5) },
						{ Class = "Inlay", Groups = { "Team2" }, Box = box(-8.4, 0, 102.6, 2.4, 0.15, 107.4) },
						{ Class = "CellSkin", Groups = { "Team2Extra" }, Box = box(-19.5, -0.1, 70.5, 19.5, 2.6, 109.5) },
						{ Class = "Underside", Groups = { "Team2", "Team2Extra" }, Box = box(-19.5, -60, 70.5, 19.5, -6, 109.5) },
						{ Class = "Inlay", Groups = { "Team3" }, Box = box(102.6, 0, -2.4, 107.4, 0.15, 8.4) },
						{ Class = "CellSkin", Groups = { "Team3Extra" }, Box = box(70.5, -0.1, -19.5, 109.5, 2.6, 19.5) },
						{ Class = "Underside", Groups = { "Team3", "Team3Extra" }, Box = box(70.5, -60, -19.5, 109.5, -6, 19.5) },
						{ Class = "Inlay", Groups = { "Team4" }, Box = box(-107.4, 0, -8.4, -102.6, 0.15, 2.4) },
						{ Class = "CellSkin", Groups = { "Team4Extra" }, Box = box(-109.5, -0.1, -19.5, -70.5, 2.6, 19.5) },
						{ Class = "Underside", Groups = { "Team4", "Team4Extra" }, Box = box(-109.5, -60, -19.5, -70.5, -6, 19.5) },
						{ Class = "Inlay", Groups = { "Always" }, Box = box(54.6, 0, 54.6, 59.4, 0.15, 59.4) },
						{ Class = "Inlay", Groups = { "Always" }, Box = box(-59.4, 0, 54.6, -54.6, 0.15, 59.4) },
						{ Class = "Inlay", Groups = { "Always" }, Box = box(54.6, 0, -59.4, 59.4, 0.15, -54.6) },
						{ Class = "Inlay", Groups = { "Always" }, Box = box(-59.4, 0, -59.4, -54.6, 0.15, -54.6) },
						{ Class = "Underside", Groups = { "Always" }, Box = box(46.5, -60, 46.5, 67.5, -6, 67.5) },
						{ Class = "Underside", Groups = { "Always" }, Box = box(-67.5, -60, 46.5, -46.5, -6, 67.5) },
						{ Class = "Underside", Groups = { "Always" }, Box = box(46.5, -60, -67.5, 67.5, -6, -46.5) },
						{ Class = "Underside", Groups = { "Always" }, Box = box(-67.5, -60, -67.5, -46.5, -6, -46.5) },
						{ Class = "Inlay", Groups = { "Always" }, Box = box(-8.4, 0, -2.4, 8.4, 0.15, 2.4) },
						{ Class = "Underside", Groups = { "Always", "AlwaysExtra" }, Box = box(-19.5, -60, -19.5, 19.5, -6, 19.5) },
					} },
				SkyWars = { KeepOutCells = box(-40, -12, -40, 40, 30, 40), BoundsFromBuild = true, GrowthHeadroom = 100, Groups = coreExtra(), Zones = {} },
				Duels = { KeepOutCells = box(-13, -1, -8, 13, 5, 8), Margin = 3, GrowthHeadroom = 0, Groups = coreExtra(),
					Zones = { { Class = "Underside", Groups = { "Core", "Extra" }, Box = box(-40.5, -60, -25.5, 40.5, -6, 25.5) } } },
				TNTRun = { KeepOutCells = box(-13, -12, -13, 13, 2, 13), GrowthHeadroom = 0, Groups = coreExtra(), Zones = {} },
				Spleef = { KeepOutCells = box(-11, -6, -11, 11, 3, 11), GrowthHeadroom = 0, Groups = coreExtra(), Zones = {} },
				MurderMystery = { KeepOutCells = box(-16, 0, -16, 16, 4, 16), Margin = 3, GrowthHeadroom = 20,
					FloorCellBox = { Inset = 1.2, Low = 0.15, High = 6.2 }, Groups = coreExtra(),
					Zones = {
						{ Class = "Inlay", Groups = { "Extra" }, Box = box(-46.5, 0, -46.5, 46.5, 0.15, 46.5) },
						{ Class = "BlockSkin", Groups = { "Core", "Extra" }, Box = box(-31.65, -0.05, -31.65, -25.35, 4.5, -28.35) },
						{ Class = "BlockSkin", Groups = { "Core", "Extra" }, Box = box(28.35, -0.05, -31.65, 34.65, 4.5, -28.35) },
						{ Class = "BlockSkin", Groups = { "Core", "Extra" }, Box = box(-31.65, -0.05, 28.35, -25.35, 4.5, 31.65) },
						{ Class = "BlockSkin", Groups = { "Core", "Extra" }, Box = box(28.35, -0.05, 28.35, 34.65, 4.5, 31.65) },
						{ Class = "BlockSkin", Groups = { "Core", "Extra" }, Box = box(-1.65, -0.05, -1.65, 4.65, 4.5, 1.65) },
						{ Class = "BlockSkin", Groups = { "Core", "Extra" }, Box = box(-43.65, -0.05, -7.65, -40.35, 6.15, 7.65) },
						{ Class = "BlockSkin", Groups = { "Core", "Extra" }, Box = box(40.35, -0.05, -7.65, 43.65, 6.15, 7.65) },
					},
					Faces = {
						face("Z", -46.5, 1, 12, {}), face("Z", 46.5, -1, 12, {}), face("X", -46.5, 1, 12, {}), face("X", 46.5, -1, 12, {}),
						face("X", -16.5, -1, 9, DOORS), face("X", -13.5, 1, 9, DOORS), face("X", 13.5, -1, 9, DOORS), face("X", 16.5, 1, 9, DOORS),
						face("Z", -16.5, -1, 9, DOORS), face("Z", -13.5, 1, 9, DOORS), face("Z", 13.5, -1, 9, DOORS), face("Z", 16.5, 1, 9, DOORS),
					} },
				Training = { KeepOutCells = box(-24, -6, -24, 24, 16, 24), BoundsFromBuild = true, GrowthHeadroom = 0, Groups = coreExtra(),
					Zones = { { Class = "Underside", Groups = { "Core", "Extra" }, Box = box(-25.5, -60, -25.5, 25.5, -6, 25.5) },
						{ Class = "Underside", Groups = { "Core", "Extra" }, Box = box(31.5, -60, -10.5, 52.5, -6, 10.5) } } },
			},
		}
	end
```

| Key | Type | Default | Read by | Why |
|---|---|---|---|---|
| MaxDressedArenas / MaxDressedTraining | number | 3 / 4 | ArenaDecor, C124 | Separate caps, so idle Training players never block competitive decor |
| PartCeiling | number | 5000 | ArenaDecor, C124 | The place budget; admission and shed both use it |
| CoreFallback | boolean | true | ArenaDecor | A tight server still gets its silhouettes |
| Shed.Enabled / TrainingFirst | boolean | true / true | ArenaDecor | Decor gives way first, and Training's goes before a competitive match's |
| Modes.<Id>.GrowthHeadroom | number | BedWars 100, SkyWars 100, MurderMystery 20, others 0 | ArenaDecor.Admit | Room for early placed or looted blocks and gold, so a fresh set is rarely shed at once. Duels has no building; TNT Run and Spleef only shrink |
| PartsPerArena / TrisPerArena | number | 160 / 60000 | ArenaDecor, lib, generator | Per-set caps |
| Margin | number | 6 (Duels and MM 3) | ArenaDecor, lib | No decor ledge within reach |
| BackdropMaxRadius / BackdropY | number / range | 420 / −200..200 | ArenaDecor | Slots are 900 apart, so neighbouring sets never meet |
| InlayMaxHeight, InlayCover, ZoneSlack, OverlapEpsilon | numbers | 0.15, 0.05, 0.05, 0.01 | ArenaDecor, C124, generator | Class tolerances, strict overlap |
| CellSkin.*, WallSkin.*, UndersideHang.*, Footprints | rows | above | ArenaDecor, C124, generator | The class rules |
| RefuseClasses | {string} | above | ArenaDecor | Decor never carries a script, light, prompt, seat or joint |
| BedOut.* | row | above | ArenaDecor | The one reaction |
| Modes.<Id>.KeepOutCells / BoundsFromBuild / Groups / Zones / Faces / FloorCellBox / UndersideHang | rows | above | ArenaDecor, ArenaHarness | New content is a row |

Content tables: `art/world/arena-<mode>-placement.json` × 7 (section 6). `art/uploaded-world.json` gains WorldAtlas5, and `content/assets.json` gains its id once verified.

## Player Data
Unchanged. No schema change, no migration.

## Monetization
Unchanged. No product, price, odds or descriptor.

## Connection Point
- **From:** the town portal `Workspace.Map.ArenaPortal.PromptAnchor` or HUD PLAY → `Queue_Request` → QueueService → `MatchService.Start`. Or the Training gate `Workspace.Map.TrainingYard.TrainingGate.GatePromptAnchor` → `Training_Enter` → `TrainingService.StartArena` → `MatchService.Start`.
- **To:** `Workspace.Arenas.Arena<slot>_<Mode>.Decor`, pivoted to the frame (900·slot + 1.5, 102, 1501.5).
- **Mechanism:** a server clone and PivotTo between Build/Setup and Spawning; no teleport.
- **Trigger:** a successful Build/Setup while State is "Loading".

## Progression Arc
- **Bed Wars:** bare islands → home isles in team colours, shrines around every pad, and a skyline. A broken bed now shows on the map.
- **Sky Wars:** a random ring in a void → a ring among ruined sky temples.
- **Duels:** a walled slab → a duelling floor between turrets, with stands.
- **TNT Run:** layers in a void → a quarry among sandstone isles.
- **Spleef:** a snow box → snowy peaks.
- **Murder Mystery:** brick and quartz boxes → a furnished manor under turrets.
- **Training:** an island and a void isle → a practice yard across the gap.

None of this changes a rule. The escalation is setting and readability.

## Signature Moments
1. **Your banners fall** (Bed Wars).
   - Trigger: `BedDestroyed`.
   - Within one server step, that team's banner cloths vanish and its lantern goes dark for the rest of the match.
   - Built by the scripter (BedOut) and the world-builder (team rows).
2. **Shrines you can read from afar** (Bed Wars).
   - Each pad sits in a stone ring with a drip of its resource's colour under its column: white iron, gold, cyan diamond, green emerald.
   - Built by the designer and the world-builder.
3. **The duelling floor** (Duels).
   - At "DUEL" you face your rival with your colour's turret behind you and stands on both sides.
   - Built by the designer (stands) and the world-builder.

## Build Order
**Track A (Studio code and sets on stand-ins; starts at once and finishes before Gate M):**
1. **luau-scripter:** MetaConfig rows → ArenaDecor → MatchService hook → Main wiring → ArenaHarness (C124) → MetaHarness Init line → TrainingHarness `out.decor`.
2. **world-builder** (in parallel; the two share the DevPlayLock and touch different instances):
   - Write the 7 JSON files, the generator target and `90_arena_art_lib`.
   - Generate 91-97 with WorldKit and box stand-ins and run them in Edit.
   - `R.verify` must give ISSUES [] for every set. Report `R.stats` against section 4.
3. **luau-reviewer** (with Foreman findings) → fixes until PASS. Then the Game Master runs the mirror and `foreman.mjs mirror-gate`, which must PASS.
4. **roblox-playtester:** structure, on stand-ins.
5. **Game Master in play:** C124 (ArenaMarks 9, stand-ins reported) and the regression list. Then **computer-player** runs the walkthrough.
6. **Game Master:** save in Studio (computer use, foreground checked, never Publish), commit and push. Track A is done.

**Track B (art; in parallel from the start):**

7. **experience-designer:** section 5 and its stills.
8. **Gate M (Aiden):** the 7 stills and the contact sheet.
9. **Game Master after the yes:**
   - Upload `world_atlas_5.png`, record it, and freeze CELLS5.
   - Rerun make_world_kit.py (atlas-5 rows in world/49).
   - Import 3D of batch-21/22.fbx (Import Queue, Studio Default: Stud, factor 1, Merge Meshes off, No Rig), by computer use once Aiden hands that step over.
   - File through a world/49 subset. Verify MeshIds, names, panes, pivots and CollisionFidelity.
10. **world-builder:** rerun 91-97 (real pieces replace stand-ins). R.verify must give [], and standIns 0.
11. **Delta:** a short luau-reviewer pass over the regenerated chunks, then C124 again (all 9 marks) and the 7 in-play stills `art/world/arena-play-<mode>.jpg`. Save, commit, push. Then Aiden's look in play.

## Part Budget
| Area | Before (measured or derived) | Decor added | After | Cap |
|---|---|---|---|---|
| Workspace.Map in play | 1,828 (C34) | 0 | 1,828 | 3,500 |
| Base0: Map + hub actors, hub bots, one player | ≈ 2,300 (C72 2,194, rounded up) | 0 | + ≈ 16 per extra character | – |
| BedWars arena, 2 / 4 teams | 1,559 / 2,333 | 98 / 150 | 1,657 / 2,483 | 160 a set |
| SkyWars arena, 4 / 8 players | 853 / 1,273 | 64 | 917 / 1,337 | 160 |
| Duels | 1,182 | 50 | 1,232 | 160 |
| TNTRun | 2,499 | 54 | 2,553 | 160 |
| Spleef | 1,234 | 46 | 1,280 | 160 |
| MurderMystery | 1,883 | 90 | 1,973 | 160 |
| Training | 576 + dummies ≈ 80 + ≤ 500 placed | 40 | 616 + dummies + placed | 160 |
| Live Workspace | base(n) + arenas | admitted ≤ ceiling, shed above it | decor never holds it above 5,000; bare arenas can (T13) | 5,000 |
| ServerStorage.ArenaDecor (not in Workspace) | 0 | 494 | 494 | – |
| ServerStorage.WorldKit | 240 models | + 15 pieces (16 meshes) | 255 | – |

Triangles per full set:

| Set | Triangles |
|---|---|
| Bed Wars, 4 teams | 41,952 |
| Sky Wars | 31,008 |
| Duels | 22,820 |
| TNT Run | 16,952 |
| Spleef | 25,296 |
| Murder Mystery | 24,516 |
| Training | 13,088 |

All are under 60,000. The heaviest decor that can coexist under the ceiling is about 57,184 triangles (Sky Wars + two Training sets).

Texture memory: +5.3 MB for sheet 5 (1024 px with mips), about 100 → 105 of 160 MB before Slice 7's gear sheet.

## PLAY-TEST WALKTHROUGH
Goal: play all 6 modes and Training with decor present and bots running, and prove each of the following:
- the decor is dressed by mode, team count and budget;
- it is clear of play and inert;
- it leaves bot paths unchanged;
- it reacts to a broken bed;
- it sheds under part pressure;
- it leaves nothing behind.

Proof: the `ServerStorage.VoxelTest` attribute `ArenaMarks`, expected 9 within 5 s of step 12. Read it with `execute_luau` (Server): `return game.ServerStorage.VoxelTest:GetAttribute("ArenaMarks")`. `C124` must also be in `ChecksPassed`.

Controls:
- Movement: `character_navigation`.
- Training gate: E via `user_keyboard_input`. Fallback: the `GatePromptAnchor` prompt `InputHoldBegin()`/`InputHoldEnd()` (Client), reported as a transport.
- Leave a match: L.
- Harness: `H(cmd, args)` = `ServerStorage.VoxelTest.HarnessCall:Invoke` (Server).
- Client stats: `game:GetService("Stats"):GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag.GraphicsTexture)`, plus `Stats.FrameTime` and `Stats.SceneTriangleCount` read in a pcall.

Hazards per zone:
- `Workspace.Arenas.Arena<n>_BedWars`, `_SkyWars`, `_TNTRun`, `_Spleef`: void below. Dying there is expected.
- `_Duels` and `_MurderMystery`: being killed is expected.
- Training: the void edge to the east (falling is expected).
- `Workspace.Map`: none.

Steps:
0. In Edit, before play, the Game Master reads (read-only) `workspace.StreamingEnabled`, `StreamingTargetRadius`, `StreamingMinRadius` and `StreamOutBehavior`, and records them in the report.
1. `start_stop_play is_start: true`, then `H("t124Begin")`.
   - Spawn at `Workspace.Map.SpawnPad.SpawnLocation`.
   - Expect 0 `[ArenaDecor]` warnings, 7 sets ok in `H("t124Report")`, base0 and the stand-in counts reported, and ArenaMarks 1 (Sets).
2. `H("t124Start", {mode="BedWars", bots=6, brains="auto", seed=7})`.
   - Expect `Workspace.Arenas.Arena0_BedWars.Decor`, with DecorTier equal to Admit's answer (Full or Core) and the 4-team groups.
   - Walk to your team's Iron pad (from `H("report")`) and stand on the ring for 3 s: your Iron rises.
   - Face outward and `screen_capture`: your banner isle and the drips under the pads.
   - Read GraphicsTexture (≤ 160) and parts per character.
   - `H("stop")`.
3. `H("t124Start", {mode="BedWars", bots=1, brains="idle"})`, then `H("t124Inert")`, `H("t124BedOut")`, `H("t124Shed")` and `H("stop")`.
   - Then Bed Wars with `bots=0` and with `bots=4` (1 and 3 teams), each followed by `H("stop")` once its Dressed line returns.
4. `H("t124Start", {mode="SkyWars", bots=3, brains="auto"})`.
   - Wait 6 s, walk to your island's edge and capture the ruined-arch isles. Let the bots loot for 20 s.
   - Then the adjacency case: `H("t124Start", {mode="Spleef", bots=3, brains="idle", player=false, allowOthers=true})`. Expect `Arena1_Spleef.Decor` with Admit's tier.
   - Turn toward +X (slot 1) and read GraphicsTexture, FrameTime and SceneTriangleCount.
   - `H("reset")` (closes both).
5. `H("t124Start", {mode="Duels", bots=1, brains="auto"})`. Capture along the floor toward the far turret, then fight for up to 30 s. `H("stop")` if it has not ended.
6. `H("t124Start", {mode="TNTRun", bots=3, brains="auto"})`, run for 20 s, then `H("stop")`. Then `H("t124Start", {mode="Spleef", bots=3, brains="auto"})`, play for 20 s, then `H("stop")`.
7. `H("t124Start", {mode="MurderMystery", bots=4, brains="auto"})`.
   - Walk from the north-west room over the runner, through a doorway into the centre room, and capture a painted wall.
   - `H("t124Inert")`, then `H("t124PathSame")`. That command stops this match, runs the bare comparison and stops that one too.
8. Navigate to `Workspace.Map.TrainingYard.TrainingGate.GatePromptAnchor` (read its Position on the Server) and press E.
   - Expect a Training arena with its Decor.
   - Capture toward the dummies, with the yard isle behind them. Press L.
9. `H("reset")`, then `H("t124Budget")`.
10. `H("reset")`, then `H("t124Close")` (it waits ≤ EndScreenTime + 2 s).
11. The Game Master runs the regression list (section 7).
12. Read the proof (ArenaMarks = 9). `H("t124End")`, then `H("check", {id="C124"})`. Stop play (`is_start: false`) and confirm `get_studio_state` = Edit.

Abort if:
- the boot log shows `[ArenaDecor] … refused`, a missing store, or `[Main] ArenaDecor failed`;
- any start returns `ok: false` or `busy:` where none was expected, or `[Match] failed to build` appears;
- `[ArenaDecor] dress failed` appears;
- a start without overrides shows a tier different from Admit's answer;
- a decor part is hit by a game raycast;
- the view does not render (RenderStepped 0; the display has slept). Report it: every C124 mark is server-side and still reads.

## Risk Areas
- **[MEDIUM] Bare arenas already pass 5,000** with two heavy maps, or with one 4-team Bed Wars after about 270 placed blocks (T13 family; BedWars.luau:256-266 has no placement cap). Decor admits under the ceiling and sheds above it, so it never holds the count above 5,000. T13 stays open for the phone test (V9). Its levers are a per-server match cap, a placement cap, or a different ceiling.
- **[MEDIUM] Decor visibly sheds in busy or long matches.** Extra groups go before Core. `DecorShed` and `Report().shedTotal` record it, and the Gate H look judges it.
- **[MEDIUM] Pathfinding and non-colliding parts.** PathSame proves the paths are unchanged, and C13-C15 rerun with decor present.
- **[MEDIUM] Phones.** Up to about 57k decor triangles in one client's stream (derived), +5.3 MB of textures, and up to 160 MeshParts per set. Only the Studio measurement in step 4 covers this; no real phone has run it (V9, ask 13).
- **[MEDIUM] Weld rounding on bevelled rings and isle lips** (T64, T66). Mitigations: support loops, the weld simulation, and a still of one imported ring before placement.
- **[MEDIUM] Stand-ins look rough until Gate M.** Box stand-ins are deliberately plain. C124 reports them, and Gate C needs 0.
- **[LOW] A player who bridges under a Bed Wars island can stand partly inside a 2.8-wide drip or roots piece.** The pieces hang inside their own column, and C124 reports every Underside piece inside the build volume.
- **[LOW] Thin inlays 0.02 over block faces may shimmer at a distance.** The lift is one JSON value.
- **[LOW] Placed blocks hide flowers and rings.** By design.
- **[LOW, existing] MatchService.Start keeps going after a Close during Build** (MatchService.luau:696-710). Dress refuses with `state`. `Fix: luau-scripter — re-check State after the Build pcall` (outside this slice).
- **[LOW] Counter drift.** Shed, Budget and Close compare `liveParts` with a fresh count.
- **[LOW] Files shared with Slice 7** (MetaConfig, MetaHarness). Separate anchors; read before writing.
- **[LOW] ServerStorage grows by 494 parts in the place file.** Server-only and never replicated.
- **Rollback:**
  - Polish off gives today's matches.
  - Destroying `ServerStorage.ArenaDecor` leaves every match undressed (one warning).
  - `git revert` the code. The new WorldKit pieces can stay unused.
  - The saved Workspace.Map is never edited.

## Mobile Checklist
- [x] Every action has a touch path: no new input; the gate and HUD are unchanged.
- [x] UI is Scale-based with 44 px targets: no UI change.
- [x] Decor never holds the live count above 5,000 (admission plus shed; at most 160 parts a set).
- [ ] The place's 5,000 budget under load: bare arenas can still pass it (T13, open, not this slice's). Phone frame time is unmeasured (V9).

## WAITING ON AIDEN
- { "gate": "studio_ui", "ask": "Gate M, before any upload or import: look at art/world/arena-look-bedwars.png, -skywars, -duels, -tntrun, -spleef, -murdermystery, -training and arena-pieces-contact.png and say yes to the new pieces (grass, snow and sand sky isles, the generator rings and crystal drips, the ruined arch, the duel stands, the snowy pine, the manor's shelf, table and bookcase) or what to change; your yes also covers uploading world_atlas_5.png and the Import 3D of batch-21.fbx and batch-22.fbx, by computer use once you hand that step over", "since": "2026-11-07" }
- { "gate": "studio_ui", "ask": "Arena look in play: in Studio (Polish on), play each mode and Training and say yes or what to move: the home banner isles and generator shrines in Bed Wars, the ruins, the duel turrets and stands, the quarry, the peaks, the manor rooms and the practice yard; if Gate H is still open, answer both together", "since": "2026-11-07" }
- { "gate": "studio_ui", "ask": "Allow one Theme flip session so C114 can prove that with Polish off no match is dressed (today that proof is the code review only), or accept the review proof", "since": "2026-11-07" }

ARCHITECTURE COMPLETE
