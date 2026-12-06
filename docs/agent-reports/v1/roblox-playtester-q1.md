<!-- Filed by the Game Master from workflow wf_35bebe2a-041 (2026-11-09). -->

=== PLAYTEST REPORT ===

Cycle: voxelwars Part A (bots fix Q1), roblox-playtester
Studio: d00f28cd-e798-4731-8693-3571b0af2a91 (place "VoxelWars", placeId 102398406188704). I re-ran list_roblox_studios and the id is unchanged.
Report path: T-Interactive/games/voxelwars/reports/v1/roblox-playtester-q1.md. I did not write it, because the harness forbids report files. This message is the report, for the Game Master to file.
Architecture: T-Interactive/games/voxelwars/architecture.md, with architecture-hub.md and roblox-architect-q1-amendment.md
Task: the eight tests, scoped to the Q1 change, with the whole-place structure tests as usual
Foreman gate: PASS (127 scripts, 0 findings, 2026-11-09T22:14Z)
Change scope: CODE. BotService.LaunchFill, QueueService launch seats, Config.Bots (FillInStudio true, FillAfterSeconds 8), BotHarness (C17 LAUNCH_CASES, t128Queue/C128), GearHarness comments. Nothing was added to the world, UI or remotes.

MANIFEST: 127 scripts (124 ModuleScript, 1 Script, 2 LocalScript), 40 remotes (27 always, 13 only with Theme.Polish.Enabled), 17 Map zone folders plus the lazily created Workspace.Arenas, 9 world tags, 8 Q1 Config.Bots keys, 5 ScreenGuis expected in StarterGui; part budget 3000. The architecture's PART BUDGET line is 272 runtime peak with a hard limit of 3000, which is under the 5000 ceiling.
- Remotes: the manifest list is the Net.NAMES list in the architecture.
- Zones: the folder list is as built; the architecture's per-zone positions were not re-measured, because this change touches no world.
- Server creates at boot: ReplicatedStorage.Remotes, ServerStorage.VoxelBots.RigTemplate, Workspace.VoxelBots, the VoxelTest harness and Workspace.Arenas (created per match).
- Q1 Config keys read by code: FillInStudio, FillAfterSeconds, FillEnabled, StudioQueueBots, FillTo, MaxBotsPerMatch, MaxBotsPerServer. I also checked Harness.LobbyWaitSeconds and Harness.StartWaitSeconds.

Test 1. Game Structure:        PASS
   - Scripts by service: ServerScriptService 53, StarterPlayer 46, ReplicatedStorage 19, ServerStorage 9, total 127. This equals the stated count. Entry points: ServerScriptService.Server.Main (Script), StarterPlayerScripts.ClientMain and the Animate stub (LocalScripts).
   - The Remotes folder is runtime-created by Net on the server, by design, so it does not exist in Edit. At boot it holds 40 RemoteEvents.
   - Shared.Config and Shared.MetaConfig exist. The spawn is Workspace.Map.SpawnPad.SpawnLocation. Lighting Brightness is 3 and ClockTime 14.5.
   - StarterGui holds 5 ScreenGuis: HubHud, HubPanels, Moments, MatchHud, ItemShop. At boot the client PlayerGui held those 5 plus the 6 that scripts create (StanceHint, MenuMouse, Crosshair, VoxelWarsHUD, TrainingHud, Freecam).
   - No DevPlayLock existed at the start. Studio was in Edit.
Test 2. Scripts Substance:     PASS
   - The scan flagged nothing: no NEAR-EMPTY, no NO-STRICT, and no TODO, FIXME or PLACEHOLDER in any of the 127 scripts.
   - The only script under 15 lines is StarterCharacterScripts.Animate (4 lines). It is a documented stub that keeps the engine from inserting its default Animate script. That is intentional, not a skeleton.
   - Q1 scripts are present with substance: BotService has LaunchFill at line 250, QueueService calls it at line 115, and BotHarness has the LaunchFill case runner and t128Queue.
Test 3. RemoteEvents:          PASS
   - All 40 names in Net.NAMES have a server-side user and a client-side FireServer or OnClientEvent user. No remote is NONE on either side. This is a name-level match, not a payload trace, except for Queue_Request below.
   - Queue_Request is unchanged and still validated on the server (QueueService handler):
     - a per-player gap, Config.Remote.QueueActionGap;
     - literal actions only: Join, Leave, LeaveMatch, Refresh;
     - modeId must be a string of at most MODE_ID_MAX_LENGTH;
     - Join goes to QueueService.Join, which looks the mode up by id;
     - LeaveMatch is guarded by GetMatch.
   - Callers: Hud, MetaUI, MatchHud, TrainingProbe, ModeStatues.
   - No remote was added or changed this cycle. Net.NAMES holds 27 plus 13 polish-gated remotes, and Theme.Polish is on in Studio.
Test 4. World/Spatial/Path:    PASS
   - Map has 17 zone folders: HubIsland, SpawnPad, Spine, Walkways, HubWaypoints, Plaza, ArenaPortal, LeaderboardRow, ClassesHall, IndexLibrary, Garden, ShopStall, UpgradesStall, LockerBooth, CrateStage, TrainingYard, Decor. Workspace.Arenas is absent in Edit, and absent from a fresh boot until a match starts. Config.ArenasName is "Arenas", so it is created lazily.
   - There is one SpawnLocation, at (0,202,56). It has CanCollide=false with Workspace.Map.SpawnPad.PadFloor directly below it, so a floor exists.
   - The queue-to-match path is not walked geometrically here. It is proven in the scripter's play session (C128 and the queue Bed Wars launches) and was not re-run.
Test 5. UI Structure:          PASS
   - The 5 ScreenGuis match the manifest. There are 0 TextBoxes in StarterGui, and `script_grep "TextBox"` finds nothing in any script. No player-to-player text path exists in this UI.
Test 6. Tags/Config Wiring:    PASS
   - All 9 world tags are read by a script, and none is a phantom. Count and class on the first object:

     | Tag | Objects | Class |
     |---|---|---|
     | HubStation | 15 | Part |
     | HubWaypoint | 12 | Part |
     | HubNpcSpot | 3 | Part |
     | CameraPoint | 16 | Part |
     | CrateDisplay | 2 | Model |
     | LeaderboardBoard | 3 | Model |
     | LeaderboardStatueSlot | 3 | Part |
     | TrainingDummy | 4 | Model |
     | ClassPedestal | 8 | Part |

   - The scan also listed about 100 Studio-internal UI tags (data-testid=..., padding-*, text-*). They come from Studio's own panels, not the place, so I ignored them.
   - Every Config.Bots key the Q1 code reads exists with the documented value:
     - FillInStudio = true
     - FillAfterSeconds = 8
     - FillEnabled = true
     - StudioQueueBots = 0
     - FillTo is BedWars 4, SkyWars 4, Duels 2, TNTRun 4, Spleef 4, MurderMystery 5
     - MaxBotsPerMatch = 6
     - MaxBotsPerServer = 16
   - HubBots.KeepFreeForFill = 6 lives in MetaConfig, not Config.Bots, as BotService reads it.
Test 7. Performance/Content:   PASS
   - Parts: 2012 of 3000. At the 272 runtime-bot peak that is about 2284, still under budget.
   - Unanchored parts: 0. Sounds: 0. ParticleEmitters: 0. No MeshPart, Sound or Decal has a bad id.
   - 56 StarterGui ImageLabel and ImageButton instances have an empty Image (MEDIUM #1).
Test 8. Server Boots Clean:    PASS
   - I started one play session. get_studio_state showed Client and Server.
   - After 6 s the Server chunk found these paths:
     - ReplicatedStorage.Remotes, holding 40 remotes
     - Workspace.Map
     - Workspace.VoxelBots
     - ServerStorage.VoxelBots.RigTemplate
     - ServerStorage.VoxelTest and HarnessCall
     - the SpawnLocation
     - Workspace.Arenas is correctly absent until the first match
   - The harness ping returned ok:true, activeBots 0, templateReady true, players 1. C17 returned pass:true with "fill passed=9 failed=0 launch passed=10 failed=0 launch failed=[]".
   - The console, read twice, held only three lines: "[BotHarness] ready (Studio only)", "[MetaHarness] ready (Studio only)" and "[VoxelWars] Server ready with 6 modes". It had no [Bots] brain error, no queue or MatchService error and no warning.
   - Play is stopped and Studio is back in Edit. The DevPlayLock was set during the session and cleared afterwards (reads nil). No match or override was left.
   - I did not run t128Queue or C128 again, because the scripter's proof run just covered them. This test covers boot only.

STATS:
- Parts: 2012 / 3000
- Scripts: 127 (Script 1, LocalScript 2, ModuleScript 124)
- Remotes: 40 found at boot / 40 expected
- Zones: 17 found, and Workspace.Arenas is created per match
- Tags: 9 applied, 0 orphan on this place's tags (2 are read only by MetaHarness, LOW #2), 0 phantom
- Sounds: 0   Emitters: 0, combined Rate 0 / 80, max Rate 0 / 20   Bad asset ids: 0 in the world. 56 empty template Images in StarterGui (MEDIUM #1).
- Console at boot: 0 errors, 0 warnings
- Studio calls used: 24

ISSUES FOUND: 2

#1 [MEDIUM]: Empty Image on StarterGui template icons
Location: StarterGui.HubHud.ClassStrip.KitSlot2.Icon and KitSlot3.Icon; StarterGui.HubPanels.Templates.ItemCard.Icon and IndexCell.Icon; StarterGui.Moments.CrateReveal.Crate, WearButton.Icon and NiceButton.Icon; StarterGui.Moments.FlyLayer.Fly1 to Fly18. That is 56 in total; the scan listed the first 25.
Expected: an image id, or an image filled at runtime by the owning controller.
Actual: Image = "" in Edit. They look like runtime-filled templates, but I did not confirm which script fills each one.
Impact: if any slot is not filled at runtime, the player sees a blank square. The empty ids do not break boot.
Fix: ui-designer, or luau-scripter if a controller owns the fill. Confirm that each listed Icon, Crate and Fly image is set at runtime. No action is needed for ones that are.

#2 [LOW]: Two world tags are read only by the harness
Location: ClassPedestal (8 Parts) and LeaderboardBoard (3 Models).
Expected: a game script reads or applies the tag, or the tag is dropped.
Actual: `script_grep` finds the string only in MetaHarness. Production code may find these by name or through an alias I did not trace.
Impact: none known. If production never reads them, they are dead markers.
Fix: luau-scripter or world-builder. Confirm what reads them; if nothing does, remove them or keep them as harness markers.

WAITING ON AIDEN:
- None

VERDICT: PASS