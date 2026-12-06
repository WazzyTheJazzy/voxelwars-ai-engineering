=== REVIEW REPORT ===
Cycle: 14
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-014/luau-reviewer-client.md
Architecture: gamemaster/architecture.md (Script Modifications "Cycle 14", lines 5840-6291; Build Order M5a step 4 focus, lines 10701-10729)
Task: M5a Open Sea foundations: review the client change (StarterGui.ShipHud.HudController) and the Harbor-mode regression across every touched script and the M5a world.
Scope: MEDIUM. 2 scripts read in full (HudController 2011 + MatchmakingRules 63 = 2074 lines), plus every change hunk with its context and the tail of the other 6 changed scripts (ShipRegistry 80-119, 250-479 and 600-789 to the end; Main 1-300, 396-547 to the end; CannonService 78-102, the hunks and 400-428 to the end; ShipController 60-115 and 430-459 to the end; AiShipService 640-674 to the end; Balance, every hunk and 640-661 to the end). 17 integration points checked. Out of scope: a full line-by-line read of the 6 server scripts and the live-safety rule, which the parallel reviewer owns (luau-reviewer-server.md). Overlap here is limited to Harbor behaviour.
Completeness: HudController and MatchmakingRules read to their last line (2011/2011, 63/63, matching the Studio inventory). Studio equals mirror 14a: line counts and bytes match for all 39 scripts, and djb2 matches `.mirror-manifest.json` for the 8 changed scripts plus GuideView, GuideRules, GuideTrail, GuideTrailRules, DeckFollow, ProjectileService, CourseService, TutorialService and BoardingService. `git diff --stat 72b5312 19a3f42 -- gamemaster/src-mirror` shows only the 8 spec'd scripts and the manifest changed, so every byte-identical script is byte-identical.
Play session: none (get_studio_state: Edit only). I started no session and read the Edit datamodel only.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- Mirror 14a: remote-audit 0, exploit-lint 0, content-lint 0, schema-guard 0 (PlayerSchema byte-identical at v2), selene 0, stylua 0. Nothing to judge.

ISSUES: 3 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 3)

#1 [LOW]: conditionsAllow's comment still describes InSparringOnly as SparringWaters (the scripter's own LOW #1)
Location: StarterGui.ShipHud.HudController:1404-1406   (mirror: StarterGui/ShipHud/HudController.client.luau:1406)
Expected: the comment names the filter's zone as the code reads it, `_cannon.fireZone` (architecture line 2139).   Actual: "InSparringOnly unless your ship is inside SparringWaters." This is true in Harbor mode (fireZone == inSparring every frame) and wrong in OpenSea mode (fireZone = InSafeZone == false).
Impact: none at runtime. The next reader of the filter is misled about the OpenSea zone. The spec's HudController change list (a-e) did not include this comment, so the scripter followed the spec. The fix is one comment line.
Fix: luau-scripter — on the next touch of HudController, replace line 1406 exactly (lines 1404-1405 unchanged). No local is added, so the +33 headroom holds.
Current code:
```lua
-- unless your ship is inside SparringWaters.
```
Replacement code (complete block, paste as-is):
```lua
-- unless your ship is in the cannon zone (_cannon.fireZone: SparringWaters in Harbor mode, and
-- [cycle 14] outside every SafeZone in OpenSea, from your ship's InSafeZone).
```

#2 [LOW]: publishMotion's comment still says a ship pins on a buoy
Location: ServerScriptService.Services.ShipController:103-104   (mirror: ServerScriptService/Services/ShipController.luau:104)
Expected: from cycle 14 the 16 course-buoy Float/Lamp parts are CanCollide false (architecture line 4683, "No ship pins on a course buoy"; verified in Studio: all 8 BuoyCourse buoys read cc=false cq=true).   Actual: "so a ship pinned on a buoy reads 0 and the HUD, the wake and the tutorial see the stop."
Impact: none at runtime. The measured-speed rule is still right for a pin against a pier, a cove arm or the shore. Only the example is now impossible.
Fix: luau-scripter — on the next touch of ShipController, replace the two comment lines.
Current code:
```lua
-- Speed is measured, never the commanded speed (bug #13): the horizontal speed of HullRoot's
-- assembly, so a ship pinned on a buoy reads 0 and the HUD, the wake and the tutorial see the stop.
```
Replacement code (complete block, paste as-is):
```lua
-- Speed is measured, never the commanded speed (bug #13): the horizontal speed of HullRoot's
-- assembly, so a pinned ship (on a pier or the shore; [cycle 14] course buoys no longer collide)
-- reads 0 and the HUD, the wake and the tutorial see the stop.
```

#3 [LOW]: the guide trail's world route knows only Pier1, so from Pier2 or Pier3 it crosses open water
Location: ReplicatedStorage.Shared.GuideTrailRules:709-726 (worldRoute) with ReplicatedStorage.Shared.Config.Balance:371-376 (Guide.Trail.PierEntry (0,0,246), PierHalfWidthStuds 12, PierShoreZ 244)   (mirror: ReplicatedStorage/Shared/GuideTrailRules.luau:720)
Expected: the architecture accepts this for M5a ("A harbor uses Pier1 only (the lane exit and the guide trail know only Pier1)", Balance :95-96, architecture line 4095), and GuideTrailRules must stay byte-identical this cycle.   Actual: in Harbor mode a player can now walk from the beach onto Pier2 (x 68..92, z 172..244) or Pier3 (x -92..-68), which did not exist before cycle 14. During a walk-to-ship cue, `|fx - 0| > 12` sends the route through PierEntry (0,246), so its first leg runs diagonally from the pier across the water between the piers (for example (-80,200) to (0,246) crosses x -68..-12 at z about 207-239).
Impact: a cosmetic mis-guide only on an off-path detour. A kid who follows it steps into the water, the swim cues and the ladder take over, and the ReturnButton rescue is still available, so the tutorial still completes. It matters more when Pier2/3 carry guided players (open sea from M5b/M5e). No code change this cycle.
Fix: architect — record it against M5b/M5e: a PierEntry per pier (or the nearest pier's shore end) in Guide.Trail and worldRoute before any guided flow starts on Pier2/3. computer-player can confirm the current look by walking onto Pier3 at walkthrough step 1 (see Not confirmed).

KID SAFETY:
- Paid grants: no purchases in place (script_grep "PurchaseFinished": 0; MarketplaceService: 0 hits in the mirror)
- ProcessReceipt count: 0, no products sold (script_grep "ProcessReceipt": 0)
- PolicyService: not applicable, no paid random items or trading (PolicyService: 0 hits)
- Free text between players: none. search_game_tree TextBox: no instance in the place; FilterStringAsync: 0 hits; the cycle adds no text, label or Content row
- Client-supplied amount/reward/position/outcome: none. HudController fires only Helm_Command and Cannon_Command (a row index), Ship_ReturnRequest and Cargo_Drop (no arguments); no remote is added (REQUIRED_REMOTES still 7) and no new FireServer site exists. InSafeZone and ServerMode are server-written attributes the client only reads for a cosmetic prompt filter.

VERIFIED CORRECT:
- Security:
  - The HUD change is display-only. `conditionsAllow` (1407-1421) hides InSparringOnly prompts unless `_cannon.fireZone`. The server still refuses CannonPrompt and Fire outside `CannonService.inCannonZone` (CannonService:96-100, called at the prompt handler and at Fire).
  - The client never decides the zone for the server.
  - The HUD reads `ReplicatedStorage.ServerMode`, which Main writes once at boot (Main:142) and restores on any change (Main:144-149, write only on a difference, so it cannot loop).
  - `Balance.Server.OpenSeaEnabled = false` appears exactly once (Balance:499). It is read only in Main:130 and reaches MatchmakingRules, where a live server is a Harbor unless the value is exactly true (MatchmakingRules:48). DevServerMode is read only under IsStudio (Main:133).
- Data: no DataStore, schema or store module touched (PlayerSchema, PlayerData and BankService byte-identical against 72b5312; MemoryStoreService, TeleportService and IsFriendsWith: 0 hits).
- Memory and lifecycle:
  - HudController adds no connection, table, thread or top-level local. `fireZone` is one boolean field on `_cannon`, recomputed from fresh reads on every Heartbeat in `refreshInSparring` (1797-1818, called at 1831).
  - A nil InSafeZone, a nil own ship or a respawned ship read `fireZone = false` (hidden, fail-closed cosmetic) on the next frame, so no state goes stale.
  - The edge test `inSparring ~= _cannon.inSparring or fireZone ~= _cannon.fireZone` refilters only on a change.
  - Prompts that stream in later are filtered by `considerPrompt -> applyFilter` against the current `_cannon.fireZone`.
- Harbor behaviour unchanged (the Build Order step 4 list):
  - HudController: in Harbor (and while ServerMode is nil) `fireZone = inSparring` on every frame. Both start false (324-346), so the filter, the GateArrow (983 keeps `_cannon.inSparring`) and `refilterAll` see exactly the pre-cycle edges.
  - Compile headroom: loadstring (compile only, never run) compiles the Source as-is and with +33 injected top-level locals. At +34 it fails with "Out of local registers ... exceeded limit 200", so the headroom is exactly +33, unchanged.
  - ShipRegistry: `berthOrder()` returns `HarborBerthOrder {1,2,3,4}` in Harbor (ShipRegistry:99-103), the old `BerthOrder` values. A sink respawn's held berth comes from that same order and passes `table.find(order, preferredBerth)` (:384). The only spawnFor callers are Main:277 (join), Main:414 (DevHooks Respawn) and ShipRegistry:644 (sink respawn).
  - ShipRegistry boot: `_bootMode` is set at the top of init (:290), and ShipRegistry.init is the first init (Main:196), after step 4 (Main:129-149). In Harbor the init warnings are all quiet: 8 Berth-tagged parts equals BerthCount 8, both orders are valid with pivots, and 1 SafeZone part exists.
  - The removed key `World.BerthOrder` is read nowhere (grep: only HarborBerthOrder and OpenSeaBerthOrder, in Balance and ShipRegistry).
  - CannonService: `inCannonZone` is exactly `inSparring` when the mode is not OpenSea (:96-98).
  - ShipController: InSafeZone is written only when `isPlayerShip` and OpenSea (:111-113), so Harbor ships never carry it.
  - AiShipService: the deferred spawn returns early only when the mode is not "Harbor" (:662, HARBOR_MODE = "Harbor" at :33), so the Harbor practice ship spawns as before.
  - Other Harbor gates: ChartService (:243, :282), ShipwrightService (:140, :229), BoardingService (:426) and ClimbPrompt OwnerOnly (ShipRegistry:426) now read the cached boot mode, which is "Harbor" in every Harbor server, so they give the same results.
- Buoy collision (16 course Float/Lamp parts now cc=false, cq=true; the SparringBuoy was already cc=false cq=false):
  - CourseService counts a gate by the hull inside the GateTrigger (header :2), not by collision.
  - No script has a Touched handler (grep: 0).
  - AgentControl and the other helpers in scripts/ reference no buoy, raycast or CanCollide.
  - GuideView's pin rule (`pinDirectionFor`, :683-704, PinBuoyStuds 40) only picks a turn direction once a pin exists. A buoy can no longer cause a pin, and nothing else collides near the gates (Ships/Ships and AiShips/Ships are non-colliding, Main:42, :60). The rule is inert there, not wrong.
  - ProjectileService (:179-184, RespectCanCollide) balls now pass through course buoys. The nearest buoy is 147 studs outside SparringWaters (Balance:451, Center (-360,0,-360), radius 150), and the longest shot is about 198 studs (BallSpeed 160, BallGravity 60, pitch +12, 6-stud muzzle). Only an outward shot from the ring's edge could ever reach a buoy, and it now splashes behind it. Player balls damage only AI ships, so nothing changes in the fight.
  - DeckFollow (:50-53) rays pass through buoys, which matches characters now passing through them too. No flow needs a player to stand on a buoy.
  - GuideTrail world rays and CargoService.dropRay do not respect CanCollide, and the buoys keep CanQuery true, so trail height cells and a chest dropped over a buoy behave as before.
- M5a world against the code:
  - Berth1-8 Bollards carry BerthIndex 1-8 (Berth, Interactable tags), each with an `OwnerOnly=true` BoardPrompt. Their ShipPivots are at (±25,0,200), (±25,0,110), (55/105,0,200) and (-55/-105,0,200).
  - The HUD's berth filter (1434-1442) shows a berth prompt only when your ship's BerthIndex equals the bollard's, so in Harbor every Berth5-8 BoardPrompt stays hidden for everyone. BoardingService binds every Berth-tagged bollard (:549-568, :721-724) and refuses a BerthIndex mismatch (:382-388).
  - ReturnButton / Ship_ReturnRequest boards you to your ship (`boardTo`, BoardingService:509-546) and never reads a berth.
  - CourseService.laneExitPoint (:143-160) and GuideView.shipPivotFor (:648-666) find `Berth<N>` generically, and a Harbor ship is always at 1-4.
  - GuideView.nearestBollard (PierAvoidStuds 40) keeps each Pier1 ship's own bollard as the nearest: Berth2's is 15 studs away, Berth5's 45. Near Pier2/3 it correctly treats them as a pier alongside.
  - HarborSafeZone reads CanCollide false, CanQuery false, CanTouch false, Anchored, Transparency 1, CastShadow false. No ray, spatial query, camera popper, mouse pick, prompt line of sight or touch sees it, including GuideTrail's world rays, which would otherwise read the harbor as land at y 152.
  - M4 home point: HarborMoorPoint (-80,0,110) lies 62 studs south of Pier3's head (z 172), with no collidable part within 20 studs.
- Cross-system:
  - The CANNON keys "ServerMode", "OpenSea" and "InSafeZone" match Main:142, the MatchmakingRules OPEN_SEA_MODE and ShipController:112.
  - HudController's changes equal the spec text (a-e) line for line, and the MatchmakingRules source equals the spec's CREATE block.
  - No client script reads ServerModeReason, SafeZone or berth orders.
- Conventions:
  - All 39 scripts are `--!strict`.
  - No new `wait(`, `spawn(`, `delay(`, `loadstring` or TODO (every `spawn(` hit is a `*Respawn`, `despawn` or `ProjectileService.spawn` name).
  - New string constants live in CANNON and new tunables in Balance.
  - The HUD's +0 top-level locals match the spec. StyLua and Selene are clean per the gate.
- Not confirmed (runtime):
  - OpenSea HUD behaviour (session O, step O5a): the CannonPrompt hidden at the berth (InSafeZone true) and shown after leaving the HarborSafeZone box.
  - Issue #3's trail from Pier3: computer-player can walk onto Pier3 (x -80, z 200) during the walk-to-ship cue and screen_capture the chevrons.
  - Strict type analysis: loadstring proves syntax only, and the Script Analysis widget is not readable through the MCP. By inspection the new expressions type as boolean.
  - The Edit datamodel currently has no ReplicatedStorage.ServerMode, no ServerStorage.DevServerMode and no AgentHelpers, so session H will read `reason=StudioDefault`.

WAITING ON AIDEN:
- None

FIX ORDER: n/a (three independent comment and design notes; #1 and #2 ride the next touch of their scripts; #3 goes to the architect's M5b/M5e notes)

VERDICT: PASS
