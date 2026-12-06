=== SCRIPTER REPORT ===
Cycle: giant-pumpkin v2, Drop 5.1 (fast build)
Studio: 243a5d40-e977-4672-8c47-bb1fe08dd8d9 (place "Heavyweight Harvest", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/240-luau-scripter-drop51-server.md (filed verbatim by the Game Master from the hand-back: the subagent could not write report files)
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop5.md, superseded where they differ by delta 239 (reports/v2/239-roblox-architect-drop51-delta.md) and the GM's messages 1-4 and 241b
Mode: A full build (the server side of S1 and S2), with E-style cross-cutting hunks in 9 live modules
Task: W1a switch hunk first, then TractorPullService and KiteService per delta 4.2 and the server hunks of 4.3, all dark on a live server

TIMELINE (UTC)
- W1a (Balance, Content, FairRules) LANDED 2026-10-26T03:56:59Z in one non-yielding chunk. Balance.Fair.Drop51Open has existed in Studio since then (client scripter 242 needs it).
- W2 (2 new modules, plus Main, FairCardService, Analytics, DucklingService, GuessService, ContestService) landed 2026-10-26T04:31:07Z in one non-yielding chunk.
- Play checks ran under my DevPlayLock from 04:31:15Z to about 04:40Z. Before that I waited about 20 minutes for luau-scripter-242's two play sessions, holding off every Edit write while they ran.

SCRIPTS CREATED:
- ServerScriptService.Services.TractorPullService (ModuleScript, 807 lines, 27,766 B, djb2 1287795730). The Tractor Pull: 3 lanes, a pedal-state simulation on FairRules' grid, 3 pulls a round, one result, a backup release, Studio dev ops.
- ServerScriptService.Services.KiteService (ModuleScript, 530 lines, 18,303 B, djb2 3256888999). Kite Hill: 6 flyer spots, the look check against the Index, flight height on the published wind, one result, Studio dev ops.

SCRIPTS MODIFIED (before = mirror 654c4ce = Studio at my start; every write was hunks into one atomic chunk, with the base hash checked first and the result read back):
- ReplicatedStorage.Shared.Config.Balance (ModuleScript, 1024 -> 1178 lines; 49,199 B djb2 234944038 -> 57,853 B djb2 39795008). Adds the switch: DROP51_ENABLED false, DROP51_OPEN, Fair.Drop51Enabled/Drop51Open, FairCard.Holes 4 open / 3 dark, Regatta.RushedGapSeconds 1 open / nil dark (J). Also adds Pull.*, Kite.*, the Ducks keepsake and #116 rows (KeepsakeLoop from 241b's proof: {{-1,3},{1,3},{1,7},{-1,7}}), the Prop H/S3 rows, Fair.InputGapSeconds/InputRepeatSeconds, FairCard.GuessPunch*, Bubble.OfferRank.Kite 1, and Audio PedalCreak/WheelSpin/KiteFlutter (the GM's values). Polish: Stall.OpenStuds 20 (#85); Guess.RevealFloatStuds removed (#117). [W1a]
- ReplicatedStorage.Shared.Config.Content (ModuleScript, 3230 -> 3370 lines; 119,485 B djb2 957293220 -> 125,603 B djb2 1849812066). Requires Balance. The pull and kite rows become enabled = Balance.Fair.Drop51Open. Adds FairInputs Pedal (max 1) and Slider (max Kite.Notches), the KiteLook type and KiteLooks (5 rows) with KiteLookIndex/ById, KeepsakeIds, the Text rows (SignClear_pull/kite, SignpostPull, MarkFeet, SignMarkLoad(s)), the Copy rows (including ButtonRide and #91's GoalPrizePlantLate), the section 4.6 attribute names, DevD51Dark, Pulls, Kites and the RideSpot tag. 229c #6: GuessLbs/GuessTrueLbs/GuessBand dropped. [W1a]
- ReplicatedStorage.Shared.FairRules (ModuleScript, 774 -> 1357 lines; 29,287 B djb2 2621417319 -> 51,912 B djb2 3329247753). Adds cardFull; markText for ft; strokeQuality's graded rushed branch (J); the pull rules (needleAfter, greenBand, pullStart, pullStep, pullMarks, pullSteps, pullRunStart, pullAdvance, pullOver); the kite rules (windAt, inBand, kiteStep, kiteSteps, kiteRunStart, kiteAdvance, kiteOver, kiteMark, kiteLookOwned); and the configProblems checks from 4.3. [W1a]
- ServerScriptService.Main (Script, 660 -> 698 lines; 26,079 B djb2 1951896762 -> 27,705 B djb2 1475818065). loadFair/startFair for TractorPull then Kite after Regatta, all fenced in pcall. leaveFair clears both after FairRoundService.clear. DEV_FAIR gains Pull and Kite, each passing first and second. Header updated. REQUIRED_REMOTES is unchanged (14). [surgical hunks]
- ServerScriptService.Services.FairCardService (ModuleScript, 1116 -> 1304 lines; 39,498 B djb2 2852232710 -> 47,835 B djb2 4223840915). Changes:
  - the full rule: outcome.full = FairRules.cardFull, and row 31 d = prizePaid;
  - Result.shown: validated like best, and row 34 b = shown or mark on both paths;
  - markWords for loads and ft;
  - Board_Pull in SIGNPOST_BOARDS, with both faces' Enabled = the pull row's enabled and its words written only then;
  - R, writeRail: resolves each Patch's Gate.RibbonRail.RailBoard.<RailFront|RailBack>.Pennants. It blanks the rails at init and writes them at onJoin, on a PatchIndex change, after a result that wins a new pennant (once its row-33 rows have gone) and at clear. It writes only while Drop51Open;
  - checkConfig asserts SignpostPull, SignMarkLoad, SignMarkLoads and MarkFeet.
  [surgical hunks]
- ServerScriptService.Services.Analytics (ModuleScript, 257 -> 262 lines; 9,569 B djb2 2900099849 -> 10,006 B djb2 1988887210). Custom gains KiteLook and DuckKeepsake (19 of 100). FairCheer is held for S4. [surgical]
- ServerScriptService.Services.DucklingService (ModuleScript, 642 -> 706 lines; 21,055 B djb2 399090264 -> 23,520 B djb2 123413320). S6, only while Drop51Open: the full homecoming's extra also sets keepsakes["fair_duckling"] at fullDays >= Ducks.KeepsakeDays. onJoin catches a profile up with one update. DuckKeepsake is true or absent, cleared when the fair closes. Analytics DuckKeepsake at the grant. [surgical]
- ServerScriptService.Services.GuessService (ModuleScript, 654 -> 657 lines; 23,273 B djb2 625329643 -> 23,566 B djb2 456924908). 232 #2: GuessOpen = the window holds and not FairCardService.isPaused(). [surgical]
- ServerScriptService.Services.ContestService (ModuleScript, 608 -> 612 lines; 22,449 B djb2 2922100486 -> 22,900 B djb2 2397902094). P1: while Drop51Open a boundary whose standings hold any entry runs the ceremony, so the growers bow. Grants stay player-only, and ContestCeremony b = #player entrants (0 when none). [surgical]

REMOTES (no remote added, removed or renamed; 14 remain):
- Fair_Start (RemoteEvent, client->server, payload: gameIndex whole 1..5, option whole 0..31; 0 for the pull, a KiteLooks index 1..5 for the kite) fired by StarterPlayer.StarterPlayerScripts.Client.FairPlay, handled by ServerScriptService.Services.FairRoundService. The as-built checks run first, then the new TractorPullService/KiteService canStart and begin.
- Fair_Input (RemoteEvent, client->server, payload: kind whole 1..3 (Stroke, Pedal, Slider), value whole 0..FairInputs[kind].maxValue: Pedal 0/1, Slider 0..20) fired by Client.FairPlay (the Pedal and Slider senders are W3's), handled by FairRoundService, then each game's input.
- Fair_Leave (RemoteEvent, client->server, no payload) fired by Client.FairPlay, handled by FairRoundService, then abandon: the lane or spot frees and nothing is recorded.
- Ui_Notify (RemoteEvent, server->client) fired by FairCardService and others, handled by Client.Notify and others. Row 31's d is now prizePaid; row 34's b is now Result.shown or the mark.

INTERFACE CONTRACT:
- Attributes (one writer each):
  - Player PullLane (1-3), PullLoad (1-3), PullStartsAt (that pull's GO; from a pull's end it is the next pull's GO), PullFt (tenths, every Fair.PublishSeconds; during a reset it holds the finished pull's final feet until the next GO, where it returns to 0) and PullStallUntil (server time; 0 = none): set by TractorPullService, read by Client.TractorPull (W3) and the drills.
  - Workspace.Map.Countryside.Near.PullLanes Lane1UserId..Lane3UserId (0 free; -999 for a Studio dev ghost; absent while the fair is closed): set by TractorPullService, read by Client.TractorPull's offerable/canStart.
  - Player KiteSpot (1-6), KiteLook (KiteLooks index), KiteFt (whole, every PublishSeconds) and KiteStartsAt (GO): set by KiteService, read by Client.KiteHill.
  - Player DuckKeepsake (true or absent): set by DucklingService, read by Client.Ducklings.
  - Hub.Signpost.Board_Pull FrontGui/BackGui.Enabled, and each rail's Pennants.Visible, Pennant_<id>.Flag.Visible and Star1..3.Visible: set by FairCardService.
  - DevD51Dark on the Balance ModuleScript (Studio only): set by the drills or the GM, read by Balance at load.
- Config keys (new):
  - Fair.Drop51Enabled false, Fair.Drop51Open (computed), Fair.InputGapSeconds 0.1, Fair.InputRepeatSeconds 0.25;
  - FairCard.Holes 4 open / 3 dark, GuessPunchAfterSeconds 1.2, GuessPunchWaitSeconds 6;
  - Regatta.RushedGapSeconds 1 open / nil dark; Bubble.OfferRank.Kite 1; Stall.OpenStuds 20;
  - Pull.{Lanes 3, Pulls 3, CountdownSeconds 3, PullSeconds 14, FullPullFt 50, ResetSeconds 1.5, StudsPerFt 1, StepSeconds 0.02, NeedleKnee 0.40, NeedleRiseFast 0.8, NeedleRiseSlow 0.22, NeedleFall 0.30, RedFrom 0.85, RedHoldSeconds 0.5, SpinStallSeconds 1.0, SpinDropTo 0.50, GreenStart, GreenEnd, GraceShare 0.04, SpeedFtPerSecond {6,5.5,5}, CrawlShare 0.25, DialTicks 40, SweptStuds 61, SweptHalfStuds 2.5, ReleaseStillStuds 2};
  - Kite.{Flyers 6, CountdownSeconds 3, RoundSeconds 45, StepSeconds 0.1, Notches 20, StartNotch 0, WindPeriodSeconds 11.25, GustAtShare 0.55, GustSeconds 3, GustRampInSeconds 0.5, GustRampOutSeconds 0.8, GustWarnSeconds 2, GustFrom 0.5, BandBase 0.35, BandSwing 0.12, GustRise 0.35, BandHalfWidth 0.12, LagWindowSeconds 0.3, ClimbFtPerSecond 8, GustClimbFtPerSecond 20, SinkFtPerSecond 6, SliderStepSeconds 0.08, StickDeadzone 0.5, CameraLookShare 0.6, GustStreaksPerSecond 6, VisualBaseStuds 20, VisualStudsPerFt 0.2, DownwindStuds 20, DownwindPerFt 0.05, RenderWithinStuds 600, SailBoost 3};
  - Ducks.KeepsakeDays 7, KeepsakeStudsPerSecond 1.5, SurfaceCheckSeconds 0.25, KeepsakeLoop as above;
  - Prop.CowLookDegrees 60, CowLookSeconds 6, HatTipDegrees 20, RideHopSeconds 0.3, RideOffStuds 3;
  - Audio.PedalCreak, WheelSpin, KiteFlutter.
- Authority: the server owns lane and spot assignment, every GO time, the pedal simulation, feet and stall, the wind, the kite height, every mark and result, punches, pennants, bests, prizes and the keepsake. A client sends only a game index plus a look index, a pedal state or notch, or a leave.

INSTANCES CREATED:
- None besides the two ModuleScripts. Runtime attributes exist only in play sessions.

ASSETS USED:
- Numeric ids, not rbxassetid strings, in Balance.Audio: 9125655166 (PedalCreak), 9113312788 (WheelSpin), 9114461415 (KiteFlutter). All three are in content/assets.json under verified (lines 215, 218, 221). Nobody has heard them yet.

SCHEMA MODULE: src-mirror/ServerScriptService/Services/PlayerSchema.luau (untouched, v4; schema-guard: 0 findings, same hash as the staged baseline)

FIXES APPLIED: N/A (mode A). These server polish items from 4.9 were installed:
- #85 Stall.OpenStuds 15 -> 20 (in W1a; the only Stall row changed);
- #117 Guess.RevealFloatStuds dropped;
- 229c #6 GuessLbs/GuessTrueLbs/GuessBand names dropped (a grep found no reader anywhere);
- #91 copy row GoalPrizePlantLate;
- 232 #2 GuessOpen false while paused.

VERIFICATION:
- [x] Every write read back: each install chunk asserted the place, Edit mode, DevPlayLock nil, no open script document and each base's bytes and djb2, then wrote, then re-read every Source. Any mismatch would have restored them all. Both chunks returned PASS with the expected bytes and djb2. Tails read with script_read: TractorPullService 807, KiteService 530, Main 698, FairCardService 1304, Balance 1178, Content 3370, FairRules 1357 lines. --!strict is on line 1 of all 11 scripts.
- [x] Fresh-clone Edit tests:
  - W1a, in open, dark (DevD51Dark on the Balance clone) and live-bytes clones of ReplicatedStorage.Shared: all 13 Shared modules load and configProblems is empty in every mode.
  - Dark against live: 1,441 hourly samples of featuredAt, dayGameAt, pausedAt and prizeIndexFor, plus strokeQuality, tiersFor, cleared and punchesFor: 0 mismatches.
  - Open: J graded at dt 0.5/0.6 gives 0.5/0.6 against dark's flat 0.45. cardFull cases are right.
  - Pull: walkthrough full pull at 8.70 s; chunked advance equals whole; holding throughout gives 6 stalls and 30.5 ft (no free full pull).
  - Kite: a perfect flight gives 535.2 ft; the idle slider (StartNotch 0) gives 0 ft.
  - W2, in sandbox clones of Services: all 8 staged Sources compile; all 19 service modules load open and dark; dark, TractorPullService and KiteService init return quietly (enabled false, ready false, Hold "unavailable").
- [x] Play, open mode (Studio default):
  - The console is clean: server and client logs show only "PlayerData: mode Memory".
  - Fair Rounds registers regatta, pull (3 lane marks) and kite (StartPromptAnchor). Pull is ready with 3 lanes and 700 steps; kite is ready with 6 spots and 450 steps.
  - PullLanes Lane1-3UserId = 0. Board_Pull's faces are Enabled and read "Tractor Pull".
  - A scripted closed-loop pedal on lane 2 gave 3 full pulls. Result: Best_pull 150, Pennant_pull 3, CardPunched bit 4, coins 100+250+500. Ui_Notify 34:4,150,1,0 and 31:4,1,1,0. The lane freed and the Pull* attributes cleared.
  - Holding the pedal: PullStallUntil = GO+4.06 s. Fair_Leave then freed the lane, cleared the attributes and sent no FairResult.
  - A rider left at x 40 in lane 3 after the round was pivoted onto Lane3Exit (74, 3.65, -142) facing +X 13 s later.
  - Kite option 0 was refused ("option"); option 2 (frosted, not owned) was refused ("look").
  - A perfect flyer on look 1 reached 535 ft: Best_kite 535, Pennant_kite 3, CardHoles 2, Analytics KiteLook 1, Ui_Notify 34:5,535,1,0. The spot freed and the Kite* attributes cleared.
  - P1: ContestCeremony arrived with b = 0.
- [x] Play, dark mode (DevD51Dark = true on Balance):
  - The console is clean on both sides.
  - Only regatta registers. Pull and kite dev say enabled false. PullLanes has no lane attributes. Board_Pull's faces are Enabled false.
  - No Pennant_pull/kite, Best_* or DuckKeepsake attribute. No SignGui on PullSign or KiteSign.
  - Client: Drop51Open false, Holes 3, both rows disabled, RushedGapSeconds nil. Fair_Start for pull and kite was refused.
- [x] Remote cross-reference: no remote was added. FairRoundService's 3 handlers are unchanged and still fired by FairPlay. R1-R3: 0.
- [x] Purchase-finished handlers untouched. ProcessReceipt assignments: 1 (MonetizationService, untouched). No purchase, product id or TextBox.
- [x] Every new path sits behind FairRoundService's RateLimiter-first handlers (typeof, whole, range, PatchIndex, canWrite, isOpen, paused, reach), then each game's canStart (state, option, lane/spot free, look owned). The handlers never yield.
- [x] DataStore: no new store call. All writes go through PlayerData.update (the keepsake's set entry). SCHEMA_VERSION = 4, unchanged.
- [x] No magic numbers outside Balance and Content (local constants are named, documented facts). No loadstring, no permission flag, no _G in game code.
- [x] Instances proved: the two modules are in the census. A scratch mirror of all 69 scripts (654c4ce plus my 11 files) through foreman mirror-gate: remote-audit, exploit-lint, content-lint, schema-guard, selene and stylua all report 0 findings. StyLua --check and Selene were also clean per file.
- [x] get_console_output (Edit) shows only engine UIBlox warnings.

STATE LEFT:
- Studio is in Edit. My DevPlayLock and DevD51Dark are cleared, no Dev* attribute is left, and _G staging is cleared. Nothing was saved or published.
- Census: 69 scripts, djb2 sum 149,101,786,004. That sum includes other agents' client edits since 654c4ce.

BLUEPRINT/DELTA VS BUILT:
1. FairRules has more than the delta's names: a grid runner (pullStart, pullSteps, pullRunStart, pullAdvance, pullOver; kiteSteps, kiteRunStart, kiteAdvance, kiteOver, kiteMark) and kiteLookOwned, plus the types PedalEvent, PullState, PullRun, KiteEvent and KiteRun. A mark depends only on input times, never on when the tick runs. The delta's own names all exist as specified.
2. Balance keys beyond 4.7: Pull.StepSeconds 0.02, SweptStuds 61, SweptHalfStuds 2.5, ReleaseStillStuds 2; Kite.StepSeconds 0.1, StartNotch 0. StartNotch is 0 because an earlier draft that started at notch 7 flew about 196 ft untouched.
3. Ducks.KeepsakeLoop is 241b's proven {{-1,3},{1,3},{1,7},{-1,7}}, read in Gate.ArrivalPoint's frame. The delta's proposal failed the soil clearance.
4. KiteLooks sailHex (the rack's colours): plain #f0841c, frosted #bfe6f5, golden #f2c230, moonlit #b9a3e3, jack #ffd64b. The jack's is the lantern glow, since its orange equals the plain kite's.
5. Backup release: due Fair.ResultAfterSeconds + ResultTimeoutSeconds (13 s) after the round ends. It applies only to a rider still within ReleaseStillStuds of where the round left it, and the swept box is tested on the ground (x/z). It happens after a finished round only, never after abandon.
6. Lane attributes are published only while the fair is open, like the regatta's. A Studio ghost is -999 (local test players are -1..-8).
7. Extra: dev("Kite", "Free"), and KiteService refuses a start whose profile is not loaded (reason "profile").
8. Game marks are taken by exact path and validated (tag, GameId, Lane). GameStart marks are read on the ground (x/z): 241's 4-stud lift is honoured (GM message 1, item 1).
9. Not built: S4 (Fair_Cheer). RegattaService is untouched, REQUIRED_REMOTES stays 14, Race does not pass first, and there is no ghost race, ButtonCheer, row 38 or FairCheer. The reason is issue #3.
10. FairRoundService is untouched (the delta allows no change).

ISSUES:
#1 [HIGH]: The pull loses full pulls to network jitter (design)
Location: FairRules.pullAdvance plus TractorPullService (the needle is integrated at server arrival stamps)
Expected: what the dial shows wins on a phone. Actual: the server's needle drifts from the client's prediction by the jitter between pedal changes, with nothing correcting it.
Impact: in the W1a Edit sim, a feathering player with +200 ms constant lag still makes all full pulls (8.90/9.72/10.80 s). With +200 ms ±80 ms jitter, load 1 is full at 9.18 s, load 2 at 12.20 s, and load 3 is NOT full by 14 s. My earlier 20-seed run lost 7-16 of 20 full pulls on loads 2-3 open-loop, and 0 of 20 when the client eased its needle to the server's.
Fix: architect, then luau-scripter. Publish a server needle (for example PullNeedle at Fair.PublishSeconds; a 3-line TractorPullService change plus a Content name) and have Client.TractorPull (W3) ease its dial to it. Or judge the band over a lag window, as the kite does. This must be decided before W3 writes the client.

#2 [MEDIUM]: A parked kite slider earns a punch (design)
Location: Balance.Kite band against the 100-ft clear mark
Expected: a punch needs play. Actual: a slider set once to notch 7 (the band's base) flies 192 ft.
Impact: one input clears the card's kite hole. Pennants (200, 300, 400 ft) still need play.
Fix: architect. Raise clearMark, narrow BandHalfWidth or BandBase reach, or accept the gentle punch (it may be intended for kids).

#3 [MEDIUM]: S4's server half would fail the mirror-gate
Location: RegattaService Fair_Cheer handler (not built)
Expected: a handler with its caller. Actual: the only caller is Client.Regatta (W3).
Impact: installing the handler now trips R1 (high, blocking) until W3 lands.
Fix: luau-scripter (W3). Build both halves in one wave: the RemoteEvent plus REQUIRED_REMOTES in the same chunk; the RegattaService handler (RateLimiter "Fair_Cheer" 2 s, Drop51Open, isOpen, PatchIndex, Racing after GO, no lane and not inRound, root within Regatta.CheerStuds of PondCentre, then FireAllClients(38, userId, 3) and Analytics); the Balance, Content and Analytics rows; and dev Race Ghost (a racers-only race needs its own rule, because a gathering with no players is dropped today).

#4 [LOW]: Dark live clients preload one 5.1 sound
Location: Client.Sfx.init pools every non-looped Balance.Audio row
Expected: zero live delta. Actual: WheelSpin is pooled and preloaded on every client, dark or open (it is never played while dark).
Impact: a tiny extra download, nothing visible or audible.
Fix: luau-scripter, only if zero delta is wanted: make the three Audio rows `if DROP51_OPEN then {...} else nil` in Balance.

#5 [LOW]: The new sounds fall into the wrong SoundGroup
Location: Client.Sfx GROUP_OF
Expected: PedalCreak, WheelSpin and KiteFlutter in World (delta 4.3). Actual: they land in "Moments".
Fix: luau-scripter 242 / W3 (a client file).

#6 [LOW]: Studio runs open between waves
Location: Studio only
Expected: a complete 5.1 when open. Actual:
- the card targets 4 holes while Hole4 and the tiles are not built (renderHoles is nil-safe);
- the featured turn can land on the pull or the kite;
- the rounds work but have no client presentation until W3.
Live servers stay dark.
Fix: closes with W1b and W3. Use DevD51Dark for any dark drill.

#7 [LOW]: Live-visible polish
Location: Stall.OpenStuds 20 (ActionBubble) and GuessOpen in the finale pause
Expected/Actual: these two polish fixes are live as installed, not behind the switch (delta 2.2, "polish fixes live as installed"). Every other byte is dark on a live server, as the DevD51Dark boot showed.
Fix: none. The reviewer should know they are live.

ROLLBACK: restore the 9 modules to their 654c4ce mirror Sources (the before hashes above) in one chunk, Main first, then delete TractorPullService and KiteService. Main's loadFair is pcall-fenced, so either order boots.

WAITING ON AIDEN:
- live_publish: ear-check the three unheard 5.1 sounds before the release: PedalCreak 9125655166, WheelSpin 9113312788, KiteFlutter 9114461415. The alternates are 9113438209, 9118771226 and 9114462805.
- live_publish: the release itself (delta 239's ask; unchanged).

TOTAL: 11 scripts (2 created, 9 modified), 11,481 lines
READY FOR REVIEW
