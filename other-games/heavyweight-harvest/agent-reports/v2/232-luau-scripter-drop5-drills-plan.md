=== SCRIPTER REPORT ===
Cycle: giant-pumpkin v2, Drop 5 "The fair's games", core games first (GM decision 81): the drill plan only
Studio: 243a5d40-e977-4672-8c47-bb1fe08dd8d9 (place "Heavyweight Harvest", placeId 94361761899405), read only: Edit reads, no write, no play session
Report path: T-Interactive/games/giant-pumpkin/reports/v2/232-luau-scripter-drop5-drills-plan.md
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop5.md ("Drills": D18-D24 and the re-runs; GM decisions 81-83) and reports/v2/185-roblox-architect-drop5-rebase.md (D25, D26)
Mode: none of A-E: a read-only drill plan (repo text only; nothing written to Studio, no play session started)
Task: a Studio-ready drill plan for D18, D19, D22, D23 (no keepsake), D24, D25 and D26 in at most four play sessions of 5 minutes or less, plus one short re-runs section.

**Outcome**
- **The plan is written:** `C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\games\giant-pumpkin\drills\d5-fair-drills.md`
  - 281,724 bytes, 6,912 lines, djb2 3978528864.
  - 37 execute_luau calls. These are E0, E1, E2, E4, S0, C0, 29 drill blocks (A1-A8, B1-B9, C1-C8, D1-D4) and the two kit files (the loadstring fallback).
  - Each call was linted exactly as it is sent:
    - StyLua 2.5.2 `--check` is clean with the game's stylua.toml.
    - Selene 0.29.0 (std roblox) has 0 errors. It reports 989 unused_variable warnings (header locals that a given block does not use) and 31 global_usage warnings (the kits' `_G`). Both are by design.
- **Four play sessions, one at a time, under DevPlayLock.** Each runs about 4.5 to 4.7 minutes. The whole night, E0, E1, E2 and E4 included, takes about 25 minutes.
- **79 checks.** Each prints one PASS/FAIL line with its values. Together they cover every D18-D26 line in the blueprint, except three lines that need a second player. Those three are checked on paper and in 229b's sandbox (ISSUES #4).
- **No chunk has run yet.** The first run also tests the plan. Two assumptions are unchecked, and both have a written fallback:
  - the kits load with `loadstring` in a play datamodel (assumption 0);
  - `_G` and background threads last between calls (assumption 4).
- **Checked again after step 3b landed** (commit 70eb25a: 67 scripts, djb2 sum 141,290,392,332). My Studio reads were made before 3b, and this pass compared the plan with the committed mirror:
  - 3b changed no server rule that the drills check. FairCardService's only change is the init order. Balance's new rows are client tunings. Content's regatta `reachStuds` went from 30 to 60, and no drill tests the regatta's reach.
  - Client.Regatta now registers the regatta with FairPlay. So every race starts through FairTest `start`, and FairPlay pins the rider on the boat while its lane races. The kit already waits for Idle and sends FairTest `done` after every race.
  - D25.6 ("FairPlay never offers the regatta" while closed) and D24.4 ("offers nothing while paused") are now real tests. Before 3b there was no regatta offer to withhold, so they could not fail.
  - FairPlay sends Fair_Leave when a new character spawns during a round. The only respawn (A7) comes after every race.
  - The plan's text now says this ("The code under test", E1's numbers, assumption 2).
- **Before any publish** (the plan's "Hands off" rule): stop the session, then run E4 with `DROP_KIT true`. E0's kits are inert Studio text that no game script reads, but no Dev attribute belongs in a published place.

PLAN FILE
- `T-Interactive/games/giant-pumpkin/drills/d5-fair-drills.md`: 281,724 bytes, 6,912 lines, djb2 3978528864 (h = 5381; h = (h * 33 + byte) % 2^32).
- **Kits** (E0 stores them on ServerStorage as `DevD5KitS1..` and `DevD5KitC1..`; S0 and C0 load them in each play session):
  - server kit: 14,230 bytes, djb2 3254956013;
  - client kit: 23,919 bytes, djb2 241158672;
  - E0 carries both: 40,525 bytes, sent once a night.
- **Call sizes:** every drill block is a header of about 2 KB plus its body. The largest drill call is B2 at 7,221 bytes.
- **Stores:** Studio drill stores only, `GiantPumpkinPlayer_v1_Studio_d5xa` to `d5xd`. A re-run takes the next letter, and E2 refuses a used one. Every Edit-side call asserts GameId 10770294697 and PlaceId 94361761899405.

SESSIONS IN ORDER
| # | Session | E2 settings | Blocks | Budget |
|---|---|---|---|---|
| 0 | E1 (Edit, read only), E0 (Edit, the kits) | - | E1 pins Studio to the committed mirror (count and djb2 sum from the plan's node line; 67 / 141290392332 at 70eb25a) | about 1 min |
| 1 | A: the closed fair, the leavers, #64 | TAG d5xa, CLOCK 1794657600 (Sat 14 Nov 12:00 UTC, day 20771, ducks featured, prize row 6), ROUND_SECONDS 0, SIMULATE_LIVE true | S0, C0, A1 S, A2 C, A3 S, A4 C, A5 S, A6 C, A7 S, A8 C | about 4.5 min |
| 2 | B: the card, the season ties, the long race | TAG d5xb, CLOCK 1794052800 (Sat 7 Nov 12:00, day 20764, the Regatta featured, prize row 5), ROUND_SECONDS 0, SIMULATE_LIVE false | S0, C0, B1 C, B2 S, B3 S, B4 S, B5 S, B6 C (sent again until R4's 150 s are over), B7 S, B8 C, B9 S | about 4.7 min |
| 3 | C: guess and ducks | TAG d5xc, CLOCK 1794225600 (Mon 9 Nov 12:00, day 20766, the Regatta featured, prize row 1), ROUND_SECONDS 60, SIMULATE_LIVE false | S0, C0, C1 S, C2 C, C3 S, C4 C, C5 C, C6 S, C7 C, C8 S | about 4.5 min |
| 4 | D: the regatta's finishes | TAG d5xd, CLOCK 1794484800 (Thu 12 Nov 12:00, day 20769, the Regatta featured, prize row 4), ROUND_SECONDS 0, SIMULATE_LIVE false | S0, C0, D1 S, D2 C, D3 C (sent again until the four races are over, about 3 min 15 s), D4 S | about 4.7 min |
| 5 | E4 with `DROP_KIT true`, then E1 again | - | Edit must end clean: no Dev attribute, the same script count and sum | about 1 min |

**Every session runs the same way:**
1. E2 with the session's settings.
2. Play.
3. S0, then C0, then the session's blocks in order, each as soon as the last returns.
4. Stop, and check that `get_studio_state` shows Edit.
5. E4 with the session's TAG. Its store line is the session's end state.

**Order and timing:**
- The four stores and clocks are independent, so the sessions can run in any order. A is suggested first: it covers the switch that protects a publish made mid-build, and live bug #64.
- No chunk waits more than 45 s. A chunk that runs out returns `<chunk> WAITING: ...` and sends nothing; send it again.
- If a session nears 5 minutes, A can go on from A7 and B from B7 (E2 with `CONTINUE true`). C and D are re-run whole on a new letter.

CHECKS BY DRILL (id: block, what passes)
- **D18, the card rules (12):**
  - D18.1 (B2): a clear punches once per game per day; regatta 420 punches, 380 and 450 do not.
  - D18.2 (B2): the featured game punches 2.
  - D18.3a (B2) and D18.3b (B9): the full card pays the day's prize once; a repeat clear and a rejoin pay nothing more. With Holes 3, the blueprint's "fourth hole" is the third.
  - D18.4 (B3): clears at 23:59:59 and 00:00:01 land on two cards.
  - D18.5 (B2): pennants 100/250/500 are paid once; the best keeps the better mark; Coins +850.
  - D18.6a (B4), D18.6b (B5, paper, eight days) and D18.6c (B9): the race row gives the week's variety, and outside the season 2 Lumina.
  - D18.7 (B2): coins, seeds, punch and pennant land in one update (an exact store diff after one SaveNow).
  - D18.8 (B9): an unwritable profile (stored at SCHEMA_VERSION 5) records nothing.
  - D18.9 (B6): Ui_Notify rows 31-34 arrive in order.
- **D19, the regatta (21):**
  - On paper in D1: D19.1 (the judge's four kinds at their edges), D19.2 (decision 83: the slowest good rhythm beats the fastest rushed one) and D19.0 (the expected-finish table).
  - D19.3a (D2): R1 started.
  - D19.R1, R2, R3 and R5 (D3, client) and D19.R1s, R2s, R3s and R5s (D4, server). Each race checks its kinds, the strokes kept, the finish within 0.05 s of FairRules and FinishDs:

    | Race | Script | FinishDs | Result |
    |---|---|---|---|
    | R1 | 47 strokes at 0.80 s from GO + 0.03 (the stroke at GO counts, 230b #3) | 372 | three pennants |
    | R2 | R1 + 200 ms | 374 | three pennants |
    | R3 | a fixed ±80 ms list (good 46, rushed 2) | 386 | three pennants |
    | R5 | strokes at 0.90 s | 418 | two pennants, 2nd behind Mabel |

    With 0.1 s of latency each FinishDs may read one decisecond higher.
  - D19.4a-d (B1, B2, B6, B7):
    - the four kinds live;
    - mashing makes no headway: good 2, splash 21, rushed 1, late 1; 4 kept; 4.16 studs;
    - the DNF row 150.0-150.6 s after GO;
    - each racer's FinishDs at its pace: 390, 435, 460, 490 and 530;
    - the best and pennants untouched.
  - D19.6 (A4): Fair_Leave gives a DNF row at once.
  - D19.7s and D19.7c (A5, A6): Main's leave through Rejoin gives a DNF.
  - D19.8 (D3): R1 alone punches and pays the three pennants.
  - D19.9 (D4): the store after four races.
- **D22, the guess (13):**
  - D22.1 (C1): the shown size reads the weight within ±6.1 % and never exactly.
  - D22.1c (C1), D22.3 (C3), D22.5 (C6) and D22.10 (C8): an attribute census finds 1,370 and 1,340 nowhere, before or after the reveal, and no GuessLbs, GuessTrueLbs or GuessBand attribute.
  - D22.2 (C2): a guess out of reach (17.5 studs) is refused, one at 8 studs is taken, and a waiting guess blocks a second.
  - D22.4 (C5): row 35 is (1340, 1370, band 3, punched) at the round end.
  - D22.4b (C5): one guess a day, also after the reveal.
  - D22.6 (B5, paper): band edges at exactly 20, 10, 5 and 2 %.
  - D22.7 (C6): yesterday's guess revealed at the join gives a pennant and a best, but no punch.
  - D22.8 (C6): today's guess at exactly 20 % gives band 1 and the punch.
  - D22.78c (C7): the rows for D22.7 and D22.8.
  - D22.9 (C8): GuessOpen is true at 23:58:25 and false at 23:59:35.
- **D23, the ducks (10):**
  - D23.1 (B5, paper, seven days) and D23.1s (C1): the spots are deterministic for a day and follow the area rule.
  - D23.2 (C2): a find at 8 studs or less, but not at 8.4; home at 12 or less, but not at 12.4.
  - D23.3 (C3): finds are kept across a same-day rejoin.
  - D23.4 (C4): all five found and home: fullDays 1, its pennant, and row 37's b = 0 (no partner, no parade).
  - D23.5 (C6): a new day resets the finds.
  - D23.6, D23.7 and D23.8 (C7): fullDays 2 (no pennant), 3 (250) and 7 (500).
  - D23.9 (C8): the store.
  - No keepsake: S6 is cut.
- **D24, the season ties (6):**
  - D24.1 (B4): the featured game moves from the regatta to the ducks at Fri 13 Nov 16:00, and the punch and the badge follow.
  - D24.2 (B4): dev Featured at seven times.
  - D24.3p (B5, paper): pausedAt's edges.
  - D24.3 (B7): FairPaused live, and every sign reads SignPaused.
  - D24.4 (B8): a start and a guess are refused in the pause, with every other condition met, and FairPlay offers nothing.
  - D24.5 (B9): nothing dated in the pause.
- **D25, the closed fair (10):**
  - D25.1-3 (A1): with DevSimulateLive, LiveEnabled false keeps the fair closed: nothing published, and a dev Result records nothing.
  - D25.4 (A2): every Fair_* handler refuses: Fair_Start, Fair_Input, Fair_Leave and Fair_Guess, plus a duck spot.
  - D25.6 (A2): the client shows nothing.
  - D25.5 (A3): the store equals its baseline.
  - D25.7 (A3): reopening publishes everything.
  - D25.8 (A5): a close mid-race abandons the round, clears the pond and the player's attributes, and records nothing.
  - D25.9 (A5): it reopens.
  - D25.10 (A6): the client saw no result row for the abandoned round.
- **D26, #64's collision groups in play (7):**
  - D26.1s (A1), D26.2s (A5, past 60 s), D26.3s (A7, after the costume swap) and D26.4s (A7, after a respawn): the FolkRigs and Characters groups are not collidable, and every Hub rig part and every character part is in its group.
  - D26.1c (A2), D26.2c (A6) and D26.3c (A8): walking into each rig never yields Climbing, while a tap on the keeper and on Fern still lands.
- **The re-runs** (D1, D4, D5, D7, D9, D11, D13) are one table that points to drills.md, drills-v2.md and the Drop 2 and Drop 4 blueprints. It says what changes for v4 profiles:
  - the fair fields ride along in the D1 seed;
  - the D4 ledger does not touch them;
  - D5's passes change no punch or mark;
  - D9 adds the three GameSigns;
  - in D11 the round end reveals a waiting guess in the same second;
  - D13's tends are unaffected by the pause.

ASSUMPTIONS ABOUT 229c'S DEV OPS
- **The syntax is verified, not assumed.** I read it in Studio's Main and again in the mirror at 70eb25a; 3b did not touch Main. The call is `DevHooks:Invoke("Fair", subOp, a, b, c)`, which goes to `onDevInvoke(op, first, second, third, fourth)` and then `devFair(subOp, second, third, fourth)`. Main forwards:
  - State, Result and Featured to FairCardService.dev;
  - Rounds to FairRoundService.dev;
  - Race to RegattaService.dev;
  - Guess to GuessService.dev;
  - Ducks to DucklingService.dev.
  A missing service answers DEV_FAIR_MISSING. An unknown sub-op answers "unknown op".
- **The answers the drills parse** (read in the services):

  | Sub-op | What it answers |
  |---|---|
  | `State` | JSON: open, live, liveEnabled, now, shared, todayDay, todayBests, signs, players |
  | `Featured [t]` | JSON: t, day, featured, featuredId, paused, dayGame, prize |
  | `Result gameId mark [best]` | runs FairCardService.recordResult as a real clear does, then answers its outcome JSON, or "needs exactly one player", or "bad arguments" |
  | `Rounds` | JSON: the games and their marks, the rounds by player name |
  | `Race` | JSON: ready, open, state, raceId, now, gatherEndsAt, startsAt, elapsed, lanes (lane, userId, racer, progress, finishAt, finishDs, done, strokes, kinds) |
  | `Guess 1370` | "guess 1370 lbs <crop> day <d>"; "closed" while closed; lbs must be a StepLbs multiple within MinLbs-MaxLbs |

- **The plan relies on three properties.** First, `Result` takes the same path a game's clear takes, so D18's card rules tested through it are the real rules; real races (B1/B6, D2-D4, A4-A6) exercise RegattaService into the same recordResult. Second, `Result` refuses on a closed fair and an unwritable profile (D25.3, D18.8). Third, `Result` needs exactly one player, and every session is a solo Play.
- **Not used:** `Ducks [csv]` (D23 finds the ducklings by walking, which is its point) and `Guess` without lbs. The other dev ops (Rejoin with a raw or merged seed, PeekStore, Session, SaveNow, Season Clock) are D17's, used as 223 ran them.

OTHER ASSUMPTIONS (the plan's "Assumptions" 0 and 2-10)
- **0. The kits load in play.** Not checked, because this task could not start a play session. In Edit, a 60,000-character attribute read back whole, and `loadstring` ran inside execute_luau. If S0 or C0 says loadstring was refused, send the kit files themselves as S0 and C0.
- **2. FairTest and the bubble hooks.** FairTest's `start`/`done` and the bubble's `Mode`/`GameId` hooks come from 3a's FairPlay. With 3b, the regatta is registered (`FairPlay.register("regatta", ...)`), and the pin and release follow Regatta's `pose` and `exit`. A line that says `Fair_Start direct` means the offer did not come within 4 s.
- **3. FairPlay leaves a round it did not ask for** while a moment runs. That is why the kit starts through FairPlay.
- **4. `_G` lasts between calls within one play datamodel**, and background threads keep running. If not, A6, B6 and D3 say so, and the session runs again with the reading folded into the arming chunk.
- **5. Timing.** A client pivot reaches the server within 0.7 s, and Studio's latency is under 0.1 s.
- **6. The marks** are as read in Edit, with StreamingEnabled false.
- **7. The season clock** moves only by DevHooks Season Clock and real time, and races run on GetServerTimeNow.
- **8. The fall varieties' order** in Content.Crops.
- **9. A 45-s yield** returns normally.
- **10. No moment at a session's start** beyond the loading screen.

SCRIPTS CREATED:
- None (nothing was written to Studio; the plan is repo text)

SCRIPTS MODIFIED:
- None

REMOTES:
- None (no remote was created, changed or handled). The drills fire only what a player's client fires, with the same payloads FairPlay and GuessStand send (read at 70eb25a):
  - Fair_Start(gameIndex, 0)
  - Fair_Input(Stroke, 0)
  - Fair_Leave()
  - Fair_Guess(notch)

  They read Ui_Notify rows 31-37 through the client kit's log.

INTERFACE CONTRACT:
- N/A (no build mode). What the drills rely on is listed under ASSUMPTIONS ABOUT 229c'S DEV OPS.

INSTANCES CREATED:
- None in this task. When the plan runs, it writes only ServerStorage attributes in Edit:
  - E0's `DevD5KitS*` and `DevD5KitC*`;
  - E2's DevPlayLock, DevDataMode, DevStoreTag, DevSeasonClock, DevContestRoundSeconds, DevSimulateLive and DevSeedJson.

  E4 removes them, and the night's last E4 (`DROP_KIT true`) also removes the kits. S0 sets the play-only ReplicatedStorage attribute `DevD5KitC`, which is gone at Stop.

ASSETS USED:
- None

SCHEMA MODULE: src-mirror/ServerScriptService/Services/PlayerSchema.luau (unchanged, SCHEMA_VERSION 4; D18.8 seeds a v5 profile only to prove the unwritable path)

FIXES APPLIED:
- N/A

VERIFICATION:
- [ ] Every script read back after writing; line counts match; --!strict on line 1
  N/A: nothing was written to Studio. Instead, after the step-3b check the plan was rebuilt from its chunk files, and all 37 calls were linted exactly as sent: StyLua `--check` clean; Selene 0 errors (989 unused_variable, 31 global_usage, both by design). The drill calls are not game scripts and are never mirrored.
- [x] Remote cross-reference: the drills fire only Fair_Start, Fair_Input, Fair_Leave and Fair_Guess, in the shapes FairPlay and GuessStand send. FairRoundService and GuessService handle them. No handler was added, so R1 is unchanged.
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 1 (MonetizationService line 385, mirror grep). E1 asserts that one site at run time, and no drill touches a purchase.
- [ ] Every handler: RateLimiter, typeof, range, existence, state (E5, R3)
  N/A: no handler was written.
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = 4. The drill calls write no DataStore. E2's freshness check and E4's store read are GetAsync calls inside pcall, on the Studio drill stores only. Profile writes in a session are PlayerData's own (Store mode, `_Studio_d5x*`).
- [ ] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2)
  The game is clean: the mirror has no loadstring and no permission flag. The drill text does use loadstring: S0 and C0 load the kits in the MCP's play context, in Studio only and never in a game script. The drills take every tuning from Balance, FairRules and Content. Their expected numbers are literals on purpose, because they are the oracle.
- [ ] Instances proved with search_game_tree / inspect_instance
  N/A: no instance was created. The marks the drills use were read in Edit (assumption 6).
- [ ] get_console_output clean
  Not checked in this pass. No write was made, so no error of mine can be there.

ISSUES:
#1 [MEDIUM]: random ±80 ms jitter can cost the three-pennant tier at RushedShare 0.45
Location: ReplicatedStorage.Shared.FairRules strokeQuality with Balance.Regatta.RushedShare 0.45 (GM decision 83); architecture-v2-drop5 D19, "the same with ±80 ms jitter (no tier changes)", and board #2's claim
Expected: ±80 ms of arrival jitter on a steady 0.80-s rhythm changes no tier
Actual: In a Node model of FairRules (50 strokes at 0.80 s from 0.5 s, each offset uniformly within ±80 ms), 13.1 % of runs miss the three-pennant mark (399 ds); 2.1 % miss it at RushedShare 0.6. Two neighbouring offsets such as +80 then -80 make a 0.64-s gap, which counts as rushed (0.45 of a stroke).
Impact: A player keeping a good but slightly uneven rhythm on a phone sometimes misses the top tier by a few tenths of a second. The drill stays deterministic: R3 uses a fixed list (386 ds, three pennants).
Fix: architect / Game Master: either amend the blueprint's claim or narrow the rushed band. This is a design call on decision 83, not a code bug.
#2 [INFO]: GuessOpen reads true during the finale pause
Location: ServerScriptService.Services.GuessService (the pass sets GuessOpen from the day's window; onGuess refuses while paused)
Expected: nothing shows a guess as possible during the pause
Actual: The server's GuessOpen stays true. Since 70eb25a, GuessStand's offer reads the pause (line 166, `shared.paused`), and FairPlay offers nothing while paused (line 507).
Impact: None for players. A future reader of GuessOpen alone would think the stand is open. B7 prints GuessOpen during the pause so the run records it.
Fix: luau-scripter (Drop 5.1, optional): either clear GuessOpen while paused, or document that FairPaused gates it.
#3 [INFO]: FairPlay leaves a late round it did not ask for while a moment runs
Location: StarterPlayer.StarterPlayerScripts.Client.FairPlay onRound (`elseif ClientState.momentRunning() then ... sendLeave()`)
Expected: a player's start lands as a round
Actual: If the server's round arrives after FairPlay stopped waiting and a moment (FairCard, WeighIn, the Season banner) is running, FairPlay sends Fair_Leave.
Impact: Harmless: no result and no penalty, and the player can start again. The drills avoid it by starting through FairTest.
Fix: none needed; noted so a FAIL line that says `Fair_Start direct` is read correctly
#4 [LOW]: three blueprint lines cannot be drilled in a solo Play
Location: D19 "the 7th starter waits for the next race", D19 "a near watcher holds GO to 8 s", D23's two-player parade
Expected: a live check of each
Actual: The plan proves them on paper, and 229b's sandbox proved them in code: the 7th starter is refused "full", GO is held to 8.05 s, and the parade gives both players b 1. The solo sides of each run live.
Impact: Their live behaviour with real clients is unproven until a multi-client run.
Fix: Game Master: optional. A Test > Clients and Servers Local Server is a Studio UI step (`studio_ui`). Report 221 found 7 clients too heavy for the PC, but 2 clients cover the parade.
#5 [INFO]: the blueprint's "fourth hole" is the third
Location: architecture-v2-drop5 D18; Balance.Fair.Holes 3 in the core release
Expected/Actual: the full card's prize comes on the third hole
Impact: none; D18.3a and D18.3b test the third
Fix: architect: the wording only
#6 [INFO]: the blueprint's 37.7 s assumes the first stroke at 0.5 s
Location: architecture-v2-drop5 D19, "a fixed 47-tap script at 0.80 finishes in 37.7 s ± 0.1"
Expected/Actual: 37.69 s from 0.5 s is reproduced on paper (D19.0). Live, R1 starts at GO + 0.03 s to prove 230b #3 (the stroke at GO counts): 37.22 s, 372 ds.
Impact: none
Fix: none

WAITING ON AIDEN:
- None. ISSUES #4's optional multi-client run would be a `studio_ui` ask; it is the Game Master's call.

TOTAL: 0 scripts, 0 lines written to Studio (the plan: 37 calls in 6,912 lines)
READY FOR REVIEW
