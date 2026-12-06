# Slice 10: Game Master amendments to the spec (A5, 2026-11-13)

These amend `roblox-architect-wardrobe-s10.md` and win over it where they differ. Each came out of the A5 reviews
and fixes (reports/v1/luau-reviewer-s10-a5-*.md, luau-reviewer-s10-a5r2-*.md, luau-scripter-s10-a5-fix1.md,
luau-scripter-s10-a5-fix2.md, art-session-s10-a5-tool-fixes.md).

## G1. Decision 22 narrowed (t152Begin and t152End)
- **Why:** the review found that t152Begin's in-session check counted chest Head rows it was about to grant itself.
  On today's Studio profile the only unowned chest Head row (Head_FlameHalo) is one of the grants, so the spec's
  "a chest Head row stays unowned through the session" could never hold.
- **Why it is safe to narrow:** t152End restores the whole profile (MetaHarness restoreSnapshot replaces it with
  the kept copy), and no C152 mark needs a locked chest Head row inside the session. C133's locked try-on, which
  needs one, runs only after t152End.
- **The rule now:**
  - Before the snapshot, t152Begin requires an unowned chest Head row (any, the grants included) and an unowned
    Outfit_Brawler_ScrappersGi. Otherwise it refuses with nothing changed.
  - After the grants, it requires only that Outfit_Brawler_ScrappersGi is still unowned (C152 Equip's refusal).
  - A failure after changes says to run t152End.
  - t152End reports `lockedHead` and `chestHeadLocked` for the restored profile.
- **Walkthrough step 3** reads: "ok true (Outfit_Brawler_ScrappersGi still unowned)".

## G2. The redo loop (E4) and the icon sheet
- **E4 step 3:** compare tracked files only (`git ls-files art/kit/wear`) before and after. An outfit `--merge`
  rewrites the git-ignored coverage renders, which are working files.
- **E4 step 10:** re-render one cell with
  `VW_ATLAS_WEAR=1 VW_ATLAS_KEYS=<key>[,<key>]`. It renders only the named cells into the existing atlas-v6 and
  proves no other pixel moved. It runs only after the uploaded IconAtlasV6 entry is moved under
  `retired.IconAtlasV6` (id and sha1 kept), the same retire format as a group in decision 3.
- **make_atlas refusals (each exit 2, nothing written):**
  - It refuses to overwrite an uploaded atlas-v6 unless that entry is retired.
  - Once IconAtlasV6 is retired, a run into art/icons without VW_ATLAS_KEYS stops.
  - VW_ATLAS_ONLY or VW_ATLAS_GEAR set together with VW_ATLAS_WEAR=1 stops.
  - VW_ATLAS_KEYS or VW_ATLAS_OUT set without VW_ATLAS_WEAR=1 stops.
- **make_atlas writes:**
  - It checks atlas-v5's sha1 before any write.
  - It stages `.part` files and replaces the outputs only after every check, in this order: the proof, then
    icons-v6.json, then atlas-v6.png last.
- **sha1 definitions:**
  - IconAtlasV6.sha1 is the sha1 of the RGBA uint8 pixels, top down, as for IconAtlasV5.
  - A group's sha1 is the manifest's `items[g].pixelSha1`.
  - Each retired list is newest last, because make_atlas reads the last item as the uploaded one.
- **E4 step 10, one run only:** a second VW_ATLAS_KEYS run before the new upload refuses, because its start is no
  longer the newest retired sha1. Name every cell in one run, or restore atlas-v6.png from git and run again.

## G3. Tool exit codes and invocations
- Every Blender invocation in the spec gains `--python-exit-code 1`, because Blender exits 0 on a Python traceback.
- **make_wear.py:**
  - 2: a check failed, or the frozen gear changed
  - 3: check 16
  - 4: the freeze. It compares resolved paths, so a relative `--out` into art/kit/wear is frozen too. It fails closed
    on a missing sha1, a misspelled or missing file, an entry that is not an object (a bare id, null), or a record
    that is not a JSON object.
  - 5: a refused switch: an unknown switch, a missing or blank value, an `--only` of commas alone, or an `--only`
    name the run does not build
  - 6: a `--boxes-only` mismatch
  - 7: an unexpected error
- **make_wear.py, multi-family runs:** before the first family writes, the pre-check paints and checks every family
  whose freeze could stop the run. Writing into art/kit/wear, that is a family with an entry keyed by one of its
  groups; anywhere, a family with a frozen file in its items folder.
- **make_atlas.py:**
  - 2: a stop, with nothing written
  - 3: an unexpected error
  - The wear mode runs only on `VW_ATLAS_WEAR=1`.
- **make_filing.py:**
  - 0: ok
  - 1: `--check` found a difference
  - 2: refused, including malformed input such as NaN or Infinity, a missing or malformed piece box, a
    duplicated hinged row, a non-40-hex sha1, an id shared by two groups, or an id at or above 2^53
- **make_filing.py test hooks:** `--art`, `--world`, `--theme` and `--marks`. A writing run with `--art` or
  `--theme` needs `--world`, so test inputs never write the game's world/.

## G4. The world chunks
- **world/48:**
  - The generated block is marked `BEGIN/END WEAR KEYS` and adds `EXPECTED_GROUPS`.
  - E3's control proves the FINAL stand-in refusal.
  - E4's control proves both the mesh rule and the group rule. E4 also searches StarterGui and StarterPlayer, and
    fails closed on an unresolved root.
  - E5's controls run through the real texture test. A new E5Digest control proves the digest rule.
- **world/46a and world/48** assert `RunService:IsStudio() and not RunService:IsRunning()`, as 46 and 49 do.
- **world/46:**
  - It recognises a family FBX import by any `wear-<family>` ancestor, or by a container holding meshes of more
    than one group. Such meshes are never filed, and become leftovers with a warning.
  - The prefix fallback requires a non-name character after the mesh-name prefix.
  - A child container holding BaseParts is moved to its nearest non-key ancestor, not destroyed.
  - Script holders are kept and listed.
  - Containers left holding parts are listed after the leftover pass.

## G5. Stand-ins v2 are live in Studio
- **The run:** world/46a v2 returned `made 0 refreshed 38 real 0 orphans 0 templates 38 parts 204`, with the
  same tree digest (2894037830) both times. world/48 FINAL false passed with all 7 controls.
- **Templates:** ServerStorage.KitArt.Wearables holds 38 templates and 204 parts, all KitStandIn.
- **Release safety:** the stand-ins never reach live (decision 15), and the save after Ask S keeps them.
