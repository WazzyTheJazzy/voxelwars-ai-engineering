<!-- Filed by the Game Master, 2026-11-10, from workflow wf_3a33e69b-e92 (final play pass, build 02a32e1d, Studio not drawing). The agent could not write report files; the text below is its final message, verbatim. -->

=== TEST REPORT ===
Cycle: VoxelWars Release 1 "Controls" final play pass at mirror commit 02a32e1d
Studio: bdf0a278-d263-42d3-86b0-806352972559 (place "VoxelWars", placeId 102398406188704), unchanged at the end
Report path: none (returned as text)
Architecture: T-Interactive/games/voxelwars/architecture.md + Release 1 plan
Task: final frame-free play pass of Release 1 on the final build
Walkthrough: every frame-free step A1-A6 reads its expected value; B7-B10 only if the display draws frames

Level completed: yes (A1-A6 all pass. B7-B10 are PENDING FRAMES: RenderStepped read 0 per second at the start of play, mid-session and at the end, viewport 1x1, so no screen_capture and no real input)

GOAL VERIFICATION (values read):
- Pre-session: gamecheck printed "GAME:RobloxPlayerBeta". It is the windowless idle leftover (pid 42168, MainWindowHandle 0, no title), not a game in front, so I went ahead. DevPlayLock was nil. I set the tag "computer-player-r1final", then cleared it.
- A1 boot: ProfileLoaded true. Mode attribute absent, i.e. nil. Console "[BotHarness] ready", "[MetaHarness] ready", "[VoxelWars] Server ready with 6 modes". The console was clean at the start of each of the two sessions and at the end of the second.
- A2: CutsceneProbe "C60" evidence passed to the harness check gives PASS: "combos=315 worstMove=0.0000 worstLean=0.03 oldFails=270 oldMove=1.147 oldLean=39.3 live=0.005 liveOld=0.350 failed=[]". That is 315 of 315, and the old-compose control fails 270. C56 PASS: "clips=40 data=1a6839b341ed hits=4 smallestGap=0.482 failed=[]". The client evidence for C56 was count 40, version 1a6839b341ed, noData/noRow/still/notPlaying/badRow all empty. For C60 I trimmed the old-path "named" list to one entry before handing it to the harness; every number is verbatim.
- A3 crouch in a harness Bed Wars match (TouchActions.Run "Crouch" true/false):
  - Standing: rootPitch 0.0, neck -0.8, WalkSpeed 16.00, character attribute Stance "Walk", Stance.current "Walk", base "Idle".
  - Crouched after 1.5 s: rootPitch -23.5, neck +23.8, WalkSpeed 7.20, attribute "Crouch", base "Crouch_Idle", lean [0,0], cameraGoal -0.6.
  - After standing again: rootPitch -0.0, neck 0.1, WalkSpeed 16.00, attribute "Walk".
- A4 bridging, frame-free analogue. I used Run "Step" and the real Block_Action, with a 78-degree camera at 0.9 above the root and Use pressed through the touch button after the camera was set. The edge guard is emulated (floor probes with 0.4 offsets, as Stance._Filter does; the real guard binds to RenderStep and cannot run). Crouch-walk backward on a 3-stud row, island edge at x=21, root start 16.5. Server counts come from the harness action log:
  - Live (row z 1411.5, 6 s): 14 assisted sends and 14 "Place ok" in one unbroken line, keys 6..19 at y33, each 3 studs apart every 0.42 s. Falls 0. Guard-blocked frames 0, stall streaks 0. Root went 16.5 to 59.8, constant Y 105.25. Raycast of the row shows tops at 102 over x=22.5..61.5, so no stray block at his shins. Ghost shown on 40 frames; heldBackFrames 279 (own-top hold-back between blocks, by design).
  - Control Run "OldBodyIn" true (row z 1405.5, 6 s): 13 sends, 13 ok, 13 stall streaks (14 guard-blocked frames, longest 2 frames), reached x=58.0, 0 falls, 1 "occupied".
  - Control Run "SetBridge" false (row z 1414.5, 4 s): 0 placed over the void. He stood at the edge for 201 blocked frames (root x 21.30), 0 falls. The server log shows repeated "6,34,471 occupied". One stray Wool landed on top of his own support block at (6,34,471), the pre-assist behaviour.
  - Refusals on the block just left (R1-17), live run: 3 "Place <support> occupied" (keys 10,33,470, 11,33,470 and 15,33,470, each right after that block's ok) plus 1 at the very start (5,33,470, the block he began on). All were refused by the server, 0 stray blocks. Old control: 1. Real-input B7 is still pending for this count (see issue #2).
  - The first live attempt only fired at the root x 20.63..20.68 transit (the band opens at 20.63, the body clears the cell only below 20.56 standing, and the target cell y33 is below the body). Once the camera is set before the press, it fires and bridges as above.
- A5 touch. UIKit SetTouch true and PhoneLayout SetPhone true:
  - Buttons built and shown. Against the MatchHud box 1651x1153 at y -58: Action size 72, right gap 104..176, bottom gap to the screen 104..176 (162..234 to the hud box). Use size 64, right gap 28..92, bottom gap to the screen 172..236. Both match the spec.
  - Phone rows: InfoPanel AP (0,0) at (0,8,0,4); KillFeed AP (1,0) at (1,-8,0,4).
  - CutsceneHidden true: shown false, visible false, Press Action returned pressed:false. Cleared: shown true again.
  - Held bow draw (item "Gun" given by the harness; Action held 0.9 s of stepped frames, MinDrawSeconds 0.15), then CutsceneHidden true: the server log "Combat_BowDraw true", then "Combat_BowDraw false", and no Combat_Shoot. Afterwards drawing false, primary false, Action.down false, BowDrawing nil.
  - Normal Action release after a 0.9 s draw: "Combat_BowDraw true" then "Combat_Shoot (-0.70, -0.17, 0.69)", so the shot fires.
  - Restore: SetTouch false, SetPhone false then nil. InfoPanel AP (1,0) at (1,-8,0,4) and KillFeed AP (0.5,0) at (0.5,0,0,4) are the desktop rows. TouchActions shown false, forced false, CutsceneHidden nil.
- A6 live path. Harness "stop" put him in the hub with Mode nil. Queue_Request Join "BedWars" gave Mode "BedWars" after 10.6 s with activeBots 3. Void: the root was moved 80 studs down; Died true, a new character, back at (1.5, 105.25, 1411.5) with hp 110 in 9 s or less, Mode still "BedWars". Queue_Request LeaveMatch gave Mode nil after 0.1 s, back in the hub at (0, 210.7, 74). Harness reset: {"ok":true,"activeBots":0}.

MOVEMENT AUDIT:
- character_navigation: not used (frame-free pass; the display is asleep, so I used harness, Run hooks and Humanoid:Move)
- user_keyboard_input: not used (input does not reach the game while the display sleeps)
- Mode used: harness and Run hooks, Humanoid:Move, and server PivotTo for position setup only
- Rounds spent on movement diagnosis: 0
- AgentControl fallbacks: None (AgentHelpers not installed). I used server PivotTo for staging positions and void tests, the same as the last pass.

ROUTE TAKEN:
- Planned: A1-A6, then B7-B10.
- Actual: A1-A3 done in session 1. A4, A5 and A6 done in session 2 (see ISSUE #1 for why I restarted play). B7-B10 not run: RenderStepped 0.

ROUND BUDGET: about 35 of 40 rounds, about 40 of 60 min, not time-boxed. Roughly 12 rounds went to setup problems: a corrupted session (issue #1), the camera-before-press ordering, and the crouch WalkSpeed wait. No bug in the game caused any of those.

DEATHS: 5 in total
- Deaths 1-3 (session 1, row-edge fall): my emulation walked off the island while the crouch WalkSpeed was still 16 (the Stance remote was not being handled, see issue #1). UNKNOWN cause in the game, expected from the staging error. Each one respawned correctly.
- Death 4 (session 2): I pivoted him to a row (z 1399.5) that has no island under it. Void fall, respawned. Setup error, expected.
- Death 5: the induced void test in A6, respawned in the same match with hp 110. Expected.

WHAT WORKED: crouch stance, speed, attribute and pose, C60, C56, bridge assist with the rest-pose body check (no stalls), the edge guard emulation, the old-body control and the no-bridge control, touch button placement and the phone rows with restore, hide and the TouchCancel on a held draw (no shot), the normal-release shot, the queue with bots, the void respawn, the hub return and the harness reset. The console was clean in session 2.

BUGS FOUND: none in the game. See the two LOW issues (one tooling, one to confirm with real input).

Issues Found:
#1 [LOW]: Test tooling gotcha, not a game bug. A server-side require() in execute_luau breaks the live session.
Location: execute_luau Server chunk, require(ServerScriptService.Server.Services.InventoryService)
Expected: the live service. Actual: a second copy whose Net module recreates the RemoteEvents. Afterwards the console showed "Remote event invocation queue exhausted for Move_Stance / Hud_Scoreboard / Lobby_Snapshot", the server stopped answering Move_Stance (Stance stayed Walk, WalkSpeed stayed 16), and the harness "give" and Inventory edits made through my copy never reached the real inventory. I stopped play and started a clean session; everything after that comes from session 2.
Impact: wrong readings and a dead session for any future test that requires server modules directly.
Fix: Game Master / architect notes: tell test prompts to use HarnessCall "give" (MetaHarness) and the Run hooks only, and never require game modules in a Server chunk. The notes already say so for client controllers; add the Server case.

#2 [LOW]: Real-input bridging is still unproven for the "occupied" refusals on the block just left (R1-17)
Location: StarterPlayer.StarterPlayerScripts.Controllers.Interact, bridgeAim ownTop and update()'s crouched elseif
Expected: no place request for the block he has just left. Actual: in this emulated 78-degree camera 3 of 14 blocks produced one refused "Place <support> occupied" right after the assisted ok (plus 1 at the start). All were refused by the server and no stray block exists. Old control: 1. The scripter's earlier real-input run saw 0 of 19.
Impact: none visible (refused requests); only a cost on the server rate limiter.
Fix: Game Master — confirm in B7 with real input and a drawn display; luau-scripter only if it still shows.

#3 [LOW]: Frame-free note on the bridge assist's window (not a defect at real frame rates)
Location: Interact.bridgeAim with the rest-pose bodyIn, Config.Input.Bridge EdgeBand 1.25 and OccupancyScale 0.96
Observation: at eye 0.9 above the root and 78 degrees down, the band opens at root x about 20.63 and the cell above him stops being his body's only at about 20.56 for the target cell y33, which is below his body, so it does not block. This held in the emulated run (bridging fired on every block). I did not see it fail.
Fix: none needed.

Console: clean in session 2 (3 boot lines only). Session 1 showed the queue-exhausted errors from issue #1, and one "execute_luau changed camera type" notice (tooling).
Screenshots: 0 taken, 0 timed out (not attempted, RenderStepped 0)

PENDING FRAMES (run when Studio draws, RenderStepped greater than 0):
- B7 C161 with real input: harness Bed Wars match, first person, a real Shift held (user_keyboard_input), at the edge with his back to the void, look down about 78 degrees, hold S and the right mouse button. Count Place ok over the void (expect 8 or more in a line), falls (expect 0), stalls per block, and "occupied" refusals on the block just left. Control: TouchActions.Run "OldBodyIn" true, same walk, count the stalls. Then Run "SetBridge" false: the same walk places 0 over the void. Give the wool first with HarnessCall "give" {item="Wool", count=64} and use the rows z 1411.5, 1405.5, 1414.5 (clean island rows). Do not stage on z 1399.5 (void).
- B8 C162: a real Shift gives Humanoid.CameraOffset.Y -0.6 within 0.01 about 0.3 s after crouching, and 0 after release. The goal value, cameraGoal -0.6, was read crouched and 0 standing; the tween itself needs frames.
- B9 Stills: crouch-play-01..N.jpg (Crouch_Idle side and three-quarter, mid Crouch_Walk, and one first-person shot of the camera drop), compared against art/anim/strip-crouch-before-after.png, plus the phone touch arc art/look-phone/touch-arc-01.jpg with SetTouch and SetPhone true.
- B10 Back to a wall (R1-10): crouch with his back against a block wall, root travel forward (expect at most 0.76 studs), no fall from a 1-block ledge with a wall behind it, and crouch-walk backward into a wall to read where the root stops.

Image files saved: none.

PLAY SESSION STOPPED: yes. get_studio_state shows Edit only (checked after each of the two stops).

Cleanup confirmations:
- DevPlayLock cleared: workspace attribute read back nil in Edit; no workspace attributes remain.
- Harness reset returned {"ok":true,"activeBots":0}. Both temporary server remote listeners were disconnected and _G.__cp cleared. CutsceneHidden was cleared. SetTouch false, SetPhone false then nil, SetBridge true, OldBodyIn false, Crouch false were all restored before the stop. All of that lived in play and is gone with the session.
- No temporary instances, scripts or attributes remain in Edit (ServerStorage.VoxelTest has its 9 harness modules and no AgentHelpers).
- Script hashes: all 129 scripts in Studio (path, bytes, djb2) equal .mirror-manifest.json at 02a32e1d: matched 129 of 129, 0 mismatches, 0 extras. Interact 41495/4195746017, TouchActions 14938/3337673937, MetaHarness 133153/4195104300, MetaConfig 97463/3453229585. Nothing was edited, saved or published. No purchases.
WAITING ON AIDEN: None
AgentHelpers still installed: no (never installed)
