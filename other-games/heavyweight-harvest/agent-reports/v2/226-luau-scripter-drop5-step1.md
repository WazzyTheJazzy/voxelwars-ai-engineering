=== SCRIPTER REPORT ===
Cycle: giant-pumpkin v2, Drop 5 "The fair's games", the fast build (GM decision 80), core games first (GM decision 81): luau-scripter step 1 (rebase 185 REVISED BUILD ORDER step 3)
Studio: 243a5d40-e977-4672-8c47-bb1fe08dd8d9 (place "Heavyweight Harvest", placeId 94361761899405, universe 10770294697)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/226-luau-scripter-drop5-step1.md
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop5.md (with GM decisions 1-81), reports/v2/185-roblox-architect-drop5-rebase.md (wins where it differs), reports/v2/217 (F1, F2, P2), reports/v2/222 (the audio picks)
Mode: E cross-cutting (step 1 of 3: the shared layer, meaning the rules, config and loading page; the server is step 2 and the client is step 3)
Task: FairRules (new, pure); the Drop 5 rows in Balance and Content, cut to the core games; FolkRules' two conditions and the story check; FairShowcase's two rules; LoadingScreen line 82; and 185's trip rows (the Game Master's note)

Outcome: step 1 is in Studio, written and read back. One new module and five changed Sources went in through ONE execute_luau chunk that never yields (02:54-02:55 UTC 24 Oct), so the place was never half-written. The trip rows went in as one more such chunk at about 03:25 UTC, after the world-builder's A05 moved the crossing (see THE TRIP ROWS). On a live server nothing changes for players: no Fair_* remote or handler exists yet, ReplicatedStorage FairOpen is never set, so every game row, line and card stays hidden, and Fair.LiveEnabled reads false. The one visible difference is the Prize board's title, "Players' top Prize Pumpkins" (217 F2, MUST). I did not save, publish or start a play session. I did not touch PlayerSchema, PlayerData, purchases, ProcessReceipt, MonetizationService, gamemaster/, Workspace.Map, Terrain, ServerStorage.Drop5Stage, StarterGui or ReplicatedStorage.Assets. Step 2 (FairCardService and FairRoundService) is not started. This context had already been compacted once, and two ~1,100-line security-critical services plus their reading would not fit in it without a risk of a half-written module. A fresh run takes them, in the order under REMAINING FOR STEP 2.

SCRIPTS CREATED:
- ReplicatedStorage.Shared.FairRules (ModuleScript, 775 lines; 29,287 B, djb2 2621417319; mirror src-mirror/ReplicatedStorage/Shared/FairRules.luau) — the fair's games on paper. It is pure: it takes no clock, touches no Instance, keeps no state, and requires only Balance, Content, DayMath and SeasonCalendar. The API:
  - Games: gameIndex(id), isEnabled(index), enabledGames().
  - Days: dayOf(t), dayStartsAt(day). featuredAt(t) gives the index, or 0 when no game is enabled. Before FairFeatured.anchor it is the first enabled game of the order; from the anchor it is weekly through the order, with the disabled games left out.
  - pausedAt(t): from finaleAt - 600 to finaleAt + 1200.
  - dayGameAt(t) (185 B6): one of the other enabled games, in Content order, at utcDay % count + 1; nil while paused.
  - Prizes: prizeIndexFor(day). prizeFor(day) returns (row, cropId?, seeds, coins). A "race" row pays the variety racing at the day's last second, one of the season's varieties in the encore, and its fallback outside the race weeks.
  - The card: gameBit, isPunched, punchesFor(index, featured).
  - Marks: tiersFor, cleared, betterBest, isNewBest, markText.
  - The regatta's judge: strokeQuality(dt?) returns (quality, kind). progressAt, finishTime, toDeciseconds, racerProgress.
  - Guess the Weight: notchToLbs, bandFor (0..4), revealAt(guessAt, roundEndsAt, roundSeconds), guessCropFor(day).
  - Lost Ducklings: spotsFor(day, areaOf), a shuffle seeded by Random(day x SpotSalt) that keeps A8's rule.
  - configProblems().
  - No pull or kite function was written (coordinator's scope change).

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.Config.Balance (ModuleScript, 794 -> 938 lines; 36,648 B djb2 4000302063 -> 44,088 B djb2 41830768; mirror src-mirror/ReplicatedStorage/Shared/Config/Balance.luau) — the header's Drop 5 paragraph, plus:
  - RemoteCooldowns: Fair_Start 1, Fair_Input 0.08, Fair_Leave 0.5 and Fair_Guess 1. There is no Fair_Cheer.
  - Bubble.OfferRank { Game = 1, Prop = 3, Talk = 4 } (Kite and Cheer come with S2 and S4).
  - Ui.OptionalGuiWaitSeconds 10 and Folk.SignStoryMaxChars 26.
  - Five Audio rows (see ASSETS USED).
  - The tables FairCard (Holes 3), Fair (LiveEnabled = false), Regatta, Guess, Ducks and Prop.
  [rewrite: 7 line hunks on v751, one Source assignment]
- ReplicatedStorage.Shared.Config.Content (ModuleScript, 2,555 -> 3,172 lines; 91,557 B djb2 3848063940 -> 115,753 B djb2 2765721043; mirror src-mirror/ReplicatedStorage/Shared/Config/Content.luau) — written twice.
  - The step-1 install, 32 hunks, made it 115,295 B djb2 3322466716, 3,166 lines:
    - the header paragraph;
    - the types: LoadingCard gets game? and whileFairOpen?, FolkPerson gets story?, and FairGame, FairPrize, FeaturedRotation, FairRacer, GuessBand and DuckArea are new;
    - Messages 31-37 (FairPunch, FairPrize, FairPennant, FairResult, GuessReveal, DuckFound, DucksHome), numbers only;
    - Text: PrizeRaceTitle "Players' top Prize Pumpkins" (217 F2), TodayBest, TodayBestNone "Be the first today!" (217 P2), the sign and signpost words, MarkSeconds, MarkLbsOff and NestCount;
    - Lines: the host's two lines and B5's nine, in their FairFolk pools; FolkLineWhen gets nine "fair" / "game:<id>" conditions;
    - Copy: the card, buttons, panels, results and reveal; GuessQuestion "How heavy is this {crop}?"; the eleven Load* rows; GrowerStory x6 (217 F1);
    - Attributes and six Tags (the Data Flow names), and the FairFolk story fields;
    - eleven LoadingCards rows;
    - the tables FairGames (pull and kite enabled = false), FairPrizes, FairFeatured, FairRacers, GuessBands, DuckAreas and CollisionGroups, each with a uniqueness assert and an index.
  - The trip rows, 3 hunks: the header line, then trip_fern and trip_theo gain R2 and R7.
  [rewrite: 32 + 3 line hunks, two Source assignments]
- ReplicatedStorage.Shared.FolkRules (ModuleScript, 966 -> 1,024 lines; 32,544 B djb2 1148332473 -> 35,285 B djb2 2669406810; mirror src-mirror/ReplicatedStorage/Shared/FolkRules.luau) — B5 and 217 F1:
  - LineContext gets fair and games, plus export type FairLines.
  - lineContext(t, gathering, fairLines?) takes a third argument. nil means closed, and games lists only enabled FairGames ids.
  - conditionHolds and knownCondition accept "fair" and "game:<id>". The id must be a FairGames row.
  - configProblems checks SignStoryMaxChars, and that every bed's story is a Copy key of 1..26 characters with no placeholder.
  - The header names all of it.
  [rewrite: 14 line hunks]
- ReplicatedStorage.Shared.FairShowcase (ModuleScript, 499 -> 545 lines; 17,988 B djb2 2069741887 -> 20,156 B djb2 2390271019; mirror src-mirror/ReplicatedStorage/Shared/FairShowcase.luau) — B6:
  - It requires FairRules.
  - Options.fairOpen and Clock.fairOpen: an option, else ReplicatedStorage:GetAttribute(Content.Attributes.FairOpen) == true.
  - New rules: featuredGame (the row's game is featuredAt's, it is enabled and it is not paused) and dayGame (dayGameAt). Both need the fair open.
  - programmeAt skips a whileFairOpen row while the fair is closed.
  - configProblems requires a featuredGame or dayGame row to name a FairGames id.
  [rewrite: 11 line hunks]
- ReplicatedFirst.LoadingScreen (LocalScript, 1,335 -> 1,335 lines; 45,104 B djb2 3558936368 -> 45,117 B djb2 4137556077; mirror src-mirror/ReplicatedFirst/LoadingScreen.client.luau) — line 82, `local SHARED_MODULES = { "SeasonCalendar", "DayMath", "FairRules", "FairShowcase" }` (B6). FairShowcase now requires FairRules, so the page waits for it within its cap. [surgical: 1 line]
- Line counts are Source-split counts (string.split on "\n"), as in report 224. All six files end with a newline, have no CR and start with `--!strict`.

REMOTES:
- None. No remote, handler or caller was added, changed or removed, so R1 has nothing new to check. Step 2 adds the handlers of Fair_Start, Fair_Input, Fair_Leave and Fair_Guess, and their RemoteEvents in Main's REQUIRED_REMOTES. Their RateLimiter rows already exist in Balance.RemoteCooldowns. Fair_Cheer (S4) is nowhere: script_grep "Fair_Cheer" finds no match.

INTERFACE CONTRACT:
- The live switch (185 option D): Balance.Fair.LiveEnabled (boolean, false).
  - FairCardService.isOpen() (step 2) is true unless the server counts as live. A server counts as live when it is not Studio, or when it is Studio with ServerStorage attribute Content.Attributes.DevSimulateLive set. A live server opens only once LiveEnabled is true.
  - FairCardService's 1-s pass publishes ReplicatedStorage FairOpen (boolean). Its only writer is FairCardService.
  - Readers: FairShowcase today, and ClientState.fairLines(), which feeds FolkRules.lineContext's third argument, from step 3.
  - Absent or false means closed: every game row, line and card hides.
- Attributes (names in Content.Attributes; writers and readers as in the blueprint's Data Flow, built in steps 2 and 3):
  - ReplicatedStorage: FairDay, FairFeatured, FairPrize, FairPaused, FairOpen, DuckDay, DuckSpot<n>, GuessCrop, GuessOpen and GuessDayShown. There is no GuessGrower (185).
  - Player: CardDay, CardHoles, CardPunched, CardPrizeDay, CardIntroDay, Pennant_<id>, Best_<id>, FairRound, FairRoundId, GuessDay, GuessLbs, GuessRevealAt, GuessTrueLbs, GuessBand, DucksFound, DucksHome and DuckFullDays.
  - The MillPond: RaceState, RaceId, GatherEndsAt, RaceStartsAt, Lane<k>Racer, Progress and FinishDs.
  - Marks: GameId, SpotIndex, Area, ReactKind and SitGroup.
  - Studio test hooks: DevSimulateLive, RoundPhase, ResultKind, CardOpen, PunchKind, Ducklings and Boats.
- Tags (Content.Tags; the world-builder places them): GameStart, GameSign, DuckSpot, DuckHome, PropReaction and SitSpot.
- Config keys:
  - Balance.RemoteCooldowns: Fair_Start = 1, Fair_Input = 0.08, Fair_Leave = 0.5, Fair_Guess = 1.
  - Balance.Bubble.OfferRank = { Game = 1, Prop = 3, Talk = 4 }; Balance.Ui.OptionalGuiWaitSeconds = 10; Balance.Folk.SignStoryMaxChars = 26.
  - Balance.FairCard: Holes 3, FeaturedPunches 2, PennantCoins { 100, 250, 500 }, IntroMinPumpkinsSold 3, IntroIdleSeconds 3, IntroSpotlightSeconds 60, GoalBase 0.40, GoalPerHole 0.15, FinalePauseBeforeSeconds 600, FinalePauseAfterSeconds 1200, PunchHoldSeconds 0.9.
  - Balance.Fair: LiveEnabled false, TickSeconds 0.1, PublishSeconds 0.2, RenderWithinStuds 250, ParadeWithinStuds 150, ExitPivotBeyondStuds 20.
  - Balance.Regatta: Lanes 6, LaneOrder { 3, 4, 2, 5, 1, 6 }, GatherSeconds 8, CountdownSeconds 3, GatherNearStuds 30, RaceMaxSeconds 150, DoneSeconds 4, CourseStuds 60, StrokeStuds 1.28, StrokeGlideSeconds 0.6, SplashBelowSeconds 0.45, RushedBelowSeconds 0.70, GoodUpToSeconds 0.95, RushedShare 0.6, LateShare 0.8, SteadyStrokes 3, RingSeconds 0.8.
  - Balance.Guess: MinLbs 150, MaxLbs 1500, StepLbs 10, MaxNotch 200, StartNotch 50, MinRevealSeconds 30, FlipWithinStuds 40.
  - Balance.Ducks: Count 5, FindStuds 8, HomeStuds 12, CheckSeconds 0.25, PeepStuds 40, PeepEverySeconds { 4, 6 }, FollowGapStuds 2, ParadeWindowSeconds 10, SpotSalt 7919.
  - Balance.Prop: ReactCooldownSeconds 5, HatTipStuds 10, HatTipEverySeconds 20, ScatterStuds 3, ScatterSeconds 0.6, RegroupSeconds 3.
  - Balance.Audio: PunchClack, PennantFlap, PennantBell, GameStart and PaddleSplash.
- Content tables:
  - FairGames. Its order is the game index, append only: bit g - 1 of a card's punched mask is FairGames[g]. The rows: 1 guess (reach 16), 2 ducks (reach 0), 3 regatta (reach 30), 4 pull (enabled false), 5 kite (enabled false).
  - FairPrizes (6). Day d pays row d % 6 + 1.
  - FairFeatured: anchor 1793980800, everySeconds 604800, order { regatta, pull, kite, ducks, guess }.
  - FairRacers: mabel 39, theo 43.5, rosie 46, fern 49 and bert 53 s. Text.SignRacers prints these, and configProblems checks that they agree.
  - GuessBands: 0.20, 0.10, 0.05 and 0.02.
  - DuckAreas, which must hold fair and hill.
  - CollisionGroups: FolkRigs, Characters.
- Authority (built in step 2): the server owns the day, the featured game, the pause and the prize. It also owns every punch, pennant, best and payout (one PlayerData.update in FairCardService.recordResult); the race's judge, finish and places; the mystery weight, which is never published before the reveal; the band; and the duckling spots and finds. The client sends only intent: gameIndex/option, kind/value, notch, or nothing.

INSTANCES CREATED:
- None besides the script above. Every module Clone that a check required was never parented, and was destroyed in its chunk. The staged text lived only in the Edit VM's memory (_G.__d5s1, never part of the place) and was cleared at 03:1x UTC.

ASSETS USED:
These are report 222's picks. Each is under "verified" in content/assets.json, and nobody has listened to them yet.
- rbxassetid://9118826892 — Scissors Snap 1 (SFX). Balance.Audio.PunchClack: volume 0.35, regionEnd 0.3 (verified.200).
- rbxassetid://9113818130 — Cloth Flap 3 (SFX). Balance.Audio.PennantFlap: 0.3, regionEnd 0.3 (verified.203).
- rbxassetid://9116223604 — Large Metal Triangle Single Ringing Hits 1 (SFX). Balance.Audio.PennantBell: 0.25 (verified.204). It is the bell half of 222's pair, because an Audio row holds one id.
- rbxassetid://9119976843 — Temple Blocks Impact Single Soft Strikes 11 (SFX). Balance.Audio.GameStart: 0.35 (verified.206).
- rbxassetid://9117137917 — Oars Fast Rowing In Water Away At Tail 2 (SFX). Balance.Audio.PaddleSplash: 0.3, regionEnd 0.4 (verified.208).
- Left out:
  - DucklingPeep and CountryMoo have no take (222), so there is no id 0.
  - PedalCreak, WheelSpin and KiteFlutter go with S1 and S2.

SCHEMA MODULE: src-mirror/ServerScriptService/Services/PlayerSchema.luau (relative to T-Interactive/games/giant-pumpkin/; the game's foreman.json dataSchemaFile, unchanged; SCHEMA_VERSION 4, frozen by decision 16; PlayerData untouched)

FIXES APPLIED:
- N/A (a build step, no fix list)

THE TRIP ROWS (the Game Master's note: written and read back):
- **Why now.** At 03:1x UTC a read-only check found the crossing marks already at their new places. X_V2a stands at (92.50, 1.00, -104.50), X_V2b at (110, -104.5) and X_V2c at (128, -102.5), and R2 (89, -92) and R7 (91.5, -92) exist. The world-builder's install status shows "A05 Trips' lawn crossing applied" at about 02:45 UTC. With step 1's rows, trip_fern and trip_theo still walked R1 > X_V2a (42.6 studs) and X_V2a > R8 (42.5). The Game Master's note asked for the same rows while I was writing them.
- **The write.** One non-yielding chunk (routes-install.luau). It:
  - refused unless Content was step 1's text;
  - built the new text from 3 line hunks (plain find, unique, in order, backward replay equal);
  - compiled it with loadstring;
  - wrote it and read it back;
  - required a clone and compiled every FolkRoutes row on the world's 83 FolkMarks with FolkRules.compileRoute, as FairFolk does;
  - would have put step 1's text back on any failure.
  It returned:
  `ROUTES INSTALLED: ReplicatedStorage.Shared.Config.Content 115753 B djb2 2765721043, 3172 lines | after: 9 routes compile on 83 FolkMarks; trip_fern slack 357.1 s, longest leg 30.0, trip_theo slack 348.6 s, longest leg 30.0 | before (step 1's rows): trip_fern's longest leg is 42.6 studs`
- **The rows, as script_read shows them:**
  - trip_fern, going out: lines 2480-2482 are `{ mark = "R1", kind = "walk" },` / `{ mark = "R2", kind = "walk" }, -- Drop 5: the crossing moved (rebase 185)` / `{ mark = "X_V2a", kind = "walk" },`.
  - trip_fern, coming back: lines 2494-2496 are `{ mark = "X_V2a", kind = "walk" },` / `{ mark = "R7", kind = "walk" }, -- Drop 5: the crossing moved (rebase 185)` / `{ mark = "R8", kind = "walk" },`.
  - trip_theo: the same rows at 2534-2536 and 2550-2552.
  - Content's header (lines 68-70) names them.
- **The chains, read back from a clone of the written Content.** Both equal world/d5-70-marks-routes.luau's proof chains: `equals d5-70's chain: true`.
  - trip_fern (49 steps): H_FERN X_Y1 S5 S6 S7 X_N6C7c X_N6C7b X_N6C7 N8 N7 N6 X_Y2 X_E1 X_E2 X_E3 X_G1 R1 R2 X_V2a X_V2ae X_V2at X_V2b X_V2c X_V2 T2R X_V2 X_V2c X_V2b X_V2at X_V2ae X_V2a R7 R8 X_G1 X_E3 X_E2 X_E1 X_Y2 N6 N7 N8 X_N6C7 X_N6C7b X_N6C7c S7 S6 S5 X_Y1 H_FERN
  - trip_theo (51 steps): H_THEO X_Y1 S5 S6 S7 X_N6C7c X_N6C7b X_N6C7 N8 N7 N6 X_Y2 X_E1 X_E2 X_E3 X_G1 R1 R2 X_V2a X_V2ae X_V2at X_V2b X_V2c X_V2 X_V3 T3R X_V3 X_V2 X_V2c X_V2b X_V2at X_V2ae X_V2a R7 R8 X_G1 X_E3 X_E2 X_E1 X_Y2 N6 N7 N8 X_N6C7 X_N6C7b X_N6C7c S7 S6 S5 X_Y1 H_THEO
- **The legs on the moved marks.**
  - R1 > R2 is 30.0 studs; rosie, bert and trip_mabel already walk this leg.
  - R2 > X_V2a is 13.0, X_V2a > R7 is 12.5 and R7 > R8 is 30.0.
  - The new legs R2 > X_V2a and X_V2a > R7 are on the world-builder's proof list (d5-70 "moved"; 185 World Layout 1). 185's fallback, if they do not prove, is Folk.GrowerRota = { "mabel" }, a Balance row that is mine to write.

HOW THE WRITES WERE MADE:
- **Base.** A read-only probe at 02:12 UTC returned `55 scripts, djb2 sum 119036505463 (expect 55 / 119036505463)`. It also showed: FairRules none; all five targets "mirror true", at the src-mirror rows of HEAD (589c2af; src-mirror is unchanged to 7ff7153); editor docs none; ServerStorage attributes none; IsEdit true. The base is v751, not 185's v586.
- **Local build** (scratch luau-scripter-226/):
  - The final texts were written against the mirror files.
  - StyLua 2.5.2 `--check` with the game's stylua.toml gives exit 0, and Selene 0.29.0 with the game's selene.toml gives 0 errors, 0 warnings, 0 parse errors. Both were re-run now on the six final files and on the routes' Content.
  - gen.mjs cut 65 line hunks (BUILD b92d762c). Forward replay on the mirror gives each final text, and backward replay on each final gives the mirror. decode-check.mjs decodes every staged string as Luau reads it.
- **Staging.**
  - stage-1..4.luau, 22.6 / 25.7 / 17.3 / 20.0 KB, put 133 parts into _G.__d5s1. Each part was checked on arrival by bytes and djb2. They wrote no Instance and no Source.
  - test.luau (pre-write) built all six final texts from Studio's live Sources and the staged parts, and loaded them in a fresh sandbox (loadstring and setfenv, a virtual FairRules child). It returned `RESULT 93 pass, 0 FAIL`.
- **The install** (install.luau, 15,325 B, djb2 2386453087). One chunk, no yield between the writes and the return:
  - It asserts the place, IsEdit, the six targets and Sources at v751, and that nothing is open in an editor.
  - It compiles every built text.
  - It writes the five Sources, then creates FairRules with Instance.new, then Name and Source, then Parent.
  - It reads every write back.
  - It runs the quick checks on the written Sources: they load fresh, FairRules, FolkRules and SeasonCalendar configProblems are empty, and LiveEnabled is false.
  - On any failure it would have put every old Source back and removed FairRules.
  It returned `INSTALL d5s1 b92d762c: PASS, written in one chunk with no yield`, with the six rows as listed above.
- **The trip rows:** routes-install.luau, 12,089 B, djb2 1562756261 (THE TRIP ROWS).
- **The 93 checks**, run before and after the write:
  - the loads;
  - the switch, the cut and the counts;
  - each configProblems;
  - FairRules at its edges: days, the featured turn before, at and after the anchor and skipping pull and kite, the pause, the day game, prizes including race weeks and the encore, bits, tiers, bests, markText;
  - the judge's edges. 47 good strokes at 0.80 s finish at 37.188 s; 46 never finish; a first stroke at 0.5 s gives 376 ds; rushed strokes every 0.6 s give 463 ds; mashing never finishes;
  - Guess: bands, notch, reveal and the day's crop;
  - Ducks: A8's rule on 42 days, and the same spots for a day;
  - the fair lines closed, open, and cut-games-unsaid;
  - the loading programme at five clocks. Thu 5 Nov 12:00 open gives fairgames, season, featured_regatta, week, evenings. Thu 5 Nov closed gives season, week, evenings, weighoff, grow. Fri 13 Nov 17:00 gives season, featured_ducks, week, evenings, day_guess. Sat 28 Nov 17:55 (the pause) gives no game row. Mon 30 Nov gives over, featured_regatta, day_ducks, weighoff, grow.

ADAPTATIONS (185 was written against v586, and today's base is v751):
- **The anchors that moved (4.1.2-4.1.4).** Every hunk was found by unique text, never by line number.
  - Content's LoadingCard type is at 224 (185: 217-234), the FairFolk pools at 1705-1862 (185: 1671-1797) and FolkRoutes trip_fern/trip_theo at 2044/2096 (185: 1997/2049).
  - Balance's new Audio rows follow 4.1.4's CatBell, and the new tables follow the Cat table.
  - FolkRules (966 lines), FairShowcase (499) and LoadingScreen's line 82 are unchanged since v586, so 185's anchors held: LineContext 132, lineContext 707-724, conditionHolds 734, knownCondition 774, Rules 240, configProblems 492.
- **The copy.** GM decision 22 (#2, #5; report 190) replaces 185's drafts with the keys unchanged:
  - Lines: TheoGames "Guess the Weight at the field gate. I was close!", TheoPull "Tractor Pull? Keep the needle in the green!", FernGames "Oh, the ducklings are lost again. Help them home!" and KidDucks "I found a duckling! It waddled after me!".
  - Copy: LoadGamesWhen "A fresh Fair Card every day", LoadGamesLead "Race a pumpkin boat, guess a weight, find ducklings!", LoadGuessLead "Guess how heavy today's mystery pumpkin is." and LoadKiteLead "Fly a kite by the windmill. Ride the gusts!".
  - HostFeatured is "{game} counts double on your Fair Card this week!".
  - The other five lines and seven programme rows keep 185's words.
- **The protection reaches the loading page.** LoadingCard gains whileFairOpen, and the fairgames row sets it. featuredGame and dayGame need the fair open. Without these, a mid-build publish would show "New: the fair's games" from Mon 2 Nov with the games shut.
- **Reach has one source.** Content.FairGames[g].reachStuds (guess 16, regatta 30, ducks 0) replaces the blueprint's Guess.ReachStuds and Regatta.ReachStuds, which are not in Balance.
- **Audio.** 222's PennantFlap pair is two rows, PennantFlap and PennantBell.
- **prizeFor(day).** It drops the blueprint's prizeFor(day, t): the race variety is the one racing at the day's last second, so the printed prize holds all day, and on a Friday it is the new week's. The card shows tomorrow's prize from prizeFor(day + 1).
- **strokeQuality(dt?).** nil (the first stroke after GO) is a good stroke. The regatta's mark is FinishDs, whole deciseconds (floor), so "under 40 s" is 399 ds or less.
- **lineContext's games list** holds only enabled rows, so a cut game's lines never play, even with the fair open.
- **GuessQuestion and the grower.** GuessQuestion is "How heavy is this {crop}?", and there is no GuessGrower (185 A7).
- **The PrizeRaceTitle words change on publish.** They are 217 F2's and MUST, and they are the only visible difference (Prize board and SeasonPage).
- **Not written in step 1:**
  - Portraits (the Game Master's; ISSUES #1).
  - PlayerData's header Writers line and review 188 #5's comment. They ship with Drop 5 once the services exist (decision 16 Q1), and the task froze PlayerData for this step.

WHERE EACH CUT IS CONFIGURED (GM decision 81, core games first):
- **S1, the Tractor Pull.**
  - Content.FairGames row 4 `id = "pull"` has `enabled = false`. FairRules.isEnabled and enabledGames skip it; so do featuredAt (FairFeatured.order skips it), dayGameAt and FolkRules.lineContext ("game:pull", so TheoPull is silent). FairShowcase never shows featured_pull or day_pull.
  - Not written: Balance.Pull, the pull functions in FairRules, the Audio rows PedalCreak and WheelSpin, the Copy rows PullCount and the pull's panel, and TractorPullService.
  - The kept rows wait for Drop 5.1: FairGames row 4, LoadingCards featured_pull and day_pull, Copy LoadPullLead and Lines TheoPull. 185 requires that "a cut game's rows stay but never show".
- **S2, Kite Hill.**
  - Content.FairGames row 5 `id = "kite"` has `enabled = false`, with the same effects as S1: BertGames is silent, and featured_kite and day_kite never show.
  - Not written: Balance.Kite, the kite functions, KiteFlutter, Copy GustComing, KiteLeft and ButtonLook, OfferRank's Kite, and KiteService.
  - Text.SignpostKite "Kite Hill" stays, because the lookout stays a place (the Scope cut; the world-builder's B05).
- **Holes 3.** Balance.FairCard.Holes is 3. FairRules.configProblems checks that the enabled games can fill it: 3 + FeaturedPunches 2 - 1 >= 3.
- **S3, the trailer ride.** Nothing written: no ButtonRide and no RideSpot copy (the world-builder holds RIDE_SPOT).
- **S4, the cheer.** No Fair_Cheer cooldown, no remote, no Ui_Notify row 38, no Regatta.CheerStuds, no OfferRank Cheer and no CheerButton copy.
- **S5, the rail pennant pop.** Nothing written; PlotSigns is untouched.
- **S6, the duckling keepsake.** No Ducks.KeepsakeDays, so step 2's DucklingService writes no keepsake.
- **The ~25 polish items.** Nothing written.
- **To ship Drop 5.1:**
  - set the two `enabled` rows true and FairCard.Holes to 5;
  - add Balance.Pull and Kite, the pull and kite functions, the three audio rows, the Copy rows, OfferRank's Kite = 1 and Cheer = 2, Fair_Cheer and Ui_Notify 38;
  - add TractorPullService and KiteService.
  The FairGames order never changes.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
  - The install's and the routes chunk's own read-backs are given above.
  - A separate read-only verify at 02:57 UTC gave the six rows, each with line 1 "--!strict", and `census: 56 scripts (expect 56), djb2 sum 119594077441 (expect 119594077441), FairRules instances 1`.
  - script_read of the last 20 lines of all six (02:57 UTC; Content again at 03:26 after the routes): each ends where its file ends.
    - Balance ends `return deepFreeze(Balance)`.
    - FolkRules, FairShowcase and FairRules end `return table.freeze(<Module>)`.
    - LoadingScreen, a LocalScript, ends `end)`.
    - Content's lines 3153-3172 end `CollisionGroups = CollisionGroups,` / `})`.
  - inspect_instance shows FairRules as a ModuleScript under ReplicatedStorage.Shared whose Source starts with `--!strict`.
- [x] Require a Clone of each new or changed ModuleScript. pcall(require, clone) for each:
  - Balance: loads (table), Fair.LiveEnabled false.
  - Content: loads (table), FairGames 5, Messages 37. It loads again after the routes.
  - FolkRules, FairShowcase and FairRules: load (table).
  LoadingScreen is a LocalScript, so it is not required. Its changed Source compiled in the install's pre-write compile.
- [x] Fresh loads after the routes, read-only. Every shared module loaded from its current Source (loadstring, with a require that loads Sources the same way, so no cache is involved):
  - FairRules.configProblems 0, FolkRules 0, SeasonCalendar 0.
  - FairShowcase.configProblems 22, all Portraits keys (ISSUES #1).
  - Fair.LiveEnabled false; FairCard.Holes 3; FairGames guess=true ducks=true regatta=true pull=false kite=false.
  - Both trips hold "R1 R2 X_V2a" and "X_V2a R7 R8".
- [x] Remote cross-reference (R1): no remote changed
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 1. script_grep `ProcessReceipt%s*=[^=]` finds only ServerScriptService.Services.MonetizationService:385 `MarketplaceService.ProcessReceipt = MonetizationService.processReceipt`. It is untouched.
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3). No handler was added (step 2 adds them, RateLimiter first).
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = 4. No DataStore call is in any change, and no chunk opened a store.
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2).
  - FairRules' named locals are units and rule facts, each commented: SECONDS_PER_DAY, DS_PER_SECOND, the finish search's FINISH_STEPS, A2's three tiers, a 31-bit mask, A8's one hill spot.
  - loadstring appears only in my Edit tool chunks. Fair.LiveEnabled = false is a release switch, not a permission flag.
- [x] script_grep (all scripts, Lua patterns; case-insensitive):
  - `[^%.%w_]wait%(` gives 10 hits, all `:Wait()` on signals in others' scripts (FairClient 38, Fx 129, Main 179, PlayerData 694/980/1057/1162, GardenService 1481, MonetizationService 146, StageService 516). None is in my modules.
  - `[^%.%w_]spawn%(`, `loadstring` and `TODO`: no matches.
  - `needleStep` and `windAt`: no matches, so no pull or kite rule was written.
- [x] Fair.LiveEnabled reads false: from the clone require; from the Balance Source line `\t\tLiveEnabled = false,`; and from the fresh load.
- [x] Instances proved with search_game_tree / inspect_instance. FairRules is the only new instance, and there is exactly one of it. The final read-only check (03:1x UTC) returned `Dev* attributes: none | ServerStorage attributes: none | AgentHelpers: none | ReplicatedStorage FairOpen nil | ProcessReceipt sites 1`. get_studio_state shows Edit only.
- [x] get_console_output: nothing came from my chunks (ISSUES #5 lists the lines that are there).
- [x] Lint on the same bytes. StyLua --check gives exit 0; Selene gives 0 errors, 0 warnings, 0 parse errors (six files, plus the routes' Content). The Game Master's mirror-gate is the gate of record.
- [ ] The type check (Studio's Script Analysis, which --!strict drives)
  Not checked: the MCP cannot read Script Analysis, and loadstring compiles without types.
- [ ] Runtime behaviour in a play session
  Not run: the task allows Edit only. The modules are pure and were exercised in Edit by the 93 checks, so I do not think a session is essential for step 1. Step 2's D18-D26 drills run the live paths.

ROLLBACK:
Proved by dry runs; nothing was written.
- **Dry runs.**
  - restore.luau with DRY_RUN true returned `RESTORE DRY RUN, nothing written: Balance -> 36648 B djb2 4000302063, 794 lines | Content -> 91557 B djb2 3848063940, 2555 lines | FolkRules -> 32544 B djb2 1148332473, 966 lines | FairShowcase -> 17988 B djb2 2069741887, 499 lines | LoadingScreen -> 45104 B djb2 3558936368, 1335 lines | FairRules -> removed`. It ran before the routes.
  - routes-undo.luau with DRY_RUN true returned `ROUTES UNDO DRY RUN, nothing written: Content 115753 B djb2 2765721043, 3172 lines -> 115295 B djb2 3322466716, 3166 lines (step 1's: true)`. The call I sent left out the file's unused routeCheck helper.
- **Back to v751, in Edit only:**
  1. routes-undo.luau with line 2 set to `local DRY_RUN = false`. Undo the trip rows only together with the world's A05 undo; otherwise the old 42.6-stud legs return.
  2. stage-1..4.luau, which re-stage _G.__d5s1.
  3. restore.luau with line 5 set to `local DRY_RUN = false`. It writes the five v751 Sources back and removes FairRules in one chunk.
  4. The census then reads 55 scripts, sum 119,036,505,463.
- **The other way back** is the five mirror files at 589c2af plus deleting FairRules. They are the same bytes.
- **The chunk files.** All are in C:\Users\aiden\AppData\Local\Temp\claude\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\0f8eab21-8a65-4353-814e-054003be0777\scratchpad\luau-scripter-226\:

  | File | Bytes | djb2 |
  |---|---|---|
  | out\stage-1.luau | 22,612 | 372853791 |
  | out\stage-2.luau | 25,658 | 587672287 |
  | out\stage-3.luau | 17,255 | 3426959656 |
  | out\stage-4.luau | 20,041 | 1364652381 |
  | out\test.luau | 28,090 | 218757482 |
  | out\install.luau | 15,325 | 2386453087 |
  | out\verify.luau | 26,978 | 2041700418 |
  | out\restore.luau | 9,508 | 45830996 |
  | routes\routes-install.luau | 12,089 | 1562756261 |
  | routes\routes-undo.luau | 10,138 | 1147499532 |

  - The step-1 texts are in final\ and the routes' Content in routes\final2\.
  - verify.luau expects step 1's Content, so it is superseded by the fresh-load check above.

STATE LEFT:
- Studio:
  - Edit only, with no lock.
  - 56 scripts, djb2 sum 119,037,331,768. That is v751's 119,036,505,463 with the five new Sources and FairRules.
  - _G.__d5s1 is cleared, and there are no Dev* attributes, no ServerStorage attributes, no AgentHelpers and no FairOpen. ProcessReceipt sites: 1.
  - I did not save or publish, and the MCP cannot.
  - The place is safe to publish as it stands: the games are off and hidden, and saves are untouched. Alt+P stays Aiden's, after the Game Master's ready message.
- Repo: only this report. src-mirror/ still holds v751 until the Game Master's mirror step. The mirror should show exactly one new file (FairRules.luau) and five changed files, at the bytes and djb2 above.

REMAINING FOR STEP 2:
The server, in this order, each module whole and never half-written:
1. **Balance, a small hunk first.** Add Fair.PassSeconds = 1 for FairCardService's 1-s pass and GuessService's reveal pass; there is no such key yet. If world-builder's d5-71 does not prove R2 > X_V2a and X_V2a > R7, set 185's fallback Folk.GrowerRota = { "mabel" }.
2. **ServerScriptService.Services.FairCardService** (blueprint Scripts Detail, plus 185):
   - isOpen() as in the INTERFACE CONTRACT: LiveEnabled, RunService:IsStudio() and ServerStorage DevSimulateLive.
   - init: checkConfig (FairRules.configProblems); resolve the GameSign signs, the signposts (SignpostRegatta; SignpostKite stays a place) and the rails.
   - The 1-s pass publishes FairOpen, FairDay, FairFeatured, FairPrize and FairPaused. While closed, every path refuses.
   - recordResult(player, gameId, result) is ONE PlayerData.update. It:
     1. rolls the card to today;
     2. punches on a first clear with FairRules.punchesFor, capped at FairCard.Holes;
     3. pays the prize once a day (prizeDay);
     4. pays pennant coins from FairCard.PennantCoins;
     5. keeps the better best (betterBest);
     6. runs extra;
     7. sets introDay.
   - After the commit: the publisher, the Card*, Pennant_* and Best_* attributes, Ui_Notify rows 31-34 (numbers only), today's best (Text.TodayBest / TodayBestNone), signs and rail, analytics.
   - It also needs onJoin, clear, setPublisher(fn) and dev (Studio).
   - It requires PlayerData, Analytics, SeasonService (now() only) and FairRules.
3. **FairRoundService:**
   - Fair_Start, Fair_Input and Fair_Leave. Each handler runs RateLimiter first, then typeof and range, PatchIndex and canWrite, then isOpen() as the first state check.
   - Reach is checked against the GameStart mark (tag GameStart, GameId, Lane), within Content.FairGames[g].reachStuds.
   - One round per player; the FairRound and FairRoundId attributes; register/endRound/inRound/clear/dev.
   - The only input kind now is "Stroke". There is no Fair_Cheer.
4. **RegattaService:**
   - Idle > Gathering > Racing > Done, on Balance.Regatta: LaneOrder, GatherSeconds, CountdownSeconds, RaceMaxSeconds, DoneSeconds.
   - The judge is FairRules.strokeQuality, progressAt, finishTime and toDeciseconds. The racers come from Content.FairRacers with racerProgress.
   - It simulates at 10 Hz (Fair.TickSeconds) and publishes lanes at 5 Hz (Fair.PublishSeconds).
   - The result is recordResult(player, "regatta", { tier = finishDs or 0, best = finishDs, place }).
   - A leaver gets a DNF, and there is a cap of 6. It also needs dev("Race").
5. **GuessService** (no grower):
   - The day's crop is FairRules.guessCropFor. A server-random true weight in Guess.MinLbs..MaxLbs on StepLbs is never published before the reveal.
   - The Runtime.Guess.Mystery model; the GuessCrop, GuessOpen and GuessDayShown attributes.
   - Fair_Guess(notch): RateLimiter, whole 0..Guess.MaxNotch, isOpen, not paused, GuessOpen, not already today, and reach FairGames guess.reachStuds (16) from the GuessAnchor. Then ONE update stores fair.guess = { day, lbs = notchToLbs, trueLbs, revealAt = FairRules.revealAt(...) }, using ContestService's published ContestEndsAt and Balance.Contest.RoundSeconds.
   - The 1-s reveal pass and the join path: bandFor, recordResult (a punch only if the guess's day is today), Ui_Notify 35, GuessTrueLbs. It also needs dev("Guess", lbs).
6. **DucklingService:**
   - FairRules.spotsFor(day, areaOf from the DuckSpot tags' SpotIndex and Area) writes DuckDay and DuckSpot1..5.
   - The 4-Hz pass (Ducks.CheckSeconds) runs with FindStuds and HomeStuds, and a mask update per find.
   - On all five home: recordResult with tier = fullDays + 1. There is no keepsake (S6 cut).
   - DucksFound, DucksHome and DuckFullDays; parades; Ui_Notify 36-37; dev("Ducks", csv).
7. **Main:**
   - REQUIRED_REMOTES gets Fair_Start, Fair_Input, Fair_Leave and Fair_Guess (the RemoteEvents, created idempotently and proved). RUNTIME_SUBFOLDERS gets "Guess".
   - Init order: ... ContestService > FairCardService > FairRoundService > RegattaService > GuessService > DucklingService, then FairCardService.setPublisher(GardenService.publish).
   - Joins and leaves in the blueprint's order, without TractorPull and Kite.
   - #64 at runtime: the Content.CollisionGroups FolkRigs and Characters groups, registered if absent and not collidable with each other; Hub.People parts and characters assigned (185 Main).
   - DevHooks op Fair.
8. **Analytics:** the custom names FairRoundStarted, FairCleared, FairCardFull, FairPennant, GuessMade, DuckFound and DucksAllHome (17 of 100).
9. **PlayerData's header**, with the Game Master's go, since the task froze it for step 1:
   - the Writers line naming FairCardService, GuessService and DucklingService (decision 16 Q1);
   - review 188 #5's comment on the whole-number map helper (bests).
   Comment-only, with no byte change in the save path.
10. **Then the Game Master:** mirror and mirror-gate; the reviewer's server lens (isOpen in every handler, #64's effect on taps and raycasts); drills D18, D19 and D22-D26 (D20 and D21 move to Drop 5.1); D25 (the closed fair) with DevSimulateLive.
- **Client step 3, noted here so nothing is lost:**
  - ClientState.fairLines() feeds FolkTalk's lineContext third argument; FairClient's SHARED_NAMES gets FairRules.
  - Sfx GROUP_OF rows for PunchClack, PennantFlap, PennantBell, GameStart and PaddleSplash (ISSUES #3).
  - The boat's draft and the riders' hips (decision 22 #1).
  - The 15 literal FireServer sites cross-check.

ISSUES:
#1 [MEDIUM]: the games' portraits are not in Config.Portraits yet (the Game Master's module)
Location: ReplicatedStorage.Shared.Config.Portraits; reported by FairShowcase.configProblems
Expected: the Items keys FairCard, Game_guess, Game_ducks, Game_regatta, Game_pull and Game_kite, and the Portraits.Loading keys Regatta, Guess, Ducks, Pull and Kite (185 B6: "configProblems needs all five even if S1 or S2 is cut").   Actual: 22 problems, 2 per game row, for these 11 keys.
Impact: none on live while FairOpen is unset. Once FairOpen is true (Studio after step 2, live after the last write), the game rows show with no picture and no icon; FairShowcase gives "" for a missing portrait, so nothing errors. Playtester Test 6 would fail.
Fix: Game Master — add the keys: the portraits of decision 24, and the five Loading frames after stage B (the Mill Pond, Guess stand and duck pond are applied in Studio now).

#2 [MEDIUM]: two date rows still assume the Thu 5 Nov release
Location: Content LoadingCards `fairgames` (from 1793577600, Mon 2 Nov 00:00 UTC, to 1794585600, Fri 13 Nov 16:00 UTC) and Content.FairFeatured.anchor 1793980800 (Fri 6 Nov 16:00 UTC)
Expected: dates that fit an Alt+P about Mon 26-Wed 28 Oct (decisions 80-81).   Actual: 185's dates, as the task gave them.
Impact: from the release to Sun 1 Nov, the loading page shows no "New: the fair's games" card. Until Fri 6 Nov the Regatta is the featured game (x2), and from then the turn runs weekly regatta > ducks > guess. Nothing breaks.
Fix: architect / Game Master — pick the two dates (decision 80 notes featuring starts about Mon 2 Nov at the earliest). Then luau-scripter changes two numbers in one Content hunk.

#3 [LOW]: the five new sounds are pooled and preloaded on every join already
Location: StarterPlayer.StarterPlayerScripts.Client.Sfx init (`for key, row in Balance.Audio do ... poolOf(key)`)
Expected: the client plays them from step 3.   Actual: Sfx.init pools every non-looped Audio row, so 5 short Sounds are created and preloaded per client from now on, in the default SoundGroup (no GROUP_OF row yet). Nothing plays them.
Impact: 5 small extra preloads per join; nothing audible.
Fix: luau-scripter (step 3) — GROUP_OF rows for the five keys.

#4 [LOW]: the type check was not run
Location: the six scripts above
Expected: Script Analysis clean under --!strict.   Actual: not readable through the MCP; loadstring compiles without types; StyLua and Selene are clean.
Impact: a type error would show only as an analysis warning in Studio. Luau's runtime does not enforce types.
Fix: luau-reviewer — the type-level read in review.

#5 [LOW]: console lines that are not from this run's chunks
Location: get_console_output
Expected: nothing new from luau-scripter.   Actual: these are present:
- `LoadStringEnabled is not a valid member of ServerScriptService` (AssistantCommand, line 9). The world-builder's transcript shows a 02:43 UTC probe chunk reading `game:GetService("ServerScriptService").LoadStringEnabled`.
- `AssistantCommand:11: attempt to index nil with 'FontFace'`. This is a UI property; none of my chunks names it.
- The PlayerData lines on store `GiantPumpkinPlayer_v1_Studio_d17m`, which date from the Game Master's D17 drills before this run.
- UIBlox warnings.
Impact: none.
Fix: none needed. Each specialist owns its own chunks.

WAITING ON AIDEN:
- None

TOTAL: 6 scripts, 7789 lines (FairRules 775 + Balance 938 + Content 3172 + FolkRules 1024 + FairShowcase 545 + LoadingScreen 1335; 1,640 of them new in this step; 289,686 B)
READY FOR REVIEW
