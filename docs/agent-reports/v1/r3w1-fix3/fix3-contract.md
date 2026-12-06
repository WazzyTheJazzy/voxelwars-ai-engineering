=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 3 Wave 1, fix round 3 (offline, the Game Master's Workflow A2)
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704). I made no Studio call, not even a read: the task forbids it while the Game Master applies W01-W18.
Report path: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w1\fix3\reports\fix3-contract.md
Architecture: r3w1\design.md, r3w1\contract.md, r3w1\prep-report.md and the plan published-i-am-testing-rippling-moon.md ("Wave 1")
Mode: B targeted fixes (text only, contract owner)
Task: F9: bring the contract text in line with the code that was reviewed as correct. I changed text only, never code.

ROOT = C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w1

What I read first:
- reports\critic.md, review-correctness-r2.md, review-publish-r2.md, review-security-r0.md (#2), build-movement.md ("C124 at gravity 115") and luau-notes.md.
- The plan's Wave 1 section and the apply-plan part of prep-report.md (X1, K18, P0, P1, S13).
- The code each change describes, in ROOT\new:
  - FeelFx blockLook, onMining, onBlockChanged and onHit;
  - Stance onDoubleTapKey, onInputBegan and readServerStance;
  - FallService sample, tick, onHeartbeat and Init;
  - SkyWars refillOn, nextRefill and Scoreboard;
  - GameplayHarness MARK_NAMES, its constants and the Immunity mark;
  - TrainingHarness useHit, dummyDrive and the C65/C67 evidence;
  - the mirror's CutsceneProbe C59 (C59_KNOCK, C59_JUMP_READ_SECONDS 0.6, SETTLE_SECONDS 0.45) and MetaHarness C59_THROW_SLACK and C59_MIN_RISE.

This round's own work, which I read so the contract matches it:
- ROOT\new FallService. The Movement owner's F6 (fix3\reports\fix3-movement.md) gives each sample and each landing a pcall, adds WARN_REPEAT_SECONDS 30 and a per-participant warnedAt, and keeps the outer pcall(tick, now).
- ROOT\new GameplayHarness. The Tests owner's in-progress Immunity mark: MARK_NAMES has 9 names with Immunity fourth, IMMUNITY_HITS 6, IMMUNITY_MIN_GAP 0.47 and IMMUNITY_SWING_AFTER = Config.HitInvulnerability, with breakCombat("Knockback") as its control.
- ROOT\fix3\world\plan.md and its A0, I1-I3, U1-U3 and R0 chunks: the 12b rebuild.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- None. The only file I wrote is ROOT\contract.md, which is text and not a script.

FILES WRITTEN:
- ROOT\contract.md. It went from 685 to 739 lines and from 52,058 to 62,587 bytes, with sha256 c6a928adfeeac809bf57937b5f5884a4163d3eedd2d65116f5d2ce7e939f7fe7.
  - The diff against the before copy removes 23 lines and adds 77, and every changed spot is marked "fix3" (35 marks).
  - It is LF only (0 CR), with no BOM, one final LF and no other control characters.
  - Before copy and edit scripts (outside ROOT): scratchpad\fix3-contract-work\contract.before.md and apply_fix3.py, apply_fix3_b.py, apply_fix3_c.py, apply_fix3_d.py. They ran with python -I and newline="\n". Each old string had to occur exactly once, or the script stopped before writing.
- This report.

REMOTES:
- None. No remote and no payload changed. The contract's remote text (sections 2 and 5) is unchanged.

INTERFACE CONTRACT: (the changes, each marked fix3 in place)
- Section 1:
  - The Crit row says its sparks also need the Debris predicate.
  - The Debris row says it covers crit sparks.
  - The Refill row says S1 and S2 share it.
  - The Knockback row says C2's 0.5 s rides on it.
  - New "Shared rows and two strikes" list. Debris off takes C3's sparks (the damage and the HitCrit sound stay). Refill off takes S1 with S2, and the reverse. Knockback off takes C2 and the Immunity mark with C1, and the reverse. Crit off takes damage, sound and sparks, which are one requirement. Gravity off takes only C4, but KnockBot's rise band (2-4) was set at 115: at 196.2 the rise is 26² / (2 × 196.2) = 1.7. Fall and Sprint each take only their own requirement, and crits stay with Fall off.
- 2.8:
  - Every effect checks Debris, and crit sparks also check Crit.
  - Chip colour, material and transparency come from the Shared.Blocks row. An id with no row draws nothing, and no part reaches FeelFx. This is review-correctness-r2 #2's text.
- 2.10: double-tap W runs before the `processed` guard. A processed W counts unless the player is typing (`typing()`), as Stance.onDoubleTapKey does. There is a warning not to move it back.
- 2.11:
  - The grace counts from the life's first sample, and a track starts after Spawned, after a character change, or after a tick that skipped the participant.
  - Landings are dealt after the walk, and only to a live body in a Playing match.
  - New "Fault isolation" block: a pcall per sample and per landing, warnings per participant at most once every WARN_REPEAT_SECONDS (30, a log constant), the entry cleared in OnRemoving, and the outer pcall(tick, now) kept.
- 2.14: the "Refill in" line also needs `match.State == "Playing"`, as SkyWars.Scoreboard checks.
- 2.15:
  - There are 9 marks, in the order KnockBot, KnockPlayer, SprintHit, Immunity, Crit, Fall, SpawnSafe, Gravity, Refill. That is the code's MARK_NAMES order, not "Immunity ninth".
  - The Immunity mark is described as the code does it: 6 hits must land, the smallest gap must be at least 0.47, and the control is _Break("Knockback").
  - GameplayMarks counts 0 to 9, and `check C170` wants 9.
- 2.16:
  - "Unchanged" is now C65's item list and pass rule. C65 and C67 judge through the crit-aware useHit and dummyDrive.
  - The C59 note names CutsceneProbe's own blow and gravity timing as the risk.
  - This is review-publish-r2 #5 and #6's text, checked against the mirror.
- Section 4:
  - The intro names 12b.
  - New row 12b: the C124 isle rebuild. It is world data with no Source write. It runs in Edit with no play session and the preview nil, after X1 and before K18, under its own `r3w1-isles <digits>` lock, and points to ROOT\fix3\world\plan.md. The digest does not move.
  - A "Step 12b in detail" block covers what, why world data, when, the checks (C124 at 196.2, then in 13a after K18 and P1), the lock, and the rollback (its own U chunks; neither one-write rollback undoes it, and neither needs to).
  - A "Step 12b" line in "Why each prefix is safe".
  - The 13a lock sentence: the lock is held as r3w1-apply for the whole window, and test-play agents never set or clear DevPlayLock. P0, S13 and X1 refuse if the lock changes, and the fallback is the one-line preview clear.
- Section 5: GameplayMarks 0..9.
- Section 9: decision 4 says C1 and C2 share one row and the Immunity mark's control is _Break("Knockback"). Decision 7 says why the Immunity mark was added.
- New section 10: a table of every fix3 change, with its source issue.

INSTANCES CREATED:
- None

ASSETS USED:
- None

SCHEMA MODULE: N/A (no saved data changes)

FIXES APPLIED:
- #F9.1 [LOW] contract 2.8, the chip colour fallback (critic #6, review-correctness-r2 #2). VERIFIED: FeelFx.blockLook returns nil with no Blocks row, and onMining and onBlockChanged then return. The old "part's colour" text is gone.
- #F9.2 [LOW] contract 2.10, double-tap W (critic #6, review-correctness-r2 #2). VERIFIED: onInputBegan calls onDoubleTapKey(input, processed) before `if processed or hidden() or not alive()`. onDoubleTapKey refuses on `hidden() or not alive() or (processed and typing())`. The old "after its processed ... guards" text is gone.
- #F9.3 [LOW] contract 2.11, the grace (critic #6, review-correctness-r2 #2). VERIFIED: sample() sets GraceUntil = now + SpawnGraceSeconds only when it makes a new track (`not track or track.Character ~= character`). Spawned sets tracks[p] = nil, and tick drops unseen tracks. The old "after Spawned" text is gone.
- #F9.4 [LOW] contract 2.14, the Refill line (review-correctness-r2 #2). VERIFIED: Scoreboard adds the line only when `refillAt and match.State == "Playing"`. nextRefill holds the predicate, NoRefill and Released.
- #F9.5 [LOW] contract section 4, 13a, the lock sentence (review-publish-r2 #3). VERIFIED: the text matches prep-report.md:339. The new bullet names r3w1-apply and says test-play agents never set or clear DevPlayLock.
- #F9.6 [MEDIUM] contract section 4, row 12b (critic #1, review-publish-r2 #4). VERIFIED against ROOT\fix3\world\plan.md:
  - the order runs between X1 and K18, with no play session and GameplayPreview nil;
  - A0 claims "r3w1-isles <os.time>" and refuses on any other lock, and R0 releases it;
  - I1-I3 each refuse unless the set reads FROM, and roll back on failure;
  - U1-U3 undo;
  - each call checks that the script digest is unchanged;
  - C124 reruns at 196.2 and in 13a after K18 and P1.
- #F9.7 [LOW] contract 2.16, C65 and C59 (review-publish-r2 #5, #6). VERIFIED:
  - TrainingHarness adds `crits=` only on a crit (lines 1104, 1151, 1322, 1472).
  - CutsceneProbe:1111 sets `root.AssemblyLinearVelocity = C59_KNOCK` directly. Its read windows are 0.6 s and SETTLE 0.45 s.
  - At 115 a jump lasts 2·sqrt(2·4.3/115) = 0.55 s, a 3-stud step-off takes sqrt(6/115) = 0.23 s, and the rise is 676/230 = 2.9.
- #F9.8 [LOW] contract section 1, the shared switches (critic #5). VERIFIED:
  - FeelFx.onHit returns on `not debrisOn()` before its Crit check.
  - ClientMain requires FeelFx only under Debris.
  - SkyWars rollGuarantee uses refillOn.
  - CombatService immunity is `if kbOn then HitImmunity else HitInvulnerability`.
  - FallService samples while Fall or Crit is on.
- #F9.9 [LOW] the Immunity mark (9 marks) and FallService's per-participant pcall. VERIFIED against ROOT\new as it stood when this report was written:
  - GameplayHarness: MARK_NAMES has 9 entries with Immunity fourth, IMMUNITY_HITS 6, IMMUNITY_MIN_GAP 0.47, and the control `breakCombat("Knockback", true)`.
  - FallService:
    - `pcall(sample, match, p, now, params, landings)` at :259;
    - `pcall(dealFall, p, landing.Damage)` at :278, with dealFall making the five-argument Damage call;
    - WARN_REPEAT_SECONDS 30 at :73;
    - `warnedAt[p] = nil` in OnRemoving at :369.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
  No script written. contract.md was read back after every pass: 739 lines, 0 CR, no BOM, one final LF, and the ROOT\ paths keep their backslashes.
- [x] Remote cross-reference: no remote or payload text changed (R1)
- [x] Purchase-finished handlers: none touched (R2); ProcessReceipt assignments in place: 0 added
- [x] Every handler: no handler touched (E5, R3)
- [x] DataStore: none (E4); SCHEMA_VERSION = N/A
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2). Text only.
- [ ] Instances proved with search_game_tree / inspect_instance
  Not applicable. The task forbids every Studio call, and I created no instance.
- [ ] get_console_output clean
  Not applicable. I made no Studio call.
- [x] StyLua and Selene. I changed no Luau file, so there was nothing to format or lint. ROOT\new\ReplicatedStorage\Shared\Config.luau, ROOT\new-r2 and ROOT\apply\calls are untouched.
- [x] The repo is untouched (`git status --short` is empty), and nothing was committed.

ISSUES:
#1 [LOW]: The Immunity, Fall and SpawnSafe text was written against Tests-owner code still in progress
Location: ROOT\contract.md 2.15; ROOT\new\ServerStorage\VoxelTest\GameplayHarness.luau
Expected: the contract describes the reviewed GameplayHarness.   Actual: when I wrote 2.15, the Tests owner had not yet filed a fix3 report. I matched the file as it stood (9 marks, Immunity fourth, IMMUNITY_HITS 6, IMMUNITY_MIN_GAP 0.47, _Break("Knockback")).
Impact: documentation only. If the Tests owner changes the order or the constants before review, 2.15 drifts again.
Fix: Game Master: after the Tests owner reports, diff 2.15's Immunity bullet against MARK_NAMES and the IMMUNITY_* constants. The Fall and SpawnSafe legs that also changed this round (each now reads its mode's row) need no contract text: 2.15 names only their controls, and those are unchanged.

#2 [LOW]: 2.10's sprint-end text is a little behind the code (not in this round's list, so left as is)
Location: ROOT\contract.md 2.10 "Sprint ends with the server's"; ROOT\new Stance.luau readServerStance (:263-277) and onHeartbeat (:292-295)
Expected: the text names every condition.   Actual: the code also needs `lastSent == "Sprint"` and a remembered serverStance of Sprint. It reads the attribute on its change and also each Heartbeat, and stanceWatch is disconnected in onCharacter. The contract names only the change signal and "sprinting is true".
Impact: none at run time. review-correctness-r2 explains why `lastSent` is there (our own Walk echo can never end a sprint we asked for again). A fixer who "restored" the contract text would drop that guard.
Fix: contract owner, at the next contract touch, replace the first bullet with: "While the Knockback predicate holds, the attribute going from Sprint to Walk, while local `sprinting` is true and the last stance sent was Sprint, sets `sprinting = false`. It is read on the attribute's change and on each Heartbeat before `sendLatest`."

#3 [LOW]: 12b names chunk files another owner wrote this round
Location: ROOT\contract.md section 4, row 12b and "Step 12b in detail"
Expected / Actual: the row points at ROOT\fix3\world\plan.md for the calls, rows and files, and names only the lock value (`r3w1-isles <digits>`) and the X1-to-K18 window. Those are what the 13a lock text depends on.
Impact: if the world-builder renames a chunk or the lock, plan.md stays the authority, but the lock text here would need the same edit.
Fix: Game Master: if fix3-world review changes the lock value, change it in 12b too.

WAITING ON AIDEN:
- None

TOTAL: 0 scripts, 0 lines (1 text file: ROOT\contract.md, 739 lines)
READY FOR REVIEW
