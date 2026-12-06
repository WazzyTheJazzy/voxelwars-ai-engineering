=== REVIEW REPORT ===
Cycle: VoxelWars Release 3 Wave 1 (offline prep, the Game Master's Workflow A), step 7: completeness critic
Studio: 43697cd7-1b65-4c63-a916-b959bd245ebe (place "VoxelWars", placeId 102398406188704). Not called. The mirror equals Studio, and I re-proved that orig\ equals the mirror byte for byte (cmp, 14 of 14).
Report path: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\r3w1\reports\critic.md
Architecture: r3w1\design.md (the brief, read in full), the plan's "Wave 1: the fight and the fall" plus its requirement tables, Containment and Verification (C:\Users\aiden\.claude\plans\published-i-am-testing-rippling-moon.md, read in full), and r3w1\contract.md (read in full)
Task: Completeness critic. Check every Wave 1 requirement (C1-C7, S1, S2) against ROOT\new, the contract, the prep report and the plan, and list what is missing.
Scope: FULL for completeness, not a second code review.
- Read in full: KnockbackHold (126 lines), FallService (333), FeelFx (369), SkyWars (476), and GameplayHarness's marks, controls, tally and Init (lines 1-140, 540-1520 and 1690-1715 of 1715).
- Read as diffs, with each changed function read to its end: Config, CombatService, StanceService, AudioEvents, AudioCombat, Stance, Interact, Main, ClientMain, AudioHarness, BotHarness, TrainingHarness (the pin hunks) and MetaHarness (the loader, C56).
- Also read: prep-report.md (all 535 lines), build-movement.md (the C124 answer), tests.md, and the issue lists and verdicts of every review and fix report.
- 22 integration points checked in the mirror: Items kinds against IslandLoot, Brains/SkyWars Looted and LootTries, MatchService opts.Data, CombatService.GetKiller, CharacterService UseJumpPower false and JumpHeight, every HitInvulnerability reader, BowFlight's own gravity, Kit.Gold, UIKit.Reduced, BotHarness.Extend, AudioMix.Log, Stance.Debug, the client Combat_Attack path (no swing cooldown), and the art/world placement and isle-shapes rows.
- Out of scope: the physics, exploit and publish lenses (reviews r0-r2 hold them), and runtime behaviour (the Studio stage).
Completeness: GameplayHarness lines 141-539 and 1521-1689 (helpers, sessions and tKnockSweep) were read only where a mark calls them. Every other new file was read to its last line.
Play session: none. No Studio call was made.

FOREMAN FINDINGS: 0 received on the 24 tree states (S0-S19, R14-R17); 2 exist only in the 2 injected controls.
- The prompt had no `Foreman findings:` line. I took the gate state from ROOT\gate\results.json and prep-report.md GATES, as the round-2 reviews did.
- The 24 states each exit 0 with MIRROR GATE PASSED and 0 findings.
- F1 (CTL-F1) src-mirror\ServerScriptService\Server\Services\FallService.luau: FALSE POSITIVE. It is the integrator's injected StyLua control, and no written tree contains it. It only proves StyLua is live.
- L1 (CTL-L1) src-mirror\ServerScriptService\Server\Services\FallService.luau:332: FALSE POSITIVE. It is the injected `undefinedControlGlobal` control, and no written tree contains it. It only proves a Selene error blocks.
- My own lint run, on a copy in scratchpad\critic-lint:
  - Tools: StyLua 2.5.2 and Selene 0.29.0 from T-Interactive\pipeline\vendor, with games\voxelwars stylua.toml and selene.toml.
  - Results on all 18 new\ files: `stylua --check` exits 0; Selene reports 0 errors, 0 warnings, 0 parse errors.
  - Both controls fired: StyLua exit 1, and Selene 1 error plus 1 warning.
  - All 18 files are LF only (0 CR bytes) with no BOM and a final LF. Each has `--!strict` on line 1. The largest is 159,187 characters.

REQUIREMENT COVERAGE (code in ROOT\new / C170 mark with a fail-first control / Studio-stage check named in the plan):

| Req | In code | C170 mark (control) | Gap |
|---|---|---|---|
| C1 held knockback, sprint bonus, sprint end, bots | yes: KnockbackHold.Apply (old x KeepOld + push, vertical capped, plane LinearVelocity, decay, removal); CombatService heldKnockback, isSprinting, endSprint; StanceService.EndSprint; Stance.readServerStance; Interact's hold flag | KnockBot, KnockPlayer, SprintHit (_Break "Knockback") | the client half of the sprint end has no check (#2) |
| C2 0.5 s immunity under the switch | yes: CombatService attack, `if kbOn then GAMEPLAY.HitImmunity else Config.HitInvulnerability` (tied to the Knockback switch, contract decision 4) | none | nothing proves 0.5 s at run time (#3) |
| C3 falling crits 1.5x, sparks, sound | yes: isCrit through SetAirProbe(FallService.Falling), `damage * Crit.Multiplier`, `crit` on Damage and as Combat_Hit's fifth argument, AudioCombat plays HitCrit (HitSword's asset at Speed 1.4), FeelFx sparks | Crit (_Break "Crit"): server flag and 1.5x only | the sparks and sound have no check (#2); the sparks hang on the Debris switch (#5) |
| C4 gravity 115, 1-block step | yes: Main writes `workspace.Gravity = Gravity.Value` under the predicate; JumpHeight 4.3 with UseJumpPower false (CharacterService:84-85) | Gravity (control: workspace.Gravity 196.2) | C124's isle moves are not prepared, and C124 fails at 115 until they land (#1) |
| C5 fall damage BW/SW/Duels/Training, last hitter credited | yes: FallService landing `floor(blocks - 3 + 0.05) x 5`; `Damage(p, d, nil, true, "fall")` leaves lastHits alone, so GetKiller credits the hitter; FallDamage rows on BedWars, SkyWars, Duels and Config.Training; Released ~= false | Fall (_Break "Fall"), SpawnSafe (_Break "Grace" plus a lift) | only Bed Wars is asserted; SpawnSafe's Sky Wars and Training legs can pass with their rows false (#4) |
| C6 double-tap W | yes: Stance.onDoubleTapKey (DoubleTapKey within DoubleTapSeconds calls startSprint; refused while typing) | none | no check anywhere (#2) |
| C7 debris and mining chips | yes: FeelFx pool (anchored, CanCollide/CanQuery/CanTouch false, workspace.FeelFxDebris, MaxParts, ReducedScale); Interact.OnMining in the timed-break branch; Block_Changed "Break" burst; ClientMain's guarded require | none | no check anywhere (#2) |
| S1 island chest guarantee | yes: SkyWars rollGuarantee (a sword, 32 of one block, an armour piece; Island chests in a SkyWars match only), then today's rolls. IslandLoot has StoneSword/IronSword (Kind Sword), Wood/Cobble (Kind Block) and Chain/Iron rows | Refill: 20 rolls through _RollLoot (control: Data.NoRefill) | shares the Refill switch with S2 (#5) |
| S2 two announced refills with a countdown line | yes: RefillAt {180, 330} from StartedAt, once each and in order; chests reopen and retint; bots' Looted/LootTries cleared; "CHESTS REFILLED" title; "ChestsRefilled" event; "Refill in m:ss" line after the phase line | Refill: each fires once and an opened chest opens again (control: Data.NoRefill) | the title and the scoreboard line are seen only by the planned computer-player Sky Wars match |

Other checks:
- **C170 marks:** all 8 exist (KnockBot, KnockPlayer, SprintHit, Crit, Fall, SpawnSafe, Gravity, Refill). Each runs its control first. `tally()` counts a mark only when `m.pass and m.controlFailed`, and `check C170` wants 8 of 8. Every control is switched off again in `restoreAll` under pcall.
- **C124:** answered in build-movement.md ("C124 at gravity 115"). At 115, 19 Backdrop isles in Bed Wars, Sky Wars and Training come within reach, and the smallest whole-cell moves are computed. The fix is world data, not ArenaDecor code, because no Config, Theme or MetaConfig row holds an isle position. Prepared: nothing (#1).
- **Cut list:** clean. No added line in any of the 18 diffs names FieldOfView, FOV, tilt, Fireball, Snowball, TNT or an explosion. The only "camera" mentions are comments that keep the debris folder out from under the camera.
- **Text:** clean. The new player-facing strings are "CHESTS REFILLED", "Every chest has new loot." and "Refill in ", all Config rows. No added line names Minecraft, Mojang, Hypixel or a borrowed upgrade name.

ISSUES: 9 (CRITICAL 0, HIGH 0, MEDIUM 2, LOW 7)

#1 [MEDIUM]: C4/C124: the isle moves are computed but not prepared, and no write-order row, call or check covers them
Location: T-Interactive\games\voxelwars\art\world\arena-bedwars-placement.json, arena-skywars-placement.json, arena-training-placement.json and arena-isle-shapes.json:292-295 (reach.gravity still 196.2); contract.md section 4 (no row between 12 and 13); build-movement.md ISSUES #1
Expected: the plan's "Gravity side effects to settle in prep". It says: "Prep computes the arena decor against the new reach and moves any decor island that comes within reach."   Actual:
- The moves exist only as a table in build-movement.md.
- No changed placement or isle-shapes file is staged under ROOT.
- No apply call does the ServerStorage.ArenaDecor rebuild.
- The contract's write order has no step for it. review-publish-r2 #4 is still open.
- The repo files still hold the old rows.
Impact:
- ArenaHarness C124 Sets fails at gravity 115, so the plan's C124 rerun cannot pass, and 13b (the switch) cannot follow C170 and the reruns.
- If the switch were turned on without the rebuild, a sprint jump from a build edge would land on 19 decor isles that look solid but are not, and the player would fall through.
Fix: world-builder, plus the contract owner and the Game Master:
1. Stage the edits below as copies under ROOT (for example ROOT\new-art\art\world\*.json). Have them reviewed, then apply them in the Studio stage with `python -I tools/world/make_town_art.py --arenas` and world/90_arena_art_lib.luau, under DevPlayLock, after X1 and before K18.
2. Add row 12b to contract section 4.
3. Rerun C124 at 196.2 (gaps only grow, so it must still pass) and again with the preview on.
Rows to change (build-movement.md):
```text
arena-isle-shapes.json   "reach": { "maxSpeed": 24, "jumpHeight": 4.3, "gravity": 196.2 }  ->  "gravity": 115
bedwars  team.isles Home "pos" [0,-6,-189] -> [0,-6,-198]; its "on" rows z -9:
         Pillar_Stone [+-6,-6,-183] -> z -192; {B} [+-6,-6,-181.5] -> z -190.5; Tree_Large_Green [12,-6,-194] -> -203;
         Lantern_Post_A [0,-6,-180] -> -189; Rock_Medium [-13,-6,-193] -> -202
bedwars  isles Diag "pos" [177,-18,177] -> [183,-18,183]; Tree_Far_Green [177,-18,177] -> [183,-18,183]
skywars  isles Ruin "pos" [174,-12,0] -> [177,-12,0]; its "on" rows x +3 (Ruin_Arch 165->168, Tree_Large_Green 181->184,
         Rock_Boulder 178->181, Rock_Medium 182->185, Flagpole_Pennant 168->171, Bush_Green 171->174)
skywars  isles Pillars "pos" [153,15,153] -> [159,15,159]; Pillar_Stone [149,15,149] -> [155,15,155], [157,15,155] -> [163,15,161]
training isles Yard "pos" [0,-3,-111] -> [0,-3,-120]; all 18 "on Yard" rows z -9
training isles SideE [111,-9,69] -> [117,-9,69], SideW [-111,-9,69] -> [-117,-9,69]; Tree_Far_Green [+-111,-9,69] -> [+-117,-9,69]
```
Contract row to add (review-publish-r2 #4's text):
```text
| 12b | C124 isle rebuild (world-builder, Studio Edit, under its own DevPlayLock, after X1 and before K18): the placement and "on" row moves, reach.gravity 115, make_town_art.py --arenas, world/90_arena_art_lib.luau | ServerStorage.ArenaDecor.<BedWars, SkyWars, Training> | Models (no script; the script digest is unchanged) |
```

#2 [MEDIUM]: C3's sparks and sound, C6, C7, and C1's client-side sprint end have no check in C170 or in the plan's Studio stage
Location: the plan's Verification step 5, Wave 1 (the computer-player test lists "sprint hits, a crit, a fall, a void kill credited", a Sky Wars match and a hub walk). GameplayHarness SprintHit (`sprintNow` sets Sprint on the server through StanceService.Request, then reads `stanceOf(attacker)` in the frame of the hit).
Expected: the plan's Containment says "Every new check has a control that fails on today's build", and the critic checks every W1 requirement.   Actual:
- No harness touches FeelFx, OnMining, DoubleTap or HitCrit. A grep of ROOT\new finds them only in the files that implement them.
- SprintHit proves only the server's EndSprint. The client never sprinted locally in that mark, so Stance.readServerStance never runs there. A client that asked for Sprint again 0.12 s later would still pass.
- These items appear only as "Not confirmed" lines in review-correctness r0-r2 (items 2 and 3). The test-play list that the plan and the prep hand to the Studio stage does not include them.
- Reviewers already named a real risk for C6: the engine can mark W as processed.
Impact: double-tap W, mining chips, the break burst, crit sparks and the crit sound could all ship broken with every C170 mark passing.
Fix: Game Master. Add these steps, with their pass readings, to the Wave 1 computer-player walkthrough, run in 13a with the preview on:
```text
DT  Duels or Bed Wars, by real input: tap W, release, tap W again within 0.3 s and hold it.
    Pass: within 0.5 s the character's "Stance" attribute reads "Sprint" and Humanoid.WalkSpeed reads 20.8.
    Then open chat, type "ww" and send it. Pass: "Stance" stays "Walk".
SE  Sprint with W W, land a melee hit on a bot, and keep W held for 1 s.
    Pass: "Stance" is "Walk" and WalkSpeed is 16 for the whole second, and the Client's Stance.Debug().sprinting is false.
MC  Hold to break a block that takes time with the item in hand (for example Wood by fist).
    Pass: during the hold, workspace.FeelFxDebris (Client) has DebrisPiece children.
    Pass: after the break, at least Debris.BreakPieces pieces appear (count(10) with reduced motion).
    Pass: 1 s later no piece is left in flight.
CR  Jump and hit a bot on the way down.
    Pass: the server's "Damage" event has crit = true and dealt = 1.5x the weapon's damage.
    Pass: on the Client, AudioMix.Log() holds a HitCrit entry and FeelFxDebris gets Neon pieces of CritColor.
```
Each step's control is the same step with that feature's row off, in a separate session (the row is read at boot or at use). Running the controls is optional; if they are skipped, record "no control" in the report.

#3 [LOW]: C2: nothing proves the 0.5 s immunity at run time
Location: MetaHarness C56 (`smallest < C56_PINS[1].Want - C56_GAP_SLACK`, Want 0.45, slack 0.03); GameplayHarness (HitImmunity used only in `immunityWait`)
Expected: a check that fails at 0.45 and passes at 0.5.   Actual: C56's live part needs a smallest gap of at least 0.42, so it passes at 0.45 and at 0.5 alike. No C170 mark measures it.
Impact: a wrong row or a broken `kbOn` branch would keep 0.45 s, unseen.
Fix: Game Master, with no code: during 13a, read C56's evidence `smallestGap` with the preview on and require at least 0.47 (HitImmunity - C56_GAP_SLACK). Its control is the same run under `CombatService._Break("Knockback", true)`, which must read under 0.47. If a code check is wanted, the Tests owner adds that comparison to SprintHit's walk throw (a second Attack at 0.46 s must return "invulnerable"). That moves W05 and every digest from S5 on.

#4 [LOW]: C5: Sky Wars, Duels and Training fall damage are never asserted, and SpawnSafe's legs there can pass vacuously
Location: GameplayHarness MARKS.Fall (Bed Wars only); MARKS.SpawnSafe `local pass = liftSafe(bed.lift)` (about :1143), with no row check; `fallJudge` (about :897)
Expected: C5 holds in all four modes.   Actual:
- The rows and `fallDamageOn` are statically right. The Training row is under Config.Training because Training is not a Modes row.
- No mark drops anyone in Sky Wars, Duels or Training.
- SpawnSafe's Sky Wars and Training legs pass even if those rows were false (review-publish-r2 #2, open).
- fallJudge's credit half accepts any death credited to the player, not only a fall death (review-correctness-r2 #1, open).
- AudioHarness's C107/C109 strip stands 24 blocks over Training, which now takes fall damage, and C107/C109 are not in the plan's rerun list (review-publish-r2 #7, open).
Impact: test-only. A wrong mode row would pass C170.
Fix:
- luau-scripter (Tests owner): apply review-publish-r2 #2's `rowsOn` block and review-correctness-r2 #1's fallJudge fix in one W05 change. That moves W05 and every digest from S5 on.
- Game Master: add AudioHarness C107 and C109 to the Wave 1 reruns.

#5 [LOW]: Contract: one switch carries two requirements in three places, so "one feature off with a one-row write" cannot separate them
Location: contract.md section 1 (the Crit row lists "FeelFx sparks"; the Debris row lists "every FeelFx effect"), 2.8 ("Every effect first checks the Debris predicate"), 2.9 (FeelFx is required only when Debris is on at boot), 2.14 (the guarantee applies under the Refill predicate), decision 4 (HitImmunity is under Knockback)
Expected: the plan says "each feature also has its own Enabled", and Containment's two-strikes rule turns one failing feature off while the wave ships.   Actual:
- With Debris off, there are no crit sparks: FeelFx.onHit returns on `not debrisOn()`, and ClientMain never requires FeelFx. So C3 loses its visible spark.
- With Refill off (S2 failing twice), the S1 guarantee goes too.
- With Knockback off, C2 goes back to 0.45 s.
- Section 1 states the Crit row as if Crit alone governed the sparks.
Impact: none today, with every row on. Under two-strikes, switching off a failing S2 or C7 also removes a passing S1 or C3's spark.
Fix: contract owner. Say it in section 1 (the Crit row: "FeelFx sparks, which also need the Debris predicate"; the Refill row: "S1 and S2 share this row") so the Game Master knows before using the switch. Splitting the rows (a `Guarantee.Enabled`, crit sparks outside the Debris check) would be a code change for the next touch, not this wave.

#6 [LOW]: Contract text is behind code that is correct, in five places
Location: contract.md 2.10 (double tap "after its processed ... guards"), 2.8 ("or the part's colour when the row is missing"), 2.11 (grace counted from Spawned), section 4 13a (the lock sentence), 2.16 (the C65 "unchanged" wording and the C59 cause)
Expected: the contract says what the code does.   Actual:
- Stance counts a processed W press unless typing(). That is the deliberate deviation in build-movement #2, and it is what makes double-tap W work at all.
- FeelFx gets no part, so no fallback colour exists.
- FallService's grace counts from a life's first sample.
- These match review-correctness-r2 #2 and review-publish-r2 #3, #5 and #6, all open.
Impact: documentation only. A fixer who "restores" 2.10 would break C6.
Fix: contract owner, with the replacement texts already given in review-correctness-r2 #2 and review-publish-r2 #3, #5 and #6.

#7 [LOW]: Main.server.luau has no final `return`
Location: ROOT\new\ServerScriptService\Server\Main.server.luau:263, `print(string.format("[VoxelWars] Server ready with %d modes", #modes))`
Expected: the hard rule "a final return".   Actual: the last line is the print. The other 17 files end with `return` (prep-report #1, review-publish-r2 #1).
Impact: none at run time.
Fix: luau-scripter (Movement owner): append a blank line and `return` with a final LF. That moves W13 and every digest from S13 on.

#8 [LOW]: C5 feel: a player who jumps in the Sky Wars cage as it opens takes 5
Location: FallService landing; Sky Wars cage floor at cell y 3; build-movement #10
Expected: design.md says the cage floor "gives 0 damage". SpawnSafe measures idle bodies only.   Actual:
- The spawn grace ends 2 s after the first sample, and the cages open at 5 s.
- A jump in the cage at release falls about 4.4 blocks: floor(4.43 - 3 + 0.05) x 5 = 5.
Impact: many players jump while waiting, so 5 of 100 health at the first second of a Sky Wars match will feel like a bug.
Fix: Game Master: note it for Aiden's play pass. If he dislikes it, retune with data rather than code, for example `Fall.SpawnGraceSeconds` at least CageTime + 1 (6). That covers Sky Wars release at a cost of 4 more grace seconds in other modes.

#9 [LOW]: C1 "the same for bots" covers bots as victims, not as sprinting attackers
Location: CombatService isSprinting ("A bot's character never has the attribute"); the Bots and Brains folders (no sprint)
Expected / Actual: bot victims get the same held push on the server (KnockbackHold.Apply). Bot attackers never sprint, so they never give the sprint bonus. The design's wiring ("Bots are server-owned, so the server calls Apply for them") reads it that way.
Impact: none, if that reading is the one intended.
Fix: none, recorded for the Game Master. If Aiden meant bots that sprint-hit too, that is a bot-brain feature for next_planned.

KID SAFETY:
- Paid grants: no purchase path touched in Wave 1 (no MarketplaceService or receipt code in the 18 diffs).
- ProcessReceipt count: unchanged by this wave (0 added).
- PolicyService: not applicable. The Sky Wars chests are free loot, and no paid random item or trade is added.
- Free text between players: none added. Stance's `typing()` only reads whether a TextBox or the chat bar has focus.
- Client-supplied amount/reward/position/outcome: none.
  - No new client-to-server remote or argument. Double-tap W sends the existing, rate-limited `Move_Stance("Sprint")`.
  - The two new trailing arguments go server to client, and each client reader narrows them: `hold == true` in Interact; `crit == true` plus the Crit predicate in AudioCombat and FeelFx.

VERIFIED CORRECT:
- Security: CombatService decides the crit (the probe is the server's FallService), the knockback vector, H plus SprintBonus, and the immunity. The client's KnockbackHold moves only its own root. The guarantee, the refill times and the rolls are server-side in SkyWars.
- Data: no saved data changes. StatsService and the profile are untouched, and the schema baseline should come back UNCHANGED.
- Memory and lifecycle: KnockbackHold.Clear disconnects every hold connection and empties `holds[root]`. FallService drops tracks that were not sampled, and on Spawned and OnRemoving. FeelFx's step disconnects when no piece flies, and clearAll runs with the switch off. Stance disconnects `stanceWatch` in onCharacter.
- Cross-system:
  - Every contract name is present: Apply, Clear, Held, EndSprint, SetAirProbe, Damage's seventh parameter, _Break (Knockback, Crit, Fall, Grace), OnMining, FeelFx.Init, Falling, Debug, AddChest's seventh parameter, _RollLoot, "ChestsRefilled" and GameplayMarks.
  - Items kinds match IslandLoot. Brains/SkyWars latches `Looted` and `LootTries`, and SkyWars clears both.
  - Kit.Gold, UIKit.Reduced, BotHarness.Extend and MatchService opts.Data exist.
  - HitCrit uses HitSword's own `rbxassetid://9113500009`, which is in content/assets.json.
- Conventions: `--!strict` on line 1 of all 18 files; LF, no BOM, a final LF; every Source under 200,000 characters; StyLua and Selene clean in my own run. The tunables are Config.Gameplay and Modes rows, and the harness bands are UPPER_SNAKE constants at the top of GameplayHarness.
- Not confirmed (static read): every runtime band of the 8 marks, the hold against the Humanoid, and the items in #2. Each is a 13a step: C170 with t170Mark, tKnockSweep, the reruns, and the computer-player steps in #2.

WAITING ON AIDEN:
- None. #8 is a feel note for his play pass, not a gate.

FIX ORDER:
1. #1, because it blocks 13b: staged isle rows, then review, then the Studio rebuild between X1 and K18.
2. #2 and #3: Game Master walkthrough and 13a reading lines, with no Source change.
3. #4 and #7 together, if taken now: they move W05 and W13, so integrate reruns once for both.
4. #5 and #6: contract text.
5. #8 and #9: recorded.

VERDICT: NEEDS FIXES
