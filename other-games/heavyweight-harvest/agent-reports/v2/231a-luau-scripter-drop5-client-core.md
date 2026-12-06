=== SCRIPTER REPORT ===
Cycle: giant-pumpkin v2, Drop 5 "The fair's games", the fast build (GM decision 80): luau-scripter step 3a, the client core
Studio: 243a5d40-e977-4672-8c47-bb1fe08dd8d9 (place "Heavyweight Harvest", placeId 94361761899405, universe 10770294697)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/231a-luau-scripter-drop5-client-core.md
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop5.md (A1, A3, A12, Scripts Detail, Data Flow), reports/v2/185 (the rebase; it wins where it differs), reports/v2/228b (the experience handoff), reports/v2/229a and 229b (the server contract), and the Game Master's three messages during the run (SizeJitterShare and the 2b notes; no Fair_* rows in ClientState; GM decision 83 and the guess attributes)
Mode: E cross-cutting (the client half of the fair's games: two new modules and eleven changed scripts on the shared and client sides; step 3b writes Regatta, GuessStand, Ducklings and PropLife on this shell)
Task: NEW Client.FairCard and Client.FairPlay; ActionBubble, ClientState, FolkTalk, GoalPicker, Hud, RibbonsPage, Notify, FairClient and Sfx changed by exact hunks; Balance's and Content's step-3 rows; everything stays hidden and inert unless ReplicatedStorage FairOpen is true

Outcome: step 3a is in Studio, written and read back. FairCard and FairPlay are new ModuleScripts in StarterPlayer.StarterPlayerScripts.Client. The other eleven scripts changed by 81 exact hunks: Balance 10, Content 2, ActionBubble 17, ClientState 9, FolkTalk 3, GoalPicker 13, Hud 3, RibbonsPage 4, Notify 8, Sfx 2 and FairClient 10. All 13 went in through ONE non-yielding execute_luau chunk (about 21:10 UTC, 25 Oct). That chunk checked every base hash first, compiled every text, read every write back, and would have put every Source back on any failure. The sandbox suite ran before and after the write:
- before: `RESULT staged 236 pass, 0 FAIL`;
- after: `RESULT written 236 pass, 0 FAIL`.

Census after the write: **63 scripts, djb2 sum 135,498,830,386**. That is exactly step 2b's 130,616,870,360, minus my eleven bases, plus my eleven finals and the two new modules, so nothing else had changed by then.

After my verify, step 2c (report 229c, the other scripter, running in parallel) wrote its server files, and Main now makes the four Fair_* RemoteEvents. My read-only re-check at about 21:25 UTC found:
- 63 scripts, djb2 sum 135,017,438,503;
- my 13 scripts still exactly as built;
- Fair_Guess, Fair_Input, Fair_Leave and Fair_Start present as RemoteEvents;
- no ReplicatedStorage attribute;
- Edit only.
2c touched none of my files.

A scratch mirror-gate run (HEAD's mirror with my 13 files laid over it) gives one finding: R1 for Fair_Guess, whose caller is 3b's GuessStand. The three R1 findings for Fair_Start, Fair_Input and Fair_Leave are closed by FairPlay's literal sites. Selene, StyLua, exploit-lint, content-lint and schema-guard are all 0.

The place is safe to publish as it stands, 2c's wiring included. On a live server:
- The fair never opens. Fair.LiveEnabled is false, so FairCardService.isOpen() is false, and ReplicatedStorage FairOpen is never true. The client reads only FairOpen == true as open.
- GameGui and CardGui stay disabled. FairPlay offers nothing and sends nothing, and FairCard draws nothing.
- GoalPicker has no card goal.
- RibbonsPage keeps today's layout (the Rest* layout equals today's, test M).
- The bubble's ranks change nothing while Talk is the only offer.
- FolkTalk's fair lines stay off.
- Notify's new rows never arrive.
- The Fair_* RemoteEvents (made by 2c's Main) change nothing while the fair is closed: FairPlay offers no round until FairOpen is true, and nothing on the client ever waits for them.

In a Studio play session the fair now opens (Studio's isOpen). The card's paths can be play-tested now. The rounds need 3b, because FairPlay offers only registered games.

I did not save, publish, start a play session or commit. I did not touch any server module, Main, PlayerSchema, PlayerData, Config.Portraits, ProcessReceipt, Workspace.Map, gamemaster/, the HOLD FAST place or .secrets.

SCRIPTS CREATED:
- StarterPlayer.StarterPlayerScripts.Client.FairCard (ModuleScript, 1,042 lines; 36,143 B, djb2 3420346858; mirror src-mirror/StarterPlayer/StarterPlayerScripts/Client/FairCard.luau) — the Fair Card on the client.
  - The card panel (CardGui.Panel, ClientState panel "Card"): today's holes in punch order. A tile per enabled game, with its tick, the "×2" badge on the featured game, one status line, its three pennants, the duck tile's areas, and Show me (closes the panel, Trail to the game's GameSign). Today's prize and tomorrow's (FairRules.prizeFor). "New card in N h", rounded to the nearest hour, then minutes under an hour.
  - The punch moment (row 31): moment "Punch", waiting for busy(). Slide in, then the pop with PunchClack and crumbs. A featured punch's second hole pops SecondHoleSeconds later. The first punch ever is titled "Your Fair Card! n of 3". The moment holds PunchHoldSeconds.
  - The full card (row 32): Sparkle, "Full card!", "+{prize}", the prize's flight to the purse or the bag, GoalDone then Claim, FullHoldSeconds, then GoalPicker.noteFairCardFull.
  - The introduction (A1): once a session, within IntroArrivalStuds of the own ArrivalPoint. The host's HostFairGames plays at the gate, and the chip gets the spotlight.
  - HostFeatured at the podium, on the featured game's first day.
  - The compact card for RibbonsPage, which also moves the page's rows to their Card* or Rest* layout.
  - Public: introduced, spotlightUntil, holes, showing, openPanel, closePanel, renderCompact, notePunch, notePrize, onSecond, init.
  - At init it registers itself with GoalPicker.setCardSource and RibbonsPage.setCompactCard.
  - Hooks: CardGui.Punch PunchKind, CardGui.Panel CardOpen.
  - It never requires Hud. The purse and the bag are found in HudGui, as Satchel's gift finds them; the handoff wrote Hud.purseIcon() and Hud.bagButton(), and the targets are the same.
- StarterPlayer.StarterPlayerScripts.Client.FairPlay (ModuleScript, 1,750 lines; 59,091 B, djb2 1004079571; mirror src-mirror/StarterPlayer/StarterPlayerScripts/Client/FairPlay.luau) — game mode and the fair's shared round controller (A3).
  - The ActionBubble provider for mode Game (rank OfferRank.Game). The offer is the nearest registered, enabled GameStart within Ui.PromptDistanceStuds, while the fair is open and not paused and no mode runs. Round games are offered only once the three remotes exist.
  - The three literal FireServer sites, at lines 379, 387 and 395.
  - The mode: moment "FairRound", Hud.stepAside, controls off, CAS Space/click/ButtonA to stroke and Backspace/ButtonB to leave, GameStart, the camera's ease to the GameCamera, and the panel PanelInSeconds later.
  - The big button: "Ready" dimmed while gathering, 3-2-1, "Paddle!" then "Paddle". Its ring closes and turns green inside the good window, and a splash shows its colour.
  - The pin and the release: each frame while pose() gives a CFrame, then onto exit() plus the hip height.
  - The result card: row 34 plus ResultAfterSeconds. The mark counts up, then the best or "Best today", "{place} of {boats}", the pennant with its stars, the punch line, Again and Done.
  - A DNF after × is ignored. A respawn ends the mode at once, and so does the fair closing.
  - The Studio-only Workspace.ClientFx.Games.FairTest transport: tap, leave, again, done, start.
  - No kite look, no cheer.
  - Public: register, setPhase, setLine, showResult, finish, round, phase, gui, panel, layout, noteResult, notePennant, notePunch, onRender, onSecond, init.
  - Hooks: GameGui GameId and RoundPhase, GameGui.Result ResultKind.

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.Config.Balance (ModuleScript, 940 -> 995 lines; 44,242 B djb2 2162777114 -> 47,581 B djb2 1023199401) [10 hunks]:
  - The header names step 3a's rows. The Audio comment now says that only CountryMoo has no take.
  - Audio.DucklingPeep { id 1845012569, volume 0.15, speed 1.45, regionEnd 0.8, looped false } and Audio.DuckJoin { id 1845012569, volume 0.3, speed 1.3, regionEnd 0.8, looped false }. Both are commented UNHEARD: CountryQuack's verified take pitched up, kept or dropped by your ear check.
  - FairCard: SecondHoleSeconds 0.12, FullHoldSeconds 1.2, IntroArrivalStuds 40, PunchSyncSeconds 0.5.
  - Fair: StartWaitSeconds 2, PanelInSeconds 0.35, ResultAfterSeconds 3, ResultGraceSeconds 2, ResultTimeoutSeconds 10, ResultTickSeconds 0.1, StarGapSeconds 0.12, BellAfterFlapSeconds 0.15, PressScale 0.9, PressSeconds 0.06, GoWordsSeconds 1, SplashFlashSeconds 0.25. Fair.LiveEnabled stays false.
  - Regatta.RushedShare 0.6 -> 0.45, with the comment for GM decision 83, "rhythm beats speed" (0.45 x 1.28 / 0.45 = 1.28 studs/s against 1.347 for good strokes 0.95 s apart).
  - Guess.SizeJitterShare 0.02, commented "+-2 % on its shown scale (the Game Master's ruling on 229b #1)". The table comment says the mystery pumpkin's shown scale is jittered so its size never gives the weight back.
  - Each table's comment names its new rows.
- ReplicatedStorage.Shared.Config.Content (ModuleScript, 3,201 -> 3,228 lines; 117,345 B djb2 2746240317 -> 119,166 B djb2 1868097763) [2 hunks]:
  - The header names the rows.
  - 18 Copy rows:
    - RaceGoalPunch "Finish for a punch"
    - RaceGoalPennant "Pennant: under {time}"
    - BigReady "Ready"
    - BigPaddle "Paddle"
    - ResultPlace "{place} of {boats}"
    - ResultPunchCount "Punched! {n} of {total}"
    - PunchTitle "Punch! {n} of {total}"
    - PunchFull "Full card!"
    - FairCardTilePunched "Punched · {mark}"
    - FairCardTileWaiting "Revealed at the weigh-off"
    - FairCardPrizePlus "+{prize}"
    - LinePunchedPlain "Punched today"
    - RibbonsCardOpen "Open card"
    - for 3b: GuessHowTo "One guess a day · weighed at the next weigh-off", DuckCount "{n} of {total}", DockIdle "Race any time", DockRacing "Race on!", StakeLbs "{lbs} lbs"
  - Content's uniqueness asserts still hold: the module loads, and test C passed.
- StarterPlayer.StarterPlayerScripts.Client.ActionBubble (ModuleScript, 1,526 -> 1,601 lines; 58,181 B djb2 3243313750 -> 62,286 B djb2 434607166) [17 hunks]:
  - The header.
  - export type OfferView { label, status, picture, gameId, glow, glyph }. Offer.view is OfferView?, and Offer gains clearStuds.
  - Provider.activate(offer, button).
  - MODE Game and Prop. MODE_BUTTONS Game { GameButton } and Prop { PropButton }; only these two (no LookButton or CheerButton, which come with 5.1).
  - WIDTH 228 and 58; LABEL_COPY ButtonPlay and ButtonPat.
  - bestOffer ranks by Bubble.OfferRank (a mode with no row ranks last), then by the nearer.
  - activateOffer(button).
  - renderOfferButton draws Label, StatusLabel, Portrait (setPicture), Glow, and only the Glyphs child the view names.
  - render sets the GameId hook.
  - bindButtons passes the pressed button's name, and Say hello passes its own.
  - place(target, clearStuds) keeps the bubble's near edge past the projected half-width (#95). Slots, the Prize bed and the stall pass 0.
  - init sets the GameId hook to "".
  - A prompt's E passes the mode's first button.
- StarterPlayer.StarterPlayerScripts.Client.ClientState (ModuleScript, 1,129 -> 1,304 lines; 42,569 B djb2 892149810 -> 50,329 B djb2 3788291056) [9 hunks]:
  - The header.
  - Guis gains GameGui: ScreenGui? and CardGui: ScreenGui?.
  - Types FairShared, Card, FairRound, GuessState { day, revealAt }, DuckState and FairLines.
  - SECTION_ORDER gains Fair and FairShared.
  - 12 player rows: CardDay, CardHoles, CardPunched, CardPrizeDay, CardIntroDay, FairRound, FairRoundId, GuessDay, GuessRevealAt, DucksFound, DucksHome, DuckFullDays. The prefixes Pennant_ and Best_ go to Fair.
  - 9 shared rows: FairDay, FairFeatured, FairPrize, FairPaused, FairOpen, DuckDay, GuessCrop, GuessOpen, GuessDayShown. The prefix DuckSpot goes to FairShared.
  - The getters fairOpen, fairShared, card, round, pennant, best, guess, ducks, fairNow and fairLines.
  - Every fair attribute reads absent as closed: false, 0, "" or no round.
  - No Fair_* row in Remotes or RemoteSet. No GuessLbs, GuessTrueLbs or GuessBand anywhere.
- StarterPlayer.StarterPlayerScripts.Client.FolkTalk (ModuleScript, 1,206 -> 1,214 lines; 46,526 B djb2 2779888715 -> 46,938 B djb2 1745620933) [3 hunks]:
  - The header.
  - FolkRules.lineContext(seasonNow, gather, ClientState.fairLines()): the "fair" and "game:<id>" lines play only while the fair is open and not paused, and only for an enabled game.
  - activate(_taken: Offer, _button: string).
- StarterPlayer.StarterPlayerScripts.Client.GoalPicker (ModuleScript, 696 -> 803 lines; 25,966 B djb2 216614226 -> 30,578 B djb2 4210061125) [13 hunks]:
  - The header.
  - Goal kind "FairCard" and Goal.holes.
  - export type CardSource { introduced, spotlightUntil, openPanel, holes, showing }.
  - TIE_ORDER: Ribbon, Prize, Plot, FairCard, Index.
  - FAIR_BAR #a3322a.
  - cardGoal() among the candidates: "Fair Card · n of 3", standing GoalBase + GoalPerHole x holes, or 1 during the spotlight and once full.
  - The full card's done line waits until no moment runs, keeping the shown goal. A rise in the holes is reason "punch".
  - A tap opens the card panel.
  - setCardSource, refresh, noteFairCardFull.
  - It re-picks on sections Fair and FairShared.
  - It requires no Drop 5 module.
- StarterPlayer.StarterPlayerScripts.Client.Hud (ModuleScript, 1,458 -> 1,472 lines; 52,928 B djb2 270975396 -> 53,704 B djb2 3035400074) [3 hunks]:
  - The header.
  - The chip draws a bar for kind "FairCard".
  - Reason "punch" draws as an update and is a beat that wins the row for Motion.CountMinSeconds.
- StarterPlayer.StarterPlayerScripts.Client.RibbonsPage (ModuleScript, 201 -> 220 lines; 7,426 B djb2 3445521295 -> 8,369 B djb2 2658624434) [4 hunks]:
  - The header.
  - The _compact renderer, called by render.
  - setCompactCard(render).
  - It re-renders on sections Fair and FairShared.
  - It requires nothing of the card.
- StarterPlayer.StarterPlayerScripts.Client.Notify (ModuleScript, 348 -> 401 lines; 12,190 B djb2 873195423 -> 15,080 B djb2 2965111770) [8 hunks]:
  - The header.
  - It requires FairCard and FairPlay.
  - Row routing:
    - 31 -> FairCard.notePunch and FairPlay.notePunch
    - 32 -> FairCard.notePrize
    - 33 -> FairPlay.notePennant
    - 34 -> FairPlay.noteResult
    - 35-37 -> the handlers registered with Notify.register (signature under SHELL API). Each runs in a pcall; a failure is warned once per row and stops no other handler.
- StarterPlayer.StarterPlayerScripts.Client.Sfx (ModuleScript, 244 -> 255 lines; 7,571 B djb2 3766431486 -> 8,047 B djb2 2055059744) [2 hunks]:
  - The header.
  - GROUP_OF: PunchClack, PennantFlap, PennantBell, GameStart and DuckJoin are "Ui"; PaddleSplash and DucklingPeep are "World".
- StarterPlayer.StarterPlayerScripts.FairClient (LocalScript, 405 -> 509 lines; 15,789 B djb2 3260247166 -> 19,777 B djb2 330814829) [10 hunks]:
  - The header.
  - SHARED_NAMES gains FairRules; CLIENT_FX_FOLDERS gains Games.
  - optionalGui waits at most Ui.OptionalGuiWaitSeconds (10) for GameGui and CardGui. A missing one warns and its module stays off.
  - It requires FairCard and FairPlay.
  - optionalModule finds PropLife, Regatta, GuessStand and Ducklings with FindFirstChild and requires them in a pcall.
  - After FolkTalk it starts:
    - PropLife;
    - FairCard (with CardGui);
    - FairPlay (with GameGui and Workspace.ClientFx.Games);
    - Regatta and GuessStand, only when FairPlay started;
    - then Ducklings.
  - ButtonFeel gets the found GUIs.
  - steps() skips a module with no such step.
  - The render steps run before Hud: PropLife, Regatta, GuessStand, Ducklings, then FairPlay. The second steps run before Notify: FairCard, FairPlay, Regatta, GuessStand, Ducklings, PropLife.
  - No Fair_* in REMOTE_NAMES.
- Line counts are Source-split counts (string.split on "\n"), as in reports 224, 226 and 229a. All 13 files start with `--!strict`, end with a newline and hold no CR.

REMOTES:
- Fair_Start (RemoteEvent, client->server, payload: gameIndex, a whole 1..#Content.FairGames: the registered game's index, 3 for the regatta; option 0, START_OPTION) fired by StarterPlayer.StarterPlayerScripts.Client.FairPlay:379 `remotes.Fair_Start:FireServer(gameIndex, START_OPTION)`, handled by ServerScriptService.Services.FairRoundService (onStart; Main makes the RemoteEvent, as of step 2c, report 229c).
  - It fires on a GameButton tap, on E on the mark's StartPrompt, on Again, or on FairTest "start".
- Fair_Input (RemoteEvent, client->server, payload: kind 1 = Content.FairInputIndex.Stroke, value 0, STROKE_KIND and STROKE_VALUE) fired by FairPlay:387 `remotes.Fair_Input:FireServer(STROKE_KIND, STROKE_VALUE)`, handled by FairRoundService (onInput).
  - It fires on a press while Playing, never faster than RemoteCooldowns.Fair_Input (0.08 s), the server's own gap.
- Fair_Leave (RemoteEvent, client->server, payload: none) fired by FairPlay:395 `remotes.Fair_Leave:FireServer()`, handled by FairRoundService (onLeave).
  - It fires on Leave, Backspace or ButtonB during the server's round, on a respawn mid-round, and on a round taken while another moment runs.
- Ui_Notify (RemoteEvent, server->client, payload: (row, a, b, c, d), numbers only) fired by FairCardService (rows 31-34), GuessService (35) and DucklingService (36-37), handled by StarterPlayer.StarterPlayerScripts.Client.Notify (routing above).
- Fair_Guess (RemoteEvent, client->server, payload: notch) fired by: step 3b's GuessStand (not written yet; R1 until then, ISSUES #1), handled by ServerScriptService.Services.GuessService:643.
- No Fair_* row in ClientState.Remotes or RemoteSet, and none in FairClient's REMOTE_NAMES: confirmed by tests D and L and by reading both texts.
  - FairPlay finds the three remotes with FindFirstChild and never waits (fairRemotes, FairPlay:358-371). While any is missing, no Round game is offered and nothing is sent.
  - Your message (b) puts those ClientState rows in step 2c, with Main's REQUIRED_REMOTES. Your message (c) says 2c touches no ClientState, and 229c lists no client file. So the rows are not in any step yet. FairPlay needs none of them. They are safe to add only in a build that ships Main's four remotes, which Studio now has.

INTERFACE CONTRACT:
- Attributes read. Each is server-owned and absent while the fair is closed; absent reads as closed (false, 0, "" or no round).
  - ReplicatedStorage (section FairShared):
    - FairOpen (bool), FairDay, FairFeatured, FairPrize (numbers) and FairPaused (bool), set by FairCardService;
    - DuckDay and DuckSpot1..5, set by DucklingService;
    - GuessCrop, GuessOpen and GuessDayShown, set by GuessService.
    - Read by ClientState for FairCard, FairPlay, GoalPicker (through the card source), RibbonsPage and FolkTalk (fairLines).
  - Player (section Fair):
    - CardDay, CardHoles, CardPunched (a mask), CardPrizeDay, CardIntroDay, Pennant_<id> and Best_<id>, set by FairCardService;
    - FairRound (string) and FairRoundId, set by FairRoundService;
    - GuessDay and GuessRevealAt, set by GuessService;
    - DucksFound, DucksHome (masks) and DuckFullDays, set by DucklingService.
  - Never read: GuessLbs, GuessTrueLbs, GuessBand. The guesser knows what it sent, and the rest comes in row 35 alone.
  - MillPond's RaceState, RaceId, GatherEndsAt, RaceStartsAt and Lane<k>* are not in ClientState. 3b's Regatta reads them.
- Test hooks, each with one writer:
  - FairPlay: GameGui GameId and RoundPhase, and GameGui.Result ResultKind (Finish, DNF, Guessed).
  - FairCard: CardGui.Punch PunchKind (Punch, Full, "") and CardGui.Panel CardOpen.
  - ActionBubble: ActionGui.Bubble GameId.
  - GoalPicker: GoalChip GoalKind, which can now be "FairCard".
- Config keys added:
  - Balance.FairCard.SecondHoleSeconds = 0.12, FullHoldSeconds = 1.2, IntroArrivalStuds = 40, PunchSyncSeconds = 0.5
  - Balance.Fair.StartWaitSeconds = 2, PanelInSeconds = 0.35, ResultAfterSeconds = 3, ResultGraceSeconds = 2, ResultTimeoutSeconds = 10, ResultTickSeconds = 0.1, StarGapSeconds = 0.12, BellAfterFlapSeconds = 0.15, PressScale = 0.9, PressSeconds = 0.06, GoWordsSeconds = 1, SplashFlashSeconds = 0.25
  - Balance.Regatta.RushedShare = 0.45 (was 0.6)
  - Balance.Guess.SizeJitterShare = 0.02
  - Balance.Audio.DucklingPeep and DuckJoin, as above
  - The 18 Content Copy rows, as above
- Config keys read (existing; a static scan of all 13 texts found 230 Balance reads and every one resolves; 81 Copy keys, all present):
  - Bubble.OfferRank = { Game 1, Prop 3, Talk 4 }
  - Ui.OptionalGuiWaitSeconds = 10, Ui.PromptDistanceStuds = 12
  - RemoteCooldowns.Fair_Input = 0.08
  - Regatta's ring rows
  - FairCard.Holes = 3, GoalBase = 0.40, GoalPerHole = 0.15, PunchHoldSeconds = 0.9, IntroMinPumpkinsSold = 3
  - Motion.EaseCamSeconds = 0.6
  - WeighIn.ShowWaitSeconds (the moment lock)
  - Goals.DoneShowSeconds
- Authority: the server owns everything.
  - It decides every start: whether Fair_Start is accepted, within the game's reachStuds.
  - It stamps every stroke's time and judges it.
  - It decides every result, place, pennant, best, punch, prize, coin and seed.
  - The client sends intent and indexes only.
  - The ring's colour (FairRules.strokeQuality) and the count-up are display.
  - FairCard and FairPlay change no saved value and grant nothing.
- The require graph, with no cycle:
  - Notify requires FairCard and FairPlay.
  - FairCard requires ClientState, FairLife, Fx, GoalPicker, RibbonsPage, Sfx and Trail, and never Hud.
  - FairPlay requires ActionBubble, ClientState, Fx, Hud and Sfx (and the PlayerModule's controls, in a pcall).
  - GoalPicker and RibbonsPage require neither new module: the new modules register themselves.

SHELL API (for 3b):
- **FairPlay.register(gameId: string, handlers: Handlers)**: once, from the game module's init. FairClient starts FairPlay before Regatta and GuessStand, and starts those two only when FairPlay runs. It asserts three things: a Content.FairGames row exists, the game is not registered twice, and kind is "Round" or "Local". A game that is not enabled is never offered. Every handler is optional, runs in a pcall (its first error is warned once) and must not yield.
  ```lua
  export type Round = { gameId: string, gameIndex: number, roundId: number, kind: string } -- roundId: FairRoundId, 0 for Local
  export type Words = { ready: string?, go: string?, play: string? } -- Copy keys; defaults BigReady, RaceGo, BigPaddle
  export type Handlers = {
  	kind: string, -- "Round" (the server's round) or "Local" (no server round: FairPlay.finish ends it)
  	button: string?, -- the GameButton's word, a Copy key (ButtonRace, ButtonGuess); else ButtonPlay
  	words: Words?, -- the big button's words
  	layout: string?, -- its GameGui.Panel subframe (default: the id capitalised, "Regatta", "Guess")
  	offerable: (() -> boolean)?, -- false: no offer now (default true)
  	canStart: (() -> boolean)?, -- false: a tap wiggles the button and nothing is sent (default true)
  	line: (() -> string?)?, -- the bubble's line now; nil: FairPlay's (today's punch or best)
  	begin: ((round: Round) -> ())?, -- the round began (the mode shows, or Again's next round)
  	finish: ((round: Round) -> ())?, -- the mode ends (Done, Leave, the timeout, a respawn, closing)
  	stroke: ((kind: string, dt: number?) -> ())?, -- a sent Stroke: its kind (strokeQuality) and gap
  	pose: (() -> CFrame?)?, -- the HumanoidRootPart's pinned CFrame now; nil releases the pin
  	exit: (() -> CFrame?)?, -- the floor point a released character stands on (nil: where it is)
  	camera: (() -> CFrame?)?, -- the camera now; nil: the GameStart mark's GameCamera
  	boats: (() -> number)?, -- the result card's "{place} of {boats}"; nil shows the place alone
  	result: ((mark: number, newBest: boolean, place: number) -> ())?, -- row 34 for its round
  }
  export type ResultSpec = { kind: string, mark: string, best: string?, again: boolean? }
  ```
  - The Regatta's pose() must return nil once RaceState leaves Done (your step-2b note 5). That nil releases the pin onto exit().
  - FairPlay already gets rows 31, 33 and 34 from Notify; the game module receives row 34 as `result`.
- **The other FairPlay functions:**
  - `FairPlay.setPhase(phase: string, goAt: number?)`: "Gathering", "Countdown" and "Playing", with goAt as GO's server time (workspace:GetServerTimeNow scale); "Result"; "" between. It sets the RoundPhase hook.
  - `FairPlay.setLine(text: string)` writes Panel.Line, for example RaceGoalPunch and RaceGoalPennant.
  - `FairPlay.showResult(spec: ResultSpec)` shows a Local game's card at once; a second call rewrites its words.
  - `FairPlay.finish()` lets a Local game end its mode.
  - `FairPlay.round(): Round?`, `FairPlay.phase(): string`, `FairPlay.gui(): ScreenGui?`, `FairPlay.panel(): Frame?`, `FairPlay.layout(gameId: string): Frame?` (Panel.Regatta, Panel.Guess).
- **Notify, for rows 35-37** (StarterPlayer.StarterPlayerScripts.Client.Notify):
  ```lua
  export type RowHandler = (a: number?, b: number?, c: number?, d: number?) -> ()
  function Notify.register(messageId: string, handler: RowHandler)
  ```
  - Only GuessReveal (35), DuckFound (36) and DucksHome (37) are accepted; any other id fails the caller's init by name. Call it from init.
  - Handlers run as the row arrives, with no moment lock, so wait for ClientState.busy() yourself.
  - Row 37 with b = 1 can arrive twice, so be idempotent.
  - Row 35 carries the true weight and band (GuessService's layout, 229b). Nothing else does.
- **FairClient slots:** a ModuleScript named PropLife, Regatta, GuessStand or Ducklings in StarterPlayer.StarterPlayerScripts.Client is found without a wait and required in a pcall (a failure warns and leaves it off).
  - Its contract: `init(games: Folder)`, where games is Workspace.ClientFx.Games (client-local); optional `onRender(dt: number)`; optional `onSecond(dt: number)`.
  - Each init and step runs in a pcall; a failing step is reported once and runs again next time.
  - Start order: PropLife, FairCard, FairPlay, Regatta, GuessStand, Ducklings.
  - Render order: PropLife, Regatta, GuessStand, Ducklings, FairPlay, then Hud.
  - Second order: FairCard, FairPlay, Regatta, GuessStand, Ducklings, PropLife, then Notify.
- **ClientState getters** (sections Fair and FairShared):
  - `fairOpen(): boolean`
  - `fairShared(): FairShared { open, day, featured, prize, paused }`
  - `card(): Card { day, holes, punched, prizeDay, introDay, published }`
  - `round(): FairRound { gameId, roundId }`
  - `pennant(gameId: string): number`
  - `best(gameId: string): number?` (a 0 best is a best)
  - `guess(): GuessState { day, revealAt }`
  - `ducks(): DuckState { day, spots, found, home, fullDays }`
  - `fairNow(): number`
  - `fairLines(): FairLines`
- **ActionBubble, for PropLife:** mode "Prop", button PropButton, OfferRank.Prop 3. The view is { label, glyph = "Pat" | "Splash" | "Sit" }, the offer carries clearStuds (#95), and activate is (offer, button).
- **Copy keys waiting for 3b:** GuessHowTo, DuckCount, DockIdle, DockRacing, StakeLbs, RaceGoalPunch, RaceGoalPennant (plus the existing ButtonRace, ButtonGuess and RaceGo).
- **Sounds for 3b:** PaddleSplash and DucklingPeep (World, playAt), DuckJoin (Ui). GameStart is FairPlay's.
- **Studio test transport:** Workspace.ClientFx.Games.FairTest:Fire("tap" | "leave" | "again" | "done" | "start"), from the Client datamodel.

INSTANCES CREATED:
- None in the DataModel besides the two ModuleScripts above.
- At runtime, on each client: Workspace.ClientFx.Games (Folder, FairClient's CLIENT_FX_FOLDERS). In Studio only: Workspace.ClientFx.Games.FairTest (BindableEvent, FairPlay's test transport).

ASSETS USED:
- rbxassetid://1845012569 — CountryQuack (Quack Duck, APM Music), already in content/assets.json's verified list. It is reused pitched up for Balance.Audio.DucklingPeep (speed 1.45, Sfx group World) and DuckJoin (speed 1.3, group Ui). UNHEARD: your ear check keeps or drops each row; a dropped row's moment plays silent, never an id 0.

SCHEMA MODULE: src-mirror/ServerScriptService/Services/PlayerSchema.luau (relative to T-Interactive/games/giant-pumpkin/; unchanged, SCHEMA_VERSION 4; this step saves nothing)

FIXES APPLIED:
- N/A (a build step). Your three course corrections are built in. The sandbox's four harness corrections are under HOW THE WRITES WERE MADE.

HOW THE WRITES WERE MADE:
- **The base:** the 11 scripts' live Sources equalled HEAD's mirror byte for byte (879ec5c's src-mirror; the same at c5001d4). The install asserted each base hash before building.
- **Local build** (scratch s231a/):
  - The two modules were written against the mirror's APIs and the 81 hunks applied to the mirror files: exact, unique, in order. The backward replay equals the base.
  - StyLua 2.5.2 --check with the game's stylua.toml: clean.
  - Selene 0.29.0 with the game's selene.toml: 0 errors, 0 warnings, 0 parse errors. Both tomls equal gamemaster/'s.
- **Staging:** stage-1 to stage-12 put FairCard (2 parts), FairPlay (3 parts), the 81 hunks (3 chunks) and the test harness (4 parts) into _G.__d5s3a. Each was checked on arrival by bytes and djb2, and each module whole by bytes, djb2 and a compile.
- **Pre-write suite**, first run: `231 pass, 4 FAIL`. All four were the harness's own errors; the module texts did not change:
  - three compares of float32 properties against doubles: the big button's BIG_DIM 0.3, a tile's PENNANT_DIM 0.7 and AREA_DIM 0.65, read back as 0.30000001, 0.69999999 and 0.64999998;
  - one start tried 1.0 s after a mode's end, inside its camera ease (0.6 s) and the moment lock (0.5 s).
  - Fix: the compares take 1e-6, and the start waits 1.2 s with one added check that the lock is free. The staged harness was patched in place by a hash-checked chunk.
  - Second run: `RESULT staged 236 pass, 0 FAIL`.
- **The install** was one chunk:
  - checks first: the place assert, IsEdit, FairCard and FairPlay absent, no script open in an editor, all 11 at their base hashes;
  - then it built, compiled and hash-checked all 13 texts;
  - then the writes, with no yield: the 11 Sources, and the two ModuleScripts (Instance.new, Name, Source, Parent);
  - then it read every one back;
  - on any failure it would have restored the 11 and destroyed the two.
  - It returned `INSTALL d5s3a: PASS, written in one chunk with no yield`.
- **Post-write suite:** `RESULT written 236 pass, 0 FAIL` (the live Sources).
- **The sandbox** runs at Tue 27 Oct 12:00 UTC (FairDay 20753) and puts no Instance in the DataModel.
  - Each module loads with loadstring and setfenv, with a private require: the staged or written texts, and the live shared modules.
  - Fakes: Players.LocalPlayer, ReplicatedStorage with attributes and Remotes, CollectionService, UserInputService, ContextActionService, ProximityPromptService and RunService (IsStudio).
  - Its own clock and a cooperative task scheduler.
  - Unparented clones of the real StarterGui GUIs.
  - The 236 checks, by section:
  - **A, texts:** --!strict, compiles and the expected hash for all 13.
  - **B and C, config:** every new Balance row and value, LiveEnabled false, frozen; Content loads (its asserts hold), the 18 Copy rows exact, Messages 37, FairInputIndex.Stroke 1.
  - **D, ClientState:**
    - no Fair_* in Remotes;
    - fairOpen absent -> false;
    - card() unpublished, today's, and an older day's reading 0;
    - round();
    - fairLines open, paused and closed;
    - ducks() and guess(): day and reveal only, no lbs;
    - best() and pennant(), where a 0 best is a best;
    - the sections flush once;
    - the text never names Attr.GuessLbs, GuessTrueLbs or Attr.GuessBand.
  - **E, FairPlay (the regatta and the guess):**
    - Offers: none while closed, unregistered, without the remotes, out of reach or paused. The view reads "Race", "Today: a punch", glow on, picture Items.Game_regatta, and the GameId set; after a punch it reads "Punched today · best 41.2 s". A canStart false sends nothing.
    - Start and mode: `Fair_Start(3, 0)`. The mode begins on FairRound with a new FairRoundId: busy, stepAside, the hooks, GameStart, the inputs bound, the camera scripted, the pieces in, the regatta layout, the camera at the GameCamera.
    - The big button and strokes: "Ready" dimmed, the countdown's 3 then 2 with WeighTick. No stroke before GO. "Paddle!" then "Paddle". `Fair_Input(1, 0)`, throttled under the server's gap. The ring closing, then green; good strokes and a splash colour. A FairTest tap.
    - Pin and release: the pin, then the release onto exit() plus the hip height.
    - The first result: row 34 sets Result and the big button leaves. The card shows "1st of 6", counts to "38.0 s" and says "Personal best!". Pennant tier 2: two stars at 0.36, the teal flag, PennantFlap then PennantBell. "Punched! 2 of 3" with PunchClack. Again and Done shown.
    - Done: stepBack, finish, the hook cleared, the camera Custom, inputs unbound, no Fair_Leave, the lock released.
    - Leave: `Fair_Leave()` with no argument, and the left round's DNF ignored.
    - Closing ends the mode mid-round.
    - A second result reads "Best today: 38.0 s" and "3rd of 6".
    - Again: it waits for the server's round end and for canStart, then sends Fair_Start, and the next round begins inside the mode.
    - A respawn sends Fair_Leave and ends at once.
    - A server-ended round with no row waits the grace, then ends.
    - A start not taken brings the offer back.
    - The guess: a Local offer, a local mode with no Fair_Start, the guess layout with no big button and no stroke binding, its result card and its rewrite, and a leave with no Fair_Leave.
    - No warnings.
  - **F, FairCard:**
    - Closed: hidden. The card source and the compact renderer are registered.
    - The introduction: HostFairGames at hostMark, once, with the spotlight 60 s.
    - The first punch: the moment, the slide, the hole pops with Items.Game_regatta, "Your Fair Card! 2 of 3", the featured second pop (PunchClack x2), the punch's end and the lock freed.
    - A punch during another moment waits for it.
    - The third hole is the guess's.
    - The full card: "Full card!", "+3 Lumina seeds", the glow, Sparkle, GoalDone and Claim, then noteFairCardFull("3 Lumina seeds").
    - The panel: ticks, the ×2 badge, the tile lines "Punched · 38.0 s", "Revealed at the weigh-off" and "2 of 5 found", the pennants, the duck areas, "Full card: 2,500 coins", "Tomorrow: 2 Lumina seeds" and "Full! New card in 12 h". Show me's label. Another panel closes the card.
    - The compact card: Card* layout, "Full card!".
    - HostFeatured: not on another day, once on the turn's first day, once a visit.
    - Closing: hidden, the rows at Rest*, and the panel refuses.
    - No warnings.
  - **G, GoalPicker:**
    - The card goal in the spotlight: "Fair Card · 1 of 3", the bar #a3322a, reason new.
    - Reason "punch" at 2 of 3.
    - A tap opens the panel.
    - The full line waits for the moment, then shows "Full card! +3 Lumina seeds" as done.
    - Then it re-picks without the card.
  - **H, Notify:** rows 31-34 routed in order with their arguments. Register delivers row 35. A failing DucksHome handler stops no other and is warned once. Register refuses FairPunch and unknown ids. Row 36 with no handler is quiet. An out-of-range row is ignored.
  - **I, ActionBubble:**
    - init with only GameButton and PropButton.
    - Game (rank 1) beats a nearer Talk.
    - The GameButton's Label, StatusLabel, Portrait and Glow, and the GameId hook. The offer's prompt is on.
    - E passes "GameButton".
    - Prop beats Talk, and the glyph rule holds (only Splash).
    - The GameId clears. Talk alone keeps Say hello.
    - Within a rank, the nearer wins.
    - No Look or Cheer rows.
  - **J, RibbonsPage:** the compact card is drawn on set, and on sections Fair and FairShared.
  - **K, Sfx:** the Ui and World groups, and the peep's take at speed 1.45.
  - **L, text:** the three literal sites; FolkTalk's third argument and activate signature; Hud's bar kinds; FairClient waits for no Fair_ remote and its GUI waits are bounded; ClientState has no Fair_ remote; no wait(, spawn(, loadstring or TODO in the new modules.
  - **M, the shipped layout:** the Ribbons page's Rest* attributes equal today's positions and sizes, the titles show and the card is hidden.
  - **N, Hud and FolkTalk:** the chip's FairCard bar and its punch update with no GoalDone; FolkTalk loads.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
  - The install's read-back, then a read-only verify: every row "as built", line 1 `--!strict`, and the last lines as expected.
  - script_read, the last 20 lines of each:
    - FairPlay 1730-1750 ends `return FairPlay`
    - FairCard 1022-1042 ends `RibbonsPage.setCompactCard(FairCard.renderCompact)` / `end` / `return FairCard`
    - FairClient 489-509 ends the Heartbeat dispatcher `end)`
    - ClientState 1284-1304 ends `return ClientState`
    - ActionBubble 1581-1601 ends `return ActionBubble`
    - Notify 381-401 ends `return Notify`
    - GoalPicker 783-803 (796 reads `for _, section in { Section.Season, Section.Prize, Section.Fair, Section.FairShared } do`) ends `return GoalPicker`
    - Balance 975-995 ends `return deepFreeze(Balance)`
    - Content 3208-3228 ends `FairInputs = FairInputs,` / `FairInputIndex = FairInputIndex,` / `})`
    - FolkTalk 1194-1214 ends `return FolkTalk`
    - Hud 1452-1472 ends `return Hud`
    - RibbonsPage 200-220 (213-215 the Fair and FairShared loop) ends `return RibbonsPage`
    - Sfx 235-255 ends `return Sfx`
- [x] pcall(require, clone) of each changed or new ModuleScript in Edit. Every clone loads and returns its full API:
  - Balance (RushedShare 0.45, SizeJitterShare 0.02, DuckJoin speed 1.3)
  - Content (Messages 37, Stroke 1, PunchFull "Full card!")
  - ActionBubble [addProvider clearHelloFrom focusedOffer helloRect init noteAnswered onRender onSecond]
  - ClientState (its 100-function API, including card, ducks, fairLines, fairNow, fairOpen, fairShared, guess, pennant, best and round)
  - FolkTalk [footprints init onRender onSecond]
  - GoalPicker [current init noteFairCardFull noteRowComplete onChanged onSecond refresh setCardSource tap]
  - Hud (its 17 functions)
  - RibbonsPage [init render setCompactCard]
  - Notify [init onSecond register]
  - Sfx [init loop play playAt startAmbience stop]
  - FairCard [closePanel holes init introduced notePrize notePunch onSecond openPanel renderCompact showing spotlightUntil]
  - FairPlay [finish gui init layout notePennant notePunch noteResult onRender onSecond panel phase register round setLine setPhase showResult]
  - Each clone sits beside stub siblings, and its `require(ReplicatedStorage.Shared.` calls point at a fresh clone of Shared (out\verify-fresh.luau): the Edit VM's require cache serves an old Content (ISSUES #6).
- [x] Remote cross-reference (R1): FairPlay's three literal sites are the callers of FairRoundService's three handlers, with the same payloads (an index and 0; the Stroke index and 0; nothing). The scratch mirror-gate's remote-audit reports handlers 13 and callers 13, with the one R1 for Fair_Guess (3b).
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 1. script_grep `ProcessReceipt%s*=[^=]` finds only ServerScriptService.Services.MonetizationService:385, untouched. PromptProductPurchaseFinished is in no script. This step prompts nothing.
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3). This step adds no server handler. The client sends only `Fair_Start(gameIndex, 0)`, `Fair_Input(1, 0)` and `Fair_Leave()`. No argument names a reward, an amount or an outcome, and strokes are throttled at the server's own gap.
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = 4. No DataStore call in this step, and the scratch gate's exploit-lint is 0.
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2).
  - All 230 Balance reads in the 13 texts resolve against the written Balance. All 81 ClientState.copy keys exist in Content.Copy. All 12 sounds played exist in Balance.Audio.
  - The two GROUP_OF rows with no Audio row, CountryMoo and CountryPutter, predate this step by design (no licensed take).
  - The new modules' named locals are handoff visuals and protocol facts, each commented. The one exception is FairCard:98 `CRUMB_BITS = 6`, the Crumbs template's Bit1..Bit6 (handoff 3.2), which has no comment.
  - script_grep `loadstring`: no match in any script.
- [x] Instances proved with search_game_tree / inspect_instance
  - Census after the write: 63 scripts, djb2 sum 135,498,830,386 (exact, see Outcome). Client.FairCard and Client.FairPlay are ModuleScripts.
  - GameGui and CardGui are Enabled false with ResetOnSpawn false, so FairPlay's and FairCard's references survive a respawn.
  - No Dev*, Fair*, Guess* or Duck* attribute on ReplicatedStorage, ServerStorage or Workspace.
  - At my verify: no Fair_* RemoteEvent, no Verify231a, no FairTest instance, no AgentHelpers.
  - _G.__d5s3a cleared. IsEdit true.
  - Re-check after 2c's install: 63 scripts, sum 135,017,438,503, my 13 as built, the four Fair_* RemoteEvents present.
- [x] get_console_output clean (or: 2 lines, listed under ISSUES): `Verify231a.ClientState:302: table index is nil` and `Verify231a.FairPlay:202: attempt to index nil with 'Stroke'`, from my first clone-require pass on unparented clones (ISSUES #6). Nothing else came from my chunks. The rest of the console predates this run.
- [x] script_grep `[^%.%w_:]wait%(`: no match; `[^%.%w_]spawn%(`: no match; `loadstring`: no match; `TODO`: no match; `TextBox`: only LoadingScreen's comments; `Fair_%a+:FireServer%(`: exactly FairPlay:379, 387 and 395.
- [x] Lint on the same bytes: StyLua --check clean and Selene 0/0/0 on the 13 texts. The scratch mirror-gate (63 files) has selene 0 and stylua 0. The Game Master's mirror-gate is the gate of record.
- [ ] The type check (Studio's Script Analysis, which --!strict drives)
  Not checked: the MCP cannot read Script Analysis, and loadstring compiles without types (ISSUES #7).
- [ ] Runtime behaviour in a play session
  Not run: the task allows Edit only, and Main was not wired during my run (2c wired it right after). The sandbox exercised every path above. The card can be play-tested now; the rounds need 3b (REMAINING).

ROLLBACK:
- **To the base, proved by a dry run on the final state.** Re-stage the hunks with out\stage-6-hunks.luau, stage-7-hunks.luau and stage-8-hunks.luau. Then run out\restore.luau with line 1 set to `local DRY_RUN = false`.
  - It refuses unless all 13 are this step's exact bytes.
  - It rebuilds the 11 by the reverse hunks and checks they equal the base.
  - It writes them, destroys FairCard and FairPlay, and reads back.
  - The dry run returned: `RESTORE DRY RUN, nothing written: Balance -> 44242 B djb2 2162777114 | Content -> 117345 B djb2 2746240317 | ActionBubble -> 58181 B djb2 3243313750 | ClientState -> 42569 B djb2 892149810 | FolkTalk -> 46526 B djb2 2779888715 | GoalPicker -> 25966 B djb2 216614226 | Hud -> 52928 B djb2 270975396 | RibbonsPage -> 7426 B djb2 3445521295 | Notify -> 12190 B djb2 873195423 | Sfx -> 7571 B djb2 3766431486 | FairClient -> 15789 B djb2 3260247166 | FairCard and FairPlay -> removed`.
  - Remove 3b's modules first, once they exist: they require FairPlay.
- **The other way back:** the 11 mirror files at HEAD (879ec5c's src-mirror, unchanged at c5001d4), plus deleting the two modules. Same bytes.
- **The chunk files** are in C:\Users\aiden\AppData\Local\Temp\claude\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\0f8eab21-8a65-4353-814e-054003be0777\scratchpad\s231a\. src\ holds the 13 final texts and tools\ the generators. In out\, stage-1..12 then install.luau reinstall the final texts from the base in one go; stage-10..12 carry the fixed harness.

  | File | Bytes | djb2 |
  |---|---|---|
  | out\stage-1-FairCard.luau | 20,606 | 4217389891 |
  | out\stage-2-FairCard.luau | 17,104 | 452454060 |
  | out\stage-3-FairPlay.luau | 20,615 | 1089934495 |
  | out\stage-4-FairPlay.luau | 20,606 | 2486668403 |
  | out\stage-5-FairPlay.luau | 20,055 | 2197711498 |
  | out\stage-6-hunks.luau | 21,886 | 800499154 |
  | out\stage-7-hunks.luau | 21,406 | 4194867043 |
  | out\stage-8-hunks.luau | 15,661 | 3134750979 |
  | out\stage-9-harness.luau | 20,600 | 2255114468 |
  | out\stage-10-harness.luau | 20,585 | 297853126 |
  | out\stage-11-harness.luau | 20,582 | 3220326427 |
  | out\stage-12-harness.luau | 7,162 | 2195640904 |
  | out\test-staged.luau / test-written.luau | 215 / 216 | 3869428705 / 1344959574 |
  | out\install.luau | 5,829 | 2085242453 |
  | out\verify.luau | 5,914 | 2148243087 |
  | out\verify-fresh.luau | 3,396 | 3425627954 |
  | out\restore.luau | 4,531 | 3968779484 |
  | out\clear.luau | 119 | 2381227914 |

  The test-staged and test-written runners call the staged harness (66,167 B, djb2 3677045471) synchronously. In this run the first synchronous call came back "Target is not reachable" (no handler responded), so the suite ran in a task.delay thread and was polled. It takes about 2 s.

STATE LEFT:
- Studio:
  - Edit only. 63 scripts, djb2 sum 135,498,830,386 at my verify, and 135,017,438,503 after 2c's server install; my 13 are unchanged between the two.
  - The four Fair_* RemoteEvents are 2c's.
  - No staging in _G, no Dev*/Fair* attribute, no test folder, no AgentHelpers.
  - I did not save or publish, and the MCP cannot.
  - The place is safe to publish (Outcome). Alt+P stays Aiden's.
- Repo: only this report. The next mirror should show two new files (Client/FairCard.luau, Client/FairPlay.luau) and eleven changed ones at the bytes and djb2 above, plus whatever step 2c writes on the server.

ISSUES:
#1 [HIGH]: R1 flags Fair_Guess until 3b's GuessStand ships
Location: ServerScriptService.Services.GuessService:643 (the Fair_Guess handler)
Expected: each handler has a client FireServer site in the same build.   Actual: the scratch mirror-gate has exactly this one finding, R1 (high). Fair_Start, Fair_Input and Fair_Leave are closed by FairPlay.
Impact: none for players: the fair is closed on every live server. In Studio, nobody can guess until GuessStand exists. The mirror-gate FAILS from this mirror until 3b; that is the build order, not something to suppress.
Fix: luau-scripter (3b) — GuessStand holds the literal `Remotes.Fair_Guess:FireServer(notch)` site, found without waiting as FairPlay finds its three.

#2 [MEDIUM]: Again from lanes 4-6 is always refused
Location: Workspace.Map.GlasshouseGarden.MillPond.Dock.Planks.Lane1Exit..Lane6Exit against StartPromptAnchor (93, 2.5, 72) and Content.FairGames regatta `reachStuds = 30` ("the whole dock"); FairPlay's tryAgain.
Expected: Again works from every lane.   Actual: the exits are 5.1, 15, 25, 35, 45 and 55 studs from the only regatta GameStart mark. After a race, a player released at lane 4, 5 or 6 presses Again; FairRoundService refuses the start as out of reach; and FairPlay ends the mode Fair.StartWaitSeconds (2 s) later.
Impact: half of a full race's players see the card leave and the mode end with no new race, and must walk back up to 55 studs to the dock's start. Playable but confusing.
Fix: one of:
- architect or luau-scripter: Content's regatta `reachStuds` to 60, so the whole dock is in reach. Smallest change; the server's reach then covers a 60-stud sphere around the anchor.
- world-builder: a second regatta GameStart mark mid-dock, so every exit is within 30 studs of a mark.
- luau-scripter (3b): Regatta's canStart returns false beyond reach, so FairPlay never sends the Again. FairPlay would still show the Again button; it shows it for every Round result.
Your call. I did not change the row: it is server behaviour, and reviews 230 and 230b read it as written.

#3 [LOW]: a full card plays GoalDone twice
Location: StarterPlayer.StarterPlayerScripts.Client.FairCard:580 (runFull, handoff 3.2 "GoalDone, then Claim") and StarterPlayer.StarterPlayerScripts.Client.Hud:846 (the chip's "done" beat)
Expected: one chime for one full card.   Actual: the punch card's full moment plays GoalDone. About 2 s later (FullHoldSeconds 1.2, the card's leave, then the moment lock 0.5), GoalPicker.noteFairCardFull shows the chip's done line, and Hud plays GoalDone again.
Impact: a doubled chime. Cosmetic.
Fix: experience-designer decides which keeps it; then luau-scripter makes a 1-line change: drop it from runFull, or skip it in Hud's done beat when goal.kind is "FairCard".

#4 [LOW]: the purse counts the full card's coins at commit, before their flight lands
Location: FairCard flyPrize (FairCard:541-562); FairCardService commits the prize in the same PlayerData.update as the result.
Expected: the purse counts up as the coins land, as the gift does with Hud.holdPurse.   Actual: Coins changes when the server commits, at the finish, while the result card is still up and the purse stays on screen. The flight plays seconds later.
  - FairCard cannot hold the purse: it never requires Hud (rebase 185 #4).
  - Hud.holdPurse caps a hold at PurseHoldMaxSeconds 3.5, too short for a punch that waits for Done.
  - A pennant's coins also land at commit; the handoff asks for no flight for those.
Impact: the coin count jumps early. Cosmetic.
Fix: experience-designer or architect decides whether it matters. If it does, luau-scripter: Notify, which requires Hud, holds the purse when FairCard starts the full moment, through a hook FairCard exposes, and releases on landing.

#5 [LOW]: the grower sign's StoryLabel is never written
Location: ReplicatedStorage.Assets.Ui.GrowerSign.Panel.StoryLabel (a TextLabel, Text "", Visible false); Client.GrowerBeds (no write)
Expected: 228b's state table, 217 F1, has `StoryLabel <- GrowerBeds.build (person.story)`, Visible while it has text, with the release.   Actual: no script names StoryLabel. The GrowerStory* Copy rows and each grower's `story` key are in Content. GrowerBeds was not in step 3a's list.
Impact: none visible: the label is hidden and empty. The grower signs simply lack their story line.
Fix: luau-scripter (3b or a follow-up) — GrowerBeds.build sets StoryLabel.Text from ClientState.copy(person.story), with Visible = Text ~= "", while FairOpen.

#6 [LOW]: in Edit, a clone that requires ReplicatedStorage.Shared by path gets a stale module
Location: any execute_luau check that does pcall(require, clone) on a client module (out\verify.luau's clone pass)
Expected: the clone sees the current Content.   Actual: the Edit VM caches every ModuleScript it has required, and a Source change does not refresh it. `require(ReplicatedStorage.Shared.Config.Content)` returns the pre-Drop-5 Content (30 Messages, no FairInputIndex), while a clone of the same instance returns the current one (37 Messages). So clones of ClientState and FairPlay "fail": `Verify231a.ClientState:302: table index is nil` (Attributes.CardDay) and `Verify231a.FairPlay:202: attempt to index nil with 'Stroke'`.
Impact: a false failure for the reviewer or playtester, not a build problem. With fresh clones of Shared (out\verify-fresh.luau) all 12 load. A play session builds fresh VMs.
Fix: luau-reviewer and roblox-playtester — use the fresh-Shared clone method, or read the play session's console.

#7 [LOW]: the Luau type check was not run
Location: all 13 scripts (--!strict)
Expected: Script Analysis clean.   Actual: not readable through the MCP. Selene and StyLua are clean, and every text compiles. The new code's annotations follow the modules' existing style; the sandbox and the clone requires exercised them.
Impact: a type error would show only as a Script Analysis warning (Luau does not enforce types at run time).
Fix: Game Master or roblox-playtester — a glance at Script Analysis in Studio when a human is at the machine; else accept.

#8 [LOW]: DucklingPeep and DuckJoin are unheard
Location: ReplicatedStorage.Shared.Config.Balance, Audio.DucklingPeep and Audio.DuckJoin
Expected: an ear check before release.   Actual: CountryQuack's verified take pitched to 1.45 and 1.3; nobody has listened. The rows are commented UNHEARD.
Impact: possibly the wrong feel for a duckling. Nothing plays them until 3b's Ducklings.
Fix: Game Master — the ear check; drop a row to make its moment silent (never an id 0).

#9 [LOW]: console note, not from this step
Location: the Studio console, before this run
Expected: —   Actual: `PlayerData: profile from a newer build (v5) for Partydude896; shown, never written` (store GiantPumpkinPlayer_v1_Studio_d17m, a Studio-only store) and earlier AssistantCommand errors.
Impact: none from my code. PlayerData's guard did what it should: it showed the profile and did not write it.
Fix: Game Master — know that the Studio store holds a v5 profile from some other build, if that matters for 2c's play-test.

WAITING ON AIDEN:
- None. This step adds no gate: no product, price, paid random item or trading, and nothing goes live. Fair.LiveEnabled stays false.

REMAINING (for 3b and after):
- 3b: Regatta, GuessStand, Ducklings and PropLife, written to the SHELL API above.
  - Regatta: the boats, the lanes, the racers' view from MillPond's RaceState, RaceId, GatherEndsAt, RaceStartsAt and Lane<k>UserId, Racer, Progress and FinishDs; setPhase, setLine and the ring's judge; pose() nil once RaceState leaves Done; boats(); the DockBoard (DockIdle, DockRacing).
  - GuessStand: the literal `Remotes.Fair_Guess:FireServer(notch)` site, which closes the last R1. The stake (StakeLbs) and GuessHowTo. Row 35 through Notify.register("GuessReveal"). showResult and finish.
  - Ducklings: DuckPeep, the finds and the homecomings through rows 36 and 37, with 37 idempotent. DuckCount, DucklingPeep and DuckJoin.
  - PropLife: the Prop offers with glyphs and clearStuds.
- The ClientState Fair_* rows (Remotes and RemoteSet) go with Main's REQUIRED_REMOTES, in whichever step makes them. FairPlay does not need them.
- Decisions for you: ISSUES #2 (the regatta's reach), #3 (GoalDone twice) and #4 (the purse at commit). #5 (StoryLabel) is a small follow-up.
- The ear check (#8) and a Script Analysis glance (#7).
- Drop 5.1: the LookButton, the CheerButton, the kite look (Fair_Start's option), the cheer, the Pull and the Kite.
- The play-test, now that 2c has wired Main:
  - Now: the card. That means the introduction, the panel and the compact card, and the punch moment through the ducks. DucklingService finds ducklings by distance on the server, so moving a character onto the day's DuckSpots can earn the ducks' punch under 229b's rule; 3b's Ducklings only draws them.
  - After 3b: the regatta's start, strokes, result, Again and Leave, and the guess, through FairTest and the computer-player. FairPlay offers and enters only registered games, so until Regatta and GuessStand register, no round shows on the client.

TOTAL: 13 scripts, 14,794 lines (2,792 in the new FairCard 1,042 and FairPlay 1,750; the 11 changed scripts total 12,002 lines, 648 of them added; 557,089 B)
READY FOR REVIEW
