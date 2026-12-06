=== UI REPORT ===
Cycle: 15
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-015/ui-designer.md
Architecture: gamemaster/architecture.md (UI Brief "M5b voyages and friends UI (cycle 15)", ~6058-6150)
Reviewer verdict seen: PASS (cycle 15): luau-reviewer-server.md `VERDICT: PASS`, luau-reviewer-client.md `VERDICT: PASS`, luau-reviewer-data.md `VERDICT: NEEDS FIXES` then the latest data round luau-reviewer-data-r2.md `VERDICT: PASS`. The client review's UI notes (its last bullet: the 6 px scroll bar over Berths, the drag) were read and are answered below.

Mode: styling pass, Edit only. No play session was started (get_studio_state read Edit before and after). Nothing saved or published. ServerStorage.AgentHelpers left in place (present: yes). CrewGui, VoyageCurtain and VoyageBeacon are still Enabled false. I wrote no script Source except the new StarterGui.CrewGui.UIAnimations. Three temporary preview ScreenGuis (UiDesignerPreviewCrew, UiDesignerPreviewCurtain, UiDesignerPreviewStroke: clones on a phone-size 844x390 stage, used only to measure and to look at the styled result, since the real guis are Enabled false) were created in StarterGui and destroyed again; 0 left (read back).

UI DESIGNED: 3
(3 GUIs: StarterGui.CrewGui, StarterGui.VoyageCurtain, StarterGui.VoyageBeacon; 28 of their 29 GuiObjects were written, the exception is FriendTemplate.Headshot (image is set live only, transparent by design); plus 1 new script, StarterGui.CrewGui.UIAnimations. VoyageBeacon is deliberately a two-property change, see THEME.)

THEME:
- Source: established theme (repeat pass), read from the Shipwright panel and the cycle-13/14 reports: nothing new invented.
- Palette: primary button fill RGB(107,63,34) #6B3F22 (+ stroke #5A3A22), card/secondary RGB(74,80,88) #4A5058 (kept; stroke #33373D), panel RGB(58,63,69) #3A3F45 at 0.2 (kept; stroke #23262A), accent amber RGB(255,180,59) #FFB43B for the ConfirmRing (kept; the Shipwright's EquippedRing amber), text RGB(242,235,221) #F2EBDD (kept), alert: none needed on these guis. Curtain: Backdrop RGB(43,88,140) #2B588C with a top-to-bottom UIGradient (Rotation 90) from white to RGB(0.55,0.62,0.74), so the tone runs #2B588C at the top to about #183768 at the bottom (was a flat #1E3A5F).
- Fonts: GothamBold on all 25 text elements of CrewGui (already, unchanged), GothamBold on the curtain and beacon glyphs; GothamMedium not used (all glyph captures, step 0e, were GothamBold). Corners: buttons 12 px, friend tile 12 px, Dim and ConfirmRing 12 px (to follow their button, as BuyButton.Dim does), panel 16 px. Stroke: 2 px (panel #23262A, buttons #5A3A22, tile #33373D), ConfirmRing 3 px amber (kept). Gradient: one, on the curtain only (the house has none elsewhere).
- Animation: hover 0.15 s Quad Out (Balance.Ui.ButtonHoverSeconds, lift 0.08), press 0.08 s Quad Out to scale 0.97 (ButtonPressSeconds / ButtonPressScale), all read from Balance.Ui like the other two UIAnimations   Polish pass: incremental (first pass for these three guis)
- Why VoyageBeacon changes only BorderSizePixel and a text stroke: I built ring, contextual-stroke and plain variants on sea and sky patches and looked at them. A UIStroke ring draws OUTSIDE the glyph's 56 px box (outer diameter about 62 px), and a BillboardGui cannot draw outside its own quad, so a ring would be clipped flat at four points; and a text stroke (Contextual UIStroke or TextStroke, even at transparency 0) does not draw around a colour emoji at all. The plain orange-sailed boat reads on both sea and sky. So the plain ChartBeacon look stays. The TextStroke I did set (0.4, dark) changes nothing visible on the emoji; it is insurance if a platform draws the glyph as a monochrome text glyph (white on light sky would vanish) and it keeps the audit's NO BACKDROP OR STROKE flag from firing on a label whose backdrop is a sibling or the world.

ELEMENT MAP:
- CrewGui (ScreenGui, Enabled false, DisplayOrder 5, ResetOnSpawn false, buttons 4 (CloseButton, GoButton, StayButton, FriendTemplate) plus the run-time tile clones):
  - CrewController (LocalScript), UIListLayout: not mine, untouched
  - VoyagePanel (Frame, panel): NEWLY POLISHED (UICorner 16, UIStroke, UIPadding 8)
  - Header (Frame): NEWLY POLISHED (border only)
  - Header.HeaderIcon (TextLabel, informational): NEWLY POLISHED
  - Header.StatusIcon (TextLabel, conditional, Visible script-owned): NEWLY POLISHED (colours, text limit 14..32; Visible untouched)
  - Header.CloseButton (TextButton, interactive): NEWLY POLISHED
  - VoyageRow (Frame): NEWLY POLISHED (border only)
  - VoyageRow.GoButton (TextButton, interactive, Visible and Interactable script-owned): NEWLY POLISHED
  - GoButton.Glyph, GoButton.NameLabel (TextLabels, Text script-owned): NEWLY POLISHED
  - GoButton.Badge (TextLabel, conditional, Visible and Text script-owned): NEWLY POLISHED (colours and text limit only)
  - GoButton.Dim (Frame, initially hidden, Visible script-owned, Active false): NEWLY POLISHED (UICorner 12 only; fill and 0.5 transparency kept)
  - GoButton.ConfirmRing (Frame, initially hidden, script-owned, Active false): NEWLY POLISHED (UICorner 12 only; its amber stroke kept)
  - VoyageRow.StayButton (TextButton, interactive) and its Glyph and NameLabel: NEWLY POLISHED
  - FriendsRow (Frame, initially hidden, Visible script-owned): NEWLY POLISHED (border only)
  - FriendsRow.FriendsIcon (TextLabel): NEWLY POLISHED
  - FriendsRow.FriendsList (ScrollingFrame, script-owned CanvasSize): NEWLY POLISHED (UIPadding only; ScrollBar properties, Active, CanvasSize untouched)
  - FriendsList.FriendTemplate (TextButton, TEMPLATE a script clones, Visible false): NEWLY POLISHED (styled so every clone looks right)
  - FriendTemplate.Headshot (ImageLabel, Image set live only): SKIPPED (transparent by design; Image and visibility are script-owned; a circle crop or ring has no backdrop to show against, and its UIAspectRatioConstraint anchors it top-left, see ISSUE #2)
  - FriendTemplate.Fallback, .NameLabel, .Berths (TextLabels, script-owned Text): NEWLY POLISHED
  - FriendTemplate.Dim (Frame, script-owned) and .ConfirmRing (Frame, script-owned): NEWLY POLISHED (UICorner 12 only)
  - StarterGui.CrewGui.UIAnimations (LocalScript): NEW
- VoyageCurtain (ScreenGui, Enabled false, DisplayOrder 20, ResetOnSpawn false, buttons 0, nothing interactive):
  - Backdrop (Frame, Active true kept): NEWLY POLISHED (tone + UIGradient)
  - ShipGlyph (TextLabel, Position bobbed by CrewController): NEWLY POLISHED (border, text stroke; Position, Size, TextSize untouched)
  - WaveGlyph (TextLabel): NEWLY POLISHED (border, text stroke)
- VoyageBeacon (BillboardGui, Enabled false, script-owned Enabled, Size, MaxDistance, Adornee; 56x56 offset as the Brief and Balance.Voyage.BeaconSizePx have it):
  - Glyph (TextLabel, TextSize 48, not scaled, no constraint: the ChartBeacon lesson kept): NEWLY POLISHED (border, text stroke)
- ShipHud, ShipwrightGui, OwnShipMarker, ShipwrightBeacon, ChartBeacon: POLISHED (earlier cycles), untouched
- Runtime-created UI seen by grep: none from M5b (CrewController creates only an Attachment, VoyageBeaconPoint, under Terrain). Older, unchanged and not stylable by me: ShipVisuals (PracticeGui and PlankPips, cycle 13, ISSUE #3 there) and CargoService (a server-made BillboardGui and TextLabel, cycle 11 or earlier): RUNTIME-CREATED (not stylable)

MODIFICATIONS:
- Colours: 7 writes (BackgroundColor3 x4: CloseButton, GoButton, StayButton, Backdrop; TextStrokeColor3 x3: ShipGlyph, WaveGlyph, Beacon Glyph)   Fonts: 0 (25 of 25 CrewGui text elements were already GothamBold)
- UICorners: +9 (CrewGui 9; StarterGui total 71 with the billboards)   UIStrokes: +5 (CrewGui 7 incl. the 2 amber rings that already existed; StarterGui total 48)   UIGradients: +1 (1 in the place)
- UIPaddings: +2 (StarterGui total 3)   UISizeConstraints 44x44: +4 (27 of 27 buttons in StarterGui now have the floor)   UITextSizeConstraints: +8 new and 3 edited (11 of 11 TextScaled labels in CrewGui are clamped; StarterGui total 55)   Offset-to-Scale: 0 (every size in the three guis was already Scale)
- UIAnimations created/updated: 1 (CrewGui)   Check passes (step 8, max 3): 2 (the first audit flagged 3 x NO BACKDROP OR STROKE on the curtain and beacon glyphs, fixed with the text stroke; the second is clean)   Already polished, skipped: the 5 earlier guis, untouched
- Runtime UI detected: None new (see ELEMENT MAP)

EVERY PROPERTY I CHANGED (instance path, property, old -> new). Paths are relative to StarterGui.CrewGui.VoyagePanel unless they start with a GUI name; FriendTemplate = FriendsRow.FriendsList.FriendTemplate.
1. BorderSizePixel 1 -> 0 (14): Header; Header.HeaderIcon; Header.StatusIcon; VoyageRow; VoyageRow.GoButton.Glyph; .GoButton.NameLabel; .GoButton.Badge; VoyageRow.StayButton.Glyph; .StayButton.NameLabel; FriendsRow; FriendsRow.FriendsIcon; FriendTemplate.Fallback; FriendTemplate.NameLabel; FriendTemplate.Berths. Also StarterGui.VoyageCurtain.ShipGlyph, StarterGui.VoyageCurtain.WaveGlyph, StarterGui.VoyageBeacon.Glyph (1 -> 0).
2. TextStrokeTransparency 1 -> 0.6, TextStrokeColor3 stays 000000 (15): Header.HeaderIcon; Header.StatusIcon; Header.CloseButton; VoyageRow.GoButton; GoButton.Glyph; GoButton.NameLabel; GoButton.Badge; VoyageRow.StayButton; StayButton.Glyph; StayButton.NameLabel; FriendsRow.FriendsIcon; FriendTemplate; FriendTemplate.Fallback; FriendTemplate.NameLabel; FriendTemplate.Berths.
3. AutoButtonColor true -> false (4): Header.CloseButton; VoyageRow.GoButton; VoyageRow.StayButton; FriendTemplate.
4. TextSize 8 -> 14 (4): the same four (GoButton, StayButton and FriendTemplate have empty Text; CloseButton is TextScaled, so this only clears the audit's 8).
5. BackgroundColor3 #4A5058 -> #6B3F22 (3): Header.CloseButton; VoyageRow.GoButton; VoyageRow.StayButton. (FriendTemplate stays #4A5058.)
6. UICorner added (9): VoyagePanel 16 px; CloseButton, GoButton, StayButton, FriendTemplate 12 px; GoButton.Dim, GoButton.ConfirmRing, FriendTemplate.Dim, FriendTemplate.ConfirmRing 12 px.
7. UIStroke added, ApplyStrokeMode Border (5): VoyagePanel #23262A 2 px; CloseButton, GoButton, StayButton #5A3A22 2 px; FriendTemplate #33373D 2 px.
8. UISizeConstraint "MinTouchSize" MinSize 44x44 added (4): CloseButton, GoButton, StayButton, FriendTemplate.
9. UITextSizeConstraint "TextSizeLimit" (Min..Max) added (8): HeaderIcon 14..40; CloseButton 14..40; GoButton.Glyph 14..48; GoButton.Badge 14..32; StayButton.Glyph 14..48; FriendsIcon 14..40; FriendTemplate.Fallback 14..40; FriendTemplate.Berths 14..16. Edited (3): Header.StatusIcon 14..100 -> 14..32; GoButton.NameLabel 14..100 -> 14..24; StayButton.NameLabel 14..100 -> 14..24.
10. UIPadding added (2): VoyagePanel 8 px on all four sides; FriendsRow.FriendsList top 4, left 4, right 4, bottom 8 (4 -> 8 after the first look, to clear the 6 px scroll bar).
11. StarterGui.VoyageCurtain.Backdrop: BackgroundColor3 #1E3A5F -> #2B588C; UIGradient added (Rotation 90, Color white -> RGB(0.55,0.62,0.74), Transparency default).
12. StarterGui.VoyageCurtain.ShipGlyph and .WaveGlyph: TextStrokeColor3 #000000 -> #0F2A4A, TextStrokeTransparency 1 -> 0.4.
13. StarterGui.VoyageBeacon.Glyph: TextStrokeColor3 #000000 -> #23262A, TextStrokeTransparency 1 -> 0.4.
14. NEW SCRIPT: StarterGui.CrewGui.UIAnimations (LocalScript, RunContext Legacy, Disabled false), 114 lines, 4293 bytes, djb2xor 3663120598, `--!strict` first line. It is not yet in gamemaster/src-mirror (expected path StarterGui/CrewGui/UIAnimations.client.luau; the step-5 mirror picks it up).
Properties I did NOT write anywhere: Text, RichText, Visible, Enabled, Active, Interactable, Name, Parent, Size, Position, AnchorPoint, ZIndex, LayoutOrder, ClipsDescendants, CanvasSize, Image, BackgroundTransparency (all 29 GuiObjects compared: 0 differences), DisplayOrder, ResetOnSpawn, IgnoreGuiInset, ScrollBar properties, UIListLayout. No UiSkipAnim attribute was needed.

UIANIMATIONS (StarterGui.CrewGui.UIAnimations)
- Wires CloseButton, GoButton, StayButton and every clone of FriendTemplate exactly once. The hidden prototype FriendTemplate is skipped by name; its clones carry no state. Tween targets: BackgroundColor3, the button's own UIStroke.Color and its own UIScale ("PressScale"), nothing else: no Text, no Visible, no transparency, no Size or Position, no fade on load.
- Timings: HOVER_LIFT, PRESS_SCALE, hover and press seconds all from Balance.Ui (ButtonHoverLift 0.08, ButtonPressScale 0.97, ButtonHoverSeconds 0.15, ButtonPressSeconds 0.08). Only `require` is Balance. No remote, no web call, no friends or thumbnail API.
- `wired` is `setmetatable({}, { __mode = "k" }) :: { [GuiButton]: Rest }` and its values are plain Color3 records that never point back at the button, so a destroyed tile drops out of it (a closure or tween stored as the value would keep its button alive in Luau's non-ephemeron weak table). DescendantAdded + task.defer wires run-time clones; UiSkipAnim honoured.
- One addition the other two copies lack: a button hidden while hovered or pressed gets no MouseLeave, so when CrewGui.Enabled turns false the script snaps every wired button back to rest (scale 1, fill, stroke) HOVER_INFO.Time + 0.05 s later (a named constant). CrewController closes the panel on every send, every Close and every Stay, so without this the last-touched button could reopen lifted or shrunk.
- Checks: script_read read back in full (114 lines, first line `--!strict`, last line `end)`); the Source was copied byte for byte to a scratch file (same 4293 bytes, same hash) and stylua --check exits 0 and selene reports 0 errors, 0 warnings, 0 parse errors with the repo's configs. Not load-tested in play (the order was no play session); the Game Master's session V loads it. No Config row to mirror: the timings already live in Balance.Ui, so the usual LOW "mirror the timings in Config" issue is not filed.
- Hover needs a pointer; on a phone the press shrink is the whole effect. A tile in a UIListLayout that shrinks to 0.97 for the length of a press nudges its right-hand neighbours about 2 px; the Shipwright's Options tiles behave the same, accepted.

TEXT ARITHMETIC (TextService at GothamBold, plus TextBounds read from a phone-size 844x390 stage that held a clone of the styled panel; emoji widths are the engine's nominal 1 em, the real glyph can be a few px wider)
- Panel 405x269 px (0.48 x 0.69), content 389x253 after the 8 px padding.
- Header 389x51: HeaderIcon 70x51, ⛵ TextBounds 37x40; CloseButton 78x51, "X" 24x40; StatusIcon (hidden) 47x41, "💾❌" is 46x24 at the size it would scale to: all fit.
- GoButton 191x91: Glyph 153x55, "✓🌊" 68x48 (widest state) fits; NameLabel 191x27, "Open sea" 101x24, "Harbor" 75x24 fit at the 24 cap; Badge 61x29, 🧰 27x29 fits. StayButton: Glyph "⚓" 44x48, NameLabel "Stay" 46x24 fit.
- FriendsIcon 47x91, 👥 37x40 fits.
- Friend tile, as the script lays it out now: 95x83 px (see ISSUE #1). NameLabel 14 px fixed, label 95x18: "Tester A" 52 px fits; "Captain Bee" 79 px fits; "WWWWWWWWWWWWWWWWWWWW" is 280 px untruncated and draws as "WWWWWWW..." (TextBounds 93x14 in the 95 px label, TextTruncate AtEnd works). With ISSUE #1 fixed the tile is 83.6x79: "Tester A" and "Captain Bee" (79 px) still fit, the W-string still truncates. Berths "⚓ 3" 24x14 in a 95x13 label: width fine; the label is 1 px shorter than the 14 px floor (TextFits false by about 1 px), nothing is clipped (ClipsDescendants false, and the bottom padding keeps the text above the scroll window's edge).
- The 6 px horizontal scroll bar (client review's note): FriendsList window is 342x85 of a 342x91 frame, so the bar takes the bottom 6 px. With the stock 4 px bottom padding the Berths digits sat half under the bar in my first capture; with 8 px they clear it (capture c15-ui-preview-styled.jpg, tiles 1 to 4: "3", "2", "0" readable above the bar).
- Toasts against the Toast's 338 px (0.40 x 844): "Bank your treasure first 🟡" 168 px; "Bring your ship home first ⚓" 185; "That harbor is full now ⚓" 163; "Couldn't set sail. You're still here ⚓" 227; "Voyages are paused: your progress isn't saving" 302 px at 14 px GothamBold: all five are one line at 844x390 (the longest uses 89 percent of the width at the 14 floor). See ISSUE #3 for narrower phones.
- At 568x320 (the review's phone): panel 273x221; CloseButton would be 51x41 so its 44 floor lifts it to 51x44; GoButton 126x74, Glyph 100x44, NameLabel 126x22; tile (after ISSUE #1) 54.5x61.7: "Tester A" 52 px fits by 2 px, longer names truncate; every button at or above 44 px.

MOBILE SAFETY:
- Major elements Scale-sized: yes (all three guis: 0 Frames, buttons or labels with an Offset size over 32 px; the beacon's 56 px is the Brief's own BillboardGui Offset, which CrewController re-sets from Balance.Voyage.BeaconSizePx)
- Min effective text size: 14 (fixed text TextSize 14; TextScaled labels floor at 14)   TextScaled elements clamped to 14: 11 of 11 in CrewGui
- Min interactive height at 375 pt: 49 px at a 844x390 phone (CloseButton 51 px x 375/390; Go and Stay 87 pt; a friend tile 76 pt), 50.7 from the audit's desktop scaling; 44 px floor at 568x320   UISizeConstraint 44x44 on 4 of 4 buttons in CrewGui (27 of 27 in StarterGui)
- Touch targets all >= 44: yes   Device emulation: not available through the MCP (arithmetic check on a 844x390 stage and a 568x320 calculation)
- Landscape-safe: yes. The panel still sits at x 0.31..0.79, y 0.27..0.96 (Position and Size untouched); the padding only moves the contents in. The thumbstick-band overlap x 0.31..0.41 the Brief records is unchanged.

KID SAFETY:
- Free-text TextBoxes found: 0 (CrewGui 0, VoyageCurtain 0, VoyageBeacon 0, none in StarterGui): flagged, not created, not styled to invite typing
- Gambling look (reels, wheels, roulette, flashing jackpot): none. Static colours; the only motion is the 0.97 press shrink and the script's curtain bob (off under reduced motion, CrewController's)
- Purchase nudges (fake timers, "last chance", pre-ticked upsell, hidden close): none. There is no countdown or price text in these guis; the amber ConfirmRing is the two-tap safety, it shows no number. Stay and Close are as large and as visible as Go (same brown, same stroke, same 12 px corner; Stay is the same size as Go)
- Purchase buttons honest (price visible, says what you get, looks like a purchase): yes (none exist in these three guis; nothing is sold or Robux-priced here)
- Theme keeps the Minimal label reachable (no fear-driven or casino aesthetics): yes (brown and slate panel, deep-sea curtain, all the glyphs are kind ones: ⛵ 🌊 ⚓ 🧰 🏠 👥 👤 ✓)

ISSUES:
#1 [MEDIUM]: Friend tiles are 14 percent wider than intended, the fourth tile is half hidden and the scroll bar is always on, because ScrollingFrame.CanvasSize Scale resolves against the frame's PARENT, not the frame
Location: StarterGui.CrewGui.CrewController, function redrawTiles (mirror StarterGui/CrewGui/CrewController.client.luau :393, the `friendsList.CanvasSize = UDim2.fromScale(math.max(1, count / perView), 1)` line; locate it by that string, not by a script_grep line number); the UI Brief sentence "a tile is always a quarter of the window wide" (architecture.md :6078)
Expected: 4 or fewer tiles fill the window exactly (each window/4), no scroll bar until a fifth. Actual (measured in Edit on the styled panel at 844x390, AbsoluteCanvasSize): FriendsList is 342 px wide inside a 389 px FriendsRow, and CanvasSize (1,0,1,0) reads 389.1 px, (2,0,1,0) reads 778.2 px, i.e. Scale is times the parent FriendsRow (this did not change with or without my padding). So a tile is 1/4 of 389 (95 px with my padding, 97 without), not 1/4 of the window (83.6), 4 tiles are 381 px in a 334 px content width, the last tile is cut in half, and the canvas is always wider than the window so the 6 px bar shows even for one friend. Capture: gamemaster/reports/cycle-015/c15-ui-preview-styled.jpg (tile 4 cut at the right, bar under the row).
Impact: cosmetic and usability, playable: every tile still taps and scrolls, but the row always looks scrollable and with 4 friends one is half off-screen. It is not a layout I can restyle: CanvasSize, Size and the list layout are script-owned or forbidden to me.
Fix: luau-scripter — in redrawTiles make the canvas relative to the window: `friendsList.CanvasSize = UDim2.fromScale(math.max(1, count / perView) * friendsList.Size.X.Scale, 1)` (FriendsList.Size.X.Scale is 0.88 and its Y is 1, so the Y scale needs no change). Then 4 or fewer tiles are 83.6x79 px and need no bar, 6 tiles are 84 px each in a 1.5-window canvas, and the bar appears only when it is needed (my 8 px bottom padding already clears it). Correct the Brief's wording at the next architecture revision. Confirm in session V with 4 or more tiles (Dev friends 5 or 6).

#2 [LOW]: A live headshot sits about 10 px left of the tile's centre (Studio never shows it: the Fallback is centred)
Location: FriendTemplate.Headshot (ImageLabel, Position (0.15,0.04), Size (0.7,0.56), AnchorPoint (0,0), one UIAspectRatioConstraint 1)
Expected: the face centred over the name and the berths. Actual: the aspect constraint shrinks the 67x47 box to 47x47 and keeps it at the box's top-left (x 334.6 to 381.6 against the tile's centre at about 368 at the current width; with ISSUE #1 fixed the tile is 83.6 wide and the offset is 7 px). The Fallback text is centred, so the two look different.
Impact: cosmetic, live only. AnchorPoint and Position are in my Forbidden list.
Fix: luau-scripter — Headshot AnchorPoint (0.5, 0) and Position (0.5, 0.04) (the constraint then shrinks about the centre). Fallback can stay as it is. Optional.

#3 [LOW]: The NotSavingVoyage toast wraps on phones narrower than about 755 px
Location: Content.Messages NotSavingVoyage, "Voyages are paused: your progress isn't saving" (ReplicatedStorage.Shared.Config.Content), shown in StarterGui.ShipHud.Toast (0.40 of the screen width, 14 px floor)
Expected: one line on a phone. Actual: 302 px at 14 px GothamBold, so a 667x375 screen (Toast 267 px) or 736x414 (294 px) wraps to two lines in a 22 px tall box; 812x375 and 844x390 fit. The earlier NotSavingChart (281 px, needs 703 px) and ChartReady (268 px, needs 670 px) are the same class and were accepted. The other four M5b toasts are at most 227 px and fit from 568 px.
Impact: cosmetic, rare (it shows only when DataState is not Ready). Text is forbidden to me.
Fix: luau-scripter — optional copy edit, e.g. "Voyages paused: not saving" (about 230 px); or accept as NotSavingChart was.

VERIFICATION:
- Script-managed elements: Enabled on all three guis; Visible, Text and Interactable on Badge, StatusIcon, Dim, ConfirmRing, the Glyphs, NameLabels, Berths, GoButton, FriendsRow; Headshot.Image; Fallback.Visible; the tile clones with their Size, LayoutOrder and FriendsList.CanvasSize; ShipGlyph.Position (the bob); the beacon's Enabled, Size, MaxDistance and Adornee. Visible/Enabled/Text/BackgroundTransparency untouched: yes (29 GuiObjects compared against a stored full baseline: ClassName, Visible, Active, Size, Position, AnchorPoint, ZIndex, LayoutOrder, BackgroundTransparency, Name, Parent, Text, Interactable, Image, CanvasSize: 0 differences; set of GuiObjects identical, 25 + 3 + 1; gui Enabled, DisplayOrder, ResetOnSpawn, IgnoreGuiInset and the beacon's Size, AlwaysOnTop, LightInfluence identical); no animation on load: yes
- CrewController writes no BackgroundColor3 and no UIScale (script_grep, 0 hits in it), so UIAnimations and it never fight.
- Baseline diff (ClassName, Visible, Active, Text, Enabled) empty: yes (the step-8 audit, 2 passes)   Baseline attribute removed: yes (UiDesignerBaseline and UiDesignerBaselineFull both removed from all three guis; 0 attributes left)
- No invisible text: yes   No low contrast: yes (cream #F2EBDD on #6B3F22 and #4A5058 is about 0.61 to 0.65 apart in the audit's luminance, over the 0.4 bar; emoji colours are the glyphs' own, and the Studio-only 👤 placeholder is a blue silhouette on #4A5058, low contrast but replaced by the headshot live)   No default fonts: yes   No Offset on major elements: yes
- Step-8 audit final: CrewGui UIAnimations=1 issues=0; VoyageCurtain UIAnimations=0 issues=0; VoyageBeacon UIAnimations=0 issues=0. Flags that appeared and were cleared: NO BACKDROP OR STROKE on ShipGlyph, WaveGlyph and VoyageBeacon.Glyph (their backdrop is a sibling Frame or the world, which the ancestor walk cannot see; cleared with the 0.4 text stroke, see THEME).
- UIAnimations: 1 new script (3 in StarterGui: ShipHud, ShipwrightGui, CrewGui); --!strict first line and the whole 114 lines read back: yes; no remotes, no requires except Balance: yes
- Console clean after edits: yes for game scripts (the console holds the earlier session's [HF-M5] lines and one "AssistantCommand ... attempt to get length of a nil value" line that is from my own first baseline-diff check chunk (a nil array in my own comparison, fixed and re-run); no line names a UI instance or UIAnimations)   Play session: not started
- No duplicate modifiers: yes (0; every modifier was found-or-created, one per type per element)   Screen capture: taken, of temporary clones because the real guis are Enabled false (3 frames; one kept: gamemaster/reports/cycle-015/c15-ui-preview-styled.jpg, showing the styled panel with a sample list, the curtain, and the beacon variants). No human eye has seen the real guis in a live client; that is step 7c.
- Not judgeable in Edit, for sessions V and 7c: (a) a drag on FriendsList never arming a tile (only Activated counts; FriendsList ships Active false and I cannot change Active, so if a touch drag fails to scroll with 5 or more tiles, the fix is Active true, luau-scripter); (b) hover and press feel; (c) the real headshots; (d) the curtain's bob and the route-on-join curtain; (e) UIAnimations' behaviour in play (lint and read-back only).

WAITING ON AIDEN:
- None

READY FOR REVIEW
