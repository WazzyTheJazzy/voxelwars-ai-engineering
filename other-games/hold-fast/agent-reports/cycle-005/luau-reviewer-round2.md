=== REVIEW REPORT ===
Cycle: 5
Studio: be87d6ba-5fed-4ac1-bb26-b39699f84a8d (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-005/luau-reviewer-round2.md
Architecture: gamemaster/architecture.md (the fix list F1-F8 is the contract where the document is behind; a doc patch is running in parallel)
Task: review round 2 of cycle 5, the tutorial guide fix round F1-F8 (GuideRules, GuideView, HudController, Balance, StarterGui.ScreenOrientation), with a hunt for regressions
Scope: MEDIUM — 4 scripts read in full (2868 lines: GuideRules 452, GuideView 1391, HudController 795, Balance 230), each also diffed line by line against the round-1 source (scratchpad mirror5a); 11 integration points checked (TutorialService.OverboardReturn and its tick, the BoardingService InWater writer, the architecture steering chunk, the architecture GuideRules check chunk, the ShipHud geometry, StarterGui.ScreenOrientation, berth streaming for the client-side moored flag, the FireServer sites, the MarkerArrow writers, the GuideView requirers, Content.TutorialSteps flows); out of scope: the 14 unchanged scripts, whose Studio djb2 hashes equal the manifest and the round-1 reviewed sources
Completeness: every in-scope script read to its last line. The Studio djb2 hash and byte count of all 18 scripts equal gamemaster/src-mirror/.mirror-manifest.json (at 2026-09-26T01:14:40Z). The tails were confirmed with script_read: GuideView 1391 "return table.freeze(GuideView)" and HudController 795 "task.defer(startGuide, hud)".
Play session: none (get_studio_state: Edit only)

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- Source: the "Mirror/gate this round" text. remote-audit, exploit-lint, content-lint, selene and stylua each report 0 findings, and schema-guard is skipped. Blocking 0. The mirror is complete, 18/18.

ISSUES: 0 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 0)

KID SAFETY:
- Paid grants: no purchases in place (script_grep "PurchaseFinished": 0 hits)
- ProcessReceipt count: 0, no products sold (script_grep "ProcessReceipt": 0 hits)
- PolicyService: not applicable, no paid random items and no trading
- Free text between players: none. The place has 0 TextBoxes (Edit scan of every instance). The guide shows glyphs and HelmCommands key names only.
- Client-supplied amount/reward/position/outcome: none. No remote was added or changed. The only FireServer sites are HudController 320 (Helm_Command with a Content row index) and 771 (Ship_ReturnRequest with no arguments).

VERIFIED CORRECT:
- Fix round (each fix checked against the fix list and the round-1 blocks):
  - F1 (pin recovery):
    - GuideRules 216-222 is block A verbatim.
    - GuideView 230, 424, 534-569 and 605-658 are blocks B, C, D and E verbatim.
    - `_pinDirection` is decided once, in the tick where the pin starts (640-644). It is cleared when the pin clears (626-629) and in clearShip (422-425). Nothing else writes it.
    - Traced by hand: step 4 (Steer) and step 5 (Walk), pinned with the rudder at -2 and +2 and no pinTurn, both return Wait. The architecture's pinned case with pinTurn RudderLeft still returns Button:RudderLeftButton.
    - One difference from the steering chunk is intended: the chunk decides again after its 5 s RECOVER_SECONDS, but the guide holds the pin until Speed reaches PinClearSpeed. A hull at MinTurnFactor keeps turning, so the pin frees.
  - F2 (the guide never blocks the HUD):
    - GuideView 40-80 checks all 5 modules with FindFirstChild. If one is missing, the view returns a frozen stub: start warns once and refresh does nothing.
    - The WaitForChild chains (83-89) run only after that check passes. No other top-level statement in GuideView yields.
    - HudController 151 starts guideView as nil. startGuide (721-755) waits for game.Loaded, loads through pcall(require), runs start in pcall, and sets guideView only when start succeeds.
    - `task.defer(startGuide, hud)` is the last line (795), after all the wiring on 759-794. refreshGuide does nothing until the guide has started.
    - If the stub loads or start fails, _guideActive stays false, so the ship finder still shows.
  - F3 (finder bob): HudController 672-717 is the round-1 #2 block verbatim. MarkerArrow is written only by HudController (691, 704, 711, 712).
  - F4 (edge track):
    - Balance 203-204 sets EdgeMinY 0.33 and EdgeMaxY 0.55.
    - placeEdge (GuideView 1038-1053) rotates only EdgeGlyph, so the EdgeArrow box stays upright at 0.09 of the GuideLayer height. Its extent is 0.273-0.607, clear of the Toast (0.19-0.25) and of the ActionButton/ReturnButton band (top 0.62).
    - Caveat: EdgeArrow has MinSize 40 px. Below a GuideLayer height of 345 px its half height exceeds 0.045, and at 320 px the bottom reaches 0.6245, about 1.4 px into the band. The arrow is Active false, so no click is blocked. Not raised as an issue.
    - All 6 edge cases traced with the new rows: (0.06,0.5,-90), (0.94,0.5,90), (0.5,0.55,180), (0.5,0.33,0), (0.3,0.38,-59.04) and (0.06,0.5,-90).
    - No edge arrow shows at the helm (placeWorldCue 1088-1090), so the right-edge track never covers AnchorButton or LeaveHelmButton (x 0.86-0.98).
  - F5 (orientation): StarterGui.ScreenOrientation reads Enum.ScreenOrientation.LandscapeSensor. script_grep "ScreenOrientation" finds 0 hits, so no script overrides it.
  - F6 (KeyCap follows input):
    - applyKeyCap (GuideView 860-877) writes KeyCap Text, KeyCap Visible and GuideKey on change only.
    - placePointer sets `_pointerCommand` and applies the cap (923-924). parkPointer clears it (833).
    - The PreferredInput changed signal is connected inside pcall, with LastInputTypeChanged as the fallback (1359-1364). This is under start's once-only guard (1324-1326).
    - GuideView is still the only writer of KeyCap and GuideKey.
  - F7 (BoardPrompt only while moored):
    - GuideRules 177-180 implements the rule. The architecture chunk's base snapshot has moored = true, so the existing BoardPrompt case still returns ActionButton.
    - Traced: an unmoored BoardPrompt returns World:LadderPort, or Button:ReturnButton when the rescue shows. A ClimbPrompt that is unmoored and in the water returns Button:ActionButton.
    - The client's moored flag needs Berth<i>.ShipPivot streamed in. StreamingEnabled is true, and on all 4 berths the pivot is 17.7 studs from the Bollard that carries the BoardPrompt, so it is present whenever that prompt can show.
  - F8 (overboard latch):
    - The new row is Balance 181 (OverboardLatchSeconds 0.5). It is in REQUIRED_GUIDE_KEYS (GuideRules 103).
    - `_inWaterSince` is declared at GuideView 226, reset on a step change (751), and latched only after a 0.5 s hold (778-788).
    - TutorialService.OverboardReturn (124-130) samples InWater on ticks at least 0.25 s apart (161-166), so a 0.5 s hold always contains a server sample. BoardingService writes InWater (230).
    - The in-water ladder cue keeps the GuideView tick running at RefreshHz 5, so the latch is evaluated.
- Security: no handler changed. GuideView fires nothing, and its SetAttribute calls target only GuideLayer (327-332, 827-828, 1122, 1129), which is client-local.
- Data: no DataStore and no schema in scope.
- Memory and lifecycle:
  - New connections are made once each: GuideView's PreferredInput or LastInputTypeChanged under start's guard, and HudController's ReducedMotionEnabled in startFinderBob (called once, at 794).
  - At most one `_finderBob` tween exists: it is cancelled before the reference is dropped.
  - The new state is scalars only (`_pinDirection`, `_inWaterSince`, `_pointerCommand`), each reset on its clear path. No new player-keyed table.
- Cross-system:
  - GuideView is required only by HudController (script_grep).
  - Content step 4 is Steer and step 5 is Walk, as the check cases assume.
  - The GuideButtons, HelmCommands and Balance.Guide keys are unchanged apart from the new row.
  - ServerStorage.AgentHelpers is absent.
- Conventions:
  - All 18 scripts have --!strict on line 1.
  - The new tunable is in Balance, and no magic number was added.
  - No wait, spawn, delay or Instance.new was added. Names are descriptive.
- Not confirmed (for roblox-playtester Test 8 and computer-player):
  - The HUD boots with no GuideView warning, and GuideLayer.GuideCue is set after the deferred start.
  - A pinned bow with the rudder hard over reads cue=Wait until Speed reaches 6.
  - The KeyCap changes when switching between keyboard and gamepad or touch.
  - Toggling Reduced Motion stops and restarts the MarkerArrow bob.
  - A phone stays in landscape.
  - Still open from round 1:
    - click-through under the halo on ActionButton, AnchorButton, LeaveHelmButton and SailUpButton;
    - the Edge bounds on a rendering client;
    - the step-2 gangplank-to-deck flicker.
  - The architecture text lag (scripter issue #1, and the architect part of round-1 #1) belongs to the parallel doc patch. Code and architecture diverge only there.

WAITING ON AIDEN:
- None

FIX ORDER: n/a

VERDICT: PASS
