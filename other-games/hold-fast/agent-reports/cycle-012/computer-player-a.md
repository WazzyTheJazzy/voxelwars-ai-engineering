=== TEST REPORT ===
Cycle: 12
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-012/computer-player-a.md
Architecture: gamemaster/architecture.md
Task: computer-player call 1, Part A of "Charts walkthrough (cycle 12)" on the Memory store: take today's map, sail to Treasure Isle, dig at the X, sail home, bank the Chart chest, then see the same-day map refused
Walkthrough: bank today's Chart chest (150) after digging it at the X; win signal = PROOF 1 (step 7: state=Done spot= cargo=1 value=150 chart=150/rack/ship, dev "claim":<today>, parts=181 welds=175) and PROOF 2 (step 10: doubloons=150 cargo=0 banked=2, recorder Banked:150), then step 11 ChartDone:nil

Level completed: yes

GOAL VERIFICATION:
- Win signal (Walkthrough): PROOF 1 at step 7 (Chart snippet: state=Done, spot= empty, cargo=1, value=150, chart=150/rack/ship, dev "claim":<today>) AND PROOF 2 at step 10 (doubloons == D0 + V, cargo=0, banked=2, recorder Banked:150); step 11 same-day refusal (ChartDone:nil)
- Observed, PROOF 1 (Server, round 13, after the Dig click; the Chart snippet with the Treasure snippet's parts/welds appended, verbatim):
  today=20725 state=Done spot= point=nil mound=- | data=Ready tDone=true doubloons=0 banked=1 carrying=nil | moored=Isle cargo=1 value=150 compass=Home | chart=150/rack/ship | board=🏝 Treasure Isle / 🧰 Chart chest · 150 🟡 | dev={"state":"Done","rowSpot":"Dig3","today":20725,"claim":20725,"invited":true} | parts=181 welds=175
  - today=20725 and "claim":20725, so dev claim == the snippet's own today=.
  - Recorder (Client): ChartDug:nil@1790689181.97 and toast "A chart chest is on your ship! 🧰". Client ChartBeacon.Enabled=false. All four DigPrompts Enabled=false.
  - Timing: the click and this read were dispatched together, the read carrying task.wait(1.5), so it was taken about 2-3 s after the click. State was already Done. I cannot give a tighter figure than that.
- Observed, PROOF 2 (Server, round 23, 2.5 s wait after the Bank click). Just before the click: PRE-BANK V=value=150 C=cargo=1 D0=doubloons=0 banked=1 moored=Harbor state=Done chart=150/rack/ship health=100/100. After the click, verbatim:
  today=20725 state=Done spot= | data=Ready tDone=true doubloons=150 banked=2 carrying=nil | moored=Harbor cargo=0 value=0 compass= | chart= | parts=179 | dev={"state":"Done","rowSpot":"Dig3","today":20725,"claim":20725,"invited":true} | health=100/100
  - doubloons 150 == D0 0 + V 150. Recorder: Banked:150@1790689483.27 and toast "+150 🟡 banked!". DoubloonLabel "🟡 150".
- Observed, step 11 (Server, round 26, after clicking the take-map ActionButton at the board), verbatim:
  today=20725 state=Done spot= point=nil | data=Ready doubloons=150 banked=2 carrying=nil | moored=Harbor cargo=0 value=0 compass= | chart= | dev={"state":"Done","rowSpot":"Dig3","today":20725,"claim":20725,"invited":true} | health=100/100
  - Recorder: ChartDone:nil@1790689528.22 and toast "Today's treasure is found! ⭐". doubloons=150 and cargo=0 unchanged, no second Chart chest.
- Match: yes (both proofs and the step-11 refusal)
- Game responded: map taken (Held, Dig3, X beacon, compass=Isle); dig placed a Chart chest on the rack (cargo 0 to 1, parts 179 to 181, compass flipped to Home); bank added 150 and popped the chest (cargo 0, parts back to 179); the same-day take was refused with a toast and no state change
- Pre-session state: fresh (before round 1: state=Open, doubloons=0, cargo=0, claim=0, banked=1, dev rowSpot Dig3)

MOVEMENT AUDIT:
- character_navigation: WORKS (round 1: (0.0, 8.6, 232.0) -> (5.6, 7.6, 222.7), 10.9 studs)
- user_keyboard_input: WORKS (round 2: W held 1 s, (5.6, 7.6, 222.7) -> (5.6, 7.6, 206.3), 16.4 studs)
- Mode used: BOTH (character_navigation for world points and the gangplank, user_keyboard_input for E, and the designed chunks below)
- Rounds spent on movement diagnosis: 0 (the 2 audit rounds count in the budget's audit line)
- AgentControl fallbacks: - None
- Designed test transports used (all reported per the architecture; none was a fallback):
  - Fight recorder (Client), armed right after the start, before any other read: "recorder armed, run 1 toast=true fire=true counter=true".
  - Under-way walk chunk on the moored ship for the deck legs (helm approach, the (3, 8, -2) hatch stand point) in rounds 5, 10, 15 and 21.
  - Steering chunk: MODE "isle" 2 calls (call 1 "timeout (furled; call again)", call 2 "isle reached TreasureStep=7 after 8 s"), MODE "home" 3 calls (2 furled timeouts, then "home reached TreasureStep=7 after 12 s"). Bug #39's furl-and-resume worked. Each call after a timeout resumed at once with no overshoot.
  - capture-studio.ps1 (PrintWindow) once, for the X capture.

ROUTE TAKEN:
- Planned: board (6, 7.5, 222) -> Berth1.Gangplank -> helm -> Isle (steer "isle") -> anchor -> (3, 8, -2) -> Go ashore -> Dig3 stand (-397.2, 9, -722.1) -> Dig -> jetty head (-378.5, 7.5, -680) -> Board -> helm -> steer "home" -> anchor -> (3, 8, -2) -> Bank -> Go ashore -> board (same-day refusal)
- Actual (all steps completed, in order):
  - Step 0, round 0: recorder armed; data=Ready tDone=true state=Open doubloons=0 cargo=0, no chart= entry; Client ChartBeacon.Enabled=true glyph 🗺 color ffffff, points=1, adornee=true, digs all Enabled=false. The ChartReady toast never appeared in the log (the log starts with "armed"; not a failure).
  - Rounds 1-3: audits, then the board. ActionButton "🗺 Take map"; ChartPrompt.ObjectText "Chart chest · 150 🟡"; board= "🏝 Treasure Isle / 🧰 Chart chest · 150 🟡". After the click: state=Held spot=Dig3 point=-399, 6.75, -723 (mound -399.0, 6.8, -723.0, within 0.1); recorder ChartTaken:nil and toast "Map taken! Sail to the X 🏝"; Glyph.Text "X"; compass=Isle already at the harbor.
  - Round 4-7: the gangplank read "⚓ Board" (bug #37 OK), E gave aboard=Ship_45671162 at local (0, 8.6, 5.0). Deck legs to the helm read "Take helm"; E gave atHelm=true, anchor=true. Anchor up, wait 3 s, SailUp once: anchor=false notch=1 speed=12.0 compass=Isle, GateArrow.Visible=true.
  - Rounds 7-9: steer "isle" 2 calls. Treasure snippet: range=Isle, tStep=7. Then AnchorButton: moored=Isle anchor=true compass= (empty) within 3 s.
  - Rounds 10-11: LeaveHelm, walk legs; ActionButton "👣 Go ashore"; click gave aboard="" world (-380.0, 7.6, -697.0), 0.1 from (-380, 7.5, -697).
  - Rounds 12-13 (TreasureIsle): walked to (-396.5, 9.6, -721.8) with no isle chest picked up. ActionButton "⛏ Dig"; DigSpot3=true and DigSpot1/2/4=false; DigPrompt HoldDuration 1.5, MaxActivationDistance 6; cargo=0 value=0. The X captured (below). Dig click gave PROOF 1.
  - Round 14: Client beacon=false; all DigPrompts false; ActionButton hidden (see issue #1). Navigated to the jetty head (-378.5, 7.5, -680): ActionButton "⚓ Board", click gave aboard=Ship_45671162.
  - Rounds 15-20: walk to the helm, "Take helm", anchor up, wait 3 s, SailUp: compass=Home, rel -155 (the hull had to turn around). Steer "home" 3 calls, "home reached" at dist 15. AnchorButton: moored=Harbor range=Harbor, doubloons still 0 (no bank yet).
  - Rounds 21-23: LeaveHelm, legs to (3, 8, -2) (local (3.0, 8.6, -1.5)); ActionButton "🟡 Bank"; PRE-BANK V=150 C=1 D0=0; click gave PROOF 2.
  - Rounds 24-26: "👣 Go ashore" gave world (0.0, 8.6, 232.0), 0.6 from (0, 8, 232). Navigated to (5.6, 7.6, 222.7); ActionButton "🗺 Take map" visible (ChartPrompt still enabled at state=Done); click gave ChartDone:nil.
  - Step 12: ClientUiQuery: textBoxes [] (no TextBox), screenGuiCount 4, buttonCount 31, health 100/100. Final snapshot: recentErrors [], chartChestsInWorld 0, cargo 0. Play stopped.

ROUND BUDGET:
- Rounds used: 26/110 (well under the itemized budget; every step completed, so nothing to note as overrun) | wall clock: about 13 min of play by the game server clock (recorder armed@1790688764.60 -> last read 1790689531.39 = 767 s), plus reading and setup; about 25/80 in total, an estimate | time-boxed: no
- Lost to deaths / stuck recovery / progress stalls: 0 / 0 / 0
- Pacing note: the steering chunk furled on each 45 s call as designed (bug #39). The isle leg took 2 calls and the home leg 3, so 5 of the 26 rounds are steering calls.

DEATHS: 0 total
- Health read 100/100 at rounds 1, 2, 5, 9, 12, 23, 25, 26 and in the final snapshot (isAlive true). Health was never below max.

WHAT WORKED:
- The whole Chart loop on the Memory store, end to end: ChartBoard take, Held/Dig3, X beacon, dig, chest on the rack, sail home, bank, refusal.
- ChartTaken:nil and toast "Map taken! Sail to the X 🏝"; ChartDug:nil and toast "A chart chest is on your ship! 🧰"; Banked:150 and toast "+150 🟡 banked!"; ChartDone:nil and toast "Today's treasure is found! ⭐"; every toast landed in the recorder.
- Fix #40 (the X beacon): confirmed in the PrintWindow capture saved at gamemaster/reports/cycle-012/c12-cp-a-x.png. A red X (ff3b6b, TextSize 48, AlwaysOnTop, UIStroke on) is drawn at the Dig3 mound. It sits where WorldToViewportPoint put it (713, 441 on a 1651x877 viewport), and the chest icons show too. Beacon reads at the isle: adornee=true, enabled=true, glyph "X".
- DigPrompt gating: only the held map's mound is enabled (DigSpot3), the other three false, and all four false when spot= is empty or state=Done. ActionButton "⛏ Dig" appeared only at the held spot.
- The ship's chest accounting: parts 179 -> 181 -> 179 and welds 174 -> 175, matching parts = 179 + 2 x shipChests, with owner=server. Chest holder was only "rack" (never anything else); no second Chart chest.
- Doubloons stayed 0 until the bank (read at rounds 3-21) and 150 after; ChestsBanked 1 -> 2.
- Bug #37 (gangplank reads "⚓ Board") and bug #39 (isle/home furl-and-resume) both behaved as specified.
- Kid safety: no TextBox in PlayerGui; no purchase prompts appeared.
- ABORT list: none triggered. No chart chest with a holder other than "rack"; no second chest on the same UTC day; the claim (20725) was written only with the chest placed (cargo 0 -> 1, ChartDug logged); doubloons changed only at the bank; no DigPrompt was enabled while spot= was empty; nothing from the M4 abort list was seen.

BUGS FOUND:
- #1 (LOW): the step-8 read as written does not hold; the hidden ActionButton keeps its old Text.
- #2 (LOW): the default ProximityPrompt billboard overlaps the ActionButton at the dig.

Issues Found:
#1 [LOW]: Step 8 wording: ActionButton.Text still reads "⛏ Dig" after the dig (the button is hidden)
Location: Players.<name>.PlayerGui.ShipHud.ActionButton (Client); steps 6-8 of "Steps, Part A" in gamemaster/architecture.md
Expected: step 8 says "ActionButton.Text is not the dig text" at the mound after the dig.
Actual: at round 14 (about 10 s after the dig, standing at the mound) ActionButton.Visible=false with Text still "⛏ Dig"; all four DigPrompts Enabled=false, so no dig is offered. The same stale-text behaviour showed at round 21 (Visible=false, Text "Take helm") right after LeaveHelm, before the "🟡 Bank" prompt rendered. The button hides on no prompt and keeps its last text.
Impact: none for a player; the button is hidden, so nothing dig-shaped is on screen and the refusal holds. It is a test wording problem: read Visible=false, not Text.
Fix: architect - change step 8 (and its Drills mirror) to "ActionButton.Visible = false and DigPrompt.Enabled = false at that mound"; or luau-scripter - clear ActionButton.Text when it hides, if the Text read is wanted.

#2 [LOW]: The default ProximityPrompt billboard renders behind the ActionButton at the dig
Location: PlayerGui.ProximityPrompts.Prompt.TextButton (Client); seen at the Dig3 mound, TreasureIsle
Expected: one prompt affordance at a time (ActionButton is the HUD's action).
Actual: in the PrintWindow capture (gamemaster/reports/cycle-012/c12-cp-a-x.png) a translucent "E / ⛏ Dig" prompt plate sits at about (650-795, 570-640), partly covered by the ActionButton (676-976, 545-660). ClientUiQuery also lists ProximityPrompts.Prompt.TextButton[Button] as visible. Seen once at the Dig3 stand point; not checked at the other prompts.
Impact: a doubled, overlapping dig affordance on PC; cosmetic. It may be intended (the E key hint on PC), so treat as a check for the designer.
Fix: ui-designer - confirm the E-hint plate is meant to sit beside the ActionButton and, if not, move or suppress it while ActionButton shows the same action.

Console: clean of game errors. Two lines only. Round 0: "PlayerData: mode Memory (in-memory store, Studio only; nothing persists)" (expected). Round 26: an Assistant TestAutomationUtils line "VirtualInput::SendMousePosition: position (220.0, 202.7) hits CoreGUI" (a Studio-tooling line from one MCP click; every click I sent did what it should, so it cost nothing). GameStateBridge recentErrors [] at the start and end.
Screenshots: 2 taken, 0 timed out. Round 12: an MCP screen_capture, whose first call was rejected for a missing capture_id argument and whose retry succeeded. Round 13: a PrintWindow capture, saved to gamemaster/reports/cycle-012/c12-cp-a-x.png. Test-environment note: the MCP screen_capture frame did not render BillboardGuis (the X, the chest icons) or the prompt plate, while the PrintWindow frame did. The X judgement rests on the PrintWindow frame and on the Client reads (Enabled, Adornee, on-screen point).
WAITING ON AIDEN:
- None
AgentHelpers still installed: yes (ServerStorage.AgentHelpers has GameStateBridge and AgentControl; the Game Master removes them before staging)

PLAY SESSION STOPPED: yes (start_stop_play is_start false; get_studio_state reads Edit, Available DataModels: Edit)
