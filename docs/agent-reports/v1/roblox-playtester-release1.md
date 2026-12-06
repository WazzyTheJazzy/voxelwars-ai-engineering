<!-- Filed by the Game Master, 2026-11-10, from workflow wf_2a7133cb-ac5 (final structural test of Release 1 at c858101e). The agent could not write report files; the text below is its final message, verbatim. -->

=== PLAYTEST REPORT ===

Cycle: VoxelWars Release 1 "Controls" final structural test
Studio: bdf0a278-d263-42d3-86b0-806352972559 (place "VoxelWars", placeId 102398406188704)
Report path: none (returned as text; the Game Master files it)
Architecture: T-Interactive/games/voxelwars/architecture.md (the Bots feature document) plus the Release 1 section of the plan file and the Release 1 change list from the task
Task: eight tests on the current place, Release 1 build, mirror c858101e (placeVersion 459 in the manifest)
Foreman gate: PASS (129 mirrored scripts, 0 findings, c858101e)
Change scope: CODE with CONTENT (AnimationData replaced) - touch controls, bridge assist, crouch camera and pose, Theme and Config rows; no world or remote changes

MANIFEST: 129 scripts (1 Script, 2 LocalScript, 126 ModuleScript), 40 remotes (27 base + 13 behind Theme.Polish.Enabled), 17 Map zone folders, 9 world tags, Config/Theme rows named in the task, 5 saved ScreenGuis (MatchHud has 6 saved children), part budget 272 for the Bots feature (hard limit 3000; the place as a whole holds 2012). Per-emitter and combined Rate defaults applied (cap 20 / 80). All counts come from the mirror manifest, `Net.NAMES` and the task text.

Test 1. Game Structure:        PASS
   All 129 scripts in Studio match the mirror manifest on path, ClassName, byte count and djb2: matched=129, DIFF 0, MISSING 0, EXTRA 0. This covers every Release 1 script (TouchActions 13689 B, Interact, Stance, AnimationPlayer, UIKit, ClientMain, Config 77400 B, Theme 49170 B, TrainingPanel, MetaConfig). The Theme size is 49170, as the manifest says, not the "~49165" in the task text.
   AnimationData is 391814 B, djb2 1710091370, Version "1a6839b341ed", and requires cleanly in Edit. Clips Crouch_Idle, Crouch_Walk and Sneak are all present. The table holds Clips, Fps and Version.
   Leftovers: no AnimationData_New instance, no VW_MobileCheck*, no AgentHelpers. The only name hit for "AnimationData_New" is `DebuggerManager.AnimationData_NewDebugger`, a Studio internal service object, not game content.
   The saved world has the Map with 17 zone folders. SpawnLocation is `Workspace.Map.SpawnPad.SpawnLocation` at (0,202,56). Lighting Brightness is 3 and ClockTime 14.5.
   Not read: ServerStorage holds the Archive_BedWarsV1 folder, which carries 4 RemoteEvents (BlockEvent, CombatEvent, ShopPurchaseEvent, StateChangeEvent). It is archive storage and nothing references it. See issue #1.

Test 2. Scripts Substance:     PASS
   All 129 scripts have `--!strict` on the first line. 0 NEAR-EMPTY, 0 TODO/FIXME/PLACEHOLDER, 0 loadstring. No bare `wait(`, `spawn(` or `delay(` anywhere, including ServerStorage harnesses (a precise scan that excludes `task.wait`). Class and location agree: the one Script is `ServerScriptService.Server.Main`, the LocalScripts are `ClientMain` and `StarterCharacterScripts.Animate`, and every other script is a ModuleScript.
   The smallest script is `Animate` (4 lines, 175 B). It is a tiny shim by design, not a skeleton. Every other script has 15+ lines, and the central ones are heavy (CombatService 13585 B, MatchService 29521 B, StatsService 40407 B, UIKit 88782 B, Interact 34176 B, TouchActions 13689 B).

Test 3. RemoteEvents:          PASS
   `Net.luau` is byte-identical to the mirror (hash matched), so the remote list is unchanged by Release 1. A scan of every non-harness script found 0 `Net.Get("<name>")` or Remotes lookups for a name outside the 40 known remotes.
   TouchActions has no FireServer, Net.Get, Remotes or InvokeServer reference at all. It drives Interact, which uses the existing Block_Action and Combat_* remotes.
   All 40 remotes have a server reference and a client reference (Block_Action: VoxelService, BotNav / Interact; Combat_Attack: Participant, CombatService, Common / Interact; Combat_Shoot: CombatService, BowService / Interact; Combat_UseItem: CombatService / Interact; Inventory_SelectSlot: InventoryService / Hotbar; Shop_Purchase: ShopService / ItemShop; Queue_Request: QueueService / Hud, MetaUI, MatchHud, ModeStatues and others; the rest likewise). Not one is NONE on either side.
   In Test 8 the server created 40 remotes under ReplicatedStorage.Remotes, equal to the 40 in `Net.NAMES`. Server-side validation of the handlers is unchanged, because CombatService, VoxelService, InventoryService and ShopService all hash-match the mirror and Foreman and the reviewer already judged them. I did not re-audit handler bodies. That belongs to luau-reviewer.

Test 4. World/Spatial/Path:    PASS
   17 Map folders found: HubIsland, SpawnPad, Spine, Walkways, HubWaypoints, Plaza, ArenaPortal, LeaderboardRow, ClassesHall, IndexLibrary, Garden, ShopStall, UpgradesStall, LockerBooth, CrateStage, TrainingYard, Decor. Release 1 changed no world geometry.
   Spawn: `Workspace.Map.SpawnPad.SpawnLocation` has CanCollide=false and `PadFloor` (32x0.5x24, CanCollide=true) directly below it, so it is not floating. At play start the character spawned and loaded (Test 8). This judgment of a walkable path is geometric, plus the one observed spawn; the full critical path walk belongs to computer-player.
   Unanchored parts: 0.

Test 5. UI Structure:          PASS
   StarterGui has 5 ScreenGuis: HubHud, HubPanels, Moments, MatchHud, ItemShop. MatchHud's six saved children are exactly Hotbar, XpBar, Hearts, ArmorRow, InfoPanel, KillFeed (the task's six, with Hotbar and XpBar in the saved set). There is no TouchActions in the saved tree (it is built at runtime), as intended.
   Edit-mode `require(Theme)` returned a stale table (Touch and Phone.TrainingHud read as MISSING). This is the known Edit-VM module cache, so I judged from the Source text, which is byte-identical to the mirror: `Theme.Touch` at Theme.luau line 1140 (Action, Use), `Theme.Phone.MatchHud["TouchActions.Action"]` and `["TouchActions.Use"]` at lines 1237-1245, and `Theme.Phone.TrainingHud` at line 1253 (OpenButton, DpsMeter). Phone.MatchHud also carries XpBar, Hearts, ArmorRow, InfoPanel and KillFeed rows.
   TextBox: 0 in StarterGui and 0 in PlayerGui at runtime. No script mentions TextBox outside ServerStorage harnesses (also 0). No kid-safety free-text channel.
   Runtime PlayerGui at play: Freecam, StanceHint, MenuMouse, Crosshair, VoxelWarsHUD, TrainingHud, HubHud, HubPanels, Moments, MatchHud, ItemShop. The runtime-built ones are created by scripts and are not in the saved tree.
   Not checked (PENDING FRAMES): how the MatchHud arc looks on a phone at the stated sizes.

Test 6. Tags/Config Wiring:    PASS
   Config rows exist and are read by the scripts that should read them:
   - Input.Touch (Config.luau line 496), read by TouchActions
   - Input.Bridge (line 511), read by Interact
   - Stance.CrouchCameraDrop = -0.6 (line 555), read by Stance
   - Stance.Phone (line 566), read by Stance and Theme
   - Training.Panel PhoneButtonGap = 8 and PhoneMeterGap = 4 (lines 708-709), read by TrainingPanel
   - Anim RootMaxDegCrouch (assigned 30 at line 2401), read by AnimationPlayer
   - StrideStuds.Crouch = 1.87 (line 2058), read by AudioCharacters and AudioProbe
   Theme.Touch is read by TouchActions, and Theme.Phone.TrainingHud by TrainingPanel. Theme.Phone.MatchHud is read by MatchHud and TouchActions.
   This game has no `Balance` module; its config is `ReplicatedStorage.Shared.Config`. The Balance scan does not apply.
   Tags and their readers: TrainingDummy (4 Models; Interact, MetaConfig), HubStation (15 Parts; MetaUI), HubNpcSpot (3 Parts; LobbyService), HubWaypoint (12 Parts; MetaConfig, BotService, Hub), LeaderboardStatueSlot (3 Parts; MetaUI, HubFx, LeaderboardService). CameraPoint (16 Parts) and CrateDisplay (2 Models) are referenced only in MetaConfig as comments or path strings. ClassPedestal (8 Parts) and LeaderboardBoard (3 Models) have no script reference by name at all. See issue #2.
   The remaining tag names (`data-testid...`, `size-full`, `gui-object-defaults`, `TagEditorTagContainer`) are Studio plugin tags, not game tags.

Test 7. Performance/Content:   PASS
   Parts: 2012 (limit: 3000 for the Bots feature, global ceiling 5000). Unanchored: 0. MeshParts: 4. Sounds: 0 in the saved world (audio is built at runtime). ParticleEmitters: 0, so combined Rate 0 / 80 and max Rate 0 / 20. Bad asset ids (Sound, Decal texture, MeshPart MeshId and TextureID, StarterGui images with an empty id allowed): 0.
   Theme switches: `VOXEL3D_ENABLED = true` (Theme.luau line 17), `CUTSCENE_ENABLED = true` (line 18), `POLISH_ENABLED = true` (line 20). They resolve to Theme.Voxel3D.Enabled = true, Theme.Cutscene.Enabled = true and Theme.Polish.Enabled = true. Gate C is as published (v451).

Test 8. Server Boots Clean:    PASS
   Preconditions: gamecheck.ps1 printed GAME:RobloxPlayerBeta. The RobloxPlayerBeta process (PID 42168, started 17:22) has MainWindowHandle 0 and no title, so it is the windowless idle `--launch-to-tray` leftover and does not block. DevPlayLock was nil. I set it to "roblox-playtester-r1" and cleared it after.
   Play start gave datamodels Client and Server. After a 5 s wait the Server chunk found 1 player (Partydude896, character loaded, ProfileLoaded true), ReplicatedStorage.Remotes (Folder, 40 remotes), Workspace.Map, `Workspace.Map.SpawnPad.SpawnLocation`, Workspace.VoxelBots, ServerStorage.VoxelTest and ServerStorage.VoxelTest.HarnessCall: 7 found, 0 missing.
   Console, read twice: `[BotHarness] ready (Studio only)`, `[MetaHarness] ready (Studio only)`, `[VoxelWars] Server ready with 6 modes`. 0 errors, 0 warnings.
   Client: LogService history has 0 error or warning lines. PlayerGui shows the expected ScreenGuis (see Test 5) and 0 TextBoxes. TouchActions is absent because this is desktop input (a tablet or phone builds it).
   Display: RenderStepped read 0 per second in both Edit and Client, and the Client viewport was 1x1, as expected with Aiden's display asleep. No frame-dependent step was run. I did not move the mouse, use computer-use or call screen_capture.
   Stopped play. `get_studio_state` shows Edit only. DevPlayLock cleared (nil). Edit has no Remotes folder left, 129 scripts, 0 workspace attributes, and no temporary instances, attributes or scripts created.

PENDING FRAMES (to run once the display is awake; the Heartbeat-only checks above are done):
- Read the Client's RenderStepped for 1 s, expecting > 0. Run `T-Interactive/games/voxelwars/ui/99-mobile-check.luau` with the phone viewport emulated, to see the MatchHud touch arc round the jump button and the Training HUD under the InfoPanel at 780x302 and 332 px tall.
- With real input, watch the new crouch (Crouch_Idle, Crouch_Walk, Sneak from AnimationData version 1a6839b341ed). It has never been seen in play: stance, camera drop of -0.6 and no lean. The C160-C162 proofs ran before this AnimationData was installed.
- Take `screen_capture` of the hub spawn once frames are drawing.

STATS:
- Parts: 2012 / 3000 (the Bots feature's hard limit; the global ceiling is 5000)
- Scripts: 129 (Script 1, LocalScript 2, ModuleScript 126), all 129 equal to the mirror
- Remotes: 40 found at runtime / 40 expected
- Zones: 17 found / 17 (Map folders)
- Tags: 9 game tags (5 applied and read by a literal reader, 2 comment/path references only, 2 with no reference by name), 0 phantom
- Sounds: 0   Emitters: 0, combined Rate 0 / 80, max Rate 0 / 20   Bad asset ids: 0
- Console at boot: 0 errors, 0 warnings
- Studio calls used: 26

ISSUES FOUND: 2

#1 [LOW]: Archived BedWars remotes parked in ServerStorage
Location: ServerStorage.Archive_BedWarsV1.ReplicatedStorage_Remotes.Remotes (BlockEvent, CombatEvent, ShopPurchaseEvent, StateChangeEvent, all RemoteEvents)
Expected: no live-class RemoteEvents outside the runtime Remotes folder
Actual: 4 dormant RemoteEvents in an archive folder. Nothing references them, and ServerStorage never replicates.
Impact: none for players. A script scan for remotes returns noise.
Fix: luau-scripter - none needed. Note for the buglist only.

#2 [MEDIUM]: Two world tags have no reader, two are referenced only in MetaConfig comments or path strings
Location: tags ClassPedestal (8 Parts) and LeaderboardBoard (3 Models) are not named in any script. CameraPoint (16 Parts) and CrateDisplay (2 Models) appear only as a MetaConfig comment and a path string respectively.
Expected: every tag applied in the world is read by a script, or documented as a marker
Actual: no GetTagged or HasTag reader found for these four by literal name. I did not trace a constant alias beyond a text search of every non-harness script.
Impact: probably none. These are hub scenery or marker tags. If a script was meant to react to them, it does not.
Fix: luau-scripter - confirm they are markers (a one-line comment in MetaConfig is enough) or wire the reader. Not part of Release 1, so it does not block.

WAITING ON AIDEN:
- None

VERDICT: PASS
