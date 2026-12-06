=== REVIEW REPORT ===
Cycle: giant-pumpkin v2 drop 4.1 "The fair comes alive", fix round 5 re-check (review 166, for playtest re-check 164 #1)
Studio: 754e0097-1180-41ce-9fb8-d2eb8a5377c0 (place "Giant Pumpkin Weigh-Off", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/166-luau-reviewer-drop4-1-fix5.md
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop4-1.md (decisions 36 and 37; 37 records the rule as built and replaces 36's wording)
Task: Focused re-check of fix round 5 (report 165) at 6dea240. Season.splashPoint now puts the own tend's WaterSplash beside the avatar: on the camera's side first, stepping out while the player's own character hides it.
Scope: FOCUSED — 1 script: Season (815 lines). I read in full:
- the three changed hunks;
- splashPoint and its one caller, prizeTended;
- faceGiant;
- the turn splashPoint must survive: Trail.faceToward, newFace, stepFace and yawOf.
8 integration points checked:
- ClientState.prizeBed and root;
- the six PrizeBeds' Soil and TendAnchor (Edit);
- PumpkinLook.slotPivot and SeasonService's Prize placement (673);
- Balance's Prize diameters (3-20);
- Balance.Trail's face tokens (FaceMinDegrees 60, FaceAsideDegrees 20, FaceSeconds 0.4);
- the gate file;
- the manifest;
- GrowerBeds.
Out of scope: the other 52 scripts, which are byte-identical (shown by the djb2 sum). GrowerBeds is 23653/1456831618, unchanged.
Completeness: every changed line was read. Season's tail (`return Season`) was confirmed in 161, and nothing past line 201 changed. Studio equals the mirror:
- 53 scripts with djb2 sum 115,539,164,118, equal to the manifest at 6dea240 (53 files, 35,520 lines);
- Season is 30943 bytes, 815 lines, djb2 3877900880, with `--!strict` on line 1;
- the mirror has no local changes.
Play session: none. Studio was idle in Edit at both of my checks.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED (reports/v2/gate-d41-fix5.json: 2026-10-17T07:57:07Z, 53 files, 0 findings, 0 blocking)

ISSUES: 0 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 0)

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Services.MonetizationService:385. The server is byte-identical.
- ProcessReceipt count: 1, at ServerScriptService.Services.MonetizationService:385.
- PolicyService: not applicable. There are no paid random items and no trading, and this round does not change that.
- Free text between players: none. This round adds no word players see; its new text is a code comment.
- Client-supplied amount/reward/position/outcome: none. There is no remote and no handler; splashPoint is client presentation.

VERIFIED CORRECT:
- Only these changed:
  - Season's header (26-27);
  - the four constants (98-104);
  - splashPoint's comment and body (152-201).
  - The diff stat shows only Season and the manifest. GrowerBeds is byte-identical.
  - splashPoint has one caller, prizeTended (552). The planting DirtPuff still bursts at `foot` (563).
- The right-vector sign (174):
  - `out` is anchor − foot, flattened: from the giant toward the player. The player faces −out.
  - Roblox's RightVector is LookVector × Up = (−f.Z, 0, f.X). For f = −out that is (out.Z, 0, −out.X), which is line 174.
  - Bed1-3 (anchor south of the giant) get −X; Beds 4-6 get +X. This matches decision 37's −X at Bed1.
- The camera-side choice, before Trail.faceToward's turn: firstSide (185) is the sign of (eye − root)·right, the camera's side of the bearing.
- The camera-side choice, after the turn:
  - newFace (Trail 222-245) turns the yaw by sign(off)·(|off| − lead), with lead > 0.
  - stepFace (274-295) orbits the camera about its focus.
  - So the turn ends lead short of the giant, on the side it started, and never crosses the bearing.
  - I worked it through for decision 29's own case: the player at the anchor facing away from the giant, the camera between them, off ≈ 180°. For a camera yaw deviation δ, firstSide = −sign(δ), and the turn also ends on side −sign(δ). Only an exact δ = 0 splits them (dot 0 gives +1, the wrap gives −π); that is a measure-zero case.
  - The camera-side point is the one the turn leaves beside the avatar. In P3 it sat 19° off the avatar's centre (Gold), while the other side's spot fell inside the avatar's outline (4 of 4 rays blocked). 165 works out 23° for a small giant.
- The ray runs from the pre-turn camera, because splashPoint (552) is called before faceGiant (553):
  - in a turn case that camera is more than FaceMinDegrees (60) off the giant, so the 2-stud spot on its side is taken;
  - the view after the turn then rests on the 19-23° above (see Not confirmed);
  - with no turn, the pre-turn camera is the final one, so the test is exact.
- The ray (186-194):
  - it is an Include filter holding only the own character (root.Parent), so only the player's own body and accessories can block it;
  - it runs from the camera's eye to 0.6 studs above each candidate, ending at the point;
  - other occluders are outside the rule by design (decision 37).
- The step-out bound: `across` takes the exact integers 2, 3, 4, 5, 6. Each is tried on the camera's side, then the other. That is at most 10 rays, then the fallback onRim(firstSide × 6) (200).
- Never inside the body:
  - onRim (175-178) puts a point exactly on the rim circle when |offset| ≤ radius: its flat distance is √(along² + offset²) = radius;
  - when |offset| > radius it puts the point at along 0, which is |offset| from the foot;
  - so the flat distance from the foot is never below the radius;
  - the radius is max(Size.X, Size.Z) / 2, read at the tend, after the server's ScaleTo;
  - the point's y is the body's bottom, on the soil.
- The soil bound on every Prize bed, checked in Edit:
  - all six PrizeBeds have a 24 × 24, unrotated Soil, centred under the giant's pivot. slotPivot puts the pivot at the soil's top centre, and SeasonService uses it for the Prize (673);
  - each TendAnchor is 13 studs off;
  - I tested radii 1.5 (PrizeMinDiameterStuds 3), 3, 5, 7.44 and 10 (PrizeMaxDiameterStuds 20), with offsets 2-6 on both sides;
  - every candidate lies on the Soil, with a worst margin of 2.20 studs.
- The nil paths:
  - no bed returns the foot (164-166);
  - an anchor at the foot returns the foot, with no division by zero (169-171);
  - no root or character gives 2 studs right on the rim, with no ray (179-183);
  - in first person the eye is inside the head, and a ray starting inside a part does not hit it. First person also hides the own body, so any spot shows.
- The cost: the work runs per own tend only (prizeTended, row 29): at most 10 raycasts against one model, one RaycastParams, one closure and at most five two-element tables. Nothing runs per frame. Planting also computes the point without using it, once a season.
- Conventions:
  - `--!strict`;
  - the four constants are named module locals beside Season's other presentation constants, accepted in decision 37;
  - StyLua and Selene are clean in the gate;
  - the types refine correctly: `character` becomes Instance after the nil return at 181.
- Play proof (report 165, final build) covers decision 37's rule. Frames 03-05 show the water beside the avatar, and the console was clean.

  | Run | Giant and camera | Splash | Rays blocked at the chosen spot | Rays blocked at the 2-stud spot |
  |---|---|---|---|---|
  | P1 | small, camera straight behind | 6 studs right, 2.94 beyond the rim, on the Soil | 0 of 4 | 4 of 4 |
  | P2 | Gold, camera straight behind | 4 studs right, on the rim | 0 of 4 | 4 of 4 |
  | P3 | Gold, after a turn from the left | 2 studs left, on the rim | 0 of 4 | the right-hand spot 4 of 4 |

- Not confirmed:
  - a small giant after a turn: worked out at 23°, not played;
  - an avatar wider than about ±19° of screen, after a turn. The ray ran from the pre-turn camera, so the 2-stud spot on the camera's side could then sit partly behind such an avatar. This is cosmetic;
  - occluders other than the own character, such as the bed beam's lantern (165 #2), are outside the rule.

WAITING ON AIDEN:
- None

FIX ORDER: n/a

VERDICT: PASS
