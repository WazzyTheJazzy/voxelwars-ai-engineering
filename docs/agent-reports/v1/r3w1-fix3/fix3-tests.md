=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 3 Wave 1, fix round 3 (offline, the Game Master's Workflow A2), Tests owner
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704). NOT USED: no Studio call of any kind, as the task requires (the Game Master is applying W01-W18 now).
Report path: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w1\fix3\reports\fix3-tests.md
Architecture: ROOT\design.md, ROOT\contract.md (2.15, 2.16, 4), ROOT\prep-report.md, and the plan C:\Users\aiden\.claude\plans\published-i-am-testing-rippling-moon.md ("Wave 1", "Containment", "Verification")
Mode: B targeted fixes
Task: Fix C170 in GameplayHarness: F2 (fallJudge's kill credit), F3 (SpawnSafe rowsOn), F4 (a ninth mark, Immunity), F5 (Fall legs in Training and Sky Wars, each checking its FallDamage row first).

ROOT = C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w1
FIX = ROOT\fix3

Read first: critic.md, review-correctness-r2.md, review-publish-r2.md, review-security-r0.md, build-movement.md ("C124 at gravity 115"), tests.md, luau-notes.md, the contract's 2.15/2.16/4, and the plan's Wave 1, Containment and Verification sections. GameplayHarness (1714 lines), FallService (332) and CombatService (528) were read in full in ROOT\new. Also read in the mirror: Modes/Training, Modes/Duels, TrainingService, Kit (Island, Cage, RemoveCells), MatchService (StandOn, GetTeam, Start's spawn order), CharacterService (TakeDeathCause), Grid.ToCell and ArenaHarness's reach code. In ROOT\new: Modes/SkyWars and the Config rows used.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- ServerStorage.VoxelTest.GameplayHarness (ModuleScript, 1714 -> 1971 lines) — F2-F5: the Fall judge's kill credit, SpawnSafe's rows, a ninth mark Immunity, and Fall legs in Training and Sky Wars plus Duels' row. [rewrite of the Fall section; surgical elsewhere]
  - File: ROOT\new\ServerStorage\VoxelTest\GameplayHarness.luau
  - Before (= ROOT\new-r2, the applied S18 state): 58,480 bytes, djb2 4127043203, sha1 ccebbd70ff6e
  - After: 68,883 bytes (67,087 characters), djb2 272551998, sha1 e6df150bd524. The apply chain's split-line count is 1972 (1971 lines plus the final LF).
  - The diff against ROOT\new-r2 is FIX\tests\diffs\GameplayHarness.diff (+308 -69).
- ServerStorage.VoxelTest.ArenaHarness — NOT changed, and no orig\ was added. The task allows that change only if the world owner reports that C124 uses a constant gravity, and no such issue exists. ArenaHarness.reachOf already reads `local g = workspace.Gravity` (mirror ArenaHarness.luau:530), so C124 follows whatever Main writes.
- Not touched: ROOT\new-r2, ROOT\apply\calls, ROOT\new\ReplicatedStorage\Shared\Config.luau, every other ROOT\new file, and the repo. Nothing was staged under FIX\repo.

REMOTES:
- None. No remote was added, removed or changed. The harness is reached only through the Studio-only BindableFunction ServerStorage.VoxelTest.HarnessCall.

INTERFACE CONTRACT: (mode B)
- N/A. Every name used is one the contract or the live code already has:
  - CombatService.Attack and _Break("Knockback");
  - FallService.Debug and _Break("Fall");
  - MatchEvents "Damage" and "Death" { victim, killer, cause };
  - CharacterService.TakeDeathCause's "damage" / "void";
  - match:GetTeam, StandOn and Arena.OriginCell; Grid.ToCell;
  - TrainingService.StartArena and match.Data.Dummies[i].{ Bot, Home };
  - SkyWars match.Data.Released and team.Data.Spawn.
- Config rows read (all present in ROOT\new Config.luau):
  - HitInvulnerability 0.45 and Gameplay.HitImmunity 0.5;
  - Modes.BedWars/SkyWars/Duels.FallDamage (:975, :1134, :1179) and Training.FallDamage (:790);
  - Modes.SkyWars.MinPlayers 2 and CageTime 5.
- The contract text needs an update for the ninth mark (ISSUES #1).

INSTANCES CREATED:
- None in Studio (offline).
- At run time, while a command runs, only the harness's own matches: Duels for Immunity; Bed Wars, Training and Sky Wars for Fall. Each is closed before the mark answers, as before.

ASSETS USED:
- None

SCHEMA MODULE: N/A (no saved data touched)

FIXES APPLIED:
- #F2 [LOW] (review-correctness-r2 #1) ServerStorage.VoxelTest.GameplayHarness — bedFallJudge (:1058) now also requires the following of the lethal 25-block drop: exactly one "fall" hit (`#lethal == 1`), with no attacker (`fatal.attacker == nil`), a death at or after that hit (`death.at >= fatal.at`), a death cause of "damage" (`death.cause == DAMAGE_CAUSE`, never "void"), and the player as killer. A void kill (no fall hit on the lethal drop, or cause "void"), a second fall hit, an attacker on the hit, or a death before it all FAIL. The control still fails: under `_Break("Fall")` the lethal drop makes no fall hit. — VERIFIED: read back at :1058-1071; this is the reviewer's replacement plus the cause test; StyLua --check exit 0, Selene 0/0.
- #F3 [LOW] (review-publish-r2 #2) GameplayHarness — MARKS.SpawnSafe (:1397) is the reviewer's block, verbatim: `local rowsOn = Config.Modes.SkyWars.FallDamage == true and Config.Training.FallDamage == true` and `local pass = rowsOn and liftSafe(bed.lift) ...`. A false Sky Wars or Training row now fails the mark instead of passing it vacuously. The evidence prints each row ("row on" / "row OFF"). The Bed Wars row needs no test here: SpawnSafe's control lifts in Bed Wars and must deal damage, so a false Bed Wars row already fails it. — VERIFIED: read back at :1395-1408 and in the evidence format.
- #F4 [LOW] (critic #3, the C2 row) GameplayHarness — a ninth mark, Immunity (:770-870), measured on a bot.
  - Set-up: duelsWithPlayer; the player stands on LANE_FROM and the bot on LANE_TO, both settled.
  - The player swings with CombatService.Attack until IMMUNITY_HITS (6) have landed. The first swing is at once. Each later one starts at the first frame at least IMMUNITY_SWING_AFTER (= Config.HitInvulnerability, 0.45) after the last hit that landed, and repeats every frame until one lands. After each hit the bot is put back on its spot, healed and with no hold, so every swing is in reach.
  - Pass: 6 hits land, each within IMMUNITY_NEXT_SECONDS (1 s) of the one before, and the smallest of the 5 gaps is >= IMMUNITY_MIN_GAP (0.47).
  - Why the control fails (CombatService.attack, read in full): under `_Break("Knockback", true)` the immunity is HitInvulnerability, 0.45. The swing at the first frame past 0.45 then lands, and each gap reads 0.45 to 0.467 at 60 Hz, under 0.47.
  - Why the real path passes: with HitImmunity 0.5 that swing is refused "invulnerable". It also sets the rate gate (attackLog is written before the immunity test), so the next swing lands about 0.53-0.57 s after the last.
  - Each landing time is read after Attack returns, so it is never earlier than CombatService's own os.clock for that hit. The next swing is therefore never inside the control's 0.45.
  - Bands at the top of the file: IMMUNITY_MIN_GAP 0.47 and IMMUNITY_HITS 6 (Bands block, :112-116); IMMUNITY_SWING_AFTER and IMMUNITY_NEXT_SECONDS (timing block, :183-187).
  - MARK_NAMES lists Immunity after SprintHit (:135-145), so tally() and GameplayMarks count it: 0 to 9, and `check C170` wants 9 of 9 (`passed == #MARK_NAMES`). restoreAll already switches the Knockback control off.
  - The evidence gives every gap to 1 ms, the smallest gap, and the refusals by reason (invulnerable, rate, ...) for both runs.
  — VERIFIED: read back at :770-870 and :135-145; StyLua and Selene clean.
- #F5 [LOW] (critic #4, the C5 row) GameplayHarness — the Fall mark (:967-1229) now runs three drop legs in each run, control and real. Each leg is in its own match, and each leg's judge reads its FallDamage row first:
  - Bed Wars (bedWarsFall): the existing drops, unchanged in meaning (7 blocks: one fall hit of 20 with no attacker; then the player's hit and the 25-block lethal drop), plus #F2's judge. Row Modes.BedWars.FallDamage.
  - Training (trainingFall): TrainingService.StartArena, as SpawnSafe starts it. The first dummy (standing, its grace spent) is dropped 7 blocks at its own post, dummy.Home: exactly one fall hit of 20 with no attacker. Armour is ignored for falls, so the Chain to Diamond dummies would read 20 too. Row Config.Training.FallDamage. With Polish off there is no Training arena, so the leg reads "skipped", but its row is still required.
  - Sky Wars (skyWarsFall): it is practical in one run, so it is done for real, not the fallback. A Sky Wars match of idle bots (Modes.SkyWars.MinPlayers). It waits for match.Data.Released (CageTime + slack) and the bot's spent grace. Then the bot is dropped 7 blocks onto its own island's top under its removed cage (islandStand: StandOn(cell X, SKY_ISLAND_TOP 0, cell Z)): exactly one fall hit of 20 with no attacker. Row Modes.SkyWars.FallDamage.
  - Duels: no drop. It is a flat floor, and the task names only Training and Sky Wars. Its row Modes.Duels.FallDamage must be true for the mark to pass, which is the fallback's "assert the mode row" for Duels. The FallService predicate is proven by the three real drops.
  - dropFrom now takes the body and its stand CFrame. Its steps are byte-for-byte the old ones: place, settle, the floor ray, the clear-column assert, the 0.25 s pin, release, then read the fall hits. teamSpawn gives Bed Wars its old stand.
  - awaitGraceEnd is the old grace wait, now asserted, so an unended grace fails the mark with its own message.
  - startTraining is the old Training start, moved into a helper that SpawnSafe's trainingSpawns also calls (same order: toLobby, `since`, start).
  - The control (`_Break("Fall")`) counts as failed only if every measured leg failed (fallControlFailed): Bed Wars, Training unless skipped, and Sky Wars. Each leg therefore proves on its own that it can see fall damage.
  - The evidence starts with the four rows (on/OFF) and gives each leg's drop text.
  — VERIFIED: read back at :967-1229; the clear-column assert guards each new column at run time. Statically, the Training dummy cells (-6..6, 0, -4) have nothing above them (Backstop at z -6, mine row at z 7, kiosks at z 1), and a Sky Wars island centre is clear once Kit.RemoveCells takes the cage. The tree and the chest are 2 cells off the centre.

## Studio command sequence for the Game Master (C170 now has 9 marks)

Prerequisites (unchanged): the Wave 1 writes are applied and proven, including this file's replace (ISSUES #2). Then 13a under DevPlayLock: `ReplicatedStorage:SetAttribute("GameplayPreview", true)` is read back true, and a new play session starts. Every line below is a Server chunk:

```lua
return game:GetService("ServerStorage").VoxelTest.HarnessCall:Invoke("<command>", <args>)
```

`H(c, a)` means that chunk. Never require a game module in a Server chunk.

C170 (one mark per call, in this order):
1. `H("ping", {})`: expect `templateReady = true` and `players = 1`.
2. `H("t170Mark", {mark = "KnockBot"})`, about 10 s.
3. `H("t170Mark", {mark = "KnockPlayer"})`, about 10 s.
4. `H("t170Mark", {mark = "SprintHit"})`, about 15 s.
5. `H("t170Mark", {mark = "Immunity"})`, about 12 s.
   - Pass reads "6 of 6 landed" with every gap about 0.53-0.57.
   - The control reads gaps about 0.45-0.47, smallest under 0.47.
6. `H("t170Mark", {mark = "Crit"})`, about 12 s.
7. `H("t170Mark", {mark = "Fall", background = true})`, about 80-100 s (two runs of Bed Wars, Training and Sky Wars, with the cages' 5 s in each). Poll `H("check", {id = "C170"})` every 10 s until Fall no longer reads "running".
8. `H("t170Mark", {mark = "SpawnSafe", background = true})`, about 45 s. Poll as in step 7.
9. `H("t170Mark", {mark = "Gravity"})`, about 8 s.
10. `H("t170Mark", {mark = "Refill", background = true})`, about 45 s. Poll as in step 7.
11. `H("check", {id = "C170"})`: expect `pass = true` and evidence "GameplayMarks 9 of 9". `return game.ServerStorage.VoxelTest:GetAttribute("GameplayMarks")` must read 9.

Notes:
- Each t170Mark answers `{ ok, mark, pass, controlFailed, evidence, marks, seconds }`. A second command while one runs answers "busy".
- If any call times out at the MCP, re-run that mark with `background = true` and poll check C170. The mark's result is stored either way.
- Fall's evidence starts "rows Bed Wars on, Training on, Sky Wars on, Duels on". A row reading OFF fails the mark by design.
- The Immunity mark makes critic #3's 13a reading line (C56's smallestGap >= 0.47) redundant. Keep it only as corroboration.
- Tuning (tKnockSweep), the crit-aware pins and the reruns are unchanged from tests.md. A retune of Knockback.Horizontal, Vertical or SprintBonus does not touch Immunity. A Config change to HitImmunity or HitInvulnerability does, so re-run Immunity after one.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
  - Read back: the header, the bands, Immunity :770-870, Fall :967-1229 and SpawnSafe :1378-1431.
  - 1971 lines (wc -l), 68,883 bytes, 67,087 characters (under 200,000).
  - Line 1 is `--!strict`, and the file ends `return GameplayHarness` and a final LF.
  - 0 CR bytes, no BOM (FIX\tests\ident.mjs).
- [x] Remote cross-reference: no remote touched (R1 N/A)
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 0 (none in this file; none added)
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3)
  - No new handler. t170Mark still checks the mark name against MARKS (Immunity included) and refuses while busy.
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = N/A (no DataStore call)
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2)
  - New tunables are UPPER_SNAKE constants at the top of the file: IMMUNITY_MIN_GAP, IMMUNITY_HITS, IMMUNITY_SWING_AFTER, IMMUNITY_NEXT_SECONDS, DAMAGE_CAUSE, SKY_ISLAND_TOP.
  - A precise grep finds no bare wait(, spawn(, delay(, loadstring, TODO or FIXME.
- [ ] Instances proved with search_game_tree / inspect_instance
  Offline task with no Studio call allowed. The Game Master proves the replace write (ISSUES #2).
- [ ] get_console_output clean
  Not run: no Studio call and no play session, by the task's rules.
- [x] StyLua and Selene
  - StyLua 2.5.2 and Selene 0.29.0 from T-Interactive\pipeline\vendor, with games\voxelwars\stylua.toml and selene.toml (std roblox). Lint copy: FIX\tests\lint\src, byte-equal (cmp) to ROOT\new.
  - `stylua --check`: exit 0. Selene: 0 errors, 0 warnings, 0 parse errors.
  - The controls were live in the same run: a mis-formatted file made StyLua exit 1, an undefined global gave Selene 1 error, and an unused local gave Selene 1 warning.
- [x] Switch rule: with Config.Gameplay.Enabled false, GameplayHarness.Init returns before Extend, as before, so no mark, check or command exists and the place behaves as v757.
  - The new module-scope locals are constants only. IMMUNITY_SWING_AFTER reads Config.HitInvulnerability once, and nothing is connected.
- [x] Digest arithmetic, from the gate's frozen manifests (FIX\tests\s18-plus.mjs):
  - S0 reads 155 / 2423447168 and the applied S18 reads 159 / 1506002480, both as in the reviewed chain. The S18 GameplayHarness row equals ROOT\new-r2's.
  - S18 with only this file replaced reads 159 / 2509967134.
  - The repo mirror's manifest was not used: it already holds rows from the Game Master's apply.
- [ ] Luau strict type check
  No luau-analyze is on this machine. Checked by hand:
  - the Modes rows read statically (BedWars, SkyWars, Duels .FallDamage and SkyWars.MinPlayers) exist in an uncast `Modes` table;
  - optionals are refined before use (`smallest`, `fatal` after `#lethal == 1`, `dummy` after its assert).

ISSUES:
#1 [LOW]: The contract's 2.15 still describes eight marks
Location: ROOT\contract.md 2.15 ("Marks. In this order: ...", "a number from 0 to 8", the Controls table, "check C170 ... passes when GameplayMarks is 8") and 5 (the GameplayMarks row, if it states a range)
Expected: the contract says what the harness does.   Actual: the harness has nine marks, with Immunity after SprintHit, GameplayMarks counts 0 to 9, and check C170 wants 9. The Fall row asserts all three drop legs plus Duels' row, under the same control.
Impact: documentation only. A reader briefed from the contract alone would expect "8 of 8".
Fix: contract owner. In 2.15:
- the order becomes `KnockBot, KnockPlayer, SprintHit, Immunity, Crit, Fall, SpawnSafe, Gravity, Refill`;
- "0 to 8" becomes "0 to 9", and "is 8" becomes "is 9";
- the Controls table's first row becomes "KnockBot, KnockPlayer, SprintHit, Immunity | CombatService._Break("Knockback", true)".
The plan's C170 table can gain the row "Immunity | the smallest gap between two hits that land on one bot is at least 0.47 s".

#2 [MEDIUM]: Studio holds the round-2 GameplayHarness, so this fix needs its own replace write after S18
Location: ServerStorage.VoxelTest.GameplayHarness. W05 creates it from ROOT\apply\calls with the new-r2 Source (58,480 / 4127043203).
Expected: the reviewed fix-round-3 Source is in Studio before C170 runs.   Actual: the apply in progress writes the round-2 Source, and ROOT\new-r2 and ROOT\apply\calls stay untouched, as the task requires.
Impact: C170 run on the round-2 harness has 8 marks and the old Fall judge.
Fix: Game Master (integrate). After review, add one replace write after S18 with these values:
- before: 58,480 bytes / djb2 4127043203;
- after: 68,883 bytes / djb2 272551998, from ROOT\new\ServerStorage\VoxelTest\GameplayHarness.luau;
- post-state 159 / 2509967134, if no other file in this round changes;
- the chain's split-line count is 1972 (1971 lines plus the final LF);
- the rollback is the new-r2 Source.
The file is Studio-only behind Init's switch test, so the write is safe at every prefix. 67,087 characters fits one Source write under 200,000, though the transport may page it as W05 did.

#3 [LOW]: Immunity's control assumes the server steps at about 60 Hz
Location: GameplayHarness immunityRun; IMMUNITY_MIN_GAP 0.47 against Config.HitInvulnerability 0.45
Expected: under the control the swing lands within one frame past 0.45.   Actual: a 60 Hz frame is 0.0167 s, so a gap reads 0.450-0.467. A frame longer than 20 ms reads over 0.47 for that gap.
Impact: the mark takes the smallest of 5 gaps, so only a server hitching on every swing would read the control as passing. That would fail the mark (a false FAIL, never a false PASS). The real path cannot read under 0.5 either way, because CombatService refuses it.
Fix: Game Master, only if the control ever reads "smallest 0.47x". Re-run the mark with Studio's display awake (see the memory note on render and Heartbeat). Do not move IMMUNITY_MIN_GAP below 0.46 without a Tests-owner change.

#4 [LOW]: SKY_ISLAND_TOP mirrors SkyWars.Build's island height
Location: GameplayHarness :153 and islandStand; ROOT\new\ServerScriptService\Server\Modes\SkyWars.luau:303 (`Kit.Island(match, p.X, 0, p.Z, ...)`) and :323 (the cage at y 3)
Expected / Actual: the harness stands the Sky Wars bot on local cell y 0 at its spawn's X and Z.
- If a later change moves the islands, dropFrom's floor and clear-column asserts fail the mark with a named reason ("no floor under the bot's stand" or "the drop column is blocked at ..."), never a vacuous pass.
- The cage drop at release (3 blocks) still deals nothing; SpawnSafe measures that.
Impact: none today.
Fix: none. Recorded for the Sky Wars owner: a change to island heights also changes this constant.

#5 [LOW]: Fall now takes about 80-100 s and must run in the background
Location: GameplayHarness MARKS.Fall (each run starts Bed Wars, Training and Sky Wars matches of its own)
Expected / Actual: before this fix, Fall shared one Bed Wars match between control and real, at about 20 s. Now each run starts its own three matches, because the player cannot be in Bed Wars and Training at once.
Impact: a synchronous t170Mark Fall call would outlast the MCP call.
Fix: none in code. The command sequence above runs Fall with `background = true`.

#6 [LOW]: The plan's Verification and C170 table name eight marks
Location: C:\Users\aiden\.claude\plans\published-i-am-testing-rippling-moon.md, "C170 (new GameplayHarness ...)" table and Verification step 4
Expected / Actual: the table has no Immunity row. The Fall row reads "A 7-block drop deals 20 with no attacker" for Bed Wars only.
Impact: documentation only.
Fix: Game Master (plan owner). Add the Immunity row, and widen Fall's row to "in Bed Wars, Training and Sky Wars (after the cages open); Duels' row".

WAITING ON AIDEN:
- None

TOTAL: 1 script, 1971 lines (GameplayHarness; ArenaHarness unchanged)
READY FOR REVIEW
