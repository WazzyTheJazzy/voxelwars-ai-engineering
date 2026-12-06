=== CYCLE 5 ROUND 2 PATCHES ===
### P1 — F7: the off-ship prelude cues a Board prompt only while the ship is moored
<<<<<<< FIND
- a Board or Climb prompt is in reach → ActionButton;
=======
- a Climb prompt is in reach, or a Board prompt while your ship is moored → ActionButton (fix round F7: BoardingService refuses Board when HullRoot is more than Boarding.MooredMaxDistance from its berth pivot, so an unmoored ship's Board prompt falls through to the lines below);
>>>>>>> REPLACE
### P2 — Cycle 5 per-step table, row 1: Gangplank then ActionButton; BoardPoint only when no prompt shows
<<<<<<< FIND
| 1 Board | ▼ Gangplank → on the plank, ▼ BoardPoint → with the Board prompt in reach, "Board" ActionButton |
=======
| 1 Board | ▼ Gangplank → on the plank the Board prompt is in reach (the bollard is about 8.7 studs away), so "Board" ActionButton; ▼ BoardPoint shows only while no Board prompt is shown |
>>>>>>> REPLACE
### P3 — Cycle 5 per-step table, row 4: the pin cue (F1)
<<<<<<< FIND
| 4 Gate1 | ▼ over the lane exit, then over Gate1 between the amber lamps; a rudder button when the coach or the pin rule fires |
=======
| 4 Gate1 | ▼ over the lane exit, then over Gate1 between the amber lamps; a rudder button when the coach fires; while pinned, the one turn-away button chosen when the pin began, or nothing once the rudder is hard over that way (never centre) |
>>>>>>> REPLACE
### P4 — Cycle 5 per-step table, row 8: Wait while the anchor rises
<<<<<<< FIND
| 8 Finish | the step-4 chain from the helm: AnchorButton, then SailUpButton only at notch 0, then gate after gate |
=======
| 8 Finish | the step-4 chain from the helm: AnchorButton, then SailUpButton only at notch 0 (with the sail already set, nothing for about Anchor.RaiseSeconds while the anchor rises), then gate after gate |
>>>>>>> REPLACE
### P5 — Steering coach: exclusive boundaries vs the chunk, and the latched pin rule (F1)
<<<<<<< FIND
  - centre when the gate is within 5° and the rudder is over.
- It never asks you to undo a turn that is already pointing the right way.
- A hint holds for 0.8 s.
- A pinned bow gets the steering chunk's turn-away rule.
=======
  - centre when the gate is within 5° and the rudder is over.
- Both levels are exclusive: it turns past 20° (|rel| > 20) and centres inside 5° (|rel| < 5). The steering chunk centres at |rel| ≤ 5. The two differ only at exactly 5°, where the chunk has already centred the rudder and the coach shows nothing, so the difference is harmless.
- It never asks you to undo a turn that is already pointing the right way.
- A hint holds for 0.8 s.
- A pinned bow gets the steering chunk's turn-away rule, decided once when the pin starts. The cue is the turn-away button, or nothing once the rudder is hard over that way, until Speed reaches 6. It never shows centre or the other turn during a pin (fix round F1).
>>>>>>> REPLACE
### P6 — Changelog: Cycle 5 fix round
<<<<<<< FIND
- the world (156 parts) and the Sloop (158);
- ShipVisuals, DeckFollow and UIAnimations.
=======
- the world (156 parts) and the Sloop (158);
- ShipVisuals, DeckFollow and UIAnimations.

**Cycle 5 fix round** (review round 1 plus the spec and runtime lenses; 0 parts, 0 remotes, no server script). The rules are in Scripts Detail, Config, the UI Brief and the walkthrough.
- F1 (MEDIUM) Pin recovery holds.
  - The pin direction is decided once when a pin starts (GuideView `_pinDirection`, like the chunk's `recoverNotch`). It is cleared when the pin clears or the ship changes.
  - While pinned, resolve shows that turn-away button, or Wait once the rudder is hard over that way. It never shows centre or a counter-turn.
  - The check chunk gains the reviewer's two cases.
- F2 (MEDIUM) The guide never blocks the HUD.
  - HudController loads and starts GuideView with `task.defer(startGuide)` after all its wiring.
  - GuideView finds GuideRules and ShipMath without an unbounded wait. `start` warns once and returns when either is missing.
- F3 (LOW) The finder bob follows `GuiService.ReducedMotionEnabled` live (the reviewer's `applyFinderBob`). HudController stays MarkerArrow's only writer.
- F4 (LOW) The edge track moves to y 0.33..0.55 (was 0.30..0.60).
  - The whole arrow (half its 0.09 height, plus the 0.012 nudge) stays in 0.273..0.607.
  - That is clear of the Toast (≤ 0.25) and of the button band and thumbstick line (≥ 0.62). The chat notch is unchanged.
- F5 (LOW) `StarterGui.ScreenOrientation` = LandscapeSensor. The HUD is landscape-only, and Sensor let phones turn to portrait and clip the side docks.
- F6 (LOW) KeyCap and GuideKey follow a PreferredInput change while the same Button cue shows.
- F7 (LOW) Off the ship, a Board prompt cues ActionButton only while the ship is moored. A Climb prompt does at any time.
- F8 (LOW) sawWater latches only after InWater has held for `Guide.OverboardLatchSeconds` (0.5 s, two TutorialService ticks). Balance.Guide now has 44 keys.
- As built (scripter issue #3):
  - GuideWorldPoint and GuideShipLocal come from the snapshot tick at AttributeHz;
  - HudController finds GuideView with FindFirstChild;
  - `onActiveChanged` fires only when the active state flips;
  - `validate()` also checks GuideGlyphs sides and glyphs;
  - the edge nudge slides out of the chat notch;
  - every guide GuiObject is Interactable false;
  - MarkerArrow is stored at rest, (1,0.8)/(0,0.2).
- Walkthrough.
  - Each Guide read is judged by its GuideStep.
  - The plank (Gangplank → ActionButton), pin, "gate reached", raise-Wait and short-swim rows are corrected.
  - A RenderStepped check comes first, and the render-dependent checks are marked (R).
>>>>>>> REPLACE
### P7 — HudController: load and start GuideView deferred, after all wiring (F2, as-built b)
<<<<<<< FIND
  - Load: `local ok, GuideView = pcall(require, hud:WaitForChild("GuideView"))`. On failure, warn once and run the HUD without a guide.
  - After wiring, call `GuideView.start({ hud, getOwnShip, getActionPromptName, getRaisingUntil, onActiveChanged })`.
=======
  - **Load and start after all wiring (fix round F2).** The script's last statement is `task.defer(startGuide)`. It runs after every existing wiring line (helm buttons, ReturnButton, ActionButton, `Ui_Notify`, player attributes, prompts, tags, Heartbeat), the initial refreshes and `startFinderBob()`. A missing, throwing or yielding guide can never stop the HUD being wired.
  - `startGuide` finds the module with `hud:FindFirstChild("GuideView")`. This is as built: the ScreenGui is cloned whole, so there is nothing to wait for. It requires the module in pcall. If the module is missing, is not a ModuleScript, throws, or returns something other than a table, warn once and run the HUD without a guide.
  - It then calls `GuideView.start({ hud, getOwnShip, getActionPromptName, getRaisingUntil, onActiveChanged })` in pcall; a throw warns once and drops the guide. Until the guide has started, the refresh calls below are no-ops.
>>>>>>> REPLACE
### P8 — HudController finder bob follows reduced motion live (F3, reviewer #2)
<<<<<<< FIND
- **Finder bob (bug #6).**
  - At start, set MarkerArrow Size to (1, 1 − Ui.MarkerBobScale) and Position to (0,0,Ui.MarkerBobScale,0).
  - Unless `GuiService.ReducedMotionEnabled` (read in pcall), run one looping TweenService tween of Position to (0,0,0,0): Ui.MarkerBobSeconds, Sine, InOut, RepeatCount −1, Reverses true.
  - The bob stays inside the billboard, so it reads at any distance, and it runs whether or not Guide.Enabled is set.
  - HudController stays the only writer of OwnShipMarker, MarkerArrow and every ShipHud button property.
=======
- **Finder bob (bug #6; live reduced motion, fix round F3).**
  - At start, set MarkerArrow Size to (1, 1 − Ui.MarkerBobScale) and Position to (0,0,Ui.MarkerBobScale,0), then call `applyFinderBob()`.
  - `applyFinderBob()` reads `GuiService.ReducedMotionEnabled` in pcall.
    - On: cancel the running tween if there is one, and rest MarkerArrow at Position (0,0,Ui.MarkerBobScale,0).
    - Off: unless a tween is already running, start one looping TweenService tween of Position to (0,0,0,0): Ui.MarkerBobSeconds, Sine, InOut, RepeatCount −1, Reverses true.
  - `startFinderBob` connects `GuiService:GetPropertyChangedSignal("ReducedMotionEnabled")` to `applyFinderBob` (inside pcall), so a mid-session change starts or stops the bob. This is the reviewer's replacement block (cycle-5 review #2).
  - The bob stays inside the billboard, so it reads at any distance, and it runs whether or not Guide.Enabled is set.
  - HudController stays the only writer of OwnShipMarker, MarkerArrow and every ShipHud button property.
>>>>>>> REPLACE
### P9 — GuideRules.validate as built (d) plus the 44th key (F8)
<<<<<<< FIND
  - each missing Balance.Guide key.
=======
  - each missing Balance.Guide key (`REQUIRED_GUIDE_KEYS`: all 44 Guide rows of Config, `OverboardLatchSeconds` included);
  - each GuideButtons Side, and the Marker and Edge glyphs, missing from GuideGlyphs (as built).
>>>>>>> REPLACE
### P10 — GuideRules resolve step 2: BoardPrompt only while moored (F7)
<<<<<<< FIND
     - actionPrompt BoardPrompt or ClimbPrompt → ActionButton;
=======
     - actionPrompt ClimbPrompt → ActionButton, at any time;
     - actionPrompt BoardPrompt and moored → ActionButton. A BoardPrompt shown while the ship is not moored falls through to the lines below, because BoardingService refuses Board when HullRoot is more than Boarding.MooredMaxDistance from its berth pivot (fix round F7);
>>>>>>> REPLACE
### P11 — GuideRules resolve step 3: pinned shows the turn-away cue or Wait, nothing later (F1 block A)
<<<<<<< FIND
       - pinned with a pinTurn → that rudder button;
=======
       - pinned → the pinTurn button, or Wait when pinTurn is nil (the rudder is already hard over the latched way). While pinned, nothing later in this list shows: no RudderCenter, no counter-turn hint, no LeaveHelm. This is fix round F1, reviewer block A; the steering chunk holds its recovery the same way;
>>>>>>> REPLACE
### P12 — rudderCoach boundaries vs the chunk
<<<<<<< FIND
  - |rel| < SteerCenterDeg and notch ≠ 0 → RudderCenter;
  - otherwise nil.
=======
  - |rel| < SteerCenterDeg and notch ≠ 0 → RudderCenter;
  - otherwise nil.
  - Both levels are exclusive: it turns only at |rel| > SteerTurnDeg and centres only at |rel| < SteerCenterDeg. The steering chunk and the walkthrough rule centre at |rel| ≤ 5. The two differ only at exactly 5°, where the chunk has already centred the rudder and the coach shows nothing, so the difference is harmless.
>>>>>>> REPLACE
### P13 — GuideView load never yields without limit (F2)
<<<<<<< FIND
  - Only HudController requires it: `start(deps)` once, then `refresh()` on demand.
=======
  - Only HudController requires it: `start(deps)` once, then `refresh()` on demand.
- **Load (fix round F2).** The top level never waits without limit, so the guide can never hold up the HUD:
  - Balance, Content and VoxelParts are HudController's own requires, so they are already loaded when the deferred start requires GuideView.
  - GuideRules and ShipMath, which only the guide needs, are found under `ReplicatedStorage.Shared` with FindFirstChild (or WaitForChild with a short, named timeout) and required only when found.
  - If either is missing, `start` warns once and returns, and `refresh()` stays a no-op. A throw at require is caught by HudController's pcall.
>>>>>>> REPLACE
### P14 — sawWater latch (F8)
<<<<<<< FIND
  - **sawWater**: set when InWater is true during the Overboard flow; cleared on every TutorialStep change.
=======
  - **sawWater** (fix round F8): during the Overboard flow it latches once InWater has read true without a break for Guide.OverboardLatchSeconds. The since-time resets whenever InWater reads false, and the latch clears on every TutorialStep change. A shorter dip, which TutorialService's 4 Hz check may never sample, leaves the jump cue up rather than a Wait the server would never end.
>>>>>>> REPLACE
### P15 — pinned / pin direction / pinTurn as the reviewer's blocks B-E (F1)
<<<<<<< FIND
  - **pinned**: sailing with Speed < Guide.PinSpeed for Guide.PinSeconds; cleared at Speed ≥ Guide.PinClearSpeed.
  - **pinTurn**: away from the nearest Buoy within Guide.PinBuoyStuds (RudderRight when its HullRoot-local X < 0, else RudderLeft). With no buoy that close, use the sign of NextGateRelDeg. nil when the rudder is already at ±Ship.RudderNotchMax that way.
=======
  - **pinned**: sailing with Speed < Guide.PinSpeed for Guide.PinSeconds; cleared at Speed ≥ Guide.PinClearSpeed or when not sailing. Between PinSpeed and PinClearSpeed a pin holds and none starts.
  - **pin direction** (`_pinDirection`, `pinDirectionFor`; fix round F1, reviewer blocks B-E): decided once, on the first tick of a pin, like the chunk's `recoverNotch`.
    - Turn away from the nearest Buoy within Guide.PinBuoyStuds: RudderRight when its HullRoot-local X < 0, else RudderLeft.
    - With no buoy that close, use the sign of NextGateRelDeg: RudderLeft when < 0, else RudderRight.
    - Cleared when the pin clears, and in clearShip.
  - **pinTurn** (`pinTurnFor(direction, rudderNotch)`): the latched direction while pinned, or nil when the rudder is already at ±Ship.RudderNotchMax that way (resolve then shows Wait).
>>>>>>> REPLACE
### P16 — onActiveChanged fires on flips only (as-built c)
<<<<<<< FIND
  - Call `onActiveChanged(kind == "World" or kind == "Button")`.
=======
  - Call `onActiveChanged(active)` only when active (kind World or Button) flips. This is as built; refreshMarker is idempotent.
>>>>>>> REPLACE
### P17 — KeyCap/GuideKey follow an input change (F6)
<<<<<<< FIND
    - KeyCap shows `HelmCommands[Command].Key` only when all three hold: Guide.ShowKeyCaps, the row has a Command, and `UserInputService.PreferredInput` is KeyboardAndMouse (read in pcall; fallback GetLastInputType). Write the GuideKey attribute.
=======
    - KeyCap shows `HelmCommands[Command].Key` only when all three hold: Guide.ShowKeyCaps, the row has a Command, and `UserInputService.PreferredInput` is KeyboardAndMouse (read in pcall; fallback GetLastInputType). Write the GuideKey attribute: the key, or "" when no KeyCap shows.
    - **Input change** (fix round F6): on `UserInputService:GetPropertyChangedSignal("PreferredInput")`, re-evaluate KeyCap and GuideKey for the Button cue that is showing, without a cue change. Connect the signal in pcall; if that fails, use `UserInputService.LastInputTypeChanged`.
>>>>>>> REPLACE
### P18 — the edge nudge slides out of the chat notch (as-built e)
<<<<<<< FIND
      - It is pushed outward by Guide.EdgeNudgeScale × b.
=======
      - It is pushed outward by Guide.EdgeNudgeScale × b. As built, a nudged point that would enter the chat notch slides onto the notch boundary instead, so every Edge position stays on or outside the notch.
>>>>>>> REPLACE
### P19 — debug points come from the snapshot tick (as-built a)
<<<<<<< FIND
  - GuideWorldPoint, and GuideShipLocal (HullRoot-local; ship targets and the jump point only, removed otherwise), both at Guide.AttributeHz.
=======
  - GuideWorldPoint, and GuideShipLocal (HullRoot-local; ship targets and the jump point only, removed otherwise). As built, both are written from the snapshot tick at Guide.AttributeHz, so they read the same whether or not the client draws frames.
  - GuideMode and all drawing stay in the render step: on a client that draws no frames, a World cue's GuideMode stays Hidden.
>>>>>>> REPLACE
### P20 — Config: new Guide.OverboardLatchSeconds row; pin direction latched
<<<<<<< FIND
| Guide.StalledSeconds [M1] | number | 3 | GuideView | Speed under Tutorial.WalkMinSpeed this long while standing in the Walk flow: back to the helm (the walk no longer counts) |
| Guide.PinSpeed / PinSeconds / PinClearSpeed / PinBuoyStuds [M1] | number | 1.5 / 2 / 6 / 40 | GuideView | the steering chunk's pin rule (PIN_SPEED, PIN_SECONDS, BUOY_NEAR) plus clear hysteresis |
=======
| Guide.StalledSeconds [M1] | number | 3 | GuideView | Speed under Tutorial.WalkMinSpeed this long while standing in the Walk flow: back to the helm (the walk no longer counts) |
| Guide.OverboardLatchSeconds [M1] | number | 0.5 | GuideView, GuideRules (validate) | sawWater latches only after InWater has held this long (two of TutorialService's 4 Hz ticks), so a dip the server never samples cannot leave the guide on Wait (fix round F8) |
| Guide.PinSpeed / PinSeconds / PinClearSpeed / PinBuoyStuds [M1] | number | 1.5 / 2 / 6 / 40 | GuideView | the steering chunk's pin rule (PIN_SPEED, PIN_SECONDS, BUOY_NEAR) plus clear hysteresis; the turn-away direction is decided once per pin, like the chunk's recoverNotch (F1) |
>>>>>>> REPLACE
### P21 — Config: edge track y 0.33..0.55 (F4)
<<<<<<< FIND
| Guide.EdgeMinX / EdgeMaxX / EdgeMinY / EdgeMaxY [M1] | number | 0.06 / 0.94 / 0.30 / 0.60 | GuideRules | edge-arrow track in GuideLayer scale: below TutorialPanel, CompassBar and Toast (≤ 0.25), above the ActionButton band and thumbstick (0.62), 0.06 in from landscape notches |
=======
| Guide.EdgeMinX / EdgeMaxX / EdgeMinY / EdgeMaxY [M1] | number | 0.06 / 0.94 / 0.33 / 0.55 | GuideRules | edge-arrow track for the arrow's centre, in GuideLayer scale. With half the arrow's 0.09 height and the 0.012 nudge, the whole arrow spans y 0.273..0.607 (about 0.265..0.615 at its 40-px MinSize on a 375-px-tall phone). That keeps it below TutorialPanel, CompassBar and Toast (≤ 0.25) and above the ActionButton/ReturnButton band and the thumbstick line (≥ 0.62), and 0.06 in from landscape notches (fix round F4; was 0.30 / 0.60) |
>>>>>>> REPLACE
### P22 — UI Brief: landscape-only orientation (F5)
<<<<<<< FIND
- **Touch targets:** every button is at least 0.12 of screen height (about 47 pt on a 390-pt landscape phone). The helm controls avoid the thumbstick (bottom-left, below 0.62) and the jump button (bottom-right, below 0.70).
=======
- **Touch targets:** every button is at least 0.12 of screen height (about 47 pt on a 390-pt landscape phone). The helm controls avoid the thumbstick (bottom-left, below 0.62) and the jump button (bottom-right, below 0.70).
- **Orientation (fix round F5).** `StarterGui.ScreenOrientation = Enum.ScreenOrientation.LandscapeSensor`, set in Edit by luau-scripter.
  - Every layout in this brief is landscape-only. Sensor let a phone turn to portrait, which clipped the side docks (SailColumn, AnchorButton, LeaveHelmButton).
  - The playtester checks the property in Test 5.
>>>>>>> REPLACE
### P23 — UI Brief: edge track clearances (F4)
<<<<<<< FIND
  - **"Go here":** TargetMarker sits on an on-screen target. EdgeArrow rides the Guide.Edge* track, or docks left or right when the target is behind the camera. It never shows while AtHelm; GateArrow is unchanged there.
=======
  - **"Go here":** TargetMarker sits on an on-screen target. EdgeArrow rides the Guide.Edge* track, or docks left or right when the target is behind the camera. It never shows while AtHelm; GateArrow is unchanged there.
  - **Edge track (fix round F4).** The arrow's centre stays in y 0.33..0.55, so the whole arrow (± half its 0.09 height, ± the 0.012 nudge) spans y 0.273..0.607.
    - That is clear of the Toast (≤ 0.25) and of the ActionButton/ReturnButton band and thumbstick line (≥ 0.62).
    - The chat notch is cut from the track as before, and a nudge never enters it.
>>>>>>> REPLACE
### P24 — UI Brief: every guide GuiObject is Interactable false (as-built f)
<<<<<<< FIND
  - **Nothing new is interactive.** GuideLayer is Interactable false, and every guide GuiObject is Active false. GuideLayer holds no button, so UIAnimations is unchanged. A click on a button under its halo must still reach the button.
=======
  - **Nothing new is interactive.** GuideLayer and every guide GuiObject are Active false and Interactable false (as built). GuideLayer holds no button, so UIAnimations is unchanged. A click on a button under its halo must still reach the button.
>>>>>>> REPLACE
### P25 — Script Modifications: GuideRules edge cases (F1, F7)
<<<<<<< FIND
    - A pin hint for a rudder already hard over that way: none.
=======
    - Pinned with the rudder already hard over the latched way: Wait, never a centre or a counter-turn (F1).
    - A BoardPrompt shown while the ship is not moored: no ActionButton; the rescue or ladder cue shows instead (F7).
>>>>>>> REPLACE
### P26 — Script Modifications: GuideView edge cases (F1, F2, F6, F8)
<<<<<<< FIND
    - TutorialComplete: the render step is unbound; a restart re-arms it.
=======
    - TutorialComplete: the render step is unbound; a restart re-arms it.
    - GuideRules or ShipMath missing: `start` warns once and returns; the HUD is already wired (F2).
    - A pin: the direction is decided once and cleared with the pin or on a ship change (F1).
    - PreferredInput changes under a Button cue: KeyCap and GuideKey follow (F6).
    - An InWater dip shorter than Guide.OverboardLatchSeconds: sawWater stays false (F8).
>>>>>>> REPLACE
### P27 — Script Modifications: HudController CHANGE (F2, F3, F5)
<<<<<<< FIND
  - CHANGE: the cycle-5 hooks and the finder bob (Scripts Detail). The scripter moves ReturnButton's stored Position and Size in Edit (#17).
=======
  - CHANGE: the cycle-5 hooks and the finder bob (Scripts Detail).
    - GuideView is loaded and started by `task.defer(startGuide)` after all wiring (F2).
    - The bob follows ReducedMotionEnabled live (F3, the reviewer's replacement).
    - In Edit, the scripter moves ReturnButton's stored Position and Size (#17) and sets `StarterGui.ScreenOrientation = Enum.ScreenOrientation.LandscapeSensor` (F5).
>>>>>>> REPLACE
### P28 — Script Modifications: HudController edge cases (F2, F3)
<<<<<<< FIND
    - GuideView missing, or throwing at require: warn once and keep the HUD unchanged.
    - Reduced motion: no bob.
=======
    - GuideView missing, not a ModuleScript, or throwing at require or start: the HUD is already wired; warn once and run without a guide. A yielding guide holds only its own deferred thread (F2).
    - Reduced motion: no bob; a mid-session change starts or stops it (F3).
>>>>>>> REPLACE
### P29 — Build Order: the fix round
<<<<<<< FIND
   - Verify: the chunk below returns `0 failed`, and `GuideRules.validate()` returns an empty list.
=======
   - Verify: the chunk below returns `0 failed`, and `GuideRules.validate()` returns an empty list.
   - **Fix round** (after review round 1; 0 parts): F1-F8 in one build, per the "Cycle 5 fix round" list and the rules in Scripts Detail and Config:
     - GuideRules: F1 (reviewer block A), F7, and `OverboardLatchSeconds` in `REQUIRED_GUIDE_KEYS`;
     - GuideView: F1 (reviewer blocks B-E), F2, F6 and F8;
     - HudController: F2 (`task.defer(startGuide)` as the last statement) and F3 (the reviewer's `startFinderBob` replacement);
     - Balance: `Guide.EdgeMinY = 0.33`, `Guide.EdgeMaxY = 0.55`, `Guide.OverboardLatchSeconds = 0.5`;
     - in Edit: `StarterGui.ScreenOrientation = Enum.ScreenOrientation.LandscapeSensor` (F5).
     - Verify again: the chunk returns `0 failed`, with the new pin and moored-Board cases and the new edge y values, and `validate()` returns an empty list. Then steps 3, 5 and 6 run again.
>>>>>>> REPLACE
### P30 — Playtester Test 5: Interactable false and orientation
<<<<<<< FIND
     - GuideLayer is Interactable false, and every guide GuiObject is Active false;
=======
     - GuideLayer and every guide GuiObject are Active false and Interactable false;
     - `StarterGui.ScreenOrientation` is LandscapeSensor (F5);
>>>>>>> REPLACE
### P31 — Playtester Test 6: 44 Guide keys and the F4 values
<<<<<<< FIND
   - Test 6: the chunk below, `validate()`, and every Balance.Guide key plus the two Ui rows.
=======
   - Test 6: the chunk below, `validate()`, and every Balance.Guide key (44, with OverboardLatchSeconds 0.5, EdgeMinY 0.33 and EdgeMaxY 0.55) plus the two Ui rows.
>>>>>>> REPLACE
### P32 — Check chunk: moored-Board cases (F7)
<<<<<<< FIND
	{ { inWater = true, returnShown = true, actionPrompt = "ClimbPrompt" }, "Button:ActionButton" },
=======
	{ { inWater = true, returnShown = true, actionPrompt = "ClimbPrompt" }, "Button:ActionButton" },
	{ { actionPrompt = "BoardPrompt", moored = false }, "World:LadderPort" },
	{ { actionPrompt = "BoardPrompt", moored = false, returnShown = true }, "Button:ReturnButton" },
>>>>>>> REPLACE
### P33 — Check chunk: the reviewer's two pin cases (F1)
<<<<<<< FIND
	{ h({ step = 4, anchorDown = false, sailNotch = 1, pinned = true, pinTurn = "RudderLeft" }), "Button:RudderLeftButton" },
=======
	{ h({ step = 4, anchorDown = false, sailNotch = 1, pinned = true, pinTurn = "RudderLeft" }), "Button:RudderLeftButton" },
	{ h({ step = 4, anchorDown = false, sailNotch = 1, pinned = true, rudderNotch = -2, hint = "RudderCenter" }), "Wait" },
	{ h({ step = 5, anchorDown = false, sailNotch = 1, pinned = true, rudderNotch = 2 }), "Wait" },
>>>>>>> REPLACE
### P34 — Check chunk: edge cases 3 and 4 follow EdgeMaxY 0.55 / EdgeMinY 0.33 (F4)
<<<<<<< FIND
	{ 0.5, 1.5, false, 1, 16 / 9, 0.5, 0.6, 180 }, { 0.5, -1, false, 1, 16 / 9, 0.5, 0.3, 0 },
=======
	{ 0.5, 1.5, false, 1, 16 / 9, 0.5, 0.55, 180 }, { 0.5, -1, false, 1, 16 / 9, 0.5, 0.33, 0 },
>>>>>>> REPLACE
### P35 — Walkthrough Guide intro: render check, GuideStep rule, expected transitions
<<<<<<< FIND
- Within 1 s of each step's last action, run the Guide snippet (Client) and compare the result with the table.
- Report a missing or wrong cue, or any `bad=` entry, as MEDIUM.
- Report as HIGH any click on a button under its halo that fails to change the server attribute (steps 4, 6, 7, 8 and 10).
=======
- **Render check first.** Before the Guide checks, confirm from the Client that `RunService.RenderStepped` fires (> 0 per second), using the Render snippet below.
  - If it reads 0, Studio is covered on the unattended PC. Report it under Issues as a test-environment note, not a game bug.
  - Then skip only the render-dependent checks, marked (R) in the table: GuideMode; TargetMarker, EdgeArrow and MarkerArrow motion and positions, including the Edge bounds and bug #6's arrowY; and the projection check.
  - Never skip the cue checks. GuideCue, GuideStep, GuideKey, the pointer's parent (`in=`), the halo, the finder, GuideWorldPoint and GuideShipLocal do not depend on frames.
- Within 1 s of each step's last action, run the Guide snippet (Client) and compare the result with the table.
- **Judge each read by its GuideStep** (`step=` in the result), not by the walkthrough step. The table's GuideStep column gives the value each cue belongs to. A read that already shows the next GuideStep is judged against that GuideStep's first cue, in the next row.
- These short transitions are not wrong cues:
  - a Wait for up to one TutorialService tick (about 0.25 s) between a completed action and the next GuideStep;
  - at the helm, a Wait for about Anchor.RaiseSeconds (2 s) while the anchor rises with the sail already set.
- Report a missing or wrong cue, or any `bad=` entry, as MEDIUM.
- Report as HIGH any click on a button under its halo that fails to change the server attribute (steps 4, 6, 7, 8 and 10).

Render snippet (Client, once before the first Guide read):
```lua
local RunService = game:GetService("RunService")
local frames = 0
local connection = RunService.RenderStepped:Connect(function() frames += 1 end)
task.wait(1)
connection:Disconnect()
return "renderSteppedPerSecond=" .. frames
```
Guide snippet (Client):
>>>>>>> REPLACE
### P36 — Walkthrough per-step GuideCue table: GuideStep column, plank, pin, gate-reached, raise-Wait, short-swim, (R) marks
<<<<<<< FIND
| Step | GuideCue, in order | Also expect |
|---|---|---|
| 1 | World:Gangplank | mode OnTarget (Edge if the camera starts turned); GuideWorldPoint (-11.5, 9.5, 200) ± 0.5; finder=false; bug #6: arrowY differs across three reads 0.2 s apart, each in [0, 0.2] |
| 2 | Button:ActionButton (BoardPrompt) or World:BoardPoint on the plank → aboard: World:HelmPedestal | in=ActionButton on the Button cue; aboard: mode Edge or OnTarget, GuideShipLocal (0, 14.5, 27) ± 0.5 |
| 3 | Button:ActionButton (HelmPrompt) → seated: Button:AnchorButton | key=R; halo shown; marker and edge hidden |
| 4 | Button:AnchorButton → Button:SailUpButton (key W) within 1 s of the click → World:LaneExit | click-through: AnchorDown=false and SailNotch=1 as before. While HullRoot z > 60: GuideWorldPoint (-25, 8, 0) ± 1, and the bearing from HullRoot to it within ±3° of NextGateBearingDeg (`ShipMath.relDeg`). Mode OnTarget or Hidden, never Edge |
| 5 | World:LaneExit → World:Gate1 ((0, 8, 0) ± 1), or Button:RudderLeftButton/RudderRightButton/RudderCenterButton | sign check at each read: Right ⇒ NextGateRelDeg > 0, Left ⇒ < 0, Center ⇒ \|rel\| < 10; during a pin recovery a rudder button with Speed < 1.5 is expected |
| 6 | Button:RudderCenterButton (key C) or Button:LeaveHelmButton (key Space) → World:Capstan | click-through: AtHelm=false; GuideShipLocal (0, 11, -12) ± 0.5; moving ship: two reads 1 s apart, GuideShipLocal equal within 0.05 and GuideWorldPoint moved 12 ± 3 studs; projection check passes |
| 7 | World:HelmPedestal (Edge while facing the bow) → Button:ActionButton → Button:AnchorButton → Wait | click-through: AnchorDown=true |
| 8 | Button:LeaveHelmButton → World:JumpStarboard, then World:JumpPort at (-6, 8, 3) → after the drop, World:LadderPort or Button:ActionButton | click-through: AtHelm=false; before the drop GuideShipLocal (-16, 2, 3) ± 0.7 and GuideWorldPoint.Y 2 ± 0.2 |
| 9 | Button:ActionButton (ClimbPrompt), or Button:ReturnButton after 15 s with no prompt in reach → aboard: Wait → World:HelmPedestal | in=ActionButton |
| 10 | Button:ActionButton → Button:AnchorButton → Button:SailUpButton only if SailNotch read 0 → World:Gate2/Gate3/FinishGate, or a rudder button | click-through: AnchorDown=false; GuideWorldPoint = the next gate's centre at y 8 ± 1 |
| 11 | Off | marker, edge, pointer and halo hidden; GuideStep 0 |
=======
| Step | GuideStep | GuideCue, in order | Also expect |
|---|---|---|---|
| 1 | 1 | World:Gangplank | mode OnTarget (Edge if the camera starts turned) (R); GuideWorldPoint (-11.5, 9.5, 200) ± 0.5; finder=false; bug #6 (R): arrowY differs across three reads 0.2 s apart, each in [0, 0.2] (under reduced motion it rests at 0.2) |
| 2 | 1 → 2 | World:Gangplank → on the plank: Button:ActionButton. The BoardPrompt is in reach there: the bollard is about 8.7 studs away, inside MaxActivationDistance 10. So Gangplank → ActionButton is the normal sequence → aboard (GuideStep 2): World:HelmPedestal. World:BoardPoint shows only while no BoardPrompt is shown on the plank. While crossing from the plank to the deck, a brief World:Gangplank or World:BoardPoint before AboardShipId arrives is expected | in=ActionButton on the Button cue; aboard: mode Edge or OnTarget (R), GuideShipLocal (0, 14.5, 27) ± 0.5 |
| 3 | 2 → 3 | Button:ActionButton (HelmPrompt) → seated: Wait for up to one tick → Button:AnchorButton | key=R with keyboard and mouse ("" on touch or gamepad; it follows an input change); halo shown; marker and edge hidden |
| 4 | 3 → 4 | Button:AnchorButton → Button:SailUpButton (key W) within 1 s of the click → after the SailUp click, Wait for up to one tick → GuideStep 4: World:LaneExit | click-through: AnchorDown=false and SailNotch=1 as before. While HullRoot z > 60: GuideWorldPoint (-25, 8, 0) ± 1, and the bearing from HullRoot to it within ±3° of NextGateBearingDeg (`ShipMath.relDeg`). Mode OnTarget or Hidden, never Edge (R) |
| 5 | 4 (5 at the end) | World:LaneExit → World:Gate1 ((0, 8, 0) ± 1), or a coach button (Button:RudderLeftButton/RudderRightButton/RudderCenterButton), or a pin cue (see Also expect). When the chunk returns "gate reached", the read may already show GuideStep 5 at the helm: Button:RudderCenterButton if the rudder is over, else Button:LeaveHelmButton. That is row 6's first cue | Coach reads, sign check: Right ⇒ NextGateRelDeg > 0, Left ⇒ < 0, Center ⇒ \|rel\| < 10. The coach turns only at \|rel\| > 20 and centres only at \|rel\| < 5 (both exclusive; a hint holds 0.8 s). The chunk centres at \|rel\| ≤ 5; the two differ only at exactly 5°, which is harmless. Pin (from 2 s after Speed < 1.5 with the sails set, until Speed ≥ 6): one turn-away button, RudderLeftButton or RudderRightButton, chosen when the pin began and the same at every read of that pin; or Wait once the rudder is hard over that way. Never RudderCenterButton, and no sign check on pin reads. The guide may pick a different side from the chunk (most likely with no buoy within 40 studs); that is not a wrong cue |
| 6 | 5 → 6 | at the helm: Button:RudderCenterButton (key C) while RudderNotch ≠ 0, else Button:LeaveHelmButton (key Space); the two alternate while the aim chunk moves the rudder → standing: World:Capstan → walk done, GuideStep 6: World:HelmPedestal | click-through: AtHelm=false; GuideShipLocal (0, 11, -12) ± 0.5; moving ship: two reads 1 s apart, GuideShipLocal equal within 0.05 and GuideWorldPoint moved 12 ± 3 studs; projection check passes (R) |
| 7 | 6 → 7 | World:HelmPedestal (Edge while facing the bow (R)) → Button:ActionButton (HelmPrompt) → Button:AnchorButton (key R) → Wait while the ship stops → GuideStep 7: Button:LeaveHelmButton, row 8's first cue | click-through: AnchorDown=true |
| 8 | 7 | Button:LeaveHelmButton (key Space) → World:JumpStarboard, then World:JumpPort at (-6, 8, 3) → after the drop, World:LadderPort or Button:ActionButton (ClimbPrompt) | click-through: AtHelm=false; before the drop GuideShipLocal (-16, 2, 3) ± 0.7 and GuideWorldPoint.Y 2 ± 0.2 |
| 9 | 7 → 8 | Button:ActionButton (ClimbPrompt), or Button:ReturnButton after 15 s with no prompt in reach → aboard: Wait (the swim latched sawWater) until the server completes the step → GuideStep 8: World:HelmPedestal | in=ActionButton. After a swim shorter than Guide.OverboardLatchSeconds (0.5 s), World:JumpPort or JumpStarboard for up to one tick instead of Wait is expected |
| 10 | 8 | World:HelmPedestal → Button:ActionButton (HelmPrompt) → Button:AnchorButton (key R) → with SailNotch ≥ 1 (it survives anchoring), Wait for about Anchor.RaiseSeconds (2 s) while the anchor rises; with SailNotch 0, Button:SailUpButton (key W) → World:Gate2/Gate3/FinishGate, or a coach or pin rudder button (row 5's rules) → Wait once CourseGate reaches 4 | click-through: AnchorDown=false; GuideWorldPoint = the next gate's centre at y 8 ± 1 |
| 11 | 0 | Off | marker, edge, pointer and halo hidden; GuideStep 0 |
>>>>>>> REPLACE
### P37 — Walkthrough Edge bounds follow the F4 track
<<<<<<< FIND
On any read with mode Edge, EdgeArrow.Position must be within x 0.048..0.952 and y 0.288..0.612, and not in the notch (x < 0.30 and y < 0.46).
=======
On any read with mode Edge (R), EdgeArrow.Position must be within x 0.048..0.952 and y 0.318..0.562 (the Guide.Edge* track, EdgeMinY 0.33 and EdgeMaxY 0.55, ± the 0.012 nudge). It must not be inside the notch (x < 0.30 and y < 0.46); a point on the notch boundary is allowed, because a nudge slides along it.
>>>>>>> REPLACE
### P38 — Risk Areas: the sawWater latch (F8)
<<<<<<< FIND
    - `wasOverboard` is inferred as sawWater.
=======
    - `wasOverboard` is inferred as sawWater. sawWater latches only after InWater has held for Guide.OverboardLatchSeconds (0.5 s, two of TutorialService's 4 Hz ticks), so a dip the server never sampled cannot leave the guide on Wait (F8).
>>>>>>> REPLACE
### P39 — Risk Areas: live input and motion, load order, test environment
<<<<<<< FIND
  - **APIs.** `UserInputService.PreferredInput` and `GuiService.ReducedMotionEnabled` are read inside pcall. If either is missing, key letters follow GetLastInputType and motion stays on.
=======
  - **APIs.** `UserInputService.PreferredInput` and `GuiService.ReducedMotionEnabled` are read inside pcall. If either is missing, key letters follow GetLastInputType and motion stays on. A PreferredInput change re-reads the key under the same Button cue (F6), and a ReducedMotionEnabled change starts or stops the finder bob (F3).
  - **Load order (F2).** HudController wires everything first and starts the guide with `task.defer(startGuide)`. GuideView finds GuideRules and ShipMath without an unbounded wait. A missing, throwing or yielding guide costs only the guide, never the HUD.
  - **Test environment.** A covered or minimised Studio on the unattended PC draws no frames (RenderStepped 0, cycle-5 scripter issue #1).
    - GuideMode, marker motion and tweens stall there, and prompts may not show (unverified). Cues and the debug points still read.
    - The walkthrough checks RenderStepped first and marks the render-dependent checks (R).
>>>>>>> REPLACE
=== DECISION SUMMARY ===
- 39 patches for `C:/Users/aiden/Documents/Claude/Projects/LifeIsRoblox/gamemaster/architecture.md`. Every FIND was checked with an anchored grep: each is a unique run of whole lines, and they apply in file order without overlapping. P32-P34 start with a tab, as the file does.
- Each fix F1-F8 is written into the relevant specs (HudController, GuideRules, GuideView), the Config table, the UI Brief, Script Modifications, the Build Order steps for the reviewer, playtester and computer-player, and Risk Areas.
  - F1 and F3 use the reviewer's blocks exactly: blocks A-E for the pin fix, and the startFinderBob replacement for the bob.
  - No other design change: still 0 parts, 0 remotes, no server script, and the header and markers are unchanged.
- Balance changes:
  - new row `Guide.OverboardLatchSeconds = 0.5`, which brings Balance.Guide from 43 to 44 keys, all listed in REQUIRED_GUIDE_KEYS;
  - `EdgeMinY` 0.30 → 0.33 and `EdgeMaxY` 0.60 → 0.55, so the arrow spans y 0.273..0.607.
- The scripter's as-built items (a)-(f) are now in the spec.
- Check chunk changes:
  - the reviewer's two pin cases;
  - two moored-Board cases for F7;
  - the expected y in edge cases 3 and 4 is now 0.55 and 0.33.
- These new chunk values describe the build after the fixes. Against the current build the chunk will fail on those cases until F1, F4 and F7 land. That is expected, not a regression.
- Walkthrough changes:
  - a GuideStep column, and each read is judged by its GuideStep;
  - rows 2, 3, 4, 5, 6, 7, 9 and 10 now list their transitions: plank → ActionButton, one-tick Waits, pin reads show the turn-away button or Wait (never centre), "gate reached" can already be GuideStep 5, the Wait while the anchor rises, and the short-swim case;
  - a RenderStepped check with its snippet runs before the Guide checks, and render-dependent checks are marked (R);
  - Edge bounds are now y 0.318..0.562.
- The "## Cycle 5" section gets the F7 prelude, per-step rows 1, 4 and 8, the steering-coach boundary note, and the "Cycle 5 fix round" changelog.
=== WAITING ON AIDEN ===
- None
PATCHES COMPLETE
