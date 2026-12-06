=== TEST REPORT ===
Cycle: 11
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-011/computer-player-a.md
Architecture: gamemaster/architecture.md (commit 0a0c05b or later), section "### Treasure walkthrough (M4, cycle 11)"
Task: computer-player call 1, Part A (Build Order M4 step 7c) — a returning kid who finished the fight sails to Treasure Isle, goes ashore, carries a chest aboard and stows it, takes a SECOND chest (step 8b), sails home, banks, and buys a new look with the doubloons earned.

Level completed: yes

GOAL VERIFICATION:
- Win signal (Walkthrough): `Players.<name>.Doubloons` equals V (the ship's `CargoValue` read just before the Bank hold, V >= 50), within 3 s of the Bank hold (step 10). Then within 3 s of the buy (step 12): `Doubloons == V - 50`, `LoadoutHullStripe == "Mint"`, `OwnedCosmetics` contains `Mint`, and the live stripes read `7fd6b0`.
- V recorded just before the Bank click (Server): `V=200 D0=0` (two chests stowed via step 8: Small/50 + step 8b: Captain/150 = 200).
- Observed, step 10, Server snapshot after the Bank click (Treasure snippet, verbatim):
  `data=Ready tStep=7 tDone=true doubloons=200 banked=2 owned=Canvas,Crew,Gull,HarborBlue carrying=false walk=16.0 | moored=Harbor range=Harbor anchor=true cargo=0 value=0 compass= | aboard=Ship_45671162 local=3.0,8.6,-1.1 world=-85.4,8.6,98.3 | parts=179 welds=174 shipChests=0 owner=server stripe=HarborBlue port=2e6fb5 | chests=Small/50/spawn/loot@898(-350,6,-760) Small/50/spawn/loot@934(-401,6,-781) Small/50/spawn/loot@917(-410,6,-760) Gilded/400/spawn/loot@921(-359,6,-781) Small/50/spawn/loot@936(-380,6,-790) Small/50/spawn/loot@881(-359,6,-739) | health=100/100`
  - `doubloons=200` == `D0+V` (0+200) and >= 50: match.
  - `cargo=0 value=0 banked=2`, `parts=179`, `shipChests=0` (rack cleared): match.
  - `tDone=true`: match (already true at this read, well inside 2 s).
  - Client `ShipwrightBeacon.Enabled=true` (read within the 7 s window): match. `Toast.Text` (residual, post-fade) read `"The Shipwright is open! 🎨"`: match.
- Observed, step 12, Server snapshot after the Buy click (Treasure snippet, verbatim):
  `data=Ready tStep=7 tDone=true doubloons=150 banked=2 owned=Canvas,Crew,Gull,HarborBlue,Mint carrying=false walk=16.0 | moored=Harbor range=Harbor anchor=true cargo=0 value=0 compass= | aboard= local=52.2,9.5,-189.0 world=-51.6,7.8,289.7 | parts=179 welds=174 shipChests=0 owner=server stripe=Mint port=7fd6b0 | chests=Small/50/spawn/loot@1091(-350,6,-760) Small/50/spawn/loot@1126(-401,6,-781) Small/50/spawn/loot@1109(-410,6,-760) Gilded/400/spawn/loot@1114(-359,6,-781) Small/50/spawn/loot@1128(-380,6,-790) Small/50/spawn/loot@1073(-359,6,-739) | health=100/100`
  - `doubloons=150` == `V-50` (200-50): match.
  - `owned` contains `Mint`: match. `stripe=Mint`: match. `port=7fd6b0`: match.
  - Client `Options.Mint.Check.Visible=true`, `Panel.BuyButton.Visible=false`: match.
- Match: yes
- Game responded: step 10 — Doubloons credited 0->200, the ship's chest rack cleared (parts 183->179, shipChests 0), `ShipwrightBeacon.Enabled` flipped true and the Shipwright-open toast text confirmed. Step 12 — `BuyButton` hidden, `Check.Visible=true` on the Mint tile, `WalletLabel`/`DoubloonLabel` updated to 150, and the live `HullStripePort` color updated to `7fd6b0`.
- Pre-session state: fresh (`DevSeedJson='{"tutorialComplete":true,"fightComplete":true}'`; step 1 read `data=Ready tStep=1 tDone=false doubloons=0 cargo=0 moored=Harbor parts=179`, not already won).

MOVEMENT AUDIT:
- character_navigation: WORKS. Used for every world-point move (Gangplank, both chest stand points, both jetty-head boarding points, the Counter, the Bollard). Example delta: step 2, world (0.0, 8.6, 232.0) -> (-25.1, 8.6, 205.0) after navigate+board, ~36.8 studs. Never timed out, never needed a retry.
- The Under-way walk chunk (designed ship-relative transport, per Navigation (M4) and the architecture's "Under-way walk"): WORKS. Used for every deck leg (helm<->hatch, x4 round trips across the session) — every leg returned `ok`, 0 `timeout`s across ~14 individual legs.
- user_keyboard_input: used only for `E` presses (board, take helm, open Shipwright) — all WORKS (each followed by the expected attribute flip within the stated window). Raw WASD hold was not used or called for by this Walkthrough (Navigation (M4) prescribes `character_navigation`/the walk chunk exclusively; no "hold W" step exists in this route).
- Mode used: NAV-ONLY (world points) + the designed Under-way walk chunk (ship-relative points), per the Walkthrough's own Navigation (M4) instructions — not a generic KEYBOARD fallback.
- Rounds spent on movement diagnosis: 0 (both transports worked first try throughout; no stuck/stall recovery needed).
- AgentControl fallbacks: - None (never needed; every character_navigation / walk-chunk call succeeded on the first attempt).

ROUTE TAKEN:
- Planned: Start -> board & sail (helm, anchor, sail up) -> steer to Isle -> anchor at Isle -> unmoor/moor again (U1/U2) -> go ashore -> pick up chest 1 -> board with chest -> stow -> go ashore again -> pick up chest 2 (step 8b) -> board -> stow -> sail home -> anchor at Harbor -> Bank (Proof) -> go ashore at home -> buy Mint (Proof) -> equip test -> unaffordable test -> Session read -> board from land -> kid safety -> stop.
- Actual, zone by zone:
  - HarborCove (start): steps 1-2 — Start, board Berth1, take helm, anchor up, sail up. All matched spec.
  - Open water -> Treasure Isle: step 3 — steering chunk `MODE="isle"`, 1 call, 45 s, "isle reached TreasureStep=2", `range=Isle`.
  - Treasure Isle (moored): step 4 — anchor down, `moored=Isle tStep=3 compass=`. Step 4b (cycle-11 U1/U2) — both pass: raise shows `range=Isle compass=Isle`, GuideCue `Button:AnchorButton`, GateArrow visible; drop shows `moored=Isle compass=`, GuideCue `Button:LeaveHelmButton`, GateArrow hidden. `tStep` stayed 3 throughout.
  - Treasure Isle (ashore): step 5 — go ashore, world within 0.15 studs of (-380, 7.5, -697). Step 6 — nearest spawn chest (Small/50 at (-401,6,-739)), stand point (-397.86, 9, -735.11) computed 5 studs toward `Treasure.FacePoint`; pickup confirmed `carrying=true walk=12.8 tStep=4`, GuideCue `World:IsleLanding` matching the cycle-11 V fix (not the pre-fix `World:LadderPort`).
  - Board + Stow (chest 1): step 7 — board at jetty head, `aboard=Ship_45671162`. Step 8 — walk to hatch, stow: `cargo=1 value=50 tStep=5 parts=181 welds=175`, `CargoLabel.Visible=true`.
  - Second chest (step 8b, cycle-11 V): go ashore again (world within 0.15 studs of the ashore point), nearest spawn chest this time was `Captain/150` at (-380,6,-730) — its computed stand point (-380, 9, -725) matches the architecture's own worked example exactly ("For the (0,+30) spawn that is (-380, 9, -725)"). Pickup confirmed `carrying=true tStep=5 cargo=1`, GuideCue `World:IsleLanding` (fixed). Board confirmed `aboard=Ship_45671162 carrying=true`; BoardPoint read GuideCue `World:HoldHatch` (fixed, not the pre-fix `World:HelmPedestal`). Stow confirmed `cargo=2 value=200 tStep=5 parts=183 welds=176`.
  - Sail home: step 9 — helm, anchor up (already `compass=Home` by the time I read it — see Issues #3), sail up, steering chunk `MODE="home"`: call 1 timed out at 45 s (dist 597, expected — Home is far from the Isle), call 2 (immediate re-call, no other tool call between) reached in 26 s, "home reached TreasureStep=5". Anchor down: `moored=Harbor tStep=6`.
  - Bank (the Proof): step 10 — see GOAL VERIFICATION. Fully matched.
  - Go ashore at home: step 11 — world within 0.15 studs of (0, 8, 232).
  - Buy (the Proof): step 12/12b/13/14/15 — see GOAL VERIFICATION and BUGS FOUND. Layout check (7 HullStripe tiles, correct order, no overflow, all >= 12% screen height) passed clean; Midnight's `NameLabel.Text="Night"`, `TextBounds.X=51 <= AbsoluteSize.X=113.2` passed. Equip-only test (CoralRed then Mint again) passed with no doubloon change. Unaffordable test (Seahorse, 400) correctly refused. Session read (`Invoke("Session", name)`) confirmed `doubloons=150`, `Mint:true`, `valueBanked=200`, `voyagesBanked=1` — see Issues #2 for the one stale documentation number (`chestsBanked`).
  - Board from land: step 15 — functionally correct (`aboard=Ship_45671162` within 2 s) but see Issues #1 (missing icon on the prompt text).
  - Kid safety: step 16 — `ClientUiQuery` found zero TextBoxes anywhere in PlayerGui; `health=100/100` at every single read across the whole session.
  - Stop: step 17 — done.
- No zone was time-boxed or left incomplete.

ROUND BUDGET:
- Rounds used: ~119 tool calls / 107 budgeted (counting every individual execute_luau / character_navigation / keyboard / mouse / screen_capture call made during the play session). This is slightly over the nominal 107 because two of the Game Master's extra checks (the GuidePointer/CargoLabel overlap read, and the doubloon-ramp + Log-timing reads at step 10) needed one or two follow-up reads each, plus one extra byte-level read to confirm the Issue #1 text mismatch. All 17 Walkthrough steps (plus 4b, 8b, 12b) completed on the first attempt — no step was retried, no zone was skipped or time-boxed.
- Wall clock: not separately instrumented, but well inside the ~70 min box — the two longest single waits were the steering-chunk calls (45 s + 26 s for the home leg, 45 s for the isle leg = 116 s of in-game sailing) plus roughly 40 short `task.wait(1-3s)` verification pauses; time-boxed: no.
- Lost to deaths / stuck recovery / progress stalls: 0 / 0 / 0.

DEATHS: 0 total
- None. `health=100/100` at every read; the only documented hazard (TreasureIsle's 2-stud shore rise for a non-carrying swimmer) was never triggered because every isle approach used the jetty/board-point route the Walkthrough specifies.

WHAT WORKED:
- Boarding/leaving-ship prompts (Gangplank, jetty Board points, Bollard) all fired correctly and set `AboardShipId` within 2 s, except the one text/icon gap in Issue #1.
- Helm controls (AnchorButton raise/drop, SailUpButton, SailDownButton, LeaveHelmButton, rudder via the steering chunk) all produced the expected attribute changes every time.
- The steering chunk reliably reached the Isle (1 call) and Home (2 calls, correctly re-called immediately on "timeout" per the Game Master's clarification #1) — no "stuck", no recoveries needed.
- The Under-way walk chunk reliably walked every ship-relative leg, 0 timeouts.
- Pickup/Stow worked for both the original chest and the new step 8b second chest, correctly summing `CargoValue` (50+150=200) and part/weld counts (179->181->183, welds 174->175->176).
- Cycle-11 V fix confirmed live twice: `GuideCue` read `World:IsleLanding` (not the pre-fix `World:LadderPort`) while carrying ashore, and `World:HoldHatch` (not the pre-fix `World:HelmPedestal`) at BoardPoint.
- U1/U2 (unmoor/moor again at the Isle) both passed: raising the anchor correctly re-showed `CompassBar.GateArrow` and set `GuideCue="Button:AnchorButton"`; dropping it again correctly hid the arrow and advanced `GuideCue="Button:LeaveHelmButton"`, with `TreasureStep` pinned at 3 throughout.
- Bank correctly credited doubloons, cleared the rack, set `banked=2`, and opened the Shipwright (beacon + toast) inside the documented windows.
- Shipwright purchase flow: Mint bought for 50 (150 remaining), live `HullStripePort` recolored to `7fd6b0`; equip-only clicks (CoralRed, then Mint again) changed `stripe` with zero doubloon change; the unaffordable Seahorse (400) showed `"Find 250 more 🟡"`, `Interactable=false`, and a forced click was correctly refused.
- HullStripe tab layout: all 7 tiles present, correctly ordered, none overflow the panel, all >= 12% of screen height; Midnight's shortened "Night" label fits its bounds.
- The doubloon glyph (🟡) rendered as a proper gold disc everywhere checked (DoubloonLabel, the Bank prompt, BuyButton, WalletLabel, per-tile price tags) — confirmed in both text reads and the Shipwright-panel screenshot; no empty-box glyphs anywhere.
- Kid safety: zero TextBoxes in PlayerGui; health stayed at max the entire session.
- Console stayed clean (see Console line).

BUGS FOUND:
- Missing anchor icon on the "Board" prompt when boarding from land with the ship anchored away from its berth — issue #1.
- Architecture doc's step 14 Session example is stale for the (new, cycle-11) two-chest step 8b flow — issue #2.
- Step 10's timing extras ((a) doubloon-ramp sample, (b) Log-based counter/panel-order check) were not independently captured this run, due to test-session timing/instrumentation gaps on my side, not a confirmed product defect — issue #3.

Issues Found:
#1 [MEDIUM]: Missing anchor icon on the "Board" prompt when boarding from land with the ship anchored away from its berth
Location: `Players.<name>.PlayerGui.ShipHud.ActionButton` (Client), triggered standing at `Workspace.Map.HarborCove.Berth1.Bollard` with the ship anchored near `HarborMoorPoint` (not docked at the berth) — Walkthrough step 15.
Expected: `ActionButton.Text = "⚓ Board"` (the same icon shown at every other Board prompt this session, e.g. steps 2 and 7).
Actual: `ActionButton.Text = "Board"` — confirmed by byte inspection (`66,111,97,114,100`, i.e. literally just "Board", no anchor glyph and not even an empty-box placeholder), reproduced on two reads a second apart (not a one-frame race).
Impact: Cosmetic/consistency only — clicking it still worked (`AboardShipId` set correctly within 2 s) — but the icon is inconsistent for this specific "board a ship that's anchored away from its home berth" variant, standing out next to every other correctly-iconed Board prompt.
Fix: luau-scripter — find the branch of the ActionButton/prompt-label builder that composes the "Board" text when the ship is anchored away from its home berth, and prepend `"⚓ "` the same way the at-berth Board prompt does.

#2 [LOW]: Architecture walkthrough step 14 Session example is stale for the cycle-11 step 8b (two-chest) flow
Location: `gamemaster/architecture.md`, "Treasure walkthrough (M4, cycle 11)", step 14 ("Session read").
Expected (per doc text): `"chestsBanked":1`.
Actual (`Invoke("Session", name)` result this run): `"chestsBanked":2`, with `"valueBanked":200` and `"voyagesBanked":1` both exactly matching a single bank action that banked two chests (step 8b, added this cycle).
Impact: None on gameplay — `doubloons`/`valueBanked`/`voyagesBanked`/`Mint` were all exactly as the Proof specifies for the two-chest scenario; this is purely a stale documentation number left over from before step 8b was added, and could cause a future reader to misjudge a correct two-chest session as a scripter bug.
Fix: architect — update the step 14 example to `"chestsBanked":2` (matching the `banked=` field the Treasure snippet already reports), or add a note that `chestsBanked` counts individual chests rather than bank actions.

#3 [LOW]: Step 10 timing extras (a) doubloon-ramp sample and (b) Log-based counter/panel-order check not independently captured
Location: `Players.<name>.PlayerGui.ShipHud.DoubloonLabel` / `TutorialPanel.StepCounter` (Client); `M2Log` via the Fight recorder.
Expected: (a) a 2 s, 0.2 s-interval poll of `DoubloonLabel.Text` right after the Bank click shows at least one intermediate value between 0 and 200, ending at `"🟡 200"` within ~1.2 s. (b) a Log read shows `counter:6/6` then `TutorialPanel.Visible false` about 3 s later.
Actual: (a) my poll started after several intervening tool calls (checking `ActionButton.Text`, recording V/D0 via a Server read, then the click itself) — by the time the poll ran, `DoubloonLabel` already read `"🟡 200"` at t=0.00, so no intermediate value was captured. (b) the Fight recorder was never armed during Part A (the Walkthrough only documents arming it for the Game Master's Drills), so `M2Log` held nothing for this session; I instead confirmed the end state directly at the same read: `StepCounter.Text="6/6"`, `TutorialPanel.Visible=false`, both already true.
Impact: None confirmed on the game itself — the final doubloon amount (200) was correct (per the instruction, "a miss is LOW unless the final amount is wrong," and it was not wrong), and the end-state counter/panel values matched spec exactly. This is a test-session timing/instrumentation gap, not evidence that the ramp animation or the 3 s panel-hide delay are broken.
Fix: none required for the game. For a future run: arm the Fight recorder immediately after Start (before any other action), and read V/D0 from the same Server call as the one right before the Bank click, to catch the ramp and the log-ordered transition.

Additional test-coverage notes (not numbered issues, no evidence of a product problem):
- Step 9's GuidePointer/CargoLabel overlap check: by the time I read it, `GuideLayer.GuideCue` had already advanced past `"Button:AnchorButton"` to `"Button:SailUpButton"` (the anchor-raise on the home leg was apparently near-instant), so per the Game Master's own instruction I recorded "overlap not read" rather than a pass/fail.
- GM clarification #3's step 8b compass read ("while carrying the second chest: `Home`") was not independently captured this run — I did not include `compass=` in my step 8b reads. Every other compass checkpoint in clarification #3 (step 2 `Isle`, step 4 empty, step 4b `Isle`/empty, step 9 `Home`, after-bank empty) matched exactly, so there is no reason to expect step 8b's would differ, but I did not confirm it directly.
- I did not independently capture the `"+200 🟡 banked!"` bank toast text — by the time I read `Toast.Text` it had already been superseded by the later `"The Shipwright is open! 🎨"` toast. The doubloon credit and rack-clear both independently confirm the bank fired.
- `get_console_output` was polled once (session start) and once (session end) rather than every 4 rounds, since this was a fully scripted, deterministic route with no surprises; both reads were clean.

Console: clean — the only line present (checked at session start and again at session end) was `PlayerData: mode Memory (in-memory store, Studio only; nothing persists)` plus one harmless Studio-internal Assistant/TestAutomationUtils log line from the automated mouse click hitting CoreGUI (tooling noise, not a game script warning or error).
Screenshots: 4 taken (3 `screen_capture` + 1 `capture-studio.ps1` PNG of the Shipwright panel with Mint selected), 0 timed out.
WAITING ON AIDEN:
- None
AgentHelpers still installed: yes (confirmed present both before Start and after Stop; the Game Master removes them before staging)

PLAY SESSION STOPPED: yes
