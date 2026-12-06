=== REVIEW REPORT ===
Cycle: not provided (workflow run: Release 2 "Wardrobe", Slice 10, A5 review round 2, tools-fixes scope)
Studio: not used. This is an offline Python tool review (VoxelWars, universe 10773531246, placeId 102398406188704). No Studio MCP call was needed or made.
Report path: not provided. This is a read-only run: the report is returned and no file is written.
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-wardrobe-s10.md (decisions 3, 4 and 17; Tools and chunks 452-479; Build Order A2, A3, A5, E3 and E4)
Task: re-review of the art session's fixes for the seven A5 tools findings. Diff: git diff df02d313 c618ec6e -- tools/kit/make_wear.py tools/models/make_atlas.py (+333/-76). Judged against luau-reviewer-s10-a5-tools.md (with its skeptic votes) and art-session-s10-a5-tool-fixes.md.
Scope: FOCUSED.
- Read: both diffs in full, plus every function they call or are called by (make_wear.py 1-153, 3057-3085, 3383-3830, 4578-4785; make_atlas.py 1-125, 660-1281). About 1,850 lines.
- 12 integration points checked: make_filing.uploaded_ids, make_wear.is_retired, kitlib pixels_sha and save_png, vox.load_image and save_png, item_image against export_items, uploaded-gear.json IconAtlasV5, the four importers of make_atlas, module-level state in make_wear and kitlib, the A2 and A3 outputs, and the art session's scratch logs and files.
- Out of scope:
  - make_wear's unchanged geometry, paint and check code;
  - make_atlas's v3/v4/v5 modes (1151-1268), which are unchanged;
  - make_filing and all Luau;
  - Template frames, R1, R5 and R15: these are make_filing and Studio concerns. The manifests they read are byte-identical at c618ec6e.
Completeness: every changed hunk was read to its end. Both files were read to their last line (make_wear.py:4785, make_atlas.py:1281), and both match wc -l.
Play session: none. Studio was not touched.

FOREMAN FINDINGS: none received. The gate was not run for this scope, because mirror-gate scans src-mirror Luau only. These two Python tools have no gate, so this review is their gate.

PRIOR FINDINGS (A5 tools review): closure
- #1 [MEDIUM] The freeze failed open. CLOSED.
  - What the code does now (make_wear.py:3400-3455):
    - _real is normcase(realpath).
    - frozen_items keeps an entry that has no sha1, as None.
    - freeze_items exits 4 when the pixels change, when an entry has no sha1, and (writing into art/kit/wear) when an entry keyed by a group of this run names no file or another file.
    - An uploaded-wear.json that is not a JSON object exits 4.
  - My harness (python -I, the functions extracted with ast, a scratch OUT_ROOT):
    - absolute --out with the same pixels: held 1;
    - exit 4 for each of: a relative --out, a trailing slash, a ./.. spelling, upper case, a backslash file, no sha1, a misspelled file, no file, and another key naming the file;
    - passes for: a retired-only entry, a scratch --out, and an IconAtlasV6-only file.
  - The art session's w4 gives exit 4. w4old (df02d313) exits 0 and rewrites the item FBX and the manifest, which reproduces the hole.
  - Residual: issue #2.
- #2 [MEDIUM, LOW per skeptics] Atlas v5 check after the replace, icons-v6.json written directly, no key-only mode, no freeze. CLOSED.
  - The v5 sha1 is re-checked at 1033, before makedirs (1048) and before staging.
  - The atlas, icons-v6.json and the proof are all staged as .part files (1047-1067). The atlas part is read back and must equal q. A finally block removes every part.
  - a10 (atlas-v5.png changed mid-run) gives exit 2, with no atlas-v6, JSON or proof written (its sha lists match).
  - The key-only mode and the freeze were added (judged below).
- #3 [MEDIUM, LOW per skeptics] A multi-family run wrote earlier families before a later family's freeze stopped it. CLOSED by the freeze pre-check: main 4756-4762, run_family freeze_only 3608-3611, and os.makedirs moved after the freeze (3612). w8 and w8b exit 4 with their sha lists unchanged. In w9 the pre-check passed in 7 s, and the item PNGs and checks files are byte-identical.
- #4 [MEDIUM] Errors exited 0 under Blender. CLOSED.
  - make_wear's __main__ wrapper (4775-4785) exits 7. w10: FileExistsError gives exit 7 with "families started: []".
  - make_atlas's __main__ wrapper (1269-1281) exits 3 in every mode. a11 confirms it.
  - VW_ATLAS_WEAR accepts "1" only; empty counts as unset; any other value exits 2. VW_ATLAS_KEYS or VW_ATLAS_OUT without it exits 2.
  - My dispatch test (main() extracted, every mode stubbed, 10 environment cases) confirms each branch.
- #5 [LOW] Unknown switches and --only names were accepted. CLOSED for the cases reported (w3a-e, and my harness). Residual: an empty or comma-only value (issue #1).
- #6 [LOW] Non-atomic writes. CLOSED.
  - write_atomic (3388-3397) is used at 3692 and 3718. json.dumps(...).encode() gives json.dump's bytes (w9: the checks file is byte-identical).
  - boxes_main stages every manifest before any replace (4721-4733). w1 changed 0 files on the real tree.
  - My harness: a failed os.replace leaves no .part file.
- #7 [LOW] The E4 step 3 sha1 list (Game Master). No tool change was needed. The spec text is still unamended: issue #6.

DISAGREEMENTS JUDGED
1. ACCEPT: item 4 (review #3) uses the all-families freeze pre-check instead of the review's exit-5 refusal.
   - It delivers decision 3's literal "exit 4, nothing written" for the whole run. The refusal would have refused every --family all run after the uploads, even with no pixel change, and only that run renders the hub and match views (CACHE of hats and capes, make_wear 4395/4440).
   - freeze_due's tests cover every condition that makes freeze_items stop, so a later family's freeze cannot stop without a pre-check.
   - The pre-freeze path writes nothing. A grep for save_png, export_fbx, open-for-write, makedirs and write_still in make_wear and kitlib finds every write after 3612.
   - The extra build cannot change a later one: module state is assigned, not accumulated (OUTFIT_HEMS 2556, INFO 2910-2994, MATS setdefault paint.py:150), and the RNG is seeded (geom.py:916).
   - Residual: issue #5, and the outfits byte comparison under Not confirmed.
2. ACCEPT: VW_ATLAS_KEYS built the skeptics' way.
   - It starts from the target's atlas-v6.png and icons-v6.json and renders only the named cells. The Starter control is drawn but never written into the atlas (990-994).
   - It refuses: unknown or duplicate keys; a missing start file; a start file that differs from v5 outside the 46; a cell table that is not the plan's; any moved pixel outside the named cells; a named cell that did not change.
   - My own PNG decoder: a7 against a1-final differs in 1,965 pixels, all in Cos_Head_AcornCap's cell (704, 576). a1-final against atlas-v5 differs in exactly the 46 cells.
   - Residual: issue #3.
3. ACCEPT: make_atlas's crash exit is 3. A crash now reads differently from a stop (2), any non-zero code fails a run, and the wrapper covers every mode (this closes skeptic note b). The docstring documents it at 6-7 and 68-69.
4. ACCEPT, with a spec record (issue #6): IconAtlasV6 retires under retired.IconAtlasV6.
   - make_filing.uploaded_ids reads only group keys (make_filing.py:620-655), so the extension cannot break filing.
   - icon_freeze fails closed on a malformed history (not a list, or an entry without a sha1).
   - "Newest" means the last item in the list. A list in the wrong order fails closed.
   - The pixel sha1 matches IconAtlasV5's definition. My decoder gives 78eaefce for atlas-v5.png (= uploaded-gear.json IconAtlasV5.sha1) and e5e06ad4 for the v6 test output. The uncast int32 bytes would give a139dd36 and 53d2ae8f, so the uint8 cast fix is right.
- Also ACCEPT: "no file" refuses (item 1); the wider --only check (item 5); the stray VW_ATLAS_KEYS/VW_ATLAS_OUT stop.

ISSUES: 7 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 7)

#1 [LOW]: An empty or comma-only --only (or any blank value) widens the run
Location: tools/kit/make_wear.py:3064-3083 (args), with refuse_switches 4598-4612
Expected: The tool's own contract (3065-3066, module docstring 87-88) is that a typo never widens a run. Decision 4 says --merge "replaces the rows of the groups --only names".
Actual (harness):
- `--family hats --only ""` passes both checks, because the default-output refusal tests a["only"], which is empty. It runs the whole hats family into art/kit/wear.
- `--only , --merge` passes, because `if not a["only"]` sees ",". family_rows finds no names, returns every row, and every group of all three families is merged.
- `--out ""` writes into the current folder.
- A quoted empty shell variable (`--only "$G"`) is the plausible path.
- df02d313 behaved the same, so this is a residual of review #5.
Impact:
- Before the C3 uploads, a "one group" redo rewrites all 38 item PNGs and FBX, puts all 38 groups in sheetsLag, and rewrites the checks.
- After the uploads, the freeze still stops any pixel change (exit 4). The damage is a git restore.
Fix: experience-designer (art session): replace the tail of args() as below, and in the module docstring (87) say "a value switch with no value or a blank one, an --only of commas alone, and an --only name ...". This was verified on a scratch copy: all four cases exit 5, and `--only W1_Hat_AcornCap, --merge` still runs.
Current code:
```python
        elif k in VALUE_SWITCHES and i + 1 < len(a) and not a[i + 1].startswith("--"):
            out[k] = a[i + 1]
            i += 2
        else:
            print("REFUSED: %r is not a switch of make_wear.py, or has no value (flags: --%s; with a value: --%s); nothing written" % (
                a[i], ", --".join(FLAG_SWITCHES), ", --".join(VALUE_SWITCHES)), flush=True)
            raise SystemExit(5)
    return out
```
Replacement code (paste as-is):
```python
        elif k in VALUE_SWITCHES and i + 1 < len(a) and a[i + 1].strip() and not a[i + 1].startswith("--"):
            out[k] = a[i + 1]
            i += 2
        else:
            print("REFUSED: %r is not a switch of make_wear.py, or has no value (flags: --%s; with a value: --%s); nothing written" % (
                a[i], ", --".join(FLAG_SWITCHES), ", --".join(VALUE_SWITCHES)), flush=True)
            raise SystemExit(5)
    if out["only"] and not [s for s in out["only"].split(",") if s]:
        print("REFUSED: --only %r names no group or key (an empty --only would build every group); nothing written" % out["only"],
              flush=True)
        raise SystemExit(5)
    return out
```

#2 [LOW]: A top-level group entry that is not an object (a bare id, or null) passes the freeze
Location: tools/kit/make_wear.py:3406-3422 (uploaded_entries, frozen_items) and 3434-3435 (freeze_items)
Expected: Review #1's fix and decision 3: an entry the freeze cannot verify fails closed (exit 4).
Actual: uploaded_entries drops every value that is not a dict. So `"W1_Hat_AcornCap": 12345` or `"W1_Hat_AcornCap": null` is neither frozen nor caught by the keyed-by-group test. Harness: held 0, a pass, with a changed pixel sha1 into art/kit/wear.
Impact: A malformed record lets a full-family run or an E4 --merge overwrite that uploaded item image. make_filing's uploaded_ids refuses such an entry (make_filing.py:637-639), but only at the next --file or --check, after the overwrite. git restores it.
Fix: experience-designer (art session): replace the two functions and the two lines in freeze_items as below, and add "or is not an entry object" to the docstring at 83. This was verified on a scratch copy: a bare id and null both exit 4, a scratch --out stays free, and every #1 case is unchanged.
Current code:
```python
def uploaded_entries():
    """uploaded-wear.json's top-level entries {key: entry}: "retired" (the redo history) and anything that is not an entry
    (the note) are skipped. No file: none. A file that is not a JSON object refuses (exit 4): the freeze cannot be read."""
    if not os.path.exists(UPLOADED):
        return {}
    with open(UPLOADED, encoding="utf-8") as f:
        up = json.load(f)
    if not isinstance(up, dict):
        print("STOPPED: %s is not a JSON object, so the freeze cannot be read; nothing written" % UPLOADED, flush=True)
        raise SystemExit(4)
    return {k: v for k, v in up.items() if k != "retired" and isinstance(v, dict)}


def frozen_items():
    """The frozen item images: {real path: (entry key, pixel sha1 or None)} for every top-level entry with a file. An entry
    with no sha1 is kept with None, so the freeze refuses it instead of passing it."""
    return {_real(os.path.join(OUT_ROOT, v["file"])): (k, v.get("sha1") or None) for k, v in uploaded_entries().items() if v.get("file")}
```
```python
        if into_root and g in entries:
            f_ = entries[g].get("file")
```
Replacement code (paste as-is):
```python
def uploaded_entries():
    """uploaded-wear.json's top-level entries {key: value}: "retired" (the redo history) and "note" are skipped; every other
    value is kept as it is, so the freeze refuses a malformed entry (a bare id, null) keyed by a group of this run instead of
    passing it. No file: none. A file that is not a JSON object refuses (exit 4): the freeze cannot be read."""
    if not os.path.exists(UPLOADED):
        return {}
    with open(UPLOADED, encoding="utf-8") as f:
        up = json.load(f)
    if not isinstance(up, dict):
        print("STOPPED: %s is not a JSON object, so the freeze cannot be read; nothing written" % UPLOADED, flush=True)
        raise SystemExit(4)
    return {k: v for k, v in up.items() if k not in ("retired", "note")}


def frozen_items():
    """The frozen item images: {real path: (entry key, pixel sha1 or None)} for every top-level entry object with a file. An
    entry with no sha1 is kept with None, so the freeze refuses it instead of passing it."""
    return {_real(os.path.join(OUT_ROOT, v["file"])): (k, v.get("sha1") or None)
            for k, v in uploaded_entries().items() if isinstance(v, dict) and v.get("file")}
```
```python
        if into_root and g in entries:
            if not isinstance(entries[g], dict):
                hits.append("%s (its uploaded entry is %r, not an entry object)" % (g, entries[g]))
                continue
            f_ = entries[g].get("file")
```

#3 [LOW]: After IconAtlasV6 is retired, a wear run without VW_ATLAS_KEYS re-renders all 46 cells into art/icons
This also happens with VW_ATLAS_ONLY (the v4 mode's key switch) or VW_ATLAS_GEAR set, because the wear mode ignores them.
Location: tools/models/make_atlas.py:891-892 (main_wear, after icon_freeze) and 1141-1144 (main)
Expected:
- E4 step 10: re-render "that cell (VW_ATLAS_WEAR with that key only)".
- The docstring (64-66): a redo "starts only from the file whose pixels are the newest retired sha1, the uploaded one".
- The tool's own stray-switch rule (55-56): a run stops on a switch its mode ignores.
Actual:
- Once IconAtlasV6 is retired, icon_freeze returns (None, the newest retired entry).
- With no VW_ATLAS_KEYS, the full mode renders from v5, never checks the start file against the retired sha1, and replaces art/icons/atlas-v6.png.
- VW_ATLAS_ONLY=<key> is the documented v4 key switch (experience-designer-voxel-clips.md:210). With VW_ATLAS_WEAR=1 it is ignored silently, and so is VW_ATLAS_GEAR.
- Reproduced with the commit's code on a scratch tree (Blender harness R1): with IconAtlasV6 retired, `VW_ATLAS_WEAR=1 VW_ATLAS_ONLY=Cos_Head_AcornCap` exits 0 and prints "ATLAS V6 written ... 46 cells changed".
Impact:
- If the renderer has changed since the upload, the redo's upload carries up to 45 cells nobody asked to change.
- The proof sheet compares against v5, not against the uploaded v6, so it does not show them. Only the printed "N of the 46 cells differ" does.
- The atlas is committed before upload (decision 19), so git shows the change and can restore it.
Fix: experience-designer (art session): paste both blocks. Add to the docstring after line 66: "Once IconAtlasV6 is retired (no top-level entry, a retired history), a run into art/icons without VW_ATLAS_KEYS stops (exit 2). VW_ATLAS_ONLY or VW_ATLAS_GEAR set with VW_ATLAS_WEAR=1 stops too (exit 2)."
Verified on a scratch copy:
- R2 (retired, full mode) and R3 (with VW_ATLAS_ONLY) exit 2 before any render, and the tree is unchanged.
- R4 (full mode into VW_ATLAS_OUT) still writes: exit 0, pixel sha1 e5e06ad4.
- The dispatch test: with VW_ATLAS_GEAR alone, the gear mode still runs.
Current code:
```python
    up_top, up_retired = icon_freeze(final, _real(out_dir) == _real(ICONS))
    start, meta_start = v5, None
```
```python
    if stray and wear != "1":
        print("STOPPED: %s is set without VW_ATLAS_WEAR=1, which alone reads it; the other modes would ignore it and write "
              "into art/icons; nothing written" % " and ".join(stray), flush=True)
        raise SystemExit(2)
```
Replacement code (paste as-is):
```python
    up_top, up_retired = icon_freeze(final, _real(out_dir) == _real(ICONS))
    if not named and up_top is None and up_retired is not None:
        raise RuntimeError("IconAtlasV6 is retired for a redo (the newest retired pixel sha1 %s): after an upload only "
                           "VW_ATLAS_KEYS=<key,...> re-renders cells into art/icons (Build Order E4 step 10), so every other "
                           "cell keeps the uploaded pixels; nothing written" % up_retired["sha1"])
    start, meta_start = v5, None
```
```python
    if stray and wear != "1":
        print("STOPPED: %s is set without VW_ATLAS_WEAR=1, which alone reads it; the other modes would ignore it and write "
              "into art/icons; nothing written" % " and ".join(stray), flush=True)
        raise SystemExit(2)
    ignored = [v for v in ("VW_ATLAS_ONLY", "VW_ATLAS_GEAR") if os.environ.get(v)]
    if ignored and wear == "1":
        print("STOPPED: %s is set with VW_ATLAS_WEAR=1, which ignores it (the wear mode's key-only switch is VW_ATLAS_KEYS); "
              "nothing written" % " and ".join(ignored), flush=True)
        raise SystemExit(2)
```

#4 [LOW]: A failed final replace leaves a new atlas-v6.png with the old proof, and a key-only re-run then refuses
Location: tools/models/make_atlas.py:1046-1047 (the parts order) and the docstring at 67-69
Expected: The targets are replaced only after every check, and repeating the run is the recovery.
Actual:
- The replace order is atlas-v6.png, then icons-v6.json, then the proof.
- On Windows, os.replace onto a file that another process holds open fails (WinError 5).
- Reproduced (R4b, the commit's code, the proof held open by a second process): the run failed with atlas-v6.png replaced (cb375851) and the proof still the old one (26e4e3c5).
- In key mode a re-run then refuses, because the start file is no longer the newest retired sha1 (or the cell "did not change"). atlas-v6.png has to be restored from git first.
- With the patched order (R4b patched), the atlas stayed untouched (57fd7251). The unlocked patched re-run (R4) wrote all three files, the same bytes as a1-final, with no .part left.
Impact: The proof sheet Aiden judges (E3, E4 step 10) can show the previous run while the atlas is the new one, and a key-only redo cannot simply be repeated. This is rare, and git recovers it.
Fix: experience-designer (art session): replace the two lines as below. In the docstring (67-69), say the replace order is the proof, then icons-v6.json, then atlas-v6.png last, so a failed replace leaves the atlas the run started from.
Current code:
```python
    # every file is staged beside its target and replaces it only after every check passed
    parts = {final: final + ".part.png", json_final: json_final + ".part", proof_final: proof_final + ".part.png"}
```
Replacement code (paste as-is):
```python
    # every file is staged beside its target and replaces it only after every check passed; atlas-v6.png goes last, so a
    # replace that fails (a viewer holding the proof) leaves the atlas the run started from and the same run can be repeated
    parts = {proof_final: proof_final + ".part.png", json_final: json_final + ".part", final: final + ".part.png"}
```

#5 [LOW]: The multi-family pre-check also paints families for an --out outside art/kit/wear, where the freeze can never stop
Location: tools/kit/make_wear.py:3458-3463 (freeze_due)
Expected: The pre-check runs only for families whose freeze could stop the run.
Actual: freeze_due's group-key test ignores the output folder, but freeze_items applies that test only when writing into art/kit/wear (3434). After C3 (38 entries), every `--family all --out <folder>` run builds and paints capes and outfits twice. Harness: freeze_due(capes) is True for a scratch --out.
Impact: Minutes of extra paint per scratch run (hats takes about 100 s to its freeze; outfits takes longer). No correctness effect.
Fix: experience-designer (art session): replace freeze_due. This was verified on a scratch copy: capes stays True into art/kit/wear and becomes False into scratch.
Current code:
```python
def freeze_due(fam, a):
    """Whether any uploaded entry concerns this family's item images in this run: keyed by one of its groups, or a file in
    its items folder (the multi-family pre-check runs only for these)."""
    groups = {r[2] for r in family_rows(fam, a)}
    idir = _real(os.path.join(a["out"], fam, "items"))
    return bool(groups & set(uploaded_entries())) or any(os.path.dirname(p) == idir for p in frozen_items())
```
Replacement code (paste as-is):
```python
def freeze_due(fam, a):
    """Whether this family's freeze could stop this run, by freeze_items' own two tests: writing into art/kit/wear, an
    uploaded entry keyed by one of its groups; anywhere, a frozen file in its items folder (the multi-family pre-check paints
    only these)."""
    groups = {r[2] for r in family_rows(fam, a)}
    idir = _real(os.path.join(a["out"], fam, "items"))
    into_root = _real(a["out"]) == _real(OUT_ROOT)
    return (into_root and bool(groups & set(uploaded_entries()))) or any(os.path.dirname(p) == idir for p in frozen_items())
```

#6 [LOW]: The spec records these fixes depend on are not in the spec yet (Game Master)
Location: reports/v1/roblox-architect-wardrobe-s10.md:67-76 (decision 3 schema), 630 (A2 command), 711, 713 and 720 (E4 steps 1, 3 and 10)
Expected: The art session's request ("please record it in the spec") and review #7.
Actual: At c618ec6e the spec is unchanged since 05014ec5:
- "retired" is keyed by group only, and IconAtlasV6.sha1 is "...";
- E4 step 3 still takes the full sha1 list;
- E4 step 10 has no retire step;
- no command carries --python-exit-code 1;
- exit codes 7 (make_wear) and 3 (make_atlas) are not recorded.
Impact: At E4 step 10 the Game Master would not know to retire IconAtlasV6, so the key run refuses ("retire first"); that fails closed. A correct outfit redo would also read as a failed sha1 proof.
Fix: Game Master, no code change. Amend the spec:
- decision 3: `"retired": {"<group>" | "IconAtlasV6": [{id, sha1, retiredOn, why}]}`, newest last;
- decision 3: IconAtlasV6.sha1 is the sha1 of the RGBA uint8 pixels top down (as IconAtlasV5); a group's sha1 is the manifest's items[g].pixelSha1;
- E4 step 3: "the tracked-file list (git ls-files art/kit/wear, hashing the working files) before and after";
- E4 step 10: "move IconAtlasV6 under retired, then VW_ATLAS_WEAR=1 VW_ATLAS_KEYS=<key>";
- --python-exit-code 1 in the A2 and E4 commands;
- exit 0 is the only accepted exit (make_wear 2-7, make_atlas 2-3).

#7 [LOW]: Cosmetic spacing introduced by this diff
Location: tools/kit/make_wear.py:3564
Expected: PEP 8 spacing (E225).
Actual: `cells ={g: (base["m"]["cells"][g]["sheet"], ...`
Impact: none.
Fix: experience-designer: change `cells ={g:` to `cells = {g:`.

KID SAFETY:
- Paid grants: not applicable. These are offline Blender tools: no purchases, no remotes, no Studio, no uploads.
- ProcessReceipt count: not in this scope (Python tools).
- PolicyService: not applicable. No paid random item or trading is touched; the icons and titles are display only.
- Free text between players: none. There is no TextBox and no text path.
- Client-supplied amount/reward/position/outcome: not applicable (no handlers).

VERIFIED CORRECT:
- Security (refusals that guard art/kit/wear and art/icons):
  - make_wear: the freeze resolves paths with realpath and fails closed on no sha1, no file and another file, and on a file that is not an object. The pre-check runs every later family's freeze before the first family writes. Every switch refusal exits 5 before anything is built.
  - make_atlas: the IconAtlasV6 freeze covers art/icons only. It refuses differing pixels, no sha1 and another file; it requires a retire before a key run; a key run must start from the newest retired sha1. VW_ATLAS_WEAR accepts "1" only.
  - The empty-VW_ATLAS_WEAR-is-unset rule (the skeptics' refinement) keeps the documented default v4 mode exactly as at df02d313. That is accepted, pre-existing behaviour.
  - Importing make_atlas as a module (make_wear 3579/4244/4365, make_gear, render_fx_board, proof_gear) never runs the new main() checks or the wrapper.
- Data:
  - I decoded the PNGs with zlib and numpy myself:
    - atlas-v5.png's pixel sha1 is 78eaefce = IconAtlasV5.sha1;
    - the v6 test output's is e5e06ad4, as printed;
    - key mode (a7) changed one cell, 1,965 pixels;
    - the full mode changed exactly the 46 cells against v5.
  - pixel_sha (797-802) casts int32 0-255 exactly and hashes in C order, top down, whatever view load_image returns (make_voxels.py:243). It is used for the start file (903) and for q (1024).
  - make_wear's freeze compares pixels_sha(item_image) against the same function over the same slice that export_items records (3339-3341, 3524-3547).
- Memory and lifecycle:
  - Every staged write removes its .part in a finally block (make_wear 3388-3397 and 4721-4733; make_atlas 1047-1067).
  - My harness and the R4b runs left no .part file, and there is none under art/ or tools/.
  - The pre-check returns before CACHE, WRITTEN and makedirs (3608-3613).
- Cross-system:
  - make_filing ignores retired and IconAtlasV6 (620-655).
  - is_retired is design retirement (2983-2986), so retiring an upload entry does not drop the group from an E4 --merge.
  - Real trees at c618ec6e: art/kit/wear (412 files) and art/icons (272 files) equal the art session's before lists. There is no atlas-v6 in art/icons and no uploaded-wear.json.
  - My runs left all 2,379 files under art/ and tools/ byte-identical, and wrote no __pycache__ entry.
- Conventions:
  - Both files are LF only (0 CR) and parse.
  - Every text write is binary or uses newline="\n" (make_wear 3392 and 4725; make_atlas 621, 1054 and 1260). The icons-v6.json test output has 0 CR.
  - Both docstrings give `--python-exit-code 1` before `--python`, and the exit-code lists match the code.
- Not confirmed:
  - A --family all pre-check that passes on outfits, followed by the real outfits run, compared byte for byte. w9 covered only hats and capes. Step: on a scratch copy with right sha1s for all 38 groups, run `--family all --no-outfit-checks`; expect both pre-checks to pass and the 38 item PNGs and items rows to be byte-identical to the committed ones.
  - a4a's log shows an earlier wording of the stray-switch message than c618ec6e's main() (1141-1144). The behaviour (exit 2 before any mode) is confirmed by my dispatch test, not by a Blender run.
  - The locking behaviour of the image viewers actually used. My repro held the file with a Python handle.

WAITING ON AIDEN:
- None.

FIX ORDER: any order.
- #1, #2, #5 and #7 are make_wear edits and can go in one write.
- #3 and #4 are make_atlas edits.
- #6 is the Game Master's spec amendment.
- After the edits, re-prove with the scratch harnesses (the switch and freeze cases, and the atlas dispatch) and one VW_ATLAS_OUT run.

PROCESS NOTE (not a code issue): the run had no Cycle, Studio or Report path input. The review went ahead because the workflow task names the step, makes it read-only and asks for the report to be returned, not written. My scratch files are in C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\s10-review2\tools-fixes\:
- harness_wear.py, patch_wear.py and make_wear_patched.py;
- patch_atlas.py, make_atlas_patched.py, atlas_harness.py and main_atlas_test.py;
- pngsha.py;
- the R1-R4 logs.

VERDICT: PASS

---
GAME MASTER: ADVERSARIAL VERIFICATION (workflow wf_c47d5287-f57, 2 luau-reviewer skeptics per MEDIUM+ finding)
- No finding above LOW to verify.

