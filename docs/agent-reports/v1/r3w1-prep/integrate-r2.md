=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 3 Wave 1 (offline prep, the Game Master's Workflow A), integrate round 2 (the rerun after fix round 2)
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704). Read only. One read-only `execute_luau` (Edit) probe this round found the place at S0 (155 / 2423447168) with every claim precondition met. Nothing was written, saved or published.
Report path: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w1\reports\integrate-r2.md
Architecture: ROOT\design.md (the brief), the plan's "Wave 1: the fight and the fall" (C:\Users\aiden\.claude\plans\published-i-am-testing-rippling-moon.md), ROOT\contract.md (as amended in fix round 2)
Mode: B targeted fixes (OFFLINE PREP: the integrate rerun; nothing applied, nothing committed)
Task: Integrate the Wave 1 prep: diffs, gate on every prefix, digest chain, apply plan, rollback, and the prep report.

ROOT is C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w1. The full prep report, with every table, is ROOT\prep-report.md.

What I read first, in full:
- design.md, the plan's Workflow A and Wave 1 sections, luau-notes.md and contract.md (685 lines, fix round 2);
- the ph2b prep report (the model), and round 1's integrate and apply tools, which already carry the ph2b method (ph2b\tools, ph2b-apply's chain, gen, lib and replay, adapted to new files);
- integrate-r1, both round-1 reviews (correctness, publish), review-security-r0, fix-contract-r2 and fix-movement-r2.

RESULT:
- **Gate: MIRROR GATE PASSED on every prefix, S1 to S18, and on the final state S19 (step 13b, the switch on).**
  - There is one gated state per write, so every contract step boundary is covered.
  - S0 and the four restore states R14-R17, which equal no prefix, also pass.
  - Every passing state: exit 0, 0 findings, schema-guard v4 b9bec3aff5c16421 unchanged.
  - Both controls behave: CTL-F1 reports F1, and CTL-L1 fails with L1.
- **Digest chain:** 155 / 2423447168 -> S18 159 / 1506002480 -> S19 159 / 1979041250. The one-write rollback lands on S18, and the full restore ends at 155 / 2423447168.
- **Round 1's HIGH is closed.** `Config.Gameplay.Fall.FootprintStuds` now exists, with its type. The row cross-check and a new type-against-table check both pass.
- **Calls:** 55 calls regenerated from today's chain (GEN OK), and they replay offline (REPLAY OK).
- **What is left:** four LOW issues, all outside this round's fixes. None blocks the apply.

SCRIPTS CREATED:
- None in Studio. Integrated from ROOT\new, to be created by the apply's W02-W05. Lines are as the mirror manifest counts them (split on LF):
  - ReplicatedStorage.Shared.KnockbackHold (ModuleScript, 126 lines, 4149 B): the held knockback (owner: combat)
  - ServerScriptService.Server.Services.FallService (ModuleScript, 333 lines, 12086 B): fall tracking, the crit probe and landing damage (owner: movement)
  - StarterPlayer.StarterPlayerScripts.Controllers.FeelFx (ModuleScript, 369 lines, 11766 B): client debris and crit sparks (owner: client)
  - ServerStorage.VoxelTest.GameplayHarness (ModuleScript, 1715 lines, 58480 B): C170, Studio only (owner: tests)

SCRIPTS MODIFIED:
- **In Studio:** none.
- **Under ROOT\new and ROOT\orig:** no file changed. Formatting fixes: none were needed, because StyLua 2.5.2 `--check` was already clean on all 18 new and 14 orig files.
- **Integrated replaces (orig -> new lines).** Each is a rewrite, written as one Source assignment:
  - Config 2613 -> 2817
  - StanceService 196 -> 208
  - CombatService 427 -> 529
  - AudioEvents 166 -> 180
  - AudioCombat 201 -> 214
  - Stance 560 -> 647
  - Interact 1177 -> 1251
  - SkyWars 291 -> 476
  - Main (Script) 246 -> 264
  - ClientMain (LocalScript) 183 -> 202
  - AudioHarness 469 -> 479
  - BotHarness 3140 -> 3164
  - TrainingHarness 4833 -> 4877
  - MetaHarness 4890 -> 4904
  - Bytes and djb2 are in prep-report.md FILES.
- **Since integrate round 1, only two files changed.** Each was compared with round 1's gate\S18 copy:
  - Config: 91,490 -> 91,610 B (fix-contract-r2: the FootprintStuds type field and row, 2 lines).
  - FallService: 11,652 -> 12,086 B (fix-movement-r2: the level ray before each side floor ray).
  - The other 16 are byte-identical to round 1.

FILES WRITTEN (offline, mine; no repo file, nothing under ROOT\new or ROOT\orig):
- ROOT\diffs\: W01-Config.diff ... W18-MetaHarness.diff, W1.diff (159,425 B) and summary.json.
- ROOT\gate\: the gate copies S0-S19, R14-R17, CTL-F1 and CTL-L1, each with its <state>-output.txt, plus gate\results.json, rebuilt from empty.
- ROOT\digest-chain.json.
- ROOT\integrate\:
  - rewritten: files.json, check-output.txt, diffs-output.txt, lint-output.txt (and lint\), gate-run.txt, chain-output.txt, transport.json and transport-output.txt;
  - new checkers and their outputs: crosscheck-r2.mjs with crosscheck-r2.json and crosscheck-r2-output.txt; typerows-r2.mjs with typerows-r2-output.txt;
  - chain-now-r2.json and chain-now-r2-S18.json, prep-head-r2.md and prep-tail-r2.md;
  - snapshots kept for comparison: r1-before-r2\ (round 1's chain, gates, files, transport, crosscheck, plan, calls and prep report) and r2-before-genfix\ (this round's calls before the gen.mjs fix).
- ROOT\apply\: calls (55 files), plan.json, plan.md, gen-output.txt, replay-output.txt and lint-output.txt; proof-r2\make-probe.mjs, probe-r2.luau and studio-probe-output.txt.
- ROOT\prep-report.md (55,585 B).
- Tool edits, none of them game code:
  - apply\gen.mjs:
    - review-publish-r1 #4: a stage part's raw size is now `partBytes`, so the CALLS table lists the file sizes. W05-p1 is 22,490 B, W05-p2 22,413 B and the total 217,720 B, which equals `cat calls/*.luau | wc -c`.
    - review-publish-r1 #5: the 13a plan text gains the reviewer's lock sentence, verbatim.
    - The calls after the change are byte-identical to the calls before it (`diff -rq`).
  - apply\report.mjs: it gains `--cross`, `--chainnow`, `--probe` and `--probe-when`, so it reports this round's files.

REMOTES:
- No remote is added or removed. remote-audit reads handlers 28, callers 55 and unresolved 1/1 in all 24 tree states, the same as S0.
- Two existing server->client remotes gain one optional trailing argument each, as contract 2.4-2.7 specify:
  - Combat_Knockback (RemoteEvent, server->client, payload: velocity: Vector3, hold: true?) fired by ServerScriptService.Server.Services.CombatService, handled by StarterPlayer.StarterPlayerScripts.Controllers.Interact
  - Combat_Hit (RemoteEvent, server->client, payload: victim: Model, kind: string, armoured: boolean, attacker: Model?, crit: true?) fired by ServerScriptService.Server.Services.AudioEvents, handled by StarterPlayer.StarterPlayerScripts.Controllers.AudioCombat and Controllers.FeelFx
- Unchanged:
  - Move_Stance (RemoteEvent, client->server, payload: stance: string) fired by StarterPlayer.StarterPlayerScripts.Controllers.Stance (now also on a double tap of W), handled by ServerScriptService.Server.Services.StanceService (the RateLimiter and the accepted set, unchanged)

INTERFACE CONTRACT:
- N/A (mode B).
- Cross-check against the contract (integrate\crosscheck-r2.mjs):
  - All 49 contract names probed are present in new\: round 1's 44, plus `local side = offset * rows.FootprintStuds`, the level-ray guard, the side down-ray, and Config's `FootprintStuds: number,` and `FootprintStuds = 0.8,`.
  - Every Gameplay row read through an alias or a direct path exists (12 aliases).
- integrate\typerows-r2.mjs:
  - Every Gameplay row type has exactly its table's keys: Gravity 2, Knockback 9, Crit 5, Fall 11, Sprint 4, Debris 14, Refill 1, and GameplayRows 10.
  - This is the row-level part of a strict check; luau-analyze is not on this machine.
- The contract is consistent with the code: 2.11's five rays and the level-ray rule match FallService.floorUnder (:122-146).
- Its one gap is the 13a lock sentence (ISSUES #3).

INSTANCES CREATED:
- None

ASSETS USED:
- None new. HitCrit reuses rbxassetid://9113500009, HitSword's existing id (contract 2.1 and 8). content-lint C3 reports 0 findings in every state.

SCHEMA MODULE: N/A. No saved data changes.
- schema-guard reads v4 b9bec3aff5c16421, with 0 findings and unchanged from the snapshot, in all 24 states.
- The schema file is src-mirror/ServerScriptService/Server/Services/StatsService.luau, as foreman.json names it.

FIXES APPLIED:
- N/A for game code: this task carries no fix list for me, and no formatting fix was needed.
- The two integrate-owned plan defects from review-publish-r1 (#4 and #5) are fixed in apply\gen.mjs; see FILES WRITTEN.
  - VERIFIED: plan.md section 8 lists W05-GameplayHarness-p1 at 22490 and p2 at 22413.
  - VERIFIED: gen-output.txt reads "55 calls, 217720 bytes; largest 22490 bytes (W05-GameplayHarness-p1.luau)".
  - VERIFIED: plan.md line 77 carries "must neither set nor clear DevPlayLock".

VERIFICATION:
- [x] orig = MIRROR byte for byte for all 14 replaced files (integrate\check.mjs: Buffer.compare, plus each manifest row).
  - The mirror manifest has 155 rows, 0 of them differing from their files, and the start is 155 / 2423447168.
  - The 4 new names are free in the mirror, and new files have no orig.
- [x] Owner table: all 18 contract files are present in ROOT\new, and there are no others. ArenaDecor is intentionally unchanged: C124 needs world data, not code (build-movement #1, fix-movement-r2).
- [x] Shape, for all 18 files: `--!strict` on line 1, LF only, no BOM, a final LF, and every Source under 200,000 characters (the largest is TrainingHarness at 159,187).
  - A final `return` in 17 of 18. Main has none, and neither has the live orig (#1).
- [x] StyLua and Selene. The binaries were resolved the way Foreman's lib/lint.mjs does: STYLUA_BIN and SELENE_BIN unset, no ~/.local/bin binary, so pipeline\vendor. They ran with games\voxelwars\stylua.toml and selene.toml.
  - StyLua 2.5.2 `--check`: clean on all 18 new and 14 orig files.
  - Selene 0.29.0 on new and on orig: 0 errors, 0 warnings, 0 parse errors.
  - Both live controls fired.
- [x] Diffs: GNU patch applied to orig\ (or to an empty file for a new module) gives new\ byte for byte for all 18 files. W1.diff is the 18 joined in write order, with 3,428 lines added and 67 removed.
- [x] Gate on every prefix and the final state: S1-S18 and S19 pass, as do S0 and R14-R17.
  - Each reads exit 0, MIRROR GATE PASSED, 0 findings and schema v4 b9bec3aff5c16421.
  - The controls behave as expected.
- [x] Digest chain:
  - Each gate copy's digest equals the chain's state, recomputed independently from each copy's files on disk, in 24 states.
  - chain-now.mjs on new\ and on gate\S18 writes files byte-identical to ROOT\digest-chain.json.
- [x] Remote cross-reference (R1): remote-audit reports 0 findings and the same 28 handlers / 55 callers in every state. No remote was added.
- [x] Purchase-finished handlers (R2): none touched. ProcessReceipt assignments added by Wave 1: 0.
- [x] exploit-lint E1-E5, content-lint C1-C3, Selene and StyLua: 0 findings in every state.
- [x] Transport: on the 14 replaces, the hunks replayed on orig give new; on the 4 creates, the parts joined give new. All of it is ASCII-transcoding safe, with no `]==]`.
- [x] Apply calls:
  - gen.mjs printed GEN OK against ROOT\digest-chain.json, which is byte-identical to the chain it recomputed from the files.
  - replay.mjs printed REPLAY OK for sequences A to G: the apply, 13a/13b, the one-write rollback, the full restore, 20 of 20 stops and 17 refusals.
  - Selene over the calls: 0 errors. Its 56 warnings are all `global_usage` of `shared`, by design, and the control fired.
  - The calls are ASCII only and LF only.
- [x] Studio read-only probe (this round, Edit), built from today's lib data with read-path functions byte-identical to today's lib:
  - the place is 155 / 2423447168 = S0;
  - the lock and preview are nil, and there are no AgentHelpers or ui/99 leftovers;
  - all 14 targets read their befores, and the 4 new names are absent.
- [x] Repo untouched: `git status --porcelain` is empty, and no file under ROOT\new or ROOT\orig is newer than the fix-round-2 reports.
- [ ] get_console_output clean
  Not run: no Studio write was made, and the probe returned its result directly.
- [ ] Luau strict type check
  This toolchain has no luau-analyze. typerows-r2 and crosscheck-r2 check 5 are the row-level checks I could run.

ISSUES:
#1 [LOW]: Main.server.luau still has no final `return` (review-publish-r1 #2, open)
Location: ROOT\new\ServerScriptService\Server\Main.server.luau:263, the "Server ready" print. The live orig has none either.
Expected: a final `return` (contract 0.8).   Actual: none. It is not a StyLua change, so I left it as written.
Impact: none at run time.
Fix: luau-scripter (Movement owner): append a blank line and `return`. This moves W13 and every digest from S13 on, so integrate reruns after it.

#2 [LOW]: The Tests-owner fixes are still not in new\GameplayHarness (review-correctness-r1 #3, review-publish-r1 #3)
Location: ROOT\new\ServerStorage\VoxelTest\GameplayHarness.luau:897 (fallJudge) and :1144 (SpawnSafe's pass, with no `rowsOn`)
Expected: the reviewers' replacement code.   Actual: the file is byte-identical to rounds 0 and 1 (58480 / 4127043203 / 1715).
Impact: false passes in Studio only. Nothing changes for players.
Fix: luau-scripter (Tests owner), with the reviewers' code. This moves W05 and every digest from S5 on.

#3 [LOW]: The contract lacks the 13a lock sentence, and older contract-text items are still open
Location: ROOT\contract.md section 4 (13a), 2.8, 2.10, 2.11 (the third reset), 2.14 and 2.16
Expected: the contract states what the plan states.   Actual:
- The plan's 13a text now has review-publish-r1 #5's sentence; contract section 4 does not.
- review-correctness-r1 #4 is open, and so are review-publish-r1 #6-#9: C124 as a write-order row, the C65 wording, the C59 cause, and C107/C109 in the reruns.
Impact: documentation and Studio checklists only. No publishable state and no call depends on them.
Fix: Game Master: assign them to the contract owner or waive them.

#4 [LOW]: Items fix round 2 left to the reviewer, plus the round-0 security LOWs
Location:
- Config.luau:756 and :753 (comment wording; fix-contract-r2 #2 and #5);
- FallService.luau:137 (fix-movement-r2 #1: a slow drop from a ledge's edge under-counts by at most 5);
- FallService.luau:245-259 (review-security-r0 #2: one fault aborts the whole tick), and review-security-r0 #1 and #3.
Expected: a reviewer's verdict on each.   Actual: none is changed.
Impact: none with the switch off. With it on, at most a fall-damage under-count and a lost tick, both testable in 13a.
Fix: luau-reviewer to judge. Any FallService change moves W03 and every digest from S3 on.

WAITING ON AIDEN:
- None. The publish (Alt+P) after step 13b and the preflight stay his, as planned. Every publishable state up to S18, with or without the preview attribute, behaves like v757.

TOTAL: 18 scripts (4 new ModuleScripts and 14 replaced).
- 22,737 lines after (22,755 as the manifest counts them) and 751,055 bytes, against 631,610 for the 14 orig files.
- 55 Studio calls, 217,720 bytes.
- Prepared offline: integrate wrote no game code, applied nothing and committed nothing.
READY FOR REVIEW
