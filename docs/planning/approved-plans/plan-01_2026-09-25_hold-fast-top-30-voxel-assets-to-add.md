# Hold Fast: top 30 voxel assets to add

## Context
Aiden wants many more voxel assets for Hold Fast. The kit (`T-Interactive/shared-assets/voxel/`) has 16 models today:
Barrel, BerthSign, Bollard, Boulder, Buoy, ChestCaptain, ChestGilded, ChestSmall, Crate, FinishFlag, Gangplank,
HarbormasterHut, LampPost, Lighthouse, PierSection, Sloop. All of them are M1 or M4-chest pieces. Every later
milestone waits on models that do not exist yet (architecture.md, "Voxel assets to author"). The places M4/M5 add
(the bank, outposts, isles, the open sea) are planned only as boxes, palms and boulders.

Ranking rule: (A) the architecture already has a box spec for it and a milestone is blocked on it; (B) the design needs
a visual and names none; (C) it fills an M4/M5 zone that would otherwise be empty; (D) harbor life, cheap enough to dress
the M1 build now (M1 has 94 spare parts: 156 used of its 250 Workspace slice); (E) depth for the cosmetics catalogue.
Kid safety holds throughout: toy shapes, no skulls or skeletons, and critters stay ambient decor. The originality row
against Ship. [AGE OF STEEL] says "no creatures", which means nothing to fight.

"Parts" = BaseParts in the world after the build mode shown (union mode makes each named part one Part).

## The list

### A. Already specced in architecture.md; a milestone waits on each (author to the exact box spec)
| # | Asset | For | Spec (from architecture.md) | Parts |
|---|---|---|---|---|
| 1 | **Cannon** | M2 Fight | 0.5-stud grid, about 2x1.5x3; `Carriage` + `Barrel` unions; trunnion axis on X at (0,1,0), mouth (0,1,-1.5), barrel points -Z | 2 (x4 per ship) |
| 2 | **Cannonball** | M2 | 0.5 grid, one 1x1x1 box | 1 |
| 3 | **HolePatch** | M2 | 0.5 grid, one 0.5x2x2 box, key h | 1 |
| 4 | **FigureheadDolphin** | M3 Customize | 1-stud grid, Sloop frame, inside x -2..2, y 2..7, z -37..-32; named part `Figurehead` | 1 |
| 5 | **FigureheadTurtle** | M3 | same frame and bounds as the Dolphin | 1 |
| 6 | **FigureheadPlinth** | M3 | `Plinth` 14x3x6 key H (the prompt holder) + `PlinthTrim` 16x1x8 key q | 2 |
| 7 | **FlagStar** | M3 | named part `Emblem`, boxes 1 stud proud of the MastFlag faces (x -2..-1 and 1..2, y 41..44, z -2..2) | 1 |
| 8 | **FlagWave** | M3 | same as FlagStar, wave shape | 1 |
| 9 | **CargoRack** | M4 Treasure | `RackBase` x -6..6, y 5..6, z -24..-16 key q (holds Slot1..6); `RackFrame` posts + top rail, y 6..9, non-colliding union | 2 |
| 10 | **JettySection** | M4 | 8x10, deck top Y 4; `Deck` exact 8x1x10 (box-checked), `PilingPort`, `PilingStarboard` | 3 |
| 11 | **PalmTree** | M4 (+M5 isles) | about 6x12x6; `Trunk` colliding union, `Fronds` non-colliding union | 2 |
| 12 | **ShopStall** | M6 | about 10x9x8; `StallFloor` (box-checked), `StallFrame` + `Awning` non-colliding, `StallCounter` (prompt), `StallSign` (SurfaceGui) | 5 |

The Sloop also needs two re-authors. They change Sloop.mjs and are not new assets, so they are not in the 30:
M2 gun ports in `Rails` plus `BailHatch`; M4 `HoldHatch` plus `HatchCoaming`.

### B. The design needs a visual and names none
| # | Asset | Why | Shape / grid / named parts | Parts |
|---|---|---|---|---|
| 13 | **BankHouse** | The hook is "bank it or risk it", but the bank is an invisible BankZone box, and outposts reuse the shipwright hut. Players have to spot the bank from 100+ studs out. | 1-stud; a squat counting house, gold coin sign, Neon lamp; `Floor` (box-checked), `Walls`/`Roof` non-colliding, `Counter`, `Sign` (SurfaceGui) + colliders, the same pattern as the hut | about 8 |
| 14 | **DoubloonPile** | M4 bank beat: "doubloons ticking up at the bank as each chest lid pops". Also dresses the bank counter. | 0.5 grid, stepped coin stack, keys Y/y/z | 1 |
| 15 | **ChartBoard** | M4 Daily Chart ("a new isle row each UTC day") has no in-world home. A board near HarborSpawn shows it. | 0.5 grid notice board; `Board` one box (SurfaceGui), `Frame`, `Post` | 2-3 |
| 16 | **CannonLong** | M3 has a `CannonType` loadout slot, but only one cannon model | Cannon.json contract (same trunnion and muzzle rule), longer barrel; shares the Carriage | 2 |
| 17 | **Sloop liveries** (`Sparring`, `Merchant` variants) | The M2 AI sparring sloop and the M5 Convoy Day merchants must read as "not a player" from 100 studs | `variants` in Sloop.mjs that recolour sail/stripe/flag keys; no new geometry | 0 |
| 18 | **SignPost** | First 60 s: arrows to Your ship / Course / Shipwright / Bank. Reading stays optional (icons). | 0.5 grid post + 2-3 arrow boards, each board one box for a SurfaceGui icon | 3-4 |

### C. The open sea and isles (M4/M5 zones are only boxes, palms and boulders today)
| # | Asset | Why | Shape / grid / collision | Parts |
|---|---|---|---|---|
| 19 | **RockArch** | A signature landmark to sail through in a 4000-stud ocean | 1-stud; **must be split** into `LegWest`, `LegEast`, `Lintel` (a single Box union would fill the arch and wall it off) | 3 |
| 20 | **SeaStack** | Navigation marks and shallow-water obstacles between outposts | 1-stud tall rock pillar, keys K/k/G, one union | 1 |
| 21 | **Shipwreck** | Discovery spot on an isle beach; a natural home for floating loot | 1-stud half-buried cartoon hull, broken mast, no skeletons; `Hull` collides, `Mast` non-colliding | 2 |
| 22 | **CoralCluster** | The shallows around isles show through 0.4 water transparency; bare seabed boxes look empty | 0.5-1 stud, keys C/T/E, non-colliding | 1 |
| 23 | **BeachShrub** | Isle tops and cove-arm grass are bare slabs, and palms alone are sparse | 0.5 grid bush/fern clump, keys G/g/N, non-colliding | 1 |
| 24 | **DockCrane** | One of each outpost's unnamed "4 decor unions"; a tall silhouette that says "outpost" from far away | 1-stud wooden crane, rope, hanging crate; `Base` collides, `Arm` non-colliding | 2 |

### D. Harbor and outpost life (cheap; can dress the M1 build now)
| # | Asset | Why | Shape / grid | Parts |
|---|---|---|---|---|
| 25 | **Seagull** | "Life" for the harbor: perched on pilings, bollards, the lighthouse; a client bob or peck | 0.5 grid, keys W/w/M/Y, non-colliding | 1 |
| 26 | **Rowboat** | Moored at the shore steps and outposts; sells "harbor" at a glance | 1-stud (or 0.5), hull + oars, one union, decor | 1 |
| 27 | **CargoSacks** | Outpost decor union; pairs with Barrel/Crate so the pier isn't the same two props repeated | 0.5 grid sack pile, keys A/a/U | 1 |
| 28 | **RopeCoil** | Pier and deck clutter; the smallest "this is a working dock" signal | 0.5 grid, keys U/u, non-colliding | 1 |
| 29 | **Crab** | Ambient beach critter (decor only, never an enemy) | 0.5 grid, keys E/e, non-colliding | 1 |

### E. Cosmetics catalogue depth
| # | Asset | Why | Spec | Parts |
|---|---|---|---|---|
| 30 | **FigureheadSeahorse** | A 4th figurehead so M6 has something past the three M3 ones; fits the sea-animal set (Gull/Dolphin/Turtle) and avoids "pirate" branding | Same Sloop-frame bounds as #4 | 1 |

Next in line if the list grows: FlagAnchor/FlagCompass emblems, FigureheadParrot, DriftwoodLog, NetRack, HarborBell,
MessageBottle (live-ops collectible), TargetRaft (an M2 aim-practice raft; needs an architect decision).

## How they get made (after approval)
1. **Batch 1: #1-12** (the blockers), authored to the architecture's box specs exactly. Each gets a generator
   `src/hold-fast/<Name>.mjs` (reuse `Grid`, `model`, `writeModel` from `lib/voxlib.mjs`, `palette.mjs`, and the
   `chest.mjs` helper pattern). Then `node src/hold-fast/<Name>.mjs` → `models/hold-fast/<Name>.json`, and
   `python tools/render_iso.py models/hold-fast/<Name>.json renders/hold-fast/<Name>.png --views both --bg "#e4e9f5"`.
2. **Batch 2: #25-29 plus #13-15, #18.** The M1 dressing props and the bank and wayfinding set. Each gets a one-line
   spec (size, grid, named parts, collision) filed under "Voxel assets to author" through an architect patch round,
   because placement and the part budget belong to the architect. The models can be authored before placement.
3. **Batch 3: #16-17, #19-24, #30.**
4. Palette: reuse existing keys (at most 12 per model). A new base colour (coral pink, if C/T/E read wrong) is added
   to `palette.mjs` with `shade()` steps and noted as an architecture colour addition.
5. After each batch: refresh the design system (`tools/design_system_cards.py`), commit `voxel: <batch>`, push.

## Verification
- `writeModel` prints the box count: 60 or fewer per prop, 450 or fewer per hero model (kit README rule 10).
- For A-list assets, a small node check loads each JSON and compares every named part's bounds, grid and keys to the
  architecture's box spec (exact size, 0.01-stud tolerance for the box-checked floors: JettySection Deck, StallFloor).
- Review every render (front and back) for silhouette and palette discipline; no speckle, Neon only on lights.
- Optional Studio smoke: build each model with `VoxelBuilder.build` in a temporary `Workspace` folder through the MCP,
  count Parts and unions, check that no union fell back, then delete the folder.
