=== SCRIPTER REPORT ===
Cycle: giant-pumpkin v2, Drop 5.1 wave 3, the client core (wave 3a; fast build; Aiden: "Let's get Drop 5.1 published asap")
Studio: 243a5d40-e977-4672-8c47-bb1fe08dd8d9 (place "Heavyweight Harvest", placeId 94361761899405, universe 10770294697)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/246-luau-scripter-drop51-client-core.md
Architecture: rulings reports/v2/239b-roblox-architect-drop51-rulings.md, then delta reports/v2/239-roblox-architect-drop51-delta.md (2, 3.5, 4.2, 4.3, 4.6-4.9, 6, 6.6, 7), then handoff reports/v2/243b-experience-handoff-drop51.md (paths as built) with report 243's ISSUES, then the server as built (report 240), then architecture-v2-drop5.md (GM decisions 1-89) where those are silent; reviews 244 and 245 and the GM's three messages folded in
Mode: A full build (wave 3a: the rulings' server rows, then the core client)
Task: 239b's server rows (PullNeedle and PullNeedleAt, the kite band retune) with review 244's four fixes; new Client.TractorPull and Client.KiteHill; FairPlay's Hold and Slider controls, the kite's option, the one Fair_Input site, the FairTest verbs, 234b #10's result-card hold and 243 #3; FairCard (243 #1, the hole layout, five tiles, 239 3.5, 245 #2); ActionBubble modes Kite and Cheer (247 #1); Sfx, ClientState, FairClient; Content.Copy.PullCount. Everything new is dark on a live server (Balance.Fair.Drop51Open).

Installs. Three chunks, each one non-yielding pass. Every chunk asserted game.GameId 10770294697 and game.PlaceId 94361761899405, Edit mode, the DevPlayLock state and no open script document. It checked every base's bytes and djb2, applied exact unique hunks with plain string.find, and checked each result's bytes and djb2 against my local final before writing anything. It then read back every script.
- Chunk 1 (about 05:40Z): Balance, Content, FairRules, TractorPullService, DucklingService, FairCardService.
- Chunk 2 (06:39:54Z): the core client, nine scripts. The two new modules (82 KB) and the hunks were staged in the Edit VM's _G across four calls. Each staged text was verified against its bytes and djb2. Every result was compiled without being run, then all nine were written in one chunk. _G was cleared afterwards.
- Chunk 3 (06:58:31Z): one TractorPull hunk, from the play pass (the reset's feet).
Before chunk 2 I re-read every base in Studio. 247 had changed Client.Regatta (51,075 -> 59,473 B, the cheer) and added rows to Balance and Content. I rebuilt Regatta's base in my scratch copy, matched it byte for byte (djb2 1148182761) and three-way merged my three hunks onto it. Nothing was overwritten. My chunk-1 rows were re-checked in the current Balance and Content and are all still there.

SCRIPTS CREATED:
- game.StarterPlayer.StarterPlayerScripts.Client.TractorPull (ModuleScript, 1149 lines; 41,685 B djb2 2822137075). The Tractor Pull on the client (239 4.2, 239b ruling 1, 243b 2.2-2.7, 5, 7). It registers with FairPlay: kind Round, control Hold, layout Pull, words Pull/Ready/Pull!/Hold, and it is offered while a lane is free.
  - Lanes come from Map.Countryside.Near.PullLanes. A busy lane's idle Tractor<k> and Sled<k> hide locally, and a client copy from Assets.Games (PedalTractor, PullSled, SledPumpkin in the rider's heaviest look; another rider's pumpkins as Body only, 243 #7) moves down the lane in one BulkMoveTo.
  - The pin is the own copy's RiderSeat, at the hips. The exit is Lane<k>Exit, facing away. The copy stays while its rider still sits in a freed lane.
  - The dial is a rev dial, never odds. The needle is the server's last sample (PullNeedle at PullNeedleAt, PullFt, PullStallUntil), carried forward over this client's own pedal sends. Each send takes effect at its server time plus half the round trip, and is carried with FairRules.pullAdvance at Pull.GraceShare, at most 1 s, clamped to 0..1. Only each new sample's jump eases out over Pull.NeedleEaseSeconds (see ISSUES #4). The feet never go backward.
  - Ticks: green inside FairRules.greenBand, red from Pull.RedFrom, lit up to the needle. In the red the needle shakes 1.5 degrees at 4 Hz; there is no flash. On a stall the swirl sways and the tyre spins.
  - Panel: FeetLabel, PullLabel ("Pull 1 of 3 · 1 pumpkin") and GoalLabel.
  - Moments: WeighOffBell at each GO; WheelSpin and DirtPuff at a spin; Ribbon, Confetti at the cord and a card bump at a full pull; PedalCreak while held; CartDust behind a moving sled.
  - Test hook: Pulls on Workspace.ClientFx.Games. It is dark (registers nothing) while the pull's row is not enabled.
- game.StarterPlayer.StarterPlayerScripts.Client.KiteHill (ModuleScript, 857 lines; 29,648 B djb2 2629150564). Kite Hill on the client (239 4.2, 239b ruling 2, 244 #3, 243b 1, 2.1-2.5, 5-7). It registers with FairPlay: kind Round, control Slider, mode Kite, layout Kite, button Fly, Cue words Ready/3-2-1/Fly!, and it is offered while fewer than Kite.Flyers fly.
  - option() is the chosen look. lookPicture() is shown when two or more looks are owned. extra() (LookButton or F) picks the next owned look and pops the Portrait.
  - The flyer stands on its FlyerSpot once, facing downwind. The camera is the stand's GameCamera looking Kite.CameraLookShare toward the kite.
  - Kites are Assets.Games.Kite with the Sail in the look's sailHex. Height and downwind distance come from Kite.*; each bobs; the Line runs from the right hand to the Bridle; all move in one BulkMoveTo.
  - The own height is predicted with kiteStep and corrected toward the 5-Hz KiteFt. Other flyers' heights are smoothed. The own kite stays put while its result shows.
  - The Band sits at windAt ± BandHalfWidth. The Thumb pops with a soft UiTap entering the band, at most once a second. GustCue pops with CountryGust and leaves at the gust. GustStreaks come off the own Sail during a gust. KiteFlutter loops, x1.3 in a gust.
  - The windmill's sails get CountrysideLife.setSailBoost(Kite.SailBoost) while a kite flies and a gust is near. This is a direct call: 247 landed the hook.
  - Test hook: Kites. It is dark while the kite's row is not enabled.

SCRIPTS MODIFIED:
- game.ReplicatedStorage.Shared.Config.Balance (ModuleScript, 1179 -> 1189 lines; 57,853 B djb2 39795008 -> 58,606 B djb2 1362495718). [surgical, chunk 1]
  - Fair.AgainAfterReleaseSeconds = 0.5 (review 244's client note).
  - Pull.NeedleEaseSeconds = 0.12 (239b ruling 1).
  - Kite retune per 239b ruling 2 and 244 #1: GustAtShare 0.55 -> 0.18, BandSwing 0.12 -> 0.24, GustRise 0.35 -> 0.30, BandHalfWidth 0.12 -> 0.10, SinkFtPerSecond 6 -> 8.
  - 247 then added its S4 rows on top. It is now 58,935 B djb2 3455765214 (1193 lines), with my rows verified present.
- game.ReplicatedStorage.Shared.Config.Content (ModuleScript, 3371 -> 3377; 125,603 B djb2 1849812066 -> 126,113 B djb2 3185345855). [surgical, chunk 1]
  - Attributes PullNeedle and PullNeedleAt.
  - Copy.KiteGo "Fly!".
  - Copy.PullCount "Pull {n} of {total} · {pumpkins}", with the pumpkins in words, so never "1 pumpkins" (243 #8).
  - The kite row's reachStuds 20 -> 34 (244 #3).
  - Now 126,444 B djb2 501532535 with 247's rows.
- game.ReplicatedStorage.Shared.FairRules (ModuleScript, 1358 -> 1366; 51,912 B djb2 3329247753 -> 52,355 B djb2 938399609): configProblems checks the pull's and the kite's rows only while Drop51Open (244 #2, so a dark server never asserts 5.1 config). [surgical, chunk 1]
- game.ServerScriptService.Services.TractorPullService (ModuleScript, 808 -> 832; 27,766 B djb2 1287795730 -> 29,028 B djb2 3808608564): ruling 1 only. [surgical, chunk 1]
  - publishNeedle writes PullNeedle (hundredths) and PullNeedleAt (startsAt + step x StepSeconds) with PullFt at 5 Hz, and at once on a wheel spin.
  - startRun writes 0 at GO.
  - Both join ROUND_ATTRIBUTES, so they are cleared with the round.
- game.ServerScriptService.Services.DucklingService (ModuleScript, 707 -> 707; 23,520 B djb2 123413320 -> 23,595 B djb2 3062809172): the KeepsakeDays config check only while Drop51Open (244 #2). [surgical, chunk 1]
- game.ServerScriptService.Services.FairCardService (ModuleScript, 1305 -> 1314; 47,835 B djb2 4223840915 -> 48,078 B djb2 970107977). [surgical, chunk 1]
  - writeOwnRail returns early while dark (244 #4).
  - The 5.1 text-row asserts run only while Drop51Open (244 #2).
- game.StarterPlayer.StarterPlayerScripts.Client.ClientState (ModuleScript, 1304 -> 1393; 50,329 B djb2 3788291056 -> 54,329 B djb2 726468874). [hunks, chunk 2]
  - PullState and KiteState types.
  - PLAYER_EXACT gains PullLane, PullLoad, PullStartsAt, PullStallUntil, KiteSpot, KiteLook, KiteStartsAt and DuckKeepsake (section Fair). The 5-Hz values map to no section (ISSUES #3).
  - Getters pull(player?), kite(player?) and ownedLooks(): the plain look, plus each other look with any Idx_<crop>_<column> above 0. That is FairRules.kiteLookOwned's rule.
- game.StarterPlayer.StarterPlayerScripts.Client.Sfx (ModuleScript, 255 -> 261; 8,047 B djb2 2055059744 -> 8,369 B djb2 24411614): GROUP_OF PedalCreak, WheelSpin and KiteFlutter -> World. [hunks, chunk 2]
- game.StarterPlayer.StarterPlayerScripts.Client.ActionBubble (ModuleScript, 1720 -> 1772; 67,863 B djb2 3954738180 -> 70,459 B djb2 2895731347). [hunks, chunk 2]
  - MODE Kite and Cheer. MODE_BUTTONS Kite = {GameButton, LookButton}, GameButton first so E starts; Cheer = {CheerButton} (247 #1). Ranked by Bubble.OfferRank (Kite 1, Cheer 2).
  - WIDTH LookButton 84 and CheerButton 58. LABEL_COPY LookButton ButtonLook and CheerButton ButtonCheer; a missing Copy row keeps the built words.
  - The LookButton shows only with view.lookPicture (ClientState.setPicture on its Portrait; its own Label kept). F presses it, as a UserInputService not-processed key like FACE_KEY.
  - A button listed in two modes is connected once.
  - ActionBubble.refresh().
  - 242's #75 binding is unchanged: the offer's prompt keys only, so a Cheer offer without a prompt has no E.
- game.StarterPlayer.StarterPlayerScripts.Client.FairCard (ModuleScript, 1118 -> 1192; 39,730 B djb2 479394049 -> 43,667 B djb2 2040874406). [hunks, chunk 2]
  - cardFullNow() uses FairRules.cardFull (239 3.5). The prize day is masked while a punch waits or plays.
  - renderHoles walks Hole1.. while present: Visible for n <= FairCard.Holes, and the empty holes hide on the release day's full card.
  - notePunch: full = (d == 1), the server's flag alone (245's keep item).
  - Punch.heldAt: the reveal wait's cap runs from when the punch could first play (245 #2).
  - applyHoleLayout applies Size<Holes> and Position<Holes> at init.
  - fitCanvas: CanvasSize X = the list's AbsoluteContentSize.X on every change, keeping Y (243 #1).
  - There are no new requires (245's keep item).
- game.StarterPlayer.StarterPlayerScripts.Client.FairPlay (ModuleScript, 1785 -> 2273; 60,691 B djb2 982898526 -> 80,606 B djb2 2803469922). [hunks (40), chunk 2]
  - Controls Tap/Hold/Slider.
    - Hold: the BigButton held by touch or mouse (released wherever it ends), Space/ButtonA through ContextActionService, or a world click. It dips to Fair.PressScale.
    - Slider: Thumb or Track drag, W/S and Up/Down every Kite.SliderStepSeconds, and the right stick past Kite.StickDeadzone.
    - Neither control takes E or ButtonX.
  - fireInput: the one literal Fair_Input:FireServer(kind, value) site.
  - flushInput: at least Fair.InputGapSeconds apart, the latest state winning, repeated every Fair.InputRepeatSeconds while Playing, and only in Countdown and Playing. Each send's server time goes to the game's sent().
  - sendStart(game): option = whole(option(), 0, 31), else 0.
  - The Slider's Cue carries the countdown and the GO word, then leaves. The BigButton's face takes the game's colour. The Ring shows for Tap games only.
  - FairTest verbs down, up and slider replace the warnOnce.
  - 234b #10 and 238: while the result shows, the last pose holds. Again releases the rider onto the exit and sends Fair_Start only after Fair.AgainAfterReleaseSeconds plus the ping (review 244), pinning nothing until the next round.
  - 243 #3: Leave pops with PopScale, else PressScale.
  - The offer's mode is the game's own. Start.floor is kept (245's keep item).
  - No game is offered while PropLife's PropSeated hook reads "Ride" (the GM's note: the ride and a round would both pin the character).
  - There are no new requires.
- game.StarterPlayer.StarterPlayerScripts.Client.Regatta (ModuleScript, 1682 -> 1713; 59,473 B djb2 1148182761 (247's base) -> 60,485 B djb2 2776903099): 234b #10's part only. [hunks (3), chunk 2]
  - While the round's result shows after the race left the pond, the own boat is kept: drawn at its last progress, with the rider posed on it and the race camera on it, unless a new race fills that lane.
  - 247's cheer is untouched.
- game.StarterPlayer.StarterPlayerScripts.FairClient (LocalScript, 518 -> 540; 20,229 B djb2 2303605832 -> 21,358 B djb2 1533033922): optional TractorPull and KiteHill. They start after Regatta, only with FairPlay running. Their render steps run after PropLife, CountrysideLife and Regatta and before FairPlay; their second steps run after Regatta. [hunks, chunk 2]
- game.StarterPlayer.StarterPlayerScripts.Client.TractorPull (ModuleScript, 1148 -> 1149; 41,554 B djb2 3955441996 -> 41,685 B djb2 2822137075): the play pass found the feet label reading "49 ft" through the reset after a full pull. The countdown/reset branch now shows at least the server's final feet for that pull, since PullFt keeps them until the next GO. Re-tested: "50 ft". [surgical, chunk 3]

REMOTES:
- No remote added, renamed or re-shaped. Main's REQUIRED_REMOTES (15, with 247's Fair_Cheer) is untouched.
- Fair_Start (RemoteEvent, client->server, payload: gameIndex whole 1..#FairGames, option whole 0..31 (the kite's look index; 0 for every other game)), fired by StarterPlayer.StarterPlayerScripts.Client.FairPlay (sendStart, the one literal site), handled by ServerScriptService.Services.FairRoundService (240: rate limit, reach from the stand by reachStuds, the kite's look checked with FairRules.kiteLookOwned).
- Fair_Input (RemoteEvent, client->server, payload: kind whole (Content.FairInputIndex: Stroke, Pedal, Slider), value whole (Stroke 0; Pedal 0 or 1; Slider notch 0..Kite.Notches)), fired by StarterPlayer.StarterPlayerScripts.Client.FairPlay (fireInput, the one literal site), handled by ServerScriptService.Services.FairRoundService and the game's service (RemoteCooldowns.Fair_Input 0.08). It is intent only, never an amount.
- Fair_Leave (RemoteEvent, client->server, payload: none), fired by StarterPlayer.StarterPlayerScripts.Client.FairPlay (unchanged), handled by ServerScriptService.Services.FairRoundService.
- Fair_Cheer (RemoteEvent, client->server, payload: none), fired by StarterPlayer.StarterPlayerScripts.Client.Regatta (247's literal site, untouched), handled by ServerScriptService.Services.RegattaService (247). It is listed because my ActionBubble now shows its button.

INTERFACE CONTRACT:
- Attributes (Player):
  - PullLane, PullLoad, PullFt (tenths), PullStartsAt, PullStallUntil, PullNeedle (number 0..1 in hundredths, new) and PullNeedleAt (number, server time of the needle's grid step, new). Set by ServerScriptService.Services.TractorPullService. Read by Client.TractorPull through ClientState.pull(player?), and by ClientState's section Fair (all but the 5-Hz three).
  - KiteSpot, KiteLook, KiteFt and KiteStartsAt. Set by KiteService (240). Read by Client.KiteHill through ClientState.kite(player?).
  - Idx_<crop>_<column>: read by ClientState.ownedLooks.
- Attributes (Workspace.Map.Countryside.Near.PullLanes): Lane<k>UserId (number, 0 free). Set by TractorPullService. Read by Client.TractorPull (offerable, occupant).
- Client hooks:
  - Workspace.ClientFx.Games Pulls (number) by Client.TractorPull, and Kites (number) by Client.KiteHill.
  - PropSeated (string) by Client.PropLife (247), read by Client.FairPlay offer().
  - ActionGui.Bubble Mode reads "Kite" and "Cheer". GameGui RoundPhase, GameId and Result.ResultKind are as before.
- Config keys read (all present open and dark; verified on a fresh clone of ReplicatedStorage.Shared):
  - Balance.Fair: AgainAfterReleaseSeconds = 0.5, InputGapSeconds = 0.1, InputRepeatSeconds = 0.25, PressScale, PressSeconds, GoWordsSeconds, RenderWithinStuds, ResultTimeoutSeconds = 10, PublishSeconds, PanelInSeconds, Drop51Open.
  - Balance.Pull: NeedleEaseSeconds = 0.12, GraceShare, StepSeconds, RedFrom, FullPullFt = 50, Pulls = 3, Lanes = 3, StudsPerFt.
  - Balance.Kite: GustAtShare = 0.18, BandSwing = 0.24, GustRise = 0.30, BandHalfWidth = 0.10, SinkFtPerSecond = 8, Notches = 20, StartNotch, SliderStepSeconds, StickDeadzone, Flyers = 6, RenderWithinStuds, RoundSeconds = 45, SailBoost = 3, GustFrom, GustWarnSeconds, GustStreaksPerSecond, VisualBaseStuds, VisualStudsPerFt, DownwindStuds, DownwindPerFt, CameraLookShare.
  - Balance.Bubble.OfferRank (Kite 1, Cheer 2), Balance.FairCard.Holes (4 open, 3 dark), Balance.Audio rows, Motion.*.
  - Content.Copy: KiteGo, PullGo, BigReady, BigHold, ButtonPull, ButtonFly, ButtonLook, ButtonCheer, PullCount, KiteLeft, PullGoalPunch, PullGoalPennant, KiteGoalPunch, KiteGoalPennant. Also Content.FairInputIndex and Content.KiteLooks.
  - Named presentation constants stay in-module, per house precedent: the needle's sweep and shake, the swirl, the bumps, the bob, the Cue's pop, MAX_OPTION 31 (FairRoundService's OPTION_MAX).
- Authority: the server owns the lanes and spots, the reach check, the look check, the pedal simulation (needle, feet, wheel spins, full pulls), the flight's height on the published wind, every mark, punch, pennant and prize. The client sends intent only (start with an option index, pedal state, slider notch, leave). Every client number shown is drawn from server attributes, carried by the same FairRules functions the server runs, for display only.

INSTANCES CREATED: (non-script instances)
- None in the place. The modules make client-local runtime pieces in play only: Workspace.ClientFx.Games.TractorPull and KiteHill folders, and the copies and kites in them.

ASSETS USED:
- None new. Assets.Games templates are 241/243's, and audio rows are 240's.

SCHEMA MODULE: src-mirror/ServerScriptService/Services/PlayerSchema.luau (untouched; SCHEMA_VERSION 4; schema-guard v4 hash caffd607e8eae291 unchanged)

FIXES APPLIED: (routed fixes folded into this Mode A build)
- #244-1 [HIGH] Balance.Kite: the parked slider. It is retuned per 239b ruling 2 with Sink 8 (no move to 9 needed). VERIFIED on the installed FairRules (fresh clone), 49 start phases (45 every 0.25 s plus 0, 0.25, 0.5 and 0.75 of the period):
  - D21.8: parked max 72 ft (notch 16, phase 5.625 s), at most 85, PASS.
  - Per notch, mark (in-flight peak): 0:0(0) 1:18(19) 2:27(28) 3:34(35) 4:40(39) 5:16(16) 6:15(15) 7:14(15) 8:14(15) 9:16(16) 10:16(18) 11:16(16) 12:14(15) 13:22(22) 14:30(30) 15:41(43) 16:72(76) 17:58(58) 18:46(48) 19:34(34) 20:0(0).
  - D21.9: median 151, PASS. D21.10: min 535, PASS. D21.1: 535/535/537/535, the same tier. D21.2: 533/531/533/533.
  - In play, a perfect flight scored 535 ft.
- #244-2 [MEDIUM] FairRules, DucklingService and FairCardService: the 5.1 config checks run only while open. VERIFIED: configProblems is 0 both open and dark (fresh clones, DevD51Dark on the clone's Balance), and the DARK play session booted clean.
- #244-3 [MEDIUM] Content: the kite row's reachStuds 34. VERIFIED: the row reads 34. In play, Again was not exercised on the kite.
- #244-4 [LOW] FairCardService writeOwnRail returns early while dark. VERIFIED by read-back, and the dark boot was clean.
- #245-2 [LOW] FairCard Punch.heldAt. VERIFIED: the hunk is in the 43,667 B text. The guess's punch-after-reveal path was not replayed in play.
- #247-1 [MEDIUM] ActionBubble modes Kite and Cheer. VERIFIED in play: D37's client half passed (see VERIFICATION).
- 243 #1, #3, #7 and #8, and 234b #10: see SCRIPTS MODIFIED. The play results are below. #7 (another rider's pumpkins as Body only) is static only: there was one client.

VERIFICATION:
- [x] Every script read back after writing.
  - Each install chunk compared the full readback with the written text (OK for all 16 writes).
  - The bytes and djb2 equal my local lint-clean finals: TractorPull 41,685/2822137075, KiteHill 29,648/2629150564, FairPlay 80,606/2803469922 and the rest as listed.
  - script_read tails of TractorPull, FairPlay and KiteHill end at `return <Module>`. Line counts match. --!strict is on line 1 of all 15.
- [x] Remote cross-reference (R1).
  - No new handler. The client's Fair_Start, Fair_Input and Fair_Leave keep their one literal site each in FairPlay, with the payload shapes FairRoundService validates.
  - I ran Foreman mirror-gate on a scratch copy: the 7439f75 mirror with my 15 final files and the gate dir's own foreman.json and schema snapshot. remote-audit, exploit-lint, content-lint, schema-guard, Selene and StyLua all reported 0 findings across 71 scripts.
  - The GM's real mirror re-take (with 247's files) is still due.
- [x] Purchase-finished handlers are UI-only: none touched. ProcessReceipt assignments in place: 1 (MonetizationService:385, untouched).
- [x] Every handler: RateLimiter, typeof, range, existence and state (E5, R3). No server handler was added or changed beyond ruling 1's publishing in TractorPullService.
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4). None was touched. SCHEMA_VERSION = 4. PlayerSchema was not opened for writing.
- [x] No magic numbers outside Balance (named in-module presentation constants only); no loadstring in game code (E3); no permission flag false (E2).
- [x] Instances proved: the census shows 71 scripts (69 + 2). Both new ModuleScripts sit at StarterPlayer.StarterPlayerScripts.Client with ClassName ModuleScript. FairClient is still a LocalScript. Season is untouched at 34,483/113763520.
- [x] get_console_output clean.
  - After install and through the OPEN session: no error or warning from any game script. Only engine CorePackages "FoundationProvider" warnings, and the MCP's own "execute_luau changed camera type" notes (see ISSUES #6).
  - DARK session: clean.
  - Two errors in the log are my own ad-hoc query typos (AssistantCommand), not game code.
- [x] Local lint: StyLua --check and Selene std roblox report 0 errors and 0 warnings on all 15 finals.
- [x] Fresh-clone checks before install: 13 Shared modules load open and dark. FairCard.Holes is 4/3, the rows' enabled flags are true/false, and every Balance and Content key the client reads is present in both.
- [x] Compile check: all 9 chunk-2 texts compiled in unparented ModuleScripts (wrapped, run nothing) before the write.
- [x] Play pass OPEN, under DevPlayLock "luau-scripter-246 2026-10-26T06:41:51Z", seeded {"index":{"lumina:frosted":100}}, data mode Memory:
  - Pull, E at Lane1Start, three pulls:
    - Pull 1 was held 3.4 s, into the red, and a wheel spin followed. The shown needle went 0.96 -> 0.65 and the server's 0.93 -> 0.54; the Stall swirl was seen.
    - Then three full pulls ("Pull 1 of 3 · 1 pumpkin" ... "Pull 3 of 3 · 3 pumpkins"). The dial stayed within about 0.05 of the server's last sample while pulling; the 0.58 maximum gap was only at the resets, where the attribute still holds the last pull's needle.
    - Result Finish "150 ft", "Personal best!", Pennant_pull 3, the punch line written.
    - While the card showed, the rider sat on the tractor copy at the end of the lane (0.88 stud from RiderSeat, Sit true) with PullLane already freed. The card timed out at Fair.ResultTimeoutSeconds and released the rider onto Lane1Exit.
  - Again (second round): it released at once onto Lane1Exit (3.1 studs). The new round started 0.78 s after Again (AgainAfterReleaseSeconds + ping), and the server's reach check passed. The rider was pinned at the line for the new countdown.
  - Leave (in a countdown) released onto the exit and cleared FairRound, the panel, the BigButton, the Dial and the copy.
  - E at each start mark: Lane1Start, Lane2Start and Lane3Start each showed only their own StartPrompt enabled, the bubble Mode Game/pull, and E started the round on that lane (PullLane 1, 2, 3). The kite stand's StartPromptAnchor: Mode Kite, GameButton "Fly" and LookButton "Look".
  - Kite:
    - LookButton showed with two owned looks; F changed its Portrait to Kite_frosted. E started the flight with KiteLook 2 and KiteSpot 1.
    - The Slider showed and the Cue counted down "2" then "Fly!" and left.
    - Flying the band's centre gave KiteFt 0 -> 524 by t=43.7 s. HeightLabel tracked within a few ft, TimeLabel counted "0:45 left" down, and GoalLabel went "100 ft for a punch" -> "Pennant: 200/300/400 ft" -> "Punched today". The Band size was 0.20.
    - GustCue, GustStreaks and KiteFlutter were seen; the Kites hook read 1.
    - Result Finish "535 ft", Personal best, Pennant_kite 3, the punch line "Punched! 2 of 4". The own kite stayed (sail #bfe6f5, frosted) while the card showed.
  - Card: opened through the satchel's Ribbons page.
    - Five tiles: guess, ducks, regatta, pull "Punched · 150 ft", kite "Punched · 535 ft".
    - CanvasSize X 762 = AbsoluteContentSize.X. Scrolled to the end, the kite tile sat fully in view (330..478 of a 477-px view).
    - Holes: 4 shown at Size4 0.224; two with pictures.
  - Stall check (245): one E at the SeedStall opened StallGui.Stall once, with exactly one UiOpen played.
  - D37, cheer client half (247 #1):
    - DevHooks Fair Race Ghost started a racers-only race. Standing 22 studs from PondCentre, the bubble showed Mode Cheer with "Cheer" and CheerPrompt enabled.
    - E sent exactly one Fair_Cheer (a server-side listener counted 1). The Disc dimmed to 0.35 and was back to 0 after 2.3 s.
    - A second E inside the cooldown sent nothing (still 1).
  - 234b #10, regatta: I joined at the dock and stroked 47 times every 0.8 s to finish.
    - After Done the card showed. When the race went Idle the boats dropped 6 -> 1, the own Boat_Lane3 kept, and the rider stayed seated on it (2.6-3.0 studs from its pivot) with the race camera.
    - At the card's 10-s timeout the rider was released onto the dock (93, 4.6, 97) and the boats went to 0.
  - Third session after chunk 3: the feet label read "50 ft" through both resets after full pulls, then "0 ft" at the next GO.
- [x] Play pass DARK (Balance DevD51Dark = true, fresh session):
  - Server: Drop51Open false, Holes 3, the pull and kite services disabled (ready false), no Lane attributes.
  - Client: no TractorPull or KiteHill folders, no Pulls or Kites hooks, no cheer spot.
  - Lane 1: no offer. The kite stand offers only PropLife's Sit (Mode Prop). The regatta dock's offer is unchanged.
  - Card, after a dev result introduced it: 3 tiles, pull and kite hidden; CanvasSize 455 = content, under the view, so no scroll. Holes at the shipped Size3 0.31, Hole4 hidden. The compact card likewise.
  - Console clean.
- [x] Clean-up: I stopped only my own sessions; Studio is in Edit.
  - DevPlayLock, DevSeedJson and DevD51Dark are cleared, and no Dev* attribute is left on ServerStorage, ReplicatedStorage or Workspace.
  - No DevHooks or cheer spot remain. _G.__s246* is cleared in the Edit VM. Nothing saved or published.

ISSUES:
#1 [MEDIUM]: D20.11 (dial within 0.04 of the server's needle 95% of the time) is not reachable at +200±80 ms jitter
Location: Balance.Fair.InputGapSeconds 0.1 against Balance.RemoteCooldowns.Fair_Input 0.08; Client.TractorPull's dial
Expected: within 0.04 for at least 95% of the frames (239 D20.11)
Actual: a closed-loop Node simulation ports FairRules' pull, FairPlay's send rules, the server's limiter, the 10-Hz tick and the 5-Hz publish, over 60 pulls at each setting:
- +200±80 ms: 88.1% mean, worst pull 69.8%;
- the same without limiter drops: 96.2%;
- +100±40 ms: 93.6%;
- no jitter: 100%.
Two sends 0.1 s apart can arrive under 0.08 s apart, so the server drops the second until the 0.25-s repeat. Full pulls are not affected: 60/60 at +200±80 (D20.6), 60/60 open-loop.
Impact: under heavy jitter the needle can sit a few hundredths off the server's for a few frames; the pull plays the same.
Fix: architect — accept about 88% under ±80 ms, or lower RemoteCooldowns.Fair_Input to 0.05 (a shared Balance row; the limiter then still caps inputs at 20/s).

#2 [LOW]: the final pull's feet label can read 49 ft after a full third pull
Location: ServerScriptService.Services.TractorPullService finishRun -> finishRound -> closeRound (clearRoundAttributes in the same tick that writes the final PullFt)
Expected: "50 ft" on the panel until the result card.
Actual: pulls 1 and 2 now show the server's final feet through the reset (chunk 3, verified). After pull 3, PullFt is cleared with the round in the same frame, so the client keeps its own carried feet, which may be 49.x, for about Fair.ResultAfterSeconds before the card shows the total.
Impact: cosmetic, for about 2 s; the card's mark is right.
Fix: luau-scripter (TractorPullService's owner, outside my ruling-1 scope this wave) — keep the round's attributes until the result row, or write the final PullFt a frame before closeRound. Or accept.

#3 [LOW]: ClientState maps the 5-Hz values to no section (a deviation from 239 4.3's list)
Location: StarterPlayer.StarterPlayerScripts.Client.ClientState PLAYER_EXACT
Expected: 239 4.3 lists PullFt and KiteFt in section Fair.
Actual: PullFt, KiteFt and the new PullNeedle and PullNeedleAt are left out. Their one reader samples them every frame. A section change five times a second would run every section-Fair handler (the card, the chip's goals, the ribbons page) as often.
Impact: none for the player; it saves per-frame work.
Fix: architect — accept (recommended), or say otherwise.

#4 [LOW]: 239b ruling 1's ease is read as easing only each new sample's jump
Location: Client.TractorPull drawLanes (state.offset and state.feetOffset)
Expected: "eased with Pull.NeedleEaseSeconds"
Actual: the carried needle shows at once; only the jump when a new server sample arrives eases out over 0.12 s. A plain ease toward the carried value lagged the dial behind its own pedal: 94.5% within 0.04 even with no jitter, against 100%.
Impact: a smoother and closer dial.
Fix: architect — confirm the reading.

#5 [LOW]: the movers budget, worst case 87 against the 86 line
Location: Client.TractorPull and KiteHill BulkMoveTo sets
Actual: worst case while this player pulls:
- pulls 21 (the own copy 9, two other copies 6 + 6, Body-only pumpkins per 243 #7);
- boats 24;
- kites 12;
- ducklings 30.
Not pulling, it is 84.
Impact: none seen in play. It is only reached with three pullers, six boats and six kites all within render distance.
Fix: architect — accept, or trim the other copies' tractors (Body and Wheels only).

#6 [LOW]: test-harness note — execute_luau resets the camera type it saw change during a call
Location: the Studio MCP ("The execute_luau changed camera type. Resetting from Custom back to Scriptable")
Actual: my long test scripts spanned a round's end. FairPlay restored Custom, and the MCP then set Scriptable back when the call ended, so the camera stayed Scriptable in that test session.
Impact: none for players. A drill that ends a round inside one execute_luau call sees a stuck camera.
Fix: roblox-playtester and computer-player — end rounds outside long execute_luau calls.

#7 [LOW]: not exercised with a second client
Location: Client.TractorPull (another rider's copy, Body-only pumpkins, riderFeet), Client.KiteHill (another flyer's smoothing and Line), the nearest-free-lane move
Actual: static review only (one client in Studio).
Fix: roblox-playtester — a two-client drill: one pull in lane 2 while this client watches from the line, and two kites.

WAITING ON AIDEN:
- None new. Drop 5.1's live_publish gate from report 239 stands as filed. Nothing here opens 5.1 on a live server: DROP51_ENABLED stays false, and everything new is dark behind Balance.Fair.Drop51Open. A press of Publish now ships it dark.

TOTAL: 15 scripts (2 created, 13 modified), 19,944 lines as they stand in Studio (the 13 modified held 17,110 lines before; Balance and Content include 247's rows)
READY FOR REVIEW
