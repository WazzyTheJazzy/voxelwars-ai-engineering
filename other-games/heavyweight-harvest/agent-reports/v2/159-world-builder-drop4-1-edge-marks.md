=== WORLD BUILT ===
Cycle: giant-pumpkin v2 drop 4.1, fix round 3, world part (world-builder; the playtester's report 154 issue #2, architecture decision 28)
Studio: 754e0097-1180-41ce-9fb8-d2eb8a5377c0 (place "Giant Pumpkin Weigh-Off", placeId 94361761899405, universe 10770294697)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/159-world-builder-drop4-1-edge-marks.md (absolute: C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\games\giant-pumpkin\reports\v2\159-world-builder-drop4-1-edge-marks.md)
Task: add an edge pair of FolkMarks (Kind "Walk") on each of the two field legs whose floor steps from the FieldPath slab (y 1.0) to the Terrain (y 0.02), X_B1 > X_V4 and X_V2a > X_V2b, through world/d41-90-install.luau; prove the new directed legs both ways in the open and Halloween dressings (table 2) and re-run the 0.5-stud feet-height check; report the four MarkIds, the new legs' numbers, the exact replacement chains of rosie, bert, trip_mabel, trip_fern and trip_theo, the d41-90 round trip against world/d4-1-baseline.json and FolkMark 83.
Other files written: 10 new chunk files in world/ (d41-165 to d41-174, every chunk this task sent to Studio, saved as run or with the difference said in its header) and edits to three tracked files: world/d41-90-install.luau (the four rows and header notes), world/d41-35-marks-data.luau (the four rows, header notes) and world/d41-91-roundtrip.luau (a header note). No script, no UI, no Map part and no capture was touched or made.

BUILD TYPE: detail (four FolkMark attachments added through the install; no Map part added)
LIGHTING: skipped (not this task; untouched: ClockTime 16.5, Brightness 2.2, six children, read at the end)

=====================================================================================================
AT A GLANCE (what the Game Master and the luau-scripter need first)
=====================================================================================================
- DONE, proved and left applied: FolkMark 83 (Walk 58, Gather 7, Home 4, Stop 9, Tend 5; 16 on Workspace.Terrain, 67 on Map floor parts). The four new marks are X_B1e, X_B1t, X_V2ae and X_V2at (section 1). The d41-90 round trip is EQUAL to world/d4-1-baseline.json (4,190 entries; run twice, section 7).
- ONE DEVIATION FROM THE ORDER, and why: the two t marks stand 1.03 and 1.02 studs beyond the slab's face, not about 0.5. I first installed them 0.5 stud on, as ordered: 10 of the 12 new legs passed in both dressings and the other two, X_V4 > X_B1t and X_V2b > X_V2at, FAILED the table-2 BODY test ("BODY FestivalField.BedWalk" / "FieldPath"). The BODY test is a 2 x 5 x 2 block (half width 1.0) lifted 0.6 above the HIGHER end of the leg, so a leg that ends on the Terrain nearer than 1.0 stud to a 1-stud step face puts the block into the slab's top 0.4 stud; d41-170 measured it (clear from 1.02 beyond the face on leg A, 1.00 on leg B). A leg the proof fails is "unproved" and cannot go into a route, so I moved the t marks out and re-ran everything; the curb step (e to t) is 1.08 and 1.03 studs (3 D 1.46 and 1.42, 0.29 s at the stroll speed) instead of 0.5. If you would rather have 0.5 and accept two BODY failures per dressing, two rows of the install change: X_B1t (94.96, -151.47) and X_V2at (94.49, -85) (section 3).
- PROOF (section 4): all 12 new directed legs pass every table-2 clause in the open and the Halloween dressings (planner Success at ratio 1.000 on every one, chord 0.00, BODY clear, INSIDE 0, decor 17.6 or more, SUBJECT clear); the soles clause holds on the 8 legs that are not curb steps (worst +0.004), and the 4 curb steps (e > t, t > e on each pair) are the exempt step: nearly their whole length (1.02 of 1.08 and 0.97 of 1.03 studs) is beyond 0.05, worst +0.966.
- THE FIX MEASURED WITH THE GAME'S OWN FUNCTION (section 5.3): FolkRules.compileRoute and poseAt, run over the installed marks for all nine routes, 6,000 poses each at 0.1 s: BEFORE (the routes as they stand in the place) the five changed routes hover up to +0.623 (rosie), +0.630 (bert), +0.783 (trip_fern), +0.809 (trip_theo) and +0.651 (trip_mabel), 30 to 34 poses each beyond 0.05, the same numbers as report 154 (0.62 and 0.75); AFTER (the chains below) 0 poses beyond 0.05 on all nine routes in both dressings, worst +0.004, and only the curb steps (6 poses, 0.57 to 0.58 s per round) are off the floor. Every route compiles at 5.00 studs/s; each slack drops by 0.1 to 0.2 s (rosie 425.0 to 424.8).
- FOR THE LUAU-SCRIPTER (section 6): the five routes get two inserted steps at each of their two edge crossings, all `kind = "walk"`; nothing else in Content.FolkRoutes changes (family, rosie_away, bert_away and board do not use these legs). The marks are in the place now, so the new chains compile as soon as they are pasted.
- NOT DONE, as agreed: no capture, no play session of mine (the luau-scripter's play sessions refused three of my Edit calls; I waited each out and never touched a lock or a Dev attribute that was not mine).

=====================================================================================================
1. THE FOUR NEW MARKS
=====================================================================================================
Each is an Attachment named Folk_<MarkId> on the floor under it (a ray from y 8, the Hub.People rigs excluded) or on Workspace.Terrain, tag FolkMark, attributes MarkId (string) and Kind ("Walk"), WorldCFrame = the feet and CFrame.Angles(0, rad(yaw), 0). Read back after the install (d41-168; the install's own apply also checks every mark against the table to 0.01 stud and 0.06 degree: "marks: already there (83, all as this file's table says)"):
| MarkId | Kind | x | z | feet y | yaw | on | floor under it | its leg |
|---|---|---|---|---|---|---|---|---|
| X_B1e | Walk | 94.83 | -150.99 | 1.00 | -15.5 | Map/FestivalField/BedWalk | BedWalk top 1.000 | X_B1 > X_V4 |
| X_B1t | Walk | 95.12 | -152.03 | 0.02 | -15.5 | Workspace.Terrain | Terrain 0.016 (the mark stands 0.004 above it, as every Terrain mark does) | X_B1 > X_V4 |
| X_V2ae | Walk | 93.99 | -85.00 | 1.00 | -90 | Map/FestivalField/FieldPath | FieldPath top 1.000 | X_V2a > X_V2b |
| X_V2at | Walk | 95.02 | -85.00 | 0.02 | -90 | Workspace.Terrain | Terrain 0.016 | X_V2a > X_V2b |
The real edges (d41-165, a ray down every 0.05 stud along each leg, bisected to 0.0005): the FieldPath is itself one slab (centre (90, 0.5, -104.5), size (8, 1, 93): x 86 to 94, z -151 to -58) and the BedWalk another (centre (138, 0.5, -147), size (104, 1, 8): x 86 to 190, z -151 to -143). Along X_B1 > X_V4 the floor drops from the BedWalk's top to the Terrain at (94.8333, -151.0), the BedWalk's south face, 3.10 studs from X_B1; along X_V2a > X_V2b it drops at (94.0, -85.0), the FieldPath's east face, 1.5 studs from X_V2a. (The playtester's points (94.9, 1.0, -151.1) and (94.1, 1.0, -85.0) are 0.1 stud past them.) Each e mark stands 0.01 stud inside its face so that the ray finds the slab; each stands within 0.0006 stud of the leg's straight line (the X_V2a pair exactly on it), and each carries the leg's yaw: -15.5 (the heading of X_B1 > X_V4 is -15.52) and -90 (X_V2a > X_V2b). The ids follow the order: "e" on the slab's edge, "t" on the Terrain.

=====================================================================================================
2. HOW THEY WERE INSTALLED (world/d41-90-install.luau, so that one undo still restores the baseline)
=====================================================================================================
- The file's MARKS table has 83 rows now (the four rows sit after X_B1 and after X_V2a, each with a comment; the header paragraph says why). The Studio session already held the module of report 145 (_G.D41Install, its code unchanged since), so the rows were loaded into the cached module's MARKS table in place (d41-167 first, d41-171 for the final t positions), each time after checking that the rows it replaced were exactly the file's other rows (79 rows unchanged and 4 added; then 81 unchanged and the two t marks changed). Then the round trip of d41-91 (undo, a whole-Map inventory of the undone world, apply) rebuilt the marks from the table: "marks: 83 FolkMark attachments (16 on Workspace.Terrain, 67 on Map floor parts)".
- d41-90's apply refuses with "run undo first" when marks exist that differ from the table, which is why the t marks could not be nudged in place: the second geometry went in by a second round trip (0.4 s with the world undone, no play session running).
- Apply and undo are unchanged otherwise; the undo still destroys every FolkMark, so one undo removes all 83.

=====================================================================================================
3. WHY THE t MARKS ARE 1.0 STUD AND MORE BEYOND THE FACE
=====================================================================================================
First install (t 0.5 stud beyond the face: X_B1t (94.96, -151.47), X_V2at (94.49, -85)), d41-169 first run, in "open" and in "halloween":
| Leg | Result |
|---|---|
| X_B1>X_B1e, X_B1e>X_B1t, X_B1t>X_V4, X_B1t>X_B1e, X_B1e>X_B1, X_V2a>X_V2ae, X_V2ae>X_V2at, X_V2at>X_V2b, X_V2at>X_V2ae, X_V2ae>X_V2a | PASS (10 of 12) |
| X_V4 > X_B1t | FAIL: BODY FestivalField.BedWalk |
| X_V2b > X_V2at | FAIL: BODY FestivalField.FieldPath |
Cause (d41-170): bodyHit is workspace:Blockcast of a 2 x 5 x 2 block, level at the HIGHER end of the leg + 0.6 (so its bottom is 0.6 above the higher floor), cast from the leg's start to its end. A leg that crosses the edge (e > t) is lifted to the slab (bottom 1.6) and passes; a leg that ends on the Terrain at t takes its lift from the Terrain (bottom 0.62, under the slab's top 1.0) and its block reaches 1.0 stud from t, while the face is 0.47 (0.49) from t, so the block stands 0.53 (0.51) stud inside the slab's footprint: a hit. The forward legs from t pass only because a Blockcast does not report a part it starts inside (issue #13 of report 145). Measured: how far beyond the face t has to be for the reverse leg to pass:
| t beyond the face | leg A (BedWalk face z -151) | leg B (FieldPath face x 94) |
|---|---|---|
| 0.50 | HIT | HIT |
| 0.80 | HIT | HIT |
| 0.95 | HIT | HIT |
| 1.00 | HIT (1.038 along the leg) | clear |
| 1.02 | clear | clear |
| 1.03 to 1.50 | clear | clear |
The final marks: X_B1t 1.03 beyond (z -152.03), X_V2at 1.02 beyond (x 95.02). The curb step e > t is then 1.080 studs flat (3 D 1.458) on A and 1.030 (3 D 1.422) on B, about 0.29 s at 5 studs per second. FolkRules measures a loop in 3 D studs, so each crossing adds 0.33 stud to a route (rosie, which crosses twice, 385.2 to 385.9 studs).
The alternative, if you prefer the 0.5 stud step: change the two rows to (94.96, -151.47) and (94.49, -85) and run the round trip; the table-2 result is then the first run's above.

=====================================================================================================
4. THE NEW LEGS - the proof (table 2's method, world/d41-169-edge-legs-proof.luau, second run)
=====================================================================================================
Method as in report 141 section 4: PLANNER Success with a ratio of 1.03 or less (the Trail agent: radius 2, height 5, cannot jump, spacing 4); LEG 30 studs or less; CROSSING chord rays at +1.5, +3 and +4.5 hit nothing (chord under 0.5); BODY a 2 x 5 x 2 Blockcast clear; INSIDE no end or waypoint inside a collidable part; DECOR no non-colliding decor within 1.5 studs; SUBJECT the 2D rule in the weigh-in shot. Each dressing is set with the install's dress(): "open" (1 piece parked, 1 shown) and "halloween" (7 parked, 13 shown); the field is shut in "preopen", so it is not run there; the world was put back to "preopen" (14 parked) after the run. Each direction is its own leg (the planner is directional).
| Leg | Len | Wps | Ratio | Chord | Body | Inside | Nearest decor | Result (open and halloween: the same) | Soles at 0.5 stud: worst feet minus floor |
|---|---|---|---|---|---|---|---|---|---|
| X_B1 > X_B1e | 3.10 | 2 | 1.000 | 0.00 | clear | 0 | 17.6 | PASS | +0.000 |
| X_B1e > X_B1t | 1.08 | 2 | 1.000 | 0.00 | clear | 0 | 19.0 | PASS (curb step) | exempt: +0.531 at 0.5 stud; +0.966 at 0.02 stud sampling |
| X_B1t > X_V4 | 5.16 | 3 | 1.000 | 0.00 | clear | 0 | 19.6 | PASS | +0.004 |
| X_V4 > X_B1t | 5.16 | 3 | 1.000 | 0.00 | clear | 0 | 19.6 | PASS | +0.004 |
| X_B1t > X_B1e | 1.08 | 2 | 1.000 | 0.00 | clear | 0 | 19.0 | PASS (curb step) | exempt: +0.912 at 1.0 stud; +0.966 fine |
| X_B1e > X_B1 | 3.10 | 2 | 1.000 | 0.00 | clear | 0 | 17.6 | PASS | +0.000 |
| X_V2a > X_V2ae | 1.49 | 2 | 1.000 | 0.00 | clear | 0 | 25.7 | PASS | +0.000 |
| X_V2ae > X_V2at | 1.03 | 2 | 1.000 | 0.00 | clear | 0 | 27.2 | PASS (curb step) | exempt: +0.509 at 0.5 stud; +0.966 fine |
| X_V2at > X_V2b | 5.98 | 3 | 1.000 | 0.00 | clear | 0 | 28.3 | PASS | +0.004 |
| X_V2b > X_V2at | 5.98 | 3 | 1.000 | 0.00 | clear | 0 | 28.3 | PASS | +0.004 |
| X_V2at > X_V2ae | 1.03 | 2 | 1.000 | 0.00 | clear | 0 | 27.2 | PASS (curb step) | exempt: +0.956 at 1.0 stud; +0.966 fine |
| X_V2ae > X_V2a | 1.49 | 2 | 1.000 | 0.00 | clear | 0 | 25.7 | PASS | +0.000 |
Totals: "open: 12 new legs run, 0 failing"; "halloween: 12 new legs run, 0 failing". The SUBJECT rule (the 2D rule in the weigh-in shot) passes: the legs are far from the shot. The curb steps (e > t and t > e on each pair) pass every clause except the soles clause they are exempt from. The four legs these replace (X_B1>X_V4, X_V4>X_B1, X_V2a>X_V2b, X_V2b>X_V2a, still proved in report 141) are no longer used by any route.

=====================================================================================================
5. THE FEET-HEIGHT CHECKS
=====================================================================================================
5.1 The 0.5-stud check on the legs (d41-169; the playtester's method: every 0.5 stud along a leg and at its end, the feet height FolkRules.poseAt draws (a straight 3 D interpolation between the two marks, read from the installed attachments) minus the first collidable surface a ray down finds; within 0.05 passes)
- The four old legs, for the record: X_B1>X_V4 worst +0.617 at 3.5 studs (17 of 20 samples beyond 0.05); X_V4>X_B1 +0.634 at 6.0 (17 of 20); X_V2a>X_V2b +0.754 at 2.0 (16 of 18); X_V2b>X_V2a +0.754 at 6.5 (16 of 18): report 154's four legs.
- The new legs: 8 of 12 within 0.05 (worst +0.004); the 4 curb steps are the exception (the e-t step above).
- All unique directed legs of the nine routes of Content.FolkRoutes with the five edge chains substituted in, plus the family child's four pair legs (C5>C6, C6>C5, C7>C8, C8>C7, which the playtester's 124 included): 132 legs (124 - 4 old + 12 new); in "open" and in "halloween": 128 within 0.05, 4 beyond, and the 4 are the curb steps (X_B1e>X_B1t +0.531 at 0.5, X_B1t>X_B1e +0.912 at 1.0, X_V2ae>X_V2at +0.509 at 0.5, X_V2at>X_V2ae +0.956 at 1.0).
5.2 The curb steps at 0.02-stud sampling (a 0.5-stud sampling of a leg about a stud long sees only four points of it): X_B1e>X_B1t 1.080 studs, worst +0.966 at 0.02 stud (the walker has just stepped off the slab's edge, its feet still 0.97 above the Terrain), 1.02 studs of it beyond 0.05; X_B1t>X_B1e the same, worst at 1.06 (the walker is 0.02 from the face, its feet 0.97 above the Terrain, about to land on the slab); X_V2ae>X_V2at and X_V2at>X_V2ae 1.030 studs, worst +0.966, 0.97 studs beyond 0.05. In play a crossing takes 0.29 s: the walker steps down or up a stud in a third of a second.
5.3 The fix measured with the game's own function (world/d41-174-pose-feet-check.luau): FolkRules.compileRoute and FolkRules.poseAt of the place, over the 83 installed marks, round 600 s sampled every 0.1 s (6,000 poses a route); the feet's floor the first collidable surface under each pose; the poses on a curb-step leg counted apart; the world dressed "open" and "halloween" as in section 4.
| Route | steps before -> after | studs (3 D) before -> after | slack before -> after | BEFORE: worst feet minus floor, poses beyond 0.05 | AFTER (both dressings): off the curb steps | on the curb steps |
|---|---|---|---|---|---|---|
| rosie | 27 -> 31 | 385.2 -> 385.9 | 425.0 s -> 424.8 s | +0.623 at round time 484.7 (94.9, -151.3), 33 | worst +0.004, 0 beyond 0.05 | 6 poses (0.58 s), worst sampled +0.744 |
| bert | 36 -> 40 | 525.6 -> 526.3 | 396.9 -> 396.7 | +0.630 at 483.4 (94.9, -151.3), 34 | +0.004, 0 | 6 poses (0.58 s), +0.962 |
| trip_fern | 43 -> 47 | 710.9 -> 711.5 | 363.8 -> 363.7 | +0.783 at 70.7 (94.2, -85.0), 30 | +0.004, 0 | 6 poses (0.57 s), +0.801 |
| trip_theo | 45 -> 49 | 756.9 -> 757.5 | 354.6 -> 354.5 | +0.809 at 464.4 (94.0, -85.0), 31 | +0.004, 0 | 6 poses (0.57 s), +0.954 |
| trip_mabel | 53 -> 57 | 897.2 -> 897.9 | 326.6 -> 326.4 | +0.651 at 452.2 (94.9, -151.1), 34 | +0.004, 0 | 6 poses (0.58 s), +0.922 |
| family, rosie_away, bert_away, board | unchanged | 532.3 / 190.0 / 137.2 / 71.8 | 347.5 / 460.0 / 472.6 / 491.6 | (not run) | worst +0.000, 0 beyond | none |
All nine routes compile with the new chains at 5.00 studs/s (Folk.StrollStudsPerSecond; Test 6: speed within the stroll range, slack 0 or more). The "worst +0.004" is the Terrain marks' y 0.02 against the Terrain surface 0.016.

=====================================================================================================
6. THE EXACT REPLACEMENT CHAINS (for Content.FolkRoutes)
=====================================================================================================
Each of the five routes gets, at each of its two edge crossings, two steps between the two marks it already has: on the way out `X_B1 [X_B1e X_B1t] X_V4` and on the way back `X_V4 [X_B1t X_B1e] X_B1` (rosie, bert, trip_mabel); `X_V2a [X_V2ae X_V2at] X_V2b` and back `X_V2b [X_V2at X_V2ae] X_V2a` (trip_fern, trip_theo). Every new step is `{ mark = "...", kind = "walk" }` with no act, pause or share. The chains below are what the substitution produced from the routes as they stand in the place (the step counts, 27 to 31, 36 to 40, 43 to 47, 45 to 49, 53 to 57, are the check); each is the whole loop, out and back, and each leg of it is proved:
- rosie (31 steps): C9 N6 N5 X_E1 X_E2 X_E3 X_G1 R1 R2 R3 R4 X_B1 X_B1e X_B1t X_V4 T4W X_V4 X_B1t X_B1e X_B1 R5 R6 R7 R8 X_G1 X_E3 X_E2 X_E1 N5 N6 C9
- bert (40 steps; C10 twice at the start is the anchor and its linger): C10 C10 X_Y2 N6 N5 X_E1 X_E2 X_E3 X_G1 R1 R2 R3 R4 X_B1 X_B1e X_B1t X_V4 X_V5a X_V5b X_B2 T5W X_B2 X_V5b X_V5a X_V4 X_B1t X_B1e X_B1 R5 R6 R7 R8 X_G1 X_E3 X_E2 X_E1 N5 N6 X_Y2 C10
- trip_fern (47 steps): H_FERN X_Y1 S5 S6 S7 X_N6C7c X_N6C7b X_N6C7 N8 N7 N6 X_Y2 X_E1 X_E2 X_E3 X_G1 R1 X_V2a X_V2ae X_V2at X_V2b X_V2c X_V2 T2R X_V2 X_V2c X_V2b X_V2at X_V2ae X_V2a R8 X_G1 X_E3 X_E2 X_E1 X_Y2 N6 N7 N8 X_N6C7 X_N6C7b X_N6C7c S7 S6 S5 X_Y1 H_FERN
- trip_theo (49 steps): H_THEO X_Y1 S5 S6 S7 X_N6C7c X_N6C7b X_N6C7 N8 N7 N6 X_Y2 X_E1 X_E2 X_E3 X_G1 R1 X_V2a X_V2ae X_V2at X_V2b X_V2c X_V2 X_V3 T3R X_V3 X_V2 X_V2c X_V2b X_V2at X_V2ae X_V2a R8 X_G1 X_E3 X_E2 X_E1 X_Y2 N6 N7 N8 X_N6C7 X_N6C7b X_N6C7c S7 S6 S5 X_Y1 H_THEO
- trip_mabel (57 steps): H_MABEL X_Y1 S5 S6 S7 X_N6C7c X_N6C7b X_N6C7 N8 N7 N6 X_Y2 X_E1 X_E2 X_E3 X_G1 R1 R2 R3 R4 X_B1 X_B1e X_B1t X_V4 X_V5a X_V5b X_B2 X_V6 T6R X_V6 X_B2 X_V5b X_V5a X_V4 X_B1t X_B1e X_B1 R5 R6 R7 R8 X_G1 X_E3 X_E2 X_E1 X_Y2 N6 N7 N8 X_N6C7 X_N6C7b X_N6C7c S7 S6 S5 X_Y1 H_MABEL
- unchanged (they use none of the four legs): family, rosie_away, bert_away, board.
Where to put them in the repo mirror's Content.luau (src-mirror/ReplicatedStorage/Shared/Config/Content.luau, the line numbers of the mirror at the time of writing; the place's copy may differ, so go by the marks around them): after the `X_B1` step at line 1843 (rosie), 1895 (bert) and 2070 (trip_mabel) insert
```
			{ mark = "X_B1e", kind = "walk" },
			{ mark = "X_B1t", kind = "walk" },
```
and after the `X_V4` step that comes just before the second `X_B1` (lines 1846, 1904 and 2081) insert
```
			{ mark = "X_B1t", kind = "walk" },
			{ mark = "X_B1e", kind = "walk" },
```
After the `X_V2a` step at line 1969 (trip_fern) and 2017 (trip_theo) insert
```
			{ mark = "X_V2ae", kind = "walk" },
			{ mark = "X_V2at", kind = "walk" },
```
and after the `X_V2b` step that comes just before the second `X_V2a` (lines 1976 and 2026) insert
```
			{ mark = "X_V2at", kind = "walk" },
			{ mark = "X_V2ae", kind = "walk" },
```
(Any `X_V4` at lines 1844, 1896 and 2071 and `X_B1` at 1847, 1905 and 2082 stay as they are; they are the neighbours.)

=====================================================================================================
7. THE ROUND TRIP, STATUS, COUNTS
=====================================================================================================
7.1 The round trip (world/d41-91-roundtrip.luau, one call: undo, a whole-Map inventory of the undone world, apply), run twice, once for each geometry; both pairs of pages compared with `node tools/d3-inventory.mjs compare world/d4-1-baseline.json`:
1. First geometry (t 0.5 stud beyond the face): UNDO "marks: 79 destroyed; People destroyed (8 children); LanternFaces destroyed (6 children); hats 6 Handle(s) false -> true; torsos 12 rows false -> true"; SNAPSHOT "undone: 4190 entries, 5 pages, layout Drop4"; APPLY "marks: 83 FolkMark attachments (16 on Workspace.Terrain, 67 on Map floor parts)"; 0.7 s. Compare: `baseline 4190 entries (2026-10-16T13:12:41Z, layout Drop4); current 4190 (2026-10-17T02:43:16Z, layout Drop4)` then `ROUND TRIP: EQUAL`, exit 0.
2. Final geometry (t 1.0 stud and more beyond): UNDO "marks: 83 destroyed; People destroyed (8 children); LanternFaces destroyed (6 children); hats 0 false -> true, 6 already true; torsos 12 rows false -> true"; SNAPSHOT "undone: 4190 entries, 5 pages, layout Drop4"; APPLY "torsos 12 rows true -> false; hats 6 Handle(s) true -> false; faces 6 copies; people 4 x 17 parts; marks: 83 FolkMark attachments (16 on Workspace.Terrain, 67 on Map floor parts)"; 0.4 s. Compare: `baseline 4190 entries (2026-10-16T13:12:41Z, layout Drop4); current 4190 (2026-10-17T02:51:39Z, layout Drop4)` then `ROUND TRIP: EQUAL`, exit 0.
7.2 The applied world against the baseline (d41-173, then the compare): "final: 4257 entries, 5 pages"; `ROUND TRIP: 67 difference(s) {"extra":67}`: the 67 are the Folk_ attachments under Map floor parts (65 of report 145 plus Folk_X_B1e under BedWalk and Folk_X_V2ae under FieldPath), 0 missing and 0 changed. The 16 attachments on Workspace.Terrain are outside Map.
7.3 Status after the last apply (the end of the task): torsos false/false on all six rigs; costume hat Handles false on all six (re-applied by d41-172 after the proofs' dressing cycles: the engine sets a Handle's CanCollide true when its hat comes off a rig, report 145 section 4; parked in ServerStorage the six had no effect on play meanwhile); Assets.People 4 templates with their costume hats, Assets.LanternFaces 6; FolkMark 83 tagged of 83 (Terrain 16: T2R T3R T4W T5W T6R X_B1t X_B2 X_V2 X_V2at X_V2b X_V2c X_V3 X_V4 X_V5a X_V5b X_V6; kinds Gather 7, Home 4, Stop 9, Tend 5, Walk 58), worst deviation 0.0000, problems []; Map 827 BaseParts, Hub 199, FairNpc 6; ServerStorage.SeasonParked 14 (the preopen dressing); Lighting 16.500 / 2.200, six children.
7.4 FolkMark: 83.

=====================================================================================================
8. VERIFICATION
=====================================================================================================
- Unanchored parts: none added (no part added); default-named instances: none (the instances this task made are four Folk_<MarkId> attachments).
- No Dev attribute left: ServerStorage, Workspace, ReplicatedStorage, Lighting, StarterGui, StarterPlayer and ServerScriptService carry none (d41-173 at os.time 1792206319); DevPlayLock none at that read; no WB* object in Workspace; no AgentHelpers; no stand-in or probe was made; one SpawnLocation (Map.Hub.SpawnLocation, enabled); Studio in Edit (running false). I took no lock and ran no play session: this task needed none.
- The luau-scripter was working in Studio at the same time, with play sessions under its own DevPlayLock (locks 1792205098, 1792205546, 1792205947); Studio refuses Edit calls while play runs, so three of my calls were refused ("Edit datamodel is not available in Play mode") and I waited each one out (the longest about 5 minutes) without touching its lock or Dev attributes. My writes were the two round trips (the world undone for 0.7 s and 0.4 s, in Edit, with no play running) and the proofs' dressing cycles (set and restored inside one call each).
- Interactive objects inside solid geometry: 0 (INSIDE 0 for every end and waypoint of the 12 new legs in both dressings; each mark's feet are the top of the floor a ray found).
- Chunk files: every call sent to Studio is saved in world/ as d41-165 to d41-174 or is a re-run of a saved file, with the differences said in the headers: d41-91 ran twice (header note), d41-168 twice (first and final geometry), d41-169 twice (the header gives the first run's result), d41-35 three times (draft rows, then the two geometries; the pasted text lacks the comment lines between the rows, said in its header), d41-166 and d41-167 were run for the first geometry only (their headers say so). d41-172 is the re-apply after the proofs.
- Nothing was saved or published; the HOLD FAST place and universe 10767863521 were not opened; no session was stopped that I had not started.

TOTAL PART COUNT: 827 / 880 (Map; 838 / 880 in the Halloween dressing; Hub 199; no part added: the marks are Attachments)
SPAWN: Map/Hub/SpawnLocation at (0, 1.5, 0), unchanged (the only SpawnLocation, enabled)

REMOVED: None

ROLLBACK:
- Studio: `return _G.D41Install.run("undo")` (or run world/d41-90-install.luau with MODE "undo") destroys all 83 marks with the rest of the install; the Map inventory then equals world/d4-1-baseline.json (proved twice, 7.1). To go back to the 79-mark world instead: undo, take the four rows (X_B1e, X_B1t, X_V2ae, X_V2at) out of the file's MARKS table (git revert of the edit to d41-90) and apply.
- Files: delete world/d41-165 to d41-174 and revert the edits to world/d41-35, d41-90 and d41-91, or revert the commit that adds them.
- Lighting: unchanged. Nothing was saved or published.

ISSUES:
#23 [LOW]: the curb step is still a 0.29 s stretch where a walker's feet are up to 0.97 stud off the floor
Location: ReplicatedStorage.Shared.FolkRules.poseAt (pointOn: points[index - 1]:Lerp(points[index], share)) over the legs X_B1e > X_B1t, X_B1t > X_B1e, X_V2ae > X_V2at and X_V2at > X_V2ae (marks Folk_X_B1e / X_B1t, Folk_X_V2ae / X_V2at)
Expected: every pose's soles within 0.05 of the floor (the playtester's Test 4 clause)
Actual: on the four exempt curb-step legs (1.08 and 1.03 studs flat, 3 D 1.46 and 1.42) the feet go from y 1.00 to 0.02 in a straight line while the floor steps at the slab's face: worst +0.966 (d41-169, 0.02 stud sampling; +0.744 to +0.962 over the poses of a route, d41-174), 0.57 to 0.58 s of every route round
Impact: Rosie, Bert and the three growers visibly hop a stud down (or up) at the field entrance and at Beds 2 and 3's lane; far smaller than before (the old legs hovered up to +0.81 for about 2 s), but not zero
Fix: luau-scripter, optional - give a moving person the real floor in FairFolk.stepPerson (the playtester's alternative: one downward ray, feet.Y from it, at most 6 rays a frame), which would make the step a clean snap at the face and make the four edge-mark pairs unnecessary; or accept the curb step as reported; world-builder none

#24 [LOW]: the table-2 BODY test cannot pass a leg that ends within 1.0 stud of a step face on its low side, so the "about 0.5 stud" t marks were not provable
Location: world/d41-30-proof-lib.luau, bodyHit (the 2 x 5 x 2 block is lifted 0.6 above the HIGHER end of the leg and axis-aligned); the marks X_B1t and X_V2at
Expected: t "on Terrain just beyond the slab's edge, about 0.5 stud on toward the leg's far end", every leg proved in both directions
Actual: with t 0.5 stud on, X_V4 > X_B1t and X_V2b > X_V2at fail BODY (the block reaches 0.53 and 0.51 stud into the slab's top 0.4 stud); with t 1.03 and 1.02 studs on, every leg passes (section 3)
Impact: none in play (walkers are kinematic and CanCollide false); the proof's rule decided the geometry, so the curb step is about twice as long as ordered
Fix: Game Master - keep the delivered marks (recommended: all legs proved), or order the 0.5-stud pair back (two rows of the install) and either relax BODY for a leg that ends at a step face or accept the two failures

WAITING ON AIDEN:
- None (nothing in Studio changed outside the install's own rows; no gate was hit)

READY FOR REVIEW
