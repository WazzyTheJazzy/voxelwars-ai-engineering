=== SCRIPTER REPORT ===
Cycle: 4
Studio: be87d6ba-5fed-4ac1-bb26-b39699f84a8d (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-004/luau-scripter.md
Architecture: gamemaster/architecture.md
Mode: A full build
Task: Hold Fast M1 "Sail", server and shared code: Build Order luau-scripter steps 1 (Balance, Content, ShipMath, VoxelParts) and 5 (Remotes, RateLimiter, ShipRegistry, ShipController, BoardingService, HelmService, CourseService, TutorialService, Main); no client/UI (step 6 is the next pass).

SCRIPTS CREATED:
- ReplicatedStorage.Shared.Config.Balance (ModuleScript, 149 lines) — every M1 tunable from the Config table, deep-frozen; plus the two [M5] keys the M1 hooks read (World.OpenSeaBounds, Server.OpenSeaMaxShips) and 6 new rows listed under INTERFACE CONTRACT
- ReplicatedStorage.Shared.Config.Content (ModuleScript, 119 lines) — HelmCommands (7), TutorialSteps (8), CourseGates (4), Messages (6) rows, deep-frozen, plus derived HelmCommandIndex / TutorialStepIndex / MessageIndex (Id -> index)
- ReplicatedStorage.Shared.ShipMath (ModuleScript, 50 lines) — forward, bearingDeg, relDeg, inBox, turnRate (heading 0 = north -Z, 90 = east +X)
- ReplicatedStorage.Shared.VoxelParts (ModuleScript, 79 lines) — baseParts, pivotOf, setTransparency, setColor (refuses unions), shipOf (nil-safe), anyAnchored
- ServerScriptService.Services.RateLimiter (ModuleScript, 37 lines) — allow(player, key) / clear(player), Balance.RemoteCooldowns with Default fallback; refuses (and never re-creates an entry for) a player who has left
- ServerScriptService.Services.ShipRegistry (ModuleScript, 373 lines) — the 12-step spawnFor (BerthOrder, OpenSea cap hook, clone Ship_<UserId>, tag + attributes, ClimbPrompt OwnerOnly by ServerMode, NamePlate, CollisionGroup/CanTouch, HullBody density, Massless on the rest, PivotTo, PersistentPerPlayer before parenting, AddPersistentPlayer, unanchor + anyAnchored assert, SetNetworkOwner(nil), then attach/bind listeners), despawn, getShip, getShipById, getOwner, getShipFromPart, berthPivot, serverMode; any failure destroys the clone and frees the berth
- ServerScriptService.Services.ShipController (ModuleScript, 360 lines) — Drive (LinearVelocity, Plane), SeaHold (AlignPosition, PerAxis Y only), Attitude (AlignOrientation) on HullRoot.DriveAttachment; per-ship notch state; Heartbeat steps 1-7 (StopWhenEmpty for player ships only, accel/decel, anchor decel, turn, out-of-bounds turn-home with the south cap, PlaneVelocity, roll/pitch/bank, Speed/HeadingDeg at AttributeHz); applyCommand with the Data Flow state rules; setNetworkOwnerCheck
- ServerScriptService.Services.BoardingService (ModuleScript, 382 lines) — the character guard (getCharacter), isAboard (SeatPart checked before shipOf), countAboard, boardTo (HullRoot.BoardPoint), inReach; 10 Hz aboard loop (per-player pcall) writing AboardShipId / InWater / InWaterSeconds; Berth BoardPrompt and ladder ClimbPrompt triggers; the Ship_ReturnRequest handler
- ServerScriptService.Services.HelmService (ModuleScript, 293 lines) — HelmPrompt trigger (owner, empty seat, not seated, reach), HelmSeat:Sit, Helmsman / AtHelm, setNetworkOwnerCheck after Sit, Occupant handler with the deferred, guarded, pcall'd SetNetworkOwner(player) hand-back; the Helm_Command handler (LeaveHelm destroys the SeatWeld)
- ServerScriptService.Services.CourseService (ModuleScript, 238 lines) — CourseGate-tagged GateTriggers sorted by GateIndex (count and IsFinish validated against Content); 10 Hz per-ship pcall check: AI/ownerless skipped first, in-order gate credit only while the owner is aboard, CourseComplete + CourseTimeSeconds at the finish, NextGateIndex/BearingDeg/RelDeg at AttributeHz with the stateless lane exit (berth x, z = LaneExitZ - LaneExitLeadStuds while gate 0 and z > LaneExitZ); reset / clear
- ServerScriptService.Services.TutorialService (ModuleScript, 201 lines) — 8 server checks keyed by TutorialSteps.Check, 4 Hz, one step per tick, guard-skipped when no character; TutorialStep 1..9, TutorialComplete, StepDone toast
- ServerScriptService.Main (Script, 120 lines) — boot order per Scripts Detail: config asserts, collision groups (Ships-Gangplanks and Ships-Ships off, pcall'd), Workspace.Ships, ServerMode = Balance.World.DefaultServerMode, M1 remotes asserted, services required and init'd in order; PlayerAdded (spawnFor, CourseService.reset, TutorialService.start; existing players iterated) and PlayerRemoving (RateLimiter.clear, service clears, then despawn), each call pcall'd

SCRIPTS MODIFIED:
- None

REMOTES:
- Helm_Command (RemoteEvent, client->server, payload: commandIndex: number, an integer 1..7 into Content.HelmCommands) fired by StarterGui.ShipHud.HudController (step-6 pass, not yet written; see ISSUES #1), handled by ServerScriptService.Services.HelmService
- Ship_ReturnRequest (RemoteEvent, client->server, payload: none; extra arguments ignored) fired by StarterGui.ShipHud.HudController ReturnButton (step-6 pass, not yet written; see ISSUES #1), handled by ServerScriptService.Services.BoardingService
- Ui_Notify (RemoteEvent, server->client, payload: messageIndex: number into Content.Messages, arg: number?) fired by ShipRegistry (HarborFull), BoardingService (ReturnCooldown), HelmService (AnchorRaising), CourseService (GatePassed, CourseComplete), TutorialService (StepDone); handled by StarterGui.ShipHud.HudController (step 6); no OnServerEvent exists

INTERFACE CONTRACT: (written for the step-6 client pass; Mode A)
- Remote call form: the step-6 client must fire the remotes as table fields whose leaf is the remote name, e.g. `Remotes.Helm_Command:FireServer(index)` and `Remotes.Ship_ReturnRequest:FireServer()` (remote-audit matches on the leaf name; a local named `helmRemote` would leave R1 open). Proven: with a stub client file in that form the gate reports 0 findings.
- Attributes (player): AboardShipId (string, "" when not aboard), InWater (boolean), InWaterSeconds (number) set by BoardingService; AtHelm (boolean) set by HelmService; CourseGate (number 0..4), CourseComplete (boolean), CourseTimeSeconds (number) set by CourseService; TutorialStep (number 1..9), TutorialComplete (boolean) set by TutorialService; read by HudController, ShipVisuals (step 6), the walkthrough.
- Attributes (ship Model Ship_<UserId>, tag Ship): OwnerUserId (number), ShipId (string "Ship_<UserId>"), BerthIndex (number) set by ShipRegistry; SailNotch (0..2), RudderNotch (-2..2), AnchorDown (boolean), Speed (number), HeadingDeg (number 0..360) set by ShipController; Helmsman (number UserId, 0 when empty) set by HelmService; NextGateIndex (number), NextGateBearingDeg (number), NextGateRelDeg (number -180..180, + = steer right) set by CourseService. ShipRegistry seeds every one of these at spawn (the Tags table's "Set by ShipRegistry"); after spawn each has exactly the one live writer named here. Sinking is [M2] (HullService) and is not set in M1; Helm_Command and Ship_ReturnRequest already refuse when it is true.
- Attributes (other): ReplicatedStorage ServerMode (string, "Harbor") set by Main; prompt OwnerOnly (boolean) on both ClimbPrompts set by ShipRegistry at spawn (true in Harbor); HelmPrompt/BoardPrompt OwnerOnly come from the world-builder.
- Content for the HUD: HelmCommands rows {Id, Key, Button} (Button = the HelmPanel button name; LeaveHelm's Key "Space" is the engine's own jump-out and must not be bound through ContextActionService); TutorialSteps rows {Id, Check, Icon, Hint}; Messages rows {Id, Text} where the client replaces the literal tokens {arg} (the Ui_Notify arg), {gates} (#CourseGates) and {steps} (#TutorialSteps); index maps HelmCommandIndex / MessageIndex / TutorialStepIndex.
- Config keys added beyond the architecture's table (all in Balance): Boarding.ClimbMaxRootAboveHullY = 5 (the "+5" in the ClimbPrompt rule); Prompts.ServerSlackStuds = 6 (the server re-checks prompt reach at MaxActivationDistance + 6); Ship.HullFriction = 0.5, Ship.HullElasticity = 0, Ship.HullFrictionWeight = 1, Ship.HullElasticityWeight = 1 (the literal PhysicalProperties arguments of spawnFor step 6). [M5] keys present because M1 hooks read them: World.OpenSeaBounds = {±1800, -2800..360, ArmSpanX 260, OutsideArmsMaxZ 160}, Server.OpenSeaMaxShips = 8. Every other key and value is exactly the architecture's M1 row.
- Authority: the server owns every position (boardTo goes only to HullRoot.BoardPoint), every speed, heading and anchor state, gate credit (hull in trigger AND owner aboard, in order), tutorial progress, helm occupancy and ship ownership. The client sends only a command index or nothing.
- Deviations from the architecture, all behaviour-preserving: (1) spawnFor step 12 runs through ShipRegistry.onShipSpawned listeners that ShipController, BoardingService and HelmService register in their init(), in Main's init order, so the order is attach, then Boarding bind, then Helm bind, and ShipRegistry has no require cycle; (2) the spawn heading is read from Berth<N>.ShipPivot's LookVector (0 for all four M1 berths) instead of a literal 0; (3) InWater is also true while the Humanoid state is Swimming (the root-Y rule alone could miss a swimmer who floats high); (4) the servers write the Balance prompt distances, HoldDuration and RequiresLineOfSight = false onto the prompts at bind; (5) if the HelmSeat fills after a prompt claim was undone, the owner keeps the helm and anyone else is ejected. Hooks kept, M2+ not built: OpenSea cap, OpenSea ClimbPrompt rule, OpenSeaBounds, StopWhenEmpty on player ships only, CourseService's AI skip, the Sinking refusals, comment slots for [M3] LoadoutService.apply and [M4] cargo/CargoService.clear. adoptPart, spawnAi, releasePart and Workspace.Loot are not built.

INSTANCES CREATED:
- ReplicatedStorage.Remotes (Folder) — the remote folder
- ReplicatedStorage.Remotes.Helm_Command (RemoteEvent) — helm command index
- ReplicatedStorage.Remotes.Ship_ReturnRequest (RemoteEvent) — rescue request
- ReplicatedStorage.Remotes.Ui_Notify (RemoteEvent) — server-to-client toasts
- ReplicatedStorage.Shared (Folder) — shared modules
- ReplicatedStorage.Shared.Config (Folder) — Balance and Content
- ServerScriptService.Services (Folder) — server services
- Runtime only (created by code, not in Edit): Workspace.Ships (Folder, by Main at server start) and HullRoot.Drive / SeaHold / Attitude on each spawned ship (by ShipController.attach)
- Temporary Workspace._ScripterAttachTest (Folder with a template clone), created for the Edit-mode attach test and destroyed in the same chunk; search_game_tree confirms it is gone

ASSETS USED:
- None

SCHEMA MODULE: N/A

FIXES APPLIED:
- N/A

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
      (each Studio Source was FNV-1a hashed in execute_luau and matches the StyLua-formatted, Selene-clean local file byte for byte: bytes, hash and line count for all 12; head "--!strict" and the expected last line on each)
- [ ] Remote cross-reference: every client fire has a server handler with the same payload; every handler has a caller (R1)
      Helm_Command and Ship_ReturnRequest handlers exist; their only callers are the step-6 HudController, which this pass was told not to build (ISSUES #1). Ui_Notify has no server handler by design.
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 0
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3)
      (Helm_Command: rate limit, typeof number, NaN and integer check, 1..#HelmCommands, guard, SeatPart rejected when nil before any lookup, ship exists, SeatPart is this ship's HelmSeat with Occupant == humanoid, Helmsman == UserId, not Sinking. Ship_ReturnRequest: rate limit, per-player ReturnCooldownSeconds, own ship, guard, not Sinking, not aboard, long swim or far away. Each prompt trigger: rate limit, guard, ownership, state, server reach re-check.)
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = N/A
      (M1 has no DataStore call anywhere)
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2)
- [x] Instances proved with search_game_tree / inspect_instance
      (Remotes folder with 3 RemoteEvents, Shared/Config and Services folders; all 12 scripts listed with ClassName; every template and berth name the code resolves checked in Edit)
- [x] get_console_output clean (or: 1 lines, listed under ISSUES)
      (no line from these scripts; the single error comes from the world-builder's AssistantCommand, ISSUES #2)
- Additional evidence:
  - Every ModuleScript requires cleanly in Edit, and each exposes the public API listed above.
  - All 59 Balance paths the code reads resolve, all 6 message Ids resolve, and Balance and Content are deep-frozen.
  - A local Foreman mirror-gate on the exact sources reports exploit-lint, content-lint, Selene and StyLua all at 0, and remote-audit with only the two R1s. With a throwaway client stub it reads 0 blocking findings (PASSED).
  - Edit-mode attach test on a template clone: AssemblyMass 5192.6 (walkthrough band 4900..5500) with HullRoot as the assembly root; the constraints are created; the command state machine clamps and gates correctly; the prompt binds apply the Balance values; shipOf resolves nested parts; the clone is destroyed afterwards.

ISSUES:
#1 [HIGH]: R1 until the step-6 client pass lands — two handlers have no client caller yet
Location: ServerScriptService.Services.HelmService (Remotes.Helm_Command.OnServerEvent) and ServerScriptService.Services.BoardingService (Remotes.Ship_ReturnRequest.OnServerEvent)
Expected: a client FireServer for each in the same build.   Actual: HudController is step 6, which this pass was told not to build.
Impact: the Foreman mirror-gate blocks on remote-audit R1 if it runs before step 6; a player cannot steer or use the rescue until the HUD fires them.
Fix: luau-scripter (step-6 pass) — HudController fires `Remotes.Helm_Command:FireServer(commandIndex)` from each HelmPanel button and key bind, and `Remotes.Ship_ReturnRequest:FireServer()` from ReturnButton, using the table-field form under INTERFACE CONTRACT. Do not mark these SERVER-ONLY: they are client-fired by design.
#2 [LOW]: foreign console error from the parallel world-builder build
Location: Studio output, Script 'AssistantCommand', Line 16: "Decal is not a valid member of SpawnLocation \"HarborSpawn\""
Expected: no console errors.   Actual: one error from a world-builder execute_luau chunk (not from any game script).
Impact: none at runtime; it suggests a chunk expected a stock decal on HarborSpawn (the architecture wants no decal).
Fix: world-builder — confirm Workspace.Map.HarborCove.HarborSpawn has no Decal child and that the chunk's remaining lines ran.
#3 [LOW]: runtime paths verified statically only
Location: ShipController physics, HelmSeat:Sit and the ownership hand-back, the Swimming/OverboardY water test, ShipRegistry.spawnFor with a real Player
Expected: behaviour proven in a play session.   Actual: this agent starts no play session; the constraints, state machine and assembly mass were exercised in Edit on a template clone, but nothing was simulated.
Impact: a physics or timing surprise would show up only in step 5 (Test 8) or step 6.
Fix: roblox-playtester / computer-player — walkthrough steps 1, 3, 6 and 8 (mass, owner=nil, charOwner after LeaveHelm, InWater within 3 s) are the checks.
#4 [LOW]: a live editing session is active on the place
Location: Studio output, "Partydude896 joined live editing session."
Expected: n/a.   Actual: Team Create shows a second participant while agents are editing.
Impact: if Collaborative Editing keeps script drafts, the Sources above may need committing before any publish (the read-back matched in this session).
Fix: Game Master / roblox-publisher — before staging, confirm that no uncommitted script drafts exist.

WAITING ON AIDEN:
- None

TOTAL: 12 scripts, 2401 lines
READY FOR REVIEW
