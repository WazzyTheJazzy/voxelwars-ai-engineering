=== SCRIPTER REPORT ===
Cycle: 5
Studio: be87d6ba-5fed-4ac1-bb26-b39699f84a8d (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-005/luau-scripter.md
Architecture: gamemaster/architecture.md
Mode: C complex feature
Task: M1 guide round, step 2: build the client-only tutorial guide (Balance/Content rows, GuideRules, GuideLayer tree plus the ReturnButton move for #17, GuideView, HudController hooks plus the finder bob for #6).

SCRIPTS CREATED:
- ReplicatedStorage.Shared.GuideRules (ModuleScript, 446 lines) — the guide's pure rules: resolve (Off/Wait/World/Button, first match wins), key, rudderCoach, isOnScreen, edgePlacement, bounce, validate, FLOWS, Kind. Requires only Balance and Content; touches no service, instance or clock.
- StarterGui.ShipHud.GuideView (ModuleScript, 1297 lines) — the client half: tag caches (Gangplank, CourseGate, Buoy, Berth), the HullRoot-local centres read once per ship, the snapshot (Guide.RefreshHz Heartbeat tick plus immediate refresh on the listed attributes, CharacterAdded and refresh()), cue application, BindToRenderStep("HoldFastGuide", Camera+1) drawing while a World or Button cue shows, and the GuideLayer debug attributes. Fires nothing; writes only the guide elements.

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.Config.Balance (ModuleScript, 164 -> 226 lines) — Ui.MarkerBobScale 0.2 and Ui.MarkerBobSeconds 0.45 (#6); the Guide table (43 keys, the architecture's Config values). Every existing row byte-identical. [rewrite]
- ReplicatedStorage.Shared.Config.Content (ModuleScript, 120 -> 182 lines) — TutorialStep type gains Guide: string; rows 1-8 take Board, Helm, Sail, Steer, Walk, Anchor, Overboard, Steer; new GuideButton type, GuideButtons (8 rows), GuideGlyphs, GuideButtonIndex. Existing rows keep every value; six single-line rows reflowed by StyLua after gaining Guide. [rewrite]
- StarterGui.ShipHud.HudController (LocalScript, 644 -> 763 lines) — pcall-loaded GuideView (FindFirstChild; missing or throwing: one warn, HUD unchanged); GuideView.start({hud, getOwnShip, getActionPromptName, getRaisingUntil, onActiveChanged}) after wiring; refresh when _actionPrompt changes and when ReturnButton.Visible changes; the AnchorRaising raise window after onUiNotify's range check (_raisingUntil = now + Anchor.RaiseSeconds + Guide.RaiseSlackSeconds); refreshMarker sets OwnShipMarker.Enabled = not aboard and not _guideActive; the #6 finder bob (MarkerArrow Size (1, 1-MarkerBobScale), Position (0,0,MarkerBobScale,0), one looping Sine InOut TweenService tween to (0,0,0,0), skipped under ReducedMotionEnabled read in pcall). Only two existing lines changed: the Enabled line and one header comment line. [rewrite]

REMOTES:
- None

INTERFACE CONTRACT:
- Attributes: GuideCue (string), GuideStep (number, 0 when Off), GuideFlow (string, "" when Off), GuideKey (string), GuideMode (string: Off, Wait, OnTarget, Edge, Hidden, Button), GuideWorldPoint (Vector3, removed when there is no world point), GuideShipLocal (Vector3, ship targets and the jump point only) set by StarterGui.ShipHud.GuideView on PlayerGui.ShipHud.GuideLayer (client-local), read by the PLAY-TEST WALKTHROUGH Guide snippet
- Attributes read only (never written by the guide): player TutorialStep, TutorialComplete, AboardShipId, AtHelm, InWater, CourseGate, CourseComplete; ship AnchorDown, SailNotch, RudderNotch, Speed, NextGateRelDeg, NextGateBearingDeg, BerthIndex; tags Gangplank, CourseGate, Buoy, Berth
- Module contract: HudController -> GuideView.start(deps) once, GuideView.refresh() on demand; deps = { hud, getOwnShip, getActionPromptName, getRaisingUntil, onActiveChanged(active) }
- One writer: HudController owns OwnShipMarker, MarkerArrow and every ShipHud button property; GuideView owns TargetMarker, EdgeArrow, EdgeGlyph, GuidePointer, KeyCap, GuideHalo, HaloStroke (incl. the Parent of GuidePointer and GuideHalo) and the GuideLayer attributes
- Config keys: Balance.Ui.MarkerBobScale = 0.2, Balance.Ui.MarkerBobSeconds = 0.45
- Config keys: Balance.Guide.Enabled = true, RefreshHz = 5, AttributeHz = 5, MarkerLiftStuds = 5, WaterMarkerLiftStuds = 2, GateMarkerLiftStuds = 8, GateFallbackLeadStuds = 150, GateHideStuds = 30, JumpOutStuds = 5, JumpAftStuds = 3, PierAvoidStuds = 40, ArriveStuds = 5, MarkerHideStuds = 4, StalledSeconds = 3, PinSpeed = 1.5, PinSeconds = 2, PinClearSpeed = 6, PinBuoyStuds = 40, SteerTurnDeg = 20, SteerCenterDeg = 5, HintHoldSeconds = 0.8, RaiseSlackSeconds = 0.5, NearClipStuds = 0.5, SideHysteresisStuds = 2, OnScreenMargin = 0.04, OnScreenHysteresis = 0.02, EdgeMinX = 0.06, EdgeMaxX = 0.94, EdgeMinY = 0.30, EdgeMaxY = 0.60, EdgeNotchMaxX = 0.30, EdgeNotchMaxY = 0.46, EdgeBehindY = 0.5, BobScale = 0.02, BobPeriodSeconds = 0.9, EdgeNudgeScale = 0.012, PointerScale = 0.5, PointerGapScale = 0.05, PointerBobScale = 0.15, HaloStrokeMinPx = 2, HaloStrokeMaxPx = 5, HaloPulseSeconds = 1.0, ShowKeyCaps = true
- Content: TutorialSteps[].Guide; GuideButtons {Id, Side, Command?} = ActionButton Top, ReturnButton Top, AnchorButton Top AnchorToggle, SailUpButton Top SailUp, LeaveHelmButton Bottom LeaveHelm, RudderLeftButton/RudderCenterButton/RudderRightButton AboveRow with their commands; GuideGlyphs {Marker ▼, Edge ▲, Top ▼, Bottom ▲, AboveRow ▼}; GuideButtonIndex
- Authority: the server owns all progress (TutorialService), the course (CourseService), AboardShipId/InWater (BoardingService) and every ship attribute. The guide is presentation only: no remote, no server-visible write, no replicated attribute.

INSTANCES CREATED:
- StarterGui.ShipHud.GuideLayer (Frame) — guide overlay: Pos (0,0) Size (1,1), BackgroundTransparency 1, Active false, Interactable false, ZIndex 5
- StarterGui.ShipHud.GuideLayer.TargetMarker (TextLabel) — "▼", Size (0.08,0.08) RelativeYY, AnchorPoint (0.5,1), Visible false
- StarterGui.ShipHud.GuideLayer.TargetMarker.MinSize (UISizeConstraint) — MinSize 36x36
- StarterGui.ShipHud.GuideLayer.EdgeArrow (Frame) — Size (0.09,0.09) RelativeYY, AnchorPoint (0.5,0.5), BackgroundTransparency 1, Visible false
- StarterGui.ShipHud.GuideLayer.EdgeArrow.MinSize (UISizeConstraint) — MinSize 40x40
- StarterGui.ShipHud.GuideLayer.EdgeArrow.EdgeDisc (Frame) — Size (1,1), #3A3F45 at 0.35
- StarterGui.ShipHud.GuideLayer.EdgeArrow.EdgeDisc.UICorner (UICorner) — (0.5, 0)
- StarterGui.ShipHud.GuideLayer.EdgeArrow.EdgeGlyph (TextLabel) — "▲", Pos (0.15,0.15) Size (0.7,0.7), ZIndex 2
- StarterGui.ShipHud.GuideLayer.GuidePointer (TextLabel) — "▼", Size (0.5,0.5), AnchorPoint (0.5,1), Visible false (runtime parent: the target button)
- StarterGui.ShipHud.GuideLayer.GuidePointer.UIAspectRatioConstraint (UIAspectRatioConstraint) — 1, DominantAxis Height
- StarterGui.ShipHud.GuideLayer.GuidePointer.MinSize (UISizeConstraint) — MinSize 32x32
- StarterGui.ShipHud.GuideLayer.GuidePointer.KeyCap (TextLabel) — AnchorPoint (1,0.5), Pos (-0.05,0,0.5,0), Size (1.6,0.6), #3A3F45 with #F2EBDD text, Visible false
- StarterGui.ShipHud.GuideLayer.GuideHalo (Frame) — Pos (0,0) Size (1,1), BackgroundTransparency 1, Visible false (runtime parent: the target button)
- StarterGui.ShipHud.GuideLayer.GuideHalo.HaloCorner (UICorner) — 12 px
- StarterGui.ShipHud.GuideLayer.GuideHalo.HaloStroke (UIStroke) — Border, #FFB43B, Thickness 2
- Properties changed (not created): StarterGui.ShipHud.ReturnButton Position (0.61,0.62) Size (0.16,0.13) (#17); StarterGui.OwnShipMarker.MarkerArrow at rest Size (1,0.8) Position (0,0,0.2,0) (#6, the same values HudController writes at start)
- Readable defaults on every guide label: GothamBold, TextScaled, #FFB43B text, #23262A stroke, Active false, Interactable false. No UITextSizeConstraint (ui-designer's pass).

ASSETS USED:
- None

SCHEMA MODULE: N/A

FIXES APPLIED:
- N/A

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
  Byte count and Adler-32 of each Studio Source equal the StyLua/Selene-checked local copy: Balance 7343 B 1218188209, Content 5626 B 3208840970, GuideRules 13548 B 1034217049, GuideView 40042 B 938664621, HudController 24630 B 1622817483. Tails read with script_read (GuideView 1280-1292 ends "return table.freeze(GuideView)"; HudController 752-763 ends "startGuide(hud)"). All 18 scripts start with --!strict. The 13 scripts I did not touch (every server script, ShipMath, VoxelParts, UIAnimations, DeckFollow, ShipVisuals) have byte counts and checksums identical to the committed gamemaster/src-mirror.
- [x] Remote cross-reference: every client fire has a server handler with the same payload; every handler has a caller (R1)
  No remote added or changed (ReplicatedStorage.Remotes still Helm_Command, Ship_ReturnRequest, Ui_Notify). script_grep "FireServer" = the two existing HudController calls only; GuideView fires nothing.
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 0
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3)
  No new server handler. The new client branch in onUiNotify sits after the existing typeof, integer and range checks.
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = N/A
  No DataStore code (M1 is session-only).
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2)
  Remaining literals are geometry/API constants named in code (HALF 0.5, UNSET -1, render priority +1, BOB_REPEAT_FOREVER -1, EPSILON, turn degrees). grep of the new code for wait(/spawn(/delay(/loadstring/TODO/_G/InvokeClient/rbxassetid/SetAsync: none.
- [x] Instances proved with search_game_tree / inspect_instance
  execute_luau tree dump of StarterGui.ShipHud.GuideLayer: 15 instances with the ClassNames, Scale sizes, anchors, Visible false, Active false and Interactable false listed above; 0 TextBox under StarterGui; ReturnButton (0.61,0.62)/(0.16,0.13); MarkerArrow (1,0.8)/(0,0.2); Workspace still 156 BaseParts; ServerStorage.AgentHelpers absent; no temporary instance left.
- [x] get_console_output clean (or: 4 lines, listed under ISSUES)
  Both play-session consoles were empty (no GuideView or ShipHud warning, no error). The Edit log holds 4 lines my own probes caused (issue #2).
- [x] GuideRules check chunk (architecture Build Order) returns "0 failed"; GuideRules.validate() returns an empty list
  Run in Edit against a fresh clone of GuideRules plus clones of Balance and Content (the Edit VM caches the pre-edit modules), then the clones were destroyed. Extra probes: NaN step -> Off; isOnScreen hysteresis; FLOWS = Board,Helm,Sail,Steer,Walk,Anchor,Overboard.
- [x] StyLua --check and Selene (gamemaster/stylua.toml, selene.toml, std roblox) clean on an exact local copy of the whole script tree (the 5 changed files plus the 13 unchanged mirror files)
- [x] Nothing looked up or allocated per frame; the render step is unbound when the guide stops
  The render path reads cached parts and cached GuideLayer geometry only; properties are written on change; GuideRules.edgePlacement allocates nothing. UnbindFromRenderStep runs whenever the cue leaves World/Button; the Heartbeat tick disconnects on Off; the listeners stay to re-arm.
- [x] Short client boot and cue check in play (Studio stopped afterwards; get_studio_state = Edit)
  Transports used: client CFrame moves of my own character, a server HelmSeat:Sit, and Helm_Command fired by Content index (the HelmPanel's path). Seen: spawn World:Gangplank, GuideWorldPoint (-11.5, 9.5, 200), finder off; on the plank World:BoardPoint, GuideShipLocal (0, 13.5, 5); aboard step 2 World:HelmPedestal, GuideShipLocal (0, 14.5, 27); beach Button:ReturnButton with pointer and halo inside ReturnButton at (0.5,-0.05); seated step 3 Button:AnchorButton key R, KeyCap "R"; after AnchorToggle Button:SailUpButton key W within 0.5 s (the AnchorRaising window); after SailUp Wait; anchor up step 4 World:LaneExit; past the lane Button:RudderRightButton key D at rel +31.8 with the AboveRow pointer at y -0.4786; step 5 at the helm Button:LeaveHelmButton, then Button:RudderCenterButton with the rudder over.

ISSUES:
#1 [MEDIUM]: This Studio's play client draws no frames, so render-driven guide checks cannot pass here
Location: Studio be87d6ba-5fed-4ac1-bb26-b39699f84a8d, play session, Client datamodel
Expected: RunService.RenderStepped about 60 per second, tweens advancing   Actual: RenderStepped 0 and a BindToRenderStep probe 0 in 1 s while Heartbeat fired 60; a 0.5 s NumberValue tween stayed at 0.000 with PlaybackState Playing; CurrentCamera stayed at (0, 8.1, 5.2). In the same session the Berth1 BoardPrompt never showed with the root 8.7 studs from the bollard (likely the same cause, unverified).
Impact: GuideMode stays Hidden for World cues, TargetMarker/EdgeArrow never move, the projection check, pointer bob and halo pulse cannot be observed, and bug #6's "arrowY differs across three reads" fails (MarkerArrow rests at 0.2). Cues, keys, pointer/halo parents, GuideWorldPoint and GuideShipLocal do not depend on frames and read correctly (verified above). A real player's client renders, so this is a test-environment limit, not a game fault.
Fix: Game Master — before step 6, make the Studio viewport render during play (Studio window visible and not minimised on the unattended machine) and confirm RenderStepped > 0 from the Client; otherwise architect — mark the render-dependent Guide checks "not testable while RenderStepped = 0" so the computer-player does not file them.

#2 [LOW]: Edit-mode output log holds lines my compile probes caused
Location: Studio Edit output log
Expected: no lines from this cycle   Actual: "ServerStorage._ScripterCompileProbe.GuideView_Probe:146: attempt to index nil with 'MarkerLiftStuds'" (twice: the Edit VM's cached pre-edit Balance, the known gotcha; it proves GuideView compiled), "Infinite yield possible on 'Players.Partydude896:WaitForChild("PlayerGui")'" (HudController_Probe: Edit has a LocalPlayer but no PlayerGui; it proves HudController compiled), and "StreamingMinRadius is not a valid member of Workspace" (a property probe of mine)
Impact: none on the game. The probe instances are destroyed; one probe thread stays parked on that WaitForChild in the Edit plugin VM until Studio restarts, and its script no longer exists. A reader of the Edit log could mistake these lines for faults.
Fix: roblox-playtester — ignore these four lines; nothing to change in the place.

#3 [LOW]: As-built details that differ from the letter of the spec (for the architect to fold in)
Location: StarterGui.ShipHud.GuideView, StarterGui.ShipHud.HudController, ReplicatedStorage.Shared.GuideRules
Expected: the spec as written   Actual: (a) GuideWorldPoint and GuideShipLocal are written from the snapshot tick at Guide.AttributeHz, not from the render step, so they read the same whether or not the client draws frames (see #1); GuideMode and all drawing stay in the render step. (b) HudController finds GuideView with FindFirstChild instead of WaitForChild: the ScreenGui is cloned whole, and a missing module now warns once instead of yielding forever (the spec's own edge case). (c) onActiveChanged is called when the active state flips, not on every cue change (same effect: refreshMarker is idempotent). (d) validate() also reports a GuideButtons Side or a Marker/Edge glyph missing from GuideGlyphs (empty today). (e) The edge nudge never enters the chat notch: a nudged point that would land inside it slides onto the notch boundary, so Edge reads stay inside the walkthrough's bounds. (f) Every guide GuiObject is also Interactable false; MarkerArrow's stored Edit values are the at-rest (1,0.8)/(0,0.2).
Impact: none for the player; the document and the code should agree.
Fix: architect — record (a)-(f) as built in the cycle-5 sections.

WAITING ON AIDEN:
- None

TOTAL: 5 scripts, 2914 lines
READY FOR REVIEW
