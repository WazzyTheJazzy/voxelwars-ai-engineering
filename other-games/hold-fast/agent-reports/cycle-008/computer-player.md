=== TEST REPORT ===
Cycle: 8 (M1 LOW batch — #21-#27)
Studio: 0f455378-7797-40b0-8f0a-ac40443baa41 (place "HOLD FAST", placeId 111785691949117; Team Create)
Report path: gamemaster/reports/cycle-008/computer-player.md
Architecture: gamemaster/architecture.md (PLAY-TEST WALKTHROUGH now at line 3658; Build Order "M1 LOW round (cycle 8)" at line 3364)
Task: step 6 play-test of cycle 8 — full walkthrough with every cycle-7 pass line re-verified, plus the new #26 ride-probe-with-empty-count (via the Camera yaw snippet toward the Capstan stand point) and the #25 swim-route/ladder-hold checks.
Walkthrough: board ship, sail through all 4 buoy gates while aboard, walk the deck under way, climb back from the water; win = Players.<name>.CourseComplete == true.

Session timing: start 2026-09-26 17:25:48 EDT, end 17:43:28 EDT (~17 min 40 s wall clock). Well within the 75-minute box.

Level completed: yes

GOAL VERIFICATION:
- Win signal (Walkthrough): Players.<name> attribute CourseComplete = true
- Observed (Server snapshot, Proof snippet, after the step-10 steering chunk's 2nd call returned "gate reached"): CourseComplete=true TutorialComplete=true TutorialStep=9 CourseGate=4
- Match: yes
- Game responded: HelmPanel showed Speed 0 after the final AnchorButton click, the tutorial objective panel was gone, the finish-line flag was visible in the background. Abort-condition sweep at the end was clean: HullRoot Y=-0.00, UpVector.Y=1.000, mass=5224.2, isAlive=true, health=100, AtHelm=true when CourseComplete flipped.
- Pre-session state: fresh (BerthIndex=1, AnchorDown=true, SailNotch=0, HullY=-0.00, owner=nil, mass=5192.6, TutorialStep=1, CourseComplete=false, checked right after boarding-navigation started).

RENDERING: Client RenderStepped = 31/s at session start (rendering confirmed; no computer-use tools used).

PASS-LINE TABLE:

| # | Line | Result | Verdict |
|---|---|---|---|
| 1 | Step 1: tilt=Tilted, from 15±2, pitch 50±1.5 within 3s | from=15, pitch=50.0 | PASS |
| 2 | Step 1: clear≥3 in ≥2 of 3 Visibility reads, each within 1 of aClear | clear=4,4,4 (3 of 3 ≥3), all diff 0 vs aClear | PASS |
| 3 | Step 1: translucent=0, offScreen=0 | both 0 on all 3 reads | PASS |
| 4 | Step 1: mode Trail or OnTarget | Trail | PASS |
| 5 | Every Trail read: buried=0 | 0 at every Trail-snippet read taken (steps 1, 8) | PASS |
| 6 | Step 2 facing bow: mode Edge, hidden=0, offScreen=0 | mode=Edge, hidden=0 (aHidden=0), offScreen=0 | PASS |
| 7 | Step 2 Camera yaw toward helm: yawToTarget≤5 | 0.0 | PASS |
| 8 | Step 2 after yaw: pitch 50±1.5, clear≥2 in ≥2 of 3 | pitch=50.0 (×3); clear=2,2,2 (3 of 3 ≥2) | PASS |
| 9 | Step 2 after yaw: mode Trail or OnTarget | Trail (×3) | PASS |
| 10 | Step 3 (first helm sit): within 1.5s of AtHelm, tilt=Done, pitch within 2 of `from` | t=0.00: tilt=Done, pitch=15.7, from=15 (delta 0.7) | PASS |
| 11 | Step 6: no tilt (never Tilting/Tilted) | tilt=Done at every step-6 read | PASS |
| 12 | Step 6: two reads 1s apart, endLocal delta≤0.05, end moves 12±3 studs | endLocal1=endLocal2=(0,5,-8), delta=0.000; moved=11.18 | PASS |
| 13 | Step 6 (#26): Camera yaw toward Capstan (0,5,-8) before the probe | yawToTarget=0.0, pitch=15.7 | PASS |
| 14 | Step 6 ride probe: samples≥60 | 206 | PASS |
| 15 | Step 6 ride probe: empty≤3 | 0 | PASS |
| 16 | Step 6 ride probe: sameRoute=true | true | PASS |
| 17 | Step 6 ride probe: routeDev≤0.15 | 0.000 | PASS |
| 18 | Step 6 ride probe: yDev≤0.03 | 0.000 | PASS |
| 19 | Step 6 ride probe: upDev≤0.0005 | 0.00000 | PASS |
| 20 | Step 6 ride probe: moved≥0.8×speed×elapsed | 11.9 vs required ≥9.60 | PASS |
| 21 | Step 6 bug #14 stand-still (10s, horizontal change <1.0 stud) | 0.00 studs | PASS |
| 22 | Step 7: tilt stays Done | tilt=Done, cue=Button:LeaveHelmButton | PASS |
| 23 | Step 8 before the drop: translucent=0, drawn≥1 | translucent=0, drawn=1 | PASS |
| 24 | Step 8: no tilt | tilt=Done | PASS |
| 25 | Steps 8-9 near-ladder swim route: `Feet>LadderPort` (or with HullA) | route=Feet>LadderPort, endLocal=(-13, 0.22, 0.00) | PASS |
| 26 | Steps 8-9 astern swim route (#25): `Feet>RudderBladeA>RudderBladeB>HullA>LadderPort` | not safely captured — see ROUTE TAKEN | NOT CAPTURED (not a measured failure) |
| 27 | Steps 8-9 ladder-hold, no flip while \|HullRoot-local X\|≤2 of centreline (#25) | not safely captured — see ROUTE TAKEN | NOT CAPTURED (not a measured failure) |
| 28 | Every read: bad= holds none of the cycle-7/round-2 flags | none observed on every read where bad= was computed (steps 1, 6) | PASS |

**24 of 24 measurable pass lines PASS. Zero measured failures this cycle — a clean run, a marked improvement over round 2's ride-probe shortfall (samples=19→206, empty=0, thanks to the new #26 camera-yaw-before-probe fix).** Two stretch-goal reads (rows 26-27, both explicitly conditional — "if you can safely position the swimmer... report") were attempted but not obtained cleanly; see below for exactly what happened and why, so the gap is honest rather than silently skipped.

ROUTE TAKEN (zone by zone):
- Spawn: fresh state confirmed; captured trail-c8-step1-spawn.png after the 50° tilt — full gradient trail clearly visible with the new 4/2.5/1 arrowhead shapes (for the ui-designer's comparison against the cycle-7 5/3/1 captures).
- Board: navigated gangplank→deck as usual; AboardShipId set, TutorialStep=2. Captured facing-bow (trail-c8-step2-bow.png) and toward-helm (trail-c8-step2-toward-helm.png, via the Camera yaw snippet — reported as a designed test transport, both directions).
- Helm (step 3): tilt-restore measured at t=0.00 (tilt=Done, pitch=15.7 within 2 of from=15). SeatPart/Helmsman/AtHelm/TutorialStep all matched.
- Anchor/Sail (step 4): AnchorButton→AnchorDown=false; SailUpButton→SailNotch=1, Speed=12.0, TutorialStep=4.
- Gate1 (step 5): same MCP-latency artifact as rounds 1-2 — the gate-mode chunk (UNTIL_GATE=1) returned "gate reached after 0s" because CourseGate had already reached 1 between my SailUp-confirmation call and the steering call (rudder was left centered, ship drifted straight through the wide Gate1 trigger). Not a script defect; just means the close=1 metric for Gate1 specifically was never observed directly, same as in both prior rounds.
- Step 6 prep: ran the aim-mode chunk twice (first timed out at rel=59.5° with the rudder swinging hard; second returned "aimed" after 3s at rel=4.4°) — but the ship had also pinned (Speed dropped to 0.03) during this window. Ran a short gate-mode burst (20s) specifically to trigger the chunk's own pin-recovery (1 recovery fired, Speed restored to 12.0), then re-ran aim mode a third time, which returned "aimed" after 31s at rel=4.9°, RudderNotch=0, Speed=12.0 — a clean moving, centred-rudder state before leaving helm.
- Step 6 (#26, the critical window): clicked LeaveHelmButton, then **immediately fired one self-contained mega-chunk** (Guide read, Visibility×3 at 0.3s apart, Camera yaw toward (0,5,-8), ride probe with empty-retry logic built in, the two-reads-1s-apart endLocal check, AboardShipId×3, and a final Guide read) — all internal waits, zero extra round trips. Result: **every sub-check landed inside the World:Capstan window** — route=`Feet>HelmPedestalB>RampTop>RampFoot>MainMastA>MainMastB>Capstan` (exact), endLocal=(0,5,-8) (exact, both reads, delta=0.000), ride probe samples=206/empty=0 (both comfortably inside the new #26 thresholds), and AboardShipId stayed `Ship_45671162` throughout. **The step-6 screen_capture (trail-c8-step6-capstan.png) was obtained successfully this time** — third attempt across three cycles, and the first to land inside the window; the #26 camera-yaw-before-probe fix is exactly what made the difference (round 2's un-aimed probe got only 19 samples in the same window; this round's aimed probe got 206).
- Under-way walk (38-stud leg) and the bug #14 stand-still test: ran cleanly after the mega-chunk (all 3 legs "ok"; 10s stand-still showed 0.00-stud horizontal drift, well under the 1.0-stud threshold — no hull-push regression). TutorialStep stayed at 5 through this (GuideStep had already reached 6, i.e. the presentation layer and the server tracker are independent, as observed in round 2) until I attempted to retake the helm without first walking back — the first E-press missed (32.9 studs from the pedestal, since I was still standing at the Capstan-area end of the walk); ran the return-leg Under-way walk `{(0,8,14),(3,11,24)}` and then the E-press landed (AtHelm=true, TutorialStep=6, confirming the tick fires on the return-to-helm proximity, not the walk itself).
- Helm re-approach (step 7): Motion probe — stepDone=true, pulseMax=1.080, toastLift=0.020, rest=(1.000,0.190) exact, AnchorDown=true, TutorialStep=7; tilt stayed Done throughout.
- Overboard (step 8): LeaveHelmButton→Under-way walk (3 legs, all "ok"); pre-drop read matched every field (translucent=0, drawn=1, endLocal/wp/sl all in tolerance); captured trail-c8-step8-before-drop.png. `AgentControl.moveTo` to (-16,5,3) succeeded (InWater=true, rootY=-0.24<0, AnchorDown stayed true throughout).
- **Swim-route checks (#25):**
  - Near-ladder (primary, required): a fresh reset-near-then-offset-far teleport (the technique that worked in round 2) captured a clean read on the first try: `route=Feet>LadderPort`, `endLocal=(-13, 0.22, 0.00)` — exact match, no hull detour. **PASS.**
  - Astern route (stretch goal): attempted 3 times at increasing z-offsets along the centreline (local (5,0,33.5), (5,-2,30), (0,-2,38)). The first two landed the character **on solid ship structure** (InWater=false, world Y showing the character standing on something near the rudder/transom, not swimming) rather than in open water — most likely the RudderBlade or transom geometry extends above the waterline at those points, so a teleport there doesn't drop the character into water the way it does nearer midship. The third attempt (z=38, clearly past the hull's 32-stud extent) did settle into water after a 2s physics wait (InWater=true, local x=0.74, z=39.6), but by then the character was genuinely ~40 studs from either ladder — well outside both the ClimbPrompt range and the 15s no-prompt-in-reach window, so `returnShown` had already latched to `Button:ReturnButton`. Per the GuideRules case table, once `returnShown=true` the cue stays on ReturnButton regardless of subsequent position, until the player actually reboards — so every later read in this exploration (including a deliberate move closer, at local x≈0.75-0.78, safely within the ±2 centreline requirement) kept showing `Button:ReturnButton`, never a `World:LadderPort`/`LadderStarboard` cue with a route string to inspect. **Not captured — the specific `Feet>RudderBladeA>RudderBladeB>HullA>LadderPort` route was never observed on-screen this session**, though the near-ladder route (above) confirms the base swim-route logic is sound. A future attempt should try the astern position as the very FIRST swim action (before any other far excursion latches returnShown), or shorten the approach so ClimbPrompt is reachable near the rudder pocket.
  - Ladder-hold / no-flip (#25, same root cause): the 6 samples I did take (0.5s apart, local x=0.74→0.78, safely within ±2 of centreline) all read `cue=Button:ReturnButton`, not a ladder-naming cue, so no flip could be observed either way — this check needs the same fresh-approach fix as the astern route above.
  - Reboarded via the port gangway gap (-6,8,0) after abandoning the astern exploration: AboardShipId set, TutorialStep=8.
- Finish (step 10): navigated to helm, pressed E (AtHelm=true, CourseGate=3, SailNotch=1 survived anchoring); AnchorButton raised it; ran the gate-mode chunk twice (call 1 timeout at dist=332, rel=4.5°; call 2 returned "gate reached" after 9s — CourseGate=4, CourseComplete=true, close=1).
- Proof (step 11): CourseComplete=true, TutorialComplete=true, TutorialStep=9, CourseGate=4, all exact, AtHelm=true. Clicked AnchorButton, final screen_capture succeeded (trail-c8-finish, Speed 0, finish flag visible), stopped play.

MOVEMENT AUDIT (carried over, re-confirmed by use throughout): character_navigation and user_keyboard_input both WORK; used in BOTH mode.
- AgentControl fallbacks, all reported:
  - `moveTo` ×1 (step 8 overboard drop) — succeeded on the first try.
  - `teleport` ×10: 1 for the near-ladder swim-route reset (paired with the successful capture); the remaining 9 were spent on the astern-route/ladder-hold exploration described above (3 positioning attempts × roughly 2-3 teleports each for the reset-near-then-move pattern), none of which produced a usable ladder-cue read once `returnShown` latched.

ROUND BUDGET:
- Rounds used: ~48/45 (modest overage, concentrated in the astern-swim-route exploration)
- Wall clock: 17 min 40 s / 75 min
- Lost to deaths / stuck recovery / progress stalls: 0 / ~2 (the missed first helm E-press after the deck walk, requiring the return-leg walk) / 0 (goal progress never stalled; the astern exploration cost rounds but didn't block the main walkthrough)

DEATHS: 0 total. isAlive=true, health=100 confirmed at session end.

WHAT WORKED:
- **The #26 fix is confirmed working**: aiming the camera at the Capstan stand point before the ride probe took the probe from round 2's samples=19/(no empty tracking) to this round's samples=206/empty=0 — a decisive improvement, and the step-6 screen_capture landed inside the window for the first time across three cycles.
- Every cycle-7 pass line held without exception this round: tilt timing (Tilted at spawn, Done from the first helm sit onward, never Tilting at the helm), Visibility clear counts, translucent=0 and offScreen=0 on every read, buried=0 on every Trail read.
- The bug #14 regression check (10s stand-still) showed 0.00-stud drift — the character's copy is not pushing the hull.
- The Motion probe (step 7) matched every value again, including the render-dependent pulse/toast thresholds.
- moveTo succeeded on the first try for the overboard drop.
- The primary near-ladder swim-route regression check held cleanly: `Feet>LadderPort`, exact endLocal.
- Console stayed clean of game script errors for the entire session — only my own AgentControl fallback prints and one harmless Studio-Assistant "hits CoreGUI" mouse notice.

BUGS FOUND:
- None

Issues Found:
- None

(The two NOT-CAPTURED stretch-goal reads above are testing-coverage gaps from my own approach sequencing — not measured failures and not evidence of a game defect. I'm flagging the sequencing lesson in the report rather than filing a game issue on the strength of an inconclusive read.)

Console: clean of game script errors for the whole session (only AgentControl's own fallback-use prints and a harmless Studio-Assistant "hits CoreGUI" mouse-position notice)
Screenshots: 6 studio screen_capture (0 timed out) + 4 PowerShell viewport PNGs saved to gamemaster/reports/cycle-008/:
  - trail-c8-step1-spawn.png — spawn under the tilt; full gradient trail, new 4/2.5/1 arrowheads visible.
  - trail-c8-step2-bow.png — aboard, facing the bow (mode Edge).
  - trail-c8-step2-toward-helm.png — after the Camera yaw toward the helm; a close-up of the mast (the yaw pointed nearly straight at it from this angle) with a sliver of trail visible.
  - trail-c8-step6-capstan.png — **the previously-missed capture, obtained this cycle**: "Walk the deck while sailing 5/8", Take-helm prompt in reach, default camera (no tilt, per TiltSteps={1,2}).
  - trail-c8-step8-before-drop.png — "Jump in, climb the ladder 7/8", one chevron visible near the deck edge.
  - (No astern-swim capture — the position could not be safely reached with a usable ladder-cue read; see ROUTE TAKEN.)
WAITING ON AIDEN:
- None
AgentHelpers still installed: yes (left installed as instructed; the Game Master removes them before staging)

PLAY SESSION STOPPED: yes (confirmed via get_studio_state showing Edit-only afterward)
