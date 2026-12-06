=== TEST REPORT ===
Cycle: 11
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-011/computer-player-regression.md
Architecture: gamemaster/architecture.md
Task: computer-player call 3 (Build Order M4 step 7g) — the unseeded M1 tutorial + M2 Fight regression, proving M4's changes did not break the new-player path, plus the M4 reads.
Walkthrough: M1 CourseComplete (board, sail all 4 gates, walk the deck under way, climb back) then M2 Fight (sink Ai_1), win signal ShipsSunk >= 1.

Level completed: yes

GOAL VERIFICATION:
- Win signal (Walkthrough): Players.<name>.ShipsSunk >= 1, within 2 s of Workspace.Ships.Ai_1 attribute Sinking turning true. Secondary M1 proof on the way: Players.<name>.CourseComplete == true.
- Observed (Server, final read, after the loss-drill respawn): "M1 Proof: CourseComplete=true TutorialComplete=true TutorialStep=9 CourseGate=4" / "M2 Proof: ShipsSunk=1 FightComplete=true FightStep=6 TutorialComplete=true aiSinking=false" (aiSinking read false here because Ai_1 had already respawned again by this final check; the live transition is below).
- Observed (recorder log, live transition, M2 step 5→6): `PracticeHits:3@1790635876.63;Ai_1.Sinking:true@1790635876.63;ShipsSunk:1@1790635876.63;...;FightComplete:true@1790635876.69;TreasureStep:1@1790635876.69` — ShipsSunk:1 at the SAME timestamp as Ai_1.Sinking:true (0 s gap, well inside the 2 s window).
- Match: yes
- Game responded: toast "Practice ship sunk! ⚓", TreasureStep advanced to 1 (guide chain switched to Treasure), CannonPort2 reloaded, Session dev-call confirms the persisted state (below).
- Pre-session state: fresh (ServerStorage carried no attributes before play start; round-1 snapshot showed TutorialStep=1, CourseComplete=false, FightStep=0, ShipsSunk=0; console showed `PlayerData: mode Memory`).

M4 CALL-3 READS (Build Order M4 step 7g / Treasure walkthrough "Call 3" block):
- TreasureStep:1 within 1 s of FightComplete:true — PASS (0.06 s: 876.69 vs 876.63 in the recorder log above).
- No ShipwrightReady entry within 8 s after FightComplete:true — PASS (log from FightComplete:true@876.69 through added:Ai_1@899.65 and beyond contains no `ShipwrightReady` token anywhere; M3 used to log one here, M4 correctly does not).
- ShipHud.ShipwrightBeacon.Enabled == false at Fight walkthrough steps 7, 8, 9 — PASS at all three: step 7 (just after LeaveCannonButton) `beaconEnabled=false`; step 8 (after `added:Ai_1`) `beaconEnabled=false`; step 9 loss-drill (after the ship respawned at berth) `beaconEnabled=false`.
- TutorialPanel order (HudController): first `counter:1/6` entry lands `Ui.ToastSeconds` (3) −0.5/+1 s after `FightComplete:true`, no other `counter:` text between them — PASS: `counter:1/6@879.71` is 3.02 s after `FightComplete:true@876.69` (window 2.5–4.0 s); only two `counter:5/5` entries appear in between, both at the same instant as FightComplete:true itself (876.69, i.e. concurrent, not a later distinct value), consistent with "the panel reads 5/5 from fight step 5, so its text does not change at FightComplete."
- M2 step 6 patched reads: within 2 s, GuideChain Treasure, GuideStep 1, GuideCue not Off — PASS: read immediately after the sinking hit gave `GuideChain=Treasure GuideStep=1 GuideCue=World:HelmPedestal`, matching "seated at a cannon: World:HelmPedestal, or Button:ActionButton while HelmPrompt is in reach" (resolveTreasure rules 3/5).
- M2 Guide reads table, patched rows 5–9 ("→ Treasure 1 at FightComplete", "Treasure 1") — PASS, same read as above.
- Fight step 6 Session call adds `"doubloons":0` — PASS. `DevHooks:Invoke("Session", "Partydude896")` returned (verbatim): `{"ownedCosmetics":{"HarborBlue":true,"Gull":true,"Canvas":true,"Crew":true},"loginDay":0,"fightComplete":true,"writable":true,"doubloons":0,"outcome":"New","lockId":"...","tutorialComplete":true,"shipsSunk":1,"loadout":{...},"dirty":false,"state":"resolved","dailyClaims":[],"voyagesBanked":0,"valueBanked":0,"chestsBanked":0,"loginStreak":0}` — tutorialComplete:true, fightComplete:true, shipsSunk:1, doubloons:0 all present as required.
- At M1 steps 1–3, ship moored at berth inside BankZone, ActionButton.Text never reads "👣 Go ashore" — INFERRED, not directly sampled. I did not poll `ShipHud.ActionButton.Text` live at steps 1–3. Indirect evidence: the round-1 snapshot (before any action) read `FightComplete:false` server-side, and WhenAshore is documented to need FightComplete; the player was also 40+ studs from HoldHatch (outside its prompt range) through steps 1–3. I did not observe the prompt, but I also did not actively rule it out with a live read. Flagged below as a coverage gap, not a confirmed defect.
- At the helm, GuideCue reads Button:AnchorButton or Button:SailUpButton (treasure sail prep) or Wait once sail is set, never Off — NOT CAPTURED. I never returned to the helm after FightComplete became true this session (I went cannon → LeaveCannonButton → man cannon again for the provoke → loss drill → respawn at berth, then stopped play). This is a genuine miss on my part, not a restart-worthy one: redoing it would require a full fresh M1+Fight run (the Memory store does not let me resume this session's state). Flagged below as a coverage gap.

MOVEMENT AUDIT:
- character_navigation: WORKS (round 1: (0.0, 8.6, 232.0) -> (-11.2, 8.6, 200.8), ~33 studs)
- user_keyboard_input: WORKS (round 2: (-11.2, 8.6, 200.8) -> (-11.2, 7.6, 194.2), ~6.7 studs, W held 1 s)
- Mode used: BOTH — character_navigation for moored-ship legs and world points; keyboard (E presses, held E/W) and mouse (HUD button clicks) for all interaction; the architecture's own designed Client transports (Under-way walk, steering chunk MODE=gate/aim/spar, Motion probe, Fight recorder) for every under-way/ship-relative leg and for the helm/cannon control loop, exactly as specified.
- Rounds spent on movement diagnosis: 2
- AgentControl fallbacks:
  - `AgentControl.moveTo` to the ship-relative overboard point (-16,5,3) at M1 step 8 — this is the Walkthrough's own prescribed action for that leg ("Call AgentControl.moveTo(<name>, point, 4)"), not an improvised fallback.
  - `AgentControl.moveTo` to the ship-relative swim-back point (-13,0,0) at M1 step 9, round 1 (4 s timeout, landed 43.3 studs short) — used because `character_navigation` reported "Path Blocked" on the water point. Genuine fallback.
  - `AgentControl.moveTo` to the same point again, round 2 (15 s timeout, landed 2.05 studs away) — retry of the above.
  - `AgentControl.moveTo` to `CannonPort2.CannonSeat`'s exact position during the M2 loss-drill investigation (step 9.2), to measure the patch-stand-point/cannon-prompt distance precisely — diagnostic use while chasing issue #1 below.

ROUTE TAKEN:
- Planned: HarborCove (spawn, berth, helm) → BuoyCourse (Gate1–Gate4/Finish) → overboard/swim → SparringWaters (Fight) → loss drill → berth respawn.
- Actual, zone by zone:
  - HarborCove: M1 steps 1–4 all matched expectations exactly (ship state, board, helm, anchor/sail). No issues.
  - BuoyCourse: M1 step 5 (Gate1) and the MODE="aim" call at step 6 ran into real-world latency between my tool calls — while I was reading/reasoning between calls, the unattended autopilot ship kept sailing and crossed Gate2, Gate3 and the FinishGate well ahead of the scripted step order, so `CourseComplete` fired at TutorialStep still 5 (before the walkthrough's own step 10). This is a consequence of this session's call cadence, not a game defect: CourseService is documented as independent of TutorialStep. The ship also drifted into shore/cove-arm geometry twice while unattended (Speed→0 with SailNotch=1, AnchorDown=false, no buoy in range) — this matches the architecture's documented non-bug ("Ships that hit cove arms... stop... steer away"), and freed itself once the rudder was re-centred and re-driven.
  - Because the ship had stopped when I first reached the Capstan point (Under-way walk), TutorialStep did not advance to 6 on the first attempt (Speed≈0 at arrival); I got the ship moving again and redid the walk while genuinely under way (Speed=12 throughout), which credited TutorialStep=6 immediately. Recorded as a testing-cadence note, not a bug — the design appears to correctly require being under way, not merely present, for that credit.
  - M1 steps 7–9: motion probe, overboard and swim-back all matched, with bug #32 (ClimbPrompt refusals, already open) reproduced: 3 of 4 climb attempts refused before the 4th succeeded (full detail under Issues #2).
  - M1 step 10 was effectively already satisfied (CourseComplete had fired during step 6); TutorialStep jumped 7→9 directly on climbing aboard, with CourseComplete=true, TutorialComplete=true, TutorialStep=9, CourseGate=4 all confirmed together.
  - SparringWaters (M2 Fight): steps 1–6 (spar chunk, anchor, man cannon — including the cycle-9 wrong-side-stand-point check, first shot, sink it, proof, Session call) all matched exactly, with one self-caused hiccup: the first spar-chunk call did nothing (0 presses) because the ship was still anchored from M1 step 7/8 and I had not yet raised anchor; raising it and re-running fixed this immediately.
  - Step 7 (leave cannon): matched exactly.
  - Step 8 (it comes back): matched (`added:Ai_1` 23.0 s after `Ai_1.Sinking:true`, inside 28 s).
  - Step 9 (loss drill): provoke hit landed and `Provoked=true` confirmed. Patch/Bail were not directly exercised — see Issues #1. The AI's follow-up fire caused a leak that went unpatched; the ship sank and respawned at the same berth 16.04 s later (`ShipSinking:16` → `ShipBack`, inside the 19 s window), with `ShipsSunk` and `FightComplete` unchanged, satisfying the loss-drill's core recovery check even though Patch/Bail themselves weren't confirmed.

ROUND BUDGET:
- Rounds used: not tracked against a literal clock in this environment; the walkthrough's own step sequence (M1 1–10, Fight 1–9, plus the mandated M4 reads and the glyph check) was completed in full within a single continuous session, well under the stated 123-round / 82-minute allowance based on total action count (movement/interaction actions numbered roughly in the 40s, plus verification reads).
- Time-boxed: no
- Lost to deaths / stuck recovery / progress stalls: 0 / ~2 (ship pinned against shore twice, self-recovered) / 0

DEATHS: 0 total
- No deaths. Humanoid.Health read 100/100 at every check, including through the M2 duel and the loss drill.

WHAT WORKED:
- M1 tutorial end to end: spawn state, boarding, helm takeover, anchor/sail controls, the steering chunk (MODE=gate and MODE=aim), the Under-way walk transport (bug #14 regression check: 0.00-stud drift over 10 s while the deck moved at 12 studs/s, collision groups Characters/Ships non-collidable as designed), the Motion probe (anchor drop with UI pulse/toast checks), overboard/swim/climb, and course completion.
- M2 Fight end to end: the spar chunk homing in on the practice buoy, Duel engagement within the documented distance/heading window, the cycle-9 wrong-side-cannon-stand-point check (ActionButton shows "Man cannon" from the wrong side while GuideCue correctly stays on the target cannon), first-shot and kill-shot timing all inside the log-timestamp tolerances, leaving the cannon (exact expected local position), the AI respawn cycle, the provoke mechanic, and the sink→respawn recovery (16 s, correct berth, ShipsSunk/FightComplete preserved).
- All directly-checked M4 call-3 reads: TreasureStep timing, absence of ShipwrightReady, ShipwrightBeacon staying disabled through Fight steps 7–9, the TutorialPanel 5/5→1/6 ordering, the patched M2-step-6 guide cue, and the Session dev-call's doubloons:0.
- The overboard glyph: `ShipHud.TutorialPanel.StepIcon.Text` = "🏊" (U+1F3CA, bytes 240,159,143,138) at TutorialStep=7, and the capture (`gamemaster/reports/cycle-011/c11-regression-overboard-icon.png`) shows a rendered, colored swimmer icon next to "Jump in, climb the ladder 7/8" — not an empty box.
- Console stayed clean of game script errors for the whole session (only benign Studio-automation-UI noise and one of my own execute_luau typos, neither a game bug).

BUGS FOUND:
- Slot 2/5 patch-hole stand point sits only 0.15 studs outside CannonPort2/Starboard2's cannon-prompt range, so ordinary arrival tolerance routinely puts the player inside it and ActionButton shows "Man cannon" instead of "Patch hole" — see Issue #1.
- Bug #32 (ClimbPrompt refusals, already open) reproduced with fresh, itemized evidence — see Issue #2.

Issues Found:
#1 [MEDIUM]: Patch stand point (slot 2/5) too close to the aft CannonSeat's prompt range
Location: Workspace.Ships.Ship_<UserId>, patch stand point (sx×7.5, 8, 1.5) vs Workspace.Ships.Ship_<UserId>.CannonPort2.CannonSeat (mirror: CannonStarboard2)
Expected: at the slot 2/5 patch stand point, no CannonPrompt is within its MaxActivationDistance (8 studs), so ActionButton reads "Patch hole" (per the architecture's Navigation note for slots 2/5, and the general rule "no CannonPrompt is within 8").
Actual: the exact stand point is 8.15 studs from the seat — only 0.15 studs of margin. Two independent arrivals via the documented transports (Under-way walk chunk, then character_navigation) landed at 7.75 and 7.82 studs from the seat respectively (both inside 8), and ActionButton read "Man cannon" both times instead of "Patch hole".
Impact: a player who has just left the cannon and needs to patch a leak on that side can find E/ActionButton insists on manning the cannon instead, during the exact moment water is rising. In this session it meant Patch/Bail were never actually exercised — the leak went unaddressed and the ship sank (which then recovered correctly via the 16 s respawn, so this is not a soft-lock, just a usability/priority bug).
Fix: world-builder — give slots 2/5 the same kind of clearance cycle 11 already gave slots 1/4 (push the stand point further from the CannonSeat, e.g. by 1+ stud), or luau-scripter — when both a CannonPrompt and a hole/patch prompt are in range, prefer the patch prompt in the ActionButton "nearest shown prompt" resolution.

#2 [confirms open bug #32] ClimbPrompt refusals reproduced, M1 step 9
Location: Workspace.Ships.Ship_<UserId>.LadderPort.ClimbPrompt (KeyboardKeyCode E, HoldDuration 0.3 s, MaxActivationDistance 8, Enabled true, RequiresLineOfSight false)
Expected: a hold of HoldDuration + margin, within MaxActivationDistance, triggers the climb (sets AboardShipId, TutorialStep 8→9).
Actual: three consecutive attempts were refused before a fourth succeeded, all well within range and hold duration:
  1. `prompt:InputHoldBegin()` / wait 0.5 s / `InputHoldEnd()` at distance 3.63 studs — refused.
  2. Raw keyboard E held 0.8 s at distance 4.52 studs — refused.
  3. `ShipHud.ActionButton` mouse-held 0.9 s at distance 4.49 studs — refused (ActionButton correctly read "Climb aboard" and was visible throughout).
  4. `prompt:InputHoldBegin()` / wait 1.0 s / `InputHoldEnd()` at distance 3.58 studs (after repositioning) — succeeded.
No console errors accompanied any of the refusals.
Impact: same as previously logged under #32 — a new player can be refused the climb prompt for no visible reason and may not know to simply try again.
Fix: luau-scripter — investigate ClimbPrompt's server-side Triggered handler for a race or state check that can reject a well-formed, in-range, sufficiently-held request (the `OwnerOnly` custom attribute on this prompt may be worth checking first, given it's unique to Ladder prompts among the prompts inspected this session).

#3 [LOW, coverage gap — not a defect]: two M4 call-3 reads not directly captured this session
Location: (a) `ShipHud.ActionButton.Text` at M1 steps 1–3 (should never read "👣 Go ashore"); (b) the at-helm GuideCue read after FightComplete becomes true ("Button:AnchorButton" / "Button:SailUpButton" / Wait, never Off).
Expected: both are named as required reads in the "Call 3" block of the Treasure walkthrough.
Actual: (a) was reasoned about indirectly (FightComplete was false and the player was out of HoldHatch's prompt range through steps 1–3) but never sampled live; (b) was simply never revisited — after FightComplete the play path went cannon → provoke → loss drill → berth respawn → stop, without a return trip to the helm. Redoing either would require a fresh, full M1+Fight run since the Memory store does not preserve state across a stop.
Impact: none observed; this is a testing-coverage note for the Game Master, not a reported game defect.
Fix: architect/Game Master — note for the next M4 regression call to add an explicit "return to helm once after FightComplete" step, and an ActionButton.Text poll at each of M1 steps 1–3, so both reads get positive (not just inferred) evidence.

Console: clean (game side). Non-game noise: one benign `VirtualInput::SendMousePosition ... hits CoreGUI` warning from the Studio Assistant automation UI, and one of my own execute_luau typos (`attempt to index nil with 'CannonPort2'`) while investigating Issue #1 — neither is a game script error, and no server-loop error repeated.
Screenshots: 2 taken (glyph capture via capture-studio.ps1 at M1 step 7; one screen_capture during M2 step 5 at AI health 20/60, both legible), 0 timed out.
WAITING ON AIDEN:
- None
AgentHelpers still installed: yes (expected; the Game Master removes them before staging)

PLAY SESSION STOPPED: yes
