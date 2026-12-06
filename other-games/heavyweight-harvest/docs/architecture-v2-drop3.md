# Giant Pumpkin — Architecture Document
Cycle: giant-pumpkin v2 drop 3 "room to breathe" (one-shot folder mode; one blueprint delta) | Studio: not provided | Report path: T-Interactive/games/giant-pumpkin/reports/v2/77-roblox-architect-drop3.md
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop2.md (Drop 2 as built and live, decisions 1-36) on architecture-v2.md (Drop 1 as built) on architecture.md (v1 world and economy) | Task: TYPE B blueprint delta for the live game Giant Pumpkin Weigh-Off (Public; universe 10770294697, place 94361761899405; Drop 2 live as v173): Drop 3, the environment. Re-lay the fair as Direction A "The Green", wrap it in the Farmstead countryside and Terrain out to the haze, reserve four districts behind quiet edges, and fold in the world bugs. Every system, receipt, id, the contest and schema v2 stay as built.
Task type: B | Genre: Giant Pumpkin, a cosy autumn-fair idle-growth game (one never-stopping giant per patch slot; harvest any time to weigh and sell, or keep it growing; a server-wide weigh-off every 10 minutes)
HOOK: Step out of your own patch onto a village green in the middle of a working autumn farm, and thud your giant onto the fair scale in the low sun: every ten minutes the fair's three heaviest win a rosette.
ORIGINALITY CHECK: PASS
Originality source: online (web search 2026-10-13: Grow a Garden map and plot-layout guides, a "Grow a Garden style map" asset listing), on top of Drop 2's check (carried from cycle 1, re-checked 2026-10-11 and 2026-10-12)
CONTENT LABEL TARGET: Minimal
KITS USED: none
PART BUDGET: 880 (hard limit 1200; actual before this cycle 484)

## How to read this delta

- **Source of truth.** This document becomes `architecture-v2-drop3.md`. It is a delta on drop2, v2 and v1, and it wins where they disagree. It supersedes every world coordinate in `architecture.md` "World Layout", in `architecture-v2.md` C3/C4 and in `architecture-v2-drop2.md` C1-C3. The `world/*.luau` and `world/v2-*.luau` chunks stay as the record of the Drop 2 world, and the swap (D) can restore it.
- **Coordinates are back.** Drop 1 and Drop 2 placed things relative to named pieces. Drop 3 is a world layout, so B gives positions and dimensions in studs. +x is east, +z is south, y is up. The green's centre is the origin.
- **Aiden's pick (2026-10-13):** A "The Green", the Farmstead countryside and quiet district edges. The Game Master's defaults hold: Festival Field stays general, Max Players stays 6 with two reserved patch plots, the arch carries the full name, hills are stepped terraces, and the balloon is in.
- **Unchanged, by name:**
  - the economy, the contest, ProcessReceipt and the ledger, the product and pass ids and prices;
  - the 8 remotes and their validation, Ui_Notify rows 1-28, schema v2;
  - every Drop 1/2 moment, sound, motion token and FX template;
  - GardenService, ContestService, PlayerData, PlayerSchema, ShopService, MonetizationService, Main, FairLife and Trail.

| Input | Resolution here |
|---|---|
| Designer #1: the Atmosphere disables FogStart/FogEnd | B7: the Atmosphere is tuned; Fog* is documented as inert |
| #2: the flight arc over a longer flight | C4: a shared arc rule on server and client; EaseCamSeconds stays 0.6 (C3) |
| #3: the cart route | B6: a 301-stud route, 8 waypoints, 5 studs/s both ways |
| #4: per-row arrival marks | B3: marks by rule in the patch frame, with the row's handedness |
| #5: the stage faces west | A3 and F (the ray and light proofs) |
| #6: the crowd's roll-off | C3: Sfx.SpotRollOffMaxStuds 90 → 110 |
| #7: the mocks are drawings | F: real captures for every proof and for the before/after board |
| #8: part counts are estimates | B8: a cap per folder; the world-builder reports each against its cap |
| Board: arch at x −108 on a sand lane | Moved to x −200 on the country road (B2): at −108 it stood in the stall's silhouette from the spawn, and the cart now drives straight in |
| Board: Records at (−18, −46) | Moved to (−22, −46), centred on the gap between Patch1 and Patch2, so it covers only the edges of their giants (B2) |
| Board: PathfindingModifier volumes over the trolleys (#28) | Not needed. The growers' row sits 9+ studs from every trail line (measured in F). The Trail module is unchanged. |

## Core Concept

The same fair, given room. Today a 56-stud plaza holds the stage, podium, stall, records, trolleys and six people. Drop 3 makes it a 76-stud village green:
- the seed stall faces the green from the west, the stage and podium from the east into the low sun, and Fair Records stands on the north walk;
- six patches sit in two rows of three on the north and south walks;
- a working farm, fields, woods and stepped hills run out to the haze, and the seed cart rolls in along a country road through the fair's arch.

The genre lens is unchanged. The world becomes the reason to look up from the patch, and four reserved districts give later drops a place to plug in without moving the core again.

## Originality Check

| Similar game | Its loop | Ours differs: loop | Ours differs: metadata | Ours differs: place structure |
|---|---|---|---|---|
| Grow a Garden (35B+ visits) | many crops, multi-harvest, pets, paid stealing; six open plots on a shared map with merchants | unchanged from Drop 2: one giant per plot, sell or keep, the 10-minute weigh-off | unchanged (Weigh-Off, the fair, the scale icon) | It moves closer to the genre's "two rows of plots round a shared centre". It still differs: fenced, gated patches of five giant plots; a village green whose landmarks are a weigh-in stage with a podium and a records board; a working farm, an arch and the road the cart arrives on. |
| Grow a Garden 2 | GAG plus raids and crates | unchanged | unchanged | no combat or raid spaces |
| "Grow a Garden style" farm map templates (six fenced plots) | asset kits | n/a | n/a | our pieces are original voxel models, Terrain and hand-placed pieces, not a template |

**Verdict: PASS.** The loop and the metadata are unchanged and distinct. Only the place-structure column moved toward a genre convention, so this does not read as a reskin.

## Content Label

Minimal, unchanged. What we will not put in:
- no fear: nothing dark or scary, pines only as far silhouettes behind warm trees, dusk stays at ClockTime 16.5;
- friendly animals and faces with no teeth; no violence (the tractor and the animals never touch players);
- no gambling look; nothing to buy is added;
- no free text: district edges carry no words, and every new sign is a fixed Content row written by the server;
- no romance, no crude humour, no media feed.

PolicyService descriptors Aiden declares: **none** (unchanged). No questionnaire answer changes.

## Kit Composition

Base: none. These hazards are still honoured:
- one ProcessReceipt, untouched;
- no custom chat;
- Roblox licensed-library audio only, verified in `content/assets.json` (C3);
- the store name is never renamed;
- clients only prompt.

## Retention Design

- **First 60 s:** Drop 1's beats, turned round.
  - You arrive deep in your own patch, facing the gate.
  - Plot 1 glows under the floating seed bag, the host waves at the gate, and the green and the farm show beyond.
  - One tap plants; the weigh-in happens at about 45-60 s.
- **Visible progress every 30 s:** Drop 1 and 2's ticks, plus a world that moves on its own:
  - the windmill's sails, the tractor's laps and the ducks;
  - the cart seen far down the road a minute before it arrives;
  - the balloon's lap, about 8 minutes.
- **D1 return reason:** unchanged (offline growth, the gift, rosettes, the growers' targets). New: reserved plots behind closed farm gates say "there is more here" without promising a date.
- **Weekly live-ops slot:** Saturday 16:00 UTC, unchanged. Possible rows include `Content.FairGrowers` and later district openings (one district per drop).

---

## A. THE WORLD AS THE PLAYER MEETS IT

### A1. The arrival, turned round (#17)

- GardenService still pivots the avatar to its gate's ArrivalPoint, and PatchView still sets the camera once from SpawnCameraMark. Only the marks move (B3).
- **Where:** the avatar stands on the aisle between plots 3 and 4, about 24 studs inside the gate, looking out toward the gate, yawed 12° toward plot 1's side.
- **What the camera sees:** it settles 12.5 studs behind the head at 9.1 studs up.
  - Plot 1's soil and its floating bag sit just beside the avatar: left of centre in the north row (Patches 1-3), right of centre in the south row (4-6).
  - The host waits at HostMark just inside the gate.
  - The gate, 36 studs away, frames the green, the opposite row and the countryside; no post is near the camera.
  - The only sign in view is the next plot's, and it now faces the player (B3).
- The trail from the feet to plot 1 (16 studs) and the rest of the first minute are unchanged.

### A2. Finding the stall, the stage and the records, by sight and by trail

- **From the gate front:**
  - the stall is to one side, the stage to the other, Fair Records along the north walk;
  - they are 8° or more apart in bearing from every gate front and from the spawn, each against countryside or sky;
  - the arch is hidden behind the stall from the spawn and well clear of it from every gate.
- **The trail and its targets are unchanged** (CustomerMark, ViewMark, slots). Routes are longer, so the trail shows its first 66 studs and extends as you walk.
- **The signpost** stands on the lawn near the spawn: four finger boards with pictures (seed bag → stall, scale → stage, plot → patches, rosette → records) and a short word under each (Content).
- **The stall's counter zone has a woven mat (#30).** The mat is the bubble's zone; stand on it and E works.
- **Fair Records is apart from the podium (#32):** it is 65 studs from the podium, is never in the weigh-in shot, and carries a "Players' best" sub-line. The scale display's idle title reads "Players' record".

### A3. The weigh-in shot facing east (designer #5)

The stage, the podium and the host's stage home move and turn as one rigid unit. The WeighCameraMark turns with them, so Drop 2's geometry holds (podium screen-left, every ray clear by 2 studs).

What changes in the shot:
1. **Light:** the low WSW sun is behind the camera, so the pumpkin, the display face, the plates and the host are front-lit. Today they are side-lit.
2. **Backdrop:** open low fields (stubble, plough, hedges at 3 studs or less) out to 300 studs. Beyond them stands the windmill on its stepped hill, 375 studs out at 24° right of the axis, with its sails turning, then hills in the haze. Today it is grass and the perimeter trees.
3. **Right of frame:** the growers' row (Fern, Theo, Mabel and their trolleys) at 22-31° right, below the horizon.
4. **Gone:** the Records Board, which was at the far left edge in Drop 2's capture.

The world-builder proves it with:
- the ray report from the D-12, D-4 and D-4b poses: every subject is 2 studs or more clear, including the countryside inside the cone;
- an 844x390 capture with a 12-stud pumpkin showing the platform and the whole display unobstructed, the podium at left, the growers at right, and the windmill 40 px or more right of the display's edge;
- `Lighting:GetSunDirection().X < 0`, so the west-facing stage front is sunlit;
- the experience-designer's judgement of the plates (#44) in that capture.

### A4. Countryside life by distance, and what you hear (designer #6)

| Distance from the green | What moves on its own | What you hear |
|---|---|---|
| 0-60 (the core) | people idle, wave and cheer; bunting sways; lanterns breathe; leaves drift; the cart unloads | AmbientBirds bed; AmbientCrowd at the stage (110 roll-off); CartWheels; the Restock bell and WeighOffBell (250) |
| 60-160 | four corn rows sway beside the corner patches, with a gust every 15-25 s; scarecrow hats sway; the tractor laps its field north of the patches (3 studs/s, 4 s pauses) | CountryRustle (40) on a gust; CountryGust (2D, at most every 40 s); CountryPutter (50) |
| 160-300 | the Farmstead: chimney smoke, lit windows, four cows bobbing and turning, three ducks looping the pond with ripples; a flock of seven birds circles the farm every 40-60 s | CountryMoo (70), CountryQuack (45) |
| 300-900 | the windmill's sails (one turn in 20 s); the hot-air balloon's 8-minute lap at radius 650; hills, woods, the haze | CountryCreak (60), heard only at the mill |

Sound rules (CountrysideLife):
- never two Country one-shots within 10 s of each other;
- none while a moment runs or within 2 s of it;
- each key keeps its own minimum gap;
- each plays only when the camera is inside that key's roll-off.

### A5. The quiet district edges

Each reserved plot is countryside: mown LeafyGrass, a split-rail fence or a corn ring, a closed farm gate (12 wide, where its path meets it) and a round bale. There are no words, no dates and nothing half-built.

### A6. Walk times per gate (final plan; straight lines over continuous floor, 16 studs/s; each measured route must be within 10% of these)

| From the gate front of | to the stall (CustomerMark −35, 0) | to the stage (steps' foot 35, 0) | to the podium (ViewMark 37, −19) |
|---|---|---|---|
| Patch1 (−44, −45) / Patch4 (−44, 45) | 46 studs, 2.9 s | 91, 5.7 s | 85, 5.3 s / 103, 6.5 s |
| Patch2 (0, −45) / Patch5 (0, 45) | 57, 3.6 s | 57, 3.6 s | 47, 3.0 s / 71, 4.4 s |
| Patch3 (44, −45) / Patch6 (44, 45) | 91, 5.7 s | 46, 2.9 s | 27, 1.7 s / 65, 4.1 s |

- Spawn to the farthest gate: 63 studs, 3.9 s. Stall to stage: 70 studs, 4.4 s. Drop 2's longest was 3.8 s.
- Every gate reaches the stall and the stage within 6 s.
- For later drops: plot 7/8 gates to the stall 4.3 s, to the stage 8.2 s; the stage to Festival Field 5.3 s; the stall to Market Lane 5.6 s.

---

## B. THE MASTER PLAN

### B1. Origin, ground and Terrain

- **Origin:** (0, 0, 0) is the green's centre. Terrain's top surface is y 0 everywhere outside water and hills. Every core walk surface stays a 1-stud part on top (top y 1), as today.
- **The 2048-stud `Ground.Grass` part is parked** (D), never coplanar with Terrain. `Map.Ground` keeps only its CameraPoint.
- **Terrain is built only by the recipe chunk `world/d3-12-terrain.luau`** (MODE "build" clears, then fills; MODE "clear"). It uses 4-stud cells. In order:
  1. **Base:** Grass, `FillBlock(CFrame.new(0, −8, 0), Vector3.new(2048, 16, 2048))` (x/z −1024..1024, y −16..0).
  2. **Colours:**
     - `SetMaterialColor`: Grass #7da34a, LeafyGrass #6f9a42, Ground #b39468, Mud #8b6b45, Sand #cdb878;
     - water: WaterColor #5f9fb4, WaterWaveSize 0.05, WaterWaveSpeed 4, WaterReflectance 0.4, WaterTransparency 0.5;
     - `Terrain.Decoration = false`.
  3. **Country road:** Ground, 12 wide, y −4..0, along the polyline (−62, 15) → (−200, 15) → (−240, 22) → (−280, 34) → (−320, 40) → (−344, 38) → (−420, 52) → (−520, 40) → (−640, 60) → (−900, 70) → (−1024, 72). A farm track (Ground, 8 wide) runs from (−65, −142) north to (−65, −176), and from (−80, −170) to (−36, −170).
  4. **Mown plots (LeafyGrass, y −4..0):** each district plot's Bounds footprint (B5) and the Farmstead yard (x −112..−18, z −212..−142).
  5. **Near fields:**
     - TractorField: Mud, x 6..70, z −146..−112, with Ground stripes 4 wide every 8 along x;
     - EastStubble: Sand, x 100..240, z −45..45;
     - EastPlough: Mud, x 250..330, z −60..60, with Ground stripes;
     - SouthCorn: Mud, x −60..60, z 120..200, with LeafyGrass stripes every 8 along z;
     - SouthStubble: Sand, x −160..−70, z 110..190;
     - Paddock: Grass (fenced, B4).
  6. **Middle-ring patchwork (260-560):** the d3_plan generator (B4), materials by kind (pasture Grass, meadow LeafyGrass, plough Mud, stubble Sand). Stripes only within 300 studs.
  7. **Duck pond:** an ellipse centred (−3, −157), rx 16, rz 9. Carve Air y −8..0, fill Water y −8..0 (surface y 0), and add a 2-cell Sand bank ring (y −4..0).
  8. **Hills (stepped terraces, each tier 8 studs or more so it cannot be jumped):**
     - Windmill hill, centre (360, 155): tier 1 140x112, y 0..8; tier 2 100x80, y 8..16; tier 3 60x48, y 16..24 (LeafyGrass cap).
     - Far ring: 30 hills at radius 600-860, footprints 130-210 x 90-160, heights 26-58 (×1.15 where east), 3-5 tiers, Grass with LeafyGrass caps.
     - Low ring: up to 9 hills at 400-520, 9-16 tall, 3 tiers.
     - No hill inside a district, the road corridor, or within 300 studs in the weigh-in cone.
- **Measured budget:** Terrain is about 1.05 M base cells plus hills. It costs no parts.

### B2. The core: the green and each landmark

Each moved piece is placed by one rigid transform: `M = CFrame.lookAt(new, new + newLook) * CFrame.lookAt(old, old + oldLook):Inverse()`, then `piece:PivotTo(M * piece:GetPivot())`. Every child mark moves with it.

| Piece (folder) | Reference, Drop 2 (point, look) | Drop 3 (point, look) | Yaw | Footprint Drop 3 (x, z) |
|---|---|---|---|---|
| Stage unit: `Hub.WeighStage` + `Hub.Podium` + the Host's home | deck front centre (0, 0, 11), −Z | (38, 0, 0), −X | +90° (p′ = (z + 27, y, −x)) | x 36..60, z −28..10 (steps x 36..38; deck 38..52, z −10..10; ScaleBase 52..60; podium x 45..51, z −28..−10) |
| `Hub.SeedStall` (with the Keeper's home) | counter front (0, 0, −14), +Z | (−38, 0, 0), +X | +90° (p′ = (z − 24, y, −x)) | x −46..−38, z −8..8 |
| `Hub.RecordsBoard` | board front plane (22, 0, 0), −X | (−22, 0, −45), +Z | +90° (p′ = (z − 22, y, −23 − x)) | x −29..−15, z −47..−45 |

Resulting marks:

| Mark | Position | Facing / note |
|---|---|---|
| ScalePlatform | (46, 3.5, 0) | — |
| ScaleDisplay | (52.5, 20, 0) | its face looks −X |
| WeighCameraMark | (19, 14, 0) | looks +X |
| PodiumMark | (42.5, 1.1, −12) | — |
| ViewMark | (37, 1.1, −19) | — |
| Host root | (42.3, 6.19, 8) | faces −X |
| CustomerMark | (−35, 1.1, 0) | faces −X |
| Keeper root | (−41.5, 4.19, 0) | faces +X |

New and re-placed Hub pieces (every new part is Anchored; the floors are CanCollide; the rest of the decor is inert):

| Piece | Kind | Position (centre unless noted) | Size / notes |
|---|---|---|---|
| `Hub.GreenFloor` | Part #c9a46a | (0, 0.5, 0) | 76 x 1 x 76 (replaces PlazaFloor and PlazaBorder) |
| `Hub.Lawn_1..4` | Parts, alternating #84ab4f / #779c45 | x −16.5, −5.5, 5.5, 16.5; y 1.1; z 0 | 11 x 0.2 x 44 each, CanCollide/CanQuery false (overlay like v1's PlazaBorder) |
| `Hub.WestYard` | Part #c9a46a | (−48.5, 0.5, 3.5) | 27 x 1 x 35 (x −62..−35, z −14..21): the stall, its back and the cart stop |
| `Hub.StageYard` | Part #c9a46a | (50.5, 0.5, 0) | 31 x 1 x 82 (x 35..66, z −41..41) |
| `Hub.SeedStall.StallMat` | union (to author, 0.5 grid, woven straw #d9b95f / #c9a45a) | (−32.5, 1.1, 0) | 9 x 0.2 x 12 (x −37..−28, z −6..6), inert: the bubble's 10-stud zone, inside ShopPrompt's 15 (#30) |
| `Hub.SpawnLocation` | v1 spawn, moved in place | (0, 1.5, 0) | yaw −90°, LookVector +X (the stage); `dot(look, toPlatform) > 0` |
| `Hub.Signpost` | Post union + `Board_Stall`, `Board_Stage`, `Board_Patches`, `Board_Records` (single-colour Parts, each with `FrontGui`/`BackGui` holding `Picture` + `WordLabel`) | base (15, 1, 6) | Signpost.json concept, 6 x 9 x 6. Boards turned to their targets' bearings. It is the one lawn piece over 3.5 studs (a slim finger post): exempt from the landmark-separation rule, but 4+ studs from every walk line. |
| `Hub.Decor.HayBaleStack_01..04` | moved | (6, 1, −15), (−6, 1, −15), (6, 1, 15), (−6, 1, 15) | lawn benches, 3.25 tall |
| `Hub.Decor.LanternPost_01..06` | moved | (35, 1, −35), (−35, 1, −35), (35, 1, 35), (−35, 1, 35), (−33, 1, −11), (−33, 1, 11) | PointLights unchanged |
| `Hub.Decor.Scarecrow` | moved | (−58, 1, −11) | yaw 0 (faces +X) |
| `Hub.Decor.CornStalks_01/02` | moved | (−49, 1, −10), (−49, 1, 10) | — |
| `Hub.Decor.BuntingLine_North` / `_South` | new unions (0.5 grid; rope, pennants, 4 poles in one union; inert; tag SeasonalDecor) | rope along z −38.5 / 38.5 from x −66 to 66; poles at x −66, −22, 22, 66 | pennant tips at y 15 (14 above the walk), rope y 17..17.5; FairLife sways them (name prefix "BuntingLine") |
| `Hub.LeafSource` | moved, resized | (0, 30, 0) | 70 x 0.5 x 70 |
| `Hub.People` homes (feet y 1 unless on the deck) | moved | Host and Keeper as above; Fairgoer1 Fern (54, 1, 18), Fairgoer2 Theo (58.5, 1, 18), Fairgoer3 Mabel (63, 1, 18), all facing −X, Home "GrowerRow"; Fairgoer4 (−14, 1, −40), facing the board, Home "Board" | `Home` is documentation (FairLife's home is the pivot) |
| `Hub.GrowerTrolleys.Trolley1..3` | moved | pivots (54, 1, 21), (58.5, 1, 21), (63, 1, 21), yaw 0 (cart long axis along x) | each 3.0 from its grower; each ShowPumpkin turned to face −X |
| `Hub.CameraPoint` | re-aimed | (−60, 40, −70) looking at (0, 4, 0) | FOV 70 |

Floors chain with 3-stud overlaps: GreenFloor ↔ WestYard (x −38..−35), ↔ StageYard (x 35..38), ↔ the walks (z ±35..±38); StageYard ↔ the walks (z ±38..±41). Every trail route stays on y-1 floor.

`Map.FairPaths`:

| Piece | Position | Notes |
|---|---|---|
| `NorthWalk` / `SouthWalk` | (−8, 0.5, −41.5) / (−8, 0.5, 41.5), 208 x 1 x 13 | x −112..96, z −48..−35 / 35..48 |
| `FestivalPath` / `GlasshousePath` | (90, 0.5, −53) / (90, 0.5, 53), 8 x 1 x 16 | from the walks' east ends to the district gates |
| `FairArch` | base centre (−200, 0, 15), yaw +90° (its front, model −Z, faces the road to the west) | FairArch.json: 7 unions, opening 16 x 12; Posts CanCollide true, the rest false; `SignBoard.SignGui.TitleLabel` written by the server (Text.ArchTitle) |
| `SeedCart` | parked at Waypoint01, facing Waypoint02 | B6 |
| `CartRoute` (new folder) | B6 | the old route is parked |
| `LeafSourceWest` / `LeafSourceEast` | (0, 28, −42) / (0, 28, 42), 120 x 0.5 x 12 | over the north and south walks; names kept, because FairLife reads these paths |
| `CameraPoint` | (−150, 30, 60) looking at (−100, 2, 15) | — |

### B3. The two patch rows, the Drop 3 gate and the marks

**Patch moves (rigid, yaw −90° for all six).** The reference is the gate centre on the ground (y 0), looking outward.

| Patch | Drop 2 gate (point, look) | Drop 3 gate (point, look) | Footprint |
|---|---|---|---|
| Patch1 | (−36, 0, −40), +X | (−44, 0, −48), +Z | x −63..−25, z −98..−48 |
| Patch2 | (−36, 0, 0), +X | (0, 0, −48), +Z | x −19..19 |
| Patch3 | (−36, 0, 40), +X | (44, 0, −48), +Z | x 25..63 |
| Patch4 | (36, 0, −40), −X | (−44, 0, 48), −Z | x −63..−25, z 48..98 |
| Patch5 | (36, 0, 0), −X | (0, 0, 48), −Z | x −19..19 |
| Patch6 | (36, 0, 40), −X | (44, 0, 48), −Z | x 25..63 |

- Slots, soil, PromptAnchors, Aisle (it still overhangs 3 studs onto the walk), FreeDecor, hay and corn move rigidly.
- Patches 1-3 are west-built and Patches 4-6 east-built (mirrored). In both rows, slots 1, 3 and 5 lie on the east side of the aisle. Looking out of the gate, plot 1 is on the left in the north row and on the right in the south row (designer #4).
- **Patch frame for every rule below:** origin at the gate centre (y 0); −Z_local is out through the gate; +X_local is right when looking out; z_b = studs into the patch. s1 = −1 for Patches 1-3 (plot 1 left) and +1 for Patches 4-6.
- Slot centres (local): 1 (11·s1, 8), 2 (−11·s1, 8), 3 (11·s1, 24), 4 (−11·s1, 24), 5 (11·s1, 40).

**Re-placed children (absolute target = new gate frame × local pose; recorded for undo, D):**

| Instance | Local position (x, y, z_b) | Look |
|---|---|---|
| `Gate.ArrivalPoint` | (0, 4, 24) | out through the gate, yawed 12° toward plot 1's side: (s1·sin12°, 0, −cos12°) |
| `Gate.SpawnCameraMark` | (−2.50·s1, 9.14, 35.75) | L = (s1·sin12°·cos16°, −sin16°, −cos12°·cos16°): 12.5 studs behind the head at (0, 5.69, 24), pitched 16° down |
| `Gate.HostMark` | (−4.5·s1, 1.1, 3) | flat, toward the ArrivalPoint |
| `Gate.OwnerSign` | (0, 17, 0.5) | faces outward, as today (SignGui face unchanged) |
| `Gate.RibbonRail` | RailBoard (0, 19, 0.5); Rope top y 20.5 | RailFront outward, RailBack inward (decision 9's faces) |
| `Decor.LanternPost_01/02` | (±8.5, 1, −1.5) (on the walk, beside each post) | out of the patch (#13) |
| `SlotK.PriceSign` + `PriceSignStakes` | slot 2 (−7·s1, 3.5, 12); slot 3 (8·s1, 3.5, 29); slot 4 (−8·s1, 3.5, 29); slot 5 (7·s1, 3.5, 36); stakes the same at y 1.5 | Front looks at the ArrivalPoint: dot ≥ 0.7, 3 studs or more from its PromptAnchor. A player inside the patch sees the next plot's sign, never its blank back. |

**The Drop 3 gate (replaces `Gate.GateArch`, #17/#21):**
- `Gate.GatePosts` (new union, 1-stud grid, wood #8a5a35 / #6e4527, collidable, CollisionFidelity Box): two posts 1 x 16 x 1 at local x ±6.5, z_b 0..1, y 0..16. The posts' inner faces are 12 apart (the opening).
- `Gate.GateLintel` (new union, dark wood with a fair-red trim on the outer face; CanCollide, CanQuery and CanTouch all false): x −7..7, y 15..16, z_b 0..1. Its underside is at y 15, 14 studs above the aisle top, above a walking player's camera (#21).
- The OwnerSign sits on the lintel (y 16..18) and the rail on the sign (y 18..20.5). Nothing hangs lower than 14 studs over the opening.

**Fences (replace the one `FenceRun` union, #23):** five unions per patch, each a straight run (posts every 7 studs, rails at y 1..2 and 3..4, 4.25 tall), CanCollide true, CollisionFidelity Box:

| Run | Local extent |
|---|---|
| `FenceRun_Back` | x −19..19, z_b 49..50 |
| `FenceRun_Left` / `FenceRun_Right` | x −19..−18 / 18..19, z_b 0..50 |
| `FenceRun_FrontLeft` / `FenceRun_FrontRight` | x −18..−7 / 7..18, z_b 0..1 |

**Hedge strips:** `Patches.HedgeStrip_12`, `_23`, `_45`, `_56`: Hedgerow.json unions, 3 x 3 x 50, centred in each 6-stud gap (x −22, 22; z −73 and 73), CanCollide true, Box.

### B4. The countryside rings and the Farmstead hero set

New `Map.Countryside` holds `Near`, `Middle` and `Far` folders. Every piece is a voxel union built from `T-Interactive/shared-assets/voxel/models/giant-pumpkin/concepts/*.json` with VoxelBuilder union mode, one union per named part, SmoothPlastic, and Neon only for windows, lanterns and the burner. Defaults:
- Near and core: RenderFidelity Precise. Middle and Far: Automatic.
- CollisionFidelity Box everywhere.
- Each union under 10,000 triangles.
- Scenery is CanCollide false except buildings, fences and gates.

**Near (to ~260):**

| Piece | Model (parts) | Position (base centre), yaw | Notes |
|---|---|---|---|
| Barn | Barn (5) | (−80, 0, −180), 180° | front faces the fair |
| Silo | Silo (3) | (−60, 0, −192) | the tallest farm piece (26) |
| Farmhouse | Farmhouse (5) | (−36, 0, −166), 180° | lit windows (Neon, no light); ChimneySmoke at the chimney top |
| Yard and paddock fences | SplitRailFence runs (7) | yard x −112..−18, z −212..−142, with a 12-wide gap at x −65 on the south side; paddock x −170..−112, z −205..−135 | CanCollide true |
| Cows ×4 | Cow (3 each) | (−160, 0, −190), (−148, 0, −172), (−130, 0, −186), (−138, 0, −150) | CountryMover "Cow" |
| Ducks ×3 | Duck (1 each) | on DuckLoop | CountryMover "Duck", Route "DuckLoop" |
| Reeds ×2 | Reeds (1 each) | (−20, 0, −150), (14, 0, −158) | — |
| Tractor + HayTrailer | one Model: Tractor (3) + HayTrailer (2) | on TractorRoute | CountryMover "Tractor", Route "TractorRoute"; CartDust on its wheels |
| Scarecrows ×2 | Scarecrow (3 each) | (−150, 0, 130), (40, 0, 160), facing the fair | CountryMover "Scarecrow" (hat sway) |
| Tree belts (the 24 v1 AutumnTrees, moved from Perimeter) | 2 parts each | North belt: 10 trees at x −60..62 every ~13.5, alternating z −104 / −108. South belt: the same at z 104 / 108. Road copse: (−72, 0, −6), (−84, 0, 2), (−76, 0, 30), (−90, 0, 36). | tags kept (SeasonalDecor) |
| New AutumnTrees ×10 | AutumnTree (2) | (−40, 0, 140), (−12, 0, 156), (66, 0, 172), (−130, 0, 160), (−190, 0, 110), (−200, 0, −70), (−160, 0, −110), (60, 0, −200), (120, 0, −210), (−20, 0, −230); Orange/Red/Gold | SeasonalDecor |
| PumpkinPiles ×6 (v1, moved) | 1 each | (80, 0, −62), (100, 0, −62), (80, 0, 62), (100, 0, 62), (−192, 0, 0), (−192, 0, 30) | beside the district gates and the arch |
| Poplar rows ×6 | Poplar trunks + canopies merged per row of 4 (2 each) | 11 studs either side of the road centre: two rows x −118..−70 (z 4, z 26); four rows every 16 studs along the road from x −210 to −330 | none inside a district Bounds |
| Hedgerow runs ×16 | Hedgerow (1 each) | near field edges (generator, below) | 3 tall |
| Field fences ×6 | SplitRailFence (1 each) | TractorField south edge, SouthCorn, EastStubble edges | 3 tall |
| Corn rows ×4 | CornRow, 5 segments in one union each | `Corn_W1` x −66, z −95..−55; `Corn_W2` x −66, z 55..95; `Corn_E1` x 66, z −95..−55; `Corn_E2` x 66, z 55..95 | CountryMover "Corn" |
| Pumpkin rows ×2 | PumpkinRow, 3 segments (1 each) | x −60..−36 at z −16 and at z 23 | static |
| Round bales ×5 groups | HayBaleRound ×3 merged (1 each) | (130, 0, −20), (170, 0, 25), (210, 0, −15), (−100, 0, 140), (30, 0, 210) | 3 tall, allowed in the cone |
| LeafSourceNorthBelt / SouthBelt | inert Parts | (0, 26, −106) / (0, 26, 106), 140 x 0.5 x 14 | DriftLeaves, attached by CountrysideLife |
| Routes | `Near.Routes.TractorRoute` (holder (6, 0.5, −116)): W01 (12, 0, −116), W02 (64, 0, −116), out and back. `DuckLoop` (holder (−3, 0.5, −157)): 6 points on an ellipse rx 12, rz 6 at y −0.25, Loop = true. `BirdLoop` (holder (−60, 50, −180)): (−180, 50, −140), (−90, 58, −220), (20, 54, −240), (60, 48, −200), (20, 46, −160), (−90, 50, −150), Loop = true. | Each route is one inert 1x1x1 holder Part holding Attachments W01..Wnn with number attribute `RouteIndex`. Positions come from the world; code holds none. |
| Countryside CameraPoint | Part | (0, 120, 260) looking at (0, 0, −100) | — |

**Middle (260-560):**
- `Windmill` (6): base (360, 24, 155) on its hill, yaw 65.5° so the sails face the stage.
  - CountryMover "Sails".
  - The Sails union's PivotOffset is set at the Hub (model-local (0, 23.5, −4.5)).
- Generated, from `tools/board-drop3/d3_plan.py` updated to `plan_a_final()` (seed 7) with this document's core, districts, road, Farmstead, TractorField, pond and cones as keep-outs, exported to `world/d3-plan.json`:
  - copses and the woodland edge (about 540-600) merged into 12 sector unions × (Trunks, Canopies) = 24 parts;
  - hedges merged into 8 sector unions;
  - far bales and scarecrows merged into 4 sector unions.

**Far (560-1024):**
- Pine and copse crowns on some hill crests: 8 unions.
- `HotAirBalloon` (4 unions) at ScaleTo 1.6: CountryMover "Balloon" on `Far.Routes.BalloonLap`, a holder plus 8 Attachments on a circle of radius 650 round the origin at y 150, Loop = true. Never over the fair.
- `Boundary_North/South/East/West`: invisible walls at ±600 (1200 x 80 x 4, Transparency 1, CanCollide true, CanQuery and CanTouch false), inside the hill ring, so nobody walks off the Terrain's edge.

### B5. The four reserved districts, the conventions and the keep-clear zones

| District (`Workspace.Map.<Name>`) | Bounds box (x, z; y 0..60) | Connection (position, look) | Path that reaches it | Quiet edge (`Edge` folder) |
|---|---|---|---|---|
| `MorePatches.Plot7` | x −107..−69, z −98..−48 | (−88, 1.1, −45), −Z | NorthWalk (x to −112) | FarmGate (2) at the gate line z −48, split-rail runs (3), a bale (1). Mown. A later Patch7 is a clone of Patch1 with the B3 frame at gate (−88, 0, −48). |
| `MorePatches.Plot8` | x −107..−69, z 48..98 | (−88, 1.1, 45), +Z | SouthWalk | the same; a later Patch8 clones Patch4 at (−88, 0, 48) |
| `MarketLane` | x −190..−124, z −30..60 (plots z −30..2 and 28..60; the road between) | (−124, 0.1, 15), −X | the country road from the West Yard | split-rail runs along both plots' road sides (2), bale groups (2), mown. No gate: the road runs past. |
| `FestivalField` | x 78..208, z −186..−58 | (90, 1.1, −58), −Z | FestivalPath off the north walk's east end | FarmGate (2), a corn ring (4 CornRow unions, 5.5 tall), bales (1), mown |
| `GlasshouseGarden` | x 78..178, z 58..150 | (90, 1.1, 58), +Z | GlasshousePath off the south walk's east end | FarmGate (2), split-rail runs (4), low hedges (2), mown |

Conventions:
- **Folders:** the core stays in `Map.Hub`, `Map.Patches` and `Map.FairPaths` (FairPaths holds the walks, district paths, arch, cart and route). The countryside is `Map.Countryside.{Near, Middle, Far}`. There is one `Map.<District>` folder per district.
- **Each district** holds `Bounds` (an invisible inert Part: the build volume), `Connection` (an inert 2 x 0.2 x 2 Part whose LookVector points into the district) and `Edge`.
  - Folder attributes: `District: string`, `Status: string` = "Reserved" (later "Open") and `PartSlice: number` = 75. Nothing reads them yet; tests do.
  - A later drop builds inside Bounds, joins at Connection, removes Edge, and moves nothing outside.
- **New landmarks go in districts.** The core keeps the stall, the stage with the podium, and the records.
- **Reserved names under `Workspace.Map`:** StageService finds `ScalePlatform`, `ScaleDisplay`, `BoardFace` and `SeedStall` by recursive name search, so no other instance may carry these names. The same holds for `CustomerMark`, `ViewMark`, `PodiumMark`, `WeighCameraMark`, `CartRoute` and `CartStop`.
- **Part slices:** 75 per district, from the reserve (B8). A district that needs more takes from Middle scenery, never from the core.

Keep-clear zones (Test 4 measures every one):
1. **The weigh-in cone:** from WeighCameraMark (19, 14, 0) looking +X, ±35°. Within 300 studs, nothing stands taller than 8 studs above the ground except the stage unit and the growers' row. Beyond 300, only backdrop (hills, woods, the windmill, the balloon).
2. **Arrival views:** inside each SpawnCameraMark's 844x390 frame and within 150 studs, no district Bounds and no hero building.
3. **Walks:** NPCs, trolleys and decor taller than 1 stud stand 4 studs or more from every trail route (gate fronts and ArrivalPoints to CustomerMark, the steps' foot and ViewMark; the spawn to each gate front; stall↔stage). Landmarks stand 6 studs or more from every gate→stall and gate→stage line.
4. **Landmarks:** 20 studs or more of open floor between the stall, the stage unit, the Records Board and the arch. The lawn holds nothing over 3.5 studs except the Signpost.
5. **Districts:** inside Bounds there is only Edge, Bounds and Connection. Scenery keeps out.
6. **The road:** no tree within 9 studs of the road's centre line. The cart sweep clears everything but floors.

### B6. The seed cart's route on the country road (designer #3)

- **The old `FairPaths.CartRoute` is parked. The new folder holds 8 inert 1-stud Parts with RouteIndex 1-8:**

  | RouteIndex | Name | Position |
  |---|---|---|
  | 1 | Waypoint01 (the visible start; the cart fades in here) | (−344, 0, 38) |
  | 2 | Waypoint02 | (−320, 0, 40) |
  | 3 | Waypoint03 | (−280, 0, 34) |
  | 4 | Waypoint04 | (−240, 0, 22) |
  | 5 | Waypoint05 (under the arch) | (−200, 0, 15) |
  | 6 | Waypoint06 | (−70, 0, 15) |
  | 7 | Waypoint07 (the West Yard's edge) | (−62, 1, 15) |
  | 8 | CartStop | (−46, 1, 15) |

- **Length 301 studs.** ApproachSeconds stays 60, so the cart trots at 5.0 studs/s. LeaveSeconds goes 30 → 60, so it leaves at the same 5.0. At the stop it heads +X:
  - its body covers x −52..−40, z 12.5..17.5 (4.5 studs from the stall's south wall);
  - the pony's nose reaches (−35, 15), 15 studs from the CustomerMark, outside the bubble zone.
- The straight 130-stud run down the road passes Market Lane, so the cart reads from the green as it comes through the arch. It is under the arch about 29 s before it arrives.
- **The busy window** becomes arrival −60 s to +68 s. The call is at +90 s and the previous ceremony ends at −142.6 s, so it never meets the bell or the ceremony (Drop 2 A1 holds). No boot assert reads Cart.*.
- **No code change for the waypoint count.** SeedCart already sorts any number of RouteIndex parts, and it reads 3D positions, so the 1-stud step at the yard is a slope.

### B7. Lighting (designer #1)

- **Keep:** ClockTime 16.5, Brightness 2.2, GeographicLatitude 35, Ambient #7a6a58, OutdoorAmbient #b49c80, ColorShift_Top #ffcf99, EnvironmentDiffuseScale 0.6, EnvironmentSpecularScale 0.2, GlobalShadows true. Sky, SunRays and WarmGrade are unchanged.
- **FogStart 300 and FogEnd 900 stay, documented as inert** while an Atmosphere exists.
- **`Lighting.Atmosphere`:**

  | Property | Today | Drop 3 |
  |---|---|---|
  | Density | 0.28 | 0.35 |
  | Offset | 0.1 | 0.25 |
  | Haze | 1.2 | 1.8 |
  | Glare | 0.15 | 0.2 |
  | Color | #f4d6ad | unchanged |
  | Decay | #d9935a | unchanged |

  The swap writes the Drop 3 values; undo restores today's.
- **Proof (world-builder, 844x390 captures):**
  - Patch1's arrival (from SpawnCameraMark) and Patch4's;
  - two edge views: (0, 6, −100) looking north at the Farmstead, and (−60, 6, 15) looking west down the road through the arch;
  - the 128-stud zoom from above the green toward the west and toward the east.
  - Pass: hills at 550-850 read as soft shapes, full haze by about 860, and no plane edge, Terrain edge or void in any frame.
  - On weak phones Roblox may shorten its draw distance. The haze must hide that too, and nothing a player needs stands beyond 300 studs.

### B8. Part Budget, phone budget and streaming

| Folder | Planned | Cap | Notes |
|---|---|---|---|
| Hub (Drop 2 actual 170) | 181 | 185 | floors 7, spawn 1, stall 8 + mat 1, WeighStage 8, Podium 16, Records 2, People 104, trolleys 6, Decor 21 (lanterns 12, hay 4, scarecrow 1, corn 2, bunting 2), LeafSource 1, CameraPoint 1, Signpost 5 |
| Patches (235) | 269 | 270 | per patch 44 (Aisle 1, fence runs 5, gate 8, slots 18, decor 7, FreeDecor 5) × 6, hedge strips 4, CameraPoint 1 |
| FairPaths (22) | 32 | 35 | walks 2, district paths 2, cart 10, route 8, leaf sources 2, arch 7, CameraPoint 1 |
| Ground (2) | 1 | 1 | CameraPoint (Grass parked) |
| Perimeter (55) | 0 | 0 | folder parked; its 24 trees and 6 piles move to Near |
| Countryside.Near | 173 | 230 | hero 42, scarecrows 6, trees 54 reused + 20 new, poplar rows 12, hedges 16, fences 6, corn and pumpkin rows 6, bales 5, leaf sources 2, route holders 3, CameraPoint 1 |
| Countryside.Middle | 42 | 70 | windmill 6, copse sectors 24, hedge sectors 8, furniture sectors 4 |
| Countryside.Far | 17 | 30 | crowns 8, balloon 4 + route 1, boundary 4 |
| MorePatches | 16 | 16 | 2 × (Bounds, Connection, Edge 6) |
| MarketLane | 6 | 8 | |
| FestivalField | 9 | 12 | |
| GlasshouseGarden | 10 | 12 | |
| **Total static under Map** | **756** | **880** | hard limit 1,200 |
| Reserve for later districts | — | 320 | 4 × 75 + 20 spare |
| Runtime, server | ≤ 186 | | unchanged |
| Client-local | ≤ 100 | | Drop 2's 90 + 7 birds + 3 spare |

Phone budget:
- **Lights:** PointLights stay 18; everything new glows by Neon only.
- **Continuous emitters:** 60/s or fewer. Leaves 5×2, halos 20, show 10, cart 6, chimney 2, ripples 3, tractor dust 6 = 57.
- **Per-frame movers:** bubble 1, camera 1, proxies 5, bunting 2, cart 1, and at most 12 countryside movers (sails and balloon always, plus up to 10 near movers within 300 studs) = 22, under Drop 1's 30.

StreamingEnabled stays **off** for 6 players and up to 1,200 parts plus Terrain.
- **Re-decide when** the static count would pass 1,200, the Terrain grows past ±1024, or a district adds an interior.
- **Turning it on would mean:**
  - ModelStreamingMode Persistent on Hub.Podium, Hub.People, Hub.SeedStall, Hub.WeighStage, Hub.RecordsBoard, FairPaths.SeedCart and CartRoute, every Patch's Gate, and the movers with their routes;
  - client scripts waiting for `Workspace.PersistentLoaded`;
  - StreamingMinRadius of 256 or more, so the trail's pathfinding always sees the core.

---

## C. WHAT MOVES

### C1. Every world mark and attribute scripts read

| Mark / attribute (reader) | Drop 2 | Drop 3 rule |
|---|---|---|
| `Hub.WeighStage.WeighCameraMark` (WeighIn) | (0, 14, −8), look +Z | moves with the stage unit: (19, 14, 0), look +X |
| `Hub.Podium.ViewMark` (Podium, Hud trail, ContestCard distance) | (19, 1.1, 10) | moves with the unit: (37, 1.1, −19) |
| `Hub.Podium.PodiumMark` (FairLife) | (12, 1.1, 15.5) | moves with the unit: (42.5, 1.1, −12) |
| `Hub.SeedStall.CustomerMark` (ClientState, ActionBubble, Stall, Trail) | (0, 1.1, −11) | moves with the stall: (−35, 1.1, 0) |
| `Hub.WeighStage.ScalePlatform`, `ScaleDisplay`, `RecordsBoard.BoardFace`, `SeedStall.StallSign`, `SeedStall.Counter` (StageService, SeedCart, FairLife) | — | move with their pieces; names reserved (B5) |
| `PatchN.Gate.ArrivalPoint`, `SpawnCameraMark`, `HostMark` ×6 = 18 (GardenService, PatchView, FairLife) | Drop 1 v2-03 poses | new placement by the B3 rule, per row |
| `FairPaths.CartRoute.*` + `RouteIndex` (SeedCart) | 7 parts on WestPath | new folder, 8 parts (B6); the old one parked |
| `FairSfxSpot1..6` (Sfx) | runtime attachments on Workspace.Terrain on each client | not a world mark; no change |
| `PromptAnchor` ×30, `PriceSign` ×24 (GardenService, PatchView, ActionBubble) | — | anchors move with the patch; signs re-aimed (B3) |
| CameraPoints | 5 | Ground, FairPaths, Hub and Patches re-aimed (B2, B4); Perimeter's parked; new: Countryside, MarketLane, MorePatches, FestivalField, GlasshouseGarden → 9 |
| `Hub.LeafSource`, `FairPaths.LeafSourceWest/East` (FairLife) | over the plaza and the two paths | re-placed (B2), paths kept |
| NPC homes (FairLife: home = pivot at init); `Home` attribute | B2 table | re-placed; Home strings updated (documentation only) |
| `GrowerIndex` on Fairgoer1-3 and Trolley1-3 (FairLife, Podium) | 1-3 | unchanged; pieces re-placed (B2) |
| `RailBoard` faces (GardenService writes; PlotSigns pops) | on the arch lintel | re-placed on the OwnerSign; faces unchanged |

Rule for code: no script holds an absolute world position, and none is added. CountrysideLife reads routes from Attachments and movers by tag.

### C2. Tags

| Tag | ClassName | Zone | Count Drop 3 | Attributes | Purpose | Set by |
|---|---|---|---|---|---|---|
| Patch | Model | Patches | 6 | PatchIndex 1..6; OwnerUserId (server) | patch lookup | world-builder (unchanged) |
| PatchSlot | Model | Patches | 30 | PatchIndex, SlotIndex | slot lookup | unchanged |
| FreePatchDecor | Model | Patches | 6 | PatchIndex | free-patch decor | unchanged |
| FairNpc | Model | Hub | 6 | Role; Home "Stage", "Stall", "GrowerRow" ×3, "Board"; GrowerIndex on 3 | FairLife | world-builder |
| GrowerPumpkin | Model | Hub | 3 | GrowerIndex 1..3 | Podium | unchanged |
| SeasonalDecor | Model or Union | Hub 15, Patches 30, Countryside.Near 30 (moved from Perimeter) + every new autumn piece | 75 + new, about 108 (the world-builder reports the exact number; the playtester uses it) | none | the seasonal inventory | world-builder |
| CameraPoint | Part | one per zone, as listed in C1 | 9 | ZoneName, FieldOfView, LookAt | builder views | world-builder |
| **CountryMover (new)** | Model | Countryside, Middle, Far | 15: Sails 1, Tractor 1, Duck 3, Cow 4, Corn 4, Scarecrow 2, Balloon 1 | `MoverKind: string`; `Route: string` (Tractor, Duck, Balloon) | CountrysideLife | world-builder |

No tag ever sits on an instance under ServerStorage. GardenService asserts if two Models tagged Patch share a PatchIndex, and GetTagged also sees ServerStorage. The swap strips tags into attributes (D).

### C3. The Balance distance retune

| Key | Today | Drop 3 | Why |
|---|---|---|---|
| Garden.ReachStuds | 16 | 16 | patch-local |
| Visual.TagMaxDistance | 150 | 150 | from the green every slot is within 105; the far row hides past 150 |
| Contest.RailInViewStuds | 60 | 60 | the arrival camera is 37 from its own rail |
| Contest.CardMiniPodiumBeyondStuds | 60 | 60 | most plots are 50-125 from ViewMark; the card's mini podium shows there |
| Tags.CompactBeyondStuds | 60 | 60 | the opposite row (96-150 away) shows compact tags |
| Npc.WatchRadiusStuds | 45 | 45 | the growers (20 from the scale) and the host watch; fairgoers on the green don't |
| Npc.NameDisplayStuds | 40 | **50** | the growers are 41-46 from ViewMark and the host 43 from the green's centre; names stay readable at the podium |
| Stall.OpenStuds | 10 | 10 | the mat marks this zone (#30) |
| `SeedStall.Counter.ShopPrompt.MaxActivationDistance` (world property) | 15 | 15 | covers the whole mat; the spawn is now 39 away |
| Ui.PromptDistanceStuds | 12 | 12 | patch-local |
| Trail.DotSpacingStuds / MaxDots / RecomputeStuds / RecomputeSeconds / ArriveStuds | 4 / 16 / 6 / 2 / 8 | unchanged | the longest walk is 91; the 66 studs of dots extend as you walk; no new client-local parts |
| Sfx.SpotRollOffMaxStuds | 90 | **110** | every gate (100-102 from the scale) hears the crowd faintly; also the default for claps, hops and cart wheels |
| Sfx.BellRollOffMaxStuds | 250 | 250 | the farthest patch corner is 140 from the stall and the podium |
| Visual.FlightArcStuds | 10 | 10 | now the minimum arc |
| **Visual.FlightArcPerStud (new)** | — | 0.14 | arc = clamp(0.14 × horizontal span, 10, 20): 57-stud flights keep 10; the farthest (124) gets 17.4; the landing stays a lob (designer #2) |
| **Visual.FlightArcMaxStuds (new)** | — | 20 | cap |
| Visual.FlightSeconds | 0.6 | 0.6 | the A2 landing beat |
| Motion.EaseCamSeconds | 0.6 | 0.6 | The camera must be in place at the 0.6 s landing. The longest swoop grows about 20% (96 → 115 studs), so it still reads as a move. If the before/after capture or fresh eyes calls it a cut, change this one row to 0.75. |
| Cart.ApproachSeconds | 60 | 60 | 301-stud route, 5.0 studs/s |
| Cart.LeaveSeconds | 30 | **60** | 5.0 studs/s home; busy window −60..+68 s |
| Cart.UnloadSeconds / FadeSeconds | 8 / 0.5 | unchanged | |
| Sfx.GrowStepHearStuds / RipeHearStuds / LanternHearStuds | 30 / 60 / 30 | unchanged | local |

New Balance rows (every one is read by CountrysideLife, Sfx or StageService):

| Key | Type | Default | Read by | Why |
|---|---|---|---|---|
| Sfx.GroupVolumes.Country | number | 0.5 | Sfx | under Ambience 0.6 |
| Country.AnimateWithinStuds | number | 300 | CountrysideLife | near movers animate only this close to the camera |
| Country.MaxNearMovers | number | 10 | CountrysideLife | nearest first; sails and balloon always run |
| Country.SailTurnSeconds | number | 20 | CountrysideLife | one turn |
| Country.TractorStudsPerSecond / TractorPauseSeconds | number | 3 / 4 | CountrysideLife | headland laps |
| Country.DuckStudsPerSecond | number | 1 | CountrysideLife | |
| Country.CowBobSeconds / CowBobEverySeconds / CowHeadDegrees | number / {number} / number | 1.2 / {6, 9} / 25 | CountrysideLife | grazing |
| Country.CowTurnDegrees / CowTurnEverySeconds | number / {number} | 30 / {30, 60} | CountrysideLife | |
| Country.CornSwayDegrees / GustSwayDegrees / GustEverySeconds | number / number / {number} | 2 / 5 / {15, 25} | CountrysideLife | wind |
| Country.ScarecrowSwayDegrees | number | 3 | CountrysideLife | |
| Country.BalloonLapSeconds | number | 480 | CountrysideLife | |
| Country.BirdCount / BirdStudsPerSecond / BirdPauseSeconds / BirdFlapHz | number / number / {number} / number | 7 / 12 / {40, 60} / 1.5 | CountrysideLife | under 3 Hz |
| Country.OneShotGapSeconds / MomentQuietSeconds | number | 10 / 2 | CountrysideLife | sound rules (A4) |
| Country.MooHearStuds / QuackHearStuds / RustleHearStuds / CreakHearStuds / PutterHearStuds | number | 70 / 45 / 40 / 60 / 50 | CountrysideLife | roll-off and gating |
| Country.MooMinGapSeconds / QuackMinGapSeconds / RustleMinGapSeconds / GustMinGapSeconds / CreakMinGapSeconds / PutterMinGapSeconds | number | 30 / 20 / 15 / 40 / 25 / 30 | CountrysideLife | |
| Audio.CountryMoo / CountryQuack / CountryRustle / CountryGust / CountryCreak / CountryPutter | AudioRow | id: the Game Master's pick; volume 0.25 / 0.2 / 0.2 / 0.12 / 0.18 / 0.18; speed 1; regionEnd 1.2 / 0.8 / 2.5 / 3 / 1.5 / 2; looped false | Sfx, CountrysideLife | soft, never a bellow; no slot-like or pressure sound. A key with no verified licensed take is left out, and CountrysideLife skips it silently (no id 0: content-lint C1). |

Content rows (data only):
- **`Text`:** new ArchTitle "Giant Pumpkin Weigh-Off"; BoardSubtitle "Players' best"; SignpostStall "Seeds"; SignpostStage "Weigh-Off"; SignpostPatches "Patches"; SignpostRecords "Records". Changed: DisplayIdleTitle "Fair record" → "Players' record" (#32).
- **`Copy`:** new PlateGrowerMark "Fair grower" (#44). Copy goes from 97 to 98 rows.
- **`Tags`:** + CountryMover.
- **`Attributes`:** + MoverKind, Route, RouteIndex, Loop; client hooks ActiveMovers, LastCountrySound.
- The experience-designer may change the words, never the keys.

### C4. Script Modifications (41 scripts, up from 40: Script 1, LocalScript 1, ModuleScript 39)

**NEW `Client.CountrysideLife` (ModuleScript):**
- **Purpose:** the countryside's motion, FX and sounds (A4), entirely on the client. Pooled and distance-gated, with no remote and no server write.
- **Key functions:**
  - `init(folder)`: finds `Workspace.Map.Countryside`. With none (the Drop 2 layout) it returns quietly.
    - Collects CountryMover Models (by tag, under Map) and their routes (holder Parts, Attachments sorted by RouteIndex).
    - Builds 7 client-local birds from `ReplicatedStorage.Assets.Props.Bird` in `ClientFx.Country`.
    - Attaches FX by the pooled Fx API: ChimneySmoke at the Farmhouse chimney top, PondRipple under each duck, DriftLeaves on the two belt LeafSources, CartDust on the tractor.
  - `onRender(dt)`: moves the active movers.
    - Route movers (tractor, ducks, balloon, birds) are a pure function of `workspace:GetServerTimeNow()` along their routes, so every player sees the same world.
    - Sails rotate about their PivotOffset; cows bob and turn; corn and hats sway on the float token.
    - Each mover is one BulkMoveTo or CFrame write.
  - `onSecond()`: re-ranks the near movers by camera distance (`AnimateWithinStuds`, `MaxNearMovers`), schedules gusts, and picks Country one-shots under A4's rules (`Sfx.playAt(key, part, { rollOff = HearStuds })`, skipped while `ClientState.momentRunning()` or within MomentQuietSeconds).
  - Test hooks on `ClientFx.Country`: ActiveMovers and LastCountrySound.
- **Depends on:** Balance, Content, ClientState, Fx, Sfx.
- **Edge cases:**
  - a missing route or part skips that mover once, with no warning loop;
  - a missing Audio row skips silently;
  - a mover never moves a part a player stands on (all movers are non-colliding).

**`FairClient` (LocalScript):**
- **CURRENTLY:** 20 modules, `CLIENT_FX_FOLDERS` with 5 entries.
- **CHANGE:**
  - require and init CountrysideLife after SeedCart;
  - add it to the render steps after SeedCart and to the second steps;
  - add `"Country"` to `CLIENT_FX_FOLDERS`.
- **READS / EDGE CASES:** a failed init is reported once and left out (the existing `start` rule).

**`Client.Sfx`:**
- **CHANGE:** `GROUP_OF` maps the six Country keys to "Country". The group itself comes from `Balance.Sfx.GroupVolumes`. Nothing else changes.

**`Shared.PumpkinLook`:**
- **CHANGE:** `PumpkinLook.flightArcStuds(span: number): number`, pure, returning `math.clamp(span * Visual.FlightArcPerStud, Visual.FlightArcStuds, Visual.FlightArcMaxStuds)`.
- **EDGE CASES:** a span of 0 or less returns FlightArcStuds.

**`Services.StageService` (server; the only server module touched):**
- **CHANGE 1:** `fly` computes `arc = PumpkinLook.flightArcStuds(flat distance from start to landing)` once at the start and uses it in place of `Visual.FlightArcStuds`. The timing and the landing are unchanged.
- **CHANGE 2:** `writeStaticSigns` also writes, each found by exact path and quietly skipped when absent (the writePodiumTitle pattern, so it is safe in the Drop 2 layout):
  - Text.ArchTitle to `Map.FairPaths.FairArch.SignBoard.SignGui.TitleLabel`;
  - Text.BoardSubtitle to the BoardGui's `SubLabel`;
  - the four Signpost words to `Map.Hub.Signpost.Board_<Kind>.{FrontGui, BackGui}.WordLabel`.
- **READS:** PumpkinLook, Content.Text.
- **INTERACTION:** GardenService, ContestService and Main are unchanged.
- **Reviewer focus:** byte-for-byte parity outside these two changes; no new top-level-local pressure (StageService is not GardenService).

**`Client.WeighIn` and `Client.WeighQueue`:**
- **CHANGE:** the proxy's and the quick copy's lift use `PumpkinLook.flightArcStuds(span)` with the same span rule as the server, so the owner's copy and everyone's server model fly the same arc.
- Apply buglist #24's four comment blocks in WeighIn and Podium now (comments only).

**`Client.Podium`:**
- **CHANGE:** a grower's plate shows `PlateGui.GrowerMark` (Copy.PlateGrowerMark) under the name and hides it on players' plates (#44).
- The plate re-layout itself is the experience-designer's (C5 of E), using the same Names.

**`Shared.Config.Balance` and `Shared.Config.Content`:** the rows in C3.

**Unchanged:** GardenService, ContestService, PlayerData, PlayerSchema, Main, ShopService, MonetizationService, RateLimiter, ShopSecrets, Analytics, Products, Portraits, ContestRound, DayMath, RibbonLadder, ClientState, Hud, GoalPicker, PatchView, PlotSigns, ActionBubble, Stall, Satchel, FairLife, Trail, SeedCart, Fx, ButtonFeel, Notify, ContestCard and RibbonsPage.

Every code change is layout-agnostic: it reads names, tags and marks, does nothing when a piece is absent, and is safe in both layouts (D).

### C5. Remotes

**None new.** The 8 RemoteEvents, their validation (rate, type, range, PatchIndex, canWrite, state, reach) and the 8 literal FireServer call sites are unchanged. Ui_Notify keeps rows 1-28. The countryside sends nothing to the server.

### C6. Data

- Saves are position-free: slots by key (`s1`-`s5`), the patch by index at join.
- No saved field changes, and PlayerSchema is not edited, so schema-guard must report **UNCHANGED** (v2 f8bac6048cbe344a).
- No drill touches data. D9 (signs, free decor, welcome back) re-runs in the Drop 3 state because the signs and decor moved.
- D4 and D5 do not re-run, because nothing near purchases changed.
- Unsure about the schema: no.

## Connection Point

- **The fair to the country:** the West Yard's west edge (x −62, z 9..21) meets the Terrain road at y 0. The road runs straight to the FairArch at (−200, 0, 15), whose front faces the road to the west, and on to the haze. The mechanism is walking; no trigger.
- **The districts:** their Connection marks (B5). The north and south walks end at the More Patches gates (x −88) and the Festival and Glasshouse paths (x 90). Market Lane joins the road at (−124, 0.1, 15). Every gate is closed and nothing is triggered in Drop 3.

## Progression Arc

| Area | What carries the player |
|---|---|
| Your patch (Drops 1-2) | unchanged: plots, ribbons, the next plot |
| The stall and the cart | unchanged, now a cart you watch arrive down the road |
| The stage and podium | unchanged contest; front-lit, with the growers in a row |
| The countryside (Drop 3) | not a progression step: the world's life and the sense of place |
| Reserved districts | each later drop adds one area at its Connection (a new crop or decor market, patches 7 and 8, a festival field, winter crops), escalating without moving the core |

---

## D. THE BUILD METHOD (the live game stays publishable)

**Method: stage, then swap by one reversible switch.** Between work sessions, the place is the Drop 2 world:
- Workspace.Map as at v173, Terrain empty, Lighting as live;
- plus inert staged content in ServerStorage that no player, client or script can reach.

A Drop 2 hotfix published at such a moment ships Drop 2.

1. **`ServerStorage.Drop3Stage.New`** holds every new Drop 3 instance in final world coordinates, under the same relative path as its destination. Examples: `New.Countryside.Near.Barn`, `New.Hub.GreenFloor`, `New.Patches.Patch1.Gate.GatePosts`, `New.MorePatches...`.
   - Each new top-level piece carries `D3 = true`.
   - Any tag it will need lives in a string attribute `SwapTags` ("SeasonalDecor,CountryMover"), never as a live tag.
   - No scripts, prompts or ClickDetectors. ServerStorage is not replicated, so clients pay nothing. The server holds a few hundred parts.
2. **`world/d3-01-inventory.luau` (read only)** records the Drop 2 inventory once: every instance path under Map, its pivot, tags and attributes, plus the Lighting values and the Terrain cell count (0). It is saved as `world/d3-drop2-inventory.json`, the undo's ground truth.
3. **`world/d3-90-swap.luau`**, MODE "status", "apply", "undo" or "finalize". Every write chunk asserts `game.GameId == 10770294697 and game.PlaceId == 94361761899405`. It is idempotent and keeps `Workspace.Map:SetAttribute("Layout", "Drop2" | "Swapping" | "Drop3")`.
   - **apply**, in order:
     1. Layout "Swapping".
     2. Record `D2Pivot` (a CFrame attribute) on every moved piece and every re-placed patch child, only where it is absent.
     3. **Park:** each old-only piece moves to `ServerStorage.Drop2Parked`, with attributes `ParkedFrom` (its parent's path) and `ParkedTags` (its tags, then stripped). The parked list: `Ground.Grass`; `FairPaths.WestPath`, `EastPath` and the old `CartRoute`; `Hub.PlazaFloor`, `Hub.PlazaBorder`, `Hub.Decor.BuntingLine_West/East`; each Patch's `Gate.GateArch` and `FenceRun`; `Map.Perimeter` (after its trees and piles move out).
     4. **Move** the whole pieces by the B2/B3 transforms, then set every re-placed patch child to its absolute Drop 3 pose (B3).
     5. **Install** each `Drop3Stage.New` piece at its path under `Workspace.Map`, turning `SwapTags` into tags.
     6. Run the Terrain recipe (`d3-12`, MODE "build").
     7. Write the Lighting Atmosphere values (B7).
     8. Layout "Drop3".
   - **undo**, in order:
     1. Layout "Swapping".
     2. Every `D3`-marked instance under Map goes back to `Drop3Stage.New` at its path, its tags turned back into `SwapTags`. Edits made in the swapped state are kept.
     3. Each Patch model is restored to its D2Pivot first, then each re-placed child to its absolute D2Pivot, then every other moved piece.
     4. Parked pieces return to `ParkedFrom` with their tags.
     5. `Terrain:Clear()`.
     6. Drop 2's Atmosphere values.
     7. Layout "Drop2".
     8. Assert the round trip: every path, pivot (within 0.001 studs), tag and attribute equals `d3-drop2-inventory.json`.
   - **status:** the Layout value; counts of staged, parked and D2Pivot-carrying instances; the tag census (no tag under ServerStorage); the round-trip check.
   - **finalize** (after the release is verified live, never before): strips D2Pivot, D3 and SwapTags, and deletes `Drop2Parked` and the empty stage. The parked folder is never deleted earlier.
4. **Session rule.** Every world-builder or GM session that edits the world starts with `status`. It works in the swapped state (apply), where everything is in place for rays, pathfinding, captures and play sessions. It ends with `undo` unless the Game Master declares the release swap final.
   - A moved piece's pose is changed only in the swap table, never by hand.
   - A new piece made in the swapped state gets `D3 = true` at birth.
   - A crash leaves Layout "Swapping"; the next session runs `undo`, then `apply`.
5. **A hotfix during the build:**
   1. `status`; if Layout is "Drop3" or "Swapping", run `undo` and see "Drop2" with the round trip PASS.
   2. Scripts: reset any module with unreviewed Drop 3 work to the published mirror (ac43148, the v173 state). Keep only reviewed changes that are safe in both layouts (C4).
   3. luau-scripter makes the hotfix; review; mirror-gate.
   4. Preflight (Drop 2's list) plus: Layout "Drop2", no tag under ServerStorage, no script or prompt in the stage.
   5. Aiden's Alt+P (live_publish).
   6. `apply` to resume.
6. **Release:** all gates pass in the Drop 3 state (applied, Layout "Drop3"). Then clean-up and preflight, Aiden's Alt+P, read-only verification, the schema snapshot (UNCHANGED), and `finalize` in a later session.
   - **Rollback after release:** Version History v173. This is clean: the same schema v2 and no saved-field change, unlike Drop 2's rollback. Or the Audience switch.
   - **Undo in Studio before publishing:** `d3-90 undo`.

---

## E. BUILD ORDER and owners

Every Studio write asserts the GameId and PlaceId. Nothing is published before Aiden's Alt+P.

1. **Game Master, first:**
   - Run `d3-01-inventory` and commit the JSON.
   - Pick the six Country audio ids: search_asset from Roblox's licensed library, PreloadAsync Success, listed in `content/assets.json` verified (gate C3). Record them before the scripter writes the rows.
   - Upload any signpost picture that Portraits lacks (seed bag, scale, plot and rosette exist).
2. **world-builder, stage A: tooling and the core.**
   - Write `d3-90-swap` (tables from B2/B3) and run apply/undo round trips until the round trip passes.
   - Build in the swapped state: GreenFloor, Lawn, WestYard, StageYard, walks and paths; the core moves; the Drop 3 gates, fence runs and hedge strips; the re-placed marks and signs; the mat, bunting, Signpost, Records sub-line label (BoardGui `SubLabel`, empty in Edit) and FairArch; the cart route.
   - Fold in #2 (this doc's tags table), #13, #17, #21, #23, #28 (placement) and #30. #27: blank the sample text on DisplayGui and BoardGui Row1-2 while touching them.
   - Resize Plate1/2 to 5 x 2.5 and Plate3 to 5 x 1.9, within the steps' front faces, 0.2 proud (#44).
   - Prove A3, F Test 4 a-h, and B7's arrival captures. End each session with `undo`.
3. **world-builder, stage B: Terrain and the countryside.**
   - The `d3-12` recipe; `d3_plan.py plan_a_final()` (the world-builder edits it; the Game Master runs the export to `world/d3-plan.json`).
   - Near, Middle and Far from the concept models; the movers' Names (`Sails`, `Head`, `Hat`) and PivotOffsets; the routes; the districts with Bounds, Connection and Edge; the boundary walls.
   - Report TOTAL PART COUNT per folder against B8's caps. Prove the B5 keep-clear zones and the B7 captures.
4. **luau-scripter (parallel with 3, after 2's names exist):**
   - Balance and Content rows; PumpkinLook.flightArcStuds; StageService (arc, signs); WeighIn and WeighQueue (arc, #24 comments); Podium (GrowerMark); Sfx (group); CountrysideLife; FairClient.
   - Leave the tree gate-clean, with schema-guard UNCHANGED.
5. **experience-designer (build mode):**
   - FX templates `ChimneySmoke`, `PondRipple` (and reuse DriftLeaves and CartDust) in `ReplicatedStorage.Assets.Fx`, pooled, Enabled false, within the rates of B8;
   - `Assets.Props.Bird` (a 0.5-grid voxel bird about 1 x 0.5 x 1, inert);
   - the SurfaceGuis: the arch title, the Signpost boards (pictures from Portraits, a WordLabel each), BoardGui SubLabel, the PlateGui re-layout with GrowerMark (name 14 px or more at 844x390 from ViewMark);
   - a look at real captures (Test 4 frames), and the handoff.
6. **Game Master:**
   - mirror and mirror-gate; luau-reviewer until PASS;
   - ui-designer finisher if any GUI changed;
   - roblox-playtester 8/8 (F); D9; the computer-player walkthrough; blind play; fresh eyes;
   - the before/after board from real captures (designer #7);
   - preflight; Aiden's Alt+P; the live checks; the schema snapshot; `finalize` later.

---

## F. VERIFICATION

## PLAY-TEST WALKTHROUGH

Goal: as a new player in the Drop 3 world (Layout "Drop3"), arrive in the patch, plant, water and weigh, follow the trail to the stall and buy, replant, then walk from the gate to the stage. Onboarding completes, and each landmark is reached within its measured walk time.

Proof:
- **Onboarding (unchanged signal):** `Players.<name>` attribute `TutorialStep` expected `6` within 6 seconds of the replant (step 7), written by GardenService. Backup: `PumpkinsSold` ≥ 1.
- **World:** `Workspace.Map` attribute `Layout` expected "Drop3" (the swap chunk). Server-side position samples meet the times in steps 6 and 8.
- Both are read with `execute_luau`, `datamodel_type: "Server"`, or `GameStateBridge`.

Controls:
- E = ActionPrompt, R = WaterPrompt, F = BoostPrompt. `prompt:InputHoldBegin()` / `InputHoldEnd()` on the Client is the fallback transport.
- Buttons: `PlayerGui.ActionGui.Bubble.Buttons.<PlantButton | WaterButton | WeighButton | StallButton>`, `PlayerGui.StallGui.Stall.Cards.Card_patch.BuyButton`, `PlayerGui.StallGui.Stall.CloseButton`, `PlayerGui.MomentGui.WeighIn.SkipButton`.
- character_navigation at speed multiplier 1 (16 studs/s).

Hazards per zone:
- Workspace.Map.Hub: none.
- Workspace.Map.Patches: none (fences are solid slabs).
- Workspace.Map.FairPaths: none.
- Workspace.Map.Countryside: none. The boundary walls at ±600 stop wandering; nothing hurts.

Steps (solo; expect PatchIndex 1, Patch1, north row, plot 1 on the left):
1. Spawn at `Workspace.Map.Hub.SpawnLocation`. Within 10 s expect:
   - the character within 4 studs of `Workspace.Map.Patches.Patch1.Gate.ArrivalPoint` (about (−44, 4, −72));
   - Client: `Workspace.CurrentCamera.CFrame` within 1 stud of `Patch1.Gate.SpawnCameraMark` at arrival;
   - Trail Target `Patch1.Slot1`; `Hub.People.Host` LastLineKey "HostWelcome", standing at `Patch1.Gate.HostMark`.
2. Navigate to `Workspace.Map.Patches.Patch1.Slot1.PromptAnchor` (about 16 studs toward the gate). Expect `ActionGui.Bubble` Mode "EmptyPlot".
3. Press E or click `PlantButton`. Expect TutorialStep 1 and `Slot1.WaterGainLbs` > 0.
4. Press R or click `WaterButton`. Expect TutorialStep 2.
5. When `Slot1.Ripe == true`, press E or click `WeighButton`. Expect:
   - MomentKind "Full";
   - between 0.7 and 2.5 s, `dot(camera.CFrame.LookVector, Vector3.xAxis) > 0.9` (the shot looks east);
   - then TutorialStep 3 and Trail Target `Workspace.Map.Hub.SeedStall.CustomerMark`.
6. From `Patch1`'s gate front (−44, 1, −45), navigate to `Hub.SeedStall.CustomerMark`. Expect:
   - arrival within 8 studs in ≤ 3.5 s;
   - `StallGui.Stall.Visible` (it auto-opens once at step 3);
   - the character standing on `Hub.SeedStall.StallMat`'s footprint.
   Click `Card_patch.BuyButton` (TutorialStep 4), then CloseButton.
7. Navigate to `Patch1.Slot1.PromptAnchor`; plant. Expect TutorialStep 5, then **6 within 6 s**.
8. From Patch1's gate front, navigate to (35, 1, 0) (the stage steps' foot), then to `Hub.Podium.ViewMark`. Expect ≤ 6.3 s and ≤ 5.9 s respectively (10% over A6).

Abort if:
- Layout is not "Drop3";
- PatchIndex is not set within 15 s;
- the camera is not set from SpawnCameraMark within 3 s of arrival;
- `Slot1.Ripe` is not true 60 s after planting;
- CameraType is still Scriptable 5 s after a moment;
- any navigation fails to arrive within 3× its A6 time;
- any error from Main, a Service, FairClient or a Client module, CountrysideLife included.

**Playtester manifest deltas:**

| Test | Must now find |
|---|---|
| Test 1, structure | 41 scripts (Script 1, LocalScript 1, ModuleScript 39) with CountrysideLife at `StarterPlayerScripts.Client`; `Map.{Ground, FairPaths, Hub, Patches, Countryside.{Near, Middle, Far}, MarketLane, MorePatches.{Plot7, Plot8}, FestivalField, GlasshouseGarden}`; no `Map.Perimeter`, `Ground.Grass`, WestPath, EastPath, PlazaFloor or GateArch; each patch has GatePosts, GateLintel and 5 FenceRun_*; Signpost with 4 Board_* parts; FairArch with 7 parts; CartRoute with 8 parts; every district with Bounds and Connection; still 1 SpawnLocation and 8 RemoteEvents; `ServerStorage.Drop3Stage` empty of D3 pieces in the Drop 3 state; `Drop2Parked` present until finalize |
| Test 2, substance | `--!strict`; byte-identical to the v173 mirror except StageService, PumpkinLook, WeighIn, WeighQueue, Podium, Sfx, FairClient, Balance, Content and the new CountrysideLife; StageService differs only in fly and writeStaticSigns; no absolute world position in any script; one ProcessReceipt |
| Test 3, remotes | unchanged: 8 remotes, 7 handlers, 8 literal FireServer sites, Ui_Notify 1-28; CountrysideLife fires nothing |
| Test 4, world (in full) | see a-j below |
| Test 5, UI | unchanged screens; world GUIs: arch title, Signpost Front/Back guis, BoardGui SubLabel, PlateGui GrowerMark; text 14 px or more at 844x390 from their audience spot; no TextBox |
| Test 6, tags and config | C2 counts (SeasonalDecor = the world-builder's reported number, CameraPoint 9, CountryMover 15 with valid MoverKind and Route); C3 keys present and each read; Copy 98; Text with the 6 new rows; Audio rows all PreloadAsync Success |
| Test 7, performance | phone size 844x390 (device emulation) and 667x375 with Showcase(1500), the NPCs idling, the cart moving on its long route, a full weigh-in, a ceremony, and the countryside alive with the camera on the green and at the Farmstead. Server Heartbeat ≤ 20 ms; client-local parts ≤ 100; ActiveMovers ≤ 12; continuous emitters ≤ 60/s; PointLights 18; static parts per folder within B8's caps; Terrain present with no plane edge visible |
| Test 8, boot | no errors or warnings from game scripts (a missing Country audio row must not warn); within 10 s CountrysideLife has started with ActiveMovers > 0 and the cart's Phase is set; Layout "Drop3" |

Test 4, a-j (Edit chunks, plus one play session for f):
- **a. Landmarks:** from the spawn and the six gate fronts (eye y 6.5), the centre bearings of SeedStall, the stage unit and RecordsBoard are pairwise 8° or more apart. FairArch is 8° or more from SeedStall from every gate front. From the spawn, the arch sits wholly below the stall's top silhouette.
- **b. Keep-clear:** the five B5 zones, measured, with every offender listed.
- **c. Arrivals:** all six. Plot 1's soil centre projects into 844x390 at x 0.30-0.47 (Patches 1-3) or 0.53-0.70 (4-6), y 0.40-0.62. Rays from SpawnCameraMark to the soil centre, the PromptAnchor and the HostMark are clear. The gate opening's centre is in frame. No post within 8 studs of the camera. One capture per row (Patch1, Patch4).
- **d. Trail:** PathfindingService (the Trail agent: radius 2, height 5, AgentCanJump false) reports Success from every ArrivalPoint and gate front to CustomerMark, (35, 1, 0) and ViewMark, and from the spawn to each gate front. Lengths are within 110% of A6.
- **e. Cart:** the route length is 301 ± 2. The swept cart and pony (5 x 15) at 0.5-stud steps, with both headings at each vertex, overlap nothing but floors and Terrain. At CartStop the pony's nose is 10 or more from CustomerMark and 1 or more from the stall.
- **f. No climbing (#23):** in play, a character pushed into each patch's FenceRun_Left/Right and a hedge strip for 2 s never reports `HumanoidStateType.Climbing`. Every FenceRun_* is a UnionOperation with CollisionFidelity Box.
- **g. The weigh-in ray check:** v2-26 is rewritten in the display's local frame (corners = `disp.CFrame * Vector3.new(±hx, ±hy, −Size.Z/2)`) from D-12, D-4 and D-4b. Subjects: Podium, GrowerTrolleys, the Host and the growers, the Signpost, lanterns, bunting, and every part within 400 studs inside the cone. Margin 2. Plus A3's capture.
- **h. The gate (#21):** posts' inner faces 12 apart; lintel underside at aisle + 14; GateLintel not collidable; OwnerSign bottom ≥ y 16; RibbonRail lowest ≥ y 18; bunting tips ≥ walk top + 14.
- **i. The sun:** `Lighting:GetSunDirection().X < 0` at ClockTime 16.5.
- **j. State:** Layout "Drop3"; `CollectionService:GetTagged` for every tag returns nothing under ServerStorage.

**BLIND PLAY goal.**
- As Drop 2: "Play this game as a new player", real rounds, 10 minutes or 30 rounds.
- **Pass:** TutorialStep ≥ 5 and PumpkinsSold ≥ 1, found through the world.
- **Pass, new:** the agent's first trip from its gate to the stall arrives within 2× A6 (≤ 6 s for Patch1). The agent is never off the core floors for more than 20 s in a row ("lost").
- **Informational:** whether it reached the stage or podium by sight or by the marker's trail, and what it says about the countryside.

**Fresh eyes:** a new judge gets the 18-frame phone sequence of a new player's first 5 minutes on real rounds, plus 6 world frames:
- the arrival at 0 s;
- leaving the gate (#21);
- the trail to the stall;
- the weigh-in shot facing east with the windmill;
- the edge looking down the road through the arch with the cart coming;
- the 128-stud zoom.

Added questions: "Does anything look crowded or stacked? Does the world feel empty anywhere? Where would you go next?" It passes when the main loop and the next goal are never unclear, nothing reads as crowded, and nothing reads as empty.

**Drills:** D9 only (C6). No other drill: no data or purchase code changed.

## Signature Moments

1. **The turned-round arrival.**
   - Trigger: the join (placeAtGate, then the camera from SpawnCameraMark).
   - What happens: from deep in your patch you see plot 1 glow, the host at the gate, and the green and farm beyond. About 3 s to take in.
   - Built by: world-builder (marks, gate, signs).
2. **The cart down the country road.**
   - Trigger: NextRestockAt − 60 s.
   - What happens: the cart fades in 300 studs out, trots under the arch at about −29 s, past Market Lane and into the yard; the bell; the keeper's line.
   - Built by: world-builder (route, arch, road); SeedCart is unchanged.
3. **The front-lit weigh-in.**
   - Trigger: a full weigh-in.
   - What happens: the swoop east; the pumpkin lands in the low sun; the windmill turns behind; the growers watch from the right.
   - Built by: world-builder (unit, backdrop), luau-scripter (the arc).

## Risk Areas

- **A staged or parked copy keeps a live tag, and GardenService's duplicate-Patch assert stops the server.** Mitigation: patches are moved, never copied; the swap strips tags into attributes; status and Test 4 j check the tag census; the hotfix preflight repeats it.
- **The swap is left half-done (a crash, or the Team Create drop RCC-288).** Mitigation: the Layout "Swapping" state, idempotent apply and undo, and the round-trip assert against the inventory.
- **A hand edit to a moved piece is lost on undo.** Mitigation: the session rule (poses only in the swap table) and the round-trip check.
- **Plot 1 differs per row.** Mitigation: B3's s1 rule and Test 4 c with per-row captures.
- **The arc change desyncs the owner's copy from the server model.** Mitigation: one shared pure function and the same span rule; the reviewer compares.
- **The longer swoop reads as a cut.** Mitigation: the capture and fresh eyes; a one-row change to 0.75.
- **Countryside cost on weak phones.** Mitigation: B8's caps, distance gating, RenderFidelity Automatic far, Decoration off, Test 7 at two phone sizes.
- **Audio picked by metadata.** Mitigation: soft, licensed, verified takes; the release review is the first ear; missing keys are skipped silently.
- **Players wander off.** Mitigation: the boundary at ±600; the trail always leads back; nothing harmful exists.
- **Recursive name search in StageService.** Mitigation: B5's reserved names; Test 1 checks there are no duplicates.
- **Records Board edges cover the edges of the biggest giants in Patches 1-2 from some angles.** Accepted: the board is centred on the gap; the trade is landmark separation.

## Mobile Checklist

- [x] Every action has a touch path. Nothing new needs a key, and the world adds no button.
- [x] UI stays Scale-based with 44 px targets. New world text is 14 px or larger at 844x390 from its audience spot.
- [x] Parts are under budget: 756 planned, cap 880, hard limit 1,200; client-local ≤ 100.

## WAITING ON AIDEN

No pricing, spending, questionnaire, universe or studio_ui gate is raised: nothing is sold, bought or declared, and every Studio action runs through the MCP. The Game Master's defaults for the board's smaller questions stand until Aiden changes them. The one gate is the release:
- { "gate": "live_publish", "ask": "Drop 3 release: once every gate passes in the Drop 3 layout (reviewer, mirror-gate with schema-guard UNCHANGED, playtester 8/8 with Test 4 in full and Test 7 at phone sizes, D9, the walkthrough, blind play, fresh eyes), review the before/after board of real captures and press Alt+P in the Giant Pumpkin Weigh-Off Studio session. Saves are untouched, so restoring v173 from Version History is a clean undo.", "since": "2026-10-13" }

Sources (originality re-check):
- [Grow a Garden: a beginner's guide (Sportskeeda)](https://sportskeeda.com/roblox-news/grow-garden-a-beginner-s-guide)
- [All merchants in Grow a Garden (Sportskeeda)](https://www.sportskeeda.com/roblox-news/all-merchants-in-grow-a-garden)
- [Grow a Garden layout ideas (Sportskeeda)](https://www.sportskeeda.com/roblox-news/grow-garden-layout-ideas)
- ["Grow a Garden Style Map" asset listing (BuiltByBit)](https://builtbybit.com/resources/grow-a-garden-style-map.102181/)
- [CollectionService:GetTagged returns DataModel descendants (Roblox docs)](https://create.roblox.com/docs/reference/engine/classes/CollectionService)

ARCHITECTURE COMPLETE

## Game Master decisions at acceptance (2026-10-13)

1. **The blueprint is accepted as Drop 3's source of truth.** It is report 77 verbatim, saved as `architecture-v2-drop3.md`. Every completeness item is present:
   - HOOK; ORIGINALITY CHECK PASS (online re-check); CONTENT LABEL TARGET Minimal; KITS USED none;
   - PART BUDGET 756 planned, with a cap of 880 against the hard limit of 1,200;
   - world positions and dimensions in studs (B1-B7);
   - no new remotes (C5); schema-guard UNCHANGED (C6);
   - a PLAY-TEST WALKTHROUGH with an attribute proof (TutorialStep 6, Map attribute Layout "Drop3");
   - the ARCHITECTURE COMPLETE trailer.
2. **It answers Aiden's three asks** (2026-10-13):
   - **"Space it out":** a 76-stud green, 20 studs or more between landmarks, 8° apart in bearing from every gate, every gate within 6 s of the stall and the stage.
   - **"It feels empty outside":** Terrain to the haze, the Farmstead and three rings of countryside with life by distance, and the Atmosphere tune that actually closes the view (designer #1).
   - **"Account for future updates":** four districts with Bounds, Connection and Edge, the folder and name conventions, part slices of 75, a 320-part reserve, and a streaming decision rule.
3. **The two departures from the board are accepted for the architect's reasons:**
   - the fair arch moves to x −200 on the country road, so it never stands in the stall's silhouette from the spawn;
   - Fair Records moves to (−22, −46), centred on the gap between Patch1 and Patch2.
   Buglist #28 needs no PathfindingModifier: the growers' row stands 9 studs or more from every trail line, and Test 4 b/d measures it.
4. **Checked against the code before accepting:**
   - GardenService asserts on two Models tagged Patch with the same PatchIndex (lines 1887-1890), so staged and parked copies must carry no live tag. ServerStorage holds 0 tagged instances today.
   - StageService finds ScalePlatform, ScaleDisplay, BoardFace and SeedStall by recursive name under Map (lines 644-677), so these names are reserved (B5).
   - SeedCart orders any number of RouteIndex parts (lines 24, 253).
   - `Lighting:GetSunDirection()` at ClockTime 16.5 is (−0.905, 0.375, 0.199): the sun is in the west, so the west-facing stage front is lit.
5. **The build method (D) is accepted: stage, then swap.**
   - `ServerStorage.Drop3Stage` holds the new pieces with tags as attributes. `world/d3-90-swap.luau` runs status, apply, undo and finalize, with a round trip asserted against `world/d3-drop2-inventory.json`.
   - **Session rule:** every world session starts with `status` and ends with `undo` until the release swap is declared final. Between sessions the place is Drop 2.
   - **A hotfix mid-build:** run `undo`, reset unreviewed modules to the v173 mirror (`ac43148`), then the hotfix, review, mirror-gate, preflight, Aiden's Alt+P, and `apply` to resume.
   - The Game Master writes and runs `world/d3-01-inventory.luau` (read-only tooling) and commits the JSON. The world-builder's swap reads that format.
6. **Audio.** The Game Master picks the six Country takes from Roblox's licensed library: verified ids, PreloadAsync Success, listed in `content/assets.json`. A key with no good take is left out, and CountrysideLife skips it silently.
7. **Rollback after release:** Version History v173 is a clean undo (the same schema v2, no saved-field change), or the Audience switch.

### Stage A (reports/v2/79), Game Master decisions

The Game Master's own check after stage A:
- Layout "Drop2"; Terrain 0 cells; Atmosphere 0.28/0.1/1.2/0.15; 484 parts under Map.
- Drop3Stage.New holds 65 top-level D3 pieces (80 parts) with no script, prompt or ClickDetector. Drop2Parked is empty, and no tag sits under ServerStorage.
- An independent inventory (4 pages) compared with `world/d3-drop2-inventory.json` prints ROUND TRIP: EQUAL.

8. **Stage A is accepted.** The swap order (rigid moves before the park, and parked poses recorded and restored) replaces D.3's order, for the reason the first round trip found.
9. **No Grass under anything a player stands on or near (stage A #1).** The MCP cannot read or set `Terrain.Decoration`, and with it on, Grass cells draw blades up to 3 studs tall through the 1-stud floors.
   - LeafyGrass, tinted #7da34a, is the base under the core, the patches, the districts, the Farmstead yard and the near ring to about 160 studs.
   - Grass (its own tint) is allowed only in open pasture and hills with no part within 4 studs, where blades would look like grass if Decoration is on, and look flat if it is off.
   - Aiden's Decoration click is therefore optional. It is recorded under waiting with that note, and nothing waits on it.
10. **Terrain heights (stage A #2):** a FillBlock makes its surface 2 studs above its top. Every B1 top and depth moves down 2 (base block y −20..−2). `world/d3-12-terrain.luau` carries the rule.
11. **Decor near the trail (stage A #3):** decor a player could walk into becomes collidable, so the Trail bends round it (agent radius 2). That covers the lawn benches (HayBaleStack_01..04), the hub lantern posts, the bunting poles, the Signpost post and the gate lanterns, each one body with CollisionFidelity Box.
   - B5 zone 3's decor clause becomes: no non-colliding decor taller than 1 stud within 4 studs of a route.
   - Test 4 b and d re-run: routes Success, lengths within 110% of A6.
12. **The arrival's price signs (stage A #4):** the slot 3, 4 and 5 signs move so that none covers more than 3% of the 844x390 arrival frame (for example on the far side of their beds). Each still faces the ArrivalPoint and stands 3 studs or more from its PromptAnchor. Test 4 c gains the coverage check.
13. **The growers' row (stage A #5) is spread across the shot,** the builder's proposal: Fairgoer1-3 at (58, 1, 14), (58, 1, 20) and (58, 1, 26), facing −X, with Trolley1-3 3 studs behind each (x 61). Test 4 b zone 3 and g re-run, plus the A3 capture.
14. **Accepted as built:**
    - GatePosts and FairArch.Posts use PreciseConvexDecomposition (Box would seal the openings); B2 and B3 are amended.
    - Slot 2's price sign sits at (−9·s1, 12).
    - Each patch's corn and hay move 0.75 toward the gate.
    - The Patches CameraPoint is at (0, 120, 160) looking at (0, 2, −20).
    - CanQuery is false on FairArch.Pumpkins, Lanterns and Bunting and on the bunting lines.
    - The #27 sample text is blanked on DisplayGui and BoardGui Row1-2 (boot overwrites it; it is not reverted by undo).
15. **The hedge strips' walkable ends (stage A #9)** are logged LOW (buglist #45).
16. **Capture limits (stage A #10):** composition is judged from the rolled-camera Edit captures (`tools/d3-phone-crop.py`); text sizes only from play-mode device-view frames (Drop 2's `tools/device-view-v2.luau` and `crop-device.py`).

### Stage B (reports/v2/81), Game Master decisions

The Game Master's own check after stage B:
- Layout "Drop2"; Terrain 0 cells; Atmosphere 0.28/0.1/1.2/0.15; 484 parts under Map.
- Drop3Stage.New holds 303 parts with no script, prompt or ClickDetector, and no tag sits under ServerStorage.
- An independent 4-page inventory against `world/d3-drop2-inventory.json` prints ROUND TRIP: EQUAL.
- The captures (reports/v2/81-world-b-captures) show what Aiden asked for:
  - at the 128-stud zoom toward west and east, the fair sits in fields, tree belts and stepped hills that soften into the haze, with no plane edge;
  - the Farmstead (barn, silo, farmhouse, pond, fences) fills the north edge;
  - the weigh-in shot has the windmill behind and three separate growers.

17. **Stage B is accepted.** The Drop 3 layout holds 760 parts (per-folder caps sum to 869; the budget is 880, the hard limit 1,200) and 1,513,098 Terrain cells. CountryMover counts 16 (the balloon included), SeasonalDecor 114 and CameraPoint 9. The applied-state inventory is saved as `world/d3-drop3-inventory.json` for the post-release check.
18. **B5 zone 2 is restated:** invisible Bounds do not count. A district's quiet Edge (fences, a closed gate, bales, corn) may show in an arrival view. No hero building and nothing half-built may (measured: none).
19. **Accepted as measured:**
    - the windmill hill's 8.02-stud surface in the weigh-in cone (engine rounding of an 8-stud tier);
    - the two arrival-start Trail routes at 1.129 and 1.113 of the straight line (A6 is a gate-front rule, and an arrival route also walks out of the patch);
    - ShowPumpkin1's 3.73 bounding-rectangle clearance (about 5.2 true);
    - the elevated Farmstead capture pose (0, 17, −100).
20. **Bunting poles and the Trail (stage B #4):** PathfindingService does not always route round the 1-stud invisible pole colliders, so the Trail line can cross a pole; a player slides round it. Logged LOW (buglist #46: widen the colliders to 2 x 2).

### Code (reports/v2/80) and review (82), Game Master decisions

21. **The Drop 3 code is accepted (review 82: PASS, 1 LOW).**
    - It is 41 scripts: 9 modified and the new Client.CountrysideLife, sum 94790277271.
    - The Game Master checked all ten rows in Studio against the scripter's report (equal), then ran Selene and StyLua with the vendored binaries (0 findings, 0 dirty).
    - The gated copy was written into the repo mirror, and mirror-gate on the game folder passes all six gates (reports/v2/gate-d3-review.json).
    - The review's LOW (CountrysideLife's warning names only one of four causes) is buglist #47, for the next touch.
    - The scripter's ISSUES #3 is accepted on the reviewer's reading: every reviewed Balance and Content row is safe in the Drop 2 layout, so the whole set may stay in a Drop 2 hotfix.
22. **B8's per-frame movers** become at most 12 countryside movers plus 1 flock, 23 in all, under Drop 1's ceiling of 30.
23. **The review's "not confirmed" items become test items:**
    - Test 5 reads the real sign words in the Drop 3 layout once the experience-designer's GUIs exist: "Giant Pumpkin Weigh-Off", "Seeds", "Weigh-Off", "Patches", "Records", "Players' best" and "Fair grower".
    - Test 7 counts client-local parts during a visible flock flight and the continuous emitters (60/s or fewer) once the Bird prop and the FX exist.
    - Test 8 adds a two-client sample: the Tractor's and Duck_1's pivots agree within a fraction of a stud at the same server time.
    - The release ear confirms that CountryCreak reads as a mill creak.

### GUI and FX build (reports/v2/83, handoff 84), Game Master decisions

24. **The build is accepted.**
    - It adds 9 SurfaceGuis (the arch, and the signpost faces with picture and word), the Records sub-line tab, the re-laid plates with GrowerMark, ChimneySmoke, PondRipple and Assets.Props.Bird.
    - In play every script filled them, and the smoke, ripples and a 7-bird flight were seen.
    - The round trip is EQUAL. A before/after dump of the 58 Drop 2 board and plate GuiObjects shows 0 differences, so the Drop 2 layout draws as before.
25. **Text below 14 px (#1, #2):**
    - Test 5's 14 px rule applies to the lines that carry meaning: the arch title (14.1-27.6 px), the plate names (14.2-15.1) and the board's sub-line (14.9-15.5). All pass.
    - The signpost words (6-10.7 px) and "Fair grower" (3.3-5.2 px) are confirmations, so they are exempt on phones. The signpost reads by its pictures and pointing tips (principle 2), and a grower's plate by its straw face and sun hat.
    - Bigger signpost boards are a later option (buglist #48).
26. **The bunting pole in front of the Records Board (#3) is fixed before the structural test.** The world-builder moves the north line's pole off x −22 (with its collider), keeping 4 studs from every route. It folds in buglist #46 (2 x 2 pole colliders) and, if cheap, #45 (hedge end caps), then re-runs Test 4 b (zones 3 and 4) and d, plus a capture of the board from the green.
27. **Long names on Drop 3 plates (#4):** the name is the plate's 14 px line, so about 5-6 letters show whole. Longer names end in "…"; the full name shows on the contest card, the mini podium and the host's line. Whole names at a smaller size need a Podium code change that fits the scale to TextBounds, logged as buglist #49 with the stale FairGrowers comment. This is accepted for Drop 3 and named in the release review.
28. **Signpost pictures (#6):**
    - The Patches faces now show the plain Patch Pumpkin portrait (crops/blend/patch_plain, rbxassetid://105287566497619). The Game Master's one-property fix on the staged Board_Patches FrontGui and BackGui Pictures replaced the Extra Plot pass icon, because store art does not belong on a wayfinding sign; `ui/v2-d3-04-signpost.luau` carries the new id.
    - The stage face keeps the Bell (the weigh-off's own mark); a scale picture is optional.
29. **The Records rows below 14 px (#5)** were already so before Drop 3. Logged LOW (#48, with the signpost boards) for a later board pass.
30. **No 1:1 device-view frame on this machine (#7):** the screen is 1024x768, and device-view needs a viewport of 852 px. Text sizes come from the projection arithmetic (ui/v2-d3-99-verify.luau), and composition from rolled-camera frames at about 0.57x density.
31. **The avatar covers the 1st-place plate from the ViewMark (#8):** this is third-person occlusion and a small turn shows the plate. It is noted for fresh eyes.

### World micro-pass C (reports/v2/86), Game Master decisions

The Game Master's check: Layout "Drop2", Terrain 0, 484 parts under Map, 304 parts staged in New, 7 in Superseded, no tag under ServerStorage, no Dev attribute and no AgentHelpers. The builder's round trip is EQUAL.

32. **Micro-pass C is accepted.**
    - Both bunting lines' west interior pole moves from x −22 to x −54, so 36 of 36 sightlines to the Records Board are clear (the board capture from the green shows it).
    - The pole colliders are 2 x 2, and no Trail route enters a pole footprint.
    - `Hub.Decor.RecordsBoardRearFill`, an invisible 16 x 5 x 3 blocker, closes the 1-stud navmesh strip behind the board that drew routes behind it. It was a standing corridor of the stage B layout.
    - The hedge strips are 5 studs tall (#45 closed).
    - Test 4 b zones 3 and 4 equal stage B's numbers, and Test 4 d passes (gate-front worst 1.041).
    - Replaced pieces are parked in `ServerStorage.Drop3Stage.Superseded`, never deleted.
33. **The pole beside the gate in the arrival frame (#2) is accepted.** It is a thin post 18 px from Patch1's and Patch4's gate post. Dropping that pole (POLES = { −66, 22, 66 }, one constant in d3-33) stays the fallback if fresh eyes calls it clutter.
34. **Test 4 b's proof of record is world/d3-57 and d3-58 (#3).** They re-run after any change within about 16 studs of the west gates, because PathfindingService's tiling there moves routes.
35. **Test 4 f (#6):** stage A's climb harness pushed nothing (a Heartbeat Humanoid:Move is overridden by the controller), so stage A's Test 4 f PASS is void. `world/d3-47-proof-f-climb.luau` now binds the push as the last render step (verified moved 32.3 studs). The structural test re-runs Test 4 f with it on the patch fences, the hedges, the gate posts and the arch posts.
36. **Accepted:** the hedges' 4-stud margin above the walk (#4), and the Trail's 1.8-2.0-stud bend round the x 22 colliders (#5; colliding decor, decision 11).

### Structural test (reports/v2/85), Game Master decisions

The Game Master's check after the test:
- Layout "Drop2"; 484 parts under Map; 41 scripts; the Drop 2 Atmosphere (0.28/0.10/1.20/0.15).
- Drop3Stage.New holds 8 folders with 304 parts and Superseded 7. Drop2Parked is empty.
- No tag under ServerStorage, no Dev attribute and no AgentHelpers.
- An independent 4-page inventory against `world/d3-drop2-inventory.json` prints ROUND TRIP: EQUAL.
- `SeedCart.onRender` lines 159-165 read as the report says: `wanted = -heading` on LEAVE, then a vector Lerp and `.Unit`.

37. **The structural test is accepted: 8 of 8, VERDICT PASS.**
    - Test 4 f re-ran with the fixed harness: 49 pushes, each one moved, and Climbing was never reported. This replaces stage A's void PASS (decision 35).
    - Test 7's phone-size numbers are CPU-side counts, measured at the Studio viewport (296 x 481). The size-dependent part is Test 5's projection arithmetic (decision 30).
38. **The cart's reverse drive home (#1, MEDIUM) is fixed before release.** It breaks Signature Moment 2 in full view on every restock: on Drop 3's straight legs the wanted facing is exactly opposite the current one, and a vector Lerp never turns.
    - luau-scripter turns SeedCart's facing by yaw along the shortest signed angle, with a fixed side when the two directions are opposite, so the cart turns round at the stall before it rolls home. SeedCart becomes the eleventh changed script.
    - Then luau-reviewer, the mirror-gate, and a playtester re-check in the Drop 3 layout:
      - PonyBody leads CartBody for the whole of APPROACH and LEAVE;
      - Test 2's identity, Test 3 and Test 8's boot;
      - the Drop 2 layout's cart is unchanged in look.
    - Buglist #50.
39. **The proof chunks' side effects (#2) are logged LOW** (buglist #51, world-builder).
    - Nothing lasted: the round trip is EQUAL after every run.
    - The headers, the probe Part and CanCollide toggles, and the two literal-only proofs are fixed at the next world touch.
40. **Left to step 6 and the release review:**
    - the A6 walk times, measured by walking (computer-player);
    - whether the swoop at EaseCamSeconds 0.6 reads as a cut (fresh eyes; one row to 0.75 if it does);
    - the release ear on the Country audio.

### The cart fix (reports/v2/87), Game Master decisions

The Game Master's check:
- Studio: SeedCart 346 lines, 12,627 bytes, djb2 1443857106; Balance 515, 19,931, 387193640; 41 scripts, sum 93,515,017,124. Both equal the scripter's gated copy.
- The gated copy differs from the repo mirror only in those two files and the manifest. mirror-gate on it passes all six gates with schema-guard UNCHANGED (reports/v2/gate-d3-cart.json).
- Layout "Drop2", Terrain 0, no AgentHelpers. An independent 4-page inventory prints ROUND TRIP: EQUAL.

41. **The fix goes to review as built.**
    - The cart turns round on the spot over the unload's last `Cart.TurnSeconds` (2 s, one new Balance row). The pony swings out on the side away from Hub.SeedStall, found by name.
    - The turn is a function of server time, as the cart's position is, so every player sees the same turn. The first frame after the cart was hidden faces its way at once.
    - Measured on three real cycles: the pony leads for all of APPROACH and LEAVE, and nothing touches the stall.
42. **The same bug is live in v173 (report 87 #2, MEDIUM).** On the Drop 2 route, every approach after the first one a client watches comes in backwards for about 50 s.
    - The fix is layout-agnostic and ships with the Drop 3 release.
    - If Drop 3 stalls, it can ride a Drop 2 hotfix under D.5. Recorded with #50.
43. **The turn-round grazes two decor pieces in the Drop 3 layout (report 87 #1, LOW).** The wagon's rear corner passes 0.9 studs into CornStalks_02 for 0.74 s, and the pony's legs cross the top 0.5 stud of PumpkinRow_02's box.
    - Accepted for Drop 3: it is cosmetic and lasts under a second per restock.
    - Buglist #52 (world-builder): move CornStalks_02 in d3-90's ROWS and PumpkinRow_02 out of the swing, then re-run the West Yard proofs. Fresh eyes or blind play can raise its priority.
    - Report 87 #3 (in the Drop 2 layout the turn sweeps Fairgoer4 and the Scarecrow) needs no fix, because Drop 3 moves both. It is noted for a Drop 2 hotfix.

### Review of the cart fix (reports/v2/88), Game Master decisions

44. **The review is accepted: VERDICT PASS, 0 issues.**
    - The Game Master proved the gated copy equal to Studio for all 41 scripts (tools/mirror-from-copy.mjs) and wrote it to the repo mirror. Against v173 (ac43148), 11 files now differ: the ten of reports 80/85 plus SeedCart.
    - mirror-gate on the game folder passes all six gates, with schema-guard UNCHANGED (reports/v2/gate-d3-cart-review.json).
    - **SeedCart and Balance's `Cart.TurnSeconds` row are one change.** A Drop 2 hotfix under D.5 keeps both or neither: SeedCart without the row fails on every UNLOAD frame.
    - Decision 38 supersedes C4's "Unchanged" list and Signature Moment 2's "SeedCart is unchanged".
    - The turn's look is a release-review call: a 2 s half turn on the spot, with no bob or wheel spin during the turn. `Cart.TurnSeconds` is one Balance row.
45. **Fresh eyes judges world-only frames on this machine (decision 30 continued).**
    - The screen is 1024x768. Studio's docked panels leave a 296 x 481 portrait viewport, and Windows caps the window at the screen size (tried at 1900 x 1100: it came back 1044 x 788). So no phone frame can hold the landscape HUD.
    - The 18 frames of a newcomer's first minutes are rolled-camera play frames (as report 85's), with ScreenGuis and BillboardGuis hidden for the instant of each capture.
    - The judge answers the world questions: what this is, where to go next, crowded or stacked, empty anywhere.
    - The loop's HUD flow is unchanged from Drop 2, whose fresh eyes passed on run 3. Blind play still plays with the real HUD.
    - A phone-frame run is repeated before Alt+P if Aiden restores his display.

### Re-check of the cart (reports/v2/89), Game Master decisions

46. **The re-check is accepted: VERDICT PASS.** Buglist #50 is fixed.
    - In the Drop 3 layout the pony trailed on 0 of about 17,000 moving frames, over 6 APPROACH and 7 LEAVE segments, including the second approach that v173 drove backwards.
    - The turn takes 1.80 s, at +6.15 to +7.95 s after the restock, and swings 180° through +Z with the pivot fixed. Nothing touches Hub.SeedStall (nearest 2.29 studs).
    - A fresh client that joins mid-LEAVE faces home from its first sample.
    - Five play sessions booted clean. Studio equals the repo mirror before and after them. The round trip is EQUAL twice.
47. **Report 89 #1 (LOW) needs no fix.** In the Drop 2 layout the pony clips Patch2's gate arch and fence run on the LEAVE bend, for about 3 s. It is the same in v173, not caused by the fix, and the Drop 3 route passes no patch. It matters only if SeedCart rides a Drop 2 hotfix, and there it stays as v173 has it.
48. **Decision 45 is superseded: the display is back.** It is 2560 x 1440 primary plus 1080 x 1920, and Studio's maximized viewport is 1651 x 1153 again.
    - Fresh eyes uses 1:1 phone frames with the HUD, as Drop 2 did: `tools/window.ps1 -Height` (a viewport of 965 px or less), `tools/device-view-v2.luau`, `capture.ps1` or `burst.ps1`, and `crop-device.py --min-hits 12`.
    - The board's after-frames come from that run and from full-viewport Edit captures.
49. **The release swap is applied now and kept applied** for the remaining gates: the board's Edit captures, D9, the walkthrough, the fresh-eyes frames and blind play.
    - The world-builder applies it and proves the applied world equals `world/d3-drop3-inventory.json` (pass C's applied state).
    - No agent reverts it. If a Drop 2 hotfix is needed before the release, D.5 starts with `undo`.
    - The release preflight runs in this state.

### Apply, D9 and the walkthrough (reports/v2/90, drills-d3, 91), Game Master decisions

The Game Master's check after the apply: Layout "Drop3", 761 parts under Map, Terrain 1,513,098 cells, the Drop 3 Atmosphere (0.35/0.25/1.80/0.20), Drop3Stage.New empty, Superseded 7, Drop2Parked 27 parts, no tag under ServerStorage, no Dev attribute. The world-builder's inventory of the applied world equals `world/d3-drop3-inventory.json` (3,802 entries).

50. **D9 passes in the Drop 3 layout** (reports/v2/drills-d3.md), with the same results as Drop 2's: the signs, the free patches' decor and OwnerSign, the gate rail after a weigh-in, and the welcome back (+330 lbs, HostWelcomeBack).
51. **The walkthrough is accepted: Level completed: yes, real input only, no fallback.**
    - TutorialStep 6 came 4.00 s after the replant, in the Drop 3 layout.
    - The weigh-in shot looked east: dot 0.999 from 0.7 to 2.5 s.
    - Measured within 8 studs of the target, F's arrival test (step 6's own definition, which step 8 now shares): the stall 2.88 s (limit 3.5), the stage foot 5.40 s (6.3) and the ViewMark 5.85 s (5.9).
    - The ViewMark at 2 studs reads 6.29 s. The Studio harness walks 13.0-15.1 studs/s at its 25.7 Hz tick against WalkSpeed 16, and a real client covers the 83-stud route in about 5.2 s. Accepted (report 91 #2).
    - Report 91 #1 is a harness note, not a game bug (buglist #53, LOW). character_navigation's jump-capable route from the stage side to Patch1 jams on Patch2's west gate post and still reports "Success". The game's Trail plans with AgentCanJump false and routes along the walk, and players have no click-to-move. Later play-tests route Patch1 walks from the east through (−3, 1, −40) and the gate front.

### The fresh-eyes capture and a Team Create drop (reports/v2/92), Game Master decisions

52. **The place dropped and came back, and the Game Master re-proved it before anyone wrote** (luau-notes, "Team Create can drop").
    - About 16:00 UTC, during the capture run, Studio's place closed to the Home page, which showed "Restart to update". About 2.5 minutes later the place was listed again under a new studio_id, 73b7c827-a7bd-4eeb-b16d-89d18dce8cca. No agent reopened it.
    - Re-proved in Edit:
      - all 41 game scripts equal the reviewed mirror (sum 93,515,017,124);
      - AgentHelpers present;
      - Layout "Drop3", 761 parts, Terrain 1,513,098 cells, with the Drop 3 Atmosphere, water and material colours;
      - Drop3Stage.New empty; no tag under ServerStorage; no Dev attribute.
    - A 5-page inventory against `world/d3-drop3-inventory.json` lists 30 differences, all inside the six Hub.People rigs.
      - On load the engine's accessory auto-scaling rescaled each NPC's hat, scarf or apron Handle by about 3% (with sub-0.07-stud pivot shifts) and added an `OriginalSize` Vector3Value to each Handle (the 8 extra entries).
      - Each Humanoid's empty Status model reports its pivot at the origin.
      - Nothing else moved. Live servers apply the same scaling when they load the place, so players see no difference.
    - Accepted. The release state is the post-drop state, and a D.5 undo round trip should expect these 30 rig differences.
    - The `_G` swap tools went with the old Studio session. A later swap session pastes them again.
    - The 18 phone frames are complete. Frames 1-16 come from session 1; 17 and 18 (the north view and the 128-stud zoom) come from a fresh second session. The judge is told so.

### Fresh eyes run 1 and blind play (reports/v2/94, 93), Game Master decisions

53. **Fresh eyes run 1 fails (report 94).** A, the main loop, is clear. B, C and D fail. The Game Master splits the findings by who owns them.
    - **Drop 3's world, fixed now (world micro-pass D, then the experience-designer):**
      - **W1, the bare green** (D: 9, 12). The open 76-stud green reads as "a big flat, bare lawn with a single wooden board lying on it" (the spawn pad). It gets low dressing that keeps it open, within B5:
        - nothing non-colliding over 1 stud within 4 studs of a route;
        - nothing over 3.5 studs on the lawn but the Signpost;
        - no new obstacle near a route, because the ViewMark walk is 5.85 s against 5.9.
      - **W2, the Records Board's back.** From inside Patch1 and Patch2 it is "a large blank brown board" (blind #6). It gets a face of its own (a picture, no new words).
      - **W3, the stall seen from the patches** (fresh eyes 9). Its front faces the green, so the approach from the north rows shows only its side and the keeper's "Pip Furrow" tag. It gets seed-bag picture signs on its north and south ends.
      - **W4, the east stubble field.** It is Sand like the fair's walks, so it reads as "a big open sand yard with nothing on it" (blind R20, THE PLACE). It gets stubble rows and a low edge (3 studs or less, the weigh-in cone) along the StageYard's east side, so it reads as a field.
      - **W5, the trail on sand** (fresh eyes 9, "the glowing trail is gone"). Measured in play, the trail is there: 10 dots from the character, over GreenFloor and NorthWalk. But the TrailDot template is a 0.5-stud Neon #ffd27a ball on SmoothPlastic #c9a46a sand, so it vanishes on the new walks and shows only on the dark aisles. The template must read on sand, wood and grass.
    - **The HUD, unchanged since Drop 2 (fresh eyes run 3 passed with it), logged for a HUD-clarity pass:**
      - the five-lantern round marker has no words (also blind #1);
      - ribbon against rosette;
      - the bubble covers the pumpkin's weight and RIPE tags and the plot marker (2-5, 7);
      - the first weigh-off card and top-3 card stack over the plot (11);
      - the stall panel sits under the HUD bars, and its fourth card is cut (10);
      - nothing calls a player back to a ripe pumpkin while they explore (12-16);
      - the weigh-off's +10 is unseen away from the stage (blind #2);
      - the gift panel opens itself after onboarding (blind #3);
      - small plaque and caption text (blind #7, with #48).
      These need code and UI design, so they belong to a later drop. They are next_planned and named on the before/after board for Aiden. They do not block an environment drop.
    - Fresh eyes runs again after W1-W5. Its pass reads A-D on everything except the HUD items above, which the judge may still name.
54. **Blind play is accepted (report 93, reports/v2/93-blind-play-drop3-gm-read.md).**
    - Plant, water, weigh, the stall, buying and replanting were all found through the world.
    - TutorialStep 6 and PumpkinsSold 2.
    - The first trip from the gate to the stall took 3.0 s (2x A6 is 6 s), to the stall's north side where E works.
    - The "lost" rule (never off the core floors for more than 20 s) fails as written, but the round log shows deliberate exploring of the sand field, a hedge and the farm. Judged not lost: in a drop that invites wandering, the rule reads "lost" as "off the floors without meaning to be".
    - Logged LOW: hedge tops can be jumped onto (5 tall; no harm); the tree belt behind the north patches crowds the camera at the farm fence; the NPC clumps of fresh eyes 13 and 17. All are buglist #54.
55. **The Hub's part cap rises from 185 to 200 for W1** (B8). The total stays at 880 or less: 761 are used, and the reserve for later districts is untouched.

### Re-check after micro-pass D and the designer's fixes (reports/v2/95, 96, 97), Game Master decisions

The Game Master's check after report 97, in Edit:
- Layout "Drop3" and 780 parts under Map;
- 124 top-most D3 pieces and SeasonalDecor 130;
- BackFaceGui (Right, 31 descendants), SideGuiNorth (Right, 13) and SideGuiSouth (Left, 13), each with D3 true;
- TrailDot is a UnionOperation, 1 x 0.7 x 1, #ff8c1a;
- the 41 game scripts sum 93,515,017,124 (734,893 bytes, 21,221 lines);
- 0 TextBox anywhere; Drop3Stage.New empty; no tag under ServerStorage; no Dev attribute; Studio in Edit.

56. **The re-check is accepted: VERDICT PASS, 0 issues (report 97).**
    - Tests 1, 2 and 4-8 pass on the changed world and GUIs. The weigh-in rays are clear with the new field fence in the cone (closest 3.13 studs, the podium beam). Hub is at 199 of its 200 cap.
    - The trail on sand: all 67 dots read in play were opaque, and 0 of them were behind a flower border from five cameras. Against lit sand the gold core alone measures 1.23-1.84:1 and the ink collar 3.3-9.1:1, so the collar carries the dots. Whether a person sees the trail is fresh eyes run 2's call.
    - The round trip, compared again by the Game Master. Undo gives the Drop 2 inventory except decision 52's 30 rows, all under Hub.People. Apply gives the applied baseline plus exactly the designer's 60 GUI entries, all under the three new faces.
    - The 11 frames the report lists under its scratchpad `frames\` folder are filed in `reports/v2/97-recheck-captures/`. On sand (frame B) the dots read as a gold-and-dark dashed line; on the green (frame A) they read fainter.
    - Report 96 #2-#4 are accepted as they are (LOW, no fix proposed): the dots near the spawn pad float up to 1.55 studs over the floor; the goal chip covers part of the board's back on Patch1's arrival; the parked cart hides the south sign's lower half during a restock stop.
57. **The applied baseline is refreshed, which closes report 96 #1.** `world/d3-drop3-inventory.json` is now the re-check's applied inventory (3,889 entries, taken 2026-10-14T19:13:22Z): report 95's 3,829 entries plus the designer's 60 GUI entries. The release preflight compares against it.

### Fresh eyes run 2 and the release preflight (reports/v2/98, 99, preflight-d3), Game Master decisions

The capture (report 98) is one play session with all 18 frames on real input, no fallback. Frame 16 has the seed cart in the arch, 31.8 s before a restock. The frames are filed in `reports/v2/fresh-eyes-d3b/` (with 11b and the five cart candidates). The report's "781 BaseParts" is the 780 under Map plus the Terrain; the Game Master counted in Edit, and nothing lies outside Map.

58. **Fresh eyes run 2 is read as a pass for this drop under decisions 53 and 54. The judge's own verdict is FAIL, and the board says so.**
    - A, the main loop, and D, an empty world, are both "no". Run 1 failed D on the bare green (9, 12). Run 2 calls frame 12 framed by hay, flower borders, stalls and trees, and says neither spot reads as bare ground or the edge of the world.
    - **Every B item is a HUD item:**
      - the ribbon bar sits full with no number, and nothing calls the player back to the plot (12-18);
      - no countdown and no "you placed Nth" (06, 13, 14);
      - the five-pip round marker has no label (12-18);
      - the podium cards' weights are too small to read (13, 14);
      - the ribbon bar's flag (11).
    - **C names HUD items and the NPC notes that decision 54 deferred.**
      - HUD: the bubble piled on the weight tag, RIPE and the plot marker (02-05, 07); the panels flush under the HUD row, with the fourth seed card cut (10, 11); the top HUD row over world signs (13, 15, 17).
      - The NPC notes, as run 1 named them in 13, 14 and 17, already buglist #54: the growers' name tags run together at the stage (13, 14), and Fairgoer4 stands at Fair Records' foot (17).
      - No landmark crowds another. Run 1's other world items in C no longer appear: the champion stands packed edge to edge, the stall filling the view behind its panel, and the booth's post at the gate.
    - Decision 53 exempts the HUD items. It did not exempt #54's NPC notes; the Game Master extends it to them because decision 54 already judged them LOW for later.
    - The board shows the judge's FAIL and its reasons. The NPC spacing goes on it as one of Aiden's calls, not as a gate.
    - **New for the HUD list** (next_planned at the release): the ribbon bar's unexplained flag (11); the top HUD row covering world signs (15); and, after the weigh-in, nothing says whether the pumpkin was sold or is still in the contest (07).
59. **The release preflight is done (reports/v2/preflight-d3.txt), in the applied state.**
    - `scripts/Uninstall.luau` removed AgentHelpers (GameStateBridge, AgentControl). ServerStorage holds only Drop2Parked, Drop3Stage and Templates. There is no DevHooks, and no Dev attribute among 5,526 instances.
    - 0 TextBox; Layout "Drop3"; Drop3Stage.New empty; no tag under ServerStorage; Studio in Edit, not running.
    - All 41 scripts equal `src-mirror/.mirror-manifest.json` by path, class, RunContext, Enabled, lines, bytes and djb2 (sum 93,515,017,124).
    - The 5-page inventory is EQUAL to `world/d3-drop3-inventory.json` (3,889 entries).
    - mirror-gate on the game folder PASSES with 0 findings; schema-guard reports v2 f8bac6048cbe344a, UNCHANGED from v173.
    - Nothing was saved or published. Any later agent run in Studio needs the helpers installed again, and then this preflight again.
    - The before/after board is published privately at https://claude.ai/artifact/NF7Njb3ZZ5niXfgAhUD6CB. It is built by `tools/review/build_review.py` from `tools/review/content-drop3.json` into `art/review-drop3`, which now keeps full-window captures at their own aspect.
