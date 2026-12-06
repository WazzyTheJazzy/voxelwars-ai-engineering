=== EXPERIENCE REPORT ===
Run: giant-pumpkin v2 drop 5 "The fair's games", step 0: the prop picks and the copy review (report 190)
Studio: none (repo-only look: no Studio call, no Meshy call, no commit)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/190-experience-designer-d5-props-copy.md
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop5.md (GM decisions 9-19; 12, 14, 18 and 19 read closely)
Mode: look

SUMMARY: All four props ship from Meshy: v2 for the Duckling, PumpkinBoat and PedalTractor, and v1 for the MotherDuck. Each has its clean-up written into its recipe; I rebuilt all four with build.mjs, and d5-17 reads 0 / 0 / 0 on all seven meshy-d5 models. No third Meshy try is worth the time. W2: I confirm 9 of the 10 losers; on the AutumnTree the Canopy should lose instead. Guess cart: the fallback, four carts in a 2 x 2 bed (8 x 6). Copy: I change 4 of the 9 folk lines and 4 of the 11 programme texts; the rest keep.

THE PICKS (I judged each prop in my own z-buffer renders of its real camera, distance and use; see EVIDENCE)
| Prop | Source | Clean-up rules (now in its recipe, proved by the rebuild) | File to promote |
|---|---|---|---|
| Duckling | meshy v2 | Why: it has the face (bill, eye pair, wing nubs) that board #9 moved it to 0.25 for. The concept is 0.5 with no eyes. Rules: (1) mirror symmetry: 4 voxels copied to their empty mirror cells (base, chin, crown). (2) Round rump behind the wings: z5 five wide and z6 three wide over y1-3, plus the belly row under z4 (12 voxels). In a parade the camera sees it from behind and above at 6-11 studs, and Meshy's back read as loose cubes. (3) The tail spine along the top of the back (y4, z5-6) is cut to the tuft at z7 (2 voxels). Result: 144 voxels, 23 boxes (was 29), one union "Duckling", 1.75 x 2 x 2, 0.25 grid | models/giant-pumpkin/meshy-d5/Duckling-v2.json → models/giant-pumpkin/Duckling.json; rename the model DucklingV2 → Duckling. The portrait "Duckling" renders from it |
| MotherDuck | meshy v1 | Why: Meshy's plump body, wings, chest and raised tail are good. What it got wrong at 0.25 can be fixed by rule, so no new try is needed. Rules: (1) symmetry (3 voxels). (2) The feet came as one plank under the chest; only two webbed feet stay, x1-2 and x4-5 at z4-6 (6 removed). (3) Neck 3 x 2 (x2-4, z3-4, y7-8); it was one voxel and the head floated like a cap (5 added). (4) Head is a 3 x 3 x 3 block behind the bill; the eyes and bill stay where Meshy put them (9 added). (5) The gaps between the folded wings are filled (4). (6) Cream from bill to tail: no green head. My art call: a white mother reads as the yellow ducklings' mother, and the green-headed mallards stay the pond's three ducks. To revert, add back the one "head G" rule. Feet and legs are F, the tail i. Result: 239 voxels, 52 boxes, ONE part "MotherDuck", 1.75 x 3 x 3, 0.25, pivot at the base centre (187's contract item 12 holds) | meshy-d5/MotherDuck.json → models/giant-pumpkin/MotherDuck.json |
| PumpkinBoat | meshy v2 | Why: real rib relief (the grooves sit 0.5 voxel in, so even a one-colour rind reads ribbed), a proper rind outside and a rounded shoulder. The concept shows dark flesh through its thin walls. The rind stays on the concept's recolourable keys B and b; the variants come along. Rules: (1) Rim: any inlet in the ring narrower than 1.5 studs is filled (a morphological opening; 3 cells at the stern notch). (2) The cut: every top-layer rind voxel inside the skin line, plus the old cut edge 9, becomes j #f6c851 (d5Kit's sunlit gold; 108 voxels). The result is a thin rind line round a wide pale-flesh ring. The brown 9 read as a wooden lid, and gold reads as cut pumpkin in all 8 looks (I rendered Golden, Lumina, Jarrahdale and Moonlit). (3) Seat: a plank of W across the hollow at y3 (top 2.0 studs above the base), z9-10, wall to wall (28 voxels), as part Seat. (4) Stem: Meshy's 7-voxel lump low on the back-right corner is replaced by a stem standing on the stern rim, in the middle (2 x 2 at x8-9 z15-16, y7, with a curl to z17; 6 voxels). Result: Hull (B b %), Inside (0 j), Seat (W); 9 x 4.5 x 9; 1,099 voxels, 332 boxes | meshy-d5/PumpkinBoat-v2.json → models/giant-pumpkin/PumpkinBoat.json; rename the model PumpkinBoatV2 → PumpkinBoat |
| PedalTractor | meshy v2 | Why: from the pull camera it reads as a little red tractor (fair red, exhaust stack, steering wheel, fenders). The concept reads as dark wheels with a red nose at the game's 40-85 px size. Rules: (1) Rear quarter: from z5 back, the left side (−X) takes the right side's cells, mirrored (13 cells). The −X side is the one the pull camera at (40, 12, −112) sees, and Meshy had made its rear tyre 3 voxels under a fender skirt with a notch at its foot. Now the visible rear tyre is 2 studs tall against the front's 1.5, and the seat is centred. The front keeps its own cells, so the exhaust stays off-centre, as a real one does. (2) Bucket seat: the seat block's front top row (y5, z6) is cut (3 voxels), giving a cushion with its top 2.5 studs up and a back. Result: Body (R), Wheels (x, Y hubs), Trim (X, D, Y); 0 doubled cells; 208 voxels, 54 boxes; 3.5 x 4 x 4.5 | meshy-d5/PedalTractor-v2.json → models/giant-pumpkin/PedalTractor.json; rename the model PedalTractorV2 → PedalTractor. B04's mergeParts(Body, Trim) and dropDoubled(Body) run clean (the drop is a no-op) |

The seat plank question: a plank added by rule fixes the boat, and no deeper hull is needed.
- v2's floor top is 0.5 studs above its base. A plank top at 2.0 sits 1.5 under the rim (3.5), the same depth as the concept's seat, with 1.5 studs of leg room over the floor.
- Seated, the paddler shows from the shoulders up, as on the concept. In my regatta-camera renders the paddler sits in the pumpkin, not on it.
- What does matter is the draft (punch #1). Sunk 1.5 as the concept's note says, the pond shows inside the hollow. Sunk 0.25 ± 0.15 it stays dry and still shows 3.1 studs of hull, as much as the concept showed at its 1.5 draft.

Third try: none, so no prompt.
- Duckling, MotherDuck and boat: the rules above do the job for 0 credits.
- Tractor: hold the converter's "rear wheels twice the diameter of the front wheels" only as a fallback, and only if Test 5's pull frames read it as a car.

WORLD CALLS (decision 18; report 187 questions 2 and 3)
W2's losers (from my count of each JSON's doubled cells, the colours on both sides and which faces show):
| Model | Doubled (showing) | 187's loser | My call |
|---|---|---|---|
| Barn | Walls/Trim 28 (28) | Walls | confirm: the cream corner boards run unbroken up all four corners |
| Farmhouse | Roof/Chimney 4 (4) | Roof | confirm: the stone chimney rises through the roof |
| FairArch | Posts/Beam 16 (16), Posts/Pumpkins 5 (5) | Posts | confirm: the beam reads as one lintel, and the pumpkin piles sit in front of the post feet. SignBoard untouched |
| Tractor | Body/Trim 10 (10) | Body | confirm: the dark grille and both yellow lamps show on the nose |
| Scarecrow | Post/Body 14 (3) | Post | confirm: straw hands at the crossbar ends and a straw tuft under the shirt; the other 11 are hidden |
| CartPony | PonyBody/PonyMane 4 (4) | PonyBody | confirm: the cream mane lies along the neck |
| AutumnTree | Trunk/Canopy 9 (5) | Trunk | CHANGE: the Canopy loses (anchor Trunk). Why: the 9 cells are the canopy ellipsoid's bottom tip (a 2 x 2 at y4) and its first layer over the trunk, while the trunk carries the two designed branch stubs (y4 x3, y5 x6). If the trunk loses, an orange tip hangs under the canopy with the y4 stub poking out of it; if the canopy loses, the brown trunk and both stubs run into a flat underside. Each AutumnTreeNew_01..10's Canopy is rebuilt with its VoxelVariant kept; its box loses the y4 tip, so its centre rises 0.5 (inside w2Build's 1.5 drift check). Low stakes: either choice ends the z-fight |
| Poplar | Trunk/Canopy 4 (4) | Trunk | confirm: the crown keeps its tapered tip on a 3-stud trunk |
| AppleTree | Trunk/Canopy 4 (0) | Trunk | confirm: hidden, no visible change |
| PedalTractor | 0 on Meshy v2 | Body | confirm as a harmless guard: v2 doubles no cell (d5-17 and the packer agree) |

The Guess cart: four TrolleyCart units in a 2 x 2 (the fallback), a bed 8 x 6.
- Placement: carts at (103, 0, −83.5), (107, 0, −83.5), (103, 0, −80.5) and (107, 0, −80.5), long axis along x. The bed covers x 101..109, z −85..−79, with the hay top at y 1.5, so PumpkinMark does not move.
- Why: the scaled Pumpkin template's bottom layer alone is 4.9 studs wide at D 11.4 (4.0 at 9.3), already wider than the draft's 3-stud bed.
  - On 8 x 3 the belly overhangs 4.2 studs each side along z, and from the west, the south and the GameCamera's corner it looks balanced on a plank.
  - I also tried two carts side by side (4 x 6, also 2 parts). It fails the same way along x, by 3.7 per side seen from the north.
  - On 8 x 6 the pumpkin sits on a show cart from every side, at both sizes.
- Cost: +2 parts (FestivalField 61 of 75; Map 869 after stage B, 872 at most, of 880).
- Clearances: the stake stays 2.5 west of the bed, the GuessAnchor 3.5, the Bales 6.3 and the WeekRaceBoard 11. 187's nearest leg (9.5 from the 8 x 3 footprint) stays at 8 or more.
- B02's StandCart becomes four unions.

COPY: B5, THE NINE FOLK LINES (all 50 or fewer, no name, no placeholder, Minimal; the voice is the 48 live lines: short, warm, first-person speech, no colons)
1. RosieGames: keep. "Paddle when the ring turns green. Steady wins!" (46). Accurate to the 0.70-s green window, in Rosie's tip voice.
2. MabelGames: keep. "Race me on the Mill Pond. I'm hard to beat!" (43). Honest: Mabel races the first empty lane at 39 s.
3. TheoGames: change.
   - Old: "Guess the Weight at the field gate. I'm close!" (46)
   - New: "Guess the Weight at the field gate. I was close!" (48)
   - Why: "I'm close" reads as "I'm nearby" as easily as "my guess was close".
4. TheoPull: change.
   - Old: "Tractor Pull: keep the needle in the green!" (43)
   - New: "Tractor Pull? Keep the needle in the green!" (43)
   - Why: the colon makes it a caption; no live line uses one.
5. FernGames: change.
   - Old: "The ducklings wander off every day. Help them!" (46)
   - New: "Oh, the ducklings are lost again. Help them home!" (49)
   - Why: "Help them" did not say how. "Home" is the goal, "again" carries "every day", and "Oh," is Fern's gentle voice. "Lost" is the game's own name.
6. BertGames: keep. "Kite Hill's a long walk. Worth it for the view." (47). Honest (the longest walk) and pure Bert.
7. FamilyCard: keep. "Every fair game punches your Fair Card!" (39). Clear to a child.
8. KidDucks: change.
   - Old: "I found a duckling! It followed me home!" (40)
   - New: "I found a duckling! It waddled after me!" (40)
   - Why: "followed me home" points the wrong way. Home is the mother's nest, and it sounds like a pet you keep.
9. BoardGuess: keep. "I guessed a pumpkin's weight at the field gate." (47). Matter-of-fact, which suits the board regular.

COPY: B6, THE LOADING PROGRAMME (the 11 rows keep their rules, priorities, icons and pictures; no price, Robux, pass, hurry or seconds anywhere)
- Accepted: the page shows the Regatta frame twice in its cycle during the release fortnight (fairgames, then featured_regatta), but the second comes at 6-9 s.
- Verified honest: "Counts double" is a fixed second punch, and A9 makes the Regatta featured from the release, so Thu 5 Nov's featured_regatta row is true.
1. LoadGamesName: keep. "New: the fair's games" (21/24)
2. LoadGamesWhen: change.
   - Old: "A new Fair Card every day" (25)
   - New: "A fresh Fair Card every day" (27/30)
   - Why: "New:" then "A new" on the next line.
3. LoadGamesLead: change.
   - Old: "Race a pumpkin boat on the Mill Pond!" (37)
   - New: "Race a pumpkin boat, guess a weight, find ducklings!" (52/60)
   - Why: this row shares the page with featured_regatta for its whole span, and both leads sold only the regatta. The row's picture is already the Regatta frame. The lead now names the three MUST games, which is true whether S1 and S2 ship or not.
4. LoadGameName: keep. "{game}"
5. LoadFeaturedWhen: keep. "Counts double this week" (23)
6. LoadDayGameWhen: keep. "Punches your Fair Card" (22)
7. LoadRegattaLead: keep. "Paddle on the beat and race the fair's growers." (47)
8. LoadGuessLead: change.
   - Old: "One guess a day at the mystery pumpkin." (39)
   - New: "Guess how heavy today's mystery pumpkin is." (43/60)
   - Why: every live lead opens with something to do; this one opened with the limit.
9. LoadDucksLead: keep. "Ducklings hide every day. Lead them home." (41)
10. LoadPullLead: keep. "Pull a sled of your pumpkins down the lane." (43)
11. LoadKiteLead: change.
    - Old: "Fly a kite on the windmill's gusts." (35; the rebase said 36)
    - New: "Fly a kite by the windmill. Ride the gusts!" (43/60)
    - Why: the windmill does not make the gusts. The new line names the landmark and the one thing to do, and the panel's "Gust coming!" teaches the word.

FILES CHANGED (16; nothing at models/giant-pumpkin/ root, no maps/*.json, no concept generator, none of the world-builder's 11 models):
Recipes:
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\shared-assets\voxel\src\giant-pumpkin\meshy-d5\Duckling-v2.post.mjs
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\shared-assets\voxel\src\giant-pumpkin\meshy-d5\MotherDuck.post.mjs
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\shared-assets\voxel\src\giant-pumpkin\meshy-d5\PumpkinBoat-v2.post.mjs
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\shared-assets\voxel\src\giant-pumpkin\meshy-d5\PedalTractor-v2.post.mjs
Models (written by build.mjs):
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\shared-assets\voxel\models\giant-pumpkin\meshy-d5\Duckling-v2.json
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\shared-assets\voxel\models\giant-pumpkin\meshy-d5\MotherDuck.json
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\shared-assets\voxel\models\giant-pumpkin\meshy-d5\PumpkinBoat-v2.json
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\shared-assets\voxel\models\giant-pumpkin\meshy-d5\PedalTractor-v2.json
Renders and sheets (written by build.mjs):
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\shared-assets\voxel\renders\giant-pumpkin\meshy-d5\Duckling-v2.png
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\shared-assets\voxel\renders\giant-pumpkin\meshy-d5\MotherDuck.png
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\shared-assets\voxel\renders\giant-pumpkin\meshy-d5\PumpkinBoat-v2.png
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\shared-assets\voxel\renders\giant-pumpkin\meshy-d5\PedalTractor-v2.png
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\shared-assets\voxel\renders\giant-pumpkin\meshy-d5\Duckling-v1-v2-concept.png
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\shared-assets\voxel\renders\giant-pumpkin\meshy-d5\MotherDuck-vs-concept.png
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\shared-assets\voxel\renders\giant-pumpkin\meshy-d5\PumpkinBoat-v1-v2-concept.png
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\shared-assets\voxel\renders\giant-pumpkin\meshy-d5\PedalTractor-v1-v2-concept.png
How I proved it:
- A baseline rebuild before any edit reproduced all four byte-identical.
- After the edits, build.mjs --only Duckling-v2,MotherDuck,PumpkinBoat-v2,PedalTractor-v2 --work <my scratch> printed "all steps passed".
- d5-17 on meshy-d5: no "*", no OVERLAP and no FLOATERS line on any of the seven.
Rollback: git checkout HEAD on those 16 paths, or copy back from my pre-edit copy in C:\Users\aiden\AppData\Local\Temp\claude\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\0b16eaeb-709a-42a2-a23b-600d78c66e29\scratchpad\d190\backup\.
At promotion the GM may also note the picks in meshy-d5/README.md (I may not edit it).

EVIDENCE (not in git): C:\Users\aiden\AppData\Local\Temp\claude\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\0b16eaeb-709a-42a2-a23b-600d78c66e29\scratchpad\d190\out\
- Pull, from the pull camera: pullzoom-sheet2.png (v2 / v2 cleaned / concept)
- Regatta: regatta-sheet.png and zoomboat.png (drafts 0.4 and 1.5; the pond shows inside at 1.5)
- Boat colours: boat-cuts.png (cut colours) and boat-looks.png (four crop looks)
- Ducks: cu-duckling.png, parade-sheet.png, cu-motherduck.png and nest.png
- World calls: cu-trees.png (W2 losers) and guesscart.png (three beds at D 11.4 and 9.3)

SPEC: none

PUNCH LIST:
#1 [MEDIUM]: The concept's 1.5-stud draft floods the boat
Location: the Regatta client's boat pose (the player's boat and RacerBoat_<racer>); concepts-d5/PumpkinBoat.json notes ("the bottom 1.5 studs sit under the water line")
Expected: a dry hollow under the paddler. Actual: v2's floor top is 0.5 above its base, so any draft over 0.4 shows Terrain water inside the hull (it shows in zoomboat.png at 1.5). The concept floods at 1.5 too (its floor top is 1.0).
Impact: the headline game's first look is a sinking boat with the paddler's feet in the pond.
Fix: luau-scripter: base pivot at y −0.25 in the pond (surface y 0), bob ±0.15 on float, never deeper than −0.4. The rider's hips go on the plank top, model-local (0, 2.0, 0.5), facing the bow (−Z). The promoted JSON's notes say this.
#2 [LOW]: HostFeatured says "the {game}"
Location: blueprint Content Lines, HostFeatured "This week the {game} counts double on your Fair Card!"
Expected: right for all five names. Actual: it gives "the Kite Hill" and "the Guess the Weight".
Impact: a grammar slip in the host's weekly line.
Fix: luau-scripter (Drop 5 Content hunk): "{game} counts double on your Fair Card this week!" (49; 52-59 filled; host lines have no 50 cap).
#3 [LOW]: The mother duck faces the pond and does not collide
Location: world/d5-23-pieces-b.luau:121, solo("MotherDuck", ..., CFrame.new(-1, 0.2, -148), { cc = false, ... })
Expected: B5's decor rule ("every game piece collides"), and her face seen from the approach. Actual: yaw 0 puts her bill to −Z (north), so the player arriving from the south sees her tail; players walk through her.
Impact: a ghost duck seen from behind at the nest.
Fix: world-builder: CFrame.new(-1, 0.2, -148) * CFrame.Angles(0, math.rad(90), 0) (bill toward the HomeMark, profile to the approach) and CanCollide true (Box).
#4 [LOW]: The Guess sign stands in the Guess camera's foreground
Location: FestivalField.GuessStand: GuessSign (97, 0, −76) against GameCamera (90, 9, −70)
Expected: a clear view of the cart and the stake. Actual: the sign fills the lower left and hides the stake's foot; the "?" card above it still shows (guesscart.png).
Impact: a cluttered Guess frame.
Fix: world-builder: check in Test 5's Guess frame; if the card is cut, move the sign 2 studs west (x 95).
#5 [LOW]: Apply the copy changes
Location: the Drop 5 Content hunk (rebase B5 and B6)
Expected: the words in COPY. Actual: the rebase's drafts.
Impact: the voice and clarity items above.
Fix: luau-scripter: write the 4 folk-line and 4 programme replacements exactly as listed (keys unchanged).

PRINCIPLES CHECK:
- 1 World first: PASS — the games live in world props. Your own heaviest pumpkin is your boat, the mother waits at the nest and the tractors stand in their lanes. Nothing here adds a panel.
- 2 Show, don't tell: PASS — the boat wears your crop on B/b with real rib relief and a gold cut that reads "hollowed pumpkin" in every look. The ducklings have faces, and the tractor's visible rear tyre is now bigger than the front.
- 3 Every action answers back: PASS — every feedback hook the blueprint names survives (the stroke surge and the bob, the duckling's hop). The draft rule lets the boat bob without the pond showing inside.
- 4 One clear goal: PASS — the new lines point at goals in players' words ("Help them home!", "punches your Fair Card"). "Followed me home" no longer points away from the nest.
- 5 The fair is alive: PASS — nine lines let the fair's people talk about the games. A white mother at the nest reads as the ducklings' own.
- 6 Players' words: PASS — no seconds, slots or system words in the 20 texts. A caption colon becomes speech. HostFeatured's grammar is punch #2.
- 7 Phone first: PASS — judged at phone scale:
  - one 0.25 voxel is about 9 px at the parade's 6-11 studs;
  - the tractor is 40-85 px from the pull camera;
  - the boats are 23-32 studs from the regatta camera;
  - every programme text fits its limit (27/30, 52/60, 43/60).
- 8 Calm, kind and honest: PASS — "Counts double" is a fixed punch, and Mabel really races at 39 s. No price, hurry or chance anywhere; nothing random for Robux.
- 9 Test hooks never shape the UI: PASS — the picks keep the install's part contracts (Body/Trim/Wheels, one MotherDuck part, Hull/Inside/Seat, one Duckling union). No copy key changes.

HANDOFF:
- none (look): nothing built in Studio. Build notes for the four props:
- PumpkinBoat Hull+Inside <- Regatta client pool "Hull": the rind is keys B and b (recolour per crop and look; RacerBoat_theo needs Cinderella's body #d8452b and ribs #c32f14 from Content.Crops, since LOOKS has no Cinderella). Inside (0, j), the stem (%) and the seat (W) never recolour. Base y −0.25, bob ±0.15 | motion float (bob), pop (the stroke surge) | sound PaddleSplash | fx WaterSplash
- PumpkinBoat Seat <- pool "Fittings" (RacerBoat_<racer> bakes its paddler on the plank): plank top 2.0 above the base | motion none | sound none | fx none
- Paddle <- its own asset from concepts-d5/PumpkinBoat.json part Paddle (shaft D, blade w). The client poses it so the blade dips below y 0 outside the 9-stud hull. The concept's paddle overlaps its hull, which stops mattering once it is its own asset | motion pop per stroke | sound PaddleSplash | fx WaterSplash
- PedalTractor <- TractorPull client copy (3 unions) and Tractor1..3 static (Body+Trim merged, Wheels): the rider's hips at model-local (0, 2.5, 1.0), facing the nose (−Z) | motion none | sound PedalCreak (held) | fx CartDust
- MotherDuck <- B03 solo, static: yaw 90, CanCollide true (punch #3) | motion float (the mother bobs) | sound CountryQuack (home) | fx PondRipple
- Duckling <- Ducklings pool (30 following, 6 keepsakes) | motion pop (DuckHop on joining) | sound DucklingPeep | fx DuckHop

ISSUES:
- None (every finding is in the punch list)

WAITING ON AIDEN:
- None

READY FOR REVIEW
