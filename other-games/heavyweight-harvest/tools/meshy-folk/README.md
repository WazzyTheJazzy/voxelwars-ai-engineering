# meshy-folk: the fair's people from Meshy

The voxel versions of the fair's ten people and of Marmalade the fair cat, for update 4.1.3 "The fair's people"
(giant-pumpkin reports/v2/198, the characters board at `games/giant-pumpkin/art/board-characters/`). Each person is a
textured Meshy model, rebuilt as a voxel R15 rig. Two body frames are built:

- **Frame A, "Fair folk"** (Aiden's pick, 2026-10-21): today's R15 Blocky joints, read from `Hub.People.Fairgoer2`
  on 2026-10-21 (PivotAboveFeet 3.19), exactly. The parts tile today's body on the grid. Today's MeshParts overlap at
  the joints, so the voxel parts cannot keep their boxes one for one, but the outline stays within about a quarter
  stud of today's. The head grows to 2 studs, an 8 x 8 face.
- **Frame B, "Storybook chibi"**: a 2-stud head on a short body, 4.75 studs tall, with its own joints.

The voxels are 0.25 studs. The child and the cat are built at 0.8, like today's FolkChild.

The models are in `models/giant-pumpkin/meshy-folk/`, as `<Name>_A.json`, `<Name>_A_Halloween.json`, `<Name>_B.json`
and `Marmalade.json`. Each file holds layers and boxes in t-interactive-voxel/1 form, plus a `rig` object: each
part's pivot, parent and R15 joint name. Keeping the rig in the same file means d5-17 and voxlib never meet a file
without parts. The board's prototypes are not shipped: the world-builder builds from them once Aiden picks a direction.

## Rebuild

From anywhere:

```
python -P src/giant-pumpkin/meshy-folk/build.py <folder with the GLBs> [--blender <blender.exe>] [--work <folder>]
       [--only Hattie,Pip] [--no-bake] [--out <models folder>]
```

It bakes each GLB in headless Blender (`bake_character.py`), converts each person with `character.py`, writes the
models with their rigs, builds the cat (`marmalade.py`), and runs d5-17. `--no-bake` reuses the `.npz` bakes in the
work folder. `--out` writes the models somewhere else, so a rebuild can be compared before it replaces the repo's.
After report 203's fixes on 2026-10-21, d5-17 found 31 models with 0 overlaps, 0 Z-fights and 0 floaters, and the
layers now equal the boxes (see below).

- `bake_character.py`: a GLB becomes a fine solid voxel grid, 160 voxels tall, with the texture's colour on every
  surface voxel. It uses `tools/voxelize_mesh.py`'s own inside test and texture reading.
- `character.py`: splits the T-pose by bone region with planes through the landmarks. It rebuilds each R15 part
  solid in its own frame: a T-pose arm turns down 90 degrees, so its top side becomes its outer side. Colours snap
  to each person's palette. It also holds the hand rules: clean hands and boots, hats rebuilt by rule, props fused
  into a hand or the back, and the painted face.
- `frames.py`: the frame A and frame B part boxes and joints.
- `cast.py`: palettes, hats, Halloween costumes and props. The growers' shirts snap exactly to Content.FairFolk's
  `shirtHex`, because Drop 5's racers read them.
- `faces.json`: one face map per frame. `landmarks.json`: each person's T-pose landmarks, in unit-height space.
- `marmalade.py`: the cat, hand-built from Meshy's concept. Meshy's untextured mesh voxelized into a blob.
- `rig_render.py`: the board's offline renderer, which poses rigs about their joints. It reads a model's embedded rig
  and can make parts see-through (`alpha`).
- `pose_check.py`: the gap between a posed rig's parts, measured the way the world-builder's play kit measures it in
  Studio (`world/d413-91-folk-play-kit.luau`, `T.gap`), plus a sweep of shoulder raises.
- `proof_sheet.py`: before and after renders in the fitted wave and mid-stride, with red markers for an arm inside
  the head and a foot below the ground, and the faces.

## Report 203: fixes before the other nine are built

Report 199 built Theo in Studio and played him. Its findings changed every frame A rig and costume:

- **Feet 4 voxels long, not 5** (`frames.py` toe 0). The 1.25-long foot dipped 0.19 stud into the ground in the walk;
  today's MeshPart foot is 1.0 long. Report 199's replay of the real stride on a 1.0 foot reads -0.036, today's figure.
- **The jaw steps in from the shoulders** (`character.py` `jaw_rule`, `frames.py` `"jaw"`). Two kinds of voxel go:
  the head's outer column in its lowest 2 rows, and anything outside the head box sideways (hair, an ear, a beard) in
  its lowest 4 rows. On all ten face maps those cells are skin, hair or beard, so no feature is lost.
  - The upper arm's top stands 0.21 stud above the shoulder joint. A 2-stud head sits right on that line, so the wave
    and the head's turns swing the arm's top in under the head.
  - The wave used here: Roblox's keyframes (507770239) were not readable offline, so the wave is fitted to report
    199's four in-play minima on Theo (error 0.02 stud). `pose_check.py` measures the gaps the way the play kit does.
  - Across the ten best-fitting waves, the upper arm's worst overlap with the head is now -0.17 stud on all twenty
    rigs (it was -0.34 to -0.48). The waving forearm and hand clear the head and hat by 0.39 (it was 0.05 to 0.21).
  - At rest the arm and head are now 0.25 apart (they used to touch). Head turns with an idle sway overlap by 0.07
    (it was 0.08).
  - What still overlaps is the arm's own top. Cutting that row (`frames.py` `ua=(3.25, 4.0)`) closes it: the wave
    goes to -0.01 and the turns to +0.18. But it drops the arms 0.25 below the torso's top, a new shoulder shape, so
    it is left as an option (`games/giant-pumpkin/reports/v2/203-folk-renders/arm-cap-option.png`).
- **Layers equal boxes.** `character.py` and `marmalade.py` write the layers from the merged boxes, so d5-17, which
  reads layers, checks the shape that is built. The merge leaves out hidden inner voxels (up to 70 a rig) that no
  camera sees, and before this the layers still had them.
- **Face colours under the Bloom** (`cast.py` `FACE_CAPS`). The six palest skins go to a relative luminance of 0.55
  (they were up to 0.675). The eye whites and teeth (`W`) become a warm white at 0.69 (they were `#ffffff`, 1.0). That
  keeps them one OKLab lightness step (0.06) above the skin, so they still read as whites. Snapping keeps each
  texture's own skin, and only the colour written to the model moves (`palette_out`):
  - `W` `#ffffff` -> `#ded7cc`.
  - Theo and Rosie `#fccdb0` and `#f9c9ac` -> `#e9ba9e`.
  - Hattie `#f6c1a2` -> `#edb89a`.
  - Pip `#f7bc9f` -> `#f1b79a`.
  - The regular `#fac79e` -> `#ecba91`.
  - The child `#f6c3aa` -> `#ebb9a0`.
  - Fern, Mabel, Bert and the parent stay as they were, at luminance 0.12 to 0.46.
- **Plastic** for characters: the voxel README's rule 6. SmoothPlastic bleached the face and the dark trousers.

`games/giant-pumpkin/reports/v2/203-folk-renders/proof-sheet.png` shows Theo, Hattie and the child before and after
(render it with `proof_sheet.py <before dir> <after dir> <out dir>`).

## Meshy tasks

The GLBs are not in git. They are Meshy's output and were made with Aiden's credits (221 in all). Each one can be
downloaded again from its task. To rebuild, put them in one folder under these names: `Hattie.glb`, `Pip.glb`,
`Theo.glb`, `Fern.glb`, `Mabel.glb`, `Bert.glb`, `Rosie.glb`, `Board.glb`, `Parent.glb`, `Child.glb`,
`Marmalade.glb`.

| Who | Picture (nano-banana-2, t-pose, 6 credits) | Model (meshy-t2.5 smart topology, 15 credits textured) |
|---|---|---|
| Hattie | 01a15f6b-afbc-763c-a2fa-69705c8889c3 | 01a15f6d-4e9a-7763-8bd4-ce9ba99737b7 |
| Pip | 01a15f6b-b370-74af-8269-ed9958a81519 | 01a15f6d-51ce-770c-923f-5a962a7034a0 |
| Theo | 01a15f6b-b78e-76be-9646-c927dc5baa8a | 01a15f6d-5528-7131-8181-9a76866f1afa |
| Fern | 01a15f6c-dce5-70f7-b6b8-dd94223a1b78 | 01a15f6e-faad-76ac-b920-b9a1b546d311 |
| Mabel | 01a15f6c-dfae-772f-b7ba-d0c39a81acd6 | 01a15f6e-fdcd-76ac-9cff-02368c96ef1d |
| Rosie | 01a15f6c-e285-7618-94b1-9956dad2b419 | 01a15f6f-e435-7558-99ce-751b2a684776 |
| Bert | 01a15f6c-e54a-740a-9852-39aca3c9ebea | 01a15f6f-0105-72b5-a264-b93c1dd076a1 |
| The Records Board regular (Board) | 01a15f6d-1b99-70b0-9d0a-5926794f1fda | 01a15f6f-e77b-7012-9841-af244cabe998 |
| The parent | 01a15f6d-2102-76cc-8a80-3a5a0b08278e | 01a15f6f-ea83-7279-a751-18e101c82725 |
| The child | 01a15f6d-2411-775e-b2f7-ddfe8ea69174 | 01a15f6f-ed97-73b9-82eb-7cd842a41651 |
| Marmalade | 01a15f6d-26d2-7581-9b12-eaefa7399dca (no pose) | 01a15f6f-f054-76d6-9336-62ee04dc582b (untextured, 5) |

Meshy's 3D step dropped most of the hand-held props: Hattie's bell, Pip's sack, Rosie's can, Bert's mug, the
regular's notebook, the parent's basket and the child's pinwheel. Two that came through were rebuilt anyway: Theo's
clipboard, which Meshy held flat, is now held upright, and Fern's ukulele, which hung at her hip, now rides on her
back. All of these props are hand-built in `cast.py`. Mabel's rosette, Pip's seed packets and Theo's tape measure
come from the texture.

## Marmalade in Studio (the world-builder's run 2; report 200)

Aiden picked "alive" (2026-10-21): her tail flicks and she turns her head to you, in about 60 client lines in
FairLife's ambient loop. The world-builder places her and the scripter moves her, so both work from this contract.

**Model.** `Workspace.Map.Hub.SeedStall.Marmalade`, a Model with PrimaryPart `Body`. Its pivot is the model-space
origin: the bottom centre of her 10 x 10 voxel footprint. No scripts, no tags and no ProximityPrompt; the code finds her
by this path and skips her when she is missing.

**Parts.** Three UnionOperations named `Body`, `Head` and `Tail`, built from `models/giant-pumpkin/meshy-folk/Marmalade.json`
at scale 0.8 (0.2-stud voxels) in VoxelBuilder's union mode, with the file's palette (UsePartColor false, Plastic, like
the people's unions: the voxel README's rule 6). Model space: her face is -Z, her right side (the tail side) is +X, and y
0 is her base. Boxes at 0.8 (report 203 wrote her layers from these boxes; the boxes did not change, and the body's 46
hidden inner voxels were never built):

| Part | x | y | z | Voxels built, boxes |
|---|---|---|---|---|
| Body | -1.0 to 0.8 | 0 to 1.4 | -1.0 to 0.8 | 312, 21 |
| Head | -0.8 to 0.6 | 1.4 to 2.8 | -1.0 to 0.2 | 206, 32 |
| Tail | 0.6 to 1.0 | 0 to 0.4 | -1.0 to 1.0 | 20, 15 |

All three: Anchored, CanCollide false, CanQuery false, CanTouch false (a tap on her reaches the stall behind her),
CastShadow true. The Hub gains 3 parts, which offsets the 3 that the new rigs free.

**Pivots.** Two Attachments for the scripter. Each one's WorldCFrame is the model pivot times `CFrame.new(point)`, with no
turn of its own, so its LookVector is her front:

- `Head.NeckPivot` at model (-0.1, 1.4, -0.1): the head turns about this point's up axis. The head's bottom is the body's
  top (y 1.4), so a turn never cuts into the body.
- `Tail.TailPivot` at model (0.9, 0.2, 0.9): the base of the tail at her back. The tail lies along her right side, and
  it swings about this point's up axis, away from the body only.

**Where she sits.** On the counter's +Z end, facing the customers:
`CFrame.new(-39, 4, 5) * CFrame.Angles(0, math.rad(-90), 0)`. That covers world x -40 to -38 (the counter's full depth),
z 4 to 6, and y 4.0 to 6.8. The tail is toward +Z and the counter ends at z 7. The four display crates fill z -3 to 3.

- **Needs first:** the StallBody union still carries Drop 1's counter goods at that end, a crate and three seed packets
  in world x -40 to -39, y 4 to 6, z 3 to 6. Read 2026-10-21 by rays: they leave only the counter's front strip
  (x -39 to -38) free, 1 stud deep, and she is 2 deep. Clear that box from StallBody, for example with one
  SubtractAsync. The posts, side walls and counter are outside it. This leaves the part count unchanged.
- **Fallback with no union change:** the sign-and-roof top, `CFrame.new(-39, 12, 5) * CFrame.Angles(0, math.rad(-90), 0)`.
  Her front paws rest on the StallSign's top edge (x -39 to -38, y 12) and her back on the roof (x -40 to -39, y 12).
  She is harder to see while shopping there. This is the Game Master's choice.

**Proofs after placing.** GetPartsInPart on Body, Head and Tail meets nothing in `Workspace.Map`. Body's bottom is at the
surface's y (4.00, or 12.00 on the fallback). Her front is no further out than x -38.0. The ShopPrompt still opens the
stall from the CustomerMark.

## Marmalade_Walk (Drop 4.1.4 "Marmalade's rounds"; report 206)

Aiden, 2026-10-21: "Let's have him jump off the counter and walk around. Have him randomly come back to the shop owner
and be pet." Marmalade is "he" from now on. The board is `games/giant-pumpkin/art/board-cat/`; its `marks.json` holds the
marks, the three rounds, every pose and Pip's stroke, machine-readable.

**Model.** `models/giant-pumpkin/meshy-folk/Marmalade_Walk.json`, written by `marmalade.py --walk` (and by `build.py`).
The same head, face and palette as the sitting Marmalade, the eyes two voxels wide. 521 voxels, 74 boxes, d5-17
0/0/0. `marmalade.py <out>` still writes the sitting 3-part cat byte for byte. The rig is embedded under `rig`, in model
studs with y 0 at the paws and the origin at the four paws' centre; `rig_render.py` now reads 3-component pivots.

**Parts**, all UnionOperations built at 0.8 (0.2-stud voxels) in VoxelBuilder's union mode, Plastic, UsePartColor false:

| Part | Box at 0.8 (studs from his pivot) | Turns about (Attachment, no turn of its own) | Pivot at 0.8 |
|---|---|---|---|
| Body | x -0.7..0.7, y 0.8..1.6, z -1.1..0.9 | the hips: `Body.HipPivot` | 0, 0.8, 0.5 |
| Head | x -0.7..0.7, y 1.6..3.0, z -1.7..-0.5 | the neck: `Head.NeckPivot` | 0, 1.6, -0.7 |
| Eyes | x -0.5..0.5, y 2.2..2.4, z -1.5..-1.3 | moves with the Head | - |
| Tail | x -0.1..0.1, y 1.4..2.8, z 0.7..1.3 | its root: `Tail.TailPivot` | 0, 1.5, 0.9 |
| LegFL, LegFR | x -0.7..-0.3 / 0.3..0.7, y 0..0.8, z -0.7..-0.3 | the shoulders: `ShoulderPivot` | -0.5 / 0.5, 0.8, -0.5 |
| LegHL, LegHR | x -0.7..-0.3 / 0.3..0.7, y 0..0.8, z 0.3..0.7 | the hips: `HipPivot` | -0.5 / 0.5, 0.8, 0.5 |

Model space as everywhere here: -Z his front, +X his right. Every part Anchored, CanCollide, CanQuery and CanTouch false,
CastShadow true. No scripts, tags or prompts. The Eyes part is the green top row of each eye: UsePartColor true with the
fur's colour (#e8862c) closes them, and the dark row in the Head reads as the lid line.

**Where.** A template at `ReplicatedStorage.Assets.People.Marmalade`, pivoted on his seat (CAT_SEAT). The client clones
it into `Workspace.ClientFx.Cat` and moves it from the server's clock, so his 8 parts cost no Map part. Today's 3-part
`Hub.SeedStall.Marmalade` is parked whole for the undo: the Hub goes from 200 to 197 of its 205 line, and Drop 5's
three signpost boards (d5-74 STAGE_A_HELD) still fit. In the Map he would cost 8 parts (205 now, 208 with A16).

**Marks.** 21 Attachments tagged `CatMark`, each with a `MarkId`, under the floor parts (Hub.WestYard, Hub.GreenFloor)
and the Counter; WorldCFrame = the point and CFrame.Angles(0, rad(yaw), 0). The list (world studs, yaw) is in the
board's `marks.json` and its "Every mark in studs" table: CAT_SEAT, CAT_LOAF, CAT_LAND, CAT_TAKEOFF, CAT_A1-A7,
CAT_B1-B6, CAT_C1, KEEPER_LANE_HOME, KEEPER_LANE_END, KEEPER_PET.

**Proofs in Edit.** Each mark's floor ray lands at y 1.0 (the seat at 4.0). Each walk leg's corridor, 1.4 wide from
y 1.1 to 4.0, meets nothing but LanternPost_06 on the rub (A2 to A3, 0.7 studs: his flank brushes it). A clone at
CAT_SEAT, CAT_LAND and CAT_LOAF meets 0 Map parts (GetPartsInPart), then goes. d5-74 reads Hub 197. The undo is
digest-equal.
