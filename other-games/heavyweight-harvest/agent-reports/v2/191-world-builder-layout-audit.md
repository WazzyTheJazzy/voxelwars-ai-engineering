=== LAYOUT AUDIT (report 191) ===
Cycle: giant-pumpkin v2, the layout pass before the Drop 5 build: the layout audit (report 191)
Studio: 10cb55cd-2935-4e9d-b161-040d05c6c578 (place "Giant Pumpkin Weigh-Off", placeId 94361761899405), live v586, read-only
Report path: T-Interactive/games/giant-pumpkin/reports/v2/191-world-builder-layout-audit.md (the Game Master files this text; I wrote no report file)
Figures: C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\games\giant-pumpkin\reports\v2\191-layout-audit\ : map-all.png, map-all.svg (whole reachable area, +-690), map-core.png, map-core.svg (x -232..402, z -236..236)
Task: measure where a player can go, what clutter they meet and how they reach each game. No redesign; one line per item on what the architect could consider.

HOW THE NUMBERS WERE MADE
- World: the live v586 is the repo's d5-02 dump (824 parts) plus 3 invisible TrailFence parts and Fairgoer4 moved (found by hashing all 827 live parts). Of the 827: 222 collide (130 solids 1.25-6.5 high, 59 slabs up to 1.25, 24 taller than 6.5, 9 invisible walls), 499 are visible and walk-through, 115 are invisible markers. Precise unions were measured by rays in Studio (TrailFences, bunting poles, arch and gate posts, bed fences, lantern posts). Terrain: an 8-stud scan to +-640 plus a 1-stud profile of the windmill hill. The Middle ring (merged sector unions) comes from world/d3-plan.json: 91 hedges, 335 trees, 65 furniture.
- Agents. Jumper: R15, WalkSpeed 16, JumpHeight 7.2, MaxSlopeAngle 89 (terrain never stops it; it clears solids up to 6.5 above its footing; it swims). Trail agent: the studio's no-jump agent (radius 2, height 5; steps up to 1.25; terrain steeper than 0.55 per stud blocks it). Avatar: no jump, radius about 1, used only where the trail agent has no route. Time = 3D length / 16 from the spawn pad centre (0, 0).
- Planner: my offline planner (1-stud grid, 16-neighbour Dijkstra, string-pulled routes, widths by exact ray casts against the footprints). Checked against the engine's PathfindingService on the 27 routes of the Drop 5 audit (from (0,1.2,0)): my trail-agent length is within 7 percent on 25 of 27 (median -1.7 percent). The two outside: Guess (the engine ran with the Prize Field gate leaf closed as saved; mine is the runtime state, open) and the farmhouse door (-11 percent). It does not share the engine's blind spot for obstacles under about 3 studs across (report 125): thin fences count here.
- Which world: "today" = v586 as it runs (SeasonService swaps the Prize Field gate leaf open; the saved file shows it closed). "A+B" = stages A (A01-A20) and B (B01-B06) of world/d5-21 and d5-23 applied, all 26 pieces, from their geometry; sizes the drafts do not give are my assumptions (UNVERIFIED). Stage A alone is within 2 studs of A+B on every route. The figures show A+B.
- Studio: read-only execute_luau chunks only (place assert first, nothing created or parented): part-hash walk, terrain scans, ray probes of the Precise unions and of the Plot 7, Prize Field and Glasshouse edges, 27 engine routes. No play session, no capture, no write; Studio is still the live v586.

FINDINGS FIRST (numbers in the sections below)
1. [HIGH] There is no boundary. The only things that stop a player are four invisible walls, 37.2-37.7 s from the spawn. Every visible fence is jumpable (the tallest fence-like solid is the Prize Field's 5.5-high corn wall; today's patch hedge strips are 5.0) and every hedge in the countryside is walk-through. A jumper reaches 99.46 percent of the 1,196 x 1,196 stud square inside the walls today (99.36 after A+B).
2. [HIGH] The walls are invisible and cut hills: 1,680 of their 4,800 studs (35 percent) stand where terrain is 4 or more high (up to 57), so a runner is stopped halfway up a slope with nothing to explain it. A12 puts a gate on the road and one 3-high hedge on the east hill; the other three walls stay invisible, and a 3-high hedge is hopped.
3. [HIGH] Outside the fair rim only 29 parts collide: 6 field fences, 2 field-edge fences, the stubble gate posts, 8 farmstead fences, 7 farmstead building parts (barn walls and roof, farmhouse walls, roof and chimney, silo body and dome), the windmill tower, 4 walls. 109 hedge segments (6,880 studs), 369 trees (34 near, 335 Middle), 6 poplar rows and 65 bales and scarecrows are all walk-through. What reads as a boundary is not one; none of the 109 hedges collides today.
4. [HIGH] Long green blocks (longest side at least 3x each other side): 40 live parts plus 91 Middle hedge segments = 131. 32 of the 40 are walk-through; the 8 that collide are the 4 corn-ring walls (5.5 high) and the 4 patch hedge strips (5.0 high, 8.5 after A14). Full list in 2b and the appendix.
5. [HIGH] The closed places leak. Prize Field: a 3.25-stud slot beside the gate. Glasshouse after A06: a 3.25-stud slot at the NW corner and a 7.25-stud gap at the SW corner (live rays confirm both). Plots 7 and 8: closed to walkers after A09 by 3-high fences, a jumper is inside at 6.9 s. Farm yard: openings 13, 28.75 and (A19) 8 wide. East stubble, East plough, South stubble: walk-through hedges, so their gates and gaps do nothing.
6. [HIGH] The no-jump way to the farm is a pinch, not the 6-stud lane. TrailFence_North's west end (x -65, z -51..-45.5) leaves a 4.0-stud mouth today and 3.75 after A09, under the 4.0 the trail agent needs. The lane behind it is 5.75 wide for 50 studs with Corn_W1 (a walk-through 5.5-high corn row) standing in it. If the engine refuses the mouth, no-jump routes to the farm go east and grow by 18-56 studs (farmstead gap 178 to 234, farmhouse 210 to 263, barn 204 to 257, duck nest 209 to 227).
7. [MEDIUM] Kite Hill: after B05 the trail agent has no route to the stand; an avatar has (408 studs, 25.5 s; the jumper 376 studs, 23.5 s). KiteSign (x 333, z 147..153) stands in the 6-wide corridor the top flight opens into and leaves 2.8 studs each side. The six FlyerSpots, the prompt anchor, KiteBench's two SitSpots and DuckSpot 16 are avatar-only.
8. [MEDIUM] Lane2Exit (74, 1, -134) lies inside PullSign (x 73.8..74.2, z -137..-131, y 0.5..4.5).
9. [MEDIUM] The five game spaces are tight and share edges with other places (section 4): the Guess cart's sign is 1.1 studs from Border.Bales and the pumpkin 2.5 from the week race board; the nest is 1.25 from the tractor field's west hedge; the pull camera stands 2 studs from the field fence with the big tractor's lap 4 studs in front of it; the pond fills a 90 x 90 garden with 4.5 studs of east bank.
10. [LOW] Four new GameSign boards (Regatta, Guess, Pull, Kite) are single Parts 0.5 above the ground with no stakes in the drafts.
11. [LOW] Every existing place is 2.2-13.1 s on foot (patches 2.8-4.0, stall 2.3, stage 2.2, Records Board 3.0, Prize Field gate 6.6, Glasshouse gate 6.7, Plots 6.2-6.3, Orchard 9.5-9.7, farm 11.1-13.1); the sites 7.7-13.1 s (Kite summit 25.5). No route has a bend tighter than 90 degrees (sharpest 90 at the Kite top, then 117 at bed 1).

1. REACH: WHERE CAN A PLAYER GO
Intended play area, as I read the architecture: core and districts, Plots 7-8, farm yard, paddock and pond, the five near fields, the pull lanes and the windmill hill. It has no continuous outer edge; its edges are the perimeters of those places (1d), and beyond them is open ground to the walls.

1a. Reachable area (inside the walls: 1,430,416 sq studs). Figures: red box = the jumper's edge; orange wash = reached only by a jumper; yellow = only by the thin avatar.
| agent | today | A+B |
| jumper | 1,422,658 (99.46 %) | 1,421,252 (99.36 %) |
| trail agent | 1,177,026 (82.29 %) | 1,176,256 (82.23 %) |
| avatar | 1,178,277 (82.37 %) | 1,180,216 (82.51 %) |
- The jumper's missing 0.5 percent is the footprints (plus a 1-stud margin) of 38 tall objects (barn, silo, farmhouse, windmill tower, stall body, Records Board, arch and patch gate posts, race boards, lantern posts, bunting poles, the walls). No enclosed pocket exists for a jumper.
- The no-jump gap (17.7 percent) is steep terrain (8 low mesas, windmill hill, far hills inside the walls) plus closed rooms: today the cow paddock (3,564 sq studs) and six prize beds (400 each); after A+B Plots 7 and 8 (1,486 each) and, for the trail agent only, the Kite summit (1,117).
- Time rings (jumper): 10 s 75,608 sq studs (5.3 %), 20 s 308,704 (21.6), 30 s 695,593 (48.6), 40 s 1,198,030 (83.8), 50 s 1,405,659 (98.3); farthest cell 54.1 s (NW corner). After B01 the pond adds 4,880 swimmable cells; the lane ropes do not stop a swimmer.

1b. The walls (Boundary_N/S 1200 x 80 x 4 at z +-600; Boundary_E/W 4 x 80 x 1200 at x +-600; CanCollide true, CanQuery false, Transparency 1)
| wall | nearest point | time | terrain at the wall |
| North | (0.5, -594.5) | 37.2 s | flat there; hill (4+ high) along 212 of 1,200 studs, up to 57 |
| South | (0.5, 594.5) | 37.2 s | flat there; hill along 332, up to 57 |
| West | (-594.5, 9.5) | 37.3 s | flat; the road crosses at z 52.7 (38.0 s); hill along 524, up to 56 |
| East | (594.5, 3.5) | 37.7 s | on the east hill, 22 high; hill along 612, up to 53 |
| corners | | 53.4-53.9 s | |
Trail agent: W 37.3, E 38.8, N 40.0, S 39.5 s.

1c. Straight lines out of the spawn today (the 8 main of 16 bearings). A runner meets only jumpable solids unless marked hard. Axis bearings reach the wall at 598 studs (37.4 s), diagonals at 846 (52.9 s).
| bearing | solids met before the wall (height) | walk-through hedges crossed | hill on the line |
| E | hay stack 3.3, stage deck 2, scale platform 3, scale base 6, stubble gate posts 3, stubble east fence 3 | 3 | east hill from x 570, 27 high |
| SE | lantern post 6, Patch 6 fence 4.3, Glasshouse back fence 3 (the invisible TrailFence corner at the patch gate clips the exact diagonal) | 7 | from 590, 39 high |
| S | hay stack 3.3, Patch 5 back fence 4.3, South corn fence 3 | 3 | none |
| SW | lantern post 6, Patch 4 fence 4.3 | 6 | none inside the wall |
| W | hay stack 3.3, stall counter 3, stall body 11 (hard), keeper 4.3; then nothing solid for 560 studs | 0 | none |
| NW | lantern post 6, Patch 1 fence 4.3, paddock south fence 3, paddock west fence 3 | 3 | from 586, 36 high |
| N | hay stack 3.3, Patch 2 back fence 4.3 | 2 | none |
| NE | lantern post 6, Patch 3 fence 4.3, Prize corn ring 5.5, week race board 10-11 (hard), 3 bed fences 1.5 | 2 | from 448, 13 high |

1d. Ways out. Time = jumper from the spawn. How: walk = an open gap; jump = a visible solid of that height; slope = terrain (never stops a jumper; the trail agent cannot climb a tier edge). Widths are exact clear widths.
| id | where | how | what stops a player there today | time |
| - | Prize Field corn ring, all four sides (1.5 x 5.5 x 111-127, CanQuery false so the camera sees through it) | jump 5.5 | a visible solid wall | nearest 6.3 s (80,-58); north 12.8; east 13.8-17.7 |
| X1 | Prize Field gate (90, -59.5) | walk, 9 clear between arch posts (10 between gate posts) | leaf closed in the saved file, open at runtime | 6.9 s |
| X2 | slot between the ring's SW corner and the gate's west post (82.4, -59.5) | walk (avatar), 3.25 wide, 10 long | nothing | 6.4 s |
| - | Glasshouse north, east, south fences (3 high) | jump 3 | visible fences; today the gate is a closed leaf 3.5 high | nearest 6.2 s (78, 58.5) |
| X3 | Glasshouse gate (90, 58.5) after A06 | walk, 10 wide | opened by A06 | 6.8 s |
| X4 | Glasshouse NW slot (81, 60.4), z 58.75..62.0 | walk (avatar), 3.25 wide | nothing (live rays) | 6.4 s |
| X5 | Glasshouse SW gap (81, 145.6), z 142.0..149.25 | walk, 7.25 wide | nothing (live rays) | 10.7 s |
| - | Glasshouse west edge, Hedge_West (3 x 3 x 80 at x 81) | today walk-through; A06 solid 3 high | today nothing | 6.4 s |
| - | Plots 7 and 8 | today walk in on three sides (78 % of the perimeter open); A09 jump 3 | today nothing; after A09 visible fences and a closed gate | 5.4 s at (-69, -48.5) |
| X6, X7 | Plot gates (-88, +-48.5) | closed leaf, jump 3.5 | visible | 6.3 s |
| X8 | farm yard south gap (-65, -142) | walk, 13 wide | nothing | 10.2 s |
| X9 | farm yard east side (-18, -156.6), z -170..-141.25 | walk, 28.75 wide, opens onto the pond | nothing | 10.1 s |
| X10 | Fence_YardWest gap (-112, -169.5), A19 | walk, 8 wide, into the paddock | the gap | 12.9 s |
| - | cow paddock today (3-high fences, no gate) | jump 3 | visible fences | 11.1 s |
| X11 | tractor field south (73, -110) | walk; the fence ends at x 70 today (68 after A19) and the east hedge is walk-through | nothing | 6.8-8.4 s |
| X12 | East stubble west side, gate (97, 0) | today Box gate posts seal it (3 high) but the hedge beside them is walk-through, so the whole x 97 line is open; A08 opens a 10-wide gate | nothing | 6.1 s |
| X13 | East stubble south fence gap (155, 50), A19 | walk, 10 wide; N, S, E fences are 3 high | visible fences | 10.4 s |
| - | East plough; South stubble | walk-through hedges only | nothing | 15.4 s; 7.9 s |
| X14 | South corn north fence gap (40, 118), A19 | walk, 8 wide; S and E hedges are walk-through | fence N and W, 3 high | 7.4-8.3 s |
| X15, X16 | Orchard: two free-standing 66-long fences (z 2 and z 28); A10 gaps x -154..-146 | the fences have open ends (x -190 and -124); the gaps are not needed | nothing encloses the plots | 9.5-9.7 s |
| X17 | lane mouths between Plots 7/8 and Patches 1/4 (-66.9, +-48.5) | walk, 4.0 wide today, 3.75 after A09 | the invisible TrailFence end | 5.3 s |
| X18 | the road at the west wall (-596, 52.7) | walk, 12 wide; A12 puts a closed gate (3.5) between two 20-long 3-high fences 2 studs in front of the wall | the invisible west wall | 38.0 s |
Fields: the 5 near fields and the 103 painted fields are open ground; at 8 of the 11 field and district edges above nothing stops a walker, and at the rest a 3-high fence is hopped.

1e. Hills (jumper; the trail agent cannot climb a tier edge: 1 to 3 studs of rise per stud)
| hill | height | foot / summit | note |
| windmill hill (360,152), tiers 8/16/24 | 24 | 19.6 s / 24.8 s | profile at z 151: ramps at x 285-292, 305-312, 325-332; summit plateau x >= 332 |
| 8 low mesas: (-384,184), (-155,400), (-240,-404), (348,-352), (484,-64), (60,-504), (128,496), and (-454,-194) merged into a far hill | 9-16 | 24.4-31.2 s / 27.2-31.7 s | reachable and empty |
| far hills crossing the walls: (-539,-229) 47 high, (501,312) 58, (-502,-480) 37, (100,588) 38, (342,-585) 65, (581,-422) 50, (-541,530) 57, (512,-597) 23 | 23-65 | feet 29.5-49.3 s; summits 41.4 s and 43.0 s, the others lie beyond the wall | the 28 far-ring hills are centred 600-860 out |
Architect line: decide the play-area edge once, as a visible solid boundary at the radius the games need (the sites end at x 348 east, z -148 north, z 150 south, x -212 west), or move the four walls in to it; give every wall stretch that stays a visible reason taller than a jump.

2. CLUTTER
2a. By kind (count, where, size in studs, collides, what it is meant to be)
| kind | count | where | size | collides | meant to be |
| Near hedges | 16 | field edges, x -164..337, z -152..205 | 3 x 3 x 32-128 (1,200 total) | no | field boundary hedgerows |
| Glasshouse hedges | 2 | x 81 and 174, z 62..142 | 3 x 3 x 80 | no (A06: yes) | the garden's west edge and an inner east hedge |
| Patch hedge strips | 4 | x +-22, z +-73 | 3 x 5 x 50 (8.5 after A14) | yes | screens between patch pairs; 1.5-wide dead slits run 50 studs on both sides |
| Prize Field corn ring | 4 | x 80..207, z -185..-58 | 1.5 x 5.5 x 111-127 | yes (CanQuery false) | the field's only wall |
| Corn rows in the lanes | 4 | x +-66, z +-75 | 1.5 x 5.5 x 39 | no | corn beside the patches' outer lanes; Corn_W1/E1 stand in the farm and access lanes |
| Pumpkin rows | 2 | (-52,-16), (-52,23) | 1.5 x 1.5 x 16 | no | low vines |
| Hub flower borders, lawn slabs | 4, 4 | the green | 2 x 1 x 45-49; 11 x 0.2 x 44 | no | edging and flat lawn stripes (every route leaves the green over a border) |
| Bale rows, district bales, patch stacks, hub stacks | 5, 5, 12, 4 | fields, district edges, patches, green | 4 x 3 x 9.4; 4 x 3 x 3-9.4; 3-5 x 3.3 | no; 1 of 5; no (A11 yes); yes | round bales, seats |
| Trees | 34 near (24 belt/copse, 13 parked by A01/A02) + 10 field + 6 poplar rows + 335 Middle | belts z +-105..112, road x -333..-67, Middle 242+ out | canopy 7-10 wide, 12-14 high (Middle scale 1.1-1.6) | no | scenery |
| Middle hedges | 91 | 8 sectors, 205-500 out | 3 x 3 x 32-140 (median 60; 5,520 total) | no | far-country field hedges |
| Middle furniture | 65 (61 bales, 4 scarecrows) | 4 sectors, 255+ out | bale 4 x 3 x 3 | no | bales and scarecrows |
| Ambient props | 28 parts | farm, fields | up to 7 | no | cows, ducks, tractor, scarecrows, reeds |
| Decor ghosts | 19 hub + 138 patch parts (42 solid) | green, patches | 0.5-6.5 | no | clusters, blankets, signs |
Nothing floats in the live world (report 120's check stands; a part-by-part scan finds only merged unions with supported canopies). The four drafted GameSigns float 0.5 above ground (finding 10).

2b. Every long green block (longest side at least 3x each other side, green), live parts. Name | centre (x, z) | size | collides
- Near hedges, all walk-through, 3 x 3: SouthCorn_S (0,203) 128; EastPlough_E (335,0) 128; EastPlough_W (245,0) 128; SouthStubble_S (-114,195) 96; SouthStubble_N (-114,105) 96; SouthCorn_E (63,160) 80; SouthStubble_W (-163,150) 80; EastPlough_S (290,63) 80; EastPlough_N (290,-63) 80; SouthStubble_E (-65,150) 80; EastStubble_W_N (97,-27) 48; EastStubble_W_S (97,27) 48; TractorField_W (1,-130) 32; TractorField_N_E (57,-151) 32; TractorField_E (75,-130) 32; TractorField_N_W (19,-151) 32.
- Glasshouse Hedge_West (81,102) and Hedge_InnerEast (174,102): 3 x 3 x 80, walk-through today.
- Prize Field corn ring, collides: North (143,-185) 127 x 1.5 x 5.5; East (207,-122) 127; West (80,-122) 127; South (152,-61) 111.
- Patches HedgeStrip_12 (-22,-73), _23 (22,-73), _45 (-22,73), _56 (22,73): 50 x 3 x 5.0, collide.
- Hub: FlowerBorder_North (0,-24) 49 x 2 x 1, _South (0,24) 49, _West (-24,0) 45, _East (24,0) 45; Lawn_1 (-17,0), _2 (-6,0), _3 (6,0), _4 (17,0): 44 x 11 x 0.2 (flat); all walk-through.
- Corn rows E1 (66,-75), W1 (-66,-75), W2 (-66,75), E2 (66,75): 39 x 1.5 x 5.5, walk-through. PumpkinRow_01 (-52,-16) and _02 (-52,23): 16 x 1.5 x 1.5, walk-through.
- Plus the 91 Middle hedge segments, each 3 x 3 x 32-140, walk-through, inside 8 merged HedgeSector unions: appendix. A12 adds EdgeHedge_East (x 596, z -60..60, 3 x 3 x 120, collides, jumpable) = 132.
Architect line: a long green block should either collide and bound something (and then stand over 7 high or be capped by posts) or be cut into plantings; the 8 colliding ones are the only candidates for a wall.

2c. Slits and traps (A+B, between two solids, 0.3-6 wide, 3+ long). Dead ends no avatar can enter: 8 channels 1.5 x 50 beside the four hedge strips; 1.75 x 80 between the Glasshouse east fence and Hedge_InnerEast; 2.5 x 3 mouths where the TrailFence gaps meet the strips. Tight but passable: 3.5 x 10 behind the open Prize gate leaf; 4.25 x 6 between the Glasshouse front fence and the benches; 5.05 x 6 between PullSign and the corn ring. 
Architect line: do not leave 1.5-wide slots beside long walls; widen to 6 or close.

3. NAVIGATION (no-jump routes from the spawn)
Method: trail agent (radius 2) unless marked A (avatar only) or J (jump only). Studs / seconds, today then A+B. Width = exact narrowest clear width on the A+B route; squeeze = under 6 studs. Bends: none under 90 degrees on any route. "Crosses" = walk-through objects a route passes through other than the spawn ring and the flower border every route leaves the green over. "Camera" = a solid, queryable, opaque part that a camera 12.5 behind and 9 up (yaw 0 and +-30) is pulled in by.
| id | to | today | A+B | jumper s | narrowest / squeezes | crosses | camera |
| S1 | Mill Pond dock (93,73) | 120 / 7.5 | 124 / 7.7 | 7.4 | 6.75 / none | pumpkin pile 3, pumpkin cluster SE (today the route also goes through the open west hedge) | none |
| S2 | Guess stand anchor (97.5,-82) | 133 / 8.3 | 133 / 8.3 | 8.1 | 7.08 / none | pumpkin pile 1 | FieldArch post, lantern posts (chainage 110-131) |
| S3 | duck nest (-3,-139) | 209 / 13.1 | 209 / 13.1 | 8.7 | 4.0 today, 3.75 A+B / the lane mouth and lane (chainage 84-133) | Corn_W1 in the lane, AutumnTree_01 | none |
| S4a-c | pull lanes 1-3 east ends (72,-126/-134/-142) | 163-179 / 10.2-11.2 | same | 9.3-10.3 | 7.06 / none | none | none |
| S5 | Kite stand (334,148) | J 376 / 23.5 (no no-jump route) | A 408 / 25.5 (no trail-agent route) | 23.5 | 5.59 / one at (330.3,153.1), cheek and KiteSign; bend 90 at the top | East stubble west hedge, Middle hedge sector 5 | signpost board, KiteStand |
| P1-P6 | patch gate fronts | 64/4.0, 47/2.9, 63/4.0, 63/4.0, 45/2.8, 63/3.9 | same | 2.8-4.0 | 10.95, 16.99, 12.5, 11.81, 16.82, 12.21 / none | leaf pile (P3), pumpkin cluster S (P5) | signpost board (P6) |
| SEED | stall customer mark | 37 / 2.3 | 37 / 2.3 | 2.2 | 16.99 / none | none | none |
| STAGE | stage steps foot | 35 / 2.2 | 35 / 2.2 | 2.2 | 16.7 / none | none | new signpost boards at 16 and 30 |
| REC | Records Board foot | 48 / 3.0 | 48 / 3.0 | 3.0 | 19.27 / none | picnic blanket | none |
| FIELD | Prize Field gate front | 106 / 6.6 | 106 / 6.6 | 6.6 | 6.76 / none | none | none |
| BED1 | Prize bed 1 tend spot | 208 / 13.0 | 208 / 13.0 | 11.8 | 3.25 / the side slot (10 studs), 3.75 at (82.5,-73.5) lantern post and ring, 3.77 at (102.2,-141.4); bend 117 | pumpkin pile 1 | gate and arch posts, lantern posts, race board face, garland post |
| GLASS | Glasshouse gate front | 106 / 6.7 | 107 / 6.7 | 6.6 | 6.74 / none | none | signpost board |
| ORCHN, ORCHS | Orchard picnics (-150,-10), (-150,38) | 152 / 9.5, 156 / 9.7 | same | same | 16.5 / none | hub corn stalks and scarecrow; poplar row 2 | stall body |
| PLOT7, PLOT8 | plot gate fronts | 100 / 6.3, 100 / 6.2 | same | same | 18.1, 18.8 / none | none | none |
| PLOT7in, PLOT8in | inside the plots (-88,+-62) | 112 / 7.0, 111 / 6.9 | J 110 / 6.9, J 109 / 6.8 | 6.9, 6.8 | 5.86 at the mouth today | none | none |
| FARMY | farm yard south gap | 178 / 11.1 | 178 / 11.1 | 9.9 | 4.0 today, 3.75 A+B / lane mouth and lane | Corn_W1 | none |
| FARMH | farmhouse door front | 210 / 13.1 | 210 / 13.1 | 10.5 | same | Corn_W1 | none |
| BARN | barn front | 203 / 12.7 | 204 / 12.8 | 11.6 | same | Corn_W1 | none |
Points where a player must jump: none on a trail-agent route. Where the route cannot be walked: the Plot interiors after A09 (hop FenceRun_FrontRight, 3 high, at (-75,-49)); the Kite stand today (the hill flank, 23.5 s) and for the trail agent after B05 (section 4). The planner prefers the 3.25-stud slot to the 9-wide Prize gate (about 5 studs shorter); the engine's radius-2 agent would take the gate. If the Plot 7 mouth is refused, S3 becomes 227 / 14.2, FARMY 234 / 14.6, FARMH 263 / 16.4, BARN 257 / 16.0.
Architect line: measure the lane mouth in Studio after A09 and give the farm a no-jump route that does not depend on a 3.75-4.0 pinch.

4. THE FIVE GAME SPACES (A+B; footprints from my drafts)
Camera frames at 70 degrees vertical: 102 wide at 16:9, 113 at 844x390. Yaw is left (-) to right (+).
G1 Pumpkin Regatta (Mill Pond). Footprint x 90..168, z 63..136: dock 6 x 1 x 64 (x 90..96), water 72 x 68 (x 96..168), 7 rope posts, banner posts (166.5, 70/134) 7.5 high, benches 6 x 2 x 2 at (112,64) and (140,64), sign 6 x 4 x 0.4 at (96.5,66).
- Within 10 studs: Glasshouse front fence 3 high (4.3 from the footprint), open gate leaf 3.5 (5.3), gate posts 5.5, Hedge_West solid 3 (7.5), front-left fence (7.4), Hedge_InnerEast solid 3 (4.5), east fence (9.3), pumpkin pile 4 (7). The garden is 90 x 90 inside; banks: west 7.5 beside the dock, north 4.25 behind the benches, east 4.5, south 13.
- Spectators: 3,079 sq studs of free ground within 15 studs (W 711, E 564, N 578, S 1,226); 153 within the 12-stud bubble of the start prompt; 4 seats (2 benches).
- Approach: SouthWalk, GlasshousePath, the 10-wide gate; 124 studs, 7.7 s; enters the bubble at (88, 61.3) heading 68 degrees, 11 wide.
- Camera (80, 14, 102) looking +X: above the west hedge line. In frame, nearest first: dock posts d18, benches d49 (left), Glasshouse front fence d47 (left), East stubble south fence d57 (left, outside the garden), finish banner posts d92 (7.5 high, at yaw -21 and +20), Hedge_InnerEast d101, east fence d107, back fence d109 (right), bale row d114, Middle copse 8 and hedge sector 5 d115-132 (right), EastPlough hedges d168-174, the windmill d280 at yaw +11; far hills 4-5 degrees over the horizon. No solid between the camera and the boats.
G2 Guess the Weight. Footprint x 94..111, z -88..-73.8: cart 8 x 6 (x 101..109, z -85..-79, hay top 1.5), stake (98.5,-79), sign 6 x 4 x 0.4 at (97,-74), the mystery pumpkin up to 11.4 across (x 99..111, z -88..-76).
- Within 10: Border.Bales 3 high (1.1 from the sign), week race board face and posts 10-11 high (2.5 from the pumpkin footprint, 5.5 from the cart), lantern posts 10 high (8.5).
- Spectators: 1,240 sq studs within 15 (W 340 on the FieldPath and lawn, E 487 in the field, N 198, S 215); 236 within 12 of GuessAnchor; no seat.
- Approach: down the FieldPath from the 9-wide gate; 133 studs, 8.3 s; enters the bubble at (91.6,-71.7) heading 288, 15.3 wide (10.3 narrowest in the last 30).
- Camera (90, 9, -70) toward (105, 3, -82): sign d7 (bottom centre), corn ring south side d11 (right edge, 5.5 high), bales d12, stake d13, cart d16, week race board d22 (left of centre, 10 high), lantern posts d39, prize race board d41, bed fences d49-72, hay benches d55-63, garland d73. No blocker (the stake is the subject).
G3 Lost Ducklings (the nest). Footprint: NestBox 2.5 x 4 x 2.5 (x -4.25..-1.75, z -144.25..-141.75), MotherDuck 3 x 1.75 solid (x -2.5..0.5, z -148.9..-147.1), HomeMark (-3,-149) 0.5 from her, PondReactAnchor (6,-146), the existing pond x -19..13, z -166..-148 (wadeable). The 16 DuckSpots are spread over the map.
- Within 10: Hedge_TractorField_W (x -0.5..2.5, z -146..-114, walk-through) 1.25 east of the nest; Hedge_TractorField_N_W over the pond's NE; ducks 3 and 6; FullPullBunting south post (16,-147) 10 high, 8.5 east; reeds 8.8; the farm yard's east opening (x -18) is 1 stud west of the water.
- Spectators: 788 sq studs within 15 (W 229, E 324, S 235, N 0 = water); 140 within 12 of the HomeMark.
- Approach: from the south over open bank; 209 studs, 13.1 s through the lane mouth (227 / 14.2 if refused); the jumper's straight line is 140 / 8.7. Enters at (-5.7,-138.1) heading 327, 30 wide.
- No GameCamera. Spot checks: DuckSpot 4 (-18,-44.6) sits 0.4 from the Records Board and 0.9 from TrailFence_North; DuckSpot 16 and the HomeMark are the odd ones (avatar-only; 0.5 from the mother).
G4 Tractor Pull. Footprint x 12..74.2, z -147.5..-120: chalk lanes (z -126, -134, -142), tractors 4.5 x 3.5 (x 59.75..64.25), sleds 5 x 2.5 (x 65..70), bunting posts (16, -121/-147) 10 high, PullSign 0.4 x 6 x 4 at x 74, the access track 8 wide at x 69..77.
- Within 10: the tractor field's hedges (east x 75 at 0; north z -151 at 2-3.5) all walk-through; the big tractor's lap along z -116 (body, wheels, trailer 2-5 from the lane 1 chalk, z -122); Prize Field corn ring west side (x 79.25, 5.5 high, 5 from the sign); duck pond ducks and reeds 8.7-9; the tractor field south fence z -110 (9.8).
- Spectators: 2,567 sq studs within 15 but only 124 within 12 of lane 2's prompt (the track x 69..79 and the lane-end apron); no seat; the lanes themselves are game space.
- Approach: NorthWalk east end, the lane x 66..79, through the field fence gap x 68..78; 163-179 studs, 10.2-11.2 s; enters the bubble at (70.9,-123.8) heading 273 (north), 15.7 wide (9.6 narrowest in the last 30).
- Camera (40, 12, -112) looking -Z: 2 studs north of the field fence line, 4 from the big tractor's lap. In frame: idle tractors d25-36 (right edge, yaw 32-63), east hedge d35, west hedge d39 (left), north hedges d39, PullSign d39, bunting south post d42, reeds d52, NestBox d52 and MotherDuck d54 (far left), ducks, garland beams d67, corn ring north d82, yard east fence d83. The silo (yaw -51) is at the left edge of the 844x390 frame; the barn (yaw -60) is outside it. Blocker: Tractor2 (3.5 high) clips the line to lane 2's sled by 0.3.
- Defect: Lane2Exit (74,1,-134) is inside PullSign.
G5 Kite Hill. Footprint x 330..348, z 133..178: stand 4 x 2 x 5 (x 336..340, z 143..145), rack 11.5 x 1 (x 336..347.5, z 142.5..143.5), bench 2 x 6 (x 333..335, z 133..139), sign 0.4 x 6 x 4 at x 333, flyer line x 338, z 156..176; steps: three flights of 8 rises, 6 wide (z 148..154), x 274..330, cheeks 1 wide.
- Within 10: windmill tower (12.8 x 12.3 x 22) 6.5 from the footprint, sails 2.6 (they turn over the flyer line), door 6.8; terrain 16-24 (the tier-3 ramp is within 10 of the west edge).
- Spectators: 1,451 sq studs within 15 (W 327, E 399, N 86, S 639); 242 within 12 of the prompt; 2 seats (the bench).
- Approach: SouthWalk, the East stubble south fence gap (155,50), open ground to the foot (274,151) at 20.5 s, three flights to the summit. Trail agent: none. Avatar: 408 studs, 25.5 s; enters the bubble at (327.3,152.4) heading east, 6.0 wide at entry, 5.0 narrowest in the last 30. Terrain profile at z 151 matches the flights: tier tops 8.0 at x 292-304 and 16.0 at x 312-324, summit 24.0 from x 332; flight 1 ends 2 studs short of the first plateau, flights 2 and 3 end at the plateau edges.
- Camera (326, 30, 166) looking +X and up: 13 above the ramp. In frame: rack d25 (left edge), windmill sails d26, tower d30, door d31 (left of centre, yaw -34..-8), Middle hedge sector 5 d150, copse 7 d158 (right), copse 8 d187, balloon d373 at its home; far hills 5-6 degrees over the horizon. The stand (yaw -61) is outside the frame; the six flyer spots (yaw +-40) are inside. No blocker.
Interaction points checked against solids (A+B): Regatta anchor, dock exits, bench SitSpots, GuessAnchor, PumpkinMark (on the cart, by design), lane starts, FlyerSpots: clear except Lane2Exit in PullSign. Regatta lane starts and PondCentre are in water, by design. Avatar-only (no trail-agent route): Kite anchor, FlyerSpots 1-6, KiteBench seats, DuckSpot 16. DuckSpot 10 (paddock) and 8 (pond east strip) need the A19 gap and the 4.5-wide east bank (trail agent reaches them at 14.5 s and 15.2 s).
Architect line: give each game 10 studs of clear ground on the sides where players stand and move the neighbours that sit within 1-4 studs (Border.Bales, the tractor field hedge, the field fence behind the pull camera, the east hedge at the pond).

5. FIGURES
- map-all (2401 x 2401): the whole area inside and around the walls: red box = walls and the jumper's reach edge, orange and yellow wash = the no-jump reach boundary, red dots X1-X18 = ways out, orange dots = hills with height and foot time, magenta outlines = the 131 long green blocks, green bars = walk-through hedges and corn, routes in blue (sites) and teal with seconds and narrowest width, orange boxes = the five game footprints.
- map-core (1902 x 1416): everything inside the outer fences plus the Kite summit; same marks, plus orange dots where a route is under 6 wide and the game cameras with their frame cones.

6. ONE LINE PER ITEM FOR THE ARCHITECT
1 Edge: choose the play-area boundary once, visible and over 7 high, at the radius the games need, before more content.
2 Walls: where they stay, give each stretch a visible reason (hedge line, crest, gate) and keep them off hill faces.
3 Hedges: for each of the 109, decide collide-and-bound or become plantings; today all look like walls and none stops anyone.
4 Long green: a long green block either collides and bounds a place or is cut into plantings; the Hub lawn slabs and borders are flat edging, not blocks.
5 Closed places: give each district one rule and close or keep open on purpose the Prize slot, Glasshouse NW and SW, the yard's 28.75-wide east side.
6 Gates and gaps: A08, A10 and A19 change nothing while the neighbouring hedges and fence ends are open.
7 Farm lane: measure the Plot 7 / Patch 1 mouth after A09 (3.75 against 4.0) and keep Corn_W1 out of the lane.
8 Kite: open at least 4 studs each side of KiteSign at the top of flight 3.
9 Pull: move PullSign or the exit marks so Lane2Exit is not inside it.
10 Game spaces: clear 10 studs where players stand (Guess bales, nest hedge, pull camera fence, pond east bank).
11 Signs: add the stakes the table names or lower the four boards to the ground.
12 Middle ring: keep it as backdrop; the nearest hedge is 205, tree 242, bale 255 studs out, but the Kite route crosses a Middle hedge (sector 5, about 285 studs along).
13 Cameras: the pull camera's frame is crowded on its right edge (tractors, sign, hedge, bunting post) and the Guess frame holds the race boards and lantern posts; check both before building.

UNVERIFIED (assumptions; none changes a headline number except as noted)
- Draft pieces without a size: dock rope posts (1 x 1 x 3 at x 95.25..96), HayWagon 5 x 4 x 3, KiteRack height 6, StepCheeks tread + 3, RoadEnd gate and fences 3-3.5, benches 6 x 2 x 2, KiteStand 4 x 2 x 5, GateOpen leaf heights. The Kite squeeze depends on KiteSign (6 wide at x 333) and the 1-stud cheeks; the 3.75 lane mouth on Plot 7's fence at x -69 and the TrailFence end at x -65 (live rays: fence ends at about -69.0).
- The trail agent's 4.0 needs and my grid resolution cannot separate a 3.75 mouth from a 4.0 one; Studio cannot test it until A09 exists.
- Terrain steepness: 0.55 per stud on the 8-stud scan outside the windmill hill; hill-top claims for the mesas rest on it (consistent with report 120's D9).
- Camera catchers use a 12.5 behind, 9 up camera at yaw 0 and +-30; real camera yaw is the player's choice.
- Precise unions of the stall, stage and Records Board frame use their measured bounding footprints; the Prize gate leaf is modelled open (runtime), closed in the saved file.
- Players spawn at their own patch's ArrivalPoint in play; all times here are from the green's spawn pad.

APPENDIX: the 91 Middle hedge segments (number:(centre x, z) length orientation; each 3 x 3, walk-through)
HedgeSector_01 (9): 1:(-396,-246) 40 E-W; 2:(-332,-246) 64 E-W; 3:(-298,-208) 72 N-S; 4:(-234,-192) 40 N-S; 5:(-348,-162) 64 E-W; 6:(-262,-132) 56 N-S; 7:(-284,-94) 40 E-W; 8:(-220,-162) 64 E-W; 9:(-186,-134) 52 N-S
HedgeSector_02 (17): 1:(-180,-442) 56 E-W; 2:(-150,-404) 72 N-S; 3:(-116,-442) 48 E-W; 4:(-90,-404) 72 N-S; 5:(-260,-358) 56 E-W; 6:(-230,-318) 76 N-S; 7:(-198,-358) 44 E-W; 8:(-174,-318) 76 N-S; 9:(-262,-270) 52 E-W; 10:(-174,-248) 40 N-S; 11:(-182,-196) 32 N-S; 12:(-90,-328) 56 N-S; 13:(-128,-290) 72 E-W; 14:(-90,-272) 32 N-S; 15:(-50,-418) 60 E-W; 16:(-18,-390) 52 N-S; 17:(-50,-354) 60 E-W
HedgeSector_03 (10): 1:(74,-384) 64 N-S; 2:(32,-342) 80 E-W; 3:(74,-312) 56 N-S; 4:(198,-458) 140 N-S; 5:(106,-378) 44 E-W; 6:(158,-378) 36 E-W; 7:(178,-330) 92 N-S; 8:(242,-330) 92 N-S; 9:(268,-378) 32 E-W; 10:(190,-236) 72 N-S
HedgeSector_04 (12): 1:(242,-194) 44 E-W; 2:(266,-176) 32 N-S; 3:(386,-330) 44 N-S; 4:(332,-298) 72 E-W; 5:(370,-266) 60 N-S; 6:(332,-226) 72 E-W; 7:(370,-200) 48 N-S; 8:(402,-238) 44 E-W; 9:(314,-166) 36 E-W; 10:(334,-132) 64 N-S; 11:(410,-132) 64 N-S; 12:(410,-40) 96 N-S
HedgeSector_05 (9): 1:(202,194) 52 E-W; 2:(230,224) 56 N-S; 3:(260,122) 32 E-W; 4:(258,170) 36 E-W; 5:(278,206) 68 N-S; 6:(406,18) 84 E-W; 7:(450,52) 64 N-S; 8:(280,250) 80 E-W; 9:(390,282) 60 N-S
HedgeSector_06 (14): 1:(38,254) 60 E-W; 2:(70,276) 40 N-S; 3:(34,306) 68 E-W; 4:(70,334) 52 N-S; 5:(34,370) 68 E-W; 6:(70,390) 36 N-S; 7:(122,254) 84 E-W; 8:(202,262) 52 E-W; 9:(230,290) 52 N-S; 10:(122,326) 84 E-W; 11:(166,368) 80 N-S; 12:(202,326) 52 E-W; 13:(282,322) 84 E-W; 14:(326,366) 84 N-S
HedgeSector_07 (11): 1:(-298,326) 52 N-S; 2:(-178,200) 56 N-S; 3:(-250,272) 64 N-S; 4:(-210,238) 60 E-W; 5:(-130,246) 76 E-W; 6:(-214,360) 88 N-S; 7:(-186,314) 36 E-W; 8:(-124,314) 64 E-W; 9:(-2,274) 44 N-S; 10:(-46,306) 68 E-W; 11:(-10,336) 56 N-S
HedgeSector_08 (9): 1:(-454,62) 92 E-W; 2:(-262,114) 92 N-S; 3:(-214,106) 76 E-W; 4:(-174,134) 52 N-S; 5:(-298,254) 68 N-S; 6:(-336,298) 72 E-W; 7:(-242,200) 56 N-S; 8:(-206,170) 52 E-W; 9:(-270,238) 36 E-W

TOTAL PART COUNT: 827 live (nothing built; the drafts' A+B world would be 867 of 880)
SPAWN: Map/Hub/SpawnLocation at (0, 1.5, 0), unchanged
REMOVED: None
ROLLBACK: nothing to roll back in Studio (read-only). Repo: four figure files under reports/v2/191-layout-audit/ (delete the folder to undo); no commit made.
WAITING ON AIDEN: None

READY FOR REVIEW
