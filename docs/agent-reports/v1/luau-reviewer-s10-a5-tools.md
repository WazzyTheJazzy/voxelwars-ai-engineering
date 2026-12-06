=== REVIEW REPORT ===
Cycle: not provided (workflow run: Release 2 "Wardrobe", Slice 10, spec step A5)
Studio: not used. This is an offline Python tool review; the task allows Studio MCP reads only when the mirror cannot answer, and none were needed. Place: VoxelWars, placeId 102398406188704.
Report path: not provided. This is a read-only run, so the report is returned and no file is written.
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-wardrobe-s10.md (decisions 3, 4, 10, 17; Build Order A2, A3, A5, E3, E4)
Task: A5 review, tools scope: the make_wear.py and make_atlas.py diffs in git diff 69653079 df02d313 (decisions 3, 4, 17), judged against the art session record slice10-a2-a3-wardrobe-art.md.
Scope: FOCUSED. 2 files read: both diffs in full (+855/-45), plus every function they call or are called by. That is about 900 lines of make_wear.py (3046-3065, 3292-3770, 4060-4185, 4498-4676) and about 900 lines of make_atlas.py (1-140, 222-330, 477-1133).
  Integration points checked (11): kitlib paint (save_png/load_png/pixels_sha), kitlib export (export_fbx/sha1_file/frozen_hashes), kitlib rig GAME, make_voxels (Palette, banner, Model, save_png, load_image, view_axes), the make_filing.py:85-87 key map, IconRects.luau ATLAS_V6/KIT_CELLS, the 3 committed manifests, .gitignore:21, and git diff 05014ec5..df02d313 of art/.
  Out of scope:
  - make_wear's unchanged geometry, paint and check code;
  - make_atlas's v3/v4/v5 modes;
  - A6 hosts (effects agent);
  - all Luau (other scopes).
Completeness: every changed hunk was read to its end. Both files' last lines were read (make_wear.py:4676 and make_atlas.py:1133), and both match wc -l.
Play session: none. Studio was not touched.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- No gate finding to judge. Note: mirror-gate scans src-mirror Luau only, so it does not see these two Python tools. This review is their only gate.

ISSUES: 7 (CRITICAL 0, HIGH 0, MEDIUM 4, LOW 3)

#1 [MEDIUM]: The uploaded-image freeze fails open: a relative --out, an entry with no sha1, or an entry whose file is misspelled each skips it
Location: tools/kit/make_wear.py:3364-3392 (frozen_items, freeze_items)
Expected: Decision 3. Every uploaded-wear.json entry whose file this run writes is frozen. A pixel change exits 4 with nothing written. Build Order E4 step 1 relies on the freeze to stop a --merge redo until the entry is retired.
Actual: There are three ways past the freeze.
  (a) freeze_items compares os.path.normpath(os.path.join(out, ...)), which stays relative, against an absolute frozen path. From the game folder, `--out art/kit/wear` (or ./art/kit/wear) writes the real files with nothing frozen. I checked this with python -I: NO MATCH, while refuse_switches' abspath test calls the same folder the default output.
  (b) An entry with a file but no sha1 is skipped.
  (c) An entry keyed by a group, with a mistyped file, is never matched.
Impact:
  - A full-family run or an E4 --merge can overwrite uploaded item images and their manifest rows, then log "0 uploaded item images unchanged".
  - make_filing's sha1 refusal catches it later, so the damage is a broken record and a git restore, not a live change.
Fix: experience-designer (art session): replace the two functions with the block below. It resolves paths with realpath, refuses an entry with no sha1, and refuses (when writing into art/kit/wear) a group entry that names another file.
Current code:
```python
def frozen_items():
    """uploaded-wear.json's frozen item images: {normalised path: (entry key, pixel sha1)} for every top-level entry with a
    file and a sha1; "retired" (the redo history) and anything that is not an entry are skipped. No file: nothing frozen."""
    if not os.path.exists(UPLOADED):
        return {}
    up = json.load(open(UPLOADED, encoding="utf-8"))
    out = {}
    for k, v in up.items():
        if k == "retired" or not isinstance(v, dict) or not v.get("file") or not v.get("sha1"):
            continue
        out[os.path.normcase(os.path.normpath(os.path.join(OUT_ROOT, v["file"])))] = (k, v["sha1"])
    return out


def freeze_items(fam, out, item_pix, log):
    """Stop (exit 4) before anything of this family is written if an uploaded item image would change."""
    frozen = frozen_items()
    hits, held = [], 0
    for g, px in item_pix.items():
        p = os.path.normcase(os.path.normpath(os.path.join(out, "items", "%s.png" % g)))
        held += p in frozen
        if p in frozen and frozen[p][1] != px:
            hits.append("%s (uploaded as %s, pixel sha1 %s, would be %s)" % (g, frozen[p][0], frozen[p][1], px))
    if hits:
        log("STOPPED: %s: uploaded item images would change; nothing of %s written: %s" % (fam, fam, "; ".join(hits)))
        log("  a redo needs the Game Master to move the entry under \"retired\" in %s first" % UPLOADED)
        raise SystemExit(4)
    return held  # this run's item images that are uploaded (each unchanged)
```
Replacement code (complete block, paste as-is):
```python
def _real(p):
    """A path as the freeze compares it: absolute, links and junctions resolved, case folded, so a relative or
    differently spelled --out names the same files OUT_ROOT does."""
    return os.path.normcase(os.path.realpath(p))


def frozen_items():
    """uploaded-wear.json's frozen item images: {real path: (entry key, pixel sha1 or None)} for every top-level entry with a
    file; "retired" (the redo history) and anything that is not an entry (the note) are skipped. An entry with no sha1 is
    kept with None, so the freeze refuses it instead of passing it. No file: nothing frozen."""
    if not os.path.exists(UPLOADED):
        return {}
    with open(UPLOADED, encoding="utf-8") as f:
        up = json.load(f)
    out = {}
    for k, v in up.items():
        if k == "retired" or not isinstance(v, dict) or not v.get("file"):
            continue
        out[_real(os.path.join(OUT_ROOT, v["file"]))] = (k, v.get("sha1") or None)
    return out


def freeze_items(fam, out, item_pix, log):
    """Stop (exit 4) before anything of this family is written if an uploaded item image would change, if its entry
    records no sha1, or (writing into art/kit/wear) if the entry keyed by one of this run's groups names another file."""
    frozen = frozen_items()
    by_key = {k: p for p, (k, _s) in frozen.items()}
    into_root = _real(os.path.dirname(out)) == _real(OUT_ROOT)
    hits, held = [], 0
    for g, px in item_pix.items():
        p = _real(os.path.join(out, "items", "%s.png" % g))
        if into_root and g in by_key and by_key[g] != p:
            hits.append("%s (its uploaded entry's file is %s, not this run's items/%s.png)" % (g, by_key[g], g))
            continue
        if p not in frozen:
            continue
        held += 1
        key, sha = frozen[p]
        if sha is None:
            hits.append("%s (uploaded as %s, but the entry records no sha1)" % (g, key))
        elif sha != px:
            hits.append("%s (uploaded as %s, pixel sha1 %s, would be %s)" % (g, key, sha, px))
    if hits:
        log("STOPPED: %s: uploaded item images would change; nothing of %s written: %s" % (fam, fam, "; ".join(hits)))
        log("  a redo needs the Game Master to move the entry under \"retired\" in %s first" % UPLOADED)
        raise SystemExit(4)
    return held  # this run's item images that are uploaded (each unchanged)
```

#2 [MEDIUM]: VW_ATLAS_WEAR silently overwrites an uploaded atlas-v6, has no key-only re-render for E4 step 10, and checks atlas-v5 only after replacing
Location: tools/models/make_atlas.py:926-944 (main_wear, the write step)
Expected:
- Decision 17 and the docstring: "the run stops, writing nothing, if ... atlas-v5.png changed".
- Build Order E4 step 10: "re-render that cell (VW_ATLAS_WEAR with that key only) under its own upload ask".
- Decision 3: uploaded files are frozen until their entry is retired (IconAtlasV6 is a decision-3 entry).
Actual:
- The v5 sha1 check runs after os.replace(part, final), so atlas-v6.png is already replaced when it stops.
- icons-v6.json, the source of IconRects KIT_CELLS, is written directly after the replace.
- The mode never reads uploaded-wear.json, and there is no key filter. A re-run after E3 rewrites art/icons/atlas-v6.png and icons-v6.json, with no check against the uploaded image and no proof of which cells moved since it.
Impact:
- After the E3 upload, any re-run (a test without VW_ATLAS_OUT, or an E4 redo) replaces the recorded, uploaded atlas without a retire step.
- A render drift (a driver update) would change all 46 cells unnoticed.
- The "writing nothing" promise is false in one stop path.
Fix: experience-designer (art session): replace lines 926-944 with the block below. Add a docstring sentence: VW_ATLAS_KEYS=<key,...> (or all, before the upload) names the cells that may change against an existing atlas-v6, and an uploaded atlas-v6 is frozen until IconAtlasV6 is retired. The Game Master records IconAtlasV6.sha1 as the printed "pixel sha1" (sha1 of q.tobytes()).
Current code:
```python
    final = os.path.join(out_dir, ATLAS_V6_NAME)
    part = final + ".part.png"
    vox.save_png(q[::-1].astype(np.float32) / 255, part)
    back = vox.load_image(part)
    if back.shape != q.shape or not (back == q).all():
        os.remove(part)
        raise RuntimeError("atlas-v6: the file read back is not the proven pixels; nothing written")
    os.replace(part, final)
    if hashlib.sha1(open(v5_path, "rb").read()).hexdigest() != v5_sha:
        raise RuntimeError("atlas-v5.png changed during the run")
    meta = json.loads(json.dumps(meta5))
    meta["atlas"], meta["version"] = ATLAS_V6_NAME, 6
    for k_ in meta["icons"]:
        meta["icons"][k_]["source"] = sources[k_]
    for k_, (x, y) in placed.items():
        meta["icons"][k_] = {"atlas": {"x": x, "y": y, "w": CELL, "h": CELL}, "source": sources[k_]}
    with open(os.path.join(out_dir, JSON_V6_NAME), "w", encoding="utf-8", newline="\n") as f:
        json.dump(meta, f, indent=1)
    write_v6_proof(v5, q, cells46, live, new_wear, titles, glyph_cols, os.path.join(out_dir, PROOF_V6_NAME))
```
Replacement code (complete block, paste as-is):
```python
    final = os.path.join(out_dir, ATLAS_V6_NAME)
    json_final = os.path.join(out_dir, JSON_V6_NAME)
    pix_new = hashlib.sha1(q.tobytes()).hexdigest()  # the "pixel sha1" this run prints and IconAtlasV6.sha1 records
    # E4 step 10: against an atlas-v6 already at the target, only the cells VW_ATLAS_KEYS names may change
    # (VW_ATLAS_KEYS=all accepts any of the 46, for a re-run before the upload)
    named = sorted(k for k in os.environ.get("VW_ATLAS_KEYS", "").split(",") if k)
    any_cell = named == ["all"]
    stray = [] if any_cell else sorted(set(named) - set(cells46))
    if stray:
        raise RuntimeError("VW_ATLAS_KEYS %s are not among the 46 cells; nothing written" % stray)
    if os.path.exists(final):
        cur = vox.load_image(final)
        if cur.shape != q.shape:
            raise RuntimeError("atlas-v6: %s is %s, the new atlas %s; nothing written" % (final, cur.shape, q.shape))
        moved = sorted(k for k, (x, y) in cells46.items() if not (q[y : y + CELL, x : x + CELL] == cur[y : y + CELL, x : x + CELL]).all())
        if not any_cell and moved != named:
            raise RuntimeError("atlas-v6: against %s the cells %s would change, VW_ATLAS_KEYS names %s; nothing written" % (final, moved, named))
    elif named and not any_cell:
        raise RuntimeError("VW_ATLAS_KEYS re-renders into an existing %s, and there is none; nothing written" % final)
    # decision 3: an uploaded atlas-v6 (uploaded-wear.json IconAtlasV6, not moved under "retired") is frozen by its pixel sha1
    up_path = os.path.join(WEAR_DIR, "uploaded-wear.json")
    if os.path.normcase(os.path.realpath(out_dir)) == os.path.normcase(os.path.realpath(ICONS)) and os.path.exists(up_path):
        with open(up_path, encoding="utf-8") as f:
            ent = json.load(f).get("IconAtlasV6")
        if isinstance(ent, dict) and ent.get("sha1") != pix_new:
            raise RuntimeError("atlas-v6 is uploaded (IconAtlasV6, pixel sha1 %s) and would become %s: the Game Master moves the "
                               "entry under \"retired\" first; nothing written" % (ent.get("sha1"), pix_new))
    if hashlib.sha1(open(v5_path, "rb").read()).hexdigest() != v5_sha:
        raise RuntimeError("atlas-v5.png changed during the run; nothing written")
    meta = json.loads(json.dumps(meta5))
    meta["atlas"], meta["version"] = ATLAS_V6_NAME, 6
    for k_ in meta["icons"]:
        meta["icons"][k_]["source"] = sources[k_]
    for k_, (x, y) in placed.items():
        meta["icons"][k_] = {"atlas": {"x": x, "y": y, "w": CELL, "h": CELL}, "source": sources[k_]}
    part, json_part = final + ".part.png", json_final + ".part"
    try:
        vox.save_png(q[::-1].astype(np.float32) / 255, part)
        back = vox.load_image(part)
        if back.shape != q.shape or not (back == q).all():
            raise RuntimeError("atlas-v6: the file read back is not the proven pixels; nothing written")
        with open(json_part, "w", encoding="utf-8", newline="\n") as f:
            json.dump(meta, f, indent=1)
        os.replace(part, final)
        os.replace(json_part, json_final)
    finally:
        for p_ in (part, json_part):
            if os.path.exists(p_):
                os.remove(p_)
    write_v6_proof(v5, q, cells46, live, new_wear, titles, glyph_cols, os.path.join(out_dir, PROOF_V6_NAME))
```

#3 [MEDIUM]: In a multi-family run, a later family's freeze (exit 4) stops the run only after earlier families have written
Location: tools/kit/make_wear.py:4501-4513 (refuse_switches). The cause is main's sequential `res = {f: run_family(f, a, log) for f in fams}` at 4663, together with freeze_items at 3535.
Expected: Decision 3 and the task: "exit 4 before any write", nothing written.
Actual: The freeze is per family.
- With `--family all` and uploads in capes or outfits, hats builds and writes its sheets, family FBX, item files, manifest and checks before capes stops with exit 4.
- The same happens for `--family all --only <hat>,<cape> --merge`.
- The session record words it as "before that family writes anything", which is honest but is not the contract.
Impact: An exit 4 run leaves changed files that the sha1-list proofs (A2, E4 step 3) do not expect. The uploaded images themselves stay safe, because each family passes its own freeze before writing.
Fix: experience-designer (art session): refuse (exit 5), before anything is built, a run that writes more than one family when a later family holds uploaded item images. Replace the head of refuse_switches with the block below; the --merge branch and the rest stay as they are. This depends on #1 (_real, frozen_items).
Current code:
```python
def refuse_switches(a, fams, log):
    """Switch combinations that would overwrite what they should not (exit 5, before anything is read or written)."""
    def refuse(why):
        log("REFUSED: %s; nothing written" % why)
        raise SystemExit(5)
    if a["family"] != "all" and a["family"] not in FAMILIES:
        refuse("--family %s is not one of %s" % (a["family"], ", ".join(list(FAMILIES) + ["all"])))
    default_out = os.path.normcase(os.path.abspath(a["out"])) == os.path.normcase(os.path.abspath(OUT_ROOT))
    if a["boxes-only"]:
        bad = [k for k in ("only", "merge", "stills", "draft", "coarse", "with-retired") if a[k]]
        if bad:
            refuse("--boxes-only runs whole families and writes only the manifests' boxes; it takes no --%s" % ", --".join(bad))
        return
```
Replacement code (complete block, paste as-is):
```python
def refuse_switches(a, fams, log):
    """Switch combinations that would overwrite what they should not (exit 5, before anything is read or written)."""
    def refuse(why):
        log("REFUSED: %s; nothing written" % why)
        raise SystemExit(5)
    if a["family"] != "all" and a["family"] not in FAMILIES:
        refuse("--family %s is not one of %s" % (a["family"], ", ".join(list(FAMILIES) + ["all"])))
    default_out = _real(a["out"]) == _real(OUT_ROOT)
    if a["boxes-only"]:
        bad = [k for k in ("only", "merge", "stills", "draft", "coarse", "with-retired") if a[k]]
        if bad:
            refuse("--boxes-only runs whole families and writes only the manifests' boxes; it takes no --%s" % ", --".join(bad))
        return
    # decision 3: a freeze stop writes nothing, so no family may write before a later family's freeze is known
    built = [f for f in fams if family_rows(f, a)]
    later = {_real(os.path.join(a["out"], f, "items")) for f in built[1:]}
    held = sorted(k for p, (k, _s) in frozen_items().items() if os.path.dirname(p) in later)
    if held:
        refuse("this run writes %s one after another, and %s are uploaded item images of a later one: its freeze (exit 4) "
               "would stop the run after an earlier family wrote; run one --family at a time" % (built, held))
```

#4 [MEDIUM]: Unexpected errors exit 0 under Blender in both tools, and any VW_ATLAS_WEAR value turns the mode on
Location: tools/kit/make_wear.py:4675-4676 (`__main__`) and tools/models/make_atlas.py:1005-1011 (main)
Expected: The documented exit codes (make_wear 2-6, make_atlas 2) are the contract the Game Master accepts runs on (A2 "exit 0"; E4 step 1 "exit 4"). An error must never read as success.
Actual: Blender with --background --python and no --python-exit-code exits 0 on a traceback; make_atlas.py:1009's own comment says so.
- make_wear catches nothing. In a --merge, a KeyError in merge_manifest or merge_checks after export_items (3599) leaves items/<group>.png and .fbx rewritten, the manifest or checks stale, and exit 0.
- make_atlas catches only RuntimeError. An OSError on os.replace (a viewer holding atlas-v6.png on Windows), a KeyError in OUTFIT_PARTS for an outfit _Glow mesh, or a StopIteration exits 0.
- `if os.environ.get("VW_ATLAS_WEAR")` is true for "0", so VW_ATLAS_WEAR=0 writes art/icons/atlas-v6.png.
Impact: A crashed or partial run is accepted as a pass, and files the run should not have touched are left changed.
Fix: experience-designer (art session):
- make_wear: wrap main() as below, and change the docstring line 79 to end with "6 --boxes-only, 7 an unexpected error (Blender alone would exit 0)".
- make_atlas: replace main()'s first branch as below. Any other value of VW_ATLAS_WEAR refuses; it must not fall through to the v4 mode, which writes atlas-v4.png.
Current code (make_wear.py:4675-4676):
```python
if __name__ == "__main__":
    main()
```
Replacement code (paste as-is):
```python
if __name__ == "__main__":
    try:
        main()
    except SystemExit:
        raise
    except BaseException:  # Blender exits 0 on a traceback: an unexpected stop must fail the run
        import traceback

        traceback.print_exc()
        print("STOPPED: unexpected error (exit 7); files this run wrote before it are not proven", flush=True)
        raise SystemExit(7)
```
Current code (make_atlas.py:1005-1011):
```python
def main():
    if os.environ.get("VW_ATLAS_WEAR"):
        try:
            return main_wear()
        except RuntimeError as e:  # Blender exits 0 on a traceback: a stop must fail the run
            print("STOPPED (VW_ATLAS_WEAR): %s" % e, flush=True)
            raise SystemExit(2)
```
Replacement code (paste as-is; the rest of main() is unchanged):
```python
def main():
    wear = os.environ.get("VW_ATLAS_WEAR")
    if wear is not None and wear != "1":
        print("STOPPED: VW_ATLAS_WEAR=%r; the wear mode runs only with VW_ATLAS_WEAR=1, and nothing else runs while it is set" % wear, flush=True)
        raise SystemExit(2)
    if wear == "1":
        try:
            return main_wear()
        except RuntimeError as e:  # Blender exits 0 on a traceback: a stop must fail the run
            print("STOPPED (VW_ATLAS_WEAR): %s" % e, flush=True)
            raise SystemExit(2)
        except Exception:  # any other error must fail the run too (a missing file, a locked atlas-v6.png on os.replace)
            import traceback

            traceback.print_exc()
            print("STOPPED (VW_ATLAS_WEAR): unexpected error; see the traceback", flush=True)
            raise SystemExit(2)
```

#5 [LOW]: Unknown switches and unknown --only names are accepted silently
Location: tools/kit/make_wear.py:3046-3059 (args)
Expected: The refusals are fail-closed (exit 5, nothing written).
Actual:
- Any token that is not a flag becomes a value key: `--boxesonly --stills` sets out["boxesonly"] = "--stills" and runs a full build into art/kit/wear.
- `--only W1_Hat_AcornCap,W1_Hat_Typo --merge` merges only the first name and does not report the second.
Impact: A typo turns a geometry-only or single-group run into a wider write than asked for.
Fix: experience-designer (art session): replace args() with the block below.
Current code:
```python
def args():
    a = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else []
    out = {"family": "all", "only": "", "stills": False, "draft": False, "out": OUT_ROOT, "body": "Brawler", "with-retired": False,
           "no-outfit-checks": False, "coarse": False, "boxes-only": False, "merge": False}
    i = 0
    while i < len(a):
        k = a[i].lstrip("-")
        if k in ("stills", "draft", "with-retired", "no-outfit-checks", "coarse", "boxes-only", "merge"):
            out[k] = True
            i += 1
        else:
            out[k] = a[i + 1]
            i += 2
    return out
```
Replacement code (complete block, paste as-is):
```python
FLAG_SWITCHES = ("stills", "draft", "with-retired", "no-outfit-checks", "coarse", "boxes-only", "merge")
VALUE_SWITCHES = ("family", "only", "out", "body")


def args():
    a = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else []
    out = {"family": "all", "only": "", "stills": False, "draft": False, "out": OUT_ROOT, "body": "Brawler", "with-retired": False,
           "no-outfit-checks": False, "coarse": False, "boxes-only": False, "merge": False}

    def refuse(why):
        print("REFUSED: %s; nothing written" % why, flush=True)
        raise SystemExit(5)
    i = 0
    while i < len(a):
        k = a[i].lstrip("-")
        if k in FLAG_SWITCHES:
            out[k] = True
            i += 1
        elif k in VALUE_SWITCHES and i + 1 < len(a) and not a[i + 1].startswith("--"):
            out[k] = a[i + 1]
            i += 2
        else:
            refuse("%s is not a switch of make_wear.py, or has no value (flags: --%s; with a value: --%s)" % (
                a[i], ", --".join(FLAG_SWITCHES), ", --".join(VALUE_SWITCHES)))
    names = {r[2] for r in WEAR} | {r[0] for r in WEAR}
    unknown = [s for s in out["only"].split(",") if s and s not in names]
    if unknown:
        refuse("--only names %s, which are no wear group or key" % unknown)
    return out
```

#6 [LOW]: Manifest and checks writes are not atomic, and --boxes-only's three-manifest write is not all-or-nothing
Location: tools/kit/make_wear.py:3614-3615 and 3641-3642 (run_family), 4637-4640 (boxes_main)
Expected: The refusals promise "nothing written", so a failed write should not leave half a file, or one manifest of three, behind.
Actual: Each file is written in place with open(p, "wb") or "w". A crash, a full disk, or a file held open by an editor on Windows truncates a manifest, or leaves hats written while capes and outfits are not.
Impact: A truncated or inconsistent committed record, recoverable from git. This is a rare path.
Fix: experience-designer (art session):
- Add write_atomic after manifest_bytes (3359-3361).
- Use it at the two run_family sites.
- Stage all three manifests in boxes_main before any replace.
The bytes are unchanged: json.dumps gives the same text json.dump wrote.
Current code:
```python
    with open(os.path.join(out, "wear-%s-manifest.json" % fam), "wb") as f:
        f.write(manifest_bytes(manifest))
```
```python
    with open(os.path.join(out, "wear-%s-checks.json" % fam), "w", encoding="utf-8", newline="\n") as f:
        json.dump(checks, f, indent=1, default=lambda o: o.tolist() if hasattr(o, "tolist") else (sorted(o) if isinstance(o, set) else str(o)))
```
```python
    for p, b in writes:
        os.makedirs(os.path.dirname(p), exist_ok=True)
        with open(p, "wb") as f:
            f.write(b)
```
Replacement code (paste as-is):
```python
def write_atomic(path, data):
    """bytes to path through a sibling .part file and os.replace: a crash leaves the old file or the new one, never half."""
    part = path + ".part"
    try:
        with open(part, "wb") as f:
            f.write(data)
        os.replace(part, path)
    finally:
        if os.path.exists(part):
            os.remove(part)
```
```python
    write_atomic(os.path.join(out, "wear-%s-manifest.json" % fam), manifest_bytes(manifest))
```
```python
    write_atomic(os.path.join(out, "wear-%s-checks.json" % fam), json.dumps(
        checks, indent=1, default=lambda o: o.tolist() if hasattr(o, "tolist") else (sorted(o) if isinstance(o, set) else str(o))).encode("utf-8"))
```
```python
    staged = []
    try:
        for p, b in writes:  # every manifest is staged before any replaces its file: all three or none
            os.makedirs(os.path.dirname(p), exist_ok=True)
            with open(p + ".part", "wb") as f:
                f.write(b)
            staged.append(p)
        for p in staged:
            os.replace(p + ".part", p)
    finally:
        for p, _b in writes:
            if os.path.exists(p + ".part"):
                os.remove(p + ".part")
```

#7 [LOW]: E4 step 3's sha1-list proof will see the outfit coverage renders that an outfit --merge rewrites
Location: reports/v1/roblox-architect-wardrobe-s10.md:713 (E4 step 3) against make_wear.py:4171-4176 (outfit_checks; on --merge it clears and re-renders coverage-<class>-*)
Expected: E4 step 3: "only items/<group>.png, items/<group>.fbx, the family manifest and its checks changed".
Actual: The A2 sha1 list covered all 412 files under art/kit/wear, including the git-ignored stills, round1 and outfits/coverage (.gitignore:21). An outfit merge rewrites its class's coverage renders. This is an accepted deviation, written in the docstring.
Impact: A correct outfit redo looks like a failed proof.
Fix: Game Master: take E4 step 3's list over tracked files only (`git ls-files -s art/kit/wear` before and after, or sha1 of `git ls-files art/kit/wear`), or exclude outfits/coverage/ from the list. No code change.

KID SAFETY:
- Paid grants: not applicable. These are offline Blender tools: no purchases, no remotes, no Studio, no uploads.
- ProcessReceipt count: not in this scope (Python tools); the Luau scopes answer it.
- PolicyService: not applicable. No paid random item or trading is touched; the 8 titles and 38 icons are display only.
- Free text between players: none. No TextBox and no text path. KIT_GLYPHS are fixed bitmaps, and the Medic glyph is a plus in the ribbon colour, deliberately not a red cross on white.
- Client-supplied amount/reward/position/outcome: not applicable (no handlers).

VERIFIED CORRECT:
- Security: no network, no Open Cloud key, no Studio and no upload in either diff. make_atlas never writes atlas-v5.png. main_wear has no write to ATLAS_V5, and VW_ATLAS_WEAR returns before VW_ATLAS_GEAR (1006-1013). make_voxels' frozen.json is never written: its only writer is Palette.__init__ (make_voxels.py:2172), and kit_palette (765) bypasses it with Palette.__new__.
- Data, decision 4: --boxes-only (4554-4636) refuses with exit 6 before any write. It refuses when:
  - the manifest does not re-serialise to its own bytes;
  - the pieces, their order or their triangles differ;
  - a mesh list differs from pieces[].meshes or items[].meshes;
  - a union is off by more than BOX_TOL 0.001;
  - an item PNG's pngSha1 or a sheet's pixel read-back differs;
  - an FBX read-back is off;
  - without_wear_fields(new) differs from the file.
  It writes only manifests: PNG, FBX, sheets and checks are untouched.
- Data, the committed manifests at df02d313 (checked with python -I):
  - all 3 round-trip json.dumps(indent=1) byte for byte, with LF only;
  - meshBoxes sits right after items, and pixelSha1 right after pngSha1 in all 38 items;
  - there are 166 boxes in pieces[].meshes order and no sheetsLag;
  - git diff 05014ec5..df02d313 changes only the 3 manifests (+2036/-0); art/icons is unchanged and holds no atlas-v6.
- Decision 10: the hinge gaps recomputed from the committed manifest give 70 rows, worst 0.0145, 0 outside 0.05. This matches the session record.
- Decision 4, --only: the refusal at 4526-4528 uses abspath, so --only into art/kit/wear without --merge exits 5.
- Decision 4, --merge:
  - cells come from the base (3491);
  - sheets are guarded by `if not base` (3537) and the family FBX the same way (3586), so neither is written;
  - only items/<group>.png and .fbx (export_items over the group's rows), the manifest and the checks are written;
  - merge_manifest (3687-3713) replaces the pieces, cells, layouts, items and meshBoxes rows in place, and sheetsLag is a sorted union;
  - merge_checks (3716-3751) recomputes every pass and the summary;
  - a full run builds the manifest fresh, so sheetsLag is cleared;
  - merge_base refuses missing groups, a manifest without meshBoxes or pixelSha1, and odd cell sizes (exit 5).
- Decision 3, inside one family: the freeze (3535) runs before that family's first write (sheets 3539, items 3455). Only os.makedirs comes earlier, and nothing in kitlib writes before it (grep). Retired entries and the note are skipped, and sheets are no longer frozen (decision 3).
- Decision 17:
  - Before anything is written, the run asserts 12 live = v5's Cos_Head_/Cos_Cape_ set, 26 new, 8 titles, and no title already in v5 (803).
  - New cells must be empty in v5 and must not overlap (819, 824).
  - Every pixel outside the 46 cells equals v5 in memory (920-922), and each of the 46 changed (923-925).
  - The file goes to a sibling .part.png, is read back equal to the proven pixels, and replaces the target with os.replace in the same folder (926-933).
  - Capes are turned π about the vertical (856), the v4 CapeMesh_ rule. view_axes puts the camera on the +Y "front" side, and the FBX import maps Roblox -Z to Blender +Y (as fbx_boxes documents), so hats show their front and capes their back.
  - The key map equals make_filing.py:85-87, and item PNGs are checked against pngSha1 (730).
  - The title control is Cos_Title_Starter within 8/255 (measured 1/255 in the record).
- Determinism and CRLF:
  - Boxes round to 4 decimals with +0.0 against -0.0, lists are sorted, and every dict keeps insertion order.
  - Every text write in the diffs is bytes or uses newline="\n": make_wear 3614, 3641, 4639; make_atlas 942. No CRLF path.
  - The atlas pixel sha1 was identical over two runs (session record).
- Cross-system: IconRects.luau keeps ATLAS_V6 = "" and KIT_CELLS = {} until E3, behind Theme.KitArt.Enabled. icons-v6.json is that table's source, and its cell places are pinned by the 12+26+8 assertion and manifest order.
- Not confirmed:
  - Visuals: the live hat and cape cells against v5 (side by side on atlas-v6-proof.png), outfit placement on the rig, and the badge look. These are judged on the proof sheet at E3 by Aiden.
  - Blender passing SystemExit codes through: the session record observed exits 4, 5 and 6.
  - The merge byte-identity of the item PNG and of the checks file rests on the session's scratch tests, not on a rerun by me.

WAITING ON AIDEN:
- None. The atlas-v6 upload is already Ask W and E3 in the spec.

FIX ORDER: #1, then #3 (uses #1's _real and frozen_items), then #2, #4, #5 and #6 in any order. #7 is the Game Master's. After #1-#6, re-prove:
- --boxes-only --family all: 0 changed, 3 manifests byte-identical.
- --only W1_Hat_AcornCap: exit 5.
- --out art/kit/wear (relative) with a wrong uploaded sha1 on a scratch copy of uploaded-wear.json: exit 4.
- --family all with an uploaded capes entry: exit 5.
- VW_ATLAS_WEAR=1 into scratch twice: identical pixel sha1; a second run without VW_ATLAS_KEYS against the first output is accepted only when no cell moved.

VERDICT: NEEDS FIXES

---
GAME MASTER: ADVERSARIAL VERIFICATION (workflow wf_dd0414cf-b1f, 2 luau-reviewer skeptics per MEDIUM+ finding)

#1 [MEDIUM] The uploaded-image freeze fails open: a relative --out, an entry with no sha1, or an entry whose file is misspelled each skips it: CONFIRMED
- skeptic 1: refuted=false severityIfReal=MEDIUM replacementOk=true
  The defect is real, and I checked it against the mirrored code at 154cc85e.
  
  1) The relative --out hole is confirmed. OUT_ROOT is absolute: kitlib/rig.py:15-16 builds GAME from dirname(abspath(__file__)), and make_wear.py:112-115 builds OUT_ROOT and UPLOADED from GAME. frozen_items (make_wear.py:3374) keys each entry by normcase(normpath(join(OUT_ROOT, file))), which is absolute. run_family (3486) sets out = os.path.join(a["out"], fam) without abspath, and freeze_items (3383) compares normcase(normpath(join(out, "items", g + ".png"))), which stays relative when --out is relative. I ran a python -I simulation from the game folder: `--out art/kit/wear` and `--out ./art/kit/wear/` both give match=False. The same values make refuse_switches' default_out test True (4508 uses abspath). So a full-family run, or the E4 `--only <g> --merge` redo, with a relative --out writes the real items/<g>.png and manifest with nothing frozen. merge_base and every write resolve the relative path against the game folder, and the documented invocation (`--python tools/kit/make_wear.py`) runs from the game folder. The run then logs nfrozen 0 (3646/3649). E4 step 1 (spec line 711) depends on this stop.
  
  2) The no-sha1 skip is real (3372: `or not v.get("sha1")`). Decision 3's schema (spec lines 67-73) requires sha1 on every entry, so a malformed entry fails open instead of refusing.
  
  3) The mistyped-file case is real. make_filing.uploaded_ids (make_filing.py:593-630) matches entries by group key and checks id, sha1 and fileSha1 but never `file`. Such an entry passes filing while make_wear never matches it to an output, so that item is never frozen.
  
  The mitigation is as the finding states. make_filing.py:619 refuses an entry whose sha1 differs from the manifest's new pixelSha1, so a changed image is caught before it is filed. The art is also in git, and uploaded-wear.json does not exist yet (ls art/kit/wear shows capes, hats, outfits, round1 and two board scripts), so nothing is exposed today. Live game behaviour is untouched because this is an offline Blender tool.
  
  MEDIUM is right: the tool works but breaks decision 3's "exit 4, nothing written" contract on reachable inputs. It could be argued down to LOW because of the downstream catch, but not up.
  replacement note: The replacement is correct and complete for the three holes.
  
  - _real uses normcase(realpath). That makes a relative path absolute against the cwd, resolves junctions, and does not need the path to exist. My simulation shows `art/kit/wear`, `./art/kit/wear/` and the absolute OUT_ROOT all match the frozen key, and into_root is True for each. dirname(join(a["out"], fam)) gives back a["out"] even with a trailing slash.
  - frozen_items keeps entries that have a file but no sha1, stored as None. It still skips "retired", "note" (not a dict) and entries with no file. IconAtlasV6 resolves to art/icons/atlas-v6.png, which is never a run output, so it is unaffected.
  - freeze_items refuses in three cases: a None sha1, a changed pixel sha1, and (only when writing into art/kit/wear) a top-level entry keyed by one of this run's groups that names a different file. --out to another folder stays free, as decision 4 requires.
  - The E4 retire flow still works: once an entry moves under "retired", its key is no longer top-level and the run proceeds.
  - The return value (held) keeps its meaning, so the callers at 3535, 3646 and 3649 need no change. The exit code stays 4, and freeze_items still runs before any sheet or item write (3535 comes before 3536-3539).
  - Nothing else calls frozen_items (grep found only 3380). The with-open change is harmless.
  
  Optional: the module docstring's freeze paragraph (lines 70-73) could say that no-sha1 and mismatched-file entries are refused. This is documentation only, not a correctness issue.
- skeptic 2: refuted=false severityIfReal=MEDIUM replacementOk=true
  I could not refute it. The main defect is real, and I reproduced it.
  
  1. Relative --out. In kitlib/rig.py:15-16, GAME is built from os.path.abspath, so OUT_ROOT (make_wear.py:113) and every key that frozen_items makes (:3374) are absolute. freeze_items (:3383) only does normcase(normpath(join(out, ...))), so a relative --out stays relative. From the game folder with `--out art/kit/wear`, python -I printed NO MATCH for hats/items/W1_Hat_A.png. refuse_switches (:4508) compares the same input with abspath and gets True, so it calls that run the default output. A full-family run, or `--only g --merge` (merge_base opens the relative path fine), then writes the real art/kit/wear/<fam>/items/*.png with no freeze. It logs "0 uploaded item images unchanged". That breaks decision 3 as written (spec :75): the file is an output of this run but is not frozen.
  
  2. No sha1. An entry with a file but no sha1 is dropped by `not v.get("sha1")` (:3373), so the guard passes a malformed entry. The decision 3 schema (spec :70) always has a sha1, so this is hardening rather than a spec break, but failing closed is right.
  
  3. Misspelled file. An entry keyed by a group (the schema key is "<group>") with a misspelled file never matches, so that group's image is not frozen. Same kind of hardening.
  
  Mitigating facts:
  - uploaded-wear.json does not exist at 154cc85e, so nothing is frozen today.
  - The documented E4 step 1 (spec :711) and the docstring invocation give no --out. The absolute OUT_ROOT is then used, and the freeze works.
  - Decision 19 commits the images before upload, so an overwrite can be undone with git.
  
  One correction to the finding: the "make_filing sha1 refusal" backstop is not in the reviewed commit. At 154cc85e, make_filing.py:426-433 only checks sheet ids; the item sha1/pixelSha1 checks from spec :460 exist only in the uncommitted working tree. That makes the finding slightly stronger.
  
  Severity: MEDIUM is right. Under the team table this is a guard that is missing on an unlikely path: it works on the documented path and is wrong on a plausible one. It is offline tooling with no effect on the live game or Studio, which is why it is not HIGH.
  replacement note: I ran the replacement under python -I with a mock OUT_ROOT and uploaded-wear.json. The entry set had a note, IconAtlasV6 with file ../../icons/atlas-v6.png, and a retired list. Results:
  - absolute --out, same pixels: held 1
  - relative --out, same pixels: held 1
  - relative --out, pixel change: exit 4
  - entry with no sha1: exit 4
  - misspelled file keyed by the group: exit 4
  - scratch --out with changed pixels: held 0 (stays free, as decision 4 says --out <folder> stays free)
  - retired-only entry: held 0
  - trailing-slash relative --out: exit 4
  
  _real (normcase(realpath)) makes a relative path, a different spelling or a junction resolve to the same files as OUT_ROOT. It matches refuse_switches' abspath intent.
  
  into_root uses dirname(join(a["out"], fam)) == OUT_ROOT. A trailing slash and an empty out ("") both resolve correctly, and the misspelled-file refusal fires only for runs that write into art/kit/wear.
  
  The return value (held) and the log and exit codes keep their meaning. The with-open also closes the handle that the old open() leaked.
  
  It is Python offline tooling, so there is no Luau or live-game exposure, and gating is unaffected.
  
  Optional, not blocking:
  - The module docstring line about the freeze could mention that a missing sha1 or a mismatched file also exits 4.
  - The by_key check assumes the schema rule key == group with file "<family>/items/<group>.png" (spec :70). A non-group key such as IconAtlasV6 never collides.

#2 [MEDIUM] VW_ATLAS_WEAR silently overwrites an uploaded atlas-v6, has no key-only re-render for E4 step 10, and checks atlas-v5 only after replacing: CONFIRMED
- skeptic 1: refuted=false severityIfReal=LOW replacementOk=false
  The finding is partly real, and its severity is too high. I read make_atlas.py at 154cc85e (main_wear, lines 775-949), spec decisions 3 and 17, and build order A3, E3 and E4 (spec lines 67-76, 175-189, 634, 705-720).
  
  REAL, part (a): the docstring (lines 50-53) promises the run "stops, writing nothing, if ... atlas-v5.png changed". The code runs `os.replace(part, final)` at line 934 and only then compares the v5 sha1 (lines 935-936). If v5 changed, atlas-v6.png is already replaced, icons-v6.json is not rewritten (a stale pair if an earlier run left one), and the run exits 2.
  
  REAL, part (b): icons-v6.json is opened and dumped directly (line 942), with no .part file and no replace.
  
  REAL but deferred, part (c): E4 step 10 says "VW_ATLAS_WEAR with that key only". The mode has no key filter. The precedent VW_ATLAS_ONLY (main, around lines 1018-1125) starts from the existing atlas and renders only the named keys. VW_ATLAS_WEAR always starts from v5 and renders all 46 cells.
  
  OVER-READ, part (d): decision 3's freeze belongs to make_wear.py and covers "the uploaded item images" ("every top-level entry whose file is an output of this run"). The spec gives make_atlas.py no freeze duty for IconAtlasV6, and E4 step 10 has no step that retires the atlas. Today there is no uploaded-wear.json and no art/icons/atlas-v6.png (the state.json A3 note says the mode was "test-run to scratch, art/icons untouched"). An overwrite would also only touch a git-tracked working file. Decision 19 commits it before any upload, and the uploaded asset and its recorded sha1 do not change.
  
  SEVERITY: LOW, not MEDIUM. This is an offline Blender tool with no live or Studio path. Atlas-v5 can only change mid-run if someone runs VW_ATLAS_GEAR at the same time or does a git checkout. E4 is a later, conditional redo loop. Part (c) belongs in next_planned before any E4 redo of an item that has a cell; it should not block A5.
  replacement note: The replacement fixes (a) and (b) correctly. Its key-only and freeze logic is wrong for the spec.
  
  1. VW_ATLAS_KEYS does not re-render "that key only". It still renders all 46 cells from v5 and then demands that the other 45 match the existing atlas-v6 exactly. The renderer is EEVEE on the GPU with TAA 16 (setup_cell, lines 250-271), so a driver or Blender update between E3 and E4 can move every cell. Every step-10 run is then refused, and the only way through is VW_ATLAS_KEYS=all, which drops the proof. The precedent design (VW_ATLAS_ONLY) is the one to follow: start from the existing atlas-v6.png and render only the named keys, so the other cells cannot move.
  
  2. The freeze adds a retire step for IconAtlasV6 that decision 3 and E4 do not define. The "retired" schema is keyed by group. As written, it would refuse the step-10 run the spec asks for.
  
  3. With named = [] and an existing atlas-v6, a plain re-run is refused unless it is pixel-identical. That is a new behaviour the spec does not have.
  
  Minimal correct fix now (a and b), replacing lines 926-943:
  
  ```
      final = os.path.join(out_dir, ATLAS_V6_NAME)
      json_final = os.path.join(out_dir, JSON_V6_NAME)
      if hashlib.sha1(open(v5_path, "rb").read()).hexdigest() != v5_sha:
          raise RuntimeError("atlas-v5.png changed during the run; nothing written")
      meta = json.loads(json.dumps(meta5))
      meta["atlas"], meta["version"] = ATLAS_V6_NAME, 6
      for k_ in meta["icons"]:
          meta["icons"][k_]["source"] = sources[k_]
      for k_, (x, y) in placed.items():
          meta["icons"][k_] = {"atlas": {"x": x, "y": y, "w": CELL, "h": CELL}, "source": sources[k_]}
      part, json_part = final + ".part.png", json_final + ".part"
      try:
          vox.save_png(q[::-1].astype(np.float32) / 255, part)
          back = vox.load_image(part)
          if back.shape != q.shape or not (back == q).all():
              raise RuntimeError("atlas-v6: the file read back is not the proven pixels; nothing written")
          with open(json_part, "w", encoding="utf-8", newline="\n") as f:
              json.dump(meta, f, indent=1)
          os.replace(part, final)
          os.replace(json_part, json_final)
      finally:
          for p_ in (part, json_part):
              if os.path.exists(p_):
                  os.remove(p_)
  ```
  
  Keep write_v6_proof and the print after it unchanged.
  
  Part (c) becomes a next_planned item for the art session, due before any E4 redo of an item that has a cell. VW_ATLAS_KEYS=<key,...> loads art/icons/atlas-v6.png and refuses unless its pixel sha1 equals uploaded-wear.json IconAtlasV6.sha1, which proves it starts from the uploaded image. It renders only the named keys (each one must be in cells46) into that image, proves that every pixel outside the named cells is unchanged from the loaded file and that every named cell moved, then writes the files through the same .part and replace path.
- skeptic 2: refuted=false severityIfReal=LOW replacementOk=false
  Two parts of the finding are real, one part is overstated, and the severity is too high.
  
  Real 1: the docstring promise is broken. The make_atlas.py docstring (line 52) says the run stops, writing nothing, if atlas-v5.png changed. In main_wear the v5 sha1 check (lines 934-935) runs only after os.replace(part, final) at line 933, so that stop path leaves a new atlas-v6.png behind and no icons-v6.json. icons-v6.json (lines 942-943) is also written directly, not through a .part file. In practice this can hardly happen: nothing in the run writes atlas-v5.png (out_dir is VW_ATLAS_OUT or ICONS, the file is always atlas-v6.png, and the palette goes to tmp). The precedents do the same thing: main_gear checks v4 after saving atlas-v5 (lines 590-599). The v6 mode is already stricter than they are (a .part file and a read-back proof).
  
  Real 2: there is no key-only option. Spec E4 step 10 (line 720) says to re-render that cell with VW_ATLAS_WEAR and that key only. main_wear has no key filter and always renders all 46 cells. It also proves the result only against v5 (lines 916-925), never against an existing atlas-v6. But E4 is a later, conditional redo loop. Decision 17 (lines 175-187) asks only for the full run, written in A3 and run in D3, and the code meets every stop rule decision 17 lists.
  
  Overstated: decision 3 (lines 67-76) does not freeze IconAtlasV6. Its freeze is a make_wear.py rule covering "the uploaded item images" whose file is an output of that run. Nothing requires make_atlas.py to read uploaded-wear.json. Neither atlas-v6.png nor uploaded-wear.json exists at 154cc85e (ls-tree), so there is nothing to overwrite yet. After E3 the uploaded atlas is committed before upload (decision 19), so any re-run shows in git and is recoverable. The Roblox asset itself does not change.
  
  Impact: none on players or the live game. This is an offline Blender tool, and the publish-safety rules do not apply to it. LOW, not MEDIUM.
  
  Replacement: the reordering and the atomic JSON write are correct. The key-only path is not a real key-only re-render. It still renders all 46 cells, then demands that the other 45 match the existing atlas-v6 byte for byte. That depends on EEVEE re-renders being deterministic, which is not proven. If they are not, step 10 always stops, and the only way through is VW_ATLAS_KEYS=all plus retiring the entry, which defeats the proof. This differs from the tool's own VW_ATLAS_ONLY pattern (lines 1018-1125), which renders only the named keys and pastes them into the existing file. The added IconAtlasV6 freeze also writes a sha1 contract the spec never set.
  replacement note: A minimal correct fix for now: move the atlas-v5.png sha1 check above the first write (before vox.save_png of the .part file), and write icons-v6.json to json_final + ".part" first. Then os.replace both files after the read-back proof, and remove both .part files in a finally block. That makes the docstring's "nothing written" true.
  
  Defer E4 step 10 to the redo loop and build it the VW_ATLAS_ONLY way. VW_ATLAS_KEYS=<k,...> loops only over those keys among the 46, loads the existing atlas-v6.png from out_dir (stops if it is missing or a different shape), and pastes only those cells. It then proves that pixels outside the named cells are byte-identical to the existing v6 file, plus the v5 proof outside the 46. Render only the named cells; never demand that full re-renders match byte for byte.
  
  An IconAtlasV6 freeze is optional hardening and not a spec requirement. If one is added, the spec or uploaded-wear.json note must first define the sha1 it compares against, for example the "pixel sha1" this run prints.

#3 [MEDIUM] In a multi-family run, a later family's freeze (exit 4) stops the run only after earlier families have written: CONFIRMED
- skeptic 1: refuted=false severityIfReal=LOW replacementOk=false
  The defect is real, but it is narrower than the finding says and its severity is too high. Checked against make_wear.py at 154cc85e, which is byte-identical to the worktree.
  
  How it happens: freeze_items (3378-3391) is called inside run_family (3535), after that family is painted and before it writes anything. main runs the families one after another (4663: `res = {f: run_family(f, a, log) for f in fams}`). So with `--family all`, or `--family all --only <hat>,<cape> --merge`, hats writes its item PNG and FBX, sheets, family FBX, manifest and checks. Capes (or outfits) then raises SystemExit(4). A checks file always differs after a full run because of its "seconds" field. Decision 3 (spec line 75) says "exit 4 on a pixel change, nothing written", so a multi-family run does break the literal contract.
  
  Why it is overstated:
  1. It is latent. art/kit/wear/uploaded-wear.json does not exist at 154cc85e, so frozen_items() returns {} and nothing is frozen until step C3 records the uploads.
  2. The stated impact is wrong. A2's command is `--family all --boxes-only`, which goes through boxes_main (4570). That path never calls freeze_items and is already all-or-nothing (exit 6, writes collected then flushed). E4 step 1 is single-family (`--family <fam> --only <group> --merge`). Neither documented sha1-list proof can reach this path.
  3. It is old behaviour, documented. The pre-A2 code (05014ec5) also froze per family inside run_family, under the same main loop. The A2 docstring (lines 76-78) says "a change stops that family before it writes anything", and the log line says "nothing of <fam> written", which is accurate. Decision 3 points at the same per-family site (:3385-3391).
  4. Nothing irreversible is written. Every earlier-family write has passed that family's own freeze, so no uploaded image changes. Everything is in git (decision 19 is commit-before-upload), so `git checkout` recovers it.
  
  This is offline tooling with no live or Studio effect, so LOW, not MEDIUM.
  replacement note: The replacement cannot be pasted as-is:
  
  1. **Undefined name.** `_real` is not defined anywhere in make_wear.py or tools/kit (checked with grep). refuse_switches runs first on every invocation (main, 4652), so `default_out = _real(...)` raises NameError on every run. That includes A2's `--family all --boxes-only` and E4, so the tool breaks completely.
  2. **Not a complete function.** It ends with "(the --merge branch and the --only refusal below stay as they are)" instead of the full code.
  3. **Too strict.** It refuses (exit 5) every default-output multi-family run as soon as any later family has any uploaded image, even if nothing would change. Decision 3 stops a run only on a pixel change. After C3 all 38 images are uploaded, so every `--family all` full run is refused. That is the only way to render the hub and match views, because stills() needs CACHE["hats"] and CACHE["capes"] in the same process (4395, 4440-4441). The same applies to `--family all --only X,Y --merge` when X and Y themselves were retired, because `held` counts every frozen image in the later family's items folder, not only the groups being written.
  
  **Acceptable LOW fixes, either one:**
  - **(a) Docs only.** State in the docstring and in the decision 3 amendment that the freeze is per family: with `--family all`, earlier families may have written when a later one stops with exit 4. Run one `--family` at a time after uploads.
  - **(b) The conservative refusal, made correct.** Define `norm = lambda p: os.path.normcase(os.path.normpath(os.path.abspath(p)))`, which matches frozen_items' key form. Use `default_out = norm(a["out"]) == norm(OUT_ROOT)`. Add the check only when `len(built) > 1`: `later = {norm(os.path.join(a["out"], f, "items")) for f in built[1:]}` and `held = sorted(k for p, (k, _s) in frozen_items().items() if os.path.dirname(p) in later)`. Keep the merge branch and the --only refusal verbatim. Write the whole function out, and note in the docstring that post-upload `--family all` runs (hub and match stills) need `--out <folder>`.
  
  A true all-or-nothing fix would split run_family into prepare (build, paint, freeze) and write phases. It would have to re-call kitlib.configure (CLASS_SHEET, CELL) per family before that family's write phase. That is too risky for a LOW finding.
- skeptic 2: refuted=false severityIfReal=LOW replacementOk=false
  The behaviour is real, but the severity is too high. At 154cc85e, main (make_wear.py:4663) runs `res = {f: run_family(f, a, log) for f in fams}`. Each run_family checks the freeze only for its own family (freeze_items at :3535, after painting) and then writes its own sheets, family FBX, items, manifest and checks (:3537-3646). So with `--family all`, or `--family all --only <hat>,<cape> --merge`, hats has already written when a capes or outfits freeze raises SystemExit(4). The merge bases of every family are proven before any family is built (refuse_switches :4518-4521). The freeze has no such pre-check, so a literal "exit 4, nothing written" (spec decision 3, line 75) does not hold for the run as a whole.
  
  Why LOW and not MEDIUM:
  (1) This is an offline Blender tool. It has no Studio or live effect and no publish-safety effect.
  (2) The family that wrote first had already passed its own freeze. Its uploaded item images are pixel-identical, and what it wrote is exactly what a correct `--family hats` run writes. The sheets and the family FBX are working files by decision 3 (spec line 76).
  (3) The tool's own docstring says the freeze works per family: "stops that family before it writes anything (exit 4)", lines 76-78.
  (4) The impact claim is wrong for the steps it names. A2 uses `--boxes-only`, which goes through boxes_main and never calls freeze_items, and it already writes nothing unless every family passes (:4625-4632). E4.1 runs a single `--family <fam>` (spec line 711). Neither documented proof takes the multi-family freeze path.
  (5) art/kit/wear/uploaded-wear.json does not exist yet, so frozen_items() returns {} and the freeze cannot fire today.
  
  The finding should stay as a LOW note: either word decision 3 per family, or block the multi-family case narrowly.
  replacement note: The proposed replacement is broken and over-broad.
  
  (1) `_real` is not defined anywhere in make_wear.py or kitlib (grep finds nothing). The replacement also rewrites the existing `default_out` line to call `_real`, and that line runs on every call before any branch. Every invocation would therefore fail with a NameError, including the A2 `--family all --boxes-only` run and every E4 redo.
  
  (2) It refuses any multi-family run in which a later family holds any uploaded item, whether or not its pixels would change. Once the 38 items are uploaded, every `--family all` run is refused. That run is the only way to render the hub and match views: they are drawn only when outfits stills run with hats and capes already in CACHE (:4395, hub_and_match :4440). So the fix would remove a working feature to close a LOW gap.
  
  (3) It is not a complete block to paste as-is. It ends with a placeholder comment for the rest of refuse_switches.
  
  (4) It moves the new refusal ahead of the --merge branch. `--merge` without `--only` (family_rows then returns every row) would get the freeze message instead of "--merge ... give --only <group>".
  
  A correct LOW fix is either:
  - (a) amend decision 3 and the docstring to say "per family; with --family all the earlier families' outputs stand", and make the exit-4 log line list the families already written; or
  - (b) a narrow refusal that defines its path normalisation inline, `norm = lambda p: os.path.normcase(os.path.normpath(os.path.abspath(p)))`, matching frozen_items' normcase(normpath(join(OUT_ROOT, file))). It should apply only when `not a["stills"]` and `not a["boxes-only"]`, should be placed after the existing --merge and --only checks, and should leave the `default_out` line untouched.

#4 [MEDIUM] Unexpected errors exit 0 under Blender in both tools, and any VW_ATLAS_WEAR value turns the mode on: CONFIRMED
- skeptic 1: refuted=false severityIfReal=MEDIUM replacementOk=true
  The finding is real. I could not refute it, and I confirmed it at 154cc85e and by running Blender itself.
  
  1) Blender exits 0 on a traceback. `blender --help` (5.1.1) says `--python-exit-code` sets the exit code on a Python exception and that "zero disables". The documented invocations (make_wear.py:4, make_atlas.py:4, spec line 630) never pass it, and `git grep python-exit-code` finds nothing in the repo. I ran scratch probes with that same invocation, `--factory-startup --background --python`, and none of them touched the repo:
  - a script that raises KeyError: exit 0;
  - `raise SystemExit(2)`: exit 2.
  
  2) make_wear.py:4675-4676 is a bare `main()` with no handler. Even the tool's own explicit stops exit 0:
  - export_items writes items/<g>.png (save_png, :3455) and items/<g>.fbx (export_fbx, :3471), then raises RuntimeError "item UVs leave its image" at :3474;
  - in a `--merge` run, merge_manifest (:3610) runs after export_items (:3599).
  Either way the item files are rewritten and the run exits 0. The docstring's exit-code contract (:79, codes 2-6) does not hold for these paths. Spec A2 (line 631) accepts the run on "exit 0" plus a file list.
  
  3) make_atlas.py:1005-1011 catches only RuntimeError. main_wear can also raise other errors:
  - OSError from `open()` or from `os.replace(part, final)` (:927-ish, an atlas-v6.png locked on Windows);
  - StopIteration from `next(...)` in the outfits branch;
  - KeyError on `classes[cls]`, `OUTFIT_PARTS[slot]` or `sources[k_]`;
  - any error inside write_v6_proof, which runs after atlas-v6.png and icons-v6.json are already written.
  All of these exit 0.
  
  4) VW_ATLAS_WEAR=0 is truthy at :1006, so it runs the wear mode, as stated.
  
  Severity: MEDIUM is right. This is offline art tooling with no live-game or publish impact. The damage is bounded:
  - freeze_items stops before any write if an uploaded item image would change (exit 4);
  - a stale pngSha1 is later refused by --boxes-only (exit 6) and by make_filing.
  So this is not HIGH. It is above LOW because the contract that runs are accepted on (an exit code) reads a crash as a pass.
  
  The replacement is correct. I ran the proposed make_wear wrapper under Blender 5.1.1:
  - an OSError in main gives exit 7 and prints the traceback;
  - `raise SystemExit(5)` passes through as 5;
  - a normal return gives 0.
  In the make_atlas block the order is right: RuntimeError before Exception, and VW_ATLAS_GEAR and the v4 path stay unchanged after it. Both blocks fit the cited lines (make_atlas main is 1005-1011, docstring exit codes at make_wear.py:79).
  replacement note: This is a refinement, not a blocker. The proposed guard `if wear is not None and wear != "1"` now refuses an empty VW_ATLAS_WEAR (for example `VW_ATLAS_WEAR= blender ...` in bash). Today an empty value falls through to the default v4 mode, and VW_ATLAS_OUT already treats "" as unset (`or ICONS`, :780). To keep empty meaning unset, use `wear = os.environ.get("VW_ATLAS_WEAR") or None` before the check, or test `if wear and wear != "1":`. Pre-existing and out of the Slice 10 diff: the VW_ATLAS_GEAR and default v4 modes of make_atlas.main also exit 0 on a traceback. A follow-up could wrap all of main the same way. No live-game code or gating is affected, because both files are offline Blender tools.
- skeptic 2: refuted=false severityIfReal=MEDIUM replacementOk=true
  I could not refute this finding. The defect is real and I confirmed each claim at 154cc85e.
  
  (1) Blender exits 0 on a traceback. When Blender runs a script with --background --python, an uncaught exception prints the traceback and Blender then exits 0. Only the --python-exit-code flag changes that, and its default is 0. No invocation in the repo passes that flag: the documented command lines at make_wear.py:4 and make_atlas.py:4, and the A2 command in spec line 630, all omit it. make_atlas.py:1009's own comment states the same fact. sys.exit/SystemExit is honoured, which is how exits 2-6 already work.
  
  (2) make_wear catches nothing. make_wear.py:4675-4676 is a bare `main()`. In run_family, export_items writes items/<group>.png and .fbx (line 3599) before merge_manifest (3605) and the manifest write (3614). An exception in between leaves the item files rewritten, the manifest stale and the exit code 0. It also skips the frozen-hash check after the run (4664-4668), so the exit 2 for a changed frozen file never happens. In --boxes-only, the write loop at 4637-4640 has the same partial-write exposure.
  
  (3) make_atlas catches only RuntimeError. Line 1009 has `except RuntimeError` only. Other errors in main_wear exit 0:
  - FileNotFoundError from open(v5_path) or a manifest (783, 791)
  - KeyError from classes[cls] (859, 884)
  - StopIteration from next(...) (858)
  - OSError from os.replace(part, final) (933), plausible on Windows if atlas-v6.png is locked
  - any error in write_v6_proof
  
  A crash in write_v6_proof is the worst case: atlas-v6.png and icons-v6.json are already written when it runs.
  
  (4) VW_ATLAS_WEAR=0 turns the mode on. `os.environ.get("VW_ATLAS_WEAR")` at line 1006 returns the string "0", which is truthy, so the wear mode runs.
  
  The spec makes exit codes part of how runs are accepted. A2 says "Expect: ... exit 0" and "prove --only W1_Hat_AcornCap without --merge exits 5" (spec lines 631-632). So an error that exits 0 meets the exit-code half of that check. The traceback still shows on stderr and the summary line (BOXES-ONLY / ATLAS V6 written) does not print, so a careful log reader would catch it. That is why this is MEDIUM rather than HIGH.
  
  Scope: the Build Order's A5 step names "the make_wear and make_atlas diffs". The exit-code contract (make_wear.py:79) and main_wear are new in df02d313. These are offline tools, so there is no effect on live players or publish safety.
  replacement note: Both replacement blocks are correct and complete. They cannot affect live behaviour, because these are offline Python tools and nothing in Studio or the gating changes.
  
  make_wear:
  - `except SystemExit: raise` keeps exit codes 2-6 working.
  - `except BaseException` turns any other error, KeyboardInterrupt included, into SystemExit(7). Blender honours that the same way it honours the existing raises.
  - Updating the docstring at line 79 keeps the documented contract true.
  
  make_atlas:
  - `except Exception` does not swallow SystemExit.
  - `return main_wear()` keeps its behaviour, since main_wear returns None.
  - Refusing any value other than "1" fails closed.
  
  Minor notes, none blocking:
  (a) An empty VW_ATLAS_WEAR (for example `VW_ATLAS_WEAR= blender ...` in bash) now refuses with exit 2. Before, it ran the default v4 mode. This is a harmless change on a pre-existing path, and it fails loudly.
  (b) The VW_ATLAS_GEAR mode and the default make_atlas mode still exit 0 on a traceback. Both predate Slice 10, so they are acceptable out of scope. Wrapping `if __name__ == "__main__": main()` at make_atlas.py:1132 the same way as make_wear would cover every mode.
  (c) The make_atlas unexpected-error message could say that atlas-v6.png and icons-v6.json may already be written: os.replace at line 933 runs before the JSON and the proof. make_wear's message already says this.
  (d) Optional belt and braces: add `--python-exit-code 1` to the documented invocation lines (make_wear.py:4, make_atlas.py:4) and to the spec's A2 command.

DEVIATIONS JUDGED:
- ACCEPT: mesh_boxes boxes only the vertices on faces rather than literal bounds(seat_verts(Q)). That is what Studio keeps; the A2 log has no loose vertices, and the FBX read-back would flag any difference.
- ACCEPT: --boxes-only adds refusals beyond decision 4 (own-bytes round trip, piece order and triangles, item pngSha1, sheet pixel read-back, item FBX read-back within 0.001). All are stricter and all exit 6 before any write (make_wear.py:4554-4636).
- ACCEPT: --boxes-only refuses --only/--merge/--stills/--draft/--coarse/--with-retired with exit 5, not 6. Switch refusals keep exit 5's meaning.
- ACCEPT: hinge-face gaps are printed, not refused, in --boxes-only. Decision 10 makes make_filing the refusal point. Recomputed from the committed manifest: 70 rows, worst 0.0145, 0 outside 0.05.
- ACCEPT (LOW drift risk, no issue): HINGE_TOL 0.05 is a literal mirroring Theme.KitArt.HingeTolerance. It only feeds a report; make_filing is the gate that must read Theme.
- ACCEPT: --only is also refused when --out names art/kit/wear itself (abspath). This is stricter than the spec and matches its intent.
- ACCEPT: --merge refuses --stills/--draft/--coarse/--no-outfit-checks/--with-retired and a manifest without meshBoxes/pixelSha1, and proves every family's base before any build.
- ACCEPT with LOW #7: --merge also re-renders the merged class's outfit coverage renders (git-ignored outfits/coverage). E4 step 3's sha1 list must exclude them.
- ACCEPT: --merge rewrites the manifest's budget and glowCap from the code constants. They are constants, not group rows, and identical today (merge tests: manifest equal except sheetsLag).
- ACCEPT: merge_checks keeps the last full run's stills list and seconds.
- ACCEPT: a merged item FBX differs only in Blender's export timestamp. FBX bytes are not frozen or hashed by decisions 3 and 4, KitDigest is geometry-based, and E4 step 3 expects the item FBX to change.
- ACCEPT: sheets are no longer frozen (decision 3: working files). FINDING #1: the rule that skips entries without file and sha1, and the relative-path comparison, fail open.
- FINDING #3: the freeze is per family ('before that family writes anything'), so --family all can write an earlier family before a later one exits 4. Decision 3 says nothing written.
- ACCEPT: exit codes 2/3/4/5/6 as documented. FINDING #4: unexpected errors still exit 0 under Blender.
- ACCEPT: make_atlas takes v5 rects from icons-v5.json, the byte-proof baseline. The 12-live/26-new/8-title assertion (make_atlas.py:803) pins it.
- ACCEPT: make_atlas adds a stop when any of the 46 cells did not change (stricter).
- ACCEPT: new cells take the free cells after v5's last used one in reading order (earlier holes not reused). Decision 17 forbids only overlap and non-empty cells, both checked (819, 824).
- ACCEPT the code, NOTE the record: the session record says outfits are drawn in Skin_Default, but main_wear wears the class's MetaConfig Look skin (classes[cls][0]); the docstring agrees with the code. The look is judged on the proof sheet.
- ACCEPT: Kit title badge = the Starter ribbon (make_voxels.banner) in the class Look band colour with a class glyph, gold where contrast >= 2.0 else shade 0.38, from an in-memory palette (frozen.json never written). The Cos_Title_Starter control must match v5 within 8/255 (measured 1/255). Decision 17 leaves the look to the art session; the Medic glyph avoids a red cross on white.
- FINDING #2: only atlas-v6.png goes through the temp-file-and-verify path. icons-v6.json is written directly, the v5-changed stop runs after the replace, there is no key-only re-render for E4 step 10, and there is no freeze for an uploaded atlas-v6.
- PROCESS NOTE (not a code issue): the run had no Cycle or Report path input. The review proceeded because the workflow task names the step, makes it read-only and requires the report to be returned, not written.
