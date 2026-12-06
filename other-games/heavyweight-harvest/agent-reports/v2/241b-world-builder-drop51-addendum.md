=== WORLD BUILT === (ADDENDUM 1, the Game Master's follow-up of 2026-10-26)
Cycle: giant-pumpkin v2, Drop 5.1 (fast build)
Studio: 243a5d40-e977-4672-8c47-bb1fe08dd8d9 (place "Heavyweight Harvest", placeId 94361761899405, universe 10770294697)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/241b-world-builder-drop51-addendum.md (filed verbatim by the Game Master from the hand-back: the subagent could not write report files)
Task: Board_Pull dark; S3's RideSpot as its own piece; #97 closed; the 5.9 proofs; #108 and the frames skipped

BUILD TYPE: addition (pieces of the d5-90 switch)
LIGHTING: skipped (untouched)

ZONES BUILT:
- Hub.Signpost.Board_Pull (B04): installs DARK, both faces' SurfaceGui.Enabled false, and with its picture (Portraits.Game_pull). Not as two PROP rows: see ISSUES #1. The B04 board row's onInstall does it on every install, first apply or re-apply. Read back: FrontGui false, BackGui false, picture rbxassetid://136864647400173.
- B13 (the picture) RETIRED, folded into that same hook (ISSUES #1). Piece list is B01-B12 and B14.
- Map/Countryside/Near/Animals/Tractor/Trailer/RideSpot (B14, new): Attachment at the Trailer's centre + (0, 2.4, 0) = (19.50, 3.15, -153.00) with the tractor at its lap start; tag RideSpot; RidePrompt: Style Custom, E, ButtonX, MaxActivationDistance 12, RequiresLineOfSight false, HoldDuration 0, Enabled false. 0 parts. d5-23's RIDE_SPOT row moved into it (d5-23 has no RideSpot row now; B06's 21 seats are never re-applied). The id is B14: the delta's B13 is taken, and its B14 (the bed cut) was never built.
- Map 886 / 900, unchanged.

TAGGED OBJECTS:
- RideSpot 1; GameStart 6; GameSign 5; DuckSpot 16; DuckHome 1; PropReaction 5; SitSpot 21; CameraPoint 9; tags under ServerStorage 0. The switch reads every tag 1:1 with the Tags table.

ASSETS INSERTED:
- None.

VERIFICATION:
- Unanchored parts outside Hub.People 0; the 14 stage B pieces read applied (B01-B12, B14 as registered); stage target "42 pieces, Map 886/900 REACHED"; LAYOUT GATE PASS (frames 5, kite top true).
- Prompts: 130 ProximityPrompts under Map, 1 enabled (the live Hub.SeedStall.Counter.ShopPrompt). Enabled false: Lane1Start, Lane2Start, Lane3Start, the kite StartPromptAnchor, the guess GuessAnchor, the regatta StartPromptAnchor, and the new Trailer.RideSpot/RidePrompt.
- Leftovers: no workspace.D5Temp, no probe part, no DevPlayLock (no play session this round), LayoutProof inside Drop5Stage, ServerStorage holds Templates, SeasonParked, Drop5Stage.
- Screenshot: not possible. A capture from (92, 14, -112) toward (58, 2, -134) is white (the 3D view is not drawing; GUI only). #108 (the KiteSign beside the dirt) and the frames of 5.9 #9-10 (the pull camera, the kite camera at 0, 200 and 500 ft, the weigh-in with a kite) are SKIPPED; they need a drawn viewport.

PROOFS (5.9):
1. Swept path (new world/d5-78-swept-path.luau): PASS, all three lanes. Box x 9..70, y 0..6, z laneZ +- 2.5 (z -128.5..-123.5, -136.5..-131.5, -144.5..-139.5): 0 obstacles. Ignored by rule: the chalk (ChalkLines, DistanceBoards: ground markings, top 0.1), and each lane's own idle Tractor and Sled (3 parts: the client hides them while the lane is busy). FullPullBunting.Posts meets the box only by its bounding box, its Precise geometry (the two posts at z -121 and -147 with the gap between) does not. Terrain under each box: 105 samples, y 0.02 to 0.02 (bump 0.00, limit 0.25). West of the nose's x 9: lanes 1 and 2 nothing within 80 studs; lane 3 first meets DuckPond.NestBox.Box at x -1.7 (11.5 past the nose's 9.75).
2. Keepsake loop (new world/d5-79-keepsake-loop.luau, cached as _G.D5Keepsake): THE DELTA'S PROPOSAL FAILS (30 checks). Convention used: world = arrival.CFrame:PointToWorldSpace(Vector3.new(x, 0, z)), local +X right and +Z = -LookVector; every ArrivalPoint looks out of the patch toward its gate (patches 1-3 look (0.21, 0, 0.98), 4-6 (0.21, 0, -0.98)), so +Z runs deeper into the patch. The aisle is 8 wide with soils flush on both sides (z -79..-65) and the arrival frame is turned 12 degrees to it, so the proposal's (3, 3), (3, 7) stand 0.44 and 0.00 studs from Slot4's soil (mirrored in patches 4-6). Rules checked at 1.5: floor within 0.5 of the arrival's floor (1.00), inside the patch's fence, clear of collidable parts, soils, fences, gate posts, hay; the four legs sampled every 0.25.
   FINAL OFFSETS for Balance, through scripter 240: Ducks.KeepsakeLoop = { { -1, 3 }, { 1, 3 }, { 1, 7 }, { -1, 7 } } (2 wide, 4 deep, perimeter 12). All six patches PASS: points clear 3.65, 2.40, 1.57, 3.52 (mirrored in 4-6), least clearance 1.57 on points and legs, floor 1.00 ok, inside true. A scan of all rectangles confirms the symmetric ones are limited to about 1.5 wide at depth 7 to 10. Bigger loops that also pass: the taper { -1.75, 3 }, { 1.75, 3 }, { 0.8, 8 }, { -0.8, 8 } (perimeter 15.3, least clearance 1.57 on legs, 1.66 on points) and the strip { -0.75, 3 }, { 0.75, 3 }, { 0.75, 10 }, { -0.75, 10 } (perimeter 17, 1.71 and 2.64). I report the rectangle; the architect may prefer the taper.
3. d5-73 whole stage B with RideSpot 1: PASS, 64 points (DuckSpot 16, FlyerSpot 6, GameStart 6, LaneExit 9, PropReaction 5, RideSpot 1, SitSpot 21), 0 failing. RideSpot: nearest leg R3>R4 at 70.7, nearest stand-still mark T4W at 83.4 (rule 14). Reach on foot from the green 20 of 20, GuessSign sightline 0 of 121.
4. Per-piece round trips (new world/d5-80-piece-roundtrip.luau): apply, undo, apply, EQUAL, each cycle twice. The digest is a sorted multiset of 4,576 lines (every instance of Workspace.Map with its CFrame, size, colour, material, transparency, collision flags, fidelity, prompt, gui and image properties, attributes and tags; Terrain's attachments; the workspace's children; the structure of Drop5Stage), hash 2795565599.
   B04 EQUAL (undo: 57 lines leave the world, the 2 units go to Drop5Stage.New), B07 EQUAL (3 units), B09 EQUAL, B10 EQUAL, B11 EQUAL, B12 EQUAL, B14 EQUAL, B13 EQUAL (before its retirement). Hash before = hash after = 2795565599, and the two undone states equal each other, in every cycle.

INCIDENT (disclosed): my first B04+B13 cycle failed and left B04 and B13 UNDONE for a few minutes (the length of my diagnosis): the pull lanes, Board_Pull and the big tractor's old lap, Map 871. Restored with the switch (apply B04, then B13) and the world digest read 2795565599 again, identical to before. If Aiden pressed Alt+P in that window, the published build would lack the lanes and the board (both dark and off anyway). I now run groups one piece at a time and re-apply on any failure.

ROLLBACK:
- One call each, newest first: _G.D5Install.run("undo", nil, { "B14" }), then B12, B11, B10, B09, B07, B04. Lighting untouched.

ISSUES:
#1 [MEDIUM]: The switch cannot record a PROP row on a unit that its own piece parks
Location: world/d5-90-install.luau (H.prop probe), B04's two PROP rows (FrontGui.Enabled, BackGui.Enabled) and the retired B13 (Picture.Image)
Expected: rows that set a property of the pull board, as the follow-up asked   Actual: while the board is staged the rows' path is missing, so the probe reads BAD: the undo's last assertion fails, the apply's preflight refuses the piece, and a whole-stage apply after a whole-stage undo (the full d5-91 of W4) would stop at B13. I built the PROP rows first; the round trip found it.
Impact: none now. B04 installs the board dark and with its picture through the board row's onInstall (same result, same atomic piece, EQUAL in the digest); B13 is folded in. I checked the other dependent pieces: B06 (on A10), B07 (on B05), B08 (on A16) read fine because stage A is applied first in a whole-stage apply.
Fix: none needed. If row-level records are wanted later: an absent-when-missing flag on H.prop (a 55 KB reload of d5-90, not done).

#2 [LOW]: The keepsake loop's offsets change
Location: delta 4.7 Ducks.KeepsakeLoop {{-3,3},{3,3},{3,7},{-3,7}}
Expected: the proposal   Actual: fails, see PROOFS 2
Impact: the duckling's lap is 12 studs, not 20
Fix: luau-scripter (240) - Balance Ducks.KeepsakeLoop = { { -1, 3 }, { 1, 3 }, { 1, 7 }, { -1, 7 } } and read each point as arrival.CFrame * Vector3.new(x, 0, z)

#3 [LOW]: #108 and the frames of 5.9 #9-10 not done
Location: the KiteSign, the pull camera (lane 1's tractor, the "10" figure), the kite camera at 0, 200 and 500 ft, the weigh-in kite capture
Expected: a drawn viewport   Actual: the 3D view is white
Impact: no human eye has seen those frames
Fix: Game Master - when Aiden brings Studio's window up; the geometry proofs above stand meanwhile

(Still open from my first report: the regatta's StartPromptAnchor is 1.5 above the dock (ISSUES #1 there), OFFER_LIFT_STUDS 3 puts the offer bubble about 7 above the ground for the 4-stud marks, Board_Pull has no FairCardService writer, and the pull and kite SignGui templates are not built yet.)

WAITING ON AIDEN:
- None new (the standing studio_ui gate: Alt+P is Aiden's).

REPO FILES CHANGED (not committed; the Game Master commits):
- world/d5-25-pieces-drop51.luau (14,173 bytes, djb2 2729487004): B04's board row onInstall (dark and picture), B14 added
- world/d5-26-polish-drop51.luau (6,211, 1196855632): B13 retired
- world/d5-23-pieces-b.luau (28,647, 4003813298): RIDE_SPOT and its row removed
- world/d5-90-install.luau (55,461, 2482042850): TAG_COUNT RideSpot 1, chunk list 6b and 6c
- world/d5-73-interaction-points.luau (RideSpot 1), world/d5-74-part-census.luau (RIDE_SPOT true)
- new proofs: world/d5-78-swept-path.luau, world/d5-79-keepsake-loop.luau (LOOP set to the final offsets, with the proposal's failure recorded), world/d5-80-piece-roundtrip.luau
- Studio holds the same behaviour: d5-25 was loaded whole, the dark and picture hook and B13's removal were applied live to the registry, and d5-80's cycle was loaded in two chunks.

READY FOR REVIEW
