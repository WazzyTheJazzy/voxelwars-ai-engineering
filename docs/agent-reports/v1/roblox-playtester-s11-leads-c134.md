=== PLAYTEST REPORT ===

Cycle: VoxelWars Release 2 (Wardrobe), Slice 11 fix round R2-S11-QUALITYTHIN (driven leads, option (b)), focused play check, 2026-11-20
Studio: 0623995e-595d-4355-86ee-7c6ae74ca8c4 (place "VoxelWars", placeId 102398406188704), same id all run
Report path: T-Interactive/games/voxelwars/reports/v1/roblox-playtester-s11-leads-c134.md
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-s11-auradraw.md (G8/G9)
Foreman gate: PASS (commit d747aa74, 155 scripts, digest 3902545831, 0 findings)
Change scope: CODE (verification only; nothing edited, saved or published)

Pre-checks: Edit; DevPlayLock nil; 155 / 3902545831 (my own djb2 digest reproduced it); KitArt.Fx 34; no CosFx_*, FxProbeRigs, WardrobeClone, AgentHelpers, LeadProof*; no game window (RobloxPlayerBeta 10468 and launchers have MainWindowHandle 0; only Studio has a window). Lock "s11-leads-c134 1795198141" claimed before play, cleared after stop, read back nil. One play session. RenderStepped 45.0/s (AutoFRMLevel-throttled; > 0).

Test 1-7: not run (focused check), except as covered by the checks below.
Test 8. Server Boots Clean: PASS
   Server and Client datamodels; ProfileLoaded true at t=0; "[VoxelWars] Server ready with 6 modes"; no "[CosmeticFx]" (no "a frame failed"), "[CosFxService]", "[KitArt]" or "strict" line anywhere in the console. Game errors 0. Other lines: my own two chunk errors (AssistantCommand "invalid argument #2 to insert" and "attempt to concatenate Instance"), "[KitAssets] no Wearables template Head_Beanie" x1 (C133 hidden-template control), "[ChestCutscene] no 3D model for KillFx_Thunder, WinFx_Beam, Aura_Ember, Trail_Storm, KillFx_Poof, showing its icon" (C135 reveal, informational), the Assistant plugin-version notice and "execute_luau changed camera type" notes. Console was read once at the end and was not truncated as far as I could tell. Trail_Sparks content warning from the last run did not appear.

C134 12/12 (check C134, Server, read in the same call as the evidence)
 "FxMarks 12 of 12; controls=12/12 failed as expected; Rows=pass | Caps=pass | Trail=pass | KillRange=pass | KillRate=pass | KillWho=pass | KillClient=pass | Aura=pass | WinFx=pass | Items=pass | Room=pass | SwitchOff=pass", pass true; VoxelTest.FxMarks read back 12 (within seconds of the relay of the last evidence).
 Controls line: controls=12/12 failed as expected, so every mark's control failed first, mark 8 (Aura) included. Mark 8's four controls in C134Aura: points {want 1, onAttachment 1, parts 0, failed true}, feet {aura 0.15, win 0.15, above 3.4, failed true}, inMatch {failed true, kept 2}, and the new leads control (RateLeads) {want 0.5, rate 0.5, pathOk false, failed true}; control.failed true overall.
 C134Aura real.lead (hub, first, 6.021 s): ok true, emits 3 (wantEmits 3), first card out 1 (within 3 +- 1 over 6 s: yes), rate 0, enabled true, drivenRate 0.5 (want 0.5), slack 1. RateLeads control: Rate 0.5, no DrivenRate (pathOk false). Same reading on the later phases (the probe keeps it): ok true, emits 3, first 1.
 C134Aura other: real.volumes ok 5 of 5 (Aura_Void/Frost/Fireflies/Ember/Leaves each parts 1, want 1, gap 0, no faults), real.follow {ok true, step 6, beats 2, gap 0, parts 1}, real.feet {ok, aura 0, win 0, slack 0.05, floor 201.5}, real.hub {tiers 5-25 Full, 40 and 55 Min (minEmitters 1 each), 61 Off, rates true, locked true}, match ok, back ok. Final C134Aura ok true.
 Mark 2 (Caps) Min entries and crowd leads: C134Caps ok true. Crowd 24: mins 37 (low-end 45), live 119.15 / cap 120 (low 59.66 / 60), leads {emits 239, driven 48, off false} (low-end emits 244, driven 48), volumes 24 = volumesWant 24, minFails 0, largeCards 57.6. Crowd 16: live 119.27, leads driven 32; crowd 12: 118.27, driven 24; crowd 8: 117.79, driven 16. flash used 3 of 3, mixed live 119.93 (cap 120), previews most 89.07. Controls: sum 200.38 over 120, client live 199.71 over 120, flash 31 used (all failed as expected). Per-Min-entry "lead at Rate 0 with DrivenRate = MinRate" is read by the probe's Min tier check (minFails 0); I did not read an individual Min rig's attribute apart from the crowd-hold read below (23 of the rig ring leads carried a DrivenRate, 26 ring emitters at Rate 0 in the 24 crowd).
 Mark 10 (Items) real: C134Items ok true, hub and match both ok, fails [], tiers: you and the 5-stud rig Full, 20-50 Quiet, 70 Off; orbitMoves 5 = wantMoves 5; control (ItemFullEveryone) failed, tier Full. The probe checks each lead at Rate 0 with its RateFull/RateQuiet as DrivenRate and every other emitter on its Rate (pathOk); the per-emitter values are inside the probe and were not printed; I read my own worn item directly: Head_PrismHalo Corona Rate 0, DrivenRate 0.45, Enabled; Fx_Caustic 1.2, Fx_Shard 3, Fx_Spark 2 (Rate, no DrivenRate).
 Mark 11 (Room) real.itemLead: {ok true, emits 2, leads 1, rate 0, driven true, drivenRate 0.45 (want 0.45), enabled true, first true}. C134Room ok true; control {keptKill 1, keptRoom 4, keptVolumes 1, failed true}; volumes got = want for all 10 rows (Frost 1, Ember 1, Void 1, Leaves 1, Fireflies 1, Confetti 3, Gold 1, Beam 2, Fireworks 0, Starfall 2); kills 6 rows faults 0 sets 1 replayed; trail textured/stream/lap true; live most 62.2 of cap 120 (90 samples, townOn 0); closed {onTerrain 0, closedIn 0.483, resumed true, room 0, cloneGone true, volumes {room 0, shots 0}, underCamera 0}.
 real.volumes / real.follow as before: yes (above, unchanged from 2026-11-19).
 C134RoomFlash (relayed as clientEvidence): ok true, control {failed true, used 6}, capeLast ok (used 3, back ok limit 1.7), trailLast ok.
 C134Off: ok true; control {volumes 2, entries 4, failed true}; real.volumes counts {folder 0, room 0, town 0, shots 0}; newInstances 0; flat true; noTemplate true; leftAfterOff 1 (the probe's own count of what was prefixed before the switch-off settled; "cleared" true).
 C134Trail ok (control gap 1.6 failed). C134Win ok (received 1, played 1, onYou true, WinFx_Starfall). C134Kill ok (4 controls failed; played 2, lowEmitted 10, positions worst 0; live within 106, most 89.02).
 C134Frames (reading only; RenderStepped 45/s): spread8 live 97.24 meanMs 22.26 p95 22.55; dense24 live 119.18 22.73 / 23.23, drawcalls 328; spread24 live 118.49 22.31 / 22.79, drawcalls 279; off live 0 22.24 / 22.59, drawcalls 239. C134CrowdHold: live 118.49 of 120, 24 rigs, flashes used 3 of 3; 24 volume parts, 0 with a Model ancestor; GraphicsTexture 95.6 MB (limit 150), GraphicsMeshParts 13.3.
 Debug().leads at the end: NOT READ. CosmeticFx is a game module and the rules forbid requiring it from execute_luau; the probes do not return the top-level leads { driven, emits, off }. The crowd `leads` values above (emits, driven, off per crowd) are the nearest reading. I read no leadEmits/leadRate from Debug() rows either.
 How long the C134Aura hub part took (Client invoke): 9.2 s both times (hub phase with the lead's 6.02 s window); the match and back phases are shorter. It fit the Client invoke without a timeout.
 t134Begin {ok, granted 34}; t134Match {ok, BedWars}; t134Kill {ok, sent 1, wantIndex 6}; t134Win {ok, sent 1, wantIndex 5}; t134End {ok, restored true, differences []}.

Walkthrough step 5 (hub, wearing Aura_Void): CosFx_Aura ring Fx_AuraRing: Rate 0, attribute DrivenRate 0.5, Enabled true, Speed.Min 0.01 (cause 1 holds). The matching CosFx_Stream Fx_Star (Trail_Void) Rate 6, no DrivenRate. In the match, the aura emitters were gone and its held volume part had no emitter, then 0 parts after about 2 s. Volume part CosFx_Volume_Star_2 in Workspace.CosFx_Volumes, no Model ancestor other than Workspace.

Reruns:
 C133 PASS 13/13: "WardrobeMarks 13 of 13; controls=13/13 failed as expected; Rows..Phone pass"; WardrobeMarks read back 13; t133Begin {ok, lockedHead Head_FlameHalo}; t133Exits {ok, q, match, respawned, backInHub, exits 3}; C133Close exits button/close/match/died all true; t133Server six pass; t133End {ok, restored true, clones 0, marks 13}. All client JSON hand-relayed.
 C135 PASS 12/12: "LootMarks 12 of 12; controls=12/12 failed as expected; Pools..LiveParity pass"; LootMarks 12; t135Begin pools Wood 43 Gem 53; C135Sheet (full 9.3 KB JSON, not trimmed), C135Reveal (5 cases, live worst 18.63/26.63/8.43/23.63/19.26 of 120, room 0 after each) and C135Index relayed; real Crates (E at CrateStage) and Index (KillFxTab, real ClaimButton) panels were opened by input. t135End {ok, restored true, differences []}. The reveal's aura lead (Aura_Ember) is not readable from the probe's evidence ("rigFx 8, previews 1"); I did not read its Rate/DrivenRate.
 After C135 and at the end (Client): Workspace.CosFx_Volumes 0 children, bad 0, 0 CosFx_ under the camera, 0 on Terrain, no FxProbeRigs, no WardrobeClone. Debug().volumes room/shots read by count only (0 and 0), not by Debug().

Volume Model-ancestor and count reads (Client; bad = a Model ancestor other than Workspace): room closed 1/0 (hub, wearing Aura_Void) | CrowdHold 24/0 | in match 1 then 0 after about 2 s | during win 2 (Star_2, Spark_3)/0 | back in hub 1/0 | after Off 0 | after C133 and C135 0/0.

Process notes (no game fault):
 - The Studio MCP resets CameraType after each execute_luau; a probe that closes the room inside a chunk leaves the camera Scriptable between chunks. That made C133Off and C133Open read FAIL on their first runs (cameraCustom false; control cameraStayedCustom false) and blocked E at the CrateStage. They passed when the camera was Custom at chunk start (set with a task.delay(3) after the chunk). No game change needed.
 - I called C133CloseArm once by mistake; it re-opened the room after each close until I ran C133Close to disarm. The evidence was cleared by re-running (t133Begin had already run; all C133 evidence was re-taken after it).
 - t134Kill returned {ok false, sent 0} until the player had a KillFx worn in the profile (Equipped.KillFx) and a fresh match with a live bot; I wore KillFx_Star and WinFx_Starfall with HarnessCall metaGrant {wear = ...} and re-ran t134Match; t134End restored the profile (differences []). This is the same step the walkthrough does by room clicks (step 4/5 KillFx chip); I skipped that click.

STATS:
- Parts: not rescanned (no world change; Edit digest unchanged)
- Scripts: 155 (digest 3902545831 before and after)
- Remotes: 0 changed
- Console at boot: 0 errors from the game, 0 warnings from the game
- Studio calls used: about 120

ISSUES FOUND: 2

#1 [LOW]: Debug().leads and per-Min-entry DrivenRate not read directly
Location: CosmeticFx.Debug() (client game module); FxProbe C134Caps/C134Items evidence
Expected: Debug().leads { driven, emits, off } and each lead's leadRate/leadEmits read at the end of the session
Actual: not readable by a playtester (no module require from execute_luau); the probes return only pass/fail plus the crowd leads counts, so mark 2's "Min lead at Rate 0, DrivenRate = MinRate" and mark 10's per-item rates are proved by the probe's ok and my direct Prism Halo / Aura_Void ring reads, not by printed values
Impact: none known; all probes ok with controls failing
Fix: architect or luau-scripter (optional): have C134Caps/C134Items put leads and per-lead rate/DrivenRate into real so the next run can print them

#2 [LOW]: t134Kill needs an equipped KillFx and a live match bot; the walkthrough does not say so after a failed Death
Location: FxHarness t134Kill (reports/v1/roblox-architect-s11-auradraw.md step 13)
Expected: t134Kill {ok true, sent 1} straight after t134Match
Actual: {ok false, sent 0} when Equipped.KillFx is empty (the room's KillFx step was skipped) and again on a bot that already died once; the harness gives no reason
Impact: a false C134 KillRange FAIL for a runner who skips the room's KillFx click; no game fault
Fix: architect (docs): add the KillFx wear (metaGrant wear or the KillFx_Star click) to step 13's precondition; luau-scripter (optional): return the CosFxService skipped reason in the harness answer

WAITING ON AIDEN:
- None

End state (proved in Edit after stop): Studio Edit, DevPlayLock nil, 155 scripts / 3902545831, no FxProbeRigs, no CosFx_* anywhere, no WardrobeClone, no AgentHelpers, no LeadProof*. Profile restored by t134End, t133End and t135End (differences []). Nothing saved or published.

VERDICT: PASS
