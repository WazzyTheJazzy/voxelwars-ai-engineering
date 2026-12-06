=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 3 Waves 2 and 3 (offline prep, the Game Master's Workflow B), integrate round 0
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704). NOT USED: offline task, no Studio call of any kind (the Game Master is applying Wave 1 there).
Report path: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w2\reports\integrate-r0.md (this agent report); the prep report is ROOT\prep-report.md
Architecture: ROOT\design.md (the brief), the plan's "Wave 2" and "Wave 3" sections (C:\Users\aiden\.claude\plans\published-i-am-testing-rippling-moon.md), ROOT\contract.md (followed exactly), on top of r3w1\contract.md
Mode: B targeted fixes (OFFLINE PREP: the integrate step; nothing applied, nothing committed)
Task: Integrate the Waves 2+3 prep: diffs, gate on every prefix, digest chain from the Wave 1 final state, apply plan, rollback, prep report.

ROOT is C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w2. Every table is in ROOT\prep-report.md, which apply\report.mjs generates from the outputs.

What I read first: design.md and contract.md in full; the plan's Workflow B, Wave 2, Wave 3 and Containment sections; r3w1\contract.md's rules; luau-notes.md (Luau through the MCP, mirror and gates, gotchas); r3w1\reports\integrate-r2.md and r3w1\apply\plan.md; and Wave 1's gen.mjs, chainlib.mjs, lib.luau, replay.mjs, lint.sh, plus integrate\lib.mjs, gate.mjs and chain.mjs. I also skimmed the six Wave 2 builder reports for their open issues.

RESULT:
- **Gate: MIRROR GATE PASSED on every prefix, S1 to S12, on the base S0, and on both finals: F-Loop (FL, Loop on, Explosives off) and F-All (FA, both on).**
  - Every pass state reads exit 0 with 0 findings, schema-guard v4 b9bec3aff5c16421 unchanged, and an on-disk digest equal to the chain.
  - Both controls behave as they must: CTL-F1 reports F1, and CTL-L1 fails with L1.
- **Base:** the Wave 1 final state is the mirror (frozen as ROOT\base\S0, 155 / 2423447168) with r3w1\new overlaid and Config.Gameplay.Enabled = true, built as ROOT\base\W1F.
  - It reads 159 / 2288338912, the same as Wave 1's own switchOn.post.
  - It differs from r3w1\gate\S19 in 0 rows.
- **Digest chain:** 159 / 2288338912 -> S12 161 / 4075137422 -> FL 161 / 1989233927 -> FA 161 / 675080171.
  - The rollbacks go FA -> FL and FL -> S12.
  - The full restore U01-U12 walks S12 -> S0 strictly in reverse, so every state on the way is a gated prefix.
- **Calls:** 45 calls, GEN OK, REPLAY OK. The replay covers the apply, 10a-10d, both rollbacks, the restore, stops at all 15 states, 25 refusals that change nothing, and a lost shared table.
- **gen.mjs takes the base mirror (`--base`).** Proved on base variants: a tuned Wave 1 with fix 4's KnockbackHold regenerates and replays OK. A moved BASE, Wave 1's switch off, a doubled anchor and a stale chain are each refused before any call is written.
- **Formatting fixes in ROOT\new: none.** StyLua 2.5.2 and Selene 0.29.0 were already clean on all 12 new and 10 orig files.

SCRIPTS CREATED:
- None in Studio. Integrated from ROOT\new, to be created by the apply's W03 and W04. Line counts are as the mirror manifest counts them (split on LF):
  - ServerScriptService.Server.Services.ExplosionService (ModuleScript, 321 lines, 11,229 B): TNT prime, fuse and blast (explosives owner). Created by `W03-ExplosionService.luau`: Instance.new("ModuleScript"), Name, Source, then Parent ServerScriptService.Server.Services.
  - ServerStorage.VoxelTest.LoopHarness (ModuleScript, 2019 lines, 69,551 B): C171, Studio only (tests owner). Created by `W04-LoopHarness-p1..p4.luau`, with Parent ServerStorage.VoxelTest.

SCRIPTS MODIFIED:
- **In Studio:** none.
- **Under ROOT\new and ROOT\orig:** no file changed.
- **Integrated replaces (orig -> new lines).** Each is one Source assignment built from line hunks against the live Source:
  - Config 2817 -> 3034. In Studio it is built by contract 2.6's five anchors on the live Config, so Wave 1's switch and any tuned row are kept.
  - Net 154 -> 162 (comments only: the code without comments and NAMES are identical)
  - MetaHarness 4904 -> 4919
  - CombatService 529 -> 582
  - VoxelService 611 -> 638
  - ShopService 261 -> 272
  - BedWars 569 -> 855
  - Theme 2557 -> 2580
  - Rewards 1765 -> 1976
  - Main (Script) 264 -> 279
- **Owner-table check:** all 12 owner-table files are in ROOT\new and nothing else is. The frozen FallService and GameplayHarness are absent. orig = BASE byte for byte for all 10 replaced files, re-read at the start and again at the end of this run. Every orig and new sha256 equals contract 6.1's table, and LoopHarness and MetaHarness equal reports\tests.md's.

FILES WRITTEN (offline, all under ROOT; no repo file, nothing in r3w1, ROOT\new or ROOT\orig):
- ROOT\base\: S0 (the frozen repo voxelwars gate items), W1F (the Wave 1 final state), proof\ (the tuned, moved, w1off and anchor variants), base.json.
- ROOT\diffs\: W01-Config.diff ... W12-Main.diff, W23.diff (134,932 B, +3215 / -11) and summary.json. GNU patch on orig\ (or an empty file) gives new\ byte for byte for all 12.
- ROOT\gate\: the copies S0-S12, FL, FA, CTL-F1 and CTL-L1, each with its <state>-output.txt, plus results.json.
- ROOT\digest-chain.json.
- ROOT\apply\:
  - tools, adapted from r3w1 (originals in apply\r3w1-copies): w2lib.mjs, base.mjs, check.mjs, lint-files.sh, diffs.mjs, chainlib.mjs, chain.mjs, gate.mjs, gen.mjs, lib.luau, replay.mjs, lint.sh, crosscheck.mjs, proof-bases.mjs, report.mjs and prep-tail.md;
  - calls\ (45 files), plan.json, plan.md, digest-chain.json, and out\ (every tool's output).
- ROOT\prep-report.md.

REMOTES:
- No remote is added and no argument changes: Net's NAMES are identical.
- remote-audit reports 0 findings in every state:
  - handlers 28 -> 29 at S4: LoopHarness's Studio-only `Queue_Request` logger, a test root;
  - callers 55 -> 56 at S11: the new client caller below.
- Queue_Request (RemoteEvent, client->server, payload: action "Join", modeId: string) is fired by StarterPlayer.StarterPlayerScripts.Controllers.Rewards (new: Play again, once, back in the hub) and handled by ServerScriptService.Server.Services.QueueService, unchanged: it checks the rate gap, the type, the length, a known mode and not in a match.
- Combat_Knockback (RemoteEvent, server->client, payload: velocity: Vector3, hold: true?) is fired by ServerScriptService.Server.Services.CombatService (now also through CombatService.Knockback for a blast) and handled by StarterPlayer.StarterPlayerScripts.Controllers.Interact. It is Wave 1's, unchanged.

INTERFACE CONTRACT:
- N/A (mode B). Cross-check against the contract (apply\crosscheck.mjs):
  - Config paths: 75 distinct reads of Loop / Explosives rows, direct or through LOOP, EXPLOSIVES and lowercase aliases. All 75 exist in the tables, and the control with two invented paths fails.
  - Contract names: 81 of 81 contract-section-3 and section-8 names are in their files.
  - explosivesOn: contract 1.1's text is byte-identical in BedWars and ExplosionService.
  - Config.Gameplay is byte-identical in orig, new, W1F and the built Config, Wave 1's switch line aside.
  - Modes has exactly one Explosives row, in BedWars.
  - Training, SkyWars, MatchService and MatchHud are untouched and read no new row.

INSTANCES CREATED:
- None. Run time adds two instances, each only while its feature runs: Rewards' Studio-only BindableFunction `_PlayAgainFired` and its PlayAgainButton.

ASSETS USED:
- None new. content-lint C3 reports 0 findings in every state.

SCHEMA MODULE: N/A. No saved data changes.
- schema-guard reads v4 b9bec3aff5c16421, with 0 findings, in all 17 states.
- The schema file is src-mirror/ServerScriptService/Server/Services/StatsService.luau, as foreman.json names it.

FIXES APPLIED:
- N/A. No game code or formatting change was needed.

VERIFICATION:
- [x] orig = BASE byte for byte for all 10 replaced files, re-read now and again at the end; no BASE moved.
  - BASE is r3w1\new for Config, MetaHarness, CombatService and Main, and the mirror for the rest.
  - The repo mirror equals the frozen S0.
- [x] Owner table: all 12 files are in ROOT\new, with none extra and no frozen file.
- [x] Shape: `--!strict` on line 1, LF only, no BOM, a final LF, under 200,000 characters (the largest is MetaHarness at 158,458), and a final return in all 11 ModuleScripts.
- [x] StyLua `--check` and Selene: clean on new\ and orig\, and both live controls fired.
- [x] Diffs proved by GNU patch for all 12.
- [x] Gate on S0, every prefix S1-S12, F-Loop and F-All: each PASS with 0 findings, and each copy's on-disk digest equals the chain. Controls as expected.
- [x] Digest chain: ROOT\digest-chain.json is the chain of today's base and files, byte for byte; gen recomputed it and found it identical.
- [x] Apply calls:
  - GEN OK and REPLAY OK.
  - Selene over the calls: 0 errors, with 46 warnings, all `global_usage` of `shared` (by design), and the control fired.
  - The calls are ASCII and LF only, and the largest is 22,513 B.
- [x] Regeneration against another base (proof-bases.mjs): PROOF OK.
- [x] Purchase-finished handlers (R2): none touched. ProcessReceipt assignments added: 0. No Robux anywhere.
- [x] Repo untouched (`git status --porcelain` empty). r3w1, ROOT\new and ROOT\orig were not written. The one newer r3w1 file is Wave 1's own review report.
- [ ] get_console_output clean
  Not run: offline task, no Studio call.
- [ ] Luau strict type check
  pipeline\vendor has no luau-analyze. The crosscheck is the row-level check I could run, and contract 6.2 judges strict analysis in Studio after W12.

ISSUES:
#1 [LOW]: The default calls fit only a place byte-equal to W1F, so they must be regenerated against the mirror dumped after Wave 1 goes live
Location: ROOT\apply\calls (all 45), ROOT\digest-chain.json, S0 159 / 2288338912
Expected: S0 is the place Studio holds at apply time.   Actual: Wave 1's fix round 4 changes KnockbackHold (5396 B) and GameplayHarness, and tKnockSweep may retune rows, so the live S0 will differ.
Impact: none on players. On a wrong place K00 and W01 refuse, and nothing is written (replay Z on the tuned variant).
Fix: Game Master: after Wave 1 is live and switched on, VWDUMP, then run `node apply\gen.mjs --base <that src-mirror> --out <new folder>`, then `node apply\replay.mjs --out <new folder>`. Apply only from that folder.

#2 [LOW]: Contract 6.1 names no rebuild path for MetaHarness or Net if their BASE moves
Location: contract.md section 6.1
Expected: a named rebuild for every owned file with a BASE.   Actual: only Config, CombatService, BedWars, ShopService, Theme, Rewards, VoxelService and Main have one.
Impact: none today; gen refuses with BASE MOVED if it ever happens.
Fix: contract owner, only if needed: name the tests owner's two anchored insertions and the Net comment hunks.

#3 [LOW]: Builder issues carried, all accepted or deferred by contract 11 (MatchHud's "Next:" label, the 3 s button, harness interleave, aDamageCheck, the shop Blurb, the duplicated melee default)
Location: reports\build-*.md and tests.md
Expected / Actual: as each report says. The cross-file pieces they depend on (the NoKnockback guard, the TNT row and bot refusal, explosivesOn) are confirmed present.
Impact: none on any prefix.
Fix: Game Master: next_planned for the deferred ones (contract 11.1, items 1, 3, 4 and 11).

#4 [LOW]: Explosives' switch exists only from F-Loop
Location: apply\calls\SE-explosives-on.luau, CE-explosives-rollback.luau
Expected: Wave 2 first, then Wave 3 (design.md).   Actual: as designed. There is no "Explosives on, Loop off" state: SE refuses at S12, and CL refuses at FA.
Impact: none on the plan.
Fix: none now. A new chain is needed only if Loop must be rolled back while TNT stays on.

#5 [INFO]: No offline Luau type check; the apply lib is proved by a one-to-one port
Location: ROOT\new, apply\lib.luau
Expected / Actual: as contract 6.2 says. Every call accepts only the generated line forms, and Selene parses every call.
Impact: a fault would show only in Studio, and each call refuses before writing.
Fix: Game Master: read back each write's last 10 lines and run `get_console_output`. Judge Script Analysis once after W12.

WAITING ON AIDEN:
- None new. The publishes (Alt+P) after 10b (Wave 2) and 10d (Wave 3), and the preflight before each, stay his, as in Wave 1.

TOTAL: 12 scripts (2 new ModuleScripts and 10 replaced).
- 17,637 lines and 592,979 bytes after, against 14,431 lines and 478,359 bytes for the 10 orig files.
- 45 Studio calls, 191,652 bytes.
- 17 gated states, all as expected.
- Prepared offline: integrate wrote no game code, applied nothing and committed nothing.
READY FOR REVIEW
