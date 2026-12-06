=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 3 Wave 1 (offline prep, the Game Master's Workflow A), Tests owner
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704). READ ONLY: no Studio call was made; the mirror equals Studio (155 scripts, digest 2423447168, live v757)
Report path: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w1\reports\tests.md
Architecture: r3w1\design.md ("Tests"), the plan's "Wave 1: the fight and the fall" (C170 table), r3w1\contract.md (sections 0, 1, 2.2, 2.4, 2.11, 2.14, 2.15, 2.16, 5)
Mode: E cross-cutting (one new harness module plus four harness pins; offline, full new Sources in ROOT\new, nothing written to Studio, the repo or the mirror)
Task: Write GameplayHarness (C170) with fail-first controls and tKnockSweep, plug it into MetaHarness, and make the exact-damage pins crit-aware.

ROOT = C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w1

SCRIPTS CREATED:
- ServerStorage.VoxelTest.GameplayHarness (ModuleScript, 1714 lines, 58,480 bytes / 56,814 chars, sha1 ccebbd70ff6e) — C170's eight marks, each running its control first, t170Mark, tKnockSweep and check C170. File: ROOT\new\ServerStorage\VoxelTest\GameplayHarness.luau. Its module scope creates and connects nothing. Init returns at once while Config.Gameplay.Enabled is false.

SCRIPTS MODIFIED:
(Each orig is in ROOT\orig and is byte-identical to the mirror (`cmp`). Each full new Source is in ROOT\new. `diff orig new` shows only the hunks below; every other line is byte-identical.)
- ServerStorage.VoxelTest.AudioHarness (ModuleScript, 468 -> 478 lines, 15,473 bytes, sha1 2c2ac82cb608) [surgical, 2 hunks]
  - The Damage log row gains `crit = true` on a crit only; a plain hit adds no key.
  - aDamageCheck (C108Damage) expects `item damage x Crit.Multiplier x (1 - armour)` on a crit. Its fail line ends " (crit)" on a crit. It answers `crits = n` only when n > 0.
- ServerStorage.VoxelTest.BotHarness (ModuleScript, 3139 -> 3163 lines, 100,909 bytes, sha1 127f62477ab4) [surgical]
  - The damage log (subscribe) carries `crit = e.crit`, which is nil, so absent, on a plain hit.
  - New locals `meleeDealt(e)` (MELEE_DEALT, or x Multiplier when e.crit) and `critNote(hits)` ("" with no crit).
  - C02 and C04 compare `dealt` with `meleeDealt(e)`, and their evidence gains " (crits=n at 27.0)" only when a crit was among the hits.
- ServerStorage.VoxelTest.TrainingHarness (ModuleScript, 4832 -> 4876 lines, 161,407 bytes / 159,187 chars, sha1 c5c41c1d79b5) [surgical]
  - `INVULNERABLE_WAIT` (HitInvulnerability + 0.05, read once) becomes `invulnerableWait()`. It is Gameplay.HitImmunity + 0.05 while `Config.Gameplay.Enabled and Config.Gameplay.Knockback.Enabled`, else HitInvulnerability + 0.05, read at each wait (contract 2.16 "Waits"). With the switch off it is 0.50, as today.
  - The 5 users change: killDummy, useHit, dummyDrive (x2), meterDrive.
  - `damageSince` answers `(total, crits)`. Every caller that used one value still gets the total.
  - New `critScale(crits)` gives Multiplier on a crit, else 1. A crit-free `want` is the same float as before (x 1).
  - `useHit` expects x Multiplier on a crit, returns `(fault?, crit)`, and its fail text ends " (crit)" on a crit. itemDrive counts `row.crits`, and C65's evidence adds "crits=n" only then.
  - `dummyDrive` expects x Multiplier on a crit, keeps the crit tiers in `row.crits`, and its fault text ends " (crit)". C67's evidence adds " crits=<tiers>" only then.
- ServerStorage.VoxelTest.MetaHarness (ModuleScript, 4889 -> 4903 lines, 158,612 bytes / 157,873 chars, sha1 d52cac15a70d) [surgical]
  - Two header lines naming GameplayHarness.
  - The guarded loader block after LootHarness's: FindFirstChild, IsA("ModuleScript"), pcall Init({ Evidence, Mark }), and a warn on failure. It is FeelHarness's shape.
- Final sizes (contract 0.8, under 200,000): MetaHarness 158,612 bytes (157,873 chars); TrainingHarness 161,407 bytes (159,187 chars).

REMOTES:
- None. No remote was added, removed or changed. The harness reaches the server only through the existing Studio-only BindableFunction ServerStorage.VoxelTest.HarnessCall, which clients cannot reach.
- The harness drives the real server paths that bots use, as TrainingHarness does: CombatService.Attack, StanceService.Request (RateLimiter included), SkyWars.OpenChest, MatchService.Start and TrainingService.StartArena.

INTERFACE CONTRACT:
- Attributes: `ServerStorage.VoxelTest` GameplayMarks (number 0..8). GameplayHarness is its one writer: 0 at Init, then the tally after each mark and each check. Readers: the Game Master and check C170.
- Names used exactly as the contract gives them (none invented):
  - Combat: CombatService._Break("Knockback" | "Crit", on); CombatService.Attack; the "Damage" payload's `crit`.
  - Fall: FallService.Falling(p); FallService.Debug(p) `{ tracked, airborne, graceLeft }`; FallService._Break("Fall" | "Grace", on).
  - KnockbackHold.Held(root) and KnockbackHold.Clear(root).
  - Sky Wars: SkyWars._RollLoot(match, index); SkyWars.OpenChest; Chest.Island; match.Data.RefillAt / NoRefill / Released; MatchEvents "ChestsRefilled" `{ match, refill, reopened }`.
  - MatchEvents "Spawned" `{ match, participant }` and "Death" `{ victim, killer, cause }`.
  - Modes.SkyWars.Guarantee and Items[*].Kind "Sword" / "Block".
- Config keys read:
  - Gameplay.Enabled, HitImmunity
  - Gameplay.Knockback.{Enabled, Horizontal, Vertical, SprintBonus}. tKnockSweep writes these three and restores them.
  - Gameplay.Crit.Multiplier
  - Gameplay.Fall.{SafeBlocks, SpawnGraceSeconds, SampleSeconds, RayUpStuds, RayDownStuds}
  - Gameplay.Gravity.Value
  - HitInvulnerability, BLOCK, Stance.Attribute, Meta.Remote.Gaps.Move_Stance, Bots.Harness.{StartWaitSeconds, LobbyWaitSeconds}
  - Modes.SkyWars.{CageTime, Guarantee}, Modes.BedWars.RespawnTime, Match.TickInterval, IsStudio
  - All of them exist in ROOT\new Config.luau; none was requested.
- Authority: unchanged. The harness only calls server functions from a Studio BindableFunction. Every outcome it judges is the server's own decision, read back from MatchEvents.
- Bands (UPPER_SNAKE, top of GameplayHarness), from design.md:
  - KNOCK_BOT_TRAVEL {6,11}, KNOCK_BOT_RISE {2,4}, KNOCK_PLAYER_TRAVEL {6,11}
  - SPRINT_TRAVEL {12,19}, SPRINT_MIN_EXTRA 4
  - CRIT_LIFT_STUDS 8, CRIT_HIT_DELAY 0.15, CRIT_HIT_DEADLINE 0.3
  - FALL_DROP_BLOCKS 7, FALL_DROP_DAMAGE 20, FALL_LETHAL_BLOCKS 25
  - SPAWN_LIFT_EXTRA_BLOCKS 2, SPAWN_WATCH_SECONDS 3
  - JUMP_AIRTIME {0.5,0.6}, STEP_BLOCKS 1, CONTROL_GRAVITY 196.2
  - REFILL_TIMES {12,24}, REFILL_ROLLS 20

INSTANCES CREATED:
- None in Studio (offline).
- At run time, only while a command runs:
  - harness matches (MatchService.Start, Source "harness"; Training through TrainingService.StartArena), with their arenas and bots;
  - MatchEvents listeners (Damage, Death, Spawned, ChestsRefilled).
- Every command closes its matches (its bots are released by Close), disconnects its listeners, switches every control off and puts the swept rows and workspace.Gravity back before it answers.

ASSETS USED:
- None

SCHEMA MODULE: N/A (no saved data touched; harness matches pay nothing: Source "harness" without Data.Meta)

FIXES APPLIED:
- N/A

## How each C170 mark runs (control first, then real; the same judge for both)

| Mark | Where | Control (must FAIL) | Real (must PASS) |
|---|---|---|---|
| KnockBot | Duels, player + 1 idle bot, a lane from local cell (-11,0,0) toward +x | `CombatService._Break("Knockback", true)`: the plain throw is the build before Wave 1's | The player's hit (CombatService.Attack). The bot's flat travel after 1.2 s is in KNOCK_BOT_TRAVEL, and its root's rise is in KNOCK_BOT_RISE. Evidence also logs `held` (KnockbackHold.Held right after the hit) |
| KnockPlayer | Duels, same lane, bot attacks | the same _Break: one-argument Combat_Knockback, so the client sets the velocity as today | The idle player's replicated root travels KNOCK_PLAYER_TRAVEL |
| SprintHit | Duels | the same _Break | A walk throw, then Sprint set through StanceService.Request and the hit in the same frame. The sprint throw is in SPRINT_TRAVEL and at least SPRINT_MIN_EXTRA past the walk throw, and the attacker's Stance is Walk right after the hit |
| Crit | Duels | `CombatService._Break("Crit", true)` | A grounded hit is no crit. The player is lifted 8 studs and swings at least 0.15 s later, as soon as FallService.Falling(p) is true and by 0.3 s at the latest. That hit has crit = true and deals grounded x Crit.Multiplier (+-0.01) |
| Fall | Bed Wars, player + 1 idle bot, after the bot's grace | `FallService._Break("Fall", true)` | 1. The bot is pinned with its feet exactly 7 blocks over its spawn floor (re-pivoted every frame for 0.25 s, at rest, so the sampler's peak is exact; movement issue #4) and released. It takes exactly one "fall" hit of 20 with attacker nil. 2. The player hits it beside the player, then it is pinned 25 blocks up and dropped. A Death arrives with killer = player |
| SpawnSafe | Bed Wars, Sky Wars, Training | `FallService._Break("Grace", true)`: a fresh bot lifted (3 + 2) blocks at its first standing sample, inside the grace window, must take fall damage | No fall damage in any of these: Bed Wars start (with the same lift inside the grace, which must land while graceLeft exceeds its fall time) and the respawn of both the player and the bot; Sky Wars start through cage release + 3 s; Training's start (StartArena) + 3 s and TrainingHarness's moves (each dummy to Home, the player by its standNear formula, back to Spawn). The control's result is judged by "the lift dealt damage" |
| Gravity | Duels, 2 idle bots | `workspace.Gravity = 196.2`, then put back to the value read before | workspace.Gravity == Gravity.Value (+-0.01). A bot's jump (Humanoid.Jump) keeps its feet more than 0.05 studs up for JUMP_AIRTIME, and they rise at least 1 block |
| Refill | Sky Wars, 2 idle bots, `Data.RefillAt = { 12, 24 }` | the match's `Data.NoRefill = true`, judged at 13.5 s (its first time + slack) | An island chest is opened by a bot (SkyWars.OpenChest, after the cages open) and opened again at 25.5 s. ChestsRefilled fired once per due time, in order, never early. 20 SkyWars._RollLoot rolls of that chest each hold a sword, at least 32 of one block and an armour piece |

- A mark counts toward GameplayMarks only when `pass` (the real path) and `controlFailed` are both true. That is FeelHarness's convention, and the contract's "passes only when its control ran first and FAILED".
- Each control is switched back on and off through `withControl`: on, the body under pcall, then off under pcall in a finally step.
- After every mark, `restoreAll` turns all four _Break flags off, asks Walk for the player and closes every match the harness opened.

## Exact Studio sequence for the Game Master

Prerequisites:
- The Wave 1 writes (steps 1-12) are applied and their digests proved.
- Gameplay.Enabled = true in Studio's Config Source BEFORE the play session starts. GameplayHarness.Init, Main's gravity write and FallService.Init all read it at boot (ISSUES #1).
- The DevPlayLock and the game check are done. Start play (`start_stop_play is_start: true`).
- Every line below is a Server chunk (`execute_luau`, datamodel "Server"):

```lua
return game:GetService("ServerStorage").VoxelTest.HarnessCall:Invoke("<command>", <args>)
```

Below, `H(c, a)` means that chunk. Never require a game module in a Server chunk.

C170 (one mark per call, in this order):
1. `H("ping", {})`: expect `templateReady = true` and `players = 1`.
2. `H("t170Mark", {mark = "KnockBot"})`, about 10 s.
3. `H("t170Mark", {mark = "KnockPlayer"})`, about 10 s.
4. `H("t170Mark", {mark = "SprintHit"})`, about 15 s.
5. `H("t170Mark", {mark = "Crit"})`, about 12 s.
6. `H("t170Mark", {mark = "Fall"})`, about 20 s.
7. `H("t170Mark", {mark = "SpawnSafe", background = true})`, about 45 s. Then poll `H("check", {id = "C170"})` every 10 s until SpawnSafe no longer reads "running".
8. `H("t170Mark", {mark = "Gravity"})`, about 8 s.
9. `H("t170Mark", {mark = "Refill", background = true})`, about 45 s. Poll check C170 as in step 7.
10. `H("check", {id = "C170"})`: expect `pass = true` and evidence "GameplayMarks 8 of 8". Also `return game.ServerStorage.VoxelTest:GetAttribute("GameplayMarks")` should read 8.

Notes:
- Each t170Mark answers `{ ok, mark, pass, controlFailed, evidence, marks, seconds }`.
- A second command while one runs answers "busy".
- If any call times out at the MCP, re-run that mark with `background = true` and poll check C170. The mark's result is stored either way.

Tuning, before step 13 (data only; every sweep puts Horizontal, Vertical and SprintBonus back, on success and on error):
- `H("tKnockSweep", {horizontal = {24, 27, 30, 33, 36}, trials = 2})`: the plain throw per Horizontal (bot victim).
- `H("tKnockSweep", {vertical = {22, 26, 30}, trials = 2})`: the rise per Vertical.
- `H("tKnockSweep", {sprintBonus = {18, 22, 26, 30}, trials = 2})`: adds sprintTravel and sprintRise per bonus (the player sprints, a bot is the victim).
- `H("tKnockSweep", {horizontal = {27, 30, 33}, victim = "player", trials = 2})`: the KnockPlayer throw. The player's hold rows (KeepOld, AirKeepPerSecond, Min/MaxHoldSeconds, MaxForce) are his client's Config; only a Config Source write moves them (build-client #3).
- For a sweep of more than about 20 throws, add `background = true`, then call `H("tKnockSweep", {read = true})`. At most 60 throws per sweep.
- Each answer is `{ ok, rows = { { horizontal, vertical, sprintBonus, travel, rise, sprintTravel, sprintRise, refused } }, restored, note }`.
- After a retune, change the Config row or the band constant, then re-run the marks it touches.

The crit-aware pins (their flows are unchanged; only the expected number on a crit moved):
- BotHarness C02 / C04 (architecture.md walkthrough steps 2 and 3, unchanged):
  1. `H("start", {mode = "Duels", bots = 1, brains = "idle"})`; wait 4 s.
  2. `H("script", {bot = "@1", cmd = "Approach", target = "@player", distance = 6})`; poll `H("report", {})` until it reads done.
  3. Client chunk: `Combat_Attack:FireServer(m)`. Then `H("check", {id = "C02"})`.
  4. Step 3's start, then `H("script", {bot = "@1", cmd = "Attack", target = "@player"})`; within 20 s, `H("check", {id = "C04"})`.
  - A crit hit counts at 27 (18 x 1.5), and the evidence says " (crits=n at 27.0)".
  - To exercise the crit path on purpose in C02, fire Combat_Attack while the player falls from a jump.
- AudioHarness C108 (its existing run, unchanged):
  1. In Training, `H("aLogs", {clear = true})`.
  2. The C108 client probe steps (Controllers.AudioProbe.Run:Invoke("C108Client") / "C108Hits"), then `H("clientEvidence", {id = "C108Client", json = ...})`.
  3. `H("aDamageCheck", {})`, which answers `crits = n` when any were seen. Then `H("check", {id = "C108"})`.
- TrainingHarness (in Training; the run sheet in reports/v1/luau-scripter-polish-slice2.md, unchanged):
  - C65: `H("tRun", {drive = "items"})`; poll `H("tPoll", {drive = "items"})` (60-70 s); `H("check", {id = "C65"})`. This exercises useHit.
  - C67: `H("tRun", {drive = "dummies"})`; poll (about 30 s); `H("check", {id = "C67"})`. This exercises dummyDrive.
  - C68: its meter drive, as on the run sheet. It now waits invulnerableWait() (0.55 s with Knockback on).
  - `damageSince` serves all three.
- The reruns the plan lists, unchanged in shape: MetaHarness C54-C62, BotHarness C01-C19, TrainingHarness C63-C103, C108, C124.

VERIFICATION:
- [x] Every file read back after writing; line counts match; --!strict on line 1
  - LF only (0 CR), no BOM (first bytes 2d 2d 21), a final LF, and a final `return <Module>` in all five.
  - The only non-ASCII character is U+2500 in the section rules, the house style (FeelHarness, BotHarness).
- [x] Remote cross-reference: no remote touched (R1 N/A); the only entry is the Studio-only HarnessCall BindableFunction
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 0 (none in these files, none added)
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3)
  - No new remote handler. t170Mark checks the mark name against the list and refuses while busy.
  - tKnockSweep checks Studio, the Knockback predicate, every list value (a finite number from 0 to 200), victim, trials (1-5) and the throw count (at most 60).
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = N/A (no DataStore call)
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2)
  - The gameplay numbers come from Config.
  - Harness bands and timings are UPPER_SNAKE constants at the top of GameplayHarness (contract 0.9).
- [ ] Instances proved with search_game_tree / inspect_instance
  Offline task: Studio is read only and nothing was written to it. The Game Master proves the GameplayHarness ModuleScript after write step 3.
- [ ] get_console_output clean (or: <n> lines, listed under ISSUES)
  Not run: no Studio write and no play session, by the task's rules.
- [x] StyLua and Selene
  - StyLua 2.5.2 (T-Interactive/pipeline/vendor/stylua.exe, the binary Foreman's lib/lint.mjs resolves; ~/.local/bin has none) with games/voxelwars/stylua.toml: `--check` exits 0 on all five. The four origs were clean before.
  - Selene 0.29.0 (pipeline/vendor/selene.exe) with games/voxelwars/selene.toml (std roblox): exit 0, 0 errors and 0 warnings on all five.
  - A probe file in the same tree reported unused_variable, shadowing and undefined_variable, so the rules were live.
  - Lint tree (copies only, outside ROOT): C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w1-tests-lint. The linted copies are byte-equal (`cmp`) to ROOT\new.
- [x] Switch-off argument per pin: with Config.Gameplay.Enabled false no "Damage" event carries crit
  - Every crit branch is unreached; every log row, evidence string and answer is byte-for-byte today's (no new key, empty suffixes, x 1 is exact).
  - The only always-on change is invulnerableWait(), which returns HitInvulnerability + 0.05 = 0.50, today's INVULNERABLE_WAIT.
  - MetaHarness's loader runs GameplayHarness.Init, which returns before Extend with the switch off, so no check, command or attribute is added.
- [ ] Luau strict type check
  No luau-analyze or luau-lsp is on this machine. Types were checked by hand:
  - optional refinements (`p :: Player` after asserts);
  - multi-returns taken by one-value callers;
  - c170's state written as a statement-form if, so `m` refines.

ISSUES:
#1 [MEDIUM]: C170 cannot run before the master switch is on, but the write order puts the switch after C170
Location: contract.md section 4 step 13 and design.md "Write order" 13, against contract 2.15 ("With Config.Gameplay.Enabled false, it returns and adds nothing")
Expected: C170 passes, then `Gameplay.Enabled = true` is written.   Actual: with the switch off there is no C170, no FallService (Main inits it only with the switch on at boot) and no gravity.
Impact: none at run time. A literal reading of the order would leave C170 unrunnable.
Fix: Game Master. For the C170 and tuning session, write `Gameplay.Enabled = true` into Studio's Config Source before starting play (unpublished). If C170 or the reruns fail and the wave ships off, write it back to false. Step 13 then means "the switch stays on in the published build".

#2 [MEDIUM]: AudioHarness's aFloor strip stands the player 24 cells (72 studs) over the Training arena, and Training now has FallDamage
Location: ServerStorage.VoxelTest.AudioHarness aFloor (STRIP_Y = 24, STRIP_HALF_WIDTH 3); Config.Training.FallDamage = true
Expected: C107's step stream walks on the strip with nothing at stake.   Actual: a walk off its end or side is a 24-block fall: (24 - 3) x 5 = 105 damage, a death.
Impact: a C107 or C109 rerun that leaves the strip dies and fails, which is test-only. The teleports onto and off the strip are over TeleportStuds, so they reset and are safe.
Fix: luau-scripter (Tests), only if the C107 rerun shows it. Lower STRIP_Y, or keep the stream inside the strip. I did not change it: it is not among the pins this task names, and "otherwise keep each check exactly as it is".

#3 [LOW]: Decisions beyond the contract's text, for the reviewer
Location: ROOT\new\ServerStorage\VoxelTest\GameplayHarness.luau
Expected / Actual:
- The Gravity control restores the workspace.Gravity it read before, not `Config.Gameplay.Gravity.Value`. They are equal with the feature on. With Gravity.Enabled false the place keeps 196.2, and the mark then fails honestly.
- t170Mark's `pass` is the real path; the mark counts with `pass and controlFailed`. Extra answer fields: `marks` and `seconds`. `background = true` was added to t170Mark and tKnockSweep, and `read = true` and `victim` to tKnockSweep. tKnockSweep rows also carry `sprintTravel`, `sprintRise` and `refused`.
- SpawnSafe's control is judged by "the grace lift dealt damage". Refill's control is judged at its first time + 1.5 s, to keep the mark near 45 s.
- Crit swings at 0.15 s at the least and as soon as Falling(p) is true, by 0.3 s. A fixed 0.15 s could read the lift itself as a rise (build-movement #5).
- Fall pins the bot for an exact peak (build-movement #4).
- SpawnSafe's Training start uses Source "harness" through TrainingService.StartArena. The spawn and moves are Training's own, and TrainingHarness C63's list of real Training starts is left alone.
Impact: none at run time.
Fix: luau-reviewer: accept, or name what to change.

#4 [LOW]: SprintHit sets Sprint through StanceService.Request, whose RateLimiter the player's client shares
Location: GameplayHarness sprintNow
Expected: Sprint is on at the hit.   Actual: the client resends its own stance until the attribute agrees, which can eat a gap. sprintNow retries 5 times, and the request and the hit run in one frame with no yield between.
Impact: an occasional "sprinted=false" throw, which shows in the evidence.
Fix: Game Master. Re-run the mark. If it repeats, raise STANCE_TRIES.

#5 [LOW]: Crit lifts a client-owned player from the server
Location: GameplayHarness critHit
Expected: the server sees the fall within 0.3 s.   Actual: in solo Studio the replicated root follows within a frame or two; on a slow session it may not.
Impact: a lifted hit with falling=false and crit=false. The evidence prints both, and "after=" shows the delay.
Fix: Game Master. Raise CRIT_HIT_DEADLINE to 0.35 at most (an 8-stud fall lands at 0.37 s).

#6 [LOW]: Pins against "fall" events (build-movement #9): no change needed
Location: BotHarness C02/C04, TrainingHarness damageSince / meterDrive, AudioHarness C108Damage
Expected: melee-only tallies.   Actual:
- C02, damageSince and C108 filter by source.
- C04 and meterDrive filter by attacker, and a fall's attacker is nil.
Impact: none.
Fix: none.

#7 [LOW]: C59's throw slack (contract 2.16 risk), unchanged here
Location: MetaHarness C59, C59_THROW_SLACK = 0.5
Expected: crouched and standing throws within 0.5 studs.   Actual: not measured offline. A held throw of 6-11 studs may spread more than the 1-stud throw did.
Impact: a possible C59 fail on the rerun.
Fix: Tests owner, after the rerun. A finding against the contract, not a reason to retune the rows.

#8 [INFO]: Durations, and the player's trips through the hub
Location: t170Mark
Expected / Actual: every mark starts and closes its own matches, so the player respawns in the hub between them (awaitLobby waits for the new body). SpawnSafe kills the player once in Bed Wars, and the respawn is expected.
Impact: about 3 minutes for all eight marks.
Fix: none. Use `background = true` for SpawnSafe and Refill.

WAITING ON AIDEN:
- None

TOTAL: 5 scripts (1 new, 4 modified), 15,134 lines (GameplayHarness 1714, AudioHarness 478, BotHarness 3163, TrainingHarness 4876, MetaHarness 4903)
READY FOR REVIEW
