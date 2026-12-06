=== TEST REPORT ===
Cycle: 9
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-009/computer-player.md
Architecture: gamemaster/architecture.md (the M2 Fight revision)
Task: step 6, the play-test of cycle 9 (M2 Fight, TYPE B) — M1 walkthrough regression then Fight walkthrough in one play session.

Level completed: no

GOAL VERIFICATION:
- Win signal (Walkthrough), M1: Players.<name> attribute CourseComplete == true (TutorialComplete true, CourseGate 4)
- Observed (Server snapshot, after M1 step 10 / before step 11's AnchorButton): "CourseComplete=true TutorialComplete=true TutorialStep=9 CourseGate=4"
- M1 match: yes — the ship auto-sailed through all four gates while I ran the deck-walk/stability tests, so CourseComplete flipped true mid-regression, well ahead of the scripted step order. Full M1 goal achieved and confirmed via the exact Proof snippet.
- Win signal (Walkthrough), M2/Fight: Players.<name> attribute ShipsSunk >= 1 within 2 s of Workspace.Ships.Ai_1 attribute Sinking turning true. Secondary: FightComplete==true, TutorialComplete==true, Humanoid.Health==MaxHealth at every read.
- Observed (Server snapshot, last read before session stop, Fight step 2/3 boundary): "FightStep=3 FightComplete=false ShipsSunk=0 AtCannon=nil | ai state=Duel health=60/60 dist=~79 | own health=100/100 holes=0 | hp=100/100"
- M2 match: no — the practice ship was never sunk. The session was stopped before manning the cannon (Fight step 3) because Studio stopped rendering (RENDERING LOST, see below).
- Game responded: N/A for the sink proof; the M1 finish-gate crossing did visibly complete the course (CourseComplete flipped, TutorialPanel state advanced) and the anchor/spar/duel state machine advanced correctly up through FightStep 3.
- Pre-session state: fresh (TutorialStep=1, CourseComplete=false, ShipsSunk=0, FightComplete=false at round 1).

RENDERING LOST — session stopped early, last step reached: Fight step 3 (about to man the cannon)
- Render check at play start (round 1): renderSteppedPerSecond=30.5, viewport 1651x1153 — healthy.
- Individual real UI inputs (keyboard/mouse, not the designed-transport remote fires) succeeded cleanly through M1 steps 1-8 and Fight step 1: helm E-press (x2), AnchorButton clicks (x2, raise/lower and raise again), SailUpButton, LeaveHelmButton (x2), all verified by server state change.
- At Fight step 2, three real clicks on HelmPanel.AnchorButton (twice by instance_path, once by screen coordinate after re-querying its AbsolutePosition/Active=true via ClientUiQuery) produced no server-side change (AnchorDown stayed false) although the button was visible and active. A direct designed-transport-style Helm_Command:FireServer(AnchorToggle) call (the same remote the button fires) succeeded immediately, proving the server-side handler was fine — the fault was on the client input/render side.
- Immediately after, two screen_capture calls and two further mouseButtonClick calls (LeaveHelmButton) all returned "Request timed out" (a harder failure than the earlier silent no-ops).
- Two RenderStepped checks (2 s and 3 s samples) both read exactly 0 with viewport still reporting 1651x1153, matching the documented "Studio can stop rendering" gotcha (minimized/covered Studio on the unattended machine).
- Per my run instructions I stopped play at once rather than continuing on a server harness, and did not request or use computer-use tools.
- This explains the Fight-step-2 AnchorButton click failures retroactively: they were the earliest symptom of the same rendering stall, not a game-logic bug (the direct-fire test proved the server path was correct), so I have NOT filed them as a graded Issue against the game.

Pass-line table:

M1 regression:
| Line | Result |
|---|---|
| Step 1 spawn/state (Ship exists, BerthIndex 1, AnchorDown true, owner nil, mass in range, TutorialStep 1) | PASS |
| Step 1 Guide snippet (step=1 cue=World:Gangplank wp=(-11.5,9.5,200) bad=none) | PASS |
| Step 1 screen_capture (the M1 regression's one capture) | PASS (image shows "Board your ship 1/8" + trail chevrons) |
| Step 2 board (AboardShipId set, TutorialStep=2) | PASS |
| Step 3 take helm (SeatPart=HelmSeat, Helmsman set, AtHelm=true, owner nil, TutorialStep=3) | PASS |
| Step 4 anchor up / sail up (AnchorDown=false, SailNotch=1, Speed=12.0, TutorialStep=4) | PASS |
| Step 4 Guide snippet (step=4 cue=World:Gate1 wp=(0,8,0)) | PASS |
| Step 5 pass Gate1 (steering chunk MODE=gate UNTIL_GATE=1; CourseGate reached 2 already — exceeds requirement, TutorialStep=5) | PASS |
| Step 6 aim + leave helm (aim chunk timed out twice as gates kept shifting the target while sailing — not treated as a failure, rudder was progressing; LeaveHelmButton click-through: AtHelm=false, Speed=12.0, charOwner set, owner nil, console clean) | PASS |
| Step 6 under-way walk (3 legs ok), AboardShipId held 3/3 reads, TutorialStep=6 | PASS |
| Step 6 deck-stability test (10 s, delta=0.00 studs; bug #14 regression) | PASS |
| Step 7 return to helm + Motion probe (stepDone=true, AnchorDown=true, TutorialStep=7, rest=(1.000,0.190), pulseMax=1.080, toastLift=0.020) | PASS |
| Step 8 leave helm, local pos (3.11,11.63,29.48) matches (3,11.6,29.5), console clean | PASS |
| Step 8 under-way walk to gap (3 legs ok) | PASS |
| Step 8 Trail snippet (route Feet>JumpPort, endLocal (-16,0.27,3.00) matches (∓16,0±0.5,3)±0.7, buried=0, floating=0) | PASS |
| Step 8 overboard (root Y=-1.13<0, InWater=true, hull flat speed 0.01<1) | PASS |
| Step 9 swim back — E key on ClimbPrompt (2 attempts, in reach) | FAIL — see Issue #1 |
| Step 9 swim back — ActionButton click (fallback) | PASS (AboardShipId set, TutorialStep jumped 7→9) |
| Step 10 / Proof snippet (CourseComplete=true TutorialComplete=true TutorialStep=9 CourseGate=4) | PASS |
| M1 Abort list | none triggered |

Fight steps 1-10:
| Step | Result |
|---|---|
| 1. Sail to practice buoy (spar chunk; anchor was still down from M1 step 7 so I raised it first — not itself a failure, just a sequencing note) | PASS ("spar reached FightStep=2" after 2 timeouts + 1 success call, dist=37) |
| 2. Anchor (AnchorDown=true, Speed<1, FightStep progressed to 3) | PASS, but only via a direct Helm_Command fire after 3 real-click failures — see RENDERING LOST note above |
| 3. Man the cannon | NOT REACHED (LeaveHelmButton click failed/timed out as rendering stalled; session stopped) |
| 4. First shot | NOT REACHED |
| 5. Sink it | NOT REACHED |
| 6. Proof | NOT REACHED |
| 7. Leave the cannon | NOT REACHED |
| 8. It comes back | NOT REACHED |
| 9. Loss drill | NOT REACHED |
| 10. Stop play | done (forced by RENDERING LOST, not by reaching step 10) |

4 extra checks:
| # | Check | Result |
|---|---|---|
| 1 | AI approach behaviour (turn rate, no wall-clip, screen capture) | PASS on numbers: Duel reached well within 45 s (already in Duel when I started sampling); dist ≈78.7 (in 55..95); heading diff ≈12° (AI 103°, own 271°, both mod 180 → 103 vs 91, within 19°); ship-local position (77.1,-15.6), not the (±70,0) respawn signature; 4 samples over 6 s all held X≈77 (never |X|<20 and |Z|<64). NOT CAPTURED: the AI had already completed its approach and settled before my monitoring loop started (I was busy diagnosing the AnchorButton click failures), so I never saw the 42-stud turn itself; a documentation screen_capture attempt right after also timed out (the rendering stall). Reporting this gap rather than guessing. |
| 2 | CannonPrompt seated via real E/ActionButton, not server Sit | NOT REACHED — session stopped before Fight step 3 |
| 3 | Sinking helm exit hand-back (loss drill 9.5) | NOT REACHED |
| 4 | PracticeBack vs added:Ai_1 ordering (Fight step 8) | NOT REACHED |

ROUTE TAKEN:
- Planned: HarborCove spawn → board → helm → 4 buoy gates (M1) → deck walk/overboard/swim (M1) → SparringWaters anchor → man cannon → sink Ai_1 → loss drill.
- Actual: Full M1 route completed and verified (course finished itself while I was mid-regression on the deck-walk tests — CourseComplete flipped true well ahead of the scripted step order, which is not a bug, just the ship being fast/unattended). Continued straight into Fight: raised anchor, spar-chunked to the buoy (PASS), anchored (PASS, via fallback), watched AI reach Duel and settle (PASS on numbers). Stopped at the Fight step 2→3 boundary (about to leave the helm to man the cannon) when Studio's renderer stopped responding.

ROUND BUDGET:
- Rounds used: approximately 45-50 of 110 (M1 regression ~28, Fight ~20 before the stop) — not tracked to the exact integer given the number of paired action/verification calls, but well under budget.
- Wall clock: not instrumented precisely; based on tool round-trip count (~90 MCP calls) the session ran well under the 75-minute box. Time-boxed: no — the stop was forced by RENDERING LOST, not by the budget or clock.
- Lost to deaths / stuck recovery / progress stalls: 0 / 1 (character_navigation "Path Blocked" swimming back to the ladder, recovered with AgentControl.moveTo) / 0.

DEATHS: 0 total
- None. Nowhere in M1 can the player die (hazard list), and the Fight session never reached a point where the player's ship or character was at risk (own ship stayed at 100/100 hp and full holes=0 throughout).

WHAT WORKED:
- Boarding, helm seating, sail/anchor/rudder controls, the full 4-gate buoy course (the ship reached CourseComplete on its own while I ran deck tests — steering is solid), the under-way deck walk and bug #14 regression (character does not push the moving hull, delta 0.00 over 10 s), the Motion probe anchor-drop with correct pulse/toast values, the overboard/swim/InWater mechanics, the Trail cue at step 8 (route and endLocal exactly as specified), and the M1 Proof (CourseComplete/TutorialComplete/CourseGate all correct).
- On the Fight side: the spar-mode steering successfully found and stopped at the practice buoy; the anchor-to-duel state machine correctly progressed AnchorDown→FightStep 3; the AI practice ship reached Duel, settled at a sane distance/heading, and did not clip through the player's ship or drift into the no-go zone in any sample taken.

BUGS FOUND:
- ClimbPrompt did not respond to a keyboard E press while swimming (Issue #1); recovered via the documented ActionButton fallback.
- Session ended on a test-environment rendering stall (RENDERING LOST), not a game bug; the one game-facing symptom during that window (AnchorButton clicks not registering) was shown to be a client input/render-side casualty of the same stall, not a server-side defect (a direct fire of the same remote succeeded immediately).

Issues Found:
#1 [MEDIUM]: ClimbPrompt does not respond to a keyboard E press while the player Humanoid is in the Swimming state
Location: Workspace.Ships.Ship_<UserId>.LadderPort.ClimbPrompt (M1 step 9)
Expected: pressing E within MaxActivationDistance (the snapshot reported distance 4.6 studs, well inside range) triggers "Climb aboard" and sets AboardShipId, the same as E works for HelmPrompt (M1 steps 3 and 7) while standing.
Actual: two separate keyPress("E") actions, taken 1 s apart while the character sat 4.6 studs from the prompt, produced no change (AboardShipId stayed "", TutorialStep stayed 7). Clicking the documented alternate input, Players.<name>.PlayerGui.ShipHud.ActionButton, worked on the very next attempt with no other change in position.
Impact: a real player who relies on the E key (the game's primary, most-advertised control) to climb back aboard after swimming may find it unresponsive with no feedback, and only succeed if they think to click the on-screen action button instead.
Fix: luau-scripter — check how ClimbPrompt's ProximityPromptService trigger is wired versus HelmPrompt/CannonPrompt (which both responded normally to E while standing); the Swimming HumanoidStateType may be interfering with prompt input capture or ContextActionService binding specific to swim state.

Console: clean except benign Studio-internal Assistant/TestAutomationUtils log lines (VirtualInput::SendMousePosition hits CoreGUI — tooling noise, not a game error) and two AgentControl fallback-movement log lines from the two designed AgentControl.moveTo() fallback uses. No HelmService "placed, not handed back"/"timed out" lines, no SeatStation lines, no repeating errors, no script errors at server start.
Screenshots: 1 taken (M1 step 1, "Board your ship" + trail chevrons), 3 timed out (1 documentation capture of the settled Duel state, 2 more during the rendering stall at Fight step 2/3).

WAITING ON AIDEN:
- None

AgentHelpers still installed: yes (confirmed after stop: ServerStorage.AgentHelpers present)

MOVEMENT AUDIT:
- character_navigation: WORKS (round: (0,4.5,232) area → gangplank/deck/helm targets across M1, all arrived; one "Path Blocked" failure swimming back to the ladder from ~148 studs out in open water at M1 step 9, recovered via AgentControl.moveTo — likely a pathfinding limit over open water rather than a broken target)
- user_keyboard_input: WORKS for standing prompts (helm E press x3, all successful); FAILS for ClimbPrompt while Swimming (see Issue #1)
- Mode used: BOTH (character_navigation for moored/anchored legs and the water approach; the Under-way walk / steering chunk / spar chunk / Motion probe designed test transports for everything else per the architecture's own instructions)
- Rounds spent on movement diagnosis: ~3 (the Path Blocked recovery at M1 step 9)
- AgentControl fallbacks: moveTo used twice — (1) M1 step 8 overboard drop (character_navigation is not the designed transport there; the architecture itself calls for AgentControl.moveTo at that point), (2) M1 step 9 swim-back after character_navigation returned "Path Blocked" over open water, recovered to 2.6 studs from target.

PLAY SESSION STOPPED: yes
