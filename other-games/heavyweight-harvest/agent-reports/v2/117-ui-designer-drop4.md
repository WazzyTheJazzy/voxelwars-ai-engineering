=== UI REPORT ===
Cycle: giant-pumpkin v2 drop 4 "Prize Pumpkin Season", step 4b (ui-designer finisher), after the code review PASS (reports/v2/116)
Studio: 73b7c827-a7bd-4eeb-b16d-89d18dce8cca (place "Giant Pumpkin Weigh-Off", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/117-ui-designer-drop4.md (returned here; the Game Master files it)
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop4.md (UI Brief, Mobile Checklist, decisions 14-22); handoff reports/v2/108 (sections 0, 6.1, 12)
Reviewer verdict seen: PASS (reports/v2/116: VERDICT: PASS, 0 issues; Studio equals the mirror at 1408c4c)

READ FIRST:
- Changed: 25 elements, all in the field's world GUIs. Nothing under StarterGui changed (baseline diff empty, all six ScreenGuis hash-identical). Item 1: the six bed signs re-laid with the owner line back at 76. Item 2: the arch panel's default-named corner is now `Corner`. Item 3 needed no change. Item 4 found no failure that a finisher can fix; two locale-dependent text overflows go to the scripter (issues #1, #2).
- Item 1's "prove it fits on the longest realistic text" is NOT met at 76, and I did not claim it. "Sophisticated_Gardener's Prize Pumpkin" (38 characters) needs three lines of 76; two lines hold 29 characters. On the sign it reads "Sophisticated_ / Gardener's...": the whole name and its 's show, the suffix is cut (capture 03). Typical names fit whole. 56 px is the first size that holds all 38 characters. I applied 76 as instructed; the decision is yours (issue #3).
- No UIAnimations or any script written. Nothing saved or published. No play session.

UI DESIGNED: 25 elements modified
- 24 GuiObjects: Panel, PanelShadow, OwnerLabel and DaysLabel on each of the six BedSign SurfaceGuis (the six signs were identical and still are).
- 1 modifier renamed: Entrance.ArchSign.SignGui.Panel.UICorner -> Corner (item 2).
- Screen UI (HUD chip and caption, bubble, banner, picker, tabs, Season page, stall card): audited, 0 modified.

THEME:
- Source: established theme (repeat pass; the shipped v2 look, nothing redesigned)
- Palette: primary RGB(138, 90, 53) wood, secondary RGB(243, 227, 195) cream, accent RGB(92, 154, 60) leaf, text RGB(74, 46, 26) ink, alert RGB(200, 71, 58) fair red
- Fonts: Luckiest Guy (titles, numbers, buttons), Nunito Heavy / ExtraBold / Bold (names, body)   Corners: buttons 10 px, panels 14 px (the sign panels 10 px, the face tiles 12 px)   Stroke: 1.5-3 px ink, Contextual outlines on light text over colour
- Animation: no UIAnimations written (the run forbids it; ButtonFeel owns hover and press, UI Brief)   Polish pass: incremental (finisher)

ELEMENT MAP:
- HudGui (Enabled true, DisplayOrder 10, buttons 4):
  - EventChip (ImageButton, conditional, ships hidden, UiSkipAnim true): POLISHED. 171.6 x 44.0 at 844x390, 812x375 and 667x375 (234 x 60 at 1920x1080). Text fits for all four evenings and every time string.
  - RoundMarker.Caption (Frame, conditional, Face.CaptionLabel): POLISHED. All 8 caption strings fit; clear of the BagButton.
- ActionGui (Enabled true, DisplayOrder 20, buttons 10):
  - Bubble.Buttons.TendButton and FaceButton (ImageButton, conditional; Label, StatusLabel, Glow, dim states script-driven): POLISHED. 208 x 82 and 84 x 82 at 844x390; 197 x 77.7 and 79.6 x 77.7 at 812x375 and 667x375.
- MomentGui (Enabled true, DisplayOrder 40, buttons 2):
  - PrizeBanner (Frame, hidden, runs under the moment lock): POLISHED. DetailLabel overflows on 667x375 in es/fr/pt (issue #2).
- StallGui (Enabled true, DisplayOrder 30, buttons 2):
  - Cards.RowTemplate.NewBadge (with Label): POLISHED. Lies exactly over the RarityPill, clear of the MoonBadge.
  - Cards.RowTemplate.UntilLabel: POLISHED, but it clips for some time zones and locales on 812x375 and 667x375 (issue #1).
- SatchelGui (Enabled true, DisplayOrder 30, buttons 12):
  - Satchel.Tabs (6 tabs): POLISHED. 78.7, 75.6, 88.2, 85.0, 46.2, 46.2 px wide at 844x390; 44.0 px at 667x375; the row ends 8.4 / 6.0 / 5.9 px before the CloseButton.
  - Pages.SeasonPage (ScrollingFrame, hidden, inset None kept): POLISHED. All labels fit with the real strings, including the widest dates in 19 locales and 39 time zones. 6.1 screens; race rows 22.0 / 20.9 px with 15 px text.
- SeasonGui (Enabled true, DisplayOrder 30, buttons 7):
  - FacePicker (Frame, hidden) with Title, CloseButton, Faces.Face1..6: POLISHED. 244 x 220 at all three phones.
- World GUIs (SurfaceGuis under Workspace.Map.FestivalField; server-written, ship empty):
  - Entrance.ArchSign.SignGui: NEWLY POLISHED (the corner renamed; "Prize Pumpkin / Field" is 2 lines of 50 in a 472 x 115 box).
  - PrizeBeds.Bed1..Bed6.BedSign.SignGui: NEWLY POLISHED (re-laid, see MODIFICATIONS).
  - WeekRaceBoard.RaceFace.RaceGui and PrizeRaceBoard.RaceFace.RaceGui: POLISHED, unchanged. The two are identical in all 47 lines (colours, fonts, boxes).
- UNPOLISHED: none. RUNTIME-CREATED: none (script_grep: no Instance.new of TextLabel, Frame, ScreenGui, TextButton, ImageButton or ImageLabel in any script).

MODIFICATIONS:
- Colours: 0   Fonts: 0 (TextSize on 12 world labels: OwnerLabel 72 -> 76 and DaysLabel 46 -> 44, on each of six)   UICorners: +0 (390 across StarterGui and the eight field GUIs; 1 renamed)   UIStrokes: +0 (326)   UIGradients: +0 (26)
- UIPaddings: +0 (10 in StarterGui)   UISizeConstraints 44x44: +0 (44 in StarterGui)   UITextSizeConstraints: +0 (160)   Offset-to-Scale: 0
- The bed-sign re-lay (canvas 480 x 240 px, same on all six; the sign stands at y 2 now, chunk 53):
  - Panel and PanelShadow height 0.7833 -> 0.8667 (panel rows 12-200 -> 12-220, shadow 16-224). Positions unchanged. The wood band below is 20 rows, as in file 11.
  - OwnerLabel: TextSize 72 -> 76, Position Y 0.075 -> 0.0708 (row 17), Size 0.9 x 0.6 -> 0.9167 x 0.64 (440 x 153.6 px). Two lines of 76 need 152 px; the old 144 px box held one line at 76. The 440 px width gives "Partydude896's" 10 px of slack (430 of 440; it was 2 px in 432).
  - DaysLabel: TextSize 46 -> 44, Position Y 0.625 -> 0.7125 (row 171), Size 0.9 x 0.1917 -> 0.9167 x 0.1917 (440 x 46 px). "Tended 34 days · Champion" is 452 px at 46 (cut in a 432 or 440 px label) and 428 px at 44.
  - Sight lines (raycast, 12 poses per sign: pitch 10, 15, 20 degrees x standing 1.5, 4.5, 6.5, 8.5 studs from the face): rows 0-220 (world y 0.75 and up) are seen from every pose; the best pose sees all 240. The hidden band is up to 20 rows (the handoff estimated 10). The panel ends at row 220, the days box at 217, the owner text block at 169.
- UIAnimations created/updated: 0   Check passes (step 8, max 3): 3 (51 and 51b screen audits, 57 closing check; no ScreenGui needed a fix pass)   Already polished, skipped: all 749 GuiObjects under StarterGui
- Runtime UI detected: None

MOBILE SAFETY:
- Major elements Scale-sized: yes. Exceptions: HudGui.BagButton Position Y offset -122 px (Drop 1, unchanged; the only offset over 32 px in all of StarterGui). Drop 4 carries only small offsets (Caption width +16, Portrait -12, PickedRing +8, KeyHints 3-7 px).
- Min effective text size: 14. Every TextScaled label has a UITextSizeConstraint with MinTextSize 14 or more (lint: 0 findings); every fixed label is 14 or more (race rows 15). TextFits true for 111 labels at each of 4 device sizes with the real strings, except the two locale cases in issues #1 and #2.   TextScaled elements clamped to 14: 160 of 160
- Min interactive height at 375 pt: 44.0 px (EventChip at 667x375 and 812x375; Gift and Ribbons tabs and FacePicker.CloseButton are 44.0 px wide)   UISizeConstraint 44x44 on 12 of 12 non-grid Drop 4 buttons. The six face buttons are UIGridLayout cells under the picker's own 244 x 220 minimum: at least 65.4 px at every phone size (the 64 px rule).
- Touch targets all >= 44: yes. 18 buttons measured at 844x390, 812x375, 667x375 and 1920x1080; shortest 44.0 px on phones, 58.2 px on the desktop frame.   Device emulation: not available through the MCP; exact-pixel device frames in CoreGui instead (destroyed afterwards)
- Zones (phones: top band 58 px, jump zone 180 px scaled by H/390, ActionBubble's thumbstick zone):
  - EventChip bottom 164.0 vs zone top 167.6 at 844x390 (3.6 px clear), 160.7 vs 162.6 at 812x375 (1.9 px clear, the tightest), 155.7 vs 162.6 at 667x375 (6.9 px clear). It clears the purse, goal chip, marker, caption, bag and the band.
  - PrizeBanner with its 4 px shadow ends at 166.9, 160.7, 159.1 against 167.6, 162.6, 162.6. Caption face 170.0 x 24.4, 163.0 x 23.3, 151.5 x 21.5 px.
  - Nothing of Drop 4 touches the top band or the jump zone.

KID SAFETY:
- Free-text TextBoxes found: 0 (none under StarterGui or anywhere in the DataModel). Player DisplayNames reach the bed signs, both boards and the Season tab only through fixed Content templates (no free text, no input): noted, not changed.
- Gambling look (reels, wheels, roulette, flashing jackpot): none. The evenings read "More Moonlit pumpkins", never a multiplier; the lantern face picker is six fixed faces, pick-from-list only.
- Purchase nudges (fake timers, "last chance", pre-ticked upsell, hidden close): none. The chip's "Starts in 1:59" counts server time; "Until Fri 4 PM" is the real sale window of a coin seed that held seeds outlive.
- Purchase buttons honest (price visible, says what you get, looks like a purchase): yes. Drop 4 adds nothing to buy; the existing coin BuyButton shows its price. The weekly board states "Boosts and passes count in the weekly race" and the Prize board "Boosts and passes never count here" (both fit).
- Theme keeps the Minimal label reachable (no fear-driven or casino aesthetics): yes

ISSUES:
#1 [LOW]: Stall card "Until ..." line clips for some time zones and locales on the 812 and 667 phones
Location: StarterGui.StallGui.Stall.Cards.RowTemplate.UntilLabel (text from Client.Stall: UNTIL_HOUR_FORMAT "ddd h A", UNTIL_MINUTE_FORMAT "ddd h:mm A")
Expected: the whole "Until <date>" at 14 px or more.
Actual: the label is 101.9 px wide at 812x375 and 667x375 (107.1 at 844x390). Text wider than the box wraps and the engine drops the second line (chunk 51a), so the AM/PM goes missing. Using the client's own rule over the real sale ends:
  - 19 locales x 39 time zones x 5 sale ends: 271 of 3,705 combinations clip at 101.9 px (61 at 107.1). The widest, "Until сб 10:30 вечера", is 119 px.
  - English alone: 8 of 195, confirmed by TextFits on the real label (51e, 51f). The encore's end in UTC+4:30, +5:30 and +5:45 ("Until Sat 10:30 PM", "11:30 PM", "11:45 PM": 102 px); UTC+6:30 ("Until Sun 12:30 AM": 106 px); UTC+8:45 ("Until Sat 12:45 AM": 103 px, all four weekly ends). Each shows "Until Sat 11:30" with the PM dropped.
Impact: cosmetic, a few players (India, Nepal, Myanmar and others, in the encore week) on 667 and 812 wide phones; a clipped "12:30" with no AM/PM reads 12 hours off.
Fix: luau-scripter — in Client.Stall set UNTIL_HOUR_FORMAT = "ddd H" and UNTIL_MINUTE_FORMAT = "ddd H:mm" (24-hour clock). Over the same 3,705 combinations: 0 overflow, widest "Until sam. 14:30" = 88 px (chunk 51d). A layout change (UntilLabel Size X 0.98 -> 1.0 clears the 1 px cases but not Myanmar's 5 px; two lines) is outside a finisher's remit.

#2 [LOW]: PrizeBanner date clips on the 667x375 phone in Spanish, French and Portuguese
Location: StarterGui.MomentGui.PrizeBanner.DetailLabel (Client.Season FINALE_DATE_FORMAT "ddd D MMM")
Expected: "Tend it once a day · Grand Weigh-Off <date>" whole at 14 px.
Actual: the label is 265 px wide at 667x375. "…Grand Weigh-Off dom. 29 nov." is 269 px; 69 of 741 (locale, time zone) combinations clip (es-es 15, es-mx 15, fr-fr 24, pt-br 15). At 844x390 and 812x375: 0. English always fits (widest "Sun 29 Nov" 262 px).
Impact: cosmetic; "nov." is dropped from the 3 s planting banner for those players.
Fix: luau-scripter — FINALE_DATE_FORMAT = "D MMM" (no weekday): 0 of 741 clip, widest 248 px (chunk 51d). The Season tab header already carries the weekday.

#3 [LOW]: the brief's longest owner text does not fit whole at 76 (item 1)
Location: Workspace.Map.FestivalField.PrizeBeds.Bed1..Bed6.BedSign.SignGui.OwnerLabel
Expected: "Sophisticated_Gardener's Prize Pumpkin" fits.
Actual: two lines of 76 hold 29 of its 38 characters; the sign shows "Sophisticated_ / Gardener's..." (capture 03). Of 26 test names (chunk 55): 9 show whole, 16 show the name and its 's with the suffix cut, 1 loses part of the name (20 W's, not a realistic name). "Partydude896's Prize Pumpkin" fits whole. Characters of the 38 that show, by size: 76 -> 29, 72 -> 32, 64 -> 34, 60 -> 37, 56 -> 38 (chunk 50m). At 56, 25 of 26 names show whole.
Impact: cosmetic and only for names of about 13 or more letters; the name always reads.
Fix: ui-designer — the Game Master's call. Keep 76 (letters 13.2-14.1 px on a phone from the walk centre, 15.1-16.7 px two studs in front; scaled from the designer's measured 72 px values), or set OwnerLabel.TextSize 56 on the six signs (about 9.7-10.4 and 11.1-12.3 px). One property each; v2-d4-59-rollback.luau notes it.

#4 [LOW]: the board notes are fine print on a phone (item 3, observation)
Location: Workspace.Map.FestivalField.WeekRaceBoard and PrizeRaceBoard .RaceFace.RaceGui.Sub
Expected: the disclosure readable where a player stands.
Actual: Sub is Nunito ExtraBold 28 on the 600 x 420 canvas, about 6-9 px on a phone (scaled from the designer's measured 11.9-17 px for the 54 px rows). Both fit (443 px for the week note, 365 px for the Prize note, of 560). The same notes read at 15 px in the Season tab.
Impact: none functional; the disclosure is small on the board.
Fix: ui-designer, optional — Sub to 32 in a 32 px box (rows 75-107, between the title shadow's bottom at 76 and the first strip at 110): the longer note becomes 506 px of 560. A layout change, not applied.

VERIFICATION:
- Script-managed elements: every label the server or a script writes (all EventChip, Caption, TendButton, banner, Season page, stall card and world labels), the bubble's Visible and dim states, the Season page sections, the stall card badge visibility. Visible/Enabled/Text/BackgroundTransparency untouched: yes; no animation on load: yes (no script).
- Baseline diff (path, ClassName, Visible, Active, Text, Enabled, DisplayOrder, ResetOnSpawn) empty: yes. HudGui 79, ActionGui 85, MomentGui 79, StallGui 71, SatchelGui 398, SeasonGui 43 lines, every djb2 hash identical to chunk 52a. World GUIs: exactly 25 changed lines (6 beds x 4 + the arch corner); both race boards 0.   Baseline attribute removed: yes (none was written; the baseline lived in memory, StarterGui has 0 attributes)
- No invisible text: yes   No low contrast: yes. Backdrop by draw order, 114 labels: 0 under 3:1 without an outline, 0 without a backdrop. Weak but passing: Season title and the two YouLabels 3.75:1, NewBadge 4.32:1, the script-dimmed TendButton label 4.07:1, and three with an ink outline (ShowMeButton 2.70:1, RarityLabel 3.80:1, BuyButton price 2.70:1).   No default fonts: yes (Luckiest Guy 115, Nunito 146)   No Offset on major elements: yes (BagButton exception)
- UIAnimations: 0 scripts (none written); --!strict readback: not applicable; no remotes, no requires: yes (no script written). 0 scripts under StarterGui; 0 scripts named UIAnimations anywhere.
- Console clean after edits: yes. The only non-standard line is my own harmless "ZZ_UiDesigner117 is not a valid member of CoreGui" from a ClearAllChildren on a root I had already removed. Play session: not started
- No duplicate modifiers: yes (0)   Screen capture: taken. The MCP capture draws the 3D viewport and SurfaceGuis, not CoreGui overlays (a 2D sheet never showed), so pictures use clones of the real SurfaceGuis adorned to the real parts. Three timeouts in a row came from Studio not drawing (RenderStepped 0, Heartbeat 90): fronted with world/d4-93-front-studio.ps1 (RenderStepped 68 in 1.5 s), then the previous window put back with -BackTo 5114262. 16 captures taken; 6 saved as reports/v2/117-ui-designer-captures/01-06 (before, after typical and medal line, longest name from the player's camera, a CamelCase name, both boards, the arch sign).
- Audit method: pass 1 (chunk 51) reported 11 problems, 3 of them my probe's artifacts (a string the client never shows, "Sat 12:00 AM"; arbitrary dates) and 8 resolver gaps (a label's own background; labels below the scroll fold). Pass 2 (51b) corrected them: 4 problems, all real (issues #1 and #2).
- Place guard: every write chunk asserted GameId 10770294697 and PlaceId 94361761899405; the read chunks 51, 52a, 55 and 57 too. Nothing saved or published. The two writes are v2-d4-53 and v2-d4-54; the Studio camera is back at 108, 5.5, -145.4 FOV 70; no CoreGui frame or _G helper remains.
- Not mine, seen in captures: HudGui.GoalChip.GoalLabel ships "Next ribbon: 250 lbs" (older than Drop 4; GoalPicker overwrites it).

WAITING ON AIDEN:
- None

ROLLBACK:
- Studio, by script: run T-Interactive/games/giant-pumpkin/ui/v2-d4-59-rollback.luau (written, not run). It restores the six bed signs (Panel and PanelShadow height 0.7833; OwnerLabel 72 at Y 0.075, 0.9 x 0.6; DaysLabel 46 at Y 0.625, 0.9 x 0.1917) and renames the arch corner back to UICorner. It asserts the finisher's layout first.
- Nothing else changed in Studio; nothing is in git except the files below. Nothing was saved or published.

FILES (T-Interactive/games/giant-pumpkin/):
- ui/v2-d4-50a..50m (inventory, string and world-text reads, capture rig, sight lines, name-fit probes), 51, 51a..51f (screen audit pass 1, TextFits probe, pass 2, locale and format exposure, English stall check), 52a (baseline), 52b (static lint), 53 (bed signs write), 54 (arch rename write), 55 (bed sign proof), 56 (capture helpers), 57 (final diff and numbers), 58 (inline calls log), 59 (rollback, not run).
- reports/v2/117-ui-designer-captures/01-06 (JPEG).

READY FOR REVIEW