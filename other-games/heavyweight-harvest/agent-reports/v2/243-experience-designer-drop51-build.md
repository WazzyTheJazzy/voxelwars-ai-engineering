=== EXPERIENCE REPORT ===
Run: giant-pumpkin v2, Drop 5.1 (fast build; Aiden 2026-10-26: "Let's get Drop 5.1 published asap"), wave W1b
Studio: 243a5d40-e977-4672-8c47-bb1fe08dd8d9 (place "Heavyweight Harvest", placeId 94361761899405, universe 10770294697)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/243-experience-designer-drop51-build.md (handoff: reports/v2/243b-experience-handoff-drop51.md)
Architecture: T-Interactive/games/giant-pumpkin/reports/v2/239-roblox-architect-drop51-delta.md (sections 2.2, 2.4, 5.4, 6, 6.6; 1.1 M1, M2, S3-S6), with architecture-v2-drop5.md where 239 is silent, and polish 234 #3
Mode: build

Pick (state.json v2.drop5.picks): direction B "Country Games". The board's pull and kite frames (art/review-drop5/board-directions.html) are the picture this build follows.

SUMMARY: Every GUI, template and asset that section 6 names is in Studio, and all of it is switched off:
- the Look and Cheer buttons and the Ride glyph;
- the pull's rev gauge and the kite's slider, and the measure card both games share;
- the four-hole Fair Card with the two new tiles, and the two sign GUIs;
- the tractor, the sled, the sled pumpkin and the kite, plus the gust streaks and the cheer puff;
- the gate rail, re-laid on all 12 faces with a hidden Pennants row.

One thing would hurt at release: the Fair Card's sideways list cannot reach its 4th and 5th tiles, the pull and the kite (ISSUES #1). The fix is five lines in FairCard, verified in a play client. The new GUIs were seen drawn only at desktop size; the phone layouts are measured, not seen.

BUILT:
- ScreenGuis: none new. Edited:
  - ActionGui: Bubble.Buttons +LookButton, +CheerButton; PropButton.Glyphs +Ride.
  - GameGui: +Dial, +Slider; Panel +Pull, +Kite; Result.PunchLine +PopScale; BigButton -PressScale (ISSUES #2).
  - CardGui: Panel.Holes and Punch.Holes +Hole4; Size3, Position3, Size4 and Position4 on every hole; Panel.Games +Tile_pull, +Tile_kite.
  - SatchelGui: RibbonsPage.FairCard.Holes +Hole4, with the same attributes.
- Elements: 597 instances under StarterGui and ReplicatedStorage.Assets (bubble 96, GameGui 229, card 137, signs 110, games 19, Fx 6), plus 960 on the 12 rail faces.
- FX templates: 2 (Assets.Fx.GustStreaks, CheerPuff). Templates edited: none. New: Assets.Ui.SignGui_pull and SignGui_kite; Assets.Games.PedalTractor, PullSled, SledPumpkin and Kite (7 parts, all inert).
- Map GUIs (R): the 12 SurfaceGuis at Workspace.Map.Patches.Patch1..6.Gate.RibbonRail.RailBoard.RailFront/RailBack, 0 parts:
  - the four slots re-laid in the left 0.705;
  - Items.Keepsake added (Visible false);
  - Pennants added on the right 0.27 (Visible false).
- Mobile check: 844x390 issues 1, 667x375 issues 5, 1920x1080 issues 1, passes 3. Console clean: yes (only the engine's UIBlox FoundationProvider warnings and PlayerData's Memory line in my play session).
  - The 7 left: the Games canvas on all three devices (ISSUES #1, code, verified fixed in a play client); the tiles' two-line names at 667x375 (ISSUES #4: the 3 shipped tiles, live today since #119, and Tile_pull, a copy of them; ui-designer).
  - Pass 1 found 10. Replay file 10 fixed three of them: the LookButton's 13.9 px label, the desktop knob leaving the safe area at the travel's top end, and the Cue (its aspect type capped it at 64 px wide, and it met the GustCue at 844x390).
  - The look at the captures added two fixes: the LookButton's disc gradient (it drew orange) and bigger desktop maxima for the cards' short lines.
- Play session: one of mine, solo, about 4 minutes, under DevPlayLock "experience-designer-243 2026-10-26T04:39:01Z". It checked the five-tile canvas in a real client and took five GUI captures (reports/v2/243-captures/). I stopped it myself and cleared the lock; Studio is in Edit. My Edit work waited behind luau-scripter-242's and -240's sessions, and I touched neither (reads only).
- State at the end:
  - every new GuiObject is Visible false, every new SurfaceGui and template is Enabled false, and the 12 Pennants rows are Visible false;
  - Hole4 is hidden and every hole is at its shipped size (the four-hole sizes are attributes only);
  - 0 TextBoxes, no scratch folder in Workspace, no CoreGui rig;
  - _G.XDKit, _G.XD51Rail and _G.XD51Check are cleared;
  - nothing saved or published.
- Decisions (each can be reverted on request):
  1. The gauge is GameGui.Dial, not Panel.Pull.Dial. The board puts it beside the Pedal button.
  2. The pull and the kite share one measure card (header hidden, each with its own GoalLabel).
  3. The kite's countdown goes on Slider.Cue.
  4. The Look pop is on LookButton.Portrait.
  5. PedalTractor and PullSled are copies of the world's Tractor1 and Sled1, so the moving copy matches the idle one.
  6. SledPumpkin has two parts (the stem fused into the Ribs, no leaf).
  7. The rail's pennants hang on two strings (3 + 2), with the stars stacked.
  8. BigButton's dead PressScale was removed (ISSUES #2).
  9. The live tiles' name fix was not applied (ISSUES #4).
- Replay record (repo T-Interactive/games/giant-pumpkin/ui/), in order: v2-d51-00-kit, 01-bubble-buttons, 02-panel-pull-kite, 03-dial, 04-slider, 05-card-four-holes, 06-sign-guis, 07-games-templates, 07b-sled-pumpkin-two-parts, 08-fx, 09-bigbutton-popscale, 10-fixes-after-check, 01-rail (R: `_G.XD51Rail` apply, undo, status). Then 98-mobile-check, 97-rollback (the whole undo, the rail included) and 99-kit-clear. Every write file starts with the place guard and is idempotent.

PRINCIPLES CHECK:
- 1 World first: PASS — Both games start in the world, at the lanes' marks and the kite stand, through the bubble. A round adds only a small card at the top and the control under the thumb. A pennant you win hangs on your own gate's rail for passers-by. The only list is the Fair Card, now with five games.
- 2 Show, don't tell: PASS — The gauge shows the revs as a segmented arc that fills with the needle (green band, red end), and a stall shows a tyre spinning in its dust. The wind is a green band riding the slider. The Look button shows the kite you will fly. Ride draws a hay trailer and Cheer draws clapping mittens. Pennants carry each game's colour, with stars by tier.
- 3 Every action answers back: RISK — Hold dips the button, now that ISSUES #2 is fixed, with the pedal-creak loop and the needle. A stall answers with the swirl and WheelSpin, the knob pops as it enters the band, a gust warns with a cue and CountryGust, and a cheer puffs. But the three new takes are unsliced and unheard (PedalCreak, WheelSpin, KiteFlutter), and Leave's pop needs one code line (ISSUES #3).
- 4 One clear goal: PASS — Each round's card has one goal line ("A full pull for a punch", "Pennant: 400 ft") beside the number that moves toward it, and the card counts four holes. There is no instruction strip: the countdown words sit by the thumb and leave after GO.
- 5 The fair is alive: PASS — Other players' tractors and kites are drawn from the same templates, so all the kites share one sky. Cheers puff over the pond's bank, and gates show pennants. The kite's streaks are on your own kite only, for the phone budget.
- 6 Players' words: RISK — The screen uses ft, pumpkins, "Gust coming!", "Fly!" and "0:31 left", with no notches, shares or seconds of growth. One copy line reads "1 pumpkins" on the first pull (ISSUES #8).
- 7 Phone first: RISK — Measured clear at 844x390, 667x375 and 1920x1080: 44 px targets, 14 px text, nothing under the 58 px band, the Slider clear of Leave and the bag button, and the Dial clear of the jump button's place. But the five tiles cannot be reached until FairCard's fix lands (ISSUES #1), and the tiles' names clip at 667x375 (ISSUES #4). The phones are measured, not seen.
- 8 Calm, kind and honest: PASS — The gauge is a tractor's rev counter (segments on a dial, a needle on a hub), never a reel, a wheel or a chase bar. The wind is one published pattern. Nothing is sold, timed or random beside a purchase. There is no TextBox, and the glyphs are friendly drawings.
- 9 Test hooks never shape the UI: PASS — Every element has a stable Name. The dial's segments carry a numeric Value attribute, which is data, not words. The code reads attributes and the state bridge, never visible text.

HANDOFF:
- T-Interactive/games/giant-pumpkin/reports/v2/243b-experience-handoff-drop51.md (build): about 60 named elements, 22 moments, 5 open questions
- ActionGui.Bubble.Buttons.LookButton <- ActionBubble mode Kite (KiteHill's offer; WIDTH 84, LABEL_COPY ButtonLook, F; shown only while view.lookPicture is set, which means 2 or more owned looks) : Portrait <- view.lookPicture (Items.Kite_<id>) | motion pop (Portrait.PopScale 1.15) | sound UiTap | fx none
- ActionGui.Bubble.Buttons.CheerButton <- ActionBubble mode Cheer (Client.Regatta's offer, S4; WIDTH 58, LABEL_COPY ButtonCheer in S4's hunk only, E) : a press is the literal Fair_Cheer:FireServer(), then a 2 s dim | motion pop | sound UiTap | fx CheerPuff (row 38)
- ActionGui.Bubble.Buttons.PropButton.Glyphs.Ride <- PropLife's Ride view (glyph "Ride", S3) | motion pop | sound UiTap | fx none
- GameGui.Panel.Pull (FeetLabel, PullLabel, GoalLabel) <- predicted PullFt, PullLoad, the pennant state : layout attributes at the top centre, header hidden | motion settle in, leave out, card bump 1.06 on a full pull | sound none | fx none
- GameGui.Panel.Kite (HeightLabel, TimeLabel, GoalLabel, GustCue) <- predicted KiteFt, KiteStartsAt, FairRules.windAt : the same card; GustCue shows 2 s before each gust | motion settle; GustCue pop, then leave | sound CountryGust | fx GustStreaks (own kite)
- GameGui.Dial (Ticks.Tick01..40 with Value, Needle, Stall) <- FairRules.greenBand(load, ft, 0), Pull.RedFrom, the predicted needle, PullStallUntil : segment colours and the lit fill, on change; Needle.Rotation = -90 + 180 * needle; Stall sways at 2 Hz for the stall | motion needle each frame, settle on a stall drop, a 4 Hz shake in the red | sound PedalCreak loop (3D), WheelSpin | fx DirtPuff 8, CartDust
- GameGui.Slider (Track, Band, Thumb, Marks, Cue) <- FairRules.windAt(serverNow), the local notch : Band Y = 1 - hi, height hi - lo; Thumb Y = 1 - notch / 20; Cue shows the countdown and "Fly!" | motion Thumb pop on entering the band (at most once a second); Cue pop on each count, leave after GO | sound WeighTick, WeighOffBell, KiteFlutter loop (3D) | fx none
- GameGui.BigButton (as shipped) <- the pull's words BigReady, PullGo, BigHold; Face colour = the row's colorHex; Ring hidden : held = PopScale 0.9 | motion pop on release | sound PedalCreak loop | fx none
- GameGui.Result.PunchLine.PopScale <- FairPlay (as shipped, 234 #3) | motion pop | sound PunchClack | fx none
- CardGui (Holes.Hole4 in 3 frames; Size<n>/Position<n> attributes; Panel.Games.Tile_pull, Tile_kite) <- Card.Holes, CardHoles, CardPunched, Pennant_pull, Pennant_kite : the init rule applies the n = Card.Holes layout; fitCanvas sizes the list | motion as Drop 5 | sound as Drop 5 | fx as Drop 5
- Assets.Ui.SignGui_pull, SignGui_kite -> PullSign.SignGui, KiteSign.SignGui <- FairCardService (one clone for each enabled row) : ClearLabel, Mark1..3, TodayLabel, Featured | motion none | sound none | fx none
- Map ... RailBoard.RailFront/RailBack.Pennants.Pennant_<id> (Flag, Star1..3, PopScale) <- FairCardService.writeRail (Visible = Drop51Open; Flag shows at tier >= 1; Star<i> shows at i <= tier); PlotSigns pops it (S5) | motion pop, stars 0.12 s apart | sound PennantFlap, PennantBell | fx PlotSparkle, GateSparkle
- Assets.Games.PedalTractor, PullSled, SledPumpkin, Kite <- Client.TractorPull, Client.KiteHill : pivots and attachments as in the handoff (RiderSeat, Hitch, Slot1..3, Bridle, Line) | motion the copy moves -X; the kites drift | sound PedalCreak, KiteFlutter | fx CartDust, GustStreaks

ISSUES:
#1 [HIGH]: The Fair Card cannot reach its 4th and 5th tiles
Location: StarterGui.CardGui.Panel.Games (ScrollingFrame, AutomaticCanvasSize X, CanvasSize {0,0},{0.9,0}); StarterPlayer.StarterPlayerScripts.Client.FairCard
Expected: all five tiles reachable by a sideways scroll (239 6.3)   Actual: the canvas stays at the window's width with five tiles: 341 px against 547 px of tiles at 844x390 (rigs), and 477 against 763 in a play client, where CanvasPosition cannot move and Tile_kite sits past the window's right edge (x 1175-1323 against 1037). AutomaticCanvasSize leaves out children sized from the canvas, as these height-driven tiles are; a list of fixed-size frames grows as expected
Impact: the tiles of the two new games, Tractor Pull and Kite Hill, sit off the card's right edge, so their Show me buttons cannot be reached from the card
Fix: luau-scripter — add FairCard.init's fitCanvas (handoff 243b section 3.2: on every change, CanvasSize X offset = the list's AbsoluteContentSize.X) to W3's FairCard hunk. Verified in the rigs and in my play client: with it the canvas is 762 px, the list scrolls to the kite and its Show me is whole, and three tiles fall back to no scroll

#2 [MEDIUM]: The shipped BigButton's PopScale never played (fixed in this build; a live-visible change)
Location: StarterGui.GameGui.BigButton (Drop 5's build gave it PressScale, then PopScale)
Expected: the press dip, the countdown's bumps and the pop-in that FairPlay plays on PopScale   Actual: the engine applies only the first UIScale child of a GuiObject (measured: PressScale 1 plus PopScale 0.5 drew 100 x 100 px). The unused PressScale (the button is UiSkipAnim) hid every one of those motions, live since v796
Impact: the regatta's Paddle button gave no motion back, and the pull's Hold would have given none either
Fix: experience-designer — done: replay file 09 removed the unused PressScale, so PopScale is the one UIScale. The fix reaches live servers at the next publish (the regatta's dips and bumps). Undo: ui/v2-d51-97-rollback.luau puts PressScale back first

#3 [MEDIUM]: Leave's pop (234 #3) cannot be a second UIScale
Location: StarterGui.GameGui.LeaveButton (ButtonFeel's PressScale); FairPlay.init `_leavePop`
Expected: Leave pops in with the round's pieces   Actual: a PopScale under LeaveButton would be ignored behind ButtonFeel's PressScale, so none was added; only Result.PunchLine got its PopScale
Impact: Leave appears without its pop
Fix: luau-scripter — `_leavePop = ClientState.find(leaveButton, "PopScale", "UIScale") or ClientState.find(leaveButton, "PressScale", "UIScale")`, the way Hud's chip and Season's face buttons bump their PressScale

#4 [MEDIUM]: The tiles' names clip at 667x375 (live today)
Location: StarterGui.CardGui.Panel.Games.Tile_guess, Tile_ducks, Tile_regatta and Tile_pull .NameLabel (Size {0.92,0},{0.145,0})
Expected: two-line names at 14 px   Actual: the label is 27.4 px tall and two lines need 28 px, because #119's CanvasSize fix made the tiles 10% shorter. "Guess the Weight", "Lost Ducklings", "Pumpkin Regatta" and "Tractor Pull" clip; 844x390 and desktop fit
Impact: a cut game name on the smaller phone's Fair Card
Fix: ui-designer — in the phone sweep (W4), set NameLabel to Position {0.5,0},{0.28,0} and Size {0.92,0},{0.155,0} on all five tiles (29.3 px; StatusLabel still starts at 0.44). Not applied here, because the shipped tiles are the live CardGui

#5 [MEDIUM]: Section 6's paths differ in five places
Location: GameGui.Dial (239: Panel.Pull.Dial); Panel.Pull.GoalLabel and Panel.Kite.GoalLabel (new); GameGui.Slider.Cue (new); ActionGui.Bubble.Buttons.LookButton.Portrait.PopScale (239: LookButton.PopScale)
Expected: the paths in 239 section 6   Actual: changed for four reasons:
- the board puts the gauge beside the Pedal button, and a Panel child cannot anchor to the screen's corner;
- the cards hide the strip header, so each card carries its own goal line;
- the kite's countdown needs a place while the BigButton is hidden;
- a second UIScale on the Look button would be ignored.
Impact: a manifest built from 239 alone looks for paths that are not there
Fix: Game Master — take handoff 243b's "PATHS THAT DIFFER" list into the playtester's Test 1 and Test 5 manifest and into the W3 brief

#6 [MEDIUM]: R makes the world-builder's d5-91 round trip read DIFFERENT
Location: the 12 rail faces (Workspace.Map.Patches.Patch1..6.Gate.RibbonRail.RailBoard)
Expected: the undone Map inventory equals world/d5-01-baseline.json   Actual: R adds 960 inventory entries, 80 a face (Pennants and Items.Keepsake), and the inventory records the path and class of every Map descendant
Impact: a false DIFFERENT in W4's round trip
Fix: Game Master / world-builder — load ui/v2-d51-00-kit.luau and ui/v2-d51-01-rail.luau, then run `_G.XD51Rail.undo()` before the round trip and `_G.XD51Rail.apply()` after it. Neither runs twice, and `status()` counts what R adds

#7 [LOW]: The pull moves more parts than 239 planned
Location: ReplicatedStorage.Assets.Games (PedalTractor 2 parts, PullSled 1, SledPumpkin 2; Kite 2)
Expected: 239 5.8's "pulls 18" and Test 7's 86 movers   Actual: a full three-pumpkin lane moves 9 parts, so three lanes move 27. Test 7's all-at-once case comes to about 93, with boats 24, kites 12 and ducklings 30
Impact: in the busiest moment the phone's per-frame mover budget is 7 over
Fix: luau-scripter or architect — draw other players' sled pumpkins as one part (their Body alone; the own lane keeps both), or accept the 7

#8 [LOW]: "Pull 1 of 3 · 1 pumpkins"
Location: Content.Copy.PullCount ("{load} pumpkins")
Expected: players' words   Actual: the first pull reads "1 pumpkins"
Impact: a small grammar slip on the first pull a player sees
Fix: luau-scripter — change PullCount to "Pull {n} of {total} · {pumpkins}", filled from SignMarkLoad / SignMarkLoads (handoff section 10)

#9 [LOW]: The punch card's holes are small at four
Location: StarterGui.CardGui.Punch.Holes (Size4 0.224)
Expected: the punch moment's hole is easy to see   Actual: 29 px at 844x390 and 27 at 667x375 (40 and 37 with three holes); the card's title and game line leave no room to widen the row
Impact: the 4th hole's pop is smaller than Drop 5's
Fix: ui-designer — accept, or in the finisher give Punch.Holes, Punch.Title and Punch.Line Size4/Position4 attributes (the init rule applies any of them), after checking that the titles still fit

#10 [LOW]: The phones' layouts were measured, not seen, and the Cheer glyph reads vaguely
Location: everything above; ActionGui.Bubble.Buttons.CheerButton.Glyph
Expected: captures at 844x390   Actual: the five captures come from a 1651x1153 play client with the 3D view white (reports/v2/243-captures/). At 53 px the clapping mittens read as two white shapes with red cuffs
Impact: a crowded corner on a phone, or an unclear Cheer, could reach the release unseen
Fix: experience-designer — a look run on the W4 phone captures (the pull mid-pull, a stall, the kite in a gust, the five-tile card, the cheer); redraw the glyph as two hands with fingers if it still reads vaguely

WAITING ON AIDEN:
- None

READY FOR REVIEW
