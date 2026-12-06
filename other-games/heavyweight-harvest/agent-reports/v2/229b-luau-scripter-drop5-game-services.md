=== SCRIPTER REPORT ===
Cycle: giant-pumpkin v2, Drop 5 "The fair's games", the fast build (GM decision 80), core games first (GM decision 81): luau-scripter step 2b, the three game services
Studio: 243a5d40-e977-4672-8c47-bb1fe08dd8d9 (place "Heavyweight Harvest", placeId 94361761899405, universe 10770294697)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/229b-luau-scripter-drop5-game-services.md
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop5.md (A3, A4, A7, A8, Scripts Detail, Data Flow, Config, World Layout, GM decisions 1-81); reports/v2/185 (wins where it differs); report 226's INTERFACE CONTRACT and REMAINING FOR STEP 2 items 4-6; report 227 (the world); report 228b section 11; the coordinator's 12 rules (2026-10-25, after 229a)
Mode: E cross-cutting (step 2b of 3: the game services, written to step 2a's contract; Main, the remotes and Analytics are step 2c)
Task: NEW RegattaService, GuessService and DucklingService in ServerScriptService.Services, each written whole in one non-yielding chunk with a read-back and a restore path; not wired into Main

Outcome: the three modules are in Studio, read back, and tested. Each went in through one non-yielding chunk that refused unless the staged text was the linted build, then created the ModuleScript, read it back and would have removed it on any difference. GuessService then took one surgical edit (the remote binding's name, for remote-audit's R1 pairing), also one chunk with a put-back path. No module is required by Main yet, so nothing runs on any server, live or Studio, until step 2c wires them. Every path also refuses unless FairCardService.isOpen(), and a closed fair gets no attribute, model or write from these modules. I tested against step 2a's real FairCardService and FairRoundService as Studio holds them (loaded fresh in a sandbox), and against stubs to the contract: 111 and 110 checks pass, 0 fail, on the written Sources. I did not save, publish or start a play session. I did not touch Balance, Content, FairRules, FairCardService, FairRoundService, Config.Portraits, Main, Analytics, PlayerSchema, PlayerData, purchases, ProcessReceipt, MonetizationService, Workspace.Map, gamemaster/ or any repo file other than this report.

SCRIPTS CREATED:
- ServerScriptService.Services.RegattaService (ModuleScript, 853 lines; 28,562 B, djb2 220595932; mirror src-mirror/ServerScriptService/Services/RegattaService.luau) — the Pumpkin Regatta.
  - The race runs Idle > Gathering > Racing > Done on Balance.Regatta. A start opens a gathering (RaceId + 1). Players take lanes in LaneOrder { 3, 4, 2, 5, 1, 6 }, at most Lanes (6); the 7th is refused "full" and waits for the next race.
  - The empty lanes hold the fair's racers (Content.FairRacers) in Content order, in LaneOrder. A lone player has Mabel in lane 4, Theo in 2, Rosie in 5, Fern in 1 and Bert in 6.
  - The countdown (CountdownSeconds 3) starts once every player within GatherNearStuds (30) of the dock's GameStart mark has a lane, once the lanes are full, or at GatherSeconds - CountdownSeconds. So a lone player waits 3 s and nobody waits more than 8 s. A player may join until GO.
  - The judge: each stroke's server arrival stamp, on the race clock (t - RaceStartsAt), goes through FairRules.strokeQuality of the gap from the last stroke the server took. The first stroke after GO is good. A splash is a taken stroke too, so mashing never makes headway. Only strokes with headway are kept, at most about 79 before a finish.
  - Every Fair.TickSeconds (0.1) it takes FairRules.progressAt. A finish is found with finishTime, which is exact, so the tick never moves a mark, and toDeciseconds.
  - The place counts every lane that finished earlier: a racer at its paceSeconds, a player at its exact finish. It is final at the finish, because a lane still paddling finishes later.
  - Results: recordResult(player, "regatta", { tier = finishDs, best = finishDs, place }), then FairRoundService.endRound. A player still paddling at RaceMaxSeconds (150) gets { tier = 0 }, the DNF.
  - abandon (Fair_Leave, a leave, the fair closing) gives the same DNF result, per the coordinator's rule 6. A gathering leaver's lane goes back to the racers. FairRoundService clears the round.
  - The race is Done once every player is done, for DoneSeconds (4), then Idle. On the Done step the racers still on the course get their known FinishDs.
  - The backup release (rule 11): once the race is over, a rider is pivoted onto its lane's Dock.Planks.Lane<k>Exit if it is still on its lane's water (within half the lane spacing, 5 studs, of the course line from Lane<k>Start) and more than Fair.ExitPivotBeyondStuds (20) from that exit. "Over" means Done ends or the race is called off. The pivot lifts the root by HipHeight + half the root's height and faces the land. A player who walked off is never moved (ISSUES #4).
  - The Mill Pond attributes (written on change; times are workspace:GetServerTimeNow()):
    - RaceState, RaceId;
    - GatherEndsAt: the latest GO, then GO itself once the countdown runs, 0 when not gathering;
    - RaceStartsAt: GO, 0 before the countdown;
    - per lane, Lane<k>UserId, Lane<k>Racer, Lane<k>Progress and Lane<k>FinishDs. Progress is a player's studs, one decimal, every Fair.PublishSeconds (0.2). Racers' lanes read 0, because every client draws them with FairRules.racerProgress from RaceStartsAt.
    While the fair is closed, none of these exist.
  - It registers with FairRoundService (kinds { "Stroke" }) at init. canStart, begin, input and abandon are local, so only FairRoundService reaches them. begin re-checks canStart, and a begin with no lane ends the round with task.defer(endRound).
  - dev("Race"), Studio only, returns the race as JSON.
- ServerScriptService.Services.GuessService (ModuleScript, 655 lines; 22,970 B, djb2 2134078299; mirror src-mirror/ServerScriptService/Services/GuessService.luau) — Guess the Weight, with no grower.
  - The draw: once per UTC day of the season clock (FairCardService.today()), while open. The crop is FairRules.guessCropFor(day). The weight is a server-random step: MinLbs + StepLbs x Random.new():NextInteger(0, 135), so 150..1,500 lbs. Nothing derives it from the day.
  - The model is Workspace.Runtime.Guess.Mystery: Templates.Pumpkin without Body.WeightTag and Rosette (5 parts: Body, Ribs, Face, Stem, Leaf), plain in the crop's palette (PumpkinLook.apply). It stands on the cart's PumpkinMark, facing the GuessAnchor (both found by name under GuessStand).
  - The model's scale is PumpkinLook.scaleFor(lbs) x (1 + u), u server-random in +-Guess.SizeJitterShare. So its replicated part sizes and its Model scale never give the weight back exactly (a ROWS NEEDED row; ISSUES #1).
  - The Runtime.Guess folder is made with the first pumpkin if Main has not made it.
  - Fair_Guess(notch), failing silently, in this order:
    1. RateLimiter "Fair_Guess";
    2. a whole notch 0..Guess.MaxNotch;
    3. PatchIndex > 0;
    4. canWrite;
    5. FairCardService.isOpen();
    6. not isPaused();
    7. guessing open: the day's pumpkin stands, and the reveal a guess would wait for falls before the next 00:00 UTC of the season clock;
    8. no guess today and none still waiting;
    9. the HumanoidRootPart within Content.FairGames guess reachStuds (16) of the GuessAnchor.
    Then ONE PlayerData.update stores fair.guess = { day, lbs = FairRules.notchToLbs(notch), trueLbs, revealAt }. revealAt is FairRules.revealAt(os.time(), ContestEndsAt, ContestEndsAt - ContestStartsAt), with Contest.RoundSeconds when the round is unknown, so a Studio DevContestRoundSeconds round is followed exactly. After the update come GuessDay, GuessLbs and GuessRevealAt (GuessTrueLbs and GuessBand stay 0), and analytics GuessMade.
  - The reveal: every Fair.PassSeconds (1), and at once in onJoin, for a guess whose revealAt has passed:
    - recordResult(player, "guess", { tier = band, best = lbs off, extra = revealAt 0 }) in one update. Per rule 9 the tier is always the band, and FairCardService decides the punch from fair.guess.day.
    - On Outcome.recorded: Ui_Notify GuessReveal (35: a guess lbs, b true lbs, c band, d = Outcome.punched), then GuessTrueLbs, GuessBand and GuessRevealAt 0.
    - A reveal not recorded is tried again on the next pass.
  - ReplicatedStorage gets GuessCrop, GuessOpen and GuessDayShown while open, and none while closed.
  - It keeps per-player state of the pending reveal only. clear() drops it, and the pass prunes departed players.
  - dev("Guess", lbs), Studio only, sets the day's weight (a whole step in MinLbs..MaxLbs) and rebuilds the pumpkin. dev("Guess") returns the state as JSON.
- ServerScriptService.Services.DucklingService (ModuleScript, 637 lines; 20,810 B, djb2 3712072850; mirror src-mirror/ServerScriptService/Services/DucklingService.luau) — Lost Ducklings, with no keepsake (S6 is cut).
  - The day: FairRules.spotsFor(today, areaOf) over the DuckSpot marks under Workspace.Map (SpotIndex whole, Area a DuckAreas id; a bad mark is skipped with a warning). It publishes DuckDay and DuckSpot1..5 while open.
  - The pass runs every Ducks.CheckSeconds (0.25) for each present, writable player:
    - Find: within FindStuds (8) of an unfound duckling's spot gives ONE update per find. fair.ducks takes today's day, and the first find of a new day starts both masks at 0. Then Ui_Notify DuckFound (36: a duckling, b found today) and analytics DuckFound.
    - Home: within HomeStuds (12) of the nest's HomeMark (tag DuckHome), every found duckling goes home. A partial homecoming is one update of the home mask.
    - The homecoming that brings all of the day's ducklings home is ONE recordResult(player, "ducks", { tier = fullDays + 1, best = fullDays + 1, extra = home = found and fullDays + 1 }), checked by Outcome.recorded. Then analytics DucksAllHome.
    - A radius acts when the player enters it, so a refused write is retried on the next entry, never in a loop. A find re-arms the nest.
  - Parades: two homecomings within ParadeWindowSeconds (10) give both players DucksHome (37: a home today, b 1), once each. A homecoming with no partner sends b 0.
  - Player attributes: DucksFound and DucksHome (today's masks; a past day's read 0) and DuckFullDays.
  - It writes no remote and takes no client claim.
  - dev("Ducks", csv), Studio only, hides today's ducklings at the listed SpotIndexes (1-5 distinct known spots, until the day ends). "" restores the day's own spots, and dev("Ducks") returns JSON.
- Line counts are Source-split counts (string.split on "\n"), as in reports 224 and 226. All three end with one newline, have no CR, and start with --!strict.

SCRIPTS MODIFIED:
- ServerScriptService.Services.GuessService (ModuleScript, 654 -> 655 lines; 22,863 B djb2 2437257367 -> 22,970 B djb2 2134078299) — my own module, 7 minutes after its install. The Fair_Guess binding is now `local Remotes = { Fair_Guess = guessRemote }` then `Remotes.Fair_Guess.OnServerEvent:Connect(onGuess)`. remote-audit names a handler by the expression before .OnServerEvent, so `guessRemote.OnServerEvent` would never pair with a client's `Remotes.Fair_Guess:FireServer` (R1 for good). Behaviour is unchanged, and the guess checks were re-run on the new Source. [surgical: 1 hunk]

REMOTES:
- Fair_Guess (RemoteEvent, client->server, payload: notch, a whole number 0..Guess.MaxNotch 200; lbs = notch x 10) fired by: none yet, because Client.GuessStand (step 3) holds the literal `Remotes.Fair_Guess:FireServer(notch)` site, handled by ServerScriptService.Services.GuessService (bound in init through `Remotes.Fair_Guess`; Main creates the RemoteEvent in step 2c, and until then init warns once and the stand stays shut).
- Fair_Start, Fair_Input, Fair_Leave (RemoteEvent, client->server; FairRoundService's, step 2a) fired by: Client.FairPlay (step 3), handled by ServerScriptService.Services.FairRoundService, which dispatches the regatta to RegattaService's registered canStart, begin, input ("Stroke", 0, t) and abandon.
- Ui_Notify (RemoteEvent, server->client; existing), fired by GuessService (row 35 GuessReveal) and DucklingService (rows 36 DuckFound, 37 DucksHome), numbers only, to that player alone, and handled by the client's Notify (the row wiring is step 3). RegattaService sends no row: FairCardService sends row 34 for every regatta result, DNFs included (rule 10).

INTERFACE CONTRACT:
- The contract used is step 2a's, exactly as signed: register(gameId, { kinds, canStart, begin, input, abandon }), endRound, recordResult, isOpen, now, today and isPaused. FairCardService.featured() and FairRoundService.inRound/clear are not called.
- The Outcome fields relied on (rule 9 names them):
  - recorded: GuessService's reveal commit and DucklingService's homecoming commit;
  - punched: row 35's d.
  RegattaService uses no Outcome field.
- Attributes, as Content.Attributes names. Each is written on change by one writer, and none exists while the fair is closed:
  - Workspace.Map.GlasshouseGarden.MillPond (RegattaService): RaceState ("Idle", "Gathering", "Racing" or "Done"), RaceId, GatherEndsAt, RaceStartsAt, and Lane<k>UserId, Lane<k>Racer, Lane<k>Progress and Lane<k>FinishDs for k 1..6. The readers are Client.Regatta, the DockBoard and FairPlay (step 3). The world-builder's D5 = true stays.
  - ReplicatedStorage (GuessService): GuessCrop (a Crops id, "" with no crop), GuessOpen (boolean) and GuessDayShown. The readers are Client.GuessStand and FairPlay (step 3).
  - ReplicatedStorage (DucklingService): DuckDay and DuckSpot1..5 (SpotIndex, 0 for none). The reader is Client.Ducklings (step 3).
  - Player (GuessService): GuessDay, GuessLbs, GuessRevealAt, GuessTrueLbs and GuessBand. The last two are 0 until that guess is revealed.
  - Player (DucklingService): DucksFound, DucksHome and DuckFullDays.
  - Read only: ContestStartsAt and ContestEndsAt (ContestService); PatchIndex (GardenService); GameId on GameStart; SpotIndex and Area on DuckSpot.
  - Never written: FairRound, FairRoundId, FairOpen, FairDay, FairFeatured, FairPrize, FairPaused, Card*, Pennant_* and Best_* (rule 12).
- Config keys read (Balance; no literal tunable in the modules):
  - Balance.Fair.TickSeconds = 0.1, PublishSeconds = 0.2, PassSeconds = 1 (2a's row) and ExitPivotBeyondStuds = 20.
  - Balance.Regatta: Lanes = 6, LaneOrder = { 3, 4, 2, 5, 1, 6 }, GatherSeconds = 8, CountdownSeconds = 3, GatherNearStuds = 30, RaceMaxSeconds = 150, DoneSeconds = 4 and CourseStuds = 60. FairRules reads the judge's keys.
  - Balance.Guess: MinLbs = 150, MaxLbs = 1500, StepLbs = 10, MaxNotch = 200 and SizeJitterShare (ROWS NEEDED). FairRules reads MinRevealSeconds; PumpkinLook reads Visual.
  - Balance.Contest.RoundSeconds = 600, the fallback when ContestService publishes no round.
  - Balance.Ducks: Count = 5, FindStuds = 8, HomeStuds = 12, CheckSeconds = 0.25 and ParadeWindowSeconds = 10. FairRules reads SpotSalt.
  - Content: FairGames (the guess's reachStuds 16; enabled rows), FairRacers, MessageIndex (GuessReveal 35, DuckFound 36, DucksHome 37), DuckAreaById, Tags.GameStart, DuckSpot and DuckHome, and CropById.
- Authority (the server's, by construction): the race clock, every stroke's quality, progress, finish, mark, place and DNF; the mystery's crop, weight and shown size; a guess's stored true weight and reveal time; the band and lbs off; the day's duckling spots, every find and homecoming, the full days and parades; and the backup pivot. A client sends only intent: Fair_Start, Fair_Input stroke or Fair_Leave through FairRoundService, and Fair_Guess's notch. The ducklings take no client input at all.

INSTANCES CREATED:
- ServerScriptService.Services.RegattaService, GuessService and DucklingService (ModuleScript). These are the only instances this run added to the place.
- At runtime only (never in Edit), while the fair is open: Workspace.Runtime.Guess (Folder, only if Main has not made it), and Workspace.Runtime.Guess.Mystery (Model, 5 parts).
- Test instances: 284 per suite run (fake world, players, characters), every one unparented and destroyed in its chunk. The Edit-VM staging (_G.__d5s2b) is cleared.

ASSETS USED:
- None

SCHEMA MODULE: src-mirror/ServerScriptService/Services/PlayerSchema.luau (relative to T-Interactive/games/giant-pumpkin/; unchanged, SCHEMA_VERSION 4). The services write only v4 fields:
- fair.guess: GuessService's one update at a guess, and revealAt through the extra;
- fair.ducks: DucklingService's find and home updates, and the homecoming's extra.
There is no shape change.

FIXES APPLIED:
- N/A (a build step)

ROWS NEEDED (the Game Master routes them; I edited no config):
- Balance.Guess.SizeJitterShare = 0.01 (number, in (0, 1)). The mystery's shown scale is PumpkinLook.scaleFor(lbs) x (1 + u), u random in +-share. +-1 % of the diameter is +-3 % of the weight: the blueprint's "about 3 %", and the task's rule that the weight never reaches a client as a model property (an exact cbrt scale gives the weight back exactly from any part's Size). Until the row lands, GuessService.init warns once and the stand stays shut: no pumpkin, GuessOpen absent, every guess refused (check G10). A larger share lowers an exploiter's "Spot on!" rate (ISSUES #1).
- Analytics.Custom GuessMade (a counter), DuckFound (the count found today, 1-5) and DucksAllHome (the full days): step 2c's planned names (226 item 8). Until they land, Analytics.custom ignores them (nil names), with no error.
- Balance.Fair.PassSeconds = 1: no longer needed, because step 2a added it (Balance line 854).

HOW THE WRITES WERE MADE:
- Base: a census read 56 scripts, djb2 sum 119,048,047,357 at the start. That was HEAD's 119,037,331,768 plus the Game Master's Config.Portraits edit (8393003 -> 19108592). FairCardService and FairRoundService appeared during the run, and the install's census before matched the coordinator's 58 scripts, sum 124,550,123,279.
- Local build (scratch luau-scripter-229b/): the three Sources were written against the mirror and Studio's Content, Balance, FairRules and PumpkinLook. StyLua 2.5.2 (the game's stylua.toml) formatted them; `--check` gives exit 0. Selene 0.29.0 (the game's selene.toml) gives 0 errors, 0 warnings and 0 parse errors. Every staged text in Studio was proved equal to the local file by bytes and djb2.
- Staging: _G.__d5s2b in the Edit VM only, never part of the place; cleared at the end. Each text was compiled (loadstring) on arrival.
- Tests before the write, on the staged texts: STUBS 110 pass and 0 FAIL, REAL 111 pass and 0 FAIL.
- Installs: one chunk per module. Each asserted the place, IsEdit, the staged bytes and djb2, the name absent and a clean compile. It then did Instance.new, Name, Source, Parent and a read-back of equal text, djb2, line count and line 1 "--!strict". Any difference would have removed the module.
  - RegattaService: census 58 -> 59, sum +220595932.
  - GuessService: 59 -> 60, +2437257367.
  - DucklingService: 60 -> 61, +3712072850.
  - The GuessService edit then took the sum to 130,616,870,360.
- Tests after the write, on the Studio Sources: STUBS 110/0 and REAL 111/0. After GuessService's edit the guess checks were re-run on its new Source: 16/0 (8 STUBS, 8 REAL).
- The sandbox:
  - Each module loads fresh from its text (loadstring and setfenv), never through the Edit VM's require cache.
  - It sees fake Players (with Humanoid characters), RunService (a driven Heartbeat), CollectionService, ServerStorage (DevSimulateLive), workspace (GetServerTimeNow), ReplicatedStorage attributes (with a changed signal) and remotes.
  - The world is an unparented copy of the marks at their Studio positions: dock, lanes, GuessStand, 16 DuckSpots and HomeMark.
  - The real Balance gets the row patch, and the real Content, FairRules, PumpkinLook, PlayerSchema and Templates.Pumpkin are used.
- REAL mode: FairCardService (1,112 lines at test time) and FairRoundService (485 lines) as Studio holds them, loaded fresh behind thin call-logging proxies, with their init run. Only PlayerData, SeasonService (now only), Analytics and RateLimiter are stubs, because their session and DataStore machinery is out of reach in Edit. STUBS mode uses stubs of all of them to the contract.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1. Each install's read-back is given above. script_read of each module's last 20 lines ends as follows:
  - RegattaService (lines 833-853): `RunService.Heartbeat:Connect(onTick)` / `end` / `return table.freeze(RegattaService)`.
  - GuessService (lines 635-655): `Remotes.Fair_Guess.OnServerEvent:Connect(onGuess)` ... `return table.freeze(GuessService)`.
  - DucklingService (lines 617-637): `return table.freeze(DucklingService)`.
  The final read-only check gives the three rows above, with CR false, line 1 "--!strict", and census 61 scripts, sum 130,616,870,360.
- [x] pcall(require, clone) for each, with stub siblings (FairCardService, FairRoundService, PlayerData, RateLimiter and Analytics stubs, plus a PlayerSchema clone) in an unparented folder, destroyed after:
  - RegattaService: table, frozen, API init, dev.
  - GuessService: table, frozen, API init, onJoin, clear, dev.
  - DucklingService: table, frozen, API init, onJoin, clear, dev.
  The behaviour was tested with the real FairCardService and FairRoundService (REAL mode, above).
- [x] The checks (both modes, on the written Sources):
  - The regatta:
    - closed means no attribute and canStart "closed";
    - option 1 is refused; paused is refused; a second start is "joined", the 7th "full" and Done "running";
    - lane 3 first, the racers 1-5 in lanes 4, 2, 5, 1, 6;
    - a lone countdown of 3.10 s; a near watcher holds GO to 8.05 s;
    - strokes every 0.80 s from 0.5 s give tier 376, best 376, place 1 and endRound (REAL: recorded, punched, pennants 1-3, best 376, holes 2 featured); +200 ms gives 378; +-80 ms jitter gives 383 (INFO);
    - mashing at 0.1 s keeps 1.3 studs and gets the DNF tier 0, no best, no place, at 150 s;
    - the racers' FinishDs are 390, 435, 460, 490 and 530;
    - a racing leaver gets the DNF once (a second abandon gives nothing), and the finisher's place counts the racers;
    - a gathering leaver gets the DNF and the lane is freed, then Idle;
    - closing mid-race gives six endRounds, no result and no attribute;
    - a rider left on lane 3's water is pivoted onto Lane3Exit, and a player off the water is never moved.
  - The guess:
    - closed means no pumpkin, no attribute and the guess refused;
    - the Mystery has 5 parts, no WeightTag or Rosette, only the template's VoxelFormat attribute, and stands on the PumpkinMark facing the anchor;
    - its scale is 1.054229 against the curve's 1.052580: within the share, not exact;
    - refused: rate limited, "38", 38.5, -1, 201, NaN, inf, true, nil, PatchIndex 0, unwritable, paused, 16.5 studs;
    - 15.9 studs gives ONE update { day, 380, 400, the round's end }; GuessTrueLbs and GuessBand stay 0;
    - a census before the reveal finds no attribute or remote argument equal to the true 400;
    - one guess a day;
    - nothing before the round's end; then tier 3 (5 %), best 20 and row 35 = (35, 380, 400, 3, 1), revealed once;
    - a minute before midnight GuessOpen is false and the guess is refused;
    - onJoin reveals a due guess at once;
    - a waiting guess blocks a new one;
    - REAL: a later-day reveal pays pennants and best with no punch (35, 380, 400, 3, 0), by FairCardService's guess-day rule;
    - without SizeJitterShare or without Fair_Guess: shut, with one warning.
  - The ducks:
    - the spots equal spotsFor, and A8's rule holds on 42 days;
    - 8.05 studs finds nothing; 7.95 studs finds in one update, with (36, 1, 1); standing still writes nothing;
    - 11.95 studs from the nest gives a partial home (37, 1, 0);
    - all five home is ONE recordResult tier 1, best 1, extra: home 31 and fullDays 1, punched, pennant ducks_1, (37, 5, 0); nothing more at the nest;
    - the parade gives both players b 1;
    - a same-day rejoin keeps the found ones;
    - a new day moves the spots, empties the masks and keeps fullDays; its first find starts the masks afresh;
    - the dev override, bad csv refused, back to auto;
    - closed again: the attributes go.
  - No module warning was raised in any run, and the real modules warned nothing in the sandbox.
- [x] Remote cross-reference (R1): GuessService's handler name is Fair_Guess (checked with remote-audit's own regex on the file). Its client caller is step 3's, so R1 lists it until then (ISSUES #3). RegattaService and DucklingService bind no remote.
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 1. A gmatch of `ProcessReceipt%s*=[^=]` over every Source finds only MonetizationService's, which is untouched.
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3).
  - Fair_Guess: RateLimiter first, then a whole notch in range, PatchIndex, canWrite, isOpen, paused, the window, the day, reach.
  - The regatta's handlers are reached only through FairRoundService, which runs RateLimiter and the types first (2a). canStart and input re-check isOpen, the option, the state, the kind and the value.
  - No client argument is named like a reward.
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = 4. These modules make no DataStore call: every write is PlayerData.update or FairCardService.recordResult.
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2). The named locals are sentinels (0 = none), the parade flags, PROGRESS_STEPS 10 (Data Flow's "one decimal"), HALF and MIN_FACING_STUDS 0.01. script_grep found no `[^%.%w_:]wait%(`, `[^%.%w_:]spawn%(`, `loadstring` or `TODO` anywhere in the place.
- [x] Instances proved with search_game_tree / inspect_instance: the census and the per-module rows above, through execute_luau. The final state:
  - ReplicatedStorage attributes: none; ServerStorage attributes: none; Workspace attributes: none;
  - MillPond attributes: D5=true only; Workspace.Runtime absent;
  - ServerStorage root: Drop5Stage, SeasonParked, Templates;
  - no Dev* attribute; _G.__d5s2b nil; IsEdit true.
- [x] get_console_output clean of this run's chunks. The lines present are the Game Master's D17 PlayerData lines, the world-builder's LoadStringEnabled probe, another agent's AssistantCommand FontFace line, a `CFrame is not a valid member of Folder "Workspace.Map.Hub.SeedStall.Crates"` from an AssistantCommand boxOf (not mine), and UIBlox warnings.
- [ ] The type check (Studio's Script Analysis)
  Not checked: the MCP cannot read Script Analysis. Expected until the rows land: "Key not found" on Guess.SizeJitterShare and on Analytics.Custom.GuessMade, DuckFound and DucksAllHome (ISSUES #5).
- [ ] Runtime behaviour in a play session
  Not run: the task allows Edit only. The modules ran their full paths in the sandbox on driven clocks. D19, D22 and D23 run them live after step 2c.

ROLLBACK:
- The three modules are new and unrequired, so removing them restores the place to 2a's state (58 scripts, sum 124,550,123,279).
- out/restore-229b.luau (1,719 B, djb2 1543778376) removes each module in one chunk, only while its Source is exactly the final build (28562/220595932, 22970/2134078299 and 20810/3712072850; a module edited since is left in place and named). Its dry run after GuessService's edit returned `RESTORE DRY RUN, nothing written: RegattaService -> removed | GuessService -> removed | DucklingService -> removed`. To run it, set line 6 to `local DRY_RUN = false`.
- The other way back is deleting the three ModuleScripts by hand in Studio.
- Scratch files, in C:\Users\aiden\AppData\Local\Temp\claude\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\0f8eab21-8a65-4353-814e-054003be0777\scratchpad\luau-scripter-229b\:

  | File | Bytes | djb2 |
  |---|---|---|
  | src\RegattaService.luau | 28,562 | 220595932 |
  | src\GuessService.luau | 22,970 | 2134078299 |
  | src\DucklingService.luau | 20,810 | 3712072850 |
  | sandbox.luau | 16,059 | 3984591351 |
  | tests.luau | 28,205 | 3521191585 |
  | out\restore-229b.luau | 1,719 | 1543778376 |

STATE LEFT:
- Studio:
  - Edit only.
  - 61 scripts, djb2 sum 130,616,870,360: the coordinator's 58 scripts and 124,550,123,279, plus the three modules.
  - Nothing requires the three, so the place is safe to publish as it stands: nothing new runs, nothing is written, and the games stay off. Alt+P stays Aiden's.
  - I did not save or publish, and the MCP cannot.
- Repo: only this report. src-mirror/ gets the three files at the Game Master's mirror step.

ISSUES:
#1 [MEDIUM]: GuessService stays shut until Balance.Guess.SizeJitterShare exists
Location: ReplicatedStorage.Shared.Config.Balance (Guess table); ServerScriptService.Services.GuessService configProblems
Expected: the row (0.01 proposed).   Actual: absent, so init warns "the stand stays shut: Guess.SizeJitterShare must lie in (0, 1)" and nothing opens.
Impact: Guess the Weight cannot run in Studio play or live until the row lands. At 0.01, a size-reading exploiter is always within 3 % ("Very close") and "Spot on!" 2/3 of the time. The stake is one punch and the 500-coin pennant once (the blueprint's accepted risk); 0.02 halves the spot-on rate, and no eye can tell either size from the curve.
Fix: architect / Game Master: pick the share, then luau-scripter adds the one Balance row (or the Game Master does).

#2 [LOW]: after a guesser's reveal, their GuessTrueLbs is readable by every client in the server
Location: GuessService.publishGuess (Player attributes replicate to all clients)
Expected (A7): "The true weight is never published before your reveal."   Actual: GuessTrueLbs (task-listed) holds the day's weight from the first reveal on; D22's census wording ("never published before a reveal") is met.
Impact: an exploiter can read the day's weight from another player's Player object after the first weigh-off with a reveal, and score "Spot on!". The daily caps bound it.
Fix: architect: either accept, or publish GuessTrueLbs and GuessBand only once GuessOpen has closed for that day, with the guesser's own client taking the weight from row 35's b (the walkthrough's step 8 check then reads row 35 instead).

#3 [LOW]: remote-audit R1 lists Fair_Guess (high) until step 3 lands its client caller
Location: GuessService init `Remotes.Fair_Guess.OnServerEvent:Connect(onGuess)`
Expected: a client `Remotes.Fair_Guess:FireServer(notch)` (Client.GuessStand, a literal site, Data Flow).   Actual: no client file fires it yet; FairRoundService's Fair_Start, Fair_Input and Fair_Leave are in the same position.
Impact: none on players, because the handler refuses everything while the fair is closed and Main binds nothing yet. A mirror-gate run before step 3 shows R1.
Fix: luau-scripter (step 3): the literal FireServer site in Client.GuessStand; the Game Master judges R1 in between as sequencing.

#4 [LOW]: the backup release is "once the race is over, for a rider still on its lane's water", not "at the result, by distance alone"
Location: RegattaService.releaseRiders (Done -> Idle, and callOff)
Expected (rule 11): after the result, pivot to the lane's exit if more than ExitPivotBeyondStuds from it.   Actual: the pivot waits for the race's end, and moves only a rider still within half the lane spacing of its lane's course.
Impact: by distance alone, a finisher still on the result card (pinned at the finish line, 69 studs out) would be pivoted at once, and a player who had walked off (say to the benches, 23 studs) would be pulled back.
Fix: luau-reviewer / Game Master: confirm the rule, or name the timing (Client.FairPlay should release its pin when RaceState leaves Done).

#5 [LOW]: the strict type check was not run, and three names are not in their tables yet
Location: GuessService (Guess.SizeJitterShare); GuessService and DucklingService (Analytics.Custom.GuessMade, DuckFound, DucksAllHome)
Expected: Script Analysis clean.   Actual: not readable through the MCP; those four keys will show "Key not found" until ROWS NEEDED lands. StyLua and Selene are clean.
Impact: none at runtime (a missing key reads nil: the stand stays shut, and Analytics ignores a nil name).
Fix: luau-reviewer, the type-level read; Game Master / step 2c, the rows.

#6 [LOW]: a gathering leaver also gets the DNF result card (rule 6)
Location: RegattaService.abandon
Expected: rule 6 gives the DNF on every abandon.   Actual: also before GO, so FairCardService sends row 34 with mark 0 for a player who pressed × in the gathering.
Impact: Client.FairPlay must not show "Out of time" after a leave it started.
Fix: luau-scripter (step 3): FairPlay ignores row 34 for a round it left, or words it as left.

WAITING ON AIDEN:
- None

REMAINING FOR STEP 2C (Main, Analytics, PlayerData's header; nothing here was wired):
1. **Main's requires and init**, after FairRoundService.init: RegattaService.init(), then GuessService.init(), then DucklingService.init(). RegattaService registers with FairRoundService in its init; Guess and Ducks never register (rule 1). Each init is non-throwing and warns once when a piece is missing.
2. **REQUIRED_REMOTES** gains Fair_Guess (with 2a's Fair_Start, Fair_Input and Fair_Leave), created idempotently as RemoteEvents in Edit and proved. GuessService finds it at init.
3. **RUNTIME_SUBFOLDERS** gains "Guess". GuessService also makes it with its first pumpkin.
4. **Joins**, after FairCardService.onJoin: GuessService.onJoin(player), which reveals a due guess at once, then DucklingService.onJoin(player). RegattaService has no onJoin.
5. **Leaves**, after RateLimiter.clear: FairRoundService.clear(player) first (it calls RegattaService's abandon, which gives the DNF while the profile can still be written), then GuessService.clear(player) and DucklingService.clear(player), before PlayerData.release.
6. **DevHooks op Fair** forwards Race (RegattaService.dev("Race")), Guess [lbs] (GuessService.dev("Guess", lbs)) and Ducks [csv] (DucklingService.dev("Ducks", csv)), beside 2a's State, Result, Featured and Rounds.
7. **Analytics.Custom** gains GuessMade, DuckFound and DucksAllHome (and 2a's FairRoundStarted, FairCleared, FairCardFull and FairPennant).
8. **Balance.Guess.SizeJitterShare** (ROWS NEEDED; ISSUES #1).
9. **PlayerData's header Writers line** names GuessService (fair.guess) and DucklingService (fair.ducks), with FairCardService writing the extras' fields in its update (decision 16 Q1), plus review 188 #5's comment.
10. **Then the Game Master:** the mirror (three new files), mirror-gate (R1 on Fair_Guess until step 3), the reviewer's server lens, and drills D19, D22 and D23 in play with DevSeasonClock, DevContestRoundSeconds 60 and the dev ops.
- For step 3 (client), noted so nothing is lost:
  - Every fair attribute here is absent while closed: read absent as closed or Idle.
  - RaceStartsAt and GatherEndsAt are fractional server times.
  - Racers are drawn from FairRules.racerProgress(pace, GetServerTimeNow() - RaceStartsAt), and only player lanes publish Progress.
  - FairPlay releases its pin when RaceState leaves Done.
  - Row 34 also arrives after a ×.
  - Row 37 with b 1 can arrive a second time for the earlier homecoming of a parade.
  - GuessStand's literal FireServer site.
  - The guess's reveal card reads row 35.

TOTAL: 3 scripts, 2,145 lines (RegattaService 853 + GuessService 655 + DucklingService 637, Source-split counts; 72,342 B)
READY FOR REVIEW
