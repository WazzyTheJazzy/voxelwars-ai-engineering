=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 3 Wave 1, fix 4 fold (offline, Game Master's Workflow A3)
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704). NOT USED: no Studio call of any kind, reads included.
Report path: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w1\fix4\reports\integrate-fix4.md
Architecture: ROOT\design.md, ROOT\contract.md, ROOT\prep-report.md, the plan C:\Users\aiden\.claude\plans\published-i-am-testing-rippling-moon.md
Mode: B targeted fixes (OFFLINE fold: two Sources, contract text, the full chain with lib-3, gates, replays, the delta from S18' and its operator doc)
Task: Fold fix 4 (KnockbackHold landing rule, the Crit harness patch) into ROOT\new and regenerate everything that depends on it.

ROOT = C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w1; FIX = ROOT\fix4. Every tool ran with R3W1_BASE = ROOT\fix3\base-s0 (the frozen S0 voxelwars folder, = gate\S0), as round 3 did.

RESULT:
- Gate: 27 of 27 tree states PASS (exit 0, MIRROR GATE PASSED, 0 findings, schema v4 b9bec3aff5c16421): the 24 full-chain states S0-S19 and R14-R17, and the 3 delta states F0-F2. CTL-F1 reports F1 (exit 0, LOW) and CTL-L1 fails with L1 (exit 2, HIGH at FallService.luau:374), as planned.
- Replays: REPLAY OK (apply\replay-output.txt) and REPLAY DELTA OK (apply\delta4\replay-output.txt). Three tamper controls on delta4 each FAIL with their named reason (fix4\out\delta4-controls-output.txt).
- New chain (lib r3w1-apply-lib-3): S0 155 / 2423447168 -> S18 159 / 3258418676 -> S19 159 / 3731457446.
- Delta4 (lib r3w1-delta-lib-2): S18' 159 / 321746542 -> F1 159 / 3466315833 -> S18f4 159 / 3258418676 (= this chain's S18). gate\F0 = gate\D2 and gate\F2 = gate\S18, file for file.
- Round 3's outputs reproduce: the generalised gen-delta.mjs and replay-delta.mjs (profile fix3) give apply\delta's 12 calls, plan.md and replay output byte for byte.

SCRIPTS CREATED:
- None (no Studio write; no new module).

SCRIPTS MODIFIED (offline Sources in ROOT\new; nothing in Studio):
- ReplicatedStorage.Shared.KnockbackHold (ModuleScript, 4149 / 3156247324 / 126 -> 5396 / 1403995804 / 147) — fix 4's landing rule, copied byte for byte from FIX\new after checking ROOT\new = FIX\orig [copy of the reviewed file]
- ServerStorage.VoxelTest.GameplayHarness (ModuleScript, 68883 / 272551998 / 1972 -> 70716 / 2132954391 / 2019; 68,920 chars) — fix4-crit.md #1's four exact-text edits (band, type, critHit, hitText) applied as hunks on ROOT\new's fix-3 harness, never a copy of a patched new-r2 [surgical]
- Lines are counted as the manifest counts them (split on LF). Both: `--!strict` line 1, `return <Module>` last, LF only, no BOM, one final LF.

FILES WRITTEN (offline; no repo file):
- Snapshots taken first: FIX\pre-fold (ROOT\new, 18 files, each = gate\S18\src-mirror = gate\D2\src-mirror), FIX\before-fold (contract, chain, apply tools and outputs, gate results and outputs, a sha256 list of 4,765 gate-copy files, the frozen-folder hashes); kept in place: apply\calls-r3 (56 files, = round 3's apply\calls), apply\plan-r3.json/.md, apply\gen-, replay-, lint-output-r3.txt, ROOT\digest-chain-r3.json, gate\results-r3.json.
- ROOT\new: the two Sources above. ROOT\contract.md: 739 -> 761 lines (sha256 c6a928ad... -> 371bdb3b...), FIX\diffs\contract.diff.
- ROOT\digest-chain.json (fix 4's chain); apply\calls (56, lib-3), apply\plan.json/.md, apply\gen-, replay-, lint-output.txt; apply\delta4 (12 calls, plan.json/.md, gen-, replay-, lint-output.txt).
- ROOT\gate: S0-S19, R14-R17, CTL-F1, CTL-L1 rebuilt (results.json from empty), F0-F2 new (results-delta4.json). D0-D2 and results-delta.json untouched.
- FIX\apply-delta.md (the operator doc), FIX\diffs (KnockbackHold.diff, GameplayHarness.diff, root\W02/W05, tools\*), FIX\out (every output named below), FIX\tools (below).
- Tools: apply\gen.mjs (VERSION lib-3; plan.md's pointer to delta4, with the moved writes computed from digest-chain-r3.json), apply\lib.luau (its two VERSION lines only), apply\gen-delta.mjs and replay-delta.mjs (profiles; fix3 is the default and reproduces round 3), new apply\delta-profiles.mjs. New in FIX\tools: apply_edits.py, contract_fix4.py, lint-fold.sh, fold-diffs.sh, crit-timing.mjs, crosscheck-fix4.mjs, gate-delta4.mjs (a copy of integrate\gate-delta.mjs with its folders as arguments; it refuses prefix D), delta4-controls.mjs, make-apply-delta4.mjs, hygiene.mjs, stat.mjs.
- Not touched: ROOT\new-r2, ROOT\orig, apply\delta, apply\calls-r2, gate\D0-D2, fix3\ (incl. fix3\apply-delta.md and make-apply-delta.mjs), FIX\new, FIX\orig, fix4\KH-apply.luau, ROOT\diffs, ROOT\integrate, ROOT\prep-report.md (see ISSUES #2). sha256 -c on 1,487 frozen files: OK.

REMOTES:
- None added, removed or changed. remote-audit reads 0 findings in all 27 tree states.

INTERFACE CONTRACT:
- N/A (mode B). Contract text changed (text only): 2.2 landing rule (fix4-kh / both fix-4 reviews), 2.15 Crit bullet (fix4-crit #1), 2.15 Immunity line (critic-fix3 #4, verbatim), 2.15 Fall and SpawnSafe bullets and the Fall control row (critic-fix3 #5, verbatim), new section 11 "Fix 4 changes".
- crosscheck-fix4 (fix4\out\crosscheck-fix4-output.txt): CROSSCHECK FIX4 OK, 36 checks. Contract vs code: LANDING_RISE_STUDS 0.5 and the three landing tests; CRIT_LIFT_STUDS 8, CRIT_HIT_DELAY 0.15, CRIT_GRACE_DEADLINE = SpawnGraceSeconds 2 + GRACE_WAIT_SLACK 1, the swing deadline 0.6 + sqrt(16 / 115) = 0.973 s, CRIT_HIT_DEADLINE gone, Hit's lifted/graceLeft/air, the evidence text; crosscheck-fix3's 2.15/2.11/12b checks (the Immunity one rewritten for critic #4's sentence); the Fall drops 7 (20) and 25; SpawnSafe's rows.

INSTANCES CREATED:
- None

ASSETS USED:
- None

SCHEMA MODULE: N/A (no saved data). schema-guard reads v4 b9bec3aff5c16421 with 0 findings in all 27 states.

FIXES APPLIED:
- Step 1 Snapshot: FIX\pre-fold = ROOT\new byte for byte, 18 of 18 files = gate\S18\src-mirror and = gate\D2\src-mirror (cmp). chain-now on FIX\pre-fold and on gate\D2\src-mirror: IDENTICAL to digest-chain-r3.json. — VERIFIED: fix4\out\chain-pre-fold.json, chain-gateD2.json
- Step 2 KnockbackHold: ROOT\new's file = FIX\orig (4149 / 3156247324 / 126, cmp), then FIX\new copied over: 5396 / 1403995804 / 147, sha256 cba03560... — VERIFIED: stat.mjs and cmp
- Step 3 GameplayHarness: apply_edits.py (python -I, newline="\n") applied band, type, critHit, hitText; each old text occurred exactly once (the tool refuses otherwise and writes nothing). Result 70716 / 2132954391 / 2019. — VERIFIED:
  - StyLua 2.5.2 --check: new 18/18 clean, pre-fold 18/18 clean, control reported. Selene 0.29.0: new and pre-fold 0 errors, 0 warnings; control 1 error, 1 warning (fix4\out\lint-fold-output.txt).
  - FIX\diffs\GameplayHarness.diff (5 hunks) and KnockbackHold.diff (3 hunks) against FIX\pre-fold; GNU patch 2.7.6 on a copy of each pre-fold file gives ROOT\new's byte for byte; the same for root\W02/W05 from /dev/null (fix4\out\fold-diffs-output.txt).
  - My read of the crit patch (its first review): every name it uses is defined above it (GAMEPLAY, GRACE_WAIT_SLACK, waitFor, waitFrames, PLAYER_SETTLE_SECONDS, CRIT_LIFT_STUDS); FallService.Debug returns tracked/graceLeft when untracked and peakY/feetY/vy/airSeconds when tracked, so airText cannot format a nil; only critHit builds a Hit; no yield between Falling, airText and Attack; the new module-scope line is arithmetic on existing Config rows. One LOW below (ISSUES #4).
  - Timing (fix4\out\crit-timing-output.txt, computed from the code): the lifted swing waits at most 0.97 s after the lift (was 0.30; measured after=0.32), plus a grace wait of at most 3 s (+ a 0.05 poll) that is 0 when the grace is spent. The Crit mark (tests owner's estimate about 12 s) grows by at most 1.35 s, or 7.45 s if both grace waits run to their deadline. Its worst case with every wait at its deadline goes 54.03 -> 61.48 s. Its Duels match lives at most 33.48 s (was 26.03) of Duels.Duration 180 s. The nine C170 marks one after another: 237-257 s estimated, at most 264.45 s with fix 4.
- Step 4 Contract: contract_fix4.py (each old text exactly once): 2.2 landing bullet; 2.15 Immunity (critic #4), Crit, Fall, SpawnSafe bullets, Fall control row (critic #5); section 11. — VERIFIED: crosscheck-fix4 OK
- Step 5 Regenerate:
  - Chain: integrate\chain.mjs -> ROOT\digest-chain.json; chain-now on new\, gate\S18\src-mirror and gate\F2\src-mirror: IDENTICAL. RESTORE ENDS AT 155 / 2423447168.
  - Full calls: gen.mjs -> GEN OK, 56 calls, 233,997 B, largest W05-GameplayHarness-p3 22,462 B; libs 20,632 / 15,598 B. replay.mjs -> REPLAY OK (A-G, 20 of 20 stops, F1-F17). apply\lint.sh: 0 errors, 57 warnings, all global_usage of `shared`; control fails.
  - Gates: integrate\gate.mjs, all 26 copies; results above (fix4\out\gate-run.txt).
  - Delta4: gen-delta.mjs --profile fix4 (from gate\D2\src-mirror, chain digest-chain.json, from-chain digest-chain-r3.json) -> GEN DELTA OK, 12 calls, 45,631 B: 00-dlib-1 16,609, 00-dlib-2 15,620, K18p, KF1, K18f4 claims, D01-KnockbackHold 3,002 B (5 hunks), D02-GameplayHarness 4,002 B (13 hunks), DU01-GameplayHarness 2,137 B (13), DU02-KnockbackHold 1,725 B (5), X1, X2, X3. Size rule 22,462 B (lib-3's largest call), lib rule 20,632 B. Lint: 0 errors, 13 warnings, all `shared`.
  - REPLAY DELTA OK: A apply (S18' -> S18f4, all 18 targets = new\; lib-3 L.state(18) ALL OK; at the start round 3's lib-2 L.state(18) and round 3's delta lib L.state(2) ALL OK), B undo (back to S18', both hand-overs hold again), C 4 of 4 stops, D1-D20 refusals (D18-D20: the stale round-3 delta lib and every one of its 10 calls refuse against ours), E reload/adopt, F every line a generated form.
  - Tamper controls: (1) a hunk hash off by one in D02 -> REPLAY DELTA FAILED ("build: new text at 104"); (2) an extra Luau line in D01 -> "unmodelled line: workspace.Gravity = 0"; (3) an extra edit in 00-dlib-1 -> "00-dlib-1 is not edited lib.luau part 1". CONTROLS OK.
  - Reproduction of round 3: gen-delta --profile fix3 (to FIX\pre-fold, chain digest-chain-r3.json, full plan plan-r3.json, lib-src the round-3 lib.luau) gives apply\delta's 12 calls and plan.md byte for byte, plan.json equal apart from path/profile fields; replay-delta --profile fix3 on apply\delta and on the reproduction prints round 3's replay-output.txt byte for byte (fix4\out\repro3).
  - Gates for delta4: gate-delta4.mjs -> F0 S18' 159 / 321746542, F1 159 / 3466315833, F2 S18f4 159 / 3258418676, all PASS; each digest = the plan's.
  - Operator doc: make-apply-delta4.mjs -> FIX\apply-delta.md (78 lines, ASCII, LF). Section 0: S18' after 12b, no lock (isle lock included), preview nil, the stale r3w1-delta-lib-1 replaced, KH-apply.luau SUPERSEDED and never run (if it ran anyway after round 3's delta the place reads F1 159 / 3466315833, recomputed, and the doc gives the KF1 route; before it, 159 / 2197573979, no chain: stop). Section 1: delta lib, K18p, D01, D02, X1, optional mirror proof, lib-3, K18, P1, the 13a window (with fix 4's Crit evidence and timing), S13, X1, and the fail path. Section 2: every stop, back to S18', on to S0 (round 3's calls-r3 restore or this chain's), round 3's delta undo to S18r2, 13a/13b, the critic-fix3 #1 held-isle-lock row and the after-12b row. Section 3: gates per state. Every number read from the plans, chains, gate results, the isle files and crit-timing.mjs.
- Step 6: this report.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
  - Offline writes only: stat.mjs read-back of both Sources (bytes / djb2 / lines above), first line `--!strict`, last `return KnockbackHold` / `return GameplayHarness`; gen.mjs's fmtCheck passed all 18.
- [x] Remote cross-reference: no remote touched; remote-audit 0 findings in every state (R1)
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments added: 0
- [x] Every handler: none added or changed (E5, R3)
- [x] DataStore: none touched (E4); SCHEMA_VERSION = N/A (schema v4 unchanged)
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2)
  - Config untouched (W01 and S1 keep their digests). New tunables: LANDING_RISE_STUDS (named, commented, as filed) and CRIT_GRACE_DEADLINE (derived from Config rows); the free-fall formula's 2 as dropFrom uses it. exploit-lint and content-lint clean in all 27 states.
- [x] Switch rule: with Config.Gameplay.Enabled false and the preview nil, KnockbackHold.Apply is reached only on the switched-on knockback path and GameplayHarness.Init returns at once; every gated state is publish-safe as before.
- [ ] Instances proved with search_game_tree / inspect_instance
  Not run: no Studio call allowed. REPLAY DELTA OK proves the hand-over on a model of the place.
- [ ] get_console_output clean
  Not run: no Studio call allowed.
- [ ] Luau strict type check
  No luau-analyze on this machine; Selene and StyLua ran. Studio's Script Analysis on the apply is the check.
- [x] Text files written this run: 533 checked, all LF only, no BOM, one final LF (fix4\out\hygiene-output.txt; Foreman's own gate reports skipped). The repo was never written: during this run the Game Master committed f7c87acb (fix round 3 applied, isles rebuilt; HEAD was c1e42d54 at the start), and the working tree is clean.

ISSUES:
#1 [LOW]: fix3\apply-delta.md now points partly at fix 4's files
Location: ROOT\fix3\apply-delta.md section 1 rows 13-18, section 2's lib-2 rows and section 3's gate\S18 / gate\S19 rows; its step 6 note "equal new\".
Expected: a reader of that file after this fold finds round 3's calls and gates.   Actual: apply\calls is lib-3 now (round 3's lib-2 calls are apply\calls-r3, byte for byte), gate\S18/S19 hold fix 4's states, and new\ holds fix 4's two Sources. Its steps 1-12 used only apply\delta, fix3\world and the repo art lib, all unchanged, and the Game Master has finished them (commit f7c87acb).
Impact: none to players. A lib-2 call run from apply\calls by mistake refuses (lib-3's K18 needs 159 / 3258418676), so nothing is written. gate\D2 still holds round 3's S18'.
Fix: Game Master — use FIX\apply-delta.md from here on (its section 0 says the same).

#2 [LOW]: Integrate products outside this task's ownership are still round 3's
Location: ROOT\diffs (W02, W05, W1.diff, summary.json), ROOT\integrate (files.json, check/transport/crosscheck outputs), ROOT\prep-report.md (no FIX4 section).
Expected / Actual: this task owns ROOT\new (two files), contract.md, apply, gate and FIX only, so those were not rewritten. Their fix-4 equivalents are FIX\diffs\root\W02/W05 (GNU-patch proved), fix4\out\crosscheck-fix4-output.txt, the chain-now proofs and this report.
Impact: documentation only; integrate\crosscheck-r2.mjs reads ROOT\diffs and would report W02/W05 stale.
Fix: Game Master or the next integrate — run integrate\diffs.mjs, check.mjs and transport.mjs (R3W1_BASE = fix3\base-s0), then add a FIX4 section to prep-report.md, if the prep report is to stay the single record.

#3 [LOW]: The synchronous Crit call's theoretical worst case passes about 60 s
Location: GameplayHarness MARKS.Crit through critHit; fix3-tests.md's command sequence (`H("t170Mark", {mark = "Crit"})`).
Expected / Actual: computed worst case 61.48 s (was 54.03 s), but only when every unchanged setup wait (lobby, start, damage-open) also runs to its deadline; a 60 s wait once hit the MCP's request timeout (computer-player-bots.md:49). The realistic run is about 12 s plus at most 1.35 s, 7.45 s more at most if both grace waits run out.
Impact: none to players; a timed-out call still stores the mark's result.
Fix: Game Master — as fix3-tests.md already says, rerun with `background = true` and poll `check C170` on a timeout (FIX\apply-delta.md's 13a row repeats it).

#4 [LOW]: CRIT_GRACE_DEADLINE sits in the Crit section, not with the harness constants at the top
Location: ServerStorage.VoxelTest.GameplayHarness, the first statement of its Crit section (mirror: ServerStorage/VoxelTest/GameplayHarness.luau:878).
Expected: contract 2.15 puts harness constants at the top (IMMUNITY_SWING_AFTER = Config.HitInvulnerability is there).   Actual: it is derived from GAMEPLAY, which is declared after the constant block, the same expression awaitGraceEnd uses inline.
Impact: none at run time; style only. Moving it would move W05 and every digest from S5 again.
Fix: Tests owner, at the next GameplayHarness write: `local CRIT_GRACE_DEADLINE = Config.Gameplay.Fall.SpawnGraceSeconds + GRACE_WAIT_SLACK` beside GRACE_WAIT_SLACK.

#5 [LOW]: Carried, unchanged
- review-fix4-publish-r0 #3: LANDING_RISE_STUDS becomes a Knockback row at the next Config change.
- fix4-kh #2: SprintHit's predicted top is about 0.5 studs under the band's 19 (tKnockSweep's SprintBonus lever in 13a).
- fix4-kh #3 and physics review "not confirmed" 2-5: throws now run the flight (about 9 studs), so checks that swing twice at an unplaced bot, wall presses and shoves are 13a readings.
- critic-fix3 #2, #3 (world owner), #6 and #8 (next FallService / Main write), #10 (the plan's C170 table): open as filed.

WAITING ON AIDEN:
- None. The publish (Alt+P) after 13b and the preflight stay his, as planned.

TOTAL: 0 scripts written to Studio; 2 Sources folded (KnockbackHold 147 lines, GameplayHarness 2019 lines). 56 full-chain calls (233,997 B, lib-3) and 12 delta calls (45,631 B, delta-lib-2). 27 tree states gated and passed, 2 controls as planned, both replays OK, 3 tamper controls failing as planned.
READY FOR REVIEW
