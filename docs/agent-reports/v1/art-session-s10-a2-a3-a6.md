# Slice 10 A2, A3 (make_atlas) and A6: what the wardrobe-art session did (2026-11-12)

Spec: `reports/v1/roblox-architect-wardrobe-s10.md` (decisions 3, 4, 6, 10, 17; Build Order A2, A3, A6). Nothing was committed,
nothing touched Studio, nothing was uploaded. Paths below are relative to `T-Interactive/games/voxelwars/`.

## Files this session changed (for the commit)
- `tools/kit/make_wear.py`: +465 / -45 lines (git numstat).
- `tools/models/make_atlas.py`: +390 / -0 lines.
- `art/kit/wear/{hats,capes,outfits}/wear-*-manifest.json`: the A2 run. Insertions only (+2036 lines, 0 removed).
- `art/kit/fx/mythic/hosts-r2/` (new, 9 files): A6. All of `art/kit/fx/` is still untracked.
- Not mine: `reports/v1/luau-scripter-s10-a4-1.md`.

## A2: make_wear.py (decisions 3 and 4)
- `--boxes-only` rebuilds geometry only (build_wear, export_parts, hinged_parts) for whole families.
  - It writes `meshBoxes {mesh: {size, centre}}` right after `items`, and `items[g].pixelSha1` right after `pngSha1`.
  - The boxes use the seat frame and 4 decimals. No mesh has vertices off its faces.
  - Every manifest write now carries both fields, through one helper (`with_wear_fields`): a full run, `--merge` and
    `--boxes-only` all give the same bytes.
- Refusals: exit 6, and nothing is written for any family unless every family passes all of these:
  - the manifest re-serialises to its own bytes;
  - the pieces, their order and their triangles match;
  - every mesh list equals `pieces[].meshes`;
  - each piece's union of mesh boxes is within 0.001 of its size and centre;
  - each item PNG still has its pngSha1;
  - each sheet's pixels read back to the painter's pixelSha1, so the reader and the painter agree;
  - each item FBX read back holds exactly its meshes, at their boxes within 0.001;
  - the manifest without the two fields equals the file on disk byte for byte.
- `--only` with the default output: exit 5, nothing written, unless `--merge` or `--out <folder>` is given. Passing `--out`
  set to `art/kit/wear` itself is also refused.
- `--only <group> --merge`:
  - keeps the group's cell and sheet number;
  - writes only `items/<group>.png` and `.fbx`;
  - replaces the group's rows in place in the manifest (pieces, cells, items, layouts, meshBoxes) and in the checks file;
  - recomputes every pass and the summary;
  - never writes a sheet or the family FBX;
  - records `"sheetsLag": [<group>]`.
  It refuses (exit 5) a group the manifest lacks, a manifest without meshBoxes, and `--stills`, `--draft`, `--coarse`,
  `--no-outfit-checks` and `--with-retired`. Every family's base is checked before any family is built.
- The freeze reads `art/kit/wear/uploaded-wear.json` (decision 3 schema). It covers every top-level entry whose `file` is an
  item image this run writes, skipping `retired` and `note`. On a pixel change it exits 4 before that family writes anything.
  Sheets are no longer frozen.
- Exit codes: 2 a check failed, 3 check 16, 4 the freeze, 5 a refused switch, 6 a `--boxes-only` mismatch.

### The run (from `T-Interactive/games/voxelwars`)
```
"/c/Program Files/Blender Foundation/Blender 5.1/blender.exe" --factory-startup --background --python tools/kit/make_wear.py -- --family all --boxes-only
```
- **Result:** exit 0 in 17 s. 166 meshBoxes (hats 24, capes 102, outfits 40) and 38 pixelSha1 (16, 14, 8).
- **Accuracy:** the worst union is 0.0001 off; the worst FBX read-back is 0.0001 off. The 44 frozen gear files are unchanged.
- **sha1 list of art/kit/wear:** 412 files before and 412 after. Exactly 3 changed:
  - hats manifest `61d19937…` → `c5ed65ad…`
  - capes manifest `3a56130c…` → `018a885d…`
  - outfits manifest `ade03db0…` → `6d12a945…`
- **Repeatability:** a dry run into scratch gave the same bytes, and a rerun on the new manifests is idempotent (same bytes).
- **Refusals** (each exits 5 and writes nothing):
  - `--only W1_Hat_AcornCap`;
  - the same with `--out` set to the default folder;
  - `--boxes-only --only`;
  - `--merge` without `--only`;
  - `--merge` before the boxes existed.

  art/kit/wear was byte-identical to the start list after all five.
- **Negative tests** on scratch copies (each exits 6 and writes nothing): one added space, a piece size 0.01 off, a reordered
  mesh list, a swapped item PNG, and a swapped item FBX.
- **Merge tests** on scratch copies:
  - Groups: W1_Hat_AcornCap, W0_Cape_Starfall, and W1_Outfit_Knight_SquiresGambeson with all four outfit checks.
  - Each exits 0, and the item PNG is byte-identical.
  - The manifest equals the original except `sheetsLag`, and the checks file is identical.
  - The item FBX bytes differ only in Blender's export timestamp: vertices, loops, UVs and placement are bit-identical.
- **Freeze tests:** a wrong uploaded sha1 exits 4 with nothing written, both in a merge and in a full hats run. The right sha1
  passes, and a `retired`-only entry is skipped.

### Hinge faces (decision 10, tolerance 0.05): all 14 capes inside
Each RowN pivot was measured against RowN's box top face. Every pivot is inside its row's Z extent (0 outside).
- 10 capes have a worst gap of 0.0144: Red, Autumn, Knight, Emerald, Starfall, Starter, PlaidCloak, Thunder, Void, Patchwork,
  Frost.
- Banner and Champion: 0.0145.
- Phoenix: 0.0029.

The per-row gaps run 0.005 → 0.0144 from Row1 down to Row5. No cape needs a data fix.

## A3: make_atlas.py `VW_ATLAS_WEAR=1` (decision 17)
- Reads `art/kit/wear/*/items/<group>.fbx` and `.png` (each checked against pngSha1) and starts from atlas-v5.png, which it
  never writes.
- Writes atlas-v6.png, icons-v6.json and atlas-v6-proof.png to art/icons, or to `VW_ATLAS_OUT=<folder>` for a test.
- It stops with exit 2 and writes nothing if:
  - the cells are not 12 live + 26 new + 8 titles;
  - a new cell overlaps a used one or is not empty in v5;
  - an item file is not the manifest's;
  - any pixel outside the 46 cells differs from v5 (checked in memory, then again on the file read back before it replaces
    the target);
  - atlas-v5.png changed during the run.
- **Test command:**
  ```
  VW_ATLAS_WEAR=1 VW_ATLAS_OUT=<scratch> blender --factory-startup --background --python tools/models/make_atlas.py
  ```
- **Test result:** exit 0 in about 11 s.
  - 46 cells changed: 12 live, 26 new, 8 titles. 0 other pixels changed.
  - 188 of 256 cells used.
  - Pixel sha1 `e5e06ad4…`, identical over two runs (files byte-identical).
  - art/icons unchanged (272 files).
- **Negative tests:** a title key that clashes with v5, and a swapped item PNG. Each exits 2 and writes nothing.
- **Proof sheet:** `atlas-v6-proof-test.png` in this folder. The scratch copy is at
  `C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\0f3350b1-f353-4233-9f9d-5b1540d9b125\scratchpad\s10\atlas-run1\atlas-v6-proof.png`.
  `icons-v6-test.json` (the cell table luau-scripter needs for KIT_CELLS) is also in this folder.
- **New cells:** they start at (640, 576) in reading order: the 11 hats, then 7 capes, then 8 outfits in manifest order, then
  the 8 titles in class order. They end at (704, 704). Every v5 position is kept.
- **Looks:**
  - Hats are shown alone from the front.
  - Capes are shown alone from the back.
  - Outfits are on the rig in rest pose, Skin_Default, head to feet. This is my pick; they are narrow at 64 px. Framing the
    upper body instead is a one-line change.
- **Kit title badges (my proposal):** the Starter title's ribbon (make_voxels.banner, the same palette shading) in the class's
  Look band colour, with a class glyph.
  - Glyphs: fist, hammer, lamp flame, arrow, sword, leaf, plus, tower shield.
  - The glyph is in the Starter's gold where it has contrast ≥ 2.0 on the ribbon. On Builder, Scout, Knight and Medic it is the
    ribbon's deep shade instead.
  - The badges come from an in-memory palette, so make_voxels' frozen.json is never written.
  - **Control:** Cos_Title_Starter drawn this way matches its v5 cell within 1/255.
- art/icons/atlas-v6.png has not been written. The real run waits for the W yes.

## A6: the four Mythic hosts (board issue #1)
- **Where:** re-copied from the committed `items/` (equal to HEAD 05014ec5) into `art/kit/fx/mythic/hosts-r2/`:
  - the 4 item FBX and PNG files;
  - a `hosts-manifest.json` with the piece rows, the meshBoxes, and the hinged and spin rows.
  The round-1 copies in `hosts/` are not overwritten, because `art/kit/fx/frozen.json` pins them with the approved effects.
  `make_fx_tex.py -- --frozen all` still reports 73 and 70 files UNCHANGED.
- **The approved effects still fit the round-2 models.** Each round-2 piece has the same offset, size, centre, triangles,
  drape pivots and spin row as the round-1 host the frozen envelopes were computed from.
- **For Slice 11:** `mythic-fx-spec.md`'s "MeshPart-relative" column uses the whole-piece centre and no turn. It does not fit
  the Slice 10 parts, which world/46 places at each mesh's own box centre with a half turn.
  - hosts-r2 records each attachment's `partLocalPos` on its Shell or RowN part: `(cx - x, y - cy, cz - z)`, with Orientation
    (0, 180, 0) before the spec's tilt.
  - Example: Prism Halo's Mythic_Orbit sits at y 0.265 on Shell, where the spec column says 0.0072.
- The four Legendary hosts (`art/kit/fx/legendary/hosts/`) are round-1 cape copies in the same state. I did not touch them.
