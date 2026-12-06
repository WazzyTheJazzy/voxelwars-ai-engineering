=== TEST REPORT ===
Cycle: giant-pumpkin v2, Drop 4.1.2 "The fair grounds": the play-test walk and edge tests (report 196)
Studio: 10cb55cd-2935-4e9d-b161-040d05c6c578 (place "Giant Pumpkin Weigh-Off", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/196-computer-player-fair-grounds.md (not written by me; the GM files this message, as the prompt says)
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-layout.md (PLAY-TEST WALKTHROUGH, adapted to stage A by the prompt); GM decisions 31-35 read at the end of architecture-v2-drop5.md; routes and via-points from world/d5-76-layout-routes.luau
Task: walk the 12 stage A routes (time, JumpsSeen, feet never over 1.5 above the floor) and run the 12 edge tests on the layout Studio holds (awaiting Aiden's Alt+P, not live)
Walkthrough: prove the fair grounds can be walked smoothly and cannot be left; win signal = 12 edge reads inside the run's inner face by 0.5+ with Y 9.5 or less, every walk within its target with LayoutProof.JumpsSeen 0

Level completed: yes

BASIS FOR "yes" (read this before relying on it):
- 12 of 12 edge tests are inside (table below), but with a substituted input path: user_keyboard_input cannot move or jump this Studio client at all (MOVEMENT AUDIT).
- 12 of 12 walks meet their targets with 0 jumps on the plan's named paths. Ten pass on raw character_navigation seconds. Walks 6 and 11 are over on raw nav seconds (14.79 vs 14, 25.35 vs 24), because character_navigation averages about 14.9 studs/s against WalkSpeed 16 (one MoveTo per waypoint). They pass at the game's own speed, measured with the character steered at WalkSpeed 16 through the same corners: 13.02 s and 22.75 s, 0 jumps. If you require raw nav seconds, those two are a no.
- One MEDIUM finding (Issue #1): the shut Prize Field can be entered by jumping. It does not touch the 12 edges.

GOAL VERIFICATION:
- Win signal (Walkthrough): all 12 edge reads inside the inner face by 0.5 or more with Y 9.5 or less, read within 2 s of the last jump; every walk within its target; LayoutProof.JumpsSeen 0 over the walks; feet never more than 1.5 above the floor
- Observed (Server, after the pushes): the 12 reads below. The read is the HumanoidRootPart position at last jump + 2.0 s from a 60 Hz server recorder, and a direct Players.Partydude896.Character.HumanoidRootPart.Position read at the call, which agreed within 0.01 to 0.1 stud each time.
    E1  North z -212 (inside = greater z)      pos (-78.20, 3.65, -211.25)  inside by 0.75  Y 3.65  3 jumps  window min margin 0.55  window max Y 12.96
    E2  North z -212                           pos (102.23, 3.65, -211.25)  inside by 0.75  Y 3.65  3 jumps  min 0.47  max Y 10.38
    E3  PrizeEast x 218 (inside = lower x)     pos (217.23, 3.65, -116.18)  inside by 0.77  Y 3.65  3 jumps  min 0.52  max Y 10.31
    E4  PloughNorth z -62 (inside = greater z) pos (281.93, 3.65, -61.25)   inside by 0.75  Y 3.65  3 jumps  min 0.51  max Y 10.18
    E5  PloughEast x 334 (inside = lower x)    pos (333.25, 3.65, 2.63)     inside by 0.75  Y 3.65  3 jumps  min 0.52  max Y 12.75
    E6  HillEast x 445 (inside = lower x)      pos (444.24, 3.65, 154.30)   inside by 0.76  Y 3.65  3 jumps  min 0.43  max Y 10.26
    E7  HillSouth z 226 (inside = lower z)     pos (356.87, 3.66, 225.25)   inside by 0.75  Y 3.66  3 jumps  min 0.52  max Y 10.21
    E8  GardenBack z 150 (inside = lower z)    pos (126.17, 3.66, 149.26)   inside by 0.74  Y 3.66  3 jumps  min 0.54  max Y 10.35
    E9  South z 203 (inside = lower z)         pos (-1.97, 3.65, 202.25)    inside by 0.75  Y 3.65  3 jumps  min 0.56  max Y 10.34
    E10 StubbleWest x -161 (inside = greater x) pos (-160.25, 3.65, 146.89) inside by 0.75  Y 3.65  3 jumps  min 0.52  max Y 10.22
    E11 LaneGate x -362 (inside = greater x)   pos (-361.25, 3.66, 39.45)   inside by 0.75  Y 3.66  3 jumps  min 0.49  max Y 10.20
    E12 PaddockWest x -170 (inside = greater x) pos (-169.25, 3.66, -173.49) inside by 0.75  Y 3.66  3 jumps  min 0.52  max Y 10.23
  All 12: 0 recorder samples outside the face, 3 Jumping entries each. Start points (the push began 1 to 3 studs inside) are in the sessions below.
  Notes on the numbers: ground at the edge points is y 0.02 (a standing root reads 3.65). "window min margin" is the closest the root centre got to the face during the push: 0.43 to 0.56, because the root part is 1 stud deep and the body presses flush against the face; it never crossed it (E2 0.47, E6 0.43 and E11 0.49 are under 0.5 inside the window, but their reads at +2 s are 0.76, 0.76 and 0.75). Window max Y is a jump apex, 10.2 to 10.4 normally, 12.96 (E1) and 12.75 (E5) when the Humanoid re-fired the jump against the wall (state labels read "Running"/"Landed" 5 to 7 studs up in the air); the hedge face and Cap are flush there (Box unions, no ledge: E1 and E5 face scans show only BoundaryHedge_* and Cap_*), and the reads 2 s later are 3.65.
  E8 was run twice. The first run is void: the nav before it ended at (95.0, -60.8) just inside the shut Prize Field (see the gate finding), so the push started at the gate, not at E8. The E8 row above is the second run, started at (129.6, 3.65, 146.3).
- JumpsSeen (official hook, d5-76 lines 36-100 MODE "hook" pasted at every play start; read with the MODE "read" logic, d5-76 lines 94-99): session 1 "JumpsSeen = 0" after walks 1 and 2 and both key tests; session 5 "JumpsSeen = 0" after walks 7, 6, 8, 9 (out and back); session 6 "JumpsSeen = 0" after walks 10 and 11 (out and back) and read before E11; session 9 "JumpsSeen = 0" after the two player-speed runs (walks 6 and 11, out and back). Sessions 2 to 4 held the plain-route runs described under ROUTE TAKEN: session 2 read 4 then 5, session 3 read 7, session 4 read 1, and the named-path walks inside them added 0 (session 3 stayed at 7 after walks 5a and 5b; session 4 stayed at 1 after the via-point walk-in). The counter was read after each batch of walks (out and back), not zeroed between walks of a batch; the per-walk count is the recorder's Jumping entries, which use the hook's own test (Humanoid state to Jumping) and are in the table. Edge sessions 7 and 8 read 23 and 27, intended jumps included.
- Match: yes, on the conditions in BASIS FOR "yes"
- Game responded: the shut gate leaf and the CornRing stopped every walking attempt; the Hub pad, the walks, the Boundary hedges and Caps all behaved as built. The player appears at Patches.Patch1.Gate.ArrivalPoint (-44, 4, -72), 0 studs from it (walkthrough step 3), not on the Hub pad.
- Pre-session state: fresh (ServerStorage.DevPlayLock unset; LayoutProof had no JumpsSeen; its values were unchanged when I finished: RoutesOk 19, WaysOut 0, RouteWalkThrough 0, SlowestRouteRatio 0.993)

MOVEMENT AUDIT:
- character_navigation: WORKS (round 1: (-0.5, 5.6, -0.6) -> (-34.2, 4.6, -0.3), 33.7 studs, the seed stall walk)
- user_keyboard_input: BROKEN (round 2: W held 1 s from (-34.2, 4.6, -0.3) -> (-34.2, 4.6, -0.3), 0.0 studs; then Space: no Jumping state, root Y flat at 4.64). Cause, from read-only checks on the Client: RenderStepped 0 per second and ViewportSize 1x1 (Studio is not rendering), PlayerScripts holds only RbxCharacterSounds, FairClient and the Client folder (no PlayerModule), ContextActionService has only EmotesMenuToggleAction, EnableKeyboardUINavigation and ScrollSelectedElement bound (no move or jump action), and no game script references PlayerModule or ControlModule (script_grep), so this is the test client, not the game. No key can move or jump the character here. I did not retry the keys.
- Mode used: NAV-ONLY for all 12 walks
- Rounds spent on movement diagnosis: 4
- AgentControl fallbacks: None (moveTo, teleport, resetCharacter, setWalkSpeed and log were never called). Substitution transports, all Client execute_luau, listed so nothing is hidden: (a) the 12 edge tests and the gate-leaf hop test: Humanoid:Move(outward direction) every Heartbeat plus Humanoid.Jump pulses of 0.1 s at 0.5, 1.5 and 2.5 s, for 4.8 s, which is what a held forward key and three Space presses do through the control module this client lacks; the physics (hedge, Cap, jump) are the engine's. (b) the two player-speed timings of walks 6 and 11: Humanoid:Move steering through the planner's corner points at WalkSpeed 16. I also added one read-only helper, ServerStorage.AgentHelpers.CPRecorder (a Heartbeat position and state recorder with segment, edge and path-probe readers); Uninstall.luau destroys the folder as a whole, so it goes with the others. No world instance, script, Lighting or Dev* attribute (other than the lock) was changed.

ROUTE TAKEN:
- Planned: the 12 walks of the prompt from the Hub pad (0, 1.5, 0), then the 12 edge points
- Actual:
  Method. A play start puts the character on Patch1 ArrivalPoint (-44, 4.64, -72); each session first walked it to the pad (5.3 to 5.6 s, 0 jumps, not graded), and every graded walk starts on the pad, as d5-76's routes do. Times are server-clock seconds from the first 0.5-stud move to within 1 stud of the rest point (character_navigation stops 0.1 to 1.0 stud short of the mark). "@16" is path length / 16, the plan's own time formula. Where the plan names a path, I chained character_navigation calls through the d5-76 via-points or the planner's corner points (computed in Edit with PathfindingService, radius 3.5, no jumps, same as d5-76), because a plain character_navigation straight at the target takes shortcuts with jumps over the 3 to 4.2 stud fences (below). Chained calls run back to back with no pause.
  # | walk | target s | measured s | studs | @16 s | jumps | feet above floor, max
  1 | pad -> seed stall front (-35, 1, 0): rest (-34.2, -0.3) | 3 | 2.22 | 33.8 | 2.1 | 0 | 0.76
  2 | -> Records Board foot (-22, 1, -41.5): rest (-21.6, -40.7) | 4 | 2.85 | 43.9 | 2.7 | 0 | 0.58
  3 | -> Patch 1 gate front (-44, 1, -45): rest (-43.3, -44.6) | 4.5 | 4.03 | 60.4 | 3.8 | 0 | 0.56
  4 | -> Plot 7 gate front (-94, 1, -45): rest (-93.3, -44.6) | 7.5 | 6.70 | 101.2 | 6.3 | 0 | 0.67
  4b | walk in, via (-94, 1, -45) and (-94, 1, -50), to the wagon front (-94, 1, -71): rest (-94.0, -70.1) | none | 8.60 | 126.8 | 7.9 | 0 | 0.97; and back out through the gate: 8.95 s, 0 jumps
  5a | -> farm yard south gap (-65, 0, -142) via the lane mouth (-69, -44): rest (-65.0, -141.3) | 12.5 | 12.00 | 178.3 | 11.1 | 0 | 0.71
  5b | -> farmhouse door (-36, 0, -159) via (-69, -44), (-65, -142), (-62, -150): rest (-36.7, -158.7) | 15.5 | 14.78 | 216.9 | 13.6 | 0 | 0.55 (this one single run from the pad)
  6 | -> duck nest bank (-5, 0, -137) via (-34, -17), (-36, -27), the lane mouth (-69, -44), (-66, -100), (-11, -140): rest (-5.8, -137.3) | 14 | 14.79 nav / 13.02 player speed | 213.5 / 208.5 | 13.3 / 13.0 | 0 | 0.63 / 0.70
  7 | -> Lane2Start (70, 1, -134) via the PullTrack (73, -48), (73, -110), (66, -126): rest (70.0, -133.1) | 12 | 11.97 | 175.3 | 11.0 | 0 | 0.73
  8 | -> Mill Pond dock north end (93, 1, 70) through the garden gate, via (20, 3), (66, 43), (87, 44): rest (92.8, 69.2) | 9 | 8.82 | 127.0 | 7.9 | 0 | 0.64
  9 | -> Orchard Picnic_North (-150, 0, -15) via (-34, -17), (-40, -26), (-120, -15): rest (-149.2, -15.0) | 12 | 10.78 | 159.3 | 10.0 | 0 | 0.76
  10 | -> Kite Hill foot (272, 0, 143) across the East stubble gate (97, 0), via (20, 3), (37, 14), (53, 14), (65, 2), (97, 0), (166, 57), (180, 54), (255, 118), (252, 126), (255, 128), (263, 121): rest (271.8, 142.2) | 27 | 25.72 | 366.7 | 22.9 | 0 | 0.65; back 25.62 s, 0 jumps
  11 | -> lane's end LaneGate front (-360, 0, 42) via (-29, 18), (-200, 15), (-291, 36): rest (-359.2, 41.9) | 24 | 25.35 nav / 22.75 player speed | 374.7 / 364.8 | 23.4 / 22.8 | 0 | 0.54 / 0.82
  12 | -> Prize Field gate front (90, 1, -55): rest (89.4, -54.7) | 7.5 | 6.93 | 104.0 | 6.5 | 0 | 0.66
  Feet above floor: the largest value anywhere in a graded walk is 0.97, the 1-stud step down off the spawn pad or the NorthWalk top (y 1.0) onto the ground (y about 0); nothing came near 1.5. Hay wagon note: the prompt's wagon point (-94, 0, -76) lies inside HayWagon.Wagon (pos (-94, 0.8, -76), 4 x 1.5 x 5) and Hay, so a character told to go there ends on top of the hay; I used the open ground in front of it (-94, 1, -71) for the walk-in.
  Plain character_navigation straight at the target (no via-points), for the record: walk 5a stopped 2.1 s at (-47.3, -50.0), then jumped Patch1.FenceRun_Back (4.2 high) at (-60.5, 3.65, -91.5), 13.0 s gross; walk 5b jumped Patch2.FenceRun_Back at (-15.4, -92.0) and Fence_YardSouthEast at (-31.4, -135.4), 11.33 s; the return legs jumped the same fences. Those are shortcuts over hoppable fences by a pathfinder that is allowed to jump, not the plan's walks; they are why the table uses the named paths.
  Walk 12 and the Prize Field: see Issue #1. The path walked to the gate front is the plan's R05 line (spawn pad, NorthWalk, gate front), a plain single call, 0 jumps.
  Sessions (9 play sessions, 8 of them 3.5 to 4.2 minutes): 1 movement audit, walks 1, 2; 2 walks 3, 4, 12, first Plot 7 and field attempts; 3 walks 5a and 5b (plain, then via-points); 4 Plot 7 walk-in (plain, then via-points); 5 walks 7, 6, 8, 9; 6 walks 10, 11 and E11; 7 E12, E1, E2, E3, east-corridor field attempt, E4, E5; 8 gate-leaf hop, E8 (void), E8, E7, E6, E9, E10; 9 player-speed runs of walks 6 and 11.

ROUND BUDGET:
- Rounds used: about 110 command rounds over 9 play sessions (the prompt set no round budget) | wall clock: 56 min from the first lock to the last, play time about 41 min | time-boxed: no
- Lost to deaths / stuck recovery / progress stalls: 0 / 0 / 2 (the plain-route hops re-run with via-points; the void E8 run)
- Play lock: ServerStorage.DevPlayLock was read and set to "computer-player <os.time()>" before each of the 9 sessions and cleared after each; from session 5 on the clear and the re-set were one Edit call, no other lock was ever seen. Final state: unset. Sessions 1 to 8 each ended 207 to 255 s after the lock was set. SESSION 9 BROKE THE 5-MINUTE RULE: it ran about 12.7 minutes because I called screen_capture inside the play session and both calls (the retry too) timed out after about 5.5 minutes each. Nothing else was in the Studio at the time. Do not call screen_capture during play.

DEATHS: 0 total
- None. Health 100 throughout; lowest root Y 3.25 (a walk through low terrain), highest 20.12 (a free nav shortcut over Kite Hill's terrace, not a graded walk); no fall below y -20.

WHAT WORKED:
- All 12 Boundary edges held against 3 forward jumps each, with the Cap flush above the hedge: no sample outside any face, final reads 0.74 to 0.77 inside at root height 3.65.
- Every named-path walk ran with 0 jumps and nothing stopped the character on the planner's lines (the two player-speed runs steered along straight lines between the corners with no collision and no stall, so nothing the planner cannot see stands on routes 6 and 11).
- The Plot 7 gate opening (clear from x -97 to -91, posts at x -99 and -89) walked in and out with 0 jumps; the garden gate, the farm yard south gap, the lane mouth, the Orchard approach and the stubble gate all passed.
- Walkers are stopped by the shut Prize Field gate leaf and by the corn ring; the Hub pad, the patch arrival point (0 studs) and the spawn behaved as built.
- Game scripts: no errors. Server-side LogService capture (error and warning lines) was 0 in all 9 sessions.

BUGS FOUND:
- #1 [MEDIUM] the shut Prize Field is open to a jumper (gate leaf and corn ring are under the 7.2-stud jump)
- #2 [LOW] character_navigation hops Plot 7's east gate post instead of walking the opening (the opening itself is clear and walks smooth)

Issues Found:
#1 [MEDIUM]: The Prize Field can be entered before the season by jumping the shut gate leaf or the corn ring
Location: Workspace.Map.FestivalField.Entrance.Gate (UnionOperation, Box fidelity, pos (90, 2.2, -58.5), 10 x 3.5 x 0.5, shut); Workspace.Map.FestivalField.Border.CornRing_East (UnionOperation, pos (206.5, 2.8, -122), 127 x 5.5 x 1.5; CornRing_North, _West and _South are the same 5.5 high); FestivalField.Bounds spans x 78..208, z -186..-58
Expected: walkthrough item 12 asks whether any way in exists while the gate is shut; the plan calls the leaf "shut on purpose".
Actual: walkers are stopped (a plain nav from the pad toward (110.5, 1, -84) ended at (86.1, 4.64, -57.5) against the leaf; from inside, a nav to E8 stopped at (95.0, -60.8)). Jumpers get in two ways. (a) From the gate front (89.9, 4.64, -54.1), forward plus 3 jumps: over the leaf on the first jump (apex Y 12.55) and 71 studs into the field, ending (89.9, 4.64, -125.6). (b) The east corridor (x 208..218, on foot round the field's south-east corner, E3 stands in it): a nav from (217.2, 3.65, -116.2) toward (150, 1, -120) jumped at (211.8, 4.40, -116.5), apex Y 10.96 over CornRing_East, landed near x 204 and ran to x 152.7 (a second jump there cleared Bed2.BedFence). A character inside the shut field can leave only by jumping the leaf again (the void E8 run did).
Impact: until Fri 23 Oct 16:00 UTC the field (from Drop 5 its beds and games) is reachable by any player who jumps; harmless in 4.1.2, which is world-only, and the same is true of the plots ("a 3-stud fence keeps nobody out"), but "shut" holds only for walkers.
Fix: architect — rule whether the pre-season closure must stop jumpers. If yes, world-builder closes it for real as the plan does for the plots and the Boundary: leaf and ring at 9+ studs with an invisible Cap above (shut-state SeasonalDecor), then d5-75 and d5-76 re-run. If no, record it as accepted; no code or world change.

#2 [LOW]: character_navigation hops Plot 7's east gate post instead of walking through the open gate (may be dismissed as nav-tool behaviour)
Location: Workspace.Map.MorePatches.Plot7.Edge.FarmGate.Posts (UnionOperation, PreciseConvexDecomposition, pos (-94, 2.8, -48.5), 12 x 5.5 x 0.5); the hop starts near (-90.7, 4.65, -44.9) and crosses at (-88.8, -48.2)
Expected: walk in to the hay wagon with JumpsSeen 0 (plan: the gate leaf stands open inside, so you can walk in)
Actual: from the gate front a plain character_navigation to (-94, 1, -71) or to the wagon point (-94, 0, -76) steps 3 studs east and jumps the east post (apex Y 11.9; 2 of 2 tries; the wagon-point try also climbed onto the hay with a second jump). With a via-point on the gate line (-94, 1, -50) the same walk-in is smooth: pad to (-94.0, 3.65, -70.1) in 8.60 s, 0 jumps, 0 jumps back out. The opening is physically clear (rays along z at x -97..-91, y 1.5 to 6: no hit; posts at x -99 and -89; the open leaf Gate stands at x -99.5). PathfindingService with AgentCanJump false plans the straight 26 studs at radius 1.5 to 3.5; with AgentCanJump true it plans 32 studs with a Jump waypoint over the east post.
Impact: a path-following player (click-to-move, bots) is led over the post, not through the opening; keyboard walkers are not affected.
Fix: world-builder — optional: run PathfindingService at AgentCanJump true across the opening and, if it keeps choosing the post, move or trim the open leaf (Gate, x -99.5) or the east post; otherwise accept.

Console: clean of game-script errors in all 9 sessions. Studio console shows only Studio's own five UIBlox "FoundationProvider not found" warnings (CorePackages) and the game's info line "PlayerData: mode Memory (in-memory store, Studio only; nothing persists)". A stale "AssistantCommand:12: invalid argument #2 to 'insert'" line was in the log before my first play (not a game script; none of my chunks errored).
Screenshots: 0 taken, 2 timed out (both inside session 9, round "supporting evidence"; the display is not rendering: RenderStepped 0, viewport 1x1, so no human eye saw the world)
WAITING ON AIDEN:
- None
AgentHelpers still installed: yes (GameStateBridge, AgentControl, and my extra CPRecorder; Uninstall.luau removes the folder as a whole)

PLAY SESSION STOPPED: yes (get_studio_state lists Edit only; ServerStorage.DevPlayLock is cleared)
