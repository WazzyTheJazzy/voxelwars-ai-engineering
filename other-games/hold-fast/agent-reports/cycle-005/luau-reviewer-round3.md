=== REVIEW REPORT ===
Cycle: 5
Studio: be87d6ba-5fed-4ac1-bb26-b39699f84a8d (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-005/luau-reviewer-round3.md
Architecture: gamemaster/architecture.md (judged against the F1-F8 fix list where the document is behind; a doc patch is running in parallel)
Task: review round 3 of cycle 5, the tutorial guide fix round F1-F8 (GuideRules, GuideView, HudController, Balance, StarterGui.ScreenOrientation): verify each fix and hunt for regressions
Scope: FOCUSED — 4 scripts read in full (2868 lines: GuideRules 452, GuideView 1391, HudController 795, Balance 230), 11 integration points checked (BoardingService.onBoardPrompt moored rule, BoardingService InWater writer, TutorialService.OverboardReturn and its 4 Hz tick, the architecture steering chunk awayFromPin, the architecture GuideRules check chunk traced by hand, the ShipHud GuideLayer/Toast/ActionButton/ReturnButton geometry, StarterGui.ScreenOrientation, the FireServer sites, the MarkerArrow writers, the GuideView requirers, the Config row and REQUIRED_GUIDE_KEYS sets); out of scope: the 14 unchanged scripts, whose Studio djb2 hashes equal the manifest
Completeness: every in-scope script read to its last line. My own Edit djb2 scan of all 18 scripts equals gamemaster/src-mirror/.mirror-manifest.json (at 2026-09-26T01:39:19Z). That dump is byte-identical to the round-2 PASS dump: in scratchpad mirror5b vs mirror5c, the manifest and pages 1-6 compare equal. So Studio holds exactly the tree round 2 passed. Tails confirmed with script_read: GuideView 1391 "return table.freeze(GuideView)", HudController 795 "task.defer(startGuide, hud)", Balance 230 "return deepFreeze(Balance)". GuideRules 452 "return table.freeze(GuideRules)" was read in the hash-equal mirror.
Play session: none (get_studio_state: Edit only)

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- Source: the "Mirror/gate this round" block of the prompt, which reports 0 findings and blocking 0 for remote-audit, exploit-lint, content-lint, selene and stylua; schema-guard is skipped. The prompt had no line labelled "Foreman findings:".
- Cross-checked on disk: gamemaster/reports/cycle-005/gate.json equals reports/last-gate.json. It shows blocking 0 and findings [] on mirror 2026-09-26T01:39:19.341Z (18/18 complete), which is the tree now in Studio.

ISSUES: 1 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 1)

#1 [LOW]: architecture.md still describes the pre-F1-F8 rules, and its GuideRules check chunk fails 2 edge cases by design
Location: gamemaster/architecture.md:1200 (config row), 2329 (chunk header), 2360-2361 (end of the resolve cases), 2372 (edge line); prose at 804, 853, 856, 875; the Config table has no OverboardLatchSeconds row; the UI Brief has no ScreenOrientation. No Studio code is involved.
Expected: the blueprint matches the reviewed build.   Actual: the document still describes the old rules.
- Config: it still has EdgeMinY/EdgeMaxY 0.30/0.60 and no Guide.OverboardLatchSeconds row.
- Check chunk: it still expects edge 3 -> (0.5, 0.6, 180) and edge 4 -> (0.5, 0.3, 0). Against the current GuideRules and Balance these give (0.5, 0.55, 180) and (0.5, 0.33, 0), traced by hand. The chunk also lacks the 2 pin cases and the 3 F7 cases.
- Prose: resolve step 3, pinTurn, sawWater and KeyCap still describe the pre-fix behaviour.
Impact: none for players. roblox-playtester Test 6 runs this chunk as written and would report a false FAIL ("edge 3; edge 4").
- A second trap is separate from the document: a plain Edit-mode require of Shared.GuideRules can bind the Edit VM's cached pre-cycle-5 Balance, whose Guide table is missing (KNOWN GOTCHAS, cycle 4). The scripter's console has "attempt to index nil with 'MarkerLiftStuds'" from exactly that cache. The chunk can then error even after the doc patch lands.
Fix: architect (the Game Master's parallel doc patch) — apply the blocks below before roblox-playtester is called. For the prose, apply luau-scripter-fixes2.md ISSUES #1 "Rule text", "Hooks and view", "Step-5 row" and "UI Brief" as written; I checked each of those lines against the Studio source and they match the code.

Current text (architecture.md:2329):
```
GuideRules check (`execute_luau`, `Edit`):
```
Replacement text:
```
GuideRules check (`execute_luau`; run it in a play session's `Server` datamodel, or in `Edit` against unparented clones of Shared.GuideRules with Config.Balance and Config.Content beside it: a plain Edit require can return the cached pre-cycle-5 Balance, KNOWN GOTCHAS cycle 4):
```

Current text (architecture.md:2360-2361):
```lua
	{ h({ step = 8, anchorDown = false, sailNotch = 1, courseDone = true }), "Wait" },
}
```
Replacement text (paste as-is):
```lua
	{ h({ step = 8, anchorDown = false, sailNotch = 1, courseDone = true }), "Wait" },
	{ h({ step = 4, anchorDown = false, sailNotch = 1, pinned = true, rudderNotch = -2, hint = "RudderCenter" }), "Wait" },
	{ h({ step = 5, anchorDown = false, sailNotch = 1, pinned = true, rudderNotch = 2 }), "Wait" },
	{ { actionPrompt = "BoardPrompt", moored = false }, "World:LadderPort" },
	{ { actionPrompt = "BoardPrompt", moored = false, returnShown = true }, "Button:ReturnButton" },
	{ { actionPrompt = "ClimbPrompt", moored = false, inWater = true }, "Button:ActionButton" },
}
```

Current text (architecture.md:2372):
```lua
	{ 0.5, 1.5, false, 1, 16 / 9, 0.5, 0.6, 180 }, { 0.5, -1, false, 1, 16 / 9, 0.5, 0.3, 0 },
```
Replacement text:
```lua
	{ 0.5, 1.5, false, 1, 16 / 9, 0.5, 0.55, 180 }, { 0.5, -1, false, 1, 16 / 9, 0.5, 0.33, 0 },
```

Current text (architecture.md:1200):
```
| Guide.EdgeMinX / EdgeMaxX / EdgeMinY / EdgeMaxY [M1] | number | 0.06 / 0.94 / 0.30 / 0.60 | GuideRules | edge-arrow track in GuideLayer scale: below TutorialPanel, CompassBar and Toast (≤ 0.25), above the ActionButton band and thumbstick (0.62), 0.06 in from landscape notches |
```
Replacement text (two rows):
```
| Guide.EdgeMinX / EdgeMaxX / EdgeMinY / EdgeMaxY [M1] | number | 0.06 / 0.94 / 0.33 / 0.55 | GuideRules | edge-arrow track in GuideLayer scale: the whole arrow (centre ± its 0.045 half height ± EdgeNudgeScale 0.012) spans 0.273..0.607, below TutorialPanel, CompassBar and Toast (≤ 0.25) and above the ActionButton/ReturnButton band and thumbstick (0.62), 0.06 in from landscape notches |
| Guide.OverboardLatchSeconds [M1] | number | 0.5 | GuideView | sawWater latches only after InWater holds this long (two TutorialService 4 Hz ticks), so a dip the server never samples cannot leave the Overboard cue on Wait |
```

KID SAFETY:
- Paid grants: no purchases in place (script_grep "PurchaseFinished": 0 hits)
- ProcessReceipt count: 0, no products sold (script_grep "ProcessReceipt": 0 hits)
- PolicyService: not applicable, no paid random items and no trading
- Free text between players: none. The place has 0 TextBoxes (Edit scan of every instance). The guide shows glyphs and HelmCommands key letters only.
- Client-supplied amount/reward/position/outcome: none. No remote was added or changed. The only FireServer sites are HudController 320 (Helm_Command with a Content row index) and 771 (Ship_ReturnRequest with no arguments). GuideView fires nothing.

VERIFIED CORRECT:
- Fix round (each fix checked against the fix list and the round-1 blocks):
  - F1 (pin recovery):
    - GuideRules 216-222 is block A: while pinned the cue is the latched turn, or Wait. No centre, counter-turn, Walk or hint cue can come before it.
    - GuideView carries blocks B-E: `_pinDirection` at 230, clearShip 422-425, pinDirectionFor 536-557, pinTurnFor 560-569, updateMotionFields 606-658.
    - `_pinDirection` is written only at 230 (declaration), 424 (ship change), 629 (the pin clears) and 643 (once, in the tick where the pin starts).
    - The direction matches the steering chunk's awayFromPin (architecture 2617-2628) sign for sign:
      - a buoy with X < 0 gives RudderRight (+2), else RudderLeft;
      - with no buoy, NextGateRelDeg < 0 gives RudderLeft (-2), else RudderRight.
    - Traced by hand:
      - step 4 pinned, rudder -2, hint RudderCenter: Wait;
      - step 5 pinned, rudder +2: Wait;
      - the architecture's pinned case with pinTurn RudderLeft: Button:RudderLeftButton.
  - F2 (the guide never blocks the HUD):
    - GuideView top level:
      - 40-80 check all 5 modules with FindFirstChild. If one is missing, a frozen stub loads: its start warns once, and its refresh does nothing.
      - The WaitForChild chains at 83-89 run only after that check passes.
      - Nothing else at the top level yields (195-294 are constants, state and Players.LocalPlayer).
    - HudController:
      - loadGuideView 134-149: FindFirstChild, then pcall(require), then a typeof table check.
      - guideView is nil until the guide starts (151). refreshGuide (153-158) does nothing until then.
      - startGuide 721-755 waits for game.Loaded inside the deferred thread. It runs start through pcall and sets guideView only when start succeeds.
      - `task.defer(startGuide, hud)` is the last line (795), after all the wiring on 759-794: helm buttons, ReturnButton, ActionButton, Ui_Notify, prompts and Heartbeat.
      - On the stub or failure path, _guideActive stays false, so the ship finder still shows.
  - F3 (finder bob): HudController 672-717 is the round-1 #2 block.
    - script_grep "MarkerArrow" finds only HudController and a comment in Balance. The writes are at 691, 704, 711 and 712.
    - At most one tween exists: it is cancelled before its reference is dropped.
    - The ReducedMotionEnabled connection is made once (startFinderBob runs once, at 794).
  - F4 (edge track):
    - Balance 203-204 sets EdgeMinY 0.33 and EdgeMaxY 0.55.
    - EdgeArrow is a (0.09, 0.09) scale box with AnchorPoint 0.5 and MinSize 40 px. placeEdge (1038-1053) rotates only EdgeGlyph.
    - The nudged box spans 0.273-0.607: clear of the Toast (0.19 + 0.06 = 0.25) and of ActionButton and ReturnButton (top 0.62).
    - The notch slide (1104-1112) and the rows EdgeNotchMaxX/Y 0.30/0.46 and EdgeBehindY 0.5 are unchanged.
    - The behind dock (0.06 or 0.94, y 0.5) sits inside the track, below the notch.
  - F5 (orientation): StarterGui.ScreenOrientation reads Enum.ScreenOrientation.LandscapeSensor (execute_luau read). No mirrored script mentions ScreenOrientation.
  - F6 (KeyCap follows the input):
    - applyKeyCap (860-877) writes on change only.
    - onPreferredInputChanged (879-884) acts only while a Command-bearing Button cue shows.
    - placePointer sets `_pointerCommand` (923-924), and parkPointer clears it (833).
    - The PreferredInput changed signal is connected under pcall, with LastInputTypeChanged as the fallback (1357-1364). This sits under start's once-only guard (1324-1326).
    - prefersKeyboard (842-856) reads PreferredInput through pcall and falls back to GetLastInputType.
  - F7 (BoardPrompt only while moored):
    - GuideRules 176-188 implements it: ClimbPrompt at any time, BoardPrompt only with s.moored, then ReturnButton, then the ladder.
    - s.moored (GuideView 581-583) is the same `<= MooredMaxDistance` test as BoardingService 302.
    - The architecture's BoardPrompt case (base moored = true) still gives ActionButton.
    - Traced by hand: the 3 new cases give World:LadderPort, Button:ReturnButton and Button:ActionButton.
  - F8 (overboard latch):
    - Balance 179-181 holds the row. REQUIRED_GUIDE_KEYS has it at GuideRules 103.
    - The 44 required keys equal the 44 Balance.Guide keys.
    - `_inWaterSince` (226) is reset on a step change (751) and latched after 0.5 s (778-788).
    - TutorialService.OverboardReturn (124) runs on ticks whose accumulator resets only after 1 / CheckHz (163-166). The gaps are therefore at most 0.25 s plus one frame, and a 0.5 s hold always contains a server sample.
    - BoardingService writes InWater at 238 and 254.
- Regression hunt (nothing found):
  - No script changed since the round-2 PASS (the hashes and the dump bytes are identical). I still re-read all 2868 lines with fresh eyes.
  - Re-entry: GuideView.refresh is guarded by `_rebuilding` and pcall. onActiveChanged calls only refreshMarker, which never calls back into the guide.
  - Snapshot fields left stale when the ship or root is missing (the 803-807 early return) are masked, because resolve then returns Wait on hasShip or hasCharacter.
- Security: no handler changed. GuideView's SetAttribute calls target only the client-local GuideLayer (327-332, 827-828, 1122, 1129). HudController fires only command indices or nothing.
- Data: no DataStore and no schema in scope.
- Memory and lifecycle:
  - GuideView's connections are made once under start's guard. The ship AttributeChanged connection is disconnected in clearShip.
  - The Heartbeat tick disconnects on Off, and the render step unbinds on Off or Wait.
  - HudController adds no per-player table. ShipHud has ResetOnSpawn false, so no connection stacks on respawn.
- Cross-system:
  - GuideView is required only by HudController (script_grep).
  - The GuideLayer tree has 15 instances with the names findElements expects (execute_luau read).
  - ServerStorage.AgentHelpers is absent.
- Conventions:
  - All 18 scripts have --!strict on line 1.
  - The new tunable is in Balance, and no magic number was added.
  - The in-scope code has no wait, spawn, delay or Instance.new. Names are descriptive.
- Not confirmed (a static read cannot show these; for roblox-playtester Test 8 and computer-player):
  - The HUD boots with no GuideView or ShipHud warning, and GuideLayer.GuideCue is set after the deferred start.
  - A pinned bow with the rudder hard over the latched way reads cue=Wait until Speed reaches 6, and the hull frees.
    - The guide never re-decides a pin's direction. The steering chunk does, after RECOVER_SECONDS 5 s.
    - So if Speed stays under PinSpeed for more than 10 s with the rudder hard over, report the Speed trace.
  - The KeyCap changes when switching between keyboard and gamepad or touch.
  - Toggling Reduced Motion stops and restarts the MarkerArrow bob.
  - A phone stays in landscape.
  - The Edge bounds on a rendering client. On a 20:9 phone, the rotated EdgeGlyph label (not the arrow box) can reach y 0.62-0.63 at the bottom corners of the side track. It is Active and Interactable false, so this is visual only (ui-designer).
  - Still open from round 1:
    - click-through under the halo on ActionButton, AnchorButton, LeaveHelmButton and SailUpButton;
    - the step-2 gangplank-to-deck flicker.
  - I did not run the GuideRules check chunk: that needs clones, and I create no instances. Every new or changed case was traced by hand against the Studio source.

WAITING ON AIDEN:
- None

FIX ORDER: #1 (the doc patch) must land before roblox-playtester runs Test 6. No code fix is pending.

VERDICT: PASS
