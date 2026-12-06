# Slice 10 A5 tool fixes: make_wear.py and make_atlas.py (2026-11-13)

Review: `reports/v1/luau-reviewer-s10-a5-tools.md` (NEEDS FIXES), with the skeptic votes. The relay's item numbers (1-7) are used
below; the review's own numbers are in brackets. Nothing committed, nothing staged, no Studio, no uploads. Paths are relative to
`T-Interactive/games/voxelwars/`.

## Files changed (git diff --numstat against df02d313)
- `tools/kit/make_wear.py`: +145 / -36
- `tools/models/make_atlas.py`: +188 / -40

Nothing else. Both files are LF only (0 CR) and pyflakes-clean in the new code. make_wear still has 8 older pyflakes warnings
(unused imports and locals at lines 111, 116, 1508, 1510 and 4006), none in code this round touched.

**Real tree, before and after every test:**
- art/kit/wear: 412 files, the same sha1 list as the A2 final list.
- art/icons: 272 files, unchanged.
- `git status` shows nothing under either folder.

Every negative test ran on a scratch copy under
`C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\0f3350b1-f353-4233-9f9d-5b1540d9b125\scratchpad\s10a5\`
(the logs, the `.pre`/`.post` sha1 lists, `mk.sh` and the harnesses).

**The harnesses:**
- `wear_test.py` imports make_wear with `OUT_ROOT` and `UPLOADED` pointed at a scratch copy.
- `atlas_test.py` points `ICONS` and `WEAR_DIR` at a scratch tree laid out like the game folder (`art/icons`,
  `art/kit/wear`). That way the freeze's "writing into art/icons" path runs on scratch files.

## What changed

### 1 [review #1, MEDIUM]: the uploaded-image freeze fails closed
Started from the review's replacement, with two additions:
- An entry keyed by one of this run's groups that names **no file** also refuses. The review covered only "another file".
- An `uploaded-wear.json` that is not a JSON object refuses (exit 4).

**What the code does now:**
- `_real()` is `normcase(realpath())`. It is used by the freeze and by refuse_switches' default-output test, so a relative
  or differently spelled `--out` is the same folder.
- `uploaded_entries()` returns the top-level entries; "retired" and the note are skipped.
- `frozen_items()` keeps an entry that has no sha1, as None.
- `freeze_items()` exits 4, with nothing written, when:
  - the pixels change;
  - an entry has no sha1;
  - writing into art/kit/wear, the entry keyed by a group of this run names no file or another file.
- The stop message names any families the run had already started writing. With the pre-check in item 4 there should
  never be any.

### 2 [review #4, MEDIUM]: errors never exit 0, and VW_ATLAS_WEAR accepts "1" only
**Both docstrings** now give the invocation as `blender --factory-startup --background --python-exit-code 1 --python ...`.
The flag must come before `--python`.

**make_wear:**
- `__main__` catches everything except SystemExit, prints the traceback and exits 7. The docstring's exit-code list gains
  7.

**make_atlas:**
- `__main__` is wrapped the same way for every mode (v3/v4/v5, GEAR and WEAR) and exits 3. I picked 3, not the review's 2,
  so that a crash reads differently from a stop.
- `VW_ATLAS_WEAR`: an empty value counts as unset (the skeptics' refinement). "1" runs the wear mode. Any other value
  stops with exit 2.
- Added beyond the review: `VW_ATLAS_OUT` or `VW_ATLAS_KEYS` set without `VW_ATLAS_WEAR=1` stops with exit 2. Without
  this, a test that forgot the switch would fall through to the default v4 mode and write `art/icons/atlas-v4.png`.

### 3 [review #2, LOW per skeptics]: make_atlas v5 check, the atlas-v6 freeze, and key-only re-renders
**The atlas-v5 check now comes before any write.**
- All three outputs (atlas-v6.png, icons-v6.json and the proof) are staged as sibling `.part` files.
- The atlas `.part` is read back and must equal the proven pixels.
- The targets are replaced only after every check, the v5 sha1 included.
- A failure before the final replaces leaves nothing. The output folder itself is created only at that point.

**The freeze.** It applies when writing into `art/icons`:
- A top-level `IconAtlasV6` entry freezes atlas-v6.png by its pixel sha1. A run whose pixels differ stops with exit 2.
- An entry with no sha1, or whose `file` is not `art/icons/atlas-v6.png`, also stops with exit 2.
- The same pixels pass, so a re-run that changes nothing is allowed.
- An output elsewhere (`VW_ATLAS_OUT`, a test) is not frozen.

**The pixel sha1 is defined** as the sha1 of the uint8 RGBA pixels, top down. This is how `IconAtlasV5.sha1` was recorded
in `art/gear/uploaded-gear.json`. I checked it: PIL reproduces `78eaefce…` from atlas-v5.png and `e5e06ad4…` from the v6
test output.
- A bug caught in testing: `vox.load_image` returns int32, so a plain `.tobytes()` hashed the wrong bytes (`53d2ae8f…`
  instead of `e5e06ad4…`).
- Both pixel hashes now go through `pixel_sha()`, which casts to uint8 first.

**Key-only mode: added now, not left for E4.** It is `VW_ATLAS_KEYS=<key,...>`, built the skeptics' way (as VW_ATLAS_ONLY
does for v4), not the review's way:
- It starts from the atlas-v6.png and icons-v6.json already at the target.
- It renders only the named cells. The Starter control is always drawn.
- It stops with exit 2, nothing written, if:
  - a key is not one of the 46, or is named twice;
  - the start file is missing;
  - the start file differs from v5 outside the 46;
  - icons-v6.json's cell table is not the plan's;
  - any pixel outside the named cells moved;
  - a named cell did not change.
- The other cells are never re-rendered, so a renderer update cannot move them.

**Key-only into art/icons:**
- A top-level IconAtlasV6 stops it ("retire first").
- If `retired.IconAtlasV6` exists, the start file's pixel sha1 must equal the newest retired entry's sha1, which proves the
  run starts from the uploaded atlas.

**Decision 3 schema extension (please record it in the spec):** the atlas retires as
`"retired": {"IconAtlasV6": [{id, sha1, retiredOn, why}]}`, the same form as a group's.

### 4 [review #3, LOW per skeptics]: every family's freeze before any family writes
I did not use the review's exit-5 refusal. Both skeptics showed it is broken and too strict:
- `_real` was undefined there.
- It would refuse every `--family all` run after the uploads, even with no pixel change. Those runs are the only route to
  the hub and match stills.

Instead, a **freeze pre-check** in `main()`:
- In a multi-family run, every later family that an uploaded entry concerns is built and painted first, by
  `run_family(..., freeze_only=True)`. The concern is an entry keyed by one of its groups, or a file in its items folder.
- It runs that family's `freeze_items` and returns before any write. The family's `os.makedirs` now comes after the
  freeze.
- Only then does the first family write.
- A pixel change stops the run with exit 4, nothing written.
- No change means no stop. Today it never runs, because `uploaded-wear.json` does not exist.
- **Cost after the uploads:** the paint time of those families. One cape took 7 s in a merge. A whole family is roughly
  1.5 to 2 minutes, going by the A2 hats run, about 100 s to its freeze.
- The per-family freeze inside each real run stays as a backstop.

### Lows
**5 [#5]: switches.**
- `args()` refuses (exit 5) an unknown switch, a value switch with no value, and a bare token. Switches must start with
  `--`; the old `lstrip("-")` also accepted `-x`. No caller uses a single dash (grep).
- `refuse_switches` refuses an `--only` name that no family of this run builds: a typo, another `--family`, or a retired
  group without `--with-retired`. This is wider than the review's WEAR-name check, which would pass those last two
  silently.

**6 [#6]: atomic writes.**
- The manifest and checks writes in run_family go through `write_atomic` (a sibling `.part`, then `os.replace`). The bytes
  are unchanged.
- `--boxes-only` stages all its manifests before it replaces any.
- Item PNG and FBX writes are kitlib's and stay as they were.

**7 [#7]: a spec note, not a tool fix.** An outfit `--merge` re-renders that class's coverage renders by design: they are
the visual evidence for the coverage check it re-runs. They live in `art/kit/wear/outfits/coverage/`, which git ignores
(.gitignore:21), as `*/stills/` (:18) and `round1/` (:20) are. Hat and cape merges write no coverage renders, so the full
list works for them.
- Suggested wording for E4 step 3: "the tracked-file list (`git ls-files -s art/kit/wear`, or the sha1 of each file
  `git ls-files art/kit/wear` lists) before and after: only items/<group>.png, items/<group>.fbx, the family manifest and
  its checks changed."
- Note: `ls-files -s` shows the index, so run it after `git add` (or hash the working files `ls-files` lists).
- The spec's A2 and E4 commands could also gain `--python-exit-code 1`.

## Tests: commands and exits
Real-tree runs use the documented invocation from the game folder:
`B="/c/Program Files/Blender Foundation/Blender 5.1/blender.exe"`, then `"$B" --factory-startup --background
--python-exit-code 1 --python <tool> -- <args>`. Each one was followed by the real-tree sha1 check, which was unchanged
every time.

### make_wear, real tree
| Test | Switches | Exit | Result |
|---|---|---|---|
| w1 | `--family all --boxes-only` | **0** | 15 s; 166 meshBoxes and 38 pixelSha1 into 3 manifests; all 14 capes inside 0.05 (worst 0.0145). **0 files changed**: the manifests rewrote to the same bytes. |
| w2 | `--only W1_Hat_AcornCap` | **5** | "--only with the default output…"; nothing written |
| w3a | `--boxesonly --stills` | **5** | not a switch |
| w3b | `--family` | **5** | no value |
| w3c | `hats` | **5** | bare token |
| w3d | `--only W1_Hat_AcornCap,W1_Hat_Typo --merge` | **5** | "--only names ['W1_Hat_Typo'], which no family of this run builds" |
| w3e | `--family hats --only W0_Cape_Starfall --out <scratch>` | **5** | other family; the scratch out folder was not created |
| w10 | `--family hats --only W1_Hat_AcornCap --out <scratch with a file named hats>` | **7** | FileExistsError traceback, then "STOPPED: unexpected error (exit 7)"; nothing written |

### make_wear, harness on scratch copies
Each run used `--merge` with a scratch `uploaded-wear.json`.

| Test | Case | Exit | Result |
|---|---|---|---|
| w4 | relative `--out wc-r1` (cwd = scratch), wrong sha1 | **4** | nothing written |
| w4old | the same run with **df02d313's** make_wear | **0** | rewrote items/W1_Hat_AcornCap.fbx and the manifest (sheetsLag); logged "0 uploaded item images unchanged". This is the hole, reproduced. |
| w5 | entry with no sha1 | **4** | nothing written |
| w6 | entry keyed by the group, misspelled file | **4** | nothing written |
| w7 | entry keyed by the group, no file | **4** | nothing written |
| w8 | `--family all --only W1_Hat_AcornCap,W0_Cape_Starfall --merge`, wrong capes sha1 | **4** | "freeze pre-check: ['capes']…", then STOPPED capes; **nothing written** (hats did not write) |
| w8b | `--family all --no-outfit-checks`, full run, wrong capes sha1 | **4** | pre-check stop; **nothing written** |
| w9 | as w8 with both sha1s right, plus a note, a retired history and an IconAtlasV6 entry | **0** | details below |

**w9 detail:**
- The pre-check passed in 7 s, then hats and capes merged.
- Changed: the 2 item FBX and the 2 manifests. The manifests equal the committed ones except `sheetsLag`, with keys in
  order.
- The 2 item PNGs and both checks files are byte-identical. So the pre-pass does not perturb the paint.
- The FBX objects, geometry, loops, UVs and placement are identical (fbx_same). Only the export timestamp differs, in 42
  bytes.

### make_atlas, real tree
| Test | Environment | Exit | Result |
|---|---|---|---|
| a1-final | `VW_ATLAS_WEAR=1 VW_ATLAS_OUT=<scratch>/a1-final` | **0** | 46 cells, 0 other pixels; pixel sha1 `e5e06ad4763329a07817994f8a9a95228b57160d`, file sha1 `cb375851…`. **All three files byte-identical to the A3 run1 output.** |
| a2 | the same, again into the same folder | **0** | same bytes; "0 of the 46 cells differ" against the file that was there |
| a3a / a3b | `VW_ATLAS_WEAR=0` / `=yes` | **2 / 2** | nothing written |
| a4a | `VW_ATLAS_OUT` alone | **2** | no atlas-v4 written; the folder was not created |
| a4b | `VW_ATLAS_KEYS` alone | **2** | nothing written |
| a5 | `VW_ATLAS_KEYS=Cos_Head_AcornCap` into a copy of a1, item unchanged | **2** | "did not change"; folder unchanged |
| a6 | `VW_ATLAS_KEYS=Cos_Head_AcornCap,Cos_Head_Nope` | **2** | not one of the 46; the output folder was not created |
| a11 | `VW_ATLAS_OUT=<a file>` | **3** | "STOPPED: unexpected error (exit 3)" after the renders; nothing written |

### make_atlas, harness on scratch trees
| Test | Case | Exit | Result |
|---|---|---|---|
| a7 | `VW_ATLAS_KEYS=Cos_Head_AcornCap`, the hat's item image R/B swapped (pngSha1 updated in the copy), output elsewhere | **0** | 1 cell; details below |
| a8a | into scratch art/icons, IconAtlasV6 with a wrong sha1 | **2** | nothing written |
| a8c | IconAtlasV6 with no sha1 | **2** | nothing written |
| a8d | IconAtlasV6 naming another file | **2** | nothing written |
| a8b-final | IconAtlasV6 with sha1 `e5e06ad4…` | **0** | written, identical to a1 |
| a9a | key mode with a top-level IconAtlasV6 | **2** | "retire first"; nothing written |
| a9c | retired IconAtlasV6 with a wrong sha1 | **2** | the start is not the uploaded atlas; nothing written |
| a9b | retired history [`2222…`, `e5e06ad4…`] (the newest is right) | **0** | the same result as a7 |
| a10 | atlas-v5.png changed during the run (the harness appends a byte at the first render) | **2** | "atlas-v5.png changed during the run; nothing written"; no atlas-v6, json or proof |

**a7 detail:**
- Pixel sha1 `647bc544…`. atlas-v6.png and the proof were replaced; icons-v6.json was unchanged (same source text).
- PIL, independently: 1,965 pixels changed, all inside Cos_Head_AcornCap's cell (704, 576).
- No `.part` file was left in scratch or in art/.

## Where I disagreed with the review
- **Item 4 (review #3):** a pre-check instead of the exit-5 refusal, for the skeptics' reasons above.
- **Item 3 (review #2):**
  - key-only mode renders only the named cells into the existing file, not all 46 checked against the existing atlas;
  - an IconAtlasV6 freeze was added, because the relay asked for it, with the sha1 and retire format defined above (the
    skeptics noted that the spec did not define them).
- **make_atlas's unexpected-error exit is 3, not 2**, and the wrapper covers every mode.
- **Item 5:** the `--only` check is wider than the review's.
- **Item 1:** "no file" also refuses.
- **The review's "MEDIUM" for items 3 and 4:** I agree with the skeptics' LOW, but both are fixed anyway.
