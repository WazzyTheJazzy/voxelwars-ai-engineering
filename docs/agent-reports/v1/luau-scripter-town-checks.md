=== SCRIPTER REPORT ===
Cycle: voxelwars polish round, slice 5 phase three (hub v3: the town), step 2 code, phase 2 of 2 (play checks)
Studio: d70fd7fd-0520-4449-a02c-06da21e004b7 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-town-checks.md
Architecture: T-Interactive/games/voxelwars/architecture-town.md (plus world-builder-town-greybox.md's corrections)
Mode: B targeted fixes (the play checks, and the fixes they needed)
Task: run every frame-free town check, measure the HubWalks rebuild (MaxWalk if over 30 ms), and run the Layout-off and Polish-off boots.

READ THIS FIRST
- Five play sessions, each under DevPlayLock "town-checks-scripter": two with the town (the first was cut short to apply fixes), one with Layout.Enabled false, one with Polish off. The end state: Layout.Enabled = true, Theme as saved (42331 bytes, djb2 4249479984), Studio in Edit, no DevPlayLock, no WorldBaseline / C114Edit / ScripterOut attribute, no TestEvidence, no temporary instance, the saved map unchanged (2011 parts, no TownLayout). Nothing was saved or published.
- The play view never rendered: RenderStepped 0 a second, viewport 1 x 1, client Heartbeat about 8 a second. Every check that needs frames is PENDING FRAMES below; nothing was waited on.
- HubWalks took 89.9 to 91.9 ms per rebuild in the town (1,830 pairs, 307 solids). With the new World.HubWalks.MaxWalk = 90 (town only) it takes 14.4 to 14.7 ms. All 91 intended walks are still open, and the slice 5 hub is exactly as before (66 pairs, 30 open).
- One FAIL: C121's live run. 2 bots made 48 walks with 0 stuck, but only 1 of the 2 walked into a room and out within 240 s. The bots pick walks at random, so the criterion is chance-dependent. This is ISSUE #1, a decision for the Game Master or architect; I did not change the criterion to make it pass.

CHECKS
Town (Polish on, Layout on):
- C115 town: PASS. 157 saved items, 157 live; 16 of 16 Layout zones dressed; HubWaypoints as expected; 0 uncovered; controls clean. The baseline carried expected, source (MapTown, 677 parts) and statues (one of each, in MapTown).
- C34 town: PASS. 961 map parts (budget 3500), spawn (0, 207.6, 76) facing the portal (dot 1.00), HubWaypoint 61, the other tags as today.
- C43 town: PASS. 6 shadowed lights (one chandelier per building), no other light shadowed.
- C80: static half PASS. The gate clashes with nothing (YardGround excused); it blocks 0 sight lines; the control at the old spot (72, 201.5, -110) blocks 32 and then 0 again once moved back. Walk half (a real walk through the old entrance and E): PENDING FRAMES.
- C116 town: PASS. C116Server: the server's Lighting is unchanged. C116Client ("Light", "SunnyDay"): 0 fails, so every property HubLighting owns equals SunnyDay. Client ClockTime 13.5.
- C117: C117Sources PASS (Sources and FogPick marks, 0 fails: MapTown has 1 fire, tagged, with its one AmbFire; 0 fog, 0 fireflies, 0 banners; the town's day chooses no fog from any point). C117Client (what the camera switches on): PENDING FRAMES.
- C118: C118Server PASS (wPartCount clean; 961 parts, aim 3500; MapTown empty after dressing). C118Client (frame time): PENDING FRAMES.
- C119 town: PASS. C119Server clean; C119Edit clean (17 of 17 saved zones tried in Edit).
- C120: server half PASS (wStatueServer 0 fails; 1 real ModeStatue of each of the six modes). Label reach read on the client: 6 labels, MaxDistance 55. The client marks (labels against the snapshot, the presses): PENDING FRAMES.
- C121 town: C121Server PASS, live run FAIL. C121Server, 0 fails: 1,830 pairs, 180 open, 1,650 shut (1,320 beyond MaxWalk, untested); all 91 intended walks open; 0 isolated; all 61 waypoints in one group; 3 grazing (listed, not failed); chains from 1,080 stops offered 8,513, with 87 the pair test alone would have let clip, and 0 stops offered none. The forced control was chosen 20 times and 0 once shut again; the planted solid shut its walk, which opened again once the solid was removed. Live run (C121Bots), placed at Waypoint_16 and Waypoint_24: 48 walks, 2,117 studs, 0 stuck, 0 resync, 0 nowhere; only 1 of 2 bots made a room trip in 240 s, so it FAILS ("1 of 2 bots walked into a room and out"). See ISSUE #1.
- C122 (the town walk, TownVisits) and C122Client: PENDING FRAMES. It needs real walks and E presses at every station.
- C82 town zoom spot (-2, 204.75, 30): PENDING FRAMES.
- InteriorFade in practice (Upper fade, ceiling and wall fades, zoom 12 inside): PENDING FRAMES. InteriorFade loads and its rooms bind only on a rendering client.
- Spawn: PASS. SpawnLocation (0, 207.6, 76); the player root lands at (-2, 210.75, 75), on the terrace.
- Keepers: PASS. Npc_Maple (86, -55), Npc_Juniper (-86, 79) and Npc_Bram (86, 12) stand on their moved NpcSpots (flat distance 0). The eight mannequins stand on the moved bays at x -96, z -9 to 33.
- Gate: PASS. TrainingGate pivot (115, 211.5, -123), GatePromptAnchor (115, 204.5, -123).
- Statues' label reach: PASS. 55 in the town; 70 with Layout off.
- TrainingProbe stand points: geometry PASS. All seven are 6.0 studs from their anchor, toward ProbePlaza, with a floor under each: the Shop, Vault, Forge and Library stand on Building.Floor at 201.5, the Locker and Classes on the Rug and Carpet at 201.6. The Portal's (0, -60) stands on Dais_StepB at 202.5, the step junction the world-builder named; it has a floor, and the prompt is in range, so I left it. TrainingProbe's own run (prompts shown, panels): PENDING FRAMES.
- WorldProbe frame-free marks: PASS (Light, Sources, FogPick; 0 fails each).
- Console, town: 0 warnings, 0 errors, no "[HubDress]" line.

Layout.Enabled = false (the slice 5 hub):
- Boot: TownLayout unset, spawn (0, 201.6, 56), 12 waypoints, 1,395 map parts, the gate at today's place (pivot (75, 211.5, -55)), MapTown untouched (16 zones).
- C115 slice 5: PASS. 108 of 108 items; 15 of 15 Dress zones dressed; ArenaPortal and HubWaypoints as saved; controls clean.
- C119 slice 5: PASS (17 of 17 zones in Edit).
- C120 slice 5, server half: PASS (wStatueServer 0 fails). The labels read MaxDistance 70.
- C121 slice 5: PASS. 66 walks, 30 open, 36 blocked (Plaza 32, ArenaPortal 4), none shut by MaxWalk; all 12 waypoints in one group; both controls as expected; chains clean; live run of 2 bots for 120 s: 27 walks, 0 stuck.
- C34 slice 5: PASS (1,395 parts, dot 1.00).
- Slice 5 lighting and effects: AutumnDusk, ClockTime 17. FogPick from four plaza points chooses the nearest 8 of the 10 fog anchors, so the town-only fog gate leaves the slice 5 fog as before. Sources found 11 fires, 10 fog, 4 fireflies and 14 banners, with 0 fails.

Polish off (Theme POLISH_ENABLED = false -- TEMP, restored):
- C114: PASS. Theme.Polish false; Config.Meta.Hub.World nil; no TownLayout; 0 "[HubDress]" lines; no TrainingGate; 12 waypoints; spawn (0, 201.6, 56). All 17 Workspace.Map zones match their Edit fingerprints (MapPrint.Zones, runtime excused). MapPrint.Sources shows MapV2 (15 zones, 1,045 parts) and MapTown (16 zones, 677 parts) untouched: 31 of 31 zones equal to Edit.

HUBWALKS
- Before (all pairs tested): 1,830 pairs, 307 solids under the town map, 275 open. One rebuild took 89.9 ms after a planted part and 91.9 ms after its removal (Server, timed around HubWalks.Pairs()).
- After (World.HubWalks.MaxWalk = 90, town only): 510 pairs tested, 1,320 shut untested, 180 open. One rebuild takes 14.4 ms, 14.7 ms after a plant, 14.5 ms after removal. All 91 intended walks stay open (the longest is 80 studs). The 95 open walks dropped were all longer than 90 studs; the architecture names none of them.
- Slice 5 is unchanged: the cap applies only while Workspace.Map.TownLayout is true (66 pairs, 30 open, as before).

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.MetaConfig (ModuleScript, 2235 -> 2238 lines; 73940 -> 74177 bytes; djb2 1205193943 -> 1000963414) — World.HubWalks.MaxWalk = 90, commented as town only. Layout.Enabled stays true (the Game Master's edit) [surgical]
- ServerScriptService.Server.Bots.HubWalks (ModuleScript, 313 -> 327; 10632 -> 11259; 251985683 -> 2484756200) — while Workspace.Map's Layout attribute is true, a pair further apart than WALK.MaxWalk is filed { Open = false, Blockers = {} } with no test; otherwise exactly as before [surgical]
- ServerStorage.VoxelTest.WorldHarness (ModuleScript, 1754 -> 1769; 59509 -> 60023; 558861117 -> 3464094001) — wHubWalks: a shut pair with no blocker is counted under "(beyond MaxWalk)" without the oracle, and is not grazing. A task.wait() per waypoint in the choices pass and per walk in the chains pass: the town's first run hit Studio's script timeout ("exhausted allowed execution time"), and the pass now finishes in 79 s [surgical]
All three are byte-identical in Studio to a local tree that passed the full Foreman mirror-gate (121 scripts; remote-audit, exploit-lint, content-lint, schema-guard, Selene and StyLua all 0 findings). The other 14 scripts from phase 1 are unchanged.

REMOTES:
- None added or changed. Test-only: a session-only ReplicatedStorage.TestEvidence RemoteEvent, made inside play by my Server chunk (client->server, payload (id: string, json: string), fired by: SERVER-ONLY test bridge, handed to HarnessCall clientEvidence). It is gone with the session; Edit read-back: absent.

INTERFACE CONTRACT:
- Config keys: Meta.Hub.World.HubWalks.MaxWalk = 90 (studs; read by Bots.HubWalks only while Workspace.Map.TownLayout is true)
- Attributes: unchanged from phase 1 (Workspace.Map.TownLayout written by HubDress only)
- Authority: unchanged

INSTANCES CREATED:
- None that persist (ServerStorage._ScripterVerify for clone-requires, made and destroyed per chunk; the play-only TestEvidence; the baseline attributes, removed)

ASSETS USED:
- None

SCHEMA MODULE: N/A (no player-data change; StatsService SCHEMA_VERSION 3 untouched)

FIXES APPLIED:
- #1 [HIGH] ServerScriptService.Server.Bots.HubWalks + MetaConfig — a rebuild cost 90 ms in the town, a server-wide stall on boot and on every leaderboard statue swap; now 14.5 ms (MaxWalk, town only) — VERIFIED: re-timed in play: 14.4, 14.7 and 14.5 ms; 91 of 91 intended walks open; slice 5 66/30 as before; bytes and djb2 as above
- #2 [MEDIUM] ServerStorage.VoxelTest.WorldHarness wHubWalks — it timed out in the town (script timeout) and would have errored on a pair shut with no blocker (it read pair.Blockers[1]) — VERIFIED: the pass finished in 78.7 s with 0 fails; byZone shows "(beyond MaxWalk)" 1320

VERIFICATION:
- [x] Every script written this phase read back: MetaConfig, HubWalks and WorldHarness are byte-identical to the gate-checked tree; --!strict on line 1; the last line is each module's return
- [x] Remote cross-reference unchanged; remote-audit 0 findings (R1)
- [x] Purchase handlers untouched (R2); ProcessReceipt untouched
- [x] No handler changed (E5, R3 clean)
- [x] No DataStore code touched (E4 clean); SCHEMA_VERSION 3
- [x] No magic numbers outside Config: MaxWalk is a MetaConfig row, and TOO_FAR is a named harness constant; no loadstring (E3), no permission flag (E2)
- [x] Instances proved: the Edit read-back after the last session shows no lock, no test attribute, no temp folder, no TestEvidence; Theme is 42331 bytes, djb2 4249479984 with no TEMP text; MetaConfig is 74177 bytes, djb2 1000963414 (Layout.Enabled true); the map has 2011 parts and no TownLayout
- [x] Console: 0 warnings and 0 errors in the town session's log, no "[HubDress]" line in any session

ISSUES:
#1 [MEDIUM]: C121's live run depends on chance, and failed 1 of 2 in 240 s
Location: ServerStorage.VoxelTest.WorldHarness wHubBots (town), the architecture's C121 live-run criterion
Expected: each of 2 bots, started at door waypoints 16 and 24, walks into a building and out within 240 s   Actual: 1 of 2 did; 48 walks, 2,117 studs, 0 stuck. Brains.Hub picks walks at random, and a door waypoint offers the inside walk 1 time in 4, so a bot can wander for 240 s without going in
Impact: none on players (bots stroll, never stick); the check fails by chance, so C121 cannot gate on it as written
Fix: Game Master / architect to choose, then luau-scripter (one constant or one rule): (a) start the bots at the inside waypoints 17 and 25 and count one walk out of a room plus one walk back into any room; (b) lengthen the cap; or (c) count any door crossing, in or out. Every door walk is already proven open by C121Server (14-15, 16-17, 18-19, 22-23, 24-25, 26-27)
#2 [LOW]: The Portal's probe stand (0, -60) is on the dais step junction
Location: TrainingProbe standAtPrompt (ArenaPortal.PromptAnchor toward ProbePlaza)
Expected: open paving   Actual: Dais_StepB, top 202.5, 6.0 studs from the anchor
Impact: none expected (a floor is under it and the prompt's 10-stud range covers it); only TrainingProbe's play run would show otherwise
Fix: luau-scripter, only if TrainingProbe's portal step fails when frames return — stand the portal at z -57

PENDING FRAMES (rerun when the play view renders: RenderStepped above 0):
- C80's walk half, C82, C117Client, C118Client, C120's client marks, C122 and C122Client (the full walkthrough; TownVisits = 10), InteriorFade in practice, TrainingProbe's own run.

WAITING ON AIDEN:
- None

TOTAL: 3 scripts modified this phase (2238 + 327 + 1769 = 4334 lines); the town code is 17 scripts
READY FOR REVIEW
