=== PLAYTEST REPORT ===

Cycle: 4
Studio: be87d6ba-5fed-4ac1-bb26-b39699f84a8d (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-004/roblox-playtester-round2.md
Architecture: gamemaster/architecture.md (cycle-4 revision, "## Cycle 4 (M1 motion fix, TYPE C-SYSTEMIC)")
Task: Structural re-test after the M1 fix round for bugs #14 (CRITICAL), #10 (HIGH), #11 (MEDIUM), #13 (LOW): collision-group split (Characters/LocalCharacter), HelmSeat CanCollide/CanQuery false, the three-step deferred helm exit, lag-tolerant isAboard/inReach, measured Speed, and two HUD repositions.
Foreman gate: PASS (mirror gate 2026-09-25T18:30:00Z: 16 scripts; remote-audit 0, exploit-lint 0, content-lint 0, schema-guard skipped, selene 0, stylua 0; blocking 0)
Change scope: STRUCTURAL — collision-group architecture and five scripts' motion/timing logic changed; 2 template/world property edits (HelmSeat CanCollide/CanQuery); 2 HUD element repositions; 0 parts added or removed, 0 new remotes, 0 new tags, 0 new zones.

MANIFEST: 16 scripts, 3 remotes, 3 zones, 8 tags, 67 M1 Balance keys (61 carried + Helm.ExitRetrySeconds, Boarding.LagLeadSeconds, Boarding.AboardGraceSeconds new this round, Deck.WalkToArriveStuds/SettledSpeed from the prior bug #9 fix), 1 ScreenGui (+1 BillboardGui) expected; part budget 250 Workspace / M1 (hard ceiling 3000); this round's cross-check additions: collision groups Characters/LocalCharacter (4 CollisionGroupsAreCollidable pairs) and template HelmSeat CanCollide/CanQuery false.

Test 1. Game Structure:        PASS
   ServerScriptService.Main (Script, 158L) + Services (RateLimiter, ShipRegistry, ShipController, BoardingService, HelmService, CourseService, TutorialService, all ModuleScripts) all present. ReplicatedStorage.Shared.Config.Balance/Content, ShipMath, VoxelParts present. ReplicatedStorage.Remotes holds exactly the 3 M1 remotes (Helm_Command, Ship_ReturnRequest, Ui_Notify), unchanged. StarterGui.ShipHud (HudController, UIAnimations) and StarterGui.OwnShipMarker present. StarterPlayer.StarterPlayerScripts holds DeckFollow and ShipVisuals. Exactly one SpawnLocation, Workspace.Map.HarborCove.HarborSpawn, position unchanged. ServerStorage.AgentHelpers (GameStateBridge, AgentControl) is present — this is Game Master tooling installed for this cycle's play session, disclosed in the Task, and not a place defect.

Test 2. Scripts Substance:     PASS
   All 16 M1 scripts still at their architecture paths, all --!strict, 0 NEAR-EMPTY, 0 TODO/FIXME/PLACEHOLDER. Line-count deltas since the pre-fix-round pass, all consistent with the described changes: Main 121→158L (+37, group registration + CharacterAdded wiring), BoardingService 383→484L (+101, bindCharacter + lead-point/grace in isAboard/inReach), HelmService 328→412L (+84, three-step deferred exit replacing the synchronous placeAtHelmExit), ShipController 361→365L (+4, measured Speed), DeckFollow 121→291L (+170, the local-collision-group block), Balance 150→164L (+14, the three new rows plus comments). HudController, ShipVisuals, CourseService, TutorialService, ShipRegistry, Content, ShipMath, VoxelParts, RateLimiter line counts unchanged, matching "Unchanged code" in Script Modifications.

Test 3. RemoteEvents:          PASS
   Still exactly 3 remotes in ReplicatedStorage.Remotes, no additions or removals. Helm_Command and Ship_ReturnRequest each have a server handler (HelmService, BoardingService) and a client caller (HudController); Ui_Notify remains server-to-client only (0 OnServerEvent handlers). This round's script modifications (HelmService's exit, BoardingService's isAboard/inReach) do not touch remote payload shapes per the architecture, and the wiring found here matches the shapes verified in the pre-fix-round pass.

Test 4. World/Spatial/Path:    PASS
   Part counts unchanged since the fix round touches 0 parts: Workspace raw BasePart count 157 (156 excluding Terrain, matching the architecture's own documented figure), ServerStorage.ShipTemplates.Sloop 158 parts — both exactly as before. Spawn unchanged: Workspace.Map.HarborCove.HarborSpawn present, only SpawnLocation in the game.
   Collision-group cross-check (new this round, architecture Build Order step 7 "Collision groups (cycle 4)"), read live via PhysicsService:
     - IsCollisionGroupRegistered: Ships=true, Gangplanks=true, Characters=true, LocalCharacter=true.
     - CollisionGroupsAreCollidable("Characters","Ships") = false — exact match.
     - CollisionGroupsAreCollidable("LocalCharacter","Ships") = true — exact match.
     - CollisionGroupsAreCollidable("Ships","Ships") = false — exact match.
     - CollisionGroupsAreCollidable("Ships","Gangplanks") = false — exact match.
   Template HelmSeat (ServerStorage.ShipTemplates.Sloop.HelmSeat): CanCollide=false, CanQuery=false, CanTouch=false, Massless=true, Transparency=1, CollisionGroup=Ships — matches "CanCollide false, CanQuery false" plus the pre-existing CanTouch/Massless/Transparency state, unchanged.
   The rest of the critical path (berths, gangplanks, pier, HarborCove, BuoyCourse gates) is unchanged from the pre-fix-round pass since 0 world parts moved this round; not re-walked geometrically this round because nothing in that geometry changed.

Test 5. UI Structure:          PASS
   StarterGui.ShipHud.HelmPanel.SailColumn: Position = {0.72, 0}, {0.20, 0}, Size = {0.11, 0}, {0.42, 0} — exact match to the cycle-4 UI Brief (moved from (0.02,0.20), out of the desktop chat corner).
   StarterGui.ShipHud.ReturnButton: Position = {0.41, 0}, {0.46, 0}, Size = {0.18, 0}, {0.13, 0} — exact match.
   CoreGui-corner check: neither element falls in x<0.30,y<0.45 (top-left chat) or x>0.80,y<0.12 (top-right player list/menu) — SailColumn's x=0.72 clears the left corner, ReturnButton's x=0.41 clears it too, and neither sits in the top-right box. 0 TextBoxes anywhere (unchanged, kid-safety intact).
   Runtime check (Test 8): PlayerGui.ShipHud present, HelmPanel.Visible=false at spawn (correct — not at helm), OwnShipMarker present in PlayerGui.

Test 6. Tags/Config Wiring:    PASS
   Tags unchanged (0 world parts touched this round); carried from the pre-fix-round pass at their exact expected counts (8 tags, 44 tagged instances, 0 orphan, 0 phantom).
   Balance's three new rows read correctly from the script's Source and are wired by name in their consuming scripts: Helm.ExitRetrySeconds=0.5 (HelmService line ~148, `Balance.Helm.ExitRetrySeconds`), Boarding.LagLeadSeconds=0.6 (BoardingService line 96, `Balance.Boarding.LagLeadSeconds`), Boarding.AboardGraceSeconds=1 (BoardingService line 147, `Balance.Boarding.AboardGraceSeconds`) — all script_grep-confirmed call sites match the architecture's READS lines for HelmService and BoardingService. Deck.WalkToArriveStuds=1.5 and Deck.SettledSpeed=1 (from the earlier bug #9 fix) are also present and unchanged.
   bindCharacter (BoardingService.bindCharacter, called from Main.bindCharacter on CharacterAdded, wrapped in pcall) sets every BasePart's CollisionGroup via the `CHARACTERS_COLLISION_GROUP = "Characters"` constant — confirmed by reading BoardingService:190-220 (a literal-string grep for `CollisionGroup = "Characters"` found nothing, which is the documented alias trap: the code goes through a named constant, not a literal, so it is real wiring, not a phantom).
   DeckFollow's local-collision block (watchLocalGroup/watchPartGroup/assertLocalGroup, lines ~220-270) sets `LOCAL_CHARACTER_COLLISION_GROUP = "LocalCharacter"` on every character BasePart and re-asserts it on the part's own CollisionGroup-changed signal, matching "the server's Characters write can arrive after the client's."
   ShipController's measured Speed (bug #13): line 76, `state.ship:SetAttribute("Speed", (velocity * HORIZONTAL).Magnitude)` where `velocity = state.hullRoot.AssemblyLinearVelocity` (line 75) — this replaces any read of the commanded `state.speed`, so a pinned ship reads its true (near-zero) horizontal speed rather than the sail-commanded target. Confirmed live in Test 8: a moored, anchored ship's Speed attribute read 0.0059 studs/s, not the target value.
   HelmService's synchronous `placeAtHelmExit` is fully gone (0 script_grep matches anywhere in the game); the three-step deferred exit (tryHelmExit → beginHelmExit, HelmService:130-176) waits for the SeatWeld via a Heartbeat loop up to `Helm.ExitRetrySeconds`, places at `Helm.ExitOffset` plus stand height with the deck's velocity, then calls `handBackNow` directly in the same thread (not a nested task.defer) — matching the architecture's explicit note that hand-back "runs inside the thread above, not in its own task.defer."
   ProcessReceipt: unchanged, 0 matches (M1 has no monetization).
   Methodology note (not a place defect): a `require(Balance)` call made directly in the Edit datamodel via execute_luau initially returned a stale cached table missing all three new rows (Helm.ExitRetrySeconds, Boarding.LagLeadSeconds, Boarding.AboardGraceSeconds read as nil), even though the script's live .Source property already contained them (confirmed with a direct string search on the same call). This is a require()-cache artifact of the Edit-mode Studio/MCP session, not a game defect: a fresh `require(Balance)` inside the Test 8 Server datamodel (a genuinely new Lua VM from `start_stop_play`) returned the correct values (0.5 / 0.6 / 1) on the first read. Recommend adding this to luau-notes KNOWN GOTCHAS so a future Edit-mode Balance check on a just-edited module doesn't file a false "key undefined" CRITICAL/HIGH finding — cross-check against script_read Source text or a play session before trusting an Edit-mode require() result on a recently edited module.

Test 7. Performance/Content:   PASS
   Parts: 157 raw / 250 M1 budget, unchanged (0 parts added or removed this round, as the Task states). Unanchored Workspace parts, Sounds, ParticleEmitters, bad asset ids: all unchanged from the pre-fix-round pass (0, 0, 0/80, 0) since nothing in the static world or its assets was touched this round.

Test 8. Server Boots Clean:    PASS
   start_stop_play(is_start=true) → get_studio_state confirmed Server+Client datamodels available.
   Server (after a 5 s settle): ReplicatedStorage.Remotes and Workspace.Ships both found. One player present (Partydude896, UserId 45671162). Fresh `require(Balance)` in this session returned Helm.ExitRetrySeconds=0.5, Boarding.LagLeadSeconds=0.6, Boarding.AboardGraceSeconds=1 — correct, resolving the Edit-mode staleness noted in Test 6 as a tooling artifact, not a runtime one. `Workspace.Ships.Ship_45671162` exists, BerthIndex=1, AnchorDown=true, SailNotch=0, Speed=0.0059 (about 0, matching "reads about 0 while moored"). Character's HumanoidRootPart.CollisionGroup = "Characters"; a full descendant scan found all 19 of the character's BaseParts in "Characters," 0 exceptions.
   Client: read the local character's HumanoidRootPart.CollisionGroup twice, 4 s apart — both reads "LocalCharacter." A full descendant scan found all 19 of the local character's BaseParts in "LocalCharacter," 0 exceptions. PlayerGui.ShipHud present, HelmPanel.Visible=false (correct, not at helm), OwnShipMarker present in PlayerGui.
   get_console_output returned completely empty: 0 lines, so no error from Main, BoardingService, HelmService, ShipController, DeckFollow or any other script — no "attempt to", "is not a valid member", "Requested module experienced an error", "Infinite yield possible" or "Stack Begin" text, and no warning either.
   start_stop_play(is_start=false) issued; get_studio_state afterward confirmed Studio Mode "Edit" with only the Edit datamodel available — session stopped cleanly.

STATS:
- Parts: 157 raw / 250 M1 budget (156 excluding Terrain per architecture note; Sloop template 158, unchanged)
- Scripts: 16 M1 scripts (Script 1, LocalScript 4, ModuleScript 11) + ServerStorage.AgentHelpers (2 ModuleScripts, Game Master tooling, disclosed, not counted against the 16)
- Remotes: 3 found / 3 expected, unchanged
- Zones: 3 found / 3 expected, unchanged (not re-walked geometrically this round; 0 world parts touched)
- Tags: 44 tagged-instance total across 8 tags, 0 orphan, 0 phantom (carried from the pre-fix-round pass, unchanged)
- Sounds: 0   Emitters: 0, combined Rate 0/80, max Rate 0/20   Bad asset ids: 0
- Console at boot: 0 errors, 0 warnings
- Collision groups: 4/4 registered, 4/4 CollisionGroupsAreCollidable pairs match the cross-check exactly; character collision group correct on 19/19 BaseParts on both Server ("Characters") and Client ("LocalCharacter")
- Studio calls used: ~38 (the extra calls beyond a typical round went to chasing down and resolving the Edit-mode Balance require()-cache anomaly in Test 6/8)

ISSUES FOUND: 0

WAITING ON AIDEN:
- None

VERDICT: PASS
