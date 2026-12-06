=== EXPERIENCE REPORT ===
Run: giant-pumpkin v2, Drop 5 "The fair's games", the fast build
Studio: 243a5d40-e977-4672-8c47-bb1fe08dd8d9 (place "Heavyweight Harvest", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/228-experience-designer-drop5-build.md
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop5.md (A1-A13, UI Brief, GM decisions 1-79, and the 2026-10-24 scope change, decision 81) with reports/v2/185-roblox-architect-drop5-rebase.md (its A1, A3, A4, A7, A12 and UI Brief delta win)
Mode: build

Pick (state.json v2.drop5.picks): direction B "Country Games". Scope: Aiden's "core games first" (2026-10-24), the MUST set
only: the Pumpkin Regatta, Guess the Weight, Lost Ducklings, the Fair Card with 3 holes, pennants, bests, "Today's best
here", the props and 217's sign story. S1 (Tractor Pull), S2 (Kite Hill) and S3-S6 go to the follow-up.

SUMMARY: Every Name the client wires for the three games and the 3-hole Fair Card is now in Studio, and all of it is
switched off. That covers GameGui and CardGui (both new), the bubble's Game and Prop buttons, the Ribbons tab's compact
card, the grower sign's story line, the boats, the paddle and the duckling, DuckHop and the duck peep, and the world GUIs:
the two game signs, the nest sign, the dock board and the guess stake. Those last five are Assets.Ui templates that the code
clones onto the pieces. Two things still hurt. The gate rail's pennant row needs a Map re-layout that nobody owns yet. And
no eye has seen any of the new GUIs rendered: they were measured, not looked at.

SPEC: T-Interactive/games/giant-pumpkin/reports/v2/124-experience-spec-drop5.md (the input; unchanged this run)

BUILT:
- ScreenGuis: GameGui (game rounds: panel, big button, Leave, result; CoreUISafeInsets; DisplayOrder 25), CardGui (the Fair Card panel and the punch moment; CoreUISafeInsets; DisplayOrder 35)   Elements: 963 instances (741 under StarterGui, 222 under ReplicatedStorage.Assets)   FX templates: 1 (Assets.Fx.DuckHop)   Templates edited: ActionGui.Bubble.Buttons (+GameButton, +PropButton), SatchelGui.Satchel.Pages.RibbonsPage (+FairCard; Rest/Card layout attributes on Ladder, Rosettes, Heaviest; CardVisible on BestTitle, ContestTitle), Assets.Ui.GrowerSign.Panel (+StoryLabel; OwnerLabel, SunHat, GrowerMark, DaysLabel re-laid)
- New templates: Assets.Games (PumpkinBoat, RacerBoat_mabel, _theo, _rosie, _fern, _bert, Paddle, Duckling: 20 parts), Assets.Ui.DuckPeep, Assets.Ui.SignGui_guess, SignGui_regatta, SignGui_ducks, DockBoard, StakeGui
- Mobile check: 844x390 issues 0, 1920x1080 issues 0, passes 3   Console clean: yes
- Also: 667x375 issues 0. The world GUIs were checked in studs with TextService on the worst words: every text is 0.30 studs or taller (14 px from 6 studs on a 390-px phone), with 0 fails and 0 overlaps.
- State at the end: every new ScreenGui and template has Enabled = false, and every new element under an existing GUI has Visible = false. There are 0 TextBoxes and no scratch folder, `_G.XDKit` is cleared, and the place was never saved or published.
- Scope cut: LookButton, CheerButton, PedalTractor, PullSled, SledPumpkin, Kite, GustStreaks and CheerPuff are not built. None of them had been started.
- Replay record: ui/v2-d5-00-kit.luau to 08, ui/v2-d5-97-rollback.luau (the whole undo, including 08), ui/v2-d5-98-mobile-check.luau, tools/d5-props/ (it regenerates the boat and racer box tables byte for byte).

PRINCIPLES CHECK:
- 1 World first: PASS — Rounds start at the dock, the cart and the nest through the bubble. The state lives on world GUIs: the signs' marks and "Today's best here", the dock board's next race, the stake's "?" card and the nest's "3 of 5 home today". The only new panel is the Fair Card, which is a real list of three games.
- 2 Show, don't tell: PASS — Every game, hole, tile and pennant shows its picture (the Drop 5 portraits; pennant flags in the game's colour with drawn stars). The Prop button draws its glyph (a heart, drops or a hay bale). Your boat is your heaviest pumpkin's crop and look, and the racers are the fair folk you have met.
- 3 Every action answers back: RISK — Every beat has a sound, a motion and, where it helps, a number (handoff section 8). But nobody has heard the slices of 222's picks yet, and the two duckling sounds are this report's pitched-up pond quack, so a moment goes silent if an ear check drops them. The cow pat answers only with its nod and UiTap, since there is no licensed moo.
- 4 One clear goal: PASS — The chip reads "Fair Card · n of 3" and each bubble has one line ("Today: a punch", "Punched today · best 41.2 s"). In a round the panel's Line is one goal ("Finish for a punch", then the next pennant's mark). There is no instruction strip.
- 5 The fair is alive: PASS — The racers' boats bob at the start, ducklings peep from hiding and waddle behind you, cows nod, the pond's ducks scatter and regroup, and the finish brings Claps and Confetti. The rail pennants that would show other players' progress at their gates are still open (ISSUES #2).
- 6 Players' words: PASS — The words are lbs, s, "2nd of 6", "Today: a punch", "×2" and "Race any time", with no growth-seconds, slot numbers or config names. The guess sign's "within 10%" is the player's own closeness (A2's words), not a system percentage.
- 7 Phone first: PASS — The mobile arithmetic check found 0 issues at 844x390, 667x375 and 1920x1080 over three passes: 44 px targets, 14 px text and nothing in the 58 px band. Only the round's big button uses the jump zone, and only while the jump button hides. World text is 0.30 studs or taller. This is measured, not seen (ISSUES #4).
- 8 Calm, kind and honest: PASS — Nothing is bought or timed beside a purchase, and nothing is a random reveal: the guess is skill, and the stake only turns to a weight that is already known. There are no wheels or reels and no scary faces. 0 TextBoxes.
- 9 Test hooks never shape the UI: PASS — The hooks are attributes (GameId, RoundPhase, ResultKind, CardOpen, PunchKind, PortraitKey, and CloneAs/Target/Writer on the templates). Visible text is never a hook, and every element has a stable, descriptive Name.

HANDOFF:
- T-Interactive/games/giant-pumpkin/reports/v2/228b-experience-handoff-drop5.md (build): about 130 elements, 27 moments, 6 open questions (a seventh is answered)
- ActionGui.Bubble.Buttons.GameButton <- ActionBubble mode Game (FairPlay's offer; WIDTH 228, LABEL_COPY ButtonPlay) : Visible; Label, StatusLabel and Portrait from the view; Glow while today's punch is open; a tap or E fires Fair_Start(gameIndex, 0) | motion pop | sound UiTap, then GameStart | fx none
- ActionGui.Bubble.Buttons.PropButton <- ActionBubble mode Prop (PropLife's offer; WIDTH 58) : Visible; only Glyphs[view.glyph] shows; Label Pat, Splash or Sit | motion pop | sound UiTap | fx WaterSplash 12 (Splash)
- GameGui <- FairOpen : Enabled | motion none | sound none | fx none
- GameGui.Panel (+ the Panel* attributes on .Regatta and .Guess) <- FairRound : applyLayout, then Visible | motion settle in, leave out | sound none | fx none
- GameGui.Panel.Regatta.Standings.Lane1..Lane6 (+ You) <- MillPond Lane<k>Progress, Lane<k>Racer, Lane<k>UserId : dot X = progress / Regatta.CourseStuds, the racer's shirt or your crop colour, the You ring | motion smoothed each render | sound none | fx none
- GameGui.BigButton (+ Ring, Ring.Stroke) <- RaceState, Fair_Input(1, 0) : Ready, 3-2-1, Paddle!; the ring closes over Regatta.RingSeconds and is green from 0.70 to 0.95 s | motion pop (press 0.9) | sound WeighTick (countdown), WeighOffBell (GO), PaddleSplash | fx WaterSplash 10 at BladeTip, 8 at Bow
- GameGui.Panel.Guess.Steelyard.Weight (+ LbsLabel, MinusButton, PlusButton) <- drag, A/D, the left stick : 10-lb notches over 0-2,000 | motion pop 1.08 on the number | sound UiTap every 100 lbs | fx none
- GameGui.Panel.Guess.GuessButton <- Fair_Guess(notch) : "Guessed", dimmed until the result | motion settle (result card) | sound Buy | fx none
- GameGui.Result <- Notify rows 33 and 34 (ResultKind Finish, DNF, Guessed) : the mark counts up, then best, place, a pennant drops in, the punch line | motion settle, count, settle, pop | sound WeighTick, PennantFlap + PennantBell, PunchClack | fx Confetti 40 at the banner (the finish)
- CardGui <- FairOpen : Enabled | motion none | sound none | fx none
- CardGui.Panel <- the chip's FairCard goal or RibbonsPage.FairCard.OpenButton (hook CardOpen) : holes from CardHoles/CardPunched (bitmask, punch order kept from row 31), prize, three tiles | motion settle in, leave out | sound UiOpen, UiClose | fx TrailSparkle (Show me)
- CardGui.Punch <- Notify row 31, then 32 on a full card (hook PunchKind) : the 1.6 s punch; a full card adds Glow and the prize fly | motion settle, pop, count, leave | sound PunchClack, Sparkle, GoalDone, Claim, Coins | fx Crumbs (GUI)
- SatchelGui.Satchel.Pages.RibbonsPage.FairCard <- FairCard.renderCompact while FairOpen : Visible and the Card* layout of the rows | motion none | sound UiTap (Open card) | fx none
- ReplicatedStorage.Assets.Ui.GrowerSign.Panel.StoryLabel <- GrowerBeds.build (person.story) : Text; Visible = Text ~= "" | motion none | sound none | fx none
- ReplicatedStorage.Assets.Games.PumpkinBoat <- Client.Regatta (HeaviestCrop, HeaviestMutation) : PumpkinLook.apply; draft −0.25, bob ±0.15, stops at x 162 | motion float, surge pop/settle | sound PaddleSplash | fx WaterSplash; the look's FX via Fx.attach
- ReplicatedStorage.Assets.Games.RacerBoat_<id> <- Lane<k>Racer : fixed colours; strokes at pace / 47 s | motion float | sound PaddleSplash | fx WaterSplash
- ReplicatedStorage.Assets.Games.Duckling <- Client.Ducklings (DuckSpot1..5, DucksFound, DucksHome) : followers 2 studs apart, waddle ±6°, the join hop, home to the mother | motion pop/settle, leave | sound DuckJoin, CountryQuack | fx DuckHop 6, WaterSplash 8, PondRipple
- ReplicatedStorage.Assets.Ui.DuckPeep <- Client.Ducklings (hidden ducklings within 40 studs) : "Peep!" every 4-6 s, hidden by walls | motion pop, leave | sound DucklingPeep | fx none
- ReplicatedStorage.Assets.Ui.SignGui_guess / _regatta / _ducks -> <GameSign>.SignGui <- FairCardService (clone at init) : clear, marks, today's best here, the ×2 badge, racers (regatta); the nest's CountLabel is the one client-written label (Client.Ducklings, from the local DucksHome: handoff question 7); Enabled = FairOpen | motion none | sound none | fx none
- ReplicatedStorage.Assets.Ui.DockBoard -> DockBoardAnchor.DockBoard <- Client.Regatta (RaceState, GatherEndsAt, the lanes) : next race and boats ready | motion none | sound none | fx none
- ReplicatedStorage.Assets.Ui.StakeGui -> Stake.StakeGui <- Client.GuessStand (row 35, GuessTrueLbs; the guesser only) : the "?" turns over to the true weight | motion leave then pop, count | sound WeighTick | fx none

ISSUES:
#1 [HIGH]: 185's LABEL_COPY hunk names two buttons this build does not have
Location: StarterPlayer.StarterPlayerScripts.Client.ActionBubble, LABEL_COPY (rebase 185, line 377)
Expected: LABEL_COPY, MODE_BUTTONS and WIDTH list only GameButton and PropButton this release   Actual: 185 also adds LookButton "ButtonLook" and CheerButton "ButtonCheer", and init's ClientState.need errors on a missing child (ClientState.luau:514-520)
Impact: if the hunk lands as 185 wrote it, the whole client stops at init: no HUD and no bubble
Fix: luau-scripter — wire GameButton and PropButton only; the Kite and Cheer modes and their ranks wait for the follow-up, which builds both buttons (handoff sections 1 and 12)

#2 [MEDIUM]: The gate rail's Pennants row has no owner
Location: Workspace.Map.Patches.Patch<N>.Gate.RibbonRail.RailBoard.RailFront and RailBack
Expected: a Pennants row (Pennant_<gameId>.{Flag, Star1..Star3, PopScale}) beside the ribbons (A2, UI Brief; cutting S5 keeps the row)   Actual: the 8 x 2-stud faces are full (four ribbon slots of 88 px in 400 px, each picture a fixed 74 px square), so the row needs the Items re-laid on the Map, which is outside this run's area
Impact: other players never see your pennants at your gate; pennants still show on the result card, the card tiles and the signs
Fix: architect — decide between this release and the follow-up; then experience-designer, given Map access, re-lays RailFront and RailBack (slots about 0.17 wide, pictures 0.6 tall, Pennants on the right third, build 2's keepsake slot reserved), and luau-scripter makes FairCardService write it

#3 [MEDIUM]: The world GUIs are templates, so the code has to clone them onto the pieces
Location: ReplicatedStorage.Assets.Ui.SignGui_guess, SignGui_regatta, SignGui_ducks, DockBoard, StakeGui
Expected (UI Brief): <GameSign>.SignGui, DockBoardAnchor.DockBoard and Stake.StakeGui on the pieces   Actual: the pieces are bare, and the Map is the world-builder's area this run, so the GUIs sit in Assets.Ui with CloneAs, Target and Writer attributes
Impact: the signs, dock board and stake stay blank until three clone lines exist; an Edit-mode structure check finds them only under Assets.Ui
Fix: luau-scripter — the clone lines in handoff section 11 (FairCardService.init, Client.Regatta.init, Client.GuessStand.init); roblox-playtester — check the templates in Edit and the clones in play

#4 [MEDIUM]: No eye has seen the new GUIs rendered
Location: StarterGui.GameGui, StarterGui.CardGui, the two bubble buttons, RibbonsPage.FairCard and the five world-GUI templates
Expected: a capture of each at 844x390 and on its piece   Actual: everything ships off; screen_capture does not draw CoreGui rigs, and switching things on in the live place mid-build was not safe. Fit and placement are measured (the mobile check, TextService), not seen
Impact: a visual flaw, such as a colour or a crowded sign, could reach the release unseen
Fix: experience-designer — a look run on captures from the first play check with FairOpen true in Studio

#5 [LOW]: The Tractor Pull signpost board points at nothing this release
Location: Workspace.Map.Hub.Signpost.Board_Pull (FrontGui and BackGui WordLabel "Tractor Pull")
Expected: no signpost to a game that is not in the release   Actual: the board stays up with S1 cut
Impact: a player follows "Tractor Pull" and finds an empty field
Fix: world-builder — hide Board_Pull until the follow-up (Board_Kite can stay: Kite Hill ships as a lookout)

#6 [LOW]: Two duckling sounds are this report's idea and nobody has heard them
Location: handoff section 9 (DucklingPeep, DuckJoin: CountryQuack's take 1845012569 at speed 1.45 and 1.3)
Expected: a peep that reads as a duckling   Actual: report 222 found no licensed duckling take, so the pond quack is pitched up, as PodiumHop and Boost already reuse takes
Impact: if it reads wrong, the peep is only the DuckPeep bubble and a found duckling is silent
Fix: luau-scripter — add the rows as proposed; the Game Master checks them by ear with the other new slices and drops them if they fail

#7 [LOW]: The shipped bubble labels are 13.7 px at 844x390
Location: StarterGui.ActionGui.Bubble.Buttons.StallButton.Label (from before this build)
Expected: 14 px or more   Actual: 13.7 px (PropButton, cloned from it, was raised to 14 with Label height 0.19)
Impact: barely below the floor on the smallest phone
Fix: ui-designer — set the Label height to 0.19, as on PropButton

#8 [LOW]: Six boats are 24 client-local parts, not 18
Location: ReplicatedStorage.Assets.Games
Expected: board #3's 3 parts a boat   Actual: 4 (Body, Ribs, Fittings, Paddle), because the rind and the grooves must take PumpkinLook's colours
Impact: 6 more parts on the 290 client-local line; cutting S1 and S2 frees about 30
Fix: architect — note it in the part budget; no change needed

#9 [LOW]: The racers wear their plain outfits in Halloween week
Location: ReplicatedStorage.Assets.Games.RacerBoat_*
Expected: the hub folk's costumes until Mon 2 Nov   Actual: plain outfits
Impact: minor; the race views never show the people's own places
Fix: experience-designer — a costume variant in the follow-up, if wanted

WAITING ON AIDEN:
- None

READY FOR REVIEW
