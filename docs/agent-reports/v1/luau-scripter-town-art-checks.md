=== SCRIPTER REPORT ===
Cycle: voxelwars polish round, slice 5 phase three (hub v3: the town), step 6, the checks after the art pass
Studio: d70fd7fd-0520-4449-a02c-06da21e004b7 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-town-art-checks.md (filed by the Game Master from the agent's final message, verbatim)
Architecture: T-Interactive/games/voxelwars/architecture-town.md (section 7; PLAY-TEST WALKTHROUGH)
Mode: B targeted fixes (a test run; one harness fix the art pass exposed)
Task: rerun the town's whole Studio check suite on the finished kit and report each check PASS or FAIL with evidence; change no game script.

READ THIS FIRST
- Every check you listed now passes in the town, the frame checks included. Studio drew the whole time (play client RenderStepped 26 a second, viewport 2385 x 1025), so nothing is NOT RUN. Bug T58's six frame checks all ran and passed: C80 walk, C82, C117Client, C118Client, C120's client marks and the TrainingProbe run (C83).
- Final session (session 2, town): ChecksPassed 13, ChecksFailed 0. Passed: C34, C43, C80, C82, C83, C115, C116, C117, C118, C119, C120, C121, C122. TownVisits = 10. C114 passed in a separate Polish-off boot (session 3).
- The art pass exposed one harness bug, and I fixed it in test code. WorldHarness's C115 plinth paths still named the greybox's Plinth_Wood and Plinth_Gem. The kit renamed them Plinth_Chest_Wood and Plinth_Chest_Gem, so C115 failed in session 1. Session 1 measured both chests at exactly 0.00 off their plinths' tops and centres, so the fault was in the paths, not the game. No game script changed.
- Two mistakes of mine, both handled:
  1. In session 1, I required QueueService from a Server chunk to read a queue. That built a fresh copy of Net, which rebuilt ReplicatedStorage.Remotes (luau-notes warns about this). I treated the session as spoiled, stopped it, and redid everything in session 2. Nothing from it persisted.
  2. My first Edit baseline ran DressControls and HubDress against the Edit VM's stale cached Config. That copy is from early slice 5: Dress.Zones = Plaza,LockerBooth, no Layout, no Fire.Parents. I rebuilt the baseline with a fresh clone of Shared.Config/MetaConfig/Theme before session 2, so C119Edit is now proven on today's rows (ISSUE #2).
- End state: Edit, with no DevPlayLock, WorldBaseline, C114Edit, TestEvidence, C82TestWall or temp folder left.
  - Theme is restored byte-for-byte (42331 bytes, djb2 4249479984).
  - Map is 2011 parts as saved, with no TownLayout. MapTown is 1527 parts in 16 zones, untouched.
  - Nothing was saved, published or committed.

CHECKS (TownLayout true unless marked; the final evidence is from session 2)
| Id | Result | Evidence |
|---|---|---|
| C114 (switch off) | PASS | Polish-off boot (Theme TEMP false, then restored). Server: Polish false, Config.Meta.Hub.World nil, no TownLayout, 12 waypoints, no TrainingGate, spawn (0, 201.6, 56), clock 16.2, 0 "[HubDress]" lines, 0 warnings. Workspace.Map: 17 of 17 zones equal to Edit with RUNTIME excused. Control with nothing excused: only LeaderboardRow differs (125 -> 141, its statues). MapPrint.Sources: 31 of 31 zones equal to Edit (MapV2 15 zones, 1045 parts; MapTown 16 zones, 1527 parts). WorldHarness absent ("unknown command"). C43 old rule PASS (lampShadows 4). Client: no WorldProbe.Run, no TrainingProbe.Run, clock 16.2, latitude 35, 0 slice-5 emitters on, 0 kit Glow lights on (the 36 lit Glows are all saved old-map lamps). |
| C115 | PASS (session 1 FAIL, harness) | Session 2: "C115Server clean \| C115Controls clean \| 157 saved items, 157 live; 16 of 16 listed zones dressed; undressed as saved: HubWaypoints", controls slotAttribute 2/0, keptAttribute 2/0, statuePart 1/0. Session 1 failed only on "no CrateStage.CrateDisplay_Wood or CrateStage.Building.Interior.Plinth_Wood" (and Gem). Those are the stale paths; the live boxes measured bottom 205.000 on plinth top 205.000 at (86, 73) and (86, 85). |
| C116 | PASS | "C116Server clean \| C116Client clean": 3 light marks against SunnyDay, 49 values each, 0 fails, with the kit Glow counts: Brazier_A_Coals 4, Candle_Cluster_Pane 3, Chandelier_Iron_Pane 13, Lantern_Hanging_A_Pane 12, Lantern_Post_A_Pane 16, Sconce_Candle_Pane 22, Forge_Hearth_Embers 1 (71 = MapTown's count). Hub: 71 of 71 on. Low-end: 18 on (braziers 4, chandeliers 13, hearth 1, the LowEnd rows). Server Lighting: 39 values unchanged. |
| C117 | PASS | "C117Sources clean \| C117Client clean". Sources against the Edit reading of MapTown (Fire 5, Fog 0, Flies 0, Banners 20; the art pass added 4 Brazier_A): 5 fires tagged, 5 AmbFire. FogPick: the town's day picks no fog from 6 points. Client, 7 fx marks at the Forge door: hub 10 emitters on (130 expected particles), lowEnd 10 (65), off 0 (Mode set), back 10, banners 7 swaying of 20, fire loops 1, leaves on (2), wobble 1.5 peaks a second, at most 7.8% of base. |
| C118 | PASS | "C118Server clean \| C118Client clean". Server: 1811 parts against an aim of 3500 (1527 moved in, 31 runtime, 253 kept old), MapTown empty after dressing. Client cost, session 1: Heartbeat 0.691 ms on, 0.496 ms paused, 0.630 ms on again. Frame 39.1 / 39.0 / 39.0 ms (about 26 fps in this window). Own bodies 0.082 + 0.087 ms on, 0 paused. Session 2: the same pass, but frames were 80-88 ms because wHubWalks was running. My chunk's criteria: every phase has frames; paused costs 0; on, each module works and the two together stay under 1 ms a frame. Not a phone measurement. |
| C119 | PASS | "C119Server clean \| C119Edit clean \| the Edit run tried 17 of the saved place's 17 zones \| rules whose drop lost nothing: Attributes,Classes,Holders". The Edit run used fresh Config (15 Dress zones, 16 Layout zones). Losses: Tags 30 items / 42 parts, Names 11 / 27, Floors 17 parts, Keep 5 parts. |
| C120 | PASS | "C120Client clean \| C120Labels clean \| C120Server clean \| C120Queue clean \| queue none>BedWars>SkyWars>none".<br>- On the six real statues: 8 marks (real, Mode hidden and back, cutscene hidden and back, picker 6 of 6 cards, presses, hub), each with 1 label and 1 prompt, reach 55, labels equal to the snapshot and the server. TextBounds non-zero (widest MURDER MYSTERY 248 x 30).<br>- Presses (InputHold transport): BedWars join, SkyWars move, SkyWars leave, all triggered.<br>- Real E at the real SkyWars statue: server queue SkyWars, a second E gave nil.<br>- Stand-in controls (Nope / Spleef with no label) not rerun. ModeStatues is unchanged since the slice 5 pass. |
| C121 | PASS | "C121Server clean \| 1830 walks, 179 open, 1651 blocked ((beyond MaxWalk) 1320, ...), 3 grazing; isolated 0; groups 61 \| forced 01-06: chosen 20, shut again 0 \| planted on 01-02: shut, chosen 0; taken away: open, chosen 21 \| chains from 1074 stops: 8393 offered; 108 pair-only clips; 0 stops offered none \| C121Bots clean \| 26 walks; 1019 studs; stuck 0; resyncs 0; nowhere 0". All 91 intended walks open. Solids 389 (greybox 307). wHubWalks took 89.4 s. Live run, placed at Waypoint_17 and Waypoint_25: doorCrossers 2 of 2, roomEntries 3, ranSeconds 120. The evidence line still says "for 240 s" (T54). |
| C122 (walkthrough) | PASS | "C122Server clean \| C122Client clean \| TownVisits 10; presses 9; Crates@26, Upgrades@60.4, Shop@81.9, Portal@104.3, Index@129, ClassesEntrance@149.9, ClassesBay@170.1, Locker@198.8, HallOfFame@237.4, TrainingGate@424.9".<br>- Spawn root (0, 210.75, 76), facing the portal (dot 1.00), TownLayout true, 15 stations, 0 HubDress lines.<br>- Walks used character_navigation, presses were real E (user_keyboard_input), and every panel was closed with a real click on its TitleBar.CloseButton.<br>- The Hall of Fame was reached over Bridge_NW (-48, -94), with 3 BoardGuis enabled and on screen facing me.<br>- Inside the Vault: Upper least LTM 1.00, max zoom 12.<br>- C122Client: no fails, so all six rooms were entered, faded and came back, the zoom stayed at 12 or less inside, and all seven panels showed.<br>- At the gate, E entered Training (Mode = Training). |
| C34 | PASS | "map parts=1811 spawn dot=1.00 town failed=[]" (session 1: 1819) |
| C43 | PASS | "variants=22 mapsUnreadable=66 lampShadows=6 others=69 held=checked failed=[]" |
| C80 (walk half) | PASS | "clashes=0 blocks=0 nearEntrance=2.0 maxStep=2.7 samples=338 toPrompt=14.0 entered=true failed=[]". Real walk from the Hall of Fame through the yard gap (80, -111) to (101.5, -121.5), then real E. |
| C82 | PASS | "wall near=2.12 remembered=10.00 camera=10.00; glass near=9.00 remembered=9.00; plain remembered=7.50 camera=7.50; restart over=12.00 remembered=20.00; flips over0=20.00 over100=20.00 over1100=20.00 first0=10.00; ghost=10.00 truss=10.00 post=2.13 behind=true failed=[]". Afters were read at the town zoom spot (-2, 204.75, 30), which is open behind. The open and near legs were read 8 studs from the gate. Real Training entries came through the gate prompt (InputHold, the probe's Enter); t75End gave the Over view. |
| C117Client | PASS | see C117 (7 marks, 0 fails) |
| C118Client | PASS | see C118 |
| C120 client marks | PASS | see C120 |
| TrainingProbe run (C83) | PASS | "free=15/15 none=0 after=0 behavior=LockCenter moments=[NiceButton,WearButton] openBeforeReveal=[2d:none,3d:none] openAfter3d=none failed=[]".<br>- Hub, first-person zoom: all 7 panels opened by MetaUI, and all 7 stations by prompt from the town stand points, the Portal (0, -60) included, each with the right panel and the mouse free (503-587 px).<br>- realE: LockerPanel by real E. Then a real close click, then the 2D and 3D reveals closed by real clicks.<br>- My first try ran it inside Training, where hub panels do not open (game behaviour). It was redone in the hub. |

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- ServerStorage.VoxelTest.WorldHarness (ModuleScript, 1835 -> 1838 lines; 62553 -> 62606 bytes; djb2 925948940 -> 2964116197). TOWN_PLINTHS now points at the kit's plinth MeshParts: "CrateStage.Building.Interior.Plinth_Chest_Wood.Plinth_Chest_Wood" and "...Plinth_Chest_Gem.Plinth_Chest_Gem". The check logic is unchanged and still needs a BasePart. Test code only. [surgical, 1 edit] The Studio Source is byte-identical to a scratch tree that passed the full mirror-gate: 121 scripts, 0 findings in remote-audit, exploit-lint, content-lint, schema-guard, Selene and StyLua. That tree is at C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\2e6aece3-47ad-4c2d-9265-312eb0917ee1\scratchpad\gate. The repo mirror is not updated; it is yours to mirror.
- ReplicatedStorage.Shared.Theme: temporary only, for C114's switch-off boot (POLISH_ENABLED = false), restored byte-identical (42331, 4249479984). This is the "as you ran it" procedure, not a change.

REMOTES:
- None added or changed. No TestEvidence bridge: I copied client JSON into server clientEvidence calls. C82Client was trimmed to the six fields its check reads.

INTERFACE CONTRACT:
- N/A

INSTANCES CREATED:
- None that persist. Temporary, all removed and proven gone in Edit:
  - ServerStorage.DevPlayLock "town-art-checks-scripter 1794008185"
  - VoxelTest WorldBaseline (42625 chars) and C114Edit attributes
  - ServerStorage._ScripterVerify clone folders
  - play-only: C82TestWall, _ScripterWalks / _ScripterMouseLog attributes

ASSETS USED:
- None

SCHEMA MODULE: N/A (no player-data change; StatsService SCHEMA_VERSION 3)

FIXES APPLIED:
- #1 [LOW] ServerStorage.VoxelTest.WorldHarness: C115's plinth paths changed to the art pass's kit names. VERIFIED: read back at 62606 bytes, djb2 2964116197, 1838 lines, --!strict first, `return WorldHarness` last; the old path is absent and the new one present. C115 then passed in a fresh session.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1 (WorldHarness above; Theme restored to 42331 / 4249479984, no TEMP text)
- [x] Remote cross-reference unchanged (R1); remote-audit 0 findings on the gated tree
- [x] Purchase-finished handlers untouched (R2); ProcessReceipt assignments in place: 1, untouched
- [x] No handler changed (E5, R3)
- [x] No DataStore code touched (E4); SCHEMA_VERSION = 3
- [x] No magic numbers added; no loadstring (E3); no permission flag (E2)
- [x] Instances proved: the final Edit read-back shows Map 2011 parts, MapTown 1527 / 16, ServerStorage 9 children and Workspace 3 as before, and every other script hash as at the start (MetaConfig 74381 / 1699226232, HubDress 26323 / 2658494950, HubWalks 11259 / 2484756200, WorldProbe 49702 / 4292519972, TrainingProbe 93630 / 2282731930)
- [x] Console clean in session 2: the three ready lines plus two test-caused lines ("[ChestCutscene] Assets.Models.Chest_Wood is missing, using the 2D reveal" from the probe's 2D reveal, and the MCP's camera-type reset). Server log: 0 warnings, 0 errors, 0 HubDress lines in every session.
- [x] Play stopped after each session; get_studio_state = Edit

ISSUES:
#1 [LOW]: C115's plinth paths broke on the kit's plinth names (fixed, test code)
Location: ServerStorage.VoxelTest.WorldHarness TOWN_PLINTHS
Expected: the paths of the kit plinths   Actual: greybox names Plinth_Wood / Plinth_Gem, so C115 failed with "no ... or ...Plinth_Wood"
Impact: none on players; C115 could not pass on the finished town
Fix: luau-scripter: done (see FIXES APPLIED). Game Master: mirror it, and it needs the place saved (studio_ui ask below).

#2 [MEDIUM]: Edit-run checks read a stale Config unless Config is clone-required
Location: the ad-hoc Edit baseline chunk (WorldBaseline.controls = DressControls.Run with HubDress)
Expected: today's Dress and Layout rows   Actual: the Edit VM's cached Config is from early slice 5 (Dress.Zones = Plaza,LockerBooth; no Layout; Effects.Fire without Parents)
Impact: none on players. C119Edit from a plain-require baseline exercises old rows, so the greybox run's "C119Edit clean" may have tested stale rows. This run's C119 used fresh rows (clone of Shared.Config/MetaConfig/Theme, with the Config require in the DressControls and HubDress clones pointed at it) and passed.
Fix: Game Master / luau-scripter: keep the baseline chunk as a file in the repo (for example T-Interactive/games/voxelwars/tools/checks/edit-baseline.luau) with the fresh-Config clone built in, rather than rebuilding it ad hoc each run. I can write it if you want it.

#3 [LOW]: The Forge counter can be climbed
Location: Workspace.Map.UpgradesStall.Building.Interior.Counter_Forge (Collision_1 top 205.5, 4 studs over the 201.5 floor)
Expected: the counter keeps players on their side   Actual: character_navigation to (80, 203, 5) ended standing on the counter top (root y 208.7); JumpHeight 4.3 clears it
Impact: a player can stand on the keeper's counter; harmless
Fix: architect / world-builder at Gate L, with T57 (every barrier lower than 4.3 can be jumped)

#4 [LOW]: Walkthrough step 8's "opens on Builder's card" is not checked
Location: ClassesHall.Bays.Bay_Builder prompt -> HubPanels.ClassesPanel
Expected: the panel opens with Builder's card selected   Actual: ClassesPanel opened (the ClassesBay visit counted). No visible label containing "Builder" was found, and no check reads the selected card.
Impact: unknown; possibly none
Fix: luau-scripter (test code, optional): give C122Client or C83 a read of the Classes panel's selected class after a bay press

Notes for the buglist (no new work):
- T58 can close: all six frame checks ran in the town and passed.
- T55 can close: the Portal stand (0, -60) works (C83 E_Portal opened ModePicker).
- T54 still shows: C121's line prints "for 240 s" for a 120 s run.

WAITING ON AIDEN:
- studio_ui: Save the place (or let Team Create autosave). The WorldHarness plinth fix exists only in the open Studio session, beside MapTown's art and ceilings; the MCP cannot save. This adds to the world-builder's open save ask and is not a new gate.

TOTAL: 1 script modified (test code, 1838 lines); 0 game scripts changed
READY FOR REVIEW

GAME MASTER NOTE (on filing): the place was saved by the Game Master at 2026-11-07T00:17:16Z (Saved new changes, log line), after the mirror (121 scripts; only WorldHarness's two plinth paths changed) and mirror-gate PASSED at 00:16:47Z, so neither save ask stands.
