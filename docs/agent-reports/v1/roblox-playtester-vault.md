=== PLAYTEST REPORT ===

Cycle: voxelwars polish round, the premium Vault, step 7 (structural test)
Studio: d70fd7fd-0520-4449-a02c-06da21e004b7 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/roblox-playtester-vault.md
Architecture: T-Interactive/games/voxelwars/architecture-vault.md
Task: structural QA of the premium Vault as built in Studio
Foreman gate: PASS (mirror-gate 2026-11-07T13:46:05Z, 122 scripts, all six gates 0)
Change scope: FULL (feature scope) - new client module, config rows, HubDress hides, 8 MapTown rows, test code

MANIFEST: 1 new script (HubShowpieces) + 5 edited + 5 test modules, 0 remotes (none new), 8 placed rows (4 models, 4 fx anchors), 0 tags (CrateDisplay x2 kept), ~25 MetaConfig keys, 0 ScreenGuis new; part budget 3500 (hard 5000), map in play expected ~1,828; Point sources 16

Test 1. Game Structure:        PASS
   122 scripts (Script 1, LocalScript 2, ModuleScript 119) = mirror count. HubShowpieces at StarterPlayer.StarterPlayerScripts.Controllers (732 L), Init() required in ClientMain line ~80 after HubWorldFx. MetaConfig has Hides, HideRefuseClasses, Points (Glint, MotesWood, MotesGem, WellDust), Showpieces (Station, IdleRange, EvalSeconds, Near/Answer tokens, Easing, models Chest_Vault_Wood/Gem), ChestRattle, Glow row Vault_Well_Light. One SpawnLocation (Workspace.Map.SpawnPad.SpawnLocation). ServerStorage.AgentHelpers absent.
Test 2. Scripts Substance:     PASS
   Every script starts with --!strict; no NEAR-EMPTY, TODO, FIXME or PLACEHOLDER flag anywhere. HubShowpieces 732L, HubDress 928L, HubWorldFx 586L, MetaConfig 2447L, WorldProbe 2699L, WorldHarness 2489L, DressControls 611L, MapPrint 564L, MetaHarness 4164L. HubShowpieces ends with `return HubShowpieces` (not truncated). Classes match locations.
Test 3. RemoteEvents:          PASS
   Architecture adds none. ReplicatedStorage holds 0 Remote instances in Edit (remotes are built at runtime by the game's Net module, as before). HubShowpieces has no FireServer, InvokeServer, OnClientEvent or Net use: display only.
Test 4. World/Spatial/Path:    PASS
   Interior (ServerStorage.MapTown.CrateStage.Building.Interior) holds all 8 rows. Chest_Vault_Wood pivot (86, 205, 73), Chest_Vault_Gem (86, 205, 85), bbox bottoms exactly 205.000, front (-LookVector) dot (-1,0,0) = 1.000 for all four models. Spills at (83.60, 205, 71.40) and (83.55, 205, 86.60). Each chest: Body, Lid, Lock, Spill_Pane, PointLight Spill (Range 8, Shadows false, Enabled false), Collision_Body (T 1, CanCollide true, CanQuery false), attachments Hinge, Mouth, LockSeat, FxGlint_1..3 (Wood) / 1..4 (Gem), FxMotes_Wood / FxMotes_Gem; Gem adds Crest. Visual parts CanCollide, CanQuery, CanTouch false; Body and Lid CastShadow true; Lock, Crest, panes, spills false. No tags; only attribute is KitArt on each model. Vault_Well_Light (86, 212, 79), 1x1x1, T 1, not solid; Glow Range 14, Brightness 0.8, Shadows false, Enabled false; ShaftTop y 221.3, ShaftBottom y 201.6 at x 86 z 79; Beam WellShaft Enabled, Width 4.37 -> 6.0, Stretch, FaceCamera, LightEmission 0.6, Transparency 0.82 / 0.88 / 0.95, texture rbxassetid://77463790663787. FxAnchor_WellDust 4x17x4 at (86, 211.9, 79); FxGlint_PileN (98.2, 202.92, 59.8), FxGlint_PileS (98.2, 202.92, 98.2), 2.4x0.4x2.4, not solid. Kept CrateDisplay_Wood and _Gem in Workspace.Map are tagged CrateDisplay (2), attributes CrateId and Scaled intact. Workspace.Map has 2,011 parts, unchanged, and no instance named like any new piece. Geometric judgment, not walked.
Test 5. UI Structure:          PASS
   No new ScreenGui or TextBox: StarterGui has 0 TextBoxes. In play PlayerGui showed StanceHint, MenuMouse, Crosshair, VoxelWarsHUD, TrainingHud, Freecam, HubHud, HubPanels, Moments, MatchHud, ItemShop. No kid-safety finding.
Test 6. Tags/Config Wiring:    PASS
   CrateDisplay tag applied on 2 objects (kept contract, C34/C115). Showpieces model keys match the placed model names exactly. ChestRattle key present (4 references). Every Showpieces key from the Config table found in MetaConfig source. No Balance key audit run beyond the architecture's list (Edit-mode require can be stale, so judged by Source text).
Test 7. Performance/Content:   PASS
   MapTown 1,544 parts (1,527 + 17, as designed); Workspace.Map in play 1,828 / 3,500 (matches the architecture's 1,828); saved Map 2,011. 0 unanchored parts in Workspace. CrateStage: 158 parts of 240, 11 lights of 12 cap, 1 shadowed (Chandelier_1 Glow, the permitted chandelier, so C43 holds). Town Glow 72 of 120. 0 static emitters in MapTown (Points are made at runtime). All 4 chest models, spills and the WellShaft texture have non-empty, non-zero ids; 0 bad asset ids. Atlas 74303117982722 used by every new MeshPart. Triangle counts not measurable from Edit (MCP gives no mesh tri count); relying on the gate and Gate V.
Test 8. Server Boots Clean:    PASS
   No DevPlayLock on Workspace, ServerStorage or ReplicatedStorage. Set own lock on ServerStorage, played. get_studio_state: Client + Server. After 5 s: 1 player, Workspace.Map.TownLayout = true, Workspace.Map 1,828 parts, both new chests present in Interior, all 14 kept CrateDisplay parts Transparency 1 and CanCollide/CanQuery/CanTouch false, MapTown dressed down to 16 zones. Console: "[BotHarness] ready", "[MetaHarness] ready", "[VoxelWars] Server ready with 6 modes"; 0 errors, 0 warnings, no "[HubDress]" or "[HubShowpieces] ... lacks" line. Client: RenderStepped 13 in 0.5 s, viewport 2385x1025 (display awake). Play stopped, Studio = Edit, lock cleared, Workspace.Map back to 2,011 parts.

C114 (Polish-off boot) NOT RUN, as instructed. From Edit: saved Workspace.Map 2,011 parts unchanged, CrateDisplay_Wood and _Gem parts all Transparency 0 in Edit, no instance in Workspace.Map named like a new piece. Note: every kept CrateDisplay part reads CanCollide = false in Edit (not solid as the task brief says); this is the saved baseline, and the hide (CanCollide false) leaves it unchanged, so it is a brief wording point, not a defect.

STATS:
- Parts: 1,828 in play (2,011 saved Map) / 3,500 aim (5,000 hard)
- Scripts: 122 (Script 1, LocalScript 2, ModuleScript 119)
- Remotes: 0 found / 0 expected
- Zones: CrateStage Interior 8 of 8 rows
- Tags: 1 applied (CrateDisplay x2), 0 orphan, 0 phantom
- Sounds: not scanned   Emitters: 0 static (16 Point sources at runtime)   Bad asset ids: 0
- Console at boot: 0 errors, 0 warnings
- Studio calls used: 17

ISSUES FOUND: 2

#1 [LOW]: Known look item, WellShaft nearly invisible in daylight
Location: ServerStorage.MapTown.CrateStage.Building.Interior.Vault_Well_Light.WellShaft
Expected: Transparency 0.82 / 0.88 / 0.95 per the spec   Actual: exactly that, Enabled true, texture set
Impact: the shaft is barely visible by day; matches spec, so a look call for Aiden's Vault look, not a structural fault
Fix: world-builder - lower the Transparency keypoints only if Aiden asks after the look

#2 [LOW]: Gem chest sits at the clearance limit
Location: ServerStorage.MapTown.CrateStage.Building.Interior.Chest_Vault_Gem (Collision_Body x 83.2..88.8 around x 86, z 83.05..86.95)
Expected: at least 2.2 studs from the kept Beam column   Actual: reported by the Game Master as exactly 2.200; I could not re-measure it (the kept Beam reads at (58, 219, 60) in the Map, not the column the spec names, so I did not judge it)
Impact: none found; no margin
Fix: world-builder - none needed unless the column moves

WAITING ON AIDEN:
- None from this run (existing Vault look and Import/Save asks stand)

VERDICT: PASS
