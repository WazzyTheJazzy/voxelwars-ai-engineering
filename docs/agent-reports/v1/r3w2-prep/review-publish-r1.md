=== REVIEW REPORT ===
Cycle: VoxelWars Release 3 Waves 2 and 3 (offline prep, the Game Master's Workflow B), review round 1, lens: publish
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704); not called (offline task: the Game Master is applying Wave 1)
Report path: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w2\reports\review-publish-r1.md
Architecture: r3w2\design.md, plan published-i-am-testing-rippling-moon.md ("Wave 2", "Wave 3", "Containment"), r3w2\contract.md, r3w1\contract.md
Task: Waves 2+3 prep through the publish lens, round 1: re-check review-publish-r0 #1-#4, then the new work (EE/EL switch-offs, gate.mjs options, the moved S0, the regenerate path)
Scope: MEDIUM (the task rates the risk HIGH) — ROOT\new and ROOT\orig are byte-identical to round 0 (all 12 sha256 equal contract 6.1 / tests.md), so round 0's full read of the 2 new scripts and 12 diffs stands; read in full this round: apply\switchoff.luau (151), EE-explosives-off-any.luau and EL-loop-off-any.luau (152 each), gate.mjs (161), w2lib.mjs (212), replay.mjs's switch-off port (432-527) and scenario H output, gen.mjs and prep-tail.md diffs against apply\r0-before-r1, prep-report.md (501), integrate-r1.md, fix-general-r1.md, and Wave 1's fix-4 fold diffs (KnockbackHold, GameplayHarness) against every Wave 2/3 file that touches them; 15 integration points checked; out of scope: security and correctness depth (their own lenses), Studio runtime
Completeness: every file changed since round 0 read to its last line; the 10 replaced game files are unchanged since round 0 (read then at their hunks and enclosing functions; every other byte proven equal to BASE by cmp today); my own digest recompute from BASE + ROOT\new matches all 15 states
Play session: none; no Studio call made

FOREMAN FINDINGS: 2 received (1 blocking), both in the integrator's deliberate control copies; the 15 applied states (S0-S12, FL, FA) each print MIRROR GATE PASSED, 0 findings (ROOT\gate\<state>-output.txt)
- F1 src-mirror\ServerScriptService\Server\Services\ExplosionService.luau (CTL-F1 copy) — FALSE POSITIVE: planted by apply\gate.mjs:55-57 (`local ExplosionService={}`, present at line 59 of the CTL-F1 copy only); ROOT\new ExplosionService.luau:59 reads `local ExplosionService = {}` and `stylua --check` exits 0 on it (my run). The applied tree never carries it, so no GATE-CLEAN issue: mirror-gate on S12, FL and FA passes.
- L1 src-mirror\ServerScriptService\Server\Services\ExplosionService.luau:320 (CTL-L1 copy) — FALSE POSITIVE: the planted `print(undefinedControlGlobal)` (gate.mjs:59-61) exists only in ROOT\gate\CTL-L1; ROOT\new ExplosionService.luau:320 is `return ExplosionService`, Selene reports 0 errors on ROOT\new (my run) and the FA gate passes. It proves the gate is live; no GATE-CLEAN issue for the same reason.

ISSUES: 4 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 4)

#1 [LOW]: After the Wave 2 publish, a retune before 10c/10d leaves Wave 3 with no path on this chain, and the ROLLBACK text does not say so
Location: apply\prep-tail.md:30 (ROLLBACK, "Retunes and this chain", which report.mjs copies into prep-report.md:441); apply\gen.mjs:481 (APPLY PLAN 4, 10c; plan.md and prep-report.md:327)
Expected: the plan's "Containment": each wave is its own publish, Wave 3 may move to the next day, and "Aiden plays each wave. His notes become Config retunes."   Actual: K13, P1E and SE pin FL's whole Config text and the place digest, and gen.mjs refuses any base past W01. So one row written after the Wave 2 publish (one of Aiden's Wave 2 notes such as a Keen Blades cost, or a Wave 1 Knockback row) makes Wave 3 impossible to preview or switch on until the place is walked back. The bullet says "No retune goes into Studio while this chain is in use", but not that the chain stays in use from SL until SE, which may be a day apart.
Impact: nothing reaches players: every call fails closed, and EE / EL still switch a live wave off. A retune taken between the publishes either blocks Wave 3, or sends the Game Master down the full path (CL, U01-U12, the retune at S0, regenerate, W01-W12, SL, 10a again). Any Alt+P on that path publishes Wave 1 alone.
Fix: integrator — insert the bullet below after prep-tail.md:30 and extend gen.mjs:481 as shown, then gen and report.mjs. Optional, not required for PASS: a gen.mjs `--retune` mode (round 0's note).
Current text (apply\prep-tail.md:30 stays as it is; the new bullet follows it):
```lua
- **Retunes and this chain:** every K, SL, SE, CL, CE, U and KAT call pins Config's whole text and the place digest. [...] and the apply starts again at K00.
```
Replacement text (paste as a new line after line 30):
```lua
- **A retune between the Wave 2 publish and Wave 3's switch:** the chain stays in use from `SL-loop-on.luau` until `SE-explosives-on.luau`. One Config row written at FL (one of Aiden's Wave 2 notes, or a Wave 1 Gameplay row) makes `K13-claim-fl.luau`, `P1E-explosives-preview-on.luau`, `SE-explosives-on.luau`, `CL-loop-rollback.luau` and the restore refuse, so Wave 3 can no longer be previewed or switched on here. Before writing such a retune, ask Aiden which comes first. (a) Wave 3 first: hold the retune until 10d and `X1-release.luau` have run; it is then a row write outside this chain, reviewed as its own change, and `EE-explosives-off-any.luau` / `EL-loop-off-any.luau` stay its switch-off. (b) The retune first: Wave 3 waits for the full path in the bullet above (`CL-loop-rollback.luau`, `U01`-`U12`, the retune at S0, regenerate, gate, replay, then K00 again), and no Alt+P happens until `SL-loop-on.luau` lands again, because any publish on the way ships Wave 1 alone. If a row was written anyway, write it back first: `X2-where.luau` must name FL before `K13-claim-fl.luau` runs.
```
Current code (apply\gen.mjs:481, its tail):
```lua
C171 Tnt and tests.md's Wave 3 reruns (BotHarness C08-C10; C170 Fall, SpawnSafe and KnockBot; TrainingHarness C65), the attribute only through \`${P1E}\`. \`${P0E}\` is its rollback.`);
```
Replacement code (the same line's tail):
```lua
C171 Tnt and tests.md's Wave 3 reruns (BotHarness C08-C10; C170 Fall, SpawnSafe and KnockBot; TrainingHarness C65), the attribute only through \`${P1E}\`. \`${P0E}\` is its rollback. After the Wave 2 publish, one Config row written at FL makes \`${KFL}\`, \`${P1E}\` and \`${SE}\` refuse: see ROLLBACK, "A retune between the Wave 2 publish and Wave 3's switch".`);
```

#2 [LOW]: No run sheet tells the Game Master that the calls' play-session check cannot see a play test (fix-general-r1 #1 was not carried into the prep report)
Location: apply\gen.mjs:441 (APPLY PLAN "Every call", plan.md:7, prep-report.md:269); the check itself is apply\switchoff.luau:74 (EE/EL) and apply\lib.luau:305 (every lib call), `RunService:IsRunning()` in the Edit DataModel
Expected: fix-general-r1 #1's own fix ("run EE/EL, like every call, only when get_studio_state shows Edit alone"), written in the document the Game Master follows, as Wave 1's r3w1\fix4\apply-delta.md section 0 does.   Actual: it lives only in the scripter's report. prep-report.md and plan.md never say it, and the ROLLBACK bullet's "refuses ... in a running DataModel" reads as if it covered a play test.
Impact: none expected on players. A write in Edit during a play test lands in the edit place, and the running session does not read it. The previews and DevPlayLock still stop the known windows (10a/10c, the computer-player, side sessions). Only a play session started without a lock, such as Aiden's own Play press, goes unseen.
Fix: integrator — replace the line in gen.mjs:441, then gen and report.mjs.
Current code:
```lua
md.push(`- **Every call** is one \`execute_luau\` (Edit) chunk, ASCII and LF only, and returns a line that starts with \`OK\` or \`STOPPED\`. A STOPPED call says what it refused, and a refusal before the write leaves the place unchanged ("nothing written").`);
```
Replacement code:
```lua
md.push(`- **Every call** is one \`execute_luau\` (Edit) chunk, ASCII and LF only, and returns a line that starts with \`OK\` or \`STOPPED\`. Run each one only while \`get_studio_state\` shows the Edit DataModel alone: in Edit, \`RunService:IsRunning()\` reads false even while a play test runs in its own Server and Client DataModels, so the calls' own play-session check cannot see one (reports\\fix-general-r1.md #1). A STOPPED call says what it refused, and a refusal before the write leaves the place unchanged ("nothing written").`);
```

#3 [LOW]: Each C171 control proves only that the full assertion fails, not design.md's control column (review-publish-r0 #4, still open: LoopHarness is byte-identical to round 0)
Location: ServerStorage.VoxelTest.LoopHarness:154, :929-932, :1184-1187, :1598-1602, :1905   (mirror: ServerStorage/VoxelTest/LoopHarness.luau, same lines; sha256 6aa7040388b70a01...)
Expected: design.md "Tests": Upgrades control "the purchase returns noentry"; Tiers "no change"; PlayAgain "no button, no fire"; Tnt "_Break("Prime") leaves the TNT as an inert block"; each control runs first and fails.   Actual: `controlFailed = not <judge>(control)`, so a control that fails for an incidental reason (a crit, a reach miss, a missed title) counts as "failed" even when its break did not restore the build. PlayAgain checks `broken == true` but not the absence of a press or a Join.
Impact: test-only. A mark can pass without proving its off path; each real run still asserts Wave 1's numbers for a team with no upgrades.
Fix: tests owner — add the constant after `local RULE = "rule"` (:154) and apply the four blocks below. Every field they read exists in today's file: r.keen :780, r.owned :804, r.keenHit :789, hitIs :727, BOT_ARMOR :118, the Tiers reading's changes/events/done :1030-1036 (TiersDone stays nil under `_Break("Tiers")`, BedWars :540), r.primed :1331, r.blasts :1400, e.pressed and e.fired :1748-1794, joinsOf :1727. StyLua and Selene were clean on a copy with all four (round 0, my run). This moves every digest from S4 on, so one integrate run follows.
Current code:
```lua
local RULE = "rule"
```
```lua
	local sword = swordDamage()
	return {
		pass = upgradesJudge(real),
		controlFailed = not upgradesJudge(control),
```
```lua
	local real: Reading = tiersRun()
	return {
		pass = tiersJudge(real),
		controlFailed = not tiersJudge(control),
```
```lua
	local real: Reading = tntRun(cast)
	closeSessions()
	return {
		pass = tntJudge(real),
		controlFailed = not tntJudge(control),
```
```lua
		local failed = e ~= nil and e.broken == true and not core
```
Replacement code (paste as-is, block for block):
```lua
local RULE = "rule"
local NO_ENTRY = "noentry" -- ShopService's reason for an id no catalog offers
```
```lua
	local sword = swordDamage()
	-- The design's control column too: Keen Blades is "noentry", nothing is owned and the hit is Wave 1's.
	local controlIsBase = control.keen == NO_ENTRY
		and next(control.owned or {}) == nil
		and hitIs(control.keenHit, sword * (1 - BOT_ARMOR))
	return {
		pass = upgradesJudge(real),
		controlFailed = not upgradesJudge(control) and controlIsBase,
```
```lua
	local real: Reading = tiersRun()
	-- The design's control column too: no interval change, no "GeneratorTier" and no step counted.
	local controlIsBase = #control.changes == 0 and #control.events == 0 and control.done == nil
	return {
		pass = tiersJudge(real),
		controlFailed = not tiersJudge(control) and controlIsBase,
```
```lua
	local real: Reading = tntRun(cast)
	closeSessions()
	-- The design's control column too: the placed TNT is an inert block and nothing explodes.
	local controlIsBase = control.primed == false and control.blasts == 0
	return {
		pass = tntJudge(real),
		controlFailed = not tntJudge(control) and controlIsBase,
```
```lua
		-- The design's control column too: no button was there to press, and no Join left either side.
		local sentByClient = if e and type(e.fired) == "table" then #e.fired else 0
		local failed = e ~= nil
			and e.broken == true
			and e.pressed == false
			and sentByClient == 0
			and #joinsOf(run.Rows) == 0
			and not core
```

#4 [LOW]: tests.md still sets the previews with a bare SetAttribute (review-publish-r0 #3, the tests owner's half), and its C170 rerun points at Wave 1's superseded run sheet
Location: ROOT\reports\tests.md:96-97 ("Exact Studio sequence", prerequisites) and :148 ("Reruns for this wave", item 2)
Expected: one run sheet the Game Master follows. The previews go on only through P1L / P1E (state S12 or FL proved, under the lock), as APPLY PLAN 10a/10c now says. C170 is rerun from its current sheet, r3w1\fix3\reports\fix3-tests.md "Studio command sequence for the Game Master (C170 now has 9 marks)", which r3w1\fix4\apply-delta.md row 10 names.   Actual: :96-97 give `SetAttribute("LoopPreview", true)` in Edit, which skips P1L's S12 check. :148 points at r3w1\reports\tests.md "Exact Studio sequence", which has 8 marks, no Immunity and no `background = true` for Fall, while GameplayHarness (BASE r3w1\new, fix 3 and 4) has 9 and `check C170` wants 9 of 9.
Impact: none on players. Followed literally, the C170 rerun under LoopPreview ends at 8 of 9 and reads as a Wave 2 regression (a false strike under "two strikes and it's off"), or Fall times out at the MCP. The bare SetAttribute skips the S12 proof before a test window. APPLY PLAN 10a already overrides it.
Fix: tests owner — replace the three lines below. This is a document only, so no digest moves.
Current text (tests.md:96, :97, :148):
```lua
- **Wave 2 window (contract 10a):** in Edit, `game:GetService("ReplicatedStorage"):SetAttribute("LoopPreview", true)`, then start play (`start_stop_play is_start: true`). The previews are read once, when Config loads, so the attribute must be set before the session starts.
- **Wave 3 window (contract 10c):** also `ExplosivesPreview = true` before starting play. Both previews may be on in one session. ExplosionService.Init runs only at Main's boot, so the Tnt mark cannot run in a session started without ExplosivesPreview.
2. **GameplayHarness C170**, its current run sheet unchanged: r3w1\reports\tests.md "Exact Studio sequence", one t170Mark per mark, then check C170, expecting GameplayMarks equal to its mark count. Run it under LoopPreview; in the Wave 3 session, run at least Fall, SpawnSafe and KnockBot again. Why:
```
Replacement text:
```lua
- **Wave 2 window (contract 10a):** in Edit, under the r3w2-apply lock, run `apply\calls\P1L-loop-preview-on.luau` (it sets `ReplicatedStorage.LoopPreview = true` only at S12; never a bare SetAttribute), then start play (`start_stop_play is_start: true`). The previews are read once, when Config loads, so the attribute must be set before the session starts.
- **Wave 3 window (contract 10c):** also `apply\calls\P1E-explosives-preview-on.luau` (`ExplosivesPreview = true`, only at S12 or FL) before starting play. Both previews may be on in one session. ExplosionService.Init runs only at Main's boot, so the Tnt mark cannot run in a session started without ExplosivesPreview.
2. **GameplayHarness C170**, its current run sheet unchanged: r3w1\fix3\reports\fix3-tests.md "Studio command sequence for the Game Master (C170 now has 9 marks)", as r3w1\fix4\apply-delta.md row 10 names it (Fall, SpawnSafe and Refill with `background = true`, then check C170, expecting "GameplayMarks 9 of 9", i.e. GameplayMarks equal to its mark count). Run it under LoopPreview; in the Wave 3 session, run at least Fall (with `background = true`), SpawnSafe and KnockBot again. Why:
```

KID SAFETY:
- Paid grants: no purchases in these files; no MarketplaceService, purchase prompt or PurchaseFinished in any of the 12 (0 in new\, 0 in orig\); upgrades cost in-match Diamonds (Config.Loop.Upgrades.Currency) and TNT in-match Gold (Config.Explosives.Shop.Currency), debited by ShopService.purchase on the server
- ProcessReceipt count: 1 at ServerScriptService.Server.Services.ReceiptService:82 (mirror), untouched; the one "ProcessReceipt" in the 12 files is a comment in Net.luau:24, present in orig\ too
- PolicyService: not applicable, no paid random item and no paid trading
- Free text between players: none; no TextBox in new\ or orig\; the only new client UI is Rewards' PlayAgainButton (a TextButton, label from Config.Loop.PlayAgain.Label)
- Client-supplied amount/reward/position/outcome: none; the one new client fire is the existing `Queue_Request("Join", mode)` (Rewards.luau:1233), validated and gap-limited by QueueService (Net NAMES unchanged, remote-audit 0 findings in all 15 states); every upgrade, tier, fuse, block break, blast damage and throw is decided on the server

VERIFIED CORRECT:
- Round 0 issues: #1 FIXED: EE-explosives-off-any.luau and EL-loop-off-any.luau are switchoff.luau filled (diff: only the header and the 11 placeholders differ; EE and EL differ only in WHICH and the header; the tuned-base copies are byte-identical). Each refuses on another place, in a running DataModel, under a foreign VoxelTest DevPlayLock or any other lock spot, with any of the three previews set, without one Shared.Config ModuleScript or `--!strict`, or unless its line is on exactly once (EL also needs Explosives off). It writes once in pcall and reads back; the marker lock is set and cleared in one non-yielding chunk; `lockAfter == held` is part of `good`. The three ROLLBACK bullets are in prep-report.md:441-443, and replay H1-H4 cover it (23 refusals, H3 lands exactly on CE's and CL's ends). #2 FIXED: gate.mjs `--base/--chain/--gate/--items` (read in full: a non-default base without --chain throws at :30, items come from beside a folder base or --items for a bare src-mirror, the state filter at :39 drops option values, and S0's copy is the base as is), proven by tuned-gate 17 of 17, gate-nochain and gate-wrongchain. #3 FIXED for the integrator (gen.mjs:479 and :481 carry my round-0 texts verbatim, plan.md and prep-report.md 10a/10c show them); the tests owner's half is still open as #4 above. #4 OPEN as #3 above (LoopHarness sha256 6aa70403... unchanged)
- Off path, prefix by prefix (both switches off): unchanged since round 0, since all 12 new\ and 10 orig\ files are byte-identical (sha256 = contract 6.1); BASE moved only in KnockbackHold and GameplayHarness, which no owned file changes. CombatService.Knockback reaches KnockbackHold only through heldKnockback, and Apply/Clear/Held keep their signatures (r3w1\new KnockbackHold.luau:53/66/70); LoopHarness reads KnockbackHold.Clear (:605) and FallService.Falling (:381, still at FallService.luau:308), both present. BedWars.MeleeDamage off returns `if item and item.Damage then item.Damage else Config.FistDamage` (BedWars.luau:449-451), the same expression as CombatService.luau:318-319, and on with nothing bought adds 0 and multiplies by exactly 1
- Data: no saved data; schema-guard v4 b9bec3aff5c16421 with 0 findings in all 15 states; no DataStore call in any file
- Memory and lifecycle: EE/EL create nothing and connect nothing; the marker lock never outlives the chunk; every other lifecycle point as in round 0 (files unchanged)
- Digest chain: my own recompute (Python, from the repo mirror manifest + r3w1\new overlay + Wave 1's switch line + ROOT\new + the two master lines) gives S0 159/3731457446, S1 159/1035011803, S2 159/801282214, S3 160/2523120752, S4 161/3581565385, S5 161/3825638672, S6 161/409154104, S7 161/1086093106, S8 161/2343517501, S9 161/3896330474, S10 161/1164442150, S11 161/2540190312, S12 161/2784292820, FL 161/2668954221, FA 161/2251553233: all equal ROOT\digest-chain.json. Each gate copy's files on disk hash to its state's digest (15 of 15, 0 row mismatches). S0 equals r3w1's S19 (fix4 apply-delta row 11, 159/3731457446). The repo mirror equals ROOT\base\S0 (diff -rq) and is unchanged in git
- Apply calls: 18 of 47 byte-identical to round 0's and the other 29 identical once round 0's 15 state digests are mapped to this round's (my check, 0 other differences), so round 0's line-by-line review of the lib and calls carries over; 00-lib-1 pins S0 3731457446 and S12 2784292820, SL pins S12 -> FL; calls were written at 19:08 by the gen.mjs of 19:08:04 and replayed by today's replay.mjs (REPLAY OK, scenarios A-H); PROOF OK on the tuned base (gen, gate 17 of 17, replay incl. H; moved, w1off, anchor, stale refused)
- Config vs Config.Gameplay: the five insertions land at orig chars 589, 2788, 40148, 46281, 50893, all outside Gameplay (orig 29430-32958); Gameplay is byte-identical orig to new (3528 chars), and buildConfig asserts it on any base; each master switch line is unique (Wave 1, Loop, Explosives)
- Sizes and lint: StyLua 2.5.2 `--check` clean and Selene 0.29.0 0 errors / 0 warnings on all 12 new files and on EE/EL (my runs, games/voxelwars stylua.toml and selene.toml); `--!strict` on line 1, LF only, no BOM, final LF and a final `return` in all 11 ModuleScripts; largest Source MetaHarness 158,458 characters; largest call 22,513 B
- Gates: S0-S12, FL, FA each MIRROR GATE PASSED with 0 findings and exit 0 (ROOT\gate\*-output.txt read); remote-audit handlers 28 -> 29 at S4 (LoopHarness's Studio logger) and callers 55 -> 56 at S11 (Rewards' Join); CTL-F1 reports F1, CTL-L1 fails with L1 as designed
- C171 controls: each mark runs its `_Break` control first and counts only with `pass and controlFailed`; a mark whose predicate is off answers "switch off"; #3 above narrows what "failed" means
- Wave 1 checks with both switches off: C170's new GameplayHarness (fix 4: crit timing and grace text only) reads no Wave 2/3 surface; its one Mode hook is `match.Mode.CanDamage` (:521), which W09 does not change. C56 pins: FistDamage and Items untouched. C58/C59: CombatService.Attack uses the same damage expression in every mode. C02/C04: Duels untouched. C108: Training's own MeleeDamage
- Cross-system: EE/EL's switch lines equal w2lib LOOP_ON/OFF and EXPL_ON/OFF byte for byte, and their preview names and lock prefix equal Config's rows and lib.luau's; replay's port (replay.mjs:477-513) follows switchoff.luau top to bottom and is pinned to its djb2 2452742828
- Not confirmed: a Source write by EE/EL in Studio (Team Create) and its read-back, Script Analysis after W12, and every runtime mark (C171, BotHarness C08-C10, GameplayHarness C170, TrainingHarness C64/C65) need the Game Master's Studio stage; replay.mjs proves the calls' logic only by its port

WAITING ON AIDEN:
- None new (the publishes after 10b and 10d and their preflights stay his, as in Wave 1; #1's order question goes to him through the Game Master only if a retune is wanted between the two publishes)

FIX ORDER: #3 and #4 (tests owner; #3 moves every digest from S4 on), then #1 and #2 (integrator text in prep-tail.md and gen.mjs), then one integrate run (chain, gate, gen, replay, lint, proof, report). All four are LOW and none blocks the apply. The regenerate path (prep ISSUES #1) is needed anyway if Studio's S0 is not 159 / 3731457446 when Wave 1 is switched on

VERDICT: PASS
