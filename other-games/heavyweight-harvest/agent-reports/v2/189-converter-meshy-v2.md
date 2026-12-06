## Meshy retries (v2) voxelized, recipes moved into the repo

The retries worked: I would ship v2 of all three props. The boat needs a seat plank added first, because Meshy left it out. All seven meshy-d5 models (v1 and v2) rebuild from the repo with one command, and d5-17 reports 0 overlap, 0 z-fight and 0 floaters on the folder.

Nothing is committed, no Meshy calls were made, and Studio was not touched. The Blender MCP is still not connected, so everything ran in headless Blender.

### Which to ship
- **Duckling: ship v2.** v1 was a skinny long-necked bird. v2 is a chunky chibi duckling with a bill, a symmetric eye pair on the sides of the head, darker wing nubs and orange feet. It has the face that decision 9 moved the duckling to 0.25-stud voxels for. The concept is cleaner but has no eyes.
- **PumpkinBoat: ship v2 with a seat plank added.** v1 had a cave cut into its front. v2 is an open bowl with flesh-lined walls, rib stripes and the stem at the back. Its real ribs and rounded shoulder look more like a hollowed giant pumpkin than the concept does. Two catches:
  - v2 is shallow: 3.5 studs tall, against the concept's 4.5, so only 2 studs stand above the 1.5-stud waterline.
  - It has no seat. One W plank box, like the concept's, would fix that, as a rule or in the world-builder's build.
  - If the paddler must sit deep, the concept is still the safer pick.
- **PedalTractor: ship v2.** v1 was a go-kart on four equal wheels. v2 reads as a farm tractor: treaded rear wheels bigger than the front ones, a red hood with an exhaust stack, a bucket seat, a steering wheel and fenders, in the concept's three parts (60 boxes). The concept's rear wheels are bigger, so it reads better from far away; v2 has more character.

### Is a third try worth it?
- **Duckling, MotherDuck, PedalTractor:** no.
- **PumpkinBoat:** only if the experience-designer wants a deeper hull with a modelled seat; otherwise add the plank by rule for no credits. Prompt for that case:
  > a giant round pumpkin hollowed out into a deep one-person boat: the top third sliced off flat, one wide round opening on top, thick rind walls, the hull about half as tall as it is wide, a flat wooden plank seat across the middle at mid-height, deep vertical ribs outside, a short curly stem standing upright on the rim at the back
- **Optional for the tractor:** "rear wheels twice the diameter of the front wheels". v2's ratio is about 1.33.

### v2 voxels and boxes per part
| Model | Part | Voxels | Boxes | Size (studs) |
|---|---|---|---|---|
| Duckling-v2 (DucklingV2) | Duckling (one union) | 130 | 29 | 1.75 × 2 × 2 |
| PumpkinBoat-v2 (PumpkinBoatV2) | Hull | 682 | 239 | 9 × 3.5 × 9 |
| | Inside | 387 | 110 | |
| PedalTractor-v2 (PedalTractorV2) | Body | 106 | 24 | 3.5 × 4 × 4.5 |
| | Wheels | 64 | 21 | |
| | Trim | 39 | 15 | |

The boat totals 1,069 voxels and 349 boxes, and has no Seat part. The tractor totals 209 voxels and 60 boxes. The v2 model names carry "V2"; the world-builder renames one if it's picked.

### What I did by hand on the v2s
All three use the same voxel sizes and longest sides as v1.
- **Duckling-v2:** `--voxel 0.25 --size 2 --split-loose`, d5Kit.
  - Shells: body and head → 1, wing nubs → 2, bill and one foot → F, both eyes → D.
  - The eye pair was made symmetric: one lone eye voxel took its mirror's state.
  - Bottom layer → F (6 voxels), because the other foot came welded to the body.
- **PumpkinBoat-v2:** `--voxel 0.5 --size 9 --yaw 180`, with the d5Kit + `LOOKS.Patch` palette. It is one shell, mapped to B.
  - The turn puts the stem at the back, as the prompt asked; Meshy had put it at the front.
  - Stem → `%`: rind more than 1 voxel outside the round outline (7 voxels).
  - Then v1's rules: inner faces 0 (355), cut edge 9 (32), rib grooves b (109).
- **PedalTractor-v2:** `--voxel 0.5 --size 4.5 --yaw 90 --split-loose`, d5Kit.
  - Big shells: hood, cowl, chassis, fenders and hood panels → R; tyres → x; bucket seat → D; steering wheel, exhaust and bumper → X; axles → Y.
  - About 270 tiny shells (tread blocks, grille bars, bolts) were absorbed into their neighbours (76 voxels).
  - Underside → r (2 voxels). One Y hub at the outer-face centre of each wheel (4).
  - I first tried colouring the grille bars X. That also caught tread blocks next to the fenders and made the hood heavy, so I absorbed them like the v1 boat's rivets.

### d5-17 on meshy-d5
```
  DucklingV2: 130 voxels, parts Duckling:130
  Duckling: 81 voxels, parts Duckling:81
  MotherDuck: 224 voxels, parts MotherDuck:224
  PedalTractorV2: 209 voxels, parts Body:106 Wheels:64 Trim:39
  PedalTractor: 112 voxels, parts Body:46 Wheels:52 Trim:14
  PumpkinBoatV2: 1069 voxels, parts Hull:682 Inside:387
  PumpkinBoat: 1195 voxels, parts Hull:764 Inside:394 Seat:37
```
No line has a flag, an OVERLAP line or a FLOATERS line, so all seven are 0 / 0 / 0.

### Recipes in the repo
They are in `T-Interactive/shared-assets/voxel/src/giant-pumpkin/meshy-d5/`:
- `README.md`: says the GLBs live outside git, lists all seven Meshy task ids, and gives the rebuild command.
- `build.mjs`: the run script, holding each model's converter options. Run it from the voxel folder: `node src/giant-pumpkin/meshy-d5/build.mjs <folder with the GLBs> [--only Name,...] [--blender <exe>] [--python <exe>] [--work <dir>]`.
  - The GLB folder is a command-line argument, with no scratch path in the scripts.
  - Blender is found from `--blender`, then `$BLENDER`, then the PATH, then the studio machine's 5.1.
  - It converts, applies the hand rules, renders, draws the sheets and runs d5-17, in about 28 s for all seven.
- `maps/<Name>.json` for all seven, and `<Name>.post.mjs` for all seven.
- `meshyPost.mjs`: the shared helpers, with the boat rules and the hub rule shared between v1 and v2.
- `compare.py`: draws any number of models side by side at one scale.

Checks on the move:
- The repo build reproduces the four committed v1 models byte for byte.
- All seven pass voxlib's own box-merge and serializer checks.
- The four committed `<Name>-vs-concept.png` sheets were redrawn by the shared `compare.py`. They show as modified: same models and scale, with a "MESHY v1" label and a parts line added.

### Paths
- New models: `T-Interactive/shared-assets/voxel/models/giant-pumpkin/meshy-d5/{Duckling,PumpkinBoat,PedalTractor}-v2.json`
- New renders: `T-Interactive/shared-assets/voxel/renders/giant-pumpkin/meshy-d5/{Name}-v2.png`
- New comparisons: `T-Interactive/shared-assets/voxel/renders/giant-pumpkin/meshy-d5/{Duckling,PumpkinBoat,PedalTractor}-v1-v2-concept.png`, each v1 | v2 | concept at one scale.

The worktree also holds other sessions' work, which I left alone: reports 187 and 188, several d5-*.luau files, and a modified d41-90-install.luau.
