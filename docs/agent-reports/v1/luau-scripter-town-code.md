=== SCRIPTER REPORT ===
Cycle: voxelwars polish round, slice 5 phase three (hub v3: the town), step 2 code, phase 1 of 2
Studio: d70fd7fd-0520-4449-a02c-06da21e004b7 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-town-code.md
Architecture: T-Interactive/games/voxelwars/architecture-town.md (with architecture-hub.md, architecture.md, ui/CONTRACT-polish.md "Slice 5: world")
Mode: E cross-cutting
Task: the town's code behind Theme.Polish and Map.TownLayout (config rows first, HubDress town path, services, camera, InteriorFade, lighting/fx/statues, check literals), Layout.Enabled = false; Edit-side only, no play, no save.

READ THIS FIRST
- Layout.Enabled is false. With it false, every changed script takes today's path (HubDress dresses the slice 5 hub from MapV2; nothing reads a town value), and Polish off loads none of it. Nothing was played, saved or published.
- The config rows went in first and were live in Studio before any other write: MetaConfig 73941 bytes, djb2 3628675010; a fresh clone-require reads Layout.Enabled=false, 31 Drops, 57 Moves, 49 Adds, 16 Zones.
- Every touched script in Studio is byte-identical (bytes and djb2) to a local tree that passed the full Foreman mirror-gate: 121 scripts, 0 findings in remote-audit, exploit-lint, content-lint, schema-guard, Selene and StyLua.
- The Edit dry run of the Layout table against the saved Workspace.Map resolves every Drop, Move, the template and every Add, and leaves no Floors-rule keeper in any Layout zone. Its only problem is that MapTown is unfinished: 16 zone folders exist and 15 of them were missing when I checked. The run changed nothing (2130 descendants before and after, no TownLayout attribute).
- One real correction: the 17 floors are not enough Drops. With them gone, each old stall's stepped roof slab is the lowest slab left, and the Floors rule would keep it. 14 roof slabs are added to Drops (details under CORRECTIONS).

SCRIPTS CREATED:
- StarterPlayer.StarterPlayerScripts.Controllers.InteriorFade (ModuleScript, 352 lines, 10902 bytes, djb2 3184384191) — the town's rooms: Upper fades, Ceiling fades while the camera is over the volume top less 1, Walls pieces between camera and head fade to 0.8 (segment-against-box, no raycast), MatchCamera.SetIndoor while inside; idle until Workspace.Map.TownLayout; resets on Mode; holds still during the chest cutscene; LocalTransparencyModifier only

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.MetaConfig (ModuleScript, 1871 -> 2235 lines; 58328 -> 73941 bytes; djb2 1963492492 -> 3628675010) — SunnyDay preset, Lighting.HubTown, GroundFog.FromClockTime 16.5, Statues.Label.TownMaxDistance 55, World.InteriorFade rows, World.Layout (Enabled false, Source, AppliedAttribute, Zones, WaypointTemplate, Spawn, TrainingGate, ProbePlaza, ShadowLights, 31 Drops, 57 Moves, 49 Adds), all inside the Polish block [surgical, 4 edits]
- ReplicatedStorage.Shared.Config (ModuleScript, 2360 -> 2362; 73384 -> 73514; 1632045022 -> 3630255226) — Anim.Polish.MatchCamera.IndoorMaxZoom = 12 [surgical]
- ServerScriptService.Server.Services.HubDress (ModuleScript, 318 -> 761; 10123 -> 24876; 369117844 -> 2368099777) — the town path: checks every Drop, Move, the template and every Add, then every Layout zone's MapTown source (non-empty, refusal test) and its Floors keepers, all judged against the zone as it will stand after the Drops AND the Moves (moved parts' boxes are predicted). On any failure: one warning, "[HubDress] town layout skipped: <reason> (+n more)", then today's dressing unchanged. On success: Drops, Moves (Size then CFrame then attributes; groups by Offset; Yaw groups by PivotTo), Adds, DressZone each Layout zone from MapTown, Map.TownLayout = true. New LayoutApplied(), Expected(path), CheckLayout(map, root?, layout) (Edit dry run), Report().Layout {applied, reason?, moved, parts, added, dropped} (only with Layout.Enabled). Today's dressing is moved into dressFromDress unchanged; floorsOf/plan take optional gone/boxes, nil giving today's results exactly [rewrite]
- ServerScriptService.Server.Services.LobbyService (ModuleScript, 450 -> 462; 13807 -> 14360; 1601038538 -> 705358618) — SpawnCFrame uses Layout.Spawn while Map.TownLayout, else Meta.Hub's spawn (same random draws) [surgical]
- ServerScriptService.Server.Services.TrainingService (ModuleScript, 402 -> 414; 13063 -> 13612; 3786007981 -> 10084431) — buildGate stands at Layout.TrainingGate while Map.TownLayout, else Gate's row [surgical]
- StarterPlayer.StarterPlayerScripts.Controllers.MatchCamera (ModuleScript, 338 -> 365; 10668 -> 11744; 3331307418 -> 4280842086) — SetIndoor(on): in the hub only, max zoom = min(hubMax, IndoorMaxZoom), hub zoom not sampled while indoors; leaving runs backToHub (the zoom chosen outside is pushed back); a Mode change clears indoor; Debug().indoor [surgical, 6 edits]
- StarterPlayer.StarterPlayerScripts.ClientMain (LocalScript, 158 -> 161; 5303 -> 5490; 3576700265 -> 1327164102) — requires and Inits InteriorFade after MatchCamera, inside the Polish block [surgical]
- StarterPlayer.StarterPlayerScripts.Controllers.HubLighting (ModuleScript, 482 -> 507; 14612 -> 15498; 2715120069 -> 2457734470) — hub preset = HubTown (SunnyDay) while Map.TownLayout; HubTown in the snapshot preset list and the targets (SunnyDay sets no key the other presets lack, so slice 5's snapshot is unchanged); re-applies if the attribute changes [surgical]
- StarterPlayer.StarterPlayerScripts.Controllers.HubWorldFx (ModuleScript, 532 -> 547; 16671 -> 17438; 623789275 -> 3039601068) — GroundFog alive only from GroundFog.FromClockTime while the town is laid out [surgical]
- StarterPlayer.StarterPlayerScripts.Controllers.ModeStatues (ModuleScript, 521 -> 537; 15242 -> 15730; 2734041950 -> 2668700387) — label MaxDistance = TownMaxDistance (55) while Map.TownLayout [surgical]
- StarterPlayer.StarterPlayerScripts.Controllers.WorldProbe (ModuleScript, 1255 -> 1459; 42880 -> 49702; 2620776895 -> 4292519972) — town branches: C117 fx mark wants 0 fog and 0 fireflies by the town's day; C117 FogPick wants no fog chosen by day; C120 label reach 55; C122Client town sampler ("town" mark: each room entered, Upper >= 0.95, zoom <= 12 inside, Upper back to 0 within 1 s, the seven station panels shown), started/stopped by the player attribute WorldProbeTown or Run "TownBegin"/"TownEnd" [surgical, 10 edits]
- StarterPlayer.StarterPlayerScripts.Controllers.TrainingProbe (ModuleScript, 2901 -> 2907; 93201 -> 93630; 1850880228 -> 2282731930) — stands face Layout.ProbePlaza (0, 0, 12) while Map.TownLayout, else PLAZA (0, 0, 20) [surgical]
- ServerStorage.VoxelTest.MapPrint (ModuleScript, 297 -> 509; 9206 -> 16404; 2922815151 -> 4259118150) — SOURCES {MapV2, MapTown} and Sources(storage) for C114; optional tidy (-0.000 as 0.000) on Zones and Contract; Expected(map, layout, runtime?) -> {contract, zones, uncovered}: the town's contract and the undressed zones' fingerprints predicted from the saved map and the rows alone (never HubDress). Default calls read exactly as before [surgical, 10 edits]
- ServerStorage.VoxelTest.WorldHarness (ModuleScript, 1394 -> 1754; 45881 -> 59509; 3951525835 -> 558861117) — town branches: C115 against baseline.expected with tidy numbers, Layout.Zones dressed, 0 uncovered; C118 aim 3500 and the town source; C120 source name; C121 61 waypoints and all 91 intended walks open, live run placed at Waypoint_16/24, ends when every bot has been in and out of an InteriorVolume (240 s max), stuck > 0 fails; new C122 (t122Begin/t122End, TownVisits on ServerStorage.VoxelTest, CHECKS.C122 = C122Server + C122Client) [surgical, 24 edits]
- ServerStorage.VoxelTest.MetaHarness (ModuleScript, 4079 -> 4139; 128344 -> 131387; 84910642 -> 443761764) — C34 town spawn (0, 207.6, 76), HubWaypoint 61, budget 3500; C43 (d) Chandelier* lights in the six building zones may cast shadows, at most 2 per building; hubBots {at} stands bots on named waypoints [surgical, 14 edits]
- ServerStorage.VoxelTest.TrainingHarness (ModuleScript, 4775 -> 4826; 157023 -> 159146; 2212660301 -> 1370546020) — yardRows(): C80 floor YardGround, old gate (72, 201.5, -110) facing +Z, entrance x 81 / middle (81, 0, -110), eyes (58,207,-107) (64,207,-105) (70,207,-107), aim z -114..-106; the gate stand uses the town gate; C82 zoom spot (-2, 204.75, 30) [surgical, 10 edits]

Edit method: MetaConfig, MetaHarness (128 KB), TrainingHarness (157 KB), TrainingProbe and WorldHarness are too large for a whole-Source rewrite through the MCP. They took exact-string multi_edit hunks generated from a local, StyLua/Selene/gate-checked tree, and each Studio result was then proved byte-identical by bytes and djb2. HubDress was a full rewrite. InteriorFade was created with one full write; its three box-drawing rule lines came out 6 characters long and were trimmed, then re-proved.

REMOTES:
- None. No remote, payload or handler is new or changed. The town's state reaches clients only as the Workspace.Map attribute TownLayout. C122's client sampler starts from a Studio-only player attribute, not a remote.

INTERFACE CONTRACT:
- Attributes: Workspace.Map.TownLayout (boolean) set by Services.HubDress only, read by LobbyService, TrainingService, HubLighting, HubWorldFx, ModeStatues, InteriorFade, MetaHarness, WorldHarness, TrainingHarness, WorldProbe, TrainingProbe
- Attributes: ServerStorage.VoxelTest.TownVisits (number, 0..10) set by WorldHarness t122Begin/visits, read by the Game Master (walkthrough proof)
- Attributes: Player.WorldProbeTown (boolean, Studio harness only) set by WorldHarness t122Begin/t122End, read by WorldProbe
- Config keys: Meta.Hub.World.Layout.{Enabled=false, Source="MapTown", AppliedAttribute="TownLayout", Zones (16), WaypointTemplate="HubWaypoints.Waypoint_01", Spawn={Point=(0,207.5,76), Spread=4, Look=(0,0,-1)}, TrainingGate={Position=(115,201.5,-123), Facing=(-1,0,0)}, ProbePlaza=(0,0,12), ShadowLights={Prefix="Chandelier", PerBuilding=2}, Drops (31), Moves (57), Adds (49)}
- Config keys: Meta.Hub.LightPresets.SunnyDay (architecture section 6, verbatim); Meta.Hub.World.Lighting.HubTown = "SunnyDay"; Meta.Hub.World.Effects.GroundFog.FromClockTime = 16.5; Meta.Hub.World.Statues.Label.TownMaxDistance = 55
- Config keys: Meta.Hub.World.InteriorFade.{Zones (6), BuildingName="Building", VolumeName="InteriorVolume", WallsName="Walls", CeilingName="Ceiling", UpperName="Upper", FadeSeconds=0.25, UpperTransparency=1, CeilingTransparency=1, CeilingCameraMargin=1, WallTransparency=0.8, CheckSeconds=0.1, HeadHeight=1.5, SegmentRadius=0.5}
- Config keys: Anim.Polish.MatchCamera.IndoorMaxZoom = 12
- Authority: the server owns the layout (HubDress, once at boot, before any join), the spawn and the gate. The client owns only its own lighting, fades and zoom. Nothing a client does reaches the server.

INSTANCES CREATED:
- None that persist. Every dry-run chunk built a temporary ServerStorage._ScripterVerify (clones of Theme, MetaConfig, HubDress or MapPrint, for a fresh require) and destroyed it in the same chunk. Final check: absent.

ASSETS USED:
- None that are rbxassetid. SunnyDay's sky uses the engine's built-in rbxasset://textures/sky/sky512_{bk,dn,ft,lf,rt,up}.tex, as the architecture specifies (content-lint C3 does not apply; nothing to upload or verify).

SCHEMA MODULE: N/A (no player-data change; the game's schema module src-mirror/ServerScriptService/Server/Services/StatsService.luau is untouched, SCHEMA_VERSION 3)

FIXES APPLIED:
- N/A

CORRECTIONS TO THE ARCHITECTURE:
1. [Drops, required] Read in Studio: once the 17 floors drop, the lowest CanCollide slab left in five zones is an old stepped roof (ClassesHall.Roof_1 top 220.0; IndexLibrary, LockerBooth, ShopStall and UpgradesStall Roof_1 top 217.0). Each would be a Floors-rule keeper and fail the town's validation, and every roof slab under it would take its place in turn. Drops therefore also holds ClassesHall.Roof_1..Roof_5, IndexLibrary.Roof_1..Roof_3, LockerBooth.Roof_1..Roof_2, ShopStall.Roof_1..Roof_2 and UpgradesStall.Roof_1..Roof_2: 31 Drops in all. After them, every Layout zone has 0 slab candidates. The dressing would have removed these roofs anyway, so the result is the same, minus the validation failure.
2. [PlinthCaps] ArenaPortal.PlinthCap_-1 and PlinthCap_1 are CanCollide false (4.9 x 0.3 x 6.4 at y 202.6), so they are not Floors keepers and need no Drop. PlinthL and PlinthR (CanCollide, top 202.5) are dropped as listed.
3. [CrateDisplay pivots, confirmed] CrateDisplay_Wood pivot (54, 208.981, 60), CrateDisplay_Gem (62, 209.988, 60): identity rotation, no PrimaryPart (the pivot is the bounding-box centre), bodies' bottom at 205.000. The fronts (Lock part at z 56.4) face -Z, so Yaw +90 turns them to -X, toward the door. The Offsets stand as written. Note for C115-Layout's "centred +-0.1": the Body part sits 0.2 off the pivot in z, so measure the Model's bounding box, not Body.
4. [LockerBooth.LockerFloor exists] 32 x 0.5 x 32 at (-56, 201.25, 56). All 57 Moves paths resolve, every name is unique, and no contract part item in a Layout zone is left uncovered by a row (Edit check; MapPrint.Expected agrees: 0 uncovered).
5. [Part rows] HubDress sets Size, then CFrame, then attributes (the architecture said CFrame then Size). The end state is identical, and the row's CFrame is guaranteed to be exactly what stands.
6. [Group rows] A Model group without Yaw moves by PivotTo(pivot + Offset), not part by part. A Folder group moves each part by Offset and also shifts each pivot-only Model's WorldPivot, so GetPivot readers (ChestCutscene, AudioWorld) stay right. Parts end exactly where the spec puts them.
7. [GroundFog.FromClockTime] It applies only while the town is laid out. Applied unconditionally, the slice 5 hub's fog would start up to 0.5 s late after every match (during the 0.6 s tween from noon 13 to dusk 17). That would break "Layout.Enabled false = exactly today's slice 5 hub". In the town it is exactly the architecture's rule.
8. [BotHarness hubBots{at}] The hubBots handler lives in MetaHarness, not BotHarness; `at` was added there (bots stood on named waypoints by PivotTo; the brain re-chooses from where it stands). WorldHarness wHubBots does the same, defaulting to Waypoint_16 and Waypoint_24 in the town. BotHarness and BotService are unchanged.
9. [DressControls] No change needed. It reads no zone list: WorldHarness hands it `not HubDress.Dressed(name)`, and HubDress.Dressed covers Layout.Zones in the town. C119's "Layout.Zones" comes through that.
10. [C116] No code change. WorldProbe's "Light" mark takes the preset name from its caller, so in the town the caller passes "SunnyDay".
11. [WorldProbe] The client half of C117, C120 and C122 needed town branches; the Script Modifications table did not list it.
12. [C122Client, no remote] t122Begin sets the Studio-only player attribute WorldProbeTown, which WorldProbe listens to; t122End clears it, which writes the "town" mark. The Game Master bridges it into server evidence as for C117Client: Client chunk `Run:Invoke("Client", "C122Client", "town", 1)`.
13. [C115 in the town] The Edit baseline (an ad-hoc Edit chunk, WorldBaseline attribute) must gain `expected = MapPrint.Expected(workspace.Map, Layout, MapPrint.RUNTIME)`. Its `source` must be MapPrint.Source(ServerStorage.MapTown) and its `statues` counted in MapTown. Without `expected`, C115 fails with "the town stands, and the baseline has no expected reading (MapPrint.Expected)". Edit preview on the saved map: 157 expected contract lines (108 saved + 49 cloned waypoints), HubWaypoints 61 parts, 0 uncovered, 14 ms.
14. [C121 stuck] In the town, any stuck count fails ("0 stuck"). Slice 5 only listed stuck on things the map does not hold. The 91 intended walks are encoded from section 3's table.
15. [HubDress.Expected] It returns what the town's Layout row did at a path ({Kind, CFrame?, Size?, Offset?, Yaw?}) once applied, else nil. C115 uses MapPrint.Expected instead, so the check never trusts HubDress's own arithmetic.
16. [For the Game Master] A world-builder verify that `require`s Config or MetaConfig in Edit gets the Edit VM's cached copy and will not see these rows (luau-notes gotcha). Read them through a clone, as my dry run did. The shared console holds an "AssistantCommand:21: attempt to index nil with 'Hub'" line that none of my chunks produced; it may be such a read.

HUBWALKS (task item 4): not changed; pruning may be needed, decide on a measurement in phase 2
- Build (Bots/HubWalks build()) re-tests every pair against every CanCollide part under Workspace.Map, in one resumption with no yield. It runs on the first query after the map is dirty, and any BasePart entering or leaving the map makes it dirty. On the server that means boot, TrainingService's gate, and every LeaderboardService statue swap.
- Edit estimate: 61 waypoints give 1,830 pairs. Against the saved map's 238 solids, the AABB pre-pass took 19 ms, and with a loose 1.8x box bound it leaves about 62.8k candidate pairs for the exact separating-axis test. HubWalks' own bounds are tighter, so the real count is lower, but the town will also have more solids than 238. My estimate is a 100-300 ms server frame per rebuild. That hitch hits every match on the server whenever a #1 statue changes.
- Measure in phase 2: Server, plant and remove one part under Map to dirty it, then time `HubWalks.Pairs()`.
- If the measurement is over about 30 ms: add a `World.HubWalks.MaxWalk` row of about 90 studs (the longest intended walk is 80) so longer pairs count as shut without a test. Also teach WorldHarness wHubWalks to file a shut pair with no Blockers (it reads `pair.Blockers[1]`). Neither change is made now.

PENDING (needs play; phase 2, once MapTown is complete and Layout.Enabled is flipped):
- Boot with Layout.Enabled true: no "[HubDress] town layout skipped" or "stays as it is" line; Map.TownLayout true; HubDress.Report().Layout applied with moved 57, added 49, dropped 31; every Layout zone dressed; MapTown empty after.
- Boot with Layout.Enabled false: exactly today's slice 5 hub (C115 slice 5, C119, C120, C121 slice 5 values). Polish off: C114, with MapPrint.Sources(ServerStorage) showing MapV2 and MapTown untouched.
- Run with the town on: C34, C43, C80 (Edit math puts 32 of 60 sight lines on the old-gate control at (72, 201.5, -110), so blocks > 0 should hold), C82 (the zoom spot (-2, 204.75, 30) needs 20 open studs behind, which needs the MapTown plaza), C115 (needs the baseline's `expected`), C116 ("SunnyDay"), C117 (fog and flies 0 by day), C118 (at most 3500), C119, C120 (labels 55), C121 (61 waypoints, 91 intended walks open, live run from 16/24 in and out of a room within 240 s, 0 stuck), C122 (walkthrough; TownVisits = 10), TrainingProbe stand points, WorldProbe.
- InteriorFade in practice: Upper LTM >= 0.95 inside, CameraMaxZoomDistance <= 12 inside, Upper back to 0 within 1 s of leaving, walls fading between camera and head. All of this needs MapTown's Building models (Walls, Ceiling, Upper, InteriorVolume).
- In the town, the spawn on the terrace (root about y 210.75, facing the portal), the gate built at (115, 201.5, -123) with no gateClashes against anything but YardGround, the keepers standing at the moved NpcSpots, the statues' labels at 55.
- The HubWalks rebuild timing above.

VERIFICATION:
- [x] Every script read back after writing: 17 scripts byte-identical to the local gate-checked tree (bytes and djb2 listed above); line counts match; --!strict is line 1 and the last line is each module's return (ClientMain's `end`)
- [x] Remote cross-reference: no remote added or changed; the mirror-gate's remote-audit reported 0 findings (R1)
- [x] Purchase-finished handlers untouched (R2); ProcessReceipt assignments unchanged (not touched this cycle; remote-audit and exploit-lint clean)
- [x] No new handler; existing handlers untouched (E5, R3 clean)
- [x] No DataStore code touched (E4 clean); SCHEMA_VERSION = 3 (StatsService), unchanged
- [x] No magic numbers outside Config: every game tunable is a MetaConfig/Config row; Studio-only check literals are named constants at the top of each harness and probe; no loadstring (E3); no permission flag (E2)
- [x] Instances proved: InteriorFade is a ModuleScript under StarterPlayer.StarterPlayerScripts.Controllers; ServerStorage._ScripterVerify absent; Workspace.Map unchanged (2130 descendants, 2011 parts, no TownLayout attribute); Studio is in Edit (RunService:IsRunning false)
- [x] Foreman mirror-gate on the scratch tree (the voxelwars foreman.json, selene.toml, stylua.toml and content/): MIRROR GATE PASSED, 121 scripts, totals clean. The repo was untouched by the run (git status clean)
- [x] Edit dry run: HubDress.CheckLayout on the saved map (map side: 0 problems; with MapTown: 15 missing zones only; planted Yaw-on-Folder, taken Add name and missing Drop each caught); MapPrint.Expected 157 lines / 0 uncovered
- [x] get_console_output: no error from my scripts or chunks (Edit mode runs no scripts; the shared log's error lines come from other sessions' commands)

ISSUES:
#1 [MEDIUM]: HubWalks full rebuild may hitch the server for 100-300 ms in the town
Location: ServerScriptService.Server.Bots.HubWalks (build)
Expected: a rebuild in well under a frame budget   Actual: 1,830 pairs; in Edit, about 62.8k candidate SAT tests against the saved map's 238 solids, in one resumption
Impact: a server-wide stall on every rebuild (boot, leaderboard statue swaps), felt in every match on that server
Fix: luau-scripter — measure in phase 2; if over about 30 ms, add World.HubWalks.MaxWalk (about 90 studs) and handle shut-without-blockers pairs in WorldHarness wHubWalks
#2 [LOW]: C115 in the town depends on the Edit baseline carrying `expected`
Location: the Game Master's ad-hoc Edit baseline chunk (ServerStorage.VoxelTest WorldBaseline)
Expected: baseline.expected = MapPrint.Expected(workspace.Map, Layout, MapPrint.RUNTIME); source and statues read from MapTown   Actual: today's chunk builds neither
Impact: C115 fails with "no expected reading" until the chunk adds it
Fix: Game Master (or luau-scripter in phase 2) — add the three fields to the Edit baseline chunk

WAITING ON AIDEN:
- None (no new gate from this work; the architecture's Gate L and Gate S remain the Game Master's to record)

TOTAL: 17 scripts (1 created, 16 modified), 24297 lines
READY FOR REVIEW
