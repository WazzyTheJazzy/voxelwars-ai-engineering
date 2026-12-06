=== REVIEW REPORT ===
Cycle: not supplied. This is Release 2 Slice 10, A5 review round 2, re-checking fix round 2. The workflow's task text stands in for the Cycle, Report path and Foreman findings lines.
Studio: bdf0a278-d263-42d3-86b0-806352972559 (place "VoxelWars", placeId 102398406188704)
Report path: none. This was a read-only run, so the report is returned here and no file was written.
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-wardrobe-s10.md (decisions 2, 3, 5-8, 10, 15; Template frames; Tools and chunks; Build Order C5/D1/D2; R1, R5, R15)
Task: re-check the fix-round-2 changes in the working tree against c618ec6e (make_filing.py, 46, 46a, 48, world/README.md) for the 15 findings from review round 2.
Scope: FOCUSED (re-review after fixes). In scope:
- make_filing.py, read in full (1,763 lines).
- 46_file_wear.luau lines 340-789 (all of its code); lines 1-339 are generated data, which --check compares.
- 46a_wear_standins.luau: the diff plus the header (lines 1-40).
- 48_kit_verify.luau lines 1-85 and 400-819 (all hand-written code); lines 71-405 are the generated block, which --check compares.
6 integration points checked: README, the spec's Tools and chunks section, the WearHarnessMarks and Theme mirrors, consumers of 48's control keys, and the live Studio tree (read-only).
Out of scope: other Slice 10 scripts (not touched by this fix round).
Completeness: every in-scope file was read to its last line. HEAD 1b27cd76 touches only state.json, so the fixes are uncommitted working-tree changes on top of c618ec6e. The fixer's report T-Interactive/games/voxelwars/reports/v1/luau-scripter-s10-a5-fix2.md is NOT on disk. The fixer's only evidence is in scratch, under C:/Users/aiden/AppData/Local/Temp/claude/d484e2d0261e8c84/4ea8ef1c-fa61-4962-8ab1-cd1b133fce43/scratchpad/s10-fix2/:
- tests-out.txt (81 of 81 as expected);
- world sha1 files identical before and after their tests;
- a fixture builder, fixture46.luau, with no recorded Studio run.
Play session: none (get_studio_state: Edit). I only read Edit.

FOREMAN FINDINGS: none received. The gate was not run for this re-check. The reviewed files (tools/kit/make_filing.py and the world/*.luau execute_luau chunks) are not mirrored Studio scripts, so mirror-gate does not scan them.

ISSUES: 4 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 4)

#1 [LOW]: LUAU_NAME and SHA1_HEX still accept a name or sha1 that ends in a newline
Location: T-Interactive/games/voxelwars/tools/kit/make_filing.py:88-89. Used at :528 (group), :593 (mesh), :584 (digest) and :723 (upload sha1s).
Expected: the round-2 #4 and #6 fixes refuse any group or mesh name that is not a Luau name, and any digest or sha1 that is not 40 hex. The docstring at :38-46 says so.
Actual: with re.match, Python's `$` also matches just before a final "\n". Two probes show the hole, both run on copies:
- P1: a hat group and its mesh renamed "W1_Hat_AcornCap\n". --standins exited 0 and wrote `"W1_Hat_AcornCap\n"` into 46a, with a raw newline inside a Luau string literal.
- P2: a piece digest with "\n" appended. --file --preview exited 0 and the digest strings in 46 broke the same way.
Impact: the chunk does not compile in Studio, so it fails closed and nothing is touched. But the tool, and --check after it, report success on input the docstring says is refused, and the broken chunk can be committed.
Fix: luau-scripter: anchor both patterns with \Z.
Current code:
```python
SHA1_HEX = re.compile(r"^[0-9a-f]{40}$")
LUAU_NAME = re.compile(r"^[A-Za-z_][A-Za-z0-9_]*$")  # 46 and 48 key their tables by bare group and id names
```
Replacement code:
```python
SHA1_HEX = re.compile(r"^[0-9a-f]{40}\Z")  # \Z, not $: $ also matches before a final newline
LUAU_NAME = re.compile(r"^[A-Za-z_][A-Za-z0-9_]*\Z")  # 46 and 48 key their tables by bare group and id names
```
Tested in a scratch copy: P1 and P2 now exit 2. On the real manifests, 46a and 48 regenerate byte-identical and --check exits 0.

#2 [LOW]: a manifest nested too deeply still crashes with a traceback and exit 1
Location: make_filing.py:324-332 (load_json) and :1756 (main).
Expected: round-2 #7: malformed input prints "refused" and exits 2.
Actual: P3, a manifest of 200,000 nested arrays, raises RecursionError, which is a RuntimeError and not a ValueError. It escapes wear_manifests and main, so the run ends with a traceback and exit 1. Nothing is written, because every write comes after the last read.
Impact: only the exit-code contract is broken. No write happens.
Fix: luau-scripter: turn RecursionError into ValueError in load_json, and add OverflowError and RecursionError to main's backstop.
Current code:
```python
def load_json(path):
    """JSON as the manifests and the upload record are read: NaN and Infinity (json.dump writes them by default) are
    refused, never passed on as numbers."""

    def refuse(name):
        raise ValueError("%s is not a JSON number" % name)

    with open(path, encoding="utf-8") as handle:
        return json.load(handle, parse_constant=refuse)
```
```python
    except (KeyError, IndexError, TypeError, AttributeError, ValueError) as error:
```
Replacement code:
```python
def load_json(path):
    """JSON as the manifests and the upload record are read: NaN and Infinity (json.dump writes them by default) are
    refused, never passed on as numbers."""

    def refuse(name):
        raise ValueError("%s is not a JSON number" % name)

    with open(path, encoding="utf-8") as handle:
        try:
            return json.load(handle, parse_constant=refuse)
        except RecursionError:
            raise ValueError("nested too deeply to read") from None
```
```python
    except (KeyError, IndexError, TypeError, AttributeError, ValueError, OverflowError, RecursionError) as error:
```
Tested in a scratch copy: P3 now exits 2 with "is not readable JSON (nested too deeply to read)".

#3 [LOW]: --check still counts a MANIFEST_MESHES row that a Luau block comment hides
Location: make_filing.py:1581-1589 (marks_meshes).
Expected: round-2 #5: a commented-out row makes --check differ.
Actual: P4 wraps the row as `--[[` on one line and `"W1_Hat_AcornCap", --]]` on the next. Luau's MANIFEST_MESHES then no longer holds that name, but marks_meshes strips only line comments and still counts it, so --check prints "check ok" and exits 0.
Impact: --check can pass while C152's Leftovers list is missing a mesh. It takes a deliberate edit to get there.
Fix: luau-scripter: fail closed on any block-comment opener inside the table.
Current code:
```python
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
Replacement code:
```python
    names = []
    for line in lines[starts[0] + 1:]:
        if line.strip() == "}":
            return names
        if "--[" in line:
            names.append("<block comment: %s>" % line.strip())  # it can hide rows a line parser would count
            continue
        code = line.split("--", 1)[0]
        if code.strip():
            row = MARKS_ROW.match(code)
            names.append(row.group(1) if row else "<unparsed: %s>" % line.strip())
    return names + ["<no closing brace>"]
```
Tested in a scratch copy: P4 now exits 1 with "167 names"; the real marks file still matches (166 names).

#4 [LOW]: 46's filing strip still destroys a script found under a filed MeshPart
Location: make_filing.py:1392-1403 (render_file), which generates world/46_file_wear.luau:660-671. holdsScript is defined only after the filing loop (make_filing.py:1424-1435, 46:692-702).
Expected: the round-2 #10 rule, which 46's own header (46:28-29) now states: a holder of "any other BasePart or a script ... is kept and listed".
Actual: when a filed MeshPart has a child that holds no BasePart, `child:Destroy()` removes that child whatever it is. A Script, or a Folder holding one, is destroyed silently along with the SurfaceAppearance and Attachments.
Impact: an Import 3D never carries a script, so only a stray hand copy is at risk. Still, the one place 46 destroys instances without listing them bypasses the script rule this round added.
Fix: luau-scripter: move holdsScript above the filing loop, send a script-holding child home like a stray part, then regenerate 46 and re-run --check.

Current code (make_filing.py:1395-1397):
```python
        '\t\t\t\tif child:IsA("BasePart") or hasBasePart(child) then',
        "\t\t\t\t\t-- none of this key's meshes (a part, or a container of parts): back to its import, where the",
        "\t\t\t\t\t-- leftover pass judges it; a later key's mesh inside it stays where that key can file it",
```
Replacement code (paste over those three lines):
```python
        '\t\t\t\tif hasBasePart(child) or holdsScript(child) then',
        "\t\t\t\t\t-- none of this key's meshes (a part, a container of parts, or a script): back to its import, where",
        "\t\t\t\t\t-- the leftover pass judges it; a later key's mesh inside it stays where that key can file it",
```

Second edit: cut these 12 lines from make_filing.py:1424-1435 and paste them immediately before `        "local touched: { [Instance]: boolean } = {}",` (make_filing.py:1346):
```python
        "local function holdsScript(container: Instance): boolean",
        '\tif container:IsA("LuaSourceContainer") then',
        "\t\treturn true",
        "\tend",
        "\tfor _, inst in container:GetDescendants() do",
        '\t\tif inst:IsA("LuaSourceContainer") then',
        "\t\t\treturn true",
        "\t\tend",
        "\tend",
        "\treturn false",
        "end",
        "",
```

Generated result in 46 (the loop's condition):
```lua
				if hasBasePart(child) or holdsScript(child) then
					-- none of this key's meshes (a part, a container of parts, or a script): back to its import, where
					-- the leftover pass judges it; a later key's mesh inside it stays where that key can file it
```
A script that moves home this way is reported in the warnings as "held <name>, moved to <home>". A touched import container that holds it is skipped by containersRemoved and then listed under leftovers kept.

Tested in a scratch copy of the patched tool:
- 46 regenerates to 77,545 bytes; its 49-route parts are 39,748 and 37,797 bytes, both under 40,000.
- 46a and 48 come out byte-identical.
- --check exits 0.
- Selene reports 0 errors, 0 warnings, 0 parse errors.

KID SAFETY:
- Paid grants: no purchases in this scope (an offline tool and Edit-only chunks).
- ProcessReceipt count: not applicable; no products in this scope.
- PolicyService: not applicable; no paid random items or trading.
- Free text between players: no TextBox and no remote in this scope.
- Client-supplied amount/reward/position/outcome: none; no handlers in this scope.

VERIFIED CORRECT:

Security: every Studio chunk refuses to run outside the place or outside Edit mode:
- 46a:21-23, 46:34-37 and 48:28-33 all carry the place guard, then `RunService:IsStudio() and not RunService:IsRunning()`, as the spec requires (the 49 precedent).
- This closes standins #1. Live state: Studio is in Edit, IsStudio is true and IsRunning is false, so both asserts pass.

Data (make_filing.py), round-2 filing findings:
- #1 NaN and Infinity:
  - load_json refuses the NaN, Infinity and -Infinity literals (:324-332).
  - is_number catches OverflowError for integers too large for a double (:231-238).
  - Every float() on manifest data runs after is_number or is_vec3: box_problem, near, the hinge pivot, the spin axis, pivot and seconds.
  - lua_number refuses non-finite values as a last guard (:181-188).
  - P5 (1e999, which Python parses as inf) exits 2 with "secondsPerTurn inf is not a time".
- #2 hinged rows: a `seen` set is kept and bools are excluded (:419-426). P8 (Row3 twice) exits 2.
- #3 piece box: a malformed piece box is now refused instead of skipping the union check (:624-627). P9 exits 2.
- #4 upload record:
  - The `users` map (:701-707) refuses a shared id on both entries, even when one of them has another fault. P6 exits 2 and names both groups.
  - Ids are limited to 2^53 (:717). P6b exits 2.
  - The manifest-side sha1s must be 40 hex (:721-727).
  - `users[item_id]` cannot miss: it is built under the same condition as the check.
- #5 --check:
  - The WEAR KEYS markers must each appear exactly once (:1620-1626).
  - Line comments are stripped; a second MANIFEST_MESHES table, an unparsed row or a missing brace all fail closed.
  - A missing marks file now makes --check differ (:1651-1653).
- #6 names: LUAU_NAME is applied to groups (:528) and meshes (:593), and items[g].meshes is compared as a multiset (:650-654). P10 exits 2.
- #7 malformed input and test hooks:
  - main catches the expected exceptions and exits 2 (:1756-1759).
  - Writes happen only at :1706-1708, after every read, check and render (replace_block included), so no refusal can leave a partial write.
  - A writing run with --art or --theme now needs --world (:1748-1749). P7 exits 2; --check with --art is still allowed.

Memory and lifecycle (46), round-2 filing findings:
- #8 family FBX:
  - familyAncestor walks every ancestor below the service (46:456-465).
  - An outer Model holding meshes of more than one group counts as a family import (46:469-493).
  - The leftover pass judges a family ancestor as one holder (46:719).
- #9 homes: a part's home is its import container, else its nearest ancestor that is not one of the key's parts (46:640-656), so a stray never changes service. A child holding BaseParts goes home instead of being destroyed (46:663).
- #10 containers:
  - A touched container that is still present after the leftover pass is listed as kept, deduplicated by keptSeen (46:727-760).
  - A container that holds a script is never removed (46:704-711).
  - The leftover pass treats a script as impure (46:739-745).
- I traced the fixer's six fixture scenarios (A-F) by hand and each gives the intended result:
  - A: the Stray Model returns to its import, which is kept and listed.
  - B and C: never filed, destroyed whole as family leftovers.
  - D: Stray2 returns to its own root.
  - E: kept because it holds a script.
  - F: destroyed as a pure leftover.

48, round-2 stand-in findings:
- #2 E3: the fixture is a stand-in read with final=true, and the control needs both noHandle > 0 and refusedStandIns (48:683-690, layout :521-524).
- #3 E4: the fixture holds a Part and an empty Model, both named W1_Hat_AcornCap. That name is in both EXPECTED_MESHES and EXPECTED_GROUPS (checked). Only the group rule can count a Model, so a count of exactly 2 proves both rules fired (48:693-705, :566-569).
- #4 search roots:
  - searchRoots returns the names it could not resolve, E4.pass requires that none are missing, and each missing one is noted (48:579-592, :769-795).
  - StarterGui and StarterPlayer were added to the search (48:59-69).
- #5 E5:
  - Each fixture now goes through textures() alone in a detached Wearables folder.
  - The baseline-plus-one rule holds both before the uploads (EXPECTED_TEXTURE 0 gives the baseline one fault) and after them.
  - Each control adds exactly one fault: a Part Shell, another key's id, or the WRONG_DIGEST all-zeros digest (48:725-761).

Cross-system:
- `--check`, run on the working tree, exits 0. It reports that 46a matches (38 templates, 204 parts), 48's block matches (38 keys, 166 meshes, 0 of 38 uploaded, EXPECTED_PARTS 204), 46 matches as the preview, and MANIFEST_MESHES equals EXPECTED_MESHES (166 names).
- A scratch regeneration of 46 with --file --preview is byte-identical: 77,538 bytes, 49-route parts of 39,748 and 37,790 bytes (R5 holds).
- 48 is 29,842 bytes, under the 44,000-byte transport limit.
- README matches the tool's behaviour.
- No consumer outside 48 and an old report reads 48's control keys, so the new E5Digest key breaks nothing.
- The game's world/ is untouched by my probes: sha1 before and after are equal.

Conventions:
- Selene: 0 errors, 0 warnings and 0 parse errors on 46, 46a and 48.
- StyLua: 48 is clean. The drift in 46 and 46a is the generated data rows and one-line asserts, the same lines as at c618ec6e. Generated chunks are not gated.

Studio (read-only audit, Edit; nothing assigned, created or destroyed):
- GameId and PlaceId match the place guards.
- ServerStorage.KitArt.Wearables holds 38 templates, all stand-ins, with 204 BaseParts and 0 real templates.
- Outside KitArt, no service holds a BasePart named after a manifest mesh or a Model named after a wear group (StarterGui and StarterPlayer included).
- ServerStorage.VoxelTest.WearHarnessMarks is present.
- So the next 48 run (FINAL false) should give E3 pass, E4 pass (0 leftovers, no missing roots) and E5 pass (0 real templates, 0 faults).

Not confirmed:
- No Studio re-run of 46a or 48 after this fix round is recorded, and the fix-2 report is missing. To confirm:
  - Run 48 once in Edit and check that every control (E1, E2, E3, E4, E5Part, E5Texture, E5Digest) is true and pass is true.
  - Re-running 46a should print "made 0 refreshed 38 real 0 orphans 0 templates 38 parts 204".
- 46's new family, home and script paths are proven only by static trace. Running scratchpad/s10-fix2/fixture46.luau in Edit before D1 would confirm them; it uses detached fixtures only and parents nothing into the place.
- C5 records how each file arrives. If two item FBX ever land in one shared Model, the multi-group rule treats them as a family import: they are not filed and are cleaned up. D1 would then show those keys as missing, with a family-import warning, instead of "filed 4". The fix is to re-import each file into Workspace.
- E4 searches 9 services, not the whole DataModel. Today no wear-named instance exists in any service.

WAITING ON AIDEN:
- None

FIX ORDER: #1, #2, #3 and #4 are independent and all in make_filing.py, so they fit one scripter pass. After #4, regenerate 46 (--file --preview until uploaded-wear.json exists), then run --check. 46a and 48 stay byte-identical.

VERDICT: PASS
