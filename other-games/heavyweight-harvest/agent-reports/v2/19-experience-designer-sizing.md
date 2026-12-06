<!-- Filed by the Game Master, verbatim from the experience-designer's final message (2026-10-12): the agent could not
     write report files from its run. GM verification (execute_luau, Edit): CardBanner Size {0.35545, 0.17094}, aspect 4.5,
     MaxSize (405, 90); TitleLabel Pos Y 0.05 / Size Y 0.58 / text 14-26; DetailLabel Pos Y 0.64 / Size Y 0.29; Satchel Size X
     0.70, Stall Size X 0.58 (Y, Position, AnchorPoint unchanged); StarterGui holds only the five ScreenGuis, 367 GuiObjects,
     no temporary attributes. Accepted. Follow-up: #1 Col_jack by copy (GM: Copy.IndexFestival "Festival"; the header columns
     line up with the card columns, so the column cannot widen alone); NextLabel needs Stall.luau's ROAD_FROM/ROAD_SPAN moved
     with the Road, so it is buglist #6 with #2-#4 and the Day/Treats labels (#7-#10). -->
=== EXPERIENCE REPORT ===
Run: giant-pumpkin v2 drop 1, build micro-run 3 (two sizing fixes from the ui-designer's finisher pass)
Studio: 03036d08-6b45-4588-920b-ff86d4e10f7a (place "Giant Pumpkin Weigh-Off", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/19-experience-designer-sizing.md (I did not write it. This run's notes forbid subagents from writing report files, so the Game Master files this text verbatim.)
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2.md (C1)
Mode: build

SUMMARY: Both fixes are applied and measured in the engine's own layout.
- #3: the weigh-in card banner now shows the whole name ("Jack-o'-Lantern Peanut Pumpkin!" on two lines at 19 px on an 844x390 phone, 15 px at 667x375). All 42 card titles and 16 details fit from 640x360 up to desktop, and the banner touches nothing else on screen.
- #4: the Satchel and Stall are pixel-identical at 844x390, 812x375 and 1920x1080. At 667x375 they grow, and the clipped labels drop from 32 to 0 (Satchel) and 4 to 0 (Stall).
- New finding, not caused by this run (issue #1, MEDIUM): two labels still clip on 360 pt tall Android phones.

SPEC: none (input reports/v2/03-experience-spec.md was read, not changed)

BUILT:
- ScreenGuis: none new. Edited: MomentGui (moment overlay, ScreenInsets None), SatchelGui (panel, CoreUISafeInsets), StallGui (panel, CoreUISafeInsets).   Elements: 0 new, 5 resized, 3 modifiers retuned   FX templates: 0   Templates edited: none
- Mobile check: 844x390 issues 0, 1920x1080 issues 0, passes 2   Console clean: yes (only the two lines that were already there: the PlayerData Memory info line and an Assistant VirtualInput line)

- Changes to StarterGui.MomentGui.WeighIn.CardBanner. The banner grows downward only; its X width is unchanged, so it stays exactly as wide as RibbonBanner on every screen.
  - Size {0.35545, 0.14359} to {0.35545, 0.17094}
  - UIAspectRatioConstraint 5.357143 to 4.5
  - UISizeConstraint.MaxSize (405, 76) to (405, 90). This keeps the 1.35x desktop cap.
  - TitleLabel: Position Y 0.107143 to 0.05, Size Y 0.428571 to 0.58, UITextSizeConstraint MaxTextSize 31 to 26 (Min 14)
  - DetailLabel: Position Y 0.571429 to 0.64, Size Y 0.290 (was 0.303571)
  - Not touched: AnchorPoint (0,0), Position {0.065, 0.468}, the CardPortrait, and every Name.
- Changes to the panels: StarterGui.SatchelGui.Satchel Size X 0.580569 to 0.70, and StarterGui.StallGui.Stall Size X 0.478673 to 0.58. Y scale, Position and AnchorPoint are not touched.

- CardBanner results (my measurements, temporary device frames):
  - 844x390:
    - Banner: 300 x 56 before, 300 x 66.7 now.
    - Title box: 226 x 24 before, 226 x 38.7 now.
    - Before: 4 titles dropped their second line. Now: 42 of 42 titles and 16 of 16 details fit. The portrait grows from 56 to 67 px and stays 11 px clear of the text.
  - 1920x1080: banner 405 x 90, long titles on two lines at 26 px, 42 of 42 fit.
  - 812x375: banner 288 x 64. Before: 5 titles failed. Now: 42 of 42 fit.
  - 667x375: banner 237 x 52.7. Before: 6 titles and 3 details failed. Now: 42 of 42 and 16 of 16 fit.
  - 640x360, 800x360 and 1024x768: 42 of 42 and 16 of 16 fit.
  - 568x320: see issue #3.
  - The title set is 4 looks x 7 crops, plus 7 "row complete" and 7 new-card titles. The details cover multipliers 2 to 5 (with and without "new in your Index"), every row bonus up to +400,000 coins, and "New in your Index".
- CardBanner collisions at 844x390:
  - The card covers x 55-355, y 183-253 (shadow included).
  - The RibbonBanner shadow ends at y 179, so the gap is 4 px. This gap is unchanged, because the card only grows downward.
  - Plaque (x 511-747), SkipHint (y 346-376) and the HUD Purse (y 64-114, the coin flight target): no overlap.
  - Nothing sits in the 58 px top band or the 180 px jump zone.
  - CoinLayer is a full-screen layer at ZIndex 10, so the coins fly over the banner.
  - At 1920x1080 the gap to the ribbon is 96 px and nothing overlaps.
  - No collision at any other screen size.
- CardBanner slide-in: the banner's width did not change, so it still starts fully off-screen at X -0.4. Its right edge starts at -38 px (844x390), -30 px (667x375) and -363 px (1920x1080).
- Why the title cap went from 31 to 26: in the taller box, one-word names ("Lumina!") would have reached 31 px, louder than "New ribbon!" at 24 px. At 26 they sit level with the ribbon title on phones and stay under it on desktop (31). On desktop the title still sits above the 23 px detail.
- Panel results (safe area is the screen minus the 58 px top bar):
  - 844x390: Satchel 490 x 258 at (166, 120) and Stall 404 x 258 at (252, 120), before and after. 0 overflow. The panels end at x 656, left of the 180 px jump zone at x 664.
  - 1920x1080: 660.9 x 348 and 544.9 x 348, unchanged. 0 overflow.
  - 812x375: 467.9 x 246.3 and 385.7 x 246.3, unchanged. 0 overflow.
  - 667x375: Satchel grows from 387 x 204 to 467 x 246, Stall from 319 x 204 to 386 x 246. Overflow drops from 32 / 4 to 0 / 0.
    - The worst-case strings included "Peanut Pumpkin / Grows overnight", "Next year", "Legendary", "80,000", "+400,000 coins", "Brass Watering Can" and the longest Treats blurb.
  - On every size, the close buttons stay 44 px, nothing reaches the top band, and the panels never cover the Purse, GoalChip or BagButton.
  - At 667x375 the panels reach 71 px (Satchel) and 65 px (Stall) into the 180 px jump band (31 px before). They still clear the real jump button (x 572-642, y 285-355) by 14 and 20 px. Both panels are modal, so the player is not moving while they are open.
  - iPad 1024x768: the panels now reach the desktop cap (661 x 348 and 545 x 348; they were 594 x 313 and 490 x 313) and stay clear of the BagButton and the jump button.
- Static check (the ui-designer's step 8 snippet logic) found 8 flags in MomentGui, 12 in SatchelGui and 4 in StallGui. All of them are NO BACKDROP OR STROKE or LOW CONTRAST false positives: the snippet only looks at parent frames for a backdrop (this is the ui-designer's issue #6). The card text is #4a2e1a and #6b5240 on its sibling Face #fbf3df (luminance differences 0.75 and 0.61). There are no OFFSET SIZE, DUPLICATE, DEFAULT FONT, SMALL TEXT, INVISIBLE TEXT or SMALL TARGET flags.
- Capture: no eye saw the result.
  - `screen_capture` timed out twice.
  - A read-only PrintWindow grab of the Giant Pumpkin Studio window showed the viewport blank white. Studio is not rendering (KNOWN GOTCHAS).
  - Every number above comes from the engine's layout values (AbsoluteSize, TextFits, TextBounds) in temporary device frames. All of those frames were destroyed; StarterGui holds only its five ScreenGuis.
- Process note: my first three read-only measurement chunks created and destroyed a temporary frame before I added the Place guard line. The studio_id pointed at the only open Studio (Giant Pumpkin, placeId 94361761899405). Every chunk after that, including the three template writes, started with the guard.
- Nothing was saved or published. Studio is in Edit mode and I started no play session. None of this is in git: these are GUI properties, and the mirror holds scripts only.
- Rollback (Studio):
  - CardBanner: Size {0.35545, 0, 0.14359, 0}, AspectRatio 5.357143, MaxSize (405, 76)
  - TitleLabel: Position {0.22, 0, 0.107143, 0}, Size {0.753333, 0, 0.428571, 0}, MaxTextSize 31
  - DetailLabel: Position {0.22, 0, 0.571429, 0}, Size {0.753333, 0, 0.303571, 0}
  - Satchel Size X 0.580569, Stall Size X 0.478673

PRINCIPLES CHECK:
- 1 World first: PASS — sizing only. No panel was added or opens differently, and the weigh-in still plays in the world with its banners at the left edge.
- 2 Show, don't tell: PASS — the crop portrait on the card grows with the banner (56 to 67 px at 844x390), and the whole look + crop name now shows. Before, "Jack-o'-Lantern Peanut" lost "Pumpkin!".
- 3 Every action answers back: PASS — motion and sound are untouched. The banner still slides in by Position (settle), pops (PopScale) and leaves (leave); the panels still drop and settle.
- 4 One clear goal: PASS — the GoalChip is untouched. The panels still leave the purse and chip visible (panel tops at y 117-120 on phones; the purse and chip end at y 114 or above).
- 5 The fair is alive: PASS — out of scope; nothing in the world changed.
- 6 Players' words: PASS — no copy changed. The full names fit, and so do "Grows overnight" and "Next year" at 667x375 and above.
- 7 Phone first: RISK — fixed: every touched label fits at 844x390, 812x375, 667x375 and 1920x1080, and the panels are unchanged at 844x390. Still clipping, all from before this run: "Next cart" and "Harvest Festival" on 360 pt tall Android phones (issue #1), and the 568x320 leftovers (issue #3).
- 8 Calm, kind and honest: PASS — no purchase screen or copy changed. The Treats buy button and the close button scale together; close stays 44 px at every size measured.
- 9 Test hooks never shape the UI: PASS — every Name, the element tree and all walkthrough paths are unchanged; nothing was added or renamed.

HANDOFF:
- none (build micro-run 3): 0 elements, 0 moments, 0 open questions. No scripted behaviour changes, so 09-experience-handoff.md was not appended.
- StarterGui.MomentGui.WeighIn.CardBanner <- WeighIn.cardBanner (unchanged: Text, Image, Visible; slides by Position from BANNER_FROM_X to the home Position read at init) : taller box, two-line title | motion settle, pop, leave | sound the mutation's soundKey at 0.0 (unchanged) | fx none
- StarterGui.SatchelGui.Satchel <- Satchel (unchanged: Position drop + settle, PopScale) : wider X scale, identical at 844x390 | motion settle, leave | sound UiOpen, UiClose | fx none
- StarterGui.StallGui.Stall <- Stall (unchanged) : wider X scale, identical at 844x390 | motion settle, leave | sound UiOpen, UiClose | fx none

ISSUES:
#1 [MEDIUM]: "Next cart" and "Harvest Festival" clip on 360 pt tall phones (from before this run; this run did not change them)
Location: StarterGui.StallGui.Stall.CartRoad.NextLabel; StarterGui.SatchelGui.Satchel.Pages.IndexPage.Header.Col_jack
Expected: both labels whole.
Actual (800x360 and 640x360; safe area 302 px tall; both panels are height-limited there, before and after this run):
- NextLabel is 71 x 14.6 px. "Next cart" needs 73 px at 14 px, so only "Next" shows.
- Col_jack is 60 x 28.8 px. "Harvest" alone is 61 px, so the word breaks and a line drops.
- The same two labels clip on notched 812x375 iPhones, if CoreUISafeInsets applies the 44/44/21 px insets (an estimate: safe area 724 x 296).
- Also on these screens: six gift-tile "Day N" boxes are 13.5 px tall (the single line still shows), and the "Treats" tab label is marginal.
Impact: on most Android phones held sideways, the stall's cart road reads "Next" and the Index's festival column header shows a broken word.
Fix: experience-designer — one more sizing micro-run that re-splits the insides only (panel sizes stay):
- NextLabel: about 0.40-0.42 of CartRoad's width, with the Road moved right to match.
- Col_jack: wider, or a one-word IndexFestival copy (the Game Master's copy call).
- DayLabel: a larger height share, so its boxes reach 14 px.
- Verify at 800x360 and 724x296.

#2 [LOW]: RibbonBanner detail loses "coins" for 5-digit ribbons on 16:9 phones (from before this run)
Location: StarterGui.MomentGui.WeighIn.RibbonBanner.DetailLabel
Expected: "12,000 lbs · +12,000 coins" whole.
Actual: at 667x375 the box is 178.6 x 13.4 px and the string is 179 px at 14 px, so it wraps and the second line drops ("12,000 lbs · +12,000"). Same at 640x360 (box 171 x 12.9). It is fine at 844x390, 812x375, 800x360 and on desktop.
Impact: a Gold repeat above 10,000 lbs on an iPhone 8-class phone loses the word "coins".
Fix: experience-designer + luau-scripter:
- Set RibbonBanner and CardBanner Size X from 0.35545 to 0.45, together.
- Both banners stay identical at 844x390, 812x375, 800x360 and 1920x1080, and the pair keeps the same width on every screen (both reach 0.769 x the screen height once height-limited).
- Tested on clones: at 667x375 the ribbon becomes 288 x 53.9 with no detail failures, and the card then also fits at 568x320 (this closes #3).
- It needs WeighIn's BANNER_FROM_X changed from -0.4 to -0.5 (luau-scripter), because at -0.4 a 21 px sliver of the wider banner shows at slide start on 667x375.

#3 [LOW]: CardBanner at 568x320 (iPhone SE 1st-generation class) still drops line 2 of 23 two-line titles
Location: StarterGui.MomentGui.WeighIn.CardBanner.TitleLabel
Expected: two lines at 14 px.   Actual: the title box is 152 x 26 px (two lines need 28). The single-line details still show.
Impact: a ten-year-old phone class loses the end of long names.
Deliberate: I kept the card exactly as wide as the RibbonBanner on every screen instead of growing it alone. A 0.45 card on its own would be up to 51 px wider than the ribbon on 16:9 phones and iPads, and would show a sliver at slide start.
Fix: the paired change in #2.

#4 [LOW]: SkipHint's text area is shorter than its 14 px text on 16:9 phones (from before this run)
Location: StarterGui.MomentGui.WeighIn.SkipHint
Expected: the text fits at 14 px.   Actual: at 667x375 the pill is 101 x 23.7 px with 6 + 6 px padding, which leaves 11.7 px. The single line still shows, drawn over the padding (TextFits false).
Impact: cosmetic. The pill looks cramped on a player's 2nd to 4th weigh-ins.
Fix: ui-designer — SkipHint UIPadding top/bottom from 6 to 4 px. Or experience-designer — Size Y share from 0.0769 to about 0.09, with the aspect re-derived.

WAITING ON AIDEN:
- None

READY FOR REVIEW
