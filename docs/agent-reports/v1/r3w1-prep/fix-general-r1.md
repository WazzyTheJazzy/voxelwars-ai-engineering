=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 3 Wave 1 (offline prep, the Game Master's Workflow A), fix round 1, the cross-file issues (Integrate)
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704). Read only: one read-only execute_luau (Edit), below. Nothing was written.
Report path: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w1\reports\fix-general-r1.md
Architecture: r3w1\design.md, the plan's "Wave 1: the fight and the fall" (C:\Users\aiden\.claude\plans\published-i-am-testing-rippling-moon.md), r3w1\contract.md
Mode: B targeted fixes
Task: Fix review-publish-r0 #2 [MEDIUM]: no apply plan for the wave's creates, Script/LocalScript writes and destroys, and no integrate report.

Read first, in full: design.md, the plan's Workflow A and Wave 1 sections, luau-notes.md, contract.md (sections 0-9, including round 1's step 13a/13b), review-publish-r0.md #1-#8, ph2b-apply\lib.luau, gen.mjs, replay.mjs and chain.mjs, s12-apply\lib.luau (the create model), and integrate\lib.mjs, chain.mjs, transport.mjs, gate.mjs, tables.mjs, digest-chain.json and gate\results.json. I also read fix-contract-r1.md and fix-movement-r1.md, because those fixes landed in new\ while I worked.

ROOT below is C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w1.

SCRIPTS CREATED:
- None. This is offline tooling: no place script was written, and no file under ROOT\new or ROOT\orig was touched.

SCRIPTS MODIFIED:
- None

FILES WRITTEN (all new, all LF only, no BOM, final LF):
- ROOT\apply\lib.luau (832 lines): the guarded writer template, ph2b-apply\lib.luau with #2's changes. Sent as two chunks, 00-lib-1 and 00-lib-2. Changes:
  - TARGETS rows carry `class`; the 4 new modules have `create = true` and no before.
  - L.COUNTS and L.CHAIN are generated (COUNTS[0] = 155).
  - L.state checks class, and that a new module is absent before its create.
  - L.build and L.replace check class; L.replace refuses a create.
  - New: L.create, L.destroy, L.revert (undo, rollback and switch), L.setPreview (step 13a), L.check, L.name/L.where, L.adopt with no value.
  - L.release refuses while the preview attribute is set.
  - ph2b's ui/99 runner is gone (this wave has none).
- ROOT\apply\chainlib.mjs (123 lines) and chain-now.mjs (28): integrate\chain.mjs as a function of the new\ and orig\ folders.
- ROOT\apply\gen.mjs (551): emits the calls, plan.json and plan.md from a digest-chain.json, after proving that chain against the files.
- ROOT\apply\replay.mjs (645): the offline replay against a model of the place.
- ROOT\apply\lint.sh (25): Selene over the calls, with a control.
- ROOT\apply\report.mjs (162): writes ROOT\prep-report.md.
- ROOT\apply\calls\ (55 files), plan.json, plan.md, gen-output.txt, replay-output.txt, lint-output.txt: today's set.
- ROOT\apply\proof-r0\: round 0's set from the reviewed ROOT\digest-chain.json and gate\S18\src-mirror (digest-chain.json, plan.json, plan.md, calls\ (55), gen/replay/lint outputs).
- ROOT\apply\proof-now\: digest-chain.json (today's chain, from chain-now.mjs), chain-output.txt, probe-mini.luau and studio-probe-output.txt (the Studio read), tuned-output.txt (the --on test).
- ROOT\prep-report.md (38 KB): the integrate report, with STATUS, FILES, DIGEST CHAIN, GATES, LINT, REPLAY, STUDIO READ-ONLY PROBE and APPLY PLAN.

REMOTES:
- None. No remote is added or changed; the calls are Studio Edit chunks, never place code.

INTERFACE CONTRACT: - N/A (mode B). The writer uses contract names only:
- Config.Gameplay.PreviewAttribute, read from new\Config's own row, "GameplayPreview";
- the switch line SWITCH_OLD/SWITCH_NEW, from integrate\lib.mjs;
- the write order, ORDER from integrate\lib.mjs;
- ServerStorage.VoxelTest.DevPlayLock, the PH-2b lock spot.

INSTANCES CREATED:
- None

ASSETS USED:
- None

SCHEMA MODULE: N/A. No saved data changes.

FIXES APPLIED:
- #2 [MEDIUM] ROOT\apply + ROOT\prep-report.md: the apply writer, its generated calls, the offline replay, and the integrate report with an APPLY PLAN section. VERIFIED, with this evidence:
  - **The writer (lib.luau).** Every change the review asked for is in:
    - `class` on every TARGETS row and `create = true` on the 4 new ones;
    - L.COUNTS generated from writes[k].post.count, with COUNTS[0] = 155;
    - L.state checking `c == L.COUNTS[stage] and d == L.CHAIN[stage]`, absence before a create, and `inst.ClassName ~= t.class`;
    - the same class change in L.build and L.replace, and L.replace refusing `t.create`;
    - L.create as specified: spec name/pre/post checked against the lib's own chain; parts assembled and checked by bytes, djb2, lines and shape; the lock held; the pre state ok; the parent unique and the name free; Instance.new, Name, Source, Parent last; read-back, then L.state(k);
    - L.destroy as specified: the lock; the pre state; the target unique with class, bytes and djb2 equal to the reviewed after; Destroy; the post state.
  - **Where I went past the review's code:**
    - "Absent before its create" counts the children by name under a unique parent (L.hits == 0). `L.resolve(path) == nil` would also pass two modules of that name.
    - L.destroy also checks the spec against the lib's own TARGETS row, not only the spec's numbers.
    - L.revert carries the full restore's 14 Source writes (U01-U14), the one-write rollback (C01) and step 13b (S13, which clears the preview attribute in the same chunk). These are hunks from the live text, built by L.build(k, hunks, op).
  - **Calls, generated from the chain:**
    - The calls come from digest-chain.json, never typed. gen.mjs recomputes the whole chain from the mirror manifest, new\ and orig\ (chainlib), and refuses a chain file that disagrees.
    - Tested: today, against the official ROOT\digest-chain.json, gen stops with "CHAIN STALE ... writes[0]", because Config and FallService moved in round 1.
    - chainlib = integrate's chain.mjs: on round 0's files (gate\S18\src-mirror) chain-now writes a file byte-identical to ROOT\digest-chain.json ("IDENTICAL").
  - **Replay, both sets:** "REPLAY OK" for today's calls and for round 0's (the reviewed chain: S18 159/441666444, S19 159/1003426324). The replay:
    - (A) runs the apply, S0 -> S18. Every write's model digest equals the chain's, and every new\ file is rebuilt byte for byte (4 created, 14 replaced, including Main as a Script and ClientMain as a LocalScript).
    - (B) runs step 13a/13b: claim; preview on; release refused while it is on; preview off works with AgentHelpers in; preview on is refused while they are in; switch -> S19 with the attribute cleared.
    - (C) runs the one-write rollback, S19 -> S18.
    - (D) runs the full restore U01-U18, S18 -> S0. Every row equals the mirror manifest, and every orig\ Source equals the mirror file byte for byte.
    - (E) stops at each of S0..S19 and runs that stop's restore: 20 of 20 end at S0, unlocked.
    - (F) runs 17 refusals; each STOPPED and left the place unchanged.
    - (G) loads the lib again, then adopts the lock.
    - Every line of the 53 non-lib calls is one of the generated forms, and the lib is lib.luau with only its data filled.
  - **Selene 0.29.0** (games/voxelwars/selene.toml) over all 55 calls: 0 errors, 0 parse errors, and 56 warnings, all `global_usage` for `shared` (by design, as in PH-2b and s12). The control fails with undefined_variable.
  - **Sizes:** the largest call is 22,634 bytes (W05 part 2). The lib is 20,632 + 15,111 bytes in two chunks, each under the 25,137-byte largest chunk any earlier apply sent.
  - **Studio, read-only** (execute_luau, Edit; probe-mini.luau is 00-lib-1's data and 13 read-path functions, proven verbatim against the emitted chunk, with no write and no shared):
    - `place 155/2423447168 = S0 | S0 claim preconditions ALL OK`;
    - no DevPlayLock anywhere, AgentHelpers absent, GameplayPreview nil;
    - all 14 targets at their reviewed before, and all 4 new names "0 found".
  - **prep-report.md** has the APPLY PLAN with:
    - the claim (K00) and its preconditions;
    - W01-W18, each with its call files, op, live before, after, and pre -> post state;
    - the release (X1);
    - steps 13a (K18, P1, P0) and 13b (S13);
    - the one-write rollback (K19, C01);
    - the full restore U01-U18 with states;
    - a stop table for every S0..S19;
    - the lost-shared path (reload, then X3-adopt), and the 55-call index.

VERIFICATION:
- [ ] Every script read back after writing; line counts match; --!strict on line 1
  Not applicable: no Studio script was written. Every emitted call was re-read by replay.mjs and lint.sh. The lib is an Edit chunk, never a place Source, so it has no --!strict (as ph2b's). It ends in a return.
- [ ] Remote cross-reference (R1)
  Not applicable: no remote is touched.
- [ ] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: unchanged
  Not applicable: no purchase code.
- [ ] Every handler: RateLimiter, typeof, range, existence, state (E5, R3)
  Not applicable: no handler.
- [ ] Every DataStore write has a literal pcall( (E4); SCHEMA_VERSION = N/A
  Not applicable: no DataStore code.
- [x] No magic numbers: every count, digest, size and hash in the lib and calls is generated from the chain and the files; no loadstring (E3); no permission flag (E2)
- [x] Instances: Studio's live state proved read-only: 155/2423447168 = S0, every claim precondition ALL OK, the 4 new names absent
- [ ] get_console_output clean
  Not read: the probe prints nothing, and nothing was written.

ISSUES:
#1 [MEDIUM]: ROOT\digest-chain.json, gate\results.json and integrate\transport.json are stale after round 1
Location: ROOT\digest-chain.json, ROOT\gate\S1-S19, R14-R16, ROOT\integrate\transport.json
Expected: the chain and the gates describe the files the calls carry.   Actual: Config (90769 -> 91490 bytes, review-publish #1) and FallService (10863 -> 11652, the movement fix) changed after integrate ran. 22 of 24 gate states hold an older Config or FallService; only S0 and R17 are current (prep-report.md GATES).
Impact: none yet; nothing is applied. gen.mjs refuses the stale chain, so no call can carry a value it never saw. ROOT\apply\calls was generated from ROOT\apply\proof-now\digest-chain.json (today's files, the same method) and is a snapshot of today's new\.
Fix: luau-scripter (Integrate), after every round-1 fix has landed:
- rerun integrate check, diffs, lint, gate, chain and transport;
- then `node apply\gen.mjs` (defaults: ROOT\digest-chain.json, ROOT\new, ROOT\orig, out ROOT\apply), `node apply\replay.mjs` (REPLAY OK), `sh apply\lint.sh` and `node apply\report.mjs`.
- Every STALE line in prep-report.md must then read CURRENT. More changes are pending: Main's final return (review-publish #3) and FallService's `Config.Gameplay.Fall.FootprintStuds` row (fix-movement-r1 configRequest), so the calls move again.
#2 [LOW]: A note for the Game Master: AgentHelpers during step 13a
Location: contract.md section 4, step 13a; CLAUDE.md step 6
Expected: the 13a window can install the play-test helpers.   Actual: the helpers are two ModuleScripts, so they move the script digest.
Impact: handled in the writer.
- P1-preview-on needs S18 exactly, so it runs before the helpers go in.
- P0-preview-off needs only the lock, so the 13a rollback works with the helpers in or the place anywhere.
- S13-switch-on needs them out, as staging does.
The replay proves all three. The contract is not wrong; it just does not say this order.
Fix: Game Master. Run K18, P1, then install the helpers, test, uninstall them, then S13 or P0.
#3 [LOW]: What the plan adds beyond the review's text
Location: ROOT\apply\calls E01-E05; S13; C01; ROOT\apply\gen.mjs --on
Expected: the review asked for the claim, W01-W18, the release, the one-write rollback and the full restore.   Actual: also added:
- E05-E01, the restore for a stop before W06. The chain's full restore cannot start at S1..S4: its U14 Config undo expects S5. E05-E01 runs in strict reverse, so every state on the way is a gated prefix.
- S13, step 13b, generated.
- `gen.mjs --on <Config>` for tuned Knockback rows. It accepts only the switch line plus the Horizontal, Vertical and SprintBonus values; the test refused KeepOld.
- C01 writes the whole new\ Config back, so after a tuned 13b the rollback also returns the tuned rows to new\'s values. Those rows are only read while the switch is on, so this is harmless.
Impact: none on the shipped Sources.
Fix: luau-reviewer — confirm these are wanted, in the next review.

WAITING ON AIDEN:
- None

TOTAL: 0 scripts, 0 lines in the place. Offline: 7 tool files (2,366 lines of JS, Luau and sh) and 55 calls, plus a 55-call round-0 proof set.
READY FOR REVIEW
