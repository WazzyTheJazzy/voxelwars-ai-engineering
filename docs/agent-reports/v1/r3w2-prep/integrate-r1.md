=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 3 Waves 2 and 3 (offline prep, the Game Master's Workflow B), integrate round 1 (the rerun after fix round 1)
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704). NOT USED: offline task, no Studio call of any kind (the Game Master is applying Wave 1 there).
Report path: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w2\reports\integrate-r1.md (this report). The prep report is ROOT\prep-report.md.
Architecture: ROOT\design.md (the brief), the plan's "Wave 2" and "Wave 3" sections (C:\Users\aiden\.claude\plans\published-i-am-testing-rippling-moon.md), ROOT\contract.md (followed exactly), on top of r3w1\contract.md
Mode: B targeted fixes (OFFLINE PREP: the integrate rerun; nothing applied, nothing committed)
Task: Integrate the Waves 2+3 prep: diffs, gate on every prefix, digest chain from the Wave 1 final state, apply plan, rollback, prep report.

ROOT is C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w2. apply\report.mjs generates every table in ROOT\prep-report.md from the outputs.

What I read first:
- design.md in full;
- the plan's Workflow B, Wave 2, Wave 3 and Containment sections;
- contract.md sections 0-2.6 and 5-9;
- luau-notes.md (Luau through the MCP, mirror and gates, gotchas);
- r3w1\reports\integrate-r2.md and r3w1's apply plan;
- this prep's round-0 integrate report, the three round-0 reviews and fix-general-r1;
- every round-0 tool in ROOT\apply that I ran or changed: w2lib, base, check, diffs, chain, gate, gen (head and plan text), report, proof-bases, lint, lint-files and prep-tail.

RESULT:
- **Gate: MIRROR GATE PASSED on the base S0, on every prefix S1 to S12, and on both finals: F-Loop (FL: Loop on, Explosives off) and F-All (FA: both on).**
  - Each pass state reads exit 0 with 0 findings.
  - Each reads schema-guard v4 b9bec3aff5c16421, unchanged in every state.
  - Each copy's on-disk digest equals the chain.
  - CTL-F1 reports F1 and CTL-L1 fails with L1, as they must.
  - Result: GATES AS EXPECTED, 17 of 17.
- **BASE moved since round 0, but not in any file this prep owns.** Wave 1's fix-4 fold (r3w1\new, 18:37) changed two files:
  - ReplicatedStorage.Shared.KnockbackHold: 4149 -> 5396 B;
  - ServerStorage.VoxelTest.GameplayHarness: 68883 -> 70716 B (frozen here).
  So the Wave 1 final state W1F went from 159 / 2288338912 to **159 / 3731457446**. That now equals r3w1\digest-chain.json switchOn.post, and r3w1\gate\S19 row for row. ROOT\base\W1F was rebuilt from it.
- **Digest chain:** S0 159 / 3731457446 -> S12 161 / 2784292820 -> FL 161 / 2668954221 -> FA 161 / 2251553233.
  - Round 0's chain was S0 159 / 2288338912 -> S12 161 / 4075137422 -> FL 161 / 1989233927 -> FA 161 / 675080171. Every state moved only because S0 did.
  - The rollbacks go FA -> FL and FL -> S12.
  - The full restore U01-U12 walks S12 -> S0 strictly in reverse, and every state on the way is a gated prefix.
- **Calls:** 47 calls, 203,717 B. GEN OK and REPLAY OK, covering scenarios A-H:
  - 25 refusals that change nothing in F, and 23 more in H;
  - stops at all 15 states;
  - the lost shared table;
  - the digest-independent switch-offs EE and EL after a retune.
  Every write's live-before and after text is the same as round 0's. 18 calls are byte-identical to round 0's, and the other 29 are identical once round 0's 15 state digests are mapped to this round's.
- **Review fixes for the integrator's tools (review-publish-r0), applied this round:**
  - #2: gate.mjs takes `--base`, `--chain`, `--gate` and `--items`.
  - #3: the 10a / 10c run lists.
  Fix round 1's #1 (EE, EL and the ROLLBACK bullets) is carried unchanged.
- **Formatting fixes in ROOT\new: none.** StyLua 2.5.2 and Selene 0.29.0 are clean on all 12 new and 10 orig files.

SCRIPTS CREATED:
- None in Studio. Integrated from ROOT\new, to be created by the apply. Lines are as the manifest counts them:
  - ServerScriptService.Server.Services.ExplosionService (ModuleScript, 321 lines, 11,229 B): TNT prime, fuse and blast (explosives owner). `W03-ExplosionService.luau` creates it: Instance.new("ModuleScript"), Name, Source, then Parent ServerScriptService.Server.Services last.
  - ServerStorage.VoxelTest.LoopHarness (ModuleScript, 2019 lines, 69,551 B): C171, Studio only (tests owner). `W04-LoopHarness-p1..p4.luau` create it, with Parent ServerStorage.VoxelTest.

SCRIPTS MODIFIED:
- **In Studio:** none.
- **In ROOT\new and ROOT\orig:** no file changed. Their sha256 values at the end of this run equal those at its start and round 0's files.json.
- **Integrated replaces (orig -> new lines).** Each is one Source assignment, built from line hunks against the live Source:
  - Config 2817 -> 3034, built in Studio by contract 2.6's five anchors on the live Config;
  - Net 154 -> 162, comments only;
  - MetaHarness 4904 -> 4919;
  - CombatService 529 -> 582;
  - VoxelService 611 -> 638;
  - ShopService 261 -> 272;
  - BedWars 569 -> 855;
  - Theme 2557 -> 2580;
  - Rewards 1765 -> 1976;
  - Main (Script) 264 -> 279.
- **Integrator tools changed in ROOT\apply.** None of them is game code. Round 0's versions and outputs are kept in apply\r0-before-r1.
  - gate.mjs (review #2):
    - `--base` takes a folder holding src-mirror\ and the gate items, or a bare src-mirror whose other items come from `--items`, by default the repo's voxelwars folder;
    - `--chain` names the chain to gate against, and a non-default base without `--chain` is refused;
    - `--gate` names the copies' folder;
    - with no options it gates the default W1F chain, as before.
  - gen.mjs (review #3, plan text only):
    - 10a now names the reruns in reports\tests.md "Reruns for this wave" (BotHarness C08-C10, GameplayHarness C170, TrainingHarness C64 and C65), and says the attribute goes on only through P1L;
    - 10c names the Wave 3 reruns (BotHarness C08-C10; C170 Fall, SpawnSafe and KnockBot; TrainingHarness C65), with the attribute only through P1E;
    - the "Regenerate against the real base first" bullet now reads gen, then gate (`--base`, `--chain`, `--gate`, which must print GATES AS EXPECTED: 17 of 17), then replay and lint.sh.
    - The emitted calls are not changed by this.
  - proof-bases.mjs:
    - The tuned variant used to differ by fix 4's KnockbackHold, which is now in r3w1\new itself. It now differs by the Knockback rows plus a one-line edit to each of the frozen FallService and GameplayHarness.
    - New proofs: tuned-gate (gate on that bare src-mirror with its regenerated chain gives 17 of 17), gate-nochain (refused) and gate-wrongchain (fails at S0).
  - report.mjs: a "Since integrate round 0" bullet computed from apply\r0-before-r1, a review-fixes bullet, the regenerate path, and the proof intro.
  - prep-tail.md:
    - ISSUES #1 is rewritten (the new S0, the move since round 0, the gate step in the fix sequence);
    - a new ISSUES #6 lists the open review items other owners hold;
    - the ROLLBACK retune bullet gains the gate step;
    - the Files bullet and the TOTAL call bytes are updated.

REMOTES:
- No remote is added and no argument changes. Net's NAMES are identical, and its code without comments is identical.
- remote-audit reports 0 findings in every state:
  - handlers 28 -> 29 at S4: LoopHarness's Studio-only `Queue_Request` logger, a test root;
  - callers 55 -> 56 at S11: Rewards' Play again.
- Queue_Request (RemoteEvent, client->server, payload: action "Join", modeId: string):
  - fired by StarterPlayer.StarterPlayerScripts.Controllers.Rewards: new, once, back in the hub;
  - handled by ServerScriptService.Server.Services.QueueService, unchanged: rate gap, type, length, known mode, not in a match.
- Combat_Knockback (RemoteEvent, server->client, payload: velocity: Vector3, hold: true?):
  - fired by ServerScriptService.Server.Services.CombatService, now also through CombatService.Knockback for a blast;
  - handled by StarterPlayer.StarterPlayerScripts.Controllers.Interact.
  It is Wave 1's, unchanged.

INTERFACE CONTRACT:
- N/A (mode B). Cross-check against the contract (apply\crosscheck.mjs, CROSSCHECK OK; its control with two invented paths fails):
  - Config reads: 75 distinct reads of Loop / Explosives rows, 0 missing.
  - Contract names: 81 of 81 contract names are present in their files.
  - explosivesOn: contract 1.1's text is byte-identical in BedWars and ExplosionService.
  - Config.Gameplay is byte-identical in orig, new, W1F and the built Config, apart from Wave 1's switch line.
  - Modes has exactly one Explosives row, in BedWars.
  - Training, SkyWars, MatchService and MatchHud are untouched, and none of them reads the new rows.

INSTANCES CREATED:
- None. At run time two instances appear, each only while its feature runs: Rewards' Studio-only BindableFunction `_PlayAgainFired` and its PlayAgainButton.

ASSETS USED:
- None new. content-lint C3 reports 0 findings in every state.

SCHEMA MODULE: N/A. No saved data changes.
- schema-guard reads v4 b9bec3aff5c16421 with 0 findings in all 17 states.
- The schema file is src-mirror/ServerScriptService/Server/Services/StatsService.luau, as foreman.json names it.

FIXES APPLIED:
- #2 [LOW] (review-publish-r0) apply\gate.mjs: the `--base` / `--chain` / `--gate` (and `--items`) options, and the regenerate sequence in plan.md and ISSUES #1.
  - VERIFIED (proof-bases.mjs, PROOF OK):
    - `gate.mjs --base ROOT\base\proof\tuned\src-mirror --chain apply\out\proof\tuned\digest-chain.json --gate apply\out\proof\tuned-gate` exits 0 with GATES AS EXPECTED: 17 of 17. Its S0 is 159 / 2448053189, equal to that chain.
    - Without `--chain` it exits 1 with "needs --chain" and creates nothing.
    - With W1F's chain on the tuned base it ends "GATES NOT AS EXPECTED: S0".
    - The default run, with no options, gives 17 of 17.
- #3 [LOW] (review-publish-r0, the integrator's half) apply\gen.mjs: the reviewer's 10a and 10c texts, verbatim.
  - VERIFIED: plan.md 10a and 10c contain them, and prep-report.md APPLY PLAN 4 has them inline.
  - The tests owner's half (reports\tests.md:96-97) is open: ISSUES #6 in the prep report.
- No game-code fix and no formatting fix.

VERIFICATION:
- [x] orig = BASE byte for byte for all 10 replaced files.
  - Checked at the start (cmp), by check.mjs, and again at the end.
  - BASE is r3w1\new for Config, MetaHarness, CombatService and Main, and the mirror for the rest. The repo mirror still equals the frozen S0 (155 / 2423447168).
  - No BASE moved for an owned file. r3w1\new did not move during this run.
- [x] Owner table: all 12 files are in ROOT\new. None is extra, and no frozen file (FallService, GameplayHarness) is there.
  - Every orig and new sha256 equals contract 6.1's table.
  - LoopHarness and MetaHarness equal reports\tests.md's values.
- [x] Shape, for all 12: `--!strict` on line 1, LF only, no BOM, a final LF, and under 200,000 characters (the largest is MetaHarness at 158,458).
  - All 11 ModuleScripts end with a final return. Main is a Script and has none.
- [x] StyLua `--check` and Selene: clean on new\ and orig\, and both live controls fired.
- [x] Diffs: GNU patch on orig\ (or on an empty file) gives new\ byte for byte for all 12. W23.diff is 134,932 B, +3215 / -11, identical to round 0.
- [x] Gate:
  - S0, S1-S12, FL and FA each PASS with 0 findings, and each digest equals the chain;
  - the controls behave as expected;
  - ROOT\gate\results.json and each <state>-output.txt are written.
- [x] Digest chain: ROOT\digest-chain.json is CURRENT, the chain of today's base and files. gen recomputed it and found it byte-identical, and apply\digest-chain.json is the same file.
- [x] Apply calls:
  - GEN OK and REPLAY OK;
  - Selene: 0 errors, and its 46 warnings are all `global_usage` of `shared`, by design;
  - StyLua is clean on EE and EL, and both controls are live;
  - all 47 calls are ASCII, LF only, with a final LF; the largest is 22,513 B.
- [x] Regeneration proof: PROOF OK.
  - The tuned base: gen, replay, gate 17 of 17, and the default calls refuse there.
  - These are refused: a moved BASE, Wave 1's switch off, a doubled anchor, and a stale chain.
- [x] Purchase-finished handlers (R2): none touched. ProcessReceipt assignments added: 0. No Robux anywhere.
- [x] Repo untouched (`git status --porcelain` empty). Nothing was written under r3w1, ROOT\new or ROOT\orig.
- [ ] get_console_output clean
  Not run: offline task, no Studio call.
- [ ] Luau strict type check
  pipeline\vendor has no luau-analyze. Contract 6.2 judges Script Analysis in Studio after W12.

ISSUES:
#1 [LOW]: The default calls fit only a place byte-equal to W1F (S0 159 / 3731457446), so they must be regenerated, gated and replayed against the mirror dumped after Wave 1 goes live
Location: ROOT\apply\calls (all 47; EE and EL are digest-independent), ROOT\digest-chain.json
Expected: S0 is the place Studio holds at apply time.   Actual: S0 has already moved once, from 2288338912 in round 0, through fix 4's fold. FallService and GameplayHarness are still Wave 1's to change, and tKnockSweep may retune rows.
Impact: none on players. On a wrong place K00 and W01 refuse, and nothing is written.
Fix: Game Master: after Wave 1 is live and switched on, VWDUMP, then from ROOT\apply run these, and apply only from that folder:
  1. `node gen.mjs --base <that src-mirror> --out <new folder>`
  2. `node gate.mjs --base <that src-mirror or the voxelwars folder> --chain <new folder>\digest-chain.json --gate <new folder>\gate` (it must print 17 of 17)
  3. `node replay.mjs --out <new folder>`
  4. `sh lint.sh <new folder>`

#2 [LOW]: Contract 6.1 names no rebuild path for MetaHarness or Net if their BASE moves (carried from round 0)
Location: contract.md section 6.1
Expected: a named rebuild for every owned file with a BASE.   Actual: there is none for these two.
Impact: none today; gen refuses with BASE MOVED if it ever happens.
Fix: contract owner, only if needed.

#3 [LOW]: Builder issues carried, accepted or deferred by contract 11
Location: reports\build-*.md and tests.md
Expected / Actual: as each report says.
Impact: none on any prefix.
Fix: Game Master: next_planned for the deferred ones (contract 11.1 items 1, 3, 4 and 11).

#4 [LOW]: Explosives' switch exists only from F-Loop, as designed
Location: SE-explosives-on.luau, CE-explosives-rollback.luau
Expected / Actual: there is no "Explosives on, Loop off" state.
Impact: none.
Fix: none now.

#5 [INFO]: No offline Luau type check; the apply lib is proved by a one-to-one port in replay.mjs
Location: ROOT\new, apply\lib.luau
Expected / Actual: as contract 6.2 says.
Impact: a fault would show only in Studio, and each call refuses before it writes.
Fix: Game Master: after each write, read back the last 10 lines and run get_console_output. Judge Script Analysis once, after W12.

#6 [LOW]: Round-0 review items owned by other agents are still open, and their files are byte-identical to round 0
Location: ROOT\new\ServerStorage\VoxelTest\LoopHarness.luau (sha256 6aa7040388b70a01..., unchanged); reports\tests.md:96-97; ROOT\new\ServerScriptService\Server\Modes\BedWars.luau:139 (tierAt)
Expected: the publish lens's FIX ORDER puts its #4 before this integrate run.   Actual: fix round 1 delivered only #1. Still open:
  - review-publish-r0 #4: the C171 controls check only that the judge fails (tests owner);
  - the tests owner's half of #3: tests.md still uses a bare SetAttribute;
  - review-correctness-r0 #1 and #2: PlayAgain's inMatch / queued terms cannot fail, and an abandoned run leaves the logger connected (tests owner);
  - review-security-r0 #1: tierAt has no IsStudio guard of its own (BedWars owner, optional);
  - review-security-r0 #2: the pre-existing "End Stone" name (next_planned).
Impact: test-only or hardening. No prefix's off path changes and every gate passes. The publish lens will still find its #4 open.
Fix: tests owner: publish #4 (the four blocks and NO_ENTRY), correctness #1 and #2, and tests.md:96-97 naming P1L / P1E. That moves every digest from S4 on, so one more integrate run follows (chain, gate, gen, replay, proof, report). BedWars owner: security #1 at the next touch. Game Master: security #2 into next_planned.

WAITING ON AIDEN:
- None new. The publishes (Alt+P) after 10b (Wave 2) and 10d (Wave 3), and the preflight before each, stay his, as in Wave 1.

TOTAL: 12 scripts (2 new ModuleScripts and 10 replaced).
- 17,637 lines and 592,979 bytes after, against 14,431 lines and 478,359 bytes for the 10 orig files.
- 47 Studio calls, 203,717 bytes.
- 17 gated states, all as expected.
- Prepared offline: no game code written, nothing applied, nothing committed.
READY FOR REVIEW
