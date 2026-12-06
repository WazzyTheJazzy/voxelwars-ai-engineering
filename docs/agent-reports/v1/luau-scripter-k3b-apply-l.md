=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 2, K3b step 1 (apply L1-L5, the switch-on), 2026-11-20 local / 2026-11-21Z
Studio: 0623995e-595d-4355-86ee-7c6ae74ca8c4 (place "VoxelWars", placeId 102398406188704; universe 10773531246, Team Create). I listed it before the first call, before the lock claim, before each of the five writing calls, before the release and after it. The id was the same every time: Mode Edit, Available DataModels Edit only.
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-k3b-apply-l.md
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-k3b-addendum.md (Build Order step 1, Script Modifications L1-L5, Rollback)
- prep: reports/v1/luau-scripter-k3b-prep.md (APPLY PLAN, FILES, DIGEST CHAIN, ROLLBACK TABLE)
- review: reports/v1/luau-reviewer-k3b.md, VERDICT: PASS (its LOW #1 is for MetaConfig's next touch, not this apply)
- step 0.4 tools reused: reports/v1/luau-scripter-k3b-apply-t.md (lib.luau, gen.mjs, chain.mjs, replay.mjs)
Mode: B targeted fixes (apply only). The five reviewed newL\ files went in byte for byte, one Source write per file, in the briefed order. I wrote no code of my own.
Task: write StatsService, ClassKitService, StoreService, Theme and MetaConfig from scratchpad\k3b\newL\, in that order, under DevPlayLock "k3b-apply <os.time()>", and nothing else.

RESULT: APPLIED.
- All five L files are in Studio, in the order L1, L2, L3, L4, L5, one Source write each, in one Edit sitting under DevPlayLock "k3b-apply 1795233026".
- Each writing call read the target's live Source and found it equal to "before" in that same call. Each file then read back equal to "after".
- After each write the place digest equalled its briefed value. The place ends at 155 / 3719694705, as briefed.
- The T files were checked at their after in every writing call and in the final chunk: MetaHarness 158027 / 65626952, WearHarnessMarks 32085 / 2199169854, KitArtHarness 52103 / 3689983399. None was written.
- No staging or write call was refused, retried or stopped. No transcription mismatch occurred. No Team Create drop occurred.
- The lock is released and reads back nil. No play session, no save, no publish, nothing committed.

PRE-WRITE CHECKS:
- Game check, 2026-11-21T03:49:27Z (scratchpad\f2r2\gamecheck.ps1):
  - FOREGROUND: 'VoxelWars - Roblox Studio' pid 34464 (RobloxStudioBeta); IDLE 5407.3 s.
  - Processes with no window (handle 0): RobloxPlayerBeta pid 50832, steam, EpicGamesLauncher, two EpicWebHelper, wallpaper32.
  - No game window was in front, so I went ahead. This task needs no rendering.
- get_studio_state: Mode Edit, Available DataModels Edit, focused Edit.
- Read-only probe, 03:49:40Z:
  - ids 10773531246/102398406188704; running=false.
  - DevPlayLock nil everywhere I looked: the ServerStorage attribute, a ServerStorage child, the Workspace attribute. No instance named DevPlayLock exists. ServerStorage has no attributes.
  - AgentHelpers nil; shared.K3BAL nil; shared.K3BAT nil.
- Library chunk (VERSION "k3b-apply-l-lib-1"), 03:50Z:
  - Self-test: djb2("abc") = 193485963 and expand 14 / 3997770438, as in every earlier apply. guard with no lock = "LOCK NOT OURS: nil".
  - PRECONDITIONS ALL OK: scripts=155, digest=4176640549 (the brief's starting state).
  - All five L targets at "before", each a ModuleScript, unique by name at every level, `--!strict` on line 1, its return last, a final LF:
    - StatsService 40407 / 1721791440 / 1311
    - ClassKitService 9177 / 2058063052 / 272
    - StoreService 10054 / 1614461467 / 289
    - Theme 90770 / 2264698217 / 2336
    - MetaConfig 130106 / 470334731 / 3716
  - All three T files at their after (above).

PER-STEP TABLE (each value was read live in Studio, inside the writing call):

| Step | Target (ModuleScript) | Before (live) | After (read back) | Place digest after | UTC |
|---|---|---|---|---|---|
| 0 | start (library chunk and claim) | - | - | 155 / 4176640549 | 03:50:26 |
| L1 | ServerScriptService.Server.Services.StatsService | 40407 / 1721791440 | 41693 / 3849873045 / 1341 lines = after | 155 / 394320796 = expected | 03:52:42 |
| L2 | ServerScriptService.Server.Services.ClassKitService | 9177 / 2058063052 | 9212 / 1647312000 / 273 lines = after | 155 / 2345399499 = expected | 03:53:19 |
| L3 | ServerScriptService.Server.Services.StoreService | 10054 / 1614461467 | 10126 / 1276912941 / 291 lines = after | 155 / 2516522413 = expected | 03:53:59 |
| L4 | ReplicatedStorage.Shared.Theme | 90770 / 2264698217 | 90857 / 437820519 / 2337 lines = after | 155 / 311737211 = expected | 03:59:39 |
| L5 | ReplicatedStorage.Shared.MetaConfig | 130106 / 470334731 | 130178 / 502287948 / 3717 lines = after | 155 / 3719694705 = expected | 04:07:49 |

The apply took 17 minutes 23 seconds from the claim (03:50:26Z) to the last write (04:07:49Z). The rows went on only at L5, after Theme (L4), as the order requires.

Staged parts (bytes / djb2). L.put checked each part on arrival, before staging it:
- StatsService (2 parts): 22197 / 3824768007, 19496 / 3902848403. Sum 41693.
- ClassKitService (1 part): 9212 / 1647312000.
- StoreService (1 part): 10126 / 1276912941.
- Theme (5 parts): 21984 / 3240296330, 21914 / 2278496571, 21985 / 3218325693, 21978 / 135356454, 2996 / 625871731. Sum 90857.
- MetaConfig (6 parts): 21996 / 1258557142, 22021 / 511932696, 22030 / 2289012502, 21982 / 1374108275, 21987 / 1494483307, 20162 / 3056021699. Sum 130178. Its 130,061 characters are under the 200,000 write limit.
- The part counts equal the prep's expectation (StatsService 2, ClassKitService 1, StoreService 1, Theme 5, MetaConfig 6).

Each writing call (L.replace) checks all of the following before it assigns Source, and assigns it only once. It stops with "nothing written" at the first check that fails:
- the staged parts assemble to exactly "after" (bytes and djb2);
- the ids match, the place is not running, DevPlayLock is still ours, and there is no AgentHelpers;
- every T file is at its after, and every earlier L target is already at "after" (the edges): L1 checked the 3 T files, L2 added StatsService, L3 added ClassKitService, L4 added StoreService, L5 added Theme (7 edges);
- the place digest equals the expected "pre" value;
- the target is unique by name at every level and is a ModuleScript;
- the target's live Source equals "before".
After the write, the call reads the Source back and runs the place digest again.

LOCK TIMELINE:
- 03:49:40Z: nil everywhere (read-only probe).
- 03:50:26Z: claimed. L.claim re-ran every precondition first (all ok, digest 4176640549), then set ServerStorage DevPlayLock = "k3b-apply 1795233026" and read it back equal.
- 03:52 to 04:08Z: each of the five guards confirmed the lock was still ours.
- 04:07:59Z: the final read-only chunk read "k3b-apply 1795233026 (ours)". The Workspace attribute was nil.
- 04:08:10Z: L.release confirmed the lock was still ours, then cleared it: "lock was k3b-apply 1795233026, now nil". It read back nil in the same call. shared.K3BAL was set to nil and reads nil.
- After the release, inspect_instance ServerStorage shows no attributes (DevPlayLock is gone). AgentHelpers is not among its 12 children.

FINAL READ-ONLY CHUNK (04:07:59Z, after all five writes and before the release):
- ids 10773531246/102398406188704; running=false; AgentHelpers nil.
- scripts=155, digest=3719694705 = expected.
- The five L files, all at "after", no CR in any:
  - StatsService 41693 / 3849873045 / 1341; line 1 `--!strict`; last `return StatsService`; final "" (LF).
  - ClassKitService 9212 / 1647312000 / 273; `--!strict`; last `return ClassKitService`; final LF.
  - StoreService 10126 / 1276912941 / 291; `--!strict`; last `return StoreService`; final LF.
  - Theme 90857 / 437820519 / 2337; `--!strict`; last `return Theme`; final LF.
  - MetaConfig 130178 / 502287948 / 3717; `--!strict`; last `return Meta`; final LF.
- The three T files unchanged: MetaHarness 158027 / 65626952, WearHarnessMarks 32085 / 2199169854, KitArtHarness 52103 / 3689983399.
- Staged keys: 0.
- script_read tails (a separate tool path, after the release):
  - StatsService 1331-1341: the end of _Test.SaveRace, Session, `}`, `return StatsService`, empty final line.
  - ClassKitService 263-273: Init's Reconcile listener and AddViewField("Offers"), `end`, `return ClassKitService`, empty final line.
  - StoreService 281-291: Init's AddViewField("Store"), `end`, `return StoreService`, empty final line.
  - Theme 2327-2337: deepFreeze, `deepFreeze(Theme)`, `return Theme`, empty final line.
  - MetaConfig 3707-3717: the Tank gear rows, the closing `end`s, `return Meta`, empty final line.

CONSOLE:
- get_console_output returned the same 5 lines before my first call and after the release, in the same order, with nothing added:
  - [BotHarness] ready (Studio only), [MetaHarness] ready (Studio only), [VoxelWars] Server ready with 6 modes.
  - Two "Assistant plugin version changed from ef6b1b3 to c45ba58" warnings, there before my first call (ISSUES #1).
- None of my calls printed an error or a warning. No line names any of the five modules. A ModuleScript Source edit re-evaluates nothing in Edit, and I required nothing.

HOW THE WRITES WERE MADE (scratchpad\k3b-apply-l\):
- lib.luau is k3b-apply-t\lib.luau, adapted by edit-tools.mjs with one unique-string replacement per change. `diff` shows changes only to:
  - the header comment;
  - VERSION "k3b-apply-l-lib-1";
  - BASE { 155, 4176640549 };
  - TARGETS: the five L rows (paths under ServerScriptService.Server.Services and ReplicatedStorage.Shared), before and after as briefed;
  - a new L.FROZEN table (the three T files at their after) and one loop in L.state that requires each of them at after before the claim;
  - the lock prefix "k3b-apply ";
  - shared.K3BAL (was shared.K3BAT).
  edit-tools.mjs checks that no old tag is left.
- gen.mjs is k3b-apply-t\gen.mjs with these changes:
  - the row table: the five L rows, with pre and post digests as briefed, and edges = the three T files at after plus every earlier L target at after;
  - it reads <k3b>\newL\ (was newT\) and also checks newT\ == orig\ for each L file;
  - the HEAD tag and version, the header comment;
  - each writing call's return message ends with a UTC timestamp (outside the staged text and the replace spec).
  Before it emits anything, it checks newL == after and orig == before from the files themselves.
- 15 calls, all ASCII, 292,228 bytes in total. Non-ASCII runs went as @U<hex>x<n>@ and were expanded with utf8.char:
  - StatsService U+2500 x331; Theme U+00B7 x1; MetaConfig U+2500 x43, U+00B7 x18, U+203A x6, U+00D7 x1.
  - ClassKitService and StoreService are ASCII.
  - Theme part 3's "@UIStroke", "@UISizeConstraint", "@UIScale", "@UIGridLayout" and "@UIListLayout" are source text, not markers: "I" is not hex, so the expander leaves them, and the guard and the on-arrival hash both confirmed it.
- Offline checks before any Studio call:
  - chain.mjs ran over the committed src-mirror\.mirror-manifest.json (2026-11-21T03:33:55.959Z, the step 0.4 mirror, commit cb48e9e0; repo clean in git). It found:
    - 155 rows; the base reproduces 4176640549;
    - the three T files: mirror row = newL\ = the briefed after, and newL\ is byte-equal (cmp) to src-mirror;
    - every L file: orig\ = newT\ = src-mirror on disk = its mirror row = the briefed "before";
    - every newL\ file equals the briefed "after";
    - swapping newL\ in one file at a time gives exactly 394320796, 2345399499, 2516522413, 311737211 and 3719694705 ("CHAIN OK").
  - replay.mjs rebuilt all five files byte-equal to newL\ (Buffer.compare 0).
  - gen.mjs's guard found no CR, no "]==]" and no marker-like text in any source.
  - Selene 0.29.0 (T-Interactive/pipeline/vendor, std roblox) ran on lib.luau and the 15 calls: 0 errors, 0 parse errors. All 16 warnings are global_usage of `shared`, one per chunk, as in every earlier apply.

WHAT I DID NOT DO:
- I wrote no other script and no T file, and changed no other instance. DevPlayLock was the only attribute set, and it is cleared.
- I did not touch the L6 repo files (world/48, world/47v); they are the Game Master's.
- I required no game module and never read a module through require.
- No play session, save or publish. No Studio shortcut, no user_keyboard_input or user_mouse_input, no open_application, no computer use.
- Nothing was mirrored or committed. In the repo I wrote only this report. I did not read T-Interactive/.secrets.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
All five are rewrites: the reviewed k3b\newL\ file, byte for byte. "Before" and "after" are as read from Studio.
- game.ServerScriptService.Server.Services.StatsService (ModuleScript, 1311 -> 1341 lines): L1, the v4 step: SCHEMA_VERSION 4, V4_EQUIPPED_SLOTS, MIGRATIONS[3], _Test.MigrateOnly and the header lines. [rewrite]
- game.ServerScriptService.Server.Services.ClassKitService (ModuleScript, 272 -> 273 lines): L2, header comment only. [rewrite]
- game.ServerScriptService.Server.Services.StoreService (ModuleScript, 289 -> 291 lines): L3, header comments only. [rewrite]
- game.ReplicatedStorage.Shared.Theme (ModuleScript, 2336 -> 2337 lines): L4, KIT_ART_ENABLED = true, WARDROBE_ENABLED = true, IS_STUDIO removed, the switch comments. [rewrite]
- game.ReplicatedStorage.Shared.MetaConfig (ModuleScript, 3716 -> 3717 lines): L5a + L5b, the eight Kit GemEnabled = true, Bundle_Champion Enabled = true, PricingPlaceholder = false and the comment refresh. [rewrite]

REMOTES:
- None. No remote was added, changed, fired or handled. The prep and the review measured remote-audit at 28 handlers and 55 callers in every L state.

INTERFACE CONTRACT: (as the prep fixed it; applied unchanged)
- Attributes: none new. DevKitSale and DevBundleSale (Studio-only player attributes) are unchanged.
- Config keys (value changes only, no new row):
  - Meta.Products.Packs.ClassKit_<Brawler|Builder|Miner|Scout|Knight|Forager|Medic|Tank>.GemEnabled = true
  - Meta.Products.Packs.Bundle_Champion.Enabled = true (ProductId 3730470072, Gems 250, PreviewRobux 199 unchanged)
  - Meta.PricingPlaceholder = false
  - Theme KIT_ART_ENABLED = true, WARDROBE_ENABLED = true
  - StatsService SCHEMA_VERSION = 4, V4_EQUIPPED_SLOTS = { "Outfit", "KillFx", "Aura", "WinFx" } (a frozen schema constant)
- Authority: unchanged. One ProcessReceipt (ReceiptService, untouched); nothing on PromptProductPurchaseFinished; PolicyGate untouched; Kits are Gems only through ClassKit_Buy on the server; the Bundle is granted only in ProcessReceipt with the ledger.

INSTANCES CREATED:
- None. ServerStorage's DevPlayLock attribute was set for the apply and cleared to nil.

ASSETS USED:
- None

SCHEMA MODULE: src-mirror/ServerScriptService/Server/Services/StatsService.luau (relative to T-Interactive/games/voxelwars, the game folder this mirror-gate reads; voxelwars/foreman.json `dataSchemaFile` already names it). SCHEMA_VERSION is now 4 in Studio, with MIGRATIONS[3] keyed by the old version 3 (Aiden's ask 53). Not yet mirrored.

FIXES APPLIED:
- #1 [L1] game.ServerScriptService.Server.Services.StatsService: the reviewed newL\ file in full.
  - VERIFIED: 41693 / 3849873045 / 1341 read back in Studio, `--!strict` on line 1, `return StatsService` last, LF only. Place 155 / 394320796 after it.
- #2 [L2] game.ServerScriptService.Server.Services.ClassKitService: the reviewed newL\ file in full.
  - VERIFIED: 9212 / 1647312000 / 273, `--!strict`, `return ClassKitService`, LF only. Place 155 / 2345399499.
- #3 [L3] game.ServerScriptService.Server.Services.StoreService: the reviewed newL\ file in full.
  - VERIFIED: 10126 / 1276912941 / 291, `--!strict`, `return StoreService`, LF only. Place 155 / 2516522413.
- #4 [L4] game.ReplicatedStorage.Shared.Theme: the reviewed newL\ file in full.
  - VERIFIED: 90857 / 437820519 / 2337, `--!strict`, `return Theme`, LF only. Place 155 / 311737211.
- #5 [L5] game.ReplicatedStorage.Shared.MetaConfig: the reviewed newL\ file in full.
  - VERIFIED: 130178 / 502287948 / 3717, `--!strict`, `return Meta`, LF only. Place 155 / 3719694705.
- Each file equals the reviewed bytes, which proves the new text is present and the old text is gone.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
  - Each writing call read the whole Source back: bytes, djb2, lines, line 1, last line and final LF.
  - The final chunk read all five again, with a CR check, and script_read showed all five tails.
  - Line counts equal the prep's FILES table: 1341 / 273 / 291 / 2337 / 3717.
- [x] Remote cross-reference: every client fire has a server handler with the same payload; every handler has a caller (R1)
  - No remote was touched. The prep's gate copies over these exact bytes passed remote-audit (28/55) in every L state.
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 1
  - ReceiptService is untouched. None of the five files assigns ProcessReceipt.
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3)
  - No handler was added or changed. ClassKitService and StoreService changed in comments only; their handlers keep RateLimiter.Guard and RateLimiter.IsId first.
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = 4
  - L1 adds no DataStore call. Every UpdateAsync in StatsService still sits in `pcall(s.UpdateAsync, ...)` inside withRetry.
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2)
  - The changes are switch and row values in the config modules, as reviewed. V4_EQUIPPED_SLOTS is a frozen schema constant (reviewer focus item 1).
- [x] Instances proved with search_game_tree / inspect_instance
  - No instance was created. All five targets resolve uniquely by name at every level and are ModuleScripts.
  - inspect_instance ServerStorage shows no attributes and no AgentHelpers.
- [x] get_console_output clean (or: <n> lines, listed under ISSUES)
  - The same 5 lines before and after; the apply added none. The plugin-version warning was already there (ISSUES #1).

DIGEST (place, 155 scripts throughout):
- before: 4176640549
- after L1: 394320796
- after L2: 2345399499
- after L3: 2516522413
- after L4: 311737211
- after L5: 3719694705
Each equals the brief, the prep's DIGEST CHAIN and the offline chain.mjs run. 3719694705 was read in Studio twice: in the MetaConfig write and in the final chunk.

ROLLBACK (reverse order, per the prep's ROLLBACK TABLE; the L files' previous bytes are scratchpad\k3b\newT\<File>.luau, byte-equal to orig\ and to src-mirror at cb48e9e0, so git holds them too):
- Through the same guarded writer, with generated calls that stage the previous file and swap before/after and pre/post, under a new DevPlayLock:
  | Undo | Write back | live before the undo | bytes / djb2 after the undo | place digest after the undo |
  |---|---|---|---|---|
  | L5 | ReplicatedStorage.Shared.MetaConfig <- newT\MetaConfig.luau | 130178 / 502287948 | 130106 / 470334731 | 3719694705 -> 311737211 |
  | L4 | ReplicatedStorage.Shared.Theme <- newT\Theme.luau | 90857 / 437820519 | 90770 / 2264698217 | 311737211 -> 2516522413 |
  | L3 | ServerScriptService.Server.Services.StoreService <- newT\StoreService.luau | 10126 / 1276912941 | 10054 / 1614461467 | 2516522413 -> 2345399499 |
  | L2 | ServerScriptService.Server.Services.ClassKitService <- newT\ClassKitService.luau | 9212 / 1647312000 | 9177 / 2058063052 | 2345399499 -> 394320796 |
  | L1 | ServerScriptService.Server.Services.StatsService <- newT\StatsService.luau | 41693 / 3849873045 | 40407 / 1721791440 | 394320796 -> 4176640549 (= after T) |
  | T3 | ServerStorage.VoxelTest.KitArtHarness <- orig\KitArtHarness.luau | 52103 / 3689983399 | 52078 / 164258829 | 4176640549 -> 57615178 |
  | T2 | ServerStorage.VoxelTest.WearHarnessMarks <- orig\WearHarnessMarks.luau | 32085 / 2199169854 | 32042 / 3736562229 | 57615178 -> 942459578 |
  | T1 | ServerStorage.VoxelTest.MetaHarness <- orig\MetaHarness.luau | 158027 / 65626952 | 137394 / 3999203366 | 942459578 -> 3902545831 (= start of K3b) |
- In reverse order the rows go off (L5) before the art (L4), so every partial rollback is also a publish-safe state.
- Undoing L5 and L4 while keeping L1 is the addendum's "switch-off build" alternative: the stamp stays 4 and the gate stays clean.
- Undoing L1 puts StatsService back byte-identical to the v3 snapshot (ac396a5502ad4479). Once a v4 snapshot exists this is R2-SCHEMA-DOWNGRADE: "gate clean" proves nothing there.
- Undo T only after L1 is undone: the old C40, C152 and c114Kit expect stamp 3.
- To regenerate the undo calls: scratchpad\k3b-apply-l\gen.mjs with newL and newT swapped and the rows reversed (before/after and pre/post exchanged; edges = the T files plus every L file still at after), in the order MetaConfig, Theme, StoreService, ClassKitService, StatsService. For T, k3b-apply-t\gen.mjs as its report says.
- A live rollback after a publish is the addendum's Rollback line (restore v620 in Version History, then restart servers), Aiden's call.

ISSUES:
#1 [LOW]: Assistant plugin version warning in the Output (there before this task)
Location: Studio Output, sabuiltin_Assistant toolInit
Expected: no plugin-version warning   Actual: "Assistant plugin version changed from ef6b1b3 to c45ba58 ... Please restart Roblox Studio" (twice)
Impact: none on players. The MCP worked for every call in this task, with no drop and no studio_id change.
Fix: Game Master: note only. I asked for no restart, and none is needed for the next steps.

#2 [MEDIUM]: The Studio place is now the full Release 2 state and is unsaved
Location: Studio 0623995e-595d-4355-86ee-7c6ae74ca8c4 (Team Create), 155 / 3719694705
Expected: the chain runs steps 2-9 (mirror and gate, review confirm, reruns, Tests 1-8, walkthrough, board, clean-up, preflight) before any Alt+P   Actual: the L state is live in the session from 04:07:49Z, before any of them
Impact: none on players yet. Under the publish-on-sight rule an Alt+P now would ship the full L state before the chain; the addendum's "If Alt+P comes early" applies (read published-versions, restart servers at once, let steps 4-9 cover live). A Team Create drop before a save could also lose these edits (re-check every hash against the tables above and re-apply from the first file that differs).
Fix: Game Master: file the Build Order step 1 save ask now (worded "not a publish; not ready"), then mirror and gate (step 2).

WAITING ON AIDEN:
- studio_ui: Build Order step 1 says to ask Aiden to save the place now, worded "not a publish; not ready". The Game Master words and files the ask. The MCP cannot save.

NEXT (for the Game Master, per Build Order step 2):
- Mirror and mirror-gate. Expect 0 findings, schema-guard version 4 / b9bec3aff5c16421 against previous 3, digest 3719694705, exactly the 5 L files changed against the step 0.4 commit.
- Run P1-P10, then commit with the L6 repo files (repoL6\: world/48 and world/47v) and the art/kit/fx/f2/ladder-checks.json Theme sha1 refresh (prep item #11).

TOTAL: 5 scripts, 7959 lines
READY FOR REVIEW
