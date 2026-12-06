=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 3 Wave 1 (offline prep, the Game Master's Workflow A), fix round 1, contract owner
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704). Not called. This is an offline fix, and the mirror equals Studio.
Report path: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w1\reports\fix-contract-r1.md
Architecture: r3w1\design.md, the plan's "Wave 1: the fight and the fall" (C:\Users\aiden\.claude\plans\published-i-am-testing-rippling-moon.md), r3w1\contract.md
Mode: B targeted fixes
Task: Fix review-publish-r0 #1 [MEDIUM] in the files the contract owner owns: add a Studio-only preview of the master switch, and rewrite contract section 4 step 13.

Read first, in full: design.md, contract.md, the plan's Workflow A and Wave 1 sections, luau-notes.md, and review-publish-r0.md #1 to #8. I also read Config.luau around each hunk: the types (1-125), the Gameplay table (709-778), the end of the Config table (1305-1326), the Polish/HitCrit block (2597-2617) and the file's end. orig\Config.luau is byte-identical to the mirror (`cmp`).

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.Config (ModuleScript): 2612 lines (orig/mirror) -> 2814. Round-0 new was 2799 lines, so this fix adds 15. Bytes go from 90,769 (round 0) to 91,490. [surgical: 3 unique-string insertions, nothing else moved]
  - (a) `export type GameplayRows` gains `PreviewAttribute: string,` right after `Enabled: boolean,` (new line 110).
  - (b) `Config.Gameplay` gains a two-line comment and `PreviewAttribute = "GameplayPreview",` right after the switch line (new lines 716-718). The switch line `Enabled = false, -- the master switch: the wave's last write` is unchanged and occurs exactly once, so integrate's SWITCH_OLD still matches.
  - (c) Right after the Config table's closing `}` and before `-- Clip rows:`, a three-line comment and the Studio preview (new lines 1330-1339):
    ```lua
    if
    	IS_STUDIO
    	and game:GetService("ReplicatedStorage"):GetAttribute(Config.Gameplay.PreviewAttribute)
    		== true
    then
    	Config.Gameplay.Enabled = true
    end
    ```
  - Why it is placed there: it runs before the Polish block (about line 2615, `if gameplay.Enabled and gameplay.Crit.Enabled`), so HitCrit and Audio.Combat.CritRow follow the preview. `IS_STUDIO` is Config's own `RunService:IsStudio()` (line 12). The Config table is not frozen, so the write is legal.
- ROOT\contract.md (contract, not a script): 637 -> 682 lines.
  - Section 0 rule 1 gains the Studio preview bullet. Rule 2's read-at-boot exceptions gain Config's own preview check.
  - Section 2.1: `GameplayRows` gains `PreviewAttribute: string`, the rows table gains `PreviewAttribute = "GameplayPreview"`, and a new "Studio preview of the master switch" paragraph gives the exact code and its rules: read once at load, Studio only, and no digest effect.
  - Section 4: the step 13 row is rewritten, and a new "Step 13 in detail" covers:
    - 13a: preview on, with no Source write;
    - 13b: one chunk writes the switch line and clears the attribute;
    - the clean-up and preflight nil check;
    - the rollback before and after 13b;
    - why a leftover attribute is publish-safe but still has to be cleared.
    - "Why each prefix is safe" gains step 13a.
  - Section 5 gains the `ReplicatedStorage` attribute `GameplayPreview` row (writer: the Game Master; reader: Config, once, Studio only).
  - Section 9 decision 8 lists `Gameplay.PreviewAttribute`, and the new decision 10 records why the preview exists.

REMOTES:
- None. This fix adds or changes no remote, and Config holds no handler.

INTERFACE CONTRACT:
- Attributes:
  - `ReplicatedStorage.GameplayPreview` (boolean, `true` or nil) is set and cleared by the Game Master in Studio Edit (contract 4, steps 13a and 13b). It is read by `ReplicatedStorage.Shared.Config` only, once at load and only when `RunService:IsStudio()`.
  - No other file reads the attribute or the row. Every reader keeps reading `Config.Gameplay.Enabled`.
- Config keys: Balance-equivalent `Config.Gameplay.PreviewAttribute = "GameplayPreview"`. Every other row is unchanged, including `Config.Gameplay.Enabled = false`.
- Authority: the preview is Studio-only place data. A live server or client never reads it, because `IS_STUDIO` is false and short-circuits before `GetAttribute`, so a client cannot turn anything on. A publish while it is set ships the step-12 Source, which behaves like v757.

INSTANCES CREATED:
- None. This is offline only. The attribute is set later by the Game Master at step 13a.

ASSETS USED:
- None

SCHEMA MODULE: N/A. No saved data changes; schema baseline v4 is untouched.

FIXES APPLIED:
- #1 [MEDIUM] ROOT\new\ReplicatedStorage\Shared\Config.luau and ROOT\contract.md section 4 step 13: the Studio-only preview of the master switch, parts (a) to (d) as the issue specified.
  - VERIFIED:
    - `diff -u` of round-0 new (integrate\lint\new copy) against the new file shows exactly 3 hunks: +1, +3 and +11 lines.
    - `grep -c` finds the switch line once.
    - StyLua 2.5.2 `--check` exit 0 and Selene 0.29.0 "0 errors 0 warnings 0 parse errors", both on new and on a switch-on copy (SWITCH_OLD -> SWITCH_NEW, the S19 state).
    - contract.md shows the new step 13 text, with 13a and 13b at lines 564-591.

VERIFICATION:
- [x] File read back: `--!strict` is on line 1 and `return Config` is the last line. LF only (0 CR), no BOM (first bytes `2d 2d 21`), a final LF, 91,490 characters (under 200,000). sha256 51ed7af8547ac8a23b2d77dde2b359f16e277fe197c111abd89fc4fda44f4532.
- [x] Remote cross-reference: no remote is added or changed (diff above). R1 is unaffected.
- [x] Purchase-finished handlers: none touched. ProcessReceipt assignments in Config: 0, unchanged.
- [ ] Every handler: RateLimiter, typeof, range, existence, state
  N/A: this fix touches no handler.
- [ ] DataStore writes with pcall and retry; SCHEMA_VERSION
  N/A: Config makes no DataStore call. The schema is unchanged.
- [x] No magic numbers: the attribute name is a Config row (`Gameplay.PreviewAttribute`), and the code reads it from there. No loadstring (E3), no permission flag set to false (E2).
- [ ] Instances proved with search_game_tree / inspect_instance
  Offline task: nothing is created and no Studio call was made.
- [ ] get_console_output clean
  Not run: no Studio write.
- [x] StyLua and Selene, found the way Foreman's lib/lint.mjs does: STYLUA_BIN and SELENE_BIN are unset and there is no ~/.local/bin binary, so the binaries come from T-Interactive\pipeline\vendor. They ran with games\voxelwars\stylua.toml and selene.toml on orig, new and switch-on copies in scratchpad\fix-contract-r1-lint.
  - Both are clean.
  - The live controls fired: StyLua flagged an unformatted control, and Selene exited 1 on an undefined-global control.
- [ ] Luau strict type check
  No luau-analyze binary on this machine. By reading: `GameplayRows` has `PreviewAttribute: string`, the row is a string literal, `GetAttribute` returns any and is compared `== true`, and `Enabled` is assigned a boolean. Studio's Script Analysis is the real check at the write.
- [x] Off path: with the attribute nil, or on any live server or client, the new block does nothing, and every reader sees `Config.Gameplay.Enabled == false` exactly as in round 0.
  - Nothing iterates `Config.Gameplay`. I grepped new\ for loops over Gameplay or GAMEPLAY and for Gameplay passed whole to a function, and found neither.
  - No code in the mirror reads or writes ReplicatedStorage attributes, so `GameplayPreview` collides with nothing.

ISSUES:
#1 [MEDIUM]: The integrate step must rerun, because Config's bytes moved
Location: ROOT\new\ReplicatedStorage\Shared\Config.luau (W01); ROOT\integrate\*
Expected: the diffs, gate states S0-S19 and R14-R17, the digest chain and transport match new\.   Actual: they were computed from round-0 Config (2799 lines, 90,769 bytes); it is now 2814 lines and 91,490 bytes.
Impact: the apply plan's W01 hash and every later digest are stale until the rerun.
Fix: luau-scripter (integrate). Rerun diffs, gates, chain and transport. SWITCH_OLD still occurs exactly once (checked), so chain.mjs and gate.mjs need no change. Also update integrate\tables.mjs's step-13 row text to the 13a/13b split in contract section 4.

#2 [LOW]: An assumption on the client side of the preview: ReplicatedStorage's attribute is present when a client loads Config
Location: ReplicatedStorage.Shared.Config, new lines 1330-1339
Expected: a Studio client sees the same `GameplayPreview` as the server.   Actual (not tested offline): I rely on a service's attributes replicating with the service, before its descendants, so a client that can require ReplicatedStorage.Shared.Config already has the attribute.
Impact:
- If a client ever loaded Config first, that Studio client would run with the switch off: no client hold, FeelFx, double-tap or crit audio.
- KnockPlayer would then FAIL visibly. That is a false fail in Studio, never a publish risk.
Fix: Game Master. In the first 13a session, read `game:GetService("ReplicatedStorage"):GetAttribute("GameplayPreview")` in the Client datamodel (`true` expected) before running C170. A fresh Client `require` gets its own Config copy, so it does not prove what the running client loaded; the KnockPlayer mark does.

#3 [LOW]: The Studio stage procedure must carry 13a and 13b
Location: the plan's "Studio stage for Wave 1" steps 3-5; design.md "Write order" 13 (not owned by me)
Expected: the stage runs C170, tuning, the reruns and the test play under the preview, and only then writes the switch.   Actual: both still describe one last write after C170.
Impact: a Game Master who follows design.md would write the switch line first, which is the exact window #1 closes.
Fix: Game Master. Follow contract section 4 step 13, which section 9 decision 10 makes the governing text:
- set the attribute (13a) under DevPlayLock;
- at the end, one chunk writes the switch and sets the attribute to nil (13b);
- the clean-up and preflight check it is nil.
- While it is set, every Studio play session in the place, including Team Create collaborators and side sessions, runs Wave 1. Coordinate with any side session before setting it.

#4 [LOW]: My round-0 generator would regenerate Config without the preview
Location: ROOT\tools\make_config.py
Expected: one source of truth.   Actual: the generator still builds the round-0 Config. Integrate does not call it.
Impact: none unless someone reruns it, which would silently drop this fix.
Fix: luau-scripter (contract) or Game Master. Treat new\Config.luau as the source and do not rerun make_config.py. I did not edit it, because it is outside this round's owned files.

#5 [LOW]: Review-publish #4, #5 and #6 are contract-owner LOW fixes that are not in this round's task
Location: contract.md section 4 (#4, the C124 isle rebuild as step 12b) and section 2.16 (#5, the C65 wording; #6, the C59 risk cause)
Expected: the Game Master decides whether they are in scope.   Actual: this round listed only #1, so I did not apply them.
Impact: documentation only. Nothing runs differently.
Fix: Game Master. Assign them to the contract owner in the next round, or waive them.

WAITING ON AIDEN:
- None. The preview is Studio-only test plumbing: it needs no live publish, no questionnaire answer and no pricing. Aiden's Alt+P stays his, after 13b and the preflight.

TOTAL: 1 script (Config, 2814 lines) and contract.md (682 lines)
READY FOR REVIEW
