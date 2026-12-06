# VOXELWARS HUB V3 TOWN — Architecture Document
Cycle: voxelwars polish round, slice 5 phase three (hub v3: the town) | Studio: not provided to me (place "VoxelWars", placeId 102398406188704); I made no Studio calls | Report path: T-Interactive/games/voxelwars/reports/v1/roblox-architect-hub-v3.md
Architecture: T-Interactive/games/voxelwars/architecture.md (game) + T-Interactive/games/voxelwars/architecture-hub.md (hub and meta; its World Layout, lines ~523-717, is superseded here once the town is applied) + the approved plan C:\Users\aiden\.claude\plans\start-the-world-cryptic-firefly.md | Task: TYPE B — redesign the hub's world layout as a town twice as wide with six walk-in buildings, exact enough for a world-builder greybox and a scripter move of every working part
Task type: B | Genre: Hypixel-style voxel minigame network (Aiden's choice)
HOOK: Six voxel minigames that always start (honest [BOT]s fill the empty seats), and every match pays Gold and XP into a sunlit, river-ringed island town where you walk into the Forge, the Vault and the Classes hall to spend it, then fight for a statue in the Hall of Fame across the bridge.
ORIGINALITY CHECK: PASS
Originality source: online (apis.roblox.com omni-search "minigames hub town", 2026-11-06). This verdict covers the town layout only. The game-level verdict stays RISK against Easy.gg BedWars, carried from architecture-hub.md (2026-10-29), and is Aiden's to keep.
CONTENT LABEL TARGET: Minimal
KITS USED: none
PART BUDGET: 3500 (hard limit 5000; actual before this cycle 1411)

## Read this first: decisions I made, with reasons
This document is a companion to architecture-hub.md. Everything in that document that is not named here still stands: meta systems, remotes, profile, UI and monetization. Grid: 1 stud. y is world height. GrassTop's top is y 201.0, every walkable overlay's top is y 201.5, and every bot waypoint stands at y 202.

1. **The town art goes in a new root, `ServerStorage.MapTown`, not `MapV2`.** MapTown follows MapV2's rules exactly. MapV2 stays as the slice 5 hub.
   - The layout step is all-or-nothing. If any check fails at boot, HubDress logs one warning and dresses today's slice 5 hub from MapV2, with nothing moved.
   - Why: building town art into MapV2 would destroy the art Aiden passed at Gate B. A layout that half-applies over slice 5 positions would also be broken: the town spawn (z 76) lies outside today's island (edge z 72.5).
   - One replicated fact tells everyone which hub is live: the attribute `Workspace.Map.TownLayout = true`, written only by HubDress.
2. **All 17 old kept floors are dropped (`Drops`).** The town's floors are all new art, so no old slab is left coplanar with new paving (that would z-fight).
3. **Walk times are longer than the plan's estimate.** At the approved sizes (three 50-long buildings per side, the spawn terrace in the south row, the portal at the north end), spawn to portal is 138 studs, 8.6 s at 16 studs/s, not 5 s. The farthest door (Library or Shop) is 9.9 s. The HUD PLAY button still opens the ModePicker from anywhere. Gate L judges this.
4. **The bridges are flat. The arch is in the parapet sides, not the deck.** A hub bot only takes a straight walk with no solid inside a box from 0.5 to 6 studs over its floor (HubWalks StepHeight 0.5). So a deck must top out below 202.0: it sits at 201.9, 0.4 above the paving. A humped deck would cut the bots off from the north band and the lookout.
5. **The river has stone kerbs along both banks**, 1 stud wide with their top at 202.1, which is 0.6 above the paving. They are solids, so no bot walk can cross water. A player can still step over a kerb and wade (bed 201.1, water surface 201.8). Climbing out from the bed is a 1.0-stud step and may need a jump; that is a LOW risk.
6. **The Classes hall is 64 long, not 50.** Eight bays at a 6-stud pitch span 42 studs. For the end-bay prompts to be 11 studs from the end walls (no prompt usable through a wall), the hall needs 42 + 2 × 11 = 64.
7. **Doors are 12 wide × 14 tall (the Forge's is 16 wide). Ceilings are 20 high (underside y 221.5, beams to 220.5). Indoors the zoom is capped at 12.** At the camera's 80-degree pitch limit the camera then peaks at about y 218.1, inside the room.
8. **Floor materials:** Wood for the Shop, Locker, Library and Classes hall, as the plan says. Slate for the Forge and Vault, because stone footsteps suit a smithy and a strongroom. This is a one-row change if Aiden prefers wood.
9. **No bot waypoints on the spawn terrace.** Players walk its stairs on invisible ramps. HubWalks tests flat walk boxes and cannot climb them.
10. **ArenaPortal joins the dressed zones.** Its purple arch is dressed away; PortalFace and PromptAnchor are kept and moved.
11. **A rock outcrop fills the north-east corner** (x 122..160, z -145..-101, solid, 7 high). Without it a player could stand east of the yard fence inside the Training gate's 16-stud prompt range.

## Core Concept
Today's hub is one 160 × 144 island with open stalls. It becomes a 320 × 290 island town:
- a shallow river ring around a 236 × 204 town;
- a paved plaza framed by six walk-in buildings that keep today's sides (west: Locker, Classes, Index; east: Chests, Upgrades, Shop);
- the spawn on a 6-stud terrace at the south;
- the portal gate on a dais at the north end;
- the open-air pieces across the river: Garden, Hall of Fame, Training yard and Lookout.

From the spawn the player sees, without reading anything: the stairs down, three statue pairs lining the lane, the fountain, the portal with PLAY above it, and three buildings down each side with a word over each door.

## Originality Check
| Similar game | Its loop | Ours differs: loop | Ours differs: metadata | Ours differs: place structure |
|---|---|---|---|---|
| [PART 2] BedWars, Easy.gg (place 6872265039; 19,872 playing at the 2026-10-29 check) | Bed defence and kits from one lobby | Weak (carried game-level RISK) | Unchanged by this document: our own title, words and icons | One lobby island with open stations. Ours: a river-ringed rectangular town, six walk-in rooms with keepers at counters, a spawn terrace with grand stairs, the portal on a dais at the far end, a Hall of Fame across a bridge |
| Epic Minigames (universe 110181652; 1,215 playing, 2,274,690 upvotes) | Rounds rotate automatically from a waiting lobby | Different: player-chosen queues | Different title | A waiting lobby with no stations (from the search hit; not inspected) |
| RB Battles Minigames! (universe 1739980248; 224 playing, 175,493 upvotes) | Rotating battles | Different | Different | Not inspected beyond the search hit |
| Tower Minigames (universe 8191858693; 181 playing) | Tower-themed minigames | Different | Different | Not inspected |
| Minecraft server plaza hubs (Aiden's reference pictures; not Roblox games) | n/a | n/a | n/a | A square framed by tall buildings is a genre convention. Ours adds the river ring, bridges, terrace, outer band and real interiors, with our own names |

Verdict: PASS for the layout. No listed hub combines a river ring, walk-in station interiors and a terrace-to-portal axis. The square framed by buildings comes from Aiden's own references and is a convention, not one game's place file.

Sources: [Roblox omni-search "minigames hub town"](https://apis.roblox.com/search-api/omni-search?searchQuery=minigames%20hub%20town&sessionId=1&pageType=all); BedWars numbers carried from architecture-hub.md.

## Content Label
Unchanged: the target is Minimal (it may end at Mild for PvP, gate id 1). The town adds no descriptor:
- no Seat (benches are decoration);
- no free text, no new remote, no paid item;
- signs are fixed words.

## Kit Composition
Base: none. No petsim tree fits; `kits/README.md` is unchanged.
- **Hazards avoided:** this document adds no ProcessReceipt, chat, permissions or audio.
- **Kit pieces:** the WorldKit (73 models) is reused where it fits. The greybox uses the real kit `ModeStatue_*`, `Forge_Hearth`, `Anvil`, `Word_*` and `Barrel`. Everything else is plain parts.

## 1. World layout

### Map (schematic; the numbers are the truth)
```
z-145 +================================ EdgeWall_N z -145.5 =================================+
      | GARDEN x-156..-56        | HALL OF FAME x-40..40          | YARD x80..120 |NE OUTCROP |
      | pond x-114..-86 z-132..-116 | boards z-134 face +Z        | gate(115,-123)|x122..160  |
z-101 |~~~~~~~ river N ~~~~~~[NW bridge x-54..-42]~~~~~~~~~~~~[NE bridge x42..54]~~~~~~~~~~~~~|
z -87 |~ |-------------------- north promenade z-87..-80 -------------------------------|  ~|
z -80 |~ |b| LIBRARY x-104..-60 | . |  DAIS x-20..20 z-80..-58, gate z-74   | . | SHOP x60..104 |b| ~|
      |~ |a| door z-55  >      | f |  PromptAnchor (0,204.5,-66), PLAY     | f | <  door z-55  |a| ~|
z -30 |~ |c|  alley z-30..-20  | r |    Spleef(-28,-22)   MM(28,-22)       | r | alley -30..-13|c| ~|
z -20 |~ |k| CLASSES HALL      | o |       FOUNTAIN (0,-4) 20x20           | o | FORGE z-13..37|k| ~|
      |~ | | x-104..-60 z-20..44| n |   Duels(-28,4)       TNTRun(28,4)    | n |courtyard x44..60| ~|
      |~ |l| door z 12  >      | t |                                       | t | <  door z12   |l| ~|
z  44 |~ |a|  alley z44..54    |   |   BedWars(-28,30)    SkyWars(28,30)   |   | alley 37..54  |a| ~|
z  54 |~ |n| LOCKER z54..104   |   |  GRAND STAIRS x-20..20 z50..62        |   | VAULT z54..104|n| ~|
      |~ |e| door z79   >      |   |  TERRACE x-30..30 z62..104 top 207.5  |   | <  door z79   |e| ~|
      |~ | |                   |   |  SPAWN (0,207.5,76) faces -Z          |   |               | | ~|
z 104 |~ |-------------------- south promenade z104..117 ------------------------------|  ~|
z 117 |~~~~~~~~~~~~~~~~ river S ~~~~~~~~~~~~~~[S bridge x-6..6]~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~|
z 131 |                                LOOKOUT x-24..24 z131..144                              |
z 145 +================================ EdgeWall_S z 145.5 ==================================+
     x-160  outer band | river W x-132..-118 | back lane x-118..-104 | buildings | plaza x-60..60 (mirrored east)
```

### Island, floor and edge walls (HubIsland)
| Item | Value |
|---|---|
| Outline | Rectangle x -160..160, z -145..145 (320 × 290). The rim and underside are cliff art, non-colliding |
| `HubIsland.GrassTop` | CFrame (0, 200, 0), Size (320, 2, 290), top 201.0. Keep = true as today; its GrassTopTexture child scales with it |
| `EdgeWall_N` | CFrame (0, 221, -145.5), Size (322, 40, 1) |
| `EdgeWall_S` | CFrame (0, 221, 145.5), Size (322, 40, 1) |
| `EdgeWall_E` | CFrame (160.5, 221, 0), Size (1, 40, 292) |
| `EdgeWall_W` | CFrame (-160.5, 221, 0), Size (1, 40, 292) |
| Kill plane | y 140, unchanged (LobbyOrigin 200 − KillDepth 60) |
| Chest Vault scene | Client clone at (0, 5000, 0), unchanged |
| Arenas | (900·slot, 100, 1500), unchanged. The nearest is more than 1,200 studs from the rim |

### River ring and bridges (Walkways; the north bridges are Spine)
| Item | Bounds (studs) | y | Notes |
|---|---|---|---|
| Channel | Outer rectangle x ±132, z -101..131; inner rectangle x ±118, z -87..117; 14 wide | | The bed is GrassTop |
| `RiverBed_N/S/W/E` | N x -131..131, z -100..-88; S z 118..130; W x -131..-119, z -88..118; E mirrored | 201.0..201.1 | CanCollide, #6B6F5A, Material Sand (footsteps change) |
| `River_N/S/W/E` water | Same footprints as the bed | 201.1..201.8 (surface 0.8 over the grass) | CanCollide, CanQuery and CanTouch false; Transparency 0.4; #3E8FC9 |
| Inner kerb ring | 1 wide inside the channel: N z -88..-87, S z 117..118, W x -119..-118, E x 118..119 | 201.0..202.1 | Solid, #7D7D86. Gaps at the bridges |
| Outer kerb ring | N z -101..-100, S z 130..131, W x -132..-131, E x 131..132 | 201.0..202.1 | Solid. Gaps at the bridges |
| Kerb gaps | North kerbs x -55..-41 and 41..55; south kerbs x -7..7 | | The parapets close them |
| `Bridge_NW` | Deck x -54..-42 (12 clear), z -104..-84 | Deck 201.4..201.9 | Parapets x -55..-54 and -42..-41, y 201.5..204.5 |
| `Bridge_NE` | Deck x 42..54, z -104..-84 | 201.4..201.9 | Parapets x 41..42 and 54..55 |
| `Bridge_S` | Deck x -6..6, z 114..134 | 201.4..201.9 | Parapets x -7..-6 and 6..7 |
| E/W reaches | No bridge, as the plan says | | Wadeable |

### Spawn terrace (SpawnPad)
| Item | Value |
|---|---|
| `Terrace_Core` (solid) | x -30..30, z 62..104, y 201.0..206.5; Size (60, 5.5, 42) at (0, 203.75, 83); #8F8A80 |
| `Terrace_Top` (solid) | Size (60, 1, 42) at (0, 207.0, 83), top 207.5 (6 above the plaza); #C9C2B5 |
| Grand stairs | x -20..20, z 50..62. 12 risers of 0.5 and 1-deep treads. Step k (1..12): z (49+k)..(50+k), y 201.0..(201.5+0.5k), non-colliding. Step 12 sits flush with the top |
| `GrandStairs_Ramp` (invisible, CanCollide, CanQuery false) | Size (40, 1, 13.42), CFrame.lookAt((0, 204.05, 56.22), (0, 210.05, 68.22)). Its top runs from (z 50, y 201.5) to (z 62, y 207.5) |
| West side stair | x -42..-30, z 73..85. Step k: x (-43+k)..(-42+k). Ramp Size (12, 1, 13.42), CFrame.lookAt((-35.78, 204.05, 79), (-23.78, 210.05, 79)) |
| East side stair | x 30..42, z 73..85. Ramp CFrame.lookAt((35.78, 204.05, 79), (23.78, 210.05, 79)) |
| Balustrades (solid, 0.6 × 3) | On top of the terrace: north edge x -30..-20 and 20..30; west and east edges z 62..73 and 85..104; south edge |
| `SpawnLocation` (kept, moved) | CFrame (0, 207.6, 76), Orientation (0,0,0), facing -Z toward the portal anchor (dot 0.99) |
| Spawn row | Point (0, 207.5, 76), Spread 4 (x -4..4, z 72..80), Look (0, 0, -1) |

### Grand plaza (Plaza)
| Item | Value |
|---|---|
| Paving (top 201.5, Size Y 0.5, centre y 201.25, #B8B2A6) | `Paving_Square` x -44..44, z -58..50, (88 × 108) at (0, ·, -4) |
| | `Paving_West` x -60..-44, z -80..50, (16 × 130) at (-52, ·, -15) |
| | `Paving_East_N` x 44..60, z -80..-4, (16 × 76) at (52, ·, -42) |
| | `Paving_East_S` x 44..60, z 28..50, (16 × 22) at (52, ·, 39). The gap z -4..28 is the Forge courtyard |
| | `Paving_NorthW` x -44..-20, z -80..-58 at (-32, ·, -69); `Paving_NorthE` mirrored |
| | `Paving_StairW` x -30..-20, z 50..62 at (-25, ·, 56); `Paving_StairE` mirrored |
| | `Paving_Court_W` x -60..-30, z 50..104, (30 × 54) at (-45, ·, 77); `Paving_Court_E` mirrored |
| Frontage strips | x ±44..±60 along the facades: stoops, signs, market props |
| Fountain (0, 201.5, -4) | Basin x -10..10, z -14..6. Rim 1.5 wide, top 203.0, solid: N (0, 202.25, -13.25) 20×1.5×1.5; S (0, 202.25, 5.25); W (-9.25, 202.25, -4) 1.5×1.5×17; E mirrored. Water 17×0.6×17 at y 202.0 (non-colliding). Column 3×6×3 at (0, 204.5, -4), solid. Bowl 8×1×8 at y 208. Top 2×3×2 at y 210. The art pass makes it an octagon |
| The lane | The processional from the stair foot (z 50) to the dais steps (z -58). It splits round the fountain. Statues stand at x ±28 |

**Mode statues** (kit `ModeStatue_<Id>`, base at y 201.45, PromptPoint 2.8 toward the lane):

| Model | Base (x, z) | Yaw | PromptPoint | Nearest StationPrompt |
|---|---|---|---|---|
| ModeStatue_BedWars | (-28, 30) | 90 (faces +X) | (-25.2, ~204, 30) | Classes entrance, 48.2 |
| ModeStatue_SkyWars | (28, 30) | 270 (faces -X) | (25.2, ~204, 30) | Forge, 56.2 |
| ModeStatue_Duels | (-28, 4) | 90 | (-25.2, ~204, 4) | Classes entrance, 47.5 |
| ModeStatue_TNTRun | (28, 4) | 270 | (25.2, ~204, 4) | Forge, 52.4 |
| ModeStatue_Spleef | (-28, -22) | 90 | (-25.2, ~204, -22) | Portal, 50.7 |
| ModeStatue_MurderMystery | (28, -22) | 270 | (25.2, ~204, -22) | Portal, 50.7 |

- Every PromptPoint is more than 10 studs (at least 47.5) from every StationPrompt. Statues are 26 apart along z and 56 across.
- **Labels (fixes T49):** Under the town, `Statues.Label.TownMaxDistance = 55`. From the spawn only the nearest pair shows (53.9 studs), one label on each side of the screen. From the stair foot two per side show, separated by at least 23 degrees on screen.
- **Lamps** (`PostLight_n`, post 1×8×1 plus head 1.5³ Neon, PointLight Range 16, Brightness 1, Shadows false): lane (±20, 40), (±20, 14), (±20, -14), (±20, -42); court (±38, 60), (±38, 92). No "Lamp" in the names, so C43's lamp rule is not triggered.
- **Trees** (trunk solid 2×6×2): (±38, -50), (±36, 44).
- **Benches** (non-colliding): (0, 10) and (0, -18) facing the fountain; (±36, 17); (±36, -9).

### Portal dais and gate (ArenaPortal; old arch dressed away)
| Item | Value |
|---|---|
| `Dais_Body` (solid) | (40 × 2 × 18) at (0, 202.0, -71): x -20..20, z -80..-62, top 203.0 |
| `Dais_StepB` | (40 × 1.5 × 2) at (0, 201.75, -61), top 202.5 |
| `Dais_StepA` | (40 × 1 × 2) at (0, 201.5, -59), top 202.0 |
| Gate pillars (solid) | (4 × 26 × 4) at (±10, 216, -74): y 203..229, inner faces x ±8 |
| `Gate_Lintel` | (24 × 4 × 4) at (0, 231, -74). `Gate_Crown` (12 × 3 × 3) at (0, 234.5, -74) |
| Word_PLAY (kit) | Centred on the lintel's +Z face, z -71.8, facing the spawn |
| `PortalFace` (kept, moved) | CFrame (0, 216, -74), Size (16, 26, 0.5). Fills the opening x -8..8, y 203..229. Its PointLight is kept |
| `PromptAnchor` (kept, moved) | (0, 204.5, -66), on the dais 8 in front of the face. It comes into range at z ≥ -57, just before the steps |

### North promenade and bridges (Spine)
- `Promenade_North`: x -118..118, z -87..-80, (236 × 0.5 × 7) at (0, 201.25, -83.5).
- Bridge NW and NE as in the river table.
- Bridge-head paving on the north side: x -56..-40 and 40..56, z -110..-101.

### Outer band
| Zone | Bounds | Content (exact where it matters) |
|---|---|---|
| Hall of Fame (LeaderboardRow) | Paving x -40..40, z -141..-101 at (0, 201.25, -121) | `Board_TopKills`, `Board_BestStreak`, `Board_FastestWin` move by Offset (0, 0, -66). Screens at (-24/0/24, 213, -134), Face Back = +Z (south, toward the town). Podiums at (x, 203, -122). Plates at (x, 202.5, -117.9). StatueSlot (x, 205, -122), slot height unchanged. Low back wall z -141..-139, y 201.5..205.5. Lamps at (±12, -116) and (±36, -116) |
| Training yard (TrainingYard) | `YardGround` x 80..120, z -140..-104, (40 × 0.5 × 36) at (100, 201.25, -122), dirt #8A5A3B | Today's yard moved by Δ (40, 0, -68). Dummy_1 (92, -130), Dummy_2 (108, -130), Dummy_3 (92, -116), Dummy_4 (108, -116). Gate (town) Position (115, 201.5, -123), Facing (-1, 0, 0): on the lane between the dummy rows, facing back to the entrance. Entrance gap in the west fence x 80, z -115.4..-106.6 (the old gap, moved). Fences are solid, 1 × 3 tall. `YardPath` x 56..80, z -114..-106 joins the NE bridge head |
| NE outcrop (Decor) | x 122..160, z -145..-101 | Solid rock mound, y 201..208. Nobody can stand inside the gate prompt's 16 studs from behind |
| Garden park (Garden) | x -156..-56, z -143..-101 | Pond bed x -114..-86, z -132..-116, y 201.0..201.1; water 26×0.7×14 at (-100, 201.45, -124). Pond kerbs: 1 wide, top 202.1. Paths (6 wide, top 201.5): S x -132..-56 at z -108; N x -130..-72 at z -138; W x -127..-121, z -135..-111; E x -81..-75, z -135..-111. 4 benches facing the pond, 8 trees, 6 flower beds |
| Lookout (Decor) | Paving x -24..24, z 131..144 at (0, 201.25, 137.5) | Edge rail 48×3×0.6 at (0, 203, 143.7), solid. Telescope, 2 benches facing out, flag. Bridge_S lands on it |
| E/W bands (Decor) | x ±132..±160, z -101..131 | Trees and rocks. Reached by wading |

### Zone folders: which art goes where (all 16 existing folders are kept; no new folder)
| Folder (Workspace.Map / ServerStorage.MapTown) | Holds | Life: ambient / reactive |
|---|---|---|
| HubIsland | GrassTop, walls, cliffs, rim, underside | Leaves drift past the rim / falling off respawns you on the terrace |
| Walkways | River ring, kerbs, south promenade, back lanes, alleys, Bridge_S | Water shimmer / footsteps change on the riverbed |
| Spine | North promenade, Bridge_NW, Bridge_NE, north bridge heads | Banners on the parapets sway / the view opens onto the boards as you cross |
| SpawnPad | Terrace, three stairs, balustrades, spawn tile | Braziers burn / you arrive facing the plaza |
| Plaza | Paving, fountain, statues, lamps, benches, trees | Fountain flows / statue labels and prompts appear within 55 and 10 studs |
| ArenaPortal | Dais, gate, PLAY | Portal shimmer and hum / E opens the ModePicker |
| LeaderboardRow | Hall of Fame paving, back wall, lamps (boards are kept) | #1 statues spin / your row shows on the board |
| Garden | Paths, pond, benches, trees, beds | Fish ripples (art) / footsteps on gravel |
| TrainingYard | YardGround, fences, entrance arch, targets, hay | Banners / hitting a dummy shows a hit pop |
| Decor | Trees, rocks, NE outcrop, Lookout | Leaves fall / the lookout frames the town's skyline |
| Six building zones | One `Building` model each, plus the Forge courtyard | Fire, candles, keepers / keepers greet within 18 studs; roof fades inside |
| HubWaypoints | 61 waypoints (not dressed) | Bots stroll |

## 2. The six buildings

### Common shell (west buildings mirror x → -x)
East buildings: front (door) wall band x 60..63, back band x 101..104. Interior x 63..101 (38 wide). The north and south bands are 3 thick.

| Part (under `Map.<Zone>.Building`, a Model with ModelStreamingMode Atomic) | Spec |
|---|---|
| `Floor` | x 60..101 by the interior z range, top 201.5, 0.5 thick, CanCollide. Wood (#A8743F), or Slate (#6E6E78) in the Forge and Vault |
| `Walls` folder (visible, CanCollide false) | Ground storey y 201.5..222.5 filling each 3-stud band. Front split round the door: two segments plus `Wall_Front_Header` y 215.5..222.5. Building colour |
| `Collision` folder (Transparency 1, CanCollide true, CanQuery false) | The full 3-stud band, y 201.0..216.0. The front has two segments, leaving the door gap. No header box |
| `Ceiling` folder | `CeilingSlab` y 221.5..222.5 over the interior, plus 4 beams y 220.5..221.5, non-colliding |
| `Upper` folder | Everything from y 222.5 up: upper storey walls 222.5..236.5 (Classes adds an attic 236.5..248.5), 6 pale window panels #FFE9B0, two roof slabs at a 30-degree pitch with 2-stud eaves (ridge y 250.4; Classes 262.4), stepped gable ends, towers and chimneys. Non-colliding |
| `InteriorVolume` | The interior box, y 201.5..221.5. Transparency 1; CanCollide, CanQuery and CanTouch false |
| Door frame, sign | Jambs and lintel, non-colliding. The kit `Word_<X>` sits over the door at y about 226, 0.5 proud of the facade |
| `Interior` folder | Counter or desk (solid), props, `Chandelier_1` and `Chandelier_2` (Neon 3×1×3 at y 217 with a PointLight Range 24, Brightness 1.4, #FFD9A0; only Chandelier_1 casts shadows) |
| Keep clear | The door aisle (inner face to the anchor + 4, door z ± 4); 3 studs round every anchor, NpcSpot, inside waypoint and probe stand point; the keeper zone between the counter and the back props |

### Per building
| Building (zone) | Footprint x / z | Storeys and top | Door: centre, w × h, faces | Interior x / z (ceiling 221.5) | Counter or desk (solid) | Keeper NpcSpot, Facing | PromptAnchor | InteriorVolume CFrame / Size | Upper extent |
|---|---|---|---|---|---|---|---|---|---|
| Library (IndexLibrary) #D9479A | -104..-60 / -80..-30 | 2 + turret x -70..-60, z -80..-70, y 222.5..252, cone to 262 | (-60, 208.5, -55), 12 × 14, +X | -101..-63 / -77..-33 | `Desk` x -83..-80, z -60..-50, y 201.5..205.5 | none | (-77, 203, -55) | (-82, 211.5, -55) / (38, 20, 44) | x -106..-58, z -82..-28, y 222.5..262 |
| Classes hall (ClassesHall) #2F7FD6 | -104..-60 / -20..44 | 3 + gate tower x -70..-58, z 6..18, y 222.5..270, cone to 282 | (-60, 208.5, 12), 12 × 14, +X | -101..-63 / -17..41 | The bays (moved); carpet x -91..-63, z 9..15 | none | Entrance (-72, 203, 12); bays (-92, 203, z) | (-82, 211.5, 12) / (38, 20, 58) | x -106..-56, z -22..46, y 222.5..282 |
| Locker (LockerBooth) #F0A020 | -104..-60 / 54..104 | 2 + front dormers, ridge 250.4 | (-60, 208.5, 79), 12 × 14, +X | -101..-63 / 57..101 | `Counter` x -83..-80, z 70..88, y 201.5..205.5 | Juniper (-86, 201.6, 79), Facing (1,0,0) unchanged | (-77, 203, 79) | (-82, 211.5, 79) / (38, 20, 44) | x -106..-58, z 52..106, y 222.5..250.4 |
| Shop (ShopStall) #7A4FD0 | 60..104 / -80..-30 | 2, ridge 250.4 | (60, 208.5, -55), 12 × 14, -X | 63..101 / -77..-33 | `Counter` x 80..83, z -64..-46 | Maple (86, 201.6, -55), (-1,0,0) unchanged | (77, 203, -55) | (82, 211.5, -55) / (38, 20, 44) | x 58..106, z -82..-28, y 222.5..250.4 |
| Forge (UpgradesStall) #D8483A | 60..104 / -13..37, plus courtyard x 44..60, z -4..28 | 2 + chimney 3×3 from the hearth, through the roof to 258 (fixes T43) | (60, 208.5, 12), 16 × 14, -X | 63..101 / -10..34 | `Counter` x 80..83, z 3..21 | Bram (86, 201.6, 12), (-1,0,0) unchanged | (77, 203, 12) | (82, 211.5, 12) / (38, 20, 44) | x 58..106, z -15..39, y 222.5..258 |
| Vault (CrateStage) #1F9E8F | 60..104 / 54..104 | 2 + turret x 94..104, z 94..104, y 222.5..250, cone to 260 | (60, 208.5, 79), 12 × 14, -X | 63..101 / 57..101 | `Plinth_Wood` 6×3.5×6 at (86, 203.25, 73) and `Plinth_Gem` at (86, 203.25, 85), tops 205.0 | none | (77, 203, 79) | (82, 211.5, 79) / (38, 20, 44) | x 58..106, z 52..106, y 222.5..260 |

**How each anchor was checked:**
- Every PromptAnchor is at least 11 studs from every outside wall's outer face: Shop, Forge and Vault 17 / 23 / 25; Locker and Library 17 / 27 / 25; Classes entrance 12. Bay anchors are 12 from the west face and 11 from the end faces.
- Every PromptAnchor is within 2 studs of a player standing at the counter or desk.
- Every keeper is at least 19 studs from the back lane and 25 from the alleys, so no keeper greets through a wall (greet range 18).

**Interiors (greybox blocks now; kit v2 props after Gate S):**
- **Shop:**
  - shelves on the back wall (x 98..101, full length, 9 tall);
  - crates and sacks on the north wall;
  - scales on the counter (non-colliding);
  - display tables at (72, 203, -70) and (72, 203, -40).
- **Forge:**
  - kit `Forge_Hearth` with its origin at (97, 201.5, 12), yaw 0 as today. Its pocket floor is 2.0 over the origin, at the coals' base.
  - kept `UpgradesStall.Forge.Coals` moves to (97, 204, 12) and stays inside the `Forge` model. That keeps AudioWorld's FireSeeds and WorldProbe's one-AudioFire-within-2-studs rule.
  - kit Anvil at (90, 201.5, 19), quench Barrel at (90, 201.5, 5), weapon racks and shields on the north and south walls.
- **Forge courtyard** (x 44..60, z -4..28):
  - Slate paving;
  - low walls x 50..60 at z -4..-3 and z 27..28, solid, 1.2 tall;
  - striped canopy over the door, x 54..60, z 4..20, y 215.5..216.5;
  - a carved "FORGE" board on the door header, with kit Word_UPGRADES above it on the upper storey;
  - racks, shields, a grindstone and hay in the courtyard.
  - No gantry posts, because they would block the bots' walks.
- **Vault:**
  - kept `CrateDisplay_Wood` pivot at (86, ·, 73) and `CrateDisplay_Gem` at (86, ·, 85), both yaw +90 (fronts face the door, -X). They rest on plinth tops at 205.0, where today's bodies start, which settles T45.
  - kept `Beam` at (86, 231.5, 79), Size (2, 60, 2): between the chests and up through the roof. A big roll lights it for the whole town.
  - round vault door on the back wall at (100.8, 207.5, 79); gold piles in the east corners; barred windows on the north and south walls.
- **Locker:**
  - wardrobes on the back wall;
  - mirror on the north wall at z 57.2, x -95..-89;
  - 2 mannequins at (-95, 96) and (-89, 96);
  - `DressingPanel` at x -100..-96, z 62..64. It must not be named "Screen", which is a kept name.
  - fabric rolls and rugs.
- **Library:**
  - bookshelves on the back wall (x -101..-99) and on the north and south walls (x -99..-75);
  - reading tables at (-93, 203, -66) and (-93, 203, -44);
  - a globe at (-90, 202.5, -55), ladders, candles.
- **Classes bays** (kept `ClassesHall.Bays` folder moved by one Offset, (-22, 0, 3); 6-stud pitch kept; all face +X toward the door):

| Bay | z | Pedestal | Plate | PromptAnchor | Backdrop | FloorMat |
|---|---|---|---|---|---|---|
| Bay_Brawler … Bay_Tank (Classes.Order) | -9, -3, 3, 9, 15, 21, 27, 33 | (-96, 202.5, z) | (-93.9, 202.5, z) | (-92, 203, z) | (-99.5, 206.5, z) | (-95, 201.55, z) |

- **Classes extras:** 3 chandeliers at (-82, 217, -4 / 12 / 28), braziers at (-70, 201.5, -12) and (-70, 201.5, 36), banners, weapon displays on the north and south walls.

## 3. Bot waypoints (61; all y 202; `Waypoint_01..12` are moved, 13..61 are cloned from Waypoint_01)
| # | Position (x, z) | Where | Intended open walks to |
|---|---|---|---|
| 01 | (0, 44) | Stair foot | 02, 03, 28, 29 |
| 02 | (-16, 20) | Fountain SW | 01, 04, 07 |
| 03 | (16, 20) | Fountain SE | 01, 05, 08 |
| 04 | (-20, -6) | Fountain W | 02, 06, 09 |
| 05 | (20, -6) | Fountain E | 03, 06, 10 |
| 06 | (0, -30) | Fountain N | 04, 05, 11, 12, 13 |
| 07 | (-40, 18) | West gallery, outer side | 02, 09, 18, 28, 58 |
| 08 | (40, 18) | East gallery, outer side | 03, 10, 22, 29, 59 |
| 09 | (-40, -9) | West gallery, outer side | 04, 07, 12, 14, 18, 60 |
| 10 | (40, -9) | East gallery, outer side | 05, 08, 13, 16, 22, 61 |
| 11 | (0, -52) | In front of the dais | 06 |
| 12 | (-48, -70) | Plaza NW | 06, 09, 14, 37 |
| 13 | (48, -70) | Plaza NE | 06, 10, 16, 39 |
| 14 / 15 | (-54, -55) / (-70, -55) | Library out / in | 14: 09, 12, 15, 60 · 15: 14 |
| 16 / 17 | (54, -55) / (70, -55) | Shop out / in | 16: 10, 13, 17, 61 · 17: 16 |
| 18 / 19 | (-54, 12) / (-68, 12) | Classes out / in | 18: 07, 09, 19, 58, 60 · 19: 18, 20, 21 |
| 20 / 21 | (-84, 0) / (-84, 24) | Along the bays | each other and 19 |
| 22 / 23 | (50, 12) / (70, 12) | Forge courtyard / in | 22: 08, 10, 23 · 23: 22 |
| 24 / 25 | (-54, 79) / (-70, 79) | Locker out / in | 24: 25, 28, 30, 58 · 25: 24 |
| 26 / 27 | (54, 79) / (70, 79) | Vault out / in | 26: 27, 29, 31, 59 · 27: 26 |
| 28 / 29 | (-48, 56) / (48, 56) | Court N | 01, 07 or 08, 24 or 26, 30 or 31, 58 or 59 |
| 30 / 31 | (-48, 100) / (48, 100) | Court S | 24 or 26, 28 or 29, 32 or 33 |
| 32 / 33 / 34 | (-30, 110) / (30, 110) / (0, 110) | South promenade; 34 is the bridge head | 32: 30, 34, 53 · 33: 31, 34, 57 · 34: 32, 33, 35 |
| 35 / 36 | (0, 138) / (-16, 139) | Lookout | 35: 34, 36 · 36: 35 |
| 37 / 38 | (-48, -82) / (-48, -108) | NW bridge, town / north head | 37: 12, 38, 50 · 38: 37, 41, 42 |
| 39 / 40 | (48, -82) / (48, -108) | NE bridge, town / north head | 39: 13, 40, 54 · 40: 39, 41, 46 |
| 41 | (0, -110) | Hall of Fame front | 38, 40 |
| 42..45 | (-78, -108), (-124, -108), (-124, -138), (-78, -138) | Garden loop round the pond | 42: 38, 43, 45 · 43: 42, 44 · 44: 43, 45 · 45: 44, 42 |
| 46 / 47 | (72, -110) / (86, -110) | Yard out / in (through the gap) | 46: 40, 47 · 47: 46, 48 |
| 48 / 49 | (84, -123) / (100, -123) | Yard lane | each other; 48: 47 |
| 50..53 | (-110, -84), (-110, -25), (-110, 49), (-110, 108) | West back lane | in a chain; 50: 37 · 51: 60 · 52: 58 · 53: 32 |
| 54..57 | (110, -84), (110, -21.5), (110, 45.5), (110, 108) | East back lane | in a chain; 54: 39 · 55: 61 · 56: 59 · 57: 33 |
| 58 / 59 | (-54, 49) / (54, 45.5) | South alley mouths | 58: 07, 18, 24, 28, 52 · 59: 08, 26, 29, 56 |
| 60 / 61 | (-54, -25) / (54, -21.5) | North alley mouths | 60: 09, 14, 18, 51 · 61: 10, 16, 55 |

**How the graph is enforced:**
- HubWalks computes the real open set itself, so no code change is needed there.
- Acceptance (C121 and V2.verify): every intended walk above is open, and no open walk crosses a kerb, wall, pond, fountain rim or bridge parapet. Those are all solids, so geometry guarantees it.
- Other straight lines that cross only open paving may be open; that is fine.
- Bots browse inside: 7 inside waypoints (15, 17, 19, 20, 21, 23, 25, 27) are reached only through their door.
- **Walks I checked by hand:**
  - The dais steps (top 202.0) block 11↔12 and 11↔13, so the plaza's north corners connect through 06, 09 and 10.
  - The bridge decks (201.9) let every bridge walk through.
  - The Forge courtyard walls start at x 50, so 22↔08 and 22↔10 pass west of them.

## 4. The Layout table

### Row schema (paths are dot-separated under Workspace.Map)
| Form | Fields | Effect |
|---|---|---|
| Part | `{ Path, CFrame, Size?, Attributes? }` | A BasePart gets the CFrame (absolute), then the Size, then each attribute set |
| Group | `{ Path, Offset, Yaw? }` | A Folder or Model. With no Yaw, every BasePart under it gets `CFrame + Offset`. With Yaw (Models only), `PivotTo(CFrame.new(pivot.Position + Offset) * CFrame.Angles(0, rad(Yaw), 0) * pivot.Rotation)`. Yaw on a Folder fails validation |
| Add | `{ Name, CFrame }` | Clone `WaypointTemplate` (its HubWaypoint tag comes with it), set Name and CFrame, parent it beside the template |
| Drop | a path string | `Destroy()`, done first |

### HubDress order (Polish on, `Layout.Enabled` true)
1. **Validate.** If any of these fails, warn once (`[HubDress] town layout skipped: <reason>`) and run today's slice 5 dressing:
   - every Drop, Move and Template path resolves;
   - `ServerStorage.MapTown.<Zone>` exists, is non-empty and passes the refusal test for every Layout zone, judged against the zone as it will be after the Drops;
   - after the Drops, no Floors-rule keeper is left in any Layout zone.
2. Drops, then Moves, then Adds.
3. `DressZone` for each Layout zone from MapTown.
4. `map:SetAttribute("TownLayout", true)`.
5. `Report().Layout = { applied, reason?, moved, added, dropped }`.

With Polish off, HubDress does not run at all, so C114 holds unchanged.

```lua
-- ReplicatedStorage.Shared.MetaConfig, inside `if Theme.Polish.Enabled then`, after Meta.Hub.World = { ... }.
(Meta.Hub.World :: any).Layout = {
	Enabled = true, -- false: the slice 5 hub exactly as today (MapV2, nothing moves)
	Source = "MapTown", -- ServerStorage.MapTown.<Zone>, world-builder's, final coordinates, MapV2's rules
	AppliedAttribute = "TownLayout", -- on Workspace.Map; HubDress is the one writer
	Zones = { "HubIsland", "Walkways", "Spine", "SpawnPad", "Plaza", "ArenaPortal", "LeaderboardRow", "ClassesHall",
		"IndexLibrary", "LockerBooth", "ShopStall", "UpgradesStall", "CrateStage", "TrainingYard", "Garden", "Decor" },
	WaypointTemplate = "HubWaypoints.Waypoint_01",
	Spawn = { Point = Vector3.new(0, 207.5, 76), Spread = 4, Look = Vector3.new(0, 0, -1) },
	TrainingGate = { Position = Vector3.new(115, 201.5, -123), Facing = Vector3.new(-1, 0, 0) },
	ProbePlaza = Vector3.new(0, 0, 12), -- TrainingProbe: stand 6 studs from each anchor toward this
	ShadowLights = { Prefix = "Chandelier", PerBuilding = 2 }, -- C43: interior lights allowed to cast shadows
	Drops = {
		"SpawnPad.PadFloor", "Plaza.PlazaFloor", "Spine.SpineFloor",
		"Walkways.West", "Walkways.East", "Walkways.SouthWest", "Walkways.SouthEast",
		"LeaderboardRow.RowFloor", "ClassesHall.HallFloor", "IndexLibrary.LibraryFloor", "LockerBooth.LockerFloor",
		"ShopStall.ShopFloor", "UpgradesStall.UpgradesFloor", "CrateStage.CrateFloor", "TrainingYard.YardFloor",
		"ArenaPortal.PlinthL", "ArenaPortal.PlinthR",
		-- scripter: add any further Floors-rule keeper V2.plan lists in ArenaPortal (PlinthCap_-1 / PlinthCap_1 if CanCollide)
	},
	Moves = {
		-- Island
		{ Path = "HubIsland.GrassTop", CFrame = CFrame.new(0, 200, 0), Size = Vector3.new(320, 2, 290) },
		{ Path = "HubIsland.EdgeWall_N", CFrame = CFrame.new(0, 221, -145.5), Size = Vector3.new(322, 40, 1) },
		{ Path = "HubIsland.EdgeWall_S", CFrame = CFrame.new(0, 221, 145.5), Size = Vector3.new(322, 40, 1) },
		{ Path = "HubIsland.EdgeWall_E", CFrame = CFrame.new(160.5, 221, 0), Size = Vector3.new(1, 40, 292) },
		{ Path = "HubIsland.EdgeWall_W", CFrame = CFrame.new(-160.5, 221, 0), Size = Vector3.new(1, 40, 292) },
		-- Spawn and portal
		{ Path = "SpawnPad.SpawnLocation", CFrame = CFrame.new(0, 207.6, 76) },
		{ Path = "ArenaPortal.PortalFace", CFrame = CFrame.new(0, 216, -74), Size = Vector3.new(16, 26, 0.5) },
		{ Path = "ArenaPortal.PromptAnchor", CFrame = CFrame.new(0, 204.5, -66) },
		-- Stations (Facing attributes unchanged: west +X, east -X)
		{ Path = "IndexLibrary.PromptAnchor", CFrame = CFrame.new(-77, 203, -55) },
		{ Path = "ClassesHall.EntrancePromptAnchor", CFrame = CFrame.new(-72, 203, 12) },
		{ Path = "LockerBooth.NpcSpot", CFrame = CFrame.new(-86, 201.6, 79) },
		{ Path = "LockerBooth.PromptAnchor", CFrame = CFrame.new(-77, 203, 79) },
		{ Path = "ShopStall.NpcSpot", CFrame = CFrame.new(86, 201.6, -55) },
		{ Path = "ShopStall.PromptAnchor", CFrame = CFrame.new(77, 203, -55) },
		{ Path = "UpgradesStall.NpcSpot", CFrame = CFrame.new(86, 201.6, 12) },
		{ Path = "UpgradesStall.PromptAnchor", CFrame = CFrame.new(77, 203, 12) },
		{ Path = "UpgradesStall.Forge.Coals", CFrame = CFrame.new(97, 204, 12) },
		{ Path = "CrateStage.PromptAnchor", CFrame = CFrame.new(77, 203, 79) },
		{ Path = "CrateStage.Beam", CFrame = CFrame.new(86, 231.5, 79), Size = Vector3.new(2, 60, 2) },
		-- Groups
		{ Path = "ClassesHall.Bays", Offset = Vector3.new(-22, 0, 3) },
		{ Path = "LeaderboardRow.Board_TopKills", Offset = Vector3.new(0, 0, -66) },
		{ Path = "LeaderboardRow.Board_BestStreak", Offset = Vector3.new(0, 0, -66) },
		{ Path = "LeaderboardRow.Board_FastestWin", Offset = Vector3.new(0, 0, -66) },
		{ Path = "CrateStage.CrateDisplay_Wood", Offset = Vector3.new(32, 0, 13), Yaw = 90 }, -- pivot (54,·,60) -> (86,·,73)
		{ Path = "CrateStage.CrateDisplay_Gem", Offset = Vector3.new(24, 0, 25), Yaw = 90 }, -- pivot (62,·,60) -> (86,·,85)
		{ Path = "TrainingYard.Dummy_1", Offset = Vector3.new(40, 0, -68) },
		{ Path = "TrainingYard.Dummy_2", Offset = Vector3.new(40, 0, -68) },
		{ Path = "TrainingYard.Dummy_3", Offset = Vector3.new(40, 0, -68) },
		{ Path = "TrainingYard.Dummy_4", Offset = Vector3.new(40, 0, -68) },
		-- CameraPoints (tag CameraPoint; ZoneName and FieldOfView unchanged)
		{ Path = "HubIsland.CameraPoint_HubIsland", CFrame = CFrame.new(0, 320, 250), Attributes = { LookAt = Vector3.new(0, 201, 0) } },
		{ Path = "SpawnPad.CameraPoint_SpawnPad", CFrame = CFrame.new(0, 220, 96), Attributes = { LookAt = Vector3.new(0, 209, 40) } },
		{ Path = "Plaza.CameraPoint_Plaza", CFrame = CFrame.new(0, 250, 92), Attributes = { LookAt = Vector3.new(0, 204, -10) } },
		{ Path = "ArenaPortal.CameraPoint_ArenaPortal", CFrame = CFrame.new(0, 214, -30), Attributes = { LookAt = Vector3.new(0, 216, -74) } },
		{ Path = "Spine.CameraPoint_Spine", CFrame = CFrame.new(0, 232, -58), Attributes = { LookAt = Vector3.new(0, 205, -112) } },
		{ Path = "Walkways.CameraPoint_Walkways", CFrame = CFrame.new(30, 214, 112), Attributes = { LookAt = Vector3.new(0, 203, 124) } },
		{ Path = "LeaderboardRow.CameraPoint_LeaderboardRow", CFrame = CFrame.new(0, 214, -96), Attributes = { LookAt = Vector3.new(0, 212, -134) } },
		{ Path = "ClassesHall.CameraPoint_ClassesHall", CFrame = CFrame.new(-30, 212, 12), Attributes = { LookAt = Vector3.new(-62, 210, 12) } },
		{ Path = "IndexLibrary.CameraPoint_IndexLibrary", CFrame = CFrame.new(-30, 212, -55), Attributes = { LookAt = Vector3.new(-62, 210, -55) } },
		{ Path = "LockerBooth.CameraPoint_LockerBooth", CFrame = CFrame.new(-30, 216, 79), Attributes = { LookAt = Vector3.new(-62, 210, 79) } },
		{ Path = "ShopStall.CameraPoint_ShopStall", CFrame = CFrame.new(30, 212, -55), Attributes = { LookAt = Vector3.new(62, 210, -55) } },
		{ Path = "UpgradesStall.CameraPoint_UpgradesStall", CFrame = CFrame.new(28, 212, 12), Attributes = { LookAt = Vector3.new(62, 210, 12) } },
		{ Path = "CrateStage.CameraPoint_CrateStage", CFrame = CFrame.new(30, 216, 79), Attributes = { LookAt = Vector3.new(62, 210, 79) } },
		{ Path = "TrainingYard.CameraPoint_TrainingYard", CFrame = CFrame.new(60, 214, -100), Attributes = { LookAt = Vector3.new(100, 204, -122) } },
		{ Path = "Garden.CameraPoint_Garden", CFrame = CFrame.new(-60, 216, -96), Attributes = { LookAt = Vector3.new(-100, 202, -124) } },
		{ Path = "Decor.CameraPoint_Decor", CFrame = CFrame.new(0, 214, 141), Attributes = { LookAt = Vector3.new(0, 212, 60) } },
		-- The 12 saved waypoints
		{ Path = "HubWaypoints.Waypoint_01", CFrame = CFrame.new(0, 202, 44) },
		{ Path = "HubWaypoints.Waypoint_02", CFrame = CFrame.new(-16, 202, 20) },
		{ Path = "HubWaypoints.Waypoint_03", CFrame = CFrame.new(16, 202, 20) },
		{ Path = "HubWaypoints.Waypoint_04", CFrame = CFrame.new(-20, 202, -6) },
		{ Path = "HubWaypoints.Waypoint_05", CFrame = CFrame.new(20, 202, -6) },
		{ Path = "HubWaypoints.Waypoint_06", CFrame = CFrame.new(0, 202, -30) },
		{ Path = "HubWaypoints.Waypoint_07", CFrame = CFrame.new(-40, 202, 18) },
		{ Path = "HubWaypoints.Waypoint_08", CFrame = CFrame.new(40, 202, 18) },
		{ Path = "HubWaypoints.Waypoint_09", CFrame = CFrame.new(-40, 202, -9) },
		{ Path = "HubWaypoints.Waypoint_10", CFrame = CFrame.new(40, 202, -9) },
		{ Path = "HubWaypoints.Waypoint_11", CFrame = CFrame.new(0, 202, -52) },
		{ Path = "HubWaypoints.Waypoint_12", CFrame = CFrame.new(-48, 202, -70) },
	},
	Adds = {
		{ Name = "Waypoint_13", CFrame = CFrame.new(48, 202, -70) },
		{ Name = "Waypoint_14", CFrame = CFrame.new(-54, 202, -55) },
		{ Name = "Waypoint_15", CFrame = CFrame.new(-70, 202, -55) },
		{ Name = "Waypoint_16", CFrame = CFrame.new(54, 202, -55) },
		{ Name = "Waypoint_17", CFrame = CFrame.new(70, 202, -55) },
		{ Name = "Waypoint_18", CFrame = CFrame.new(-54, 202, 12) },
		{ Name = "Waypoint_19", CFrame = CFrame.new(-68, 202, 12) },
		{ Name = "Waypoint_20", CFrame = CFrame.new(-84, 202, 0) },
		{ Name = "Waypoint_21", CFrame = CFrame.new(-84, 202, 24) },
		{ Name = "Waypoint_22", CFrame = CFrame.new(50, 202, 12) },
		{ Name = "Waypoint_23", CFrame = CFrame.new(70, 202, 12) },
		{ Name = "Waypoint_24", CFrame = CFrame.new(-54, 202, 79) },
		{ Name = "Waypoint_25", CFrame = CFrame.new(-70, 202, 79) },
		{ Name = "Waypoint_26", CFrame = CFrame.new(54, 202, 79) },
		{ Name = "Waypoint_27", CFrame = CFrame.new(70, 202, 79) },
		{ Name = "Waypoint_28", CFrame = CFrame.new(-48, 202, 56) },
		{ Name = "Waypoint_29", CFrame = CFrame.new(48, 202, 56) },
		{ Name = "Waypoint_30", CFrame = CFrame.new(-48, 202, 100) },
		{ Name = "Waypoint_31", CFrame = CFrame.new(48, 202, 100) },
		{ Name = "Waypoint_32", CFrame = CFrame.new(-30, 202, 110) },
		{ Name = "Waypoint_33", CFrame = CFrame.new(30, 202, 110) },
		{ Name = "Waypoint_34", CFrame = CFrame.new(0, 202, 110) },
		{ Name = "Waypoint_35", CFrame = CFrame.new(0, 202, 138) },
		{ Name = "Waypoint_36", CFrame = CFrame.new(-16, 202, 139) },
		{ Name = "Waypoint_37", CFrame = CFrame.new(-48, 202, -82) },
		{ Name = "Waypoint_38", CFrame = CFrame.new(-48, 202, -108) },
		{ Name = "Waypoint_39", CFrame = CFrame.new(48, 202, -82) },
		{ Name = "Waypoint_40", CFrame = CFrame.new(48, 202, -108) },
		{ Name = "Waypoint_41", CFrame = CFrame.new(0, 202, -110) },
		{ Name = "Waypoint_42", CFrame = CFrame.new(-78, 202, -108) },
		{ Name = "Waypoint_43", CFrame = CFrame.new(-124, 202, -108) },
		{ Name = "Waypoint_44", CFrame = CFrame.new(-124, 202, -138) },
		{ Name = "Waypoint_45", CFrame = CFrame.new(-78, 202, -138) },
		{ Name = "Waypoint_46", CFrame = CFrame.new(72, 202, -110) },
		{ Name = "Waypoint_47", CFrame = CFrame.new(86, 202, -110) },
		{ Name = "Waypoint_48", CFrame = CFrame.new(84, 202, -123) },
		{ Name = "Waypoint_49", CFrame = CFrame.new(100, 202, -123) },
		{ Name = "Waypoint_50", CFrame = CFrame.new(-110, 202, -84) },
		{ Name = "Waypoint_51", CFrame = CFrame.new(-110, 202, -25) },
		{ Name = "Waypoint_52", CFrame = CFrame.new(-110, 202, 49) },
		{ Name = "Waypoint_53", CFrame = CFrame.new(-110, 202, 108) },
		{ Name = "Waypoint_54", CFrame = CFrame.new(110, 202, -84) },
		{ Name = "Waypoint_55", CFrame = CFrame.new(110, 202, -21.5) },
		{ Name = "Waypoint_56", CFrame = CFrame.new(110, 202, 45.5) },
		{ Name = "Waypoint_57", CFrame = CFrame.new(110, 202, 108) },
		{ Name = "Waypoint_58", CFrame = CFrame.new(-54, 202, 49) },
		{ Name = "Waypoint_59", CFrame = CFrame.new(54, 202, 45.5) },
		{ Name = "Waypoint_60", CFrame = CFrame.new(-54, 202, -25) },
		{ Name = "Waypoint_61", CFrame = CFrame.new(54, 202, -21.5) },
	},
}
```

**Paths the scripter verifies in Studio before relying on them:**
- `LockerBooth.LockerFloor`.
- `ArenaPortal.PlinthL` and `PlinthR`, plus any CanCollide `PlinthCap_±1`.
- The two CrateDisplay pivots, assumed at (54, ·, 60) and (62, ·, 60) from `11_buildings.luau`. Bodies later moved to start at y 205.0. If the pivots differ, adjust the Offsets so the targets hold.
- Every other path is quoted from the mirror, the replay chunks or the slice 5 inventories.

## 5. Polish Config positions and new rows
| Key | Type | Default | Read by | Why |
|---|---|---|---|---|
| Meta.Hub.World.Layout.* | rows | above | HubDress (writer), checks | The town |
| Layout.Spawn | {Point, Spread, Look} | (0, 207.5, 76), 4, (0, 0, -1) | LobbyService.SpawnCFrame when Map.TownLayout | Terrace. `Meta.Hub.SpawnPoint` stays for the slice 5 and live hubs |
| Layout.TrainingGate | {Position, Facing} | (115, 201.5, -123), (-1, 0, 0) | TrainingService.buildGate when Map.TownLayout | Yard across the river. `Config.Training.Gate` stays; its other rows are unchanged |
| Kill plane / Vault | | y 140 / (0, 5000, 0) | unchanged | |
| Config.Anim.Polish.MatchCamera.IndoorMaxZoom | number | 12 | MatchCamera.SetIndoor | Camera stays in the room. Outdoor max 128 and DefaultHubZoom 12.5 are unchanged |
| Meta.Hub.World.InteriorFade.Zones | {string} | IndexLibrary, ClassesHall, LockerBooth, ShopStall, UpgradesStall, CrateStage | InteriorFade | Buildings, found as Map.<Zone>.Building |
| InteriorFade.BuildingName / VolumeName / WallsName / CeilingName / UpperName | string | "Building" / "InteriorVolume" / "Walls" / "Ceiling" / "Upper" | InteriorFade | Found by name |
| InteriorFade.FadeSeconds | number | 0.25 | InteriorFade | Lerp of LocalTransparencyModifier (this client only) |
| InteriorFade.UpperTransparency | number | 1 | InteriorFade | Upper fades fully while you are inside |
| InteriorFade.CeilingTransparency / CeilingCameraMargin | number | 1 / 1 | InteriorFade | The ceiling fades only while the camera is above the volume's top − 1 (mostly while entering) |
| InteriorFade.WallTransparency | number | 0.8 | InteriorFade | A Walls piece whose box meets the camera-to-head segment |
| InteriorFade.CheckSeconds / HeadHeight / SegmentRadius | number | 0.1 / 1.5 / 0.5 | InteriorFade | Inside test (root in the volume's oriented box) and the segment test (no raycast, so CanQuery does not matter) |
| Meta.Hub.World.Statues.Label.TownMaxDistance | number | 55 | ModeStatues when Map.TownLayout | T49. MaxDistance 70 stays for slice 5 |

**What fades:** every BasePart under `Upper` while you are inside; `Ceiling` only under the camera-height rule; `Walls` pieces that stand between the camera and your head. `Interior` and `Collision` never fade.

## 6. Day lighting
```lua
(Meta.Hub.LightPresets :: any).SunnyDay = {
	ClockTime = 13.5, Brightness = 2.2, Ambient = hex("#7C808A"), OutdoorAmbient = hex("#A3ABB5"),
	ColorShift_Top = hex("#FFF1D6"), EnvironmentDiffuseScale = 0.9, ShadowSoftness = 0.15,
	Atmosphere = { Density = 0.26, Offset = 0.2, Color = hex("#C9DDF0"), Decay = hex("#92B4D6"), Haze = 0.8, Glare = 0.1 },
	PostFx = {
		Lighting = { GlobalShadows = true, EnvironmentSpecularScale = 0.5, ExposureCompensation = 0, GeographicLatitude = 35 },
		Bloom = { Intensity = 0.3, Size = 24, Threshold = 1.8 },
		Grade = { Brightness = 0.02, Contrast = 0.08, Saturation = 0.12, TintColor = hex("#FFFFFF") },
		SunRays = { Intensity = 0.03, Spread = 0.5 },
		Sky = { SunAngularSize = 21, MoonAngularSize = 11, StarCount = 0, CelestialBodiesShown = true,
			-- greybox: the engine's own day sky; the designer may swap in an uploaded day skybox (content/assets.json)
			SkyboxBk = "rbxasset://textures/sky/sky512_bk.tex", SkyboxDn = "rbxasset://textures/sky/sky512_dn.tex",
			SkyboxFt = "rbxasset://textures/sky/sky512_ft.tex", SkyboxLf = "rbxasset://textures/sky/sky512_lf.tex",
			SkyboxRt = "rbxasset://textures/sky/sky512_rt.tex", SkyboxUp = "rbxasset://textures/sky/sky512_up.tex" },
		Clouds = { Cover = 0.55, Density = 0.45, Color = hex("#FFFFFF") },
	},
}
Meta.Hub.World.Lighting.HubTown = "SunnyDay" -- HubLighting: the hub preset when Workspace.Map.TownLayout is true
Meta.Hub.World.Effects.GroundFog.FromClockTime = 16.5 -- fog only at dusk (AutumnDusk 17 keeps it)
```

- **Unchanged:** AutumnDusk stays defined (for the slice 5 hub), Match stays BrightNoon, Cutscene stays GoldenHour, and the server's `Meta.Hub.LightPreset` is untouched.
- **Snapshot:** HubLighting adds HubTown to its preset list.
- **Sun direction:** the noon sun at latitude 35 is in the southern sky, behind the spawn, so PLAY's +Z face is sunlit.
- **HubWorldFx by day:**
  - On: fire and embers (braziers, the forge), banner sway, PortalShimmer, statue dust, LeafFall (HubFx), kit Glow lights.
  - Off: GroundFog (FromClockTime 16.5) and Fireflies (FromClockTime = AutumnDusk.ClockTime 17).

## 7. Check values when Map.TownLayout is true (otherwise every check keeps today's values)
| Check | Today | Town |
|---|---|---|
| C34 SPAWN_POINT | (0, 201.6, 56) | (0, 207.6, 76); facing-portal rule unchanged (dot 0.99) |
| C34 TAG_COUNTS | HubWaypoint 12 | HubWaypoint 61. HubStation 15, ClassPedestal 8, LeaderboardBoard 3, LeaderboardStatueSlot 3, CrateDisplay 2, HubNpcSpot 3, TrainingDummy 4, CameraPoint 16 all unchanged |
| C34 STATIC_PART_BUDGET | 2,793 | 3,500, a reviewed change. The greybox expects about 971 |
| C34 ZONES | 17 | 17, unchanged |
| C118 PART_AIM | 3,000 | 3,500 |
| C43 (d) | Only Plaza "Lamp" lights may cast shadows | Also lights whose parent name starts with `Chandelier` inside the six building zones, at most 2 shadowed per building (`Layout.ShadowLights`). Greybox: 1 per building |
| C80 GATE_FLOOR | "YardFloor" | "YardGround" (the new art's floor; YardFloor is dropped) |
| C80 GATE_OLD_POSITION / FACING | (32, 201.5, -45) / (0,0,1) | (72, 201.5, -110) / (0,0,1). The control stands on the approach's sight lines; the scripter confirms blocks > 0 there in Studio |
| C80 YARD_ENTRANCE_X / MIDDLE | 41 / (41, 0, -42) | 81 / (81, 0, -110) |
| C80 WALKWAY_EYES | (32,207,-20), (26,207,-25), (20,207,-30) | (58, 207, -107), (64, 207, -105), (70, 207, -107) |
| C80 aim loop `for z = -46, -38, 2` | -46..-38 | -114..-106 |
| C82 ZOOM_SPOT | CFrame (-2, 204.75, 58) | CFrame (-2, 204.75, 30): open plaza for 20 studs behind, camera looking -Z |
| TrainingProbe PLAZA | (0, 0, 20) | (0, 0, 12) (`Layout.ProbePlaza`). Stand points: Shop (72.5, -51.1), Vault (72.5, 75.1), Forge (71, 12), Library (-72.5, -51.1), Locker (-72.5, 75.1), Classes (-66, 12), Portal (0, -60). All on open floor, kept clear |
| C115 | Edit baseline equals live | Live contract = baseline transformed by Moves, Adds and Drops (a MapPrint.Expected helper), and every kept item in a Layout zone is covered by a Moves row or a moved group. RUNTIME rows unchanged |
| C116 | AutumnDusk | SunnyDay |
| C117 | Fog and fireflies expected | GroundFog 0 and Fireflies 0 enabled by day |
| C119 | Dress.Zones | Layout.Zones (adds ArenaPortal) |
| C121 | 12 waypoints | 61. Every intended walk open, 0 stuck. The live run stands both bots inside the Shop and the Locker (waypoints 17 and 25, whose only open walk is out through the door) and requires both to be placed, each to cross a door, and 0 stuck, over at least 120 s and at most 240 s; room entries are reported, not required (Game Master, 2026-11-06, after the review: a start at the door waypoints made the crossing chance) |
| C122 (new) | – | The town walk (walkthrough below) |
| C114, C38, WorldProbe | | Unchanged. Add MapTown to C114's switch-off reading. The forge rule holds because hearth and Coals move together |

## 8. Greybox spec (step 2) and final-art budgets
**Rules:**
- Plain Parts, SmoothPlastic, colours as above, all anchored, all in `ServerStorage.MapTown.<Zone>`, at final coordinates.
- No tags, keep attributes, kept names, prompts, seats, scripts or SpawnLocations. Avoid the names Plate, Screen, Pedestal, Statue, Beam, Coals, Bays, PortalFace and SpawnLocation. Use no child name a zone keeps (for example Forge, NpcSpot, Board_*).
- Walls are visible non-colliding parts plus invisible full-band collision boxes, as the kit does it. Low furniture, plinths, kerbs, parapets and fences may be single solid parts.
- Kit pieces in the greybox: ModeStatue_* ×6, Forge_Hearth, Anvil, Word_* (PLAY, SHOP, UPGRADES, CHESTS, LOCKER, CLASSES, INDEX, TRAINING), Barrel.
- Lib: `world/50_v2_lib.luau` gains `V2.ROOT = "MapTown"`, a room helper (footprint → Floor, Walls, Collision, Ceiling, Upper, InteriorVolume, door), and a door walk in verify (a 10-wide walk from outside each door to its anchor). New chunks go in `world/70_town_<zone>.luau`.

| Zone | Greybox parts (new + kept + runtime) | What the world-builder builds | Final art: parts cap | Triangles cap | Glow cap |
|---|---|---|---|---|---|
| HubIsland | 5 + 6 = 11 | 5 stepped underside layers, non-colliding: 316×8×286 at y 195; 280×10×250 at 186; 220×12×190 at 175; 140×14×110 at 162; 60×14×50 at 148 | 80 | 14,000 | 0 |
| Walkways | 32 + 1 = 33 | Water 4, bed 4, kerbs 14, Bridge_S 3, south promenade, 2 back-lane paths (x ±106..±114, z -80..104), 4 alleys | 230 | 22,000 | 8 |
| Spine | 9 + 1 = 10 | North promenade, 2 bridges ×3, 2 bridge heads | 70 | 8,000 | 4 |
| SpawnPad | 50 + 2 = 52 | Core, top, 3 stairs (12 steps + ramp each), 7 balustrades, spawn tile | 110 | 10,000 | 6 |
| Plaza | 80 + 1 = 81 | 10 paving slabs, fountain 8, 6 statues, 12 lamps (24 parts), 6 benches, 6 planters, 4 trees | 330 | 34,000 | 16 |
| ArenaPortal | 11 + 3 = 14 | Dais 3, gate 4, PLAY, 2 brazier blocks | 70 | 8,000 | 4 |
| LeaderboardRow | 10 + 40 + 75 = 125 | Paving, back wall, 4 lamps (boards kept, statues at run time) | 160 | 8,000 | 6 |
| IndexLibrary | 59 + 2 = 61 | Shell 51 + turret 8 | 230 | 30,000 | 8 |
| ClassesHall | 64 + 42 = 106 | Shell + attic + tower + 3rd chandelier | 300 | 36,000 | 10 |
| LockerBooth | 51 + 3 = 54 | Shell | 220 | 26,000 | 8 |
| ShopStall | 51 + 3 = 54 | Shell | 220 | 28,000 | 8 |
| UpgradesStall | 73 + 4 = 77 | Shell + courtyard 15 + kit hearth and anvil | 250 | 30,000 | 8 |
| CrateStage | 64 + 19 = 83 | Shell (no counter) + 2 plinths + turret + vault door and gold | 240 | 24,000 | 8 |
| Garden | 36 + 1 = 37 | 4 paths, pond 6, 4 benches, 8 trees ×2, 6 beds | 180 | 22,000 | 4 |
| TrainingYard | 18 + 29 + 15 = 62 | YardGround, 5 fence parts, 3-part arch, 8 targets and hay, YardPath | 150 | 12,000 | 4 |
| Decor | 54 + 1 = 55 | Lookout 9, 18 trees ×2, 8 rocks, NE outcrop 1 | 230 | 24,000 | 6 |
| HubWaypoints | 61 | 49 cloned at run time + 12 moved | 61 | 0 | 0 |
| **Total** | **≈ 975** | | **3,131** (reserve 369 to 3,500) | **336,000** (reserve 14,000 to 350,000) | **108** (cap 120) |

Texture memory stays under 160 MB: the greybox adds nothing, and the second 1024 atlas comes in step 4.

## Script Modifications
| Script | CURRENTLY | CHANGE | READS | EDGE CASES / INTERACTION |
|---|---|---|---|---|
| SH/MetaConfig | Hub.World with Dress, Glow and the rest; AutumnDusk | Add Layout, SunnyDay, Lighting.HubTown, InteriorFade, Statues.Label.TownMaxDistance, GroundFog.FromClockTime (all inside the Polish block) | – | Live builds (Polish off) carry none of these rows |
| SH/Config | Anim.Polish.MatchCamera | `IndoorMaxZoom = 12` | – | – |
| SSS/Services/HubDress | Dresses Dress.Zones from MapV2; never moves anything | `Run`: if Layout.Enabled, run the town path (validate, Drops, Moves, Adds, dress Layout.Zones from MapTown, set Map.TownLayout); on any failure, warn and take today's path. New `LayoutApplied()`, `Expected(path)` for the checks, and `Report().Layout` | Layout, Dress | Runs once. Yaw on a Folder fails validation. An Add name that already exists fails validation. Main's boot order is unchanged (HubDress.Run before LobbyService.Init and every map reader) |
| SSS/Services/LobbyService | SpawnCFrame from Meta.Hub | When Map.TownLayout, use Layout.Spawn | Map attribute | Players respawn from matches onto the terrace. NPC rigs bind to the moved NpcSpots at Init |
| SSS/Services/TrainingService | buildGate at Gate.Position / Facing | When Map.TownLayout, use Layout.TrainingGate | Map attribute | The Enter range check already uses the built anchor, so nothing else changes |
| CTL/MatchCamera | Hub zoom limits 0.5..128 | `SetIndoor(on)`: max zoom = min(hubMax, IndoorMaxZoom); hub zoom is not read while indoors; on leaving, restore the limits and push back the zoom chosen outside (the same push used after a match) | IndoorMaxZoom | It stays the one writer of the zoom limits. A Mode change clears indoor |
| CTL/InteriorFade (NEW ModuleScript) | – | Polish and Map.TownLayout only. Binds the six Building models by DescendantAdded (streaming). Every CheckSeconds finds the volume holding the root. While inside: SetIndoor(true) and lerp LocalTransparencyModifier per the rows; on leaving, everything back to 0 and SetIndoor(false) | InteriorFade rows | Resets when Mode is set. The chest cutscene camera is elsewhere, so nothing extra fades. Never touches characters |
| ClientMain | Inits the controllers | Require and Init InteriorFade after MatchCamera, under Polish | – | – |
| CTL/HubLighting | Hub = AutumnDusk | Hub preset = HubTown when Map.TownLayout; HubTown joins the snapshot preset list | Lighting rows | Match and Cutscene unchanged |
| CTL/HubWorldFx | Fog always on | GroundFog alive only when ClockTime ≥ FromClockTime | GroundFog row | Dusk is unchanged |
| CTL/ModeStatues | MaxDistance 70 | TownMaxDistance 55 when Map.TownLayout | Statues rows | – |
| VoxelTest: MetaHarness (C34, C43), WorldHarness (C115-C121, C122 new), TrainingHarness (C80, C82), MapPrint (Expected, MapTown in Source), DressControls (Layout.Zones), BotHarness (`hubBots{at}`), CTL/TrainingProbe (ProbePlaza) | Today's literals | The town values in section 7, each behind Map.TownLayout | – | Polish off: today's values. C122 listens on the server to every StationPrompt.Triggered and TrainingGatePrompt.Triggered |
| Unchanged | HubWalks, Brains.Hub, ClassService, LeaderboardService, CrateService, Rewards, AudioWorld, MetaUI, Interact, WorldProbe | – | – | They bind by tag or name, and every moved part keeps its path, tag and attributes |

## Data Flow
Remotes: none new. No remote, payload or handler changes. Panels open from the same tagged StationPrompts.
- **Server → client state:** `Workspace.Map` attribute `TownLayout = true`. HubDress writes it once at boot, before any player joins; clients read it with GetAttributeChangedSignal.
- **Client only:** InteriorFade calls MatchCamera.SetIndoor, and LocalTransparencyModifier changes only on this client. Nothing reaches the server.

## Player Data
Unchanged. No schema change and no migration.

## Monetization
Unchanged.

## Connection Point
- **From:** LeaveMatch → SendToLobby → `LobbyService.SpawnCFrame` → terrace (0, 207.5, 76) ± 4, facing -Z.
- **To the arenas:** the portal's PromptAnchor (0, 204.5, -66), or HUD PLAY → ModePicker → `Queue_Request` (unchanged). Mechanism: server pivot, no teleport.
- **To Training:** the gate at (115, 201.5, -123) → Training_Enter (unchanged).

## Progression Arc
- **Today:** one 160 × 144 island; six open stalls within 40 studs of the spawn.
- **Town greybox (this cycle):** 320 × 290 with walk-in rooms; the outer band across bridges (Hall of Fame 14 s, Training 15 s).
- **After Gate S and kit v2:** the same anchors and doors, furnished. Nothing in the town changes progression rules; walking is for feel, and the HUD reaches every panel.

## Build Order
1. **luau-scripter:** MetaConfig and Config rows → HubDress town path and validation → LobbyService and TrainingService → MatchCamera.SetIndoor → InteriorFade → HubLighting, HubWorldFx, ModeStatues → check literals and C122. Test with Layout.Enabled false until MapTown is complete. Runs in parallel with step 2.
2. **world-builder:** `ServerStorage.MapTown`, zone by zone: HubIsland → Walkways → Spine → SpawnPad → Plaza → ArenaPortal → the six buildings → LeaderboardRow → Garden → TrainingYard → Decor.
   - Run V2.verify per zone: refusal rules, 3-stud clearances, door walks, intended bot walks.
   - Touch no Workspace.Map part in Edit; the saved map stays as it is.
3. **Game Master integration:** Polish on with Layout.Enabled true; play; read the console for no `[HubDress]` skip or refusal line; run C34, C43, C80, C82, C114-C122, TrainingProbe and WorldProbe.
4. luau-reviewer → mirror and gates → roblox-playtester → computer-player (walkthrough below) → stills from the CameraPoints and each door.
5. Gate L (Aiden). Steps 3-6 of the plan (Gate S, kit v2, art pass, Gate H) follow in later cycles.

## Part Budget
| Area | Today in play | Greybox | Final cap |
|---|---|---|---|
| ArenaPortal | 111 | 14 | 70 |
| ClassesHall | 158 | 106 | 300 |
| CrateStage | 80 | 83 | 240 |
| Decor | 24 | 55 | 230 |
| Garden | 105 | 37 | 180 |
| HubIsland | 25 | 11 | 80 |
| HubWaypoints | 12 | 61 | 61 |
| IndexLibrary | 77 | 61 | 230 |
| LeaderboardRow | 125 | 125 | 160 |
| LockerBooth | 85 | 54 | 220 |
| Plaza | 130 | 81 | 330 |
| ShopStall | 73 | 54 | 220 |
| SpawnPad | 60 | 52 | 110 |
| Spine | 53 | 10 | 70 |
| TrainingYard | 158 | 62 | 150 |
| UpgradesStall | 66 | 77 | 250 |
| Walkways | 69 | 33 | 230 |
| **Total (Workspace.Map in play)** | **1,411** | **≈ 975** | **3,131 of 3,500; reserve 369** |

HubActors (keepers and mannequins) and bots are outside Map, as today. The hard limit is 5,000.

## PLAY-TEST WALKTHROUGH
Goal: prove, with real walks and real E presses from the town spawn:
- every station's panel opens at its counter;
- the portal opens the ModePicker and the Training gate enters Training;
- the Hall of Fame is reached;
- every roof fades inside its building and comes back outside;
- hub bots walk into and out of a building with 0 stuck.

Proof: `ServerStorage.VoxelTest` attribute `TownVisits`, expected 10 within 5 s of step 12, read with `execute_luau` (Server): `return game.ServerStorage.VoxelTest:GetAttribute("TownVisits")`.
- The 10 visits: Portal, Shop, Upgrades, Crates, Index, ClassesEntrance, ClassesBay, Locker, HallOfFame, TrainingGate.
- C122 (WorldHarness) writes it. Its server listener counts each StationPrompt.Triggered and TrainingGatePrompt.Triggered whose player root is within the prompt's range + 0.5, and the Hall of Fame when the root comes within 12 of `LeaderboardRow.Board_BestStreak.Plate`.
- Also expected: `C122` PASS and `C121` PASS in `ChecksPassed`.

Controls:
- Movement: `character_navigation` (pathfinding).
- Prompts: E via `user_keyboard_input`. Fallback: `StationPrompt:InputHoldBegin()` / `InputHoldEnd()` (Client), reported as a transport.
- Panels: `PlayerGui.HubPanels.<Panel>`, closed with its `TitleBar.CloseButton` via `user_mouse_input`.
- Harness: `H(cmd, args)` = `ServerStorage.VoxelTest.HarnessCall:Invoke` (Server). State: `scripts/ClientUiQuery.luau` (Client) and GameStateBridge.

Hazards per zone:
- `Workspace.Map.HubIsland`: the island edge; you respawn on the terrace. Not expected.
- `Workspace.Map.Walkways`: the river is wadeable; climbing out over a kerb may need a jump. Use the bridges.
- `Workspace.Map.SpawnPad`: falling off a terrace edge is a harmless 6-stud drop.
- Training arena (step 12): a match. Dying there is expected and not a failure.
- Everywhere else: none.

Steps (`start_stop_play is_start: true`; first `H("t122Begin")`, which also starts C122Client's fade and panel evidence):
1. Spawn at `Workspace.Map.SpawnPad.SpawnLocation` (0, 207.6, 76). Expect the root y ≈ 210.75 on the terrace; `Workspace.Map:GetAttribute("TownLayout") == true`; 0 `[HubDress]` warnings; the camera faces the portal.
2. Walk to `Workspace.Map.CrateStage.PromptAnchor` (77, 203, 79): east side stair, then the Vault door. About 69 studs, 4.3 s. Expect, inside `CrateStage.Building.InteriorVolume`, `Upper` parts at LocalTransparencyModifier ≥ 0.95 and `CameraMaxZoomDistance ≤ 12`. Press E: `HubPanels.CratesPanel` visible. Close it.
3. Walk to `UpgradesStall.PromptAnchor` (77, 203, 12) through the courtyard. About 82 studs, 5.1 s. Expect that the Vault's Upper reads 0 within 1 s of leaving. E: `UpgradesPanel`. Close.
4. Walk to `ShopStall.PromptAnchor` (77, 203, -55). About 95 studs, 5.9 s. E: `ShopPanel`. Close.
5. Walk to `ArenaPortal.PromptAnchor` (0, 204.5, -66); stand at about (0, -57). About 68 studs, 4.3 s. E: `HubPanels.ModePicker` visible. Close it.
6. Walk to `IndexLibrary.PromptAnchor` (-77, 203, -55). About 68 studs, 4.3 s. E: `IndexPanel`. Close.
7. Walk to `ClassesHall.EntrancePromptAnchor` (-72, 203, 12). About 80 studs, 5 s; the prompt shows about 2 studs into the doorway. E: `ClassesPanel`. Close.
8. Walk to `ClassesHall.Bays.Bay_Builder.PromptAnchor` (-92, 203, -3). About 26 studs, 1.6 s. E: `ClassesPanel` opens on Builder's card. Close.
9. Walk to `LockerBooth.PromptAnchor` (-77, 203, 79). About 104 studs, 6.5 s. E: `LockerPanel`. Close.
10. Walk over `Workspace.Map.Spine` (Bridge_NW, x -48) to `LeaderboardRow.Board_BestStreak.Plate`, stopping at about (0, -107). About 242 studs, 15.1 s. Expect `TownVisits` to rise by 1 and 3 BoardGuis visible facing you.
11. Bots, from the Hall of Fame: first `H("wHubWalks")`, run on its own (a background thread you wait on is fine), until it is done (about 85-95 s; it writes C121Server, which C121 also needs). Then `H("wHubBots")` with nothing else running (it stands the two bots inside at Waypoint_17 and Waypoint_25 by default; pass no `at`), then `H("check", {id = "C121"})` after the live run (120 to 240 s). Never run the two side by side: wHubWalks starves the server frame (physics about 19 FPS), and the hub walks' wall-clock deadlines then read clear walks as stuck (Game Master, 2026-11-30, diagnosis S6e: 9-11 stuck beside it with Wave A's preview on or off, 0 alone; every filed pass ran them in this order). Expect both placed, each bot to cross a door, 0 stuck, 0 walks across a kerb; room entries are reported. Then `H("hubBots", {count = 0})`.
12. Walk east along the north bank, in through the yard gap (x 80, z -111), to about (99.5, -121) inside `TrainingYard.TrainingGate.GatePromptAnchor`'s 16-stud range. About 104 studs, 6.5 s. Press E: the player enters Training (`Mode` attribute set). Read the proof (`TownVisits` = 10), `H("t122End")`, then `H("check", {id = "C122"})`. Stop play (`is_start: false`) and confirm `get_studio_state` = Edit.

Walk time from the spawn at 16 studs/s:

| Destination | Seconds |
|---|---|
| Locker or Vault | 4.3 |
| Classes entrance | 6.3 |
| Forge | 6.7 |
| Portal | 8.6 |
| Lookout | 8.9 |
| Library or Shop | 9.9 |
| Hall of Fame | 14.3 |
| Training gate | 15.4 |

Abort if:
- the output shows `[HubDress] town layout skipped` or any `[HubDress] … stays as it is` line for a Layout zone;
- `TownLayout` is not true;
- the spawn root is below y 209;
- the HubStation count is not 15;
- a prompt is in range with the window rendering and E opens nothing on two tries (a wiring break, not the player);
- the play view does not render (RenderStepped 0). In that case report it and fall back to the InputHold transport for the E presses.

## Risk Areas
- **[MEDIUM] Walk times above the plan's 5 s (8.6 s to the portal, 15 s to Training).** The HUD reaches every panel. Gate L decides; the lever is the row pitch and the alleys.
- **[MEDIUM] Camera in rooms.** The 12 zoom cap, 20-stud ceilings, wall and roof fade and 12-wide doors are the mitigation. The greybox proves it (C122Client) before any art.
- **[MEDIUM] Atomic layout.** One bad MapTown zone drops the whole town back to slice 5. That is intended: it fails loudly, never half-moved.
- **[MEDIUM] Phones.** 4× the area, six rooms, up to 3,500 parts and 350,000 triangles. Open risk V9 (a real phone test before the switch goes live) still stands.
- **[MEDIUM] Shadowed interior lights** cost frame time and leak light. 1 per building in the greybox; Gate S sets the final count. C43 allows at most 2 per building.
- **[LOW] Flat bridges and kerbs.** HubWalks forces a flat deck; the arch is drawn in the parapets. The river may need a jump to leave.
- **[LOW] Kept old-style parts** (bay backdrops, the old chest models, board frames) look out of style against the new art until the art pass restyles round them.
- **[LOW] HubWalks cost.** 61 waypoints give 1,830 pairs, tested lazily after the map changes (statues, gate).
- **[LOW] Two hub bots in a 4× town are seen less often.** `Meta.HubBots.Count` is a knob, not a gate (C37 caps the harness at 3).
- **[LOW] CrateDisplay pivots are assumed.** The scripter reads them in Studio first; C115-Layout checks each body on its plinth (bottom 205.0 ± 0.05, centred ± 0.1).
- **Rollback:**
  - `Layout.Enabled = false` gives the slice 5 hub; Polish off gives the live v53 hub.
  - `git revert` the code. Destroy `ServerStorage.MapTown` and nothing else changes. The saved Workspace.Map is never edited.

## Mobile Checklist
- [x] Every action has a touch path: tappable prompts and the HubHud buttons, unchanged.
- [x] UI is unchanged (Scale-based, 52 px minimum); no new screen.
- [x] Parts within budget: greybox ≈ 975, final cap 3,131 of 3,500 (hard limit 5,000).

## WAITING ON AIDEN
- { "gate": "studio_ui", "ask": "Gate L: walk the town greybox in Studio (Polish on, Layout on) from the terrace to every door, the portal, the Hall of Fame and the Training yard, and say yes to the scale and distances or what to move. Look at: spawn to portal 8.6 s (the plan guessed 5 s), the flat stone bridges, wading the river, the 64-long Classes hall, the 12-wide doors and 20-high rooms with the roof fading inside, the Forge and Vault on stone floors, the north-east rock outcrop", "since": "2026-11-06" }
- { "gate": "studio_ui", "ask": "Gate S (after Gate L): the Forge style renders in daylight, outside and inside, and the tree palette (mostly green with autumn accents, or the current autumn): yes, or what to change", "since": "2026-11-06" }

ARCHITECTURE COMPLETE