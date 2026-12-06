## REVISION 2 (2026-11-07): blocky decor islands
Cycle: voxelwars polish round, Slice 6 (match-map decor), REVISION 2 after Aiden's Gate M answer | Studio: not provided (place "VoxelWars", universe 10773531246, placeId 102398406188704). I made no Studio calls. | Report path: T-Interactive/games/voxelwars/reports/v1/roblox-architect-arenas-r2.md (the Game Master files this message there and inserts it into T-Interactive/games/voxelwars/architecture-arenas.md)
Architecture: T-Interactive/games/voxelwars/architecture-arenas.md (read in full; revision 1 stands wherever this text does not replace it) | Task: TYPE B delta. Replace every modelled sky isle and every modelled island body with blocky decor islands, and keep the modelled pieces on top.
Task type: B | Genre: Hypixel-style voxel minigame network with a walk-in town hub (Aiden's choice, unchanged)

### Header markers (replaces lines 5-10 of the header block)
HOOK: Six voxel minigames that always start (honest [BOT]s fill the empty seats), and every match pays Gold and XP into a sunlit, river-ringed island town where you walk into the Forge, the Vault and the Classes hall to spend it, then fight for a statue in the Hall of Fame across the bridge.
ORIGINALITY CHECK: PASS
Originality source: online (apis.roblox.com omni-search "bedwars sky islands", 2026-11-07; revision 1's "bedwars skywars" search carried). This verdict covers the arena decor only. The game-level RISK against Easy.gg BedWars (architecture.md, architecture-hub.md) still stands, and keeping it is Aiden's call.
CONTENT LABEL TARGET: Mild, as declared (Violence Repeated/Mild; paid random items with the policy API respected); audience 16+
KITS USED: none
PART BUDGET: 5000 (hard limit 5000; actual before this cycle: Workspace.Map 1,828 in play, about 2,300 in the whole Workspace with one player and no arena). Each decor set is capped at 160 parts. Bed Wars is the largest at 156 with 4 teams, 36 of them block-isle boxes. At most 3 competitive matches and 4 Training arenas are dressed at once. A set is admitted only when live parts + set + the mode's growth headroom ≤ 5,000. Decor is shed newest-first whenever the live count passes 5,000, so decor never holds the count above 5,000. With one player in Studio every mode is admitted Full at its start. The tightest cases are Bed Wars with 4 teams (6 bots), 2,396 + 2,333 + 156 + 100 = 4,985, and TNT Run (3 bots), 2,348 + 2,499 + 94 = 4,941.

### What changed and why
Aiden, 2026-11-07, after a Bed Wars match on stand-ins: "Use the blocky assets as the base then model assets to place on top. The island as the modelled asset doesn't work."

1. **Every island body is now made of the game's own blocks.** This applies to all of the following:
   - the 7 SkyIsle_* pieces (batch 21);
   - their Cliff_Hanging_A/B/C stand-ins;
   - Duels' two Cliff_Hanging_A undersides, replaced by a stepped Stone block body (`Slab`);
   - Training's Cliff_Hanging_C/B undersides, which are **removed and not replaced**. Training's build volume reaches under its island, and blocks you can pass through there would lie (decision 4).
2. **How a block isle is drawn.** It is built from greedy-merged boxes of whole cells, one Part per box, drawn exactly as VoxelService.SetBlock draws that block. Every extent is odd, so a merged box tiles on the same cell lines as separate blocks whatever the MaterialVariant's tile origin is (section 1a).
3. **The modelled pieces stay and sit on top**: batch 22 and the WorldKit props, re-laid on the isles under a Seat rule. A new Reach rule keeps every block isle beyond jumping or falling reach.
4. **Budgets are recomputed.**
   - Bed Wars: 150 → 156 parts (it lost its six far isles, five rocks and two roots to stay under 160).
   - Sky Wars 116, Duels 70, TNT Run 94, Spleef 86, Training 59, Murder Mystery 90 (unchanged).
   - Decor triangles fall to at most about 32k coexisting.
5. **Batch 21 is dropped.** Sheet 5's five isle cells go (the task said four; isle_sandstone is the fifth). The sheet is repainted at 512 px.
6. **Open LOW items from the reports are folded in:**
   - Candle_Cluster at k0.75 (world-builder #1);
   - Duels flagpoles at ±38 with the pennants pointing outward (world-builder #4);
   - the still cameras (designer #2);
   - the Training fences, re-laid on the new yard (designer #1);
   - the far-isle yaws, now 0 and on the grid (designer #3).
7. **Not covered here.** Aiden's armor half of the same answer ("make the armor assets higher quality … get the kits right" before any Robux kit) is Gate G of Slice 7 (class gear). Its document gets its own revision. Nothing in this revision depends on it.

I read the following before deciding:
- `architecture-arenas.md`;
- `VoxelService.luau:93-215`, `Blocks.luau`, `BlockCube.luau`, `Kit.luau`;
- `MetaConfig.luau:1141-1162` and `2238-2266`;
- `ArenaDecor.luau` (`inspectModels`, `inspectSet`, `Report`) and `ArenaHarness.luau` (CONTROLS, BUDGET_INFO);
- `world/90_arena_art_lib.luau`, the 7 placement JSONs and `manifest.json` rows;
- `Config.luau:130` and `:500-505`;
- the world-builder and designer arena reports.

Omni-search "bedwars sky islands" returned BedWars (32,445 playing), Skyblock Islands (615), Lucky Islands (601), BedFight (581), Skyblock (925) and SkyWars (1,436). Block isles are the genre's common look. The decor adds no loop or metadata, and its layouts and pieces are our own.

### Read this first: decisions I made, with reasons (replaces section "Read this first")
This document goes with architecture.md, architecture-town.md and architecture-vault.md. Everything in them that is not named here still stands. Each mode's map stays exactly as its Build function makes it. Decor is a cloned, non-solid set around and on that map.

1. **The decor frame is the top centre of the arena's local cell (0,0,0), not `Arena.Origin`.**
   - Frame = `Grid.Center(match.Arena.OriginCell) + (0, BLOCK/2, 0)` (Grid.luau:15-21). For slot s that is world (900s + 1.5, 102, 1501.5).
   - In this frame, local cell (x,y,z) fills x 3x−1.5..3x+1.5, y 3y−3..3y and z 3z−1.5..3z+1.5. Every floor top is at y 0.
   - A turn by a multiple of 90° maps cell centres onto cell centres, so one Bed Wars team's rows serve all four teams.
2. **The container is a Model named `Decor`, a direct child of `Workspace.Arenas.Arena<slot>_<Mode>`.** It is never inside `Blocks` or `Props`. It goes away with the arena folder on Close (MatchService.luau:811).
3. **The placement rule is six provable classes.**
   - **Backdrop** sits wholly outside the mode's keep-out box.
   - Five in-volume classes are allowed only inside the zones each mode declares: **Underside**, **Inlay**, **CellSkin**, **WallSkin** and **BlockSkin**.
   - A block isle is one placed model of class Backdrop (Underside for Duels' `Slab`). It follows its class rule as a whole, plus the block-look rule (section 3a, item 7).
4. **No decor surface looks like footing within reach, and nothing stands in a playable cell, with two named exceptions:**
   - **CellSkin** is ground cover a player walks through, as in the town: flowers and tufts ≤ 2.6 tall inside one cell. A block placed there hides it.
   - **Underside** (Bed Wars) is a thin piece hanging from a map block and inside that block's column, at most 2.8 wide.

   Block isles look exactly like footing, so they go only where nobody can get to them:
   - every Backdrop isle lies beyond the Reach distance (section 1a) from where a player can stand or fall from;
   - Duels' `Slab` hangs under a walled, no-build floor;
   - Training's underside is removed rather than rebuilt in blocks.

   Generator shrines are flat rings (Inlay) plus drips hanging under the pad's own column (Underside).
5. **Margins.** Backdrop clears the keep-out box by 6 studs (3 in Duels and Murder Mystery, whose outsides cannot be reached). Block isles also obey Reach, which is stricter.
6. **Sky Wars, TNT Run and Spleef get Backdrop only.** Their map blocks break, and Sky Wars islands sit at a random angle (SkyWars.luau:178).
7. **The budget is guarded twice.**
   - Admission: count caps, plus live + set + `GrowthHeadroom` ≤ 5,000, with a Core fallback and a reclaim of Training decor for competitive matches.
   - A live shed: past 5,000, decor goes first.
   - Code does not bound concurrent matches, and the bare arenas can pass 5,000 on their own (T13). Decor never holds the count above the ceiling.
8. **Validation runs once, at boot.** It fails closed per set (one warning). Each match costs one clone and one PivotTo.
9. **No lights, emitters or sounds in decor.** Neon panes only.
10. **One thing reacts: a broken Bed Wars bed drops that team's banners and darkens its lantern.** All other decor is inert.
11. **One writer per file.**
    - The world-builder writes `art/world/arena-<mode>-placement.json` × 7 and `art/world/arena-isle-shapes.json`.
    - The designer owns batch 22 and sheet 5. It proposes moves in its report and never writes the JSON.
    - Batch 21 is dropped.
12. **Stand-ins make Track A′ complete before Gate M.**
    - Only batch-22 pieces stand in: rings, drips, arch and pine on WorldKit stand-ins; stands, shelf and two furniture skins on box stand-ins.
    - Block isles are final art when built and never stand in.
    - C124 reports the stand-ins left. Gate C needs 0.
13. **Island bodies are blocks, and models go on top (Aiden, 2026-11-07).**
    - No mesh, cliff or modelled rock is an island body anywhere in the decor.
    - Every isle is made of the map's own blocks: Grass, Snow or Sand over Dirt or Gravel over Stone, per the mode's theme. Its look comes from the same rules as SetBlock.
    - Every piece placed on an isle passes Seat.
14. **Isles are built in Edit and stored in the sets, not generated per match.** The reasons:
    - Dress stays one clone with no yields (decision 8).
    - ValidateSet proves exactly what is cloned.
    - The stills, R.verify and C124 see the isles as shipped.
    - The look rules are not duplicated in a server module.

    The only cost is 268 more parts in ServerStorage, which are never replicated. Art drift is caught at boot (section 3a, item 7e).

### Core Concept (replaces section "Core Concept")
Today every match map is a bare voxel construction in an empty sky. With Polish on, each mode gets its own dressed setting. Floating islands are built from the game's own blocks and drawn exactly as the map draws them, with the town kit and 8 new modelled pieces standing on them:
- **Bed Wars:** a team-colour home isle behind each base with banners, a lantern and a tree. Stone rings surround every generator, and crystals of the resource's colour hang under each pad. Four tree isles sit on the diagonals.
- **Sky Wars:** ruined arches on block isles.
- **Duels:** a duelling floor between a red and a blue turret, each on its block isle, with timber stands on both sides and a stepped stone underside.
- **TNT Run:** sand-and-gravel quarry isles with crates, barrels and boulders.
- **Spleef:** snow isles with snowy pines.
- **Murder Mystery:** a manor with paintings, sconces, rugs, dressed tables and bookcases, with turrets and trees beyond the walls.
- **Training:** a block practice-yard isle behind the dummies.

The decor is never solid, queryable or touchable. It is never in `Blocks` or `Props`, carries no `Block` or `Key` attribute, and never changes a block rule, a bot path or a raycast.

### Kit Composition (replaces section "Kit Composition")
Base: none. No petsim tree fits, and kits/README.md is unchanged. The hazards in kit-hazards.md (a second ProcessReceipt, custom trade chat, Permissions.UsePermissions, PROFILE_KEY, unauthorized audio) do not apply, because this work adds none of them.

Sources:
- the island bodies are Parts in the game's block look (Shared.Blocks, MaterialService VW_*, Assets.BlockFaces);
- the pieces come from `ServerStorage.WorldKit` (240 models) and Blender batch 22.
- Cliff_Hanging_A/B/C are no longer used by the decor; they stay in WorldKit for the town.

Art direction: the island bodies are voxel blocks, following the studio's voxel rule. The pieces placed on them keep the hand-modelled Gate S kit style (chunky, bevelled, painted atlas), as the town does. That is the named exception, unchanged from revision 1.

### 1a. Block isles (new; adds to section 1)
**What one is.**
- A Model `BlockIsle_<shape>` with KitArt `"BlockIsle"`, DecorClass Backdrop (Duels' `Slab`: Underside), and attributes IsleId, IsleShape and IsleTheme. It has one Part per merged box.
- Each Part looks exactly as VoxelService.SetBlock draws that block (VoxelService.luau:178-212):
  - Material `def.Material`, MaterialVariant `def.Variant` (`VW_<id>`), Color `def.Tint` or white, Transparency `def.Transparency` or 0;
  - Smooth top and bottom surfaces;
  - on a top box of a block with a TopFace (Grass): a clone of `ReplicatedStorage.Assets.BlockFaces.GrassTop` named `TopFace` on Face Top, with StudsPerTileU/V 3.
- Parts carry `IsleBlock` and `IsleRole`, never `Block` or `Key`, so no game code takes them for map blocks.
- Parts are Anchored, with CanCollide, CanQuery, CanTouch and CastShadow false.

**Why a merged box reads as separate blocks.**
- The VW_ variants tile every 3 studs (MetaConfig.luau:1147, MaterialPattern Regular, checked by C38).
- A box whose extent is an odd number of cells on every axis has its centre on a cell centre and its faces on cell lines. Its tiles therefore fall on the same cell lines as separate blocks whether the variant's tile origin is the part's corner, its centre or the world. An even extent would only be safe for some of those origins.
- `TileParity = "odd"` enforces this, and every shape below is odd on every axis.
- The TopFace Texture tiles every 3 studs from its face corner, which is also on a cell line.
- Step B0 proves this in Studio before any set is rebuilt. If B0 fails, `Look = "Textured"` replaces the variant: six Texture faces at StudsPerTile 3, BlockCube.BuildTextured's look. Part counts do not change.

**Frame and anchor.**
- An isle's `pos` is the top centre of its shape cell (0,0,0) in the set frame. x, y and z are multiples of 3, and yaw is 0, 90, 180 or 270.
- At yaw 0, shape cell (i, j, k) is frame cell (x/3 + i, y/3 + j, z/3 + k). j = 0 is the top layer, so the isle's surface is at `pos.y`.
- A yaw θ turns (i, k) the way section 1 turns (x, z).
- Every box is built axis-aligned in the frame: the cell range is turned, not the Part. The grass top art therefore faces the same way as the map's.

**Themes** (role → block):

| Theme | top | under | core |
|---|---|---|---|
| Grass | Grass | Dirt | Stone |
| Snow | Snow | Dirt | Stone |
| Sand | Sand | Gravel | Stone |
| Stone | Stone | Stone | Stone |

**Shapes** (`art/world/arena-isle-shapes.json`; cells min..max inclusive):

| Shape | Box | Role | Cells (i, j, k) | Cells W × H × D |
|---|---|---|---|---|
| IsleL | L1 | top | (−6,0,−3)..(6,0,3) | 13 × 1 × 7 |
| | L2 | top | (−5,0,−4)..(5,0,−4) | 11 × 1 × 1 |
| | L3 | top | (−5,0,4)..(5,0,4) | 11 × 1 × 1 |
| | L4 | under | (−5,−1,−3)..(5,−1,3) | 11 × 1 × 7 |
| | L5 | core | (−4,−2,−2)..(4,−2,2) | 9 × 1 × 5 |
| | L6 | core | (−2,−3,−1)..(2,−3,1) | 5 × 1 × 3 |
| IsleM | M1 | top | (−3,0,−2)..(3,0,2) | 7 × 1 × 5 |
| | M2 | top | (−2,0,−3)..(2,0,−3) | 5 × 1 × 1 |
| | M3 | top | (−2,0,3)..(2,0,3) | 5 × 1 × 1 |
| | M4 | under | (−2,−1,−2)..(2,−1,2) | 5 × 1 × 5 |
| | M5 | core | (−1,−2,−1)..(1,−2,1) | 3 × 1 × 3 |
| IsleS | S1 | top | (−2,0,−2)..(2,0,2) | 5 × 1 × 5 |
| | S2 | under | (−1,−1,−1)..(1,−1,1) | 3 × 1 × 3 |
| | S3 | core | (0,−2,0)..(0,−2,0) | 1 × 1 × 1 |
| SlabUnder | U1 | under | (−11,0,−6)..(11,0,6) | 23 × 1 × 13 |
| | U2 | core | (−9,−1,−4)..(9,−1,4) | 19 × 1 × 9 |
| | U3 | core | (−5,−2,−2)..(5,−2,2) | 11 × 1 × 5 |
| | U4 | core | (−1,−3,0)..(1,−3,0) | 3 × 1 × 1 |

| Shape | Parts | Studs W × H × D | Top outline (isle frame, yaw 0) | Triangles: Grass / other |
|---|---|---|---|---|
| IsleL | 6 | 39 × 12 × 27 | x ±19.5 for z ±10.5; end rows z ±(10.5..13.5) over x ±16.5 | 78 / 72 |
| IsleM | 5 | 21 × 9 × 21 | x ±10.5 for z ±7.5; end rows z ±(7.5..10.5) over x ±7.5 | 66 / 60 |
| IsleS | 3 | 15 × 9 × 15 | x, z ±7.5 | 38 / 36 |
| SlabUnder | 4 | 69 × 12 × 39 | no top role (hangs) | – / 48 |

Each box counts 12 triangles, and each TopFace adds 2.

**Merge (generator):**
- Per block, the cells are taken as x-runs, then equal runs are merged along z, then equal rectangles along y.
- Under TileParity odd, an even run splits into n−1 and 1.
- The generator refuses the run unless the merge reproduces each shape's listed boxes. The counts above are therefore what the merge produces.

**Seat (new rule; generator in full, R.verify at the pivot):**
- A row with `"on": "<isle id>"` has its pivot y equal to that isle's surface (±0.01).
- Its seat footprint, grown by `SeatInset` 0.2, overlaps only top cells of that isle.
- The footprint is the XZ box, after scale and yaw, of the piece's manifest rows with `main: true`. For keys in `SeatBase` it is instead a square of that half-width about the pivot. Only `Tree_Far_Green` (2.5) is in SeatBase, because its single mesh is its canopy.
- The check runs for the real piece and its stand-in.
- `on` resolves within the same team or turn.
- Stacked pieces (a crate on crates, Turret_Upper/_Spire, banners on turrets) carry no `on`.

**Reach (new rule; generator):**
- Applies to every Backdrop isle whose surface is below the mode's reachable top.
- The isle must lie at least Reach(drop) horizontally from the mode's reachable box:
  - Reach = MaxSpeed × (v/g + √(2·(JumpHeight + drop)/g)), with v = √(2·g·JumpHeight);
  - MaxSpeed 24 (Config.Stance.MaxSpeed, the fastest class sprinting), JumpHeight 4.3 (Config.luau:130), g = workspace.Gravity (196.2 unless B0 reads otherwise);
  - drop = reachable top − isle surface.
- The reachable box is:
  - the build bounds for Bed Wars (top 72), Sky Wars (90) and Training (48);
  - the map's top cells for TNT Run (box ±40.5, top 0) and Spleef (±34.5, top 0);
  - none for Duels and Murder Mystery, which are walled.

| Isle | Surface | Reach | Gap |
|---|---|---|---|
| BW Home | −6 | 27.0 | 30 |
| BW Diag | −18 | 28.6 | 33.9 (corner) |
| SW Ruin | −12 | 30.0 | 39 |
| SW Pillars | 15 | 26.6 | 29.7 (corner) |
| Training Yard | −3 | 23.0 | 24 |
| Training Side | −9 | 24.0 | 27 |
| TNT Quarry | −21 | 17.2 | 34.2 |
| Spleef Peak | −15 | 15.7 | 30 |

Exempt because their surface is above the reachable top: TNT Mesa and Spleef Knoll. Every far isle clears its reach by more than 100 studs.

### 2. How many arenas at once, and the part budget (replaces section 2)
**What the code allows:**
- `allocateSlot` (MatchService.luau:574-580) takes the lowest free slot, with no cap.
- A queue match ends once no real player is left (MatchService.luau:557-572), so live queue matches ≤ real players.
- **Harness matches (Studio only) never end on their own** (line 560).
- **An Ended match keeps its arena and its Decor for EndScreenTime, 6 s** (548-550; Config.luau:69).
- Training: up to 4 arenas (Config.luau:537). Each grows by up to 500 placed blocks (547) and holds 5 dummies from its own pool (MaxDummies 20).
- Bots ≤ 16 (Config.luau:956), and they do not cap matches. That is the T13 family, which exists without decor.

**Base:** base(n) ≈ base0 + 16·(n − 1).
- base0 ≈ 2,300 (Workspace with one player in the hub, in Studio; C72 measured 2,194, rounded up).
- n is the number of characters, at 16 parts per character (derived). C124 measures both.

**Arena sizes** (every block is one Part; decor at its revision-2 full set):

| Arena | Blocks + props, derived from Build | With full decor |
|---|---|---|
| BedWars 2 / 4 teams | 1,523 + 36 = 1,559; 2,273 + 60 = 2,333 | 1,655; 2,489 |
| SkyWars 4 / 8 players | 853 / 1,273 (+136 / +272 glass for 5 s) | 969 / 1,389 |
| Duels | 1,182 | 1,252 |
| TNTRun | 2,499 | 2,593 |
| Spleef | 1,234 | 1,320 |
| MurderMystery | 1,883 (+ gold ≤ 12) | 1,973 |
| Training | 576 + 5 dummies (≈ 80) + up to 500 placed | 635 + 80 + placed |

**Guard** (unchanged):
1. **State.** Dress refuses unless `match.State == "Loading"` and the folder is in Workspace (`none:state`).
2. **Count.** Competitive matches: fewer than `MaxDressedArenas` 3 dressed. Training: fewer than `MaxDressedTraining` 4. Otherwise `none:count`.
3. **Admission** (`ArenaDecor.Admit`), with H = GrowthHeadroom and R = reclaimable Training decor, takes the first that fits:
   - Full;
   - Full with reclaim;
   - Core (if CoreFallback);
   - Core with reclaim;
   - otherwise `none:budget`.

   A reclaim sheds whole Training sets, newest first.
4. **Shed.** Past PartCeiling, one deferred step removes decor groups. Training goes first, then the newest arena; Extra groups go in row order, then Core in reverse. `DecorShed` lists what went.

**Guarantee:** decor never holds the Workspace above PartCeiling for longer than one deferred step. It cannot keep the bare arenas under 5,000 (T13, open), but it gives way first.

**One player in Studio:** every mode is admitted Full at its start.
- TNT Run (3 bots): 2,348 + 2,499 + 94 = 4,941.
- Bed Wars, 4 teams (6 bots): 2,396 + 2,333 + 156 + 100 = 4,985.
  - That match then holds 4,885 live parts and passes 5,000 after about 115 more parts (placed blocks, drops). Its decor then sheds from AlwaysExtra onward, as intended; the Shed mark proves it.
- The rest:
  - Murder Mystery (4 bots): 2,364 + 1,883 + 90 + 20 = 4,357.
  - Sky Wars, 8 players: 2,412 + 1,273 + 116 + 100 = 3,901.
  - Spleef: 3,668.
  - Duels: 3,568.
  - Training: 3,015.

**What coexists:** three competitive dressed arenas cannot fit under 5,000. The cheapest three already reach 2,300 + 969 + 1,252 + 1,320 = 5,841. The heaviest decor that can coexist:
- Sky Wars 4 + two Training arenas: 2,300 + 969 + 2 × 715 = 4,699 parts; 17,728 + 2 × 7,332 = 32,392 decor triangles.
- Sky Wars 4 + Duels, the worst competitive pair (walkthrough step 4): 4,521 parts; 17,728 + 14,634 = 32,362 triangles.
- Sky Wars 4 + Spleef: 4,589 parts; 28,184 triangles.

**Per client:** the place streams (HubFx.luau:12), and a client holds only what is in the server's Workspace. So it holds ≤ 5,000 parts and ≤ about 32k decor triangles before LOD. The voxel maps add about 12 triangles per block; the block isles add 12 per box.

### 3a. Block-isle look rule (new; adds item 7 to section 3's ValidateSet and one field to Report)
**ValidateSet item 7.** It runs in `inspectModels`, after the part flags, for every placed Model whose KitArt equals `BlockIsle.KitArt`. It fails closed: each breach is one issue naming the path. A part yields at most one issue, from the first of c, d or e that it fails.
- **a. Class and attributes.** DecorClass is in `BlockIsle.Classes`. IsleId, IsleShape and IsleTheme are strings.
- **b. Parts.** Every BasePart descendant is:
  - a direct child of ClassName `Part`, Shape Block;
  - named `Isle_<IsleBlock>_<n>`;
  - with IsleBlock in `BlockIsle.Blocks` and a key of `Shared.Blocks`, and IsleRole in `BlockIsle.Roles`.
- **c. Grid.**
  - The part is axis-aligned in the set frame (RightVector.X ≥ 0.9999 and UpVector.Y ≥ 0.9999).
  - Each Size axis is 3·n (±GridSlack), with n odd under TileParity `"odd"`.
  - Its min corner is on cell lines: (min.X + 1.5)/3, min.Y/3 and (min.Z + 1.5)/3 are integers (±GridSlack).
- **d. Look `"Variant"`.**
  - Material = def.Material, MaterialVariant = def.Variant, Color = def.Tint or white (each channel ±ColorSlack), Transparency = def.Transparency or 0.
  - No `Block` or `Key` attribute.
- **e. Faces.**
  - A part with IsleRole `TopRole`, whose block has a TopFace while `Meta.Textures.GrassTopOverlay` is on, holds exactly one Texture or Decal.
  - That one is a Texture named `TopFace` on Face Top. Its Texture equals `ReplicatedStorage.Assets.BlockFaces.<TopFace>.Texture` (looked up with FindFirstChild, never WaitForChild), and its StudsPerTileU and V equal `Meta.Textures.StudsPerTile`.
  - Every other isle part holds no Texture or Decal.
  - Children of other classes are not this rule's concern; RefuseClasses owns them, so a planted light stays exactly one issue.
- **f. Overlap.** No two parts of one isle overlap (strict, OverlapEpsilon).

Look `"Textured"` (only if B0 failed) replaces d and e with: SmoothPlastic, MaterialVariant "", Color def.Color, and six Textures `Face<NormalId>` at StudsPerTile 3.

Other changes:
- New require in ArenaDecor: `Shared.Blocks`.
- `Report().sets[mode].isles = { count = <isle models>, parts = <their BaseParts> }`.
- Cost: boot only, a few hundred property reads per set. Dress is unchanged: one clone of ≤ 160 parts, plus ≤ 16 Texture instances in Bed Wars.

### 4. World layout per mode (replaces section 4; `ServerStorage.ArenaDecor.<ModeId>`, rows in local studs)
Pieces used (parts once the `Collision_*` boxes are stripped / triangles). Batch-22 figures are the designer's modelled counts, not section 5's targets:

| Piece | Parts / tris | Piece | Parts / tris |
|---|---|---|---|
| Block-isle box (Part) | 1 / 12, +2 per TopFace | Tree_Large_Green | 2 / 1,756 |
| Tree_Small_Green | 2 / 1,239 | Tree_Far_Green | 1 / 344 |
| Rock_Boulder, Rock_Medium | 1 / 180 each | Lantern_Post_A | 2 / 364 |
| Banner_Red/_Blue/_Green/_Gold | 2 / 144 | Pillar_Stone | 1 / 150 |
| Flagpole_Pennant | 2 / 94 | Flowers_Asters | 1 / 180 |
| Grass_Tuft | 1 / 66 | Bush_Green | 1 / 194 |
| Roots_Hanging (k0.8: 2.67 × 6.91 × 2.72) | 1 / 176 | Turret_Lower/Upper/Spire_10 | 1 / 398, 568, 652 |
| Target_Archery, Hay_Bale, Weapon_Rack, Training_Post, Fence_Timber_4 | 1 / 170, 28, 258, 188, 136 | Block_Crate, Barrel | 1 / 50, 204 |
| Painting_* (depth 0.24) | 1 / 98 | Sconce_Candle | 2 / 138 |
| Rug_Woven_10, Carpet_Runner_28 | 1 / 18 | Candle_Cluster | 2 / 342 |
| Shrine_Ring | 1 / 72 | Shrine_Drip (+ pane) | 2 / 372 |
| Ruin_Arch | 1 / 820 | Stand_Tiers_24 | 1 / 786 |
| Pine_Snow | 1 / 432 | Shelf_Wall_MM, Skin_Table_2x1, Skin_Bookcase_5x2 | 1 / 193, 290, 226 |

Row notation:
- Prop rows: `Key [stand-in] @ pos yaw — Class (on <isle>)`.
- Isle rows: `Isle <Shape>/<Theme> "<id>" @ pos yaw — Class`.
- Underside rows read `boxTop (x,y,z)`.
- A `×turns` row is emitted at θ 0, 90, 180 and 270.
- `kN` means ScaleTo(N). `c#HEX` is the colour of the piece's `*_Pane`.

### BedWars (Workspace.Arenas.Arena<n>_BedWars.Decor)
- **Map facts** (BedWars.luau:150-199):
  - Team islands centred at cells d·30 (r6/d4): Team1 Red −Z (0,0,−90), Team2 Blue +Z, Team3 Green +X, Team4 Yellow −X.
  - Team1 reserved cells: Iron pad (0,−35) → (0,·,−105); Gold (2,−35) → (6,·,−105); bed (0,−33) and (1,−33); spawn (0,−30); kiosk (−4,−31).
  - Diamond isles at cells (±19,±19) (r3/d3); centre island (r6/d4, Stone) with emerald pads at cells (±2,0).
- **Groups:** Always (Core), AlwaysExtra (Extra), Team1..Team4 (Core, MinTeams 1..4), Team1Extra..Team4Extra (Extra, MinTeams 1..4). Shed order: AlwaysExtra, Team1Extra..Team4Extra, then Team4..Team1, Always.
- **Team1** (Core, 20 parts; Team2/3/4 turned θ 180/270/90; `{B}` = Banner_Red/_Blue/_Green/_Gold):
  - Isle IsleL/Grass "Home" @ (0,−6,−189) 0 — Backdrop. Box x ±19.5, y −18..−6, z −202.5..−175.5; gap 30 to the build bound (Reach 27.0).
  - Pillar_Stone @ (−6,−6,−183) 0 and (6,−6,−183) 0 — Backdrop, on Home.
  - {B} @ (−6,−6,−181.5) 0 and (6,−6,−181.5) 0, on each pillar's front face — Backdrop, on Home.
  - Tree_Large_Green @ (12,−6,−194) 0 — Backdrop, on Home (its canopy stays behind the banners).
  - Shrine_Ring [Rug_Woven_10 k0.3] @ (0,0.02,−105) 0 and (6,0.02,−105) 0 — Inlay.
  - Shrine_Drip [Roots_Hanging k0.8] c#E6E6E6 boxTop (0,−6,−105) and c#FFC828 boxTop (6,−6,−105) — Underside.
    - The hang cells are (0,−35) (dist² 25) and (2,−35) (dist² 29), both with bottom −6.
    - Their neighbours (0,−34) and (2,−34) bottom at −9 and start at z −103.5. The drips reach −103.6, so they do not clip.
- **Team1Extra** (10 parts):
  - Lantern_Post_A @ (0,−6,−180) 0 — Backdrop, on Home.
  - Rock_Medium @ (−13,−6,−193) 40 — Backdrop, on Home. Revision 1's second rock is removed (budget).
  - Flowers_Asters @ (12,0,−81) 0, (−9,0,−78) 90, (15,0,−96) 180 — CellSkin.
  - Grass_Tuft @ (9,0,−75) 0 and (−15,0,−84) 90 — CellSkin.
  - The CellSkin cells are (4,−27), (−3,−26), (5,−32), (3,−25) and (−5,−28): rim cells with dist² ≤ 34, none of them reserved.
  - Roots_Hanging k0.8 boxTop (−3,−15,−87) and (3,−15,−93) — Underside. The hang cells are (−1,−29) and (1,−31), dist² 2, bottom −15.
- **Always** (Core, 32 parts):
  - Shrine_Ring [Rug k0.3] @ (57,0.02,57) 0 ×turns — Inlay (diamond).
  - Shrine_Drip [Roots k0.8] c#5AE6E6 boxTop (57,−12,57) ×turns — Underside. The diamond centre bottoms at −12; its edge neighbours also end at −12.
  - Shrine_Ring [Rug k0.3] @ (−6,0.02,0) 0 and (6,0.02,0) 0 — Inlay (emerald).
  - Shrine_Drip c#3CDC64 boxTop (−6,−12,0) and (6,−12,0) — Underside. Cells (∓2,0) have dist² 4 and bottom −12; neighbour (±1,0) ends at −15 and stops at x ±4.5, and the drips start at ±4.6.
  - Roots_Hanging k0.8 boxTop (0,−15,0) and (3,−15,−3) — Underside, under centre tip cells (0,0) and (1,−1).
  - Isle IsleS/Grass "Diag" @ (177,−18,177) 0 ×turns — Backdrop (Reach 28.6, corner gap 33.9).
- **AlwaysExtra** (4 parts):
  - Tree_Far_Green @ (177,−18,177) 0 ×turns — Backdrop, on Diag.
  - Removed for the 160 cap: revision 1's six far isles and their trees, the four Rock_Medium and the roots at (12,−6,9) and (−9,−6,−12).
- **Zones:** unchanged (section Config, revision 1).
- **Counts:**

  | Groups | Parts | Triangles |
  |---|---|---|
  | Always | 32 | 3,168 |
  | AlwaysExtra | 4 | 1,376 |
  | Each team | 20 + 10 = 30 | 3,310 + 1,568 = 4,878 |
  | Full, 4 / 3 / 2 / 1 teams | 156 / 126 / 96 / 66 | 24,056 / 19,178 / 14,300 / 9,422 |
  | Core, 4 / 3 / 2 / 1 teams | 112 / 92 / 72 / 52 | 16,408 / 13,098 / 9,788 / 6,478 |

- Character: a block home isle flies your colours behind your base, and every generator sits in a stone ring with crystals of its colour hanging under its column.
- Life: on its own, the clouds drift. Reacting, a broken bed drops that team's banners and darkens its lantern.

### SkyWars
- Groups: Core, Extra. All Backdrop.
- **Core** (all ×turns):
  - Isle IsleL/Grass "Ruin" @ (174,−12,0) 90. Box x 160.5..187.5, z ±19.5 (Reach 30.0, gap 39).
  - Ruin_Arch [Arch_Timber] @ (165,−12,0) 270 — on Ruin, faces the map.
  - Tree_Large_Green @ (181,−12,11) 0 — on Ruin.
  - Isle IsleM/Grass "Pillars" @ (153,15,153) 0 (Reach 26.6, corner gap 29.7).
  - Pillar_Stone @ (149,15,149) 0 and Pillar_Stone k0.7 @ (157,15,155) 30 — on Pillars.
- **Extra:**
  - Isle IsleS/Grass "Far1" @ (285,30,117) 0 ×turns with Tree_Far_Green on it.
  - Isle IsleS/Grass "Far2" @ (138,−24,333) 0 ×turns with Tree_Far_Green on it.
  - On Ruin, ×turns: Rock_Boulder @ (178,−12,−14) 60; Rock_Medium @ (182,−12,−4) 130; Flagpole_Pennant @ (168,−12,10) 0; Bush_Green @ (171,−12,−9) 0.
- Counts: Core 64 / 12,080; Extra 52 / 5,648; full 116 / 17,728. Isles 16 / 68 parts.
- Character: four ruined arches on block isles face the fight across the void. Life: clouds; nothing reacts.

### Duels
- Groups: Core, Extra. No building (Duels.luau:32). The floor is cells x ±12, z ±7 (Quartz/Stone at y 0, Bedrock at y −1, bottom −6), with Barrier walls at x ±13 and z ±8.
- **Core:**
  - Isle IsleL/Grass "West" @ (−66,−6,0) 0 and "East" @ (66,−6,0) 0 — Backdrop. Boxes cover |x| 46.5..85.5.
  - Turret_Lower_10 @ (−57,−6,0) 0 on West and (57,−6,0) 180 on East. Turret_Upper_10 @ (∓57,8,0) and Turret_Spire_10 @ (∓57,21.5,0), stacked. All Backdrop.
  - Banner_Red @ (−49.5,0,0) 90 and Banner_Blue @ (49.5,0,0) 270 — Backdrop. The world-builder may move them ≤ 2 studs in x to sit flush on the turret, and reports any move.
  - Stand_Tiers_24 [box stand-in] @ (−24,0,29.5), (0,0,29.5), (24,0,29.5) yaw 180 and (−24,0,−29.5), (0,0,−29.5), (24,0,−29.5) yaw 0 — Backdrop.
  - Isle SlabUnder/Stone "Slab" @ (0,−6,0) 0 — Underside. Box x ±34.5, y −18..−6, z ±19.5: it meets the Bedrock bottom and sits inside the Underside zone. This replaces both Cliff_Hanging_A undersides.
- **Extra:**
  - Flagpole_Pennant @ (38,0,±36) 0 and (−38,0,±36) 180. The pennants point away from the stands.
  - Lantern_Post_A @ (−52,−6,±8.5) on West and (52,−6,±8.5) on East.
  - Tree_Small_Green @ (−75,−6,−6) 0 on West and (75,−6,6) 180 on East.
  - Roots_Hanging boxTop (−12,−15,0) and (12,−15,0) — Underside. They hang from U3's bottom face (U3 spans x ±16.5, z ±7.5; U4 below it spans only x ±4.5).
  - 4 × (Isle IsleS/Grass + Tree_Far_Green on it) at (0,−21,−261), (0,15,279), (−300,6,90) and (300,−9,−90).
- Zones: Underside X ±40.5, Y −60..−6, Z ±25.5 (unchanged).
- Counts: Core 32 / 8,444; Extra 38 / 6,190; full 70 / 14,634. Isles 7 / 28 parts.

### TNTRun
- Groups: Core, Extra. All Backdrop. Nothing stands below the play area: a falling player dies at y −47 and must not see ground he never reaches.
- **Core** (×turns):
  - Isle IsleL/Sand "Quarry" @ (81,−21,81) 0.
  - Rock_Boulder @ (70,−21,89) 20 and (92,−21,74) 140 — on Quarry.
  - Isle IsleS/Sand "Mesa" @ (114,9,0) 0.
- **Extra** (×turns unless noted):
  - Block_Crate @ (85,−21,85) 0 and (88.5,−21,85) 0, on Quarry; Block_Crate @ (86.5,−18,85) 0, stacked.
  - Barrel @ (79,−21,91) and Lantern_Post_A @ (91,−21,91) — on Quarry.
  - Rock_Medium @ (67,−21,77) and (97,−21,85) — on Quarry.
  - 6 × Isle IsleS/Sand at (279,−30,0), (165,24,285), (−141,−30,243), (−330,24,0), (−141,−30,−243) and (165,24,−285), not turned.
- Counts: Core 44 / 1,872; Extra 50 / 4,528; full 94 / 6,400. Isles 14 / 54 parts.

### Spleef
- Groups: Core, Extra. All Backdrop.
- **Core** (×turns):
  - Isle IsleL/Snow "Peak" @ (72,−15,72) 0. Its box starts at x and z ≥ 52.5, outside 40.5.
  - Pine_Snow [Tree_Small_Green] @ (66,−15,80) 0 and (80,−15,64) 70 — on Peak.
  - Isle IsleS/Snow "Knoll" @ (111,15,0) 0, with Pine_Snow @ (111,15,0) 0 on it.
- **Extra** (×turns unless noted):
  - Rock_Medium @ (60,−15,70) 0 and (84,−15,76) 0 — on Peak.
  - Pine_Snow @ (78,−15,81) 0 and Lantern_Post_A @ (64,−15,66) 0 — on Peak.
  - 6 × Isle IsleS/Snow at (279,24,0), (165,−30,285), (−141,24,243), (−330,−30,0), (−141,24,−243) and (165,−30,−285).
- Counts: Core 48 / 5,616; Extra 38 / 4,840; full 86 / 10,456. Isles 14 / 54 parts.

### MurderMystery (unchanged except Candle_Cluster k0.75)
- **Map facts** (MurderMystery.luau:69-130, Size 15):
  - The floor top is at y 0 over ±46.5. The outer brick walls' inner faces are at ±46.5, with tops at 12.
  - Quartz room walls at cells ±5 have faces at ±13.5 and ±16.5, with tops at 9. The door gaps (with 0.5 margin) are −35..−25, −5..5 and 25..35.
  - Tables are 2 Logs at y 1, centred at (−28.5,·,−30), (31.5,·,30), (−28.5,·,30), (31.5,·,−30) and (1.5,·,0).
  - Bookcases (Planks) sit at x ±42, z −7.5..7.5, y 0..6.
  - Floor cells are x and z −14..14, with y 1 and y 2 empty.
- Groups: Core, Extra.
- **Core:**
  - Turret_Lower_10 @ (61,−3,61) 0, Upper @ (61,11,61), Spire @ (61,24.5,61), all ×turns — Backdrop.
  - Tree_Large_Green @ (0,−3,66) 0 ×turns and Tree_Far_Green @ (30,−3,64) 0 ×turns — Backdrop.
  - Skin_Table_2x1 [box stand-in] @ the 5 table centres, y 0, yaw 0 — BlockSkin.
  - Skin_Bookcase_5x2 [box stand-in] @ (42,0,0) 270 and (−42,0,0) 90 — BlockSkin.
- **Extra:**
  - **Paintings** (WallSkin; middle of the painting on the face; depth 0.24):
    - Hills (−31.5,4.5,−46.5) 0; Peaks (0,4.5,−46.5) 0; Ship (31.5,4.5,−46.5) 0
    - Ship (−31.5,4.5,46.5) 180; Hills (0,4.5,46.5) 180; Peaks (31.5,4.5,46.5) 180
    - Peaks (−46.5,4.5,−31.5) 90; Portrait (−46.5,8.5,0) 90; Hills (−46.5,4.5,31.5) 90
    - Hills (46.5,4.5,−31.5) 270; Portrait (46.5,8.5,0) 270; Ship (46.5,4.5,31.5) 270
    - Portrait (−13.5,4.5,9.25) 90; (13.5,4.5,−9.25) 270; (−9.25,4.5,−13.5) 0; (9.25,4.5,13.5) 180
  - **Sconce_Candle** (WallSkin, origin at floor height on the face): (±7,0,−46.5) 0; (±7,0,46.5) 180; (−46.5,0,±7) 90; (46.5,0,±7) 270.
  - **Shelf_Wall_MM** [box stand-in] (WallSkin, middle at y 7.4): (−46.5,7.4,±39) 90; (46.5,7.4,±39) 270; (±9.25,7.4,−16.5) 180; (±9.25,7.4,16.5) 0.
  - **Rug_Woven_10** @ the 5 table centres, y 0.02, yaw 0 — Inlay. The table cells pass the Inlay rule through the BlockSkin exception.
  - **Carpet_Runner_28** @ (0,0.02,−19.25) 0, (0,0.02,19.25) 0, (−19,0.02,0) 90 and (20.75,0.02,0) 90 — Inlay.
  - **Candle_Cluster** k0.75 @ each table centre, y 3.15 — BlockSkin. Its box is 1.31 high with its top at 4.46, inside the zone's 4.5. At k1 its pane reached 4.90.
- Zones (Config, literal; unchanged):
  - Inlay X/Z ±46.5, Y 0..0.15 (Extra).
  - BlockSkin: the 5 table boxes and 2 bookcase boxes as in the Config.
  - 12 WallSkin faces.
- Floor-cell rule: for every `match.Data.FloorCells` cell, the box (centre ± 1.2, y 0.15..6.2) meets no decor.
- Counts: Core 31 / 16,774; Extra 59 / 6,088; full 90 / 22,862. No isles.
- The outside pieces stand at y −3 with no ground under them. They are hidden by the 12-stud walls from every reachable eye point (Risk Areas).

### Training
- Map facts: island r8/d1 (flat bottom at −6); void isle at cell (14,0,0) r3/d1; dummies at z −12 facing the spawn. The arena is private: one real player.
- Groups: Core, Extra.
- **Core:**
  - Isle IsleL/Grass "Yard" @ (0,−3,−111) 0 — Backdrop. Box z −124.5..−97.5 (Reach 23.0, gap 24).
  - Tree_Large_Green @ (−13.5,−3,−112) 0 — on Yard.
  - Isle IsleM/Grass "SideE" @ (111,−9,69) 0 and "SideW" @ (−111,−9,69) 0, each with Tree_Far_Green on its centre — Backdrop (Reach 24.0, gap 27).
  - Removed: Cliff_Hanging_C k1.55 and Cliff_Hanging_B k0.5 (Underside). The main island and the void isle show their flat block bottoms at −6, as before Slice 6 (decision 4).
- **Extra** (on Yard, Backdrop, unless noted):
  - Target_Archery @ (−12,−3,−104), (−4,−3,−104), (4,−3,−104), (12,−3,−104) 0.
  - Hay_Bale @ (−6,−3,−108), (0,−3,−108), (6,−3,−108).
  - Weapon_Rack @ (16,−3,−114) 270.
  - Training_Post @ (6,−3,−113) and (−4,−3,−116).
  - Fence_Timber_4 @ (−12,−3,−99) and (12,−3,−99) 0.
  - Lantern_Post_A @ (0,−3,−100).
  - Pillar_Stone @ (±10,−3,−121); Banner_Red @ (±10,−3,−119.5) 0, on the pillars' front faces.
  - Roots_Hanging boxTop (39,−6,6), (45,−6,−6) and (0,−6,−22.5) — Underside, under the flat bottoms.
  - 4 × (Isle IsleS/Grass + Tree_Far_Green on it) at (231,21,−60), (−240,−15,−39), (60,24,261) and (−81,−24,−261).
- Zones: unchanged; only the roots use them now.
- Counts: Core 20 / 2,654; Extra 39 / 4,678; full 59 / 7,332. Isles 7 / 28 parts.

## 5. New pieces (replaces section 5; experience-designer, `tools/world/make_world_kit.py`; Blender headless only)
These follow the Gate S kit style. All are decor-only, with no Collision boxes, and are filed with `CollisionFidelity = Box`. Panes are `*_Pane`, Neon, with no texture. **Batch 21 (the seven SkyIsle_* pieces) is dropped.** Island bodies are block isles (section 1a), which are not meshes.

| Key | Batch | Kind (cap) | Target tris (modelled) | Size W × H × D | Origin | Sheet 5 cell | Stand-in |
|---|---|---|---|---|---|---|---|
| Shrine_Ring | 22 | prop (320) | ≤ 120 (72) | 4.2 × 0.1 × 4.2 octagon, chamfers 1.25 (\|x\|+\|z\| ≤ 2.95), opening 3.0 × 3.0 | bottom centre | shrine_stone | Rug_Woven_10 k0.3 |
| Shrine_Drip (+ _Pane) | 22 | cliff (700) | ≤ 400 + pane ≤ 40 (336 + 36) | 2.8 × 7 × 2.8, hangs | top centre | shrine_stone | Roots_Hanging k0.8 |
| Ruin_Arch | 22 | landmark (2,000) | ≤ 900 (820) | 14 × 16 × 5 | ground centre, front +Z | ruin_stone | Arch_Timber |
| Stand_Tiers_24 | 22 | landmark | ≤ 1,400 (786) | 24 × 21 × 9 (y −9..12) | front edge centre at the first tier's floor; extends 9 to −Z | stand_timber | box #8B5A2B |
| Pine_Snow | 22 | tree_small (1,500) | ≤ 700 (432) | 7 × 14 × 7 | ground centre | pine_snow | Tree_Small_Green |
| Shelf_Wall_MM | 22 | furniture (400) | ≤ 300 (193) | 6 × 2.2 × 1.4 | wall face, middle, front +Z | mm_shelf | box #6B4A2E |
| Skin_Table_2x1 | 22 | furniture | ≤ 300 (290) | 6.3 × 3.15 × 3.3, closed shell | floor centre | mm_table | box #E8E0D0 |
| Skin_Bookcase_5x2 | 22 | room (800) | ≤ 600 (226) | 15.3 × 6.15 × 3.3, book face +Z | floor centre | mm_bookcase | box #5A3A22 |

**Sheet 5 is repainted at 512 × 512 px** without the five isle cells (isle_grass, isle_snow, isle_sand, isle_rock, isle_sandstone). Every cell keeps its revision-1 pixel size, so texel density is unchanged; only positions move.

CELLS5 (x, y, w, h from the top left; 4 px gutters):

| Cell | x, y, w, h | Cell | x, y, w, h |
|---|---|---|---|
| stand_timber | 4,4,248,184 | mm_bookcase | 260,4,248,184 |
| ruin_stone | 4,196,248,120 | mm_table | 260,196,248,120 |
| pine_snow | 4,324,120,184 | shrine_stone | 132,324,120,120 |
| mm_shelf | 260,324,120,120 | | |

- Texture memory: +1.4 MB, down from +5.3 MB.
- batch-22.fbx is regenerated with its UVs on the new cells; geometry digests stay equal.
- If the repack would move any vertex, keep the 1,024 px revision-1 cells and paint the five isle cells one flat neutral instead (+5.3 MB).
- Nothing has been uploaded, so CELLS5 freezes as UPLOADED_CELLS5 only at upload. Sheets 1-4 stay byte-identical.

Designer deliverables:
- **Batch 21 retirement.**
  - Move `art/world/batch-21.fbx` to `T-Interactive/_archive/2026-11-07/voxelwars-batch-21/` with a manifest; never delete it.
  - Take batch 21, ISLES5's isle cells and their TARGET5 rows out of the generator.
  - `manifest.json` loses the 7 SkyIsle_* rows; the 267 earlier rows and batch 22's 9 rows stay identical and in order.
- **Files:** `art/world/batch-22.fbx` (regenerated), `world_atlas_5.png` (512 px), and TARGET5 for the 8 pieces as hard stops.
- **Blender stills** (`VW_WORLD_ONLY=arenas`):
  - each mode's map as cubes from its Build formulas;
  - the block isles as cubes per cell in the blocks' 16 px colour maps, as the maps are drawn;
  - the real batch-22 pieces at the section-4 rows;
  - a 1600 × 900 main view plus two close views (the designer's choice except for Bed Wars).

  | Still | Camera (frame studs) |
  |---|---|
  | `arena-look-bedwars.png` | main (0,9,−84) → (0,−2,−189); rings (9.5,6.5,−99.5) → (3,0,−106); drips (14,−22,−112) → (3,−9,−105) |
  | `-skywars` | (66,9,0) → (174,−6,0) |
  | `-duels` | (−27,8,0) → (−57,6,0) |
  | `-tntrun` | (0,8,30) → (81,−18,81) |
  | `-spleef` | (24,8,18) → (72,−12,72) |
  | `-murdermystery` | (0,6,10) → (0,4,−40) |
  | `-training` | (0,14,−70) → (0,−4,−111) |

- **Contact sheets:** `arena-pieces-contact.png` (batch 22) and a new `arena-isles-contact.png`. The latter shows IsleL, IsleM and IsleS in Grass, Snow and Sand, each with one piece seated on it, plus SlabUnder.
- **Checks:**
  - check_town_frozen, check_kit20_frozen;
  - atlas 1-4 sha1 unchanged;
  - batch-22 geometry digests unchanged (UV only);
  - TARGET5;
  - the weld simulation (rings above all);
  - sizes within 2% and origins as stated.

The Game Master's in-Studio stills (Build Order step 6) use the same main cameras.

## 6. Authoring pipeline (replaces section 6; world-builder; Edit only; `ServerStorage.ArenaDecor`)
1. **Placement files.** `art/world/arena-<mode>-placement.json` × 7, from section 4, keep revision 1's fields `{ mode, version, groups, rows, team?, rules }`, plus:
   - rows gain `"on"?: "<isle id>"`;
   - a top-level `"isles": [{ "id", "shape", "theme", "pos": [x,y,z], "yaw": 0|90|180|270, "group", "class": "Backdrop"|"Underside", "turns"? }]`;
   - `team.isles`: the same, in the Team1 frame;
   - `rules.reach`: `{ "top": n, "box": [x0,z0,x1,z1] }` or `null`.

   Every SkyIsle_* row and every Cliff_Hanging_* row (stand-in or Underside body) is removed.

   **New shared file** `art/world/arena-isle-shapes.json`:
   - `{ "version": "1", "tileParity": "odd", "themes": { "Grass": { "top": "Grass", "under": "Dirt", "core": "Stone" }, "Snow": {…}, "Sand": {…}, "Stone": {…} }, "shapes": { "IsleL": [ { "box": "L1", "role": "top", "min": [-6,0,-3], "max": [6,0,3] }, … ], … }, "seatInset": 0.2, "seatBase": { "Tree_Far_Green": 2.5 }, "reach": { "maxSpeed": 24, "jumpHeight": 4.3, "gravity": 196.2 } }`;
   - values as in section 1a.
2. **Generator** `python -I tools/world/make_town_art.py --arenas` (revision 1's target, extended):
   - **Expansion.** Isles expand like rows: `turns` give ids `<id>@<turn>`, team isles give `Team<i>.<id>`, and `on` resolves to the isle of the same team or turn.
   - **Cells and merge.**
     - Each shape's cell ranges are turned by yaw + turn and translated by pos/3 into frame cells.
     - The merge follows section 1a. The run is refused unless the result equals the shape's listed boxes.
     - The run is also refused for: an off-grid pos; a yaw that is not a multiple of 90; an even extent under odd parity; any two isle boxes of a set that overlap (strict, 0.01).
   - **Checks.**
     - Each isle is checked as a model of its class: Backdrop (outside keep-out + margin, ≤ 420, Y ±200) or Underside (inside its zone, top ≤ zone top, overlapping no block of the mode's Build; Duels from Duels.luau:37-45).
     - Reach is checked against `rules.reach`.
     - Seat is checked for every `on` row, real piece and stand-in.
     - Revision 1's checks still run on every other row.
   - **Totals.** Isle parts and triangles (12 per box, +2 per TopFace) join the group and set totals. A set over 160 parts or 60,000 triangles is refused.
   - **Output.** Each chunk gets:
     - `spec.isles = { { id, group, class, shape, theme, origin = { x, y, z }, yaw, boxes = { "Grass,top,x0,y0,z0,x1,y1,z1", … } } }`, fully expanded, in frame cells;
     - `spec.seats = { { group, model name, isle id, surface } }`;
     - DecorVersion = `"<version>-<sha1 8 of the placement + shapes files>"`.
   - The merge lives here, not in the lib: there is one implementation, it is testable without Studio, and the budgets need its counts before Studio is touched. The lib builds exactly what the generator proved.
3. **Library** `world/90_arena_art_lib.luau` (asserts the place ids, Edit mode and no DevPlayLock; 50 and 80 are optional):
   - **`R.build(modeId, spec)`** works as in revision 1 for rows (kit pieces, stand-ins, box stand-ins, strip, flags, ScaleTo, panes, attributes). It then calls `R.blockIsle` for each `spec.isles` entry into its group Folder, and replaces `ServerStorage.ArenaDecor.<ModeId>` in one parenting step.
   - **`R.blockIsle(isle): (Model, number)`** (new).
     - It requires `ReplicatedStorage.Shared.Blocks` and reads `Config.Meta.Textures` and `Config.Meta.ArenaDecor.BlockIsle`.
     - **Asserts**, each stopping the set build with the isle id and box:
       - whole cells with min ≤ max and odd extents;
       - no two boxes overlap;
       - the block is in BlockIsle.Blocks;
       - `MaterialService.<def.Variant>` is a MaterialVariant;
       - for a top box of a TopFace block, `Assets.BlockFaces.<TopFace>` is a Texture with StudsPerTileU = StudsPerTileV = 3.
     - **Builds the Model** `BlockIsle_<shape>` (duplicates numbered `_2`… as now):
       - WorldPivot = CFrame.new(origin) × yaw;
       - attributes KitArt `"BlockIsle"`, DecorClass, IsleId, IsleShape, IsleTheme, DecorTris, DecorVersion.
     - **One Part per box:**
       - Name `Isle_<Block>_<n>`; Size = 3 × extents; CFrame = CFrame.new(box centre), axis-aligned;
       - the SetBlock look (section 1a), with TopFace only when the role is top, def.TopFace is set and `GrassTopOverlay` is on;
       - IsleBlock and IsleRole attributes;
       - Anchored; CanCollide, CanQuery, CanTouch and CastShadow false.
     - **Look `"Textured"`** (only if B0 failed): SmoothPlastic, Color def.Color, and six Textures `Face<NormalId>` from Theme.Voxel3D.BlockColorMaps at StudsPerTile 3 (the top of a Grass top box uses the TopFace template).
   - **`R.verify(modeId)`**: revision 1's rules, plus item 7 (section 3a) on every isle, plus Seat at the pivot (each `spec.seats` model's pivot y = its isle's surface ± 0.01, and its pivot cell is a top cell of that isle).
   - **`R.stats(modeId)`** adds `isles` and `isleParts`.
   - **`R.tileProof()`** (B0 only) builds Folder `Workspace.IsleTileProof` centred at (0,230,200), beyond the hub's south edge. It contains:
     - a 3 × 1 × 3-cell Grass box with TopFace and a 1 × 1 × 5-cell Dirt box;
     - beside each, the same cells as single 3-stud Parts with the same look, all on one cell grid.

     It returns GrassTop's StudsPerTileU/V, each used VW_<id>'s StudsPerTile and MaterialPattern, and `workspace.Gravity`. `R.tileProofClear()` destroys the folder and returns whether it is gone. This is the pipeline's only Workspace write, and it lives for one capture.
4. **Run order** (unchanged): 50 → 80 → 90 → 91..97, one Studio writer at a time under the DevPlayLock. The Game Master saves by computer use, never Publish.

## 7. Checks: C124 (replaces section 7; `ServerStorage.VoxelTest.ArenaHarness`, server-side, Studio only)
- The `ServerStorage.VoxelTest` attribute `ArenaMarks` counts the marks passed; 9 is a full pass. Each mark's control must fail first.
- While `t124` is active, a `MatchStarted` listener records evidence for every start: harness, queue or Training.
- `t124Start(args)` refuses with `busy:<arena names>` while an arena folder exists (after waiting ≤ EndScreenTime + 2 s) unless `allowOthers`. It then calls BotHarness `start` and returns the Dressed evidence line.

| Mark | Passes when | Control (must fail) |
|---|---|---|
| Sets | `Report().sets` holds exactly the 7 modes, each ok with 0 issues.<br>- Parts ≤ 160, `DecorTris` ≤ 60,000, and the group sum equals the set.<br>- Every BasePart is Anchored and not collide, query or touch. 0 refused classes, 0 tags. Stand-ins and box stand-ins are reported.<br>- **Block isles:** `isles` per set equals Bed Wars 8 / 36 parts, Sky Wars 16 / 68, Duels 7 / 28, TNT Run 14 / 54, Spleef 14 / 54, Murder Mystery 0 / 0 and Training 7 / 28 (`ISLES_EXPECTED`), and every isle passes item 7 | `ValidateSet` on a copy in `VoxelTest.C124Scratch` gives exactly one issue for each of:<br>(a) one part CanQuery true;<br>(b) **a Pillar_Stone** Backdrop moved 40 studs into the keep-out box (not an isle: an isle moved off the grid would add a second issue);<br>(c) a PointLight added;<br>(d) a `Skin_Table_2x1` moved 0.5 in x;<br>(e) a Bed Wars drip scaled to half-width 2;<br>(f) **new:** the S1 box of a Bed Wars `Diag` isle moved 1 stud in x (off the grid);<br>(g) **new:** the TopFace of a Bed Wars `Home` top box destroyed |
| Dressed | Every start made without a `_Set*` override has a `Decor` Model as a direct child of its arena folder.<br>- Its DecorTier equals `Admit(DecorLiveAtDress, info, teams, 5000, headroom, true, DecorReclaim)` and is not none.<br>- DecorGroups match that answer, and DecorParts equal the group sum.<br>- `GetPivot()` = `Frame(match)` ± 0.001, and 5 sampled model pivots (at least one isle) = Frame × template ± 0.01.<br>- Nothing sits under Blocks or Props.<br>- The 10 required starts are among them: Bed Wars at 1, 2, 3 and 4 teams, Sky Wars, Duels, TNT Run, Spleef, Murder Mystery and Training | One start with `_SetCeiling(0)` leaves no Decor, with `DecorSkipped = "budget"` |
| Clear | On each real map, against non-Placed blocks:<br>- Backdrop boxes (isles included) miss the keep-out box and every block, and no block lies outside the keep-out box.<br>- Underside boxes overlap no block. Duels' `Slab` meets the Bedrock bottom (top −6). In Bed Wars each Underside piece sits inside its hang cell (inset 0.1), half ≤ 1.4, with its top within 0.1 of the column's lowest block. The Underside count and maximum half-width inside BuildMin..BuildMax are reported.<br>- Every cell covered by an Inlay holds a non-Bed block at y 0, with y 1 empty or a BlockSkin-enclosed block.<br>- CellSkin cells have a block below, are empty above and are not reserved.<br>- A Brick or Quartz block sits behind each WallSkin.<br>- Each `Skin_*` encloses its furniture cells within +0.15.<br>- No decor meets a Murder Mystery floor-cell box | Plant `C124_Probe` (1 × 1 × 1) in the Decor at the first Murder Mystery floor cell, y 2: fails. Plant a Backdrop-class probe inside the Bed Wars keep-out box: fails. Remove both |
| Inert | Bed Wars (2 teams) and Murder Mystery:<br>- 12 rays per arena, aimed with the game's params from 20 studs at sampled decor parts (the Bed Wars sample includes a `Home` top box and a `Diag` box), hit no Decor part.<br>- `GetPartBoundsInBox` on a decor part returns no Decor part.<br>- In Bed Wars, a Wool block placed through `VoxelService.Request` on a flower cell succeeds, its box contains the flower's, and the flower is unchanged after the block breaks | One sampled part set CanQuery true: the ray finds it |
| PathSame | Path A is computed on the dressed Murder Mystery (Playing) with BotNav's agent settings, from floor cell (−12,0,−12) to (12,0,12). The command then stops that match, starts a bare Murder Mystery (`_SetMaxDressed(0)`, 2 idle bots, `player=false`), computes path B in its frame, stops it and restores the setting. A and B both give Success, the same waypoint count and frame-relative positions within 0.5 | Before the stop, a solid 3 × 9 × 3 `C124_Door` in the first doorway A crosses gives a path A′ that differs from B. Remove it |
| BedOut | Bed Wars, 2 teams: a bot breaks the other team's bed through the real path (as C09). Within 1 s that team's `Banner_*_Cloth` parts are Transparency 1, its `Lantern_Post_A_Pane` is SmoothPlastic #3A3A44, `BedOut_<Team>` is true, and the other team is unchanged | `_SetReact(false)`, then the first bed breaks: no change |
| Budget | Pure `Admit` cases on synthetic info (`BUDGET_INFO`: Core 58, Extra 40, H 100, ceiling 5,000; revision 1's 2-team figures, kept because the cases test the rule, not a set):<br>- live 4,000 → Full<br>- live 4,803 → Core<br>- live 4,842 → Core (the boundary, ≤)<br>- live 4,803 with CoreFallback false → none<br>- live 4,820 with reclaimable 40 → Full, needing 18<br>- Training at count 4 → none:count from Dress<br>Real starts: `_SetCeiling(0)` → none:budget; `_SetMaxDressed(0)` → none:count; after restoring, the tier matches Admit | live 4,843 must give none: "Core" there fails the mark |
| Shed | Bed Wars 2 teams, dressed Full. `_SetCeiling(liveParts − 1)`: within 1 s, `DecorShed` starts with "AlwaysExtra" (now 4 parts), no Core group is shed, and liveParts ≤ ceiling. Then `_SetCeiling(0)`: every group is shed, the Decor holds 0 BaseParts, and liveParts equals a fresh count. Restore | First, `_SetShed(false)` with `_SetCeiling(liveParts − 1)`: nothing is shed in 1 s, so the mark's assertion fails. Restore `_SetShed(nil)` |
| Close | After `H("reset")` and every C124 arena closed (≤ EndScreenTime + 2 s): no `Decor` under `Workspace.Arenas`; `Report().dressed` empty; liveParts equals a fresh count; each ServerStorage set keeps the part count and hash it had at t124Begin | A stray Model named `Decor` planted under `Workspace.Arenas`: fails. Destroy it |

Measured and reported, not asserted:
- base0, and parts per character (on the 6-bot Bed Wars start);
- dress cost (ms) and live parts for each start;
- isles per set;
- client `GraphicsTexture` (≤ 160 MB), `Stats.FrameTime` and `Stats.SceneTriangleCount` (read in a pcall; "unreadable" if absent);
- DecorTris against R.stats.

Polish off (C114, in its switch-off session if Aiden allows the Theme flip): a harness Bed Wars start shows no `Decor`, and `Config.Meta.ArenaDecor` is nil. Without that session, the proof is the code review.

Regression with decor present:
- BotHarness C07, C08, C09, C10 (≥ 20 placements in 240 s), C12, C13-C15 and C19;
- MetaHarness C34 and **C38** (it must still count only map blocks: isles carry no `Block` attribute);
- TrainingHarness C69 and C72;
- the town suite C115-C123;
- optionally AudioHarness C104-C113.

## Script Modifications (replaces section "Script Modifications"; changes against the current mirror)
| Script | CURRENTLY | CHANGE | READS | EDGE CASES / INTERACTION |
|---|---|---|---|---|
| SSS/Server/Services/ArenaDecor | Revision 1: `inspectModels` checks part flags and class rules; `Report().sets` has no isle field | Item 7 (section 3a) as `isleIssue(model, class, add)`, called in `inspectModels` after `partIssue` for KitArt `BlockIsle`; `Report().sets[mode].isles`; new `require(Shared.Blocks)`; header line for item 7 | Meta.ArenaDecor.BlockIsle, Meta.Textures, Shared.Blocks, `ReplicatedStorage.Assets.BlockFaces` (FindFirstChild) | At most one issue per part. Textures are checked only on isle parts. `KeyOf` of an isle is "BlockIsle". `isBoxStandIn` is untouched, because isles carry no StandInFor. A missing BlockFaces template fails the TopFace rule closed (one issue per box) |
| SH/MetaConfig | `Meta.ArenaDecor` (revision 1) | `BlockIsle` row inserted after the `Footprints` line (section Config) | – | Polish off: absent. Slice 7 edits the same file; re-read before each exact-string edit |
| VoxelTest/ArenaHarness | CONTROLS a-e; Sets evidence without isles; Inert samples any decor | Control (b) picks `KeyOf == "Pillar_Stone"`; new controls (f) and (g); `ISLES_EXPECTED` and the isle line in the Sets evidence; Bed Wars Inert samples include a Home top box and a Diag box | ArenaDecor.Report, ArenaDecor.ValidateSet | ArenaMarks stays 9 |
| SSS/Server/Main.server, Services/MatchService, VoxelTest/MetaHarness, VoxelTest/TrainingHarness | Revision 1 (done in Track A) | Unchanged | – | TrainingHarness `out.decor` now reports 59 parts (was 40), in report text only |
| Unchanged | VoxelService, Blocks, BlockCube, Kit, BotNav, Brains/*, Modes/*, CombatService, BowService, Interact, AudioBlocks, MatchCamera, HubLighting, HubWorldFx, HubDress, TrainingService | – | – | Rays, overlaps and footstep rays skip non-queryable parts. Interact and AudioBlocks read the `Block` attribute, which isles never carry |

World and tools:
- `make_world_kit.py`: batch 21 out, sheet 5 at 512 px, batch 22 UVs, stills and two contact sheets (designer).
- `make_town_art.py --arenas`: isles, merge, Seat and Reach (world-builder).
- `art/world/arena-isle-shapes.json`: new (world-builder).
- `world/90_arena_art_lib.luau`: `R.blockIsle`, `R.verify` item 7 and Seat, `R.stats` isles, `R.tileProof` (world-builder).
- `world/91..97`: regenerated (world-builder).
- `world/49_file_worldkit.luau`: atlas-5 rows for the 8 batch-22 pieces after upload (Game Master).

## Config (Balance): REVISION 2 rows (adds to section "Config (Balance)"; every revision-1 row stands)
Insert after the line `Footprints = { Shrine_Ring = { Kind = "Octagon", Half = 2.1, Chamfer = 1.25 } },` inside `Meta.ArenaDecor`:
```lua
			-- REVISION 2: block isles (architecture-arenas.md sections 1a and 3a). Readers: Services.ArenaDecor (ValidateSet item 7),
			-- VoxelTest.ArenaHarness. Isles are built in Edit by world/90_arena_art_lib.luau; nothing reads these at match time.
			BlockIsle = {
				KitArt = "BlockIsle", Look = "Variant", TileParity = "odd", GridSlack = 0.001, ColorSlack = 1 / 255,
				Blocks = { Grass = true, Dirt = true, Stone = true, Snow = true, Sand = true, Gravel = true },
				Roles = { top = true, under = true, core = true }, TopRole = "top", PartPrefix = "Isle_",
				BlockAttribute = "IsleBlock", RoleAttribute = "IsleRole", IdAttribute = "IsleId",
				ShapeAttribute = "IsleShape", ThemeAttribute = "IsleTheme",
				Classes = { Backdrop = true, Underside = true },
			},
```

| Key | Type | Default | Read by | Why |
|---|---|---|---|---|
| BlockIsle.KitArt | string | "BlockIsle" | ArenaDecor, lib, harness | Marks a block-isle model |
| BlockIsle.Look | string | "Variant" | ArenaDecor, lib | The SetBlock look. "Textured" only if B0 fails |
| BlockIsle.TileParity | string | "odd" | ArenaDecor, lib, generator | Odd extents match single blocks under every tile origin |
| BlockIsle.GridSlack / ColorSlack | number | 0.001 / 1/255 | ArenaDecor | Grid and colour tolerances |
| BlockIsle.Blocks / Roles / TopRole / Classes | sets, string | above | ArenaDecor | What an isle may be made of, and where it may stand |
| BlockIsle.*Attribute, PartPrefix | string | above | ArenaDecor, lib, harness | Names, never `Block` or `Key` |

Content tables:
- `art/world/arena-isle-shapes.json`: shapes, themes, seat and reach rows (authoring only).
- The 7 placement JSONs gain `isles` and `on`.
- `Meta.Textures.StudsPerTile` (3) and `GrassTopOverlay` are existing rows, now also read by ArenaDecor.

## Progression Arc (replaces section "Progression Arc")
- **Bed Wars:** bare islands → a block home isle in team colours behind each base, shrines around every pad, and tree isles on the diagonals. A broken bed shows on the map.
- **Sky Wars:** a random ring in a void → a ring among block isles crowned by ruined arches.
- **Duels:** a walled slab → a duelling floor between turrets on block isles, with stands and a stepped stone underside.
- **TNT Run:** layers in a void → a ring of sand-and-gravel quarry isles.
- **Spleef:** a snow box → snow isles with snowy pines.
- **Murder Mystery:** brick and quartz boxes → a furnished manor under turrets.
- **Training:** an island and a void isle → a block practice yard across the gap.

None of this changes a rule. The escalation is setting and readability, built from the world's own blocks.

## Build Order (replaces section "Build Order"; from here)
Status: Track A ran on stand-ins (C124 9/9; commit ac97be0c, whose mirror-gate fails on one Selene finding with review running). Aiden's Gate M answer is this revision.

**Track A′ (Studio; no wait on Aiden):**
1. **world-builder, B0 tile proof** (Edit, under the DevPlayLock):
   - Load 90, run `R.tileProof()` and `screen_capture` the folder from (12,238,188) and from straight above.
   - Record the template, variant and gravity values, then run `R.tileProofClear()` and confirm the folder is gone.
   - Pass: on the merged and the single sides, every tile edge falls on the same cell lines.
   - Fail: stop and report to the Game Master. The fix is `Look = "Textured"` in MetaConfig and the lib before step 2, with no change to counts.
   - If GrassTop's StudsPerTile is not 3, stop: a BlockFaces change touches every Grass block in every match and is not this slice's to make.
2. **world-builder:**
   - Write the shapes file and the 7 placement JSONs (section 4).
   - Extend the generator and the lib (section 6) and regenerate 91-97.
   - Run 90 → 91..97 in Edit. `R.verify` must return ISSUES [] for every set.
   - Report `R.stats`:
     - parts as built 142 / 116 / 70 / 94 / 102 / 90 / 59 (real 156 / 116 / 70 / 94 / 86 / 90 / 59; Bed Wars −14 for the drip panes and Spleef +16 for the pine stand-ins);
     - isles 8 / 16 / 7 / 14 / 14 / 0 / 7.
3. **luau-scripter** (in parallel with step 2; they share the DevPlayLock and touch different instances): the MetaConfig `BlockIsle` row, ArenaDecor item 7 and `Report().sets.isles`, then the ArenaHarness changes (Script Modifications).
4. **luau-reviewer** (with Foreman findings, the open Selene finding first) → fixes until PASS. Then the Game Master runs the mirror and `foreman.mjs mirror-gate`, which must PASS.
5. **roblox-playtester:** structure, with isles counted from section 7's Sets row.
6. **Game Master in play:**
   - C124 (ArenaMarks 9) and the regression list.
   - **computer-player** runs the walkthrough.
   - The Game Master takes the 7 in-Studio stills `art/world/arena-play-<mode>.jpg` from section 5's main cameras, the same way as the revision-1 in-play stills.
7. **Game Master:** save in Studio (computer use, foreground checked, never Publish), commit and push. Track A′ is done, and the new Gate M ask goes out with the stills.

**Track B′ (art; in parallel from now):**

8. **experience-designer:** retire batch 21, repaint sheet 5, regenerate batch 22's UVs, and produce the 7 Blender stills and 2 contact sheets (section 5).
9. **Gate M (Aiden):** the in-Studio stills, the Blender stills and both contact sheets.
10. **Game Master after the yes:**
    - Upload `world_atlas_5.png`, record it and freeze CELLS5.
    - Rerun make_world_kit.py (atlas-5 rows in world/49).
    - Import 3D of **batch-22.fbx only** (Import Queue, Studio Default: Stud, factor 1, Merge Meshes off, No Rig), by computer use once Aiden hands that step over.
    - File through a world/49 subset. Verify MeshIds, names, the Neon drip pane, pivots and CollisionFidelity Box.
11. **world-builder:** rerun 91-97, with real pieces replacing stand-ins and the isles unchanged. R.verify must give [], and standIns 0.
12. **Delta:** a short luau-reviewer pass over the regenerated chunks, then C124 again (all 9 marks) and the 7 in-play stills. Save, commit, push. Then Aiden's look in play.

If Aiden's Gate M answer moves a row or changes a shape, only the JSON changes and 91-97 rerun. No code changes.

## Part Budget (replaces section "Part Budget")
| Area | Before (measured or derived) | Decor added (revision 2) | After | Cap |
|---|---|---|---|---|
| Workspace.Map in play | 1,828 (C34) | 0 | 1,828 | 3,500 |
| Base0: Map + hub actors, hub bots, one player | ≈ 2,300 (C72 2,194, rounded up) | 0 | + ≈ 16 per extra character | – |
| BedWars arena, 2 / 4 teams | 1,559 / 2,333 | 96 / 156 | 1,655 / 2,489 | 160 a set |
| SkyWars arena, 4 / 8 players | 853 / 1,273 | 116 | 969 / 1,389 | 160 |
| Duels | 1,182 | 70 | 1,252 | 160 |
| TNTRun | 2,499 | 94 | 2,593 | 160 |
| Spleef | 1,234 | 86 | 1,320 | 160 |
| MurderMystery | 1,883 | 90 | 1,973 | 160 |
| Training | 576 + dummies ≈ 80 + ≤ 500 placed | 59 | 635 + dummies + placed | 160 |
| Live Workspace | base(n) + arenas | admitted ≤ ceiling, shed above it | decor never holds it above 5,000; bare arenas can (T13) | 5,000 |
| ServerStorage.ArenaDecor (not in Workspace) | 496 as built (revision 1) | 671 real (268 of them isle boxes); 673 as built on stand-ins | 671 | – |
| ServerStorage.WorldKit | 240 models | + 8 pieces (9 meshes) after Gate M | 248 | – |

Triangles per full set (batch-22 modelled counts; block boxes at 12, TopFaces at 2):

| Set | Triangles |
|---|---|
| Bed Wars, 4 teams | 24,056 |
| Sky Wars | 17,728 |
| Duels | 14,634 |
| TNT Run | 6,400 |
| Spleef | 10,456 |
| Murder Mystery | 22,862 |
| Training | 7,332 |

All sets are under 60,000. The heaviest decor that can coexist under the ceiling is about 32,392 triangles (Sky Wars + two Training sets).

Texture memory: +1.4 MB for a 512 px sheet 5, about 100 → 101.4 of 160 MB before Slice 7's gear sheet. Block isles use the existing VW_* variants and GrassTop, so they add nothing.

## PLAY-TEST WALKTHROUGH (replaces section "PLAY-TEST WALKTHROUGH")
Goal: play all 6 modes and Training with decor present and bots running, and prove each of the following:
- the decor, block isles included, is dressed by mode, team count and budget;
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
- `Workspace.Arenas.Arena<n>_BedWars`, `_SkyWars`, `_TNTRun`, `_Spleef`: void below. Dying there is expected. The block isles are not solid: never path to one.
- `_Duels` and `_MurderMystery`: being killed is expected.
- Training: the void edge to the east (falling is expected).
- `Workspace.Map`: none.

Steps:
0. In Edit, before play, the Game Master reads (read-only) `workspace.StreamingEnabled`, `StreamingTargetRadius`, `StreamingMinRadius`, `StreamOutBehavior` and `workspace.Gravity`, and records them in the report.
1. `start_stop_play is_start: true`, then `H("t124Begin")`.
   - Spawn at `Workspace.Map.SpawnPad.SpawnLocation`.
   - Expect: 0 `[ArenaDecor]` warnings; 7 sets ok in `H("t124Report")` with isles per set as the Sets mark lists; base0 and the stand-in counts reported; ArenaMarks 1 (Sets).
2. `H("t124Start", {mode="BedWars", bots=6, brains="auto", seed=7})`.
   - Expect `Workspace.Arenas.Arena0_BedWars.Decor`, with DecorTier equal to Admit's answer and the 4-team groups.
   - Walk to your team's Iron pad (from `H("report")`) and stand on the ring for 3 s: your Iron rises.
   - Face outward and `screen_capture`: your block home isle with its banners, lantern and tree, and the drips under the pads.
   - Read GraphicsTexture (≤ 160) and parts per character. Then `H("stop")`.
3. `H("t124Start", {mode="BedWars", bots=1, brains="idle"})`, then `H("t124Inert")`, `H("t124BedOut")`, `H("t124Shed")` and `H("stop")`.
   - Then Bed Wars with `bots=0` and with `bots=4` (1 and 3 teams), each followed by `H("stop")` once its Dressed line returns.
4. `H("t124Start", {mode="SkyWars", bots=3, brains="auto"})`.
   - Wait 6 s, walk to your island's edge and capture the ruined-arch block isles. Let the bots loot for 20 s.
   - Then the worst competitive pair: `H("t124Start", {mode="Duels", bots=2, brains="idle", player=false, allowOthers=true})`. Expect `Arena1_Duels.Decor` with Admit's tier.
   - Turn toward +X (slot 1) and read GraphicsTexture, FrameTime and SceneTriangleCount.
   - `H("reset")` closes both.
5. `H("t124Start", {mode="Duels", bots=1, brains="auto"})`. Capture along the floor toward the far turret on its isle, then fight for up to 30 s. `H("stop")` if it has not ended.
6. `H("t124Start", {mode="TNTRun", bots=3, brains="auto"})`, run for 20 s, then `H("stop")`. Then `H("t124Start", {mode="Spleef", bots=3, brains="auto"})`, play for 20 s, then `H("stop")`.
7. `H("t124Start", {mode="MurderMystery", bots=4, brains="auto"})`.
   - Walk from the north-west room over the runner, through a doorway into the centre room, and capture a painted wall.
   - `H("t124Inert")`, then `H("t124PathSame")`. That command stops this match, runs the bare comparison and stops that one too.
8. Navigate to `Workspace.Map.TrainingYard.TrainingGate.GatePromptAnchor` (read its Position on the Server) and press E.
   - Expect a Training arena with its Decor.
   - Capture toward the dummies, with the block yard isle behind them. Press L.
9. `H("reset")`, then `H("t124Budget")`.
10. `H("reset")`, then `H("t124Close")` (it waits ≤ EndScreenTime + 2 s).
11. The Game Master runs the regression list (section 7), C38 included.
12. Read the proof (ArenaMarks = 9). `H("t124End")`, then `H("check", {id="C124"})`. Stop play (`is_start: false`) and confirm `get_studio_state` = Edit.

Abort if:
- the boot log shows `[ArenaDecor] … refused` (an item-7 isle issue included), a missing store, or `[Main] ArenaDecor failed`;
- any start returns `ok: false` or `busy:` where none was expected, or `[Match] failed to build` appears;
- `[ArenaDecor] dress failed` appears;
- a start without overrides shows a tier different from Admit's answer;
- a decor part (isle box included) is hit by a game raycast;
- the view does not render (RenderStepped 0; the display has slept). Report it: every C124 mark is server-side and still reads.

## Risk Areas (replaces section "Risk Areas")
- **[MEDIUM] Bare arenas already pass 5,000** with two heavy maps, or with one 4-team Bed Wars after about 270 placed blocks (T13 family; BedWars.luau:256-266 has no placement cap). Decor admits under the ceiling and sheds above it. T13 stays open for the phone test (V9).
- **[MEDIUM] Merged boxes might not tile like single blocks.** Odd extents put tile edges on cell lines under every origin a 3-stud block allows, and B0 proves it in Studio before any rebuild. Fallback: Look "Textured", with the same parts and a flatter look.
- **[MEDIUM] Block isles look exactly like footing but are not solid.** Reach (section 1a) keeps every Backdrop isle beyond the longest sprint-jump-and-fall from where a player can stand. Duels' Slab is under a walled, no-build floor. The generator refuses a breach. Nothing at runtime needs it.
- **[MEDIUM] Art drift.** A later change to GrassTop's Texture makes item 7e refuse the set at boot (one warning) until 91-97 rerun. VW_ variants are referenced by name, so a retextured variant reaches the isles by itself.
- **[MEDIUM] Bed Wars sits at 156 of 160.** Any added row must take one out. Its far isles, five rocks and two roots were dropped to fit.
- **[MEDIUM] Decor visibly sheds in busy or long matches.** Extra groups go before Core. `DecorShed` and `Report().shedTotal` record it, and the Gate H look judges it.
- **[MEDIUM] Pathfinding and non-colliding parts.** PathSame proves the paths are unchanged, and C13-C15 rerun with decor present.
- **[MEDIUM] Phones.** Up to about 32k decor triangles in one client's stream (derived) and +1.4 MB of textures. No real phone has run it (V9, ask 13).
- **[MEDIUM] Stand-ins look rough until Gate M.** Only batch-22 pieces stand in now; the isles are final. C124 reports the stand-ins, and Gate C needs 0.
- **[LOW] Weld rounding on the bevelled rings** (T64, T66). Mitigations: support loops, the weld simulation, and a still of one imported ring.
- **[LOW] Training's island shows its flat block bottom**, as before Slice 6. The modelled underside is removed rather than rebuilt in blocks, because the build volume reaches under it. The roots still hang.
- **[LOW] Murder Mystery's turrets and trees stand on nothing at y −3.** They are hidden by the 12-stud walls from every reachable eye point. If a spectator camera can rise above 12, the look in play shows it; the fix is rows (an IsleM under each).
- **[LOW] The town's HubIsland still hangs a modelled Island_Underside and six Cliff_Hanging pieces under its block top** (town-placement.json:2298-2606). Aiden's "the island as the modelled asset doesn't work" may reach it too. This is not this slice's; the Game Master may ask him at the next look.
- **[LOW] A player who bridges under a Bed Wars island can stand partly inside a 2.8-wide drip or roots piece.** The pieces hang inside their own column, and C124 reports every Underside piece inside the build volume.
- **[LOW] Thin inlays 0.02 over block faces may shimmer at a distance.** The lift is one JSON value.
- **[LOW] Placed blocks hide flowers and rings.** By design.
- **[LOW, existing] MatchService.Start keeps going after a Close during Build** (MatchService.luau:696-710). Dress refuses with `state`. `Fix: luau-scripter — re-check State after the Build pcall` (outside this slice).
- **[LOW] Counter drift.** Shed, Budget and Close compare `liveParts` with a fresh count.
- **[LOW] Files shared with Slice 7** (MetaConfig, MetaHarness). Separate anchors; read before writing.
- **[LOW] ServerStorage grows by 671 parts in the place file** (was 494). They are server-only and never replicated.
- **Rollback:**
  - Polish off gives today's matches.
  - Destroying `ServerStorage.ArenaDecor` leaves every match undressed (one warning).
  - `git revert` the code.
  - Revision 1's sets rebuild from the JSONs at commit ac97be0c.
  - batch-21.fbx stays in `_archive`.
  - The saved Workspace.Map is never edited. B0's `Workspace.IsleTileProof` is destroyed in the same step that made it.

## Mobile Checklist (replaces section "Mobile Checklist")
- [x] Every action has a touch path: no new input; the gate and HUD are unchanged.
- [x] UI is Scale-based with 44 px targets: no UI change.
- [x] Decor never holds the live count above 5,000: admission plus shed, ≤ 160 parts a set (Bed Wars 156).
- [x] Decor triangles coexisting ≤ about 32k (was 57k planned), +1.4 MB of textures.
- [ ] The place's 5,000 budget under load: bare arenas can still pass it (T13, open, not this slice's). Phone frame time is unmeasured (V9).

## WAITING ON AIDEN (replaces section "WAITING ON AIDEN")
Revision 1's Gate M entry is answered by Aiden's 2026-11-07 message ("what to change"). The first entry below replaces it.
- { "gate": "studio_ui", "ask": "Gate M, revision 2, before any upload or import: look at the in-Studio stills art/world/arena-play-bedwars.jpg, -skywars, -duels, -tntrun, -spleef, -murdermystery and -training (the islands are now built from the game's own blocks exactly as they will ship; the generator rings, drips, ruined arch, snowy pine and manor pieces are still stand-ins there), then the redrawn Blender stills art/world/arena-look-<mode>.png with the real pieces on the block isles, arena-pieces-contact.png and arena-isles-contact.png, and say yes or what to change; your yes also covers uploading the repainted 512 px world_atlas_5.png and the Import 3D of batch-22.fbx (batch 21's modelled isles are dropped), by computer use once you hand that step over", "since": "2026-11-07" }
- { "gate": "studio_ui", "ask": "Arena look in play: in Studio (Polish on), play each mode and Training and say yes or what to move: the block home isles and generator shrines in Bed Wars, the ruins, the duel turrets and stands, the quarry, the snow isles, the manor rooms and the practice yard; if Gate H is still open, answer both together", "since": "2026-11-07" }
- { "gate": "studio_ui", "ask": "Allow one Theme flip session so C114 can prove that with Polish off no match is dressed (today that proof is the code review only), or accept the review proof", "since": "2026-11-07" }

ARCHITECTURE COMPLETE
