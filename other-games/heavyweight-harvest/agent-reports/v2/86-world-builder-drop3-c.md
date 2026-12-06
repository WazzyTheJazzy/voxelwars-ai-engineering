=== WORLD BUILT ===
Cycle: giant-pumpkin v2 drop 3 "room to breathe", world micro-pass C (the Records Board's bunting pole, the pole colliders and the hedge ends)
Studio: 03036d08-6b45-4588-920b-ff86d4e10f7a (place "Giant Pumpkin Weigh-Off", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/86-world-builder-drop3-c.md (filed by the Game Master)
Task: decision 26 (move the north line's pole off the Records Board's viewing line, 4 studs or more from every Trail route; folds in buglist #46 2 x 2 pole colliders and #45 hedge ends), through the staged D3 pieces; proofs in the applied state (Test 4 b zones 3 and 4, Test 4 d, rays to the board, a capture); session rule; round trip

BUILD TYPE: detail (seven staged Drop 3 pieces replaced, one Drop 3 piece added, stage-then-swap; the place ENDS in the Drop 2 layout, Studio in Edit; nothing saved or published)
LIGHTING: skipped (base Lighting is not this task: ClockTime 16.5, Brightness 2.2, Atmosphere 0.28 / 0.1 / 1.2 / 0.15 as live; the swap writes and restores the Atmosphere as before)

SUMMARY
- The pole that split the Records Board is gone from its centre line: the west interior pole of BOTH bunting lines moved from x -22 to x -54 (poles now -66, -54, 22, 66). Rays from the four requested eyes to the board face: 36 of 36 clear, 0 blocked by a pole or by anything else (the old pole blocked 12).
- BuntingPoleColliders are 2 x 2 studs per pole, still one invisible union. No Trail route now enters any of the 8 pole footprints (43 routes).
- Hub.Decor.RecordsBoardRearFill (new, invisible, 1 part) closes a 1-stud navmesh strip behind the board. It was needed (see DECISIONS 3): without it the pole move changed Test 4 b zone 3.
- All four HedgeStrips are 5 studs tall (4 above the walk's top). In a play session a character cannot walk onto them; it did climb the old 3-stud hedge's height and a 3-stud block.
- Test 4 b zones 3 and 4 equal the stage B numbers exactly; Test 4 d passes (43 of 43 Success, gate-front worst 1.041 of A6). Round trip EQUAL (3,327 entries).
- One deviation from the brief: x -54, not the example x -32 (DECISIONS 1, ISSUES #1).

ZONES BUILT (Drop 3 layout counts at the end of the applied session, d3-40; the place is in the Drop 2 layout now):
- Map/Hub: 183 parts (cap 185; +1: RecordsBoardRearFill), 6 lights, openings: none, CameraPoint: yes (unchanged). Rebuilt: Decor.BuntingLine_North, Decor.BuntingLine_South, Decor.BuntingPoleColliders. New: Decor.RecordsBoardRearFill
- Map/Patches: 269 parts (cap 270), 12 lights, openings: six gates unchanged, CameraPoint: yes. Rebuilt: HedgeStrip_12, _23, _45, _56 (3 x 3 x 50 -> 3 x 5 x 50)
- Map/FairPaths 32 (cap 35), Map/Ground 1 (cap 1), Map/Countryside 233 (Near 174 / cap 230, Middle 42 / 70, Far 17 / 30), Map/MorePatches 15 (cap 16), Map/MarketLane 7 (cap 8), Map/FestivalField 10 (cap 12), Map/GlasshouseGarden 11 (cap 12): untouched

TAGGED OBJECTS (Drop 3 layout):
- SeasonalDecor 114 (the rebuilt BuntingLine_North and _South carry it; same count as stage B), CountryMover 16, CameraPoint 9, FairNpc 6, FreePatchDecor 6, GrowerPumpkin 3, Patch 6, PatchSlot 30: all unchanged
- Tags in the Drop 2 layout (now): CameraPoint 5, FairNpc 6, FreePatchDecor 6, GrowerPumpkin 3, Patch 6, PatchSlot 30, SeasonalDecor 75; tagged instances under ServerStorage: 0

ASSETS INSERTED:
- None (no insert_asset, no generate_*; every piece is makePart boxes fused with the d3-20 helpers, 0.5 and 1-stud grid)

PROOFS (Drop 3 layout applied; the place's Studio session; numbers as measured; every chunk was pasted through a byte-count + djb2 check against the committed file)
Test 4 d (world/d3-56, the Trail's agent: radius 2, height 5, AgentCanJump false):
- 43 of 43 routes Success. The 18 gate-front routes: worst ratio to A6 1.041 (Patch5 gate front -> podium), none over 1.10. Arrival-start routes: worst 1.129 of the straight line (Patch1 arrival -> podium; the stage B accepted value, decision 19). Spawn -> gate fronts 1.009-1.034; stall -> stage 72.0 vs 70.0 (1.029).
- Do the routes bend round the widened colliders? Yes. 0 of the 43 routes enter any of the 8 pole footprints (2 x 2). The two poles that stand in the route fans, (22, -38.5) and (22, 38.5): without the colliders one route each runs straight through the footprint (Patch3 arrival -> stall, Patch6 arrival -> stall); with them the routes pass 1.78 and 1.99 studs from the footprint edge (3.10 and 3.31 from the centre). Synthetic crossing paths along the rope line straight through each pole (10 studs either side) all bend: nearest waypoint / polyline from the centre 3.18 / 3.00 (-66, -54 north; 22 south), 4.17 / 3.99 (22 north; -66, -54 south), 5.18 / 5.14 (66).
- Baseline, same chunk logic, before this pass (1 x 1 colliders at -66, -22, 22, 66): synthetic crossings 2.89 (5.14 at x 66); real routes: the pole at (-22, -38.5) was crossed (Patch1 arrival -> podium passed 0.19 studs from its centre); (22, -38.5) 3.10 and (22, 38.5) 3.31 bent; (-22, 38.5) 6.91; the x +-66 poles had no route within 22.8. I could not reproduce stage B's note that x 22 and +-66 were crossed; the crossing I measured is the old pole in front of the board.
- Where a pole stands 4 studs or more from every unobstructed route (colliders off, 2 x 2 edge clearance, d3-56 section 2b): north line z -38.5: x -66..-47 and 48..66 only; the best spot between x -44 and 44 is 1.7 at x -12. South line z 38.5: x -66..-47, -24..-15, 48..66. The moved pole (-54): 10.55 north, 10.50 south (Patch1 gate front -> stall, spawn -> Patch4 gate front).
Rays to the Records Board (d3-56 section 3; the face's 3 x 3 grid incl. its centre, eye height 6):
- The four eyes (-22, 6, -30.5), (-22, 6, -20), (-22, 6, -10), (-22, 6, 0): 36 sightlines; blocked by the pole colliders (raycast) 0; by any visible 1 x 1 pole or 2 x 2 collider (plan view) 0; by anything else 0; the old pole at (-22, -38.5) would have blocked 12 (the whole centre column); closest a sightline passes a visible pole 26.5 studs.
- Wider fan at the same four z, x -40, -31, -13, -4: 144 sightlines; 0 blocked by a pole (closest 15.4); 9 by other things: LanternPost_02 (3 rays from (-40, -30.5)), SeedStall.StallBody (2 from (-40, 0)), Fairgoer4 (4 from x -4). Informational.
Test 4 b zone 3 (world/d3-57; decision 11's restated clause):
- 43 routes; nearest NPC 4.41 (Host vs Patch6 gate front -> stage), nearest trolley 17.45 (Trolley3.ShowPumpkin vs Patch6 gate front -> stage), 4 needed; 338 visible parts taller than 1 stud and under 7 studs scanned; NON-COLLIDING within 4 studs of a route: 2 (Patches.Patch1.FreeDecor.ShowPumpkin1 and Patch4's, 3.73 vs arrival -> stall: the pair accepted in decision 19); colliding within 4, informational: 33. These are the stage B numbers, unchanged. The bunting poles are invisible colliders, so they are colliding decor; nearest route to each footprint: 21.71, 10.55, 1.78, 21.67 (north), 21.71, 10.50, 1.99, 21.67 (south).
- Landmarks vs the straight gate lines to the other landmark: 6.99 (board vs Patch1 gate front -> stage), 6 needed: PASS.
Test 4 b zone 4: smallest gap between the stall, stage unit, board and arch footprints 37.6 studs (stall-board), 20 needed: PASS; the lawn (x, z within 22) holds nothing over 3.5 studs but the Signpost: 0: PASS.
The strip behind the board (world/d3-58; the board's rear face z -47, the NorthWalk's edge z -48):
- As built: probe path (-22, 1.1, -40) -> (-22, 1.1, -47.5) is NoPath; 0 of 24 sample routes (grid round Patch1's gate exit, to the podium and the stage's foot) run into the board's footprint.
- RecordsBoardRearFill off: probe Success; 11 of 24 run into the footprint (deepest 0.68 studs). Poles and fill both off, the unobstructed Drop 3 layout: probe Success, 9 of 24 (deepest 0.68). So the strip is a standing navmesh corridor of the stage B layout.
#45, climbing, in a play session (Client; world/d3-47's push, see ISSUES #6; R15, HipHeight 2.64, AutoJump on; Humanoid:Move bound as the last render step; heights are above the walk's top, y 1):
- Controls (client-only blocks, 4 s): 2 above the walk (the old hedge: its top was y 3): climbed and walked 46.7 studs along the top (highest root y 6.64); 3 above: climbed, 54.8 studs along (y 7.89; after 2.5 s it was still at the face); 4 above: blocked (y 4.82).
- The new hedge strips, 4 s pushes into the open ends from the walk: HedgeStrip_23 progress 6.2 studs (stopped at the end face z -47.2), highest root y 4.67; _56 4.66; _45 4.65; _12 stopped by the board at z -44.3 (y 4.79). States: Running only. Play stopped, get_studio_state Edit.
Structure (world/d3-40, final applied state): Layout Drop3; 761 BaseParts under Map; unanchored 0; missing attributes 0; tagged objects buried in solids 0; scripts 0; tags under ServerStorage 0; 1 SpawnLocation (enabled); thin solids 36 (32 fence/gate runs + 4 Signpost boards, as stage B; none new); untagged non-collidable slabs 26 (decoration or overhead, as stage B; none new); 131 class-named instances, all UICorner/UIStroke-type modifiers inside SurfaceGuis (Drop 2 and the experience-designer's), none from this pass.

VERIFICATION:
- Unanchored parts: 0, default-named instances: 0 among this pass's pieces
- Decorative or thin parts with CanCollide=true: 0 new (RecordsBoardRearFill is 16 x 5 x 3, an invisible blocker by design, with the 8 pole colliders; 36 thin solids are stage B's fence runs and Signpost boards)
- Untagged slabs with CanCollide=false: 26, unchanged, none from this pass
- Interactive objects inside solid geometry: 0
- Sealed openings: 0 (43 Trail routes Success; the six gates, the arch and every walk are untouched; the fill and the colliders sit in no opening)
- Tag counts match the tags table: yes (SeasonalDecor 114 unchanged)
- Console errors or warnings after build: 0 from the game or the world. The console holds "PlayerData: mode Memory (in-memory store, Studio only; nothing persists)" and one line from my own diagnostic chunk ("Network Ownership API can only be called from the Server": a GetNetworkOwner call on the client)
- Screenshot: taken (rolled-camera frames, front.ps1 first; see CAPTURES)

TOTAL PART COUNT: 761 / 869 (Drop 3 layout; the sum of B8's per-folder caps: Hub 185, Patches 270, FairPaths 35, Ground 1, Countryside 330, MorePatches 16, MarketLane 8, FestivalField 12, GlasshouseGarden 12; the architecture's PART BUDGET line is 880, hard limit 1,200). Drop 2 layout: 484. Stage: 105 D3 pieces, 304 parts; Superseded: 7 pieces, 7 parts
SPAWN: Map/Hub/SpawnLocation at (0, 1.5, 0), yaw -90 (unchanged; the only SpawnLocation)

CAPTURES (absolute root C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\games\giant-pumpkin\reports\v2\86-world-c-captures\):
- records-board-from-the-green-due-south-844x390.png: THE capture. Eye (-22, 6.5, -27) looking at (-22, 7.5, -45), 18 studs due south of the board's face: title, "Players' best" tab and rows unobstructed, Patch1's and Patch2's gates either side, bunting across the top, no pole anywhere in front. (The Records Board's face text is Edit-mode sample text; boot overwrites it.)
- records-board-from-the-green-due-south-wide-844x390.png: the same line from 27 studs (eye (-22, 8, -18)); both poles of the lines stand outside the frame.
- arrival-patch1-from-SpawnCameraMark-pole-x-54-844x390.png and arrival-patch4-...: the two arrival frames with the moved pole (ISSUES #2). Each has its raw JPG (raw-*.jpg, 296 x 481 before the rotation and crop).
- Method: front.ps1 first (PowerShell tool); the five StarterGui ScreenGuis set Enabled false only while capturing and restored (checked: all five true); camera Scriptable, rolled 90 degrees, FieldOfView 113.1, put back; tools/d3-phone-crop.py (py -3 without -I: Pillow is a user-site package). The "before" picture is the experience-designer's reports/v2/83-design-captures/records-board-from-the-green-bunting-pole-in-front.jpg.

SESSION RULE AND ROUND TRIP
- Start: the Studio session already held the registered tools (_G.D3Terrain, _G.D3Swap, _G.D3B). Their source is the committed files: d3-90-swap.luau on disk is 33,260 bytes, djb2 48576680 and d3-01-inventory.luau 4,880 / 488376422, the values the experience-designer's report records as pasted. I ran _G.D3Terrain.clear() (0 cells, Drop 2 water and colours restored) and status (Layout Drop2, tag census 0, bookkeeping 0, 484 parts, stage 104 D3 pieces / 303 parts), then apply (0.12 s: 761 parts after my work, Layout Drop3, 1,513,098 Terrain cells).
- End: undo with the re-pasted d3-90 (status line added, hash-checked): worst pivot error 0.0000, 105 D3 pieces back in Drop3Stage.New, 21 parked pieces back, Terrain 0, Atmosphere 0.28 / 0.1 / 1.2 / 0.15, Layout Drop2, no bookkeeping attribute under Map, no tag under ServerStorage. Inventory pages 1-4 (assemble) against world/d3-drop2-inventory.json: 3,327 entries vs 3,327, ROUND TRIP: EQUAL (exit 0).
- Applied-state inventory (pages 1-5, 3,802 entries) saved as world/d3-drop3-inventory.json (it had 3,694). Against the stage B file there are 117 differences, all accounted for: BuntingPoleColliders size [133,16,78] -> [134,16,79]; the four HedgeStrips pivot y 1.5 -> 2.5 and size y 3 -> 5; 108 extra entries (107 experience-designer GUI children from report 83, and RecordsBoardRearFill). BuntingLine_North and _South equal their old entries (same bounding box 133 x 16.5 x 1), so FairLife's sway axis and centre are unchanged.
- After the last play session (a harness test in the Drop 2 layout) I re-checked: Layout Drop2, 484 parts, 0 tags under ServerStorage, 0 bookkeeping attributes, Workspace holds only Map, Terrain, Camera.

DECISIONS AND CHOICES (each reversible; every change is a D3 piece, no swap table row, no hand edit that undo would lose)
1. The pole: x -54 on both lines, not -32. At (-32, -38.5) the pole sits exactly on the Patch1 gate-front -> stage route (0.0 studs; the straight line crosses z -38.5 at x -32.6), and no spot between x -44 and 44 on the north line is more than 1.7 studs from a route, so the brief's "4 studs or more" holds only west of x -47 (or east of 47). West of the gate's outer post line (x -50.5): x -52 is 8.7 studs from routes but draws on the gate post in the arrival frames (3 px); x -54 is 10.5 and 18 px off it. The south line follows so the lines stay twins (its old pole at x -22 was 5.5 from routes: fine on its own).
2. Colliders 2 x 2 (decision 20): the one union keeps PreciseConvexDecomposition (the floor between the poles stays walkable), Transparency 1, CanCollide and CanQuery true.
3. RecordsBoardRearFill: found while proving the move. The board's rear face is at z -47 and the NorthWalk's edge at z -48, so the 1-stud strip between them is a walkable corridor for PathfindingService (a 2-stud character cannot enter it; the strip's far side is hedge, fence or the board). In the unobstructed Drop 3 layout 9 of 24 sample routes from Patch1's gate area already ran into the board's footprint (deepest 0.68 studs): the Trail dots would go behind the board. Poles at x -62..-48 re-tiled the navmesh so that more routes did: my first two builds (x -58, then -56) failed zone 3: nearest NPC 2.26 (Fairgoer4 vs Patch1 arrival -> podium; 4 needed) and Patch1's and Patch4's hay bales 2.5-2.7 from routes. One invisible block, 16 x 5 x 3 (x -30..-14, z -49.5..-46.5), closes the strip; a 14 x 1 block was not enough. The final x -54 with the fill returns every zone-3 number to stage B's. Scratch-union sweeps with the fill (12 west-gate routes against the unobstructed set): x -54 .. -48 change 0 routes; x -55 and -56 change Patch4 arrival -> stage by +2.9; x -57 .. -62 change 3-7 routes by up to 4.5.
4. All four hedge strips, not only _23, _45, _56: _12's end is behind the board, but both rows' neighbours must match. 3 x 5 x 50, layers: dark base, mid green, three dappled leaf layers; the walk's top is y 1, so the top is 4 above it.
5. D3B.supersede (world/d3-20-lib.luau): a Drop 3 piece a later pass replaces is parked in ServerStorage.Drop3Stage.Superseded with attributes (SupersededFrom, SupersededBy, SupersededTags), tags stripped, D3 removed; apply, undo and status never read it, finalize deletes it with Drop3Stage. d3-33 and d3-31 now REPLACE the bunting set and the hedge strips when they exist (a first run builds them), so the repo files build what the place holds. d3-90-swap.luau: no swap table changed; MODE "status" gained one line (superseded: 7 pieces, 7 parts).
6. Superseded holds the seven stage A/B originals (BuntingLine_North, BuntingLine_South, BuntingPoleColliders, HedgeStrip_12/_23/_45/_56), never deleted. I destroyed my own 10 intermediate builds of this session (the x -58, -56 and -55 copies and the first fill) and the empty scratch folder workspace.D3Temp.
7. Proof tooling: d3-56 (routes with and without the colliders, pole clearance profile, synthetic crossings, board sightlines), d3-57 (zones 3 and 4 in one chunk), d3-58 (the strip). d3-46's pole list and footprints were brought in line (not re-run; d3-57 is the proof of record).

FILES (all under T-Interactive/games/giant-pumpkin/; committed e59e084 and 631d8c3 on worktree-gp-environment, not pushed)
- world/d3-33-signpost-bunting.luau (POLES, COLLIDER, the fill, replace-by-supersede), d3-31-patches.luau (hedge strips, gates and fences built once), d3-20-lib.luau (D3B.supersede), d3-90-swap.luau (status line), d3-46-proof-b-keepclear.luau (pole list)
- new: d3-56-proof-c-poles.luau, d3-57-proof-c-zones.luau, d3-58-proof-c-strip.luau
- world/d3-47-proof-f-climb.luau: the push is now bound as the last render step (ISSUES #6); verified moved 32.3 studs on open ground
- world/d3-drop3-inventory.json (applied state, 3,802 entries), reports/v2/86-world-c-captures/ (8 files)
- To see the build again in a fresh Studio session: paste d3-12-terrain.luau (MODE "clear"), d3-90-swap.luau (MODE "status"), then `return _G.D3Swap.run("apply", 0)`; end with `return _G.D3Swap.run("undo", 0)`. d3-33 and d3-31 need d3-20-lib first.

REMOVED: None of the existing instances. The seven replaced Drop 3 pieces are parked in ServerStorage.Drop3Stage.Superseded; my own 10 intermediate builds of this session and the empty workspace.D3Temp were destroyed

ROLLBACK:
- Repo: git revert 631d8c3 e59e084 (worktree-gp-environment; not pushed).
- Studio: the place is in the Drop 2 layout, so nothing under Workspace.Map needs undoing. To go back to the stage B pieces: in ServerStorage.Drop3Stage.New put the same-named pieces from Drop3Stage.Superseded in place of Hub/Decor/BuntingLine_North, BuntingLine_South, BuntingPoleColliders and Patches/HedgeStrip_12, _23, _45, _56 (set D3 = true on each, and SwapTags = its SupersededTags on the two BuntingLine pieces), destroy New/Hub/Decor/RecordsBoardRearFill, then Superseded. If a session ever ends applied or "Swapping", run `_G.D3Swap.run("undo", 0)` first.
- Lighting before this cycle and after: ClockTime 16.5, Brightness 2.2, Atmosphere Density 0.28, Offset 0.1, Haze 1.2, Glare 0.15 (unchanged).

ISSUES:
#1 [LOW]: the brief's example pole position x -32 cannot meet the brief's own 4-stud rule
Location: Workspace.Map.Hub.Decor.BuntingLine_North / BuntingPoleColliders (north line, z -38.5)
Expected: a pole at x -32 "4 studs or more from every Trail route".   Actual: (-32, -38.5) lies on the Patch1 gate front -> stage route (0.0), and every spot between x -44 and 44 is within 1.7 studs of a route; only x -66..-47 and 48..66 qualify. I used x -54 (10.5).
Impact: none; a pole at x -32 would have made the Trail bend round it, as it does round the poles at x 22 (decision 11).
Fix: GM - accept, or restate the 4-stud rule for colliding decor and name another x.
#2 [LOW]: the moved pole stands beside the gate's outer post in the arrival frames
Location: Workspace.Map.Hub.Decor.BuntingLine_North / _South pole at x -54; captures arrival-patch1-... and arrival-patch4-...
Expected: the first frame of every session reads as a gate framing the green.   Actual: the pole stands 18 px from the gate post in the 844 x 390 frame (Patch1; mirrored in Patch4's), so it reads as a second thin post beside the gate, with the rope at the lintel's height.
Impact: slight clutter in the arrival frame; the loop is unaffected.
Fix: GM / experience-designer - accept, or have the world-builder drop that pole on both lines (POLES = { -66, 22, 66 }, one constant in d3-33; the rope then spans 88 studs between -66 and 22). I measured that variant with scratch poles: 0 of 12 west-gate routes change, and no fill is then needed for the poles' sake. Other x values for this pole either sit on the gate post (x -52), inside the gate opening's lane (x -48..-50) or change routes (x -55..-62).
#3 [MEDIUM]: Test 4 b zone 3 and the arrival-start routes depend on PathfindingService's navmesh tiling near the west gates
Location: Patch1 and Patch4 arrival -> stage / podium routes; the Records Board's rear strip; any obstacle within about 16 studs of the west gates
Expected: a pole, prop or NPC change moves only what it touches.   Actual: scratch-pole sweeps (2026-10-14) and two failed intermediate builds show that obstacles at x -62..-55 (and a thin blocker behind the board) change those routes by 2-6 studs, sending them behind the board or 2.3-2.7 studs past Fairgoer4 or a hay bale, which breaks zone 3 (4 needed). The final layout equals stage B on every zone-3 and zone-4 number.
Impact: none for players now; a later change near the west gates can flip the numbers.
Fix: roblox-playtester / GM - run world/d3-57 and d3-58 as Test 4 b's proof of record, and again after any change within about 16 studs of the west gates.
#4 [LOW]: the hedge strips' top is 4 studs above the walk
Location: Workspace.Map.Patches.HedgeStrip_12, _23, _45, _56
Expected: a character cannot walk onto them (#45).   Actual: the 4-stud block and the hedges blocked an R15 character (HipHeight 2.64); 3 above the walk was climbed. The margin is one stud, and a taller avatar's step-up may differ.
Impact: none measured.
Fix: none; if a margin is wanted, HEDGE_H 6 in d3-31 (one constant).
#5 [LOW]: the Trail still bends round the poles at x 22
Location: Hub.Decor.BuntingPoleColliders at (22, +-38.5)
Expected: routes 4 studs or more from decor.   Actual: 1.78 and 1.99 studs from the footprint edge (0 routes through it; without the colliders one each did). They are colliding decor, so decision 11's clause allows it; I did not move them.
Impact: a Trail line bends 1-2 studs near each.
Fix: GM - accept.
#6 [LOW]: world/d3-47's push did nothing in the current build (stage A's harness)
Location: world/d3-47-proof-f-climb.luau (Test 4 f), client play session
Expected: Humanoid:Move from a Heartbeat connection pushes the character (stage A).   Actual: moved 0.00 and MoveDirection (0, 0, 0): the game's controller sets the move direction every frame, so every push reported "Running only" and would pass without touching anything.
Impact: a Test 4 f re-run with the old harness is a false pass.
Fix: done - the push is bound with RunService:BindToRenderStep at priority 100000 and the return shows moved and the highest root y; verified at moved 32.3 studs. The playtester's own Test 4 f harness needs the same bind.

WAITING ON AIDEN:
- None new (the earlier studio_ui entries stand as recorded: save and publish are Aiden's; the optional Terrain Decoration click)

READY FOR REVIEW