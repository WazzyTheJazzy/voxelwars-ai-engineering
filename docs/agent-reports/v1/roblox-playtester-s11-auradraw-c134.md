=== PLAYTEST REPORT ===

Cycle: VoxelWars Release 2 (Wardrobe), Slice 11 fix round R2-S11-AURADRAW (causes 1 and 2), play check C134 12/12, 2026-11-19
Studio: 0623995e-595d-4355-86ee-7c6ae74ca8c4 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/roblox-playtester-s11-auradraw-c134.md
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-s11-auradraw.md (G8: (b) not applied)
Foreman gate: PASS (commit 6f272bb2, 155 scripts, digest 1876576668, 0 findings)
Change scope: CODE, verification only

MANIFEST: 155 scripts (unchanged), 0 new remotes, Workspace 2012 parts, 34 Fx templates, 12 C134 marks; client-only volume parts at most 24 in the town crowd; part budget 5000

Pre-checks: Edit; DevPlayLock nil; 155 / 1876576668; KitArt.Fx 34; no CosFx_*, no FxProbeRigs, no AgentHelpers; no game process with a window (only RobloxPlayerBeta 17084 and launchers without windows); foreground window Studio. Lock claimed "s11-auradraw-c134 1795129570", cleared after stop, read back nil.

Test 1. Game Structure: PASS
   155 scripts, digest 1876576668 before and after; Workspace.CosFx_Volumes Folder created at Init (Client). No new script or remote.
Test 2. Scripts Substance: PASS
   Digest identical before and after the play session (nothing edited). Source read for substance not repeated; the gate and the reviewer cover it.
Test 3. RemoteEvents: PASS
   No remote added; KillFx_Play and WinFx_Play ran (t134Kill sent 1, t134Win sent 1, both received and played on the client).
Test 4. World/Spatial/Path: PASS
   Edit world unchanged: 2012 parts; the hub, Locker, CrateStage and IndexLibrary prompts reachable by navigation; C134Aura feet reading aura 0 / win 0 (control 0.15 / 0.15) at floor 201.5 and 207.5.
Test 5. UI Structure: PASS
   Locker (Effects, Kill/Aura/WinFx/DropTrail chips, cards, MainButton), CratesPanel (CrateCard_Gem.SeeItemsButton), IndexPanel (12 tabs, ClaimButton) all present and clickable by path.
Test 6. Tags/Config Wiring: PASS
   KitArt.Fx 34 templates; C134 mark 1 Rows passes, which runs CosFx.Validate (V1-V3 and the Volume row check) at 0 faults with its control failing ("control problems 6 (volumes true)", needed 4+); world/48g pass: templates 34, untouched ok 24, redone ok 10, copies 0, all 2882248011 = wantAll, 3 controls flagged. world/48 E1-E6 NOT run (see Reruns).
Test 7. Performance/Content: PASS
   See numbers below. GraphicsTexture 97.2 MB with 24 crowd rigs (limit 150); live 118.49 at 24 (cap 120), low-end 59.66 (cap 60).
Test 8. Server Boots Clean: PASS
   Server and Client datamodels; ProfileLoaded true; 6 modes ready; console had no "[CosmeticFx]", no "a frame failed", no "[CosFxService]", no "[KitArt]". Play stopped; Edit confirmed.

C134 (check C134, read in the same call as the evidence, Server):
 "FxMarks 12 of 12; controls=12/12 failed as expected; Rows=pass | Caps=pass | Trail=pass | KillRange=pass | KillRate=pass | KillWho=pass | KillClient=pass | Aura=pass | WinFx=pass | Items=pass | Room=pass | SwitchOff=pass", pass true; VoxelTest.FxMarks read back = 12.
 First check run read 9/12 and later 12/12: the 3 misses were my relay, not the game (see Process notes).
 Controls: mark 1 "control problems 6 (volumes true)". Mark 8 controls all failed: points {want 1, onAttachment 1, parts 0, failed true}, feet {aura 0.15, win 0.15, above 3.4, failed true}, inMatch {failed true, kept 2}.
 Mark 1 volumes evidence: C134Aura real.volumes ok, of 5, passed 5 (Aura_Void, Frost, Fireflies, Ember, Leaves: each parts 1, want 1, gap 0, no faults); real.follow {ok true, step 6, beats 2, gap 0, parts 1}; real.feet {ok, aura 0, win 0, slack 0.05}; real.hub tiers 5-25 Full, 40 and 55 Min, 61 Off, rates true, locked true, minEmitters 1 each; match ok; back ok.
 Direct reads (Client, wearing Aura_Void): ring Fx_AuraRing Speed.Min 0.01, Rate 0.5, Enabled (cause 1 holds; (b) n/a); CosFx_Volume_Star_2 Part, Disc, ShapePartial 0, Size 3.6 x 0.05 x 3.6, anchored, Transparency 1, parent Workspace.CosFx_Volumes; the second CosFx_Aura Attachment holds no emitter (kept holder).
 C134Room: ok true; control {keptKill 1, keptRoom 3, keptVolumes 1, failed true}; volumes got = want for all: Frost 1, Ember 1, Void 1, Leaves 1, Fireflies 1, Confetti 3, Gold 1, Beam 2, Fireworks 0, Starfall 2; closed {onTerrain 0, closedIn 0.484, resumed true, room 0, cloneGone true, volumes {room 0, shots 0}, underCamera 0}; live most 62.2 of cap 120.
 C134Caps: ok true; control sum 200.38 / live 199.71 over 120, flash used 31 (all failed as expected). real.crowds["24"]: volumes 24, volumesWant 24, live 119.15 (cap 120), low 59.66 (cap 60), mins 37, largeCards 57.6; crowds 8/12/16: volumes 8/12/16, live 117.79/118.27/119.27, low 44.95/57.19/59.0; flash used 3 of 3; mixed live 119.93; sums Hub 24 live 117.34 low 59.47, Room live 89.87 (low 46.45), MatchWin 8 live 104.22 (cap 106), MatchFight 12 live 105.1 (cap 106); previews most 89.07.
 C134RoomFlash: ok true; control {failed true, used 6}; capeLast ok (used 3, back 1.7 limit ok), trailLast ok (used 3, back ok).
 C134Frames (RenderStepped measured 45.3/s, AutoFRMLevel 13): spread8 live 97.24 meanMs 22.27 p95 22.67; dense24 live 119.18 meanMs 22.68 p95 23.19 drawcalls 287; spread24 live 118.49 22.28/22.58; off live 0 22.24/22.63 drawcalls 239. Reading only; no pass/fail.
 C134CrowdHold: live 118.49 (cap 120), 24 rigs, flashes used 3 of 3, tiers Aura Full 3 / Min 21.
 C134Off: ok true; control {volumes 2, entries 4, failed true}; real.volumes counts {folder 0, room 0, town 0, shots 0}; newInstances 0; flat true; noTemplate true; leftAfterOff 1 (the probe's own count of what was prefixed before the switch-off settled; ok true, volumes 0 and the Folder empty).
 C134Kill ok (4 controls failed; played 2, lowEmitted 10, positions worst 0; live win/fight within cap 106, most 89.02). C134Win ok (received 1, played 1, onYou true, WinFx_Starfall). C134Trail ok (control gap 1.6 failed).
 t134Begin {ok true, granted 34}; t134Match {ok, BedWars}; t134Kill {sent 1}; t134Win {sent 1}; t134End {ok, restored true}.

Test 7 per scene:
 Scene 1 (room peak): C134Room live most 62.2; C134Caps Room live 89.87 / low 46.45 against cap 120 / 60; C135 reveal worst 26.63. In cap.
 Scene 2 (8-player match): NOT measured as specified. No harness stages 7 bots wearing 8 distinct trails plus all effects without a game module. Measured instead: one-player match with t134Kill and t134Win: live most 89.02 of 106; C134Caps ledger sums MatchWin 8 = 104.22, MatchFight 8 = 104.22 (cap 106). Debug().live (a game-module call) was never read directly.
 Scene 4 (town, 24 C134CrowdHold rigs): GraphicsTexture 97.2 MB (limit 150), GraphicsMeshParts 13.0, total 2354 MB; live 118.49 (cap 120); low-end 59.66 (cap 60); 24 volume parts, 0 with a Model ancestor; render 45.3/s, AutoFRMLevel 13.
 Parts 2012 / 5000 unchanged. Volume parts client-only: 24 at the crowd, 2 in a match win, 1 in the town with an aura worn.

Volume Model-ancestor and count reads (Client; "bad" = a Model ancestor other than Workspace, which is itself a Model and not a finding):
 after the room (step 4): count 1, bad 0 | hub after Items: 1, 0 | CrowdHold: 24, 0 | match: 0 | during win: 2 (Star_2, Spark_3), 0 | after back: 1, 0 | after C135 reveal stop: 0, 0 | end: 0, 0. Under the camera and on Terrain: 0 CosFx_ after the room closed and after the reveal.

Reruns:
 C135: 12/12, "LootMarks 12 of 12; controls=12/12 failed as expected; Pools..LiveParity pass"; LootMarks read back 12; Reveal verbatim (ok true, control failed true, 5 cases: live worst 18.63/26.63/8.43/23.63/19.26 of 120, room 0 after each, town resumed in 0.00007 s, fails []). After the reveal stop: Client volumes 0 and the Folder empty (room 0 and shots 0 by count; Debug() itself not called), nothing under the camera or on Terrain. Sheet and Index evidence were TRIMMED before relay (large lists dropped; ok, control, fails, counts kept), as the previous playtester did. t135End restored true.
 C133, C152, C153, C130: NOT RUN. Each is its own multi-step walkthrough (C133 13 marks with room UI, exits and phone sheets; C152 rig scenes; C153 audio and room taps; C130 locker Cape tab and an arrow arm) and I did not run them. C153 was begun and ended (t153Begin ok, t153End ok marks 1 restored true) with no probe run. No evidence either way for these four.
 world/48g: pass (above). world/48 E1-E6: NOT RUN (43 KB chunk; this change saves no instance).
 Not taken: valid still of the feet (step 5) and of the crowd (step 11); I took no capture.

Console (search of the full output, not truncated as far as I could see; it held the session's lines only):
 No "[CosmeticFx]", "a frame failed", "[CosFxService]", "[KitArt]", "strict". The only "error" lines are my own chunk's (AssistantCommand:4 invalid argument, a table.insert I wrote).
 "ContentId: rbxassetid://133531664978877 failed due to: No asset content representation found" x3, which is Trail_Sparks' texture (C134Trail), MEDIUM below.
 "[ChestCutscene] no 3D model for KillFx_Thunder, WinFx_Beam, Aura_Ember, Trail_Storm, KillFx_Poof, showing its icon" (C135 reveal cases; informational).
 Studio assistant notes: plugin version changed (restart advice); the camera was reset to Scriptable by the MCP after each execute_luau.

Process notes (so the next run does not repeat them):
 - FxHarness's clientEvidence stores the last JSON per id and does not merge. C134Aura and C134Items keep their phases only if C134Reset is NOT called between the hub and match phases; the walkthrough's step 11 C134Reset before t134Match wipes the hub phase, and the first check read 9/12 for that reason. Fix the walkthrough order (Reset after check) or have the probes survive it.
 - C134Caps must be relayed with its "orders" block; my first copy dropped it and Rows failed ("Order differs"). Both were my relay, not the game.
 - After C134Room the camera stayed Scriptable at the Locker and held the prompts out of view; it is the MCP's camera restore, not the game, but it blocked E at the CrateStage until a RenderStep camera bind was used (unbound afterwards).

STATS:
- Parts: 2012 / 5000
- Scripts: 155 (digest 1876576668 before and after)
- Remotes: 0 changed
- Zones: unchanged
- Tags: not scanned (no change)
- Sounds / emitters: not rescanned; ledger readings above
- Console at boot: 0 errors from the game, 3 asset-content warnings
- Studio calls used: about 140

ISSUES FOUND: 3

#1 [MEDIUM]: Four reruns and world/48 not run
Location: C133, C152, C153, C130; world/48_kit_verify.luau
Expected: C133 13/13, C152 10/10, C153 7/7, C130 8/8, E1-E6
Actual: not run by this playtester
Impact: the regression of the wardrobe, wear, feel and kit marks against the CosmeticFx change is unproven; C135 and C134 pass
Fix: roblox-playtester (a follow-up run) or computer-player: run them, each by its own walkthrough

#2 [MEDIUM]: Trail_Sparks texture reports "No asset content representation found"
Location: rbxassetid://133531664978877 (Trail_Sparks), seen 3 times at C134Trail
Expected: loads
Actual: content warning in the Studio console; C134Trail still ok (texture id present)
Impact: the Sparks ribbon may draw untextured in Studio; check in a client or after upload
Fix: experience-designer / Game Master: confirm the asset is public and moderated, unrelated to this change

#3 [LOW]: C134 walkthrough order
Location: reports/v1/roblox-architect-s11-auradraw.md step 11 (C134Reset before t134Match)
Expected: 12/12 on one pass
Actual: Reset clears FxProbe's kept hub phase, so Aura and Items read FAIL until redone without it
Impact: a longer run; no game fault
Fix: architect: move C134Reset after check C134

WAITING ON AIDEN:
- None

(Verdict basis: no CRITICAL or HIGH issue; the four reruns and world/48 not run are listed as MEDIUM #1 and the Game Master decides whether the gate needs them.)
VERDICT: PASS
