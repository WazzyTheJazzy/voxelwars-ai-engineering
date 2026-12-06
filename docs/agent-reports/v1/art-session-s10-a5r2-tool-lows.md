# Slice 10 A5 round 2: the six tool LOWs in make_wear.py and make_atlas.py (2026-11-13)

**Inputs:**
- The review: `reports/v1/luau-reviewer-s10-a5r2-tools.md` (VERDICT: PASS, LOW 1-7).
- The bug: buglist R2-S10-TOOLS-LOWS.

LOW 6 was the Game Master's (amendments G2 and G3). My notes on G2 and G3 are at the end.

**What this round did not do:**
- nothing committed or staged;
- no Studio, no uploads;
- no file touched except the two tools.

Paths are relative to `T-Interactive/games/voxelwars/`.

## Files changed
`git diff --numstat HEAD` (HEAD ecde5e48; both tools are unchanged since c618ec6e):
- `tools/kit/make_wear.py`: +34 / -20
- `tools/models/make_atlas.py`: +20 / -5

Both files are LF only (0 CR) and parse. make_atlas is pyflakes-clean. make_wear has the same 8 pyflakes warnings as at
c618ec6e, all in code this round did not touch.

## What changed
Each fix is the review's replacement code, pasted as given, plus the docstring text it asked for.

| LOW | Fix |
|---|---|
| 1 | `args()` refuses a value switch whose value is blank (`a[i+1].strip()`) and an `--only` of commas alone (exit 5). The docstring and the args() doc say so. |
| 2 | `uploaded_entries()` now keeps every value except `retired` and `note`. `frozen_items()` takes entry objects only. `freeze_items()` refuses an entry keyed by one of this run's groups that is not an object (a bare id, null), writing into art/kit/wear (exit 4). The docstring says so. |
| 3 | In `main_wear`, once IconAtlasV6 is retired (no top-level entry, a retired history), a run into art/icons without VW_ATLAS_KEYS stops (exit 2). In `main()`, VW_ATLAS_ONLY or VW_ATLAS_GEAR set with VW_ATLAS_WEAR=1 stops (exit 2). Both are in the docstring. |
| 4 | The replace order is now the proof, then icons-v6.json, then atlas-v6.png last. The comment and the docstring (which also covers exit 3) say so. |
| 5 | `freeze_due()` applies the keyed-by-group test only when writing into art/kit/wear, matching freeze_items. The module docstring's pre-check sentence says so. |
| 7 | `cells ={g:` is now `cells = {g:`. |

## Tests: commands and exits
- **Scratch folder:** `C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\0f3350b1-f353-4233-9f9d-5b1540d9b125\scratchpad\s10a5\`. It holds:
  - the runners `r2-wear.sh` and `r2-atlas.sh`, which use `mk.sh`'s `real`, `runw`, `runa` and `reala`;
  - the harnesses `wear_test.py` and `atlas_test.py` from round 1;
  - the new `dispatch.py` and `holder.py`;
  - every `r2*.log` and every `.pre`/`.post` sha1 list.
- **Every Blender run:** `"C:/Program Files/Blender Foundation/Blender 5.1/blender.exe" --factory-startup --background --python-exit-code 1 --python <tool or harness> -- <switches>`.
- **After every run:** each line was followed by a check that art/kit/wear (412 files) and art/icons (272 files) still matched the start lists. Every check held.

### make_wear, real tree (the tool itself)
| Test | Switches | Exit | Result |
|---|---|---|---|
| r2w1 | `--family all --boxes-only` | **0** | 166 meshBoxes and 38 pixelSha1; all 14 capes inside 0.05; frozen files 44, changed []. **0 files changed**, `git status` clean. |
| r2w11a | `--family hats --only ""` | **5** | no value or a blank one |
| r2w11b | `--only , --merge` | **5** | "--only ',' names no group or key" |
| r2w11c | `--out ""` | **5** | blank value |
| r2w11d | `--family hats --only " " --merge` | **5** | blank value |
| r2w11e | `--family hats --only " , " --merge` | **5** | the name check: "--only names [' ', ' '], which no family of this run (hats) builds" |
| r2w11f | `--body "" --boxes-only` | **5** | blank value |
| r2w11g | `--family "" --boxes-only` | **5** | blank value |
| r2w1b | `--family all --boxes-only` (last run of the round) | **0** | 0 files changed |

### make_wear, harness on scratch copies (`wear_test.py`; OUT_ROOT and uploaded-wear.json in the copy)
| Test | uploaded-wear.json / switches | Exit | Result |
|---|---|---|---|
| r2w12 | `"W1_Hat_AcornCap": 12345`; `--family hats --only W1_Hat_AcornCap --merge --out <copy>` | **4** | "its uploaded entry is 12345, not an entry object"; nothing written |
| r2w13 | `"W1_Hat_AcornCap": null`; same switches | **4** | "its uploaded entry is None, not an entry object"; nothing written |
| r2w14 | `"W0_Cape_Starfall": 7` plus the hat's right entry; `--family hats --only W1_Hat_AcornCap, --merge` (trailing comma) | **0** | merged, "1 uploaded item images unchanged". The item PNG and the checks file are byte-identical to the committed ones; the manifest differs only in `sheetsLag`, the FBX in its export stamp. So a trailing comma still runs, and another family's bare id does not block hats. |
| r2w15 | the right hat and cape entries; `--family all --only W1_Hat_AcornCap,W0_Cape_Starfall --merge` into the copy (= art/kit/wear) | **0** | "freeze pre-check: ['capes'] …", which passed in 7 s. The manifests differ only in `sheetsLag`; the PNGs and checks files are unchanged. |
| r2w16 | the same uploaded file, the same `--only`, `--out <another scratch folder>` (non-merge) | **0** | **0 pre-check lines**: capes was built once. 12 files written into the scratch out folder; the freeze copy is unchanged. |
| r2w4 | the hat entry with a wrong sha1; relative `--out wc-q4` (cwd = scratch) | **4** | nothing written (round-1 case, re-run) |
| r2w5 | no sha1 | **4** | nothing written |
| r2w6 | a misspelled file | **4** | nothing written |
| r2w7 | no file | **4** | nothing written |

### make_atlas
Every run below except r2a1 uses `atlas_test.py`, on scratch trees laid out like the game folder. "Retired" means an
uploaded-wear.json with no top-level IconAtlasV6 and `retired.IconAtlasV6` = [`2222…`, `e5e06ad4…`], the newest last.

| Test | Environment / case | Exit | Result |
|---|---|---|---|
| r2a-dispatch | `dispatch.py`: main() with every mode stubbed, 13 environment cases | **0** | 13 of 13 as expected. Unchanged: none → v4; GEAR → gear; ONLY alone → v4; WEAR "" → v4; WEAR=1 (+KEYS, +OUT, +ONLY "" and GEAR "") → wear; WEAR=0 → 2; KEYS alone → 2; OUT+GEAR → 2. New: **WEAR=1+ONLY → 2, WEAR=1+GEAR → 2**. |
| r2a12 | retired; atlas-v6, icons-v6.json and the proof at the scratch art/icons; `VW_ATLAS_WEAR=1` | **2** | "IconAtlasV6 is retired for a redo … only VW_ATLAS_KEYS …"; 4 s, **0 renders**; nothing written |
| r2a13 | the same plus `VW_ATLAS_ONLY=Cos_Head_AcornCap` | **2** | "VW_ATLAS_ONLY is set with VW_ATLAS_WEAR=1, which ignores it"; nothing written |
| r2a14 | the same plus `VW_ATLAS_GEAR=1` | **2** | the same stop for VW_ATLAS_GEAR; nothing written |
| r2a9b | retired, the hat tinted; `VW_ATLAS_WEAR=1 VW_ATLAS_KEYS=Cos_Head_AcornCap` | **0** | the redo still works. atlas-v6.png is byte-identical to round 1's a7 key-mode output. |
| r2a15 | as r2a9b, with **icons-v6.json held open** by a second process (`holder.py`) | **1** (*) | `PermissionError [WinError 5]` on the icons-v6.json replace. **atlas-v6.png and icons-v6.json: the start files** (sha1 OK); only the proof was replaced; 0 .part left |
| r2a15b | the same run again, the file released | **0** | all three files byte-identical to r2a9b's. **Repeating the run is the recovery.** |
| r2a16 | as r2a9b, with **the proof held open** (the review's R4b case) | **1** (*) | PermissionError on the first replace: **nothing replaced**, 0 .part left |
| r2a16b | again, the file released | **0** | all three byte-identical to r2a9b's |
| r2a1 | real tool, `VW_ATLAS_WEAR=1 VW_ATLAS_OUT=<scratch>/r2a1` | **0** | 46 cells, 0 other pixels; pixel sha1 `e5e06ad4…`, file sha1 `cb375851…`. **All three files byte-identical to round 1's a1-final** (= A3 run1). |

(*) The harness calls `main()` directly, so an unexpected error shows as Blender's exit 1. The tool's own `__main__`
wrapper turns it into exit 3; round 1's a11 proved that, and the wrapper is unchanged.

### End state (real tree)
- art/kit/wear: 412 files, the same sha1 list as at the start.
- art/icons: 272 files, the same sha1 list as at the start.
- `git status` shows nothing under either folder.
- No .part file under art/ or tools/.
- `git status` shows only the two tools modified, besides the untracked `art/kit/fx` files that were there before.

## Where I differ, or add to the review
- **I disagree with nothing in the review.** Every replacement went in as written.
- **LOW 1:** `--only " , "` gets past the new comma-only check, because `" "` is not empty. The wider name check still
  refuses it with exit 5 (r2w11e), so I left the review's test as it is.
- **LOW 2 has a deliberate limit.** A non-object entry keyed by a group outside this run does not block the run (r2w14).
  Writing to a scratch `--out`, such an entry is ignored. Both follow freeze_items' existing keyed-by-group rule; I did
  not widen it.

## Notes on amendments G2 and G3
Most of G2 and G3 is right. Six places need a change:
1. **G3, make_wear 4, "a relative `--out`"**: a relative `--out` is never refused on its own. The freeze compares
   resolved paths, so a relative or differently spelled `--out` into art/kit/wear is frozen like the absolute one, and it
   stops only on a pixel change or an entry it cannot verify. Suggested wording: "it compares resolved paths (a relative
   `--out` is frozen too) and fails closed on a missing sha1, a misspelled or missing file, an entry that is not an object
   (a bare id, null), or a record that is not a JSON object." The last part follows LOW 2.
2. **G3, make_wear 5**: add "a blank switch value or an `--only` of commas alone" (LOW 1). Code 2 is also "the frozen
   gear changed", as in the tool's docstring.
3. **G3, multi-family**: since LOW 5, the pre-check paints only the families whose freeze could stop the run:
   - writing into art/kit/wear: an entry keyed by one of the family's groups;
   - anywhere: a frozen file in the family's items folder.
   "Every family's freeze is checked before any family writes" is still true in effect.
4. **G2/G3, make_atlas, the stops to add** (all exit 2, nothing written):
   - IconAtlasV6 retired and no VW_ATLAS_KEYS, into art/icons (LOW 3);
   - VW_ATLAS_ONLY or VW_ATLAS_GEAR set with VW_ATLAS_WEAR=1 (LOW 3);
   - VW_ATLAS_KEYS or VW_ATLAS_OUT without VW_ATLAS_WEAR=1.
   Also, the replace order is the proof, icons-v6.json, then atlas-v6.png last (LOW 4).
5. **G2 leaves out the sha1 definitions** (review #6's second bullet):
   - IconAtlasV6.sha1 is the sha1 of the RGBA uint8 pixels, top down (as IconAtlasV5);
   - a group's sha1 is the manifest's `items[g].pixelSha1`;
   - each retired list is newest last, because make_atlas reads the last item as the uploaded one.
6. **G2, E4 step 10, one operational line**: a second VW_ATLAS_KEYS run before the new upload refuses, because its start
   is no longer the newest retired sha1. Name every cell in one run, or restore atlas-v6.png from git and run again.
