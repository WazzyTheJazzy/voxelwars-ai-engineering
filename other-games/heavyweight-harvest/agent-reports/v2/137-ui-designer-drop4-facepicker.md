=== UI REPORT ===
Cycle: giant-pumpkin v2 drop 4 "Prize Pumpkin Season", a layout fix before release (buglist #81 MEDIUM)
Studio: 73b7c827-a7bd-4eeb-b16d-89d18dce8cca (place "Giant Pumpkin Weigh-Off", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/137-ui-designer-drop4-facepicker.md (returned here; the Game Master files it; I wrote no file)
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop4.md (UI Brief row "Face picker (S1)"; handoff reports/v2/108 section 4)
Reviewer verdict seen: PASS (reports/v2/136, VERDICT: PASS; this defect is its Q5 and the scripter's ISSUES #1 in reports/v2/135)

READ FIRST:
- One element, two properties changed: StarterGui.SeasonGui.FacePicker AnchorPoint (0, 0) -> (0, 1) and Position {0.019, 0}, {0.1867, 0} -> {0.019, 0}, {0.9639, 0}.
  - Size, UISizeConstraint (min 244x220, max 329x297), the aspect ratio, children, colours, text and every script are as they were.
  - Proof of "nothing else": a 1,875-line property dump of the six ScreenGuis differs in exactly that one line, and with those two values put back all six dumps hash identical to the one taken before my first edit.
  - The 47 scripts equal report 135's identity (47 / 28,049 lines / djb2 sum 103,880,150,313).
- Where it went: the bottom-left corner. The left margin is unchanged (0.019 of the width); the bottom edge is the Satchel's and the Stall's bottom edge (0.9639 of the height = 0.5753 + 0.7771 / 2), so on a phone the three panels share one baseline.
  - That is the one family of places that works for both devices. The chat is 475 px wide and 0.25 x the area height plus a 47 px input bar tall, so only a low panel clears it at every window height; and on a phone the 220 px panel needs most of the 332 px area anyway.
  - Centring ({0.5, 0.5} anchors) clears the chat too, but the Prize Pumpkin and the bubble sit at the screen centre (measured below), so it would cover what the player is choosing the face for. Not done.
- Proof with the chat ENABLED (never disabled by me): before, the mouse tool refused the X, "VirtualInput::SendMousePosition: position (341.3, 299.5) hits CoreGUI". After, real clicks on Face2 and on the X work, F reopens the picker, and no part of it touches the chat window or the input bar. On the Studio play view 2554x1153 its top is 426.1 px below the chat's bottom (before: 128.3 px inside it).
- Phones: the picker overlaps the thumbstick zone exactly as before (handoff 108 section 4 accepts that for a panel). The jump zone, the HUD row, the bag button, the 58 px band and the bubble stay clear; the picker's top is now 44.0 px under the HUD row at 844x390 (was 6.0).
- Not fixed, seen on desktop: HudGui.EventChip is inside the chat window, and the PrizeBanner / ContestCard slot lies over the input bar (issues #1, #2). Both are outside "one panel".

UI DESIGNED: 1 element modified (StarterGui.SeasonGui.FacePicker: AnchorPoint and Position)

THEME:
- Source: established theme (repeat pass; nothing restyled)
- Palette: unchanged (the shipped v2 theme of report 117: wood RGB(138, 90, 53), cream RGB(243, 227, 195), leaf RGB(92, 154, 60), ink RGB(74, 46, 26), fair red RGB(200, 71, 58))
- Fonts: unchanged (Luckiest Guy titles, Nunito body)   Corners: unchanged   Stroke: unchanged
- Animation: none written (ButtonFeel owns hover and press). One consequence of the new AnchorPoint: PopScale pivots on it, so the pop-in and the leave tween now run from the bottom-left corner instead of the top-left corner.
  - Measured on the live picker at PopScale 0.7 (first candidate, same AnchorPoint): the bottom-left corner stayed at (48.53, 1062.15) while the size shrank to 230.3 x 207.7.
- Polish pass: incremental (layout only)

ELEMENT MAP:
- HudGui (Enabled true, DisplayOrder 10, buttons 4): unchanged. EventChip: see issue #1.
- ActionGui (Enabled true, DisplayOrder 20, buttons 10): unchanged (Bubble Mode "Prize": TendButton, FaceButton).
- MomentGui (Enabled true, DisplayOrder 40, buttons 2): unchanged. PrizeBanner and ContestCard: see issue #2.
- StallGui (Enabled true, DisplayOrder 30, buttons 2): unchanged.
- SatchelGui (Enabled true, DisplayOrder 30, buttons 12): unchanged.
- SeasonGui (Enabled true, DisplayOrder 30, ResetOnSpawn false, buttons 7):
  - FacePicker (Frame, hidden panel; Title, Faces.Face1..Face6, CloseButton): POLISHED, layout moved this run (AnchorPoint and Position only).
- Not re-audited this run: the runtime-UI scan of report 117 (none found) and the text-fit audit; I wrote no UI and no text changed.

MODIFICATIONS:
- Colours: 0   Fonts: 0   UICorners: +0 (327 in StarterGui)   UIStrokes: +0 (270)   UIGradients: +0 (18)
- UIPaddings: +0 (10)   UISizeConstraints 44x44: +0 (44)   UITextSizeConstraints: +0 (160)   Offset-to-Scale: 0 (the picker is Scale-only, X and Y)
- Layout: FacePicker.AnchorPoint and FacePicker.Position, values under BEFORE / AFTER below
- UIAnimations created/updated: 0 (not asked; no script written)   Check passes (step 8, max 3): 1 (0 problems at 3 phone and 11 desktop frames)   Already polished, skipped: all 749 GuiObjects
- Runtime UI detected: None (script_grep: only Season writes FacePicker.Visible and PopScale.Scale; nothing reads its Position or AnchorPoint)

MOBILE SAFETY:
- Major elements Scale-sized: yes (FacePicker Size {0.45, 0}, {0.6627, 0}; Position {0.019, 0}, {0.9639, 0}). Exception unchanged: HudGui.BagButton Y offset -122 px (Drop 1).
- Min effective text size: 14. The Title is TextScaled with a UITextSizeConstraint floor of 14 and renders at 15 px (bounds 151 x 15 in a 161 x 35 box); TextFits true at 844x390, 812x375, 667x375 and every desktop frame.   TextScaled elements clamped to 14: 1 of 1 in the picker (160 of 160 in StarterGui, unchanged)
- Min interactive height at 375 pt: 44.0 px (the X at 812x375 and 667x375; the faces 65.4 x 66.6).   UISizeConstraint 44x44 on 1 of 1 picker buttons with its own box (the CloseButton). The six faces are UIGridLayout cells, at least 65.4 px at every phone size (the 64 px rule); on desktop the X is 59.3 px and the faces 88.2 x 89.8.
- Touch targets all >= 44: yes   Device emulation: not available through the MCP (exact-pixel CoreGui device frames, a live 844x390 device view, arithmetic)
- Phone frames, new layout (screen px, 0,0 = the phone's top-left, bar = the top 58 px; same left margin as before):
  - 844x390: picker x 16.0-260.1, y 158.0-378.0 (was y 120.0-340.0). X x 211.2-255.2, y 163.5-207.5. HUD row bottom 114.0, so the picker is 44.0 px clear of it (was 6.0).
  - 812x375: x 15.4-259.4, y 143.6-363.6 (was 117.2-337.2); X x 210.5-254.5, y 149.1-193.1; row bottom 111.5, 32.1 px clear (was 5.7).
  - 667x375: x 12.7-256.7, y 143.6-363.6 (was 117.2-337.2); X x 207.8-251.8, y 149.1-193.1; row bottom 107.7, 35.8 px clear (was 9.4).
  - Jump zone: clear (picker right edge 260.1 / 259.4 / 256.7 against zone left edges 664.0 / 638.9 / 493.9).
  - Purse, GoalChip, RoundMarker, marker caption, BagButton, the 58 px band: clear. The live bubble at 844x390 (x 400-718, y 124-220): clear.
  - Overlaps, new and old identical: the thumbstick zone (accepted for a panel, handoff 108 section 4) and the EventChip, which steps aside whenever a panel is open (Client.FairEvents chipAside, line 120).
  - Bottom line: the picker's bottom edge is 378.0 / 363.6 / 363.6; the Satchel's and the Stall's is 378.0 / 363.5 / 363.3-363.5. The lowest pixel the picker draws (shadow plus strokes at full thickness) is 387.0 / 372.6 / 372.6, which is 3.0 / 2.4 / 2.4 px from the screen edge, the same as theirs (3.0 / 2.5 / 2.5). My first value, 0.97, left 1.0 / 0.5 / 0.5 px, so I refined it to 0.9639 and re-ran every check on that value.

KID SAFETY:
- Free-text TextBoxes found: 0 (none under StarterGui or anywhere in the DataModel, Edit scan this run). The picker is six fixed faces, pick-from-list; Season_Face sends an index only. The chat in question is Roblox's own TextChatService.
- Gambling look (reels, wheels, roulette, flashing jackpot): none (no reel or reveal; nothing styled)
- Purchase nudges (fake timers, "last chance", pre-ticked upsell, hidden close): none. The picker's X is 44 px on phones, 59 px on desktop, and now reachable.
- Purchase buttons honest (price visible, says what you get, looks like a purchase): yes (no purchase UI touched)
- Theme keeps the Minimal label reachable (no fear-driven or casino aesthetics): yes

ISSUES:
#1 [LOW]: HudGui.EventChip sits inside Roblox's chat window on desktop
Location: StarterGui.HudGui.EventChip (ImageButton, it opens the Season tab). Client.Hud layoutTop writes its AnchorPoint and Position every layout (lines 219-225: X 0.019, under the HUD row), so a StarterGui edit would be overwritten.
Expected: a desktop player with the chat showing can click the chip.
Actual: live at 2554x1153 the chip is x 48.5-282.5, y 94.8-154.8 (ScreenGui space), inside the chat window (x 8-483, y 12-285.75). The mouse tool refuses it: "VirtualInput::SendMousePosition: position (165.5, 182.8) hits CoreGUI". By the same layout arithmetic it is inside the chat window at 1920x1080 (y 93.5-153.5), 1366x768 (87.9-147.9), 1280x720 (87.0-147.0) and 1000x600 (75.8-135.8). I did not try a human click: reviewer 136 Q5 notes only the input bar is known to swallow clicks, and the chip sits in the window part.
Impact: desktop only; the chip and its text sit under the chat's messages, and its tap may not land. The Season tab stays reachable through the bag button.
Fix: luau-scripter — in Client.Hud layoutTop place the chip outside the chat's box (x 8-483; y 12 to 59 + 0.25 x the area height) on a mouse device, e.g. to the right of x 491 beside the HUD row; keep the phone place. ui-designer re-measures afterwards.

#2 [LOW]: the PrizeBanner / ContestCard slot lies over the chat's input bar on desktop (computed, not run live)
Location: StarterGui.MomentGui.PrizeBanner and StarterGui.MomentGui.ContestCard (Position {0.065, 0}, {0.305, 0}; MomentGui ignores the inset)
Expected: the 3 s banner and the result card read clean.
Actual (from their StarterGui properties in a CoreGui frame):
  - 2554x1153: PrizeBanner x 166.0-656.8, y 293.7-353.7 against the input bar y 285.75-332.75, so its top 39 px are under the bar. ContestCard x 166-571, y 293.7-348.4.
  - 1920x1080: PrizeBanner y 271.4-331.4 against the bar y 267.5-314.5.
  - 1366x768 and smaller: both also reach into the chat window.
Impact: none functional (neither is Active); the chat's input bar and text draw over the banner's upper part. Desktop only.
Fix: experience-designer / luau-scripter — a decision, not a quick edit: the slot's Scale Position is shared with the phone layout (x 54.9-414.7, y 118.9-162.9 at 844x390), so a static value cannot clear the chat on desktop and keep the phone place.

VERIFICATION:
- Script-managed elements: FacePicker.Visible and its PopScale.Scale (Client.Season). Visible, Enabled, Text and BackgroundTransparency untouched: yes; no animation on load: yes (no script).
- Baseline diff (path, ClassName, Visible, Active, Z, Position, Size, AnchorPoint, Text, constraints, ScreenGui Enabled, DisplayOrder, ResetOnSpawn, IgnoreGuiInset, ScreenInsets) before the first edit against the end: exactly 1 changed line of 1,875.
  - HudGui 181, ActionGui 291, MomentGui 191, StallGui 187, SatchelGui 923, SeasonGui 102 lines.
  - With FacePicker's two values put back, all six djb2 hashes equal the originals.
  - Baseline attribute removed: yes (none was written; the baseline lived in memory and is cleared).
- No invisible text: yes   No low contrast: yes (no colour touched)   No default fonts: yes   No Offset on major elements: yes
- UIAnimations: 0 scripts (none written); --!strict readback: not applicable; no remotes, no requires: yes
- Console clean after edits: yes. Edit shows only the Studio Memory notice. The three "hits CoreGUI" lines are the mouse tool's cursor path from the origin crossing the chat on its first move of a session (positions near (222, 128), (342, 166), (455, 201)), not game output.   Play session: three started, all stopped; get_studio_state shows Edit.
- No duplicate modifiers: yes (0)   Screen capture: taken (MCP capture draws PlayerGui, not CoreGui, so the chat is drawn in from the measured numbers where shown)
- PROOF, desktop against the chat. Live in the Client at 2554x1153 (area 2554 x 1095, ScreenGui space = origin under the 58 px bar; ExperienceChat is a CoreGui ScreenGui with IgnoreGuiInset false, DisplayOrder -1, so its rectangles share this space):
  - Chat window (8, 12), 475 x 273.75: y 12-285.75. Input bar (16, 285.75), 459 x 47: y to 332.75. ChatWindowConfiguration and ChatInputBarConfiguration Enabled true throughout.
  - Before: picker x 48.5-377.5, y 204.4-501.1; X x 311.6-370.9, y 211.9-271.2, inside the window; the top face row (y 285.6-375.4) half in the input bar's band. Title, X and 3 of 6 faces under the chat.
  - After (final 0.9639): picker x 48.5-377.5, y 758.8-1055.5 (329.0 x 296.6); X x 311.6-370.9, y 766.2-825.6; faces 88.2 x 89.8. Descendants of the picker under the chat window or the input bar: 0. Gap from the picker's top to the chat's bottom: 426.1 px.
  - The chat's size scales: measured on the same play view at three window heights, the window is 273.75 / 165.5 / 148 px tall for areas 1095 / 662 / 592 (exactly 0.25 x the area), the input bar always 47. Width 475 at viewports 2554 and 2538 wide; not measured narrower.
  - Frames (rig numbers matched the live ones to 0.01 px at 2554x1153, 2538x720 and 2538x650 for both layouts). Panel y range, gap to the chat's bottom, bottom margin (ScreenGui space):
    - 2554x1153: 758.8-1055.5, +426.1, 39.5
    - 2538x720: 341.5-638.1, +117.0, 23.9
    - 2538x650: 274.0-570.6, +67.0, 21.4
    - 1920x1080: 688.5-985.1, +374.0, 36.9
    - 1600x900: 515.0-811.6, +245.5, 30.4
    - 1366x768: 387.7-684.4, +151.2, 25.6
    - 1280x720: 341.5-638.1, +117.0, 23.9
    - 1024x768: 387.7-684.4, +151.2, 25.6
    - 1000x600: 225.8-522.4, +31.3, 19.6
    - 1000x552: 179.5-476.2, -3.0, 17.8 (the panel's top 3 px in the input bar's band; the X, from y 186.9, is clear)
  - The old layout was under the chat at every one of these sizes (X inside the window or the bar, the Title, 3 of 6 faces).
  - The limit: the new panel clears the chat when the viewport is at least 556 px tall (0.9639 x A - 296.64 >= 59 + 0.25 x A, A = area height); the X clears from 546 px.
- PROOF, clicks with the chat enabled:
  - Before: moveTo on FacePicker.CloseButton, refused twice, "position (341.3, 299.5) hits CoreGUI" (the X's centre is (341.25, 241.55) in ScreenGui space, plus the 58 px bar).
  - After, first candidate (0.97, client-side): real click on Face4 gave PrizeFace 4 and the ring; real click on the X closed it.
  - After, in the edited StarterGui and then the final value: planted at Bed1 by a real TendButton click; DevHooks Season Clock 1792973310 gave Dressing "halloween"; the FaceButton opened the picker.
    - Cursor read back at the four corners of the panel, 4 px inside each: (52, 770), (374, 770), (52, 1058), (374, 1058), all reached.
    - moveTo by instance path reached Face1, 2, 3, 5, 6 and the X with no refusal.
    - Real click on Face4 and on Face2 gave PrizeFace 4 / 2 and the PickedRing; real click on the X gave Visible false and PopScale back to 1.
    - F reopened it (final value).
- PROOF, the pumpkin and the picker. The planted Prize Pumpkin (300 lbs, Halloween clock) sits at the screen centre: a 4 x 3.7 stud box at 13 studs ahead of the avatar. Camera turned about 22 degrees (Right arrow held 190 ms), the way the Prize turn leaves it 20 degrees aside:
  - Desktop 2554x1153: pumpkin on screen x 1104-1249, y 412-564; avatar at x 1277; picker right edge 377.5, so no overlap and 727 px apart.
  - Phone frame 844x390: the gourd sits at about x 365-400, y 168-205, between the picker (right edge 260) and the bubble (x 400-718).
  - Behind the avatar, with the camera straight behind it, it spans x 1266-1415, covered by the avatar and the bubble: that is the camera, not the picker, and the same before.
- Captures (viewport 2554x1153, saved 1920x866, and 1:1 844x390 phone crops), in C:\Users\aiden\AppData\Local\Temp\claude\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\0b16eaeb-709a-42a2-a23b-600d78c66e29\scratchpad\ui137\:
  - desktop-before-2554x1153.jpg and desktop-before-chat-overlay.png (the picker under the drawn chat rectangles)
  - desktop-after-final-2554x1153.jpg and desktop-after-final-chat-overlay.png
  - phone-before-844x390.png (old values) and phone-after-final-844x390.png. In the phone frames the grey ring at lower left is the device-view tool's thumbstick ghost, not the game.
  - phone-after-844x390.png and desktop-after-a/b/c-*.jpg are from the superseded 0.97 run.
  - The phone frames used the Game Master's tools/device-view-v2.luau with "SeasonGui" added to SCREENS in a copy (Client only, gone at stop). It does not move the picker into the phone area as shipped (report 133, note 5); worth adding to the tool.
- Place guard: every write and read chunk asserted GameId 10770294697 and PlaceId 94361761899405. Nothing saved or published. ServerStorage.AgentHelpers (2 modules) untouched. The two CoreGui rigs and the device-view are gone; no ZZ_ instance remains.
- Dev attributes: I set ServerStorage.DevSeedJson twice ({"tutorialStep":6,"coins":500,"records":{"harvests":2},"daily":{"tile":1,"lastDay":20742}}) and removed it both times. ServerStorage.DevSeasonClock 1792771500 (the Game Master's) is untouched; the last scan reads exactly that one attribute.
- Studio window: resized with window.ps1 (heights 975 and 905) and the earlier scratch sz.ps1 (1400x905), fronted with world/d4-93-front-studio.ps1 whenever RenderStepped read 0, then maximised again and the previous foreground window (handle 201660) put back. Window management only; no key or click reached Studio.

WAITING ON AIDEN:
- None

BEFORE / AFTER (for the undo), the only properties changed:
- StarterGui.SeasonGui.FacePicker.AnchorPoint: (0, 0) -> (0, 1)
- StarterGui.SeasonGui.FacePicker.Position: {0.019, 0}, {0.1867, 0} -> {0.019, 0}, {0.9639, 0}   (stored 0.01899999939 / 0.1867000014 -> 0.01899999939 / 0.9639000297)
- Undo, in Edit (nothing else needs reverting):
    local fp = game.StarterGui.SeasonGui.FacePicker
    fp.AnchorPoint = Vector2.new(0, 0)
    fp.Position = UDim2.new(0.019, 0, 0.1867, 0)
- Also: buglist #81 is fixed by this change. Nothing in git changed.

NOTES FOR luau-notes (method):
- The MCP mouse tool's explicit x and y are in ScreenGui space (it adds the 58 px bar); it moves the cursor along a path and stops at the first CoreGUI hit while still returning Success, so read UserInputService:GetMouseLocation() to prove arrival. The instance_path form errors when the end point hits CoreGUI.
- window.ps1 -Height after d4-93-front-studio.ps1 works; the other order does not (fronting maximises the window again).

READY FOR REVIEW
