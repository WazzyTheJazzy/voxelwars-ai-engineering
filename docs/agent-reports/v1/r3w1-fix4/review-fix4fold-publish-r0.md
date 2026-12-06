=== REVIEW REPORT ===
Cycle: VoxelWars Release 3 Wave 1, fix 4 fold (offline, Game Master's Workflow A3)
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704). Not called: the task says DO NOT USE STUDIO AT ALL, so no read was made either.
Report path: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w1\fix4\reports\review-fix4fold-publish-r0.md
Architecture: ROOT\design.md, ROOT\contract.md, ROOT\prep-report.md, plan C:\Users\aiden\.claude\plans\published-i-am-testing-rippling-moon.md (ROOT = C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w1, FIX = ROOT\fix4)
Task: Publish lens on the fix 4 fold: the regenerated lib-3 chain, the delta4 sequence from S18', and FIX\apply-delta.md.
Scope: FOCUSED (publish lens). I read these in full:
- the 2 changed Sources: KnockbackHold (146 lines) and the 5 GameplayHarness hunks with their context;
- all 12 apply\delta4 calls (about 1,150 lines);
- FIX\apply-delta.md (78 lines) and its generator make-apply-delta4.mjs (179 lines);
- the crit patch edits.txt (189 lines).
- 14 integration points checked: CombatService 33/174-197/273-305, Interact 1158-1182/1230-1245, Config 1331-1341, Main 240-252, MetaHarness 4882-4893, GameplayHarness Init 1994-2018, FallService.Debug 320-342, the isle calls A0/R0/U1 (lock and FROM handling), lib-3 P0/P1/K18/K19, and the calls-r3 rows against plan-r3.json.
- Out of scope: physics, the C170 bands and the Crit timing values (the correctness lens); security in depth (no remote, purchase or text path changed); runtime behaviour (13a in Studio).
Completeness: every in-scope file was read to its last line. KnockbackHold ends `return KnockbackHold` at 146 (147 with the final LF). D02 has 103 lines, DU01 56, and 00-dlib-1 and 00-dlib-2 have 432 and 417. The GameplayHarness ranges I read cover all 5 diff hunks (FIX\diffs\GameplayHarness.diff) and Init through `return GameplayHarness` at 2018.
Play session: none. No Studio call was made.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- The prompt has no `Foreman findings:` line. I took the gate result from ROOT\gate\results.json (26 entries: the 24 chain states plus the two controls) and results-delta4.json (F0-F2):
  - every real state: exit 0, MIRROR GATE PASSED, 0 findings, schema v4 b9bec3aff5c16421;
  - every digest equals apply\plan.json or apply\delta4\plan.json;
  - CTL-F1 reports F1 and CTL-L1 fails with L1, as planned.
- My own rerun: I built F1, S5 and S18 from fix3\base-s0 with my own script, independent of gate.mjs (rv-fix4fold-publish\tools\build_gate.py).
  - Each copy equals ROOT\gate\<state> file for file (165 files, 0 differ).
  - `foreman.mjs mirror-gate` on each: exit 0, MIRROR GATE PASSED, 0 findings, "totals: clean". Remote-audit, exploit-lint, content-lint, schema-guard, selene and stylua all read 0.
- The repo working tree was clean before and after the reruns.
- No finding exists, so none needs a FIX or FALSE POSITIVE judgement.

ISSUES: 4 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 4)

#1 [LOW]: The held-isle-lock row covers a stopped rebuild, not a stopped undo
Location: FIX\apply-delta.md section 2, row "inside 12b, the isle lock still held" (line 57), written by FIX\tools\make-apply-delta4.mjs:145   (mirror: n/a, operator text)
Expected: every stop that leaves `r3w1-isles` held has a row that runs as written. That includes a stop inside the "after 12b" undo, the one the 13a fail path calls for when C124 Sets fails.
Actual: the row is critic-fix3 #1's text, verbatim. It covers the rebuild's stops (an I call STOPPED, a Luau error, or a lost session) and the "after 12b" row correctly defers to it.
- A U call can also return STOPPED, or error, after A0 has claimed. The isle lock is then held, and the row says to run "the U call of each set whose I call returned OK".
- A set that undo has already put back no longer reads U's FROM. Its U call returns "STOPPED <set> <direction>: the current set reads ... but FROM is ..., nothing written" (fix3\world\U1-training.luau:204-206 and 538-546).
- The doc's top rule then ends the run ("any `STOPPED` ends the run at that call") with the lock still held.
Impact: fail-safe. No Source or player effect follows, because K18p, K18 and A0 all refuse while the lock is held. But the operator has to work out to skip the sets that are already back before R0, and the stop falls on the one path that runs before "anyone publishes".
Fix: integrate (the doc's generator) — replace the row's line, then rerun `node fix4\tools\make-apply-delta4.mjs`. No call bytes, digests or sha256 move.
Current code:
```js
p(`| inside 12b, the isle lock still held (an I call returned STOPPED or a Luau error, or the session ended before \`R0-release.luau\`) | skip \`A0-claim.luau\` (it refuses while \`r3w1-isles\` is held): load \`90_arena_art_lib.luau\` again if the session ended, run the U call of each set whose I call returned OK (\`U3-bedwars.luau\`, \`U2-skywars.luau\`, \`U1-training.luau\`), then \`R0-release.luau\` (fix3\\world). A set that reads neither FROM nor TO is reported, never forced | the scripts do not move |`);
```
Replacement code (paste as-is):
```js
p(`| inside 12b or inside its undo, the isle lock still held (an I or U call returned STOPPED or a Luau error, or the session ended before \`R0-release.luau\`) | skip \`A0-claim.luau\` (it refuses while \`r3w1-isles\` is held): load \`90_arena_art_lib.luau\` again if the session ended, then run the U call (\`U3-bedwars.luau\`, \`U2-skywars.luau\`, \`U1-training.luau\`) of each set that still reads its rebuilt layout: its I call returned OK and no U call has put it back yet. Here a U call that answers \`the current set reads ... but FROM is ...\` on a set that is already back is expected, not a stop. Then \`R0-release.luau\` (fix3\\world). A set that reads neither FROM nor TO is reported, never forced | the scripts do not move |`);
```

#2 [LOW]: fix4\KH-apply.luau is marked superseded only in the doc; the file still presents itself as a reviewed write
Location: FIX\KH-apply.luau:1-2 (header) and 163-167 (its own lock)   (mirror: n/a, Studio call)
Expected: a call that must never run cannot be mistaken for one that may run.   Actual: FIX\apply-delta.md section 0 says so plainly, and its two "if it ran anyway" branches are correct.
- I recomputed both states: after round 3's delta the place reads F1 159 / 3466315833, and before it 159 / 2197573979.
- The file itself still starts "reviewed PASS, physics + publish lenses".
- Its guard checks only KnockbackHold's own Source, so it would also write at S18r2 (2197573979) or at round 3's D1. I recomputed D1 as 159 / 3000738475, a state no chain names.
- Its lock is `r3w1-fix4 <time>`. If the chunk errors between line 164 and 167, the lock is left on VoxelTest, and no row clears it: X3-adopt takes only `r3w1-apply `.
Impact: none while the doc is followed. Anyone who opens the fix4 folder instead of the doc sees a runnable call.
Fix: Game Master — move it out of the call folders: `fix4\KH-apply.luau` -> `fix4\_superseded\KH-apply.luau.superseded`. make-apply-delta4.mjs:63 reads it, so pass the new path there and rerun. The doc's text does not change.

#3 [LOW]: The doc generator still types five values (inherited from round 3's make-apply-delta.mjs)
Location: FIX\tools\make-apply-delta4.mjs:94 (place 102398406188704), :99 (`D18-D20`), :121 (`all 18 targets`), :123 (`C124 Sets at 196.2 (Edit) and at 115 (play)`)   (mirror: n/a)
Expected: "No number in an operator doc is typed".   Actual: all five are right today.
- L.PLACE is in 00-dlib-1.luau:25.
- The replay lines D18-D20 exist.
- ORDER.length is 18.
- Config.Gameplay.Gravity.Value is 115 at new\Config.luau:722.
- LIVE_GRAVITY is 196.2 at fix3\world\U1-training.luau:17.
They are read from nowhere, though, so a later change to any of them leaves the doc stale. I ran the replacement block below read-only (rv-fix4fold-publish\tools\test-gen-snippet.mjs). It gives 196.2, 115, 102398406188704, D18-D20 and 18.
Impact: none now.
Fix: integrate — add the block after `const T = critTiming();` (line 44), then make 5 exact-text edits:
- line 94: `on place 102398406188704.` -> `on place ${PLACE_ID}.`
- line 99: `D18-D20)` -> `${D_PREV})`
- line 121: `(all 18 targets at their fix-4 Sources)` -> `(all ${ORDER.length} targets at their fix-4 Sources)`; the row's third argument then becomes a template literal.
- line 123: `C124 Sets at 196.2 (Edit) and at 115 (play)` -> `C124 Sets at ${ISLE_G[2]} (Edit) and at ${ISLE_G[1]} (play)`
Replacement code (paste after line 44):
```js
// Read, never typed: the isle calls' gravities (the plan one must be Config's), the place id the delta lib pins, and
// the replay lines that prove round 3's delta lib and this one refuse each other's calls.
const ISLE_G = /\nlocal PLAN_GRAVITY, LIVE_GRAVITY, MIN_MARGIN = ([\d.]+), ([\d.]+), [\d.]+\n/.exec(fs.readFileSync(path.join(W, "U1-training.luau"), "utf8"));
if (!ISLE_G || Number(ISLE_G[1]) !== T.constants.gravity) throw new Error("the isle calls' plan gravity is not Config.Gameplay.Gravity.Value");
const PLACE_ID = /\nL\.PLACE = (\d+)\n/.exec(fs.readFileSync(path.join(ROOT, "apply", "delta4", "calls", "00-dlib-1.luau"), "utf8"))?.[1];
if (!PLACE_ID) throw new Error("no L.PLACE in apply\\delta4\\calls\\00-dlib-1.luau");
const prevIds = fs.readFileSync(path.join(ROOT, "apply", "delta4", "replay-output.txt"), "utf8").split("\n").filter((l) => /^D D\d+ /.test(l) && (l.includes(DLIB_R3) || l.includes("round 3's delta "))).map((l) => l.split(" ")[1]);
if (prevIds.length === 0) throw new Error("no round-3-delta refusal lines in apply\\delta4\\replay-output.txt");
const D_PREV = `${prevIds[0]}-${prevIds.at(-1)}`;
```

#4 [LOW]: Two undo rows name their case too narrowly (inherited table shape)
Location: FIX\apply-delta.md section 2, the "at F1 with the lock released" row (line 49) and the "13a open (preview on)" row (line 55), written by FIX\tools\make-apply-delta4.mjs:137 and :143   (mirror: n/a)
Expected: "every stop point has an undo", named so that it can be found.   Actual: two stops match no row exactly. Both are fail-safe.
- The F1 row is the one section 0 sends a stray KH-apply to, but it does not say to load the delta lib first. KF1 answers "LIB MISSING" on any other lib.
- When step 10 (`P1-preview-on.luau`) is refused after step 9's K18 (AgentHelpers in, say), lib-3's lock is held at S18 with the preview nil. The "13a open" row works there, since P0 succeeds with the preview already nil and X1 alone also works. Its label says "preview on", though.
Impact: none to players. The operator has to infer the row.
Fix: integrate — replace the two lines, then rerun the generator. No call bytes move.
Current code:
```js
p(`| at ${S1} with the lock released (or a stray KH-apply after round 3's delta, section 0) | back: \`${K1}\`, \`${DU02}\`, \`${DX1}\`; or on: \`${K1}\`, \`${D02}\`, \`${DX1}\` | ${S0} ${ds(S0)}, or ${S2} ${ds(S2)} |`);
p(`| 13a open (preview on) | \`apply\\calls\\P0-preview-off.luau\` (lib ${LIB}; then \`X1-release.luau\`); fallback, one Edit line: \`game:GetService("ReplicatedStorage"):SetAttribute("GameplayPreview", nil)\` | S18 ${fs3("S18")} |`);
```
Replacement code (paste as-is):
```js
p(`| at ${S1} with the lock released (or a stray KH-apply after round 3's delta, section 0) | load \`apply\\delta4\\calls\\00-dlib-1/2\` first unless ${DLIB} is loaded; then back: \`${K1}\`, \`${DU02}\`, \`${DX1}\`; or on: \`${K1}\`, \`${D02}\`, \`${DX1}\` | ${S0} ${ds(S0)}, or ${S2} ${ds(S2)} |`);
p(`| 13a open: lib-3's lock held at S18 (the preview on, or \`P1-preview-on.luau\` refused) | \`apply\\calls\\P0-preview-off.luau\` (lib ${LIB}; it also answers OK with the preview already nil; then \`X1-release.luau\`); fallback, one Edit line: \`game:GetService("ReplicatedStorage"):SetAttribute("GameplayPreview", nil)\` | S18 ${fs3("S18")} |`);
```

KID SAFETY:
- Paid grants: none in this change. KnockbackHold and GameplayHarness have 0 hits for MarketplaceService, PurchaseFinished or ProcessReceipt, and remote-audit reads purchaseRegions 0 in F1, S5 and S18.
- ProcessReceipt count: 1, at ServerScriptService.Server.Services.ReceiptService:82 (gate\S18 mirror). It is not in the change set.
- PolicyService: not applicable to this change. No paid random item or trading path is touched.
- Free text between players: none in this change, which adds no TextBox, TextService or chat code. Stance.luau names TextBox, but fix 4 leaves it unchanged.
- Client-supplied amount/reward/position/outcome: none.
  - No remote was added or changed (remote-audit: 28 handlers, 55 callers, 0 findings).
  - Combat_Knockback stays server to client. The server picks the vector (CombatService:290-305), and the client checks `typeof(velocity) == "Vector3"` before its own KnockbackHold.Apply (Interact:1230-1245).

VERIFIED CORRECT:
- Security / the switch rule:
  - KnockbackHold.Apply is reached only through kbOn, which is `GAMEPLAY.Enabled and GAMEPLAY.Knockback.Enabled and not broken.Knockback`. That covers CombatService:273, 294-297 and heldKnockback 188-197, and Interact:1235-1239 (`hold == true and GAMEPLAY.Enabled and GAMEPLAY.Knockback.Enabled`).
  - The new KnockbackHold's module scope is inert: GetService, the Config require, types, three constants (the new LANDING_RISE_STUDS is a commented number) and the `holds` table. Nothing connects at require time.
  - Config's preview is IS_STUDIO-gated (Config:1335-1341).
  - GameplayHarness runs only in Studio: Main:240-252 has `if Config.IsStudio`, MetaHarness:4882-4893 requires it inside a pcall, and Init asserts Studio and returns on `not GAMEPLAY.Enabled` (1994-2001).
  - The new module-scope line 878 (`GAMEPLAY.Fall.SpawnGraceSeconds + GRACE_WAIT_SLACK`) reads rows that exist wherever the harness is loaded. Only W18's MetaHarness loads it, at S18 and S19, after W01's Config. The R14 restore state reverts MetaHarness first, so nothing requires the harness there.
  - Every prefix S0-S19 and R14-R17 of lib-3, and F0-F2 of delta4, is gated PASS. So with the switch off and the preview nil, every state plays like live v757. The isles' world move from round 3's step 12b is declared in the doc.
- Data: no DataStore and no schema change; schema-guard reads v4 b9bec3aff5c16421 with 0 findings everywhere.
- The delta, checked by my own port of L.build (rv-fix4fold-publish\tools\delta_check.py, not replay-delta.mjs), on gate\D2 and new\:
  - D01: 5 hunks, 4149 / 3156247324 / 126 -> 5396 / 1403995804 / 147 = new\. D02: 13 hunks, 68883 / 272551998 / 1972 -> 70716 / 2132954391 / 2019 = new\.
  - DU01 and DU02 give gate\D2's bytes back exactly.
  - The digests recomputed from the files: S18' 159 / 321746542, F1 159 / 3466315833, S18f4 159 / 3258418676. The other 16 targets of new\ equal gate\D2.
  - gate\F0 = gate\D2 and gate\F2 = gate\S18 (diff -rq, reports aside). So the delta starts exactly at S18' and ends exactly at this chain's S18.
- Claims and lib separation:
  - K18p is L.claim(0). L.state(0) checks the full place digest, both targets' Sources, every lock spot including the isle lock on VoxelTest, the preview nil, no AgentHelpers and no ui/99 leftovers. So it refuses any other state (replay D4-D8, D13).
  - Each call folder uses exactly one guard string, and the five are distinct (calls-r2 lib-1, calls-r3 lib-2, calls lib-3, delta delta-lib-1, delta4 delta-lib-2). Each part 2 requires its own "<version> loading".
  - The libs' named states overlap only at the intended hand-overs. S18' is shared by lib-2, delta-lib-1 and delta-lib-2; S18 = S18f4 by lib-3 and delta-lib-2. lib-3 names neither S18' nor F1, so a lib-3 call run by mistake from fix3\apply-delta.md refuses at S18' (integrate #1 is fail-safe as stated).
- Replays, rerun by me (output in rv-fix4fold-publish):
  - `replay-delta.mjs --profile fix4` printed REPLAY DELTA OK, byte-identical to apply\delta4\replay-output.txt.
  - `replay.mjs` printed REPLAY OK, byte-identical to apply\replay-output.txt.
- The full chain:
  - lib.luau differs from round 3's only in its two VERSION lines. lib-3's CHAIN keeps S1 3823219292, since Config did not move, and moves from S2 on.
  - Every call in calls-r3 matches plan-r3.json's 56 rows by size, and plan-r3.json equals the before-fold plan.json.
  - `sha256sum -c` on FIX\before-fold\frozen-sha256.txt passes for all 1,487 files, so round 3's apply\delta, fix3\world and gate\D0-D2, which the Game Master is running now, are untouched.
  - fix3\base-s0 equals the repo's voxelwars content, releases, src-mirror and the three configs.
- The crit hunk (its first review):
  - Applying edits.txt myself to FIX\pre-fold's harness (= gate\D2, 68883 / 272551998) gives new\ byte for byte (70716 / 2132954391 / 2019). Each old text occurs exactly once.
  - A patched new-r2 does not give new\: the fold keeps fix 3's Immunity mark (12 "Immunity" hits against new-r2's 1), its Fall legs and its SpawnSafe tests.
  - Every name it uses is defined above it: GAMEPLAY 204, GRACE_WAIT_SLACK 179, waitFor 278, waitFrames 290, PLAYER_SETTLE_SECONDS 172.
  - FallService.Debug (320-342) always returns tracked and a numeric graceLeft, and peakY/feetY whenever tracked, so neither the predicate nor airText can meet a nil.
  - Only critHit builds a Hit. CRIT_HIT_DEADLINE is gone.
- The operator doc:
  - Every count, digest, size and hash in it matches the plans, chains and gate results I checked. That includes 16609/15620/20632/15598 B, 3002/4002 B, 91610 / 2266498772 -> 91609 / 1244226217, S19 159 / 3731457446, S0 155 / 2423447168, S18r2 159 / 1506002480 and both KH-apply states.
  - The order is right: the delta lib, then K18p, D01, D02 and X1, then lib-3, K18 and P1, then 13a, S13 and X1.
  - Each "Expect" string matches the code's return text.
  - KH-apply.luau is marked SUPERSEDED, never to run.
  - The "inside 12b" row (critic-fix3 #1) precedes the "after 12b" row. A0, R0 and the U calls check no script digest, so "after 12b (any script state)" holds.
  - The 13a fail path releases r3w1-apply before A0, which refuses any lock.
- Conventions:
  - Both Sources have `--!strict` on line 1 and their return as the last line, LF only, no BOM and one final LF. KnockbackHold is ASCII. GameplayHarness's only non-ASCII is U+2500, and it was there before.
  - The doc and all 12 delta4 calls are ASCII and LF with a final LF.
  - Config is untouched.
- Not confirmed:
  - Studio's behaviour of the calls, which only the Game Master's run shows. Every step prints OK or STOPPED, and X2-where names the state.
  - A strict type check: no luau-analyze offline; Studio's Script Analysis on D02 shows it.
  - The 13a timings: crit-timing.mjs is arithmetic on the code's constants, and the C170 run shows the real values.

WAITING ON AIDEN:
- None

FIX ORDER: #1, #3 and #4 are one generator edit and one rerun of make-apply-delta4.mjs; #2 is a file move whose new path line 63 then reads. None blocks the apply: the Game Master can follow FIX\apply-delta.md as it stands, reading #1's text if an isle undo stops.

VERDICT: PASS
