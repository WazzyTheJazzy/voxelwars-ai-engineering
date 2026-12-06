=== SCRIPTER REPORT ===
Cycle: 9
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-009/luau-scripter-a.md
Architecture: gamemaster/architecture.md (M2 Fight revision, commit 489167c)
Mode: E cross-cutting
Task: M2 Fight (TYPE B), Build Order step 3, PART A only: Balance, Content, CannonMath; Remotes.Cannon_Command; ShipRegistry, ShipController, SeatStation, BoardingService, HelmService, HullService, ProjectileService, CannonService, CourseService, TutorialService, AiShipService, Main. No client script or UI was touched.

SCRIPTS CREATED:
- game.ReplicatedStorage.Shared.CannonMath (ModuleScript, 101 lines), djb2 3783585277, 3575 bytes — the pure ballistics: step, muzzleCFrame, flatRange, solvePitchDeg, aimAt; TRUNNION_Y 1 and MUZZLE_LENGTH 1.5 (Cannon.json contract), also exported.
- game.ServerScriptService.Services.SeatStation (ModuleScript, 387 lines), djb2 615391593, 12836 bytes — HelmService's seat protocol keyed by seat: bind, sit, unseat, forceRelease (the claim first, then the SeatWeld, and an unclaimed occupant handed back), occupantOf, unbind, clear. The exit is the helm's three steps, plus the cycle-9 Sinking branch (wait for the weld, then hand back, never placed). Its warnings name the seat, e.g. "SeatStation: the CannonPort2.CannonSeat exit for <player> placed, not handed back".
- game.ServerScriptService.Services.HullService (ModuleScript, 729 lines), djb2 3033376296, 23426 bytes. It covers:
  - bindShip for every ship: MaxHealth is Ai.Health or Hull.MaxHealth, and it sets the attributes and binds the BailPrompt;
  - applyHit's rules 1-5 (a ball from neither a player nor an AI ship never lands);
  - holes from the damage credit, on the hit's side and nearest along Z, adopted through ShipRegistry.adoptPart (the RepairPrompt is destroyed on AI ships);
  - Leak only after FightComplete; the AI-hit bookkeeping (hitters, PracticeHits, PracticeHit toast), only while the shooter is in the game;
  - water at Hull.CheckHz for player ships only, with the live-duel cap and published in 0.01 steps;
  - the RepairPrompt and BailPrompt handlers;
  - beginSinking once, then the settle thread (smoothstep to Sink.DepthStuds over Sink.Seconds), ending in sinkDespawn or onSunk followed by despawnAi;
  - the onHit / onSinking / onSunk listeners, each in pcall with one warning per listener;
  - onFightComplete, restoreIfIdle and clear.
- game.ServerScriptService.Services.ProjectileService (ModuleScript, 211 lines), djb2 1927583660, 6602 bytes — spawn (capped at MaxBallsInFlight) clones ProjectileParts.Cannonball into Workspace.Projectiles: Anchored, non-colliding, Cannonballs group, FromShipId. Each ball has its own RaycastParams (Exclude {firingShip, Projectiles}, group Cannonballs, IgnoreWater false, RespectCanCollide true). The Heartbeat steps with CannonMath.step at Cannon.BallGravity: one raycast per ball, one BulkMoveTo for all, each ball in pcall. Impact is Water / Hull (HullService.applyHit true) / World; the ball parks invisible and is destroyed after ImpactHoldSeconds.
- game.ServerScriptService.Services.CannonService (ModuleScript, 413 lines), djb2 1701242066, 13719 bytes. It covers:
  - bindShip (player ships only): baseC0, the four cannon attributes, the prompt reach, SeatStation.bind with the ExitOffset exit;
  - the CannonPrompt checks 1-7 in the architecture's order;
  - onClaim with the claim token and a load timer that waits for the latest of now + LoadSeconds, the player's readyAt and the cannon's readyAt; onRelease;
  - Cannon_Command, validated in the Data Flow order (the per-kind rate-limit key first, from the raw payload; then type, integer, NaN and range; the seat; the ship; the state);
  - Aim (clamped, with the AimMotor.C0 write); Fire (Loaded, both readyAts, inside SparringWaters, with a server-computed muzzle); LeaveCannon (unseat);
  - forceRelease of the four seats on HullService.onSinking; unbindShip; clear.
- game.ServerScriptService.Services.AiShipService (ModuleScript, 633 lines), djb2 2183183207, 22457 bytes. It covers:
  - the deferred spawn of Ai.MaxShips practice ships;
  - Think at Ai.ThinkHz over a snapshot, each ship in pcall;
  - heading-based steering through setAiIntent, with every carrot clamped to the leash;
  - Patrol: restoreIfIdle, the nearest valid target, the waypoint advance (arrived, or passed);
  - Approach: the side step, then the entry point E, then the duel point P; the 90 s timeout calls despawnAi and respawns at P straight into Duel, with no 15 s respawn and no PracticeBack;
  - Duel: holds anchored; fires only while Provoked, every FireIntervalSeconds, holding fire at MercyHoles; the cannon on the target's side nearest the target; aim error in a flat disc, clamped aim, the AimMotor look;
  - onHit provocation (only the duel target's owner; with no target, a valid-target hitter becomes the target); onSinking; the respawn with PracticeBack (only when a ship really spawns, only to players with FightStep >= 1); clear.

SCRIPTS MODIFIED:
- game.ReplicatedStorage.Shared.Config.Balance (ModuleScript, 327 -> 454 lines), djb2 3444285963 -> 951464604, 13865 -> 19892 bytes [surgical]. Every M2 row of Config is added at its default:
  - RemoteCooldowns: Cannon_Aim/Fire/Leave, CannonPrompt, RepairPrompt, BailPrompt, and no Cannon_Command key;
  - Guide: FightEnabled, AimYawToleranceDeg, AimPitchToleranceDeg (50 keys);
  - Guide.Trail: ObstacleNames + 4 cannons, MaxVertices 14, CannonStandStuds (50 keys);
  - the Cannon, Hull, Sink, Sparring and Ai tables, and the 9 M2 Ui rows;
  - two Ai rows the architecture states only as literals: PassedWaypointDeg = 100 and SideStepMarginStuds = 10 (ISSUES #5).
  - Everything is deep-frozen as before.
- game.ReplicatedStorage.Shared.Config.Content (ModuleScript, 182 -> 314 lines), djb2 1867563909 -> 1835774481, 5626 -> 10325 bytes [surgical]:
  - the tables CannonCommands (6), FightSteps (5), AiRoutes.Sparring (keyed by Id, asserted), Messages 6 -> 14, GuideButtons + 6 CannonCommand rows;
  - the lookups CannonCommandIndex and FightStepIndex;
  - the types CannonCommand, FightStep, AiRoute and AiLivery, with GuideButton.CannonCommand added.
- game.ServerScriptService.Main (Script, 158 -> 204 lines), djb2 3163133240 -> 2715002520, 6612 -> 9487 bytes [surgical]:
  - registers the Cannonballs, SinkingShips and AiShips groups and the 15 non-colliding pairs;
  - creates Workspace.Projectiles and asserts Cannon_Command;
  - the init order ShipRegistry, ShipController, BoardingService, HelmService, HullService, CannonService, ProjectileService, CourseService, TutorialService, AiShipService;
  - the PlayerRemoving order TutorialService, CourseService, CannonService, HelmService, HullService, AiShipService, BoardingService, then ShipRegistry.despawn.
- game.ServerScriptService.Services.ShipRegistry (ModuleScript, 374 -> 705 lines), djb2 1325783432 -> 3677139778, 11872 -> 23537 bytes [rewrite]:
  - release knows AI ships too and guards re-entry; _aiShips is cleared last;
  - spawnAi: Ai_<n>, strip, livery, AiShips group, Atomic, the Destroying hook, and SetNetworkOwner(nil) in pcall;
  - despawnAi, getShipById (player and AI), getAiShips, adoptPart (with its own ownership re-assert and no ShipController require);
  - spawnFor(player, preferredBerth?) with held berths; sinkDespawn with one retry after Sink.RespawnSeconds, then HarborFull and the hold freed;
  - onShipRespawned; despawn cancels a pending respawn and frees a held berth first.
  - The spawn steps are shared helpers now (applyHullPhysics, setSpawnAttributes, goLive), so M1 spawnFor behaviour is unchanged.
- game.ServerScriptService.Services.ShipController (ModuleScript, 365 -> 448 lines), djb2 2830935710 -> 1283141074, 11970 -> 15139 bytes [surgical]:
  - the state gains seaHold, rideOffset and halted;
  - a halted ship stops at Anchor.Deceleration, with no turn and no out-of-bounds turn;
  - setAiIntent (AI only), setHalted, setRideOffset (SeaHold's Y only), count();
  - Workspace.Ships "AttachedShips" is written on every attach and detach.
- game.ServerScriptService.Services.BoardingService (ModuleScript, 484 -> 523 lines), djb2 942229552 -> 2835931115, 16436 -> 18004 bytes [surgical]:
  - isAboard is false on a Sinking ship;
  - Sinking guards in onBoardPrompt (after the ship lookup), onClimbPrompt (after the rate limit and guard) and boardTo (backstop);
  - bindShip returns for OwnerUserId 0;
  - the onShipRespawned listener boards the owner and then sends ShipBack.
- game.ServerScriptService.Services.HelmService (ModuleScript, 418 -> 456 lines), djb2 1652539488 -> 1578973336, 14144 -> 15584 bytes [surgical]:
  - forceRelease: the claim first, then the SeatWeld whenever there is an occupant, and an unclaimed occupant is handed back;
  - onHelmPrompt refuses a Sinking ship right after the rate limit;
  - the owner's re-claim unseats on a Sinking ship;
  - bindShip returns for AI ships with no warning.
- game.ServerScriptService.Services.CourseService (ModuleScript, 239 -> 285 lines), djb2 1909831970 -> 923457331, 7615 -> 9205 bytes [surgical]:
  - Sinking ships are skipped;
  - after the course, while the fight chain runs, NextGateBearingDeg and RelDeg point at the lane-exit point, then Sparring.Center; NextGateIndex is untouched;
  - laneExitPoint and publishBearing are factored out, with M1 behaviour identical.
- game.ServerScriptService.Services.TutorialService (ModuleScript, 202 -> 294 lines), djb2 3358536576 -> 164186520, 6408 -> 9666 bytes [surgical]:
  - start sets FightStep 0, FightComplete false, PracticeHits 0 and ShipsSunk 0;
  - FightStep becomes 1 in the tick TutorialComplete is set;
  - the fight chain runs one step per tick, FightStepDone(step) on each, and past the last row FightComplete plus pcall(HullService.onFightComplete);
  - the five checks InSparring, AnchoredInSparring, AtCannon, FirstHit and SankPractice; init warns for a FightSteps row with no check.
- Write discipline for every script:
  - The whole new Source was authored and StyLua-formatted in a local tree, then Selene-checked (0 errors, 0 warnings).
  - In Studio, the old Source was hash-asserted and each hunk was asserted present and unique. [surgical] builds the whole Source from those hunks; [rewrite] and new scripts carry the whole Source.
  - The result's djb2 and bytes had to equal the local file's. It was compiled with loadstring, then assigned as one Source and read back by djb2, bytes and lines.
  - The local final tree is in the session scratchpad, at scratchpad\c9a\src-mirror.

REMOTES:
- Cannon_Command (RemoteEvent, client->server, payload: commandIndex: number, an integer index 1-6 into Content.CannonCommands: AimLeft, AimRight, AimUp, AimDown, Fire, LeaveCannon) fired by StarterGui.ShipHud.HudController (PART B, not yet written: see ISSUES #1), handled by ServerScriptService.Services.CannonService
- Ui_Notify (RemoteEvent, server->client, payload: messageIndex: number, arg: number?) fired by ServerScriptService.Services.ShipRegistry, BoardingService, CourseService, TutorialService, HullService, AiShipService, HelmService; handled by StarterGui.ShipHud.HudController (unchanged; M2 adds rows 7-14: FightStepDone, PracticeHit, PracticeSunk, PracticeBack, Leak, HolePatched, ShipSinking, ShipBack)
- Helm_Command, Ship_ReturnRequest: unchanged handlers (the Sinking guards were already in place).
- Server-side prompts (no remote), all with the rate limit first, then the character guard, owner, state and reach: CannonPrompt (CannonService), RepairPrompt and BailPrompt (HullService).

INTERFACE CONTRACT:
- Attributes (one writer each):
  - Player: FightStep (0..6) and FightComplete, set by TutorialService. PracticeHits and ShipsSunk: TutorialService zeroes them at start, and HullService counts them. AtCannon: CannonService (via SeatStation onClaim/onRelease). Readers: TutorialService, AiShipService, HullService, CourseService; the HUD and guide in part B.
  - Ship: MaxHealth, HullHealth, WaterLevel (0.01 steps), Holes and Sinking, set by HullService. AiState, DuelTargetUserId and Provoked on AI ships, set by AiShipService. Route and AiState at spawn, and OwnerUserId 0, ShipId and BerthIndex 0 on AI ships, set by ShipRegistry. Readers: BoardingService, HelmService, CourseService, CannonService, HullService (Provoked, DuelTargetUserId), ShipVisuals and the HUD (part B).
  - Cannon Model: Loaded, AimYawDeg, AimPitchDeg and Gunner, set by CannonService (player ships only). The HolePatch clone's HoleSlot, set by HullService.
  - Cannonball: FromShipId and Impact ("Water", "Hull" or "World"), set by ProjectileService.
  - Workspace.Ships: AttachedShips, set by ShipController.
- Functions part B relies on: CannonMath.step/muzzleCFrame/flatRange/solvePitchDeg/aimAt; Content.CannonCommandIndex, FightStepIndex and AiRoutes.Sparring (keyed by Id); Content.MessageIndex rows 7-14.
- Config keys (new, all at the architecture's defaults):
  - Balance.RemoteCooldowns: Cannon_Aim 0.1, Cannon_Fire 0.3, Cannon_Leave 0.3, CannonPrompt 0.5, RepairPrompt 1.2, BailPrompt 0.8.
  - Balance.Cannon: YawLimitDeg 24, PitchMinDeg -5, PitchMaxDeg 12, AimStepDeg 3, BallSpeed 160, BallGravity 60, Damage 20, LoadSeconds 1, ReloadSeconds 3, MaxBallsInFlight 24, BallMaxLifeSeconds 6, ImpactHoldSeconds 0.2, PromptMaxDistance 8, AimLiftStuds 2, ExitOffset (0,0,4).
  - Balance.Hull: MaxHealth 100, HoleThresholdDamage 15, HolesMax 6, WaterPerHolePerSecond 0.01, BailAmount 0.1, SinkDepthAtFull 3, RepairHealth 15, PracticeWaterCap 0.8, RepairHoldSeconds 1.5, BailHoldSeconds 1.0, RepairPromptMaxDistance 12, BailPromptMaxDistance 10, CheckHz 5.
  - Balance.Sink: Seconds 8, DepthStuds 7, RespawnSeconds 8.
  - Balance.Sparring: Center (-360,0,-360), RadiusStuds 150.
  - Balance.Ai: MaxShips 1, Health 60, Damage 10, RespawnSeconds 15, ThinkHz 4, PatrolSailNotch 1, ArriveStuds 40, LeashStuds 190, DuelRangeStuds 70, DuelLeadStuds 130, KeepAwayStuds 40, SideStepMarginStuds 10 (new), PassedWaypointDeg 100 (new), ApproachTimeoutSeconds 90, SteerHardDeg 20, SteerCenterDeg 5, FireIntervalSeconds 6, AimErrorStuds 14, MercyHoles 2, SinkCreditSeconds 30.
  - Balance.Ui: SinkBubbleRate 30, SinkFadeSeconds 2, PuffCount 8, SplashCount 20, ChipCount 12, ConfettiCount 40, EffectSeconds 1, EffectSpeed 10, AimRepeatSeconds 0.15.
  - Balance.Guide: FightEnabled true, AimYawToleranceDeg 8, AimPitchToleranceDeg 2.
  - Balance.Guide.Trail: ObstacleNames + CannonPort1/2 and CannonStarboard1/2 (7 entries), MaxVertices 14, CannonStandStuds 4.
- Authority: the server owns every muzzle (from the cannon pivot and the server's own aim state), every ball step and hit (HullService.applyHit's who-fired rules), all health, holes, water, sinking and respawns, the AI's targeting, provocation and fire, every fight-step decision, and all ship motion (setAiIntent is AI-only, and SeaHold's only writer is ShipController). The client sends only a CannonCommands index. Kid safety by construction:
  - No script writes a Humanoid's Health or MaxHealth, or creates a blast or burning object; the 7 greps read 0.
  - Cannonball rays run in the Cannonballs group, which is non-colliding with Characters, LocalCharacter, SinkingShips and Gangplanks.
  - A player's ball damages only an AI ship, and an AI's ball only its provoked duel target's ship.

INSTANCES CREATED: (non-script instances)
- game.ReplicatedStorage.Remotes.Cannon_Command (RemoteEvent) — the M2 cannon remote; proved by listing Remotes: Cannon_Command, Helm_Command, Ship_ReturnRequest, Ui_Notify.
- None else persistent. Workspace.Projectiles is created by Main at run time (seen in play). Every play-session test object was discarded when play stopped. Edit Workspace is still Map, Terrain and Camera (159 BaseParts excluding Terrain), and ServerStorage is still ShipTemplates, M2TemplateBackup and ProjectileParts.

ASSETS USED:
- None

SCHEMA MODULE: N/A (M2 is session-only; no DataStore)

FIXES APPLIED: (mode E)
- N/A

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
  - A final listing shows 26 scripts, every part-A hash equal to the local reviewed file, and `--!strict` on line 1 of each.
  - The script_read tails of HullService (715-729) and AiShipService (620-633) end in `return table.freeze(...)`.
  - The 11 untouched scripts are unchanged by djb2/bytes/lines:
    - GuideRules 2602603599, GuideTrailRules 3144010475, ShipMath 1792200756, VoxelParts 3777051255, RateLimiter 2139290368;
    - GuideTrail 952763621, GuideView 376303810, HudController 4103206372, UIAnimations 3772548571, DeckFollow 1453872251, ShipVisuals 197502950.
- [ ] Remote cross-reference: every client fire has a server handler with the same payload; every handler has a caller (R1)
  Cannon_Command's caller is HudController, which is part B. A scratch mirror gate of the final tree reports exactly one blocking finding, R1 on Cannon_Command (ISSUES #1). Every other remote cross-references.
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 0 (script_grep "ProcessReceipt": no matches)
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3)
  - Cannon_Command's per-kind key comes first, chosen from the raw payload.
  - CannonPrompt, RepairPrompt and BailPrompt: rate limit, guard, owner, not Sinking, then TutorialComplete + in-zone (cannon) or aboard (hull), then reach.
  - The handler argument is `commandIndex: unknown`.
  - In play, the payloads "5", NaN, 0, 7 and 2.5 changed nothing (AimYawDeg stayed 0), and a second Fire inside the reload fired no ball.
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = N/A (no DataStore in M2); exploit-lint 0 findings over 26 files
- [x] No magic numbers outside Balance; no loadstring in game code (E3); no permission flag false (E2)
  - The named file constants are structural, not tunables: TRUNNION_Y and MUZZLE_LENGTH (the Cannon.json contract, as specified), WATER_STEPS_PER_UNIT 100 (the Data Flow's 0.01 publish step), FULL_WATER 1, SINK_RESPAWN_RETRIES 1 ("retries once"), and MIN_FLAT_LENGTH 1e-3.
- [x] Instances proved with search_game_tree / inspect_instance
  Proved with execute_luau listings: the Remotes children, the Workspace/ServerStorage children and the part count.
- [x] get_console_output clean (or: 6 lines, listed under ISSUES)
  - Edit: clean apart from MCP-internal lines.
  - Play: the server LogService shows 0 warnings and 0 errors through two sessions.
  - The client shows 6 expected interim GuideView lines ("ShipHud has no button named FireButton", and the same for AimLeft/AimRight/AimUp/AimDown/LeaveCannon; ISSUES #4).
- [x] Kid-safety greps, each Luau pattern on its own over every script, 0 hits each:
  - `Explosion`
  - `Instance%.new%(%s*["']Fire["']`
  - `TakeDamage`
  - `%.Health%s*[%-%+%*/]?=[^=]`
  - `%.MaxHealth%s*[%-%+%*/]?=[^=]`
  - `BreakJoints`
  - `ChangeState%(Enum%.HumanoidStateType%.Dead`
  - script_grep is case-insensitive, so HullService's private fields were renamed hullHealth/hullMaxHealth to keep the Health pattern at 0.
- [x] Edit checks on unparented clones of ReplicatedStorage.Shared: `0 failed`. They cover:
  - CannonMath: flatRange 58.42 / 71.55 / 97.15, solvePitchDeg -0.474, aimAt 18.435 deg / 4.160 deg, muzzleCFrame (0,1,-1.5), step, and out-of-range nil.
  - Content: 14 Messages, 6 CannonCommands, 5 FightSteps, 14 GuideButtons; Fire = 5 and LeaveCannon = 6; no row with both Command and CannonCommand; every CannonCommand's Button equals its row Id; no Id shared between HelmCommands and CannonCommands; the six waypoints at radius 130 +- 1.
  - Balance: Guide 50 keys, Trail 50 keys, deep-frozen, every M2 row at its default, and no Cannon_Command key.
  - The untouched cycle-8 GuideRules.validate() and GuideTrailRules.validate() both return empty against the new Balance and Content.
- [x] Scratch Foreman mirror gate over the final 26-file tree: remote-audit 1 (R1, above), exploit-lint 0, content-lint 0, selene 0 (exit 0), stylua 0 dirty.
- [x] Play-session boot (final code), server datamodel:
  - Workspace.Ships.Ai_1 exists at once, with AiState "Patrol", OwnerUserId 0, HullRoot:GetNetworkOwner() nil, 0 ProximityPrompts, 0 Interactable-tagged descendants, and SailFull #e8483b. All 175 BaseParts are in AiShips, and the ship moved 57.6 studs in 5 s.
  - Workspace.Ships AttachedShips 2 = 2 children, and Workspace.Projectiles exists.
  - The M1 flow boots: Ship_45671162 is at Berth1's pivot (-25,0,200) with TutorialStep 1 and FightStep 0.
  - CollisionGroupsAreCollidable matches the architecture for all 22 pairs checked:
    - false for the 15 M2 pairs and the 3 M1 pairs;
    - true for (Cannonballs, Ships), (Cannonballs, Default), (Cannonballs, AiShips) and (AiShips, Default).
  - The player's Humanoid is 100/100.
  - Play stopped; get_studio_state reads Edit.

RUNTIME EXERCISE (first play session, a test harness only; the player attributes were set by execute_luau to stand in for a finished M1; transports: server PivotTo of the ship and the character, client ProximityPrompt:InputHoldBegin/End, client Cannon_Command:FireServer):
- The fight chain. Ship anchored at (-330,0,-300):
  - FightStep went 1 -> 2 -> 3 by itself (InSparring, then AnchoredInSparring).
  - Ai_1 went to Approach against the player.
  - It orbited its entry point (126-stud turn radius), and the 90 s approach timeout replaced it.
  - The new Ai_1 spawned exactly at the duel point, ship-local (-70, 0), in Duel and anchored. AttachedShips stayed 2 = 2 children (ISSUES #3).
- The cannon:
  - The CannonPrompt at 5.1 studs seated the player at CannonPort2.CannonSeat with AtCannon true and FightStep 4. Loaded went true after the 1 s load, and Gunner was set. The ship's HullRoot stayed server-owned.
  - 3 x AimRight gave AimYawDeg -9. Fire sent one ball (FromShipId Ship_45671162).
- The hits:
  - 1st hit: practice ship 40/60 with one hole, Provoked true, PracticeHits 1, FightStep 5.
  - The practice ship then returned fire; our hull read 80 with 1 hole and water 0.02, capped, with no Leak toast before FightComplete.
  - 2nd hit: 20/60 and the toast "PracticeHit:1".
  - 3rd hit: 0/60 and Sinking; the toasts PracticeSunk and FightStepDone:5; ShipsSunk 1, FightStep 6, FightComplete true.
  - onFightComplete patched our ship to 100/100 with 0 holes and water 0. The Humanoid read 100/100 at every read, and there were 0 blast objects.
- LeaveCannon:
  - SeatPart nil, AtCannon false, Gunner 0.
  - The character was placed at ship-local (-3.98, 8.64, 9.00), and its HullRoot network owner is the player (handed back).
  - No "placed, not handed back" or "timed out" line.
- The practice ship settled and despawned. A bare `Ai_1:Destroy()` round then gave, in the client log: removed:Ai_1, then PracticeBack and added:Ai_1 15.0 s later, with AttachedShips 2 = 2 children and state Patrol (ISSUES #6).
- The loss path:
  - After FightComplete, one hit provoked the new practice ship.
  - It fired twice, then held at 2 holes (mercy); water rose past 0.8 (cap lifted: FightComplete plus a provoked duel) at 0.02/s.
  - Our ship sank, settled and came back at Berth1's ShipPivot (0.00 studs off) with 100/100, water 0 and anchored.
  - onShipRespawned boarded the player at BoardPoint (0, 8.6, 5), client-owned. ShipsSunk and FightComplete were unchanged, and the practice ship went back to Patrol.
- Server LogService: 0 warnings and 0 errors through the whole session.

ISSUES:
#1 [HIGH]: R1 until part B — Cannon_Command has a server handler and no client caller yet
Location: ServerScriptService.Services.CannonService (the Remotes.Cannon_Command.OnServerEvent connection in init)
Expected: a client caller.   Actual: HudController (cycle 8) does not fire it yet.
Impact: none for players until part B ships. The mirror gate blocks on R1 until then: this is the only blocking finding in the scratch gate.
Fix: luau-scripter (part B) — HudController's CannonPanel fires `Cannon_Command:FireServer(Content.CannonCommandIndex[id])`, per the architecture; the gate then clears.

#2 [MEDIUM]: The practice ship can sweep through the anchored target hull, and the cycle-8 DeckFollow can then lock a standing player to the practice ship's deck
Location: StarterPlayer.StarterPlayerScripts.DeckFollow (rayParams, line 47, has no CollisionGroup), triggered by the AiShips-vs-Ships non-collision (by design) during an Approach.
Expected: a player idling on their own anchored deck stays aboard.
Actual: in the first play session the character was placed on deck by the cannon exit and left idle about 2 minutes. It ended in the water with InWater true (hp 100) while a new Ai_1 approached. One read put Ai_1's HullRoot 8.9 studs from the player's root, which means inside our hull.
Mechanism: DeckFollow's down-ray uses the Default group, which collides with AiShips, and deckOf/shipOf accepts any Ship-tagged model. The idle lock can therefore switch to the practice ship's deck and carry the character off. After a ClimbPrompt re-board, the character held (0, 8.6, 5) for 15 s with nothing passing.
Impact: during the fight or the loss drill a child standing still on deck can be carried into the water. There is no damage, but it is confusing, and it breaks FIRE/patch flows.
Fix: luau-scripter (part B, DeckFollow, which is in part B's list anyway) — set `rayParams.CollisionGroup = "LocalCharacter"`, the group this client's character is in. The ray then ignores AiShips and SinkingShips decks, which that character cannot stand on, and this also gives the "lock clears on a Sinking ship" change for free. Architect, optional: an Approach keep-out, so the practice ship never crosses the target hull.

#3 [LOW]: The approach can orbit the entry point until the 90 s timeout
Location: ServerScriptService.Services.AiShipService, approach(), as specified.
Expected: Duel within the 100 s the Fight walkthrough allows.
Actual: in one run, a 126-stud turn radius kept the entry point inside the turning circle, and Duel came only through the 90 s timeout respawn (which worked). A second run passed E by the PassedWaypointDeg rule and headed for P.
Impact: a child may wait up to 90 s at anchor before the duel. This is within spec.
Fix: architect (optional) — e.g. drop E once the practice ship is abaft the target's beam, or widen ArriveStuds for E.

#4 [LOW]: The interim client state until part B
Location: StarterGui.ShipHud.GuideView / HudController (cycle 8, untouched).
Expected / Actual:
- GuideView warns once for each of the 6 CannonPanel buttons it cannot find.
- The cycle-8 prompt filter does not know AfterTutorial, WhenLeaking or InSparringOnly, so the owner sees CannonPrompts and the BailPrompt during the M1 tutorial. The server refuses them all: TutorialComplete, the zone, and water > 0.
Impact: none once part B lands. Do not play-test M1 between part A and part B.
Fix: luau-scripter (part B), as specified.

#5 [LOW]: Ambiguities resolved (noted for the reviewer)
Location: Balance.Ai, AiShipService, CannonService, HullService, BoardingService, Content.
The choices:
- (a) The architecture's literal "100 deg off the bow" and "KeepAwayStuds + 10" became Balance.Ai.PassedWaypointDeg = 100 and Ai.SideStepMarginStuds = 10. 2R (252) is derived from Ship.SailSpeeds and MaxTurnDegPerSec.
- (b) The practice ship's first return shot comes one Ai.FireIntervalSeconds after provocation, not at once.
- (c) The load timer at a claim also waits for the cannon's own readyAt (the latest of the three), so Loaded never shows while Fire would refuse.
- (d) The practice water cap limits growth only: water already above a cap that came back is never cut.
- (e) ShipBack is sent only in the branch that calls boardTo, the architecture's "unless … it calls boardTo and then Ui_Notify(ShipBack)".
- (f) Content.AiRoutes is a table keyed by Id (Content.AiRoutes.Sparring), with each row's Id asserted equal to its key.
Impact: none; each follows the surrounding spec.
Fix: architect — confirm or amend in the next revision.

#6 [LOW]: PracticeBack can reach the client a moment before the streamed-in Ai_1
Location: the Fight walkthrough, step 8 ("Exactly one PracticeBack entry follows it. There is none before it").
Expected: added:Ai_1, then PracticeBack.
Actual: PracticeBack@335.4, then added:Ai_1@335.5. The server spawns the ship before it notifies, but StreamingEnabled streams the Atomic model after the remote arrives.
Impact: a strict reading of the log order could fail a correct build.
Fix: architect / Game Master — judge step 8 by "one PracticeBack within ~1 s of added:Ai_1, and none without a new ship", or have computer-player allow that tolerance.

#7 [LOW]: script_grep is case-insensitive (a luau-notes gotcha)
Location: the MCP's script_grep.
Expected: case-sensitive Luau patterns.   Actual: `%.Health%s*...` matched `state.health = ...`.
Impact: a lowercase field named like a Humanoid property trips the kid-safety greps.
Fix: Game Master — add the gotcha to luau-notes, next to the no-`|` line.

WAITING ON AIDEN:
- None

TOTAL: 15 scripts (6 created, 9 modified), 6157 lines
READY FOR REVIEW
