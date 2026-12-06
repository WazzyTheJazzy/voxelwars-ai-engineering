=== CYCLE 18 PATCHES R3 ===

### Q1 — M12: a caller in safe water and a carrier in safe water both read `refused zone` (F1)
<<<<<<< FIND
A carrier whose root is inside one is a `zone` miss (StealRules.splashMiss).
=======
A carrier whose root is inside one is a `zone` miss (StealRules.splashMiss). Both cases read `splash.last="refused zone"` in the DevHooks Steal read, so the read cannot tell them apart. Both refuse and nothing moves. SP1b drills only the caller-on-apron case.
>>>>>>> REPLACE

### Q2 — R5 comment: a target inside MIN_FLAT is in the cone and its facing is never read (F11)
<<<<<<< FIND
a target closer than MIN_FLAT is in the cone; a NaN position or facing always misses.
=======
a target closer than MIN_FLAT is in the cone (facing unread); otherwise a NaN position or facing always misses.
>>>>>>> REPLACE

### Q3 — S20c anchor: close the parenthesis (F10)
<<<<<<< FIND
"unknown op"`, add:
=======
"unknown op"`), add:
>>>>>>> REPLACE

### Q4 — Step 0f: the expected template read matches the r3 verifier's run (F5)
<<<<<<< FIND
The cycle-18 survey read HullBody_Voxel057 and HullBody_Voxel060 at y 4.0..5.0, and MainYard at y 37.0..39.0.
=======
The cycle-18 verifier read (r3) returned: HullBody_Voxel006 and _Voxel008 at y-4.0..1.0, _Voxel025 and _Voxel027 at y1.0..4.0, and _Voxel057 and _Voxel060 at y4.0..5.0, each listed once per query point (three times), plus MainYard at y37.0..39.0 once. Duplicates and lower hull voxels are expected.
>>>>>>> REPLACE

### Q5 — Test 5: accept the ui-designer's final ShieldFill height (F9)
<<<<<<< FIND
The three new trees match the UI Brief: names
=======
The three new trees match the UI Brief, or the ui-designer's reported step-4b values where the UI Brief gives it the final say (ShieldFill's height): names
>>>>>>> REPLACE

### Q6 — SP3 VOID: re-run from ShieldEnd, and cover the `-1004` in SP7 (F3)
<<<<<<< FIND
Re-run from SpawnRival. After a re-run, every later rival name and key in SP is one higher (Rival_n+1, key -100(n+1)), and SP6's `-1004` becomes the far rival's key.
=======
Re-run from `DH("ShieldEnd", "<name>", "own")`, because the VOID RaidMe's shield is still running, then SpawnRival. After a re-run, every later rival name and key in SP is one higher (Rival_n+1, key -100(n+1)), and the `-1004` in SP6 and SP7 becomes the far rival's key.
>>>>>>> REPLACE

### Q7 — SP6 stow: check you are aboard before the drop (F4)
<<<<<<< FIND
- when `cargo.carrying.since` ≥ 4, Client Cargo_Drop from the same spot → within 1 s `Carrying=false`, `own.cargo=2`, and a `cargo.rack` row with `stolenFrom=-1004`.
=======
- when `cargo.carrying.since` ≥ 4 and `lp:GetAttribute("AboardShipId")` equals your ship's ShipId (read it first; if it does not, wait 1 s and read again, for up to 5 s), Client Cargo_Drop from the same spot → within 1 s `Carrying=false`, `own.cargo=2`, and a `cargo.rack` row with `stolenFrom=-1004`. If it still differs after 5 s, do not drop. Stop the SP drills and report SP6 and SP7 as VOID (test environment), never as a FAIL of `own.cargo=2`.
>>>>>>> REPLACE

### Q8 — Step-8 amend of M5g: mark the cycle-17 "#7" clause as done (F6)
<<<<<<< FIND
L0's M5c2 precondition is met once cycle 18 is staged. Analytics
=======
L0's M5c2 precondition is met once cycle 18 is staged. #7 was RESOLVED 2026-10-07 ('cannons only damage ships'), so the cycle-17 'Answer #7' clause is done, and #6 is still not needed (the splash is cargo-only). Analytics
>>>>>>> REPLACE

### Q9 — SC step 8: what to do after the Render retry (F8)
<<<<<<< FIND
With RenderStepped 0, do not click. Report it as a test-environment note (never a player miss), wait 5 s and re-run the snippet once.
=======
With RenderStepped 0, do not click. Report it as a test-environment note (never a player miss), wait 5 s and re-run the snippet once. If the retry reads > 0, click (or press F) in that same round. If it still reads 0, stop and report step 8 as VOID (test environment).
>>>>>>> REPLACE

### Q10 — SC Abort: a Render read of 0 twice (F8)
<<<<<<< FIND
- any console error names StealView, StealService or CargoService.
=======
- any console error names StealView, StealService or CargoService;
- step 8's Render snippet reads 0 twice (report VOID, never a player miss).
>>>>>>> REPLACE

### Q11 — L14 Setup: C's ship stays outside the margin for the splash too (F2)
<<<<<<< FIND
(C's ship too, when C takes the bank step)
=======
(C's ship too, whenever C takes the bank or the splash step)
>>>>>>> REPLACE

### Q12 — L14 splash: which account is free depends on who took the bank step (F2)
<<<<<<< FIND
It needs a fresh grab from A, after A's 5-min shield ends. C can do it as soon as the shield ends; B can do it 15 min after B's last grab from A (the pair lock).
=======
It needs a fresh grab from A, made after A's current 5-min shield ends, by an account whose last grab from A is at least 15 min old (the pair lock, Steal.RepeatVictimLockSeconds 900). If B took the bank step, C can do it as soon as that shield ends. If C took the bank step, C is locked for 15 min after its bank grab, so B does it once 15 min have passed since B's first grab.
>>>>>>> REPLACE

### Q13 — L14 Record: evidence for a grace cue (F7)
<<<<<<< FIND
whether a sunk player understood the respawn grace without a badge.
=======
whether a sunk player understood the respawn grace without a badge;
      - whether anyone fired at a ship in its respawn grace and read it as "my shots do nothing" (no feedback for up to Steal.RespawnGraceSeconds). This decides whether a cue is needed.
>>>>>>> REPLACE

=== DECISION SUMMARY R3 ===
I have no Studio access. F5's survey output is taken from the verifier's quoted Edit read. Everything else I checked against architecture.patched2.md (lines 1489, 5134, 7415-7442, 7896-7929, 8292, 20133, 20237, 20300-20369, 20397, 23373-23386, 23487-23509).
1. FOLD (option 1, doc only, Q1): confirmed. Line 7897 sets "refused zone" for the caller, and splashMiss returns "zone" for a carrier, which the search branch turns into "refused " .. "zone". Both refuse and nothing moves, and no drill needs to tell them apart. I did not pick option 2 because a new result string in round 3 would ripple into StealService, the DevHooks reads and SP1b for no behaviour gain.
2. FOLD (Q11, Q12): the timeline holds. If C banks at t0+300, C is locked until t0+1200 while the shield ends at t0+600, so sending C at the shield end is a dead hold. The Setup line also left out C's splash step.
3. FOLD (Q6): confirmed. SP5 already runs ShieldEnd own before SpawnRival for this reason, and the splash keeps the shield (SP4: "the shield stays"). SP7 at line 20368 reads "-1004".
4. FOLD (Q7), plus a fallback the verifier left out: if the aboard check still fails after 5 s, SP6 and SP7 are VOID instead of the drill stalling.
5. FOLD (Q4), on the verifier's quoted read. The pass rule is unchanged.
6. FOLD (Q8): the step-8 amend now says the cycle-17 "Answer #7" clause is done, so the plan of record no longer asks for an answer Aiden gave on 2026-10-07.
7. FOLD (Q13): line 1489 hands the cue decision to L14, but L14 had no line collecting that evidence.
8. FOLD (Q9, Q10).
9. FOLD (Q5): line 7008 gives the ui-designer the final ShieldFill height, so Test 5 has to accept its reported step-4b value.
10. FOLD (Q3): cosmetic. The FIND anchors on the unique `"unknown op"`, add:` so the tab inside the code span stays untouched.
11. FOLD (Q2): confirmed at lines 7431-7432. The `distance < MIN_FLAT` return comes before callerLook is read.
None of these patches touches PlayerSchema, the Balance values, the remote surface, the content label or the dark switch.

=== WAITING ON AIDEN ===
- None (no new gate. #7 is resolved; the existing cycle-17/18 entries carry forward unchanged)

PATCHES COMPLETE