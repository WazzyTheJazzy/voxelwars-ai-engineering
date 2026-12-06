=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 2, Slice 10 (R2-S10-SKINEDGE)
Studio: 0b1ae3b9-4bb5-465e-8a05-25b5131dc1da (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-s10-skinedge-prep.md
Architecture: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-s10-handend.md (fix 3)
Mode: B targeted fixes (offline prepare only; nothing applied to Studio or the repo)
Task: Prepare the half-art-pixel Skin crop inset for R2-S10-SKINEDGE: new Sources, multi_edit lists, numbers, and a check of every consumer.

## In short

- **Nothing was applied.** Studio was used read-only: hash checks, `script_grep`, and one pure-math `execute_luau` that created no instances. Studio is unchanged; the end-of-run re-hash at 17:26 UTC still equals the mirror.
- **4 scripts are prepared:** SkinLayout, MetaConfig, CharacterSkin and TrainingHarness.
  - **Variant A** is exactly as specified: the inset applies to kind "Skin" only.
  - **Variant B** changes only CharacterSkin: every layer takes the inset. **I recommend B** (issue #1): with A, a chosen Eyes overlay no longer lines up with the eyes baked into the skin.
- **A regression from this morning's R2-S10-HANDEND fix 1:** VoxelTest **C81 fails** now, because the first-person fist no longer has a Bottom Texture (issue #2). The fix for it is in this set.
- **Gate preview** (mirror-gate on a scratch copy of the mirror with these files swapped in): **PASS, totals clean** for both variants. Selene 0 and StyLua 0 on every new file.

## Files

Scratch root: `C:/Users/aiden/AppData/Local/Temp/claude/d484e2d0261e8c84/4ea8ef1c-fa61-4962-8ab1-cd1b133fce43/scratchpad/s10-skinedge/`
- `new/SkinLayout.luau`, `new/MetaConfig.luau`, `new/CharacterSkin.luau` (variant A), `new/TrainingHarness.luau`
- `edits/SkinLayout.json`, `edits/MetaConfig.json`, `edits/CharacterSkin.json` (A), `edits/TrainingHarness.json`, `edits/summary.json`
- `alt-all-layers/new/CharacterSkin.luau` and `alt-all-layers/edits/CharacterSkin.json` (variant B)
- `orig/`: the four starting Sources. `calc/`: the number, registration and edit-list scripts.

**Starting point proved.** Each of the four target Sources, plus ViewModel and TrainingProbe, had the same bytes and djb2 in Studio (read-only `execute_luau`), in the mirror file and in `.mirror-manifest.json` (mirrored 16:52:08 UTC):

| Script | bytes | djb2 |
|---|---|---|
| SkinLayout | 5587 | 385025030 |
| MetaConfig | 115960 | 1325207721 |
| CharacterSkin | 15312 | 1246779321 |
| TrainingHarness | 159243 | 2799381622 |
| ViewModel | 22181 | 3292014695 |
| TrainingProbe | 93630 | 2282731930 |

**Each edit list was checked offline:**
- applied in order to the current Source, with each `old_string` occurring exactly once at its turn;
- the result equals the new Source byte for byte;
- no list has more than 2 edits.

## SCRIPTS CREATED:
- None

## SCRIPTS MODIFIED: (prepared, NOT applied; line counts follow the manifest's convention)
- ReplicatedStorage.Shared.SkinLayout (ModuleScript, 156 -> 174 lines; 5587 -> 6489 bytes; djb2 385025030 -> 3551374074). Two changes [surgical, 2 edits]:
  - It gains `SkinLayout.CellPixels = 16`, next to CellsPerRow. Every kind's cells are 16 art px: the skin atlas is 128/8, the hair strip 96x16, eyes and band 16x16.
  - `Crop(region, faceSize, insetPixels: number?)`:
    - With no usable inset, it returns the current four expressions unchanged.
    - Otherwise it uses the reviewer's formula: span = 1 - 2*inset/CellPixels, tile = faceSize*n/span, offset = (c + inset/CellPixels)*tile/n.
    - "No usable inset" means `not (inset > 0 and inset*2 < CellPixels)`: nil, 0, negative, NaN, or an inset that leaves no cell.
- ReplicatedStorage.Shared.MetaConfig (ModuleScript, 3410 -> 3412 lines; 115960 -> 116082 bytes; djb2 1325207721 -> 366558251). New row `Character.SkinCropInsetPixels = 0.5`, placed after `ZIndex`, with a one-line comment that names R2-S10-SKINEDGE [surgical, 1 edit].
  - The mirror has no "huge" flag. Even so, MetaConfig is the second-largest Shared module, so the edit is one 2-line insertion.
  - It stays well under the 200,000-character Source write limit.
- StarterPlayer.StarterPlayerScripts.Controllers.CharacterSkin (ModuleScript, 450 -> 454 lines) [surgical, 2 edits]:
  - **Variant A**, `new/` (15568 bytes, djb2 230669273):
    - adds `local SKIN_CROP_INSET: number = LOOKS.SkinCropInsetPixels`;
    - paintLayer sets `local inset = if kind == "Skin" then SKIN_CROP_INSET else nil` once and passes it to `SkinLayout.Crop`.
    - Hair, Band and Eyes get nil, which is the unchanged path.
  - **Variant B**, `alt-all-layers/` (15582 bytes, djb2 596731870): every layer passes `SKIN_CROP_INSET`.
- ServerStorage.VoxelTest.TrainingHarness (ModuleScript, 4828 -> 4833 lines; 159243 -> 159608 bytes; djb2 2799381622 -> 1632322284). Studio-only [surgical, 2 edits]:
  - It requires `Shared.SkinLayout`.
  - C81's fist check now handles a missing Bottom Texture:
    - if `SkinLayout.IsHidden("Right Arm", Bottom)`, no Texture is right;
    - if the Bottom is not hidden, a missing Texture fails with "the fist has no skin Texture";
    - when a Texture exists, the old `fistFirstV < FIST_SKIN_FROM` test is unchanged.
  - The file stays under the 200,000-character limit (about 40k left).

All five new Sources:
- have `--!strict` on line 1, LF line endings, and no new globals;
- have no added line over 100 columns;
- pass StyLua 2.5.2 `--check` with the game's `stylua.toml` (the repo's `T-Interactive/pipeline/vendor/stylua.exe`);
- pass Selene 0.29.0 with the roblox std (0 findings; I checked that Selene does flag an unused or undefined variable).

## REMOTES:
- None

## INTERFACE CONTRACT: (mode B)
- N/A
- Config key: `Config.Meta.Character.SkinCropInsetPixels = 0.5` (art px). CharacterSkin is its only reader.

## INSTANCES CREATED:
- None

## ASSETS USED:
- None

SCHEMA MODULE: N/A (no saved-data change; the schema-guard preview shows version 3 and the same hash ac396a5502ad4479)

## FIXES APPLIED: (prepared, not applied)
- #1 [LOW] R2-S10-SKINEDGE: the inset in ReplicatedStorage.Shared.SkinLayout, MetaConfig and CharacterSkin, as described above.
  - VERIFIED (offline): the edit lists reproduce the new Sources exactly.
  - With no inset, the result is identical to today's for all 36 rig faces. I checked this both in Python float32 and in Studio Luau with a pure-math chunk: 36 of 36 identical.
  - The reviewer's single-path formula would also have been identical for every face in this game, since the sizes are multiples of 3/16 and n is 1, 6 or 8. The early return makes that hold whatever the sizes are.
  - An inset of 8 or NaN falls back to the whole cell (checked in Studio).
- #2 [MEDIUM] the regression from HANDEND fix 1, in ServerStorage.VoxelTest.TrainingHarness C81.
  - VERIFIED (offline): the edit list reproduces the new Source.
  - The fix is a reading of the code. Neither the failure nor the fix was run in play (this run allows no play session).

## Numbers for the record (inset 0.5 art px = 2 px of the 512-px upload)

**Right Arm side face, 0.75 x 2.25 studs.** The example is Front, cell (7,1). All four side cells sit at cy=1, so Left, Right and Back differ only in OffsetStudsU.

| | StudsPerTileU | StudsPerTileV | OffsetStudsU | OffsetStudsV | Upload rectangle | Cell |
|---|---|---|---|---|---|---|
| Before | 6 | 18 | 5.25 | 2.25 | x [448, 512) y [64, 128) | the whole cell |
| After | 6.4 | 19.2 | 5.625 | 2.475 | x [450, 510) y [66, 126) | 2 px inside every edge |

- Stored as float32, the after values are 6.4000001, 19.2000008, 5.625 and 2.4749999.
- The other side faces, after: Left (4,1) OffsetStudsU 3.225, Right (5,1) 4.025, Back (6,1) 4.825.

**Head front face, 1.5 x 1.5 studs, cell (1,1).**

| | StudsPerTile U / V | OffsetStuds U / V | Upload rectangle |
|---|---|---|---|
| Before | 12 / 12 | 1.5 / 1.5 | x [64, 128) y [64, 128) |
| After | 12.8 / 12.8 | 1.65 / 1.65 | x [66, 126) y [66, 126) |

**Mip levels, bilinear.** The margin is the distance from the drawn edge to the cell boundary, in texels of that mip. A margin of at least 0.5 texel reads nothing from the next cell.

| Mip | Size | Margin | Weight read from the next cell |
|---|---|---|---|
| 0 | 512 px | 2 texels | 0 (today: 0.5 at the edge line) |
| 1 | 256 px | 1 texel | 0 |
| 2 | 128 px | 0.5 texel | 0 (the limit: the edge sample sits on the edge texel's centre) |
| 3 | 64 px | 0.25 texel | 0.25 |

- At mip 3 a texel is 2 art px, and the edge line is under a pixel on screen.
- The same holds for every Skin face, the Head front included.

**First-person arm (ViewModel.cropArm).** The arm is 0.135 x 0.576 x 0.135 studs. Each side face then gets two crops in sequence:
- SkinLayout's 0.5-px inset;
- the side branch's `StudsPerTileV *= 1.05; OffsetStudsV *= 1.05`. This keeps the start of V and shortens the span to 1/1.05.

Front, cell (7,1):

| | StudsPerTile U / V | Offset U / V | Art px shown (cell is 0-16) |
|---|---|---|---|
| Today | 1.08 / 4.8384 | 0.945 / 0.6048 | U [0, 16], V [0, 15.238] |
| After | 1.152 / 5.16096 | 1.0125 / 0.66528 | U [0.5, 15.5], V [0.5, 14.786] |

- Today the sides and the top edge sit on the cell boundary; only the hand end is 0.762 px in.
- After, the top is 0.5 px in, the hand end 1.214 px in and the sides 0.5 px in: **inside the cell with both insets together.**
- The first-person arm's side edges improve too.

**The dormant Bottom branch.** It no longer runs, because SkinLayout.Hidden gives the arm Bottoms no Texture. If it ran again, it would show U [1.25, 14.75] and V [6.125, 14.75], which is past the 5 sleeve rows and inside the cell. Its `fistFirstV` would be 0.297852, against FIST_SKIN_FROM 0.289063, so it would pass.
- **Keep the branch.** It is harmless, and it is right again if the Hidden entry is ever removed (for example after the reviewer's art fix 2).
- **A comment would help** (issue #3). It is only a comment, so I left ViewModel out of this set rather than add a file to the publish.

## Consumers of Skin Texture crops (task item 3)

**Everything paints through CharacterSkin.** `SkinLayout.Crop` has one caller, `CharacterSkin.paintLayer` (mirror grep and Studio `script_grep`). Its paint function clears the VW_Skin Textures and repaints them, so clones that copied old Textures get the new crop. The rig paths:
- Players, bots, NPCs and statues: all come from `CharacterRig.Build`, tagged VW_Rig, and are tracked by CharacterSkin.
  - Players: `InstallStarterCharacter`.
  - Bots: BotService:346.
  - NPCs: ShopService:78.
  - Hub statues: LeaderboardService:279, with Statue = true.
- Local clones painted with `CharacterSkin.Apply`:
  - RigPreview:126, 163, 293;
  - WardrobeStage:488, 499, 504;
  - MetaUI:969;
  - ViewModel:304, which then runs cropArm.

**Nothing else builds a Skin Texture.** `Instance.new("Texture")` appears in the mirror only in CharacterSkin and BlockCube (block faces). Outside the mirror it appears in `world/10_zones_core.luau` (zone ground), `art/textures/apply-materials.luau`, `tools/skins/make_apply_chunks.py` (BlockFaces templates) and `art/skins/check-skin-debug.luau` (the debug rig).

**Checks that read values on character rigs:**
- **TrainingHarness C81, via TrainingProbe:926 (`fistFirstV`).**
  - Not affected by the inset: it would still pass.
  - **Broken since HANDEND fix 1, so it is fixed in this set (#2).** TrainingProbe needs no change: it already leaves `fistFirstV` nil when there is no Bottom Texture.
- **WardrobeProbe:2085-2100 and :2238-2250.** These count VW_Skin Textures by name, ZIndex and face. They are unaffected: the inset changes no counts.
- **No other check is affected.**
  - In the VoxelTest harnesses and Probe controllers, every other Texture check is on chests, block cubes or arena faces.
  - CutsceneProbe, GearHarness, KitArtHarness and WearHarnessMarks build rigs but read no skin Texture values.
  - No harness counts 31 or 29 skin Textures.
  - In `world/*.luau`, the StudsPerTile checks are arena block textures only.

**Tools:**
- `tools/skins/make_apply_chunks.py` needs no change. It writes MaterialVariants, the BlockFaces Texture templates (StudsPerTile 3, offset 0) and the Decal carriers, with no skin crop math.
- **The Skin_Debug rig (`art/skins/check-skin-debug.luau`) needs no code change.**
  - It builds its own exact-cell crops and does not call SkinLayout.
  - Its proof is about orientation and cell choice, which the inset does not change. Exact cells are the right tool for it, since an inset would trim half of each 1-art-px corner mark.
  - Its header line "cropped exactly as SkinLayout will" now means SkinLayout with no inset (issue #4).
- `tools/skins/make_skins.py` renders previews from the art and models no Texture crop, so it is unaffected.

## How to apply (after review; Aiden publishes on sight)

**Order:** MetaConfig, then SkinLayout, then CharacterSkin (A from `edits/`, or B from `alt-all-layers/edits/`), then TrainingHarness (independent and Studio-only). Use one `multi_edit` per script, with the JSON edits as given.

**Any order is still fail-safe:**
- A nil inset gives the exact crop.
- The old `Crop` ignores a third argument.
- Applying MetaConfig first only keeps Script Analysis from warning that the key is unknown.

**Read-back after each write:** the bytes and djb2 must match the values above, and line 1 must still be `--!strict`.

**Then:** re-mirror, run mirror-gate, and do the in-play checks under "Not confirmed".

**Live impact:** this is shared and client code with no Theme.KitArt gate, so every rig changes on the next publish. That matches the fix-1 decision (the defect is live).

## VERIFICATION:
- [ ] Every script read back after writing.
  Nothing was written to Studio (prepare-only). Instead: the edit lists reproduce the new Sources byte for byte offline, line counts were computed, and line 1 is `--!strict` in every new Source.
- [x] Remote cross-reference: no remote is touched (R1 n/a).
- [x] ProcessReceipt untouched; no purchase code (R2 n/a). ProcessReceipt assignments: not changed.
- [x] Handlers: none added or changed (E5, R3 n/a).
- [x] No DataStore code touched (E4 n/a). SCHEMA_VERSION: N/A (the schema-guard preview is unchanged).
- [x] No magic numbers: 16 is `SkinLayout.CellPixels` and 0.5 is `Meta.Character.SkinCropInsetPixels`. No loadstring (E3). No permission flag (E2).
- [x] Starting state proved: Studio Source bytes and djb2 equal the mirror and the manifest for all 6 files read, at the start and again at the end (17:26 UTC).
- [ ] get_console_output: not run.
  Nothing was written to Studio. StyLua and Selene are clean, and the mirror-gate preview passed with totals clean.

## ISSUES:

#1 [LOW]: With a Skin-only inset (variant A, as specified), the overlays stop lining up with the skin
- **Location:** StarterPlayer.StarterPlayerScripts.Controllers.CharacterSkin, paintLayer (`new/CharacterSkin.luau`).
- **Expected:** the layers stay on the same art pixels.
- **Actual:** the inset Skin shows art px 0.5-15.5 across each face, while the Hair, Eyes and Band layers show 0-16. Skin features therefore spread outward from the face centre by up to 0.5 art px relative to the overlays.
- **Measured on the art:**
  - Eyes overlays: the eyes baked into every skin show **0.4 art px (0.0375 studs)** of white past the outer side of each chosen Eyes overlay.
  - Below each eye there is a **0.13 art px (0.0125 studs)** strip of baked eye, which is the default purple iris #4b3b9b under the chosen iris. That is 1.1% of the Head front face, for all 5 Eyes rows.
  - Hair overlays expose no baked hair: every baked-hair boundary lies on the outer side of the face centre, so the baked hair shrinks under the overlay.
  - Band edges move up to 0.5 art px against the torso art.
- **Impact:** a hairline on the face of any look with non-default eyes, seen close up (the Locker and WardrobeStage previews). It is about the size of the defect being fixed, but on the face.
- **Fix:** luau-reviewer to judge, then the Game Master picks.
  - **Recommended: variant B** (`alt-all-layers/`): every layer takes the same inset. Every kind's cells are 16 art px, so the layers line up exactly, and B also removes the hair strip's own bleed between its cells.
  - Variant A is the task as written.

#2 [MEDIUM]: VoxelTest C81 fails since R2-S10-HANDEND fix 1 (from reading the code; not run)
- **Location:** ServerStorage.VoxelTest.TrainingHarness, CHECKS.C81, line 2842 (`client.fistFirstV`, from TrainingProbe:926).
- **Expected:** a fist with no Skin Texture on its hand end passes, because the bare part's skin tone shows there.
- **Actual:** SkinLayout.Hidden gives the first-person Right Arm Bottom no Texture, so `fistFirstV` is nil. `(nil or 0) < 0.289` then records "the fist shows sleeve: 0.000".
  - The HANDEND review said fix 1 "breaks no check"; it missed this one.
- **Impact:** Studio-only. C81 reports a false failure on correct behaviour, which hides real swing or rest regressions in the same check.
- **Fix:** luau-scripter, prepared in this set (`edits/TrainingHarness.json`). It can ship on its own; it does not change live behaviour.

#3 [LOW]: ViewModel.cropArm's Bottom branch is dormant
- **Location:** StarterPlayer.StarterPlayerScripts.Controllers.ViewModel:277-293.
- **Expected:** a reader can see that the branch does not run.
- **Actual:** the arm Bottom gets no Texture (SkinLayout.Hidden), so the branch never runs. It is harmless, and its numbers stay inside the cell with the inset.
- **Impact:** none for players.
- **Fix:** luau-scripter, at the next ViewModel edit. Keep the branch and add a comment such as: "-- Dormant while SkinLayout.Hidden keeps the arm's hand end bare (R2-S10-HANDEND); runs again if that entry goes."

#4 [LOW]: The check-skin-debug.luau header is now approximate
- **Location:** `art/skins/check-skin-debug.luau:2-3`.
- **Expected:** the header describes the crop accurately.
- **Actual:** "cropped exactly as SkinLayout will" is now true only of SkinLayout with no inset.
- **Impact:** none. The debug proof should keep exact cells.
- **Fix:** experience-designer, at its next edit: add "(SkinLayout without its Skin inset)".

**Not confirmed** (it needs Studio play, which this run did not allow):
- That the hairline is gone up close from below on both arms, bare and with the Knight outfit.
- The Head front with non-default eyes in the Locker preview (to judge A against B).
- The first-person arm.
- A C81 run.
- Anisotropic filtering at grazing angles. Viewed from below, the side faces are at a grazing angle, and its taps along the long axis can reach past a 2-texel margin. **Only the in-play look proves the fix.**

## WAITING ON AIDEN:
- None

TOTAL: 4 scripts prepared (5 Sources counting variant B), 8873 lines after the change (174 + 3412 + 454 + 4833); none applied
READY FOR REVIEW
