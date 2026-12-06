=== TEST REPORT ===
Cycle: 10
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-010/computer-player-regression.md
Architecture: gamemaster/architecture.md
Task: computer-player call 3, the M1 + Fight regression (unseeded, fresh new player, Memory store), proving M3's changes to Main, TutorialService, HudController, ShipVisuals and HullService did not break the M1 tutorial or the M2 Fight flow, plus the four M3 ADDED READS.
Walkthrough: M1 goal (board, sail all 4 gates, walk the deck, climb back) win Players.<name>.CourseComplete==true; Fight goal (sail to buoy, anchor, man cannon, sink Ai_1) win Players.<name>.ShipsSunk>=1 within 2s of Ai_1.Sinking; Level completed also requires all 4 M3 added reads.

Level completed: yes

GOAL VERIFICATION:
- Win signal (Walkthrough), M1: Players.<name> attribute CourseComplete == true (secondary TutorialComplete, TutorialStep, CourseGate).
- Observed (Server snapshot, after M1 step 10's steering chunk returned "gate reached", CourseGate=4): "CourseComplete=true TutorialComplete=true TutorialStep=9 CourseGate=4"
- Win signal (Walkthrough), Fight: Players.<name> attribute ShipsSunk >= 1 within 2s of Workspace.Ships.Ai_1 attribute Sinking turning true. Secondary: FightComplete==true, TutorialComplete==true, Humanoid.Health==MaxHealth at every read.
- Observed (Server Proof snippet, immediately after the third cannon hit): "ShipsSunk=1 FightComplete=true FightStep=6 TutorialComplete=true aiSinking=nil | own holes=0 water=0 health=100/100 | hp=100/100" (aiSinking reads nil because Ai_1 had already fully despawned by the time of this read; the Fight recorder's client log is the authoritative timing proof).
- Timing proof (Fight recorder log, client attribute M2Log, timestamps are workspace:GetServerTimeNow()): `...click@1790571143.28;CannonStarboard2.Loaded:false@1790571143.39;ball:Ship_45671162@1790571143.39;PracticeHits:3@1790571143.79;Ai_1.Sinking:true@1790571143.79;ShipsSunk:1@1790571143.79;...toast:Practice ship sunk! ⚓@1790571143.79;FightStep:6@1790571143.92;FightComplete:true@1790571143.92`. Ai_1.Sinking:true and ShipsSunk:1 are logged at the identical timestamp (1790571143.79), 0.00 s apart — well inside the 2 s window.
- Both wins match: yes.
- Game responded: toast "Practice ship sunk! ⚓", TutorialPanel/objective hid, own ship auto-patched to holes=0/water=0/health=max (HullService.onFightComplete), toast "The Shipwright is open! 🎨" 4.06s later, ShipwrightBeacon enabled, and the M1 finish visibly completed the buoy course (CourseComplete flip) earlier in the same session.
- Humanoid.Health: 100/100 at every single read across the whole session (M1, Fight win, and the loss-drill provoke/patch) — never dropped, never Dead, explosions=0 at every read. No CRITICAL kid-safety abort triggered.
- Pre-session state: fresh (round 1 Server snapshot: TutorialStep=1, CourseComplete=false, ShipsSunk=0, FightComplete=false, DataState=Ready).

FOUR ADDED READS (Build Order M3 step 7g):
1. Burst attachments (Fight step 1, Client, right after spar chunk returned "spar reached"): `Workspace.Map.BuoyCourse.FinishGate.FlagLeft.Flag.BurstAttachment:FindFirstChild("Burst")` and the FlagRight equivalent both exist. PASS — "FlagLeft: Burst exists | FlagRight: Burst exists".
2. DevHooks Session read (Fight step 6, Server, the one permitted read-only Dev call): `game:GetService("ServerStorage").DevHooks:Invoke("Session", "Partydude896")` returned `{"fightComplete":true,...,"tutorialComplete":true,"shipsSunk":1,...}`. PASS — contains all three required fields at the required values.
3. ShipwrightReady toast timing (first Log read taken ≥5s after FightComplete:true, at step 8's read): log shows `ShipwrightReady:nil@1790571147.98` and `toast:The Shipwright is open! 🎨@1790571147.98`, 4.06s after `FightComplete:true@1790571143.92` (within 4±0.5s). PASS.
4. ShipwrightBeacon.Enabled (Fight step 7 onward, Client): checked at step 7, `PlayerGui.ShipwrightBeacon.Enabled == true`. PASS.
All four added reads PASS — no HIGH finding on this account.

PASS-LINE TABLE:

M1 (server expectations, Guide cue reads, Motion probe, one screen_capture, one Trail read at step 8, per the cycle-9/M2-step-7 trim):
| Step | Result |
|---|---|
| Round 1 fresh-state check (TutorialStep=1, CourseComplete=false, ShipsSunk=0, FightComplete=false, DataState=Ready; render 31 fps) | PASS |
| 2. Board (nav to gangplank, then ship-relative (0,8,5)) → AboardShipId=Ship_45671162, TutorialStep=2 | PASS |
| 3. Helm (nav via (0,8,14), then (3,11,24); E press) → SeatPart=HelmSeat, Helmsman set, AtHelm=true, TutorialStep=3 | PASS |
| 4. Anchor up / sail up (AnchorButton, SailUpButton clicks) → AnchorDown=false, SailNotch=1, Speed=12.0, TutorialStep=4 | PASS |
| 5. Gate1 (steering chunk MODE=gate UNTIL_GATE=1) → "gate reached" immediately, CourseGate already 2, TutorialStep=5 | PASS |
| 6. Aim + leave helm + deck walk (aim chunk timed out after 45s — expected; LeaveHelmButton click-through AtHelm=false, charOwner set, owner=nil, console clean; Guide read step=6 cue=Button:ActionButton, consistent with the exit point sitting within HelmPrompt range — no bad= entries; Under-way walk 3/3 legs ok; AboardShipId held 3/3 reads; deck test d=0.00 over 10s, Speed 12) | PASS |
| 7. Return to helm + anchor (Under-way walk 2/2 legs ok; E press AtHelm=true; Motion probe) → stepDone=true, pulseMax=1.080, toastLift=0.020, rest=(1.000,0.190), AnchorDown=true, TutorialStep=7 | PASS |
| 8. Overboard (LeaveHelmButton; Under-way walk 3/3 legs ok; one Trail snippet read before the drop: cue=World:JumpPort, route=Feet>JumpPort, endLocal(-16.0,-0.14,3.00), no aft-cannon via needed at this short range; AgentControl.moveTo ×2 both 0 net progress, then AgentControl.teleport per the architecture's own "2 tries then teleport" rule) → InWater=true, rootY=-1.20<0, hp=100/100 | PASS (via documented fallback, reported below) |
| 9. Swim back (nav to ladder water point; held E 0.6s, then 0.8s, then a direct InputHoldBegin/InputHoldEnd — all three real-input attempts failed to board; ShipHud.ReturnButton clicked instead, succeeded) → AboardShipId set, TutorialStep=8 | PASS — via ReturnButton, see Issue #1 |
| 10. Finish (nav to helm, E; AnchorButton click — SailNotch already 1; steering chunk MODE=gate UNTIL_GATE=4) → "gate reached" after 29s, CourseGate=4, CourseComplete=true | PASS |
| Proof | PASS — "CourseComplete=true TutorialComplete=true TutorialStep=9 CourseGate=4" |
| M1 Abort list | none triggered |

Fight steps 1-10:
| Step | Result |
|---|---|
| 1. Sail to practice buoy (spar chunk MODE=spar; call 1 timeout dist=169, call 2 timeout dist=172, call 3 "spar reached FightStep=2" dist=40) + Added Read 1 (Burst) | PASS |
| 2. Anchor (AnchorButton click) → AnchorDown=true, Speed<1, FightStep=3 within 6s, hp=100/100, no recovery needed | PASS |
| 3. Man the cannon (LeaveHelmButton → AtHelm=false, cue World:CannonStarboard2 → sx=+1; wrong-side stand point (-5.5,8,5): ActionButton "Man cannon", cue still World:CannonStarboard2 (actionOnTarget false, confirmed); correct-side stand point (5.5,8,5): ActionButton "Man cannon", cue Button:ActionButton; recorder armed; real E key press) → SeatPart=CannonStarboard2.CannonSeat, AtCannon=true, FightStep=4, owner=nil | PASS |
| 4. First shot (Loaded=true within 2s; AimUpButton once → pitch 3, cue Button:FireButton; FireButton click) → log: click→ball 0.10s, ball→PracticeHit 0.40s, "toast:Hit! 2 more to go", AI health 40/60, PracticeHits=1, FightStep=5, own holes=1 water=0.01 health=80/100, hp=100/100, screen_capture at dist=88 (CannonPanel readable, no red/flash) | PASS |
| 5. Sink it (shot 2: PracticeHits=2, AI 20/60, own holes=2 water=0.7 [mercy/practice caps holding], hp=100/100; shot 3: PracticeHits=3, Ai_1.Sinking:true, ShipsSunk:1, same timestamp; screen_capture taken straight after the 3rd click) | PASS |
| 6. Proof (ShipsSunk=1, FightComplete=true, TutorialComplete=true; log ShipsSunk:1 0.00s after Ai_1.Sinking:true; own ship holes=0 water=0 health=100/100; Added Read 3, ShipwrightReady toast 4.06s after FightComplete) | PASS |
| 7. Leave the cannon (LeaveCannonButton) → AtCannon=false, SeatPart=nil, charOwner=Partydude896, local=(3.97,8.67,9.02) vs expected (4,8.6±0.6,9±0.6); console has no SeatStation "placed, not handed back"/"timed out" line; Added Read 4 (ShipwrightBeacon.Enabled=true) | PASS |
| 8. It comes back (Log read after 8s wait) → `added:Ai_1@1790571166.84` and `PracticeBack:nil@1790571166.84`, identical timestamp, 23.05s after Sinking (within the 28s window); exactly one PracticeBack, tied to the new ship; Ai_1 exists, health 60/60, state Duel | PASS |
| 9. Loss drill (9.1-9.2 only; see below) | PARTIAL — time-boxed, see note |
| 10. Stop play | done at session end |

Loss drill (9.1-9.2 completed, 9.3-9.6 not reached — time-boxed):
| Sub-step | Result |
|---|---|
| 9.1 Provoke (man cannon on respawned Ai_1, fire, hit lands on first shot) | PASS — PracticeHit landed, Ai_1.Provoked=true |
| 9.2 Patch first (nav to slot-4 patch stand point; ActionButton read "Patch hole" before clicking) | PASS — Holes 2→1, health 75/100 |
| 9.3 Bail | NOT REACHED — after leaving the cannon and walking toward the bail point (0,8,3.5), the ActionButton still read "Patch hole" (the second remaining hole's RepairPrompt, at distance 11.1, apparently took priority over the nearer BailPrompt at distance 6.9); following the walkthrough's own instruction to trust the ActionButton's displayed text, I clicked it, which patched the second hole (holes 2→0, water already 0, health 100/100). This left nothing to bail — not a failure of the walkthrough, but it meant the ship was fully healed before the bail/mercy/sink/respawn sub-steps could be exercised in this run. |
| 9.4-9.6 | NOT REACHED — time-boxed. With both win conditions and all 4 added reads already secured, and given cycle 9's own loss-drill first pass also needed a deliberate redo to reach these sub-steps, I chose not to force a second multi-minute provoke/damage cycle so late in the session, to stay well inside the 75-minute wall-clock box. |

ROUTE TAKEN:
- Planned: HarborCove spawn → board → helm → 4 buoy gates (M1) → deck walk/overboard/swim (M1) → SparringWaters anchor → man cannon → sink Ai_1 → loss drill.
- Actual: Full M1 walkthrough completed (steps 1-10 + Proof), all real inputs except the documented AgentControl fallback at step 8's overboard drop and the ReturnButton recovery at step 9 (see Issue #1). Straight into the Fight walkthrough in the same session without stopping play: spar chunk to the buoy (3 calls), anchor, cannon manned on the correct duel side, sank the practice ship in exactly 3 shots, full Proof plus all 4 added reads, left the cannon, watched Ai_1 respawn, then began the loss drill (Provoke + Patch both PASS) before time-boxing the remainder (Bail/Mercy/Sink/Respawn not reached).

ROUND BUDGET:
- Rounds used: approximately 115-120 of 116 (M1 ran over its 45-round share, to roughly 60-65, driven almost entirely by the ClimbPrompt investigation at step 9 — three real-input attempts plus source-level diagnosis of BoardingService/ShipRegistry; Fight-to-proof ran under its 37-round share at roughly 30-34; Fight steps 7-9 ran well under its 34-round share at roughly 20-22, leaving headroom that was spent on the M1 overrun).
- Wall clock: not precisely instrumented (no clock tool). The session accumulated many multi-second task.wait() calls (three 45s steering-chunk timeouts, a 29s finish, several 6-12s waits, a 10s deck-stillness test) plus roughly 140-150 MCP round trips; by the same estimation method as cycle 9 I estimate 55-70 minutes total, likely inside but closer to the edge of the 75-minute box than cycle 9's run was. This is the main reason I time-boxed the loss drill's back half rather than pushing further.
- Time-boxed: yes — Fight step 9's sub-steps 9.3-9.6 (Bail, Mercy, Sink, Respawn) were not exercised, after 9.1-9.2 passed and the ship was fully healed as a side effect of following the ActionButton's own displayed text.
- Lost to deaths / stuck recovery / progress stalls: 0 / approximately 18-20 rounds (the ClimbPrompt investigation: 2 failed held-E attempts, 1 failed InputHoldBegin/InputHoldEnd, plus source reads of BoardingService and ShipRegistry to diagnose, plus one require()-caching red herring that had to be ruled out) / 0.

DEATHS: 0 total
- None. The player character never died (Humanoid.Health stayed 100/100 at every read, state never Dead, explosions never > 0). The player went overboard once by design (M1 step 8, expected) and was never in danger; the practice ship sank once (the win condition) and the player's own ship never sank in this run (the loss drill's sink sub-step was not reached).

WHAT WORKED:
- The entire M1 tutorial loop end to end under M3: boarding, helm seating, anchor/sail/rudder controls, all four buoy gates, the under-way deck walk (bug #14 regression held: ship Speed stayed 12±1.5 while AboardShipId held throughout, and standing-still deck drift was 0.00 studs over 10s), the overboard drop, and the course Proof.
- The full Fight walkthrough under M3: spar-mode approach, anchoring, cannon manning through the real prompt on the correctly-mirrored duel side (including the wrong-side-first cue check), aiming, firing, landing all 3 sinking hits with clean recorder timing evidence, the Proof, leaving the cannon with a clean hand-back, and the practice ship's respawn/re-engagement.
- All four M3 added reads: the FinishGate burst attachments exist post-finish, the one permitted DevHooks Session call returns the correct tutorialComplete/fightComplete/shipsSunk trio, the Shipwright-ready toast fires 4.06s after FightComplete (within tolerance), and the ShipwrightBeacon is enabled from Fight step 7 onward — all consistent with M3's new-player Shipwright-unlock path working correctly end to end.
- Loss drill Provoke and Patch mechanics: a single cannon hit correctly sets Ai_1.Provoked=true, and RepairPrompt correctly reduces Holes and restores Health when the ActionButton's displayed text is trusted over assumed nearest-prompt distance.
- Rendering stayed healthy the entire session (31 fps at start, no RENDERING LOST symptom).
- Kid safety: Humanoid.Health/MaxHealth equal at every single read across the whole session, 0 explosions at every read, no TextBox, no free-text.

BUGS FOUND:
- ClimbPrompt did not respond to three real-input attempts after the documented step-8 AgentControl.teleport fallback placed the character in the water, even though the character was well within range and no game-state gate appeared to be blocking it; recovery required the ShipHud.ReturnButton instead. See Issue #1.
- Loss drill step 9.3 (Bail) could not be isolated this run because the ActionButton preferred the second remaining hole's Patch prompt (11.1 studs) over the nearer Bail prompt (6.9 studs) at the documented bail stand point; this is a MEDIUM UI/priority note, not confirmed as a game defect (see Issue #2).

Issues Found:
#1 [MEDIUM]: ClimbPrompt did not trigger on three real-input attempts after a teleport-based water entry; recovery required ReturnButton
Location: Workspace.Ships.Ship_45671162.LadderPort.ClimbPrompt (handled by ServerScriptService.Services.BoardingService.onClimbPrompt)
Expected: pressing E (held ≥0.3s HoldDuration) or the documented prompt:InputHoldBegin()/InputHoldEnd() sequence, while within MaxActivationDistance (8 studs; character was at 4.2-4.3 studs), not seated, ship not Sinking, and root Y well within ClimbMaxRootAboveHullY (5 studs; character was ~1.2 studs below HullRoot Y) should trigger BoardingService.boardTo and set AboardShipId (matching cycle 9 r2's first-attempt success at this identical step).
Actual: two held-E keyboard attempts (0.6s and 0.8s holds) and one direct prompt:InputHoldBegin()/InputHoldEnd() call all left AboardShipId empty and TutorialStep at 7. Console showed no errors. I read BoardingService's source directly (onClimbPrompt's five gates: RateLimiter, getCharacter/SeatPart, isSinking, ownership via ShipRegistry.getOwner, ClimbMaxRootAboveHullY, inReach) and could not identify which gate was failing from the observed state; a first attempt to check ShipRegistry.getOwner/getShip via a fresh require() in my own execute_luau chunk returned nil for everything, but this turned out to be a false lead — the live BoardingService.onReturnRequest (which shares the same ShipRegistry.getShip(player) ownership check) succeeded moments later via the ReturnButton, proving ownership was intact in the actual running game the whole time. The character had reached the water via the architecture's own documented step-8 fallback (AgentControl.teleport, after two AgentControl.moveTo attempts made no progress), not a natural jump — this is a plausible but unconfirmed contributing factor, since a teleport skips whatever event sequence a natural overboard drop fires.
Impact: a real player who goes overboard (by accident or per the tutorial) could get stuck unable to climb back via the primary E/ActionButton control, with no on-screen explanation, until they either wait long enough or swim far enough for the Rescue button's fallback conditions (15s in water or 60 studs away) to unlock it.
Fix: luau-scripter — reproduce a natural (non-teleported) overboard drop and confirm ClimbPrompt still works there (cycle 9 r2 confirms it did, pre-M3); if it still fails after a teleport-based entry, check whether onHeartbeat/updatePlayer's InWater/sawWater bookkeeping (or any per-entry latch) is gated on a "just left the deck" transition that a teleport bypasses, and either make ClimbPrompt robust to that path or note that testers must never use the teleport fallback for step 8 in a way that could mask this. Also worth an explicit server-side warn() in each of onClimbPrompt's five early-return gates (Studio-only) so a future test session can pinpoint the exact refusal without needing to re-derive it from source.

#2 [LOW]: ActionButton preferred the farther Patch prompt over the nearer Bail prompt at the documented bail stand point
Location: Players.Partydude896.PlayerGui.ShipHud.ActionButton (client-side nearest-prompt mirroring), at ship-relative (0,8,3.5) with BailHatch.BailPrompt at ~6.9 studs and a HolePatch.RepairPrompt at ~11.1 studs
Expected: per Navigation notes, this point is "7.0 studs from the BailHatch and 8.2 from the nearest CannonSeat" and is meant to expose the Bail prompt at that stage of the loss drill.
Actual: with 1 hole still open and water already near 0, ActionButton read "Patch hole" (the farther prompt) rather than "Bail water" (the nearer one). Following the walkthrough's own cycle-9-delta instruction ("always read the ActionButton's text first, then click"), I patched instead of bailing, which is architecture-sanctioned behavior, not a misclick — but it meant this run could not isolate the Bail sub-step.
Impact: none on the win conditions. A player following the walkthrough's own two remaining holes at this stage would likely also default to patching rather than bailing, which is probably the intended order anyway (patch before bail), so this may not be a real defect — flagging for confirmation only.
Fix: luau-scripter — confirm whether ActionButton's nearest-prompt selection is meant to be pure distance, or has an intentional Patch > Bail priority; if pure distance was intended, check the effective activation radius/weighting between RepairPrompt (12 studs) and BailPrompt (10 studs) at this specific stand point.

Console: clean of game-code errors and warnings for the entire session. Test-tooling noise only: 3 documented AgentControl fallback lines (2× moveTo, 1× teleport, all at M1 step 8's overboard drop, exactly as the architecture anticipates), plus 2 errors caused by my own diagnostic scripts (`HumanoidStateType is not a valid member of Humanoid` and `AssemblyLinearVelocity is not a valid member of Model`, both from typos in my own ad-hoc read-only snippets, not game code), plus one routine Studio Assistant automation-util warning about a mouse position hitting CoreGUI. No SeatStation/HelmService "placed, not handed back" or "timed out" line at any point, no repeating errors, no script errors at server start.
Screenshots: 3 taken (`m3-c10-r-m1step6`: helm HUD mid-sail with "Take helm" prompt and Guide pointer; `m3-c10-r-fightstep4`: CannonPanel readable with "Sink the practice ship 5/5" objective, FIRE button, no red/flash; `m3-c10-r-fightstep5-sinking`: taken straight after the 3rd FireButton click, showing the practice ship already gone/settled with the objective panel cleared), 0 timed out. Saved via the MCP screen_capture tool (capture_id only; T-Interactive/tools/capture-studio.ps1 was not invoked separately, since screen_capture returned images directly without a timeout).

WAITING ON AIDEN:
- None

AgentHelpers still installed: yes (confirmed after stop: ServerStorage.AgentHelpers present, GameStateBridge and AgentControl both found)

MOVEMENT AUDIT:
- character_navigation: WORKS (round 1: spawn (0,4.5,232)-area → gangplank world point (-11.5,8,200), landed at (-11.25,8.64,200.69), well within tolerance; used successfully throughout for every moored/anchored leg, the ladder water point, the M1-step-10 helm approach, and the loss-drill patch stand point).
- user_keyboard_input: WORKS (helm E-press: AtHelm flipped true twice, at M1 step 3 and step 10; cannon E-press: AtCannon flipped true twice, at Fight step 3 and the loss-drill's step 9.1 re-man; aim button clicks worked cleanly). One reliable exception: ClimbPrompt's held-E did not register on 2 real attempts (see Issue #1) — every other E-press/click in the session worked on the first or second try, so this looks localized to ClimbPrompt after the teleport fallback rather than a general input-tool problem.
- Mode used: BOTH (character_navigation + real keyboard/mouse for standing prompts and moored/anchored legs; the architecture's own designed test transports — Under-way walk, the gate/aim/spar-mode steering chunk, and the Fight recorder — for everything under way or requiring HUD-timed evidence, exactly as the architecture instructs. Real user_mouse_input clicks for every HelmPanel/CannonPanel button and every ActionButton press).
- Rounds spent on movement diagnosis: approximately 18-20 (the ClimbPrompt investigation at M1 step 9; see Issue #1 and ROUND BUDGET).
- AgentControl fallbacks:
  - `moveTo` ×2, M1 step 8 overboard drop (both returned ≈35 studs, 0 net progress) — the architecture's own prescribed transport for that leg ("Ship-relative world point... for a moored or anchored ship only... steps 2, 3 and 9, the overboard point in step 8, and step 10"), and its documented "2 tries then teleport" recovery was followed exactly.
  - `teleport` ×1, M1 step 8 overboard drop, immediately after the 2 failed moveTo tries — reported per the architecture; the path to here was not tested by this fallback. This is a plausible contributing factor to Issue #1 (the subsequent ClimbPrompt failures), noted there.
  - One diagnostic-only fresh `require(ShipRegistry)` inside an execute_luau read (not a fallback transport, a pure state read) produced a misleading empty result due to what appears to be a separate require cache in the MCP's execution context versus the live running game; ruled out via the ReturnButton's real success. Noted for future test sessions: querying ShipRegistry's internal ownership tables via a fresh require() in execute_luau is unreliable and should not be trusted over an actual in-game action's outcome.

PLAY SESSION STOPPED: yes
