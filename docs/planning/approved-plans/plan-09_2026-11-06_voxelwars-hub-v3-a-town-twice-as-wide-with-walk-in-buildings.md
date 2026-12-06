# VoxelWars hub v3: a town twice as wide, with walk-in buildings

## Context
After seeing the finished slice 5 hub, Aiden asked for a bigger space, with every side station as a full building players can walk into, and asked how to lay it out before building. His reference pictures:
- a warm timber tavern interior
- a stylised FORGE courtyard
- a voxel island with rivers and bridges
- two plaza hubs with grand stairs and tall buildings framing a square

**His choices:**
- a plaza town with a river ring
- twice as wide
- bright day
- furnished ground-floor rooms

**Today's hub:**
- One island 160 × 144 studs. The spawn is only 36 studs from the portal.
- Six stations are stalls or open booths along the west and east edges: 1,411 parts and about 149,500 triangles in play.
- The art sits behind the Studio-only Polish switch. `HubDress` keeps every working part where it is and moves the new art in from `ServerStorage.MapV2`. Live (v53) keeps the old look.

**What the new layout changes:** it moves working parts: prompts, keeper spots, class bays, boards, the portal, the spawn, bot waypoints and the island's floor and edge walls. That is the one real code change underneath the art.

## The layout (to scale, north up; the spawn at the south, the portal at the north end of the plaza)

```
 z -145 ┌──────────────────────────── island edge (cliffs) ─────────────────────────────┐
        │  GARDEN PARK            HALL OF FAME (3 boards + #1 statues)     TRAINING YARD │
        │  pond, trees        ==stone bridge==                    ==bridge== gate, dummies│
 z -105 │~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ river (14 wide, shallow) ~~~~~~~~~~~~~~~~~~~~~~~~│
        │~ ┌──────────┐        ┌──── PORTAL GATE on a dais, PLAY above ────┐  ┌──────────┐ ~│
        │~ │ LIBRARY  │door►                                                ◄door│  SHOP    │ ~│
        │~ │ (Index)  │              o           lane           o              │ (store)  │ ~│
        │~ └──────────┘              o                          o              └──────────┘ ~│
        │~ ┌──────────┐                    GRAND  PLAZA                         ┌──────────┐ ~│
        │~ │ CLASSES  │door►              (paved, fountain)                ◄door│  FORGE   │ ~│
        │~ │ HALL     │                                                         │ (Upgrades│ ~│
        │~ │ 8 bays   │              o                          o              │ +yard)   │ ~│
        │~ └──────────┘                                                         └──────────┘ ~│
        │~ ┌──────────┐            ════════ grand stairs ════════             ┌──────────┐ ~│
        │~ │ LOCKER   │door►        [ SPAWN TERRACE, +6 studs ]          ◄door│  VAULT   │ ~│
        │~ │(wardrobe)│                                                         │ (Chests) │ ~│
        │~ └──────────┘                                                         └──────────┘ ~│
 z +115 │~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ =bridge= ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~│
        │                         LOOKOUT (south edge, view of the town)                  │
 z +145 └───────────────────────────────────────────────────────────────────────────────┘
      x -160                                   x 0                                  x +160
                                       o = mode statue (3 each side of the lane)
```

**Sizes the architect makes exact:**
- **Island:** about 320 × 290 studs, ground top at y 201 as today.
- **Town inside the river:** about 230 × 220.
- **Plaza:** about 120 × 150.
- **Buildings:**
  - Each building is about 44 wide (east-west) × 50 long, two to three storeys outside, with a tower or turret on the big ones.
  - The ground-floor room is about 36 × 42 inside with an 18-stud ceiling, so the third-person camera fits.
  - Doorways are 10 wide by 14 tall and face the plaza.
- **Walks at 16 studs a second:** spawn to the portal about 5 s, spawn to the farthest door about 10 s. The HUD buttons still open every panel from anywhere, so walking is for the feel, never a toll.

**Why this arrangement:**
- **Everything is visible from the spawn:** the portal straight ahead, three buildings down each side, the statues lining the lane between.
- **The river ring** gives the island edge a reason to exist. The outer band holds the open-air pieces that need no roof: Training, the boards and the garden.
- **The stations keep their sides of the hub,** so players who know it today still find things:
  - west: Locker, Classes, Index
  - east: Chests, Upgrades, Shop
  - north: Training and the boards

## Inside each building (ground floor; upper storeys are lit windows outside)
- **Shop (general store):** counter with Maple behind it, shelves of goods, crates, sacks, scales, display tables.
- **Forge (Upgrades):** an open front courtyard like the FORGE picture, and inside it:
  - Bram at the anvil, the hearth and bellows
  - the quench barrel, weapon racks, shields and the grindstone
  - the big carved FORGE/UPGRADES sign under a striped canopy
- **Vault (Chests):**
  - The two kept chest models stand on plinths, since the chest-opening scene reads them. This also settles T45.
  - Around them: the vault door, gold piles and iron-barred windows.
- **Locker (wardrobe):** the keeper at a counter, wardrobes, mannequins, a mirror, fabric rolls, a dressing screen, rugs.
- **Classes hall:** the eight class bays move inside along the back (west) wall, facing the door, with banners, braziers, a long carpet and weapon displays.
- **Library (Index):** bookshelves, ladders, reading tables, a lectern desk with the Index prompt, a globe, candles, chandeliers.
- **Shared, as in the tavern picture:** chandeliers, wall candles, tables, benches, stools, barrels on cradles, paintings and banners.

**When you walk inside,** that building's roof and upper floor fade for you only, and so does any of its walls standing between the camera and you, so the camera always sees the room.

## Order of work: layout proven before any art is modelled

**Step 1. Exact layout (roblox-architect, TYPE B).** The paper version of the map above:
- every zone's position and size in studs, plus doors, rooms, counters, paths, river, bridges and stairs
- bot waypoints, including in and out of every door
- the `Layout` table (`Moves`, `Adds`, `Drops`, described below) and the Polish Config positions
- a part and triangle budget per zone, and a play-test walkthrough

**The river** is a shallow water surface over the grass: you can wade it, and the bridges are walkable arches over it.

I check it against the code map (below), then go on. No stop here: the map above is what Aiden approves now.

**Step 2. Greybox you walk (world-builder + luau-scripter).**
- **The world-builder** blocks the whole town in plain parts at true size in `MapV2`: shells with real doorways and rooms, counters where keepers stand, the river surface, bridges, stairs and the dais.
  - Walls are built the way the kit's will be (visible parts that don't collide, plus invisible boxes), so the camera inside is tested for real.
- **The scripter adds the code the town needs:**
  - working parts move to their new places through the Layout step, under Polish only, with the spawn and the Training gate at their Polish positions
  - the island floor and edge walls grown to the new size
  - roofs and walls in the way fade when you're inside
  - the Studio checks get their Polish layout values
  - the hub sky is bright day (a new preset beside `AutumnDusk`; matches keep `BrightNoon`)
  - more bot waypoints through the doors
  - the statues placed along the wider lane, and their labels shown by distance (fixes T49)
- **Then:** review, checks and stills from above and at the doors.
- **Gate L, Aiden walks it in Studio:** yes to the scale and distances, or what to move. Moving a grey box is cheap; moving a finished building is not.

**Step 3. Style check of one building (experience-designer, Blender).** The Forge, outside and inside, in daylight, using the hub's characters for scale. With it, two tree palettes: mostly green with autumn accents, or the current autumn. Renders go to your phone. **Gate S:** yes or what to change.

**Step 4. The kit (experience-designer), in batches.** About 100 new pieces and a second painted atlas for interiors:
- **Building kit v2,** with both faces of every wall finished: stone plinths, timber-frame walls (plain, window and door), corner posts, plank floors, ceiling beams, large roof modules, gables, dormers, towers with cone roofs, chimneys, balconies, big carved hanging signs.
- **The six interiors' props,** plus the shared furniture and lights.
- **Plaza and town:** paving, grand stairs, balustrades, the fountain, the portal gate and dais, lamp posts, planters, benches.
- **Nature and river:** green tree variants, bushes, banks, a stone arch bridge, a wooden bridge, a waterfall off the edge, bigger island cliffs.

The existing 73 pieces are reused where they fit.

**Step 5. The art pass (world-builder).** Zone by zone, the greybox is replaced by the kit, with the same anchors and doors.

**Step 6. Check, review, save, stills, then you play (Gate H).**
- **Today's look stays live.** Everything stays behind Polish, so a publish still shows today's hub.
- **The three fixes I found this morning are absorbed:** the forge chimney (T43), the tree over TRAINING (T44) and the stacked labels (T49). Those zones are rebuilt anyway.
- Slices 6 (match maps) and 7 (class gear) and Gate C follow as planned.

## Code underneath (from the code map)

**How stations move.** Today `HubDress` never moves a working part. Working parts can't be authored in MapV2 either: it refuses tags, keep attributes, keep names, prompts and SpawnLocations. Every server reader of the map boots after `HubDress.Run` (`Main.server.luau:141-167`), and clients bind by tag or name as parts arrive.

**1. A layout step in `HubDress` (Polish only), before it dresses.** It reads a new table, `Config.Meta.Hub.World.Layout`:
- **`Moves`:** an exact path, then a new CFrame plus an optional Size and attributes. This covers:
  - every PromptAnchor, NpcSpot, CameraPoint and `Board_*`
  - the `ClassesHall.Bays` folder
  - `CrateStage.Beam`, `Forge.Coals` (it must move with the hearth art, a WorldProbe rule), `Dummy_*` and `SpawnLocation`
  - `PortalFace`, and `HubIsland.GrassTop` resized to the new island with the four `EdgeWall_*` moved out to its edges. They keep their Keep marks, and the shallow river sits on top of the grass as a water surface, so the floor stays one slab.
- **`Adds`:** extra `Waypoint_NN`s cloned from an existing one, because a tag can't live in MapV2. Bots need waypoints at both sides of every door and along the river ring.
- **`Drops`:** old kept floors whose places the new town covers (ShopFloor, PadFloor and the like), so they don't float in the new plaza.
- **With Polish off nothing moves,** so C114 (today's map as saved) still holds and a publish shows today's hub.

**2. Polish versions of the four Config positions:**
- `Meta.Hub.SpawnPoint` and `SpawnLook`, for the spawn terrace
- `Training.Gate` position and facing, for the yard across the river
- the kill plane at y 140 and the Vault at y 5000 stay as they are

**3. Hard-coded facings the layout respects:**
- Mannequins face +X, so the eight class bays line the Classes hall's west wall, facing the door.
- Leaderboard statues face +Z and board screens use Face Back, so the Hall of Fame faces south, toward the town.
- Keepers keep their Facing attribute: west-side keepers face east, east-side keepers face west.
- Prompts ignore line of sight and reach 10 studs, so every counter prompt sits at least 11 studs from any outside wall.

**4. New client controller `InteriorFade` (Polish only).**
- **Why:** kit meshes don't collide and their collision boxes are invisible, so the camera's zoom-in never treats a kit wall as a wall.
- **What it does:** each building model carries an `InteriorVolume` part and an `Upper` folder, found by name. While you're inside, `Upper` fades for you only, and so does any wall piece of that building between the camera and your character.
- **Zoom:** the hub's zoom inside a room is capped through `MatchCamera`'s rows, so the camera stays mostly in the room.
- **The greybox mimics this:** non-colliding visible walls with invisible boxes, so the camera is proven before any art.

**5. `HubLighting` and `HubWorldFx`:**
- a `SunnyDay` hub preset and a day sky
- fireflies and fog off by day; fire, embers, leaves and banners kept
- interior Glow rows for the new lights

**6. Bots:** HubWalks already tests straight walks against the boxes, so the added door waypoints let bots walk in and browse. This also covers T47.

**7. Mode statues:** along the wider lane, at least 11 studs from every station prompt (their contract), with labels by distance (T49).

**8. The Studio checks that pin today's positions get their Polish layout values:**
- **MapPrint, C115 and C119:** the contract expects each moved item at its `Moves` value.
- **C34:** the spawn point, exact tag counts (`HubWaypoint` 12 becomes the new count) and the static part budget.
- **C80 and C82:** TrainingHarness's yard-entrance sight lines and zoom spot.
- **TrainingProbe:** its plaza centre.
- **C43:** chandelier shadows, if the style check keeps them.
- **C118:** `PART_AIM`.
- With Polish off, every check keeps today's values.

## What the kit and tools need (from the pipeline map)
- **No room pieces exist.** Today's `Building_Timber_A` is a façade with a 4.4-stud-deep roof slope, and the kit has no floor, ceiling, inner wall, counter, table, chair or chandelier. So building kit v2 is new, not an extension.
  - Usable indoors as they are: `Bookshelf_Tall`, `Lectern_Open`, `Book_Stack`, `Candle_Cluster`, `Bench_Wood`, `Barrel`, `Sack_Grain`, `Anvil`, `Grindstone`, `Weapon_Rack`, `Curtain_Drape`, `Carpet_Gold`, the banners, `Lantern_Hanging_A`, `Block_Crate`.
- **A second atlas.** `world_atlas.png` (1024) is 91% used. New pieces get `world_atlas_2.png`, a second texture, and the first stays untouched.
  - Whether Roblox keeps a 2048 upload has never been checked. The designer tries it once, else two 1024 sheets.
- **`make_world_kit.py`:**
  - new pieces go in batch 10 and later, so nothing already imported is re-exported
  - new kinds `furniture` (about 400 triangles) and `room` (about 800 for a wall or floor module, both faces)
  - add `98156772186859` to `OLD_ATLAS_IDS` before any re-upload
  - the placed-total check moves from hand counting into `V2.verify` with a per-zone cap
- **`world/50_v2_lib.luau`:**
  - new pieces go into `V2.TRIS`
  - a room helper places walls, floor, ceiling, door and `InteriorVolume` from one footprint
  - `verify` learns doorways: a 10-stud-wide walk through each door to the keeper inside
- **Rules the rooms work within:**
  - MapV2 holds no `Seat`, `ProximityPrompt` or script, so benches are decoration, doorways are open arches with no door leaf, and every prompt stays a kept anchor.
  - Interior floors are Wood material so footsteps sound like wood.
  - Glow lights cast no shadows today (a `verify` rule), so each room gets one or two shadowed chandelier lights so light doesn't leak through walls. The style check decides how many after measuring the cost.
- **Sound:** an indoor ambience row, with the wind bed ducked inside, comes with the rooms. The sound pass itself (ask 25) stays open.

## Budgets (set now; the hub's 150,000-triangle budget is spent)
- **Triangles:** at most 350,000 placed for the whole town, checked per zone by `V2.verify`.
- **Parts:** at most 3,500 in `Workspace.Map` in play, against today's 1,411 and the ceiling of 5,000. C34's static budget (about 2,793) is raised to match in a reviewed change, not silently.
- **Texture memory:** under 160 MB, today 83.8. A second 1024 atlas adds about 5 MB.
- **Glow lights:** a cap of 120, against 60 today with 56 used.
- **A real phone test before the switch goes on** is still owed (open risk V9). Nothing here measures a phone.

## Verification
- **Switch off:** today's map as saved (C114).
- **The contract after moving (C115), extended:** every working part is present with the same names, tags and attributes, at its new place from the move table.
- **Real walks and a real E** from the spawn to every keeper inside each building, and to Training, the boards and the portal. Bots walk in and out of doors with 0 stuck (C121).
- **The roof fades** inside each building and comes back outside, for you only.
- **Hub lighting is day.** Matches and Training are unchanged. The chest scene keeps its own lighting.
- **Cost:** within budget, with the console clean.
- **Stills** from the spawn, the plaza, each door and each room.
- **Aiden's eyes** at Gates L, S and H.

## Risks
- **Size of the job.** It's the biggest piece of the round: about 100 pieces and nine zones. Usage is at 60% of the week, which resets Sunday 18:00 UTC. Steps 1 and 2 fit before the reset; the kit and art pass likely run after it.
- **Phones:** four times the area and six furnished rooms. Budgets and a phone test hold this.
- **Camera inside rooms:** the fade, the 18-stud ceilings and wide doors are the answer. The greybox proves it before any art.
- **Rollback:** Polish off restores today's hub, and git reverts the code. `MapV2` and `WorldKit` can be removed from the place.
