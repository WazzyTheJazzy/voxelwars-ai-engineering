=== REVIEW REPORT ===
Cycle: Release 2 "Wardrobe", Slice 10, A5 review round 2, scope make_filing (no cycle number was given; this is the workflow's step)
Studio: not used (offline scope; place "VoxelWars", placeId 102398406188704, universe 10773531246)
Report path: none. The text goes back to the workflow in "report"; this run writes no report file.
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-wardrobe-s10.md (decisions 3-8, 10, 15, 17; Template frames 215-237; Tools and chunks 452-479; Build Order 618-731; R1, R5, R15)
Task: review tools/kit/make_filing.py (the whole file, plus git diff 3f444a6f..c618ec6e) and the generated world/46_file_wear.luau preview; judge every DEVIATION in reports/v1/luau-scripter-s10-a3.md; confirm or refute the two known LOW items.
Scope: MEDIUM. 2 files read in full (make_filing.py 1,595 lines; world/46_file_wear.luau 721 lines) and 11 integration points checked: KitArt.luau:306-309 (Validate's hinge rule); Theme.luau:793 (HingeTolerance); Config.luau:150-169 (Rig); RateLimiter.luau:89-93 (IsId); WearHarnessMarks.luau:75-242 (MANIFEST_MESHES); 42_file_gear.luau:60-110 (precedent); make_wear.py:3516-3550 (item FBX export) and :3385 (manifest writer); world/48's WEAR KEYS block and E4 boundary at :528; world/46a; world/README.md:93-100; the scripter report. Out of scope: the hand-written E1-E5 in world/48 and how 46a behaves in Studio (other review scopes), the make_wear and make_atlas diffs, and all Studio code.
Completeness: both in-scope files read to their last line (make_filing.py 1-1595, 46 1-721), counts matched. --check (exit 0) also shows that 46 is byte-equal to a fresh render.
Play session: none. No Studio call was made; this is a read-only, offline review.

FOREMAN FINDINGS: none received. No gate report came with this scope: the Python tool and the world/*.luau chunks are outside the mirror-gate tree.

ISSUES: 10 (CRITICAL 0, HIGH 0, MEDIUM 1, LOW 9)

#1 [MEDIUM]: NaN and Infinity get past every numeric refusal and reach the chunks as `nan`
Location: T-Interactive/games/voxelwars/tools/kit/make_filing.py:50-51, 167-170, 213-223, 296-305, 426, 502-503, 520-522, 626-628
Expected: "--file --preview ... keeps every geometry refusal (meshBoxes, unions, names, key map, hinge faces)" (Tools and chunks), and "every RowN pivot passes the hinge-face rule". A malformed number should fail closed: exit 2, nothing written.
Actual: json.load accepts NaN and Infinity. make_wear writes its manifests with json.dumps defaults (make_wear.py:3385, allow_nan on), so a degenerate numpy value would land in a manifest as NaN without any error. is_vec3 and the secondsPerTurn test both accept NaN. Every comparison with NaN is False, so `gap_top > tolerance`, `v <= 0` and `seconds <= 0` never fire, and min/max in union() skip a NaN that is not first. In scratch copies, three cases each exited 0 and wrote 46a: a NaN W0_Cape_Starfall Row3 pivot (row written as `{ 0, nan, 0.1087 }`), a NaN Row3_Glow box size, and a NaN Prism Halo secondsPerTurn (spin row ends in `nan`). near() zips without a length check, so an outfit offset of [0, 0] exits 0 and writes KitOffset `{ 0, 0 }`, and a missing offset raises a KeyError traceback. Today's three manifests contain 0 NaN or Infinity, so the committed chunks are clean.
Impact: in Luau, `nan` is an undefined global, so it reads as nil. 46a and 46 would then build KitHinge, Size or KitSpinSeconds from nil in ServerStorage.KitArt. The hinge-face refusal, which the spec places before any upload (decision 10, A3), is bypassed offline. KitArt.Validate's hinge rule would probably catch a bad row in Studio afterwards, but nothing guards a nil size or spin time before the stills.
Fix: luau-scripter. Refuse non-finite numbers when the JSON is loaded, in is_vec3/near and in lua_number, and require offsets to be 3-vectors.
Current code:
```python
import json
import os
```
```python
def lua_number(value):
    """A short, exact-enough Luau number: 4 decimals, no trailing zeros, no negative zero."""
    text = ("%.4f" % float(value)).rstrip("0").rstrip(".")
    return "0" if text in ("-0", "") else text
```
```python
def near(a, b):
    return all(abs(float(x) - float(y)) <= TOLERANCE for x, y in zip(a, b))


def add(a, b):
    return tuple(float(x) + float(y) for x, y in zip(a, b))


def is_vec3(value):
    return (isinstance(value, list) and len(value) == 3
            and all(isinstance(v, (int, float)) and not isinstance(v, bool) for v in value))
```
```python
def wear_manifests(where):
    """art/kit/wear/<group>/wear-<group>-manifest.json, one level deep (round1/ is two levels and never read)."""
    paths = sorted(glob.glob(os.path.join(where.art, "wear", "*", "wear-*-manifest.json")))
    if not paths:
        raise Problems(["no wear manifests under " + rel(os.path.join(where.art, "wear"))])
    manifests = []
    for path in paths:
        with open(path, encoding="utf-8") as handle:
            manifests.append((path, json.load(handle)))
    return manifests
```
```python
    if not isinstance(seconds, (int, float)) or isinstance(seconds, bool) or seconds <= 0:
```
```python
            if not near(piece["offset"], SEATS[slot]):
                problems.append("%s: offset %s is not the %s seat" % (group, piece["offset"], slot))
```
```python
                if not near(piece["offset"], SEATS["Outfit"]):
                    problems.append("%s %s: offset %s is not (0, 0, 0)" % (group, outfit_slot, piece["offset"]))
                ordered.append((piece, piece["part"], piece["offset"], REST[piece["part"]]))
```
```python
        with open(path, encoding="utf-8") as handle:
            record = json.load(handle)
    except (OSError, ValueError) as error:
```
Replacement code (paste each block over its current block, in order):
```python
import json
import math
import os
```
```python
def lua_number(value):
    """A short, exact-enough Luau number: 4 decimals, no trailing zeros, no negative zero. A NaN or an infinity would
    reach the chunk as a bare nan or inf (an undefined global, nil in Luau), so it stops the run before any write."""
    value = float(value)
    if not math.isfinite(value):
        raise Problems(["%r is not a finite number: no chunk can carry it" % value])
    text = ("%.4f" % value).rstrip("0").rstrip(".")
    return "0" if text in ("-0", "") else text
```
```python
def is_number(value):
    return isinstance(value, (int, float)) and not isinstance(value, bool) and math.isfinite(value)


def is_vec3(value):
    return isinstance(value, (list, tuple)) and len(value) == 3 and all(is_number(v) for v in value)


def near(a, b):
    """Both are 3-vectors of finite numbers and every component is within TOLERANCE; a malformed one is never near."""
    return is_vec3(a) and is_vec3(b) and all(abs(float(x) - float(y)) <= TOLERANCE for x, y in zip(a, b))


def add(a, b):
    return tuple(float(x) + float(y) for x, y in zip(a, b))
```
```python
def load_json(path):
    """JSON as the manifests and the upload record are read: NaN and Infinity (json.dump writes them by default) are
    refused, never passed on as numbers."""
    def refuse(name):
        raise ValueError("%s is not a JSON number" % name)
    with open(path, encoding="utf-8") as handle:
        return json.load(handle, parse_constant=refuse)


def wear_manifests(where):
    """art/kit/wear/<group>/wear-<group>-manifest.json, one level deep (round1/ is two levels and never read)."""
    paths = sorted(glob.glob(os.path.join(where.art, "wear", "*", "wear-*-manifest.json")))
    if not paths:
        raise Problems(["no wear manifests under " + rel(os.path.join(where.art, "wear"))])
    manifests, problems = [], []
    for path in paths:
        try:
            manifest = load_json(path)
        except (OSError, ValueError) as error:
            problems.append("%s is not readable JSON (%s)" % (rel(path), error))
            continue
        if not isinstance(manifest, dict) or not isinstance(manifest.get("pieces"), list):
            problems.append("%s is not a manifest object with a pieces list" % rel(path))
            continue
        manifests.append((path, manifest))
    if problems:
        raise Problems(problems)
    return manifests
```
```python
    if not is_number(seconds) or seconds <= 0:
```
```python
            if not near(piece.get("offset"), SEATS[slot]):
                problems.append("%s: offset %s is not the %s seat" % (group, piece.get("offset"), slot))
```
```python
                if not near(piece.get("offset"), SEATS["Outfit"]):
                    problems.append("%s %s: offset %s is not (0, 0, 0)" % (group, outfit_slot, piece.get("offset")))
                    continue
                ordered.append((piece, piece["part"], piece["offset"], REST[piece["part"]]))
```
```python
        record = load_json(path)
    except (OSError, ValueError) as error:
```
Acceptance: with today's manifests, 46a (32,112 B, djb2 250246556) and 48 (27,186 B, djb2 2686462611) come out byte-identical. The NaN-pivot copy exits 2 with "... is not readable JSON (NaN is not a JSON number)", and the [0, 0] offset copy exits 2 with "offset [0.0, 0.0] is not (0, 0, 0)". I tested both in scratch.

#2 [LOW]: known item (a), CONFIRMED. A duplicated hinged row is never refused
Location: make_filing.py:371-376
Expected: deviation 7's "hinged-row consistency": each of Row1..Row5 appears once.
Actual: `index in pivots` looks up an int in a dict keyed "Row1".."Row5", so it is always False. In scratch, Starfall's Row3 entry was repeated with pivot y -1.23. The run exited 0, the hinge line read "71 rows", and 46a's Row3 KitHinge became the second entry's (0, -1.23, 0.1087). A `"row": true` entry is caught only indirectly (str(True) is "RowTrue").
Impact: when one row has two in-tolerance pivots, the last one silently becomes KitHinge. A data question is hidden; nothing crashes.
Fix: luau-scripter. Track row numbers in their own set, recorded before the pivot test, and refuse booleans.
Current code:
```python
    pivots = {}
    for entry in rows:
        index = entry.get("row") if isinstance(entry, dict) else None
        if not isinstance(index, int) or not 1 <= index <= ROW_COUNT or index in pivots:
            problems.append("%s: hinged row %r is not one of Row1..Row%d once" % (group, index, ROW_COUNT))
            continue
```
Replacement code:
```python
    pivots = {}
    seen = set()
    for entry in rows:
        index = entry.get("row") if isinstance(entry, dict) else None
        if not isinstance(index, int) or isinstance(index, bool) or not 1 <= index <= ROW_COUNT or index in seen:
            problems.append("%s: hinged row %r is not one of Row1..Row%d once" % (group, index, ROW_COUNT))
            continue
        seen.add(index)
```
Scratch: the duplicate-row copy now exits 2 with "W0_Cape_Starfall: hinged row 3 is not one of Row1..Row5 once".

#3 [LOW]: known item (b), CONFIRMED. The union refusal is skipped when the piece box is missing or malformed
Location: make_filing.py:564-569
Expected: "every mesh has a box, and every union equals its piece box" (Tools and chunks), failing closed.
Actual: the union check runs only when the piece's size and centre are both 3-vectors; otherwise it is skipped without a word. In scratch, Starfall's piece size was deleted (or its centre set to [0, 0]) and its Row5_Glow box moved 1 stud in X. The run exited 0 and 46a was written with the moved glow. The same move with the piece box present exits 2 (control).
Impact: a mesh box that disagrees with the approved piece box reaches 46a/46 geometry. The risk is low: make_wear --boxes-only runs the same union test before it writes (decision 4), and all 78 pieces carry a size and a centre today.
Fix: luau-scripter. Refuse a piece whose box is not a box; compare the union only when every mesh box is good.
Current code:
```python
            if len(piece_boxes) == len(meshes) and is_vec3(piece.get("size")) and is_vec3(piece.get("centre")):
                size, centre = union(piece_boxes)
```
Replacement code (the following `if not (near(size, ...` block stays as it is, now under the elif):
```python
            if not (is_vec3(piece.get("size")) and is_vec3(piece.get("centre"))):
                problems.append("%s %s: piece size %r centre %r is not a box, so its mesh boxes' union is unchecked"
                                % (group, piece.get("slot"), piece.get("size"), piece.get("centre")))
            elif len(piece_boxes) == len(meshes):
                size, centre = union(piece_boxes)
```

#4 [LOW]: uploaded-wear.json: a shared id hides behind another fault, the sha1 fields need not be sha1s, and ids above 2^53 pass
Location: make_filing.py:633-657
Expected: decision 3, and deviation 7's "uploaded ids are unique across groups", failing closed.
Actual:
(1) owner[] records an id only after its entry has passed. So if group A (bad sha1) and group B (good) share an id, B passes. In scratch, --standins then wrote 48's EXPECTED_TEXTURE with Head_AntlerCrown = the shared id and reported "37 of 38".
(2) The test `not template["pixel_sha1"] or entry.get("sha1") != ...` accepts any non-empty string that matches on both sides: a pixelSha1 of "x" with a sha1 of "x" passed --file.
(3) An id of 2^60+1 passed --file and was written into ITEM_IDS, although Luau numbers are doubles.
Impact: 48 E5 would expect a texture id that another group also claims. While A's fault stands, --file still refuses, so 46 never carries the id. This is hardening.
Fix: luau-scripter. Count id users across every entry first, require 40-hex hashes, and cap ids at 2^53.
Current code:
```python
    ids, problems, owner = {}, [], {}
    for template in templates:
        group = template["group"]
        entry = record.get(group)
        if not isinstance(entry, dict):
            problems.append("%s: %s has no top-level entry" % (rel(path), group))
            continue
        bad = []
        item_id = entry.get("id")
        if not isinstance(item_id, int) or isinstance(item_id, bool) or item_id <= 0:
            bad.append("id %r is not a positive integer" % (item_id,))
        elif item_id in owner:
            bad.append("id %d is also %s's" % (item_id, owner[item_id]))
        if not template["pixel_sha1"] or entry.get("sha1") != template["pixel_sha1"]:
            bad.append("sha1 %r is not the manifest's items[%s].pixelSha1 %r" % (entry.get("sha1"), group,
                                                                                 template["pixel_sha1"]))
        if not template["png_sha1"] or entry.get("fileSha1") != template["png_sha1"]:
            bad.append("fileSha1 %r is not the manifest's items[%s].pngSha1 %r" % (entry.get("fileSha1"), group,
                                                                                  template["png_sha1"]))
        if bad:
            problems.append("%s: %s %s" % (rel(path), group, "; ".join(bad)))
            continue
        owner[item_id] = group
        ids[group] = item_id
    return ids, problems, True
```
Replacement code (also add the constant under ID_MAX_LENGTH, line 71):
```python
ASSET_ID_MAX = 2 ** 53  # Luau numbers are doubles: a larger id does not survive tostring
```
```python
    ids, problems, users = {}, [], {}
    for template in templates:  # every group that names an id, whatever else is wrong with its entry
        entry = record.get(template["group"])
        if isinstance(entry, dict) and isinstance(entry.get("id"), int) and not isinstance(entry.get("id"), bool):
            users.setdefault(entry["id"], []).append(template["group"])
    for template in templates:
        group = template["group"]
        entry = record.get(group)
        if not isinstance(entry, dict):
            problems.append("%s: %s has no top-level entry" % (rel(path), group))
            continue
        bad = []
        item_id = entry.get("id")
        if not isinstance(item_id, int) or isinstance(item_id, bool) or not 0 < item_id <= ASSET_ID_MAX:
            bad.append("id %r is not a positive integer up to 2^53" % (item_id,))
        elif len(users[item_id]) > 1:
            bad.append("id %d is also %s's" % (item_id, ", ".join(g for g in users[item_id] if g != group)))
        for field, want, label in (("sha1", template["pixel_sha1"], "pixelSha1"),
                                   ("fileSha1", template["png_sha1"], "pngSha1")):
            if not isinstance(want, str) or not SHA1_HEX.match(want):
                bad.append("the manifest's items[%s].%s %r is not a sha1" % (group, label, want))
            elif entry.get(field) != want:
                bad.append("%s %r is not the manifest's items[%s].%s %r" % (field, entry.get(field), group, label,
                                                                             want))
        if bad:
            problems.append("%s: %s %s" % (rel(path), group, "; ".join(bad)))
            continue
        ids[group] = item_id
    return ids, problems, True
```
Scratch: the shared-id copy now gives "36 of 38" (both groups refused), and the "x" sha1 and 2^60+1 copies exit 2.

#5 [LOW]: --check has three blind spots: a second WEAR KEYS block, a commented MANIFEST_MESHES row, a missing marks file
Location: make_filing.py:1423-1432, 1461-1465, 1490-1491
Expected: "--check compares 46a, 46 and 48's generated block", and MANIFEST_MESHES must equal EXPECTED_MESHES (the R2-S10-MESHLIST fix). Any difference exits 1.
Actual:
- current_block reads only the first block. In scratch, a 48 with a second, stale block (EXPECTED_PARTS 999, which Luau's later `local` would use) gave "check ok", exit 0. The writers would refuse such a file, because replace_block needs each marker exactly once.
- marks_meshes collects every quoted string up to "\n}", comments included. With the row commented out as `-- "W1_Hat_AcornCap", (removed)`, it still counted 166 and printed "check ok".
- A missing marks file prints "not mirrored yet" and passes.
Impact: --check can print a false "check ok" before 48 or C152 runs in Studio, and the C152 Leftovers list can drift without anyone seeing it.
Fix: luau-scripter. Require each marker exactly once in --check, parse MANIFEST_MESHES row by row with comments stripped, and treat a missing marks file as a difference.
Current code:
```python
def marks_meshes(path):
    """WearHarnessMarks' MANIFEST_MESHES (the C152 Leftovers list), or None when the file is not there."""
    if not os.path.exists(path):
        return None
    text = read_text(path)
    start = text.find(MARKS_BLOCK_START)
    if start < 0:
        return []
    end = text.find("\n}", start)
    return re.findall(r'"([^"]+)"', text[start + len(MARKS_BLOCK_START):end if end >= 0 else len(text)])
```
```python
    verify_path = os.path.join(where.world, VERIFY_CHUNK)
    block = render_key_block(templates, ids)
    on_disk = current_block(read_text(verify_path)) if os.path.exists(verify_path) else None
    if on_disk != block:
        differs.append(rel(verify_path) + "'s WEAR KEYS block differs from the manifests and " + UPLOADED_WEAR)
    else:
```
```python
    if marks is None:
        print("check: WearHarnessMarks not mirrored yet (%s): MANIFEST_MESHES not compared" % rel(where.marks))
    else:
```
Replacement code:
```python
MARKS_ROW = re.compile(r'^\s*"([^"\\]+)",\s*$')


def marks_meshes(path):
    """WearHarnessMarks' MANIFEST_MESHES (the C152 Leftovers list): its rows' names with comments stripped, or None
    when the file is not there. A row that is not one quoted name comes back as "<unparsed: ...>", so it differs."""
    if not os.path.exists(path):
        return None
    lines = read_text(path).split("\n")
    starts = [i for i, line in enumerate(lines) if line.strip() == MARKS_BLOCK_START]
    if len(starts) != 1:
        return ["<%d MANIFEST_MESHES tables>" % len(starts)]
    names = []
    for line in lines[starts[0] + 1:]:
        if line.strip() == "}":
            return names
        code = line.split("--", 1)[0]
        if code.strip():
            row = MARKS_ROW.match(code)
            names.append(row.group(1) if row else "<unparsed: %s>" % line.strip())
    return names + ["<no closing brace>"]
```
```python
    verify_path = os.path.join(where.world, VERIFY_CHUNK)
    block = render_key_block(templates, ids)
    verify_text = read_text(verify_path) if os.path.exists(verify_path) else None
    if verify_text is None:
        differs.append(rel(verify_path) + " is not written")
    elif verify_text.count(KEY_BLOCK_BEGIN) != 1 or verify_text.count(KEY_BLOCK_END) != 1:
        differs.append(rel(verify_path) + ": the WEAR KEYS markers are not there exactly once each")
    elif current_block(verify_text) != block:
        differs.append(rel(verify_path) + "'s WEAR KEYS block differs from the manifests and " + UPLOADED_WEAR)
    else:
```
```python
    if marks is None:
        differs.append("%s is missing: MANIFEST_MESHES cannot be compared (mirror it, or pass --marks)"
                       % rel(where.marks))
    else:
```
Scratch: on the committed tree, --check still gives "check ok" (166 names). The duplicated-block, commented-row and no-marks copies now exit 1 with the named difference.

#6 [LOW]: names that the chunks use bare are not validated, and items[group].meshes is not cross-checked
Location: make_filing.py:472-475, 536-537, 584-585
Expected: the generated chunks always compile, and the item FBX (the source Import 3D reads) holds exactly the meshes 46 files.
Actual: a group named "W1_Hat_Acorn-Cap" exits 0. It writes `W1_Hat_Acorn-Cap = 0,` into 46's ITEM_IDS and `Head_Acorn-Cap = ...` into the hand-written 48, and neither file compiles afterwards. lua_string escapes only \ and ". items[g].meshes, the list make_wear exported into items/<group>.fbx (make_wear.py:3547), is never compared with the pieces' meshes. In scratch, dropping one name from items[W0_Cape_Starfall].meshes still exited 0.
Impact: the tool can rewrite 48 into a file that does not compile. A stale item FBX would surface only at D1, as "missing" plus a kept container. Today every name passes both checks (0 non-names, 0 item-list mismatches, checked).
Fix: luau-scripter. Refuse group and mesh names that are not Luau names, and refuse an item mesh list that differs from the pieces' meshes.
Current code:
```python
        if not slot:
            problems.append("%s: no key map row takes this group" % group)
            continue
```
```python
            for mesh in meshes:
                box = boxes.get(mesh)
```
```python
        item = item if isinstance(item, dict) else {}
```
Replacement code (also add this constant under SHA1_HEX, line 75):
```python
LUAU_NAME = re.compile(r"^[A-Za-z_][A-Za-z0-9_]*$")  # 46 and 48 key their tables by bare group and id names
```
```python
        if not slot:
            problems.append("%s: no key map row takes this group" % group)
            continue
        if not LUAU_NAME.match(group):
            problems.append("%s: the group is not a Luau name (a letter or _, then letters, digits or _)" % group)
            continue
```
```python
            for mesh in meshes:
                if not isinstance(mesh, str) or not LUAU_NAME.match(mesh):
                    problems.append("%s: mesh %r is not a Luau name (Import 3D, 46 and 48 match it by name)"
                                    % (group, mesh))
                    continue
                box = boxes.get(mesh)
```
```python
        item = item if isinstance(item, dict) else {}
        piece_meshes = sorted(str(m) for piece in pieces for m in (piece.get("meshes") or []))
        item_meshes = item.get("meshes")
        if not isinstance(item_meshes, list) or sorted(str(m) for m in item_meshes) != piece_meshes:
            problems.append("%s: items[%s].meshes is not its pieces' meshes (the item FBX holds items[].meshes)"
                            % (group, group))
```

#7 [LOW]: malformed input crashes with exit 1, and the test hooks can write the game's world from test inputs
Location: make_filing.py:1580-1591
Expected: the tool's own convention: exit 2 lists every refusal, --check's exit 1 means only "differs", and a test run never writes world/.
Actual:
- Invalid manifest JSON, or a piece without "offset", "part" or "group", ends in a Python traceback and exit 1. Nothing is written (confirmed in scratch).
- `--standins --art <copy>` or `--file --theme <copy>` without `--world` writes the game's own world/46a, or 46 and 48, from the copy's manifests, tolerance or TEST ONLY uploaded-wear.json, while the chunk header still says art/kit/wear/....
Impact: a CI or Game Master that reads exit 1 as "run --file" gets another traceback. A forgotten --world puts test ids into the committed 46 and 48 (--check against the real art would flag them afterwards).
Fix: luau-scripter. Map malformed input to exit 2, and make a writing run with --art or --theme require --world.
Current code:
```python
    if args.preview and not args.file:
        parser.error("--preview goes with --file")
    try:
        return FAMILIES[args.family](args)
    except Problems as stop:
        for line in stop.problems:
            print(line)
        return 2
```
Replacement code:
```python
    if args.preview and not args.file:
        parser.error("--preview goes with --file")
    if not args.check and (args.art or args.theme) and not args.world:
        parser.error("--art and --theme are test hooks: a writing run with them also needs --world <a copy>")
    try:
        return FAMILIES[args.family](args)
    except Problems as stop:
        for line in stop.problems:
            print(line)
        return 2
    except (KeyError, IndexError, TypeError, AttributeError, ValueError) as error:
        # every write comes after the last read and check, so a malformed input stops the run with nothing written
        print("refused: malformed input (%s: %s); nothing written" % (type(error).__name__, error))
        return 2
```

#8 [LOW]: 46 recognises a family FBX only by the name of the outermost unbroken chain of Model ancestors
Location: make_filing.py:1105-1120 (emits world/46_file_wear.luau:450-465)
Expected: deviation 4, "46 never files meshes from inside a Model named wear-<family>", and decision 2.
Actual: outerModel stops at the first ancestor that is not a Model, and the only test is FAMILY_FBX[top.Name]. Two placements defeat it: a family import inside a world Model (top is then that world Model), or a Folder or MeshPart between the import Model and its meshes. A lone family import placed like that has every mesh found exactly once, so all 38 keys would be filed with sheet-UV meshes and item-image textures. The normal path is safe: make_wear exports flat FBX (make_wear.py:3533-3543, no parenting), and Import 3D inserts at the Workspace root.
Impact: every key would get wrong-UV templates, but only if the forbidden import also lands in an odd place. Filing the item imports over them recovers it. This hardens the scripter's own deviation 4.
Fix: luau-scripter. In the emitter, check every ancestor's name, and treat a container that holds more than one group's meshes as a family import.
Current code (make_filing.py emitter lines):
```python
        "local warnings: { string } = {}",
        "local found: { [string]: { Instance } } = {}",
        "local familyImports: { [Instance]: number } = {}",
        "scan(function(part: Instance, mesh: string)",
        "\tlocal top = outerModel(part)",
        "\tif top and FAMILY_FBX[top.Name] then",
        "\t\tfamilyImports[top] = (familyImports[top] or 0) + 1",
        "\t\treturn",
        "\tend",
        "\tlocal list = found[mesh]",
        "\tif not list then",
        "\t\tlist = {}",
        "\t\tfound[mesh] = list",
        "\tend",
        "\ttable.insert(list, part)",
        "end)",
```
Replacement code:
```python
        "local warnings: { string } = {}",
        "local found: { [string]: { Instance } } = {}",
        "local familyImports: { [Instance]: number } = {}",
        "-- A family FBX import (decision 2): any ancestor below its service is named wear-<family>, or its import",
        "-- container holds meshes of more than one group (an item FBX holds one group's meshes only).",
        "local function familyAncestor(inst: Instance): Instance?",
        "\tlocal parent = inst.Parent",
        "\twhile parent and parent.Parent ~= game do",
        "\t\tif FAMILY_FBX[parent.Name] then",
        "\t\t\treturn parent",
        "\t\tend",
        "\t\tparent = parent.Parent",
        "\tend",
        "\treturn nil",
        "end",
        "local candidates: { { part: Instance, mesh: string, top: Instance? } } = {}",
        "local groupCount: { [Instance]: number } = {}",
        "local groupsIn: { [Instance]: { [string]: boolean } } = {}",
        "scan(function(part: Instance, mesh: string)",
        "\tlocal top = outerModel(part)",
        "\ttable.insert(candidates, { part = part, mesh = mesh, top = top })",
        "\tif top then",
        "\t\tlocal set = groupsIn[top] or {}",
        "\t\tgroupsIn[top] = set",
        "\t\tif not set[byMesh[mesh].group] then",
        "\t\t\tset[byMesh[mesh].group] = true",
        "\t\t\tgroupCount[top] = (groupCount[top] or 0) + 1",
        "\t\tend",
        "\tend",
        "end)",
        "for _, candidate in candidates do",
        "\tlocal family = familyAncestor(candidate.part)",
        "\tif not family and candidate.top and groupCount[candidate.top] > 1 then",
        "\t\tfamily = candidate.top",
        "\tend",
        "\tif family then",
        "\t\tfamilyImports[family] = (familyImports[family] or 0) + 1",
        "\telse",
        "\t\tlocal list = found[candidate.mesh] or {}",
        "\t\tfound[candidate.mesh] = list",
        "\t\ttable.insert(list, candidate.part)",
        "\tend",
        "end",
```

#9 [LOW]: 46 destroys a non-BasePart child that holds BaseParts, and sends strays to Workspace by default
Location: make_filing.py:1264-1274 and 1281 (emits 46:609-619 and 626)
Expected: deviation 5: only SurfaceAppearance, Attachment and joints are destroyed, and any other BasePart goes back to its import for the leftover pass.
Actual: the test is `child:IsA("BasePart")` alone, so a Model or Folder child holding BaseParts is destroyed along with them. That could include a part found for a later key; that key's later `.Parent = model` would then error mid-run, after earlier keys had already replaced their stand-ins. Separately, `homes[part] = top or workspace` moves a stray from a bare import in ReplicatedStorage or ServerStorage into Workspace.
Impact: a partial run with no return line, or a stray part in Workspace at the next save (R1). Neither can happen with today's flat item FBX.
Fix: luau-scripter. Send a child that holds a BasePart home instead of destroying it, and make its home the nearest original ancestor that is not one of the key's own parts.
Current code (make_filing.py emitter lines):
```python
        "\t\t-- Every part moves first, so a mesh the importer nested under another of the key's meshes is lifted",
        "\t\t-- out before its old parent is stripped.",
        "\t\tlocal homes: { [Instance]: Instance } = {}",
        "\t\tfor _, row in rows do",
        "\t\t\tlocal part = found[row.mesh][1]",
        "\t\t\tlocal top = outerModel(part)",
        "\t\t\tif top then",
        "\t\t\t\ttouched[top] = true",
        "\t\t\tend",
        "\t\t\thomes[part] = top or workspace",
        "\t\tend",
```
```python
        '\t\t\t\tif child:IsA("BasePart") then',
```
Replacement code:
```python
        "\t\t-- Every part moves first, so a mesh the importer nested under another of the key's meshes is lifted",
        "\t\t-- out before its old parent is stripped. A part's home is its import container, else its nearest",
        "\t\t-- ancestor that is none of the key's parts, so nothing moves into a service it did not come from.",
        "\t\tlocal keyParts: { [Instance]: boolean } = {}",
        "\t\tfor _, row in rows do",
        "\t\t\tkeyParts[found[row.mesh][1]] = true",
        "\t\tend",
        "\t\tlocal homes: { [Instance]: Instance } = {}",
        "\t\tfor _, row in rows do",
        "\t\t\tlocal part = found[row.mesh][1]",
        "\t\t\tlocal top = outerModel(part)",
        "\t\t\tif top then",
        "\t\t\t\ttouched[top] = true",
        "\t\t\tend",
        "\t\t\tlocal home = part.Parent",
        "\t\t\twhile home and keyParts[home] do",
        "\t\t\t\thome = home.Parent",
        "\t\t\tend",
        "\t\t\thomes[part] = top or home or workspace",
        "\t\tend",
```
```python
        '\t\t\t\tif child:IsA("BasePart") or hasBasePart(child) then',
```

#10 [LOW]: 46 does not list an import container it leaves holding a BasePart, and destroys a "pure" holder that contains a script
Location: make_filing.py:1309-1316 and 1329-1342 (emits 46:654-661 and 674-687)
Expected: decision 8: "A container that also holds any other BasePart is kept and listed under leftovers kept".
Actual: a touched container left holding a stray BasePart (issue #9's path, or an unmatched mesh name) is neither removed nor listed unless it still holds a matched mesh. Only a warning names it. The purity test also ignores scripts, so a holder whose BaseParts are all wear meshes is destroyed with any Script inside it.
Impact: the return line can say "leftovers kept 0" while a group-named Model stays in Workspace (48 E4 still flags it by name), and a script in a hand-made holder would be lost. This is hardening.
Fix: luau-scripter. List kept touched containers, and treat a LuaSourceContainer as impure.
Current code (make_filing.py emitter lines):
```python
        "-- The import containers the filing emptied.",
        "local containersRemoved = 0",
        "for container in touched do",
        "\tif container.Parent and not hasBasePart(container) then",
        "\t\tcontainer:Destroy()",
        "\t\tcontainersRemoved += 1",
        "\tend",
        "end",
```
```python
        "local leftoversRemoved = 0",
        "local kept: { string } = {}",
        "for _, holder in holders do",
        "\tlocal pure = true",
        "\tlocal all = holder:GetDescendants()",
        "\ttable.insert(all, holder)",
        "\tfor _, inst in all do",
        '\t\tif inst:IsA("BasePart") and not (inst:IsA("MeshPart") and meshOf(inst) ~= nil) then',
        "\t\t\tpure = false",
        "\t\t\tbreak",
        "\t\tend",
        "\tend",
        "\tif not pure then",
        "\t\ttable.insert(kept, holder:GetFullName())",
        "\telseif holder.Parent then",
```
Replacement code:
```python
        "-- The import containers the filing emptied; one that still holds a BasePart is listed under leftovers kept.",
        "local containersRemoved = 0",
        "local kept: { string } = {}",
        "local keptSeen: { [Instance]: boolean } = {}",
        "for container in touched do",
        "\tif container.Parent and not hasBasePart(container) then",
        "\t\tcontainer:Destroy()",
        "\t\tcontainersRemoved += 1",
        "\telseif container.Parent then",
        "\t\tkeptSeen[container] = true",
        "\t\ttable.insert(kept, container:GetFullName())",
        "\tend",
        "end",
```
```python
        "local leftoversRemoved = 0",
        "for _, holder in holders do",
        "\tlocal pure = true",
        "\tlocal all = holder:GetDescendants()",
        "\ttable.insert(all, holder)",
        "\tfor _, inst in all do",
        "\t\tif",
        '\t\t\tinst:IsA("LuaSourceContainer")',
        '\t\t\tor (inst:IsA("BasePart") and not (inst:IsA("MeshPart") and meshOf(inst) ~= nil))',
        "\t\tthen",
        "\t\t\tpure = false -- another BasePart, or a script: kept and listed, never destroyed",
        "\t\t\tbreak",
        "\t\tend",
        "\tend",
        "\tif not pure then",
        "\t\tif not keptSeen[holder] then",
        "\t\t\tkeptSeen[holder] = true",
        "\t\t\ttable.insert(kept, holder:GetFullName())",
        "\t\tend",
        "\telseif holder.Parent then",
```
Acceptance for #8-#10, with all of #1-#10 applied exactly as given: `--file --preview` writes 46 at 76,659 B, djb2 1955722488, in 2 parts: lines 1-268 (39,915 B, djb2 2256745320) and lines 269-767 (36,744 B, djb2 1687049109). Selene 0.29.0 reports 0 errors, 0 warnings and 0 parse errors on both the preview and a real-id render. --check exits 0.

DEVIATIONS (luau-scripter-s10-a3.md, "DEVIATIONS AND CHOICES"):
- 1, every writing mode rewrites 48's block: ACCEPT. The block is a pure function of the manifests and the passing upload entries; #4 closes the one way a refused entry could still shape it.
- 2, marker rename and EXPECTED_GROUPS: ACCEPT. 48's E4 needs the group names, and --check compares the block (#5 removes its blind spot).
- 3, stricter prefix boundary [^%w_]: ACCEPT. It is the same rule as 48:528. A name with an underscore suffix fails closed: the key is listed missing and its container is kept.
- 4, a family FBX is never filed: ACCEPT. It is stricter than decision 8, and filing the item imports beside a family import is the right result. #8 hardens how a family import is recognised.
- 5, every part moves before anything is stripped, and BasePart children go home: ACCEPT. #9 covers the two edge paths.
- 6, rotation warning: ACCEPT. oddRotation is 0 for identity and for the Y half turn, so only importer rotations warn.
- 7, extra refusals: ACCEPT. The hinged-row duplicate check never fires (#2), and the unique-id check depends on order (#4).
- 8, REST kept as constants: ACCEPT. They match Config.luau:163-168 times PxStuds 0.1875 (Torso 0,18,0; arms ±6,18; legs ±2,6 px).
- 9, the test hooks --art, --world, --theme and --marks: ACCEPT. #7 adds the --world guard.
- Tolerance source (--theme, else the mirror Theme.luau, exactly one row, no fallback to report text): ACCEPT, as the spec asks (read from Theme's source).

KID SAFETY:
- Paid grants: no purchases in scope (an offline tool and an Edit-only chunk)
- ProcessReceipt count: not applicable in scope (no runtime code)
- PolicyService: not applicable, no paid random items or trading in scope
- Free text between players: no TextBox in scope
- Client-supplied amount/reward/position/outcome: none; no remote or handler in scope

VERIFIED CORRECT:
- Security: 46's first statements are the place guard (GameId 10773531246 / PlaceId 102398406188704, 46:34), `RunService:IsStudio() and not RunService:IsRunning()` (46:36), and the ITEM_IDS-0 error "46: preview only" (46:85). All three run before the first write, folderUnder at 46:361. 46 writes only ServerStorage.KitArt and the import containers or leftovers in the seven search roots, and never searches inside KitArt.
- Data (decisions 3 and 7): uploaded_ids reads only top-level keys that are manifest groups (note, retired and IconAtlasV6 are never read). The id is a non-boolean int > 0, sha1 must equal pixelSha1, and fileSha1 must equal pngSha1. --file adds these refusals; --preview prints them as "skipped (preview)", writes every ITEM_IDS entry as 0 and keeps every geometry refusal (code at 1524-1527). KitDigest: the 38 TEMPLATES digests equal 48's EXPECTED_DIGEST, and I recomputed the 8 outfit composites and the 40 outfit part digests from the manifest (all equal). Hats and capes get no part KitDigest (apply sets one only for Outfit).
- Matching (decision 8): exact name first, then single-child (a parent Model with exactly one direct MeshPart, matched by the Model's name), then the longest prefix followed by [^%w_]. The longest prefix is unique by construction, and each instance maps to one mesh, so any mesh seen on two instances becomes a duplicate.
- Filing: a key is filed only when it is complete and not doubled. A doubled key is left alone (a stand-in is kept, a real template is refreshed) and is not listed as missing. The old same-key children are destroyed only after the new Model is fully built, and KitStandIn is cleared on the Model and on every part.
- Refresh by KitMesh: a real template with no new import re-applies every part it finds by KitMesh, re-props the Handle and re-stamps the Model, so a second run returns filed 0, refreshed n.
- Leftover pass: touched containers with no BasePart are removed. Then each holder (outerModel, or the part itself) that is pure is destroyed and each impure holder is listed. Family-FBX meshes never enter found.
- Return line: it matches the spec's format; counted() prints "0" for an empty list, which is the D5 text.
- Template frames: a hat's Handle is at the origin with AttachOffset (0, 0.75, 0); a cape's Handle is at CapeJointC1:Inverse() with PivotOffset CapeJointC1; an outfit's Handle is at the origin (the Torso's rest centre). Every part is at CFrame.new(centre) times the half turn with PivotOffset identity, carries the spec's flags, and is SmoothPlastic or Neon, white, with TextureID set and the two fidelity writes in a pcall. Apart from PivotOffset identity (the spec's choice), this matches 42_file_gear.luau:89-110.
- Hinge rule: it equals KitArt.Validate (KitArt.luau:306-309), with |pivot.Y - top| and the Z overshoot each at most the tolerance. The tolerance is 0.05 from Theme.luau:793 under the exactly-one-row rule. I re-ran it: worst gap 0.0145 at 12 Row5 rows, printed on every run.
- Bytes and djb2, recomputed: 46 is 74,822 B (605270810), 46a 32,112 B (250246556), 48 27,186 B (2686462611). The 49-route parts are lines 1-268 (39,915 B, 2256745320) and lines 269-721 (34,907 B, 694811287), and they join back byte for byte. 46 contains no `]]`, `]=]` or `]==]`, so a part fits in a long string at any bracket level; its longest line is 343 B. All files are LF with no BOM.
- --check on the committed tree exits 0 (46a, 48's block, 46 as the preview, MANIFEST_MESHES 166). It returns before any write.
- Cross-check: 46's 166 MESHES rows equal 46a's part rows in name, KitPart, KitOffset, size, centre and KitHinge (0 differ), and EXPECTED_MESHES equals 46's mesh set.
- Selene 0.29.0 (T-Interactive/pipeline/vendor, voxelwars selene.toml) on a scratch copy of 46: 0 errors, 0 warnings, 0 parse errors.
- Refusal order: every problem is collected and raised before write_lf, and replace_block's marker test runs before the first write. In every negative scratch run, world/ was unchanged.
- Replacement code: all 25 edits were applied to a scratch copy and tested. On today's manifests 46a and 48 stay byte-identical, --check exits 0, and Selene is clean on both the preview and a real-id 46. Every negative case listed above now exits 2 (or 1 under --check) with world/ unchanged.
- Not confirmed:
  - 46 has never run. The D1 pilot is the proof: how Import 3D delivers each file (a Model named after the file, or a bare MeshPart; any SurfaceAppearance or auto-uploaded TextureID), whether the RenderFidelity and CollisionFidelity writes succeed inside the 49-route module, and the expected return line `filed 4, refreshed 0, missing 34 (...), duplicates 0, stand-ins left 34, ...`.
  - Whether each mesh faces the right way inside its part. The centre is not rotated while the mesh gets the half turn, as in 42; this rests on W-P2 and the axis warnings (R2).
  - The 49 route creates its temporary ModuleScript before 46's guards run. The Game Master must remove that module even when require errors, including on the preview's "46: preview only".
  - Slice 11 boundary: any MeshPart outside ServerStorage.KitArt named after a wear mesh would be filed or destroyed by 46 and flagged by 48 E4. That would include effects hosts, if they are ever imported into ReplicatedStorage.Assets.Fx; today they are offline files under art/kit/fx/mythic/hosts. Slice 11 should keep its hosts under KitArt or name them differently.
  - I did not read Studio in this scope. The evidence for 0 leftovers today is the scripter's A4 run, where 48 E4 returned 0.

WAITING ON AIDEN:
- None

FIX ORDER: #1 first, because #2, #3 and #6 use its is_vec3 and near. Then #2-#7 (same file, independent of each other). Then #8-#10 (emitter lines only). After that, regenerate with `--file --preview` (46a and 48 must come out unchanged), run `--check`, run Selene on 46, and record the new 46 bytes, djb2 and parts.

VERDICT: NEEDS FIXES

---
GAME MASTER: ADVERSARIAL VERIFICATION (workflow wf_c47d5287-f57, 2 luau-reviewer skeptics per MEDIUM+ finding)

#1 [MEDIUM] NaN and Infinity get past every numeric refusal and reach the chunks as `nan`: CONFIRMED
- skeptic 1: refuted=false severityIfReal=MEDIUM replacementOk=false
  NOT REFUTED. I reproduced the finding at c618ec6e on scratch copies. Studio was only read (one Edit chunk that creates no instance), and the repo was not touched.
  
  Setup: the base copy is the committed manifests plus world/46a, 46 and 48, the mirror's Theme and WearHarnessMarks. `--check` on it passes.
  
  1. The fail-open is real. Each of these exits 0 and writes a bare `nan` or `inf`:
     - a NaN W0_Cape_Red Row3 pivot: 46a:135, 46:241
     - a NaN W0_Cape_Starfall_Row3_Glow box size: 46a:146, 46:250
     - a NaN or inf W1_Hat_PrismHalo secondsPerTurn: 46a:224, 46:298
     - also a NaN spin axis and an inf spin pivot, which the finding does not list.
     An outfit offset of [0, 0] exits 0, because zip() drops the missing component. A missing offset ends in a KeyError traceback with exit 1. That writes nothing, but it is not the spec's exit 2 listing every problem.
  
  2. The impact is confirmed in Studio (Edit, read-only). `nan` and `inf` are undefined globals and read as nil. Vector3.new(0, nil, 0.1087) returns (0, 0, 0.1087) with no error, and `{a, b, nan}` has length 2. So 46a and 46 run without error and write wrong data into ServerStorage.KitArt:
     - KitHinge gets Y = 0.
     - Size gets X = 0, which clamps to a flat part. On the real art in 46 this only adds an "axes look swapped" warning.
     - KitSpinSeconds is never set.
  
  3. The title overstates it, but the verdict stands. near() itself fails closed on NaN, so these already exit 2: a NaN piece centre, a NaN or inf in the only mesh box or the extreme one (caught by the union check), an inf hinge pivot (the gap is inf), and an inf axis (caught by the unit-length check). NaN gets past the hinge check, the positive-size check, the seconds check, the spin axis and pivot, and any box that is not first. Python's min() and max() skip a NaN unless it comes first, so the union check misses it. Infinity gets past only secondsPerTurn and the spin pivot.
  
  4. MEDIUM is the right severity.
     - Not LOW: a spec'd refusal fails open ("Exit 2 lists every problem and writes nothing"; --preview keeps every geometry refusal), and the size path reaches the templates silently.
     - Not HIGH: the three manifests hold 0 NaN or Infinity today. The trigger is a malformed manifest from make_wear, which uses numpy and json.dumps with NaN allowed (make_wear.py:3385). Downstream, KitArt.Validate (KitArt.luau:279-281 and 302-318, run by KitArtHarness C130) would flag 2 of the 3 paths: the hinge gap of about 1.2 against a tolerance of 0.05, and "KitSpinSeconds is not a time". It would not flag the zero-width Size.
  
  5. The replacement is correct for every case it names, but it is incomplete.
     - Applied verbatim to a scratch copy, it parses. Every case above exits 2 and writes nothing. With an uploaded-wear.json of `{}`, `--file` exits 2 listing each group, and a NaN in that file is refused. The baseline `--check` passes, and 46a, 46 and 48 come out byte-identical to the committed files.
     - Gap: line 564 runs the union refusal only when the piece box passes is_vec3, and otherwise skips it with no problem recorded. At c618ec6e a piece with no centre, or with a 2-element size, already exits 0. This existing hole is in the unions the finding's own Expected line names.
     - Regression: the replacement's stricter is_vec3 makes it worse. A `1e999` piece centre never reaches parse_constant, and float() turns it into inf. It exits 2 at c618ec6e and exits 0 with the replacement.
     - The amendment below closes both. Tested: all cases exit 2, and the baseline is identical.
  
  Scratch: C:/Users/aiden/AppData/Local/Temp/claude/d484e2d0261e8c84/4ea8ef1c-fa61-4962-8ab1-cd1b133fce43/scratchpad/s10-review2/filing-skeptic1/ (exp.py, exp2.py, patch.py, fixed/ and amended/make_filing.py).
  replacement note: Keep every block of the filed replacement: import math, the lua_number backstop, is_number, the tuple-aware is_vec3, the length-checked near, load_json with parse_constant, the wear_manifests rewrite, the line-426 seconds check, offsets read with .get at 502-503, the outfit `continue` at 520-522, and uploaded_ids using load_json. Also replace lines 564-569 of tools/kit/make_filing.py (wear_rows). Today this code skips the union refusal when the piece box is malformed. With the stricter is_vec3 that skip also lets a `1e999` (inf) piece centre through, which exits 2 at c618ec6e.
  
  Current code:
  ```python
              if len(piece_boxes) == len(meshes) and is_vec3(piece.get("size")) and is_vec3(piece.get("centre")):
                  size, centre = union(piece_boxes)
                  if not (near(size, piece["size"]) and near(centre, piece["centre"])):
                      problems.append("%s %s: mesh boxes' union size %s centre %s is not the piece box size %s centre %s"
                                      % (group, piece.get("slot"), lua_vec(size), lua_vec(centre),
                                         lua_vec(piece["size"]), lua_vec(piece["centre"])))
  ```
  
  Replacement (paste as-is):
  ```python
              if not (is_vec3(piece.get("size")) and is_vec3(piece.get("centre"))):
                  problems.append("%s %s: piece box size %r centre %r is not two 3-vectors of finite numbers"
                                  % (group, piece.get("slot"), piece.get("size"), piece.get("centre")))
              elif len(piece_boxes) == len(meshes):
                  size, centre = union(piece_boxes)
                  if not (near(size, piece["size"]) and near(centre, piece["centre"])):
                      problems.append("%s %s: mesh boxes' union size %s centre %s is not the piece box size %s centre %s"
                                      % (group, piece.get("slot"), lua_vec(size), lua_vec(centre),
                                         lua_vec(piece["size"]), lua_vec(piece["centre"])))
  ```
  
  Tested on scratch copies with both changes in place:
  - These all exit 2 and write nothing: NaN Row3 pivot, NaN Row3_Glow size, NaN and inf secondsPerTurn, NaN spin axis, inf spin pivot, outfit offset [0, 0], missing offset, missing piece centre, 2-element piece size, 1e999 piece centre.
  - On the committed manifests, `--check` passes and `--standins` and `--file --preview` write 46a, 46 and 48 byte-identical to c618ec6e.
  
  LOW, optional: the load_json refusal reads "NaN is not a JSON number" and names no position. The scripter could add the manifest's group or line, but it already fails closed.
- skeptic 2: refuted=false severityIfReal=MEDIUM replacementOk=false
  === REVIEW REPORT ===
  Cycle: Release 2 Slice 10, review round 2 (skeptic #2, scope filing)
  Studio: not used (offline Python tool; read-only, no Studio calls)
  Report path: returned inline (no report file written, per harness)
  Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-wardrobe-s10.md @ c618ec6e (decision 10 :124-134, Tools and chunks :452-479, KitArt CHANGE :333-343, R1/R2 :799-812)
  Task: refute finding #1 (make_filing.py:221, NaN/Infinity past the numeric refusals)
  Scope: FOCUSED. make_filing.py read in full (1595 lines, unchanged c618ec6e..HEAD). Integration points checked: make_wear.py manifest_bytes :3383-3385, hinge_faces :3466-3486, boxes_main :4638-4725, SPIN_PRISM :1100; 46a vec() :335-366; 46 apply() :502-546; KitArt.luau spin/hinge rules :272-320.
  Completeness: every in-scope line read; counts matched.
  Play session: none.
  
  FOREMAN FINDINGS: none received (not a Studio-gate scope).
  
  VERDICT ON THE FINDING: NOT REFUTED. Real, severity MEDIUM is right, replacement correct but incomplete (one regression).
  
  Evidence (scratch copies of the c618ec6e tool, manifests, world chunks, Theme and WearHarnessMarks under C:/Users/aiden/AppData/Local/Temp/claude/d484e2d0261e8c84/4ea8ef1c-fa61-4962-8ab1-cd1b133fce43/scratchpad/s10-review2/filing-skeptic2/; harness.py there; baseline --check on clean copies: check ok, exit 0):
  - Current tool, both --standins and --file --preview: exit 0 and the written 46a / 46 hold a bare nan or inf token for: NaN W1_Cape_Frost Row3 pivot y; NaN meshBoxes W1_Cape_Frost_Row3_Glow size x; NaN Row3_Glow centre x; NaN PrismHalo spin axis y; NaN secondsPerTurn; secondsPerTurn written as 1e400 (inf). Outfit offset [0, 0] and [0, 0, 0, 9] exit 0. Missing outfit offset: KeyError traceback, exit 1, nothing written.
  - Where the finding overstates ("every numeric refusal"): NaN is caught today in a hat/cape offset (near() is False on NaN: "offset [0.0, nan, 0.0] is not the Head seat", exit 2), in the first box of a piece (min/max keep a leading NaN, so the union refusal fires), and -Infinity or overflow in a pivot, or Infinity in a box size, are caught (gap or union is inf). The bypass needs NaN in a non-leading box, a pivot, or the spin row, or inf in secondsPerTurn.
  - Producer: make_wear writes with json.dumps defaults (allow_nan, :3385). Its own hinge_faces fails closed on NaN in the log but boxes_main writes anyway (:4703-4725); its union and FBX box checks (d > BOX_TOL) also pass NaN. Today's manifests hold 0 NaN/Infinity; axis and secondsPerTurn come from the constant SPIN_PRISM (:1100).
  - Downstream: nan is an undefined global (nil), and Vector3.new reads nil as 0 (not confirmed in Studio). KitArt.Validate runs in both modes and flags the hinge result (KitArt.luau:302-320: Row3 hinge y 0 vs top -1.19), the axis (:273, magnitude 0) and the seconds (:280, attribute absent). meshBoxes size/centre have no Studio backstop: 46's axis warning (:503-512) sees size X/Z on a fresh import only. Centre and size.Y go silently into the ServerStorage.KitArt geometry.
  - Severity: MEDIUM, as rated. It is a real deviation from "--preview keeps every geometry refusal" (:457), with wrong-geometry consequence. It is not HIGH because no input today reaches it, the producer has not written one, and KitArt.Validate backs the hinge and spin rows in Studio before any upload.
  
  ISSUES: 1 (MEDIUM 1)
  
  #1 [MEDIUM]: NaN and Infinity get past the numeric refusals into 46a/46 (confirmed). Also, the proposed replacement leaves the piece-box union refusal failing open.
  Location: T-Interactive/games/voxelwars/tools/kit/make_filing.py:167-170, 213-223, 296-305, 426, 502-503, 520-522, 564-569, 626-628
  Expected: every geometry refusal fails closed (exit 2, nothing written) on malformed numbers. Actual: see evidence.
  Fix: apply the finding's replacement as written. Also replace lines 564-569 with the block below. Optionally add "a NaN or infinite number, or a piece box that is not two finite 3-vectors" to the docstring's exit-2 list (:20-34).
  Current code (564-569):
  ```python
              if len(piece_boxes) == len(meshes) and is_vec3(piece.get("size")) and is_vec3(piece.get("centre")):
                  size, centre = union(piece_boxes)
  ```
  Replacement (the two lines above become):
  ```python
              if not (is_vec3(piece.get("size")) and is_vec3(piece.get("centre"))):
                  problems.append("%s %s: piece box size %r centre %r is not two 3-vectors of finite numbers"
                                  % (group, piece.get("slot"), piece.get("size"), piece.get("centre")))
              elif len(piece_boxes) == len(meshes):
                  size, centre = union(piece_boxes)
  ```
  (The following if-not-near / problems.append lines stay as they are.)
  
  VERIFIED CORRECT:
  - The finding's replacement, applied in scratch (tool_r): all 18 variants refused with exit 2 and nothing written, except piece_size_over and piece_size_missing.
  - With the amended block (tool_r2): all 18 refused. A clean --check stays "check ok", so 46a, 46 and 48's WEAR KEYS block are byte-identical on today's manifests.
  - main() catches Problems, so the new lua_number raise exits 2. Both chunk texts and 48's block are rendered before any write_lf (wear() :1531-1546).
  - Problems (:145) is defined before lua_number. JSONDecodeError and UnicodeDecodeError are ValueError, so load_json's except catches them.
  - Not confirmed: Vector3.new(0, nil, 0) giving (0, 0, 0) in Studio (one execute_luau line would show it).
  
  WAITING ON AIDEN:
  - None
  
  FIX ORDER: n/a (one issue)
  
  VERDICT: NEEDS FIXES
  replacement note: The replacement is correct for every case the finding lists. In scratch it refused NaN or Infinity tokens through parse_constant, overflow literals through is_number/isfinite, and short, long and missing offsets, all with exit 2 and nothing written. A clean --check is unchanged, so the outputs stay byte-identical. It is incomplete in one place, which is a regression. near() and is_vec3() now reject non-finite values, but line 564 still skips the union refusal silently when the piece box is not is_vec3. parse_constant never sees a piece size written as 1e400 (json.loads('1e400') returns inf). The current code refuses that case (union mismatch, exit 2) and the replacement passes it with exit 0 (scratch case piece_size_over). A piece with no size or centre also skips the refusal; that gap exists in both versions. Fix: before the union check, add a refusal when piece.get("size") and piece.get("centre") are not two finite 3-vectors, and make the union branch an elif: `if not (is_vec3(piece.get("size")) and is_vec3(piece.get("centre"))): problems.append("%s %s: piece box size %r centre %r is not two 3-vectors of finite numbers" % (group, piece.get("slot"), piece.get("size"), piece.get("centre")))` then `elif len(piece_boxes) == len(meshes): size, centre = union(piece_boxes)` and the existing near/problems lines unchanged. With this, scratch tool_r2 refused all 18 variants and the clean --check still passes. Minor: if huge finite boxes overflow in union(), lua_vec(size) in the message raises Problems through the new lua_number. That still fails closed (exit 2), but only that one line is printed.

