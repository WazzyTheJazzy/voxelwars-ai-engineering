=== CYCLE 8 PATCHES ===
### Q1 — header: cycle and report path
<<<<<<< FIND
Cycle: 7 | Studio: 0f455378-7797-40b0-8f0a-ac40443baa41 (place "HOLD FAST", placeId 111785691949117) | Report path: gamemaster/reports/cycle-007/roblox-architect-r2.md
=======
Cycle: 8 | Studio: 0f455378-7797-40b0-8f0a-ac40443baa41 (place "HOLD FAST", placeId 111785691949117) | Report path: gamemaster/reports/cycle-008/roblox-architect.md
>>>>>>> REPLACE
### Q2 — header: task
<<<<<<< FIND
Architecture: gamemaster/architecture.md | Task: TYPE C "Guide trail" for M1:
=======
Architecture: gamemaster/architecture.md | Task: TYPE C "M1 LOW batch" (cycle 8). Aiden asked (2026-09-26) to fix the seven open LOW items, #21-#27, then move to M2. Cycle 7's task was TYPE C "Guide trail" for M1:
>>>>>>> REPLACE
### Q3 — header: feature
<<<<<<< FIND
Feature: Guide trail. A voxel ground trail
=======
Feature: M1 LOW batch (cycle 8). It fixes seven items with 0 parts, 0 remotes, 0 new scripts and no server change:
- the edge arrow on very short layers (#21);
- swim routes round the rudder (#22);
- world rays that skip every character (#23);
- deterministic cell-edge heights (#24);
- a held target ladder (#25);
- a reachable ride-probe pass line (#26);
- 4/2.5/1 arrowheads whose wings never pass a padded face (#27).

Cycle 7's feature: Guide trail. A voxel ground trail
>>>>>>> REPLACE
### Q4 — header: arrowhead bullet
<<<<<<< FIND
- the arrowheads are 5/3/1 and never translucent.
=======
- the arrowheads are never translucent: 5/3/1 in round 2, 4/2.5/1 from cycle 8.
>>>>>>> REPLACE
### Q5 — header: originality carried
<<<<<<< FIND
cycles 4-7 change no loop, metadata or place structure
=======
cycles 4-8 change no loop, metadata or place structure
>>>>>>> REPLACE
### Q6 — header: budget
<<<<<<< FIND
cycle 7 adds 0 place parts, and the guide trail's 24 are client-only runtime parts)
=======
cycles 7 and 8 add 0 place parts, and the guide trail's 24 are client-only runtime parts)
>>>>>>> REPLACE
### Q7 — place state
<<<<<<< FIND
Cycle 7 adds 2 ModuleScripts (GuideTrailRules, GuideTrail) and 0 place parts (20 scripts; Build Order, "M1 trail round").
=======
Cycle 7 adds 2 ModuleScripts (GuideTrailRules, GuideTrail) and 0 place parts (20 scripts; Build Order, "M1 trail round"). Cycle 8 adds no script and no part (20 scripts; Build Order, "M1 LOW round (cycle 8)").
>>>>>>> REPLACE
### Q8 — Cycle 8 changelog
<<<<<<< FIND
## Originality Check
The figures come from the Roblox games API
=======
## Cycle 8 (M1 LOW batch, TYPE C-SYSTEMIC)
Aiden asked on 2026-09-26 to close the seven open LOW items before M2. This revision closes all seven:
- 0 parts, 0 remotes, no server change and no new script (20 scripts stay).
- Balance changes 2 values and gains 1 row (Guide.Trail: 49 keys).
- GuideView changes 3 lines and keeps 187 top-level locals.

**#21 — edge arrow on very short layers** (GuideRules.edgePlacement).
- The bug: under about 194 px (half height above 0.103), the tightened track lies above the screen centre. The ray from the centre could then miss it, and the arrow parked mid-screen.
- The fix: the ray now starts at O = (0.5, clamp(0.5, minY, maxY)), the centre clamped into the track. Its direction is still from the centre, so the rotation is unchanged. With no crossing, the arrow sits at O.
- On every real layer O is the centre, so every existing placement and check case is unchanged.
- Four new check cases pin 167-px and 133-px layers. The whole arrow stays inside 0.255..0.615.

**#22 — swim chevrons clip the rudder** (GuideTrailRules, GuideTrail, Balance).
- New row: `Guide.Trail.SwimObstacleNames = {"RudderBlade"}`.
- After the hull detour, swim routes detour round each such part, padded by HullSwimPadStuds.
- The side is always the one facing away from the hull's centre, so the vias never fall inside the hull. The ordinary side rule would put them inside it for a swimmer just off the stern.
- A swim leg astern now bulges 3 studs behind the blade:
  - swim astern reads `Feet>RudderBladeA>RudderBladeB>HullA>LadderPort`, 57.4 (was 52);
  - the new row swim off stern reads the same route, 57.9.
- A 4-wide chevron now clears the blade by 1 stud.
- Decided against: one union box of hull and rudder. It swallows the open water beside the blade, and routes a swimmer there through the hull.

**#23 — other players under world rays** (GuideTrail).
- World rays now exclude Workspace.Ships and every player's character, from `Players:GetPlayers()`.
- The list is rebuilt at a World-frame tick only when it changes. There are no new connections and nothing per frame.

**#24 — cell-edge samples** (GuideTrailRules.cellSpan, GuideTrail).
- A height sample within 0.001 of a cell edge reads every cell it touches (2 cells, or 4 at a corner) and takes the highest.
- Float noise no longer decides between deck and water, and the answer matches "a chevron sits on the highest sample under it":
  - a chevron over a deck edge stays on the deck until it is clear;
  - the ramp treads still read 6/7/8.

**#25 — ladder flip** (GuideRules.ladderSide, GuideView).
- The target ladder is the one on your side of the ship's centreline. It holds until your HullRoot-local X passes ±Guide.SideHysteresisStuds (2) to the other side, which is the jumpSide rule.
- No new Balance row. GuideView reuses `_nearLadder` and adds no top-level local, so it stays at 187.

**#26 — ride probe pass line** (walkthrough).
- Round 2 draws only chevrons that are on screen and at least NearCameraStuds deep, and no tilt runs at step 6. So the probe sampled 19 chevrons where 60 were needed, even though every one it saw rode perfectly.
- The probe now runs after the Camera yaw snippet aims at the Capstan stand point, and it counts `empty` frames (frames with no drawn chevron).
- Pass line: samples ≥ 60 and empty ≤ 3. A probe with more empty frames is void: aim again and repeat. It is not a trail failure.

**#27 — wing overlap** (Balance).
- The arrowhead narrows from 5/3/1 to 4/2.5/1 (WidthStuds 4, RowNarrowStuds 1.5). Half its width now equals ObstaclePadStuds (2), so a wing reaches a padded face but never passes it.
- The worst case is 0.06 studs, at a diagonal corner. The rail end beside the jump gap is covered too.
- The 0.75-stud steps still give a clear ▲ seen edge-on; the ui-designer checks the captures.
- Decided against:
  - hiding wing rows near obstacles: per-frame geometry for a 0.5-stud overlap, and it would miss the rails;
  - accepting it: the fix is two Balance values.

**Not changed:**
- the tilt, its pass lines, the Visibility snippet, the clear rule and the near-camera rule;
- the colours and the march;
- every route that is not a swim route astern;
- Aiden's `TiltSteps = {1, 2}`.

## Originality Check
The figures come from the Roblox games API
>>>>>>> REPLACE
### Q9 — GuideView: local ceiling
<<<<<<< FIND
- The scripter's VERIFICATION compiles the Source with loadstring plus 12 extra top-level locals.
=======
- The scripter's VERIFICATION compiles the Source with loadstring plus 12 extra top-level locals.
  - Cycle 8 adds no top-level local: #25 reuses `_nearLadder`. The count stays at 187.
>>>>>>> REPLACE
### Q10 — GuideView: nearLadder with a hold (#25)
<<<<<<< FIND
- **nearLadder**: the ladder nearer the client root.
=======
- **nearLadder** (cycle 8, #25): while both ladders are cached, `_nearLadder = GuideRules.ladderSide(_nearLadder, the root's HullRoot-local X)`.
    - This is the ladder on your side of the centreline, held until X passes ±Guide.SideHysteresisStuds to the other side. It is the jumpSide rule.
    - The ladders sit at local x ±11, z 0, so that side's ladder is also the nearer one.
    - With only one ladder cached, the target is that ladder, as before.
    - `_nearLadder` starts as LadderPort. A first read within ±2 of the centreline keeps it; both ladders are equally near there.
>>>>>>> REPLACE
### Q11 — GuideRules: ladderSide (#25)
<<<<<<< FIND
- **`edgePlacement(qx, qy, behind, side, aspect, halfHeight: number?): (x, y, rotDeg)`**
=======
- **`ladderSide(current: string, localX: number): string`** (cycle 8, #25) is pure:
  - LadderStarboard when localX > Guide.SideHysteresisStuds;
  - LadderPort when localX < −Guide.SideHysteresisStuds;
  - otherwise current.
  - It is the jumpSide hold, for the ladder a swimmer is sent to. The GuideRules check pins it.
- **`edgePlacement(qx, qy, behind, side, aspect, halfHeight: number?): (x, y, rotDeg)`**
>>>>>>> REPLACE
### Q12 — GuideRules: edgePlacement ray origin (#21)
<<<<<<< FIND
- Otherwise: the first crossing of the ray from (0.5, 0.5) toward (qx, qy) with the track. The track is the rectangle EdgeMinX..EdgeMaxX × EdgeMinY..EdgeMaxY, minus the notch x < EdgeNotchMaxX and y < EdgeNotchMaxY.
=======
- Otherwise: the first crossing with the track of a ray from O in the direction (qx − 0.5, qy − 0.5), where O = (0.5, clamp(0.5, minY, maxY)) (cycle 8, #21). The track is the rectangle EdgeMinX..EdgeMaxX × EdgeMinY..EdgeMaxY, minus the notch x < EdgeNotchMaxX and y < EdgeNotchMaxY.
    - If there is no crossing, the arrow sits at O. That happens when O sits on the edge the target lies beyond.
    - On every layer of about 194 px or more (half height ≤ 0.103), O is the centre, so these placements are cycle 6's.
    - Below that, the tightened track lies above the centre, and the unclamped ray could miss it and park the arrow mid-screen.
>>>>>>> REPLACE
### Q13 — GuideTrailRules: Shape gains swimObstacles
<<<<<<< FIND
`Shape = { deckHalfX: number, hull: Box, ramp: Box, quarterMinZ: number, obstacles: { [string]: Box } }`.
=======
`Shape = { deckHalfX: number, hull: Box, ramp: Box, quarterMinZ: number, obstacles: { [string]: Box }, swimObstacles: { [string]: Box }? }`.
    - swimObstacles is new in cycle 8 (#22). When it is nil or empty, swim routes are cycle 7's.
>>>>>>> REPLACE
### Q14 — GuideTrailRules: swimRoute detours swim obstacles (#22)
<<<<<<< FIND
(vias HullA, HullB). As built, it then drops vias within ViaReachStuds of the feet and measures, as shipRoute does.
=======
(vias HullA, HullB).
  - Cycle 8 (#22): then one detour round each SwimObstacleNames box in shape.swimObstacles.
    - Each box is also inflated by HullSwimPadStuds.
    - The detour's `awayFrom` is the hull box.
    - The vias are `<Name>A` and `<Name>B`.
  - As built, it then drops vias within ViaReachStuds of the feet and measures, as shipRoute does.
>>>>>>> REPLACE
### Q15 — Detour rule: awayFrom parameter
<<<<<<< FIND
(`detour(out, box, pad, nameA, nameB)`)
=======
(`detour(out, box, pad, nameA, nameB, awayFrom: Box?)`)
>>>>>>> REPLACE
### Q16 — Detour rule: the side away from the hull (#22)
<<<<<<< FIND
if that is also 0, use +1.
=======
if that is also 0, use +1.
    - Cycle 8 (#22): with `awayFrom` given, as for a swim obstacle outside the hull, the side is the sign of this box's centre minus awayFrom's centre on the other axis, whenever that is not 0.
      - So the rudder's vias always sit aft of it, never inside the hull. The ordinary rule would put them forward for a swimmer just off the stern (the swim off stern row).
      - With awayFrom given, the other-side fallback below is off.
>>>>>>> REPLACE
### Q17 — Detour rule: pinned rows
<<<<<<< FIND
- swim astern: `Feet>HullA>LadderPort`, 52;
=======
- swim astern: `Feet>HullA>LadderPort`, 52 in cycle 7. From cycle 8 the rudder detour makes it `Feet>RudderBladeA>RudderBladeB>HullA>LadderPort`, 57.4;
    - swim off stern (cycle 8): `Feet>RudderBladeA>RudderBladeB>HullA>LadderPort`, 57.9. This row needs the away-from-hull side;
>>>>>>> REPLACE
### Q18 — GuideTrailRules: cellSpan (#24)
<<<<<<< FIND
- `validate(): { string }` returns one line for each of:
=======
- `cellSpan(coord, size, slack): (number, number)` (cycle 8, #24) = floor((coord − slack) / size), floor((coord + slack) / size).
  - These are the cells a height sample touches on one axis.
  - The pair is the same whichever side of an edge float noise puts the sample. The GuideTrailRules check pins it.
- `validate(): { string }` returns one line for each of:
>>>>>>> REPLACE
### Q19 — validate: key count
<<<<<<< FIND
(48 rows from round 2)
=======
(49 rows from cycle 8)
>>>>>>> REPLACE
### Q20 — validate: SwimObstacleNames
<<<<<<< FIND
- TiltHiddenChevrons > Chevrons.
=======
- TiltHiddenChevrons > Chevrons.
  - cycle 8: one line per non-string SwimObstacleNames entry. The list may be empty.
>>>>>>> REPLACE
### Q21 — GuideTrail shape: swim obstacles (#22)
<<<<<<< FIND
- Each ObstacleNames part (BasePart or Model) gives its box.
=======
- Each ObstacleNames part (BasePart or Model) gives its box.
     - Each SwimObstacleNames part (cycle 8, #22) gives its box in shape.swimObstacles.
       - A part the ship does not have is skipped. The ship streams as one welded assembly, so "missing" means absent, not late.
       - These boxes are not held to the hull box: the rudder sits aft of it.
       - On the Sloop: RudderBlade x −1..1, z 32..36.
>>>>>>> REPLACE
### Q22 — GuideTrail: world rays skip every character (#23)
<<<<<<< FIND
excluding {character, Workspace.Ships}, with IgnoreWater true.
=======
with IgnoreWater true. The exclusion list is Workspace.Ships plus every player's character (cycle 8, #23; cycle 7 excluded only your own character).
         - At each World-frame tick, the list is compared with Workspace.Ships and each `Players:GetPlayers()` Character, in order.
         - It is rebuilt only on a difference. That costs O(players) at the tick, with no connections and nothing per frame.
>>>>>>> REPLACE
### Q23 — GuideTrail: cell edges (#24)
<<<<<<< FIND
- Then, from the feet sample toward the end, height = settle(previous, raw), with a water flag.
=======
- **Cell edges (cycle 8, #24).** A sample reads every cell in cellSpan(x) × cellSpan(z): 1 cell, 2, or 4 at a corner. It takes the highest.
       - Ship frame: the sample is water only when every one of those cells is MISS.
       - World frame: the sample takes the highest cached max(hit Y, SeaLevelY).
       - The slack is GuideTrail's named constant CELL_EDGE_SLACK_STUDS = 0.001. It is a float-noise tolerance, like GuideTrailRules' TOUCH_STUDS, not a design tunable.
       - Rays are still cast only for new cells. There are at most 4 cache reads per sample, at the tick.
     - Then, from the feet sample toward the end, height = settle(previous, raw), with a water flag.
>>>>>>> REPLACE
### Q24 — GuideTrail: pool sizes
<<<<<<< FIND
5, 3 and 1 at the defaults (round 2).
=======
4, 2.5 and 1 at the defaults (cycle 8; 5, 3 and 1 in round 2).
>>>>>>> REPLACE
### Q25 — Config: SideHysteresisStuds readers
<<<<<<< FIND
| number | 0.5 / 2 | GuideView | camera-space Z above
=======
| number | 0.5 / 2 | GuideView, GuideRules | camera-space Z above
>>>>>>> REPLACE
### Q26 — Config: SideHysteresisStuds also holds the ladder
<<<<<<< FIND
no side flip (behind dock, jump side) within 2 studs of the centre line |
=======
no side flip within 2 studs of the centre line: the behind dock, the jump side, and from cycle 8 the target ladder (GuideRules.ladderSide, #25) |
>>>>>>> REPLACE
### Q27 — Config: arrowhead values (#27)
<<<<<<< FIND
| number | 5 / 2 / 1 / 0.5 | GuideTrail, GuideTrailRules |
=======
| number | 4 / 1.5 / 1 / 0.5 | GuideTrail, GuideTrailRules |
>>>>>>> REPLACE
### Q28 — Config: arrowhead history
<<<<<<< FIND
(5/3/1; round 2, was 3/2/1)
=======
(4/2.5/1 from cycle 8, #27; round 2 was 5/3/1, round 1 3/2/1)
>>>>>>> REPLACE
### Q29 — Config: arrowhead reason and size
<<<<<<< FIND
The 1-stud steps keep an arrow outline when seen edge-on from the default camera. About 75 pt wide near the feet on a 390-pt landscape phone |
=======
The 0.75-stud steps keep an arrow outline when seen edge-on. Half the width equals ObstaclePadStuds, so a wing never passes a padded face. About 60 pt wide near the feet on a 390-pt landscape phone |
>>>>>>> REPLACE
### Q30 — Config: SwimObstacleNames row (#22)
<<<<<<< FIND
| Guide.Trail.ObstacleNames [M1] | {string} | {"MainMast", "Capstan", "HelmPedestal"} | GuideTrail, GuideTrailRules | own-ship parts that routes go around; M2 adds its cannons as rows |
=======
| Guide.Trail.ObstacleNames [M1] | {string} | {"MainMast", "Capstan", "HelmPedestal"} | GuideTrail, GuideTrailRules | own-ship parts that routes go around; M2 adds its cannons as rows |
| Guide.Trail.SwimObstacleNames [M1] | {string} | {"RudderBlade"} | GuideTrail, GuideTrailRules | own-ship parts outside the hull box that swim routes go round, padded by HullSwimPadStuds, on the side away from the hull (cycle 8, #22). A part the ship lacks is skipped. An empty list gives the cycle-7 swim routes |
>>>>>>> REPLACE
### Q31 — Config: ObstaclePadStuds wording
<<<<<<< FIND
Since round 2's 5-wide chevrons, a wing tip can pass up to 0.5 into a padded part's face; this is visual only (Risk Areas, known LOW). Swim routes stay 3 off the hull, 0.5 clear of a wing tip |
=======
From cycle 8 the chevron is 4 wide, so half its width equals this pad: a wing reaches a padded face and never passes it (#27). The Balance comment reads "route clearance from an obstacle; cannot grow (helm stand point); equals half the 4-wide chevron". Swim routes stay 3 off the hull and each swim obstacle, which keeps a wing tip 1 stud clear |
>>>>>>> REPLACE
### Q32 — voxel exception: rows
<<<<<<< FIND
rows 5×1, 3×1 and 1×1 studs (round 2; round 1 was 3/2/1)
=======
rows 4×1, 2.5×1 and 1×1 studs (cycle 8; round 2 was 5/3/1, round 1 3/2/1)
>>>>>>> REPLACE
### Q33 — Script Modifications: Cycle 8
<<<<<<< FIND
**Cycle 7 round 2** (the default-camera fix; CURRENTLY = the cycle-7 mirror after review round 2, 20 scripts: GuideTrailRules 744 lines, GuideTrail 1143).
=======
**Cycle 8** (M1 LOW batch; CURRENTLY = the cycle-7 mirror at commit 5bd8dcb, STAGED as HOLD FAST v55, 20 scripts).
- **Balance.**
  - CHANGE:
    - Guide.Trail.WidthStuds goes from 5 to 4, and RowNarrowStuds from 2 to 1.5 (#27).
    - New row: SwimObstacleNames = {"RudderBlade"} (#22). Guide.Trail becomes 49 keys; Guide stays at 47.
    - The ObstaclePadStuds comment becomes "route clearance from an obstacle; cannot grow (helm stand point); equals half the 4-wide chevron".
  - EDGE CASES: SwimObstacleNames is deep-frozen, like ObstacleNames.
- **GuideRules.**
  - CHANGE:
    - edgePlacement's ray origin (#21);
    - the new pure function `ladderSide` (#25).
  - READS: Guide.SideHysteresisStuds, which is already a required key.
  - EDGE CASES:
    - every existing check case is unchanged;
    - the no-direction park, (0.5, minY, 0), is unchanged;
    - the behind dock is unchanged.
- **GuideView.**
  - CHANGE: in updatePlaceFields, while both ladders are cached, `_nearLadder = GuideRules.ladderSide(_nearLadder, hullRoot.CFrame:PointToObjectSpace(root.Position).X)`. The one-ladder fallbacks stay.
  - No new top-level local: the count stays at 187.
  - EDGE CASES: `_nearLadder` starts as LadderPort, and a first read within ±2 keeps it.
- **GuideTrailRules.**
  - CHANGE:
    - Shape gains `swimObstacles`;
    - swimRoute detours them after the hull;
    - `detour` gains `awayFrom: Box?`;
    - new `cellSpan`;
    - KEY_TYPES gains SwimObstacleNames;
    - validate checks for non-string entries;
    - VIA_A and VIA_B also cover SwimObstacleNames.
  - READS: Guide.Trail.
  - EDGE CASES:
    - a nil or empty swimObstacles gives the cycle-7 swim routes;
    - with awayFrom, a zero centre offset falls back to the ordinary side rule;
    - with awayFrom, the other-side fallback is off;
    - ship and world routes are byte-identical in behaviour.
- **GuideTrail.**
  - CHANGE:
    - ensureShape reads SwimObstacleNames parts. A missing part is skipped, and there is no insideHull test for them.
    - sampleHeight takes the highest of the cells in cellSpan × cellSpan, using the constant CELL_EDGE_SLACK_STUDS = 0.001.
    - refreshWorldFilter excludes every player's character and rebuilds only on a change.
  - READS (added): `Players:GetPlayers()`, at the tick.
  - EDGE CASES:
    - a player joining, leaving or respawning changes the list at the next World-frame tick;
    - a world cell cached in cycle 7 under another player cannot recur, because such cells are only cast at runtime;
    - the swim route's every-sample-is-water rule is unchanged.
- **Unchanged:** HudController, UIAnimations, every server script, Content, ShipVisuals, DeckFollow, ShipMath and VoxelParts.

**Cycle 7 round 2** (the default-camera fix; CURRENTLY = the cycle-7 mirror after review round 2, 20 scripts: GuideTrailRules 744 lines, GuideTrail 1143).
>>>>>>> REPLACE
### Q34 — Build Order: M1 LOW round (cycle 8)
<<<<<<< FIND
7. **Game Master:** put the round-2 captures from steps 1, 2 and 8 in the cycle report, beside trail-spawn-default.png, trail-step2-aboard-ramp.png, trail-step8-before-drop.png and aiden-reference-trail.png, with the camera-tilt note for Aiden (WAITING ON AIDEN).
=======
7. **Game Master:** put the round-2 captures from steps 1, 2 and 8 in the cycle report, beside trail-spawn-default.png, trail-step2-aboard-ramp.png, trail-step8-before-drop.png and aiden-reference-trail.png, with the camera-tilt note for Aiden (WAITING ON AIDEN).

**M1 LOW round (cycle 8, C-SYSTEMIC; #21-#27; 0 place parts)**
0. **Game Master:** front the existing Studio window before any (R) check, and confirm the Client's RenderStepped > 0.
1. **world-builder:** nothing to build. Workspace stays at 156 BaseParts.
2. **luau-scripter**, in order (Script Modifications, cycle 8): Balance → GuideRules → GuideTrailRules → GuideTrail → GuideView. Verify:
   - The GuideRules check and the GuideTrailRules check both return `0 failed`, with the cycle-8 rows. Both validate() lists are empty.
   - validate on a patched Balance clone gives one line each for:
     - SwimObstacleNames {1};
     - RowNarrowStuds 1.75 (off the grid);
     - WidthStuds 3 (the tip row would be 0).
   - GuideView compiles with loadstring plus 12 extra top-level locals, so the count is still 187. Its only change is the nearLadder line.
   - Edit exercise, using the round-1 harness with a level and a rotated Sloop clone:
     - With the feet at an exact whole-stud offset so a sample lands on the hull edge, the chevron over the edge sits on the deck in both poses (buried 0).
     - A swim from (5, 33) gives the swim off stern route, and every drawn chevron keeps its centre ≥ 3 studs from the RudderBlade box.
     - Treads still read local y 6.35 / 7.35 / 8.35.
   - In a play session at spawn:
     - the Trail snippet still reads trail=Shown, `Feet>Gangplank`, parts=24;
     - the world filter holds Workspace.Ships plus 1 character (1 player);
     - the step-1 tilt pass line still holds.
3. **luau-reviewer.** Focus:
   - edgePlacement is unchanged wherever the centre lies in the track;
   - ladderSide is pure and matches the jumpSide hold;
   - the awayFrom side, and the fallback being off with it;
   - swim obstacles are outside insideHull;
   - cellSpan is deterministic and takes the highest cell;
   - the world filter is rebuilt only on a change;
   - no per-frame allocation or raycast;
   - GuideView's 187 locals and its single change;
   - the validate additions;
   - 4 / 2.5 / 1 on the 0.5 grid.
4. **ui-designer:** needed, for judgement only, because #27 changes the arrowhead.
   - Compare the 4/2.5/1 arrowheads on the step-1, step-2 (facing the helm) and step-8 captures with the cycle-7 5/3/1 captures, at 1651x1153, and at 844x390 if the emulator can be set.
   - Say whether they read worse edge-on.
   - No instance change.
5. **roblox-playtester:**
   - Test 2: the five changed scripts are substantive.
   - Test 6:
     - Guide.Trail has 49 keys at the Config defaults: WidthStuds 4, RowNarrowStuds 1.5, SwimObstacleNames {"RudderBlade"};
     - in `ServerStorage.ShipTemplates.Sloop`, RudderBlade exists and boxes to x −1..1, z 32..36 in HullRoot space (± 0.05);
     - both checks return `0 failed`, including the new rows.
   - Test 7: 156 BaseParts, and no GuideTrail folder in Edit.
   - Test 8: a clean boot with no GuideTrail warning.
6. **computer-player:** the walkthrough.
   - Every cycle-7 pass line still holds: the tilt lines, the Visibility reads, translucent 0, offScreen 0, and buried 0 at every Trail read.
   - Step 6 (#26): after the default-camera reads, run the Camera yaw snippet toward the Capstan stand point (0, 5, -8), then the ride probe. Pass:
     - samples ≥ 60 and empty ≤ 3;
     - sameRoute=true;
     - routeDev ≤ 0.15, yDev ≤ 0.03, upDev ≤ 0.0005;
     - moved ≥ 0.8 × speed × elapsed.
   - Steps 8-9: the swim reads per the Trail table.
   - A failed line is a MEDIUM trail issue; attach the reads.
7. **Game Master:** move #21-#27 to FIXED with this evidence:
   - #21, #22, #24 and #25: the check rows;
   - #23: the reviewer's read and the filter count;
   - #26: the probe output;
   - #27: the ui-designer's judgement and captures.
>>>>>>> REPLACE
### Q35 — GuideRules check: short-layer edge cases (#21)
<<<<<<< FIND
{ 0.5, 0.5, true, -1, 16 / 9, 0.06, 0.453, -90, 0.15 } } do
=======
{ 0.5, 0.5, true, -1, 16 / 9, 0.06, 0.453, -90, 0.15 },
	{ 1.5, 0.5, false, 1, 16 / 9, 0.94, 0.483, 90, 0.12 }, { -0.5, 0.5, false, 1, 16 / 9, 0.06, 0.483, -90, 0.12 },
	{ 0.5, 1.5, false, 1, 16 / 9, 0.5, 0.483, 180, 0.12 }, { 1.5, 0.5, false, 1, 16 / 9, 0.94, 0.453, 90, 0.15 } } do
>>>>>>> REPLACE
### Q36 — GuideRules check: ladder hold (#25)
<<<<<<< FIND
table.insert(fails, "edge " .. i) end
end
=======
table.insert(fails, "edge " .. i) end
end
for i, c in { { "LadderPort", 1.5, "LadderPort" }, { "LadderPort", 2.5, "LadderStarboard" }, { "LadderStarboard", -1.9, "LadderStarboard" },
	{ "LadderStarboard", -2.1, "LadderPort" }, { "LadderStarboard", 0, "LadderStarboard" } } do
	if R.ladderSide(c[1], c[2]) ~= c[3] then table.insert(fails, "ladder " .. i) end
end
>>>>>>> REPLACE
### Q37 — GuideTrailRules check: the rudder in the shape
<<<<<<< FIND
HelmPedestal = { minX = -1, maxX = 1, minZ = 26, maxZ = 28 } } }
=======
HelmPedestal = { minX = -1, maxX = 1, minZ = 26, maxZ = 28 } },
	swimObstacles = { RudderBlade = { minX = -1, maxX = 1, minZ = 32, maxZ = 36 } } }
>>>>>>> REPLACE
### Q38 — GuideTrailRules check: swim rows and cellSpan (#22, #24)
<<<<<<< FIND
expect("swim astern", "Feet>HullA>LadderPort", 52)
=======
expect("swim astern", "Feet>RudderBladeA>RudderBladeB>HullA>LadderPort", 57.4)
T.swimRoute(r, shape, 5, 33, lx, lz, "LadderPort")
expect("swim off stern", "Feet>RudderBladeA>RudderBladeB>HullA>LadderPort", 57.9)
local s1, e1 = T.cellSpan(10.0000001, 1, 0.001)
local s2, e2 = T.cellSpan(9.9999999, 1, 0.001)
local s3, e3 = T.cellSpan(9.5, 1, 0.001)
local s4, e4 = T.cellSpan(-0.0000001, 0.5, 0.001)
if not (s1 == 9 and e1 == 10 and s2 == 9 and e2 == 10 and s3 == 9 and e3 == 9 and s4 == -1 and e4 == 0) then table.insert(fails, "cellSpan") end
>>>>>>> REPLACE
### Q39 — Part Budget note
<<<<<<< FIND
Cycles 4 to 7 change no place part.
=======
Cycles 4 to 8 change no place part.
>>>>>>> REPLACE
### Q40 — Trail checks: camera moves
<<<<<<< FIND
- The only camera move is the Camera yaw snippet at step 2. It is a designed test transport, like the steering chunk, so report its use.
=======
- The only camera moves are the Camera yaw snippet at step 2, and from cycle 8 at step 6 before the ride probe (#26). It is a designed test transport, like the steering chunk, so report its use.
>>>>>>> REPLACE
### Q41 — Ride probe: aim first, count empty frames (#26)
<<<<<<< FIND
- A route change during the probe (`sameRoute=false`) voids routeDev; run it again.
=======
- A route change during the probe (`sameRoute=false`) voids routeDev; run it again.
- `empty` (cycle 8, #26) counts frames with no drawn chevron.
  - Round 2 draws only chevrons on screen and at least NearCameraStuds deep, and no tilt runs at step 6. So aim first: run the Camera yaw snippet toward the Capstan stand point (0, 5, -8).
  - A probe with empty > 3 is void: aim again and repeat. It is not a trail failure.
>>>>>>> REPLACE
### Q42 — Ride probe code: counters
<<<<<<< FIND
local samples, frames, routeDev, yDev, upDev = 0, 0, 0, 0, 0
=======
local samples, frames, empty, routeDev, yDev, upDev = 0, 0, 0, 0, 0, 0
>>>>>>> REPLACE
### Q43 — Ride probe code: per-frame start
<<<<<<< FIND
local f = hull.CFrame:PointToObjectSpace(root.Position)
=======
local before = samples
	local f = hull.CFrame:PointToObjectSpace(root.Position)
>>>>>>> REPLACE
### Q44 — Ride probe code: empty frames
<<<<<<< FIND
end)
while frames < 30 and os.clock() - t0 < 5 do task.wait() end
=======
	if samples == before then empty += 1 end
end)
while frames < 30 and os.clock() - t0 < 5 do task.wait() end
>>>>>>> REPLACE
### Q45 — Ride probe code: output field
<<<<<<< FIND
"samples=%d frames=%d routeDev=
=======
"samples=%d frames=%d empty=%d routeDev=
>>>>>>> REPLACE
### Q46 — Ride probe code: output argument
<<<<<<< FIND
samples, frames, routeDev, yDev, upDev, ((hull
=======
samples, frames, empty, routeDev, yDev, upDev, ((hull
>>>>>>> REPLACE
### Q47 — Camera yaw snippet: when it runs
<<<<<<< FIND
Camera yaw snippet (Client; step 2 only; a designed test transport, so report its use).
=======
Camera yaw snippet (Client; step 2, and from cycle 8 step 6 before the ride probe; a designed test transport, so report its use).
>>>>>>> REPLACE
### Q48 — Camera yaw snippet: the step-6 target
<<<<<<< FIND
- Run it toward the helm (0, 8, 24) for the step-2 reads, then toward the bow (0, 8, -24) to hand the camera back.
=======
- Run it toward the helm (0, 8, 24) for the step-2 reads, then toward the bow (0, 8, -24) to hand the camera back.
- At step 6 (cycle 8, #26), run it toward the Capstan stand point (0, 5, -8), just before the ride probe. The walk leads there, so the camera needs no hand-back.
>>>>>>> REPLACE
### Q49 — Trail table row 6: the probe pass line
<<<<<<< FIND
Ride probe (R): samples ≥ 60, sameRoute=true
=======
Ride probe (R), after the Camera yaw snippet toward (0, 5, -8) (cycle 8, #26): empty ≤ 3, samples ≥ 60, sameRoute=true
>>>>>>> REPLACE
### Q50 — Trail table rows 8-9: the rudder route
<<<<<<< FIND
route `Feet>LadderPort` (or with `HullA`), endLocal
=======
route `Feet>LadderPort` (or with `HullA`; astern, `Feet>RudderBladeA>RudderBladeB>HullA>LadderPort`, cycle 8), endLocal
>>>>>>> REPLACE
### Q51 — Trail table rows 8-9: the ladder hold
<<<<<<< FIND
count 0 on a short swim is expected |
=======
count 0 on a short swim is expected. Cycle 8: the cue keeps one ladder while the root's HullRoot-local X stays within ±2 of the centreline, with no flip between reads (#25) |
>>>>>>> REPLACE
### Q52 — Steps: step 6 order
<<<<<<< FIND
run the Guide snippet, the Trail snippet, the Trail ride probe and, from round 2, the Visibility snippet three times, 0.3 s apart (Client). Then take a screen_capture (cycle 7; Trail table, step 6).
=======
run the Guide snippet, the Trail snippet and, from round 2, the Visibility snippet three times, 0.3 s apart (Client), at the default camera.
     - Then (cycle 8, #26) run the Camera yaw snippet toward the Capstan stand point (0, 5, -8), then the Trail ride probe.
     - Then take a screen_capture (Trail table, step 6).
>>>>>>> REPLACE
### Q53 — Risk Areas: known LOW header
<<<<<<< FIND
- **Known LOW, no change this cycle.**
=======
- **Known LOW items, all closed in cycle 8** (see the Cycle 8 section):
>>>>>>> REPLACE
### Q54 — Risk Areas: wing overlap closed
<<<<<<< FIND
- **Wing overlap.** A 5-wide chevron's wing tip can pass up to 0.5 into a padded obstacle's face (the mast, the capstan, the pedestal), or into the rail end beside the jump gap. This is visual only. ObstaclePadStuds cannot grow, because the helm stand point sits on the pedestal's padded face.
=======
- **Wing overlap (#27, closed).** Round 2's 5-wide wing tips passed up to 0.5 studs into a padded face or the rail end by the jump gap. ObstaclePadStuds cannot grow, because the helm stand point sits on the pedestal's padded face.
      - So the chevron narrows instead: 4/2.5/1, with half its width equal to the pad.
      - The worst case left is 0.06 studs, at a diagonal corner.
>>>>>>> REPLACE
### Q55 — Risk Areas: rudder clip closed
<<<<<<< FIND
which lies outside the HullBody box; this affects 27 of 11630 swim positions. A later cycle may add a swim-obstacle row (reviewer round 2, #1).
=======
which lies outside the HullBody box; this affected 27 of 11630 swim positions (reviewer round 2, #1). Closed in cycle 8 (#22): swim routes also go round each SwimObstacleNames part, on the side away from the hull.
>>>>>>> REPLACE
### Q56 — Risk Areas: world rays closed
<<<<<<< FIND
- **Other players under world rays.** World rays exclude only your character and Workspace.Ships, so a cell first sampled under another player can cache a head height. settle() rejects it along the route; only GuideTrailEnd's y can read it (scripter #4).
=======
- **Other players under world rays (#23, closed).** Cycle 7 excluded only your own character. From cycle 8, world rays exclude Workspace.Ships and every player's character. The list is rebuilt at the tick only when it changes.
>>>>>>> REPLACE
### Q57 — Risk Areas: cell-edge samples closed
<<<<<<< FIND
- **Cell-edge samples.** A height sample exactly on a 1-stud cell edge can go either way. This is visual only and rare (scripter #3).
=======
- **Cell-edge samples (#24, closed).** A sample within 0.001 of a cell edge now reads every cell it touches and takes the highest. It is deterministic, and it matches "a chevron sits on the highest sample under it".
>>>>>>> REPLACE
### Q58 — Risk Areas: ladder flip closed
<<<<<<< FIND
- **Ladder flip.** nearLadder has no hysteresis, so a swimmer bobbing across the centreline astern can flip the target ladder, and with it the side the swim trail takes round the stern. Watch for it at steps 8-9 (reviewer round 2).
=======
- **Ladder flip (#25, closed).** The target ladder now holds until the root's HullRoot-local X passes ±Guide.SideHysteresisStuds (GuideRules.ladderSide), so a swimmer bobbing across the centreline astern keeps one ladder and one trail side.
>>>>>>> REPLACE
### Q59 — WAITING ON AIDEN: cycle-8 note
<<<<<<< FIND
- `WidthStuds` 3 with `RowNarrowStuds` 1 brings back round 1's arrowheads.
=======
- `WidthStuds` 3 with `RowNarrowStuds` 1 brings back round 1's arrowheads.

Cycle 8 adds no gate. For Aiden's review (not a gate):
- The arrowheads are now 4/2.5/1, one stud narrower than round 2's 5/3/1. So no wing reaches into the mast, the capstan, the pedestal or the rail by the jump gap (#27).
- `WidthStuds` 5 with `RowNarrowStuds` 2 brings 5/3/1 back, along with that 0.5-stud overlap.
>>>>>>> REPLACE
=== DECISION SUMMARY ===
The patches target `C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\gamemaster\architecture.md`. I checked every FIND against the current file, including Aiden's TiltSteps edits and round 3; each is unique.

All seven items are fixed and none is closed as "accept": each had a cheap, exact fix. In total: 0 parts, 0 remotes, no server change, no new script, and the kill switches stay.

- **#21 (GuideRules).** The edge-arrow ray now starts at the centre clamped into the tightened track, and falls back to that point when there is no crossing.
  - On every real layer this is bit-identical to today.
  - Three new cases would fail on today's code. These are right, left and below at half height 0.12, a 167-px layer; for example, the right-hand target currently parks at (0.5, 0.387).
  - A fourth case pins right at half height 0.15, a 133-px layer.
- **#22 (Balance, GuideTrailRules, GuideTrail).**
  - New row `SwimObstacleNames = {"RudderBlade"}`. Swim routes detour round it after the hull, always on the side away from the hull's centre.
  - I worked both check rows through the as-built detour code by hand:
    - swim astern becomes `Feet>RudderBladeA>RudderBladeB>HullA>LadderPort`, 57.4;
    - the new swim off stern, from (5, 33), gives the same route at 57.9. It proves the forced side: the ordinary rule would have put the vias inside the hull.
  - All other routes are unchanged.
  - I rejected the hull-plus-rudder union box, because it routes a swimmer beside the blade through the hull.
- **#23 (GuideTrail).** World rays now exclude every player's character, taken from `Players:GetPlayers()` at the tick and rebuilt only when the list changes.
  - Verification is by reading and the filter count. A multi-player play-test isn't possible through the MCP.
- **#24 (GuideTrailRules, GuideTrail).** A sample within 0.001 of a cell edge takes the highest of the cells it touches. That is deterministic and consistent with the "highest sample under the chevron" rule.
  - The new pure `cellSpan` is table-tested.
  - The slack is a named float tolerance, following the TOUCH_STUDS precedent, not a Balance row.
- **#25 (GuideRules, GuideView).** The new pure `ladderSide` applies the jumpSide hold, reusing Guide.SideHysteresisStuds.
  - GuideView changes one line and stays at 187 top-level locals.
  - 5 check cases.
- **#26 (walkthrough).** At step 6, aim the camera at the capstan with the Camera yaw snippet, then probe. The probe now reports `empty` frames.
  - Pass: samples ≥ 60 and empty ≤ 3. A probe with more empty frames is void, not a trail failure.
  - With the camera aimed, 6-7 drawn chevrons per frame are expected, so 60 samples over 30 frames is reachable.
- **#27 (Balance only).** The chevron is now 4/2.5/1 (WidthStuds 4, RowNarrowStuds 1.5). Half its width equals the pad, which cannot grow.
  - That removes the wing overlap at the mast, capstan, pedestal and rail. It also keeps swim chevrons 1 stud off the hull and rudder.
  - The ui-designer judges the captures. Round 2's 5/3/1 is a two-value rollback.
- **The luau-scripter must also update the Balance ObstaclePadStuds comment** to "route clearance from an obstacle; cannot grow (helm stand point); equals half the 4-wide chevron".
- **The luau-reviewer's focus and the playtester and computer-player pass lines** are in Build Order "M1 LOW round (cycle 8)". Everything cycle 7 built keeps its checks: the Trail table, the Visibility snippet and the tilt pass lines.
=== WAITING ON AIDEN ===
- None. For his review (not a gate): the arrowheads narrow from 5/3/1 to 4/2.5/1, and two Balance values restore 5/3/1.
PATCHES COMPLETE
