<!-- Filed by the Game Master, 2026-11-10, from workflow wf_d8d042ca-910 (on-screen checks B7-B10 after Aiden's display woke, build 02a32e1d). The agent could not write report files; the text below is its final message, verbatim.
Game Master's notes after checking:
- Studio re-checked read-only after this session: 129 scripts, aggregate djb2 455867364 over 8282 bytes (equal to the manifest at 02a32e1d), no test attributes, no workspace attributes, no strays, no AgentHelpers, 0 TextBox, Map 2011 parts.
- Stills reviewed by the Game Master: crouch-play-02 (three-quarter) and -04 (first person) match the approved strip and the 0.6 drop; -01 and -03 are back views. touch-arc-01 was taken in a PC-sized window with phone mode forced: Roblox's desktop leaderboard (top right) covers the phone kill feed there (buglist R1-19, phone check).
- Issue #2 (harness Bed Wars matches closing after 1-2 minutes with no console line): every server script is byte-identical to live v460, so whatever ends them is not new in Release 1; buglist R1-20 to investigate. -->

=== TEST REPORT ===
Cycle: VoxelWars Release 1 "Controls", on-screen pass (B7-B10) at mirror commit 02a32e1d
Studio: bdf0a278-d263-42d3-86b0-806352972559 (place "VoxelWars", placeId 102398406188704), unchanged at the end
Report path: none (returned as text)
Walkthrough: B7 C161 real input, B8 C162 camera drop, B9 stills, B10 back to a wall

Level completed: yes (B7, B8, B9 and B10 read their expected values. Two deviations are listed in the issues.)

GOAL VERIFICATION (numbers read):
- Pre-session: gamecheck printed GAME:RobloxPlayerBeta. It is the windowless leftover (pid 42168, MainWindowHandle 0), so I went ahead. DevPlayLock was nil. I set "computer-player-screen" and cleared it after the stop. RenderStepped read 30/s, viewport 1651x1153. The console was clean at the start and at the end (no game error). The only extras were the tool's "execute_luau changed camera type" notices, and two errors from my own chunks (a BodyHeightScale read that does not exist, and a read of an arena after its match ended).
- Camera aim: real mouse movement did not change the camera look (look vector unchanged before and after a 300 px move). So in B7 and B10 the camera yaw and pitch (78 degrees down, or +z level) came from a BindToRenderStep after the camera. Shift, S, W and the right mouse button were real input. Bridge results may differ with a real mouse-driven camera.
- B7 C161, real Shift, S and right mouse held about 6 s, 78 degrees down, back to the void (row z 1411.5, island edge x 21, start x 16.5):
  - Live: 14 distinct Wool blocks over the void in one unbroken line (cells 7..20 at y33, 3 studs apart). Root x went 16.5 to 60.4 at a constant Y 105.25. Falls 0 (minY 105.25). No stall of 0.3 s or more on the position trace.
  - The server received 27 Place requests: 14 at y33 (the bridge) and 13 at y34. The y34 ones target the cell directly above the block he had just left (6,34,470, 7,34,470 ... 18,34,470). None of those blocks exist (the over-void scan shows 14 parts, all y33, tops at 102), so they were refused. The reason text is not visible to me, so "occupied" is an inference from the cell. That is 13 refusals for 14 blocks, a real-input count for R1-17 (the scripter's earlier run saw 0 of 19, the emulated pass 3 of 14).
  - Control 1, TouchActions.Run "OldBodyIn" true (row z 1585.5, same walk): 13 blocks over the void, reached x 54.6, 0 falls, 24 stalled 0.1 s frames (about 2.4 s lost, one run of 0.5 s), 23 requests (12 at y33, 11 at y34).
  - Control 2, "SetBridge" false (row z 1594.5): 0 blocks over the void (the raycast along the row hit only his own head). He stood at the edge, root x max 21.36, 0 falls. All 35 requests targeted the same cell, (6,34,531) on top of the support, and every one was refused.
  - Restored: SetBridge true, OldBodyIn false.
- B8 C162, real Shift (sampled at every RenderStepped): the offset started to drop at t=1.164, reached -0.600 (within 0.01) at t=1.264, i.e. 0.10 s after the crouch began (CrouchCameraSeconds 0.15, so the tween is faster than 0.3 s). On release it started back at 3.197 and was 0.000 at 3.298. Minimum -0.600, final 0.000. PASS.
- B9 stills (hub, Crouch via Run "Crouch", GUI hidden by render step so the hud does not clutter; the first-person still keeps the hub hud). Match stills were not possible because the matches kept ending (see issue 2).
  - Compared with strip-crouch-before-after.png (after rows): the chest leans forward from the neck, the head stays level, the arms hang along the body, and the legs are short and together. Crouch_Idle side and three-quarter match. The mid Crouch_Walk still shows a short stride with the torso still leaning and the arms along the body, matching the "after" walk frames (a 7.2 stud/s crouch speed was read in the same chunk). Server rootPitch/neck were not re-read here (A3 did that earlier).
  - First person: camera Y 0.85 above the root crouched versus 1.45 standing, i.e. 0.6 lower. The crouched still shows the lower view and the forearm.
  - Phone arc: SetTouch true and SetPhone true in a Bed Wars match. The Hit and Use buttons sit on an arc at the lower right, InfoPanel top left, KillFeed top right. Restore: SetTouch false, SetPhone false then nil (shown false, phone false).
- B10 R1-10 (beds as the wall: south face z 1404, Bed Part 3x3x3, CanCollide true):
  - Back against the wall, crouching with real Shift: root z went 1404.50 to 1405.20, forward travel 0.70 studs. That is at most 0.76, as expected.
  - Crouch-walk backward into the wall (real S): the root stopped at z 1405.15..1405.22, i.e. 1.15 to 1.22 studs from the face, against 0.5 standing contact. So he stops about 0.65 to 0.72 studs short of the wall (R1-10 as written: the Torso reaches past the root's back face).
  - 1-block ledge (bed top, y 105): real Shift, then W held 3.5 s toward the south edge at z 1404. The root stopped at z 1404.22, Y 108.25 constant, minY 108.23, no fall. No wall exists behind that ledge, so "ledge with a wall behind" is only partly tested: the combination was not built (HarnessCall "shell" refused my team ref).

MOVEMENT AUDIT:
- character_navigation: not used (positions staged with a server PivotTo)
- user_keyboard_input: WORKS (LeftShift, S, W, Two: real crouch, backward and forward walking, 44 studs in about 7 s at the crouch speed)
- user_mouse_input: right button held WORKS (placing); a mouse move did NOT turn the camera
- Mode used: KEYBOARD plus render-step camera aim
- Rounds spent on movement diagnosis: 1
- AgentControl fallbacks: None (AgentHelpers not installed). Server PivotTo only for staging.

ROUND BUDGET: about 30 rounds, about 25 min of 40, not time-boxed.
DEATHS: 0 in play. Two staging attempts landed on a torn-down arena and fell into the void, then went back to the hub (expected, setup).

WHAT WORKED: the bridge assist over the void with real input (14 of 14 in a line, 0 falls, 0 stalls), both controls, the crouch camera drop and release, the touch arc and its restore, the crouch poses against the approved strip, the back-to-wall nudge within 0.76 and the ledge hold.

BUGS FOUND: #1 (R1-17 persists with real input), #2 (matches close early, LOW, observation).

Issues Found:
#1 [LOW]: R1-17 persists with real input: one refused Place per block on the cell above the block just left
Location: StarterPlayer.StarterPlayerScripts.Controllers.Interact, bridge assist (update() crouched branch)
Expected: no place request for the block he has just left (the scripter's real run: 0 refused of 19).
Actual: 13 of 14 blocks were followed by one request targeting (x-1,34,z), on top of the previous block, in my live row; all were refused and no stray block was placed. With OldBodyIn 11 refused. With SetBridge false 35 identical requests (the pre-assist behaviour).
Impact: none visible, but a cost on the server's Block_Action rate limiter during bridging. The camera was a render-step override at 78 degrees down, so a mouse-driven camera might differ.
Fix: luau-scripter, optional: skip the Place when the target cell is the one the body is leaving (the same filter the first request already has). Otherwise confirm with a hand-driven camera.

#2 [LOW]: Bed Wars harness-queue matches ended after about 1 to 2 minutes with no console line
Location: QueueService / Bed Wars match (Queue_Request "Join" "BedWars" with bots)
Observation: four times (about 20:44, 20:50, 20:54 and 20:57) the player was back in the hub with Mode nil and the arena removed, while the HUD still read 11:53 remaining a minute earlier. Nothing in the console. It cost three re-queues and made match stills impossible. I do not know the trigger, and I did not reproduce it with the player idle.
Fix: Game Master to check whether a harness match with only bots and an idle human is meant to close; no change needed if it is.

#3 [LOW, accepted behaviour, R1-10]: a crouched backward walk stops 0.65 to 0.72 studs short of a wall, and crouching with the back to a wall nudges him forward 0.70
Location: crouch Torso in the rig
Impact: small, and under the 0.76 limit. Already on the buglist as R1-10; B10 reads it as expected.
Fix: none needed unless the team wants the Torso collision trimmed.

Console: clean of game errors (see above for the tool notices and two errors from my own chunks)
Screenshots: 5 stills plus 1 extra comparison taken by PrintWindow, 0 timed out. Viewed each; all under 400 KB.

Image files (all under T-Interactive/games/voxelwars/art/):
- anim/crouch-play-01.jpg (265 KB): Crouch_Idle, side view, chest leaning, head level, legs short.
- anim/crouch-play-02.jpg (212 KB): Crouch_Idle, three-quarter view, face and arms along the body.
- anim/crouch-play-03.jpg (304 KB): mid Crouch_Walk, side view, short stride, torso still leaning.
- anim/crouch-play-04.jpg (348 KB): first person while crouched (camera 0.6 lower), hub hud visible.
- anim/crouch-play-04-standing.jpg (352 KB): extra, first person standing for comparison.
- look-phone/touch-arc-01.jpg (186 KB): Bed Wars match with SetTouch and SetPhone on: Hit and Use buttons on the arc, phone hud rows.

WAITING ON AIDEN: None
AgentHelpers still installed: no (never installed)

Clean-up confirmations:
- PLAY SESSION STOPPED: yes. get_studio_state shows Edit only.
- Harness reset returned {"ok":true,"activeBots":0}. SetBridge true, OldBodyIn false, Crouch false, SetTouch false, SetPhone false then nil, all render-step bindings unbound, the Block_Action listeners disconnected and _G cleared before the stop.
- DevPlayLock cleared (nil in Edit). Workspace attributes: 0. No temporary instances (no BridgeGhost, no AgentHelpers).
- Script hashes: 129 scripts, aggregate "path<tab>bytes<tab>djb2" lines hash to djb2 455867364 over 8282 bytes, equal to the manifest at 02a32e1d. Nothing was edited, saved or published, and no purchases. Studio can be published (Alt+P) by Aiden now.
