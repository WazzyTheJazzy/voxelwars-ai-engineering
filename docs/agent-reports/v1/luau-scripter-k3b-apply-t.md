=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 2, K3b step 0.4 (apply T only), 2026-11-20 local / 2026-11-21Z
Studio: 0623995e-595d-4355-86ee-7c6ae74ca8c4 (place "VoxelWars", placeId 102398406188704; universe 10773531246, Team Create). I listed it before the first call, before each of the three writing calls, and after the release. It was the same id every time: Mode Edit, Available DataModels Edit only.
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-k3b-apply-t.md
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-k3b-addendum.md (Build Order 0.4)
- prep: reports/v1/luau-scripter-k3b-prep.md (APPLY PLAN, FILES, DIGEST CHAIN, ROLLBACK TABLE)
- review: reports/v1/luau-reviewer-k3b.md, VERDICT: PASS. Its LOW #1 is for MetaConfig's next touch, so it is not in this apply.
Mode: B targeted fixes (apply only). The three reviewed newT\ files went in byte for byte, one Source write per file. I wrote no code of my own.
Task: write ServerStorage.VoxelTest.MetaHarness, WearHarnessMarks and KitArtHarness from scratchpad\k3b\newT\, in that order, and nothing else. No L file.

RESULT: APPLIED.
- All three T files are in Studio, in the briefed order, with one Source write each, in one Edit pass under DevPlayLock.
- Each writing call read the target's live Source and found it equal to "before" in that same call. Each file then read back equal to "after".
- After each write the place digest equalled its briefed value. The place ends at 155 / 4176640549, as briefed.
- No L file was touched. The final chunk read all five L files at their orig bytes/djb2 (below).
- The lock was claimed as "k3b-apply-t 1795230959". It was released at the end and reads back nil.
- No staging or write call was refused, retried or stopped. No transcription mismatch occurred.

PRE-WRITE CHECKS:
- Game check, 2026-11-21T03:13:53Z (scratchpad\f2r2\gamecheck.ps1):
  - FOREGROUND: 'VoxelWars - Roblox Studio' pid 34464 (RobloxStudioBeta); IDLE 3273.2 s.
  - Processes with no window (handle 0): RobloxPlayerBeta pid 50832, steam, EpicGamesLauncher, and two EpicWebHelper.
  - No game window was in front, so I went ahead. This task needs no rendering.
- get_studio_state: Mode Edit, Available DataModels Edit, focused Edit.
- Read-only probe, 03:15:22Z:
  - ids 10773531246/102398406188704; running=false.
  - DevPlayLock was nil everywhere I looked: the ServerStorage attribute, a ServerStorage child, the Workspace attribute. No instance named DevPlayLock exists anywhere in the place.
  - AgentHelpers nil; shared.K3BAT nil; shared.S11LDA nil.
- Library chunk (VERSION "k3b-apply-t-lib-1"):
  - Self-test: djb2("abc") = 193485963 and expand 14 / 3997770438, the same as every earlier apply. guard with no lock = "LOCK NOT OURS: nil".
  - PRECONDITIONS ALL OK: scripts=155, digest=3902545831.
  - All three targets were at "before", each a ModuleScript, unique by name at every level, with `--!strict` on line 1, its return last and a final LF:
    - MetaHarness 137394/3999203366/4286
    - WearHarnessMarks 32042/3736562229/910
    - KitArtHarness 52078/164258829/1539

PER-STEP TABLE (each value was read live in Studio, inside the writing call):

| Step | Target (ModuleScript) | Before (live) | After (read back) | Place digest after | UTC |
|---|---|---|---|---|---|
| 0 | start | - | - | 155 / 3902545831 (library chunk and claim) | 03:15:59 |
| T1 | ServerStorage.VoxelTest.MetaHarness | 137394 / 3999203366 / 4286 lines | 158027 / 65626952 / 4890 lines = after | 155 / 942459578 = expected | 03:25:01 |
| T2 | ServerStorage.VoxelTest.WearHarnessMarks | 32042 / 3736562229 / 910 lines | 32085 / 2199169854 / 910 lines = after | 155 / 57615178 = expected | 03:26:59 |
| T3 | ServerStorage.VoxelTest.KitArtHarness | 52078 / 164258829 / 1539 lines | 52103 / 3689983399 / 1539 lines = after | 155 / 4176640549 = expected | 03:29:59 |

Staged parts (bytes / djb2). L.put checked each part on arrival, before staging it:
- MetaHarness (8 parts):
  - 22248 / 948981804, 21941 / 2717595361, 22040 / 3096837664, 22043 / 3490319705
  - 22020 / 1096630332, 22114 / 2011521219, 22209 / 2865630172, 3412 / 4082236234
  - The parts sum to 158027 bytes. Its 157,288 characters are under the 200,000 write limit.
- WearHarnessMarks (2 parts): 22439 / 2038915831, 9646 / 1801139660. Sum 32085.
- KitArtHarness (3 parts): 22259 / 1025373374, 22094 / 2489109890, 7750 / 1962716465. Sum 52103.

Each writing call (L.replace) checks all of the following before it assigns Source, and assigns it only once. It stops with "nothing written" at the first check that fails:
- the staged parts assemble to exactly "after" (bytes and djb2);
- the ids match, the place is not running, DevPlayLock is still ours, and there is no AgentHelpers;
- every earlier target is already at "after" (the edges): WearHarnessMarks checked MetaHarness, and KitArtHarness checked both;
- the place digest equals the expected "pre" value;
- the target is unique by name at every level and is a ModuleScript;
- the target's live Source equals "before".
After the write, the call reads the Source back and runs the place digest again.

LOCK TIMELINE:
- 03:15:22Z: nil everywhere (read-only probe).
- 03:15:59Z: claimed. L.claim re-ran every precondition first (all ok, digest 3902545831), then set ServerStorage DevPlayLock = "k3b-apply-t 1795230959" and read it back equal.
- 03:25 to 03:30Z: each of the three guards confirmed the lock was still ours.
- 03:30:11Z: the final read-only chunk read "k3b-apply-t 1795230959 (ours)". The Workspace attribute was nil.
- 03:30:18Z: L.release confirmed the lock was still ours, then cleared it: "lock was k3b-apply-t 1795230959, now nil". It read back nil in the same call. shared.K3BAT was set to nil and reads nil.
- After the release, inspect_instance ServerStorage shows no attributes (DevPlayLock is gone). AgentHelpers is not among its 12 children.

FINAL READ-ONLY CHUNK (03:30:11Z, after all three writes and before the release):
- ids 10773531246/102398406188704; running=false; AgentHelpers nil.
- scripts=155, digest=4176640549 = expected.
- The three T files, all at "after" with no CR:
  - MetaHarness 158027 / 65626952 / 4890; line 1 `--!strict`; last `return MetaHarness`; final "" (LF).
  - WearHarnessMarks 32085 / 2199169854 / 910; `--!strict`; last `return Marks`; final LF.
  - KitArtHarness 52103 / 3689983399 / 1539; `--!strict`; last `return KitArtHarness`; final LF.
- The five L files were untouched and still at orig:
  - StatsService 40407 / 1721791440
  - ClassKitService 9177 / 2058063052
  - StoreService 10054 / 1614461467
  - Theme 90770 / 2264698217
  - MetaConfig 130106 / 470334731
- Staged keys: 0.
- script_read tails (a separate tool path):
  - MetaHarness 4880-4890: Init's last lines, `print("[MetaHarness] ready (Studio only)")`, `end`, `return MetaHarness`, empty final line.
  - WearHarnessMarks 900-910: Marks.Join's end, `return Marks`, empty final line.
  - KitArtHarness 1529-1539: Init's BotHarness.Extend, `end`, `return KitArtHarness`, empty final line.

CONSOLE:
- get_console_output returned the same 7 lines before my first call and after the release, in the same order, with nothing added:
  - [BotHarness] ready (Studio only), [MetaHarness] ready (Studio only), [VoxelWars] Server ready with 6 modes.
  - Two "Assistant plugin version changed from ef6b1b3 to c45ba58" warnings, there before my first call (ISSUES #1).
  - Two "execute_luau changed camera type" resets, also there before my first call.
- None of my calls printed an error or a warning. No line names any of the three modules. A ModuleScript Source edit re-evaluates nothing in Edit, and I required nothing.

HOW THE WRITES WERE MADE (scratchpad\k3b-apply-t\):
- lib.luau is s11-leads-apply\lib.luau, adapted by edit-tools.mjs with one unique-string replacement per change. `diff` shows changes only to:
  - the header comment;
  - VERSION "k3b-apply-t-lib-1";
  - BASE { 155, 3902545831 };
  - TARGETS: the three ServerStorage.VoxelTest rows, before and after as briefed;
  - the lock prefix "k3b-apply-t ";
  - shared.K3BAT (was shared.S11LDA).
  edit-tools.mjs checks that no old tag is left.
- gen.mjs is s11-leads-apply\gen.mjs with these changes:
  - the T table: the three rows, with pre and post digests as briefed and edges = every earlier T file at "after";
  - it reads <k3b>\newT\ (was new\);
  - the HEAD tag and version;
  - the header comment.
  Before it emits anything, it checks newT == after and orig == before from the files themselves.
- 13 calls, all ASCII, 246,723 bytes in total:
  - MetaHarness 8 parts, WearHarnessMarks 2, KitArtHarness 3, as the prep expected.
  - Non-ASCII runs went as @U<hex>x<n>@ and were expanded with utf8.char: MetaHarness U+2500 x369 and U+00B7 x1, WearHarnessMarks U+2500 x433, KitArtHarness U+2500 x358.
- One small difference from the generated calls: in the three writing calls I added a UTC timestamp to the returned message. It sits outside the staged text and the replace spec, so it changes no byte that was written.
- Offline checks before any Studio call:
  - chain.mjs ran over the committed src-mirror\.mirror-manifest.json (2026-11-20T18:07:25.749Z, commit d747aa74, clean in git; byte-equal to k3b\orig\mirror-manifest.json). It found:
    - 155 rows; the base reproduces 3902545831;
    - every orig\ T file equals its mirror row, its src-mirror file (cmp) and the briefed "before";
    - every newT\ file equals the briefed "after";
    - swapping newT\ in one file at a time gives exactly 942459578, 57615178 and 4176640549 ("CHAIN OK").
  - replay.mjs rebuilt all three files byte-equal to newT\ (Buffer.compare 0).
  - gen.mjs's guard found no CR, no "]==]" and no marker-like text in any source.
  - Selene 0.29.0 (T-Interactive/pipeline/vendor, std roblox) ran on lib.luau and the 13 calls: 0 errors, 0 parse errors. All 14 warnings are global_usage of `shared`, one per chunk, as in every earlier apply.

WHAT I DID NOT DO:
- I wrote no L file and no other script, and changed no other instance. DevPlayLock was the only attribute set, and it is cleared.
- I required no game module and never read a module through require.
- No play session, save or publish. No Studio shortcut, no user_keyboard_input or user_mouse_input, no open_application, no computer use.
- Nothing was mirrored or committed. In the repo I wrote only this report. I did not read T-Interactive/.secrets.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
All three are rewrites: the reviewed k3b\newT\ file, byte for byte. "Before" and "after" are as read from Studio.
- game.ServerStorage.VoxelTest.MetaHarness (ModuleScript, 4286 -> 4890 lines): the prep's five T1 edits. [rewrite]
  - T1a: the header paragraph on C154, SchemaMarks, the CHECK_IDS condition and c154Old.
  - T1b: C154_V4 = 4 and C154_V3 = 3.
  - T1c: "C154" goes into CHECK_IDS only while StatsService.SCHEMA_VERSION >= 4.
  - T1d: C40 now compares against StatsService.SCHEMA_VERSION (was the literal 3).
  - T1e: the C154 section: the fixtures R4/R3v/R3, diffPaths, the marks Step, Fresh, Paths, Keep and Back (each with its control), CHECKS.C154 and handlers.c154Old. None of it calls a DataStore.
- game.ServerStorage.VoxelTest.WearHarnessMarks (ModuleScript, 910 -> 910 lines): T2. [rewrite]
  - OUTFIT_SCHEMA's comment is reworded.
  - The Schema mark compares against stats.SCHEMA_VERSION.
  - The header line is reworded to match.
- game.ServerStorage.VoxelTest.KitArtHarness (ModuleScript, 1539 -> 1539 lines): T3. [rewrite]
  - OUTFIT_SCHEMA's comment is reworded.
  - outfitSchema's `untouched` compares both records against stats.SCHEMA_VERSION.

REMOTES:
- None. No remote was added, changed, fired or handled. c154Old is a BotHarness command (Studio only, reached through HarnessCall), not a remote. The prep and the review measured remote-audit at 28 handlers and 55 callers, before and after.

INTERFACE CONTRACT:
- N/A

INSTANCES CREATED:
- None. ServerStorage's DevPlayLock attribute was set for the apply and cleared to nil. SchemaMarks and C154Old (on ServerStorage.VoxelTest) are written only at run time by C154 and c154Old, never by this apply.

ASSETS USED:
- None

SCHEMA MODULE: N/A for this step. StatsService (src-mirror/ServerScriptService/Server/Services/StatsService.luau) was not written. It stays SCHEMA_VERSION 3, byte-identical to the v3 snapshot (40407 / 1721791440).

FIXES APPLIED:
- #1 [T1] game.ServerStorage.VoxelTest.MetaHarness: the reviewed newT\ file in full.
  - VERIFIED: 158027 / 65626952 / 4890 read back in Studio, `--!strict` on line 1, `return MetaHarness` last, LF only. Place 155 / 942459578 after it.
- #2 [T2] game.ServerStorage.VoxelTest.WearHarnessMarks: the reviewed newT\ file in full.
  - VERIFIED: 32085 / 2199169854 / 910, `--!strict`, `return Marks`, LF only. Place 155 / 57615178.
- #3 [T3] game.ServerStorage.VoxelTest.KitArtHarness: the reviewed newT\ file in full.
  - VERIFIED: 52103 / 3689983399 / 1539, `--!strict`, `return KitArtHarness`, LF only. Place 155 / 4176640549.
- Each file equals the reviewed bytes, which proves the new text is present and the old text is gone.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
  - Each writing call read the whole Source back: bytes, djb2, lines, line 1, last line and final LF.
  - The final chunk read all three again, with a CR check, and script_read showed all three tails.
  - Line counts equal the prep's FILES table: 4890 / 910 / 1539.
- [x] Remote cross-reference: every client fire has a server handler with the same payload; every handler has a caller (R1)
  - No remote was touched. The prep's T gate copy over these exact bytes passed remote-audit (28/55).
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 1
  - ReceiptService is untouched. None of the three files assigns ProcessReceipt.
  - C154's Paths mark calls StatsService._Test.Receipt on deep copies only.
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3)
  - No server remote handler was added or changed. c154Old is a Studio-only harness command and takes no arguments.
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = 3 (unchanged this step)
  - T adds no DataStore call. The existing harness writes (takeSnapshot, restoreSnapshot, forgetStarter) are unchanged and keep their pcall.
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2)
  - The new constants are test values under the harness header ("Test values, not tunables"), as the reviewer passed.
- [x] Instances proved with search_game_tree / inspect_instance
  - No instance was created. All three targets resolve uniquely by name at every level and are ModuleScripts.
  - inspect_instance ServerStorage shows no attributes and no AgentHelpers.
- [x] get_console_output clean (or: <n> lines, listed under ISSUES)
  - The same 7 lines before and after; the apply added none. The plugin-version warning was already there (ISSUES #1).

DIGEST (place, 155 scripts throughout):
- before: 3902545831
- after T1: 942459578
- after T2: 57615178
- after T3: 4176640549
Each equals the brief, the prep's DIGEST CHAIN and the offline chain.mjs run. 4176640549 was read in Studio twice: in the KitArtHarness write and in the final chunk.

ROLLBACK (from scratchpad\k3b\orig\; each orig file is byte-equal to src-mirror at d747aa74, so git holds them too):
- Undo in reverse order, through the same guarded writer, with generated calls that stage orig\ and swap before/after, under a new DevPlayLock:
  | Undo | Write back | live before the undo | bytes / djb2 after the undo | place digest after the undo |
  |---|---|---|---|---|
  | T3 | ServerStorage.VoxelTest.KitArtHarness <- orig\KitArtHarness.luau | 52103 / 3689983399 | 52078 / 164258829 | 4176640549 -> 57615178 |
  | T2 | ServerStorage.VoxelTest.WearHarnessMarks <- orig\WearHarnessMarks.luau | 32085 / 2199169854 | 32042 / 3736562229 | 57615178 -> 942459578 |
  | T1 | ServerStorage.VoxelTest.MetaHarness <- orig\MetaHarness.luau | 158027 / 65626952 | 137394 / 3999203366 | 942459578 -> 3902545831 (= start) |
- Undoing T now is safe: no L file was applied, so StatsService is still v3.
  - The prep's warning ("undo T only after L1 is undone") applies once L1 is in.
  - On a v3 build the T code skips C154 in CHECK_IDS and refuses c154Old with KitArt on, so the current state is already consistent.
- The path is publish-safe either way: ServerStorage.VoxelTest loads only under Config.IsStudio (the prep cites Main :222-224).
- To regenerate the undo calls: gen.mjs with the newT and orig directories swapped and the T rows reversed (before/after and pre/post exchanged), in the order KitArtHarness, WearHarnessMarks, MetaHarness.

ISSUES:
#1 [LOW]: Assistant plugin version warning in the Output (there before this task)
Location: Studio Output, sabuiltin_Assistant toolInit
Expected: no plugin-version warning   Actual: "Assistant plugin version changed from ef6b1b3 to c45ba58 ... Please restart Roblox Studio" (twice)
Impact: none on players. The MCP worked for every call in this task, with no drop and no studio_id change.
Fix: Game Master: note only. I asked for no restart, and none is needed for the next steps.

WAITING ON AIDEN:
- None

NEXT (for the Game Master, per Build Order 0.4):
- Mirror and mirror-gate. Expect 0 findings, schema still v3 (ac396a5502ad4479), digest 4176640549. Then commit.
- Then step 0.5, the live-parity session.

TOTAL: 3 scripts, 7339 lines
READY FOR REVIEW
