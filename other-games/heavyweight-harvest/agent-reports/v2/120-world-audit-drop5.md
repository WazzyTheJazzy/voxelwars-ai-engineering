=== WORLD AUDIT (giant-pumpkin v2 drop 5, step 0) ===
Cycle: giant-pumpkin v2 drop 5 "the fair's games", step 0: a world audit (world-builder, READ-ONLY)
Studio: 73b7c827-a7bd-4eeb-b16d-89d18dce8cca (place "Giant Pumpkin Weigh-Off", placeId 94361761899405, GameId 10770294697)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/120-world-audit-drop5.md (returned inline; the Game Master files it)
Task: find every broken piece in Workspace.Map (real defects, dead props, closed places), plan the map as a whole, capture it, and re-check buglist #13 #17 #21 #23 #27 #28 #30 #44 #48 #52 #54 #56
BUILD TYPE: none (read-only audit)
CHANGED IN STUDIO: nothing. Map is still 824 BaseParts, Layout "Drop4", lighting as found. Only the Studio camera moved; it is back on the pose it had (331.5, 500.2, -409.9), FOV 70, Scriptable (d5-98).
TOTAL PART COUNT: 824 / 880 (Drop 3 cap; 835 is the worst case after the opening swap; hard limit 1,200)
SPAWN: Map/Hub/SpawnLocation at (0, 1.5, 0), 6 x 1 x 6, the only SpawnLocation
ROLLBACK: none needed
WAITING ON AIDEN: None

RUN NOTE
- Your restart message (the run "stopped on an API rate limit before the audit began") reached me after the audit was finished. I did not repeat it. Everything below was measured in this session and is on disk: 42 captures plus the plan drawings in T-Interactive/games/giant-pumpkin/reports/v2/120-world-captures/ and the chunks in T-Interactive/games/giant-pumpkin/world/d5-*.
- While the Drop 4 playtester held play sessions, Edit calls failed with "Edit datamodel is not available in Play mode". I waited, did the geometry offline from a saved part dump, and ran the remaining chunks when Edit came back. At my last call Studio was in Edit.

SUMMARY
1. Nothing floats, sinks, sits flush or leaves a gap: 0 of 824 parts. 0 slits between floors, 0 enclosed terrain pockets, no trap (the 13 narrow slots are 1-2 stud pinches, 3 studs long or the patch hedge lanes a character cannot enter).
2. 12 numbered defects, all LOW (D5 becomes MEDIUM the day a closed district opens). The one visible surface defect is Z-fight hatching from doubled voxel cells (barn corners, poplar canopy bases). The most player-relevant is the tree belts that put the camera inside foliage behind all six patches.
3. The "closed" places are barely closed. Plots 7 and 8 are a gate in a 38-stud fence with open ground on three sides. Market Lane has no gate. The Glasshouse Garden is open on its west side (a walk-through hedge); a non-jumping agent walks to its centre. Every fence is 3 studs (patches 4.25) and every closed leaf 3.5, and JumpHeight is 7.2.
4. Every countryside prop is mute. There is no Seat, ClickDetector, Script or Sound under Map. The only prompts are 90 on the patch slots (Plant, Water, Instant Grow x 30), 1 Seed Stall, 6 prize-bed Tend. Props move (sails, balloon, tractor, ducks, cows, scarecrow hats, corn) but nothing answers a player, and the cows and the tractor are silent (no Audio rows).
5. The terrain smooths the 8-stud hill tiers into ramps, so hills and mesas can be climbed (windmill summit 26.2 s). Invisible walls at +/-600 cut across hills and across the road.
6. Room for games: 11 spots (MAP PLAN). The big flat rooms are the Glasshouse 100 x 92, East stubble 136 x 100, East plough 90 x 126, South corn 125 x 85. Three districts sit 2.8-3.0 s from a corner patch's gate.
7. Buglist: gone #13 #17 #21 #23 #28. World part done, code part not testable in Edit: #30 #44. Partly: #27. Still open: #48 #52 #54 #56.
8. Budget: 45 parts of headroom under the cap (880 - 835). Parts that could come back: 20 (every second belt tree, D1), 22 reserved-district Edge parts if a district is redesigned.

STATE AUDITED (d5-01, d5-03, d5-04, d5-07)
- Edit mode, not running. Workspace holds Map, Terrain, Camera (no template Baseplate or SpawnLocation). Map attribute Layout = "Drop4", the pre-opening dressing: closed Prize Field gate leaf, no Halloween dressing. The open and Halloween pieces are parked in ServerStorage.SeasonParked (14 pieces, incl. ScarecrowCostume and 6 CostumeHats); Drop4Stage is empty.
- 824 BaseParts (528 unions, 90 MeshParts = the six NPC rigs, 206 Parts incl. the SpawnLocation): Ground 1, FairPaths 32, Hub 199, Patches 269, MorePatches 15, MarketLane 7, GlasshouseGarden 11, FestivalField 54, Countryside 236 (Near 177, Middle 42, Far 17).
- Tags: SeasonalDecor 135, PatchSlot 30, Patch 6, PrizeBed 6, FreePatchDecor 6, CountryMover 16, FairNpc 6, GrowerPumpkin 3, CameraPoint 9. 18 PointLights (6 Hub and 12 patch lantern posts).
- 97 ProximityPrompts: per patch slot Plant, Water, Instant Grow (range 12, 90 in all), the Seed Stall ShopPrompt (range 15), 6 TendPrompts (range 12). All are off in Edit except the shop.
- Player (d5-07): WalkSpeed 16, JumpHeight 7.2 (JumpPower 50, UseJumpPower false), AutoJump on, MaxSlopeAngle 89, camera Classic with occlusion Zoom, StreamingEnabled false, FallenPartsDestroyHeight -500.
- Light: ClockTime 16.5, Brightness 2.2, fog 300..900 plus haze (Atmosphere density 0.35, haze 1.8): everything past about 300 studs is veiled.
- Terrain (10-stud scan over +/-640, 129 x 129): 0 misses, 7 water cells (the duck pond), highest 65 at (310, -640). Ground under the core and under every district and field rectangle is flat (below 0.5 stud): Plot7/8 24 samples, MarketLane 70, Glasshouse 110, FestivalField 182, East stubble 150, East plough 117, South corn 117, South stubble 90, Core 483.
- Walking surfaces: GreenFloor 76 x 76 (top y 1), StageYard x 35..66 z -41..41, WestYard x -62..-35 z -14..21, NorthWalk and SouthWalk x -112..96 z -48..-35 and 35..48, patch aisles, FestivalPath and GlasshousePath x 86..94, FieldPath and BedWalk. Floors top at y 1, terrain at y 0.

DEFECTS (numbered; all LOW unless stated)

D1 [LOW] Tree belts put the camera inside foliage behind every patch (buglist #54 note 2)
- Where: Countryside.Near.AutumnTree_01..10 (north belt, trunks at z -104/-108, x -60..62) and AutumnTree_11..20 (south belt, z +104/+108). Canopies are 7 x 7 x 7 at y 5..12, CanCollide false. The patch back fences stand at z -97.5 and +97.5 (Patches.Patch1.FenceRun_Back), so a canopy is 2.5-6.5 studs behind a fence.
- Evidence: capture defect-camera-ends-inside-the-tree-belt-behind-the-north-patches.jpg (camera (-12, 9, -110): an orange canopy fills the right half). The six SpawnCameraMarks sit at y 9.1, inside the canopy band, and canopies do not collide, so the occlusion rule never pulls the camera out.
- Impact: working a back-row slot (Slot5, z -88/+88) and looking toward the green leaves the camera in leaves. Core loop, 6 of 6 patches.
- Fix (world-builder): drop every second tree of both belts (10 trees = 20 parts back for Drop 5), or move both belts 10+ studs outward (20 pivot rows, 0 parts), which pushes the tractor field's south fence and hedges (FieldFence_TractorField_S z -110, Hedge_TractorField_W/E z -130, north hedges z -151) out with them. The LeafSource belt parts follow.

D2 [LOW] Doubled voxel cells: Z-fight hatching in 8 models (d5-17)
- Where: models in T-Interactive/shared-assets/voxel/models/giant-pumpkin/*.json whose parts fill the same cell:
  - Barn: Walls and Trim share 28 cells, 56 exposed faces, red #c8473a vs cream #f3e3c3.
  - Poplar: Trunk and Canopy share 4 cells, 8 faces, brown vs yellow.
  - AutumnTree: 9 cells, 8 faces.
  - FairArch: Posts and Beam 16 cells, Posts and Pumpkins 5 cells.
  - Farmhouse: Roof and Chimney 4 cells.
  - Tractor: Body and Trim 10 cells, 22 faces.
  - CartPony: PonyBody and PonyMane 4 cells, 8 faces.
  - Scarecrow: Post and Body 14 cells, 12 faces.
  (AppleTree, PineTree and TreeClump also double cells but show no face: invisible.)
- Placed as: Farmstead.Barn and .Farmhouse, PoplarRows.PoplarRow_01..06, FieldTrees.AutumnTreeNew_01..10, FairPaths.FairArch, Animals.Tractor, Animals.Scarecrow_01/_02, FairPaths.SeedCart.Pony.
- Evidence: captures defect-barn-front-corner-trim-and-wall-share-cells-closeup.jpg (saw-tooth seam up the corner) and defect-poplar-trunk-meets-canopy-hatching-z-fight-closeup.jpg; hatch lines are also visible at every canopy base in district-fairpaths-the-country-road-west-through-the-poplars-to-the-fair-arch.jpg (right foreground). The other models are counted from the JSON, not separately captured.
- Impact: shimmering 0.5-1 stud lines on corners and canopy bases in every countryside view. No gameplay effect.
- Fix (world-builder, 0 parts): drop the duplicate cell from the lower-priority layer in each JSON (or let VoxelBuilder skip a cell an earlier part filled), rebuild those unions in place (same names, pivots, property rows). The same pass keeps Drop 5 models clean.

D3 [LOW] Road copse trees fused into the poplar rows and standing on the SouthWalk
- Where: AutumnTree_22 (-84, 2) sits inside PoplarRow_01 (x -113..-69, z 3..5): its crown overlaps the row's canopy by 4.5 studs and the trunk by 2.5. AutumnTree_23 (-76, 30) overlaps PoplarRow_02's canopy by 2.5. AutumnTree_24 (-90, 36): trunk base 1 stud below the SouthWalk surface and 2.5 studs onto it, crown overhanging the walk. AutumnTree_21 (-72, -6) is clear.
- Evidence: captures defect-road-copse-tree-inside-the-poplar-row-north.jpg and defect-tree-trunk-standing-on-the-south-walk.jpg; overlap analysis (d5-12); probe d5-24: the trunks are walk-through.
- Impact: a visible oddity on the road to the arch, 6.9 s from the green. No collision.
- Fix (world-builder, -2 to -6 parts): delete AutumnTree_22 and _23 (the poplars already line the road) and move _24 six studs north (z 30), or delete all three.

D4 [LOW] Fairgoer4 and the growers hide the Records Board and each other (#54 note 3)
- Where: Hub.People.Fairgoer4 at (-14, 4.2, -43), Home "Board", stands 8 studs in front of the Records Board face (x -21.5, z -51.5..-39.5, y 2..10). Fairgoer1-3 at (58, 14/20/26) stand 6 studs apart, trolleys 3 studs east (x 61).
- Evidence: capture defect-fairgoer4-stands-on-the-records-board-corner.jpg (from the north walk his torso covers the lower right rows). Growers: geometry only; no separate frame kept (the frame I took did not read clearly).
- Fix (world-builder, 0 parts): move Fairgoer4 to z -36 (beside, not before, the board). Widen the growers' spacing only after checking the Drop 3 C1/C2 lane limits; the tap trail passes 18.3-39.1 studs from them today (#28).

D5 [LOW today, MEDIUM the day a district opens] Box-fidelity gate unions seal their openings (#56)
- Where: MorePatches.Plot7.Edge.FarmGate.Posts, Plot8.Edge.FarmGate.Posts, GlasshouseGarden.Edge.FarmGate.Posts (12 x 5.5 x 0.5, fill 17% of the box), Countryside.Near.FieldFences.Field_GatePosts_EastStubble (1.5 x 3 x 6.5, fill 25%). New: FestivalField.WeekRaceBoard.Posts and PrizeRaceBoard.Posts (Box, 1.5 x 11 x 11, fill 26%).
- Evidence: rays across each opening, 14 of 14 hit for the four gate pieces (control FestivalField.Entrance.FarmGate.Posts, Precise: 4 of 14, the posts only). Race boards: 21 of 21 rays at y 1.0-2.8 under the face hit (d5-05, d5-20). Engine probe d5-24: the gate gaps at (-88,-48.5), (90,58.5) and (97,0) are solid.
- Impact: none today (closed gates, decoration). An opened gate in these districts or the stubble would be a wall. Under each race face a 3-stud gap is filled by an invisible block; no standard avatar fits a 3-stud gap anyway.
- Fix (world-builder, 0 parts): set CollisionFidelity PreciseConvexDecomposition on the five Posts pieces as recorded property rows when each opens (as d4-90 did for the field's Entrance.FarmGate.Posts). The closed leaves (Box, 3.5 high) stay.

D6 [LOW] The "closed" places are not closed (d5-24, d5-21, d5-06)
- Glasshouse Garden: Hedge_West (x 81, z 62..142) and Hedge_InnerEast (x 174) are walk-through; the east fence, back fence and front fences are solid but 3 studs high; the west edge has no fence. The Trail-type agent (cannot jump) finds a 168-stud route to the garden centre (10.5 s).
- Plot 7 and 8: Edge is only a 38-stud front fence (two 13-stud stubs, a 12-stud post line, a 10 x 3.5 leaf) and one walk-through bale. The other three sides are open ground. A non-jumping route to Plot 7's centre is 121 studs (7.5 s).
- Market Lane: no gate by design (architecture-v2-drop3 line 351: "the road runs past"). Fences only along the road sides; plots open behind (non-jumping routes to the plot centres: 159 and 166 studs).
- Impact: the closed look does not hold up. A game that needs a closed door must build the enclosure, not only the gate.
- Fix: architect decision per district when it gets a game (the Edge parts are 22 of the 824).

D7 [LOW] Decor collision is inconsistent (decision 11: "decor a player can walk into collides") (d5-05, d5-24: engine results, not flags)
- Solid: Hub.Decor.HayBaleStack_01..04, FestivalField Border.Bales, HayBench_1/2, PumpkinPile_1/2, CornRing_*, all fences, patch HedgeStrips, Signpost post and boards, farmstead buildings.
- Walk-through: Hub Scarecrow, CornStalks_01/02, Green_Picnic_*, Green_PumpkinCluster_*, Green_SpawnRing, patch decor (HayBaleStack, CornStalks, FreeDecor), Near bales, pumpkin piles, hedges, trees, poplar rows, animals, tractor, and every Middle-ring copse, hedge and furniture piece (probed at plan samples).
- Impact: the same prop (a hay bale) is solid on the green and a ghost in the patches and the fields, so touch teaches nothing.
- Fix: architect decision. Scenery outside the fair stays walk-through (state it in B5); any prop a game anchors becomes solid (one property row each).

D8 [LOW] Invisible walls at +/-600 cut across hills and the road
- Where: Countryside.Far.Boundary_North/South (1200 x 80 x 4 at z -/+600) and Boundary_East/West (4 x 80 x 1200 at x +/-600): CanCollide true, CanQuery false, Transparency 1.
- Evidence: terrain continues past them (0 misses to +/-640). At z 0 the east hill is 29 studs high at x 600 and 39 at x 608 and beyond. The road (12 wide) runs on past the west wall (the plan carries it to x -1024). 28 far-ring hills (radius 600-860) and the balloon (650, 150, 0) lie beyond. Captures defect-east-boundary-invisible-wall-halfway-up-a-far-hill.jpg and defect-country-road-runs-on-past-the-invisible-west-wall.jpg. Probe (600, 30, 0): solid.
- Impact: a wanderer stops 40 s out (east wall 40.1 s) with nothing to explain it. Likely only for a player who follows the road out.
- Fix (world-builder, +4 to +8 parts): a visible stop where the road and the hills cross the line (hay bales or a fence across the road and a hedge across the hill at x +/-596), or move the wall to the first ridge crest. The architect picks.

D9 [LOW, a design assumption fails] Hills and mesas can be climbed
- Where: the windmill hill (centre (360, 155), tiers y 0/8/16/24), the 8 low-ring mesas (9-16 tall), far hills inside the walls.
- Evidence: architecture-v2-drop3 line 187 says each tier is "8 studs or more so it cannot be jumped". The smoothed terrain makes each edge a ramp: the windmill flank rises 1 to 8 studs over 6 studs. MaxSlopeAngle is 89. A jumping agent reaches the summit in 26.2 s (419 studs, 34 waypoints, 6 jumps of 2.5-3.5 studs); a non-jumping agent finds no path. Low-ring mesa profile at z -510: ground 2 at x 20, 8.1 at x 21, 13 at x 28, flat top 68 studs across (d5-08).
- Impact: the windmill door and the mesa tops are reachable and empty (dead props 1 and 15). The summit looks back at the fair.
- Fix: none needed. Use the summit and the mesas as places (spots 8 and 11), or add terrace walls (terrain edit, architect).

D10 [LOW] Four generated furniture scarecrows have no head and a floating hat
- Where: Middle-ring furniture sectors: scarecrows at (120, -225.2), (148.7, 281.9), (-299.1, 92.3), (-35.3, 328.5) (d3-plan sectors 1, 2, 3, 3). 61 bales share those sectors.
- Evidence: capture deadprop-middle-ring-furniture-scarecrow-north-of-the-prize-field.jpg: a red body on a post, arms, and a yellow hat slab about 1 stud above it. Probe at (120, 3, -225.2): open.
- Fix (world-builder, 0 parts): rebuild the sector unions that hold them (merged, so +0) with the voxel Scarecrow's head and hat, or without scarecrows.

D11 [LOW] #54 notes 1 and 4: 5-stud hedge strips are jumpable; the spawn pad reads as a blank stage
- Where: Patches.HedgeStrip_12/23/45/56 (3 x 5 x 50 at x -22 and 22, z -73 and 73): JumpHeight 7.2 clears 5 studs. Hub.SpawnLocation (0, 1.5, 0), 6 x 1 x 6, sand #e8c27a inside Green_SpawnRing; the SpawnPadMark decal is not legible in the frames.
- Evidence: geometry; capture district-hub-green-from-the-spawn-looking-east.jpg shows the plain pad.
- Fix: strips 8.5 studs tall, or accept (a shortcut only; Aiden's call, decision 58). Mark the pad (a Neon ring or pumpkin mark, +1 part).

D12 [INFO] Edit-state look differs from play on the patches; the HUD draws on every Edit capture
- Where: Patches.PatchN.SlotN.PriceSign (24) and FreeDecor ShowPumpkin1-3 (18), Scarecrow, HayBale are all visible in the saved state. By the code read (GardenService.releasePatch): a free patch hides every PriceSign and shows FreeDecor; a claimed patch parks FreeDecor and shows only the next-to-buy sign. Players never see both.
- Evidence: 12 sign and pumpkin overlaps of 1.5-2.1 studs (Slot2 and Slot3 signs vs ShowPumpkin2/3, all six patches); capture district-patches-free-patch-3-from-the-northwalk-edit-state-signs-and-decor-both-shown.jpg. The StarterGui HUD (the "Next ribbon: 250 lbs" chip, the bag badge "5") appears on every Edit capture.
- Impact: only the saved file, Studio previews and thumbnails. None in play.

CHECKED AND CLEAN
- Floating: the 87 "floating" hits are canopies on trunks, lintels on posts, sails on a hub, signs on stakes, Edit-state signs, and the balloon (meant to fly). 0 real floaters.
- Sunk, buried, flush (top within 0.06 of terrain) or sliver (under 0.15 thick) parts: 0. The 18 "sunk" flags are merged sector unions (copses, hedges, crowns) whose bounding boxes span hills, so a single tree cannot be judged from the instance tree. No frame shows a buried or hovering tree.
- Slits under 1.5 studs between floors: 0. Enclosed terrain pockets: 0. 1,792 narrow terrain strips exist, all between patch soil beds (2 wide, 14 long).
- Pieces overlapping by more than 0.25 stud: 152 pairs. All are intended (fence corners, posts into aisles, lantern posts, NPCs against their trolleys) or Edit-state (D12). The only visible ones are D3.
- Unanchored: only the six NPC rigs. Invisible solids: BuntingPoleColliders (poles only, fill 0.00), RecordsBoardRearFill, the four boundary walls; all intended.
- Camera blockers: the six GateLintels no longer block (#21). Collidable queryable opaque pieces near the core are the Signpost boards (y 2.9-8.8, 3.6 x 1.4) and NPC torsos; a flicker at most.
- District intrusions: no generated tree, hedge or furniture touches a district rectangle (2-3 stud margin).

DEAD PROPS (what a player can walk up to; none does anything when reached)
Times are from the green (spawn pad) with a jumping path agent at 16 studs/s (d5-06). "Ghost" = walk-through by the engine probe (d5-24).

1. Windmill. Countryside.Middle.Windmill: tower (360.9, 35, 155.4) on the 3-tier hill centred (360, 155), summit 60 x 48 at y 24; door (356.2, 26, 153.8) 2 x 4 x 2; lit window (356.6, 36, 154); sails 20 x 20. Reach 26.2 s (419 studs, 6 jumps; no non-jumping path). Invites: go in, climb the sails, a lookout. Today: the sails turn; the tower is solid (Box, 54% fill); door and window are overlays.
2. Hot-air balloon. Countryside.Far.HotAirBalloon, home (650, 150, 0), envelope 20.8 x 24 x 20.8. Unreachable: beyond the east wall, 150 studs up. Invites: ride it, wave, drop a gift. Today: it flies its BalloonLap and shows as a dot over the patches and the stubble.
3. Barn, farmhouse, silo. Barn (-80, -180) 16 x 14 x 24 with an 18 x 7 x 26 roof; farmhouse (-36, -166.5); silo (-60, -191.5) 10 x 21 x 10 plus a dome to y 26 and a ladder (3 x 21 x 1, CanCollide false, not a Truss). Reach: yard gap (south side, x -71.5..-58.5) 11.1 s, barn front 12.9 s, farmhouse door 14.6 s. Invites: walk in, climb the ladder. Today: solid blocks (Box: the barn walls are a 13%-fill shell made solid); chimney smoke; the bird flock circles (BirdLoop at (-60, 50, -180)).
4. Cows (4). Paddock x -170..-112, z -205..-135, no gate: Cow_01 (-160, -190), _02 (-148, -172), _03 (-130, -186), _04 (-138, -150). Reach 14.6 s (hop the fence). Invites: pet, feed, milk. Today: they graze and turn; silent (no CountryMoo audio row); ghosts.
5. Ducks (3), pond, reeds. Pond (-3, -157) 32 x 18 (water 0.7 deep, wadeable); Duck_1..3 on DuckLoop; reeds (14, -158) and (-20, -150). Reach 13.5 s. Invites: feed, catch, fish. Today: they paddle with PondRipple; ghosts.
6. Tractor and hay trailer. Tractor field x 1..75, z -151..-110; TractorRoute holder (6, 0.5, -116); body at (12, 0, -116). Reach 12.1 s. Invites: ride, tow, hop on the trailer. Today: it drives its lap with CartDust; silent (no CountryPutter row); ghost.
7. Scarecrows. Hub (-58, -11) with CornStalks (-49, +/-10) in the stall yard; 6 patch scarecrows (free patches only); countryside (-150, 130) and (40, 160); 4 furniture ones (D10). Reach: hub about 4 s, countryside 12.3-12.6 s. Invites: dress it (SeasonParked holds a costume and 6 hats), swap hats. Today: countryside hats sway; ghosts.
8. The green's picnic and pumpkin spots. Picnic_North (-3, -12) and Picnic_South (9, 19) (5 x 4 blanket and basket); clusters NW (-29, -22), W (-15, 1.5), S (-4.5, 26.5), SE (29, 22.5); minis NE (12, -20), SW (-30, 17.5); hay stacks (0, +/-26) and (+/-20, 0); leaf piles (29.5, -31.5) and (-18.5, 37); signpost planter (15, 6). Reach 0.8-2.5 s. Invites: sit, stack, climb, rake, photo spots. Today: nothing. Blankets, clusters and piles are ghosts; the 4 stacks are solid (4.25 high, hoppable).
9. Patch decor. Each patch: HayBaleStack and CornStalks (ghosts); each free patch: 3 ShowPumpkins, a scarecrow, a hay bale. 3-4 s. Today: swapped by GardenService, nothing else.
10. Field fences and hedges. 8 FieldFences (3 high, solid), Field_FairEdgeFence_North/South at x 67.75 (opening z -6..6), 14 Near hedges (3 x 3, ghosts). Fields: East stubble x 102..238 z -50..50 (gate (97, 0), sealed by D5), East plough x 245..335 z -63..63, South corn x -62..63 z 118..203, South stubble x -163..-65 z 105..195. Reach: stubble gate 6.5 s, South corn 14.3 s, plough 20.8 s. Invites: open the gate, hide in the hedge, hop the fence. Today: nothing; fences solid, hedges ghosts.
11. Bale rows, pumpkin piles, benches. Bales_01..05 at (130, -20), (170, 25), (210, -15), (-100, 140), (30, 210) (4 x 3 x 9.4, ghosts); PumpkinPile_01-04 flank the Prize Field and Glasshouse gates ((80 and 100, -54), (80 and 100, 54)); _05/_06 at the arch (-192, 0 and 30), ghosts; Prize Field PumpkinPile_1/2 and HayBench_1/2 (100, -126/-134) are solid. Reach 6.3-12.6 s. Invites: sit, roll, stack. Today: nothing (no Seat exists).
12. Middle-ring copses, hedges, furniture. 12 copse sectors (335 trees), 8 hedge sectors (91 hedges), 65 furniture pieces (61 bales and 4 scarecrows), merged into unions. Reach from about 8 s out. Invites: hide, gather. Today: nothing; ghosts.
13. Trees. 6 poplar rows along the road (x -113..-69 at z 4 and 26, then the curve to (-312, 49)), 24 AutumnTrees (the two belts and the road copse), 10 AutumnTreeNew field trees. 4-6 s. Invites: shake for leaves, climb, hide. Today: DriftLeaves over the belts only; ghosts.
14. The road, the FairArch and the cart road. 12 wide from (-62, 15) through the arch (-200, 15; posts 20 x 16 x 2, sign, bunting) to the west wall and beyond. Cart route (-344, 38) to CartStop (-46, 15). Arch 12.4 s. Invites: follow it out, a threshold. Today: the cart drives it; the arch has a sign; past the arch nothing for 400 studs.
15. Low-ring mesas. 8 mesas at radius 400-520, 9-16 tall, flat tops about 68 across (sample top y 13 near (60, -510)). About 32 s or more (513 studs straight, not path-measured). Invites: climb, look back. Today: reachable and empty (D9).
Also alive but not interactive: the Signpost (four fixed words), the weigh-in display and boards (text by script).

CLOSED PLACES (Bounds, Connection, Edge from d5-03, d5-02; engine from d5-24; times from d5-06 and d5-21)

MorePatches.Plot7
- Bounds x -107..-69, z -98..-48 (38 x 50 = 1,900 sq studs), flat. Connection (-88, 1.1, -45), looks -Z, on the NorthWalk. Reserved for a later Patch 7 (architecture-v2-drop3 line 349).
- Edge (5 parts): FarmGate.Posts and Gate at z -48.5, FenceRun_FrontLeft (x -107..-94) and FrontRight (x -82..-69), one walk-through Bale (-100, 1.5, -53.5).
- From the walk: a closed gate and two 13-stud stubs on the walk's north edge, with open grass behind. The barn and silo stand on the horizon straight north (capture closed-plot7-gate-from-the-northwalk.jpg). The walk ends at x -112 in open grass.
- Space and sight lines: 1,900 sq studs of flat leafy grass, open to the north (farmstead 80+ studs away), west (road and poplars) and east (a 6-stud lane to Patch1's fence). Reach: gate 6.6 s, stall 4.9 s, Patch1 gate 2.8 s, centre 7.5 s.

MorePatches.Plot8
- Mirror: Bounds x -107..-69, z 48..98, Connection (-88, 1.1, 45), looks +Z, on the SouthWalk. Edge (5 parts) at z 48.5. Gate 6.3 s, Patch4 gate 2.8 s, stall 4.6 s.
- From the walk: the same gate, with AutumnTree_24 (D3) beside it and the South stubble field beyond (capture closed-plot8-gate-from-the-southwalk.jpg).

MarketLane
- Bounds x -190..-124, z -30..60 (66 x 90). Connection (-124, 0.1, 15), looks -X, on the country road. No gate: the road runs past.
- Edge (4 parts): FenceRun_NorthPlot (z 2) and FenceRun_SouthPlot (z 28), both 66 long and 3 high, and Bales_NorthPlot (-170, -6) and Bales_SouthPlot (-170, 34), ghosts.
- From the road: two long fences either side of a 26-stud lane, bales behind them, the red FairArch at the far end (-200, 15) (capture closed-marketlane-from-the-road.jpg). The plots are unfenced on their other three sides.
- Space and sight lines: two plots of 66 x 32 (2,112 sq studs each) plus the lane (66 x 26) that is the SeedCart's road; the cart passes along z 15 and swings 11.1 studs at CartStop. Reach: Connection 8.2 s, plot centres 9.9 and 10.3 s, FairArch 12.4 s.

GlasshouseGarden
- Bounds x 78..178, z 58..150 (100 x 92 = 9,200 sq studs), flat. Connection (90, 1.1, 58), looks +Z, at the end of GlasshousePath. There is no glasshouse in it.
- Edge (8 parts): FenceRun_FrontLeft (x 78..84), FarmGate Posts and Gate (x 84..96), FenceRun_FrontRight (x 96..178), FenceRun_East (x 177.5), FenceRun_Back (z 149.5), Hedge_West (x 81) and Hedge_InnerEast (x 174), both ghosts.
- From the path: a gate in a long fence, a pumpkin pile either side, an empty meadow behind it (captures closed-glasshouse-gate-from-the-path.jpg and closed-glasshouse-garden-interior-over-the-fence.jpg). The windmill on its hill is visible from the garden.
- Space and sight lines: the largest enclosed flat room within 11 s of the green; the north-east part lies inside the weigh-in cone (nothing over 8 studs there). Reach: gate 6.9 s, Patch6 gate 3.0 s, stage 5.8 s, centre 10.5 s.

MAP PLAN
Plan drawings (reports/v2/120-world-captures/): map-plan-core-annotated.png and .svg (x -230..390, z -235..235) and map-plan-all-annotated.png and .svg (+/-680). Legend: dark brown = solid (a player stops or hops), green = walk-through scenery, sand = walks and yards, hatched orange = closed places, green dashed outline = the open Prize Field, purple dashed rings = 4, 8, 12, 16 and 20 s from the green (straight line), red = the weigh-in cone (from (19, 0) looking +X, half-angle 35 degrees, to 300 studs, nothing over 8 studs), orange dashed = the cart route, brown dashed = the tractor route, pink numbered dots = the candidate spots below.

Walk times from the green (jumping agent, seconds)
- Stall 2.3, Stage 2.3, Signpost 1.0, Podium ViewMark 2.6, Records Board 3.0. Patch gates 2.9 (Patches 2 and 5) to 4.0 (1, 3, 4, 6).
- Plot7 gate 6.6, Plot8 gate 6.3, Market Lane Connection 8.2, FairArch 12.4, Glasshouse gate 6.9, Prize Field gate 6.7, Prize bed 1 14.1, bed 6 16.7, race board (week) 10.0.
- Farmstead yard 11.1, barn front 12.9, duck pond 13.5, paddock cows 14.6, tractor field 12.1, East stubble gate 6.5, East plough 20.8, South corn 14.3, windmill hill 26.2, east wall 40.1.

Walk times between places (seconds, d5-21)
```
from\to  Green Stall Stage P1gate P3gate P4gate P6gate Plot7 Plot8 Market Glass Field Beds Farm Mill
Green          2.3   2.3   4.0    4.1    4.0    4.0    6.6   6.3   8.2    6.9   6.7  13.8  10.3 26.2
Stall                4.5   3.0    5.9    3.0    5.7    4.9   4.6   6.5    8.7   8.6  15.7   9.6 28.1
Stage                      5.9    3.1    6.0    3.2    8.5   8.3  10.4    5.8   5.9  12.7  13.1 25.4
P1gate                            5.7    5.7    7.9    2.8   6.9   6.6   10.7   8.6  15.8   6.4 29.9
P3gate                                   8.0    6.3    8.6  10.3  11.7    7.2   3.0  10.1  10.1 25.6
P4gate                                          5.6    6.6   2.8   5.8    8.5  10.7  17.8  12.0 27.9
P6gate                                                10.5   8.4  11.6    3.0   7.2  14.8  14.2 22.4
Plot7                                                       6.0   4.5   13.5  11.4  18.5   6.1 32.6
Plot8                                                             3.2   11.4  13.0  20.1  11.9 30.7
Market                                                                  14.2  14.5  21.7  10.7 33.5
Glass                                                                         6.9  13.9  17.6 18.9
Field                                                                               7.8  11.9 24.1
Beds                                                                                     13.0 26.6
Farm                                                                                          35.5
```
Each corner patch gate is 2.8-3.0 s from a district gate (P1-Plot7, P4-Plot8, P3-Prize Field, P6-Glasshouse). The tap trail from the six gate fronts to the Podium ViewMark never comes within 18.3 studs of a grower or trolley (d5-18).

Constraints a game must respect
- Weigh-in cone: from (19, 0) toward +X, half-angle 35 degrees, 300 studs: nothing over 8 studs. The East stubble and plough, the Glasshouse's east part and the Prize Field's south edge lie in it; the windmill hill's first tier already touches it (decision 19).
- Cart: straight along z 15 from (-344, 38) to CartStop (-46, 15), swinging 11.1 studs at the stop. Keep z 8..22 clear along Market Lane. CornStalks_02 and PumpkinRow_02 already clip it (#52).
- Tap trail: its agent cannot jump, so 3-stud fences block it. Patch routes: 12 checked, all succeed.
- Fences are 3 studs (patches 4.25) and leaves 3.5: hoppable. The patches' gates, aisles and 8-stud lanes are the Trail's corridors.
- Marks that scripts read, do not move: SpawnLocation, SpawnCameraMark x 6 (y 9.1, z +/-83.8), ArrivalPoint x 6, HostMark x 6, PromptAnchor x 30, TendAnchor x 6, CustomerMark (-35, 1.1, 0), ViewMark (37, 1.1, -19), PodiumMark (42.5, 1.1, -12), WeighCameraMark (19, 14, 0), CartStop and Waypoint01-07, the Routes holders (TractorRoute, DuckLoop, BirdLoop, BalloonLap), LeafSource parts, the 9 CameraPoints, district Bounds and Connection.
- Prompts: range 12 (15 for the shop); the prompt style is Custom. No Seat or ClickDetector exists to reuse.
- Budget: 824 now, 835 worst, cap 880, hard limit 1,200; the Drop 4 opening swap is part of the 835.
- Players: 6 per server.

Candidate spots (numbers match the pink dots on the plan)
1. Market Lane: two plots of 66 x 32 plus a 66 x 26 lane. 8.2 s from the green; stall 6.5 s, Patch4 gate 5.8 s. The lane is the cart's road. FairArch at the far end. No gate.
2. Plots 7 and 8: 38 x 50 each, flat, open on three sides. 6.6 and 6.3 s; Patch1 and Patch4 gates 2.8 s, stall 4.9 and 4.6 s. They are the two reserved patch plots (Max Players 6 today), so using one spends the reserve.
3. Glasshouse Garden: 100 x 92, flat, fenced; the biggest room. 6.9 s; Patch6 gate 3.0 s; stage 5.8 s. East part in the cone; the west hedge is the real entrance.
4. East stubble and East plough: 136 x 100 and 90 x 126. Gate 6.5 s, plough 20.8 s; the stage yard's east edge is 2 s from the gate. In the cone: low props only. Gate (97, 0) needs the D5 fix; the fair-edge fence has a 12-stud opening at x 67.75.
5. Tractor field: 74 x 41 with the tractor's lap and the pond at its north-west corner. 12.1 s. The belt and fence at its south edge are D1.
6. Farmstead: yard 94 x 70, paddock 58 x 70, pond 32 x 18. 11-15 s; Patch1 gate 6.4 s. Solid shells; yard gap 13 wide on the south side; animals silent.
7. South fields: corn 125 x 85 and stubble 98 x 90, two scarecrows. 12-14 s. The south belt stands between them and the patches.
8. Windmill hill: summit 60 x 48 at y 24. 26.2 s. A far reward place; the sails turn; door and window are overlays.
9. The green: 76 x 76 (45 x 45 inside the flower ring). 0 s. Crowding risk: the arrival, the signpost and the weigh-in view.
10. The road: 12 wide, x -112 to -344 and on, poplars both sides, the arch at (-200, 15). 12.4 s to the arch. A linear track (a relay or a race), but it is the cart's road.
11. Low-ring mesas: 8 mesas, flat tops about 68 across, 13 high. 32 s or more. A remote expedition.
Not a candidate: the Prize Pumpkin Field (Drop 4's).

BUGLIST RE-CHECK
- #13 GONE. 24 sight lines (6 SpawnCameraMarks at y 9.1 to Slot1's four top corners): none meets a lantern post. Three of the four lines per patch meet one piece each: ShowPumpkin1 or 3 (FreeDecor, parked once the patch is claimed) or Slot3's PriceSign (a thin sign, shown only while Slot3 is next to buy). The CartRoute is the Drop 3 route (straight along z 15); WestPath is gone.
- #17 GONE. At 844 x 390 from each SpawnCameraMark the patch's own GatePosts cover 5.5% of the frame at screen x -0.04..0.26 (a centre-right sliver); the neighbours' posts 3.6% at the edge. Nothing fills a third of the view; the largest solids are floors (NorthWalk 21.6-38.7%, aisle 15.5%).
- #21 GONE. All six GateLintels are CanCollide, CanQuery and CanTouch false (y 15..16); the OwnerSign (y 16..18) is CanCollide false; the RibbonRail board is transparent. Only the GatePosts (Precise, 14% fill) can occlude.
- #23 GONE for the patches. All 30 patch FenceRun_* and the 4 HedgeStrips are Box (0 Precise). The Climbing state itself cannot be seen in Edit; the play proof is architecture-v2-drop3 line 790. 21 other collidable unions are Precise (FairArch posts, BuntingPoleColliders, StallBody, StageDeck, RecordsBoard BoardFrame, 6 GatePosts, FieldArch, Entrance.FarmGate.Posts, 6 BedFences, two lantern-string posts); none has been reported to climb, none is climb-tested here.
- #27 PARTLY. Blank: ScaleDisplay.DisplayGui (3 labels), RecordsBoard Row1 and Row2 (Row3 reads "Your giant could be here" with a pumpkin emoji: a fixed invitation, not sample data), Podium plates (5 labels each). Still sample: ReplicatedStorage.Assets.Ui.ScaleCount ("PumpkinPal", "Golden Lumina", "312 lbs") and 36 StarterGui labels with digits (coins 4,860, +49, "Next ribbon: 250 lbs", badges 5 and 2, the satchel index "9 of 28 found", gift tiles). Owners: world-builder done; experience-designer for the template and HUD.
- #28 GONE. 12 tap-trail routes (6 gate fronts and 6 arrivals to ViewMark, no-jump agent): all Success, 27-131 studs; closest approach to any grower or trolley 18.3-39.1 studs (Patch6 is nearest at 18.3 to Fairgoer3; Patches 1-5 stay 33.6 or more). It was 0.00-2.30.
- #30 WORLD PART DONE. Hub.SeedStall.StallMat (9 x 0.2 x 12 at (-32.5, 1.1, 0), #a98a45, ghost) marks the customer zone in front of the counter. The bubble's 10-stud gate is code and cannot be tested in Edit.
- #44 WORLD PART DONE. Plates 5 x 2.5 x 0.2 (Plate3 5 x 1.9) at x 44.9, z -19/-25/-13; each PlateGui carries a GrowerMark label (size 32) beside Place 48, Name 46, Lbs 38, Empty 34 (canvas px). Phone-scale legibility needs a play frame.
- #48 STILL THERE. Signpost boards unchanged at 3.6 x 1.4 x 0.4 (four boards near (15, 6)), words at canvas size 64 (Seeds, Patches, Records) and 48 (Weigh-Off). Records Board rows 40 (Title 58, Sub 44). Race boards' Sub notes 28 on 600 x 420 (#62).
- #52 STILL THERE. CornStalks_02 centre (-49, 4, 10) is 3.81 studs from the CartStop footprint (needs 5; the wagon's rear corner enters it by 0.9). PumpkinRow_02 centre (-52, 0.75, 23), z 22.25..23.75, x -60..-44: 7.25 from CartStop but inside the pony's 11.1-stud +Z swing (needs z 26.5 or more, or end at x -58). Neither has moved since Drop 3.
- #54 STILL THERE (all four notes): D11 (hedge strips jumpable, blank pad), D1 (belt canopies), D4 (Fairgoer4 and growers).
- #56 STILL THERE. Plot7, Plot8, Glasshouse FarmGate.Posts and Field_GatePosts_EastStubble are Box with 14 of 14 rays hit (D5). New: both race boards' Posts.
Counts: gone 5, world part done 2, partly 1, still open 4.

CAPTURES (42 JPG at q88, 2272 x 1153, plus 4 plan files, in T-Interactive/games/giant-pumpkin/reports/v2/120-world-captures/, absolute C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\games\giant-pumpkin\reports\v2\120-world-captures\)
Open 1-10 first. 1-30 are the defects, closed places and dead props; 31-42 are the district and CameraPoint frames. Player-height frames use eye = walk height + 4.5 (floor 5.5, terrain 4.5, windmill hill 28.5, mesa 17.5). Each line gives eye to look-at. Studio's HUD draws on every frame (D12), and the dressing is the pre-opening one.
1. overview-ground-CameraPoint.jpg (0,170,200 to 0,0,0): the whole fair and its fields from above; the big empty rectangles, the farmstead, the Prize Field.
2. closed-glasshouse-garden-interior-over-the-fence.jpg (100,5.5,63 to 130,2,112): a 100 x 92 empty meadow inside the fence; windmill on the horizon.
3. closed-plot7-gate-from-the-northwalk.jpg (-72,5.5,-39 to -92,3,-55): a gate to nowhere, open grass behind, barn and silo far north.
4. deadprop-windmill-and-its-stepped-hill-from-the-east-fields.jpg (250,4.5,120 to 358,34,155): the three-tier hill and windmill; the balloon above.
5. deadprop-farmstead-yard-barn-silo-farmhouse.jpg (-65,4.5,-134 to -62,9,-185): barn, silo and farmhouse as inert blocks; the barn corner seam shows at the barn's right edge.
6. defect-barn-front-corner-trim-and-wall-share-cells-closeup.jpg (-64,2.8,-158 to -73,1.6,-168): the saw-tooth Z-fight seam (D2).
7. deadprop-green-picnic-spot-pumpkin-cluster-hay-bale-north-west.jpg (8,5.5,10 to -10,2,-8): the spawn ring, a pumpkin cluster, a hay stack, a picnic blanket; none respond.
8. defect-fairgoer4-stands-on-the-records-board-corner.jpg (-4,5.5,-30 to -20,6,-45.5): Fairgoer4 in front of the board's lower right rows (D4).
9. defect-camera-ends-inside-the-tree-belt-behind-the-north-patches.jpg (-12,9,-110 to -20,5,-96): an orange canopy fills the right half (D1).
10. deadprop-silo-ladder-you-cannot-climb.jpg (-60,4.5,-206 to -60,11,-196): a ladder up the silo that is a decoration.
11. defect-poplar-trunk-meets-canopy-hatching-z-fight-closeup.jpg (-222,2.5,17 to -228,4.2,9): hatched trunk-to-canopy edge (D2).
12. defect-road-copse-tree-inside-the-poplar-row-north.jpg (-95,4.5,15 to -84,9,3): AutumnTree_22's orange crown jammed into a poplar (D3).
13. defect-tree-trunk-standing-on-the-south-walk.jpg (-80,5.5,44 to -90,5,36): AutumnTree_24 on the walk's edge (D3).
14. defect-east-stubble-gate-sealed-by-a-box-and-walk-through-hedges.jpg (82,4.5,0 to 97,2.5,0): an open-looking gate gap that is solid, between ghost hedges (D5, D7).
15. defect-east-boundary-invisible-wall-halfway-up-a-far-hill.jpg (588,24.1,0 to 640,38,0): the hillside 10 studs before the invisible wall (D8).
16. defect-country-road-runs-on-past-the-invisible-west-wall.jpg (-575,4.5,50 to -660,6,62): the road and plain run on past the wall at x -600 (D8).
17. closed-plot8-gate-from-the-southwalk.jpg (-72,5.5,39 to -92,3,55): the mirror gate with the tree on the walk.
18. closed-marketlane-from-the-road.jpg (-116,4.5,15 to -165,3,15): two fences, bales, the arch at the end of the lane.
19. closed-glasshouse-gate-from-the-path.jpg (90,5.5,47 to 100,3.5,70): the gate, a pumpkin pile, the fence line.
20. deadprop-windmill-door-and-sails-at-the-hill-top.jpg (342,28.5,150 to 357,29,154): the door and lit window as overlays on a solid tower.
21. deadprop-hot-air-balloon-over-the-far-hills.jpg (470,4.5,0 to 650,150,0): the balloon, unreachable.
22. deadprop-cows-in-the-paddock.jpg (-120,4.5,-128 to -145,3,-168): cows behind a gateless fence.
23. deadprop-duck-pond-ducks-and-reeds.jpg (-3,4.5,-134 to -3,1,-157): ducks and reeds on a shallow pond.
24. deadprop-tractor-in-the-tractor-field.jpg (12,4.5,-142 to 12,3,-116): the tractor, with the north belt behind it.
25. deadprop-scarecrow-in-the-south-corn-field.jpg (40,4.5,138 to 40,4,160): the countryside scarecrow, voxel head and hat.
26. deadprop-hub-scarecrow-and-corn-in-the-stall-yard.jpg (-48,5.5,-3 to -58,4,-11): the hub scarecrow, small pumpkins and corn stalks.
27. deadprop-green-picnic-spot-hay-bale-stack-pumpkin-cluster-south.jpg (-10,5.5,-8 to 4,2,18): the signpost, hay stacks, a red pumpkin cluster, a picnic blanket.
28. deadprop-middle-ring-furniture-scarecrow-north-of-the-prize-field.jpg (128,4.5,-208 to 120,4,-225): the headless scarecrow with a floating hat (D10).
29. deadprop-middle-ring-hedge-sector-copse-and-furniture-bales-north-west.jpg (-260,4.5,-130 to -340,5,-215): ghost hedges, a copse and bales in the middle ring.
30. deadprop-low-ring-mesa-top-a-player-can-climb-looking-back-at-the-fair.jpg (50,17.5,-508 to 0,10,0): the mesa top and the distant fair (D9).
31. district-hub-green-from-the-spawn-looking-east.jpg (-8,5.5,4 to 34,7,-4): the green, stage, signpost, growers, patch gates.
32. district-patches-free-patch-3-from-the-northwalk-edit-state-signs-and-decor-both-shown.jpg (24,5.5,-39 to 44,4,-60): a free patch with sign and decor both shown (D12).
33. district-fairpaths-the-country-road-west-through-the-poplars-to-the-fair-arch.jpg (-75,4.5,15 to -200,8,15): the road, poplar rows and the arch; hatching on the right poplar.
34. district-festivalfield-gate-and-arch-from-the-north-walk-before-the-opening.jpg (90,5.5,-44 to 90,5,-64): the Prize Field gate closed, corn border, race boards.
35. overview-hub-CameraPoint.jpg (-60,40,-70 to 0,4,0)
36. overview-patches-CameraPoint.jpg (0,120,160 to 0,2,-20)
37. overview-fairpaths-CameraPoint.jpg (-150,30,72 to -100,2,15)
38. overview-countryside-CameraPoint.jpg (0,120,260 to 0,0,-100)
39. overview-festivalfield-CameraPoint.jpg (60,40,-20 to 143,2,-122)
40. overview-morepatches-CameraPoint.jpg (-150,70,0 to -88,5,0, FOV 90)
41. overview-marketlane-CameraPoint.jpg (-110,25,90 to -157,2,15)
42. overview-glasshousegarden-CameraPoint.jpg (60,40,25 to 128,2,104)
43. map-plan-core-annotated.png and .svg, 44. map-plan-all-annotated.png and .svg: the plan drawings (MAP PLAN).

HOW IT WAS MEASURED (T-Interactive/games/giant-pumpkin/world/; Edit chunks assert the place id, write nothing and create no probe part)
- d5-01-baseline, d5-03-census, d5-04-terrain-scan, d5-07-reads: state, tags, prompts, heightfield, text reads.
- d5-02-parts-dump (run twice, 1..420 and 421..900; the file keeps the second line) with its two output pages d5-02-parts-dump-page1.txt and -page2.txt, so the node analyses re-run from the repo. Its header names world/d5-10-analyse.mjs; the real files are d5-10-lib.mjs and d5-11 to d5-17, d5-20-plan, d5-22, d5-23.
- d5-05-ray-tests, d5-19-union-fill, d5-20-race-board-underside, d5-24-engine-collision-probes: #56 rays, union fill ratios, the race-board gap, engine solid/open at 55 points.
- d5-06-walk-times, d5-08-terrain-detail, d5-18-trail-vs-growers, d5-21-walk-matrix: PathfindingService times and routes.
- d5-09-camera-frames: the 42 frames; d5-99-camera-restore and d5-98-final-state (Map 824, Layout Drop4, lighting as found, camera restored, ServerStorage unchanged). The probe-name filter in d5-98 also matches 4 Studio engine instances (CaptureService and friends), none created by me.
- Capture: world/d4-93-front-studio.ps1 and world/d4-62-capture-jpg.ps1; plans rendered from SVG with headless Edge.
- Not testable in Edit: the Climbing state, mover motion, other dressing states, phone-scale text, audio. Engine solid/open uses bounding boxes for solids, so "solid" can overstate hollow unions; "open" is exact.

FOLLOW-UPS (not part of this audit, not fixed)
- git status shows map-plan-all.svg, map-plan-core.svg and zz-trial-01.jpg as deleted from the index (an earlier add had captured them). The plain plans were replaced by the annotated ones, and the trial frame became overview-ground-CameraPoint.jpg. A final git add -A records it. The new files under world/ (d5-*) and the captures folder are untracked.
- Studio's window was minimized when I started; it is now restored and maximised behind the Claude window.

READY FOR REVIEW