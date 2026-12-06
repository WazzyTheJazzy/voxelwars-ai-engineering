=== EXPERIENCE REPORT ===
Run: giant-pumpkin v2 drop 4 "Prize Pumpkin Season", build step 4
Studio: 73b7c827-a7bd-4eeb-b16d-89d18dce8cca (place "Giant Pumpkin Weigh-Off", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/107-experience-designer-build-drop4.md (the Game Master files this text there; I wrote no report file)
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop4.md
Mode: build

SUMMARY: Every row of Drop 4's UI Brief is built in Studio under its exact Name: 796 instances, all shipping empty or hidden.
- On screen: the fair-evening chip and the countdown caption on the HUD; the Prize bubble (Tend and Lantern face); the Prize banner; the lantern-face picker; a six-tab satchel with the scrolling Season page; the stall's "New this week" badge and "Until" line.
- In the world: nine signs and boards (234 instances) on the field's existing parts.
- Templates: the ripe beacon, the moon and the TendBurst effect.
- Your mid-run fix is also in: the scrollbar-inset change (replay file 19). It stops the Seeds cards flickering, and I reproduced the flicker in Edit before fixing it.
- Screen UI passes the mobile check with 0 problems at 844x390, 667x375 and 1920x1080.
- The handoff (report 108) gives build step 5 the driver, motion, sound and effect for every element.
- What still hurts the player: the lantern string hides parts of both race boards from the FieldPath, and long names push the weight off the board rows.

SPEC: none (build mode; the architecture is the spec)

BUILT:
- ScreenGuis:
  - SeasonGui (new: the FacePicker; panel layer, DisplayOrder 30, ResetOnSpawn false, CoreUISafeInsets).
  - Edited: HudGui (CoreUISafeInsets), ActionGui, MomentGui, SatchelGui, StallGui.
- Elements: 796 instances added, counted by v2-d4-00t:

| Tree | Instances |
|---|---|
| HudGui.EventChip | 20 |
| ActionGui.Bubble.Buttons.TendButton | 28 |
| ActionGui.Bubble.Buttons.FaceButton | 22 |
| MomentGui.PrizeBanner | 15 |
| StarterGui.SeasonGui | 102 |
| Satchel.Tabs.SeasonTab | 15 |
| Satchel.Pages.SeasonPage | 332 |
| Stall RowTemplate NewBadge + UntilLabel | 7 |
| FestivalField.Entrance.ArchSign.SignGui | 6 |
| PrizeBeds.Bed1..6.BedSign.SignGui | 132 |
| WeekRaceBoard and PrizeRaceBoard .RaceFace.RaceGui | 96 |
| Assets.Ui.RipeBeacon | 14 |
| Assets.Ui.MoonBillboard | 4 |
| Assets.Fx.TendBurst | 3 |

- FX templates: 1 new (TendBurst). JackGlow already existed.
- Templates edited: StallGui.Stall.Cards.RowTemplate (+NewBadge, +UntilLabel). New: Assets.Ui.RipeBeacon and Assets.Ui.MoonBillboard (Brightness 2 after capture 11).
- World GUIs: only SurfaceGuis under the world-builder's existing parts. No Map part was created, moved, renamed or re-parented. They carry no attributes and ride with their Drop 4 units through world/d4-90.
- Shipped values changed:
  - HudGui.RoundMarker.Caption.Size: {1.4,0,0.66,0} → {1.4,16,0.66,0}.
  - The tab row: Seeds 1, Index 2, Season 3, Treats 4, then Gift 5 and Ribbons 6 as icon-only tabs.
  - File 19 (your request) on five ScrollingFrames: the scrolling axis's inset becomes None, and UIPadding reserves the bar's 6 px strip:

| ScrollingFrame | Axis | UIPadding change |
|---|---|---|
| StallGui.Stall.Cards | X | PaddingBottom 5 → 11 |
| Satchel.Pages.SeedsPage.List | X | PaddingBottom 5 → 11 |
| Satchel.Pages.TreatsPage.List | X | PaddingBottom 5 → 11 |
| Satchel.Pages.IndexPage.Rows | Y | PaddingRight 2 → 8 |
| Satchel.Pages.SeasonPage | Y | PaddingRight 4 → 10 |

  - File 20: the stall card's UntilLabel widened from 0.94 to 0.98 of the card, because the card is now 6 px smaller.
- Fixes made after looking at the captures:
  - File 14: Faces moved under FacePicker, so the Name path is exact.
  - File 15: TendButton label up to 24 px; the days pill turned dark wood.
  - File 16: the ring renamed `Selected` → `PickedRing`, because `Selected` collided with the GuiObject property.
  - File 17: bed signs re-laid so no text sits in the band the walk hides; MoonBillboard Brightness 1.15 → 2.
  - File 18: the FacePicker title stays on one line at 15 px.
- Scrollbar flicker, before and after (v2-d4-98b, identical code both times):
  - Before: SeedsPage.List with 4 seed kinds showed two card sizes within 30 frames: 105.8x180.1 and 109.3x186.1 at 844x390, 100.4x170.9 and 104.0x176.9 at 667x375, 145.6x247.8 and 149.1x253.8 at 1920x1080. The console logged "Maximum event re-entrancy depth exceeded for Object.AbsoluteContentSizeChanged" three times, once for each flickering list.
  - After: one size on every list at every screen size. Cards with their shadow end 2 px above the bar strip; rows end 2 px (Index) and 4 px (Season) left of it. PlantButton and BuyButton stay at least 44 px. Every label fits. 0 problems.
- Mobile check: 844x390 issues 0, 667x375 issues 0, 1920x1080 issues 0, passes 5 (v2-d4-98). Pass 1 had 3 false alarms; pass 4 found the UntilLabel fit, fixed by file 20. v2-d4-99b verify: 244 checked, 0 missing, 0 wrong, 0 not empty, 0 duplicate names, 0 static issues, 0 TextBoxes.
- Console clean: no, but nothing in it is from my writes.
  - The three re-entrancy lines are the reproduced loop from 98b's first run, which built only CoreGui clones.
  - The rest are the scripter's D16 store lines and another agent's read of Lighting.Technology.
- State left in Studio:
  - Nothing saved or published, and no play session started; Studio stayed in Edit.
  - The capture rig was cleaned up: no ZZ_ objects in CoreGui, and the camera is back at (89,15,-147) with FOV 70.
  - The capture script had re-maximised the Studio window on the primary monitor.

MOBILE SAFETY (measured by v2-d4-98 pass 5, in screen px):
- **EventChip:**

| Screen | Rect | Clearance |
|---|---|---|
| 844x390 | x 16-187.6, y 120-164 | thumbstick zone top 167.6; clear of purse, goal chip, marker, caption, bag and the 58 px band |
| 667x375 | y 113.7-157.7 | zone top 162.6 |
| 1920x1080 | 234x60 | — |

- **Caption** "Weigh-off in 10:00": 16 px, 152 of 157 px at 844x390; 14 px, 133 of 139 px at 667x375. It clears the bag (caption face x 560-730, bag from 762).
- **Prize bubble:**
  - 318x96 at 844x390. TendButton 208x82 (197x77.7 at 667x375); FaceButton 84x82.
  - "Next tend in 23h 59m" fits: 131 of 133 px, and 122 of 126 px.
- **PrizeBanner:**
  - 844x390: 360x44 at y 118.9-162.9. With its shadow it ends at 166.9, above the thumbstick zone (167.6).
  - 667x375: 333.5x40.8, ending at 159.1 (zone 162.6). Its portrait's top is at 92.6, below the 58 px band.
- **FacePicker:** 244x220 at x 16-260, y 120-340. Faces 65.4x66.6 (88x90 on desktop); CloseButton 44x44; title on one line at 15 px (151 of 161 px); clear of the jump zone.
- **Tabs** at 844x390: 78.7, 75.6, 88.2, 85.0, 46.2 and 46.2 px wide, all 44 tall. The row ends 8.4 px before the CloseButton (5.9 at 667x375, 11.3 at 1920x1080). Labels fit at 14-15 px.
- **SeasonPage:** content 1235 px, about 6.1 screens of 204 px. Race rows are 22 px and 20.9 px tall with 15 px names. Every sample fits, including "Sophisticated_Gardener" and "123,456 lbs". ShowMe button 131x44.
- **Stall card:** 109.3x186 at 844x390 and 104x177 at 667x375. "New this week" fits (83 of 87 px at 667x375). "Until Fri 12:00 PM" is 101 of 101 px at 667x375; the handoff's shorter format ("Until Fri 4 PM", "Until Sat 12 AM": 74-91 px) gives the margin. The name's first line ends above UntilLabel.
- **World text** (on an 844x390 phone, Classic camera, pitch 10/15/20°):
  - Race-board rows: 11.9 px from the FieldPath centre, 14.1 px from its east edge, 17 px two studs from the board.
  - Bed owner line: 12.5-13.4 px from the BedWalk centre, 14.3-15.8 px two studs in front.
  - Arch: 17-21 px at the gate front, 13-16 px 11 studs out.
  - Bed sign text now clears the walk-hidden band (world y 0.40-0.63); the days baseline is at y 0.70.

PRINCIPLES CHECK:
- 1 World first: PASS. The season lives in the world:
  - the arch, six beds named for their growers and two race boards in the field;
  - the giant itself, with a lantern face in Halloween week;
  - the moon behind the windmill in the weigh-in shot;
  - the evening tints.
  The only new panel is the six-face picker, a real choice. The Season tab lives inside the existing satchel.
- 2 Show, don't tell: PASS. Every named thing shows its picture:
  - the Prize Pumpkin portrait on the TendButton, Season tab, PrizeCard and banner;
  - the medal pictures in the Medals row and on the medal banner;
  - the evening's portrait and tint on the chip and in the Evenings rows;
  - crop portraits on the WeekCard and stall cards;
  - the six faces as pictures, and the moon as a picture in the sky (capture 11).
- 3 Every action answers back: PASS (by design, wired in step 5). Every A7 action has a sound, a motion, a number and an effect in handoff sections 3 and 9. Every key exists in Balance.Audio, and TendBurst is built.
- 4 One clear goal: PASS. The goal is always one thing on screen:
  - the goal chip's Prize goal;
  - the TendButton's "+220 lbs" or "Next tend in 2h 40m";
  - the banner's next medal ("Bronze at 2,500 lbs");
  - the Medals row's outline on the next tier.
  No instruction list.
- 5 The fair is alive: PASS. Lit lantern faces at Lantern Night, gold motes and frost flecks, a moon, other players' names on beds and boards. RISK on the boards themselves: the lantern string strips across them (#1).
- 6 Players' words: PASS. lbs, coins, "Next tend in 2h 40m" (never seconds), "Starts in 1:59", "New this week", "Until Fri 4 PM". The proposed copy words drop the event name that would otherwise repeat (#7).
- 7 Phone first: RISK. All screen UI has 0 problems at both phone sizes and on desktop. World text read from the middle of a path is below 14 px (board rows 11.9, bed owners 12.5-13.4); it reaches 14 px from the board side of the path or two studs in front (#3). The lantern string also blocks some board rows (#1).
- 8 Calm, kind and honest: PASS.
  - Nothing season-related sits beside a Robux price: the chip and captions hide on Treats.
  - No pressure copy. The dimmed TendButton says when, never "hurry".
  - The weekly race says boosts and passes count. Odds are never shown ("More Golden pumpkins").
  - No wheel, reel or spinning needle.
- 9 Test hooks never shape the UI: PASS. Hooks are attributes and stable Names: EventKind, LeftSeconds, BannerKind, FaceIndex, Mode "Prize", OpenTab "Season", CaptionKind. Visible text is never a hook. PortraitKey attributes record what each picture shows and are never read by gameplay.

KID SAFETY:
- No TextBox anywhere in StarterGui (99b: 0).
- No free text: race rows and bed signs show only server-written DisplayNames and lbs, and lantern faces are pick-from-list (six fixed designs).
- Nothing season-related beside a Robux price: the event chip and the countdown caption hide while Treats shows (MUST, handoff 1.1 and 1.2). The stall badge and Until line sit on coin-priced seed cards only.
- No gambling look: the face picker shows all six faces with no roll, and no reveal, reel, wheel or loot-box framing exists. Friendly moon, warm lanterns, no scary faces.
- No product, price, receipt or remote was touched.

HANDOFF:
- T-Interactive/games/giant-pumpkin/reports/v2/108-experience-handoff-drop4.md (build): 16 elements, 8 moments, 5 open questions.
- Element lines (driver : behaviour | motion | sound | fx):
  - HudGui.EventChip <- ReplicatedStorage FairEvent / FairEventEndsAt / FairEventNext / FairEventNextAt, PumpkinsSold >= 1 : shows the evening (icon, tint, name, "12:34 left" / "Starts in 1:59"); hides on Treats, during moments, while the moment slot is used and (proposal) while a panel is open; tap opens Satchel "Season" at the evenings | motion pop / leave, bump on tap | sound the row's soundKey (Sparkle / Frost / Moon / Jack) at the start, UiTap | fx none.
  - HudGui.RoundMarker.Caption.Face.CaptionLabel <- ContestEndsAt (server time) : "Weigh-off in m:ss" (CaptionKind Countdown), "Weigh-off now!" (Now); hides on Treats | motion settle (existing) | sound — | fx —.
  - ActionGui.Bubble.Buttons.TendButton <- PrizeTendDays, PrizeReady, PrizeTendsToday, PrizeNextTendAt (Mode "Prize") : Plant / Tend "+N lbs" / "Tended today" with "Next tend in 2h 40m", dimmed (disc 0.3, portrait 0.45, label 0.35, status 0); WIDTH 208 | motion Glow float, wiggle on a refused tap | sound UiTap | fx — (the tend's effects are on the banner line).
  - ActionGui.Bubble.Buttons.FaceButton <- Dressing "halloween", PrizeTendDays > 0, PrizeFace : opens the FacePicker; WIDTH 84; F key | motion bubble pop | sound UiTap | fx —.
  - MomentGui.PrizeBanner <- Ui_Notify 29 PrizeTended (a, b, c, d) and medal crossings : Planted 3 s / Tend 2 s / Medal 3 s, under the moment lock | motion pop in (medal: settle), leave out | sound Plant + Ripe / Water + GrowStep {volume = 3} / Record + Claps | fx DirtPuff / WaterSplash + TendBurst / Confetti.
  - SeasonGui.FacePicker.Faces.Face1..6 <- PrizeFace : PickedRing on the current face; tap fires Season_Face(FaceIndex); SeasonGui must join FairClient's guis and ButtonFeel.init | motion pop open, leave close, bump on confirm | sound UiOpen / UiClose, UiTap, Jack | fx JackGlow on the giant.
  - SatchelGui.Satchel.Tabs.SeasonTab.Dot <- PrizeReady while the tab is not open : on | — | — | —.
  - SatchelGui.Satchel.Pages.SeasonPage <- Season*, Prize*, WeekRace* and PrizeRace* attributes : 8 sections, fitCanvas | motion bump on your own race row when the rank changes | — | —.
  - StallGui Card_<cropId>.NewBadge / .UntilLabel <- crop.season, isCropOnSale, saleEndsAt : "New this week", "Until Fri 4 PM"; NameLabel Top; the moon hint skips these cards | — | — | —.
  - FestivalField ArchSign / BedSign SignGui and the RaceFace RaceGuis <- SeasonService.writeArchSign / writeBed, StandingsService.writeBoard : server text only | — | — | —.
  - Assets.Ui.RipeBeacon <- own ripe pumpkin while you are more than 40 studs from your ArrivalPoint (PatchView) : a beacon over the pumpkin, 5 at most | motion pop, float bob | — | —.
  - Assets.Ui.MoonBillboard <- FairEvent = harvestmoon : on a Workspace.Terrain attachment at (656.6, 118.6, 288.7) with offsets at zero | motion 2.5 s fade | sound Moon (the evening's start) | fx —.
  - Assets.Fx.TendBurst <- the day's first tend : Fx.burst at the giant's top, 24 | — | Water + GrowStep | fx TendBurst.
  - The five ScrollingFrames (file 19): nothing to wire. Keep fitCanvas and the content + 8 px rule; never set an inset back to ScrollBar (handoff 6.1).

ISSUES:

#1 [MEDIUM]: The lantern string blocks the race boards from the FieldPath
Location: Workspace.Map.FestivalField.Decor.LanternString_Path (Posts union x 95.5, z -137.25..-63.75, y 0-10; Lights union y 8.8) in front of WeekRaceBoard and PrizeRaceBoard RaceFace (face x 98.75); capture 08; ui/v2-d4-00p
Expected: board titles and rows readable from the path   Actual: raycasts from eyes on the path hit Posts on 6 of 32 sight lines (row ends, titles); in capture 08 the Lights bar crosses both title bands and the posts hide ranks and first letters
Impact: the two boards that carry the season's social proof read as broken from where players walk
Fix: world-builder — leave a gap in the string at z -91..-121 (no post in front of a board), or move it west of the path (x about 84.5)

#2 [MEDIUM]: Board rows drop the weight first for long names
Location: StandingsService.boardRow with Content.Text.BoardRow "%d. %s: %s lbs" into RaceGui.Row1..Row5 (Nunito Heavy 54, 568 px, AtEnd)
Expected: rank, name and lbs   Actual: "1. Partydude896: 12,345 lbs" already uses 555 of 568 px; a DisplayName longer than about 12 letters loses the lbs to "..."
Impact: the number players race for disappears for many real names
Fix: architect + luau-scripter — a field-board row "%d. %s lbs · %s" (lbs before the name), so truncation eats the end of the name (handoff 11)

#3 [LOW]: World text is below 14 px from the middle of the paths
Location: RaceGui rows (0.9-stud letters), BedSign OwnerLabel (0.9 stud); ui/v2-d4-00o
Expected: names and lbs at 14 px from the FieldPath (UI Brief)   Actual: board rows 11.9 px from the path centre, 14.1 px from its east edge; bed owners 12.5-13.4 px from the walk centre, 14.3-15.8 px two studs in front
Impact: readable after a step or two toward the board or sign; the Season tab shows the same rows at 15 px
Fix: architect — accept "from the board side of the path", or a larger board (world-builder) together with #2 so rows can grow to 64 px

#4 [LOW]: The bed signs stand 0.5 stud lower than the architecture
Location: FestivalField.PrizeBeds.Bed1..6.BedSign (centre y 1.5; the architecture table says y 2)
Expected: bottom at y 0.5   Actual: bottom at y 0; the BedWalk, one stud in front, hides the sign below world y 0.40-0.63 (capture 09 before file 17)
Impact: worked around by file 17 (owner text 76 → 72, every glyph above the band)
Fix: world-builder — raise all six BedSigns by 0.5 stud (their SignGuis ride along); experience-designer can then restore owner text 76

#5 [LOW]: "Your pumpkin could be here" on every empty board row
Location: StandingsService.writeBoard
Expected: the invitation once   Actual: all five rows on an empty board say it
Fix: luau-scripter — write Text.RaceEmpty on the first empty row only, and "" after it

#6 [LOW]: The bed sign never shows the medal
Location: architecture A2 ("the bed sign shows the medal"); SeasonService.writeBed
Expected: the medal on the sign   Actual: no writer, and no room on the 6 x 3 sign
Fix: architect — drop it from A2, or add it to the days line ("Tended 12 days · Gold", about 370 of 432 px at 46)

#7 [LOW]: The event copy repeats the event's name
Location: Content.Copy.EventLeft "{event} · {time} left" and EventSoon "{event} in {time}" in HudGui.EventChip.TimeLabel and the Evenings rows, beside a NameLabel that already shows the name
Expected: the time beside the name   Actual: the name twice
Fix: luau-scripter — new words with the keys unchanged: "{time} left", "Starts in {time}", and WeekNext "Next: {crop} · {date}"

#8 [LOW]: The lantern faces are faint at phone size
Location: Config.Portraits Items.Face_<id> shown in SeasonGui.FacePicker.Faces.Face1..6 (65.4 x 66.6 px at 844x390); capture 06
Expected: six faces told apart at a glance   Actual: pale yellow carving on orange; smile and sleepy look close
Fix: experience-designer — direct a re-render with the Game Master's portrait tool (tools/portraits_drop4.py): darker, larger carved features; no layout change

LUAU-NOTES CANDIDATES (measured this run, for KNOWN GOTCHAS):
- Setting TextWrapped = false on a TextScaled label also turns TextScaled off (file 17, put back by file 18).
- A BillboardGui's StudsOffsetWorldSpace turned with its rotated Adornee (Windmill.Window at 65.5°; the moon drew 1066 px off). Adorn world-placed billboards to an unrotated Terrain attachment.
- A child named like a GuiObject property (`Selected`) is shadowed by the property on dotted access.
- A ScrollingFrame with ScrollBarInset = ScrollBar whose content is sized from the frame (Scale plus an aspect ratio) can loop forever. Under a canvas re-fit it also logs "Maximum event re-entrancy depth exceeded". Reserve the bar with UIPadding instead.
- AbsoluteWindowSize still subtracts the bar when the inset is None.
- A UIScale does not scale UITextSizeConstraint limits.

ROLLBACK:
- ui/v2-d4-97-rollback.luau (place guard; not run). Selene parses it: no errors, only style warnings.
- It destroys:
  - HudGui.EventChip;
  - ActionGui.Bubble.Buttons.TendButton and FaceButton;
  - MomentGui.PrizeBanner;
  - StarterGui.SeasonGui;
  - SatchelGui.Satchel.Tabs.SeasonTab and Pages.SeasonPage;
  - StallGui.Stall.Cards.RowTemplate.NewBadge and UntilLabel;
  - the 9 world GUIs (Entrance.ArchSign.SignGui, Bed1..6.BedSign.SignGui, both RaceFace.RaceGui), found in Workspace.Map or ServerStorage.Drop4Stage by parent name; it asserts 9 or 0;
  - ReplicatedStorage.Assets.Ui.RipeBeacon and MoonBillboard;
  - ReplicatedStorage.Assets.Fx.TendBurst.
- It restores HudGui.RoundMarker.Caption.Size to {1.4,0,0.66,0} and the Drop 2 tab layout: orders 1-5, widths 84/81/90/70/100 of a 441 px row, labels shown.
- With UNDO_SCROLLBAR_FIX = true it also puts back the four older ScrollingFrames' ScrollBar insets and paddings (Bottom 5; Index Right 2). That brings the Seeds flicker back, so it defaults to false.
- Roll back any step 5 script that finds these Names together with the UI.
- No Studio save happened, so a session restore also undoes everything.

WAITING ON AIDEN:
- None

Files (all under C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\games\giant-pumpkin\):
- reports\v2\108-experience-handoff-drop4.md (the handoff).
- reports\v2\107-design-captures\01 … 11 (PNG, 2272x1153):
  - 01 HUD, event chip and Prize bubble;
  - 02 Prize banner;
  - 03-05 Season tab: top, evenings, weekly race;
  - 06 face picker;
  - 07 stall fall card;
  - 08 race boards from the FieldPath;
  - 09 bed signs from the BedWalk, after file 17;
  - 10 arch sign;
  - 11 Harvest Moon behind the windmill.
- ui\v2-d4-*.luau (56 files):
  - writes 01-20, each starting with the place guard;
  - reads 00a-00w;
  - checks 98, 98a, 98b, 99, 99b;
  - capture rigs 90, 90b, 90c;
  - records 91 (every capture call), 92 (moon probes), 93 (title probes), 94 (final reads);
  - 97 rollback.
  Each block equals what ran, checked against the session transcript.

READY FOR REVIEW