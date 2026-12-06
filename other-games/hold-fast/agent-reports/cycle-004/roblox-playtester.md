=== PLAYTEST REPORT ===

Cycle: 4
Studio: be87d6ba-5fed-4ac1-bb26-b39699f84a8d (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-004/roblox-playtester.md
Architecture: gamemaster/architecture.md
Task: Structural QA of the full Hold Fast M1 "Sail" build, all new this cycle: world (Shore/HarborCove/BuoyCourse), the Sloop ship template, 16 scripts, 3 remotes, and the ShipHud UI.
Foreman gate: PASS (MIRROR GATE PASSED 2026-09-25T15:22:04Z: 16 mirrored scripts, 0 findings in remote-audit, exploit-lint, content-lint, selene, stylua; schema-guard skipped, no data module in M1)
Change scope: FULL — the entire M1 "Sail" slice (world, ship template, scripts, remotes, UI) is new this cycle; nothing pre-existing to compare against.

MANIFEST: 16 scripts, 3 remotes, 3 zones (+2 runtime folders: Workspace.Ships, Workspace.Loot[M4 not yet built]), 8 tags, 64 M1 Balance keys (+4 M1 Content tables), 1 ScreenGui (+1 BillboardGui) expected; part budget 250 Workspace / M1 (hard ceiling 3000), Sloop template 158 BaseParts / 157 RootWelds in ServerStorage (reported separately)

Test 1. Game Structure:        PASS
   ServerScriptService: Main (Script) + Services folder with RateLimiter, ShipRegistry, ShipController, BoardingService, HelmService, CourseService, TutorialService — all 7 present, all ModuleScripts. ReplicatedStorage.Shared.Config.Balance/Content, ReplicatedStorage.Shared.ShipMath/VoxelParts — present. ReplicatedStorage.Remotes folder holds exactly the 3 M1 remotes (Helm_Command, Ship_ReturnRequest, Ui_Notify). StarterPlayer.StarterPlayerScripts holds DeckFollow and ShipVisuals. StarterGui.ShipHud (ScreenGui) holds HudController and UIAnimations LocalScripts, plus StarterGui.OwnShipMarker (BillboardGui). Exactly one SpawnLocation, Workspace.Map.HarborCove.HarborSpawn. Workspace.VoxelShowcase, Workspace.Baseplate and ServerStorage.VoxelKit are all confirmed gone (build-time kit correctly removed per D7/step 4.9). Lighting.Brightness=2.5, ClockTime=14.5, Ambient/OutdoorAmbient match the World Layout block exactly.

Test 2. Scripts Substance:     PASS
   All 16 scripts present at their exact architecture paths, all --!strict (0 NO-STRICT flags), 0 NEAR-EMPTY, 0 TODO/FIXME/PLACEHOLDER across the whole game. Line counts vs tier: Main 121L (heavy, boot orchestrator) — ShipRegistry 374L, BoardingService 383L, ShipController 361L, HelmService 328L, CourseService 239L, TutorialService 202L (all heavy, central services, comfortably over the 100L floor) — Balance 150L, Content 120L (light config, over the 15L floor) — ShipMath 51L (light utility) — VoxelParts 80L (medium shared utility, read by every ship-touching script) — DeckFollow 121L, ShipVisuals 310L, HudController 644L (client controllers, well over the 40L floor) — UIAnimations 56L (light polish script, appropriate for its scope). No skeletons, no placeholder logic found anywhere.

Test 3. RemoteEvents:          PASS
   Helm_Command: fired by HudController (client), handled by HelmService.onHelmCommand (module, wired via Remotes.Helm_Command.OnServerEvent:Connect at HelmService.init line 322). Read script_read at HelmService:219-254 confirms validation matches the Data Flow table exactly, in order: RateLimiter.allow(player,"Helm_Command") → typeof==number → NaN/integer check → range 1..#Content.HelmCommands (7) → character guard → SeatPart nil rejected before lookup → ship resolved via ShipRegistry.getShipFromPart → seat identity check → Helmsman ownership check (both the local table and the ship attribute) → Sinking guard (forward-looking for M2, inert now). Silent on every failure path, exactly as specified.
   Ship_ReturnRequest: fired by HudController (client), handled by BoardingService.onReturnRequest, wired at BoardingService.init line 376 (Remotes.Ship_ReturnRequest.OnServerEvent:Connect). RateLimiter.allow(player,"Ship_ReturnRequest") confirmed via grep at BoardingService:225.
   Ui_Notify: fired only from server modules (ShipRegistry, BoardingService, HelmService, CourseService, TutorialService, Content) — no OnServerEvent handler exists anywhere (confirmed: 0 hits for Ui_Notify inside any server-side .OnServerEvent block), matching "server -> client only". HudController receives and range-checks it (confirmed present in the HudController inventory of the remote-usage scan).
   No extra/undocumented remotes exist in ReplicatedStorage.Remotes; exactly 3, matching M1.

Test 4. World/Spatial/Path:    PASS
   Zone part counts match the architecture exactly: Shore 30, HarborCove 99, BuoyCourse 27 (156 total Workspace BaseParts excluding Terrain; raw IsA("BasePart") count reads 157, which is the architecture's own documented Terrain-inclusive figure — an exact match, not a discrepancy).
   Spawn: Workspace.Map.HarborCove.HarborSpawn at (0, 4.5, 232), Size (6,1,6), Orientation (0,0,0), Neutral=true, Duration=0. dot(spawn.LookVector, direction to Berth1.ShipPivot) = 0.783, matching the architecture's expected ~0.78 (>0.7 threshold) — the spawn faces correctly up the pier toward the berths.
   Floor-union box check: every PierSection Deck/PilingPort/PilingStarboard (12 sections) and the HarbormasterHut Floor read "ok" (bounding box within 0.01 stud of spec) — 0 bad rows.
   Per-berth check (Berth1-4): Bollard is a BasePart, CanCollide=false; Gangplank is a BasePart, CanCollide=true; each Bollard carries a BoardPrompt with OwnerOnly=true. Gangplank raycasts (RespectCanCollide=true) hit "Gangplank" at Y=5.00 both at plank centre and 0.25 stud inside the outer end (|x|=14.25 for all 4 berths) — the walk surface is solid and at the documented top Y.
   Sloop ship template (ServerStorage.ShipTemplates.Sloop): parts=158, rootWelds=157, badWeld=0, noPrimary=0, badShape=0 (all Block-shape, no MeshPart/Wedge), HelmWheel union CanCollide=false (correct, decorative), Quarterdeck union box-checks "ok" (20x3x14 at local (0,6.5,25)), HelmPedestal/LadderPort/LadderStarboard all CanCollide=true (matches the explicit collision overrides), HelmPrompt and both ClimbPrompts OwnerOnly=true, all 158 parts Anchored (correct stored template state). 0 default-ClassName-named instances in the template or under Workspace.Map. 0 misparented Attachments/Lights/ProximityPrompts/SurfaceGuis and 0 stray ParticleEmitters under Workspace.Map or ServerStorage.ShipTemplates (the place stores none, per D6 — ShipVisuals creates Wake/Bubbles/Burst in code at runtime, confirmed absent in Edit as designed).
   Critical path (geometric judgment; scripts do not run in Edit): HarborSpawn → ~32 studs up the pier to Berth1 → Bollard BoardPrompt / Gangplank (walkable, verified above) → onto the ship via the gangway gap → HelmPedestal (helm prompt) → CourseService gates 1-3 + FinishGate (tag counts and positions all match spec) → back to shore via the ladders (CanCollide=true, confirmed) or the shore steps. No unexplained gaps; every link in the chain has a verified, correctly-shaped object.

Test 5. UI Structure:          PASS
   StarterGui.ShipHud (ScreenGui) contains exactly the tree from the UI Brief: TutorialPanel (StepIcon/StepText/StepCounter), CompassBar (HeadingLabel/GateArrow/SpeedLabel), Toast, ReturnButton, ActionButton, HelmPanel (SailColumn with SailUpButton/SailGauge[Pip0-2]/SailDownButton; RudderRow with RudderGauge[PipL2/PipL1/PipC/PipR1/PipR2]/RudderLeftButton/RudderCenterButton/RudderRightButton; AnchorButton; LeaveHelmButton), HudController and UIAnimations LocalScripts. StarterGui.OwnShipMarker (BillboardGui) with MarkerArrow, matching "the OwnShipMarker BillboardGui adorned to your ship's MastFlag." ui-designer polish objects present throughout (UICorner/UIStroke/UITextSizeConstraint/UISizeConstraint "MinTouchSize" on every button).
   TextBoxes: 0 found anywhere in the place (search_game_tree, instance_type TextBox, whole game) — matches "there is no TextBox anywhere" and the kid-safety requirement; no player-to-player text channel exists.
   Runtime check (Test 8): PlayerGui.ShipHud exists on load, HelmPanel.Visible=false at spawn (correct — player is not at the helm yet), OwnShipMarker replicated to PlayerGui.

Test 6. Tags/Config Wiring:    PASS
   All 8 tags present at exactly the architecture's expected counts: Berth 4, Gangplank 4, CourseGate 4, Checkpoint 3, Goal 1, Buoy 8, Interactable 7, CameraPoint 3 — zero mismatches.
   Note on method: a first-pass literal-string scan (GetTagged("...")) flagged every tag as an apparent "orphan" and every Balance key as apparent "unused." This is the documented alias/nesting trap, not a real finding — confirmed by script_grep: every reader uses a local tag constant (e.g. `CollectionService:GetTagged(BERTH_TAG)` in ShipRegistry:67/130/143/189, BoardingService:339/367, CourseService:55, ShipVisuals:268/271, HudController:568/571), and every Balance read goes through a nested path (`Balance.World.BerthCount`, `Balance.World.SeaLevelY`, `Balance.Tutorial.OverboardY`, etc. — 20 confirmed hits across ShipRegistry, BoardingService, ShipController, CourseService, Main). Direct value reads confirm the real wiring: Balance.World.BerthCount=4, BerthOrder={1,2,3,4} (#=4, matching the tag count and the Berth-tag count three ways), Content.HelmCommands has 7 rows, TutorialSteps 8, CourseGates 4, Messages 6, Ship.SailSpeeds={0,12,22}, Ship.RudderNotchMax=2 — all match the Config and Content tables verbatim.
   Gangplank/Interactable/Goal/Checkpoint/CameraPoint tags have no gameplay-script reader by design (the architecture assigns them to world-builder QA tooling and the GameStateBridge helper's markers(), never to M1 production Luau) — their absence from the script_grep reader search is expected, not a phantom-tag finding.
   RateLimiter.allow is called for every M1 remote/prompt path that needs it: BoardPrompt, ClimbPrompt, Ship_ReturnRequest (BoardingService), HelmPrompt, Helm_Command (HelmService) — satisfies gate E5's concern structurally.
   ProcessReceipt: 0 matches anywhere — correct, M1 has no monetization (M6 territory).

Test 7. Performance/Content:   PASS
   Parts: 157 raw Workspace BaseParts (156 excluding the architecture's documented Terrain-count quirk) / 250 M1 world-builder budget — well under budget. Unanchored Workspace parts: 0 (everything in the static world is anchored, as expected before any ship spawns). Sounds: 0. ParticleEmitters: 0, combined Rate 0/80, max Rate 0/20 — correct per D6 (the place stores no emitters; ShipVisuals creates Wake/Bubbles/Burst in code at runtime, only observable in a play session, not in Edit). Bad asset ids (Sound, Decal/Texture, MeshPart, Image): 0 found across Workspace and StarterGui.

Test 8. Server Boots Clean:    PASS
   start_stop_play(is_start=true) → get_studio_state confirmed Server+Client datamodels available. After a settle wait, Server datamodel query: ReplicatedStorage.Remotes and Workspace.Ships both found (Main correctly creates Workspace.Ships at boot); ReplicatedStorage.ServerMode = "Harbor" (Balance.World.DefaultServerMode, set by Main). One player present; their ship Workspace.Ships.Ship_45671162 exists, tagged "Ship" (CollectionService:HasTag), attributes ShipId="Ship_45671162", OwnerUserId=45671162, BerthIndex=1 (spawned at the first free berth as designed). Player attributes TutorialStep=1, CourseGate=0 — exact match to the task's expected boot state. Ship spawn state: AnchorDown=true, SailNotch=0 (matches the template's stored spawn-state visuals). HullRoot:GetNetworkOwner() == nil (server-owned, correct — ShipRegistry step 11 calls SetNetworkOwner(nil)). HullRoot.AssemblyMass = 5192.6, inside the walkthrough's expected 4900..5500 range and close to the architecture's own estimate (~5,190). Ship position (-25.00, ~0, 200.00) is within 0.00005 studs of Berth1.ShipPivot (-25,0,200) — pivoted exactly onto its berth. Client check: PlayerGui.ShipHud present, HelmPanel.Visible=false (correct, player not at helm), OwnShipMarker present in PlayerGui. get_console_output returned completely empty — zero errors, zero warnings, zero stray prints; no "attempt to", "is not a valid member", "Requested module experienced an error", "Infinite yield possible" or "Stack Begin" lines. start_stop_play(is_start=false) issued; get_studio_state afterward confirmed Studio Mode "Edit" with only the Edit datamodel available — session stopped cleanly.

STATS:
- Parts: 157 raw / 250 M1 budget (156 excluding Terrain per architecture note; template 158 reported separately in ServerStorage)
- Scripts: 16 (Script 1, LocalScript 4, ModuleScript 11)
- Remotes: 3 found / 3 expected
- Zones: 3 found / 3 expected (Shore, HarborCove, BuoyCourse)
- Tags: 44 tagged-instance total across 8 tags (all present in Edit at their exact expected counts), 0 orphan, 0 phantom
- Sounds: 0   Emitters: 0, combined Rate 0 / 80, max Rate 0 / 20 (none stored by design, D6)   Bad asset ids: 0
- Console at boot: 0 errors, 0 warnings
- Studio calls used: ~38 (including 4 early parameter-schema retries while discovering the correct execute_luau/script_grep argument names)

ISSUES FOUND: 0

WAITING ON AIDEN:
- None

VERDICT: PASS
