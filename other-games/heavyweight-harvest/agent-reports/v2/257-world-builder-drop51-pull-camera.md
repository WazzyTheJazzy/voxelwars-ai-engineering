=== WORLD BUILT ===
Cycle: giant-pumpkin v2, Drop 5.1 fix round after the capture run (report 255, issue #2); fast build, Aiden: "Let's get Drop 5.1 published asap"
Studio: 243a5d40-e977-4672-8c47-bb1fe08dd8d9 (place "Heavyweight Harvest", placeId 94361761899405, GameId 10770294697)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/257-world-builder-drop51-pull-camera.md
Architecture: T-Interactive/games/giant-pumpkin/reports/v2/239-roblox-architect-drop51-delta.md, section 5.1 and section 5.9 item 10
Task: re-aim the Tractor Pull's fixed camera so the whole pull, up to the full pull at the bunting, stays in frame on every lane. One instance moves. Nothing else changes.

BUILD TYPE: detail (a fix: one Attachment moves)
LIGHTING: skipped (not this task)

STATUS: THE LIVE WRITE IS NOT DONE (blocked by another agent's lock). The analysis, the replay file, the proof file and the repo edits are done.
- The write chunk's third assertion (ServerStorage DevPlayLock == nil) failed at 11:20 EDT: DevPlayLock = "video-v2 1793027809" (another agent's, set 11:16:49 EDT; by its name and tools/video/README.md, the flythrough-video pipeline). Studio was then in Play almost all the time (its sessions; the Edit windows were a minute or less and the lock was still set at the last read, 11:23). I polled get_studio_state and the lock every 30-60 s from 11:20 to 11:40 EDT (the task allows 15 minutes; I went 5 over to try for an Edit window for the read-only ray test), never stopped a session, never set or cleared a lock, started no session. At 11:41 Studio was still in Play, so I could not even read the lock.
- The live camera is therefore STILL the OLD one, (40, 12, -112) looking (0, 0, -1), local CFrame (-1, 12.15, 22) (last read 11:23: unchanged; Workspace.Map BasePart count 886).
- TO APPLY (one Edit chunk, a minute's work): when DevPlayLock is gone and Studio is in Edit, paste T-Interactive/games/giant-pumpkin/world/d51-257-pull-camera.luau as it is (MODE = "apply"). It asserts the ids, Edit and no play session, no lock, then the OLD state, writes the NEW CFrame, reads it back and returns both. Then paste world/d51-257-pull-camera-proof.luau (read-only): it reads the LIVE attachment and returns the fit table, the 156 sight rays, the dense lane-1 scan and the camera-point check in one go (its verdict lines start FIT, RAYS, LANE1, POINT). Then the two captures (the task's override camera, one at a time): new (40, 28, -95.5) looking at (40, -10, -195.5); old (40, 12, -112) looking at (40, 12, -142). "undo" (MODE = "undo") puts the OLD back.
- Until the apply, the two world files below (the B04 builder line and the d5-76 fallback) are one step ahead of the live place; revert them with git if the apply is not going to be done.

ZONES BUILT: none (a fix: Workspace.Map.Countryside.Near.PullLanes.ChalkLines.GameCamera is to move)
TAGGED OBJECTS: unchanged (read before: GameStart 6, GameSign 5, RideSpot 1, DuckSpot 16, DuckHome 1, PropReaction 5, SitSpot 21, CameraPoint 9)
ASSETS INSERTED: None
TOTAL PART COUNT: 886 / 900 (Workspace.Map BasePart count read before the change; an Attachment is not a part, so it stays 886)
SPAWN: unchanged (1 SpawnLocation under Map)

THE CHANGE (OLD is what the live place holds now; NEW is what the apply writes)
- Instance: Workspace.Map.Countryside.Near.PullLanes.ChalkLines.GameCamera (Attachment, parent the inert ChalkLines union at (41, -0.15, -134); no attributes, tags or children).
- OLD: position (40, 12, -112), look (0, 0, -1) (level). Local CFrame (-1, 12.15, 22) with identity rotation.
- NEW: position (40, 28, -95.5), look (0, -0.38, -1), that is pitched down 20.81 degrees (unit look (0, -0.3552, -0.9348)); local CFrame (-1, 28.15, 38.5). Side-on, centred on x 40 (the pull is x 9.75..70), no yaw, no roll. The look point for a capture is (40, -10, -195.5).
- Why this high and this far south, in one line: the narrowest aspect (1.33) puts lane 1's whole hull inside 3 percent of each side only from about 34 studs of depth, and from there the three AutumnTree canopies (z -107.5..-100.5, y up to 12; trees 07 and 09 at x 17.8..24.8 and 44.9..51.9) hide the chalk "10" for every camera lower than about y 27; at y 28 every sight line clears them by 3 studs.

WHAT RUNS THE CAMERA (read, not assumed)
- FairPlay (StarterPlayer.StarterPlayerScripts.Client.FairPlay, live source and mirror agree): renderCamera sets camera.CFrame = camFrom:Lerp(target, sineInOut(share)) over Motion.EaseCamSeconds (0.6 s); gameCamera() asks the game's own `camera` handler first, else uses start.camera.WorldCFrame, where start.camera = ClientState.find(mark.Parent, "GameCamera", "Attachment") (FairPlay.luau:635, 1144-1151), i.e. the GameCamera that is Lane<k>Start's sibling under ChalkLines.
- TractorPull registers no `camera` handler (its FairPlay.register table has kind, control, button, words, layout, offerable, canStart, begin, finish, held, sent, pose, exit, result), so FairPlay uses ChalkLines' GameCamera for every lane.
- Nothing sets FieldOfView: script_grep over the live place finds only a read (StallCat.luau:694), the mirror agrees; so it is the default 70, FieldOfViewMode Vertical (the Edit camera reads 70 / Vertical). Report 255's measured frame edges (x 10 / 18 / 26 on lanes 3 / 2 / 1 at aspect 1.43) are exactly 70 degrees vertical: 30 x tan 35 x 1.43 = 30.0 and so on.

METHOD OF THE FIT (by projection, say which)
- I did the math myself: a pinhole with vertical FOV 70, sx = 0.5 + 0.5 x / (depth x tan35 x aspect), sy = 0.5 - 0.5 y / (depth x tan35), for a camera at C looking along (0, -sin p, -cos p). I checked it against the engine: driving workspace.CurrentCamera in Edit to the first candidate's CFrame, (40, 22, -93) looking (0, -0.28, -1), and calling WorldToViewportPoint (viewport 1651 x 1153, aspect 1.4319) on ten of the table's kinds of point (nose, sled back, cord, both post tops, a figure) matched my numbers to 0.0001 of a share and 0.001 of a stud of depth; the camera was restored in the same chunk (read back equal). The aspects 1.33, 1.78 and 2.16 are then exact, since the vertical share does not depend on aspect and the horizontal one scales with 1/aspect.
- What is held inside the frame (every aspect): the tractor-and-sled hull of every lane, x 9.75..70 (the sled's back end at 0 ft to the tractor's nose at 50 ft), y 0..6.1 (the rider's head, hips at the RiderSeat y 2.5), z laneZ +- 1.75 (the tractor's own width; the line at the head height on the lane's centre line is the table below and has more room); the bunting's cord (x 16..16.5, y 8..9.5, z -146.5..-121.5) and both post tops (x 15.5..16.5, y 10, z -121 and -147); the four chalk figures 10..40 (z -121.5..-119). Margins asked for: 3 percent clear on each side, nothing in the top 12 percent. I added a bottom margin of 3 percent for the figures.

THE FIT TABLE (NEW camera (40, 28, -95.5), look (0, -0.38, -1), pitch 20.81 degrees)
Edges are the frame's left and right in world x at the lane's depth along the camera axis, measured on the lane's centre line at the rider's head height (y 6.1); the nose is x 9.75 (50 ft), the sled's back end x 70 (0 ft), both at y 6.1; the cord point is (16.25, 8.75, laneZ), where the full pull's Ribbon and Confetti burst.

| lane (z) | aspect | depth | frame left .. right (world x) | 50-ft nose, screen x | 0-ft sled back, screen x | cord, screen y |
|---|---|---|---|---|---|---|
| 1 (-126) | 1.33 | 36.29 | 6.12 .. 73.88 | 0.0536 | 0.9427 | 0.6446 |
| 1 (-126) | 1.78 | 36.29 | -5.17 .. 85.17 | 0.1652 | 0.8320 | 0.6446 |
| 1 (-126) | 2.16 | 36.29 | -14.89 .. 94.89 | 0.2244 | 0.7733 | 0.6446 |
| 2 (-134) | 1.33 | 43.77 | -0.86 .. 80.86 | 0.1299 | 0.8671 | 0.5720 |
| 2 (-134) | 1.78 | 43.77 | -14.48 .. 94.48 | 0.2224 | 0.7753 | 0.5720 |
| 2 (-134) | 2.16 | 43.77 | -26.20 .. 106.20 | 0.2715 | 0.7266 | 0.5720 |
| 3 (-142) | 1.33 | 51.25 | -7.84 .. 87.84 | 0.1839 | 0.8135 | 0.5210 |
| 3 (-142) | 1.78 | 51.25 | -23.79 .. 103.79 | 0.2629 | 0.7351 | 0.5210 |
| 3 (-142) | 2.16 | 51.25 | -37.51 .. 117.51 | 0.3049 | 0.6935 | 0.5210 |

Worst case over the whole hull, bunting and figures (all lanes), at each aspect:
- 1.33: screen x 0.0325 .. 0.9636, i.e. 3.25 percent clear on the left, 3.64 on the right (the left one is lane 1's near-top nose corner at 50 ft; the right one lane 1's sled at 0 ft). 1.78: 14.9 and 15.2 percent. 2.16: 21.1 and 21.4 percent.
- Screen y of everything: 0.4786 (the far post top) .. 0.8972 (the near edge of the figures); the top 12 percent is empty down to 0.479. The near post top is at 0.6835, the far one at 0.4808, the cord's near end 0.7008, middle 0.5720, far end 0.4984. Lane 1's ground edge is at 0.81.
- The horizon sits at y 0.229 of the frame height, so the farm, the tree line and the hills fill 0.23 to 0.48 and the Pull panel (see below) sits wholly in the sky.
- The four figures are fully in frame at every aspect, none touching an edge: "10" at x 0.723..0.798 (1.33), 0.667..0.724 (1.78), 0.638..0.684 (2.16), y 0.852..0.897; "20" 0.567..0.630 / 0.550..0.598 / 0.541..0.580; "30" 0.403..0.465 / 0.428..0.474 / 0.440..0.478; "40" 0.235..0.308 / 0.302..0.356 / 0.337..0.382.
- For the record, the OLD camera (level, (40, 12, -112)): the nose left the frame at 32.8 / 33.8 / 37.2 / 40.9 ft on lane 1 (aspects 1.33 / 1.43 / 1.78 / 2.16), 40.3 / 41.8 / 47.1 / never on lane 2, 47.8 / 49.8 / 57.1 / 65.1 on lane 3 (report 255 measured about 34 and 42 at 1.43); and the four figures were at screen y 1.39..1.71, entirely under the bottom edge. So decision 25's "10" was not clipped by the right edge in the live game, it was out of the picture (the designer's frame, which looks down at (40, 1, -134), is not what the attachment does: it looks level).

CLOSENESS (requirement 2)
- It is as close as the fit allows for this height and pitch: the camera is 30.5 studs south of lane 1's centre line (depth 36.3 on lane 1's head line); the limit is lane 1's near-top corner of the nose at 50 ft at aspect 1.33, which reaches 3.0 percent at z -95.7; I stopped 0.2 stud short of it (3.25 percent). Lane 2's centre (y 3) is 44.9 studs deep along the axis. At y 28 any pitch from 16 to 25 degrees gives a depth within 0.3 percent of this one (44.6 to 44.8; below 16 degrees the bottom margin starts to bind and the camera has to back off), so the pitch was chosen for the picture and the height for the canopies, not for size.
- One choice to name: on the head-height centre line alone (the task's line) the camera could come about 5 percent closer (its margins are 5.4 percent at 1.33); I fitted the whole tractor, z +- 1.75, so that no part of it is cut by the edge.
- Cost, said plainly: a rider is now 8.3 percent of the frame height on lane 2 (9.5 on lane 1, 7.4 on lane 3) and the 4.5-stud tractor 4.0 percent of the width at 1.78; the OLD camera made them 19.8 percent and 8.2 percent on lane 2, but cut them off. The 4:3 case is what costs the size: depth scales with 1 / aspect, so if the narrowest aspect to hold were 1.5 the camera could come 11 percent closer (tractors 12 percent bigger), 1.6 about 17 percent (20 percent bigger), 1.78 about 25 percent (33 percent bigger). Say the number and I move it.
- Pitch and height: I pitched it down 20.8 degrees from y 28 (a higher camera keeps the canopies below the frame and spreads the three lanes apart on the screen) and left the horizon at 23 percent and the whole farm band in view; it is not a shot of ground only.

GUI OVERLAP (requirement 3), read from StarterGui.GameGui
- Pull panel: GameGui.Panel takes the layout of its Pull subframe (FairPlay.applyLayout): PanelPosition {0.436, 0}, {0.013, 0}, PanelSize {0.343, 0}, {0.31, 0}, PanelAnchor (0, 0), PanelAspect 2.7, PanelMinSize (210, 78), PanelMaxSize (420, 156). The Panel instance itself now holds the Regatta layout (Position {0.433, 5}, {0.013, 0}; Size {0.455, 0}, {0.31, 0}); the Pull values are what apply during a pull.
- Result card: GameGui.Result Position {0.5, 0}, {0.56, 0}; Size {0.56, 0}, {0.8, 0}; AnchorPoint (0.5, 0.5); a 1.8 aspect constraint and bounds (300, 170)..(560, 311), so 559.8 x 311.
- The desktop GUI starts under the 58-px top inset (ScreenInsets CoreUISafeInsets); with it these formulas reproduce report 255's frames to 2-4 px (its panel at x 672-1070, card at x 510-1036, y 482-778 of a 1546 x 1080 image).
- At 1.78 (a 1920 x 1080 window): Pull panel px (837, 71)-(1257, 227), shares x 0.436..0.655, y 0.066..0.210. Result card px (680, 475)-(1240, 786), shares x 0.354..0.646, y 0.440..0.728. (At 1.33 / 1440 wide: panel (628, 71)-(1048, 227), card (440, 475)-(1000, 786). At 2.16 / 2332 wide: panel (1017, 71)-(1437, 227), card (886, 475)-(1446, 786).)
- Lane 2's 50-ft moment at 1.78: the burst point (16.25, 8.75, -134) is at px (532, 618) (share 0.277, 0.572); the 50-ft tractor-and-sled hull at x 406..636, y 645..768; the confetti (Speed 14-20, Lifetime 2-3 s, 32 degree spread, drag 1.2: up to about 8 studs sideways and 6.5 up) reaches x 356..676, y 507..618. So it is under NEITHER: the panel's bottom (y 227) is 280 px above the plume's top (y 507); the card's left edge (x 680) is 148 px right of the burst point, 44 px right of the hull, and only the plume's far tail (x 676) comes within 4 px of it, with the card up after the pull ends anyway. The gaps in pixels are the same at 1.33 and 2.16 (the burst at px 292 and 739, the card edges at 440 and 886).
- Other HUD, not asked: the Dial (bottom right) and the BigButton (the 150-px pedal button in the corner). At 1.78 the Dial is px (1553, 870)-(1756, 1010); lane 1's hull at 0 ft ends at y 874, so they share a 75 x 4 px sliver, and the "10" (x 1281..1389, y 920..969) is clear; at 2.16 nothing meets. At 1.33 (a 1440-wide window) the Dial is px (1073, 870)-(1276, 1010): it covers the right 70 percent of the "10" (a 76 x 49 px overlap) and touches lane 1's hull at 0 ft by 4 px; that is the player's own control, on a 4:3 tablet only.

SIGHT LINES AND THE CAMERA POINT (requirement 4)
- What was run on the real geometry (read-only raycasts, Edit, RespectCanCollide false so visible non-collidable parts count; characters (Hub.People) and parts that are both non-collidable and fully transparent skipped; 170 visible CanQuery-false parts also tested by hand as boxes): 120 rays per camera, every 5 ft from x 10 to 70 at y 1, 3 and 5 on each lane's centre line (117), plus the cord's near end, middle and far end (3). The camera first tried, (40, 22, -92.8) (lane points and cord only): 107 reached their targets; 9 hit the target lane's own idle Tractor (Tractor1.Body at x 63.7, Tractor2.Body at x 59.8 and 63.9, Tractor3.Body at x 59.8 and 64.1; each client hides a busy lane's idle set, d5-78's OWN rule); 1 hit another lane's idle unit (lane 3 x 65 y 1 behind Tractor2.Body at (61.4, 4.0, -135.0)); 3 hit the bunting's Pennants cord (lane 2 and lane 3 at x 10 y 5, the air above the hood, at x 16.5, y 8.7; and the cord's far end, which sits inside the cord, 0.6 stud before the target). Nothing else. No part within 1.5 studs of that camera point; the ground is Patches.Patch3.Aisle at y 1, 21 studs below. The d5-76 form of the Pull frame (collidable parts only, PullLanes and People left out): 0 of 6 subject rays blocked. The same run at (40, 24, -93.5) was identical; at (40, 20, -92.5) it failed (105 reached, and lane 1's x 55, 60 and 65 at y 1 ran through the canopy of AutumnTree_09 at y 12), which is where the "about y 22" for the lane points comes from, and the figure points need y 27 and up (modelled below).
- What is NOT yet run on the real geometry: the NEW camera as chosen, (40, 28, -95.5), was fixed after that run (it is the move above the canopies that the first candidate lacked); Studio went into Play (the other agent's) before I could run its 156 rays (117 lane points, 3 cord points and 36 figure points) and its camera-point check. I modelled it instead with the three AutumnTrees' canopies and trunks and the field fence as boxes (their bounding boxes, padded 0.3 stud, which can only over-state a union's real reach): every lane, cord and figure point is clear of all of them, the "10" figure's rays passing AutumnTree_09's canopy 3.1 studs above it (the first, lower candidate, (40, 22, -92.8), failed exactly there in the model: its rays to the "10" run through that canopy). Every other part the region query found in x -10..90, y -5..55, z -125..-75 (the patch fences 4.2 high at z -98..-97, the hay bale 4.2, the hedge strip 8.5, the soil, the corn stalks 6) lies below those lines. The real-geometry run is world/d51-257-pull-camera-proof.luau, to be pasted after the apply (it reads the live attachment; its numbers replace the modelled ones).
- The camera point (40, 28, -95.5): 27 studs above Patch3.Aisle's top (y 1) and 2 studs south of Patch 3's back fence (top y 4.2); nothing in the region query lies above y 12 except the invisible Cap_HedgeStrip_23 (x 19..25, not within 15 studs of x 40). Real GetPartBoundsInRadius 1.5: pending, same run.

REQUIREMENT 5 (decision 25's open item)
- The "10" figure is not clipped: fully inside at every aspect (numbers above), and with the NEW camera not behind a canopy (modelled; real rays pending).
- LANE 1'S TRACTOR IS HIDDEN, once, by the bunting's near post: a camera on the +z side of a pull this long sees lane 1 past the post at x 16, z -121 (1 stud wide, 10 tall). From (40, 28, -95.5) the post hides x 10.15 .. 12.40 on lane 1's centre line at every height 1 to 6 (the tractor's hood and the front of its body), 48 percent of the tractor's side at 48-50 ft and 6 percent from 46 ft; the rider (x about 12.25..13.75 at 50 ft) is clear but for a 0.15-stud sliver; the sled behind it (x 15..20) is clear. Lane 2's and lane 3's shadows fall at x about 4 and -4, west of the nose, so they are not hidden. The shadow moves with the camera's x (x 12.75..14.5 at camera x 28, 6.6..9.65 at camera x 56) but never leaves the path while the camera is centred on the pull, so no camera that holds the pull in frame removes it; only moving the near post 4 studs toward the camera (z -121 to -117; the cord and the pair's 26-stud span would stretch to 30) does (20 percent at 3 studs, 0 at 4). The old camera did not have it (its shadow fell at x 2.6).
  This is the one place the requirement cannot be met by the camera alone: ISSUES #1.
- Everything else on lane 1 is clear in the model (the post, the three trees, the field fence: nothing but the post stands between the camera and lane 1's centre line at 0 to 50 ft); the real dense scan (0.25-stud steps, three heights, every hider other than lane 1's own idle units) is the LANE1 line of world/d51-257-pull-camera-proof.luau.

CAPTURES (METHOD): ONE Edit capture at the new camera and one at the old
- Attempt 1, 11:15 EDT (a minute before the lock appeared, before any change): screen_capture with camera_position [40, 22, -93], look_at [40, -6, -193] (the first candidate, not the final camera) returned a white 3D view with only the HUD on it: the viewport was not drawing. Studio then went into Play (the other agent's) and stayed there, so the retries the task allows (30 s apart, three times) found no Edit window: there is no capture of the NEW camera and none of the OLD. Nothing was copied to reports/v2/257-captures/ (the folder was not created). The first call in the apply sequence above takes them.
- What I used instead: the projection (checked against the engine) and schematic drawings of the frame at the three aspects with the GUI rectangles, the trees and the lanes at 0, 25 and 50 ft; they are in my scratchpad, not in the repo. The numbers above are the proof; no human or camera eye has seen the NEW frame yet.

FILES WRITTEN (names, every one)
1. T-Interactive/games/giant-pumpkin/world/d51-257-pull-camera.luau (NEW): the replay, MODE "apply" or "undo", one chunk each, ids first, then Edit and no play session, then no DevPlayLock, then the state it expects (apply: the OLD camera within 0.01 and 0.001; undo: the NEW one), write, read back, return both CFrames.
2. T-Interactive/games/giant-pumpkin/world/d5-25-pieces-drop51.luau, buildPullLanes, the attach(chalk, "GameCamera", ...) line: now V3(40, 28, -95.5), V3(0, -0.38, -1) with a one-line comment citing reports 255 #2 and 257 and the replay file, so a replay of B04 builds the new camera.
3. T-Interactive/games/giant-pumpkin/world/d5-76-layout-routes.luau, the "Pull" row of FRAMES: the fallback position in cameraOf(...) (used only when the GameCamera attachment does not exist, i.e. B04 is not applied) changed from V3(40, 12, -112) to V3(40, 28, -95.5), a plain recorded number with no other effect: with the piece built the proof reads the attachment's live WorldPosition, so FramesClear follows the new camera by itself.
4. T-Interactive/games/giant-pumpkin/world/d51-257-pull-camera-proof.luau (NEW, read-only, written because I could not run the rays): reads the live GameCamera and returns the fit table, the FIT verdict (hull, bunting, figures; 3 percent sides, top 12 percent, bottom 3 percent), the 156 sight rays, the dense lane-1 scan and the camera-point check. It has not been run (Studio was in Play); it is the same code as the chunks I ran on the first candidate, plus the figure rays and the dense scan.
5. This report.
Not touched: any script, GUI, property or instance in the place (the write is pending), gamemaster/, the HOLD FAST place, T-Interactive/.secrets/. Nothing saved, published or committed. Balance's DROP51_ENABLED not touched.

DO ANY BASELINE OR PROOF SCRIPT RECORD THE GAMECAMERA'S OLD CFRAME? (requirement c)
- world/d5-25-pieces-drop51.luau line 63 (the builder): yes, changed (file 2).
- world/d5-76-layout-routes.luau line 580: the fallback literal V3(40, 12, -112), changed (file 3); the proof otherwise reads the live attachment.
- world/d5-91-roundtrip.luau and d5-92-roundtrip-digest.luau: no. They compare D4Inv inventory digests against world/d5-01-baseline.json, which predates B04 (it has no PullLanes); apply, undo, apply builds the camera from the builder each time, so EQUAL holds with the new numbers.
- world/d5-73-interaction-points.luau: no (its GameCamera is the Guess stand's). world/d5-78-swept-path.luau: no (it reads the lane boxes, not the camera). world/d5-90-install.luau: no (its mark rows are the FolkMark attachments; GameCamera is in no PROP, ATTPOS or mark row).
- Left alone on purpose: tools/board-layout/views.mjs line 132 (PULL_CAM = { pos: [40, 12, -112], look: [40, 1, -134], fov: 70 }), the experience-designer's renderer for the layout board's "pull camera" pictures: it renders a picture, is no baseline, and its look point is a pitched one that never matched the live attachment; changing it would redraw the board. The architect's documents (239 section 5.1's ChalkLines row and section 5.9 item 10; architecture-v2-drop5.md line 1063; architecture-v2-layout.md lines 416 and 910) still say (40, 12, -112): the architect's to update. Older reports are history.

ISSUES:
#1 [MEDIUM]: Lane 1's tractor passes behind the bunting's near post at the finish
Location: Workspace.Map.Countryside.Near.PullLanes.FullPullBunting.Posts (the near post, x 15.5..16.5, z -121.5..-120.5, y 0..10) in front of lane 1 (z -126)
Expected: nothing hides lane 1's tractor (239 section 5.9 item 10).
Actual: from the new camera the post hides x 10.15..12.40 of lane 1 (the hood and the front of the body: 48 percent of the tractor's side) for the last 4 ft of the pull and at rest at 50 ft; the rider and the sled are clear; lanes 2 and 3 are not affected.
Impact: on lane 1 the full-pull frame (the Ribbon and Confetti moment) has a brown pole across the tractor's nose. No camera that keeps the pull in frame removes it (the shadow of any post at x 16 falls inside x 9.75..64.25 for a camera centred on the pull; it clears only east of camera x 58).
Fix: architect / world-builder (a separate piece, not this task) - move the near post 4 studs toward the camera (z -121 to -117) and stretch the cord (Pennants) to match, or accept it; or Game Master: accept it for 5.1.
#2 [LOW]: The pull is smaller on the screen than the old frame
Location: GameCamera
Expected: tractors as big as the fit allows. Actual: a rider is 8.3 percent of the frame height on lane 2 (19.8 percent before, but cut off), set by lane 1's whole pull at 4:3.
Impact: readable, not large; a phone at 2.16 sees the same pull with 21 percent of empty margin on each side.
Fix: Game Master - say the narrowest aspect that must hold (1.5, 1.6 or 1.78 would be 11, 17 or 25 percent closer) and I re-run the fit; or accept.
#3 [LOW]: At 4:3 the Dial covers the "10" figure and lane 1's sled start
Location: GameGui.Dial against the chalk figure and lane 1's start at aspect 1.33
Impact: the player's own HUD sits over a floor marking on a tablet; not on 1.78 or 2.16.
Fix: none needed unless the GM wants the figures higher (a steeper pitch costs horizon).
#4 [LOW]: The live place and the repo disagree until the apply is done (see STATUS).
Location: the GameCamera attachment (live OLD) against d5-25 and d5-76 (NEW)
Fix: Game Master - run world/d51-257-pull-camera.luau (apply) once DevPlayLock "video-v2 1793027809" is cleared and Studio is in Edit, then run world/d51-257-pull-camera-proof.luau and take the two captures; or revert the two world files.
#5 [LOW]: Documents still carry the old camera (239 section 5.1, 5.9 item 10; architecture-v2-drop5.md; architecture-v2-layout.md; tools/board-layout/views.mjs)
Fix: architect (the documents), experience-designer (the board renderer), not the world-builder.

WAITING ON AIDEN:
- None

READY FOR REVIEW

GAME MASTER (2026-10-26): APPLIED AND PROVEN.
- The apply: the video session released its lock at about 12:20 EDT. The GM then ran world/d51-257-pull-camera.luau (MODE apply) at about 12:45 EDT.
  - Before: (40, 12, -112) looking (0, 0, -1).
  - After: (40, 28, -95.5) looking (0, -0.3552, -0.9348), local CFrame (-1, 28.15, 38.5), as predicted.
- The proof: world/d51-257-pull-camera-proof.luau, run on the live attachment.
  - FIT PASS:
    - 1.33: 3.25 % / 3.64 % clear;
    - 1.78: 14.94 % / 15.23 %;
    - 2.16: 21.14 % / 21.38 %;
    - y 0.4786..0.8972, horizon at 0.2287.
    The table equals the report's.
  - RAYS 156:
    - 143 reached;
    - 10 hit their own idle unit (d5-78's OWN rule);
    - 0 hit another lane's idle unit;
    - 3 else: the bunting's Pennants, in front of lanes 2 and 3 at x 10 y 3 beyond the full-pull line, and the cord's far end (its own surface).
  - LANE1: the near post hides x 10.25..12.25 and the Pennants x 12.50..12.75 (issue #1, as predicted).
  - POINT: clear.
- The capture: reports/v2/257-captures/01-new-pull-camera-edit.jpg, an Edit capture with the override at the new camera. It shows the whole run: the bunting, the figures 40/30/20/10, the three tractors and sleds at the start, the pond and the farm. The 3D view drew.
- Rulings:
  - #1: accepted for 5.1. The rider and the sled stay clear. Moving the near post 4 studs closer, or a lane-following camera, goes to Drop 5.2's feel work.
  - #2: accepted. The whole pull on every screen beats bigger tractors that leave the frame.
  - #3: accepted (4:3 only).
  - #4: closed (applied).
  - #5: the architect updates the documents in 5.2.
