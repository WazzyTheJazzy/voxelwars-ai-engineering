=== EXPERIENCE REPORT ===
Run: giant-pumpkin v2 drop 4.1 "The fair comes alive", build step 1 (experience-designer, Mode build)
Studio: 754e0097-1180-41ce-9fb8-d2eb8a5377c0 (place "Giant Pumpkin Weigh-Off", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/142-experience-designer-build-drop4-1.md
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop4-1.md (with Game Master decisions 1-8)
Mode: build

SUMMARY: The loading screen is built in ReplicatedFirst. It has two parts: a brown curtain with bunting, and the day's programme (a lead picture plus five rows, a Skip button from 1 s, and a plain "Almost there…" screen after an early Skip). It measures clean on six screens. The fair's people now have their pieces in the world: a wooden name tag, one paper speech card, a grower sign for the free Prize beds, and two hidden SHOULD pieces (a trolley card and a "Say hello" button). The handoff (143) gives the scripter every Name, motion, act, route, the 48 final lines and every programme Copy row. Nothing shows without its script, so players see no change if the place is published as it stands.

SPEC: none (the architecture's A1-A6, B1-B7, UI Brief and Mobile Checklist are the spec)

BUILT:
- ScreenGuis: LoadingBackdrop (the curtain and bunting, ScreenInsets None, IgnoreGuiInset true, DisplayOrder 100; frames only; 40 instances), LoadingGui (Splash, Programme, Plain, Skip, Preload; CoreUISafeInsets, DisplayOrder 101; 171 instances). Both have ResetOnSpawn false and live in ReplicatedFirst. StarterGui holds no preview copy.   Elements: 303 instances (29 text labels, 9 pictures, 0 TextBox)   FX templates: 0 (none asked)   Templates edited: none shipped. One new hidden button sits beside ActionGui's bubble buttons.
- World templates in ReplicatedStorage.Assets.Ui:
  - FolkBadge (BillboardGui, 21 instances);
  - FolkSay (BillboardGui, Enabled false, PopScale added by chunk 15, 11 instances);
  - GrowerSign (SurfaceGui, a copy of SignGui's canvas with an opaque Panel, 31 instances);
  - TrolleyCard (S1 SurfaceGui, Enabled false, 7 instances).
- Changed ScreenGui: StarterGui.ActionGui gets Bubble.Buttons.TalkButton (S2, Visible false, 22 instances). Nothing else in ActionGui changed.
- Ship state, checked by v2-d41-99 (1002 checks, 0 problems):
  - Every label a script writes ships empty, and every piece a script shows ships hidden.
  - Only these are authored: Splash.Title "Giant Pumpkin Weigh-Off", Splash.Status "Loading the fair", Plain.Label "Almost there…", SkipButton.Label "Skip", and on the TalkButton the waving-hand Icon (U+1F44B) and KeyHint "E".
  - Every portrait ImageLabel has PortraitKey and Image "", except TrolleyCard's static bell.
  - No TextScaled outside the bubble button, no text under 14 px, no default font, one modifier per type per element.
  - Every child is reachable by dotted access (pcall-checked), and no instance carries a tag.
- Mobile check: 844x390 issues 0, 1920x1080 issues 0, passes 2 (pass 1 found 6; chunk 14 fixed them; pass 2 found 0). The world text check (98c) found 0 problems.   Console clean: yes. The only line came from another builder's play session, and there were no errors.

MOBILE SAFETY:
- Six screens were checked by v2-d41-98b, all with 0 problems:
  - 844x390 with notch insets 47/47/58/21, 667x375, and 800x360: Programme at Fit 1;
  - 1920x1080: Fit 1.8, a 1548 x 648 programme centred, rows 79 px;
  - 768x1024 portrait: the Tall arrangement at Fit 1.51;
  - 390x844 upright phone: Tall at Fit 1.
- At 844x390 the Programme spans x 63-781, y 64-363, inside the safe area. Five of five rows fit at 44 px each, and every filled label fits with the longest real words.
- Skip measures 110 x 44 on landscape phones, 112 x 45 upright, 216 x 86 on desktop and 169 x 68 on the tablet, so it is at least 96 x 44 everywhere.
- No LoadingGui piece draws in the top 58 px band on any screen. Only the backdrop's bunting draws there, as allowed.
- Jump zone: Skip stands at x 671-781, y 319-363, inside the 180 x 180 bottom-right zone at 844x390. A5 places it there. The touch controls sit under the curtain while it shows (TouchGui is below DisplayOrder 100, and Fill is Active). This is reasoned but not yet seen in play; handoff Q7 asks for a check.
- Contrast (WCAG): rows 13.2 / 9.2, whens 9.9 / 6.9, chip 11.2, lead line on the scrim 16.5, Skip label 7.0 / 5.3. All pass 4.5.
- World templates (98c):
  - all 48 speech lines take two lines or fewer in the 236 px column;
  - all 7 name/role pairs fit the badge plate (132 x 40);
  - all six grower owner lines fit at 52 px (widest 425 of 439 px) with the longest days lines;
  - the trolley text measures 81 x 52 in a 110 x 80 box.
- TalkButton: FindSeedsButton's kit, 66 x 82 at 1x (132 x 164 in the 2x preview), 44 px minimum. It is shown alone in Mode "Talk".

KID SAFETY:
- No TextBox among the 303 instances and no free text. Every line and label is a fixed Content row.
- The loading screen has no price, Robux glyph, countdown or urgency. It shows dates, days and clock times only. The progress bar is honest and never parks at 99%. There is no reel or wheel look: a calm 0.6 s cross-fade every 3 s. It is silent.
- All 48 lines and 13 programme rows were read: no player names, prices, odds, urgency or negativity. One draft line nudged players to come back ("Come back in 3 hours"); RosieTip3 now states the rule instead.
- Every label a script writes ships empty or hidden (buglist #27), as verified.
- Faces are friendly and the child is a cheerful fairgoer. A glance lasts at most 1.8 s, and nobody follows or blocks.
- No maturity-questionnaire answer changes.

PRINCIPLES CHECK:
- 1 World first: PASS — the people's new pieces are in the world: name tags over heads, a paper card above the speaker, signs on the beds, a card on the trolley, and talking through the existing bubble. The one new screen is the loading screen. It is a real list (today's programme), shows only while the place loads, can be skipped from 1 s, and is gone before play.
- 2 Show, don't tell: PASS — every programme row carries its icon and the lead row its picture. Until a picture loads, the Glyph shows the row's icon. Growers wear the sun hat on both tag and sign, and the card's tail points at whoever speaks. The five lead pictures need Portraits.Loading in Config (issue #3).
- 3 Every action answers back: PASS — Skip presses (PressScale) and the curtain lifts. The dots pop, the highlight moves and the bar counts honestly. People answer the player: they turn, wave, cheer, say a line, or look up from their giant. The loading screen is silent by A3's decision.
- 4 One clear goal: PASS — nothing new competes with the HUD's goal chip ("Next ribbon: 250 lbs", unchanged in the final capture). The programme says what is on today, and the tips point into the world rather than adding a text strip.
- 5 The fair is alive: PASS — five new people and nine routes put walkers on the paths, growers in the free Prize beds and a crowd at every weigh-off (round time 520), with staggered cheers and glances (handoff sections 4-5).
- 6 Players' words: PASS — every row and line is in lbs, coins, days, dates, clock times or minutes. There are no seconds and no config words; for example "At {time}" is never a bare clock, and "More {look} pumpkins" never states a share.
- 7 Phone first: PASS — six screens with 0 problems, Skip 110 x 44, text 14 px or more, and no LoadingGui piece in the top 58 px band. The desktop scales up to Fit 1.8 instead of floating small. Skip in the jump corner is A5's choice and is reasoned safe (Q7).
- 8 Calm, kind and honest: PASS — no price, countdown or urgency on the loading screen, the bar never parks at 99%, and nothing looks like gambling. The lines are kind ("Well grown!").
- 9 Test hooks never shape the UI: PASS — hooks are attributes (Phase, Arrangement, LoadingPhase, Rows, PreloadDone, PortraitKey) and stable Names. The one rename (NameLabel) fixes a shadowing trap, and no visible text is a hook.

HANDOFF:
- T-Interactive/games/giant-pumpkin/reports/v2/143-experience-handoff-drop4-1.md (build): 30 elements, 3 moments (the loading screen's five-step order, the gathering at every weigh-off, the eight reactions), 7 open questions (section 9)
- LoadingBackdrop.Fill (+ Gradient) <- LoadingScreen, parented before RemoveDefaultLoadingScreen : the curtain, Active; fades on leave | motion Loading.FadeSeconds 0.35 s Quad In | sound none (A3) | fx none
- LoadingBackdrop.Bunting.Cord, Flags.Flag01..Flag32 <- static : fade with the Fill | motion as Fill | sound none | fx none
- LoadingGui.Splash.Title / Status <- authored, visible : the game's name and "Loading the fair"; Status breathes until Config arrives | motion float | sound none | fx none
- LoadingGui.SkipButton (+ Label, PressScale) <- LoadingScreen at SKIP_AFTER_SECONDS : touch, click, Enter, Space, ButtonA/B, never Escape; moves to the Programme's corner and scales with Fit | motion pop in, press 1 to 0.94 to 1 | sound none | fx none
- LoadingGui.Programme (+ Fit, Bounds) <- FairShowcase programme : the layout step (Wide or Tall, Fit 1-1.8; code in 2.2) | motion settle | sound none | fx none
- Programme.Lead.Picture / PictureNext / Glyph <- row picture (Portraits.Loading.<Name>), icon fallback : cross-fade every Loading.LeadCycleSeconds | motion 0.6 s Sine InOut | sound none | fx none
- Programme.Lead.Chip / Headline / Line <- the lead row's when / name / lead : swap at the cross-fade's midpoint; Line hidden at Larger text (proposal, Q4) | motion none | sound none | fx none
- Programme.Lead.Dots.Dot1..Dot5 <- rows shown : filled dot for the current row, rings for the others | motion pop | sound none | fx none
- Programme.List.Row1..Row5 (Icon, NameLabel, When, Highlight) <- FairShowcase rows : Visible for K <= rows; When hidden at Larger text; Highlight on the lead's row; the overflow rule hides rows below Skip's top | motion pop (highlight) | sound none | fx none
- Programme.Footer.Progress.Fill / Shimmer, Footer.Status <- Loaded, then PreloadDone/PreloadTotal : a shimmer while indeterminate, then an honest fill; status "Loading the fair", "Almost there", "Ready" | motion count; shimmer 1.2 s loop | sound none | fx none
- LoadingGui.Plain (Emblem, Label) <- an early Skip before Loaded : "Almost there…" | motion none | sound none | fx none
- LoadingGui.Preload.Slot01..Slot10 <- the rows : ImageLabels for ContentProvider:PreloadAsync | motion none | sound none | fx none
- Assets.Ui.FolkBadge <- FairLife (host, keeper), FairFolk (growers) : name + role tag, SunHat for growers; height fitted per person; Enabled follows the wearer's fade | motion follows the wearer | sound none | fx none
- Assets.Ui.FolkSay <- FolkTalk : one pooled paper card above the badge (Y offset -66, or -8 with no badge); held 4-6 s | motion pop in (PopScale 0.7 to 1), leave out (to 0.85) | sound none | fx none
- Assets.Ui.GrowerSign <- GrowerBeds : cloned as Workspace.ClientFx.Growers.Grower_<id>.Sign onto Bed<k>.BedSign; off while a player owns the bed | motion none (the giant pops) | sound none | fx none
- Assets.Ui.TrolleyCard (S1) <- FairFolk trip route : "Back for the bell" on the away grower's Cart | motion none | sound none | fx none
- ActionGui.Bubble.Buttons.TalkButton (S2) <- ActionBubble Mode "Talk" (WIDTH 66, LABEL_COPY ButtonTalk) : "Say hello" | motion ButtonFeel press | sound UiTap (ButtonFeel's, existing) | fx none
- The people <- FolkRoutes (9 routes), B4 triggers : acts Watch, Look, Point, Chat and Tend; the gathering at round time 520; cheers staggered 0-0.4 s; 48 lines in pools (sections 4-7) | motion settle turns | sound the existing Podium claps | fx none

FILES:
- Handoff: C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\games\giant-pumpkin\reports\v2\143-experience-handoff-drop4-1.md
- Replay chunks (35 files): C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\games\giant-pumpkin\ui\v2-d41-*.luau
  - writes 01-15, each starting with the place guard;
  - reads 00a-00i;
  - checks 98, 98b, 98c, 99;
  - capture rigs 90-90d and 92;
  - 91 holds the 21 short calls verbatim;
  - 97 is the rollback, not run.
  - Every file that ran was matched byte for byte against the run's 55 execute_luau calls.
- Captures (20 JPEGs): C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\games\giant-pumpkin\reports\v2\142-design-captures\
- These files are uncommitted. I did not commit, because other builders share this worktree.

ISSUES:
- #1 [LOW]: B5's line count disagrees with its table
  Location: architecture-v2-drop4-1.md B5
  Expected: one count   Actual: the table holds 48 keys; the text and the Task say 46
  Impact: Test 6 could count the wrong number
  Fix: architect — confirm 48. The handoff keeps all 48 keys, because keys never change.
- #2 [LOW]: the walkthrough and the UI Brief name a child "Name"
  Location: architecture walkthrough step 1 (PlayerGui.LoadingGui.Programme.List.Row1.Name.Text); UI Brief rows Row1..5.Name and FolkBadge.Plate.Name
  Expected: a reachable label   Actual: "Name" is the Instance property, so row.Name.Text errors. The built child is NameLabel.
  Impact: the computer-player's step 1 and Test 1 would fail
  Fix: architect — read Row1.NameLabel.Text, and use NameLabel in Test 1's names list.
- #3 [LOW]: the loading pictures cannot resolve yet
  Location: ReplicatedStorage.Shared.Config.Portraits (no Loading table); StarterPlayerScripts.Client.ClientState portraitImage (Items. and Crops. keys only)
  Expected: Portraits.Loading.Opening/Field/Weighoff/Week/Lantern   Actual: absent (commit 93b88c2 says the ids follow)
  Impact: until they land, the lead shows only the icon Glyph
  Fix: luau-scripter — add Portraits.Loading from art/loading/uploaded.json. LoadingScreen reads Portraits directly; add a "Loading." branch to portraitImage if a verify resolves keys through it (handoff Q6).
- #4 [LOW]: Skip in the jump corner is reasoned, not seen
  Location: LoadingGui.SkipButton at 844x390 (x 671-781, y 319-363)
  Expected: a tap on the curtain never jumps   Actual: not yet tried in play
  Impact: a tap meant for Skip could reach the jump button
  Fix: computer-player — confirm with touch emulation in play (handoff Q7).
- #5 [LOW]: the TrolleyCard face is set from the layout, not confirmed
  Location: ReplicatedStorage.Assets.Ui.TrolleyCard (Face Left, the Cart's -X face toward the green)
  Expected: the world-builder confirms the part and face (decision 6)   Actual: inferred from Trolley1..3.Cart
  Impact: the card could face away from players
  Fix: luau-scripter — set Face from the world-builder's report before S1 wires it (handoff Q3).

ROLLBACK:
- Run T-Interactive/games/giant-pumpkin/ui/v2-d41-97-rollback.luau through execute_luau (Edit). It starts with the place guard.
  - MODE "all" destroys exactly these: ReplicatedFirst.LoadingBackdrop, ReplicatedFirst.LoadingGui, ReplicatedStorage.Assets.Ui.FolkBadge, ReplicatedStorage.Assets.Ui.FolkSay, ReplicatedStorage.Assets.Ui.GrowerSign, ReplicatedStorage.Assets.Ui.TrolleyCard, StarterGui.ActionGui.Bubble.Buttons.TalkButton. It also removes any CoreGui rig named ZZ_D41Capture, ZZ_D41MobileCheck or ZZ_D41Measure; none is left now.
  - MODE "should" (the Monday 19 Oct cut, decision 6) destroys only Assets.Ui.TrolleyCard (S1) and ActionGui.Bubble.Buttons.TalkButton (S2).
- No shipped instance was changed. The only addition to a shipped gui is the new TalkButton. Chunks 06-08 and 13-15 changed only this run's own pieces, so destroying the trees undoes them too. Roll back any code that finds these Names together with them.
- Nothing was saved or published. I started and stopped no play session. All Edit work was finished and verified before another builder's play session began, and Studio is in that session now.

WAITING ON AIDEN:
- None

READY FOR REVIEW