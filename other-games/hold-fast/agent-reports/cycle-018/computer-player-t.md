=== TEST REPORT ===
Cycle: 18
Studio: d88416d3-2b7a-4711-bc30-418385938fed (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-018/computer-player-t.md
Architecture: gamemaster/architecture.md
Task: computer-player call T (Build Order "M5c2 Splash and chase (cycle 18)" step 7, call T): Part A of "Treasure walkthrough (M4, cycle 11)" in Harbor mode on the Memory store. This is the M4 stow, bank and Go-ashore regression for cycle 18's CargoService edit (withinStowRange travel floor, stolen items only); the steal and splash layer is expected to stay dormant.
Walkthrough: a returning kid who has finished the fight sails to Treasure Isle, carries two chests aboard and stows them, sails home, banks, and buys the Mint hull stripe. Win signal: Players.<name>.Doubloons == V (the ship's CargoValue just before the bank, V >= 50) within 3 s of the Bank hold; then within 3 s of the buy Doubloons == V - 50, LoadoutHullStripe == "Mint", OwnedCosmetics contains Mint, live stripes 7fd6b0.

Level completed: yes

GOAL VERIFICATION:
- Win signal (Walkthrough): Part A Proof. (1) `Players.<name>.Doubloons == V` within 3 s of the Bank hold (step 10), V = the ship's CargoValue read just before the bank. (2) Within 3 s of the buy (step 12): `Doubloons == V - 50`, `LoadoutHullStripe == "Mint"`, `OwnedCosmetics` contains `Mint`, live stripes `7fd6b0`.
- V recorded just before the Bank click (Server, step 10): V = value = 200, C = cargo = 2, D0 = doubloons = 0 (a Captain chest 150 stowed in step 8, a Small chest 50 stowed in step 8b). Verbatim PRE-BANK line:
  PRE-BANK data=Ready tStep=6 tDone=false doubloons=0 banked=0 owned=Canvas,Crew,Gull,HarborBlue carrying=false walk=16.0 | moored=Harbor range=Harbor anchor=true cargo=2 value=200 compass= | aboard=Ship_45671162 local=2.9,8.6,-1.2 world=-85.6,8.6,97.5 | parts=183 welds=176 shipChests=2 owner=server stripe=HarborBlue port=2e6fb5 | chests=Small/50/rack/ship@17(-76,6,111) Captain/150/spawn/loot@935(-380,6,-790) Captain/150/rack/ship@18(-72,6,109) Captain/150/spawn/loot@897(-350,6,-760) Captain/150/spawn/loot@878(-380,6,-730) Small/50/spawn/loot@920(-359,6,-781) Small/50/spawn/loot@917(-410,6,-760) Small/50/spawn/loot@933(-401,6,-781) | health=100/100
- Observed, step 10 (Server; doubloons first read non-zero 1.02 s after the Bank click returned, this verbatim read 0.4 s later, so about 1.5 s after the hold began; verbatim snippet line):
  BANK data=Ready tStep=7 tDone=true doubloons=200 banked=2 owned=Canvas,Crew,Gull,HarborBlue carrying=false walk=16.0 | moored=Harbor range=Harbor anchor=true cargo=0 value=0 compass= | aboard=Ship_45671162 local=2.9,8.6,-1.2 world=-85.4,8.7,97.5 | parts=183 welds=176 shipChests=2 owner=server stripe=HarborBlue port=2e6fb5 | chests=Small/50/banked/ship@17(-76,6,111) Captain/150/spawn/loot@935(-380,6,-790) Captain/150/banked/ship@18(-72,6,109) Captain/150/spawn/loot@897(-350,6,-760) Captain/150/spawn/loot@878(-380,6,-730) Small/50/spawn/loot@920(-359,6,-781) Small/50/spawn/loot@917(-410,6,-760) Small/50/spawn/loot@933(-401,6,-781) | health=100/100
  - doubloons 200 == D0 0 + V 200, cargo=0 value=0 banked=C=2, tDone=true, both chests Holder=banked (lid pop in progress, so parts=183 shipChests=2 at that instant, as the architecture allows).
  - Lid pop done by the next read (about 8 s later): `t=1791497481.37 parts=179 welds=174 shipChests=0 doubloons=200 tDone=true banked=2`.
  - Recorder (Client Log, same read): `Banked:200@1791497473.04;TreasureStep:7@1791497473.04;TreasureStepDone:6@1791497473.04;toast:+200 🟡 banked!@1791497473.04;ShipwrightReady:nil@1791497477.05;toast:The Shipwright is open! 🎨@1791497477.05`. ShipwrightReady came 4.01 s after TreasureStep:7 (window ReadyToastDelaySeconds +/- 0.5 s). Client at that read: ShipwrightBeacon.Enabled=true, DoubloonLabel "🟡 200", StepCounter "6/6", TutorialPanel.Visible=false.
- Observed, step 12 (Server; Mint stripe first read 0.07 s after the Buy click returned, this verbatim read 0.3 s later; verbatim snippet plus attribute line):
  BUY data=Ready tStep=7 tDone=true doubloons=150 banked=2 owned=Canvas,Crew,Gull,HarborBlue,Mint carrying=false walk=16.0 | moored=Harbor range=Harbor anchor=true cargo=0 value=0 compass= | aboard= local=55.5,6.2,-189.1 world=-51.4,7.6,289.5 | parts=179 welds=174 shipChests=0 owner=server stripe=Mint port=7fd6b0 | chests=Captain/150/spawn/loot@1128(-380,6,-790) Captain/150/spawn/loot@1091(-350,6,-760) Captain/150/spawn/loot@1071(-380,6,-730) Small/50/spawn/loot@1114(-359,6,-781) Small/50/spawn/loot@1109(-410,6,-760) Small/50/spawn/loot@1126(-401,6,-781) | health=100/100
  LoadoutHullStripe=Mint OwnedCosmetics=Canvas,Crew,Gull,HarborBlue,Mint Doubloons=150
  - doubloons 150 == V 200 - 50; stripe=Mint; owned contains Mint; port=7fd6b0. Client: Options.Mint.Check.Visible=true, BuyButton.Visible=false, WalletLabel "🟡 150". Recorder: `Bought:nil@1791497541.72;toast:New look! 🎨@1791497541.72`.
- Match: yes (both Proof halves)
- Game responded: bank credited 0 -> 200 and popped both chests (parts 183 -> 179, welds 176 -> 174), toast "+200 🟡 banked!", the Shipwright opened (beacon on, toast "The Shipwright is open! 🎨" 4.01 s after TreasureStep:7); the buy debited 50, equipped Mint, recoloured HullStripePort to 7fd6b0, showed the Check on the tile and hid BuyButton, toast "New look! 🎨".
- Pre-session state: fresh (Edit ServerStorage attributes before start: only `DevSeedJson={"tutorialComplete":true,"fightComplete":true}`, no DevServerMode, so a Harbor server; step 1 read `data=Ready tStep=1 tDone=false doubloons=0 cargo=0 moored=Harbor parts=179`, not a won state).

CYCLE 18 READS (Harbor mode, steal/splash layer expected dormant):
- DevHooks Steal (`ServerStorage.DevHooks:Invoke("Steal", "Partydude896")`, Server): before step 1 `STEAL=dark`; at the end (after the buy, equip tests, Session read and board from land) `STEAL=dark`. Both as expected.
- Census (Server, the Build Order's chunk): before step 1 `steal=0 point=0 attrs=0 playerAttrs=0 carrier=false`; at the end `steal=0 point=0 attrs=0 playerAttrs=0 carrier=false`. Both as expected (no RivalCarrier in Harbor).
- Client splash/badge/chase read: before step 1 `splash=false badge=false chase=false`; at the end (aboard, after the whole session) `splash=false badge=false chase=false`. Both as expected.
- Every chest stow accepted at the first try, no travel-floor refusal in Harbor (withinStowRange floor did not leak):
  - Stow 1 (step 8, Captain chest 150, picked up at (-362.6, 9.6, -734.3), about 55 studs of jetty and deck walking after the pickup): one ActionButton click at the hatch stand point; `cargo` first read as 1 at 0.23 s after the Server poll began (the poll began right after the click returned), then `cargo=1 value=150 carrying=false walk=16.0 tStep=5 parts=181 welds=175`, chest `Captain/150/rack/ship`, CargoLabel "🧰 1/6 · 🟡 150".
  - Stow 2 (step 8b, Small chest 50, picked up at (-397.4, 9.6, -734.3)): one click; `cargo` first read as 2 at 0.28 s after the poll began; then `cargo=2 value=200 carrying=false walk=16.0 tStep=5 parts=183 welds=176`, chests `Small/50/rack/ship Captain/150/rack/ship`.
  - Neither stow was refused, retried or visibly delayed (both visible within about 1 s of the click, counting the ActionButton's own hold).
- Console: no `StealService:` line, no `StealView` line and no game error at the start, after the bank and at the end. The ChartController "Infinite yield ... ChartBeacon" warning (LOW #56) did not appear. GameStateBridge recentErrors 0 at the end.
- Session read (DevHooks Session, step 14, verbatim fields): `"doubloons":150`, `"ownedCosmetics":{"HarborBlue":true,"Canvas":true,"Mint":true,"Gull":true,"Crew":true}`, `"chestsBanked":2`, `"valueBanked":200`, `"voyagesBanked":1`, `"loadout":{"hullPaint":"Mint",...}`. Also present and inert in Harbor: `"protectedVoyagesLeft":3`, `"robberies":0`, `"timesRobbed":0`, `"handoff":false`. All step-14 numbers match (V - 50 = 150, C = 2, V = 200, one bank act).

MOVEMENT AUDIT:
- character_navigation: WORKS (round 1: (0.0, 8.6, 232.0) -> (-11.3, 8.6, 200.6), 33 studs, 4.2 from Berth1.Gangplank)
- user_keyboard_input: WORKS (round 2: W held 1 s, (-11.3, 8.6, 200.6) -> (-11.4, 7.6, 194.2), 6.5 studs)
- Mode used: BOTH (character_navigation for world points; user_keyboard_input for the E holds of Board, Take helm and Shipwright; user_mouse_input for HUD buttons by instance path and for the ActionButton clicks)
- `# TRANSPORT: navigation=WORKS keyboard=WORKS -> BOTH`
- Rounds spent on movement diagnosis: 0 (the 2 audit rounds count in the budget)
- AgentControl fallbacks: - None (no moveTo, teleport, resetCharacter or setWalkSpeed)
- Designed transports used (all from the architecture; none is a fallback): Fight recorder (Client, armed right after the start, before any other read: "recorder armed, run 1 toast=true fire=true counter=true"); Treasure snippet (Server, verbatim fields, reused as read-only chunks); census and Steal reads (read-only); Under-way walk chunk (Client, as `shared.Walk`) for every deck leg; steering chunk (Client, as `shared.Steer`, MODE and SECONDS as parameters, logic unchanged): isle 2 calls (call 1 "timeout (furled; call again)" at dist 169, call 2 "isle reached TreasureStep=2 after 14 s"), home 3 calls (two furled timeouts at dist 618 and 86, then "home reached TreasureStep=5 after 7 s"); render gate (Client RenderStepped count) = 23 per second, viewport 1651 x 1153.

ROUTE TAKEN:
- Planned: Start -> board Berth1 -> helm -> anchor up, sail up -> steer isle -> anchor -> unmoor and moor again (4b) -> Go ashore -> chest 1 -> board -> stow -> Go ashore -> chest 2 (8b) -> board -> stow -> helm -> sail home -> anchor -> Bank -> Go ashore -> Counter -> buy Mint -> equip tests -> unaffordable -> Session read -> board from land -> kid safety -> stop.
- Actual (every step completed, in order):
  - HarborCove, steps 1-2: start reads matched (`data=Ready tStep=1 tDone=false doubloons=0 cargo=0 moored=Harbor parts=179`, DoubloonLabel "🟡 0", StepCounter "1/6", ShipwrightBeacon.Enabled=false). Gangplank "⚓ Board" (E hold) -> `aboard=Ship_45671162` local (0.0, 8.6, 5.0); helm legs ok, "Take helm", AtHelm true; anchor up, 3 s, SailUp: `anchor=false notch=1 speed=5.7-6.9 compass=Isle`, GateArrow.Visible=true.
  - Open water to Treasure Isle, step 3: 2 steering calls, "isle reached TreasureStep=2", `range=Isle` (about 60 s of steering).
  - Isle, step 4 and 4b: anchor `anchor=true moored=Isle tStep=3 compass=` empty. SailDown x2, raise: `anchor=false moored= range=Isle tStep=3 compass=Isle`, GuideCue "Button:AnchorButton", GateArrow.Visible=true. Drop: `anchor=true moored=Isle tStep=3 compass=`, GuideCue "Button:LeaveHelmButton", GateArrow.Visible=false. tStep stayed 3. U1 and U2 hold.
  - Step 5: LeaveHelm click (AtHelm false after 1.2 s, no retry needed), legs ok, ActionButton "👣 Go ashore": `aboard=''`, world (-380.0, 7.6, -697.0), 0.1 from (-380, 7.5, -697).
  - Step 6: nearest spawn chests tied at 47 studs; took the Captain 150 at (-359, 6, -739); stand (-362.14, 9, -735.11), reached (-362.6, 9.6, -734.3). ActionButton "🧰 Pick up", ObjectText "Captain's chest · 150 🟡", hold 0.5 s. After the click: `carrying=true walk=12.8 tStep=4`, chest `Captain/150/carried@2.5/carry`, DropButton.Visible=true, ReturnButton.Visible=false. GuideCue "World:IsleLanding"; GuideWorldPoint (-382.5, 10, -676) equals Bollard (-382.5, 5.0, -676) in X and Z.
  - Step 7: jetty head (-378.4, 7.6, -680.9), ActionButton "⚓ Board": `aboard=Ship_45671162 carrying=true`, chest `carried@2.5/carry`.
  - Step 8: legs ok, "📦 Stow": Stow 1 above, `cargo=1 value=150 carrying=false walk=16.0 tStep=5 parts=181 welds=175`, CargoLabel.Visible=true "🧰 1/6 · 🟡 150". GuideCue "Button:ActionButton" at the stand point.
  - Step 8b: "👣 Go ashore" -> world (-380.0, 7.6, -697.0), `carrying=false tStep=5 cargo=1`. Nearest spawn chest the Small 50 at (-401, 6, -739); stand (-397.7, 9, -734.92), reached (-397.4, 9.6, -734.3). ObjectText "Small chest · 50 🟡", `carrying=true tStep=5 cargo=1`, GuideCue "World:IsleLanding" (cycle-11 V fix holds). Board: `aboard=Ship_45671162 carrying=true`; one Client read at BoardPoint before walking: GuideCue "World:HoldHatch" (V fix holds). Stow 2: `cargo=2 value=200 carrying=false walk=16.0 tStep=5 parts=183 welds=176`.
  - Step 9: helm legs ok, "Take helm", AtHelm true. Overlap read at the helm with GuideCue "Button:AnchorButton" and CargoLabel.Visible=true: the GuidePointer (parented into AnchorButton) intersects CargoLabel (issue #1, a repeat of cycle 17's #1). Anchor raise, 3 s, SailUp: `notch=1 speed=5.7 compass=Home`. Steering home: 3 calls, "home reached TreasureStep=5". Anchor: `moored=Harbor tStep=6 anchor=true compass=`, `cargo=2 value=200`.
  - Step 10: LeaveHelm (AtHelm false after 1.2 s), legs ok, ActionButton "🟡 Bank"; Proof 1 above.
  - Step 11: "👣 Go ashore": world (0.0, 8.6, 232.0), 0.6 from (0, 8, 232).
  - Step 12: Counter stand (-51.4, 7.6, 289.5), ActionButton "🎨 Shipwright", E hold: ShipwrightGui open. HullStripe tab, Mint tile: `Mint.PriceLabel.Visible=true`, BuyButton "Buy 🟡 50" Visible and Interactable, WalletLabel "🟡 200" (contains V). Buy: Proof 2 above. Layout read: exactly 7 Visible TextButtons besides OptionTemplate, order HarborBlue, CoralRed, KelpGreen, SunGold, Mint, Plum, Midnight by LayoutOrder; each right edge <= panel right + 1 (Midnight 1304 vs limit 1305, flush) and each AbsoluteSize.Y 206 >= 138 (0.12 x 1153).
  - Step 12b: CoralRed (free): within 0.9 s `stripe=CoralRed port=d9534f`, doubloons 150, BuyButton hidden, no visible SelectedRing (0 found). Mint (owned): `stripe=Mint port=7fd6b0`, doubloons 150 unchanged.
  - Step 13: Figurehead tab, Seahorse: BuyButton Visible, Text "Find 250 more 🟡", Interactable=false. Forced click: after 1.2 s `doubloons=150`, owned and stripe unchanged.
  - Step 14: Session read as under CYCLE 18 READS; all numbers match.
  - Step 15: CloseButton click (ShipwrightGui.Enabled=false), navigated to Berth1.Bollard (-9.8, 10.6, 192.4), ActionButton "⚓ Board", click: `aboard=Ship_45671162` within 2 s, local (0.0, 8.6, 5.0), world (-85.7, 8.7, 90.7) (the ship is still anchored near HarborMoorPoint).
  - Step 16: ClientUiQuery logic (summarised output): textBoxes 0 (no TextBox), screenGuis Freecam, ShipHud, ShipwrightGui(off), CrewGui(off), VoyageCurtain(off), ProximityPrompts, buttonCount 32, 0 effectively visible buttons (aboard, not at the helm), 0 visible buttons under 44 px. Health 100/100 at every read from the start to the end.
  - Step 17: play stopped.
- No zone time-boxed or left incomplete.

ROUND BUDGET:
- Rounds used: about 40 action rounds (about 125 tool calls including stand-alone reads) vs about 40 budgeted | wall clock: about 13 min of 40 (Fight recorder armed at server time 1791496886.92, last read 1791497632 = about 12.5 min, plus about 1 min before the arm and after) | time-boxed: no
- Lost to deaths / stuck recovery / progress stalls: 0 / 0 / 0

DEATHS: 0 total
- Health read 100/100 at every Treasure-snippet read and in the final read; isAlive never false. No hazard was met (every isle approach used the jetty and stand points).

WHAT WORKED:
- The whole M4 loop on the Memory store in Harbor mode: board, sail to the isle, moor, U1/U2 unmoor-and-moor again, go ashore, pickup, board with a chest, stow (twice), sail home, anchor, bank, go ashore, buy, equip, unaffordable refusal, board from land.
- Cycle 18's CargoService edit did not touch Harbor: both stows were accepted on the first click with the chest carried about 55 studs of walk (jetty and deck) after the pickup, `cargo` 0 -> 1 -> 2, `value` 150 -> 200, `parts` 179 -> 181 -> 183 and `welds` 174 -> 175 -> 176; the bank credited exactly V and popped both chests (`parts=179 welds=174 shipChests=0`) and the recorder logged `Banked:200`. Doubloons changed only at the bank and the buy (0 at every read before the bank; 200; then 150).
- HudController: DoubloonLabel "🟡 0" -> "🟡 200" -> "🟡 150", CargoLabel "🧰 1/6 · 🟡 150" and "2/6 · 🟡 200" at the right times, StepCounter 1/6 -> 6/6 with the panel hidden after the bank, Shipwright beacon and toast on schedule (4.01 s), ActionButton texts correct at every prompt ("⚓ Board", "Take helm", "👣 Go ashore", "🧰 Pick up", "📦 Stow", "🟡 Bank", "🎨 Shipwright").
- The steal and splash layer stayed dormant: DevHooks Steal `dark` at both ends; census `steal=0 point=0 attrs=0 playerAttrs=0 carrier=false` at both ends; SplashButton, ShieldBadge and ChaseMarker all off at both ends; no `StealService:` or `StealView` console line. The Session profile carries the inert fields (`protectedVoyagesLeft 3`, `robberies 0`, `timesRobbed 0`, `handoff false`).
- Guide cues: "Button:AnchorButton" and "Button:LeaveHelmButton" at the moor/unmoor, "World:IsleLanding" while carrying ashore (twice), "World:HoldHatch" at BoardPoint (cycle 11 V fixes still in effect).
- Shipwright: tile layout (7 tiles, no overflow, tall enough), equip-only clicks change the stripe with no doubloon change, the unaffordable Seahorse is refused ("Find 250 more 🟡", not interactable, a forced click changes nothing), and the live HullStripePort recolours (2e6fb5 -> 7fd6b0 -> d9534f -> 7fd6b0).
- Render gate passed (23 per second).
- ABORT list: none triggered. parts always 179 + 2 x shipChests and welds = parts - 5 - shipChests (179/174, 181/175, 183/176); owner=server at every read; no chest without a tag or with two holders; doubloons changed only at the bank and the buy; the Bank hold worked only with moored=Harbor; no TextBox; health always at max; no script error; no error loop.

BUGS FOUND:
- The GuidePointer overlaps CargoLabel at the helm while the cue is Button:AnchorButton (issue #1; the same finding as cycle 17's #1, still open, rects unchanged).

Issues Found:
#1 [MEDIUM]: GuidePointer (R key plate and arrow) overlaps CargoLabel at the helm when the cue is Button:AnchorButton (repeat of cycle 17 #1; not caused by cycle 18)
Location: Players.<name>.PlayerGui.ShipHud.HelmPanel.AnchorButton.GuidePointer (TextLabel) against Players.<name>.PlayerGui.ShipHud.CargoLabel (Client); Walkthrough step 9, the round-3 overlap read.
Expected: the two rects do not intersect (step 9: a collision is a MEDIUM finding for the ui-designer's recorded fallback, "hide CargoLabel while AtHelm or AtCannon").
Actual: read at the helm with GuideCue "Button:AnchorButton", CargoLabel.Visible=true (two chests aboard, "2/6 · 🟡 200"), viewport 1651 x 1153: GuidePointer AbsolutePosition (1481, 187), AbsoluteSize 74 x 74; CargoLabel AbsolutePosition (1386, 166), AbsoluteSize 231 x 69; `intersect=true`. Cycle 17 read the same layout (pointer (1481, 193), 75 x 75; label (1387, 167), 231 x 69), so nothing has changed. I did not re-read at another screen size or with one chest.
Impact: cosmetic and a little confusing for a player: the key hint for the anchor lands on top of the cargo counter exactly when the guide asks the player to raise the anchor with a full hold. The anchor click still worked (mouse and keyboard paths unaffected).
Fix: ui-designer - apply the recorded fallback (hide CargoLabel while AtHelm or AtCannon), or move CargoLabel or the pointer so the rects never intersect at 1651 x 1153 and at phone sizes; then re-read with the same snippet.

Notes (not issues):
- ActionButton keeps its last Text while hidden (after boarding at the isle the hidden button still read "⚓ Board", Visible=false). This is the same behaviour as cycle 12's issue #1 (LOW); not re-filed.
- The step-1 snippet read `compass=Isle` before boarding (the ship is anchored in the berth, TreasureStep 1); the walkthrough's step-1 list does not mention a compass value, and T2's `compass=Isle` is "once aboard". It is not a failure, only a note on when the attribute is first set.
- Step 8b's chest respawn: after I took the Captain at (-359, 6, -739), a new Small chest appeared at (-401, 6, -781) while I was aboard (6 spawn chests before and after). This reads as the designed respawn.
- The MCP screen_capture drew the HUD only (🟡 150 wallet, "154° Speed 0" compass bar); the 3D viewport was white, the known display-state behaviour. No verdict rests on the picture.

Console: clean of game errors and warnings. Lines seen at the start and the end: `PlayerData: mode Memory (in-memory store, Studio only; nothing persists)` and three `[HF-M5]` lines (Boot mode=Harbor reason=StudioDefault live=true harbor=-; Join u=45671162 load=Loaded wait=0.0 route=Stay/StudioOff; Hint u=45671162 ids=0 listed=0). Also two Studio Assistant tooling lines near the end (`[Roblox][sabuiltin_Assistant... TestAutomationUtils] VirtualInput::SendMousePosition: position (279.4, 120.5) hits CoreGUI` and the same for (428.4, 153.8), each with a 2-line stack), which come from the MCP mouse tool moving over Studio's own top-bar area during a button move, not from the game. No `StealService:` or `StealView` line. No ChartBeacon "Infinite yield" warning. GameStateBridge recentErrors 0 at the end.
Screenshots: 1 taken (MCP screen_capture, end of session), 0 timed out.
WAITING ON AIDEN:
- None
AgentHelpers still installed: yes (ServerStorage.AgentHelpers has GameStateBridge and AgentControl; the Game Master removes them before staging). ServerStorage attribute DevSeedJson is untouched (still `{"tutorialComplete":true,"fightComplete":true}`; read back in Edit after the stop); the Game Master clears it.

PLAY SESSION STOPPED: yes (start_stop_play is_start false; get_studio_state reads Edit, Available DataModels: Edit)
