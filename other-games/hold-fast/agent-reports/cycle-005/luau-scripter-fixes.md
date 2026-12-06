=== SCRIPTER REPORT ===
Cycle: 5
Studio: be87d6ba-5fed-4ac1-bb26-b39699f84a8d (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-005/luau-scripter-fixes.md
Architecture: gamemaster/architecture.md (cycle-5 revision) + gamemaster/reports/cycle-005/luau-reviewer.md (NEEDS FIXES)
Mode: B targeted fixes
Task: cycle-5 fix round F1-F8 (pin ping-pong, guide never blocks the HUD, live reduced-motion finder bob, edge track Y, landscape-only orientation, KeyCap follows input, moored-only BoardPrompt cue, overboard latch)

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.Config.Balance (ModuleScript, 225 -> 230 lines) — Guide.EdgeMinY 0.30 -> 0.33, Guide.EdgeMaxY 0.60 -> 0.55 (F4); new row Guide.OverboardLatchSeconds = 0.5 (F8) [surgical]
- ReplicatedStorage.Shared.GuideRules (ModuleScript, 445 -> 452 lines) — reviewer block A in resolveAtHelm (F1); resolveOffShip: BoardPrompt -> ActionButton only while moored, ClimbPrompt always (F7); "OverboardLatchSeconds" added to REQUIRED_GUIDE_KEYS; sawWater comment (F8) [rewrite]
- StarterGui.ShipHud.GuideView (ModuleScript, 1296 -> 1391 lines) — reviewer blocks B-E: _pinDirection decided once per pin, cleared in clearShip and when the pin clears, pinDirectionFor + pinTurnFor(turn, notch) (F1); top level never yields: FindFirstChild check of Shared.Config.Balance/Content, GuideRules, ShipMath, VoxelParts, else the module is a frozen stub whose start warns once and returns (F2); applyKeyCap + _pointerCommand, re-applied on UserInputService PreferredInput changed (pcall), fallback LastInputTypeChanged (F6); sawWater latches after InWater holds OverboardLatchSeconds, _inWaterSince reset on step change and when not in water (F8) [rewrite]
- StarterGui.ShipHud.HudController (LocalScript, 762 -> 795 lines) — GuideView no longer required at the top: guideView starts nil; startGuide (waits game.Loaded if needed, loadGuideView, pcall start, sets guideView only on success) runs via task.defer(startGuide, hud) as the last line after all wiring (F2); reviewer's startFinderBob replacement: _finderBob tween, reducedMotionOn, applyFinderBob on GuiService ReducedMotionEnabled change (F3) [rewrite]

REMOTES:
- None (no remote added, changed or removed; GuideView fires nothing; HudController's only fires are unchanged: Helm_Command(commandIndex) and Ship_ReturnRequest())

INTERFACE CONTRACT: (modes C and E; "- N/A" otherwise)
- N/A

INSTANCES CREATED: (non-script instances; "- None" if none)
- None (check clones were never parented into the DataModel and were destroyed; one property changed: StarterGui.ScreenOrientation, see F5)

ASSETS USED:
- None

SCHEMA MODULE: N/A

FIXES APPLIED: (mode B; "- N/A" otherwise)
- #F1 [MEDIUM] ReplicatedStorage.Shared.GuideRules + StarterGui.ShipHud.GuideView — reviewer blocks A-E pasted as given: while pinned resolveAtHelm returns the latched turn-away cue or Wait (never centre/counter-turn); the direction is decided once when a pin starts (_pinDirection), cleared in clearShip and at PinClearSpeed/not sailing — VERIFIED: Studio Source hash equals the linted local file; check chunk cases `h({step=4,...,pinned=true,rudderNotch=-2,hint="RudderCenter"}) -> Wait` and `h({step=5,...,pinned=true,rudderNotch=2}) -> Wait` pass; old `pinTurnFor(ship, hullRoot` absent (script_grep pinTurnFor%( : only the new 2-arg definition and its one call)
- #F2 [MEDIUM] StarterGui.ShipHud.GuideView + HudController — GuideView top level has no WaitForChild on an absent child (FindFirstChild check first, stub return if any of the 5 modules is missing); HudController loads and starts the view only in task.defer(startGuide, hud) after every wire — VERIFIED: tail of HudController is `startFinderBob()` / `task.defer(startGuide, hud)`; `local guideView = loadGuideView(hud)` absent (loadGuideView called only inside startGuide, line 653); Edit clone test with an empty stand-in ReplicatedStorage returned a frozen stub table, start warned once ("GuideView: ReplicatedStorage is missing Shared.Config.Balance, ... ; no tutorial guide"), refresh no-op; a clone wired to fresh module clones loaded the real path to a frozen table with start/refresh
- #F3 [LOW] StarterGui.ShipHud.HudController — reviewer's startFinderBob replacement pasted as given; HudController stays the only writer of MarkerArrow (Size, Position, the tween) — VERIFIED: Source hash match; ReducedMotionEnabled change connected inside pcall
- #F4 [LOW] ReplicatedStorage.Shared.Config.Balance — Guide.EdgeMinY = 0.33, EdgeMaxY = 0.55 (EdgeArrow Size (0.09,0.09) scale, anchor 0.5: extent 0.33-0.045-0.012 = 0.273 .. 0.55+0.045+0.012 = 0.607; Toast bottom 0.25, ActionButton/ReturnButton top 0.62, read from Studio); notch rules and EdgeBehindY 0.5 unchanged — VERIFIED: clone require reads EdgeMinY=0.33 EdgeMaxY=0.55; edge cases 3 and 4 give y 0.55 and 0.33; edge case 5 (the notch) still (0.30, 0.38, -59.04)
- #F5 [LOW] StarterGui.ScreenOrientation — Sensor -> LandscapeSensor — VERIFIED: execute_luau read-back `Enum.ScreenOrientation.LandscapeSensor`; script_grep ScreenOrientation: no script overrides it
- #F6 [LOW] StarterGui.ShipHud.GuideView — KeyCap Text/Visible and the GuideKey attribute come from applyKeyCap (writes on change only), called by placePointer and by the PreferredInput changed signal (LastInputTypeChanged when the property is absent) while a Button cue with a Command shows; parkPointer clears _pointerCommand — VERIFIED: Source hash match; GuideView remains the only writer of KeyCap/GuideKey
- #F7 [LOW] ReplicatedStorage.Shared.GuideRules — `prompt == CLIMB_PROMPT or (prompt == BOARD_PROMPT and s.moored)` -> ActionButton; an unmoored BoardPrompt falls through to ReturnButton, then World nearLadder — VERIFIED: new cases `{actionPrompt="BoardPrompt", moored=false} -> World:LadderPort`, `+ returnShown -> Button:ReturnButton`, `{actionPrompt="ClimbPrompt", moored=false, inWater=true} -> Button:ActionButton` pass; the old moored BoardPrompt case still gives Button:ActionButton
- #F8 [LOW] Balance + GuideRules + GuideView — Guide.OverboardLatchSeconds = 0.5 (two TutorialService 4 Hz ticks; TutorialService.OverboardReturn samples InWater); GuideView sets _sawWater only after InWater has stayed true that long during the Overboard flow; key added to REQUIRED_GUIDE_KEYS — VERIFIED: validate() returns 0 problems with the new key; script_grep OverboardLatchSeconds: Balance 175, GuideRules 19/93, GuideView 711/715

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
  (each write compared by byte count, line count and a polynomial hash against the local copy: Balance 7760 B / 1343411074, GuideRules 14058 B / 911950957, GuideView 43470 B / 15223895, HudController 25798 B / 396140593; the chunked writes also matched the prefix hash after every chunk; head and last 10 lines read back)
- [x] Remote cross-reference: every client fire has a server handler with the same payload; every handler has a caller (R1)
  (no remote touched; script_grep FireServer: only HudController 284 Helm_Command and 696 Ship_ReturnRequest, both unchanged)
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 0
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3)
  (no server handler changed; onUiNotify keeps its typeof, integer and range checks)
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = N/A
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2)
  (new tunables: Guide.OverboardLatchSeconds, EdgeMinY/EdgeMaxY; scan of the 4 scripts for wait(/spawn(/delay(/loadstring/TODO/FIXME/InvokeServer/SetAsync/_G: none)
- [x] Instances proved with search_game_tree / inspect_instance
  (no instance created; StarterGui.ScreenOrientation and the EdgeArrow/Toast/ActionButton/ReturnButton geometry read with execute_luau)
- [x] get_console_output clean (or: 3 lines, listed under ISSUES)
  (3 lines, none a defect: the stub warning from my stand-in clone test; "GuideView:197: attempt to index nil with 'MarkerLiftStuds'" from requiring a GuideView clone against the Edit VM's cached pre-cycle-5 Balance (the known module-cache gotcha; the same clone with fresh module clones loads cleanly); "AssistantCommand:9: attempt to iterate over a nil value" predates this run, and none of my chunks returned an error)
- [x] StyLua --check and Selene (std roblox, gamemaster/stylua.toml + selene.toml, vendored binaries) on the 4 edited files plus Content: exit 0, 0 findings (L1/L2/F1 clean)
- [x] GuideRules check chunk against clones of GuideRules/Balance/Content (unparented, destroyed): "45 cases, 0 failed | validate: 0 problems" (the architecture's 29 resolve, 6 coach and 6 edge cases with edge 3/4 expectations moved to 0.55/0.33, plus 2 reviewer cases and 3 F7 cases)
- [x] Studio left in Edit (get_studio_state: Edit only); no play session started; nothing saved or published
- [ ] Runtime behaviour in a play session
  Not run by me (my role is static). For roblox-playtester Test 8 / computer-player: the HUD boots with no GuideView warning and GuideLayer.GuideCue is set after the deferred start; a pinned bow with the rudder hard over reads cue=Wait until Speed 6; KeyCap changes when switching keyboard <-> gamepad/touch; toggling Reduced Motion stops/starts the MarkerArrow bob; phones stay landscape.

ISSUES:
#1 [LOW]: Architecture text lags the as-built fixes
Location: gamemaster/architecture.md (HudController hooks ~753-760, GuideRules resolve steps 2-3 ~788-806, GuideView pinTurn/sawWater ~853-856 and KeyCap ~875, Config rows ~1195-1200, GuideRules check chunk ~2329-2378)
Expected: the blueprint matches the build   Actual: it still shows the pre-fix rules
Impact: none for players; the next playtester/architect run would test the old edge expectations (edge 3 y 0.6, edge 4 y 0.3 now fail by design)
Fix: architect — record: HudController loads GuideView only in task.defer(startGuide, hud) after all wiring (waits game.Loaded; guideView set after a successful start); GuideView's top level checks its 5 modules with FindFirstChild and loads as a warn-once stub if one is missing; resolve step 2: ActionButton for ClimbPrompt, or BoardPrompt only while moored; resolve step 3: while pinned, the pinTurn button or Wait (never a later cue); pinTurn direction decided once per pin (_pinDirection); sawWater latches after InWater holds Guide.OverboardLatchSeconds (0.5, new Balance row); KeyCap/GuideKey refresh on PreferredInput change (fallback LastInputTypeChanged); finder bob follows ReducedMotionEnabled live; Guide.EdgeMinY/EdgeMaxY 0.33/0.55; StarterGui.ScreenOrientation LandscapeSensor; check chunk: edge 3 -> (0.5, 0.55, 180), edge 4 -> (0.5, 0.33, 0), plus the two reviewer pin cases and the three F7 cases listed under FIXES APPLIED; step-5 row of the per-step GuideCue table: "or Wait with the rudder hard over during a pin".

WAITING ON AIDEN:
- None

TOTAL: 4 scripts, 2868 lines
READY FOR REVIEW
