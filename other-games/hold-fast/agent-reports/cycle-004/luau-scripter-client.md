=== SCRIPTER REPORT ===
Cycle: 4
Studio: be87d6ba-5fed-4ac1-bb26-b39699f84a8d (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-004/luau-scripter-client.md
Architecture: gamemaster/architecture.md
Mode: A full build
Task: Build Order luau-scripter step 6 for Hold Fast M1 "Sail": the ShipHud ScreenGui structure and its HudController, then DeckFollow and ShipVisuals (client pass B; [M1] only).

SCRIPTS CREATED:
- StarterGui.ShipHud.HudController (LocalScript, 643 lines) — wires the UI Brief: TutorialPanel (TutorialStep/TutorialComplete, icon + hint + "s/8"), CompassBar (HeadingDeg, Speed, GateArrow.Rotation = NextGateRelDeg) while aboard your ship, Ui_Notify toasts (index typeof/integer/range-checked, {arg}/{gates}/{steps} replaced as plain text), HelmPanel while AtHelm with ContextActionService binds W/S/A/D/C/R at High priority that sink input (Space/LeaveHelm never bound; unbound when AtHelm clears), the 7 HelmPanel buttons firing Remotes.Helm_Command:FireServer(commandIndex), ReturnButton under the server's rule firing Remotes.Ship_ReturnRequest:FireServer(), ActionButton mirroring the nearest shown ProximityPrompt (InputHoldBegin, InputHoldEnd after HoldDuration + Ui.ActionHoldPad), the OwnerOnly prompt filter (client-only prompt.Enabled; berth prompts by BerthIndex, ship prompts by ShipId == "Ship_<UserId>" or CrewShipId; only prompts it disabled are ever re-enabled), and the OwnShipMarker adorned to your ship's MastFlag
- StarterPlayer.StarterPlayerScripts.DeckFollow (LocalScript, 120 lines) — the IdleLock assist on RunService.PreSimulation: FollowMode "IdleLock", Humanoid alive, SeatPart nil, FloorMaterial not Air; downward ray of Deck.GroundRayLength (character excluded, RespectCanCollide true); a miss or non-ship floor clears the lock; ship via VoxelParts.shipOf; lock stored and compared by ship, relative to HullRoot; idle drift between DriftToleranceStuds and MaxSnapStuds snaps root.CFrame and copies the deck's AssemblyLinearVelocity; moving clears the lock
- StarterPlayer.StarterPlayerScripts.ShipVisuals (LocalScript, 309 lines) — Ship tag signals: WaitForChild for SailFurled/SailHalf/SailFull, AnchorDropped/AnchorRope/AnchorRaised, HullRoot.WakeAttachment; sails and anchor through VoxelParts.setTransparency on SailNotch/AnchorDown; creates Wake (Color #F5F5F5, Lifetime Ui.WakeLifetimeSeconds, Rate 0, then Rate = Speed * Ui.WakePerStud) per D6. Buoy tag signals: WaitForChild Float and Lamp, VoxelParts.setColor(Lamp, lampColor(buoy)) at once on stream-in and on every CourseGate change (next gate #FFB43B, passed #38D16A, others #F5F5F5), pivot captured, RenderStepped bob by Ui.BuoyBobStuds / Ui.BuoyBobPeriodSeconds. Lighthouse BeamAttachment spun at Ui.LighthouseSpinDegPerSec (lamp cube untouched). CourseComplete -> true: FindFirstChild lookup of FinishGate.FlagLeft/FlagRight.Flag.BurstAttachment at that moment, Burst created if missing (Enabled false, #E0A526, Lifetime Ui.FinishBurstSeconds, Speed Ui.FinishBurstSpeed, SpreadAngle 180,180), Emit(Ui.FinishBurstCount); an unstreamed flag is skipped quietly

SCRIPTS MODIFIED:
- None

REMOTES:
- Helm_Command (RemoteEvent, client->server, payload: commandIndex: number, an integer 1..7 taken from the row order of Content.HelmCommands, never typed by the player) fired by StarterGui.ShipHud.HudController (the 7 HelmPanel buttons and the W/S/A/D/C/R binds, only while AtHelm), handled by ServerScriptService.Services.HelmService
- Ship_ReturnRequest (RemoteEvent, client->server, payload: none) fired by StarterGui.ShipHud.HudController (ReturnButton.Activated), handled by ServerScriptService.Services.BoardingService
- Ui_Notify (RemoteEvent, server->client, payload: messageIndex: number into Content.Messages, arg: number?) fired by ShipRegistry, BoardingService, HelmService, CourseService, TutorialService, handled by StarterGui.ShipHud.HudController (OnClientEvent; non-number, non-integer, NaN or out-of-range indexes are dropped; a non-number arg renders as "")

INTERFACE CONTRACT: (the client half of pass A's contract; written because this pass completes it)
- Attributes: read only, never written by the client. Player: AboardShipId, InWaterSeconds, AtHelm, CourseGate, CourseComplete, TutorialStep, TutorialComplete, CrewShipId ([M5], nil in M1, read only inside the prompt filter as the architecture specifies). Ship (Ship tag, found by OwnerUserId == LocalPlayer.UserId): ShipId, BerthIndex, SailNotch, RudderNotch, AnchorDown, Speed, HeadingDeg, NextGateRelDeg. Buoy: GateIndex. Berth-tagged Bollard: BerthIndex. Prompt: OwnerOnly. Writers are pass A's services, unchanged.
- Client-local writes (cosmetic, never replicated): ProximityPrompt.Enabled on flagged prompts that are not yours; Transparency on sail and anchor parts; Buoy Lamp Color and Buoy pivot; BeamAttachment.CFrame; the Wake and Burst ParticleEmitters; the local character's root CFrame/velocity (DeckFollow); HUD properties.
- Config keys read (all exist in Balance, checked by requiring it in Edit: 19/19 paths resolve): Ui.ToastSeconds, Ui.ActionHoldPad, Ui.WakePerStud, Ui.WakeLifetimeSeconds, Ui.BuoyBobStuds, Ui.BuoyBobPeriodSeconds, Ui.LighthouseSpinDegPerSec, Ui.FinishBurstCount, Ui.FinishBurstSeconds, Ui.FinishBurstSpeed, Ship.SailSpeeds, Ship.RudderNotchMax, Boarding.ReturnInWaterSeconds, Boarding.ReturnMinDistance, Deck.FollowMode, Deck.GroundRayLength, Deck.IdleMoveThreshold, Deck.DriftToleranceStuds, Deck.MaxSnapStuds. Content: HelmCommands (Key, Button), TutorialSteps (Icon, Hint), CourseGates (count), Messages (Text). No Balance key was added; Balance and Content are unchanged.
- Authority: the server owns every position, speed, heading, anchor state, gate credit, tutorial step, helm seat and rescue; the client sends a command index or nothing.
- Decisions inside the spec's gaps (reviewer please judge):
  1. OwnShipMarker is StarterGui.OwnShipMarker (BillboardGui, ResetOnSpawn false), a sibling of ShipHud, because a LayerCollector nested inside a ScreenGui does not render. It is Enabled only while you are not aboard your ship.
  2. ActionButton and ReturnButton are hidden while AtHelm (the only prompt in reach is your own HelmPrompt, which the server refuses while seated; a seated helmsman is aboard, so the rescue is refused too).
  3. CompassBar shows only while aboard your ship; GateArrow hides once CourseComplete is true (NextGate* freeze after the finish).
  4. The tutorial counter shows the current step as "s/8" (1/8 .. 8/8); on TutorialComplete it holds 8/8 for Ui.ToastSeconds, then the panel hides.
  5. Each gauge pip holds a child Frame "Fill"; the script toggles only Fill.Visible (lit = the current notch), so every colour stays ui-designer's to restyle.
  6. The buoy bob phase, which the architecture leaves unnamed, is 2pi * GateIndex / #Content.CourseGates, plus pi on BuoyRight.
  7. DeckFollow: an idle drift at or above Deck.MaxSnapStuds re-locks where the character now stands (never teleports far, and the assist keeps working after a push); the spec only defined the snap band.
  8. The colour literals (#FFB43B, #38D16A, #F5F5F5, #E0A526) and SpreadAngle 180 are the architecture's own values in the ShipVisuals block, held as UPPER_SNAKE constants; they are art constants, not Balance tunables, and Balance was left untouched.

INSTANCES CREATED:
- StarterGui.ShipHud (ScreenGui, ResetOnSpawn false, IgnoreGuiInset true, ZIndexBehavior Sibling) — the M1 HUD
- StarterGui.ShipHud.TutorialPanel (Frame, Pos 0.30,0.02 Size 0.40,0.09, Visible true) with StepIcon ("⚓→"), StepText ("Board your ship"), StepCounter ("1/8") (TextLabels)
- StarterGui.ShipHud.CompassBar (Frame, Pos 0.35,0.12 Size 0.30,0.05, Visible false) with HeadingLabel ("000°"), GateArrow ("▲"), SpeedLabel ("Speed 0") (TextLabels)
- StarterGui.ShipHud.Toast (TextLabel, Pos 0.30,0.19 Size 0.40,0.06, Visible false)
- StarterGui.ShipHud.ReturnButton (TextButton "⤴ Ship", Pos 0.02,0.12 Size 0.16,0.12, Visible false)
- StarterGui.ShipHud.ActionButton (TextButton, Pos 0.41,0.62 Size 0.18,0.13, Visible false; text = prompt.ActionText at runtime)
- StarterGui.ShipHud.HelmPanel (Frame, Pos 0,0 Size 1,1, BackgroundTransparency 1, Active false, Visible false)
- StarterGui.ShipHud.HelmPanel.SailColumn (Frame 0.02,0.20 / 0.11,0.42): SailUpButton "▲" (1,0.36 at 0,0), SailGauge (1,0.20 at 0,0.40) with Pip0, Pip1, Pip2 (Frames, each with a Fill Frame), SailDownButton "▼" (1,0.36 at 0,0.64)
- StarterGui.ShipHud.HelmPanel.RudderRow (Frame 0.27,0.78 / 0.46,0.18): RudderGauge (1,0.25 at 0,0) with PipL2, PipL1, PipC, PipR1, PipR2 (each with Fill), RudderLeftButton "◀" (0.30,0.70 at 0,0.30), RudderCenterButton "●" (at 0.35,0.30), RudderRightButton "▶" (at 0.70,0.30)
- StarterGui.ShipHud.HelmPanel.AnchorButton (TextButton "⚓", Pos 0.86,0.28 Size 0.12,0.13) and LeaveHelmButton (TextButton "⤵", Pos 0.86,0.44 Size 0.12,0.12)
- Readable defaults on every text object (16): TextScaled + UITextSizeConstraint "TextSizeLimit" (MinTextSize 14, MaxTextSize 40), white text on a dark backdrop (panels/toast/gauges #14202C at 0.25 transparency, buttons #1E3042 at 0.15); every button (9) has UISizeConstraint "MinTouchSize" (MinSize 44x44); all Size/Position are Scale with Offset 0 (checked: offsets=0). No UICorner/UIStroke/palette/animation: those are ui-designer's.
- StarterGui.OwnShipMarker (BillboardGui, ResetOnSpawn false, Enabled false, AlwaysOnTop, Size 4x4 studs, StudsOffset 0,5,0, LightInfluence 0) with MarkerArrow (TextLabel "▼", text stroke, TextSizeLimit 14..100)
- Runtime only (created by ShipVisuals on each client, never stored in the place, D6): HullRoot.WakeAttachment.Wake and FinishGate.FlagLeft/FlagRight.Flag.BurstAttachment.Burst (ParticleEmitters)
- Totals: ShipHud 65 descendants (64 UI instances + HudController), OwnShipMarker 2 descendants; search_game_tree lists the full tree with the ClassNames above

ASSETS USED:
- None

SCHEMA MODULE: N/A

FIXES APPLIED:
- N/A

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
      (each Studio Source was djb2-hashed in execute_luau and matches the StyLua-formatted, Selene-clean local file byte for byte: HudController 20597 bytes djb2 3247686317, DeckFollow 4300 / 258613238, ShipVisuals 11089 / 197502950; first line "--!strict" and the expected last 10 lines on each. A final sweep re-hashed all 15 scripts in the place: all 12 pass-A sources are byte-identical to pass A's files, so nothing drifted during the Team Create session)
- [x] Remote cross-reference: every client fire has a server handler with the same payload; every handler has a caller (R1)
      (script_grep "FireServer": HudController:230 Remotes.Helm_Command:FireServer(commandIndex), :557 Remotes.Ship_ReturnRequest:FireServer(); HelmService validates a number, integer, 1..#HelmCommands; BoardingService takes no payload; Ui_Notify has OnClientEvent in HudController and no OnServerEvent. Every Content.HelmCommands Button resolves to a TextButton under HelmPanel and every Key to a KeyCode)
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 0
      (no purchase code anywhere; script_grep "ProcessReceipt" returns nothing)
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3)
      (no new server handler; the two client-fired remotes land in pass A's handlers, which rate-limit and validate first. The client-side Ui_Notify handler range-checks its index)
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = N/A
      (M1 has no DataStore call)
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2)
      (every tunable read comes from Balance; the remaining literals are the architecture's colour/spread art constants, math constants (2pi, 360) and 0/1 transparencies, all named UPPER_SNAKE; see INTERFACE CONTRACT decision 8)
- [x] Instances proved with search_game_tree / inspect_instance
      (search_game_tree StarterGui depth 6 lists every instance above; an execute_luau property sweep confirmed ResetOnSpawn false and IgnoreGuiInset true, 0 Offset sizes, 16/16 text objects with MinTextSize >= 14, 9/9 buttons with a 44x44 minimum, the glyphs, and the initial Visible states: TutorialPanel true, CompassBar/Toast/ReturnButton/ActionButton/HelmPanel false)
- [x] get_console_output clean (or: 1 lines, listed under ISSUES)
      (nothing from these scripts; the one error is the world-builder's AssistantCommand line already reported by pass A, ISSUES #4)
- Foreman mirror-gate, run locally over the exact bytes now in Studio (pass A's 12 files plus these 3, mirrored as .client.luau under StarterGui/ and StarterPlayer/, in a scratch copy with gamemaster's selene.toml/stylua.toml): remote-audit 0 findings (handlers 2, callers 2: both R1s from pass A are closed), exploit-lint 0, content-lint 0, schema-guard skipped (no data module in M1), Selene 0 errors 0 warnings, StyLua 0 dirty. MIRROR GATE PASSED, 0 blocking. The Game Master's own mirror + gate at step 4 remains the record.

ISSUES:
#1 [LOW]: client behaviour verified statically only
Location: StarterGui.ShipHud.HudController (ActionButton InputHoldBegin/InputHoldEnd on Default-style prompts, the CAS binds, the prompt filter under streaming), StarterPlayer.StarterPlayerScripts.DeckFollow (drift snap on a moving deck), StarterPlayer.StarterPlayerScripts.ShipVisuals (wake, bob, beam, finish burst)
Expected: behaviour proven in a play session.   Actual: this agent starts no play session; the code is read back, linted and gated, but nothing ran.
Impact: a runtime surprise would first show in step 5 (Test 5, Test 8) or step 6.
Fix: roblox-playtester / computer-player — walkthrough step 1 (TutorialPanel visible), 3 and 9 (click ShipHud.ActionButton on HelmPrompt and ClimbPrompt), 4-5 (HelmPanel buttons move SailNotch/RudderNotch/AnchorDown), 6 (the 10 s deck test, under 1.0 stud of drift). If InputHoldBegin does nothing on a Default-style prompt, the architecture's designed fallback is Style = Custom rendered through the ActionButton (a luau-scripter change plus a template property the world-builder owns).
#2 [LOW]: Luau strict type-check not run
Location: all three LocalScripts
Expected: a clean strict type-check.   Actual: the toolchain has no luau-analyze / luau-lsp, and Studio's Script Analysis window is not reachable through the MCP; Selene (roblox std) and StyLua pass, and the code narrows every Instance with IsA or typeof before use.
Impact: a strict-mode type warning would show only in Studio's Script Analysis; it does not stop the scripts running.
Fix: Game Master — consider vendoring luau-lsp (analyze mode with a Roblox definitions file) next to selene.exe so the gate can type-check; luau-reviewer — glance at Script Analysis if a human opens Studio.
#3 [LOW]: the "bouncing" arrow over your ship is a static arrow
Location: StarterGui.OwnShipMarker.MarkerArrow
Expected: Retention Design's "bouncing arrow over its mast".   Actual: the arrow is adorned and shown/hidden correctly, but does not bob; the UI Brief gives no tunable for it and animation is ui-designer's UIAnimations work.
Impact: cosmetic; the marker is still visible from the pier.
Fix: ui-designer — animate MarkerArrow (for example Position within the BillboardGui) in a UIAnimations LocalScript; note the marker is its own LayerCollector under StarterGui, not inside ShipHud.
#4 [LOW]: foreign console error from the world-builder build (carried from pass A #2)
Location: Studio output, Script 'AssistantCommand', Line 16: "Decal is not a valid member of SpawnLocation \"HarborSpawn\""
Expected: no console errors.   Actual: one error from a world-builder execute_luau chunk, not from any game script.
Impact: none at runtime.
Fix: world-builder — confirm Workspace.Map.HarborCove.HarborSpawn has no Decal and that the chunk's remaining lines ran.
#5 [LOW]: Team Create session still has a second participant (carried from pass A #4)
Location: Studio output, "Partydude896 joined live editing session."
Expected: n/a.   Actual: a second editor is in the session; every Source in the place matched the local files at the end of this pass.
Impact: if Collaborative Editing holds script drafts, the Sources may need committing before any publish.
Fix: Game Master / roblox-publisher — before staging, confirm that no uncommitted script drafts exist.

WAITING ON AIDEN:
- None

TOTAL: 3 scripts, 1072 lines
READY FOR REVIEW
