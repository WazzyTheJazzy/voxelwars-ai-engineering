=== REVIEW REPORT ===
Cycle: VoxelWars Release 3 Wave 1, fix 4 fold (offline, Game Master's Workflow A3)
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704). Not contacted: the task says DO NOT USE STUDIO, reads included.
Report path: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w1\fix4\reports\review-fix4fold-correctness-r0.md
Architecture: ROOT\design.md, ROOT\contract.md (2.2, 2.15, sections 0 and 11), ROOT\prep-report.md, plan C:\Users\aiden\.claude\plans\published-i-am-testing-rippling-moon.md
Task: Correctness lens on the fix 4 fold. Checked: KnockbackHold copied byte for byte, the four crit hunks on fix 3's GameplayHarness, nothing else moved, and contract 2.2/2.15 against the code.
Scope: FOCUSED. 2 changed Sources: KnockbackHold read in full (147 lines); GameplayHarness lines 1-1257 and 1700-2019 of 2019, plus a whole-file diff against FIX\pre-fold. Also FallService in full (375), CombatService 215-380 and 515-528, and Config 705-790 and 1325-1340 (2,000+ lines in all). 14 integration points checked. Out of scope: the publish/apply lens (the delta calls, the libs, the operator doc's undo paths) and the physics of the new landing rule (review-fix4-physics-r0 and -publish-r0 PASS).
Completeness: GAP: GameplayHarness lines 1258-1699 were not read line by line. They hold the Fall tail, SpawnSafe, Gravity and Refill. `diff -u FIX\pre-fold ROOT\new` shows them byte-identical to round 3's reviewed harness, and none of them uses critHit, hitText, Hit or the new names (grep). Every other in-scope file was read to its last line, and my counts match the integrate report.
Play session: none; no Studio call was made.

ROOT = C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w1; FIX = ROOT\fix4.

FOREMAN FINDINGS: 2 received (1 blocking), both in the integrator's planted control copies. The task has no "Foreman findings:" line, so I read ROOT\gate myself. Every real tree state passes: the 24 chain states S0-S19 and R14-R17, and F0-F2. I read S5, S18, S19, F1 and F2 one by one: each is "MIRROR GATE PASSED", "totals: clean", "blocking (critical/high): 0".
- F1 (CTL-F1) src-mirror\ServerScriptService\Server\Services\FallService.luau — FALSE POSITIVE.
  - This is the planted StyLua control. `diff -r gate\S18 gate\CTL-F1` shows only FallService.luau:77 rewritten as `local FallService={}`, plus its manifest row. No written tree holds it.
  - My StyLua 2.5.2 `--check` (pipeline\vendor, games\voxelwars\stylua.toml) passes ROOT\new's KnockbackHold and GameplayHarness.
  - It is non-blocking, so no GATE-CLEAN is needed.
- L1 (CTL-L1) src-mirror\ServerScriptService\Server\Services\FallService.luau:374 — FALSE POSITIVE.
  - This is the planted Selene control. `diff -r gate\S18 gate\CTL-L1` shows only `print(undefinedControlGlobal)` added after line 373, plus its manifest row.
  - My Selene 0.29.0 run on the two folded files reports 0 errors, 0 warnings and 0 parse errors.
  - No GATE-CLEAN is needed: no tree that will be written contains the line, and S18, F2 and S19 pass.

ISSUES: 2 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 2)

#1 [LOW]: The lifted swing's deadline is unbounded when workspace.Gravity is 0
Location: ServerStorage.VoxelTest.GameplayHarness:930-934   (mirror: ServerStorage/VoxelTest/GameplayHarness.luau:930)
Expected: every harness wait has a finite deadline (task: "check every wait is bounded").
Actual: the window is `PLAYER_SETTLE_SECONDS + math.sqrt(2 * CRIT_LIFT_STUDS / workspace.Gravity)`.
- At Gravity 0 this is 0.6 + math.huge, so `waitFrames` gets an infinite deadline.
- A lifted body under zero gravity never falls, so `Falling` never turns true and the loop never exits.
- Every positive Gravity is bounded: 0.97 s at 115, 0.89 s at the control's 196.2.
- A negative Gravity gives NaN, and Luau's `math.max(0, NaN)` returns 0, so that case is bounded too.
Impact: none in the planned run. Main sets Gravity.Value 115 at boot. The Gravity mark sets 196.2 for its control only and puts it back in a pcall-protected finally step. Nothing sets 0. If someone set 0 by hand in Studio, the synchronous t170Mark Crit would never answer, and `busy` would stay "Crit" until the session ends. dropFrom's `fallSeconds` (line 1067, reviewed in rounds 1-3) has the same shape.
Fix: luau-scripter (Tests owner) — guard the fall time at the next GameplayHarness write. Not this round: it moves W05 and every digest from S5.
Current code:
```lua
		local window = PLAYER_SETTLE_SECONDS + math.sqrt(2 * CRIT_LIFT_STUDS / workspace.Gravity)
```
Replacement code (complete block, paste as-is; dropFrom's `fallSeconds` can take the same guard in the same write):
```lua
		local gravity = workspace.Gravity
		local fallTime = if gravity > 0 then math.sqrt(2 * CRIT_LIFT_STUDS / gravity) else 0
		local window = PLAYER_SETTLE_SECONDS + fallTime
```

#2 [LOW]: CRIT_GRACE_DEADLINE copies a Config row into a module-scope local at require time
Location: ServerStorage.VoxelTest.GameplayHarness:878-889   (mirror: ServerStorage/VoxelTest/GameplayHarness.luau:878)
Expected: contract 0.2 says rows are read at use. awaitGraceEnd (1034) reads the same `GAMEPLAY.Fall.SpawnGraceSeconds + GRACE_WAIT_SLACK` inline at each call.
Actual: `local CRIT_GRACE_DEADLINE = GAMEPLAY.Fall.SpawnGraceSeconds + GRACE_WAIT_SLACK` is computed once, when MetaHarness requires the harness.
- Integrate #4 files the same line as a position LOW (it sits in the Crit section, not with the constants at the top).
- Moving it to the top, as integrate #4 proposes, would keep the copy.
Impact: none in 13a. Nothing writes SpawnGraceSeconds at run time; tKnockSweep writes only Knockback rows. A Studio retune of SpawnGraceSeconds would move FallService's grace, which reads the row per new track, but not the Crit wait. The row exists in every Config state the new harness ships with (S5 onward, and S18' for the delta), so the require can never fail on it.
Fix: luau-scripter (Tests owner) — at the next GameplayHarness write, drop the module-scope local and read the sum at use. This replaces integrate #4's fix. Contract 2.15's "`CRIT_GRACE_DEADLINE` =" phrase and crosscheck-fix4's grace check (which finds the name) change with it.
Current code:
```lua
-- Before a lift: until FallService tracks the player with its spawn grace spent, as the Fall mark waits. Inside the
-- grace every sample starts the fall over, so no swing there is falling.
local CRIT_GRACE_DEADLINE = GAMEPLAY.Fall.SpawnGraceSeconds + GRACE_WAIT_SLACK

-- The grace `who` has left once FallService tracks it with the grace spent, CRIT_GRACE_DEADLINE at the latest; nil
-- while it is still untracked.
local function critGraceLeft(fall: any, who: any): number?
	waitFor(CRIT_GRACE_DEADLINE, function(): boolean
		local d = fall.Debug(who)
		return d.tracked and d.graceLeft <= 0
	end)
	local d = fall.Debug(who)
	return if d.tracked then d.graceLeft else nil
end
```
Replacement code (complete block, paste as-is):
```lua
-- Before a lift: the grace `who` has left once FallService tracks it with its spawn grace spent, as the Fall mark
-- waits, Gameplay.Fall.SpawnGraceSeconds + GRACE_WAIT_SLACK at the latest; nil while it is still untracked. Inside
-- the grace every sample starts the fall over, so no swing there is falling.
local function critGraceLeft(fall: any, who: any): number?
	waitFor(GAMEPLAY.Fall.SpawnGraceSeconds + GRACE_WAIT_SLACK, function(): boolean
		local d = fall.Debug(who)
		return d.tracked and d.graceLeft <= 0
	end)
	local d = fall.Debug(who)
	return if d.tracked then d.graceLeft else nil
end
```

KID SAFETY:
- Paid grants: no purchase code in the fold. In the repo mirror (T-Interactive\games\voxelwars\src-mirror), the only grant path is ServerScriptService.Server.Services.ReceiptService (ProcessReceipt, line 82).
- ProcessReceipt count: 1 in the repo mirror, at ServerScriptService.Server.Services.ReceiptService:82. The fold adds none: there is no ProcessReceipt or PurchaseFinished in ROOT\new.
- PolicyService: not applicable. The fold touches no paid random item or trading.
- Free text between players: none. KnockbackHold and GameplayHarness have no TextBox or text path. ROOT\new mentions a TextBox only in Stance's focus check, which is unchanged.
- Client-supplied amount/reward/position/outcome: none. No remote was added or changed. The crit stays a server decision (CombatService isCrit:222-229 through FallService.Falling). KnockbackHold.Apply takes a server-made vector: CombatService for bots, and Interact for the client's own root from the server's Combat_Knockback.

VERIFIED CORRECT:
- Fold identity:
  - ROOT\new KnockbackHold = FIX\new byte for byte (cmp; sha256 cba03560...1985f for both): 5396 B, djb2 1403995804, 147 lines.
  - FIX\pre-fold's KnockbackHold = FIX\orig (4149 / 3156247324 / 126).
  - FIX\pre-fold's GameplayHarness is round 3's 68883 / 272551998 / 1972 = gate\D2. It is not new-r2's (58480 / 4127043203 / 1715), so the review-fix3-correctness-r0 #5 rule holds.
  - Re-applying edits.txt's four blocks (band, type, critHit, hitText) in memory to FIX\pre-fold: each old text occurs once, and the result equals ROOT\new's GameplayHarness exactly (70716 / 2132954391 / 2019).
  - The other 16 Sources in ROOT\new = FIX\pre-fold = gate\D2\src-mirror, Config included. gate\F2 = gate\S18 = ROOT\new, file for file. gate\F0 = gate\D2. gate\F1 differs from F0 only in KnockbackHold (= ROOT\new's).
- Nothing of fix 3 lost:
  - My `diff -u FIX\pre-fold ROOT\new` has exactly 5 hunks: type Hit +3 lines; the band block -CRIT_HIT_DEADLINE; the Crit section's new helpers and comment; critHit's body; and the return table plus hitText.
  - Immunity (immunityRun/Judge/Text, MARKS.Immunity 778-872), the three Fall legs (bedWarsFall, trainingFall, skyWarsFall, the judges and fallControlFailed), the kill-credit judge (bedFallJudge: death.at >= fatal.at, cause "damage", killer = player), SpawnSafe's row tests (1444) and restoreAll/runMark are unchanged.
  - critJudge and MARKS.Crit are unchanged.
- Waits are bounded (critHit, lifted path):
  - walkNow: at most 5 x 0.15 s.
  - Settle: max(0.6, 0.55).
  - critGraceLeft: waitFor of 3 s, polled at 0.05 s; it returns at once when the grace is already spent.
  - CRIT_HIT_DELAY: 0.15 s.
  - waitFrames: deadline liftedAt + window, 0.973 s at Gravity 115, plus at most one frame.
  - Worst case per lifted hit is about 4.04 s (was 0.32). The exception is Gravity 0 (#1).
  - The grounded hit gains only one non-yielding Debug read.
- Timing fits:
  - crit-timing.mjs's figures match my own sum:
    - setup at most 5+3+15+10+10 s;
    - two pairs, each 2 x (0.75 + 0.6) plus the lifted wait;
    - closeSessions at most 5 s.
  - The Crit mark is about 12 s, plus at most 1.35 s, or plus 7.45 s if both grace waits run out. The worst case is 61.48 s, so integrate #3 (rerun with `background = true` on an MCP timeout) is right.
  - The Duels match lives at most 33.48 s of Duration 180.
  - The swing comes well after the rate gate (1 / MaxAttacksPerSecond) and the 0.5 s HitImmunity.
- Grace logic against FallService:
  - Debug returns graceLeft = max(0, GraceUntil - now) while tracked, so `graceLeft <= 0` is the exact end.
  - Inside the grace, sample() resets AirSince and PeakY at every sample (224-229), so Falling's 0.1 s air test can never pass there.
  - A lift after GraceUntil reaches a sample past GraceUntil. That sample takes the normal path, with AirSince = the last standing sample.
  - The lift (8 studs) is under TeleportStuds 20.
  - Only Spawned or a new Character restarts the grace, and neither happens in this mark.
  - There is no yield from critGraceLeft's last Debug through PivotTo, so `grace at lift` is the value at the lift.
- No yield from waitFrames' last test through `falling`, airText and CombatService.Attack. So `falling` equals waitFrames' answer, and isCrit reads the same track sample. Damage fires inside Attack, so rowsSince(since) catches only this swing's melee row.
- Control: `_Break("Crit")` makes isCrit return false (CombatService:224), and FallService.Falling is untouched.
  - The control's lifted swing now also waits for Falling. Its line should read falling=true crit=false: it fails for the crit break, not for a missed fall.
  - If it reads falling=false, the real lifted hit, with the same window and lag, cannot crit either. So a wrong-reason control can never pair with a passing real path.
- Hit and hitText:
  - Only critHit builds a Hit, and all 10 fields are set.
  - graceLeft is nil on the grounded hit, nil when untracked, and else round(graceLeft); 0 is truthy in Luau, so a spent grace prints "0.00s".
  - The format string has 8 specifiers for 8 arguments.
  - airText reads peakY/feetY only when tracked, and Debug returns both then (FallService:332-341). It prints "untracked" otherwise, so no nil reaches string.format.
- Contract 2.2 = KnockbackHold:
  - The landing needs a Heartbeat that reads Air first (leftFloor), then a later non-Air Heartbeat with elapsed >= MinHoldSeconds and root.Position.Y <= pushedFromY + LANDING_RISE_STUDS (0.5, a commented local, lines 44-46).
  - MaxHoldSeconds, Died, Destroying and Clear still end every hold.
  - With no Humanoid, the hold ends only at MaxHoldSeconds.
- Contract 2.15 Crit = GameplayHarness:
  - The grace wait matches: tracked and graceLeft <= 0, 2 + 1 s at the latest.
  - The swing timing matches: CRIT_HIT_DELAY, then the first Falling frame, at the latest PLAYER_SETTLE_SECONDS + sqrt(2 x 8 / workspace.Gravity).
  - CRIT_HIT_DEADLINE is gone, and grep finds no reference left anywhere in ROOT\new.
  - The evidence fields are `grace at lift=`, `at swing` and Hit's lifted/graceLeft/air.
  - "The judge and the grounded hit are unchanged" is true in behaviour.
  - Section 11 lists both changes. No stale 0.3 s crit timing is left in the contract.
- Switch rule: with Gameplay.Enabled false and the preview nil, nothing in the fold runs. GameplayHarness.Init returns at 1999-2001, and the new module-scope line is arithmetic on a Config row that exists. KnockbackHold.Apply is reached only through CombatService heldKnockback under kbOn (273, 294-297) and Interact's held push under `hold == true and GAMEPLAY.Enabled and GAMEPLAY.Knockback.Enabled` (1235-1239). KnockbackHold creates and connects nothing at require.
- Cross-system: fix 4's longer hold does not reach the Crit or Fall legs:
  - critHit's place() calls KnockbackHold.Clear before each hit.
  - bedWarsFall's hitBeside goes straight to dropFrom's place(), with no yield.
- Conventions:
  - Both files have `--!strict` on line 1 and `return <Module>` last.
  - Both are LF only, with no BOM and one final LF. The added lines are ASCII; GameplayHarness's 2694 non-ASCII bytes (section rules) are unchanged.
  - StyLua 2.5.2 --check is clean and Selene 0.29.0 reports 0/0/0 on both.
  - Config did not change.
  - New numbers come from Config rows or existing constants, plus the free-fall formula's 2 that dropFrom already uses.
- Not confirmed (static read only; the 13a play window shows them):
  - The server's catch-up lag for the player's root after a server PivotTo (Crit's `after=` and `at swing` values).
  - Whether the control's lifted line reads falling=true (it should, per the analysis above).
  - KnockBot, KnockPlayer and SprintHit against their bands with the new hold (physics review's open items; fix4-kh #2 and #3).
  - Luau strict type check: no luau-analyze here. The new code's types (number?, refinement on h.graceLeft, any from Debug) are ones the old and new solvers accept; Studio's Script Analysis at the apply is the check.

WAITING ON AIDEN:
- None

FIX ORDER: n/a. Both LOWs wait for the next GameplayHarness write (#2 together with integrate #4). Neither is a reason to rebuild this round's chain.

VERDICT: PASS
