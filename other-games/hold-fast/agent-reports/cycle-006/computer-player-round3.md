=== TEST REPORT ===
Cycle: 6
Studio: 0f455378-7797-40b0-8f0a-ac40443baa41 (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-006/computer-player-round3.md
Architecture: gamemaster/architecture.md (cycle-6 revision)
Task: Round 3 of the cycle-6 play-test (M1 polish) — drive the whole walkthrough and capture the five cycle-6 checks plus the win signal.
Walkthrough: board ship, sail through all four buoy gates while aboard, walk the deck under way, climb back from the water; win = CourseComplete=true while AtHelm=true.

Level completed: yes

GOAL VERIFICATION:
- Win signal (Walkthrough): Players.<name> attributes `CourseComplete` = true (while `AtHelm` = true), secondary `CourseGate` = 4, `TutorialComplete` = true, `TutorialStep` = 9.
- Observed (Server snapshot, Proof snippet, after step 10's second steering-chunk call returned "gate reached"): `CourseComplete=true TutorialComplete=true TutorialStep=9 CourseGate=4 AtHelm=true`
- Match: yes
- Game responded: HUD toast/tutorial panel cleared, GuideLayer went to GuideStep 0 ("Off", cue=Off, marker/edge/pointer all hidden — matches row 11's expectation), speed dropped to 0 after the final AnchorButton click, HelmPanel remained visible and functional (screenshot confirms "157°  Speed 0" HUD with anchor down).
- Pre-session state: fresh (round-1 read: `CourseComplete=false`, `TutorialStep=1`, ship `BerthIndex=1`, `AnchorDown=true`, `SailNotch=0` — no stale win state).

MOVEMENT AUDIT:
- character_navigation: WORKS (round 1: (0, 8.64, 232.00) -> (-11.18, 8.64, 200.88), ~33 studs, landed within 0.5 stud of the aimed world point)
- user_keyboard_input: WORKS (round 2: (-11.18, 8.64, 200.88) -> (-11.23, 7.64, 194.28), ~6.6 studs, W-hold moved the character off the gangplank)
- Mode used: BOTH — character_navigation and the walkthrough's designed transport chunks (Under-way walk, steering chunk) for ship-relative/moving-deck legs per its explicit prescriptions; keyboard/mouse for prompts and HUD buttons.
- Rounds spent on movement diagnosis: 2
- AgentControl fallbacks:
  - `moveTo("Partydude896", (-69.03, 5.11, 201.69), 4)` x2 — step 8's overboard drop point. Both calls returned a large final distance (16.74, then 16.56 studs) instead of reaching the target; the character stayed on/near the deck (Y ~8.6-8.9, InWater=false) rather than dropping into the water gap. This is the exact contingency the walkthrough itself names ("If the character cannot leave the deck in 2 tries, use AgentControl.teleport...").
  - `teleport("Partydude896", (ship.LadderPort.CFrame * CFrame.new(-4,-3,0)).Position)` x1 — used per the walkthrough's own prescribed fallback after the 2 failed moveTo tries. Landed the character at (-70.64, -0.76→-1.17 after settling, 204.40), confirmed `InWater=true`, `isAlive=true`, anchored hull's flat speed 0.003 (<1) throughout. The path from the deck to this point was not tested by this fallback, as the walkthrough itself notes.

ROUTE TAKEN:
- Planned: Steps 1-11 of the PLAY-TEST WALKTHROUGH verbatim (HarborCove spawn -> board -> helm -> lane exit -> Gate1 -> aim/walk-deck-under-way -> anchor via Motion probe -> leave-helm/overboard -> swim back -> finish course through Gate2-4 -> Proof).
- Actual: all 11 steps completed in order, no zone or step skipped, no time-boxing needed.
  - Step 1 (round ~1): spawn checks all passed (ship exists, BerthIndex=1, AnchorDown=true, SailNotch=0, HullRoot Y≈0, mass=5192.6, owner=nil, TutorialStep=1, TutorialPanel visible, RenderStepped=31/s).
  - Step 2: navigated to Gangplank world point, then the ship-relative deck point in one hop each; AboardShipId set, TutorialStep=2; collision-group checks (bug #14) passed (`CollisionGroup=Characters`, `CollisionGroupsAreCollidable(Characters,Ships)=false`, client `group=LocalCharacter`).
  - Step 3: navigated to (3,11,24), E on HelmPedestal (~5 studs away) worked first try; SeatPart=HelmSeat, Helmsman=45671162, AtHelm=true, TutorialStep=3, HelmPanel visible, owner still nil.
  - Step 4: AnchorButton click -> AnchorDown=false; SailUpButton click -> SailNotch=1, Speed≈12.0, TutorialStep=4.
  - Step 5: real tool-latency between calls let the ship sail the rudder-centered lane straight through Gate1 (and, unusually, into Gate2's trigger) before the steering chunk was even run — by the time I ran `MODE="gate", UNTIL_GATE=1`, `CourseGate` already read 2, so the chunk returned "gate reached" instantly (0s, presses=0). TutorialStep was already 5. This is the same real-latency effect the task's Notes describe, just more pronounced than the walkthrough's own "may cross Gate2 by step 7" caveat.
  - Step 6: `MODE="aim"` chunk returned "aimed" after 33s (presses=5, NextGateRelDeg=4.2). LeaveHelmButton click -> AtHelm=false, Speed=12.0, charOwner=Partydude896, owner=nil, console clean of both bug #15 strings. Client local pos (3.02, 11.64, 26.85), state=Running. AboardShipId stable across 3 reads over 3s. Under-way walk legs (3,11,24)->(0,8,14)->(4,8,-8) all "ok"; TutorialStep=6. Deck-stability (bug #14) regression check: two client reads 10s apart, (3.84,8.64,-7.09) then (3.85,8.64,-7.09) — drift <0.02 stud, well under the 1.0-stud bar. During that same wait the ship pinned on a buoy near the just-crossed Gate3 boundary (Speed dropped from 12 to ~0.02, RudderNotch=0, no one steering) — this matches the documented "not a bug" pin behavior in the Hazards section, not a bug#14 regression (RudderNotch was centered, nothing was pushing the hull).
  - Step 7: Under-way walk (0,8,14)->(3,11,24) "ok"; E retook the helm (AtHelm=true). Motion probe run instead of a click: `stepDone=true pulseMax=1.080 toastLift=0.020 rest=(1.000,0.190) AnchorDown=true TutorialStep=7`, Speed then 0.007. Guide read matched: `step=7 cue=Button:LeaveHelmButton mode=Button key=Space ... gd=805 bad=none`.
  - Step 8: LeaveHelmButton click -> local (2.98,11.64,29.50) ≈ expected (3,11.6,29.5), AtHelm=false, console clean of bug #15 strings. Under-way walk (3,11,24)->(0,8,14)->(-6,8,3) all "ok". moveTo to the overboard point failed twice (see fallback note above); teleport fallback used -> InWater=true, isAlive=true, hull flat speed 0.003.
  - Step 9: navigated to the ship-relative water point near LadderPort (dist 5.3 studs, within the ClimbPrompt's MaxActivationDistance=8). First E press was a quick tap and did not register (HoldDuration=0.3s on this prompt); a held E (600ms) triggered it. AboardShipId set, TutorialStep=8.
  - Step 10: navigating straight to (3,11,24) from the post-climb position reported "Path Blocked" (one recovery round); routing through the intermediate (0,8,14) point first, then (3,11,24), succeeded (dist to HelmPedestal 4.99 studs). E retook the helm. CourseGate/SailNotch/AnchorDown already read 3/1/true respectively (course had progressed further than a single lap during the earlier latency windows). AnchorButton click -> AnchorDown=false, SailNotch stayed 1 (survived anchoring, no SailUp click needed). Steering chunk `MODE="gate", UNTIL_GATE=4`: call 1 timed out after 45s (`close=0 dist=569 CourseGate=3 recoveries=1`), call 2 reached the gate after 26s (`close=1 dist=13 CourseGate=4 CourseComplete=true`). Total 71s, well inside the 240s budget.
  - Step 11: Proof snippet read (see GOAL VERIFICATION); AnchorButton clicked; console/recentErrors clean; final screenshot taken.

ROUND BUDGET:
- Rounds used: ~40/45 (this run's stated hard cap) | wall clock: not instrumented precisely, but dominated by the two steering-chunk calls (45s + 26s) and a handful of 1-10s `task.wait` reads; well inside the 30-minute box | time-boxed: no
- Lost to deaths / stuck recovery / progress stalls: 0 / 4 / 0 — the 2 failed moveTo tries, the 1 mis-timed ClimbPrompt tap (my own tooling error, corrected with a proper hold), and the 1 Path-Blocked reroute at step 10.

DEATHS: 0 total (matches the architecture's "nowhere in M1 can the player die; a death is a bug" — none occurred).

CYCLE-6 CHECKS:
1. Close-gate steering rule near Gate3/FinishGate — PARTIALLY CAPTURED.
   - Steering-chunk `close=`/`dist=` output at step 10 (MODE="gate", UNTIL_GATE=4, within the 240s budget): CAPTURED. Call 1: `steer gate: timeout after 45 s, presses=6, recoveries=1, close=0 dist=569, CourseGate=3 CourseComplete=false NextGateRelDeg=4.8 RudderNotch=0 Speed=12.0`. Call 2: `steer gate: gate reached after 26 s, presses=19, recoveries=0, close=1 dist=13, CourseGate=4 CourseComplete=true NextGateRelDeg=7.5 RudderNotch=0 Speed=12.0`. At dist=13 (well inside the ±2 turning circle) `close` incremented and RudderNotch stayed/returned to 0 rather than fighting the turn — exactly the close-gate fix's intended behavior, with the ship then finishing cleanly.
   - A coach GuideCue read (GuideCue + live `gd`) specifically while approaching Gate3 or the FinishGate: NOT CAPTURED. I did not interleave a Guide-snippet read during the two step-10 steering-chunk calls (71s of real play), and by the time I read the Guide again the course had already finished (GuideStep=0/Off). The Guide reads I do have with live `gd` (173, then 805) were taken earlier, near/after Gate1-2, not specifically timed to the Gate3/Finish approach or showing a coach rudder cue (Button:RudderLeftButton/RightButton/CenterButton). This is a gap in this round's evidence sequencing, not an observed defect — recommend a follow-up round that polls the Guide snippet every few seconds during the final steering-chunk call.
2. Bug #7 (Motion probe, step 7) — CAPTURED and PASSED: `stepDone=true pulseMax=1.080 toastLift=0.020 rest=(1.000,0.190) AnchorDown=true TutorialStep=7`. pulseMax ≥ 1.04 and toastLift ≥ 0.01 both satisfied; rest matches the documented Toast rest position exactly.
3. Bug #15 (console checks, steps 6 AND 8) — CAPTURED and PASSED at both checkpoints. `get_console_output` after the step-6 LeaveHelmButton click and after the step-8 LeaveHelmButton click both showed no "placed, not handed back" and no "timed out; not placed" line (only an unrelated Studio-tooling `VirtualInput::SendMousePosition ... hits CoreGUI` warning, present throughout the session and not a game error). `GameStateBridge.recentErrors` also returned nil/empty at the end of the session.
4. Bug #18 (Edge keep-out) — NOT CAPTURED. Every Guide snippet read this round showed `mode=OnTarget`, `mode=Button`, or `mode=Off`; none showed `mode=Edge`. The Edge-mode windows the table documents (GuideStep 1→2 aboard transition, and "World:HelmPedestal (Edge while facing the bow)" around GuideStep 6→7) both occurred between reads I took, so I never sampled the Guide layer while it was in Edge mode, and by session end the tutorial had completed (GuideStep 0) with no further Edge opportunity. No failure is claimed or implied; this is an evidence gap, not a repro. Recommend a follow-up round that reads the Guide snippet immediately after boarding and again while walking toward the HelmPedestal (facing the bow) before pressing E, specifically to capture an Edge-mode sample and check the y − eh ≥ 0.254 / y + eh ≤ 0.616 band.
5. A live (non-nil) `gd` (GuideGateDistance) reading — CAPTURED: `gd=173` (Guide read after step 4/5), `gd=805` (Guide read at step 7), plus the steering chunk's own internal `dist=569` then `dist=13` at step 10. `gd=nil` only appeared on Button-mode cues where no world/gate target applies (steps 3, and the final Off state), which is expected.

WHAT WORKED:
- Spawn, ship instantiation (BerthIndex, AnchorDown, SailNotch, mass, owner=nil) all correct on a fresh session.
- Gangplank/deck/quarterdeck navigation via character_navigation, including recovering from one "Path Blocked" by routing through the documented intermediate point.
- Boarding (BoardPrompt path not needed — direct deck navigation worked), helm seating via ProximityPrompt, HelmPanel visibility and TutorialStep progression.
- AnchorButton and SailUpButton click-through with correct attribute changes (bug #4-era regression not present).
- Collision-group setup for standing-on-deck (bug #14 fix): CollisionGroup=Characters, Characters/Ships not collidable, LocalCharacter group on the client.
- Steering chunk in both `aim` and `gate` modes, including the cycle-6 close-gate rule visibly engaging near the FinishGate (close=1 at dist=13) and completing the course.
- LeaveHelmButton hand-back with correct network ownership (owner=nil, charOwner=player) and clean console (bug #15 fix holds at both required checkpoints).
- Under-way walk transport across every prescribed leg (steps 6, 7, 8), all legs "ok".
- Deck-stability regression check (bug #14): standing character did not push the hull (<0.02-stud drift over 10s).
- Motion probe / anchor-drop animation (bug #7 fix): pulse and toast lift both above their thresholds.
- ProximityPrompt HoldDuration behavior (ClimbPrompt) — correctly required a held press, not a tap.
- Win condition: CourseComplete/TutorialComplete/CourseGate/TutorialStep all fired together and were verified with the Proof snippet while AtHelm=true.

BUGS FOUND:
- None

Issues Found:
- None

Console: clean (only a recurring Studio-tooling `VirtualInput::SendMousePosition ... hits CoreGUI` warning from the Assistant/TestAutomation harness, unrelated to game code; no game script errors, no bug #15 strings, no repeating server-loop errors).
Screenshots: 2 taken (round 1 spawn/board prompt, final finish/anchor-down state), 0 timed out.
WAITING ON AIDEN:
- None
AgentHelpers still installed: yes (expected; the Game Master removes them before staging)

PLAY SESSION STOPPED: yes
