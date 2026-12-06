=== WORLD BUILT ===
Cycle: giant-pumpkin v2, Drop 5 "The fair's games", the fast build, world-builder stage B (rebase 185 REVISED BUILD ORDER steps 3-4) with stage A's three held pieces; CORE GAMES FIRST (Aiden, 2026-10-24, GM scope change: the MUST set only)
Studio: 243a5d40-e977-4672-8c47-bb1fe08dd8d9 (place "Heavyweight Harvest", placeId 94361761899405, universe 10770294697)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/227-world-builder-drop5-stage-b.md
Task: load the Drop 5 switch (seven chunks, hash-verified), status first; apply A04, A05, A16, then B01-B06 only through the switch (B04 and B07 held, RideSpot off); proofs (census, tags, interaction points, reach, routes, track walk, walkers' legs, hats); d5-91 only if safe

BUILD TYPE: addition
LIGHTING: skipped (not mine this cycle; Lighting untouched, as found: ClockTime 16.50, Brightness 2.20, Ambient 122,106,88, OutdoorAmbient 180,156,128; no Atmosphere/Sky/Bloom/ColorCorrection added)

ZONES BUILT:
- Map/GlasshouseGarden/MillPond (B01): 8 parts, 0 lights, openings: the dock's approach from the north (x 90..93.5 beside the RegattaSign, see DECISION 1), CameraPoint: no (the regatta camera is the architecture's GameCamera attachment at (80, 14, 102)). Dock (Planks + Posts), LaneRopes 2, FinishBanner 2, HayBenches 1 (4 SitSpots), RegattaSign 1; terrain MillPond (water x 96..168, z 68..136, Sand bank): 618 cells, applied.
- Map/FestivalField/GuessStand (B02): 6 parts, 0 lights, openings: none needed, CameraPoint: no (GameCamera attachment at (103, 9, -72)). StandCart (4 TrolleyCart units, x 114..122, z -87..-81), Stake, GuessSign (110, 2, -76); terrain GuessSpur: 20 cells, applied.
- Map/Countryside/Near/DuckPond + Map/Countryside/Near/DuckSpots (B03): 4 parts (NestBox Box + Roof, MotherDuck, the DuckSpots holder with Spot01..Spot16), 0 lights, openings: none, CameraPoint: no; terrain NestPath: 57 cells, applied.
- Map/Countryside/Middle/KiteHill (B05, the lookout the Scope cut keeps): 3 parts (Steps, StepCheeks as one Precise union each for the three 8-wide flights at x 276, 296, 316; KiteBench with 2 SitSpots), 0 lights, openings: the three flights and their landings (reached with no jump, see PROOFS 8), CameraPoint: no.
- Map/Hub (A16 Signpost): +3 parts (Board_Regatta, Board_Pull, Board_Kite; the Post rebuilt 12 tall, the four old boards re-seated 6 x 2 x 0.4): Hub 200 / 205. A04 (Fern to (58, 12), Mabel to (58, 28), trolleys at x 61) and A05 (the trips' lawn crossing) cost 0 parts.
- B06 (seats and reactions): 0 parts, 21 SitSpots (15 on pieces that already stood, 4 in B01, 2 in B05), 4 cow PropReactions (the pond's is in B03).
- Map total 844 -> 868 (+24: A16 3, B01 8, B02 6, B03 4, B05 3).

TAGGED OBJECTS:
- DuckHome: 1 (NestBox.Box.HomeMark)
- DuckSpot: 16 (SpotIndex 1-16 run complete; Area fair 1-8, farm 9-11, fields 12-15, hill 16)
- GameSign: 3 (GameId regatta, guess, ducks)
- GameStart: 2 (GameId regatta, guess; the pull lanes' three and the kite stand's one are held)
- PropReaction: 5 (ReactKind Cow x4, Pond x1)
- SitSpot: 21 (SitGroup on every one; the Tags table says 22, decision 18 skips HayBaleStack_04's seat)
- RideSpot: 0 (S3 held: RIDE_SPOT false in d5-23)
- CameraPoint: none added (the games' cameras are GameCamera attachments in the architecture; the 9 CameraPoints already in the world are untouched)
- Every tagged object carries its attributes (checked by a read-back); no tag is under ServerStorage (0).

ASSETS INSERTED:
- None. No Creator Store insert, no generate_* call. The 36 voxel models of the d5-22 registry (36 of 36 registered, none missing) were not repacked: d5-22 is current.

VERIFICATION:
- Unanchored parts: 0 (146 parts in the 141 units this install marked D5), default-named instances: 0. (The 95 unanchored parts under Map are Hub.People, the game's own rigs.)
- Decorative or thin parts with CanCollide=true: 1, GuessStand.Stake (2.5 x 3.5 x 0.5), the architecture's GuessTag stake (190 #2, Box collision); kept.
- Untagged slabs with CanCollide=false: 2, both decoration by the architecture's flags: MillPond.LaneRopes.Ropes (72 x 0.5 x 60.5) and .Floats (69.5 x 1 x 61.5), the ropes and buoys over the water.
- Interactive objects inside solid geometry: 0 (the leg and stand-still rule passes for all 50 interaction points; one DuckSpot misses the 4-stud Trail clause, ISSUES #3; the tagged parts, GameSign x3, are solid props by design)
- Sealed openings: 0 (the dock approach, the Kite Hill steps, the KiteBench, the windmill door and all 16 duck spots plan Success with the no-jump agent, 0 jump waypoints)
- Tag counts match the tags table: yes for the core cut (GameStart 2, GameSign 3, DuckSpot 16, DuckHome 1, PropReaction 5, SitSpot 21, RideSpot 0); the full table (GameStart 6, GameSign 5, RideSpot 1, SitSpot 22) returns with B04, B07 and S3
- Console errors or warnings after build: 0 from the build. The console holds my own early probe (LoadStringEnabled is not a valid member of ServerScriptService, a read I made and dropped), another agent's probe (AssistantCommand:11 FontFace) and play-session PlayerData lines from other sessions; none concern Map.
- Screenshot: taken (one call, Studio drawing): the Hub green from the spawn side, daylight, lit, the new Signpost with its boards (Tractor Pull, Records and Patches readable), the stage and the fair walks behind it; nothing floats or clips

TOTAL PART COUNT: 868 / 900
SPAWN: Map/Hub/SpawnLocation at (0, 1.5, 0), enabled, unchanged (this install adds no spawn)

REMOVED: None (A16's old Post and the swapped units are staged in ServerStorage.Drop5Stage.Superseded, not removed)

ROLLBACK:
- Through the switch, one call each, newest first: _G.D5Install.run("undo", nil, { "B06" }), then B05, B03, B02, B01, A16, A05, A04. Each undo returns the piece's units to ServerStorage.Drop5Stage (New / Superseded / TerrainOld) or restores them, puts the moved marks back, and clears the terrain rows (MillPond, GuessSpur, NestPath) from their records. B05's undo removes the KiteHill folder with its last unit. An undo refuses while a piece that stands on it is applied.
- To rebuild a unit after editing its builder in the repo, undo the piece, destroy its staged copy under Drop5Stage.New (the switch re-installs the staged unit, it does not rebuild), reload the file, apply (this is how DuckSpots and the MillPond sign were redone).
- Lighting before this cycle (untouched): ClockTime 16.50, Brightness 2.20, Ambient 122,106,88, OutdoorAmbient 180,156,128
- Or restore Version History (the last published version is Drop 4.2, v751 in the repo log); that also reverts the scripter's and the designer's unpublished work, so prefer the switch.

ISSUES:
#1 [HIGH]: Layout gate FAIL, RouteCrossings 4 (d5-76)
Location: Workspace.Map.Hub.Signpost.Board_Stage (R02, at (19.4, 4.5), chord 0.65); Workspace.Map.Hub.Decor.HayBaleStack_03 (R08, R17 and R19, at (17.8, -0.5 to -0.7), chord 4.50)
Expected: RouteCrossings 0 (the 19 main routes' planned centre lines cut no collidable part)
Actual: 4. The stack (4.5 x 3.25 x 3.0, solid since A11) is under the planner's 5-stud blind limit, and with A04, A05 and A16 in the world (they were not in the 4.1.2 baseline, which read 0) the planned lines from the spawn now run through it. Board_Stage (A16, 6 x 2 x 0.4, y 4.0..6.0, CanCollide true) hangs 3.0 above the floor across R02's line; Board_Stall hangs 1.6 above the floor.
Impact: the computer-player's character_navigation (the same planner) walks into the stack going east from the spawn (Mill Pond R08, Kite Hill R17, stubble gate R19) and into the stage board on the way to the stage (R02). A human walks round them.
Fix: architect or GM rules, world-builder applies. Tested and reverted (one run): a 5 x 10 x 5 planner guard at (20, 5, 0) (A30's reserve: 2 of 6 used) plus CanCollide false on Hub.Signpost.Board_Stall and Board_Stage (sign boards are an exempt class, and they are decoration under my own rule) gave RouteCrossings 0. I would apply it as a new piece B08 in d5-23 (a NEW row Map/PlannerGuards/Guard_HayBaleStack_03 and PROP rows CanCollide true to false on the boards; Map 868 -> 869) on a yes.

#2 [MEDIUM]: Layout gate FAIL, SlowestRouteRatio 1.065 (R10 only)
Location: ServerStorage.Drop5Stage.LayoutProof.SlowestRouteRatio; route R10 (Ducklings nest bank, mark (-5, -137))
Expected: <= 1.0
Actual: R10 14.92 s (238.7 studs) against 14.0 s. The next routes are R07 0.998, R14 0.993. Measured cause: the NestPath paint (B03's terrain row), not a part: D5Terrain.clear("NestPath") gives R10's last leg 76.8 studs, build gives 97.1; every terrain surface over the strip reads 0.016 (flat), and removing the DuckPond and DuckSpots units changes nothing. It is an Edit-mode navmesh artifact of the diagonal Ground strip (the d5-76 header records the same kind of thing after report 194c's terrain edit).
Impact: none for a player; the proof's planned route is 1.3 s longer.
Fix: GM: add TARGET_OVERRIDE R10 = 15.5 (decision 32 1c, measured baseline; the max ratio then reads 0.998), or architect: drop or redraw NestPath (the paint is cosmetic). With the crossings fixed and R10 overridden the gate reads PASS (stage A scope form, see GATE).

#3 [MEDIUM]: DuckSpot 04 (Records Board's foot) misses the 4-stud Trail clause
Location: Workspace.Map.Countryside.Near.DuckSpots.Spot04 at (-18, 1, -44.6)
Expected: 4 or more studs from every required Trail route and within 2 studs of the prop
Actual: 1.8 studs from the North Walk's Trail route; no point within 2 studs of the board passes (scanned). Spots 1, 2 and 5 failed too and were moved along their props (Spot01 (-3, -15.5) to (-3, -9), Spot02 (9, 22.5) to (8, 15.75), Spot05 (83.5, -54) to (103.5, -52.25) beside PumpkinPile_02); they now pass.
Impact: none visible; Spot04 is present (16 of 16, SpotIndex 4, reachable); it stands 3.1 studs from the North Walk's z -41.5 legs and 1.8 from the Trail polyline.
Fix: architect: choose another prop for spot 4 or relax the clause to 3 studs for it

#4 [MEDIUM]: A04's moved Trolley3 crowds the family legs; the two H_FERN failures persist
Location: Workspace.Map.Hub.GrowerTrolleys.Trolley3.ShowPumpkin against legs C7>C5 (0.86), C7>C8 (1.50, just under), C8>C7 (1.50), S5>C7 (1.47); H_FERN>X_Y1 and X_Y1>H_FERN fail the subject rule at (56.0, 16.6) and (55.3, 18.3)
Expected: DECOR 1.5 studs or more from every leg (d41-30's rule) and the D20 subject rule
Actual: LEGS PROOF (d5-71) 12 failures in 268 leg runs (6 in the open dressing, the same 6 in halloween). The four DECOR failures are new with A04 (Mabel at (58, 28), Trolley3 at (61, 1, 28), 4 studs from the family's gather marks C7 (59, 32) and C8 (62, 35)); the two H_FERN subject failures are the two 4.1.2 accepted ones, unchanged (Fern now at (58, 12)); 128 of 134 legs pass in each dressing.
Impact: family walkers pass 0.9-1.5 studs from Mabel's display pumpkin (it grows at runtime); the D20 camera frames the pumpkin on Fern's two legs (as in 4.1.2).
Fix: architect: re-rule C7/C8 (about 1 stud east or south, or Mabel 2 studs north). I did not move a proved leg or a mark.

#5 [MEDIUM]: A05 is ahead of Content (the old trip chains still stand)
Location: the scripts' Content.FolkRoutes (not mine) against the Hub marks A05 moved
Expected: the trips' chains use the moved lawn crossing (the scripter's R2 and R7 rows)
Actual: the live Content.FolkRoutes still holds the old chains until those rows land (R1>X_V2a would be about 43 studs)
Impact: the trip walkers take legs the proof did not clear; they must land together with the world before publish
Fix: luau-scripter: land the R2/R7 rows (step 1 is on it), then re-run d5-71 (expect the same 6 + 6)

#6 [LOW]: the signpost advertises two games this release does not ship
Location: Workspace.Map.Hub.Signpost.Board_Pull ("Tractor Pull") and Board_Kite ("Kite Hill")
Expected: the signpost points at the MUST set
Actual: A16 (a stage A piece, applied as written) carries boards for all seven destinations; S1 has no lanes (the PullTrack leads to an empty field) and Kite Hill has the lookout but no game
Impact: a player follows "Tractor Pull" to a bare track
Fix: GM or architect: keep, or have the world-builder park the two boards (a two-row piece, Hub 200 -> 198)

#7 [LOW]: LayoutProof stands in Drop5Stage, so d5-90's status line reads NOT RUN until it is lifted
Location: ServerStorage.Drop5Stage.LayoutProof (21 attributes)
Expected: the playtester reads ServerStorage.LayoutProof
Actual: moved into Drop5Stage by the brief's rule (no proof folder outside it); the values are under PROOFS below
Impact: Test 4 of the playtester sees no proof folder unless it is moved to ServerStorage first (and back)
Fix: GM: tell the playtester, or lift it for its run; the d5-75/76/77 chunks re-write it in a minute

WAITING ON AIDEN:
- { "gate": "studio_ui", "ask": "Publish (Alt+P) is Aiden's: the Drop 5 core-games world (868 parts, A04 A05 A16 B01 B02 B03 B05 B06) exists only in the open Studio session until he publishes; the games stay off (Balance.Fair.LiveEnabled false) until the release's last write", "since": "2026-10-23" }

PIECES APPLIED (through the switch, in this order; each atomic, probed before and after):
- A04 W4 growers, A05 trips' lawn crossing, A16 Signpost (0 + 0 + 3 parts)
- B01 Mill Pond (8), B02 Guess stand (6), B03 duck pond and the 16 spots (4), B05 Kite Hill lookout (3), B06 seats and reactions (0 parts: 21 SitSpots, 4 cow reactions)
- redone after proofs (undo, destroy the staged copy, reload the repo file, apply): B03 once for the DuckSpots (01, 02 and 05 moved along their props), B01 once for the RegattaSign (z 66 -> 64; my first re-apply re-installed the staged unit with the old sign, the second, with the staged copy destroyed first, built the new one). B03 was also undone and re-applied once as a measurement (R10 without it), and the NestPath terrain was cleared and rebuilt once through D5Terrain; each time the same state came back (NestPath hashes 1297428925 -> 2392210609, Map 868).

HELD AND SKIPPED (core games first):
- B04 Pull lanes (S1, Near +14, the access track's lane work): held whole. B07 Kite Hill game (S2: KiteStand with its start prompt, 6 FlyerSpots, GameCamera, KiteRack, KiteSign; Middle +3): held. B06's trailer RideSpot (S3): off (RIDE_SPOT false in d5-23). Both held pieces are registered in the switch as HELD (d5-90 HOLD = B04, B07) and are NOT built: ServerStorage.Drop5Stage.New holds 0 instances, so there is no staged copy to leave. The follow-up release builds them with ONLY = { "B04", "B07" } (or an empty HOLD) and RIDE_SPOT true if S3 ships.
- B05, the lookout the Scope cut keeps, stands (steps, stubble gate A08, track A20 and the bench); the kite game does not.

PROOFS (all run on the final world unless noted):
1. Part census (d5-74, STAGE "AB", CORE_ONLY): PART CENSUS: PASS. Map 868 / 900; Hub 200/205, Patches 273/274, FairPaths 34/35, Ground 1/1, MorePatches 25/30, MarketLane 17/20, GlasshouseGarden 17/25, FestivalField 61/75, Near 135/230, Middle 45/70, Far 17/30, Boundary 42/45, PlannerGuards 1/6; every folder equals the install's expected count; tagged instances under Boundary 0, under ServerStorage 0.
2. Tags against the Tags table: DuckHome 1/1, DuckSpot 16/16, GameSign 3/3, GameStart 2/2, PropReaction 5/5, RideSpot 0/0, SitSpot 21/21; attributes present on every tagged object.
3. Interaction points (d5-73, CORE_ONLY, run after the last write): DuckSpot 16 (nearest leg N2>N3 3.1, nearest stand-still mark N2 5.1), GameStart 2 (nearest mark R1 30.8), LaneExit 6, PropReaction 5 (nearest mark 97.9), SitSpot 21 (nearest mark N3 15.8, rule 14), FlyerSpot 0, RideSpot 0: 0 failing on the leg/mark rule. StandCart footprint x 114..122, z -87..-81, 16.07 from the nearest leg (needs 4): PASS. GuessSign sightline 0 of 121 samples hidden: PASS. DuckSpots against the required Trail routes (preopen dressing): 1 under 4 studs (Spot04, ISSUES #3). Reach on foot from the green X_N6C7: 18 targets planned, 0 not reachable (the 16 spots, regatta, guess). d5-73 gained a fallback ray (y 60) for the windmill summit, where D41.floorAt cannot see the floor; INTERACTION POINTS: 1 FAIL (Spot04 only).
4. Reach and edge (d5-75, "all", run after the last world write): FaceGaps 0 (13,460 rays, 144 start inside a corner part, counted closed), CapGaps 0 (12,150 rays), WaysOut 0 (209,371 cells inside, 0 outside), KeepClearHits 0 and TerrainOff 0 (257 parts, 6,358 lattice points), Slits 0 (166 parts, 23 candidate pairs).
5. Track walk (d5-77): TrackCrossings 0; KiteTrack 236 studs, clear width min 8.00, paint 61 of 61; PullTrack 74, min 15.00; FarmLane 94, min 11.75; farm yard tracks and the road 0 unexpected crossings (the lane gate and the farmhouse wall are the known ones).
6. Routes (d5-76, the open dressing, then restored to preopen and hats set): RoutesOk 19, RouteSqueezes 0, RouteCrossings 4 (ISSUES #1), RouteWalkThrough 0, SlowestRouteRatio 1.065 (ISSUES #2), KiteTrail Success, KiteJumps 0, KiteTopTested false, FramesClear "-", RoutesDressing open. Times (s / ratio): R01 2.5/0.82, R02 2.3/0.78, R03 2.9/0.73, R04 4.0/0.90, R05 7.1/0.95, R06 9.2/0.84, R07 14.0/0.998, R08 8.3/0.92 (it read 10.2/1.13 before DECISION 1), R09 11.0/0.92, R10 14.9/1.065, R11 11.8/0.94, R12 14.0/0.91, R13 13.8/0.96, R14 15.4/0.993, R15 10.0/0.83, R16 7.2/0.97, R17 to the foot 21.7/0.81, R18 23.0/0.96, R19 6.8/0.97; sides S1 14.5 of 15, S2 12.8 of 15, S3 not asked by d5-76 while KiteStand is absent. Frames: Regatta 0 of 7 rays blocked, Guess 0 of 28, Ducklings 0 of 5, Pull 0 of 6 and Kite 0 of 7 (against the bare world, the subjects are not built).
7. Walkers' legs (d5-71, open and halloween, then preopen): 134 legs each, 12 failures in 268 runs (ISSUES #4); worst ratio 1.000, longest 30.0. The rigs' torsos and the six CostumeHat Handles were put back (MODE hats: 6 already false at the end).
8. Kite lookout (my own planner chain, since d5-76 asks the hill's foot only): the trail agent (radius 2) from the stubble gate front through the KiteTrack points to the steps' top landing (335, 24.1, 151) 317 studs, the KiteBench (334, 26.1, 133) 329, the windmill door and Spot16 (353, 24.1, 153) 335: Success, 0 jump waypoints each; the main-route agent (3.5) to the steps' top 325 studs (20.3 s from the gate front); the side agent (2.5) spawn to the windmill door 442 studs, 27.6 s against S3's 28.
9. Prompts: all 28 prompts this install made (StartPrompt x2, SitPrompt x21, ReactPrompt x5) are Enabled false (Style Custom, E, 12 studs). Under Workspace.Map the only enabled prompt is the live Hub.SeedStall.Counter.ShopPrompt, not this install's. So no prompt of this install shows enabled while the fair is closed. (RidePrompt: none, S3 held.)
10. Leftovers: workspace.D5Temp absent; no Dev* attribute on Workspace, Map, ServerStorage, ReplicatedStorage or Lighting; ServerStorage root holds Drop5Stage, SeasonParked, Templates only; the proof folder is inside Drop5Stage; Map attributes D41Install=final, Layout=Drop4; the dressing is preopen (Entrance.Gate home, GateOpen parked); scripts untouched; ReplicatedStorage.Assets, StarterGui and Lighting untouched.

GATE VALUES with B04 and B07 held (what can and cannot be reached):
- Reached 0 / pass: WaysOut, CapGaps, FaceGaps, KeepClearHits, Slits, TrackCrossings, RoutesOk 19, RouteSqueezes, RouteWalkThrough, KiteTrail Success, KiteJumps 0.
- Open now (ISSUES #1, #2): RouteCrossings 4, SlowestRouteRatio 1.065. Expected after a ruling (guard + two boards, R10 override): 0 and 0.998, so d5-90's line reads "LAYOUT GATE: PASS (...; frames -; kite top tested false: stage A scope, the games' routes and frames wait for stage B)".
- Cannot be reached while held: FramesClear 5 (written "-": the Pull and Kite subjects are not built; the three built frames are all clear) and KiteTopTested true (needs KiteHill/KiteStand, B07). The "final proof" form of the gate needs B04 and B07.

DECISIONS I MADE (state each, revert on request):
1. RegattaSign moved from (96.5, 2, 66) to (96.5, 2, 64) in B01 (the architect's spec said z 66). Why: at z 66 its west end (x 93.5) left the 7-stud route agent no way down the dock's approach, so R08's last 10.9 studs planned as 40.8 round the sign (R08 10.2 s against 9.0). Measured by moving the sign: x 96.5 gives 40.8, 97.5 gives 42.4, 98.5 gives 27.1, 99.5 gives 10.9; z 64 or 62 gives 10.9. Result R08 8.3 s, ratio 0.92, and the two LaneRopes walk-through lines went away. Revert: z 66 in d5-23 (buildMillPond), undo B01, destroy the staged MillPond, apply.
2. DuckSpots 01, 02 and 05 moved along their props (ISSUES #3). Spot04 left as designed, OPEN.
3. d5-73's reach probe got a second ray (y 60) because D41.floorAt cannot see the windmill summit (a proof limit, not a world defect).
4. The held pieces are registered, not built; the kite lookout (B05) and the game (B07) are split into two pieces in d5-23.
5. I did not apply the guard, the boards' CanCollide change or the R10 override (design and gate rulings).
6. d5-91 (the full round trip) was NOT run. It undoes every applied piece and re-applies them in one call and needs the inventory pages (D4Inv, d4-63) and the baseline compare, which the Game Master runs. The window is seconds, but Aiden may press Alt+P at any moment, the scripter and designer work in this Studio, and the whole undo moves A04's marks and the Hub signpost they read. What I did exercise: the same machinery per piece (B03 and B01 each undone and applied more than once, the NestPath terrain cleared and rebuilt once, each time back to the same hashes and 868 parts). Run d5-91 with STAGE "AB" in a quiet moment of the preflight.

REPO FILES CHANGED (not committed; the Game Master commits):
- T-Interactive/games/giant-pumpkin/world/d5-23-pieces-b.luau (B05/B07 split, RIDE_SPOT, the DuckSpots table, the RegattaSign at z 64)
- T-Interactive/games/giant-pumpkin/world/d5-90-install.luau (STAGE "AB", HOLD = B04 and B07 with its text, BASE Hub 196, TAG_COUNT for the core cut, the undo guard that refuses to undo a piece another still stands on)
- T-Interactive/games/giant-pumpkin/world/d5-74-part-census.luau (CORE_ONLY counts and tags)
- T-Interactive/games/giant-pumpkin/world/d5-73-interaction-points.luau (CORE_ONLY counts, the summit fallback ray)

STATUS BEFORE (d5-90 MODE "status", the first run, before any apply):
Drop 5 world install | stage AB | Map Layout Drop4 | retired false | Drop5Stage: New 0, Superseded 154, TerrainOld 5 instances
pieces registered: A 29, B 7
A01 W1 tree belts and the lane canopies applied   cost Countryside/Near -24
A02 W3 road copse                      applied   cost Countryside/Near -6
A03 W2 doubled voxel cells             applied   cost 0 parts
A04 W4 growers                         absent    cost 0 parts
A05 Trips' lawn crossing               absent    cost 0 parts
A06 Glasshouse Garden opens            applied   cost GlasshouseGarden -1
A07 Race board posts                   applied   cost 0 parts
A08 East stubble gate                  applied   cost Countryside/Near +1
A09 Plots 7 and 8                      applied   cost MorePatches +10
A10 Orchard (Market Lane opens)        applied   cost MarketLane +10
A11 Solid hay bales and pumpkin props  applied   cost 0 parts
A13 Furniture scarecrows get heads     applied   cost 0 parts
A14 Patch hedge strips: PatchHedge bushes 8.5 tall, 6 wide, with caps applied   cost Patches +4
A15 Spawn pumpkin mark                 applied   cost Hub +1
A16 Signpost                           absent    cost Hub +3
A17 Board text sizes                   applied   cost 0 parts
A18 Cart clearances                    applied   cost 0 parts
A19 Access gaps                        applied   cost 0 parts
A20 Terrain tracks                     applied   cost 0 parts
A21 Boundary: North                    applied   cost Boundary +3, Countryside/Near -2
A22 Boundary: PrizeEast, PloughNorth, PloughEast applied   cost Boundary +6, Countryside/Near -4
A23 Boundary: the windmill hill        applied   cost Boundary +8, Countryside/Middle +0
A24 Boundary: the Mill Pond garden's south applied   cost Boundary +6, GlasshouseGarden -1
A25 Boundary: the corn field's east and south applied   cost Boundary +4, Countryside/Near -4
A26 Boundary: the south stubble's west and the lane's south applied   cost Boundary +4, Countryside/Near -2
A27 Boundary: the lane's north and the lane gate applied   cost Boundary +5
A28 Boundary: the Orchard and the paddock applied   cost Boundary +6, Countryside/Near -1
A29 Field clutter                      applied   cost Countryside/Near -4
A30 Planner guards                     applied   cost PlannerGuards +1
B01 Mill Pond                          absent    cost GlasshouseGarden +8
B02 Guess stand                        absent    cost FestivalField +6
B03 Duck pond and the 16 spots         absent    cost Countryside/Near +4
B04 Pull lanes                         HELD      cost Countryside/Near +14 | held for the follow-up release (core games first, GM scope change 2026-10-24)
B05 Kite Hill lookout                  absent    cost Countryside/Middle +3
B06 Seats and reactions                absent    cost 0 parts
B07 Kite Hill game (S2)                WAITS B05 cost Countryside/Middle +3
BaseParts: Map 844/900 (expected 844 from the applied pieces); Hub 197/205; Patches 273/274; FairPaths 34/35; Ground 1/1; MorePatches 25/30; MarketLane 17/20; GlasshouseGarden 9/25; FestivalField 55/75; Countryside/Near 131/230; Countryside/Middle 42/70; Countryside/Far 17/30; Boundary 42/45; PlannerGuards 1/6
stage target (STAGE AB minus HELD B04, B07; 34 pieces): Map 868/900 (now 844)
BOUNDARY 20/20 hedge runs, caps 20/20, LaneGate standing
LAYOUT GATE: NOT RUN (ServerStorage.LayoutProof is written by world/d5-75-layout-reach.luau, world/d5-76-layout-routes.luau and world/d5-77-track-walk.luau)
tags (n / the Tags table once stage B is applied): DuckHome 0/1, DuckSpot 0/16, GameSign 0/3, GameStart 0/2, PropReaction 0/5, RideSpot 0/0, SitSpot 0/21; SeasonalDecor 123; tags under ServerStorage 0 (must be 0)
units marked D5 under Map: 110; parked or staged bookkeeping left on Map instances: 0 
models: 36 of 36 registered; MISSING ; doubled cells in the registry JSON (dropped at build): AppleTree 4, AutumnTree 9, Barn 28, CartPony 4, FairArch 21, Farmhouse 4, Poplar 4, Scarecrow 14, Tractor 10
Far ring walls (the +-600 backstop behind the boundary; A12 was dropped by the layout plan), terrain 4 studs or higher along them: North wall: [296..392] max 64 | [468..556] max 13 || South wall: [-600..-440] max 57 | [20..180] max 37 || West wall: [-500..-356] max 37 | [-308..-136] max 47 | [420..600] max 57 || East wall: [-484..-336] max 50 | [-56..48] max 29 | [60..332] max 53 | [352..396] max 23
terrain:
KiteTrack stage A region 92,-8,284,160: applied; record 135 cells, 78 runs, hashes 1927745647 -> 1812041931
PullTrack stage A region 64,-132,84,-40: applied; record 59 cells, 4 runs, hashes 1179642633 -> 3675252129
FarmLane  stage A region -80,-152,-56,-40: applied; record 73 cells, 3 runs, hashes 801631891 -> 580264071
FieldEdgeTidy stage A region 72,-216,188,-200: applied; record 232 cells, 232 runs, hashes 3229824375 -> 522643831
RoadGaps  stage A region -372,4,-188,52: applied; record 40 cells, 13 runs, hashes 3274486539 -> 967521883
MillPond  stage B region 88,60,176,144: absent
GuessSpur stage B region 84,-92,120,-72: absent
NestPath  stage B region -80,-148,4,-88: absent
terrain cells now 1513374

STATUS AFTER (d5-90 MODE "status", the last run, after the last write; LayoutProof lifted to ServerStorage for the call so the gate line reads it, then put back in Drop5Stage):
Drop 5 world install | stage AB | Map Layout Drop4 | retired false | Drop5Stage: New 0, Superseded 157, TerrainOld 8 instances
pieces registered: A 29, B 7
A01 W1 tree belts and the lane canopies applied   cost Countryside/Near -24
A02 W3 road copse                      applied   cost Countryside/Near -6
A03 W2 doubled voxel cells             applied   cost 0 parts
A04 W4 growers                         applied   cost 0 parts
A05 Trips' lawn crossing               applied   cost 0 parts
A06 Glasshouse Garden opens            applied   cost GlasshouseGarden -1
A07 Race board posts                   applied   cost 0 parts
A08 East stubble gate                  applied   cost Countryside/Near +1
A09 Plots 7 and 8                      applied   cost MorePatches +10
A10 Orchard (Market Lane opens)        applied   cost MarketLane +10
A11 Solid hay bales and pumpkin props  applied   cost 0 parts
A13 Furniture scarecrows get heads     applied   cost 0 parts
A14 Patch hedge strips: PatchHedge bushes 8.5 tall, 6 wide, with caps applied   cost Patches +4
A15 Spawn pumpkin mark                 applied   cost Hub +1
A16 Signpost                           applied   cost Hub +3
A17 Board text sizes                   applied   cost 0 parts
A18 Cart clearances                    applied   cost 0 parts
A19 Access gaps                        applied   cost 0 parts
A20 Terrain tracks                     applied   cost 0 parts
A21 Boundary: North                    applied   cost Boundary +3, Countryside/Near -2
A22 Boundary: PrizeEast, PloughNorth, PloughEast applied   cost Boundary +6, Countryside/Near -4
A23 Boundary: the windmill hill        applied   cost Boundary +8, Countryside/Middle +0
A24 Boundary: the Mill Pond garden's south applied   cost Boundary +6, GlasshouseGarden -1
A25 Boundary: the corn field's east and south applied   cost Boundary +4, Countryside/Near -4
A26 Boundary: the south stubble's west and the lane's south applied   cost Boundary +4, Countryside/Near -2
A27 Boundary: the lane's north and the lane gate applied   cost Boundary +5
A28 Boundary: the Orchard and the paddock applied   cost Boundary +6, Countryside/Near -1
A29 Field clutter                      applied   cost Countryside/Near -4
A30 Planner guards                     applied   cost PlannerGuards +1
B01 Mill Pond                          applied   cost GlasshouseGarden +8
B02 Guess stand                        applied   cost FestivalField +6
B03 Duck pond and the 16 spots         applied   cost Countryside/Near +4
B04 Pull lanes                         HELD      cost Countryside/Near +14 | held for the follow-up release (core games first, GM scope change 2026-10-24)
B05 Kite Hill lookout                  applied   cost Countryside/Middle +3
B06 Seats and reactions                applied   cost 0 parts
B07 Kite Hill game (S2)                HELD      cost Countryside/Middle +3 | held for the follow-up release (core games first, GM scope change 2026-10-24)
BaseParts: Map 868/900 (expected 868 from the applied pieces); Hub 200/205; Patches 273/274; FairPaths 34/35; Ground 1/1; MorePatches 25/30; MarketLane 17/20; GlasshouseGarden 17/25; FestivalField 61/75; Countryside/Near 135/230; Countryside/Middle 45/70; Countryside/Far 17/30; Boundary 42/45; PlannerGuards 1/6
stage target (STAGE AB minus HELD B04, B07; 34 pieces): Map 868/900 REACHED
BOUNDARY 20/20 hedge runs, caps 20/20, LaneGate standing
LAYOUT GATE: FAIL: RouteCrossings 4 (want 0); SlowestRouteRatio 1.06 (want <= 1.0)
tags (n / the Tags table once stage B is applied): DuckHome 1/1, DuckSpot 16/16, GameSign 3/3, GameStart 2/2, PropReaction 5/5, RideSpot 0/0, SitSpot 21/21; SeasonalDecor 123; tags under ServerStorage 0 (must be 0)
units marked D5 under Map: 141; parked or staged bookkeeping left on Map instances: 0 
models: 36 of 36 registered; MISSING ; doubled cells in the registry JSON (dropped at build): AppleTree 4, AutumnTree 9, Barn 28, CartPony 4, FairArch 21, Farmhouse 4, Poplar 4, Scarecrow 14, Tractor 10
Far ring walls (the +-600 backstop behind the boundary; A12 was dropped by the layout plan), terrain 4 studs or higher along them: North wall: [296..392] max 64 | [468..556] max 13 || South wall: [-600..-440] max 57 | [20..180] max 37 || West wall: [-500..-356] max 37 | [-308..-136] max 47 | [420..600] max 57 || East wall: [-484..-336] max 50 | [-56..48] max 29 | [60..332] max 53 | [352..396] max 23
terrain:
KiteTrack stage A region 92,-8,284,160: applied; record 135 cells, 78 runs, hashes 1927745647 -> 1812041931
PullTrack stage A region 64,-132,84,-40: applied; record 59 cells, 4 runs, hashes 1179642633 -> 3675252129
FarmLane  stage A region -80,-152,-56,-40: applied; record 73 cells, 3 runs, hashes 801631891 -> 580264071
FieldEdgeTidy stage A region 72,-216,188,-200: applied; record 232 cells, 232 runs, hashes 3229824375 -> 522643831
RoadGaps  stage A region -372,4,-188,52: applied; record 40 cells, 13 runs, hashes 3274486539 -> 967521883
MillPond  stage B region 88,60,176,144: applied; record 618 cells, 62 runs, hashes 4111283123 -> 345457095
GuessSpur stage B region 84,-92,120,-72: applied; record 20 cells, 10 runs, hashes 426407113 -> 1498414481
NestPath  stage B region -80,-148,4,-88: applied; record 57 cells, 32 runs, hashes 1297428925 -> 2392210609
terrain cells now 1513546
LayoutProof (21 attributes, now under ServerStorage.Drop5Stage): CapGaps=0, FaceGaps=0, FramesClear=-, KeepClearHits=0, KiteJumps=0, KiteTopTested=false, KiteTrail=Success, RanAt=2026-10-23 23:13:15, RanAtRoutes=2026-10-23 23:13:30, RanAtTracks=2026-10-23 22:49:43, ReachCells=209371, RouteCrossings=4, RouteSqueezes=0, RouteWalkThrough=0, RoutesDressing=open, RoutesOk=19, Slits=0, SlowestRouteRatio=1.065, TerrainOff=0, TrackCrossings=0, WaysOut=0

READY FOR REVIEW
