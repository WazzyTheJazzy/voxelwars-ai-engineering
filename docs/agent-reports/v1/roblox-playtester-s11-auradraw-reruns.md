=== PLAYTEST REPORT ===

Cycle: VoxelWars Release 2 (Wardrobe), Slice 11 fix round R2-S11-AURADRAW (causes 1 and 2), reruns C133, C152, C153, C130 and world/48 E1-E6, 2026-11-19
Studio: 0623995e-595d-4355-86ee-7c6ae74ca8c4 (place "VoxelWars", placeId 102398406188704), unchanged all run
Report path: T-Interactive/games/voxelwars/reports/v1/roblox-playtester-s11-auradraw-reruns.md
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-s11-auradraw.md (Build Order step 4)
Foreman gate: PASS (commit 6f272bb2, 155 scripts, digest 1876576668, 0 findings)
Change scope: CODE (verification only; nothing edited, saved or published)

MANIFEST: 155 scripts, 0 new remotes, 4 play checks (C130 8, C133 13, C152 10, C153 7 marks) plus world/48 E1-E6; Workspace 2012 parts, KitArt.Fx 34 templates

Pre-checks: Edit; DevPlayLock nil; 155 / 1876576668; no AgentHelpers, no CosFx_*, no FxProbeRigs, no WardrobeClone; foreground "VoxelWars - Roblox Studio" (read by Win32 GetForegroundWindow); no game window (only RobloxPlayerBeta 12996, no window); lock claimed "s11-auradraw-reruns 1795130422". One play session for all four.

Test 1. Game Structure: PASS
   155 scripts, digest 1876576668 before and after; no new script or remote; world/48 E1-E3 pass.
Test 2. Scripts Substance: PASS
   Digest unchanged before and after play. WardrobeHarness, KitArtHarness, WearHarness, FeelHarness, WardrobeProbe, CutsceneProbe, AudioProbe ran live without a script error.
Test 3. RemoteEvents: PASS
   Locker_Equip by real clicks (Cos_Head Head_Beanie, Cos_Cape Cape_Red) and the wear commands; no remote changed.
Test 4. World/Spatial/Path: PASS
   Navigation reached Workspace.Map.LockerBooth.PromptAnchor; E opened the room and the legacy Locker. Edit world unchanged at 2012 parts. Geometric/observed only.
Test 5. UI Structure: PASS
   Real clicks worked: HubHud.LeftGrid.LockerButton, LockerPanel HeadTab/HatChip/ItemCard_* (legacy), WardrobeList LookTab/HeadChip/CapeChip/ItemCard_*/MainButton, StageControls.CloseButton. C133 13/13.
Test 6. Tags/Config Wiring: PASS
   C130 8/8, C133 13/13, C152 10/10, C153 7/7, world/48 E1-E6 pass with every control flagged.
Test 7. Performance/Content: PASS
   World parts 2012 / 5000. Volume parts and room clones all cleaned (see volume reads). No texture-memory reading was asked this run.
Test 8. Server Boots Clean: PASS
   Server and Client datamodels; ProfileLoaded true; "[VoxelWars] Server ready with 6 modes"; console had 0 game errors (known control lines only, below). Play stopped; Edit confirmed.

CHECKS (each: marks line read back in the same call as the evidence; its controls line)

C130 PASS 8/8 (legacy Locker under WardrobeProbe RoomOff, then RoomOn left to C133).
 check: {"ok":true,"evidence":"KitArtMarks 8 of 8; controls=8/8 failed as expected; Rows=pass | Families=pass | Boot=pass | Rollback=pass | Sites=pass | WearOnly=pass | ServerOnly=pass | Templates=pass","pass":true}; KitArtMarks read back 8.
 controls line: controls=8/8 failed as expected (t130Tally {"ok":true,"of":8,"controls":8,"marks":8}; t130Server ServerOnly reports controlFailed false on the server because its control is client-side, "control 1" in the tally evidence).
 Sequence: t130Begin {ok, enabled true, boot ran true, Wearables 204 parts}; RoomOff; real LockerButton path not used (E at the booth); real clicks HeadTab, HatChip, ItemCard_Head_Beanie, CapeTab, ItemCard_Cape_Red (Cos_Head Head_Beanie, Cos_Cape Cape_Red); C130Client sent; Q closed the Locker; C130ArrowArm {armed true}; t130Arrow {ok, id 990001}; C130ArrowRead {seen true, probe true} sent under id C130ArrowRead; t130Server {ok, inHub}; C130Worn {head/cape kitKey set, bots kit 4 worn 4}; t130Tally; c114Kit {start=false} read the on-state (pass false, fails list as the architecture expects, atlas "not v6"; the switch-off half is not runnable in Studio, known R2-S10-C114OFF); t130End {ok, restored Cape_Phoenix, Head_Crown, probesLeft 0}.
 Note: my first hand-copy of C130Client dropped Head_PumpkinHat from the boot name list; I caught it and re-sent the exact JSON before t130Server, so Boot read "client names match".

C133 PASS 13/13.
 check: {"ok":true,"evidence":"WardrobeMarks 13 of 13; controls=13/13 failed as expected; Rows=pass | Shots=pass | Sources=pass | OffPath=pass | Open=pass | Turn=pass | TryOn=pass | KitOnly=pass | Parity=pass | Wear=pass | Trail=pass | Close=pass | Phone=pass","pass":true}; WardrobeMarks read back 13.
 controls line: controls=13/13 failed as expected (t133Tally {"of":13,"controls":13,"marks":13}).
 Sequence: t133Begin {ok, on true, granted Head_Beanie, Cape_Red, Title_Rookie, Frame_Oak, Kill_Bonk, Trail_Leaves; lockedHead Head_FlameHalo}; RoomOff; C133Off {real: clones 0, cameraCustom true, oldCards 6, control failed}; RoomOn; real LockerButton (room open: Scriptable, WardrobeClone present); C133Open, C133Turn, C133TryOn, C133KitOnly sent; real clicks LookTab, HeadChip, ItemCard_Head_Beanie, MainButton, CapeChip, ItemCard_Cape_Red, MainButton (Cos_Head Head_Beanie, Cos_Cape Cape_Red); C133Parity, C133Wear, C133Trail, C133Phone sent; real StageControls.CloseButton; C133CloseArm {armed, exits 1}; t133Exits {ok, q, respawned, backInHub, match all true, exits 3}; C133Close {4 exits button/close/match/died all true, 0 clones}; t133Server all six pass with controls failed; t133Tally 13; t133End {ok, restored true, clones 0, listener false}.
 All client JSON was hand-copied (no client-to-server channel); the harness accepted it.

C152 PASS 10/10.
 check: {"ok":true,"evidence":"WearMarks 10 of 10; controls=10/10 failed as expected; pending 0; Final=pass | Hinge=pass | Mythic=pass | Hair=pass | Context=pass | Equip=pass | Schema=pass | Cards=pass | Cull=pass | Leftovers=pass","pass":true}; WearMarks read back 10.
 controls line: controls=10/10 failed as expected, pending 0. Server-side Mythic control reads false in t152Server (its control is the client-side one, which failed), the same as the previous reruns.
 Sequence: t152Begin {ok, 3 probes, granted 7, wear Cape_Starfall and Knight outfit}; C152Hair {crown 2 = bare 2, beanie 0}; C152Cull {far [1x6], near [0x6], cullStuds 90, local rig 0}; C152Cards {back dot 0.771}; C152Mythic {spin 60.002 in 3.00 s, lag 0.9555, pulse 0.920-1.080}; C152Hinge {5 rows, hem 20/60, idle +-3.02, stop -5.95}; t152Server; t152Tally; t152End {ok, restored true, differences [], probes 0}.

C153 PASS 7/7.
 check: {"ok":true,"evidence":"FeelMarks 7 of 7; controls=7/7 failed as expected; Rows=pass | Choice=pass | Played=pass | Sparkle=pass | Motion=pass | Stands=pass | Flap=pass","pass":true}; FeelMarks read back 7.
 controls line: controls=7/7 failed as expected.
 Sequence: t153Begin {ok, locked Head_FlameHalo, wear Cape_Starfall, granted Head_Beanie}; C153FlapArm {armed}; keys S+LeftControl 0.7 s, release 1.5 s, W+LeftControl 0.7 s; C153Flap {live 2, control failed}; real LockerButton, LookTab, HeadChip, ItemCard_Head_Beanie, MainButton (Cos_Head Head_Beanie); metaGrant wear Head "" (Cos_Head ""); C153Played {ok true, wear delta Equip 1, WearCloth 1, Wear 1; control failed}; C153Sparkle; C153Motion; C153RowsStart then C153Rows polled until done ({judged 12, 15.4 s, control Failure}); real StageControls.CloseButton; C153Stands (Hold, Seek, Release for the four items); t153End {ok, restored true, differences []}.
 Note: the first C153Played read ok false because I had already clicked Wear on the Beanie before the probe (it needs the slot empty); the harness order in the previous run also emptied the slot first. Re-run after the wear reset passed.
 Not read: ChestCutscene.Debug().Playing (it needs a game-module require, which the rules forbid); the camera read Custom after the real close and the MCP's Scriptable reset applied only after chunks.

world/48 E1-E6 PASS (Edit, read-only; the file's code pasted without its comments and FINAL/EXPECT_RELEASE2 false as in the file).
 {"pass":true, E1 pass (problems []), E2 pass (switch 1, otherSwitch 0, isStudio 1, row 1), E3 pass (templates 38, parts 204, standIns 0), E4 pass (leftovers 0), E5 pass (real 38, faults 0), E6 pass (templates 34, standIns 0, copies 0, problems []).
 controls: E1 true, E2 true, E3 true, E4 true, E5Part true, E5Texture true, E5Digest true, E6Burst true, E6Texture true, E6Card true, E6Part true, E6Digest true, E6Copy true (13 of 13 flagged).

VOLUME AND ROOM-CLOSE READS (Client; "bad" = a CosFx_Volume_* with a Model ancestor other than Workspace)
 After C133 real room close: volumes 0, CosFx_Volumes folder children 0, bad 0, under the camera 0, CameraType Custom, WardrobeClone nil, HubHud.Enabled true.
 After C133Close (all four exits): volumes 0.
 After C153's real room close: volumes 0, folder children 0, bad 0, under the camera 0 (CameraType read Scriptable, the MCP's reset after a chunk).
 After C153Stands: volumes 0, folder children 0, bad 0, under camera 0, on Terrain 0.
 End of play (Client): volumes 0, Folder empty, WardrobeClone nil; 3 CosFx_* remain, the worn Head_Crown / Cape_Phoenix item effects on the character (by design, as in the earlier report; 0 in Edit).
 Counts were 0 and bad 0 everywhere; no volume part ever had a Model ancestor other than Workspace.

CONSOLE (get_console_output after t153End; the log held this session's lines)
 Game errors: 0. Boot: "[BotHarness] ready", "[MetaHarness] ready", "[VoxelWars] Server ready with 6 modes".
 Known control lines: "[KitAssets] no Wearables template Head_Beanie" x3 (C130/C133 hidden-template controls); "ContentId: rbxassetid://1 failed due to: Request asset was not found" x6 and "Failed to load sound rbxassetid://1" (C153 Rows BAD_ID control).
 Tool notes: Assistant plugin version changed (restart advice); execute_luau camera resets Scriptable/Custom. No "[CosmeticFx]", "[CosFxService]", "a frame failed" or "[KitArt]" lines.

STATS:
- Parts: 2012 / 5000 (unchanged)
- Scripts: 155 (digest 1876576668 before and after)
- Remotes: 0 changed
- Console at boot: 0 errors, known control warnings only
- Play sessions: 1 for all four checks; world/48 in Edit afterwards
- Studio calls used: about 105

ISSUES FOUND: 1

#1 [LOW]: C153 walkthrough needs the head slot emptied before C153Played, and C153Rows needs C153RowsStart
Location: roblox-architect-wardrobe-feel.md PLAY-TEST WALKTHROUGH steps 6 and 8
Expected: a straight run reads 7/7
Actual: after the step 6 real Wear click, C153Played reads ok false (nothing to equip) until metaGrant wear Head "" is sent; C153Rows returns done:false forever unless C153RowsStart is run first
Impact: a false C153 FAIL for anyone following the document literally; no game fault
Fix: architect (docs) or Game Master: add the metaGrant wear reset and the C153RowsStart call to the walkthrough

WAITING ON AIDEN:
- None

End state (proved in Edit): play stopped (Edit; studio_id unchanged), DevPlayLock cleared and read back nil, 155 scripts / 1876576668, no AgentHelpers, no FxProbeRigs, 0 CosFx_* under Workspace, Terrain or the camera, no WardrobeClone, no CutsceneTrailWisp, parts 2012. Profile restored by t130End, t133End, t152End and t153End (differences []). Nothing saved or published.

VERDICT: PASS
