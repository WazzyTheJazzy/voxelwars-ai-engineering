=== WORLD BUILT ===
Cycle: giant-pumpkin v2, Drop 4.1.4 "Marmalade's rounds", world follow-up (report 209b: CAT_TAKEOFF out from the Counter; playtest 213 #1, buglist #112)
Studio: 243a5d40-e977-4672-8c47-bb1fe08dd8d9 (place "Heavyweight Harvest", placeId 94361761899405); every Studio chunk began with the place assert; no play session, no capture, nothing saved or published
BUILD TYPE: detail   LIGHTING: skipped (untouched)

THE MOVE: CAT_TAKEOFF (-36.6, 1.0, 7.6) yaw 42.7 -> (-35.7, 1.0, 7.6) yaw 51.8, z and y kept.
- Yaw: marks.json always made it the facing from the mark to CAT_SEAT: atan2(2.4, 2.6) = 42.71 at the old point (stored 42.7); CAT_LAND's -122.3 is the same rule from the seat (-122.35). So I recomputed it at the new point: atan2(3.3, 2.6) = 51.77, stored 51.8. CatRules ignores the mark's yaw (compile aims the hop up from the takeoff's position: upYaw = yawOf(seat - here)), so no timeline depends on it.
- In Studio, one non-yielding block (install MODE "reseat", new): the same Attachment moved in place, still under Hub.WestYard, 1 tag, attribute MarkId only. Read back (WorldCFrame): (-35.7000, 1.0000, 7.6000), yaw 51.800.
- Digests, before > after, in the same call: Template 4104572021/16 EQUAL, HostMarks 2869366767 EQUAL, Cat parked 4254312714/6 EQUAL, Marks 862686415 > 4222268149 (the one change). verify clean (all four units, against the updated table), again after yields: clean.
- Undo exactness: in ONE call, no yield: unpark > undo > compare snapshot pre (the world before 4.1.4): Template absent, Marks absent, Host marks 3470534547, Cat home 4254312714/6, all four EQUAL. Then redo (new MODE: the same staged template instance back, marks from the table, no settle, 0.002 s) > park > compare snapshot afterTakeoff: all four EQUAL (marks 4222268149, so a rebuild reproduces the moved mark exactly). Final: verify clean, Cat PARKED, Hub 197, Map 844.

PROOFS RE-RUN (world/d414-91-cat-proofs.luau, now with a fourth rest-pose clone at CAT_TAKEOFF): PROOFS: all pass
- Floors: 21 marks, 19 rays at y 1.00 (WestYard 12, GreenFloor 7), 2 at 4.00 (Counter).
- Corridors: 17 legs, 425 rays; meets only the Post (x5 on lantern A2>A3, the rub) and the invisible planner guard (by design); 0 unexpected. Changed legs: lantern A7>TAKEOFF 2.14 studs (was 3.03) meets nothing; wash C1>TAKEOFF 1.60 (was 1.89) nothing; cornyard B6>TAKEOFF 3.66 (was 3.23) now grazes the guard's south-west corner (x5, by design).
- Clones: SEAT, LAND, LOAF 0 Map parts; CAT_TAKEOFF 0 Map parts, except the invisible guard (Body 0.19 studs deep, box bound; allowed, as in the corridors); control meets the Counter (4 hits). Host soles 1.0000 at all seven marks.
- Disclosure: my first run of the extended proof FAILED on that guard contact, because section 3 counted the guard as a Map part while section 2 allows it. I made section 3 allow it too and print its depth (overlapDepth replaces the boolean SAT), then re-ran.

POSED HOP-UP SWEEP (world/d414-92-cat-hopup-sweep.luau, new; read-only): CatRules.poseAt through StallCat's own forward kinematics (readRig, bodyFrame, draw copied), six timelines every 0.02 s, full part boxes against the Counter by separating axes, minimal overlap in studs, HopUp state, max over the six timelines. It runs on fresh clones of Balance, Content and CatRules (213's method: ServerStorage.D414WbScratch with CatRules' two require lines pointed at the clones), made and destroyed inside one non-yielding call, twice (calibration run, then the final run).
- Calibration at the OLD mark: Head 0.74, LegFL 0.52, Eyes 0.39, Body 0.36 (213: 0.73, 0.52, 0.38, 0.34); what-ifs -36.3 Head 0.53 (213 0.53), -36.0 Head 0.29 (0.28), -35.7 Head 0.07 (0.06). The Head's seconds above 0.30 / 0.15 read 0.30 / 0.70 against 213's 0.34 / 0.82: the maxima agree within 0.02 and the durations within one to six samples, which I take as the sampling.
- NEW mark (x -35.7), HopUp vs the Counter: Head 0.07, Eyes 0.00, Body 0.00, Tail 0.00, LegFL 0.19, LegFR 0.19, LegHL 0.10, LegHR 0.10. Head above 0.30 for 0.00 s and above 0.15 for 0.00 s; legs 0.06 s above 0.15. The legs' 0.19 is the landing on the counter top (the same at every shift). The old mark's Walk-state Head 0.20 into the Counter (the walk into the takeoff) is gone: no Walk row remains. Other states are unchanged (213 #2: Stretch 0.33, HopDown 0.36, Loaf 0.21, Rise and Settle 0.19). All six timelines read the same.
- One new contact, invisible and by design: against the planner guard box (CanCollide true for players only) the hop up now reads Tail 0.35, Body 0.20, LegHL 0.06 (old: 0.00); the lantern stops and walk already sit 2.3 to 2.7 studs inside it.

RULES (fresh requires, placed marks): CatRules.configProblems() = 0; compileAll(marks from the world, withPip true) problems = 0. Outings, plain / with Pip (the longer of his timeline and Pip's beat), was in brackets: lantern 19.092 / 27.006 s (19.457 / 27.401); cornyard 24.738 / 32.652 s (24.674 / 32.618); wash 11.731 / 19.644 s (11.922 / 19.865). Margins in the 40 s window: 12.99, 7.35, 20.36 s. 1,000 cycles: every outing, Pip's walk home included, inside u 22.008..61.995 (window 22..62); lantern 470, cornyard 217, wash 313, Pip in 526. Hop up lands at 18.270 / 23.916 / 10.908 s into the outing.

CENSUS (world/d5-74-part-census.luau, unchanged): Hub 197 / 205, Map 844 / 900, all 13 folders ok, CatMark 21, tagged under ServerStorage 0: PART CENSUS: PASS.

ROUTES (world/d414-93-cat-route-distance.luau, new; 213's method): the 19 main routes planned from d5-76's MAIN and VIA verbatim (PathfindingService radius 3.5, no jump; R04 6 of 6 targets, R16 2 of 2, R17 to the Kite foot): all plan, 25 lines. Each measured in plan view against the lantern, cornyard, wash and Pip lines drawn from the placed marks (hop lines included), old mark against new: 0 of 25 got closer (largest drop 0.000 studs). Nearest, same old and new: R18 4.78 (lantern), R01 6.36, R04#4 10.51, R16#2 13.02, R10-R15 18.17 (Pip's lane; the rest 30.7 or more). The moved features alone (the three legs that end at the takeoff and the hop up): nearest route 6.40 old and 6.40 new (R01, the seat end of the hop line, which did not move). The move is 0.9 east along z 7.6, away from R18 (z about 17.5), and no route runs east of the takeoff.

FILES (worktree C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\games\giant-pumpkin\):
- Changed: art\board-cat\marks.json (the CAT_TAKEOFF row, plus a "retake" note with the measured numbers; the three routes' 'measured' blocks are 206's offline numbers at the old mark and were NOT recomputed); world\d414-90-cat-install.luau (MARKS row, new modes "redo" and "reseat", header; paste copies regenerated by tools\d414-split-install.mjs: part 1 28,198 bytes djb2 3682509238, part 2 17,998 bytes djb2 3465782517; both parts selene 0 errors; the engine in this Studio session is these two parts); world\d414-91-cat-proofs.luau.
- New: world\d414-92-cat-hopup-sweep.luau, world\d414-93-cat-route-distance.luau.
- Not changed: tools\d414-pack-cat.mjs (it embeds the model, no mark), the scripts, the template, the Host marks, the census.
- Left for the GM: art\board-cat\index.html still shows the old takeoff (the table row for CAT_TAKEOFF at line 364, the SVG map's T marker and the round lines' ends, the hop-up renders); it is the published board's page, so I did not touch it.
- Re-run: return _G.D414Install.run("reseat") after any edit of a MARKS row (this session); the playtester's manifest takes CAT_TAKEOFF at (-35.7, 1.0, 7.6) yaw 51.8 from marks.json.

ISSUES:
#1 [LOW]: A 0.07 stud head overlap with the Counter's face remains at the hop up (box bound; the head union is 202 of 294 voxels, so the true overlap is smaller). 213's what-if read 0.06. Nothing more was moved: x about -35.6 would clear it, the GM's ruling stands at -35.7.
#2 [LOW]: The hop up and the cornyard's last leg now touch the invisible planner guard's south-west corner (Tail 0.35, Body 0.20 studs, boxes). Players cannot see it and the cat is client-only; the guard's purpose is to keep players off his round. No action unless the GM wants the takeoff kept clear of it too.

State left: Edit, DevPlayLock nil, no Dev* attribute, no scratch (D414WbScratch, D414Temp and D414ProofClone absent), Map 844, Hub 197, Workspace 845, CatMark 21 (FolkMark 83), cat parked, console only the engine's UIBlox warnings.

WAITING ON AIDEN:
- None

READY FOR REVIEW
