=== EXPERIENCE REPORT ===
Run: giant-pumpkin v2 drop 5 "The fair's games", step 0: the hand-made models' look, the 18 portraits and the Guess sign (report 190b)
Studio: none (repo-only: no Studio call, no Meshy call, no upload, no commit)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/190b-experience-designer-d5-models-portraits.md
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop5.md (GM decisions 21 and 22)
Mode: look (Part 1 and Part 3), board-style rendering (Part 2)

SUMMARY:
- Part 1: 9 of the 11 hand-made models are good in their real cameras. Two are not:
  - The DistanceBoards stand 9.5 studs in front of the pull camera. They are the frame's biggest objects and hide lane 1's tractor at the start. Fix: re-author them as chalk on the ground.
  - The FullPullBunting hangs at head height, so the rider's head goes through the pennants at every full pull.
- Part 2: the 18 portraits are rendered from the real models in the shipped style, and each reads at its real UI size. One exception: the pennant's stars at 20 px, which the build leaves off.
- Part 3: the Guess sign moves to (97, 0, −74). It then hides 0 % of the "?" card and 0 % of the pumpkin at every size.

PART 1, THE 11 HAND-MADE MODELS (each judged in its real camera: the regatta GameCamera, the dock and the bank; the pull GameCamera at the start and at a full pull; Kite Hill from the track's foot, the steps' top and the flyer spots; the spawn pad from the follow camera; the Orchard from the road):
- Dock: keep. A clean boardwalk. Its seven rope posts frame the lanes along the bottom of the GameCamera frame without hiding a boat.
- LaneRopes: keep. The cream ropes with red and cream floats read as lanes from the camera and the bank. One polish item (#4).
- FinishBanner: keep. The red and cream chequer reads as a finish line about 86 studs down the frame. One rule for the boats (#5).
- ChalkLines: keep. Flat cream lines on the mud.
- DistanceBoards: change (#1).
- FullPullBunting: change (#2).
- StepFlight: keep. The three flights read as a stair up the tiers from the track's foot, and the cheeks give each step its edge.
- KiteStand: keep. From the flyer spots it reads as a small kite stall with a striped valance.
- KiteRack: keep the width, move it and make it collide (#3).
- SpawnPumpkinMark: keep. It reads as a pumpkin on the pad, stem toward the stage.
- Picnic: keep. The chequered blanket and the hamper read well. Under the north rows' canopies it is half hidden from the road, which suits duckling spot 7.

187b's three questions:
1. DistanceBoards: none of the three options as offered. The boards are the problem, not their figures (#1). Re-author them as chalk on the ground:
   - a cross-line every 10 ft across the three lanes;
   - the figures 10, 20, 30 and 40 chalked beside the near line, read upright from the camera. The bunting is the 50 mark.
   - No SurfaceGui and no unit on the ground: "ft" stays on the panel's FeetLabel ("128 ft"). "10 ft" would take 6 studs and run into the next mark.
2. KiteRack: keep it 11.5 wide, because the five looks need it. From the front it frames the stall well.
   - Its west post stands on the walk from the steps' top to the KiteBench, and it does not collide.
   - Fix (#3): move it east so that post sits at the stall's corner, and give it collision.
3. The sunk rows: keep them on the 0.5 grid.
   - The buried part is under the ground, costs nothing and is never seen.
   - 0.25 is the grid exception kept for faces, and these are flat decals.
   - One watch-point: ChalkLines shows only 0.1 stud over Terrain Mud. If Test 5's pull frame shows patchy lines, use origin y −0.3 (0.2 showing). The new chalk marks follow the same rule.

PUNCH LIST (Part 1; the world-builder applies them; I edited none of its files):

#1 [MEDIUM]: The DistanceBoards fill the pull camera's foreground
Location: Countryside.Near.PullLanes.DistanceBoards (36, 0, −121.5), against GameCamera (40, 12, −112)
Expected:
- distance marks that read as feet and hide nothing.
Actual:
- five 4-stud-tall brown blocks with dark bands, 9.5 studs from the camera;
- they are the frame's largest objects and hide lane 1's tractor and sled at the start (scratch look-pull.png);
- the bands do not read as numbers.
Impact: the start frame is cluttered, and the player's ruler is unreadable.
Fix: world-builder: re-author DistanceBoards as flat chalk, keeping the part name and the pivot.
- Grid: 0.5. Colour: 'I' #f7f1e3. Origin y −0.4, like ChalkLines.
- Cross-lines: 0.5 wide, centred on x 56, 46, 36, 26 and 16, running z −146..−122. Use the quarter-stud origin offset ChalkLines uses, so each cell centres on its line.
- Figures: 10, 20, 30 and 40 (none for 50, where the bunting post stands), centred on lines 56, 46, 36 and 26.
  - Each figure is two 3 x 5 digits one voxel apart: 3.5 studs wide, 2.5 deep, at z −121.5..−119.
  - The digit's top row is the one nearest the lanes, and its left column the smallest x, so the camera reads it upright.
  - Glyphs, top row first, # = chalk:
    - 1: .#. / ##. / .#. / .#. / ###
    - 2: ### / ..# / ### / #.. / ###
    - 3: ### / ..# / .## / ..# / ###
    - 4: #.# / #.# / ### / ..# / ..#
    - 0: ### / #.# / #.# / #.# / ###
- B04: inert like ChalkLines (CanCollide false, CanQuery false, no shadow), no Precise. Part count unchanged.
- Proved: in look-pull2.png the figures read and nothing is hidden. The BigButton may cover "10" at the bottom right; Test 5's pull frame checks that.

#2 [MEDIUM]: The rider's head goes through the full-pull bunting
Location: Countryside.Near.PullLanes.FullPullBunting (16, 0, −134)
Expected:
- the rider passes under the pennants at the full pull, the round's climax.
Actual:
- the pennants hang at y 5..6 and the cord at 6..6.5;
- on the promoted tractor the hips sit at 2.5, so a seated R15 head reaches about 6.1 and passes right through them (look-pull.png, magnified);
- the blueprint's "pennants y 5..6" was too low for the concept tractor too.
Impact: the confetti moment plays with a head through the bunting.
Fix: world-builder:
- posts 10 tall (SY 20, cap on row 19);
- cord on row 18 (y 9..9.5);
- pennants on rows 16..17 (y 8..9).
The pull camera still frames it (look-pull2.png). The field is outside the weigh-in cone, so the extra height is free.

#3 [LOW]: The KiteRack's west post is a ghost on the walk to the bench
Location: Countryside.Middle.KiteHill.KiteRack, pivot (338, 24, 144), spanning x 332.25..343.75
Expected:
- B5's decor rule: posts in a game place collide;
- a clear walk from the steps' top (330, 151) to the KiteBench (334, 136).
Actual:
- the rack is CanCollide false, and its west post (x 332.25..332.75) stands on that walk;
- if the rack collided where it is, the walk would squeeze into a 2.25-stud gap at the summit's edge.
Impact: players walk through a post, or get pinched at the edge.
Fix: world-builder:
- pivot (341.75, 24, 144), so the rack spans x 336..347.5, its west post at the stall's west corner. The five looks then run in a row from over the stall to its east.
- CanCollide true, PreciseConvexDecomposition.
- The corridor x 330..336 stays open for the bench.

#4 [LOW]: The lane ropes stop short of the dock's rope posts
Location: Workspace.Map.GlasshouseGarden.MillPond.LaneRopes
Expected:
- each rope ties to its post on the dock edge.
Actual:
- the ropes start at x 98.25, which leaves 2.25 studs of water after each post.
Impact: the ropes look unmoored from the dock.
Fix: world-builder:
- start each rope at x 96, so it meets its post. That is 72 long, with 18 floats every 4 studs.
- The boats keep 0.5 clearance either way.

#5 [LOW]: The finish banner barely clears a paddler
Location: MillPond.FinishBanner (banner y 5.5..7.5) and the Regatta client's finished boats
Expected:
- no paddler under the banner.
Actual:
- with the hull's base at −0.25, a seated R15 head reaches about 5.35, only 0.15 under the banner's bottom;
- taller avatars would touch it if a boat glided past the line.
Impact: a head clipping the banner at the finish, the ad's moment.
Fix: luau-scripter: a finished boat stops with its centre on the finish line (x 162, bow under the banner) and never glides beyond. No model change: the cone caps the banner at 8.

PART 2, THE 18 PORTRAITS (tools/portraits_drop5.py on portraits.py's renderer and effects; the real model wherever one exists; 512 px PNGs)
| Key | What it shows | Source model | Where it shows (px at 844x390) | File |
|---|---|---|---|---|
| FairCard | the daily punch card: cream card, fair-red band, four pumpkin holes, a ticket stub with a star | drawn in voxels (the board's card; no world model) | goal chip (36); the programme's fairgames row icon (36) and lead glyph; Ribbons tab | art/portraits/items/FairCard.png |
| Pennant | a bunting pennant pointing down, with a hem; greys only, front face pure white | drawn in voxels (the board's PennantString) | the result card's Pennant.Flag (72); the tiles' P1..P3 (20); the gate rail's Pennant_<gameId>.Flag; tinted by ImageColor3 | items/Pennant.png |
| PennantStar | a cream five-point star with a dark rim | drawn in voxels | Star1..3 on the result card (19) and the gate rail; never tinted; left off the 20 px slots | items/PennantStar.png |
| Game_guess | the plain mystery pumpkin with the stake card's bold red "?" in front | Pumpkin template (plain) + the GuessTag's card, redrawn bolder (the model's thin "?" did not read at 36 px) | holes (44); Tile_guess (48); bubble GameButton (36); game panel Portrait; GuessSign's SignGui.Picture; programme rows | items/Game_guess.png |
| Game_ducks | the cream mother leading two ducklings | MotherDuck + Duckling (promoted) | Tile_ducks (48); holes; bubble at the nest; the nest box's sign; programme rows | items/Game_ducks.png |
| Game_regatta | the pumpkin boat (Patch) on a ring of water, a paddler on the plank, the paddle | PumpkinBoat (promoted) + a seated fairgoer | Tile_regatta; holes; bubble at the dock; game panel; regatta sign; programme | items/Game_regatta.png |
| Game_pull | the red pedal tractor pulling its sled of pumpkins | PedalTractor (promoted) + PullSled (a rider hid the tractor at 36 px, so there is none) | Tile_pull; holes; bubble; game panel; pull sign; programme | items/Game_pull.png |
| Game_kite | the plain kite flying on its string from a small green hill, wind streaks beside it | Kite concept (Plain, twice the size, no tail) | Tile_kite; holes; bubble GameButton at the stand, beside the LookButton's Kite_<look>, which is why it differs; game panel; kite sign; programme | items/Game_kite.png |
| Duckling | one duckling, eye side out | Duckling (promoted) | the DuckFound notice (Ui_Notify row 36) and the duck tile's count, a proposal (the blueprint names no slot) | items/Duckling.png |
| Area_fair | the fair's arch straight on: posts, sign board, bunting, lanterns | FairArch (the SeedCart's awning failed at 22 px: its shafts and wheels read as a blob) | Tile_ducks.Areas.Area_fair (22) | items/Area_fair.png |
| Area_farm | the red barn | Barn | Area_farm (22) | items/Area_farm.png |
| Area_fields | the scarecrow, arms out | Scarecrow | Area_fields (22) | items/Area_fields.png |
| Area_hill | the windmill on Kite Hill's green dome | Windmill | Area_hill (22) | items/Area_hill.png |
| Kite_plain, Kite_frosted, Kite_golden, Kite_moonlit, Kite_jack | the kite in each look | Kite concept variants Plain, Frosted, Golden, Moonlit, Lantern | bubble LookButton.Portrait (36); the look picker | items/Kite_<look>.png |

Kite look effects:
- frosted: frost flecks and sparkles;
- golden: sparkles;
- moonlit: a lavender glow;
- jack: the Lantern quarters with an orange glow. Like the game's kite, it has no face.

The contact sheets:
- contact-items-drop5.png: the 18 at full size on the HUD cream.
- contact-items-drop5-small.png, at the real sizes:
  - row 1: 48 px (the areas at 36);
  - row 2: 36 px (the areas at 22);
  - the Pennant tinted in all five game colours at 72 px with stars, and at 20 px with 1, 2 and 3 stars.
- I looked at both at 2x and in an in-context mock (chip, card panel, tiles, holes, areas, bubble, result card; scratch cardmock-x2.png). In that pass I fixed:
  - Game_ducks, which spread too wide;
  - the rider that hid the tractor;
  - Game_kite's tiny kite;
  - the thin "?";
  - the star's heavy rim;
  - the fair area (from the SeedCart to the arch);
  - the windmill, too small on a wide hill.

How the tint applies:
- The Pennant ImageLabel's ImageColor3 = Color3.fromHex(FairGames[g].colorHex). ImageColor3 multiplies every pixel.
- The image has 0 non-grey pixels, and its front face is levelled to 255. So the face shows exactly the colorHex, the hem 85 %, and the side and voxel edges darker shades.
- Star1..3 are separate ImageLabels on top with ImageColor3 white. The stars keep their cream and dark rim, so they read on the yellow and gold pennants.

PART 3, THE GUESS SIGN:
- Pick: GuessSign at (97, 0, −74), still facing +Z (toward the gate). The world-builder changes the one line from z −76 to −74.
- Proof, from my own line-of-sight sampling from GameCamera (90, 9, −70):
  - (97, −76) as built hides 58.5 % of the stake card, which agrees with 187c's 70 of 121.
  - x 95 also hides 58.5 %.
  - x 100 clears the card but hides 5.9 % of an 11.4-stud pumpkin and 3.6 % of a 9.3-stud one: it stands between the camera and the subject.
  - z −74 hides 0 % of the card and 0 % of the pumpkin at D 11.4, 9.3, 7.4 and 5.3.
  - The render (guess-sign.png) shows the full "?" and the whole pumpkin. The board now sits in the lower right, over the near edge of the cart.
- From the gate's approach the sign still faces the walker, and the Trail target moves 2 studs toward the gate.
- Clearances: the board's north face is 1.1 studs from Border.Bales' corner (they share only x 100), and 2.1 studs from the largest pumpkin's footprint.
- The world-builder re-runs Test 4's route proofs for the moved target.

FILES WRITTEN (Part 2 only; Parts 1 and 3 changed nothing in the repo; uploaded.json, portraits.py and portraits_drop4.py untouched):
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\games\giant-pumpkin\tools\portraits_drop5.py (pyflakes clean). Run it from games/giant-pumpkin:
  python tools/portraits_drop5.py ../../shared-assets/voxel/models/giant-pumpkin art/portraits
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\games\giant-pumpkin\art\portraits\items\ (18 files):
  - FairCard, Pennant, PennantStar;
  - Game_guess, Game_ducks, Game_regatta, Game_pull, Game_kite;
  - Duckling;
  - Area_fair, Area_farm, Area_fields, Area_hill;
  - Kite_plain, Kite_frosted, Kite_golden, Kite_moonlit, Kite_jack.
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\games\giant-pumpkin\art\portraits\contact-items-drop5.png
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\games\giant-pumpkin\art\portraits\contact-items-drop5-small.png
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\games\giant-pumpkin\art\portraits\manifest-drop5.json

EVIDENCE (scratch, not in git), under C:\Users\aiden\AppData\Local\Temp\claude\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\0b16eaeb-709a-42a2-a23b-600d78c66e29\scratchpad\d190\:
- out190b\: look-pond.png, look-pull.png, look-pull2.png (the chalk marks and the raised bunting), look-kite.png, look-spawn.png, look-orchard.png, guess-sign.png, DistanceMarks-lines.json (the trial chalk model);
- portraits\cardmock-x2.png;
- scripts\: worldlook.py, try-distancemarks.mjs, signsight.py, guessframe.py, cardmock.py.

SPEC: none

PRINCIPLES CHECK:
- 1 World first: PASS — the pull's distances move into the world as chalk under the sled, and the portraits are the world's own models.
- 2 Show, don't tell: PASS — every game picture is its real prop. The "?" reads at 36 px, and the areas are landmarks the player has walked past.
- 3 Every action answers back: PASS — the raised bunting lets the full-pull confetti play cleanly. Rule #5 keeps the finish clean.
- 4 One clear goal: PASS — the FairCard reads as the card in the 36 px chip. The tiles' lit and dim pennants show what is left.
- 5 The fair is alive: PASS — the rack keeps all five looks on show, and nothing here removes life.
- 6 Players' words: PASS — the chalk marks are numbers only, and "ft" stays on the panel. No system word anywhere.
- 7 Phone first: PASS — judged at 48, 36, 22 and 20 px on the cream. Every key reads except the stars at 20 px, which the build leaves off. The pull frame loses its 4-stud foreground boards.
- 8 Calm, kind and honest: PASS — each Kite_<look> shows the kite you get (the Lantern quarters, no invented face), and nothing is random.
- 9 Test hooks never shape the UI: PASS — the 18 keys are exactly Config.Portraits' names. The world fixes keep the install's part names and counts.

HANDOFF:
- none (look and portraits). No GUI was built.
- The build notes I designed against, for my build mode and the scripter:
- Pennant.Flag <- FairGames[g].colorHex : Image Pennant, ImageColor3 = the colour. Unearned = the same image at ImageTransparency 0.7 | motion pop on a new pennant | sound PennantFlap | fx none
- Pennant.Star1..3 <- tier : PennantStar images, untinted, each 27 % of the flag's width, centred 30 % down; x at 24 / 50 / 76 % (3 stars), 36 / 64 % (2), 50 % (1). Shown at the result card (72 px) and the gate rail. Not on the tiles' 20 px slots, where the slot's place (P1..P3) is the tier | motion pop | sound PennantFlap | fx none
- Tile_<id>.Picture, Holes.HoleN.Picture, GameButton.Portrait, Panel.Portrait, SignGui.Picture <- Items.Game_<id> : at 48 / 44 / 36 / 40 px | motion pop on a punch | sound PunchClack | fx none
- Tile_ducks.Areas.Area_<id> <- DuckAreas : 22 px; lit = an area still hiding a duckling, dim = ImageTransparency 0.65 | motion none | sound none | fx none
- LookButton.Portrait <- the picked KiteLooks row : Items.Kite_<look> at 36 px | motion pop on a change | sound UiTap | fx none

ISSUES:
- None beyond the punch list.

WAITING ON AIDEN:
- None

READY FOR REVIEW
