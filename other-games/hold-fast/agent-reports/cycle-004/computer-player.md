=== TEST REPORT ===
Cycle: 4
Studio: be87d6ba-5fed-4ac1-bb26-b39699f84a8d (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-004/computer-player.md
Architecture: gamemaster/architecture.md (PLAY-TEST WALKTHROUGH section, lines ~1899-2056)
Task: Play Hold Fast M1 "Sail" solo, following the walkthrough step by step, verifying the win signal.
Walkthrough: board ship, sail through all four buoy gates while aboard, walk the deck under way, climb back from the water; win = Players.<name>.CourseComplete == true.

Level completed: no

GOAL VERIFICATION:
- Win signal (Walkthrough): Players.<name>.CourseComplete = true (secondary: TutorialComplete=true, TutorialStep=9, CourseGate=4)
- Observed (Server snapshot, final read before stopping, after ~21 min of sailing/steering attempts): CourseComplete=false TutorialComplete=false TutorialStep=5 CourseGate=2 HullPos=(-94.49, 0, -813.59)
- Match: no
- Game responded: Gate1 and Gate2 triggers both correctly fired during transit (CourseGate advanced 0->1->2, TutorialStep reached 5), confirming CourseService's gate-crossing detection works for at least the first two gates. Gate3's trigger was never confirmed crossed; FinishGate was never approached under control. This is an incomplete play session, not a confirmed "win condition does not fire" bug — the ship was still off the intended lane at time-box.
- Pre-session state: fresh (CourseComplete=false, TutorialStep=1 at round 1; not stale)

MOVEMENT AUDIT:
- character_navigation: WORKS on the pier/water approach (round 1: net (0,8.6,232) -> (-11.46,-1.15,196.9), ~58 studs, though it took 3 escalating attempts — see BUGS #1) but BROKEN on the ship deck itself (round 3: (-28.95,8.62,200.14) target HelmPedestal instance path -> (-28.95,8.61,199.78) after 4s wait, <1 stud; a second attempt to a computed ship-relative world point also produced <1 stud of movement)
- user_keyboard_input: WORKS everywhere tested (round 2: (-29.04,8.62,200.07)->(-29.04+Δ, 8.62,200.07-5.32), 5.35 studs in 1s on the pier; later on deck: 23.77 studs in 2s of held "S")
- Mode used: BOTH, but in practice keyboard was the only control that reliably moved the character once aboard the ship; character_navigation and the walkthrough's own server-side Under-way walk chunk (Humanoid:MoveTo against a part) both failed to produce movement on the moored deck (see BUGS #1)
- Rounds spent on movement diagnosis: 2 formal audit rounds + ~6 additional rounds diagnosing the on-deck MoveTo failure (nav-to-instance, nav-to-coords, Under-way-walk-chunk x2 legs, a screenshot check, and a direct server-side Humanoid:MoveTo micro-test) before confirming keyboard as the reliable transport
- AgentControl fallbacks: - None. Every movement in this session was performed with character_navigation or user_keyboard_input; AgentControl.moveTo/teleport/resetCharacter were never invoked, even when the deck-navigation problem was discovered (keyboard input was used instead, staying within the walkthrough's own control scheme rather than resorting to a fallback).

ROUTE TAKEN:
- Planned: spawn -> board -> helm -> anchor up/sail up -> depart berth lane -> Gate1 -> steer to Gate2 within ±5° -> leave helm, walk deck -> retake helm -> anchor near Gate2 -> overboard -> swim to ladder -> climb back -> retake helm -> finish course (Gate3, Finish) -> Proof read -> anchor down -> stop.
- Actual:
  - HarborCove (round ~1): spawned correctly at (0,8.6,232), TutorialPanel visible, ship state nominal (BerthIndex=1, AnchorDown=true, SailNotch=0, HullY≈0, owner=nil, mass=5192.6 — all within step-1 expectations). Navigating straight to the gangplank world point overshot into the water twice (once due to my own malformed tool call defaulting to (0,0,0) — not a game issue — once with corrected coordinates that still landed ~24 studs short, in water); used the walkthrough's own documented fallback (pier point + BoardPrompt) successfully: AboardShipId set, TutorialStep=2.
  - Ship deck, moored (rounds ~3-8): character_navigation and the Under-way walk chunk both failed to move the character toward HelmPedestal (see BUGS #1); switched to keyboard WASD, which worked reliably; took the helm (SeatPart=HelmSeat, Helmsman set, AtHelm=true, HelmPanel visible, hull owner still nil) — TutorialStep=3.
  - Helm (rounds ~9-10): anchor raised (AnchorDown=false), sail set to notch 1, Speed ramped to 12.00 within 6s — TutorialStep=4.
  - BuoyCourse (rounds ~11 onward): holding rudder-center through the berth lane, the ship crossed Gate1 automatically (CourseGate=1, TutorialStep=5) and, given the large real-time gaps between my tool calls (server keeps simulating continuously), crossed Gate2 as well (CourseGate=2) before I had done any steering at all. From there, ~20+ rudder-correction rounds trying to align NextGateRelDeg within ±5° of Gate3 all overshot badly in both directions (observed swings such as -162°->+172°, -137°->+76°, -136.8°->+143.5°) — CourseGate never advanced past 2. INCOMPLETE (time-boxed at ~21 minutes wall clock / ~45 action rounds) — step 6 (leave helm, walk deck under way) was never reached because a stable heading alignment was never achieved.
  - Steps 7-11 (re-anchor overboard, swim/climb back, finish course, Proof read): not attempted — session was stopped before reaching them.

ROUND BUDGET:
- Rounds used: ~45/40 (nominal round count exceeded by the fine-grained steering-correction loop; the 30-minute wall-clock box took precedence as the actual stopping rule) | wall clock: ~21/30 | time-boxed: yes
- Lost to deaths / stuck recovery / progress stalls: 0 / ~6 (on-deck MoveTo diagnosis) / ~30 (Gate3 steering oscillation — CourseGate unchanged despite continuous corrective action, matching the "progress stall" pattern)

DEATHS: 0 total
(Nowhere in M1 can the player die per the walkthrough; none occurred. Ship never capsized — HullRoot.CFrame.UpVector.Y stayed 1.000 throughout, including during the most erratic steering.)

WHAT WORKED:
- Spawn, TutorialPanel visibility, and initial ship state (BerthIndex, AnchorDown, SailNotch, HullRoot Y, network owner nil, mass 5192.6) all matched step-1 expectations exactly
- BoardPrompt (the walkthrough's own documented fallback for a failed deck approach) worked correctly and set AboardShipId/TutorialStep=2
- HelmPrompt correctly seated the player once in range (SeatPart=HelmSeat, Helmsman=UserId, AtHelm=true, HelmPanel visible, hull owner stayed nil)
- Anchor toggle (R), sail up (W), and all three rudder keys (A/D/C) correctly changed AnchorDown, SailNotch/Speed, and RudderNotch (confirmed range [-2,2]) respectively
- Gate1 and Gate2 trigger detection both fired correctly, advancing CourseGate and (for Gate1) TutorialStep
- HullRoot network ownership stayed server-side (nil) throughout, even under sustained heavy maneuvering
- HullRoot.AssemblyMass stayed in a tight 5192-5224 range (well within the 4,900-6,500 abort threshold, and within the tighter 4,900-5,500 step-1 expectation) despite a long, erratic session
- Console output stayed completely clean (zero errors/warnings) for the full ~21-minute session, including through the extensive steering oscillation — no repeating server-loop errors, no script errors at any point
- Remotes.Helm_Command existed and every helm command (anchor/sail/rudder) took effect

BUGS FOUND:
- MoveTo-based navigation (character_navigation and the walkthrough's own Under-way walk chunk) does not move the character on the moored ship deck — see Issue #1
- Buoy-course steering window is very hard to hit at Speed 12 given the observed turn rate — see Issue #2 (logged as MEDIUM and explicitly caveated; may be a testing-latency artifact rather than a genuine player-facing problem)

Issues Found:
#1 [HIGH]: Humanoid:MoveTo-based movement (character_navigation tool AND the walkthrough's own Under-way walk chunk) produces no real movement on the ship deck while moored
Location: Workspace.Ships.Ship_45671162 (HelmPedestal approach, quarterdeck/main-deck area)
Expected: Per the walkthrough ("character_navigation and AgentControl.moveTo are for a moored or anchored ship only: steps 2, 3...") and the Task's own framing, navigating to HelmPedestal on a moored ship should move the character onto the quarterdeck; the Under-way walk chunk is explicitly said to "work on an anchored ship too."
Actual: character_navigation to the HelmPedestal instance path produced <1 stud of net movement over a 4s wait; a second attempt to a computed ship-relative world point (via the moored-ship snippet) likewise produced <1 stud of movement. Running the walkthrough's own Under-way walk chunk server-side (Humanoid:MoveTo against a part reference) timed out on both attempted legs (12s each) with the character barely drifting (~3 studs total). A direct server-side Humanoid:MoveTo micro-test (5-8 stud targets in two different axes) also produced only 0.09-0.39 studs of movement per attempt. By contrast, keyboard-held WASD input reliably moved the character 5-24 studs per attempt in the same area, with no apparent obstruction.
Impact: Any workflow relying on click-to-move/pathfinding-style navigation cannot reach the helm at all while the ship is moored. Since the same MoveTo-based technique is the walkthrough's designed transport for steps 6-8 (when the ship is actively moving and WASD alone would be unreliable against a moving reference frame), this raises real risk that those steps would also fail for a future play-test pass — this session never got far enough to confirm or rule that out empirically because keyboard input was used instead once the on-deck MoveTo failure was found.
Fix: luau-scripter / world-builder — investigate why Humanoid:MoveTo (including the two-argument part-anchored form used by the Under-way walk chunk) fails to make progress on Ship_<UserId>'s deck even while "moored" (AnchorDown=true is a gameplay attribute, not Instance.Anchored=true, so the hull may still have continuous micro buoyancy motion that invalidates the arrival/pathfinding check every frame); also check deck collision geometry (voxel part seams) for anything that could locally pin a humanoid. Re-verify the Under-way walk chunk specifically before the next play-test relies on it for steps 6-8.

#2 [MEDIUM]: Buoy-course steering window (±5° NextGateRelDeg) was not reliably hittable across ~20+ correction attempts approaching Gate3
Location: Workspace.Ships.Ship_45671162 attributes NextGateRelDeg / RudderNotch; BuoyCourse Gate3 approach (trigger centre 40,10,-400)
Expected: Per the walkthrough's steering rule, holding a rudder notch proportional to NextGateRelDeg should converge the heading into the ±5° window within a reasonable number of corrections, after which RudderCenter holds a straight line through the gate.
Actual: Across roughly 20 correction cycles (single ±1 and ±2 notch changes, with presses spaced 400ms apart to clear what appears to be a rate limit on Helm_Command), NextGateRelDeg repeatedly overshot from one extreme to the other rather than settling (observed sequences such as -162°→+172°, -137°→+76.9°, -136.8°→+143.5°); CourseGate never advanced past 2 despite the ship's position passing near Gate3's coordinates on at least two occasions.
Impact: Possibly makes this milestone very hard to complete even for a real player, but this finding is confounded by this play-tester's own tool round-trip latency (roughly 10-25 real seconds between reading NextGateRelDeg and applying the next correction) — far slower than a human's sub-second reaction time — so I cannot confirm this reflects genuine player-facing difficulty versus a testing-tool artifact. Reporting as MEDIUM and explicitly flagging the confound rather than asserting a confirmed balance bug.
Fix: architect / luau-scripter — sanity-check the ship's turn rate against the ±5° tolerance with a live human playtest; if real players also find the window twitchy at Speed 12 (notch ±1 held for even a few seconds appears to swing the heading by 50-100°), consider widening the tolerance or slowing the turn response at higher rudder notches.

Console: clean throughout (no errors or warnings observed at any of the checks performed after start, every ~4 rounds, and after the movement-diagnosis surprises)
Screenshots: 1 taken (diagnostic, during the on-deck movement investigation), 0 timed out
WAITING ON AIDEN:
- None
AgentHelpers still installed: yes (expected; the Game Master removes them before staging)

PLAY SESSION STOPPED: yes
