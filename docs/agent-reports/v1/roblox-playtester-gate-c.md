<!-- Game Master's judgments, 2026-11-10:
- #2 is judged against the wrong number. The 120 cap is Part B's future Slice 11 target. The governing rule for the live hub is ui/CONTRACT-polish.md:117: about 250 expected live particles (Rate times mean Lifetime, nearest first, within 160 studs), and HubWorldFx enforces it. Not a Gate C blocker.
- #1 stands as a known limit: TriangleCount is not readable from Luau. The town's 227,333 of 350,000 triangles come from the Blender build manifests (state.json, kit runs 1-2). A real phone check (ask 13, risk V9) is the real test. The game is private, so a Gate C publish reaches only Aiden and collaborators, and the phone check can happen before going public.
- #3 (spawn to portal is 199 studs by path) and the flat magenta portal face are look questions for Aiden, logged as GC-4 and GC-5.
- Studio after the run: Edit, DevPlayLock nil, 127 scripts, Theme 42331/4249479984 unchanged. -->

=== PLAYTEST REPORT ===

Cycle: voxelwars Gate C (Studio-only rounds go live), structural test
Studio: d00f28cd-e798-4731-8693-3571b0af2a91 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/roblox-playtester-gate-c.md
Architecture: architecture.md + hub/town/vault/gear/arenas + CONTRACT-polish/voxel3d (manifest derived for what Gate C turns on)
Task: test the place as it is (Studio runs Voxel3D, Cutscene and Polish on); Theme not edited.
Foreman gate: PASS (mirror-gate 2026-11-10, 127 scripts, 0 findings)
Change scope: FULL for the Studio-only layer (three switches), measured in play

MANIFEST: 127 scripts, ~40 remotes (runtime-created), 17 Map zones + 6 statues + 12 stations + Training gate, 5 StarterGui ScreenGuis, part budget 3500 town (hard 5000)

Test 1. Game Structure: PASS
   127 LuaSourceContainers (1 Script, 2 LocalScript, 124 ModuleScript); all --!strict, none under 50 chars, no TODO/FIXME/PLACEHOLDER. Edit: ReplicatedStorage has Assets and Shared. 40 remotes under ReplicatedStorage.Remotes exist at play (Net builds them at boot; 0 in Edit, expected). ServerStorage has VoxelTest, MapV2, MapTown, ArenaDecor, ClassGearKit, WorldKit. One SpawnLocation (Edit: Map.SpawnPad.SpawnLocation (0,201.6,56), floor PadFloor). In play the town layout moved it/the player to z 75 (player root -4,210.7,75): Workspace.Map attribute TownLayout = true.
Test 2. Scripts Substance: PASS
   No near-empty, no placeholders, no missing --!strict among 127.
Test 3. RemoteEvents: PASS (limited)
   Every remote name has a server-or-module and a client-or-module reference (0 with neither side). Payload shapes not re-read (luau-reviewer covered the 13 Polish remotes). Reviewer's "Not confirmed" list not re-opened.
Test 4. World/Spatial/Path: PASS
   Town applied at runtime. Six ModeStatue_* at exactly the doc positions ((-28/28, 30/4/-22)). 15 StationPrompts + TrainingGatePrompt (115,204,-123, dist 16) each have a floor under the anchor. Bridges at (-48,-94), (48,-94), (0,124) present. PathfindingService (radius 2, height 5, no jump, from spawn (0,208.5,76)) returned Success to: Portal (199 studs path), Training gate (283), Classes (117), Library (185), Shop (186), Upgrades (122), Locker (75), Chests (76), Hall of Fame (241), Lookout (115), two statues (123, 154). 291 invisible collidable parts exist; those on the paths are paving/floor collision slabs under textured visuals, not walls. Geometric judgment, not walked by hand. Note: spawn to portal is 199 studs by path (doc: 138 straight), ~12.4 s at 16 studs/s; Gate L judges that.
Test 5. UI Structure: PASS
   StarterGui: HubHud, HubPanels, Moments, MatchHud, ItemShop; no TextBox anywhere (script_grep TextBox: none), no free-text path. No visible static button under 44x44 Offset. In play PlayerGui showed Freecam (Studio), HubHud, HubPanels, Moments, StanceHint, MenuMouse, Crosshair, VoxelWarsHUD, TrainingHud, MatchHud, ItemShop, ProximityPrompts; runtime-built ones not scanned for 44 px. Known and not new: Interact has no touch path (ask 23). Hub screenshot shows legible HUD, no overlap.
Test 6. Tags/Config Wiring: PASS (limited)
   Tags applied: HubWaypoint 12, TrainingDummy 4, HubNpcSpot 3, HubStation 15, ClassPedestal 8, CrateDisplay 2, LeaderboardBoard 3, LeaderboardStatueSlot 3, CameraPoint 16. Balance key use/definition and attribute values not re-audited (Foreman gate and reviewer own that).
Test 7. Performance/Content: PASS
   See table. No CRITICAL or HIGH. Two MEDIUMs: hub emitter Rate sum 127 > 120 (#2), and triangle totals plus phone numbers unmeasurable (#1), so those budgets are unproven rather than failed. GraphicsTexture 108-128 MB (<=150) and part counts (4586 server in a match, <5000) are inside budget.
Test 8. Server Boots Clean: PASS
   Fresh session: Server and Client datamodels up. Boot chunk: 1 player, ReplicatedStorage.Remotes with 40 remotes, TownLayout true, harness present. Console: "[BotHarness] ready", "[MetaHarness] ready", "[VoxelWars] Server ready with 6 modes"; 0 errors, 0 warnings, read three times (after boot, after the hub, after the match and reset). "Asset content representation is being generated" lines (S67-3): 0 this session, so no asset ids to list; the town rendered textured (screenshot: timbered buildings, UPGRADES/CLASSES/SHOP signs, paving, trees, statues all textured; PLAY portal drawn as a flat magenta plane with gold lettering, possibly intended glow, flag for a look). Session stopped, state Edit, DevPlayLock cleared.

PERFORMANCE TABLE (Client, Studio on this PC; no phone measured)
| Metric | Town spawn (-4,210,75) | Plaza centre (0,205,10) | Bed Wars, you + 6 bots, ArenaDecor + gear | Budget |
| Parts (client Workspace) | 1976 | 1976 | 4230 (arena 2544, bots 54) | 3500 town / 5000 hard |
| MeshParts | 1257 | 1257 | 1292 | n/a |
| Triangles | unreadable (TriangleCount not available) | same | same | town ~227k of 350k; match worn/held ~120k |
| GraphicsTexture MB | 112.1 | 108.3 | 128.0 | <=150 |
| GraphicsMeshParts MB | 15.8 | 15.7 | 16.1 | n/a |
| GraphicsParts MB | 4.6 | 4.6 | 7.4 | n/a |
| Character textures MB | 14.0 | n/a | 28.0 | n/a |
| Total memory MB | 2025 | 2061 | 2178 | n/a (whole Studio) |
| Enabled emitters / Rate sum | 13 / 127 | 13 / 127 | 0 / 0 | hub <=120, match <=80 |
| Enabled lights | 74 | 74 | 1 | n/a |
| Client RenderStepped avg | 38.9 ms (25.7 fps) | 39.0 ms (25.7 fps) | 38.9 ms (25.7 fps) | n/a |
| Server Heartbeat | StatsHeartbeatMs 0.10 | n/a | avg 38.9 ms (25.7/s, tied to the frame cap); StatsHeartbeatMs 0.30; server parts 4586 | n/a |
Notes: frame time is identical in all three scenes, so it is a Studio frame cap on this machine (viewport 1651x877 was drawing; display awake), not a scene cost; do not read it as a gameplay number. The harness caps bots at 6 (doc: 0..6), so the 7-bot request ran as 6 bots plus the player (7 participants); 6 bots had 54 parts and 0 MeshParts, local character 11 parts / 3 MeshParts. Chest cutscene stage: not entered (opening a chest spends); measured statically: ReplicatedStorage.Assets.Vault 258 parts, 6 emitters (Rate 78), 11 lights, VaultDoor 23 parts; CrateStage interior has 3 kit chests. Harness "reset" run: ok, 0 active bots, arenas cleared.

STATS:
- Parts: 2012 static (Edit) / 4586 server in match / 5000
- Scripts: 127 (Script 1, LocalScript 2, ModuleScript 124)
- Remotes: 40 found at runtime / not counted from manifest
- Zones: 17 Map folders found; 6 statues, 12 station anchors, Training gate found
- Tags: 9 gameplay tags applied, 0 orphan checked, 0 phantom checked (Balance wiring not re-audited)
- Sounds: 0 in Workspace   Emitters: 13 hub, combined Rate 127 / 80-120, max Rate not captured   Bad asset ids: 0 (Workspace Sound/MeshPart/Decal scan)
- Console at boot: 0 errors, 0 warnings
- Studio calls used: ~24

ISSUES FOUND: 3

#1 [MEDIUM]: Triangle budgets not measurable in Studio
Location: Workspace.Map (1257 MeshParts) and match geometry
Expected: totals against ~227k town / ~120k match   Actual: TriangleCount is not readable from Luau; no total produced
Impact: the town and worn-geometry budgets are unproven; no phone was measured either
Fix: architect or world-builder — supply a tool or Blender-side per-asset triangle table, or have Aiden check a phone in the staged build

#2 [MEDIUM]: Hub particles over budget
Location: 13 enabled ParticleEmitters in Workspace (hub)
Expected: <=120 live   Actual: Rate sum 127 (7 over)
Impact: slight; budget is a stated cap
Fix: world-builder — trim one emitter by at least 7 Rate, or architect raises the cap to 130

#3 [LOW]: Spawn-to-portal walk is 199 studs by path
Location: Workspace.Map.SpawnPad to ArenaPortal.PromptAnchor
Expected: doc estimate 138 studs straight (8.6 s)   Actual: 199 studs pathed (~12.4 s); PLAY button opens the picker from anywhere
Impact: slower first match for walkers
Fix: architect — Gate L judge only; no change required

WAITING ON AIDEN:
- None

VERDICT: PASS
