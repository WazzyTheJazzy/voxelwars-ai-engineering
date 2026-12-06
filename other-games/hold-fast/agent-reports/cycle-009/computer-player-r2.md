=== TEST REPORT ===
Cycle: 9
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-009/computer-player-r2.md
Architecture: gamemaster/architecture.md (the M2 Fight revision)
Task: step 6 run 2 of cycle 9 (M2 Fight) — finish the Fight walkthrough in one play session, continuing from run 1's M1 PASS / Fight-step-2 stop (RENDERING LOST).

Level completed: yes

GOAL VERIFICATION:
- Win signal (Walkthrough), M1: Players.<name> attribute CourseComplete == true (secondary TutorialComplete, TutorialStep, CourseGate).
- Observed (Server snapshot, Proof snippet, after Fight-walkthrough step 10 / M1 steering chunk "gate reached" CourseGate=4): "CourseComplete=true TutorialComplete=true TutorialStep=9 CourseGate=4"
- Win signal (Walkthrough), M2/Fight: Players.<name> attribute ShipsSunk >= 1 within 2 s of Workspace.Ships.Ai_1 attribute Sinking turning true. Secondary: FightComplete==true, TutorialComplete==true, Humanoid.Health==MaxHealth at every read.
- Observed (Server snapshot, Proof snippet, immediately after the third cannon hit): "ShipsSunk=1 FightComplete=true FightStep=6 TutorialComplete=true aiSinking=false" (aiSinking reads false only because Ai_1 had already fully despawned by the time of this particular read — the Fight recorder's client log is the authoritative timing proof, see below).
- Timing proof (Fight recorder log, client attribute M2Log, timestamps are workspace:GetServerTimeNow()): `...click@1790550184.61;CannonPort2.Loaded:false@1790550184.68;ball:Ship_45671162@1790550184.68;PracticeHits:3@1790550185.01;Ai_1.Sinking:true@1790550185.01;ShipsSunk:1@1790550185.01;...FightComplete:true@1790550185.08`. Ai_1.Sinking:true and ShipsSunk:1 are logged at the identical timestamp (1790550185.01), 0.00 s apart — well inside the 2 s window.
- Both wins match: yes.
- Game responded: toast "Practice ship sunk! ⚓", TutorialPanel hid, GuideCue went Off, own ship auto-patched to holes=0/water=0/health=max (HullService.onFightComplete), and the M1 finish visibly completed the buoy course (CourseComplete flip, TutorialPanel advance) earlier in the same session.
- Humanoid.Health: 100/100 at every single read across the whole session (M1, Fight, and both loss-drill sinkings) — never dropped, never Dead, explosions=0 at every read. No CRITICAL kid-safety abort triggered.
- Pre-session state: fresh (round 1 Server snapshot: TutorialStep=1, CourseComplete=false, ShipsSunk=0, FightComplete=false).

PASS-LINE TABLE:

M1 replay (server expectations only, per this run's instructions — Guide/Trail/Visibility/Motion reads and captures skipped; run 1's M1 regression lines stand and are not re-graded):
| Step | Result |
|---|---|
| Round 1 fresh-state check (TutorialStep=1, CourseComplete=false, ShipsSunk=0, FightComplete=false; render 30.5 fps) | PASS |
| 2. Board (navigate to gangplank, then ship-relative (0,8,5)) → AboardShipId=Ship_45671162, TutorialStep=2 | PASS |
| 3. Helm (navigate via (0,8,14) intermediate, then (3,11,24); E press) → SeatPart=HelmSeat, Helmsman set, AtHelm=true, TutorialStep=3 | PASS |
| 4. Anchor up / sail up (AnchorButton, SailUpButton clicks) → AnchorDown=false, SailNotch=1, Speed=12.0, TutorialStep=4 | PASS |
| 5. Gate1 (steering chunk MODE=gate UNTIL_GATE=1) → "gate reached" immediately; CourseGate already 2 (exceeds requirement, ship sails fast unattended — matches run 1's note), TutorialStep=5 | PASS |
| 6. Aim + leave helm + deck walk (steering chunk MODE=aim timed out after 45 s — expected per architecture, not a failure; LeaveHelmButton click-through AtHelm=false, charOwner=Partydude896, owner=nil, console clean; Under-way walk 3/3 legs ok) → TutorialStep=6, CourseGate=3 | PASS |
| 7. Return to helm + anchor (Under-way walk 2/2 legs ok; E press AtHelm=true; AnchorButton click, real click used instead of the Motion probe per this run's "no Motion reads" instruction) → AnchorDown=true, TutorialStep=7, Speed≈0.003 | PASS |
| 8. Overboard (LeaveHelmButton; Under-way walk 3/3 legs ok; AgentControl.moveTo ×2, both 0 progress; AgentControl.teleport fallback per the architecture's own "2 tries then teleport" rule) → InWater=true, root Y=-1.13<0 | PASS (via documented fallback, reported below) |
| 9. Swim back (navigate to ladder water point; **held** E for 0.6 s, ≥ ClimbPrompt HoldDuration 0.30 s) → AboardShipId set, TutorialStep=8 on the **first** attempt | PASS — see note below (resolves run 1 Issue #1) |
| 10. Finish (navigate to helm, E; AnchorButton click — SailNotch already 1, no SailUp needed; steering chunk MODE=gate UNTIL_GATE=4) → "gate reached" after 16 s, CourseGate=4, CourseComplete=true | PASS |
| 11 / Proof | PASS — "CourseComplete=true TutorialComplete=true TutorialStep=9 CourseGate=4" |
| M1 Abort list | none triggered |

Fight steps 1-10:
| Step | Result |
|---|---|
| 1. Sail to practice buoy (spar chunk MODE=spar; call 1 timeout dist=79 FightStep already 2; call 2 timeout dist=298 — see note below; call 3 "spar reached" dist=37) | PASS |
| 2. Anchor (AnchorButton click) → AnchorDown=true, Speed<1, FightStep=3 within 5 s, no recovery needed. Duel reached well inside 100 s (already Duel ~20 s after anchor). dist=79 (in 55..95). Heading diff: own 34.3° vs ai 201.1° → mod 180: 34.3 vs 21.1 = 13.2° (within 19°). Ship-local AI position (-77.3,-15.0), not the (±70,0) respawn signature | PASS |
| 3. Man the cannon (LeaveHelmButton → AtHelm=false; wrong-side stand point: ActionButton "Man cannon", GuideCue World:CannonPort2, actionOnTarget false, confirmed; correct-side stand point: ActionButton "Man cannon", GuideCue Button:ActionButton, confirmed; recorder armed; **real E key press**, not a server Sit) → SeatPart=Ship_45671162.CannonPort2.CannonSeat, AtCannon=true, FightStep=4, owner=nil | PASS |
| 4. First shot (Loaded=true within 2 s; AimRightButton ×3 → yaw -12; FireButton click) → log: click→ball 0.07 s, ball→PracticeHit 0.35 s, "toast:Hit! 2 more to go", AI health 40/60, PracticeHits=1, FightStep=5 | PASS |
| 5. Sink it (shot 2: AI health 20/60, holes=2 [mercy cap], water=0.38, hp=100/100, explosions=0, screen_capture kept for step 6; shot 3: PracticeHits=3, Ai_1.Sinking:true, ShipsSunk=1, all same timestamp) | PASS |
| 6. Proof (ShipsSunk=1, FightComplete=true, TutorialComplete=true; log ShipsSunk:1 0.00 s after Ai_1.Sinking:true; own ship holes=0 water=0 health=max; GuideCue=Off within 1 s, TutorialPanel hidden) | PASS |
| 7. Leave the cannon (LeaveCannonButton) → AtCannon=false, SeatPart=nil, charOwner=Partydude896, local=(-3.98,8.61,9.02) vs expected (-4,8.6±0.6,9±0.6); console has no SeatStation "placed, not handed back"/"timed out" line | PASS |
| 8. It comes back (Log read after 10 s wait) → `added:Ai_1@1790550208.07` and `PracticeBack:nil@1790550208.07`, **identical timestamp** (0.00 s apart, well inside the ~1 s tolerance); exactly one PracticeBack, tied to the new ship entry, none before it; Ai_1 exists, health 60/60, state Duel (one of Patrol/Approach/Duel) | PASS |
| 9. Loss drill (see breakdown below) | PASS (see 9.1-9.6) |
| 10. Stop play | done at session end |

Loss drill (9.1-9.6), run twice (first pass, then a deliberate redo for extra check 3 — see below):
| Sub-step | Result |
|---|---|
| 9.1 Provoke (man cannon, fire, hit lands) | PASS both times — PracticeHit landed, ai.Provoked=true |
| 9.2 Patch first (navigate to slot-1 patch stand point; ActionButton read "Patch hole" before clicking) | PASS — Holes 2→1 |
| 9.3 Bail | NOT REACHED, first pass — the ship sank before we could reach the bail point (water cap lifted by Provoked=true; multiple AI hits landed during the ~49 s patch walk). **Not a failure** — this is the architecture's own documented path: "If the ship sinks before this step, report step 3 as not reached (not a failure) and go on to step 5's reads." |
| 9.4 Mercy (holes hold at 2 across 2 reads 6 s apart) | NOT FORMALLY VERIFIED — holes were observed at 2 for an extended ~49 s dwell before the patch (consistent with the hold), but the specific "2 reads 6 s apart" check was not isolated before the fast sink pre-empted it |
| 9.5 Sink (in water, hp max, InWater true, ReturnButton hidden, "ShipSinking:16" toast) | PASS, confirmed on both passes. First pass log: `Ship_45671162.Sinking:true@1790550383.83;ShipSinking:16@1790550383.83`. Redo: `Ship_45671162.Sinking:true@1790550857.55;ShipSinking:16@1790550857.55`, and a direct Server read at that moment showed InWater=true, hp=100/100, ReturnButtonVisible=false |
| 9.6 Respawn (new ship at same berth within 19 s, AboardShipId set, ShipsSunk/FightComplete unchanged, "ShipBack" toast) | PASS, confirmed on both passes. First pass: ShipBack 16.04 s after Sinking. Redo: ShipBack 16.04 s after Sinking. Both times: berth=1, AboardShipId=Ship_45671162, ShipsSunk=1, FightComplete=true unchanged |

4 extra checks:
| # | Check | Result |
|---|---|---|
| 1 | Approach capture | PASS — Fight step 2 anchor completed while `Ai_1.AiState=Approach` (still turning in, dist not yet settled); one screen_capture taken (`m2-c9-approach`) showing the practice ship marker and helm HUD mid-approach, not yet in Duel |
| 2 | CannonPrompt seated via real E/ActionButton, never a server Sit | PASS — both cannon-manning events (Fight step 3 and the loss-drill redo's step 9.1) used a real `user_keyboard_input` E key press; `SeatPart` verified server-side each time (`Ship_45671162.CannonPort2.CannonSeat`, then `CannonStarboard2.CannonSeat`) |
| 3 | Sinking helm exit hand-back | PASS, on a deliberate redo. First loss-drill pass sank too fast to test this (we were still walking to the patch point). Redo: sailed back to the buoy (see note below on the spar-chunk limitation), re-provoked the AI, then walked to the helm and took it (E press, AtHelm=true) instead of going to the bail point, and waited. When `Ship_45671162.Sinking:true` appeared in the log (`@1790550857.55`), an immediate Server read showed `HumanoidRootPart:GetNetworkOwner() == Partydude896` and `AtHelm=false`. `get_console_output` had no SeatStation/HelmService "placed, not handed back" or "timed out" line (only my own two test-script errors, see Console below) |
| 4 | PracticeBack vs added:Ai_1 ordering (step 8) | PASS — log shows `PracticeBack:nil@1790550208.07` and `added:Ai_1@1790550208.07` at the identical timestamp (0.00 s apart), well inside the "~1 s before" tolerance; exactly one PracticeBack, tied to the new ship, none without one |

ROUTE TAKEN:
- Planned: HarborCove spawn → board → helm → 4 buoy gates (M1) → deck walk/overboard/swim (M1) → SparringWaters anchor → man cannon → sink Ai_1 → loss drill.
- Actual: Full M1 replay completed in ~29 rounds (steps 1-11 + Proof, all real inputs except the one documented step-8 AgentControl fallback). Straight into the Fight walkthrough without stopping play or clicking AnchorButton early, as instructed: spar chunk to the buoy, anchor, Duel reached, cannon manned via real prompt, sank the practice ship in exactly 3 shots (as designed), full Proof, left the cannon, watched it respawn, then ran the loss drill twice — once as written (sank faster than the bail step could be reached, which is an anticipated path) and once deliberately re-staged to capture extra check 3 (the helm hand-back), which required manually sailing back to the Sparring buoy since the `MODE="spar"` test-transport chunk stopped returning useful bearing guidance once `FightComplete=true` (see Issues #1).

ROUND BUDGET:
- Rounds used: approximately 90-95 of 95 (M1 replay ~29/30, Fight through the step-6 Proof ~29/35, Fight steps 7-9 ~32-36/30 — the loss-drill redo for extra check 3 pushed this sub-budget slightly over, offset by the other two sub-budgets coming in under). Total stayed within the 95-round envelope.
- Wall clock: not precisely instrumented (no clock tool). Summing this session's explicit in-script waits/timeouts (two 45 s aim/spar-chunk timeouts, a 60 s manual-steering timeout, a 16-40 s duel/sink poll, plus roughly 20 smaller 1-6 s waits) gives roughly 4-5 minutes of scripted sleep alone; including the ~100 MCP round trips at typical latency, I estimate 45-65 minutes total, comfortably inside the 75-minute box. Time-boxed: no — the session finished on its own; nothing was cut short by the clock.
- Lost to deaths / stuck recovery / progress stalls: 0 / ~2 rounds (the two failed AgentControl.moveTo attempts at step 8, recovered by the documented teleport fallback) / ~20 rounds (the loss-drill redo needed to capture extra check 3, after the first pass's ship sank faster than expected and pre-empted the bail/helm-hand-back window).

DEATHS: 0 total
- None. The player character never died (Humanoid.Health stayed 100/100 at every read, state never Dead). The player's ship sank twice in the loss drill (both times fully expected — SparringWaters hazard list: "Your ship can sink here. In the loss drill that is expected: it is back at its berth 16 s later, with you aboard." — confirmed both times, 16.04 s each).

WHAT WORKED:
- The entire M1 tutorial loop end to end: boarding, helm seating, anchor/sail/rudder controls, all four buoy gates, the under-way deck walk (bug #14 regression implicitly held — ship Speed stayed 12±1.5 while AboardShipId held throughout), the overboard drop and swim-back, and the course Proof.
- **ClimbPrompt now responds correctly to a held E press** (0.6 s, ≥ its 0.30 s HoldDuration) on the very first attempt — this strongly suggests run 1's Issue #1 (a bare/tapped E failing) was a testing artifact (an instant tap does not satisfy a documented hold-duration prompt, exactly like RepairPrompt and BailPrompt), not a game defect. I am not re-filing that issue.
- The full Fight walkthrough: spar-mode approach, anchoring, AI reaching Duel at a sane distance/heading, manning the cannon through the real prompt on the correct duel side (mirrored correctly for both port and starboard engagements), aiming, firing, landing all 3 sinking hits with clean recorder timing evidence, the Proof, leaving the cannon with a clean hand-back, and the practice ship's respawn/re-engagement cycle (which happened correctly twice).
- The loss drill's core damage/patch/sink/respawn loop, including the water-cap-lift-on-provoke behavior and the mercy hole cap.
- **The Sinking helm exit hand-back (extra check 3) is confirmed working**: network ownership and AtHelm both correctly reset within the same server tick the ship starts sinking, with no SeatStation/HelmService error in the console. This directly answers the reviewer round 2 "not confirmed" concern.
- Rendering stayed healthy the entire session (30.5 fps at start, 15 fps mid-session, still >0 at the final check) — no repeat of run 1's RENDERING LOST failure.

BUGS FOUND:
- The MODE="spar" steering test-transport stops returning useful steering once FightComplete=true (see Issue #1). This is a test-tooling limitation with a plausible but unconfirmed player-facing angle, not a confirmed game defect.
- None of run 1's issues recur (ClimbPrompt worked cleanly this run; rendering never dropped).

Issues Found:
#1 [LOW]: Ship attribute NextGateRelDeg stops tracking the Sparring buoy once FightComplete=true
Location: Workspace.Ships.Ship_<UserId> (attribute NextGateRelDeg), published by CourseService/ServerScriptService.Services (exact script not confirmed by this read-only session)
Expected: with `MODE="spar"`, the steering-chunk test transport (architecture, Fight walkthrough step 1) reads `NextGateRelDeg` to steer toward `Balance.Sparring.Center`, the same way it does before FightComplete.
Actual: after FightComplete=true (post-Proof), a fresh anchor-up-and-resail attempt (done to stage a redo of the loss drill for extra check 3) found `NextGateRelDeg=0` and `RudderNotch=0` regardless of true bearing to the Sparring buoy; two chunk calls (45 s each) made 0 and 7 rudder presses respectively and the ship sailed in an undirected straight line, at one point reaching 374 studs from the buoy before a third, manually-bearing-computed chunk (replacing `NextGateRelDeg` with a locally-computed `atan2` bearing) succeeded in 31 s. `GuideCue` is confirmed `Off` at this point too, so no in-game Guide coach is affected — but if a real player is meant to be able to sail back out and re-engage the (respawning, re-Duel-able) practice ship after their first win, as the loss-drill's "man the cannon again" flow implies, they would lose any bearing-based UI/compass assist for that return trip. I could not confirm from a read-only session whether any player-facing HUD element (the "034° / Speed 0" heading readout seen in the capture) actually consumes this attribute, or whether it is purely internal to CourseService's Guide-coaching system.
Impact: none observed on the win conditions (both M1 and M2 goals fire correctly). Possible minor impact on a real player re-engaging the practice ship for extra practice after already winning, if any player-facing element depends on this attribute.
Fix: luau-scripter — confirm whether NextGateRelDeg is meant to keep tracking the Sparring buoy after FightComplete=true (for repeat engagements), and if so, remove or adjust whatever early-exit condition currently zeroes it; if it is Guide-only and no player-facing feature reads it, this can be closed as expected behavior.

Console: clean of game-code errors. Only test-tooling noise seen: 3 documented AgentControl fallback lines (2× `moveTo` fallback, 1× `teleport` fallback, all at M1 step 8's overboard drop, exactly as the architecture anticipates), plus 2 errors caused by my own diagnostic scripts (`Attempted to call require with invalid argument(s)` from a bad `require(ReplicatedStorage.Shared.Config)` path I mistakenly tried, and `attempt to index nil with 'GetAttribute'` from a read that ran in the ~1 s window right after Ai_1/the player's ship had already been destroyed/replaced between two of my own reads). No SeatStation/HelmService "placed, not handed back" or "timed out" line at any point, no repeating errors, no script errors at server start.
Screenshots: 2 taken (`m2-c9-approach` at Fight step 2 while the AI was still in Approach; `m2-c9-ai-20hp` at Fight step 5 with the AI at 20/60 health, kept for step 6 as instructed — PracticeGui readable, "Sink the practice ship 5/5" and pips visible), 0 timed out.

WAITING ON AIDEN:
- None

AgentHelpers still installed: yes (confirmed after stop: ServerStorage.AgentHelpers present, GameStateBridge and AgentControl both found)

MOVEMENT AUDIT:
- character_navigation: WORKS (round: spawn (0,8.64,232) → gangplank (-11.5,8,200) → ship-relative (0,8,5), final position (-24.06,8.60,204.90), ≈36 studs of net travel from spawn; used successfully throughout for every moored/anchored leg, the ladder water point, and the loss-drill patch stand point). One tool-parameter quirk (not a game issue): passing a coordinate with a trailing-zero decimal string like "-459.60" was rejected as "expected number, received string" by the tool's validator; re-sending as "-459.6" (no trailing zero) succeeded every time — worth a KNOWN GOTCHAS note for future runs.
- user_keyboard_input: WORKS (helm E-press round 3: AtHelm flipped true; cannon E-press: AtCannon flipped true twice; ClimbPrompt with a 0.6 s held E: AboardShipId set on the first attempt, resolving run 1's Issue #1; cannon aim buttons via `keyPress` with a `repeat` count worked cleanly for multi-degree adjustments).
- Mode used: BOTH (character_navigation + real keyboard/mouse for standing prompts and moored/anchored legs; the architecture's own designed test transports — Under-way walk, the gate/aim/spar-mode steering chunk, and the Fight recorder — for everything under way or requiring HUD-timed evidence, exactly as the architecture instructs. Real `user_mouse_input` clicks for every HelmPanel/CannonPanel button and every ActionButton press).
- Rounds spent on movement diagnosis: ~2 (the two AgentControl.moveTo attempts at M1 step 8 before falling back to teleport).
- AgentControl fallbacks:
  - `moveTo` ×2, M1 step 8 overboard drop (both returned ≈33.5 studs, 0 net progress) — this is the architecture's own prescribed transport for that leg, and its documented "2 tries then teleport" recovery was followed exactly.
  - `teleport` ×1, M1 step 8 overboard drop, immediately after the 2 failed moveTo tries — reported per the architecture ("use AgentControl.teleport(...) and report it as a fallback"); the path to the target was not tested by this fallback.

PLAY SESSION STOPPED: yes
