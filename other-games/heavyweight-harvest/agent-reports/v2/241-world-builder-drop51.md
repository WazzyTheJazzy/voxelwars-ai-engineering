=== WORLD BUILT ===
Cycle: giant-pumpkin v2, Drop 5.1 (fast build; Aiden 2026-10-26: "Let's get Drop 5.1 published asap")
Studio: 243a5d40-e977-4672-8c47-bb1fe08dd8d9 (place "Heavyweight Harvest", placeId 94361761899405, universe 10770294697)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/241-world-builder-drop51.md (filed verbatim by the Game Master from the hand-back: the subagent could not write report files)
Task: build B04 (pull lanes, Board_Pull) and B07 (kite game pieces) into the Map, proofs, then polish #86 #85 #97 #98 #103 #111 #64

BUILD TYPE: addition (every change is a piece of the d5-90 switch, applied through it, reversible; nothing hand-built)
LIGHTING: skipped (untouched: ClockTime 16.50, Brightness 2.20, Ambient 122,106,88, OutdoorAmbient 180,156,128; no Atmosphere/Sky/Bloom/ColorCorrection)

ZONES BUILT:
- Map/Countryside/Near/PullLanes (B04): 14 parts, 0 lights. ChalkLines (the Lane1Start..3Start GameStart marks, Lane1Exit..3Exit, GameCamera), Tractor1..3 (Body+Wheels), Sled1..3, DistanceBoards, FullPullBunting, PullSign. Openings: the lanes' east ends are open to the access track (x 70..74); the 10-wide gap in FieldFence_TractorField_S (A19) is unchanged. The big tractor's lap is on the north headland: TractorRoute W01 (26, 0, -153), W02 (68, 0, -153), Animals.Tractor posed at W01 (rows applied, old values asserted). CameraPoint: no (the lanes' camera is the GameCamera attachment (40, 12, -112) looking -Z).
- Map/Hub/Signpost/Board_Pull (B04's Hub +1): the board parked since 227b came out of Drop5Stage.New at (17.56, 10.60, 3.62), 6 x 2 x 0.4, word "Tractor Pull".
- Map/Countryside/Middle/KiteHill (B07): +3 parts (KiteStand, KiteRack, KiteSign); the folder now holds 6 (Steps, StepCheeks, KiteBench from B05). KiteStand holds StartPromptAnchor, FlyerSpot1..6 and GameCamera. Openings: none new (steps, corridor x 330..336 and bench stay open). CameraPoint: no.
- Polish pieces B09-B13 (0 parts each, below). Map total 868 -> 886.

TAGGED OBJECTS:
- GameStart: 6 (regatta 1, guess 1, pull 3 with Lane 1, 2, 3, kite 1), GameId on each, every StartPrompt Enabled false
- GameSign: 5 (regatta, guess, ducks, pull, kite), GameId on each
- DuckSpot 16, DuckHome 1, PropReaction 5, SitSpot 21, RideSpot 0 (S3 waits for the ruling), CameraPoint 9 (unchanged), SeasonalDecor 123, tags under ServerStorage 0
- GameStart mark heights (the ground each stands on, read by ray):
  - Lane1Start (70, 4.02, -126), Lane2Start (70, 4.02, -134), Lane3Start (70, 4.02, -142): 4.0 above the mud (0.02). Lane1Exit..3Exit stay y 1.0
  - Kite StartPromptAnchor (337, 28.02, 146): 4.0 above the summit (24.02)
  - Guess GuessAnchor (110.5, 4.00, -84): 3.98 above the ground (already 4.0 in Studio; d5-23 now says 4 too, it said 1)
  - Regatta StartPromptAnchor (93, 2.50, 72): 1.5 above the dock top (y 1.0). Not new, NOT changed (ISSUES #1)
  - Projection from a standing player (viewport 1651 x 1153, FOV 70, camera zoom 12.5 / 8 / 5): a new mark lands at screen y 675 / 663 / 653 (on screen); the architecture's old height (ground + 1) would land at y 823 / 879 / 956

ASSETS INSERTED:
- None. No insert_asset, no generate_*. The voxel models (PedalTractor, PullSled, ChalkLines, DistanceBoards, FullPullBunting, KiteStand, KiteRack) came from the packed _G.D5Models registry. B13 sets Board_Pull's picture to Portraits.Game_pull, rbxassetid://136864647400173 (the project's own uploaded id, art/portraits/uploaded.json)

VERIFICATION:
- Unanchored parts: 0 outside Hub.People (the people rigs); default-named instances in the new zones: 0
- Decorative or thin parts with CanCollide=true: 3 by design: PullSign 0.4, KiteSign 0.4 (the GameSign boards), KiteRack 0.5 (Precise frame, the designer's solid rack)
- Untagged slabs with CanCollide=false: 2, decoration: PullLanes.ChalkLines and DistanceBoards (chalk on the ground, 0.5 thick)
- Interactive objects inside solid geometry: 0 (PullLanes and KiteHill checks: buried [], sealed [] for the lane marks, the track gap, the lane exits, the steps' top, the stand front, the corridor, FlyerSpot1 and the windmill door)
- Sealed openings: 0 (no-jump planner from the access track at (73, -110): Lane1/2/3Start, Lane1/2/3Exit, the PullSign front and the north headland all Success with 0 jumps at radius 3.5, 2.5 and 2; from the steps' top (335, 151): StartPromptAnchor 5 studs, FlyerSpot1 6, FlyerSpot6 26, KiteBench 22, windmill door 18, 0 jumps)
- Tag counts match the Tags table: yes (the switch reads GameStart 6/6, GameSign 5/5, DuckSpot 16/16, DuckHome 1/1, PropReaction 5/5, SitSpot 21/21, RideSpot 0/0)
- Prompts: 129 ProximityPrompts under Map, 1 enabled (the live Hub.SeedStall.Counter.ShopPrompt); the 4 new StartPrompts are Enabled false
- Console errors or warnings after build: 0 mine (engine UIBlox warnings, and one probe of mine, FreeDecor not a member of Patch1 in play)
- Screenshot: taken three times (two in play, one Edit), the 3D view is WHITE and only the GUI draws: the display is not drawing (client RenderStepped about 15/s). No human eye has seen the new places; every check below is by ray, planner or number

TOTAL PART COUNT: 886 / 900 (Hub 200/205, Patches 273/274, FairPaths 34/35, Ground 1/1, MorePatches 25/30, MarketLane 17/20, GlasshouseGarden 17/25, FestivalField 61/75, Near 149/230, Middle 48/70, Far 17/30, Boundary 42/45, PlannerGuards 2/6)
SPAWN: Map/Hub/SpawnLocation at (0, 1.5, 0), enabled, unchanged

REMOVED: None (Board_Pull moved from Drop5Stage.New into the Hub)

ROLLBACK:
- One call each, newest first: _G.D5Install.run("undo", nil, { "B13" }), then B12, B11, B10, B09, B07, B04 (B13 stands on B04). B04's undo returns the lanes and Board_Pull to Drop5Stage.New and puts W01, W02 and the tractor back; B07's units go back to New
- Lighting untouched. Version History (last published v796) also reverts the scripters' and designer's unpublished work, so prefer the switch
- Not run: d5-91 (the full round trip), for the preflight

PROOFS (after the last world write; the dressing restored to preopen and the six hats false after each dressed run):
1. Census (d5-74, CORE_ONLY false): PART CENSUS: PASS, Map 886; the switch's status reads "stage target (42 pieces): Map 886/900 REACHED"
2. Interaction points (d5-73, whole stage B): PASS, 63 points (GameStart 6, FlyerSpot 6, LaneExit 9, DuckSpot 16, PropReaction 5, SitSpot 21, RideSpot 0), 0 failing. GameStart: nearest leg R7>R8 19.0, nearest stand-still mark R1 30.8. Reach on foot from the green: 20 of 20. GuessSign sightline 0 of 121
3. Reach and edge (d5-75 all, 8.1 s): FaceGaps 0 (13,460 rays), CapGaps 0 (12,150), WaysOut 0 (209,356 cells inside, 0 outside), KeepClearHits 0 (274 collidable parts), TerrainOff 0 (6,358 points), Slits 0 (178 parts, 23 pairs)
4. Routes (d5-76, open dressing): RoutesOk 19, RouteSqueezes 0, RouteCrossings 0, RouteWalkThrough 0, SlowestRouteRatio 0.998 (R07 14.0 of 14.0). R09 Tractor Pull 11.0 s of 12.0 (0.92), R17 Kite Hill to the StartPromptAnchor 26.9 s of 27.0, S1 14.5/15, S2 12.8/15, S3 26.7/28. KiteTrail Success (231 studs to the sign foot, 312 to the anchor), KiteJumps 0, KiteTopTested true, FramesClear 5 (Regatta 0 of 7 blocked, Guess 0 of 28, Pull 0 of 6, Ducklings 0 of 5, Kite 0 of 7)
5. Track walk (d5-77): TrackCrossings 0; PullTrack 74 studs, clear width min 15.00; KiteTrack 236 studs, min 8.00, paint 61 of 61
6. Walkers' legs (d5-71, open and halloween): 4 failures in 268 runs, the two accepted H_FERN subject failures per dressing (as in 227b), nearest decor 1.64, worst ratio 1.000
7. LAYOUT GATE reads PASS: "frames 5; kite top tested true: the final proof"

POLISH, ITEM BY ITEM:
- #86 DONE (B09). The notch was x -35..-30, z -48..-46.5 (5 x 1.5), between Patch1.FenceRun_FrontLeft, LanternPost_01 and Hub.Decor.RecordsBoardRearFill. The invisible fill grows 5 studs west to the post: Size 16 x 5 x 3 -> 21 x 5 x 3, centre x -22 -> -24.5. 0 parts. RouteCrossings stays 0, Slits 0
- #85 world half DONE (B12): ShopPrompt.MaxActivationDistance 15 -> 20 (property, no behaviour change until OpenStuds moves). The trail already ends on the counter front (planned from the plot: ... (-30,-10) (-32,-6) (-33,-3) (-35,0)), so no pad moves. In play at (-42.5, -13.1) the bubble Mode is empty: flat 15.10 from CustomerMark against Balance.Stall.OpenStuds 15, 13.73 from the counter. (-45, -16) is 18.9 flat and 17.2 from the counter. THE CODE HALF (242): raise Balance.Stall.OpenStuds 15 -> 20; it covers (-45, -16) with 1.1 to spare and the reach is already 20. I did not move CustomerMark (a move only trades the -Z side for the +Z side) and could not test 20 live (Balance is frozen at run time)
- #97 NOT APPLIED, measured. The beds already have an 8-stud middle gap each (d3-59), but d5-76 takes a union's bounding box, so with "FlowerBorder" removed from EXEMPT the proof reads RouteWalkThrough 28: all 19 main routes read a bed, R01 and R02 too although they pass through the middle gaps. The routes come within 4 studs of the beds at north x -25..-7, 2.5..11, 21.6..32; east z -25..-2, 12..20, 22..30; south x -32..-18, 2..25; west z -30..-21, -16..-6, 0.6..29. Cutting those leaves about a quarter of the flowers (north x 11..21, east z 4..12, south x -17..-4, west z -21..-17; 0 extra parts). Routing through the gaps instead breaks the time targets (R04 4.0 -> about 4.8 s of 4.5). Exemption kept, gate unchanged, comment in d5-76. On a "cut" I build it as B14 from those numbers
- #98 DONE (B10): Hub.SeedStall.Crates.Crate1..4 CanCollide false -> true (they stand on the counter at x -39, y 4.0..5.5)
- #103 NOT REPRODUCED in play, no change. No capture possible (white 3D), so by numbers at the new player's real arrival camera (-46.51, 9.37, -83.81), look (0.20, -0.26, 0.94), FOV 70: the owner's patch has no FreeDecor in play (Patch1.FreeDecor is removed; only the five other patches keep theirs), so no show pumpkin stands in the owner's patch. Only Slot2's PriceSign is enabled (Slots 3-5 Enabled false) at (-54.5, 3.5, -60): 0 of 60 samples hidden by any visible part's box. Patch 1 measured; the others are translations or mirrors
- #111 DONE (B11): KEEPER_LANE_HOME and KEEPER_LANE_END x -42.1 -> -42.6 (z 0 and 5.2, yaw 180 kept) in Studio, art/board-cat/marks.json and d414-90-cat-install.luau's table. 0.19 stud clear at his 2.41 reach. Still the scripter's: re-run 210's arm sampler, and raise Pip.TurnSeconds if his two counter steps (1.1 and 1.3 studs) look quick
- #64 FIXED in play, with evidence: groups registered Default, FolkRigs, Characters; collidable(Characters, FolkRigs) = false; all 102 BaseParts under Hub.People are FolkRigs; the player's 19 character parts are Characters; the six rigs' UpperTorso and LowerTorso still read CanCollide true (the engine re-enables them), yet a character put inside each of the six torsos moved 0.00 studs in 1 s, while the control (inside Hub.Decor.HayBaleStack_01) was pushed out 2.34 flat and 1.51 up
- Also (B13): Board_Pull's Picture was empty on both faces (parked before the others got theirs); set to Game_pull, as Board_Regatta and Board_Kite carry theirs

DECISIONS I MADE (state each, revert on request):
1. B04 and B07 MOVED from d5-23 to a new world/d5-25-pieces-drop51.luau (so the marks could change without re-pasting 29 KB); same rows, same units, one change each: the GameStart mark y is the floor under it + 4.0 by ray (Lane marks 4.02, kite 28.02), not the architecture's y 1 and 1.5 above the summit
2. d5-23's GuessAnchor line now says y 4 (Studio already had 4.0). Studio's loaded d5-23 closure still builds it at y 1 if that unit were ever destroyed and rebuilt; a fresh load takes the repo's
3. d5-90's HOLD is empty and TAG_COUNT is GameStart 6, GameSign 5 (repo and live table); d5-74 CORE_ONLY false with a RIDE_SPOT flag (RideSpot 0); d5-73 CORE_ONLY false, RideSpot 0
4. #97 held back on visual grounds (about three quarters of the Hub green's flowers), not on part cost; #103 closed without a change
5. The polish pieces were loaded into Studio as chunks (B09-B12 in one, B12 and B13 alone), each equal to the repo's d5-26 text apart from comments

ISSUES:
#1 [MEDIUM]: The regatta's start mark is only 1.5 above the dock
Location: Workspace.Map.GlasshouseGarden.MillPond.Dock.Planks.StartPromptAnchor, (93, 2.5, 72), dock top y 1.0
Expected: 3.5 to 4.5 above the floor, today's rule   Actual: 1.5 (a standing root is at 4.0, so the mark is at knee height)
Impact: the guess stand's failure class (the prompt hides when its point falls off a close camera); the live regatta may have it
Fix: world-builder - one attachment row, y 2.5 -> 5.0 (4.0 above the dock), on a yes; B01's builder in d5-23 changes with it

#2 [MEDIUM]: The pull's start marks moved up, and the offer bubble goes with them
Location: PullLanes.ChalkLines.Lane1Start..3Start (y 4.02); FairPlay OFFER_LIFT_STUDS = 3
Expected: the architecture's y 1 (the lane marks also serve as the lanes' start points)   Actual: y 4.02 by the GM's rule; Lane1Exit..3Exit stay y 1.0; ground 0.02
Impact: TractorPullService and the client pull must take x and z from the mark, and y from the Exit mark or a ray; with a mark 4 studs up the offer bubble (mark + 3) sits about 7 above the ground, 3 over a head, so 0 to 1 is head height (the guess stand has it today)
Fix: luau-scripter (240, 242) - read x, z only; tune OFFER_LIFT_STUDS

#3 [MEDIUM]: The pull and kite have no designer assets in the place yet
Location: ReplicatedStorage.Assets.Ui (no SignGui_pull, no SignGui_kite) and Assets.Games (RacerBoat_*, Paddle, PumpkinBoat, Duckling only)
Expected: FairCardService clones SignGui_<gameId> onto each GameSign of an enabled game; the pull and kite clients draw a moving tractor and sled and kites   Actual: the world pieces stand, no templates
Impact: with the rows enabled the two signs show nothing and the games have no visuals
Fix: experience-designer - build SignGui_pull, SignGui_kite and the pull and kite game templates (not mine); GM to schedule

#4 [LOW]: Board_Pull has no writer
Location: Hub.Signpost.Board_Pull; Content.Text SignpostRegatta and SignpostKite only
Expected: FairCardService writes each new board's word   Actual: it writes Regatta and Kite; "Tractor Pull" and the picture come from the build (B13)
Impact: none today; a re-word would not reach this board
Fix: luau-scripter (240) - a SignpostPull row if the word should be data-driven

#5 [LOW]: #85 needs its code half
Location: Balance.Stall.OpenStuds = 15
Expected: the stall opens from the booth's north-west and west sides   Actual: only inside 15 flat studs of CustomerMark
Impact: the blind-play approach (-42.5, -13.1) still gets no prompt
Fix: luau-scripter (242) - OpenStuds 20

#6 [LOW]: #97's premise does not hold
Location: Hub.Decor.Green_FlowerBorder_North/East/South/West, d5-76 EXEMPT "FlowerBorder"
Expected: one gap per bed lets the proof count the beds   Actual: 28 hits, see POLISH
Impact: none for players; the exemption stands
Fix: Game Master - keep, or say "cut"

#7 [LOW]: No eye has seen the new places
Location: Studio viewport (play and Edit captures)
Expected: a drawn 3D frame   Actual: white, GUI only
Impact: lanes, rack, stand and board pictures unseen
Fix: Game Master - when Aiden brings Studio's window up, capture (92, 14, -112) toward (58, 2, -134), and the summit from (326, 30, 166)

HANDOFF FOR THE SCRIPTERS (paths as built):
- Lanes: Workspace.Map.Countryside.Near.PullLanes.ChalkLines holds Lane1Start..3Start (GameStart, GameId "pull", Lane 1..3, y 4.02), Lane1Exit..3Exit (74, 1, laneZ) and GameCamera (40, 12, -112) looking -Z; laneZ -126, -134, -142. Tractor1..3 (Body, Wheels) at x 62, Sled1..3 (Sled) at x 67.5, PullSign (78.8, 2, -134). The big tractor laps W01 (26, 0, -153) to W02 (68, 0, -153)
- Kite: Workspace.Map.Countryside.Middle.KiteHill.KiteStand holds StartPromptAnchor (337, 28.02, 146), FlyerSpot1..6 (x 338, y 24.5, z 156..176, facing +X), GameCamera (326, 30, 166) looking (1, 0.3, 0); KiteRack beside it; KiteSign (272, 2, 141) at the hill's foot
- Waiting on the ruling (report 239): S3's RideSpot (RIDE_SPOT false in d5-23) and the gate-rail pennants re-layout; I have built neither

WAITING ON AIDEN:
- None new (the standing studio_ui gate: Alt+P is Aiden's; the world exists only in the open Studio session until he publishes)

REPO FILES CHANGED (not committed; the Game Master commits):
- world/d5-25-pieces-drop51.luau (new, 10,781 bytes, djb2 3680448454): B04, B07
- world/d5-26-polish-drop51.luau (new, 7,124 bytes, djb2 2478708288): B09-B13
- world/d5-23-pieces-b.luau (29,083 bytes, djb2 753808038): B04 and B07 removed, GuessAnchor y 4, header note
- world/d5-90-install.luau (55,316 bytes, djb2 3991572157): HOLD {}, TAG_COUNT, chunk list 6b and 6c
- world/d5-74-part-census.luau (13,793), world/d5-73-interaction-points.luau (16,844), world/d5-76-layout-routes.luau (comment only, 40,703)
- art/board-cat/marks.json and world/d414-90-cat-install.luau (#111)
- Fresh-session load order: d5-22, d5-12, d5-20, d5-21, d5-24, d5-23, d5-25, d5-26, d5-90 (status first)

Play session: DevPlayLock "world-builder-241 2026-10-26T02:55:10Z" set, one solo session started and stopped by me, lock cleared; Studio left in Edit, no Dev* attribute, workspace.D5Temp absent, ServerStorage holds Templates, SeasonParked, Drop5Stage (LayoutProof inside it). Nothing saved or published.

READY FOR REVIEW
