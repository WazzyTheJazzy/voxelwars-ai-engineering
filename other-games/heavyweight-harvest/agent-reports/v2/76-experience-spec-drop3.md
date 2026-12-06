# Giant Pumpkin Weigh-Off v2, Drop 3 "Room to breathe": experience spec (the world master plan)

Run: giant-pumpkin v2 drop 3 "room to breathe" (one-shot folder mode; the environment drop) · experience-designer, Mode
board · 2026-10-13
Inputs: `prompts/drop3-environment.md` (on `prompts/v2-player-first.md`, principles 1-9), `reports/v2/74-world-baseline.md`
and its captures, `reports/v2/fresh-eyes-d2-run3/` (18 phone frames), `architecture-v2-drop2.md` (C1-C7, decisions 1-36)
on `architecture-v2.md` (A1-A7, C1-C6) on `architecture.md` (v1 world layout), `buglist.md`, a read-only Studio dump of
`Workspace.Map` (bounding boxes, gate marks, Lighting, StarterPlayer camera, tags; 2026-10-13, the Edit camera restored).
Board: `art/board-drop3/index.html` (directions A "The Green" and B "The Fair Road"; three choices; Aiden picks).
Generator: `tools/board-drop3/` (`d3_plan.py` holds both plans as data; the maps, the walk table and the mock renders
are all drawn from it). Concept models: `T-Interactive/shared-assets/voxel/src/giant-pumpkin/concepts/` (27 generators,
models in `models/giant-pumpkin/concepts/`, renders in `renders/giant-pumpkin/concepts/`).

This is the input the architect turns into `architecture-v2-drop3.md`. It says what the player sees, hears and does,
with distances in studs and times in seconds. **Coordinates here are a sketch of the intent** (the board's plan data,
+x east, +z south, the fair's centre at the origin); the architect writes the real positions after the pick. No element
wiring and no new UI: Drop 3 changes the world, and every Drop 1 and Drop 2 screen, sound and moment stays.

---

## 1. What hurts today (one line each)

1. Everything stands in one 56 x 56 plaza: the stage, the podium, the stall, the records board, three trolleys and six
   people. From any spot two or three landmarks stand in front of each other (Aiden's screenshots 1-4).
2. The patches start about 5 studs from the plaza; leaving your gate you are already among the landmarks.
3. Past the tree ring at +/-100 there is nothing: flat grass to the 2,048-stud plane's edge. Zoomed out (128 studs) the
   fair is a small rectangle on an empty plane (screenshot 5); at player height the edge view is grass and sky.
4. No Terrain, no countryside, no life outside the ring: principle 5 stops at the trees.
5. No room for later drops: any new area would mean moving the core again.
6. World bugs still open: #13 (lanterns over plot corners; the cart route), #17 (a gate post fills the arrival view),
   #21 (the gate lintel fills the camera), #23 (the fence union makes avatars climb), #28 (the marker trail crosses the
   trolleys), #30 (the stall's counter zone has no cue), #32 (records board vs podium), #44 (podium plates unreadable),
   #2 (docs).
7. Today's FogStart 300 / FogEnd 900 do nothing: an Atmosphere in Lighting turns the old fog off, so only the
   Atmosphere (Density 0.28, Offset 0.1, Haze 1.2) closes the distance, and it does not hide the plane's edge.

## 2. The choices on the board

| # | Choice | A (lean) | B |
|---|---|---|---|
| 1 | Layout | **The Green**: a 76-stud village green, landmarks on its edges, the patches in two rows of three on its north and south walks. Longest gate walk 5.9 s. | **The Fair Road**: a 32-stud road between two rows of three patches, the market square (stall, records, arch) at the west end and the stage square at the east end. Longest gate walk 8.0 s. |
| 2 | Countryside hero set | **Farmstead**: barn, silo, farmhouse, duck pond, cows, tractor and trailer, windmill on the hill behind the stage. | **Orchard and millpond**: apple orchard rows, a millpond with a watermill and turning wheel, ducks, a footbridge, sheep on the hill. |
| 3 | District edges before they open | **Quiet edge**: a closed farm gate on a mown, fenced meadow with hay bales; no words. | **Signed edge**: the same, plus a small painted "Coming soon" sign (fixed Content text, no date). |

The choices mix freely ("A, but the orchard"). The board draws A with the Farmstead and B with the Orchard so both
kits are seen. Everything in section 5 is the same in both.

## 3. Layout intent, direction A "The Green"

### 3.1 Zones (sketch)

| Zone | Intent | Sketch extent (studs) |
|---|---|---|
| The green (Hub) | A sand square with a mown lawn in its middle: the open space nothing tall stands in | square x,z -38..38; lawn -22..22 (Terrain, two-green stripes); sand ring 16 wide round it |
| North and south walks | Sand walks along the green's north and south edges carrying the six gates | z -48..-38 and 38..48, x -66..66; stubs west to x -110 (More Patches) and east to x 92 (district paths) |
| Patches | Two rows of three, gates on the walks, 6 studs apart, internal layout unchanged | north row gates (cx, -52) facing south, cx = -44, 0, 44 (patches 1-3); south row gates (cx, 52) facing north (patches 4-6); each 38 wide x 50 deep |
| Stall bay | The seed stall alone on the green's west edge, facing east | counter front on x -38 at z 0; apron x -52..-38, z -12..12; CustomerMark about (-35, 0) |
| Records | Fair Records on the north walk between gates 1 and 2, facing the green | about (-18, -46), its back to the gap between patches 1 and 2 |
| Stage corner | The stage and podium as one unit on the east edge, facing west into the low sun | deck front on x 38 at z 0; podium north of the deck (screen-left in the weigh-in shot); growers' row south of the deck; apron x 38..66, z -34..24 |
| Fair lane and arch | A short sand lane from the green's west edge out to the fair arch, where the country road begins | lane z 18..30 from x -38 to -108; arch at about x -108 |
| Spawn | The lawn's centre with a signpost | (0, 0); signpost about 5 studs off |

### 3.2 Walks (straight walks over open floor, 16 studs/s; the board's table)

| From the gate of | to the stall | to the stage |
|---|---|---|
| Patches 1 and 4 (west) | 3.1 s | 5.9 s |
| Patches 2 and 5 (middle) | 3.8 s | 3.8 s |
| Patches 3 and 6 (east) | 5.8 s | 3.1 s |

Spawn to the farthest gate 4.1 s; stall to stage 4.4 s. Today the longest is 3.8 s. Landmark spacing: stall to records
50 studs, records to stage 72, stall to stage 76 (today 0-10 between pieces).

### 3.3 Sightlines

- **Default camera** (Classic, about 12.5 studs behind and a little above the head; a phone sees 70 degrees tall and
  about 113 degrees wide):
  - from every gate's front, the stall and the stage sit on opposite sides of the view (60 degrees or more apart), each
    with sky or countryside behind it;
  - from the spawn, the stall is due west, the stage due east and the records board north-west; nothing on the lawn is
    taller than 3.5 studs (hay benches, the signpost's boards);
  - the records board is 6 studs or more from every gate-to-stall and gate-to-stage line (searched on the plan), so it
    never stands in someone's walk or in front of the stall.
- **128-stud zoom**: the whole fair fits the frame with the Farmstead to the north, the windmill hill to the
  east-south-east and fields and hedges out to the hill ring; no plane edge shows (section 7.3).
- **Weigh-in shot**: the stage faces west, so the WeighCameraMark (inside WeighStage) looks east with the low sun behind
  it: the pumpkin and the display are lit from the front. The stage and podium move as one rigid unit, so Drop 2's C1
  proof (podium screen-left, every ray clear by 2 studs) still holds; the architect re-runs the ray check after the move.

### 3.4 What moves (A)

- Every piece moves as a whole with its marks: Hub (WeighStage with WeighCameraMark and FairSfxSpot; Podium with
  PodiumMark and ViewMark; SeedStall with CustomerMark; RecordsBoard; People; GrowerTrolleys; Decor; SpawnLocation),
  the six patches (Gate with ArrivalPoint, SpawnCameraMark, HostMark, RibbonRail; slots with PromptAnchors), FairPaths
  (SeedCart, CartRoute rebuilt along the country road, LeafSources). About 40 marks in all; no script holds a world
  position (baseline), so no code moves for positions.
- Re-aimed, not just moved: each gate's ArrivalPoint, SpawnCameraMark and HostMark (section 5.3), the CartRoute (up to
  12 waypoints at the road's bends), the five CameraPoints (plus one for Countryside and one per district).
- Systems to re-check by capture: the seed cart's speed on a longer route, the pumpkin's flight to the scale (longest
  138 studs; today 103), the ease-cam to the stage, the trail on longer routes, the stage crowd's roll-off (section 10).

## 4. Layout intent, direction B "The Fair Road"

### 4.1 Zones (sketch)

| Zone | Intent | Sketch extent (studs) |
|---|---|---|
| The fair road | A 32-stud sand road with 6-stud verges (lanterns, bunting poles), every gate opening onto it | x -66..66, z -16..16; verges to z +/-22 |
| Patches | Two rows of three facing each other across the road, 6 studs apart | north row gates (cx, -22) facing south, cx = -44, 0, 44 (1-3); south row gates (cx, 22) facing north (4-6) |
| Market square | The west end: the stall closes the view down the road; records on its south side; the arch on its north side | x -100..-66, z -34..34; stall counter front on x -86 facing east; records about (-78, 32) facing north; arch about (-84, -34) facing north |
| Stage square | The east end: the stage closes the view the other way, facing west | x 66..116, z -34..34; deck front on x 82 facing west; podium north of the deck; growers' row south of it |
| Country road | Leaves the market north through the arch, between Market Lane and the orchard | x about -84, north to the haze |
| Spawn | On the road between gates 2 and 5, with a signpost; signposts also at both road ends | (0, 0) |

### 4.2 Walks

| From the gate of | to the stall | to the stage |
|---|---|---|
| Patches 1 and 4 (west) | 2.7 s | 7.8 s |
| Patches 2 and 5 (middle) | 5.3 s | 5.1 s |
| Patches 3 and 6 (east) | 8.0 s | 2.5 s |

Spawn to the farthest gate 3.0 s; stall to stage 10.2 s. Landmark spacing: stall to records 33 (one square), stall to
stage 168.

### 4.3 Sightlines

- From anywhere on the road the stall closes one end and the stage the other (180 degrees apart); from the market, the
  stall ahead, records left and the arch right; from the stage square, the stage ahead, podium left and growers right.
- The opposite row's gates are 44 studs across the road: it reads as a fair street, not a plaza.
- 128-stud zoom and the weigh-in shot as A (the stage also faces west).

### 4.4 What moves (B)

As A, plus 22 lantern posts and 12 bunting runs along the road. Longest flight to the scale 160 studs. The stage
crowd's spot reaches the far patches only faintly (they are 125 studs off), which is part of B's cost.

## 5. Rules that hold in both

### 5.1 Spacing and keep-clear

1. Each landmark (stall, records board, the stage-and-podium unit, the arch) has at least 20 studs of open floor round
   its footprint, and nothing taller than 3.5 studs stands between it and its audience spot.
2. From every gate's front and the spawn, no landmark stands in front of another: they are 8 degrees or more apart in
   bearing, or one is behind the viewer.
3. Every landmark's backdrop, seen from its audience spot, is sky or countryside, never another landmark.
4. The weigh-in shot's keep-clear: nothing taller than 8 studs inside 300 studs within 35 degrees of the shot's axis
   behind the stage. Beyond 300 studs, backdrop only (hills, woods, A's windmill).
5. Arrival views (each patch's far side) stay countryside: no district, no tall prop inside 150 studs there.
6. Anything hanging over a walk (bunting, signs, lintels) is at 14 studs or more, or non-colliding and off the
   camera's path. A walking player's default camera is about 8-10 studs up; Roblox's camera ignores CanCollide-false
   parts for occlusion, so a low collidable beam pops the camera in and a low non-collidable one hides the avatar
   (#21). Bunting hangs at 15.

### 5.2 The Drop 3 patch gate (both)

- Opening 12 studs (posts 6.5 off the aisle's centre, today 5), posts 15 tall, lintel at 14 and **non-colliding**;
  the OwnerSign and the RibbonRail above head height on the lintel (rail faces as decision 9).
- The two lanterns hang on the posts' fair side at about 9 studs; the two lantern posts inside the gate go (#13: they
  covered plot 1's corners).
- FenceRun splits into straight runs (two side runs, the far run, two half-runs either side of the gate), each a union
  with CollisionFidelity Box, so the collision is a flat slab and nobody climbs it (#23).
- A 3-stud hedgerow strip in each 6-stud gap between neighbouring patches (under the weight tags, so the flex stays
  visible).

### 5.3 The arrival (both; #17)

The camera turns round: the avatar arrives on the aisle between plots 3 and 4 and the camera stands behind them, deep in
the patch (about 13 studs behind, 9.5 up), looking toward the gate. Plot 1 is big in the near left with its glow ring
and floating seed bag; the host waits at HostMark by the gate; the gate is about 35 studs from the camera and the fair
shows through it. No gate post is within 8 studs of the camera. The rest of Drop 1's first 60 seconds is unchanged (the trail
runs from the feet to plot 1, one tap plants). The architect places ArrivalPoint, SpawnCameraMark and HostMark per patch
and proves the frame with an 844 x 390 capture per row (rotated patches put plot 1 on different sides; the rule is
"plot 1 big and unobstructed, the gate 25+ studs off").

### 5.4 Landmark details

- **Stage and podium**: one rigid unit, facing west. Podium plates grow from 5 x 1.5 to 5 x 2.5 studs (the steps' full
  front face), name text 14 px or more on a phone from the weigh-in pose and from the ViewMark (#44); growers' plates
  keep the straw face and sun hat and add the fair's own mark under the name (copy key for the ui pass, e.g. "Fair
  grower"; with #32).
- **Growers' row**: the three growers and their trolleys stand on the stage apron south of the deck, 6 studs or more from
  every trail line, with PathfindingModifier volumes (PassThrough false) over the trolleys so no trail routes through
  them (#28). They are screen-right in the weigh-in shot, the podium screen-left.
- **Records board**: apart from the podium (A: 72 studs, B: 163) and never in the weigh-in shot (#32). Its header keeps
  "Fair Records"; a small sub-line "players' best" (copy key) tells it from "This weigh-off" on the podium.
- **Seed stall**: unchanged, plus a woven mat in front of the counter sized to the bubble's 10-stud zone and inside
  ShopPrompt's 15 (#30). The mat is the cue; no new UI.
- **Fair arch**: 22 x 19 studs, 16 x 12 opening (the cart and a following camera pass under), posts collidable, the rest
  not. Its sign carries the game's name (Content row; open question 3).
- **Signposts**: at the spawn and at the road ends (B), pointing with pictures (seed bag to the stall, the scale to the
  stage, a plot to the patches, a rosette to the records) and a short word under each.
- **Bunting**: on its own poles at 15 studs along the walks (A) or the road's verges (B).

### 5.5 Save and system safety

No saved field changes (patches by index, positions never saved). No remote, product, pass or price changes. Every
moved piece keeps its Names, tags and attributes; FreePatchDecor, PatchSlot, Patch, FairNpc, GrowerPumpkin,
SeasonalDecor counts stay (SeasonalDecor grows by the new decor if the architect tags it; say so in the tags table).

## 6. The countryside kit

### 6.1 Rings

| Ring | Distance from the centre | What fills it | How it is built |
|---|---|---|---|
| Near | to about 260 | the hero set, fields with crop rows, hedgerows, single autumn trees (today's 24 reused), corn and pumpkin rows by the patches, scarecrows, round bales, animals, the country road with poplars, the reserved districts | single unions per piece; hedgerow and fence runs one union each |
| Middle | 260 to 560 | a patchwork of bigger fields, copses at field corners, the woodland edge at about 560 | copses merged into sector unions (8-16 sectors, two unions each: trunks and canopies) |
| Far | 560 to 900 | stepped hills (26-60 tall), pines and copses on some crests, the haze | Terrain terraces; crowns as a few unions |

### 6.2 Pieces (concept models; part cost = unions as built)

| Piece | Set | What it adds | Parts | Motion |
|---|---|---|---|---|
| Barn | Farmstead | the farm's anchor, north of the fair (A) | 5 | still |
| Silo | Farmstead | the tallest farm piece | 3 | still |
| Windmill | Farmstead | on the hill behind the stage, in the weigh-in backdrop | 6 | sails turn, 20 s a turn |
| Farmhouse | both | lit windows and smoke across the fields | 5 | chimney smoke |
| Tractor + HayTrailer | Farmstead | works a headland near the fair | 5 | 3 studs/s, pauses at ends |
| MillHouse (with Waterwheel) | Orchard | on the millpond's outflow | 6 | wheel turns, 12 s a turn |
| AppleTree (rows) | Orchard | orchard north of the fair (B) | 2 a row | still |
| Footbridge | Orchard | over the stream | 2 | still |
| AutumnTree (Orange, Red, Gold) | both | a fuller version of today's tree | 2 | leaves drift |
| TreeClump | both | middle-ring copses | 2 | still |
| Poplar | both | road windbreaks | 2 a row | still |
| PineTree | both | far ridges | 2 | still |
| Hedgerow | both | field edges; the strips between patches | 1 a run | still |
| SplitRailFence | both | fields and districts | 1 a run | still |
| FarmGate | both | closes each district's path | 2 | swings open in a later drop |
| CornRow, PumpkinRow | both | field edges; Festival Field's corn ring | 1 a run | corn sways |
| HayBaleRound | both | stubble fields | 1 a field | still |
| Scarecrow | both | field edges in view of the patches | 3 | hat sways |
| Cow / Sheep / Duck / Reeds | both (cows Farmstead, sheep Orchard) | grazing, paddling | 3 / 2 / 1 / 1 | head bob, paddle |
| FairArch, Signpost | core | the road's entrance; pointing with pictures | 7, 2 | lanterns breathe |
| HotAirBalloon | both | drifts round the horizon | 4 | one lap in about 8 min |

All 27 generators follow the voxel kit's rules (one grid per model, at most 12 palette keys, SmoothPlastic, Neon only for
light sources, friendly faces, no teeth). Colours are worldKit's palette plus countryside keys (`conceptKit.mjs`), with
the v1 Perimeter canopy colours reused.

### 6.3 Terrain plan

- Extent about 2,000 x 2,000 studs (to +/-1,000), top surface at y 0 under the core; the core's walk surfaces stay
  1-stud parts on top (top y 1, today's convention). The 2,048-stud Grass part is removed or lowered under Terrain; never
  both at y 0 (z-fighting).
- Materials, with `Terrain:SetMaterialColor` to the palette: Grass #7da34a (meadows, as today's Grass), LeafyGrass
  about #6f9a42 (darker meadows, lawn and district stripes), Ground about #b39468 (the country road), Mud about #8b6b45
  (ploughed fields), Sand about #cdb878 (stubble fields and pond banks), Water (pond, millpond, stream).
- Crop rows as thin stripes of a neighbouring material, only on fields within about 300 studs.
- Hills: stepped terraces (FillBlock layers at 4-stud resolution), 3-6 tiers, 26-60 tall at 600-860, lower ones (9-16)
  at 400-520 to break the flat line. Terrain's soft edges round the steps a little; the haze does the rest.
- Water: `WaterColor` from #0c545c (unused today) to a sky-friendly teal-blue about #5f9fb4, calm waves (WaterWaveSize
  about 0.05). Decoration (grass blades) off: not voxel, and it costs on phones.

## 7. Ambient life and the sound kit

### 7.1 Life at a distance

| Thing | Motion | Sound | About how often |
|---|---|---|---|
| Seed cart on the country road | rolls in from the haze over 60 s, unloads, rolls back | CartWheels (moves with it); the Restock bell at the stall | every 5 min |
| Windmill sails (Farmstead) | one slow turn in about 20 s | rare creak within 60 studs (CountryCreak) | always turning |
| Waterwheel (Orchard) | one turn in about 12 s, a small splash (MillSplash) | short trickle within 50 studs (CountryTrickle) | always turning |
| Tractor and trailer (Farmstead) | headland lap at 3 studs/s, pauses 4 s at each end | soft putter within 50 studs (CountryPutter) | a lap about every 90 s |
| Birds | a flock of seven loops 40-60 studs up over the fields | carried by today's bed (AmbientBirds) | a pass every 40-60 s |
| Ducks | slow loops at 1 stud/s, small ripples | CountryQuack | one every 20-40 s |
| Cows and sheep | head down and up, a slow 30-degree turn | CountryMoo, CountryBaa | one every 30-60 s per herd |
| Corn near the patches | three rows sway 2 degrees (float) | CountryRustle on a gust | gust every 15-25 s |
| Farmhouse chimney | thin smoke (ChimneySmoke) | none | always |
| Lit windows | warm Neon, no light | none | always |
| Hot-air balloon | drifts round the far horizon, burner glows | none | lap about 8 min |
| Leaves | DriftLeaves (exists) plus two sources over the tree belts | none | always |

### 7.2 Sound kit (Balance.Audio key proposals; Roblox-authored library audio only)

The kit's rule stands: one ambient bed (AmbientBirds, unchanged) and at most two looping spots (AmbientCrowd at the
stage, CartWheels on the cart; unchanged). The countryside adds **rare one-shots** in the same soft family. Each plays
only when the listener is inside its roll-off, never two Country one-shots within 10 s of each other, never within 2 s
of a moment's sound, and each key has a minimum gap. The Game Master picks and verifies ids (search_asset, PreloadAsync,
`content/assets.json`); nobody has listened yet, so the release review is the first ear.

| Key | Use | Length | Volume | 3D roll-off max | Min gap | Note |
|---|---|---|---|---|---|---|
| CountryMoo | a cow | under 1.2 s | 0.25 | 70 | 30 s per herd | soft, low, never a bellow |
| CountryBaa | a sheep | under 1.0 s | 0.22 | 60 | 30 s per flock | |
| CountryQuack | a duck | under 0.8 s | 0.2 | 45 | 20 s | one or two quacks |
| CountryRustle | dry corn on a gust | 1.5-2.5 s | 0.2 | 40 | 15 s | plays with the corn sway |
| CountryGust | a soft wind gust (2D) | 2-3 s | 0.12 | - | 40 s | starts the corn sway and a leaf burst |
| CountryCreak | windmill (Farmstead) | under 1.5 s | 0.18 | 60 | 25 s | wooden, slow |
| CountryTrickle | waterwheel (Orchard) | under 2 s | 0.22 | 50 | 20 s | a splash-trickle, not a loop |
| CountryPutter | tractor (Farmstead) | under 2 s | 0.18 | 50 | 30 s | soft engine putter, not a loop |

Group: a new `Sfx.GroupVolumes.Country` about 0.5 (under Ambience 0.6). No slot-like or pressure sounds; nothing ticks.

### 7.3 FX templates (ReplicatedStorage.Assets.Fx; pooled, Enabled false, rate-driven where continuous)

| Key | Use | Budget |
|---|---|---|
| ChimneySmoke | farmhouse chimney | rate 2, lifetime 4 s, cream-grey, drifts with the wind |
| MillSplash | waterwheel (Orchard) | rate 8, small white-blue drops at the wheel's foot |
| PondRipple | under each duck | rate 1, flat ring, very faint |
| DriftLeaves | two more LeafSources over the tree belts | as today (rate 2 each) |
| CartDust | reused for the tractor | as today |

Textures: engine default or manifest ids only.

### 7.4 Motion and performance

- One client RunService connection drives every continuous countryside rotation (sails, wheel); tweens drive the rest
  (float token for sways and bobs, linear for the balloon's lap).
- **Only movers within 300 studs of the camera animate, at most 15 at a time**, so the Drop 1 rule (no per-frame work on
  more than 30 objects, counting the bubble, proxies, bunting and the cart) holds.
- Birds are 7 client-local parts (counted in the client-local budget), flapping by a scale under 2 Hz (under the 3 Hz
  flash rule). Nothing flashes.

## 8. The district plan

| District | What a later drop could put there | A: plot and join | B: plot and join | Before it opens (choice 3) |
|---|---|---|---|---|
| Market Lane | More stalls along the road into the fair: a pie stand, a tool shed, a decor seller | two roadside plots west of the arch; joins the country road just outside the arch (5.3 s from the stall) | one plot west of the country road north of the arch (5.0 s from the stall) | mown plots behind a split-rail fence, hay bales, the poplars; the road already runs past |
| More Patches | Patches 7 and 8 if Max Players rises | two patch-sized plots at the west ends of the walks (4.6 s from the stall) | two plots south-west of the market (3.6 s from the stall) | mown, fenced plots each with a closed farm gate on the walk and a hay bale |
| Festival Field | The big one: a corn maze at Halloween, winter lights, a visiting champion's tent | about 130 x 130 north-east, path off the north walk's east end past the podium (5.0 s from the stage) | north-east of the stage square, path off its north edge (2.8 s from the stage) | a mown field ringed by corn rows, a closed farm gate, two round bales |
| Glasshouse Garden | Winter crops under glass (a giant watermelon after Halloween is a crop row, not a system) | about 100 x 90 south-east, path off the south walk's east end (5.0 s) | south-east of the stage square (4.3 s) | a tidy fenced meadow, low hedges, a closed farm gate |

Farthest patch to any district: A at most 11.0 s, B at most 11.5 s.

Conventions:
- Folders: the core stays in `Map.Hub`, `Map.Patches`, `Map.FairPaths` (with the fair end of the road). New
  `Map.Countryside` with `Near`, `Middle`, `Far`; one `Map.<District>` per district (`MarketLane`, `MorePatches`,
  `FestivalField`, `GlasshouseGarden`). Terrain needs no folder; the architecture lists its regions.
- Every district folder holds `Connection` (an invisible, inert part where its path meets the core, LookVector into the
  district) and `Bounds` (an invisible box of the plot). A drop builds inside Bounds and joins at Connection; nothing
  outside moves.
- New landmarks go in districts. The core keeps the stall, the stage with the podium and the records.
- Part slices: about 75 parts per district from the reserve (section 9); a district needing more takes it from
  Middle-ring scenery, never from the core.
- Before it opens, a district is countryside: mown, fenced, closed by a farm gate; never bare soil, scaffolding or a
  half-built piece. With choice 3B the gate carries one fixed Content line ("Coming soon"), no date and no countdown.
- The More Patches plots exist so a Max Players change never moves the core; their gates use the Drop 3 gate.

## 9. The phone budget

| Item | Today | A | B |
|---|---|---|---|
| Core (pieces moved, plus walks or road, arch, signposts, rebuilt gates, split fences, lanterns, bunting) | 429 | about 511 | about 527 |
| Countryside (hero set about 40-50, about 40 near trees incl. today's 24, merged copses, hedge and fence runs, rows, bales, scarecrows, animals, balloon) | 55 (the tree ring) | about 317 | about 307 |
| District edges (four gates, fences, bales; the two reserved patch plots) | 0 | 42 | 42 |
| **Total static parts under Map** (hard limit 1,200) | **484** | **about 870** | **about 876** |
| Reserve for later districts | - | about 325 (about 75 each) | about 325 |
| Client-local parts | 90 or fewer | +7 birds | +7 birds |

- Far scenery is few, big unions with RenderFidelity Automatic, so phones draw fewer triangles at distance. Keep each
  union under 10,000 triangles (the kit's limit).
- **Terrain**: about 2,000 x 2,000 studs, a few voxels deep plus hills; it costs no parts and little memory at this size.
- **Fog and draw distance**: tune the Atmosphere, not FogStart/FogEnd (inert while an Atmosphere exists). Intent: Density
  0.28 to about 0.34-0.36, Offset 0.1 to about 0.25 (far hills as soft silhouettes), Haze 1.2 to about 1.8, Glare about
  0.2, Color #f4d6ad and Decay #d9935a unchanged; Sky, SunRays and WarmGrade unchanged. Target: the hills at 550-850 read
  as shapes and the view is full haze by about 860, so no plane edge shows at any zoom. Prove it with 844 x 390 captures
  from an arrival, an edge view and the 128-stud zoom. On weak phones Roblox may shorten its own draw distance; the
  haze must hide that cut too, and nothing a player needs stands beyond 300 studs.
- **StreamingEnabled stays off** for Drop 3: 6 players, under 1,200 parts plus Terrain. Turning it on would mean: the
  trail's pathfinding sees only streamed-in ground (a long trail could fail); the podium's client copies, the gate rails,
  the NPCs, the cart and its waypoints, the stall's crates and every mark a client reads would need
  ModelStreamingMode Persistent, and client scripts would wait for `Workspace.PersistentLoaded`. It would buy memory
  headroom and level-of-detail models that stay visible when not streamed. Re-decide when a district pushes the world
  past about 2,000 parts.

## 10. Balance values to re-check (baseline list)

| Key | Today | Recommendation |
|---|---|---|
| Bubble.ReachStuds 16, Ui.PromptDistanceStuds 12, Stall.OpenStuds 10, ShopPrompt 15 | patch- and stall-local | keep |
| Tags.TagMaxDistance 150, CompactBeyondStuds 60 | | keep (far tags hide past 150: fine) |
| RailInViewStuds 60, CardMiniPodiumBeyondStuds 60 | | keep (most entrants are 50-125 from the podium) |
| Npc.WatchRadiusStuds 45, NameDisplayStuds 40, WaveStuds 20 | landmark-local | keep |
| Trail DotSpacing 4, MaxDots 16, Recompute 6 / 2 s, Arrive 8 | | keep; routes up to about 130 studs (B) recompute as you walk |
| Sfx.SpotRollOffMaxStuds 90 (AmbientCrowd at the stage) | | A: about 110 so every gate hears the stage (gates are 50-94 off); B: the far gates are 125 off and hear it faintly (B's cost) |
| Sfx.BellRollOffMaxStuds 250 | | keep (stall to the farthest gate: A 93, B 128) |
| Cart.ApproachSeconds 60 | route about 70 studs | routes are about 520 studs to the haze: start the visible route about 300 studs out (about 5 studs/s), or ApproachSeconds 90-100 |
| Visual.FlightArcStuds 10, FlightSeconds 0.6 | longest flight 103 | longest 138 (A) or 160 (B): raise the arc with distance (about 0.15 x distance); keep the 0.6 s landing for the moment's timing |
| Motion.EaseCamSeconds 0.6 | | consider about 0.75 for the longer swoop; judge by capture |
| Sfx.GrowStepHearStuds 30, RipeHearStuds 60 | patch-local | keep |

## 11. World bugs folded in

| Bug | Fix in A | Fix in B |
|---|---|---|
| #2 docs | the new world section lists Grass/Terrain, tags (SeasonalDecor count) and CameraPoints | same |
| #13 lanterns over plot corners; cart route | lanterns hang on the gate posts; a new route from the west along the road | lanterns as A; the route from the north through the arch |
| #17 gate post in the arrival view | the arrival camera faces the gate from about 35 studs; 12-wide opening | same |
| #21 lintel fills the camera | lintel at 14, non-colliding; bunting at 15 | same |
| #23 fence climbing | straight fence runs, Box fidelity | same |
| #28 trail through the trolleys | growers' row south of the deck, 6+ studs off trails, PathfindingModifier volumes | same, in the stage square |
| #30 stall counter cue | woven mat in front of the counter | same |
| #32 records vs this weigh-off | records 72 studs from the stage on the north walk, never in the weigh-in shot; "players' best" sub-line | records in the market, 163 studs from the stage |
| #44 podium plates | plates 5 x 2.5, text 14 px+ from the weigh-in pose; growers marked as the fair's own | same |

## 12. What each owner needs (player terms)

- **Architect**: positions for every piece and mark; the marker migration list; the Terrain regions and materials; the
  Atmosphere tune; the Balance retune (section 10); the part table against 1,200; the build-beside-and-swap method (the
  new layout built in its own folder beside the live one, swapped at release, so a Drop 2 hotfix stays possible); the
  walkthrough with "a new player finds the patch, the stall and the stage in the bigger world".
- **World-builder**: the core move, the Drop 3 gate, fence splits, Terrain, the chosen hero set and the shared kit from
  the concept models, the districts' edges, CameraPoints, captures proving sections 3.3/4.3, 5.1 and 5.3.
- **Luau-scripter**: CartRoute timing on the longer route, flight arc by distance, the countryside movers (one client
  module, distance-gated), Country one-shots through the existing Sfx module, any distance key retunes.
- **Experience-designer (build)**: the Fx templates in 7.3, the arch's and signposts' SurfaceGuis (pictures first), the
  podium plate re-lay (#44) and the records sub-line (#32), the handoff for the life kit.
- **Game Master**: audio picks and verification for 7.2; uploads for any new picture (signpost icons).

## 13. Principles and kid safety

- World first: the green (or the road) and the landmarks are the interface; nothing new is a panel.
- Show, don't tell: signposts point with pictures; districts show a closed gate, not a promise.
- Every action answers back: unchanged; the world adds ambient answers (the cart's bell from farther away).
- One clear goal: unchanged; no world piece competes with the goal chip.
- The fair is alive to the horizon (section 7).
- Players' words: the only new copy is the arch's name, the records sub-line, the growers' mark and (3B) "Coming soon".
- Phone first: no new HUD; the arrival and the weigh-in frames proven at 844 x 390.
- Calm, kind, honest: no countdowns, no dates on districts, no gambling look, friendly animals and faces, nothing dark or
  scary (pines only as far silhouettes behind warm autumn trees). Nothing new to buy; no free text; Minimal label
  unchanged.
- Test hooks: districts expose `Connection` and `Bounds` by Name; tests read marks and attributes, never visible text.

## 14. Open questions for Aiden

1. Do you know what the next drop is? The biggest plot (Festival Field) can lean its way.
2. Might Max Players go above 6? The plan reserves patches 7 and 8; say if you'd rather reserve more.
3. The arch's sign: the game's full name, or a shorter "Weigh-Off Fair"?
4. The hills: stepped voxel terraces (the plan; matches the fair) or soft rolling Terrain hills?
5. The hot-air balloon on the horizon: in, or too whimsical?
