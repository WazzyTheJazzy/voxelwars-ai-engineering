<!-- Filed by the Game Master, 2026-11-10, from workflow wf_2a7133cb-ac5 (frame-free play pass of Release 1 at c858101e, Studio not drawing: Aiden's display asleep).
Game Master's judgment after reading it:
- Level completed: yes is accepted for the frame-free walkthrough. The PENDING FRAMES items were proven on byte-identical Stance, Interact and TouchActions with real input in reports/v1/luau-scripter-controls.md (C162 CameraOffset (0,-0.6,0) on a real Shift and 0 on release; C160 Action tap "Attack ok" and 20 damage; C161 16 blocks over the void, control 0). What has never been seen on a screen is the new crouch animation in a match; its pose was read in play here (RootJoint pitch -23.9, Neck +23.9, no lean, Crouch_Walk at rate 1.03) and C60 passes 315 of 315.
- Issue #2 (PhoneLayout SetPhone nil on a 1x1 viewport) is a display-sleep artifact: IsPhone is viewport height <= 500, and 1x1 is <= 500. -->

=== TEST REPORT ===
Cycle: VoxelWars Release 1 "Controls" final play pass
Studio: bdf0a278-d263-42d3-86b0-806352972559 (place "VoxelWars", placeId 102398406188704), unchanged at the end
Report path: none (returned as text)
Architecture: T-Interactive/games/voxelwars/architecture.md + plan Release 1
Task: frame-free play pass of the new crouch and Release 1 controls
Walkthrough: every step in A reads its expected value, or is honestly PENDING FRAMES because the display is asleep

Level completed: yes (every frame-free step in A passed. The camera-drop value, the Action tap on a bot, and all of B are PENDING FRAMES, with no failure)

GOAL VERIFICATION (values read):
- RenderStepped in Edit at the start: 0 per second. Studio was not drawing. In play the viewport read 1x1. At the end it was still 0 per second, so all of B was skipped.
- Step 1, boot: ProfileLoaded true, Mode nil, console "[BotHarness] ready", "[MetaHarness] ready", "[VoxelWars] Server ready with 6 modes". Console clean for the whole session.
- Step 2, C60 (CutsceneProbe Run "C60"): new path combos 315, fails 0, worstMove 0 (tolerance 0.01), worstLean 0.028 deg (tolerance 1). Live Crouch swing 0 (tolerance 0.08). Control (old compose): 270 of 315 fail, worstMove 1.147, worstLean 39.29, so the check still discriminates. PASS.
- Step 3, crouch in a harness Bed Wars match. A real Shift cannot reach the game, so I used the live Stance through the probe. C60's own holdCrouch calls the live Stance._TestCrouch, and I sampled alongside it.
  - Crouched: Stance current "Crouch", character attribute Stance "Crouch" (the server's StanceService is its only writer, so the server saw it), WalkSpeed 7.20 (16 x CrouchMult 0.45 = 7.2).
  - Standing: current "Walk", attribute "Walk", WalkSpeed 16.
  - Camera drop: cameraGoal -0.6 while crouched and 0 standing. PASS for the goal. The actual Humanoid.CameraOffset.Y stayed 0.000 while crouched.
  - Why it stayed 0: updateCameraDrop uses TweenService, and tweens do not advance without frames. A control NumberValue tween read 0 after 1 s with state Playing. The goal is right, but the actual -0.6 within 0.01 is PENDING FRAMES.
  - AnimationPlayer runs on RunService.PreSimulation, so it needs no frames, and the pose read worked.
  - Crouch_Idle pose: RootJoint rot X -23.9 deg, pos (0, -0.36, 0.91), Neck rot X +23.9 deg (head level), hips pos z 0.84. Torso pitched about 24 deg forward, head level. In the 20-25 deg range, matching the new Crouch_Idle. I did not diff against the clip keys numerically.
  - Crouch-walk: base "Crouch_Walk", baseRate 1.029, RootJoint rot (-22.3, -5.0, 2.4) (gait sway), Neck X +23.8, leanPitch/leanRoll 0, velocity 7.2, 10.42 studs in 1.35 s. No lean while crouched. PASS.
- Step 4, footsteps: not exposed. AudioCharacters.Debug has no step count or log. Skipped, not failed.
- Step 5, touch, with UIKit._SetTouch(true) through TouchActions.Run and SetPhone(true) through PhoneLayout.Run, in a harness Bed Wars match (the viewport was 1x1, so I used the 800x600 MatchHud box).
  - Placement: TouchActions built and shown. Action at right gap 104..176 and bottom gap 104..176, size 72. Use at right gap 28..92 and bottom gap 172..236, size 64. Both match the spec.
  - Phone rows: InfoPanel AnchorPoint (0,0) at (0,8,0,4) top left; KillFeed AnchorPoint (1,0) at (1,-8,0,4) top right.
  - CutsceneHidden true: shown false, visible false, Press Action returned pressed:false. Cleared to nil, buttons shown again. In the hub the buttons are hidden (Mode nil gives shown false).
  - Action tap near the bot: PENDING FRAMES. Press returned pressed true, but the camera (CFrame stale, looking down 45 deg) does not turn without frames, so there was no "Attack ok" and bot health stayed 100. Setup note: I placed the player 2.5 studs from the bot with a server PivotTo. That is a position setup, not a fallback for movement testing.
  - Restore: _SetTouch(false), _SetPhone(nil). MatchHud finally reads InfoPanel AP(1,0) at (1,-8,0,4) and KillFeed AP(0.5,0) at (0.5,0,0,4), the desktop values. See issue #2 for the first release not restoring.
- Step 6, live path:
  - Queue_Request "Join" "BedWars" gave Mode "BedWars" after 11 s with 3 bots (IsBot, bots=3).
  - Void: I moved the root 80 studs below the arena. Died true, and within 8 s was alive again, hp 110, back at (1.5, 105.25, 1411.5), Mode still "BedWars".
  - Queue_Request "LeaveMatch" gave Mode nil after 0.5 s, back in the hub at (-4, 210.75, 73).
  - Harness reset returned {"ok":true,"activeBots":0}.

MOVEMENT AUDIT:
- character_navigation: not used (frame-free pass, harness and probe driven)
- user_keyboard_input: not used (input does not reach the game while the display sleeps)
- Mode used: harness and probe calls, plus Humanoid:Move
- Rounds spent on movement diagnosis: 0
- AgentControl fallbacks: None

ROUTE TAKEN:
- Planned: steps A1-A6, then B7-B9.
- Actual: A1-A6 done (A4 skipped, not exposed). B7-B9 not run, RenderStepped 0.

ROUND BUDGET: about 26 rounds of 40, about 35 min of 60, not time-boxed. Lost to stalls: 3 (discovering that a plain require in execute_luau gives a separate module copy, so I restarted play once).

DEATHS: 1 total
- Death 1: HAZARD (induced void test), Bed Wars arena (1.5,105.25,1411.5) moved to y=25, expected. It respawned with hp 110 in the same match.

WHAT WORKED:
- Crouch stance, speed multiplier, server attribute, new crouch pose, no lean, C60 composition, touch button placement, phone rows (including restore), hide rules, queue with bots, void respawn, Lobby return, harness reset.

BUGS FOUND: none that block Release 1. See the LOW issues.

Issues Found:
#1 [LOW]: Test-tooling gotcha, not a game bug
Location: execute_luau Client, require(Controllers.Stance) and the other controllers
Expected: the probe's live module. Actual: a separate copy (Stance.Debug humanoid nil, a second StanceHint gui appeared). Live state must go through the Run BindableFunctions (CutsceneProbe "Stance", TouchActions "State", PhoneLayout "State"). I restarted play after discovering this, so the results above come from a clean session.
Impact: a future test that requires a controller directly gets wrong readings.
Fix: architect or Game Master notes: say so in the test prompts. Also note that CutsceneProbe has no "hold crouch" command, so a crouch window needs C60 or C59. A probe command "Crouch on/off" would help.

#2 [LOW]: PhoneLayout "SetPhone" nil did not release on the first call with a 1x1 viewport (a display-sleep effect, not a game bug)
Location: PhoneLayout.Run "SetPhone", nil, with Camera.ViewportSize 1x1
Expected: desktop rows after letting go. Actual: the first nil reported isPhone true and left the phone rows (InfoPanel AP (0,0)). SetPhone(false) and then nil restored the desktop rows. A real device has a real viewport, so this is likely a 1x1 artifact.
Impact: none on players. A Studio check that restores with nil only should use false first.
Fix: luau-scripter (optional): nothing needed.

Console: clean (3 boot lines only).
Screenshots: 0 taken, 0 timed out (not attempted, RenderStepped 0).

PENDING FRAMES (run when Studio draws, RenderStepped greater than 0):
- A3 camera: crouch through C60-style hold or a real Shift, read Humanoid.CameraOffset.Y = -0.6 within 0.01 after 0.3 s and 0 after standing (tween-based).
- A5 tap: Action tap near a bot (Interact aims from the camera) gives "Attack ok", or the bot's health drops from 100.
- B7: C162 stills (Classic camera, min zoom 12, BindToRenderStep Last+10 Scriptable) of Crouch_Idle and mid Crouch_Walk, plus one first-person shot of the camera drop; save as art/anim/crouch-play-01.jpg and following with cap2.ps1, and compare with art/anim/strip-crouch-before-after.png.
- B8: C161 re-run: crouched at the island edge, walking back, look down about 78 deg, Use held: Place ok at least 8 over the void, 0 falls.
- B9: one capture of the phone arc with _SetTouch(true) and _SetPhone(true).
- A4: footstep count, only if the Audio controller gets a step counter.

PLAY SESSION STOPPED: yes. get_studio_state shows Edit only.
Cleanup: DevPlayLock cleared (nil, read back). Harness reset, activeBots 0. The CutsceneHidden attribute was set and then cleared on the client, which is gone with the session. No temporary instances, attributes or scripts remain in Edit. Studio id unchanged. All 129 script djb2 hashes match the committed manifest (matched 129 of 129, 0 mismatches). Nothing was edited, saved or published.
WAITING ON AIDEN: None
AgentHelpers still installed: no (never installed this run)
